---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class CombatLoggingModule
local CombatLogging = NRSKNUI:GetModule('CombatLogging')
local L = NRSKNUI.Libs.AL
function CombatLogging:UpdateDB() self.db = self.namespace.profile end

local GetInstanceInfo = GetInstanceInfo
local IsArenaSkirmish = IsArenaSkirmish
local hooksecurefunc = hooksecurefunc
local LoggingCombat = LoggingCombat
local debugstack = debugstack
local strmatch = string.match
local format = string.format
local strfind = string.find
local GetTime = GetTime
local max = math.max
local next = next

local GetInstanceForGameMap = C_EncounterJournal.GetInstanceForGameMap
local GetActiveMatchState = C_PvP.GetActiveMatchState
local IsRatedBattleground = C_PvP.IsRatedBattleground
local IsRatedSoloShuffle = C_PvP.IsRatedSoloShuffle
local IsRatedSoloRBG = C_PvP.IsRatedSoloRBG
local IsRatedArena = C_PvP.IsRatedArena
local GetCVarBool = C_CVar.GetCVarBool
local NewTimer = C_Timer.NewTimer
local SetCVar = C_CVar.SetCVar
local After = C_Timer.After

local COMBATLOGDISABLED = COMBATLOGDISABLED
local COMBATLOGENABLED = COMBATLOGENABLED
local MatchState = Enum.PvPMatchState
local DIFFICULTY = DifficultyUtil.ID

-- Seconds after leaving, so a run back in stays in the same log
local STOP_DELAY = 30

local RAID_KEYS = {
    [DIFFICULTY.PrimaryRaidLFR] = 'LFR',
    [DIFFICULTY.PrimaryRaidNormal] = 'Normal',
    [DIFFICULTY.PrimaryRaidHeroic] = 'Heroic',
    [DIFFICULTY.PrimaryRaidMythic] = 'Mythic',
    [DIFFICULTY.RaidMythicFlexible] = 'Mythic',
}

local stopTimer ---@type FunctionContainer?

-- What ended our log early
local hooked = false
local stoppedByHand = false
local stoppedBy ---@type string?

-- Content --

local seasonRaids = {} ---@type table<number, true> journal instance IDs

---@param mapID number
---@return boolean
local function IsOldRaid(mapID)
    if not next(seasonRaids) then
        NRSKNUI:ForEachSeasonInstance(true, function(instanceID)
            seasonRaids[instanceID] = true
        end)
    end

    -- A raid the journal can't place is logged rather than missed
    local instanceID = GetInstanceForGameMap(mapID)
    return instanceID ~= nil and next(seasonRaids) ~= nil and not seasonRaids[instanceID]
end

---@param db NRSKNUI.DBProfile.Miscellaneous.CombatLogging
---@return boolean
local function ShouldLogArena(db)
    if db.RatedArena == db.UnratedArena then
        return db.RatedArena
    end

    -- The game can't tell the two apart before the match has a state
    if GetActiveMatchState() == MatchState.Inactive then return false end

    if IsRatedSoloShuffle() or (IsRatedArena() and not IsArenaSkirmish()) then
        return db.RatedArena
    end
    return db.UnratedArena
end

---@param db NRSKNUI.DBProfile.Miscellaneous.CombatLogging
---@return boolean
local function ShouldLog(db)
    local _, instanceType, difficultyID, _, _, _, _, mapID = GetInstanceInfo()
    if instanceType == 'arena' then
        return ShouldLogArena(db)
    elseif instanceType == 'pvp' then
        if IsRatedSoloRBG() then
            return db.RatedBlitz
        end
        return IsRatedBattleground() and db.RatedBattleground
    end

    -- From the entrance, as a log opened by the key can miss its start line
    if difficultyID == DIFFICULTY.DungeonMythic or difficultyID == DIFFICULTY.DungeonChallenge then
        return db.MythicPlus
    end

    local raidKey = RAID_KEYS[difficultyID]
    if not raidKey or not db.Raids[raidKey] then return false end

    return not (db.SkipOldRaids and IsOldRaid(mapID))
end

-- Logging --

local function CancelStop()
    if stopTimer then
        stopTimer:Cancel()
        stopTimer = nil
    end
end

local function StartLogging()
    local stopper = stoppedBy
    stoppedBy = nil
    if LoggingCombat() then return end

    -- Warcraft Logs needs it on before the log starts
    if CombatLogging.db.AdvancedLogging and not GetCVarBool('advancedCombatLogging') then
        SetCVar('advancedCombatLogging', '1')
    end

    LoggingCombat(true)
    if not LoggingCombat() then return end

    local restarted = NRSKNUI.db.global.CombatLogStarted
    NRSKNUI.db.global.CombatLogStarted = true
    if not CombatLogging.db.ChatMessages then return end

    if restarted then
        NRSKNUI:Print(format(L['%s stopped the combat log, so it was started again.'], stopper or L['Another addon']))
    else
        NRSKNUI:Print(COMBATLOGENABLED)
    end
end

local function StopLogging()
    CancelStop()
    NRSKNUI.db.global.CombatLogStarted = false
    if not LoggingCombat() then return end

    LoggingCombat(false)
    if CombatLogging.db.ChatMessages then
        NRSKNUI:Print(COMBATLOGDISABLED)
    end
end

function CombatLogging:UpdateLogging()
    if ShouldLog(self.db) then
        CancelStop()
        if not stoppedByHand then
            StartLogging()
        end
        return
    end

    stoppedByHand = false
    if NRSKNUI.db.global.CombatLogStarted and not stopTimer then
        stopTimer = NewTimer(STOP_DELAY, StopLogging)
    end
end

-- Stopped by others --

-- Seconds between restarts, so an addon that keeps stopping it can't flood the chat
local RESTART_GAP = 5

local nextRestart = 0

local function RestartLogging()
    if CombatLogging:IsEnabled() then
        nextRestart = GetTime() + RESTART_GAP
        CombatLogging:UpdateLogging()
    end
end

-- Our own calls go to the function cached above, so they never get here
---@param newState boolean?
local function OnLoggingCombat(newState)
    if newState ~= false or not CombatLogging:IsEnabled() then return end
    if not NRSKNUI.db.global.CombatLogStarted then return end

    -- We left and ours was about to end, so a log started from here on isn't ours
    if stopTimer then
        CancelStop()
        NRSKNUI.db.global.CombatLogStarted = false
        return
    end

    local caller = strmatch(debugstack(3), '[Aa][Dd][Dd][Oo][Nn][Ss][/\\]([^/\\]+)[/\\]')
    if not caller or strfind(caller, '^Blizzard_') then
        -- The player typed /combatlog, so it stays off until they leave
        stoppedByHand = true
        NRSKNUI.db.global.CombatLogStarted = false
    else
        stoppedBy = caller
        After(max(0, nextRestart - GetTime()), RestartLogging)
    end
end

-- Settings --

---@param _ NorskenCore.Apply
function CombatLogging:ApplySettings(_)
    if self:IsEnabled() then
        self:UpdateLogging()
    end
end

-- Lifecycle --

function CombatLogging:OnEnable()
    -- The log ended with the last session, so one running from here on isn't ours
    if not LoggingCombat() then
        NRSKNUI.db.global.CombatLogStarted = false
    end

    self:RegisterEvent('PLAYER_ENTERING_WORLD', 'UpdateLogging')
    self:RegisterEvent('PLAYER_DIFFICULTY_CHANGED', 'UpdateLogging')
    self:RegisterEvent('PVP_MATCH_STATE_CHANGED', 'UpdateLogging')

    -- An addon can hold the function from before our hook, so look again at each start
    self:RegisterEvent('CHALLENGE_MODE_START', 'UpdateLogging')
    self:RegisterMessage('NRSKNUI_ENCOUNTER_CHANGED', 'UpdateLogging')
    if not hooked then
        hooked = true
        hooksecurefunc('LoggingCombat', OnLoggingCombat)
    end

    self:UpdateLogging()
end

function CombatLogging:OnDisable()
    stoppedByHand = false
    if NRSKNUI.db.global.CombatLogStarted then
        StopLogging()
    end
end
