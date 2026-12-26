---@class NorskenUI
local NRSKNUI = _G.NorskenUI

local MiscVars = NRSKNUI:GetModule('MiscVars')
MiscVars.dbKey = 'Miscellaneous.MiscVars'
MiscVars.Defaults = {
    Enabled = true,

    -- Spell Queue Window per position (these are the only persisted values)
    SpellQueueWindowMelee = nil,
    SpellQueueWindowRanged = nil,
}

local CombatLogging = NRSKNUI:GetModule('CombatLogging')
CombatLogging.dbKey = 'Miscellaneous.CombatLogging'
CombatLogging.Defaults = {
    Enabled = false,
    Raids = {
        LFR = false,
        Normal = true,
        Heroic = true,
        Mythic = true,
    },
    SkipOldRaids = true,
    MythicPlus = true,
    RatedArena = true,
    UnratedArena = true,
    RatedBattleground = true,
    RatedBlitz = true,
    ChatMessages = true,
    AdvancedLogging = true,
}

local CooldownStrings = NRSKNUI:GetModule('CooldownStrings')
CooldownStrings.dbKey = 'Miscellaneous.CooldownStrings'
CooldownStrings.Defaults = {
    Enabled = true,
    Profiles = {},
}
