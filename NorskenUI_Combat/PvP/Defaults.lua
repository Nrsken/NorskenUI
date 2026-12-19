---@class NorskenUI
local NRSKNUI = _G.NorskenUI

local TitleProgress = NRSKNUI:GetModule('TitleProgress')
local Theme = NRSKNUI.Theme
TitleProgress.Defaults = {
    Enabled = true,
    Gladiator = true,
    Legend = true,
    Strategist = true,
    CannotProgressColor = Theme.error,
    ProgressingColor = Theme.warning,
    CompletedColor = Theme.success,
}
