---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class FocusCastbarModule
local FocusCastbar = NRSKNUI:GetModule('FocusCastbar')

---The Important Spell Glow's keys lose their Glow prefix (2026-11)
---@param db NRSKNUI.DBObject
function FocusCastbar:UpgradeSavedProfiles(db)
    NRSKNUI:UpgradeEachSave(db, self, function(settings)
        local glow = settings.ImportantGlow
        if glow then
            NRSKNUI:UpgradeFlatGlow(glow, glow)
        end
    end)
end
