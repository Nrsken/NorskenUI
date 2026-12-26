---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local ipairs = ipairs
local _G = _G

local CREATE_MACROS = CREATE_MACROS

local PORTRAIT_ICON = 'Interface\\MacroFrame\\MacroFrame-Icon'
local PANE_INSET = 6
local BUTTON_GAP = 4

local BUTTONS = { 'MacroEditButton', 'MacroCancelButton', 'MacroSaveButton', 'MacroDeleteButton', 'MacroNewButton', 'MacroExitButton' }

Skinning:RegisterSkin('Blizzard_MacroUI', 'MacroFrame', function(S)
    local frame = _G.MacroFrame

    -- The default portrait tab would reach over the first tab
    S:HandlePortraitFrame(frame, S.PortraitTabSize.Small, PORTRAIT_ICON)

    -- Blizzard's title is a loose string our header covers, so it moves to the template's
    for _, region in ipairs({ frame:GetRegions() }) do
        if region:IsObjectType('FontString') then
            ---@cast region FontString
            if region:GetText() == CREATE_MACROS then
                region:Hide()
            end
        end
    end
    frame:SetTitle(CREATE_MACROS)

    S:HandleTabRow('MacroFrameTab', nil, true)
    _G.MacroFrameTab2:NCSetPoint('LEFT', _G.MacroFrameTab1, 'RIGHT', -1, 0)

    -- The macro list, its top edge shared with the tabs
    local selector = frame.MacroSelector
    S:HandleSelector(selector)
    local pane = S:CreatePanelBackdrop(selector, 'Transparent')
    ---@cast pane -nil
    pane:ClearAllPoints()
    pane:NCSetPoint('TOPLEFT', frame, 'TOPLEFT', PANE_INSET, -58)
    pane:NCSetPoint('BOTTOMRIGHT', frame, 'TOPRIGHT', -PANE_INSET, -214)

    -- The selected macro and its text
    S:HandleSelectorButton(frame.SelectedMacroButton)
    local textBackground = _G.MacroFrameTextBackground
    textBackground:NCStripTextures('Keyed')
    textBackground:NCSetWidth(frame:GetWidth() - PANE_INSET * 2)
    S:CreatePanelBackdrop(textBackground, 'Transparent')
    S:HandleTrimScrollBar(_G.MacroFrameScrollFrame.ScrollBar)

    for _, name in ipairs(BUTTONS) do
        S:HandleButton(_G[name])
    end
    -- Blizzard's art overlaps the two on the right
    _G.MacroDeleteButton:NCSetPoint('BOTTOMLEFT', frame, 'BOTTOMLEFT', PANE_INSET, PANE_INSET)
    _G.MacroExitButton:NCSetPoint('BOTTOMRIGHT', frame, 'BOTTOMRIGHT', -PANE_INSET, PANE_INSET)
    _G.MacroNewButton:ClearAllPoints()
    _G.MacroNewButton:NCSetPoint('RIGHT', _G.MacroExitButton, 'LEFT', -BUTTON_GAP, 0)

    local popup = _G.MacroPopupFrame
    S:HandleIconSelector(popup)
    popup:NCSetPoint('TOPLEFT', frame, 'TOPRIGHT', BUTTON_GAP, 0)
end)
