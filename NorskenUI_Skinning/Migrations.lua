---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class ActionBarsModule
local ACB = NRSKNUI:GetModule('ActionBars')

local pairs = pairs

-- One AnchorPoint stood for both the bar's point and the screen's (2026-11)
---@param bars table? a save only holds the bars someone changed
local function UpgradeBarPoints(bars)
    if not bars then return end

    for _, bar in pairs(bars) do
        local position = bar.Position
        local point = position and position.AnchorPoint
        if point then
            position.AnchorFrom = point
            position.AnchorTo = point
            position.AnchorPoint = nil
        end
    end
end

---Old layouts, fixed wherever the bars' settings have sat, before the namespace takes them
---@param db NRSKNUI.DBObject
function ACB:UpgradeSavedProfiles(db)
    for _, profile in pairs(db.profiles) do
        local skinning = profile.Skinning
        if skinning and skinning.ActionBars then
            UpgradeBarPoints(skinning.ActionBars.Bars)
        end
    end

    local namespaces = db.sv.namespaces
    if not namespaces then return end

    -- Inside Skinning's namespace before the bars had their own, role sets included
    local skinning = namespaces.Skinning
    if skinning and skinning.profiles then
        for _, data in pairs(skinning.profiles) do
            if data.ActionBars then
                UpgradeBarPoints(data.ActionBars.Bars)
            end
        end
    end

    local own = namespaces.ActionBars
    if own and own.profiles then
        for _, data in pairs(own.profiles) do
            UpgradeBarPoints(data.Bars)
        end
    end
end
