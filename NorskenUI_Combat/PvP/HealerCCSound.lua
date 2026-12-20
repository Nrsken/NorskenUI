---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class HealerCCSoundModule
local HealerCCSound = NRSKNUI:GetModule('HealerCCSound')
local DRList = NRSKNUI.Libs.DRL
function HealerCCSound:UpdateDB() self.db = self.namespace.profile end

local InCombatLockdown = InCombatLockdown
local IsInInstance = IsInInstance
local wipe = table.wipe
local ipairs = ipairs
local pairs = pairs
local type = type

local RemoveAuraSound = C_UnitAuras.RemoveAuraSound
local AddAuraSound = C_UnitAuras.AddAuraSound

local UnitAuraSoundTrigger = Enum.UnitAuraSoundTrigger

-- DRList's retail categories, in the options' order
HealerCCSound.CATEGORIES = { 'stun', 'incapacitate', 'disorient', 'silence', 'root', 'disarm', 'knockback', 'taunt' }

local ROSTER_EVENTS = { 'GROUP_ROSTER_UPDATE', 'PLAYER_ROLES_ASSIGNED' }

local soundIDs = {} ---@type number[]
local soundInfo = {} ---@type UnitAuraSoundInfo
local registeredUnit ---@type string?

-- Sounds --

local function RemoveSounds()
    for _, id in ipairs(soundIDs) do
        RemoveAuraSound(id)
    end
    wipe(soundIDs)
    registeredUnit = nil
end

-- A spell with a shared DR lists every category it counts for
---@param category string|string[]
---@param picked table<string, boolean>
---@return boolean
local function IsPicked(category, picked)
    if type(category) == 'table' then
        for _, shared in ipairs(category) do
            if picked[shared] then return true end
        end
        return false
    end
    return picked[category] == true
end

-- The game plays them itself when a picked CC lands, as the healer's auras can't be read
local function AddSounds()
    if InCombatLockdown() then
        NRSKNUI:RunWhenSafe(AddSounds)
        return
    end

    local unit = NRSKNUI:GetPartyHealer()
    if unit == registeredUnit then return end

    RemoveSounds()
    local db = HealerCCSound.db
    local path = db.Sound ~= 'None' and NRSKNUI:ResolveMediaPath('sound', db.Sound)
    if not unit or not path then return end

    soundInfo.unitToken = unit
    soundInfo.soundFileName = path
    soundInfo.outputChannel = db.Channel
    soundInfo.throttleSeconds = db.Throttle
    for spellID, category in pairs(DRList:GetSpells()) do
        if IsPicked(category, db.Categories) then
            soundInfo.spellID = spellID
            local id = AddAuraSound(UnitAuraSoundTrigger.Added, soundInfo)
            if id then
                soundIDs[#soundIDs + 1] = id
            end
        end
    end
    registeredUnit = unit
end

-- Zone --

-- Arena only, so the roster is watched there alone
function HealerCCSound:UpdateZone()
    local _, instanceType = IsInInstance()
    if instanceType == 'arena' then
        for _, event in ipairs(ROSTER_EVENTS) do
            self:RegisterEvent(event, AddSounds)
        end
        AddSounds()
    else
        for _, event in ipairs(ROSTER_EVENTS) do
            self:UnregisterEvent(event)
        end
        RemoveSounds()
    end
end

-- Settings --

---@param _ NorskenCore.Apply
function HealerCCSound:ApplySettings(_)
    -- The sound, channel, throttle and categories go into each registration
    RemoveSounds()
    if self:IsEnabled() then
        self:UpdateZone()
    end
end

-- Lifecycle --

function HealerCCSound:OnEnable()
    self:RegisterEvent('PLAYER_ENTERING_WORLD', 'UpdateZone')
    self:UpdateZone()
end

function HealerCCSound:OnDisable()
    RemoveSounds()
end
