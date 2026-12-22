---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class HealerCCSoundModule
local HealerCCSound = NRSKNUI:GetModule('HealerCCSound')
local HEALER_UNIT = NRSKNUI.AuraTriggers.HEALER_UNIT
local DRList = NRSKNUI.Libs.DRL
function HealerCCSound:UpdateDB() self.db = self.namespace.profile end

local IsInInstance = IsInInstance
local ipairs = ipairs
local pairs = pairs
local type = type

-- DRList's retail categories, in the options' order
HealerCCSound.CATEGORIES = { 'stun', 'incapacitate', 'disorient', 'silence', 'root', 'disarm', 'knockback', 'taunt' }

local sounds = NRSKNUI:NewAuraSounds()
local soundEntry = {} ---@type NorskenCore.AuraSoundEntry

-- Sounds --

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
    local db = HealerCCSound.db
    soundEntry.Apply = db
    soundEntry.Throttle = db.Throttle
    for spellID, category in pairs(DRList:GetSpells()) do
        if IsPicked(category, db.Categories) then
            sounds:Set(spellID, HEALER_UNIT, spellID, soundEntry)
        else
            sounds:Remove(spellID)
        end
    end
end

-- Zone --

-- Arena only, the registry follows the healer from there
function HealerCCSound:UpdateZone()
    local _, instanceType = IsInInstance()
    if instanceType == 'arena' then
        AddSounds()
    else
        sounds:Clear()
    end
end

-- Settings --

---@param _ NorskenCore.Apply
function HealerCCSound:ApplySettings(_)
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
    sounds:Clear()
end
