---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')
local ItemButtonMixin = Skinning.ItemButtonMixin
local DividerMixin = Skinning.DividerMixin
local ButtonStyle = NRSKNUI.Enum.ButtonStyle

local hooksecurefunc = hooksecurefunc
local setmetatable = setmetatable
local CreateFrame = CreateFrame
local LibStub = LibStub
local ipairs = ipairs
local pairs = pairs
local Mixin = Mixin
local _G = _G

local IsAddOnLoaded = C_AddOns.IsAddOnLoaded

local ADDON_NAME = 'Baganator'
-- Baganator's own skin we draw over, its others are full skins of their own
local BASE_SKIN = 'blizzard'

local masqueSkinning = false

-- Item slots --

-- Each art frame with the button it covers
local artFrames = setmetatable({}, { __mode = 'k' })

---@param art Frame
---@param button Button
local function SnapArtFrame(art, button)
    art:NCSetSize(button:GetWidth(), button:GetHeight())
    art:NCSetGridPoint('TOPLEFT', button)
end

local function SnapArtFrames()
    for art, button in pairs(artFrames) do
        if art:IsVisible() then
            SnapArtFrame(art, button)
        end
    end
end

-- Hung off a secure slot, so the art frame can't move in combat
local function QueueSnap()
    NRSKNUI:RunWhenSafe(SnapArtFrames)
end

---@param button BaganatorItemButton
local function SkinItemButton(button)
    if masqueSkinning or button.NUISkinned then return end
    button.NUISkinned = true

    -- Baganator's rows sit between pixels, so the art goes on a frame snapped to the grid
    local art = CreateFrame('Frame', nil, button)
    artFrames[art] = button
    NRSKNUI:RunWhenSafe(function()
        SnapArtFrame(art, button)
    end)

    ---@cast button BaganatorItemButton & SkinnedItemButtonMixin
    Mixin(button, ItemButtonMixin)
    button.NUIArtFrame = art
    button:NUIPrepareIcon()
    button:GetNormalTexture():SetAlpha(0)
    button:NCStyleButton(ButtonStyle.Overlay)

    -- Baganator's slot art becomes our fill, so its Hide Icon Backgrounds option still works
    local slotBg = button.SlotBackground
    slotBg:ClearAllPoints()
    slotBg:SetAllPoints(art)
    button.NUISlotBg = slotBg
    hooksecurefunc(button, 'SetItemButtonTexture', ItemButtonMixin.NUIZoomIcon)

    art:NCAddBorders()
    button:NUIUpdateSkinColors()

    -- The search dimming goes on the art frame, so it covers our edges too
    for _, overlay in ipairs({ button.searchOverlay, button.ItemContextOverlay }) do
        overlay:SetParent(art)
        overlay:NCDisablePixelSnap()
        overlay:ClearAllPoints()
        overlay:SetAllPoints(art)
    end

    Skinning:RegisterSkinned(button)
    Skinning:HandleIconBorder(button.IconBorder, button)
end

-- Other regions --

---@param tab BaganatorSideTab
local function SkinSideTab(tab)
    if tab.NUISkinned then return end
    tab.NUISkinned = true

    tab.Background:NCStripTextures('ClearHide')
    tab:GetHighlightTexture():NCStripTextures('ClearHide')
    Skinning:HandleIcon(tab.Icon, true)
    Skinning:AddHighlight(tab, tab.Icon)
end

---@param frame Frame
local function SkinPanel(frame)
    frame:NCStripTextures('Keyed')
    Skinning:CreatePanelBackdrop(frame)
end

---@param divider Texture
local function SkinDivider(divider)
    ---@cast divider Texture & SkinnedDividerMixin
    Mixin(divider, DividerMixin)
    divider:SetColorTexture(1, 1, 1, 1)
    divider:NCSetHeight(1)
    divider:NUIUpdateSkinColors()
    Skinning:RegisterSkinned(divider)
end

-- Each regionType Baganator hands its listener, CornerWidget is left to its plugin
local SKINS = {
    -- Baganator hides the portrait on every window, so no header tab
    ButtonFrame = function(frame)
        Skinning:HandlePortraitFrame(frame, false)
        frame:HookScript('OnDragStop', QueueSnap)
    end,
    Button = function(button)
        Skinning:HandleButton(button)
    end,
    IconButton = function(button)
        Skinning:HandleButton(button, nil, nil, true)
    end,
    ItemButton = SkinItemButton,
    SearchBox = function(editBox)
        Skinning:HandleEditBox(editBox)
    end,
    EditBox = function(editBox)
        Skinning:HandleEditBox(editBox)
    end,
    CheckBox = function(check)
        Skinning:HandleCheckBox(check)
    end,
    Dropdown = function(dropdown)
        Skinning:HandleDropdownButton(dropdown)
    end,
    Slider = function(holder)
        Skinning:HandleSlider(holder.Slider)
    end,
    TrimScrollBar = function(scrollBar)
        Skinning:HandleTrimScrollBar(scrollBar)
    end,
    TabButton = function(tab)
        Skinning:HandleTab(tab)
    end,
    TopTabButton = function(tab)
        Skinning:HandleTab(tab)
    end,
    SideTabButton = SkinSideTab,
    InsetFrame = function(frame)
        frame:NCStripTextures('Keyed')
    end,
    Dialog = SkinPanel,
    Divider = SkinDivider,
}

---@return boolean
local function IsMasqueSkinning()
    if not IsAddOnLoaded('Masque') then return false end

    local group = LibStub('Masque'):Group(ADDON_NAME, 'Bag')
    return not group.db.Disabled
end

Skinning:RegisterSkin(ADDON_NAME, ADDON_NAME, function()
    local api = _G.Baganator.API.Skins
    masqueSkinning = IsMasqueSkinning()

    ---@param details BaganatorSkinDetails
    local function SkinDetails(details)
        if api.GetCurrentSkin() ~= BASE_SKIN then return end

        local skin = SKINS[details.regionType]
        if not skin then return end

        skin(details.region)
    end

    -- Baganator builds its frames on login too, so catch the ones made before we listened
    api.RegisterListener(SkinDetails)
    for _, details in ipairs(api.GetAllFrames()) do
        SkinDetails(details)
    end

    -- A layout or a dragged window moves the slots, which leaves their art off the grid
    _G.Baganator.CallbackRegistry:RegisterCallback('ViewComplete', QueueSnap)
end)
