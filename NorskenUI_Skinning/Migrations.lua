---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class ActionBarsModule
local ActionBars = NRSKNUI:GetModule('ActionBars')

local pairs = pairs

---@param settings table the bars' settings, as one profile saved them
local function UpgradeSettings(settings)
    -- Out of range tints the icon now, the overlay color has no use (2026-11)
    settings.RangeOverlayColor = nil

    -- One AnchorPoint stood for both the bar's point and the screen's (2026-11)
    -- A save only holds the bars someone changed
    if not settings.Bars then return end

    for _, bar in pairs(settings.Bars) do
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
function ActionBars:UpgradeSavedProfiles(db)
    for _, profile in pairs(db.profiles) do
        local skinning = profile.Skinning
        if skinning and skinning.ActionBars then
            UpgradeSettings(skinning.ActionBars)
        end
    end

    local namespaces = db.sv.namespaces
    if not namespaces then return end

    -- Inside Skinning's namespace before the bars had their own, role sets included
    local skinning = namespaces.Skinning
    if skinning and skinning.profiles then
        for _, data in pairs(skinning.profiles) do
            if data.ActionBars then
                UpgradeSettings(data.ActionBars)
            end
        end
    end

    local own = namespaces.ActionBars
    if own and own.profiles then
        for _, data in pairs(own.profiles) do
            UpgradeSettings(data)
        end
    end
end
