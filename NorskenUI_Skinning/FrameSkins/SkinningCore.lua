---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')
---@class BlizzardMessagesModule
local BlizzardMessages = NRSKNUI:GetModule('BlizzardMessages')

local strlower = strlower
local Mixin = Mixin
local CreateFont = CreateFont
local CreateFrame = CreateFrame
local pairs = pairs
local ipairs = ipairs
local setmetatable = setmetatable

local IsAddOnLoaded = C_AddOns.IsAddOnLoaded

---@type SkinEntry[]
Skinning.skins = {}
---@type table<string, SkinEntry[]>
Skinning.addonIndex = {}
-- Weak-keyed set of skinned widgets implementing NUIUpdateSkinColors()
Skinning.skinned = setmetatable({}, { __mode = 'k' })
-- The accent fill under whatever is selected, a tab or a list row
Skinning.SELECTED_FILL_ALPHA = 0.3

---Register a skin function, run once its Blizzard addon loads. Safe to call at file scope.
---@param addonName string? Blizzard addon that must load first; nil = always-loaded base UI
---@param key string Toggle key under db.Frames
---@param func fun(S: SkinningModule) Skin function; receives the Skinning module
function Skinning:RegisterSkin(addonName, key, func)
    local entry = { addonName = addonName, key = key, func = func, ran = false }
    self.skins[#self.skins + 1] = entry
    if addonName then
        local list = self.addonIndex[addonName]
        if not list then
            list = {}
            self.addonIndex[addonName] = list
        end
        list[#list + 1] = entry
    end

    -- A file loading after OnEnable would otherwise sit unran until the next ApplySettings.
    if self.db and self:IsEnabled() and (not addonName or IsAddOnLoaded(addonName)) then
        self:RunSkin(entry)
    end
end

---Track a widget for live recoloring, it must implement NUIUpdateSkinColors()
---@param widget Frame|Button|StatusBar|FontString|Font|Texture
function Skinning:RegisterSkinned(widget)
    self.skinned[widget] = true
end

---Resolve the accent from the mode picked in the db: theme, class or custom.
---@return number r, number g, number b, number a
function Skinning:GetAccentColor()
    return NRSKNUI:GetAccentColor(self.db.General.AccentMode, self.db.General.CustomAccentColor)
end

-- Outline fonts --

---@type table<Font, Font>
local outlineFonts = {}
local outlineFontCount = 0

---Outlined white copy of a Blizzard font object, so restyling it never repaints the shared original
---@param base Font Blizzard font object to copy size and face from
---@return Font
function Skinning:GetOutlineFont(base)
    local mirror = outlineFonts[base]
    if mirror then return mirror end

    outlineFontCount = outlineFontCount + 1
    mirror = CreateFont('NorskenUIOutlineFont' .. outlineFontCount)
    mirror:SetFontObject(base)

    BlizzardMessages:StyleOutlineCopy(mirror, base)
    mirror:SetTextColor(1, 1, 1)

    outlineFonts[base] = mirror
    return mirror
end

---Style every copy again, after the originals or the outline and shadow settings changed
function Skinning:RefreshOutlineFonts()
    for base, mirror in pairs(outlineFonts) do
        BlizzardMessages:StyleOutlineCopy(mirror, base)
    end
end

---Swap a FontString onto an outlined mirror of whatever font object it already carries, so its size
---and face stay the ones BlizzardFonts resolved. Swapping resets the string's own color, so call this
---before any SetTextColor on the same label.
---@param text FontString?
function Skinning:HandleOutlineFont(text)
    -- Re-running would mirror the mirror
    if not text or text.NUIBaseFont then return end

    local base = text.GetFontObject and text:GetFontObject()
    if not base then return end

    text.NUIBaseFont = base
    text:SetFontObject(self:GetOutlineFont(base))
end

---Put a string back on the font object HandleOutlineFont took it off, keeping its color
---@param text FontString
function Skinning:RemoveOutlineFont(text)
    local base = text.NUIBaseFont
    if not base then return end

    local r, g, b, a = text:GetTextColor()
    text.NUIBaseFont = nil
    text:SetFontObject(base)
    text:SetTextColor(r, g, b, a)
end

-- Backdrops --

local SkinnedBackdropMixin = {}

local WIDGET_GLOW_ATLAS = 'glues-characterSelect-GS-TopHUD-middle-selectedGlow'
local PRIMARY_TINT_ALPHA = 0.4
local PANEL_BORDER_INSET = 1
Skinning.WidgetGlowAtlas = WIDGET_GLOW_ATLAS

---@param backdrop Frame
local function UpdateWidgetGlow(backdrop)
    local glow = backdrop.NUIGlow
    if not glow then return end

    local color = Skinning.db.General.WidgetGlowColor
    glow:SetVertexColor(color[1], color[2], color[3], color[4])
end

function SkinnedBackdropMixin:NUIUpdateSkinColors()
    local general = Skinning.db.General
    local bg = self.NUIIsWidget and general.WidgetBackgroundColor or NRSKNUI:GetBackdropColor(general, 'BackgroundColor')
    local border = self.NUIIsWidget and general.WidgetBorderColor or NRSKNUI:GetBorderColor(general)

    self:SetBackgroundColor(bg[1], bg[2], bg[3], self.NUIBgAlpha or bg[4])
    self:SetBorderColor(border[1], border[2], border[3], border[4])

    -- The tint layers over the regular fill so the primary button keeps the dark base. BACKGROUND/1 sits under the glow.
    if self.NUIPrimary and not self.NUIPrimaryTint then
        local tint = self:CreateTexture(nil, 'BACKGROUND', nil, 1)
        tint:SetAllPoints(self.backdropBackground)
        self.NUIPrimaryTint = tint
    end
    if self.NUIPrimaryTint then
        local r, g, b = Skinning:GetAccentColor()
        self.NUIPrimaryTint:SetColorTexture(r, g, b, PRIMARY_TINT_ALPHA)
        self.NUIPrimaryTint:SetShown(self.NUIPrimary == true)
    end
    UpdateWidgetGlow(self)
end

---Switch a widget panel between its own look and the window's dark one without the glow
---@param isWidget boolean
function SkinnedBackdropMixin:NUISetWidget(isWidget)
    self.NUIIsWidget = isWidget
    self.NUIGlow:SetShown(isWidget)
    self:NUIUpdateSkinColors()
end

---A child at its parent's level draws on top of it, so make room below rather than clamping into a collision.
---@param frame Frame
---@return number level
local function LowerLevel(frame)
    if frame:GetFrameLevel() == 0 then frame:SetFrameLevel(1) end
    return frame:GetFrameLevel() - 1
end

---Create a pixel-perfect backdrop child frame colored from the Blizzard Elements db
---@param frame Frame
---@param template string? 'Transparent' pins the background alpha at 0.5
---@param skipRegister boolean? Skip recolor registration (caller owns coloring)
---@param isWidget boolean? Color it from the Widget palette and give it the widget glow
---@return (Frame & PublicBackdropMixin & SkinnedBackdropMixin)? backdrop
function Skinning:CreatePanelBackdrop(frame, template, skipRegister, isWidget)
    if not frame then return end
    if frame.NUIBackdrop then return frame.NUIBackdrop end

    local backdrop = CreateFrame('Frame', nil, frame)
    backdrop:SetAllPoints(frame)
    backdrop:SetFrameLevel(LowerLevel(frame))
    backdrop:NCCreateBackdrop()
    backdrop:NCAddBorders(PANEL_BORDER_INSET)

    ---@cast backdrop Frame & PublicBackdropMixin & SkinnedBackdropMixin
    Mixin(backdrop, SkinnedBackdropMixin)

    if template == 'Transparent' then
        backdrop.NUIBgAlpha = 0.5
    end
    -- BACKGROUND/2 keeps the glow over the fill but under the border, and the atlas is baked warm.
    if isWidget then
        backdrop.NUIIsWidget = true

        local glow = backdrop:CreateTexture(nil, 'BACKGROUND', nil, 2)
        glow:SetAllPoints(backdrop.backdropBackground)
        glow:SetAtlas(WIDGET_GLOW_ATLAS)
        glow:SetDesaturated(true)
        backdrop.NUIGlow = glow
    end

    backdrop:NUIUpdateSkinColors()

    if not skipRegister then
        self:RegisterSkinned(backdrop)
    end

    frame.NUIBackdrop = backdrop
    return backdrop
end

---@param bar StatusBar
---@param template string? 'Transparent' pins the background alpha at 0.5
---@return Frame|nil backdrop
function Skinning:CreateStatusBarBackdrop(bar, template)
    if not bar then return end
    if bar.NUIBackdrop then return bar.NUIBackdrop end

    -- Background only, on the bar's own rect. HandleStatusBar draws the single border ring at
    -- OVERLAY; a second ring here would sit a fraction of a pixel off it and read as a doubled edge.
    local backdrop = CreateFrame('Frame', nil, bar)
    backdrop:SetAllPoints(bar)
    backdrop:SetFrameLevel(LowerLevel(bar))
    backdrop:NCCreateBackdrop(0)

    ---@cast backdrop Frame & PublicBackdropMixin & SkinnedBackdropMixin
    Mixin(backdrop, SkinnedBackdropMixin)

    if template == 'Transparent' then
        backdrop.NUIBgAlpha = 0.5
    end

    backdrop:NUIUpdateSkinColors()

    self:RegisterSkinned(backdrop)

    bar.NUIBackdrop = backdrop
    return backdrop
end

---@class SkinnedPaneMixin
local SkinnedPaneMixin = {}

function SkinnedPaneMixin:NUIUpdateSkinColors()
    ---@cast self Frame & PublicBackdropMixin
    local color = NRSKNUI:GetBorderColor(Skinning.db.General)
    self:SetBorderColor(color[1], color[2], color[3], color[4])
end

---A border with no fill, for a pane inside a window whose own fill already shows through
---@param frame Frame
---@return Frame backdrop
function Skinning:CreatePaneBackdrop(frame)
    -- Nested panes run several deep and every fill compounds toward opaque
    local backdrop = self:CreatePanelBackdrop(frame, nil, true)
    ---@cast backdrop -nil
    backdrop:SetBackgroundColor(0, 0, 0, 0)

    ---@cast backdrop Frame & PublicBackdropMixin & SkinnedPaneMixin
    Mixin(backdrop, SkinnedPaneMixin)
    backdrop:NUIUpdateSkinColors()

    self:RegisterSkinned(backdrop)
    return backdrop
end

-- Blizzard panels --

---Take the bevel and fill off an inset, art it carries itself stays
---@param inset InsetFrameTemplate
function Skinning:StripInset(inset)
    inset.NineSlice:NCStripTextures()
    inset.Bg:SetAlpha(0)
end

---Take every piece of art off an inset, its bevel too
---@param background InsetFrameTemplate
function Skinning:StripBackground(background)
    background:NCStripTextures()
    background.NineSlice:NCStripTextures()
end

---Swap a dialog's border art for our panel
---@param frame Frame? A DialogBorderTemplate window
function Skinning:HandleDialog(frame)
    if not frame then return end

    frame:NCStripTextures('Keyed')
    self:CreatePanelBackdrop(frame)
end

---A header bar of ours behind Blizzard's own text
---@param parent Frame Holds the text
---@param region Region Blizzard's bar or its left piece
---@param right Region? The right piece of a bar in three
---@return Frame
function Skinning:CreatePlate(parent, region, right)
    local plate = CreateFrame('Frame', nil, parent)
    plate:SetPoint('TOPLEFT', region)
    plate:SetPoint('BOTTOMRIGHT', right or region)
    plate:SetFrameLevel(parent:GetFrameLevel())
    self:CreatePanelBackdrop(plate, nil, nil, true)
    return plate
end

-- Highlight overlay --

local HIGHLIGHT_INSET = 2

---@param widget Frame
function Skinning:UpdateHighlightColor(widget)
    if not widget.NUIHighlight then return end
    local highlight = self.db.General.HighlightColor
    widget.NUIHighlight:SetColorTexture(highlight[1], highlight[2], highlight[3], highlight[4])
end

---Inset ADD-blended highlight, recolored on every theme/color change.
---@param widget Frame
---@param region Region? Cover this instead, for a button whose art is smaller than its hit area
function Skinning:AddHighlight(widget, region)
    local highlight = widget:CreateTexture(nil, 'HIGHLIGHT')
    if region then
        highlight:SetAllPoints(region)
    else
        highlight:SetPoint('TOPLEFT', widget, 'TOPLEFT', HIGHLIGHT_INSET, -HIGHLIGHT_INSET)
        highlight:SetPoint('BOTTOMRIGHT', widget, 'BOTTOMRIGHT', -HIGHLIGHT_INSET, HIGHLIGHT_INSET)
    end
    highlight:SetBlendMode('ADD')
    widget.NUIHighlight = highlight

    self:UpdateHighlightColor(widget)
end

---The panel and highlight of a list row
---@param row Frame
---@return Frame & PublicBackdropMixin & SkinnedBackdropMixin backdrop
function Skinning:CreateRowPanel(row)
    local backdrop = self:CreatePanelBackdrop(row, nil, nil, true)
    ---@cast backdrop -nil
    self:AddHighlight(row)
    return backdrop
end

-- Divider --

---@class SkinnedDividerMixin
local SkinnedDividerMixin = {}

function SkinnedDividerMixin:NUIUpdateSkinColors()
    ---@cast self Texture
    local border = NRSKNUI:GetBorderColor(Skinning.db.General)
    self:SetVertexColor(border[1], border[2], border[3], border[4])
end

-- Accent textures --

---@class SkinnedAccentFillMixin
local SkinnedAccentFillMixin = {}

function SkinnedAccentFillMixin:NUIUpdateSkinColors()
    ---@cast self Texture & SkinnedAccentFillMixin
    local r, g, b = Skinning:GetAccentColor()
    self:SetColorTexture(r, g, b, self.NUIAlpha)
end

---Paint a texture as a flat accent fill at this alpha, tracked for later color changes
---@param texture Texture
---@param alpha number
function Skinning:HandleAccentFill(texture, alpha)
    ---@cast texture Texture & SkinnedAccentFillMixin
    texture.NUIAlpha = alpha
    Mixin(texture, SkinnedAccentFillMixin)
    texture:NUIUpdateSkinColors()

    self:RegisterSkinned(texture)
end

---The accent fill on a selected list row, under its text, which Blizzard's art draws over
---@param selected Texture
---@param backdrop Frame The row's panel
function Skinning:HandleSelectedRow(selected, backdrop)
    self:HandleAccentFill(selected, self.SELECTED_FILL_ALPHA)
    selected:SetDrawLayer('BACKGROUND', 1)
    selected:NCSetInside(backdrop)
end

---@class SkinnedAccentTintMixin
local SkinnedAccentTintMixin = {}

function SkinnedAccentTintMixin:NUIUpdateSkinColors()
    ---@cast self Texture
    self:SetVertexColor(Skinning:GetAccentColor())
end

-- Module lifecycle --

function Skinning:UpdateDB()
    self.db = self.namespace.profile.BlizzardElements

    -- Profiles from before the modes were lowercased still hold 'Theme'/'Class'/'Custom'.
    local general = self.db.General
    general.AccentMode = strlower(general.AccentMode)
    local objDb = self.db.ObjectiveTracker
    objDb.ColorMode = strlower(objDb.ColorMode)
end

---@param entry SkinEntry
function Skinning:RunSkin(entry)
    if entry.ran then return end
    if not self.db.Enabled then return end
    if self.db.Frames[entry.key] == false then return end
    -- Flagged before the call so a skin that errors doesn't re-fire on every ADDON_LOADED.
    entry.ran = true
    NRSKNUI:SafeCall(entry.func, Skinning)
end

function Skinning:RunPendingSkins()
    for _, entry in ipairs(self.skins) do
        if not entry.ran and (not entry.addonName or IsAddOnLoaded(entry.addonName)) then
            self:RunSkin(entry)
        end
    end
end

function Skinning:OnEnable()
    if NRSKNUI:ShouldNotLoadModule() then return end
    self:UpdateDB()

    self:RunPendingSkins()
    self:UpdateToastAnchor()
    self:UpdateLootRollAnchor()

    self:RegisterEvent('ADDON_LOADED', 'OnAddonLoaded')

    NRSKNUI.GUI.RegisterCallback(self, 'ThemeChanged', function()
        if self.db.General.AccentMode ~= 'theme' then return end
        self:UpdateColors()
    end)
end

function Skinning:OnDisable()
    NRSKNUI.GUI.UnregisterCallback(self, 'ThemeChanged')
end

function Skinning:OnAddonLoaded(_, addonName)
    local list = self.addonIndex[addonName]
    if not list then return end
    
    for _, entry in ipairs(list) do
        self:RunSkin(entry)
    end
end

function Skinning:UpdateColors()
    if not self.db.Enabled then return end

    for widget in pairs(self.skinned) do
        if widget.NUIUpdateSkinColors then
            NRSKNUI:SafeCall(widget.NUIUpdateSkinColors, widget)
        end
    end
end

-- Every part runs the whole pass
---@param _ NorskenCore.Apply
function Skinning:ApplySettings(_)
    if NRSKNUI:ShouldNotLoadModule() then return end
    self:UpdateDB()
    if not self.db.Enabled then return end

    self:RunPendingSkins()
    self:UpdateToastAnchor()
    self:UpdateLootRollAnchor()
    self:UpdateColors()
end

-- Preview --

-- Only the toasts and loot rolls preview, each while its anchor moves them
function Skinning:ShowPreview()
    self.previewWanted = true
    self:UpdateToastAnchor()
    self:UpdateLootRollAnchor()
end

function Skinning:HidePreview()
    self.previewWanted = false
    self:UpdateToastAnchor()
    self:UpdateLootRollAnchor()
end

-- Stacking --

-- How far a frame's panel sits inside it, none while unskinned
---@param frame table
---@param side string
---@return number
local function PanelInset(frame, side)
    local inset = frame.NUIPanelInset
    return inset and inset[side] or 0
end

---Stack frames off the anchor's far edge, their panels Spacing apart whichever way they grow
---@param frames table[]
---@param holder Frame
---@param db table An anchor's settings with GrowthDirection and Spacing
function Skinning:StackPanels(frames, holder, db)
    local up = db.GrowthDirection == 'UP'
    local point = up and 'BOTTOM' or 'TOP'
    local relativePoint = up and 'TOP' or 'BOTTOM'
    local ahead = up and 'top' or 'bottom'
    local behind = up and 'bottom' or 'top'
    local step = up and 1 or -1

    local previous
    for _, frame in ipairs(frames) do
        local x = (PanelInset(frame, 'right') - PanelInset(frame, 'left')) / 2
        frame:ClearAllPoints()
        if previous then
            x = x - (PanelInset(previous, 'right') - PanelInset(previous, 'left')) / 2
            local y = step * (db.Spacing - PanelInset(previous, ahead) - PanelInset(frame, behind))
            frame:NCSetPoint(point, previous, relativePoint, x, y)
        else
            -- Off the anchor's far edge, so the box stays clear of the frames
            frame:NCSetPoint(point, holder, relativePoint, x, -step * PanelInset(frame, behind))
        end
        previous = frame
    end
end

-- Exports --

Skinning.HIGHLIGHT_INSET = HIGHLIGHT_INSET
Skinning.PANEL_BORDER_INSET = PANEL_BORDER_INSET
Skinning.DividerMixin = SkinnedDividerMixin
Skinning.AccentTintMixin = SkinnedAccentTintMixin
