---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local hooksecurefunc = hooksecurefunc
local issecretvalue = issecretvalue
local ipairs = ipairs
local abs = math.abs
local max = math.max
local min = math.min
local error = error
local Mixin = Mixin

local MAX_ART_OVERHANG = 20
local MIN_TEXT_INSET = 4
local SEARCH_ART_INSET = 4

-- The input art's layers, which spare the search icon, clear button and Instructions
local EDITBOX_ART_LAYERS = { 'BACKGROUND', 'BORDER' }
local EDITBOX_ART_LAYER_SET = {}
for _, layer in ipairs(EDITBOX_ART_LAYERS) do
    EDITBOX_ART_LAYER_SET[layer] = true
end

---@class SkinnedEditBoxMixin
local SkinnedEditBoxMixin = {}

-- Edges on a frame holding protected data read secret, so the whole rect is dropped
---@param object Frame|Texture
---@return number? left, number? right, number? top, number? bottom
local function SafeEdges(object)
    local l, r, t, b = object:GetLeft(), object:GetRight(), object:GetTop(), object:GetBottom()
    if issecretvalue(l) or issecretvalue(r) or issecretvalue(t) or issecretvalue(b) then return end

    return l, r, t, b
end

-- The art's union as offsets from the box's edges, each template overhangs differently
---@param editBox EditBox
---@return number? left, number? right, number? top, number? bottom
local function MeasureInputArt(editBox)
    local boxLeft, boxRight, boxTop, boxBottom = SafeEdges(editBox)
    if not boxLeft or not boxRight or not boxTop or not boxBottom then return end

    local left, right, top, bottom

    local function Union(object)
        local l, r, t, b = SafeEdges(object)
        if not (l and r and t and b) or r <= l or t <= b then return end

        left = left and min(left, l) or l
        right = right and max(right, r) or r
        top = top and max(top, t) or t
        bottom = bottom and min(bottom, b) or b
    end

    for _, region in ipairs({ editBox:GetRegions() }) do
        if region:IsObjectType('Texture') and EDITBOX_ART_LAYER_SET[region:GetDrawLayer()] then
            Union(region)
        end
    end

    -- NineSlice inputs carry their art on a child frame
    if editBox.NineSlice then
        Union(editBox.NineSlice)
    end

    if not left then return end

    return max(-MAX_ART_OVERHANG, left - boxLeft),
        min(MAX_ART_OVERHANG, right - boxRight),
        min(MAX_ART_OVERHANG, top - boxTop),
        max(-MAX_ART_OVERHANG, bottom - boxBottom)
end

-- One line of text centers on the frame rect, but the box is drawn on the art rect
---@param editBox EditBox
---@param top number Art top as an offset from the frame's own top
---@param bottom number Art bottom as an offset from the frame's own bottom
local function CenterTextInArt(editBox, top, bottom)
    local offset = top + bottom
    if abs(offset) < 1 then return end

    local l, r, t, b = editBox:GetTextInsets()
    if offset > 0 then
        editBox:SetTextInsets(l, r, t, b + offset)
    else
        editBox:SetTextInsets(l, r, t - offset, b)
    end
end

-- Side insets never go under the floor
-- AceGUI sets its own from seven call sites, so this runs on every write
---@param editBox EditBox
local function ApplyTextInsetFloor(editBox)
    if editBox.NUISettingInsets then return end

    local left, right, top, bottom = editBox:GetTextInsets()
    if left >= MIN_TEXT_INSET and right >= MIN_TEXT_INSET then return end

    editBox.NUISettingInsets = true
    editBox:SetTextInsets(max(left, MIN_TEXT_INSET), max(right, MIN_TEXT_INSET), top, bottom)
    editBox.NUISettingInsets = nil
end

---Focus drives the border accent, so this repaints it too
function SkinnedEditBoxMixin:NUIUpdateSkinColors()
    local backdrop = self.NUIBackdrop
    backdrop:NUIUpdateSkinColors()

    local disabled = not self:IsEnabled()
    backdrop:SetAlpha(disabled and Skinning.db.General.DisabledColor[4] or 1)

    if self.NUIFocused and not disabled then
        local r, g, b = Skinning:GetAccentColor()
        backdrop:SetBorderColor(r, g, b, 1)
    end
end

function SkinnedEditBoxMixin:NUIOnEditFocusGained()
    self.NUIFocused = true
    self:NUIUpdateSkinColors()
end

function SkinnedEditBoxMixin:NUIOnEditFocusLost()
    self.NUIFocused = nil
    self:NUIUpdateSkinColors()
end

-- Fits the backdrop, the search icon and the clear button to the input art
---@param editBox EditBox
---@return boolean fitted false when the frame has no rect yet
local function FitBackdropToArt(editBox)
    ---@cast editBox NUISkinnedEditBox
    if editBox.NUIArtFitted then return true end

    local left, right, top, bottom = MeasureInputArt(editBox)
    if not left then return false end

    editBox.NUIArtFitted = true

    local backdrop = editBox.NUIBackdrop
    backdrop:ClearAllPoints()
    backdrop:SetPoint('TOPLEFT', editBox, 'TOPLEFT', left, top)
    backdrop:SetPoint('BOTTOMRIGHT', editBox, 'BOTTOMRIGHT', right, bottom)

    -- The art rarely matches the frame rect, so callers lining up with the box read these
    editBox.NUIArtLeft, editBox.NUIArtRight = left, right
    editBox.NUIArtTop, editBox.NUIArtBottom = top, bottom

    CenterTextInArt(editBox, top, bottom)

    -- SearchBoxTemplate hangs both off the frame rect, which is wider than the art
    if editBox.searchIcon then
        editBox.searchIcon:ClearAllPoints()
        editBox.searchIcon:NCSetPoint('LEFT', backdrop, 'LEFT', SEARCH_ART_INSET, 0)
    end
    if editBox.clearButton then
        editBox.clearButton:ClearAllPoints()
        editBox.clearButton:NCSetPoint('RIGHT', backdrop, 'RIGHT', -SEARCH_ART_INSET, 0)
    end

    local waiting = editBox.NUIOnFitted
    if waiting then
        editBox.NUIOnFitted = nil
        for _, fn in ipairs(waiting) do
            fn(editBox)
        end
    end

    return true
end

---Run fn once the box's input art is measured, right away when it already is
---@param editBox NUISkinnedEditBox Through HandleEditBox first
---@param fn fun(editBox: NUISkinnedEditBox)
function Skinning:WhenEditBoxFitted(editBox, fn)
    if not editBox.NUISkinned then
        error('WhenEditBoxFitted: the edit box needs HandleEditBox first', 2)
    end

    if FitBackdropToArt(editBox) then
        fn(editBox)
        return
    end

    local waiting = editBox.NUIOnFitted
    if not waiting then
        waiting = {}
        editBox.NUIOnFitted = waiting
    end
    waiting[#waiting + 1] = fn
end

---Skin an edit box, its backdrop fitted to the input art with an accent border on focus
---@param editBox EditBox?
function Skinning:HandleEditBox(editBox)
    if not editBox or editBox.NUISkinned then return end
    editBox.NUISkinned = true

    -- Placeholder text wraps by default, spilling out of a one-line box
    if editBox.Instructions then
        editBox.Instructions:SetWordWrap(false)
    end

    editBox:NCStripTextures('Layer', EDITBOX_ART_LAYERS)
    if editBox.NineSlice then
        editBox.NineSlice:NCStripTextures()
    end

    self:CreatePanelBackdrop(editBox, nil, true, true)

    -- A window the UI panel system places has no rect until its first show
    -- so the fit is tried again then
    ---@cast editBox NUISkinnedEditBox
    if not FitBackdropToArt(editBox) then
        local backdrop = editBox.NUIBackdrop
        ---@cast backdrop -nil
        backdrop:NCSetScheduledUpdate(function() FitBackdropToArt(editBox) end, true)

        editBox:HookScript('OnShow', function()
            if FitBackdropToArt(editBox) then return end

            -- A layout frame only places its children after they show
            backdrop:NCScheduleUpdate()
        end)
    end

    hooksecurefunc(editBox, 'SetTextInsets', ApplyTextInsetFloor)
    ApplyTextInsetFloor(editBox)

    ---@cast editBox EditBox & SkinnedEditBoxMixin
    Mixin(editBox, SkinnedEditBoxMixin)

    editBox:HookScript('OnEditFocusGained', editBox.NUIOnEditFocusGained)
    editBox:HookScript('OnEditFocusLost', editBox.NUIOnEditFocusLost)

    hooksecurefunc(editBox, 'Enable', editBox.NUIUpdateSkinColors)
    hooksecurefunc(editBox, 'Disable', editBox.NUIUpdateSkinColors)
    hooksecurefunc(editBox, 'SetEnabled', editBox.NUIUpdateSkinColors)

    editBox:NUIUpdateSkinColors()

    self:RegisterSkinned(editBox)
end

---Skin a multi-line text area (InputScrollFrameTemplate) like an edit box
---@param scrollFrame (InputScrollFrameTemplate|NUIScrollFrame)?
function Skinning:HandleInputScroll(scrollFrame)
    if not scrollFrame or scrollFrame.NUISkinned then return end
    scrollFrame.NUISkinned = true

    scrollFrame:NCStripTextures('Layer', 'BACKGROUND')

    -- As far out as the template's own border art
    local backdrop = self:CreatePanelBackdrop(scrollFrame, nil, nil, true)
    if backdrop then
        backdrop:ClearAllPoints()
        backdrop:NCSetPoint('TOPLEFT', scrollFrame, 'TOPLEFT', -5, 5)
        backdrop:NCSetPoint('BOTTOMRIGHT', scrollFrame, 'BOTTOMRIGHT', 5, -5)
    end

    self:HandleTrimScrollBar(scrollFrame.ScrollBar)
end

-- Exports --

Skinning.FitEditBoxArt = FitBackdropToArt
