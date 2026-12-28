---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local hooksecurefunc = hooksecurefunc
local ipairs = ipairs
local _G = _G

-- The frame keeps 48px above the first button, so this drops the title text into the middle of it.
local HEADER_OFFSET = -4
-- NorskenUI's and the one NorskenManager lays over AddOns
local OWN_BUTTONS = { 'NRSKNUI_GameMenuButton', 'NorskenManager_GameMenuButton' }

---@param button Button & SkinnedButtonMixin
local function RehookHoverState(button)
    button:HookScript('OnEnter', button.NUIOnEnter)
    button:HookScript('OnLeave', button.NUIOnLeave)
    button:NUIUpdateState()
end

---InitButtons runs on every open, and AddButton's SetScript('OnEnter'/'OnLeave') discards the whole
---script chain, so an already-skinned button has lost its hover hooks by the time this runs.
---@param menu NUIGameMenuFrame
local function SkinMenuButtons(menu)
    if not menu.buttonPool then return end

    for button in menu.buttonPool:EnumerateActive() do
        if button.NUISkinned then
            RehookHoverState(button)
        else
            Skinning:HandleButton(button)
        end
    end

    for _, name in ipairs(OWN_BUTTONS) do
        local own = _G[name]
        if own and not own.NUISkinned then
            Skinning:HandleButton(own)
        end
    end
end

Skinning:RegisterSkin('Blizzard_GameMenu', 'GameMenu', function(S)
    ---@type NUIGameMenuFrame
    local menu = _G.GameMenuFrame

    menu:NCStripTextures('Keyed')
    S:CreatePanelBackdrop(menu)

    local header = menu.Header
    if header then
        header:NCStripTextures()
        header:ClearAllPoints()
        header:NCSetPoint('TOP', menu, 'TOP', 0, HEADER_OFFSET)
    end

    hooksecurefunc(menu, 'InitButtons', SkinMenuButtons)
    SkinMenuButtons(menu)
end)
