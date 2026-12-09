---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class ActionBarsModule
local ActionBars = NRSKNUI:GetModule('ActionBars')
---@class BlizzardMessagesModule
local BlizzardMessages = NRSKNUI:GetModule('BlizzardMessages')
local GLOBAL_MEDIA = NRSKNUI.GLOBAL_MEDIA

local pairs = pairs
local type = type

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

-- Blizzard fonts --

---Slug folds into the outline (2026-12), one the level above gives anyway follows it
---@param settings table
function BlizzardMessages:UpgradeFonts(settings)
    -- The old list had no slug, so one here is the new default filled in for a stripped key
    local outline = settings.Outline
    if outline == nil or outline == 'SLUG,OUTLINE' then
        outline = 'OUTLINE'
    end
    if settings.Slug ~= false then
        if outline == 'NONE' or outline == '' then
            outline = 'SLUG'
        elseif outline == 'OUTLINE' then
            outline = 'SLUG,OUTLINE'
        end
    end
    if NRSKNUI:ResolveFlags(outline) == NRSKNUI:ResolveFlags(GLOBAL_MEDIA) then
        outline = GLOBAL_MEDIA
    end
    settings.Outline = outline
    settings.Slug = nil

    -- A stripped special drew the UI font's outline, Global is now the shared one
    local global = NRSKNUI:ResolveFlags(GLOBAL_MEDIA)
    if type(settings.Specials) ~= 'table' then
        settings.Specials = {}
    end
    for key in pairs(self.Defaults.Specials) do
        if key ~= '**' then
            if type(settings.Specials[key]) ~= 'table' then
                settings.Specials[key] = {}
            end
            local spec = settings.Specials[key]
            if spec.Outline == nil or spec.Outline == GLOBAL_MEDIA then
                spec.Outline = outline
            elseif NRSKNUI:ResolveFlags(spec.Outline, false) == global then
                spec.Outline = GLOBAL_MEDIA
            end
        end
    end
end
