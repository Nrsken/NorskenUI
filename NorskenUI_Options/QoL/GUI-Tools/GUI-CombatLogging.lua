---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_QoL') then return end
local Apply = NRSKNUI.Enum.Apply
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI

local PLAYER_DIFFICULTY_MYTHIC_PLUS = PLAYER_DIFFICULTY_MYTHIC_PLUS
local ADVANCED_COMBAT_LOGGING = ADVANCED_COMBAT_LOGGING
local PLAYER_DIFFICULTY1 = PLAYER_DIFFICULTY1
local PLAYER_DIFFICULTY2 = PLAYER_DIFFICULTY2
local PLAYER_DIFFICULTY3 = PLAYER_DIFFICULTY3
local PLAYER_DIFFICULTY6 = PLAYER_DIFFICULTY6

local RAID_DIFFICULTIES = {
    { key = 'LFR',    label = PLAYER_DIFFICULTY3 },
    { key = 'Normal', label = PLAYER_DIFFICULTY1 },
    { key = 'Heroic', label = PLAYER_DIFFICULTY2 },
    { key = 'Mythic', label = PLAYER_DIFFICULTY6 },
}

local SKIP_OLD_RAIDS = {
    {
        key = 'SkipOldRaids',
        label = L['Skip Old Raids'],
        tooltip = L["Only this season's raids are logged."],
        conditions = { 'anyRaid' },
    },
}

local DUNGEON_CONTENT = {
    {
        key = 'MythicPlus',
        label = PLAYER_DIFFICULTY_MYTHIC_PLUS,
        tooltip = L['Starts as you enter a Mythic dungeon, so runs without a key are logged too.'],
    },
}

local PVP_CONTENT = {
    { key = 'RatedArena',        label = L['Rated Arena'],         tooltip = L['2v2, 3v3 and Solo Shuffle.'] },
    { key = 'UnratedArena',      label = L['Unrated Arena'],       tooltip = L['Skirmishes and war games.'] },
    { key = 'RatedBattleground', label = L['Rated Battlegrounds'] },
    { key = 'RatedBlitz',        label = L['Rated Blitz'] },
}

local OPTIONS = {
    {
        key = 'ChatMessages',
        label = L['Chat Messages'],
        tooltip = L['Says in chat when a log starts or stops, or when another addon stopped it.'],
    },
    {
        key = 'AdvancedLogging',
        label = ADVANCED_COMBAT_LOGGING,
        tooltip = L["Turns on the game's own setting when a log starts, as Warcraft Logs needs it."],
    },
}

local function Update()
    NRSKNUI.CombatLogging:ApplySettings(Apply.Visibility)
end

GUI:RegisterPage('combatLogging', {
    mode = 'clean',
    search = {},
    build = function(page)
        local db = NRSKNUI.CombatLogging.db
        if not db then return end

        local raids = db.Raids
        page:SetEnabled(function() return db.Enabled end)
        page:SetCondition('anyRaid', function()
            return raids.LFR or raids.Normal or raids.Heroic or raids.Mythic
        end)

        -- Card 1: Raids
        local raidCard = page:Card(L['Raids'], 'all')
        raidCard:SettingRows(raids, RAID_DIFFICULTIES, Update)
        raidCard:SettingRows(db, SKIP_OLD_RAIDS, Update)

        -- Card 2: Dungeons
        page:Card(L['Dungeons'], 'all'):SettingRows(db, DUNGEON_CONTENT, Update)

        -- Card 3: PvP
        page:Card(L['PvP'], 'all'):SettingRows(db, PVP_CONTENT, Update)

        -- Card 4: Options
        page:Card(L['Options'], 'all'):SettingRows(db, OPTIONS)
    end,
})
