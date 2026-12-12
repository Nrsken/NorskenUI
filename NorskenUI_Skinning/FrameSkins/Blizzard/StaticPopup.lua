---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local _G = _G
local gsub = string.gsub
local strlower = strlower
local hooksecurefunc = hooksecurefunc
local ipairs = ipairs

---@param popup Frame
---@param key string
---@return any
local function GetElement(popup, key)
    local element = popup[gsub(key, '^%w', strlower)] or popup[key]
    if element then return element end

    local name = popup:GetName()
    return name and _G[name .. key]
end

---One set of buttons serves every dialog, so the label is re-read rather than read once.
---@param button Button & SkinnedButtonMixin
local function UpdateConfirmButton(button)
    button:NUISetPrimary(button:GetText() == _G.YES)
end

---@param S SkinningModule
---@param popup Frame
local function SkinStaticPopup(S, popup)
    popup:NCStripTextures('Keyed')
    S:CreatePanelBackdrop(popup)

    -- The button count varies per dialog, so walk until one is missing rather than assume four.
    local index = 1
    local button = GetElement(popup, 'Button' .. index)
    while button do
        S:HandleButton(button)

        hooksecurefunc(button, 'SetText', UpdateConfirmButton)
        UpdateConfirmButton(button)

        index = index + 1
        button = GetElement(popup, 'Button' .. index)
    end

    S:HandleButton(GetElement(popup, 'ExtraButton'))
    S:HandleCloseButton(GetElement(popup, 'CloseButton'), popup)
    S:HandleEditBox(GetElement(popup, 'EditBox'))

    local moneyInput = GetElement(popup, 'MoneyInputFrame')
    if moneyInput then
        S:HandleEditBox(moneyInput.gold)
        S:HandleEditBox(moneyInput.silver)
        S:HandleEditBox(moneyInput.copper)
    end

    local itemFrame = GetElement(popup, 'ItemFrame')
    if itemFrame then
        local nameFrame = itemFrame.NameFrame or GetElement(popup, 'ItemFrameNameFrame')
        if nameFrame then nameFrame:NCStripTextures() end

        S:HandleItemButton(itemFrame.Item or itemFrame)
    end
end

-- Party Sync dialogs --

---@param S SkinningModule
---@param dialog table A QuestSessionManager dialog, group invite confirmations too
local function SkinSessionDialog(S, dialog)
    dialog:NCStripTextures('Keyed')
    S:CreatePanelBackdrop(dialog)

    local buttons = dialog.ButtonContainer
    S:HandleButton(buttons.Confirm)
    S:HandleButton(buttons.Decline)

    -- It folds the dialog into the quest log's Party Sync bar
    local minimize = dialog.MinimizeButton
    if minimize then
        minimize:SetNormalTexture(NRSKNUI.ClearTexture)
        minimize:SetPushedTexture(NRSKNUI.ClearTexture)
        minimize:SetDisabledTexture(NRSKNUI.ClearTexture)
        minimize:SetHighlightTexture(NRSKNUI.ClearTexture)
        local size = minimize:GetWidth() * 0.8
        S:CreateArrowTexture(minimize, 'down', size, size, nil, nil, nil, nil, nil, 'edge')
    end
end

Skinning:RegisterSkin(nil, 'StaticPopups', function(S)
    local index = 1
    local popup = _G['StaticPopup' .. index]

    while popup do
        SkinStaticPopup(S, popup)

        index = index + 1
        popup = _G['StaticPopup' .. index]
    end

    for _, dialog in ipairs(_G.QuestSessionManager.SessionManagementDialogs) do
        SkinSessionDialog(S, dialog)
    end
end)
