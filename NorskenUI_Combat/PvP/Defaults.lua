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

local QueueTimer = NRSKNUI:GetModule('QueueTimer')
QueueTimer.Defaults = {
    Enabled = true,
    Countdown = true,
    CountdownSound = true,
    SafeColor = Theme.success,
    HurryColor = Theme.warning,
    UrgentColor = Theme.error,
    QueuedText = true,
    TitleColor = { 1, 0.58, 0, 1 },
    TextColor = { 1, 1, 1, 1 },
    FontFace = NRSKNUI.GLOBAL_MEDIA,
    FontSize = 16,
    FontOutline = NRSKNUI.GLOBAL_MEDIA,
    FontShadow = {
        Enabled = false,
        Color = { 0, 0, 0, 1 },
        OffsetX = 1,
        OffsetY = -1,
    },
    Strata = 'HIGH',
    anchorFrameType = 'UIPARENT',
    ParentFrame = 'UIParent',
    Position = {
        AnchorFrom = 'TOP',
        AnchorTo = 'TOP',
        XOffset = 0,
        YOffset = -180,
    },
}

local FriendlyClassIcons = NRSKNUI:GetModule('FriendlyClassIcons')
FriendlyClassIcons.Defaults = {
    Enabled = true,
    HealerIcon = true,
    HealersOnly = false,
    SpecIcons = true,
    Shape = 'diamond',
    BorderColorMode = 'class',
    BorderColor = { 0.62, 0.64, 0.67, 1 },
    TargetHighlight = 'animated',
    HighlightColorMode = 'class',
    HealerColorMode = 'custom',
    HealerColor = { 0.22, 1, 0, 1 },
    HighlightColor = { 1, 0.88, 0, 1 },
    Size = 40,
    HealerSize = 50,
    XOffset = 0,
    YOffset = 0,
    HideInWorld = true,
    HideInBattlegrounds = false,
}

local HealerCCSound = NRSKNUI:GetModule('HealerCCSound')
HealerCCSound.Defaults = {
    Enabled = true,
    Sound = '|cffe51039NorskenHealerCC|r',
    Channel = NRSKNUI.SOUND_CHANNELS[1],
    Throttle = 2,
    Categories = {
        stun = true,
        incapacitate = true,
        disorient = true,
        silence = true,
        root = false,
        disarm = false,
        knockback = false,
        taunt = false,
    },
}
