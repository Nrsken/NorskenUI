---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class MissingBuffsModule
local MissingBuffs = NRSKNUI:GetModule('MissingBuffs')

local pairs = pairs

---Each buff's flat Glow keys into its own Glow table (2026-11)
---@param db NRSKNUI.DBObject
function MissingBuffs:UpgradeSavedProfiles(db)
    NRSKNUI:UpgradeEachSave(db, self, function(settings)
        -- A save only holds the buffs someone changed
        if not settings.Buffs then return end

        for _, buff in pairs(settings.Buffs) do
            buff.Glow = NRSKNUI:UpgradeFlatGlow(buff, buff.Glow)
        end
    end)
end
