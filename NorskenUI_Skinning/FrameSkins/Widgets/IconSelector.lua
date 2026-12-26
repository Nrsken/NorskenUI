---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local hooksecurefunc = hooksecurefunc

---Skin one icon of a grid, the picker's chosen one has no SelectedTexture
---@param button NUISelectorButton
function Skinning:HandleSelectorButton(button)
    if button.NUISkinned then return end
    button.NUISkinned = true

    local icon = button.Icon
    icon.ncNoStrip = true
    button:NCStripTextures()
    self:HandleIcon(icon, true, nil, true)
    self:AddHighlight(button, icon)

    -- Blizzard shows and hides it with the selection, only its look is ours
    local selected = button.SelectedTexture
    if selected then
        selected:SetBlendMode('BLEND')
        -- Over the icon and under a macro's name
        selected:SetDrawLayer('ARTWORK', 1)
        selected:SetAllPoints(icon)
        self:HandleAccentFill(selected, self.SELECTED_FILL_ALPHA)
    end
end

local function SkinSelectorButton(button)
    Skinning:HandleSelectorButton(button)
end

---Skin a ScrollBoxSelectorTemplate, a grid of icons to pick from
---@param selector ScrollBoxSelectorTemplate
function Skinning:HandleSelector(selector)
    self:HandleTrimScrollBar(selector.ScrollBar)

    -- The list has no view before Blizzard's Init, which its first show runs
    if selector.initialized then
        self:HookScrollBoxChildren(selector.ScrollBox, SkinSelectorButton)
    else
        hooksecurefunc(selector, 'Init', function()
            self:HookScrollBoxChildren(selector.ScrollBox, SkinSelectorButton)
        end)
    end
end

---Skin an IconSelectorPopupFrameTemplate, Blizzard's window for a name and an icon
---@param popup IconSelectorPopupFrameTemplate
function Skinning:HandleIconSelector(popup)
    if popup.NUISkinned then return end
    popup.NUISkinned = true

    popup:NCStripTextures('Keyed')
    self:CreatePanelBackdrop(popup)

    local borderBox = popup.BorderBox
    borderBox:NCStripTextures('Keyed')
    self:HandleEditBox(borderBox.IconSelectorEditBox)
    self:HandleDropdownButton(borderBox.IconTypeDropdown)
    self:HandleSelectorButton(borderBox.SelectedIconArea.SelectedIconButton)
    self:HandleButton(borderBox.OkayButton)
    self:HandleButton(borderBox.CancelButton)
    self:HandleSelector(popup.IconSelector)
end
