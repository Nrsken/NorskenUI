---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local math_rad = math.rad
local math_max = math.max
local setmetatable = setmetatable
local hooksecurefunc = hooksecurefunc
local CreateFrame = CreateFrame

local ARROW_TEXTURE = NRSKNUI.Media.GUITextures .. 'collapse.tga'

-- Closing a menu releases every attachment with a SetToDefaults(), so styling is reapplied per open.
local menuBackdrops = setmetatable({}, { __mode = 'k' })
local skinnedMenuDescriptions = setmetatable({}, { __mode = 'k' })
-- Addons that fork the menu lib run their own manager, each of which needs its own hooks.
local hookedManagers = setmetatable({}, { __mode = 'k' })

---@param frame MenuElement
local function UpdateMenuHighlight(frame)
    local highlight = frame.highlight
    if not highlight then return end

    local color = Skinning.db.General.HighlightColor
    highlight:SetColorTexture(color[1], color[2], color[3], color[4])
end

---@param frame MenuElement
local function UpdateMenuArrow(frame)
    local arrow = frame.arrow
    if not arrow then return end

    arrow:SetTexture(ARROW_TEXTURE)
    arrow:SetRotation(math_rad(90))
    arrow:SetVertexColor(Skinning:GetAccentColor())
    arrow:NCSetSize(12, 12)
end

---@param frame MenuElement
local function UpdateMenuDivider(frame)
    local attachments = frame.attachments
    local divider = attachments and attachments[#attachments] -- frame.divider is set after this hook
    if not divider then return end

    local border = NRSKNUI:GetBorderColor(Skinning.db.General)
    divider:SetVertexColor(border[1], border[2], border[3], border[4]) -- tinted, its soft edges carry the row spacing
end

-- Check boxes --

local CHECK_SIZE = 16

---@class NUIMenuCheck : Frame
---@field NUIMark Texture

-- Rows are pooled and come back as any element, so each keeps its box here
---@type table<MenuElement, NUIMenuCheck>
local menuChecks = setmetatable({}, { __mode = 'k' })

-- Radios too, they look the same as check boxes
---@param _ string
---@param frame MenuElement
local function SkinMenuCheck(_, frame)
    local unselected, selected = frame.leftTexture1, frame.leftTexture2
    if not unselected then return end

    local box = menuChecks[frame]
    if not box then
        -- The row itself can't make textures while the menu owns it, a child frame can
        box = CreateFrame('Frame', nil, frame)
        box:NCSetSize(CHECK_SIZE, CHECK_SIZE)
        box.NUIMark = box:CreateTexture(nil, 'ARTWORK')
        Skinning:HandleCheckMarkBox(box, box.NUIMark)
        menuChecks[frame] = box
    end

    -- Blizzard only adds the second texture to a selected row
    unselected:SetAlpha(0)
    if selected then
        selected:SetAlpha(0)
    end
    box.NUIMark:SetShown(selected ~= nil)

    box:ClearAllPoints()
    box:NCSetPoint('CENTER', unselected, 'CENTER', 0, 0)
    box:Show()
end

-- Releasing a row's attachments leaves our box on the pooled row
---@param compositor table
local function HideMenuCheck(compositor)
    local box = menuChecks[compositor.target]
    if box then
        box:Hide()
    end
end

-- Some dropdowns hide the radios in a later initializer, as the load system's do
---@param frame MenuElement
local function MatchMenuCheck(frame)
    local box = menuChecks[frame]
    if box and box:IsShown() and not frame.leftTexture1:IsShown() then
        box:Hide()
    end
end

-- Voice volume --

-- The unit menu's voice chat rows, attached from these templates
local VOLUME_TEMPLATES = {
    UnitPopupVoiceMicrophoneVolumeTemplate = true,
    UnitPopupVoiceSpeakerVolumeTemplate = true,
    UnitPopupVoiceUserVolumeTemplate = true,
}

---@param compositor table
---@param _ Frame
---@param template string
local function SkinMenuTemplate(compositor, _, template)
    if not VOLUME_TEMPLATES[template] then return end

    local attachments = compositor.attachments
    local slider = attachments[#attachments].Slider
    if slider.NUISkinned then return end

    -- UISliderTemplate draws its track with a NineSlice the slider skin doesn't reach
    slider.NineSlice:NCStripTextures()
    Skinning:HandleSlider(slider)
end

-- Menu --

---@param menu MenuFrame
local function SkinMenuFrame(menu)
    if not menu then return end

    menu:NCStripTextures()

    local backdrop = menuBackdrops[menu]
    if backdrop then
        menu.NUIBackdrop = backdrop
    else
        backdrop = Skinning:CreatePanelBackdrop(menu)
        if not backdrop then return end
        menuBackdrops[menu] = backdrop

        Skinning:HandleTrimScrollBar(menu.ScrollBar) -- built once in OnLoad, outlives the pooling
    end

    backdrop:SetFrameLevel(math_max(0, menu:GetFrameLevel() - 1)) -- levels are reassigned per open

    -- MenuStyle1 pads the bottom to 15 against a decorated atlas, a flat backdrop just shows the gap.
    local inset = menu:GetInset()
    backdrop:ClearAllPoints()
    backdrop:SetPoint('TOPLEFT', menu)
    backdrop:NCSetPoint('BOTTOMRIGHT', menu, 'BOTTOMRIGHT', 0, inset.bottom - inset.top)
end

---@param manager table Menu manager proxy
---@param _ownerRegion Frame
---@param menuDescription table Root menu description proxy
local function SkinOpenMenu(manager, _ownerRegion, menuDescription)
    local menu = manager:GetOpenMenu()
    if not menu then return end

    SkinMenuFrame(menu)

    -- Submenus arrive later, and the callback list has no dedup of its own.
    if not skinnedMenuDescriptions[menuDescription] then
        skinnedMenuDescriptions[menuDescription] = true
        menuDescription:AddMenuAcquiredCallback(SkinMenuFrame)
    end
end

---Skin context and dropdown menus, hooks installed once per manager
---@param manager table? Menu manager, defaults to Blizzard's
---@param variants table? Matching MenuVariants table, defaults to Blizzard's
---@param compositor table? Matching CompositorMixin, defaults to Blizzard's
---@param templates table? Matching MenuTemplates, defaults to Blizzard's
function Skinning:HandleMenus(manager, variants, compositor, templates)
    -- Blizzard_Menu may load after us and an addon's fork brings its own set
    manager = manager or (Menu and Menu.GetManager and Menu.GetManager())
    variants = variants or MenuVariants
    compositor = compositor or CompositorMixin
    templates = templates or MenuTemplates
    if not (manager and variants and compositor and templates) or hookedManagers[manager] then return end
    hookedManagers[manager] = true

    hooksecurefunc(manager, 'OpenMenu', SkinOpenMenu)
    hooksecurefunc(manager, 'OpenContextMenu', SkinOpenMenu)
    hooksecurefunc(variants, 'CreateHighlight', UpdateMenuHighlight)
    hooksecurefunc(variants, 'CreateSubmenuArrow', UpdateMenuArrow)
    hooksecurefunc(variants, 'CreateDivider', UpdateMenuDivider)
    hooksecurefunc(variants, 'CreateCheckbox', SkinMenuCheck)
    hooksecurefunc(variants, 'CreateRadio', SkinMenuCheck)
    -- Compositors read their methods through the mixin, so one hook reaches them all
    hooksecurefunc(compositor, 'Detach', HideMenuCheck)
    hooksecurefunc(compositor, 'Clear', HideMenuCheck)
    hooksecurefunc(compositor, 'AttachTemplate', SkinMenuTemplate)
    -- The menu's final initializer runs it after every other one
    hooksecurefunc(templates, 'SetHierarchyEnabled', MatchMenuCheck)
end

Skinning:RegisterSkin(nil, 'Menus', function(S) S:HandleMenus() end)
