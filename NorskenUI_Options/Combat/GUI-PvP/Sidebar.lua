---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_Combat') then return end
---@class GUIFrame
local GUIFrame = NRSKNUI.GUIFrame
local L = NRSKNUI.Libs.AL

GUIFrame:AddSidebarEntry({
    id = 'pvp_section',
    order = 155,
    type = 'header',
    text = L['PvP'],
    defaultExpanded = false,
    items = {
        { id = 'titleProgress', text = L['Title Progress'], module = 'TitleProgress' },
        { id = 'queueTimer', text = L['Queue Timer'], module = 'QueueTimer' },
        { id = 'friendlyClassIcons', text = L['Friendly Class Icons'], module = 'FriendlyClassIcons' },
        { id = 'healerCCSound', text = L['Healer CC Sound'], module = 'HealerCCSound' },
    }
})
