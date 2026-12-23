---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class ActionBarsModule
local ActionBars = NRSKNUI:GetModule('ActionBars')
---@class BlizzardMessagesModule
local BlizzardMessages = NRSKNUI:GetModule('BlizzardMessages')
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')
local GLOBAL_MEDIA = NRSKNUI.GLOBAL_MEDIA

local ipairs = ipairs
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

-- Blizzard Hide --

local TWEAKS_HIDES = { 'HideTalkingHead', 'HideBossBanner' }

---@param skinning table
---@param key string
local function KeepShown(skinning, key)
    skinning.BlizzardHide = skinning.BlizzardHide or {}
    skinning.BlizzardHide[key] = false
end

-- Mouseover faded the bag bar by default, so it stays hidden unless turned off there
---@param skinning table Skinning's settings in one save
local function UpgradeMouseover(skinning)
    local mouseover = skinning.BlizzardMouseover
    if not mouseover then return end

    local elements = mouseover.mouseoverElements
    local bags = elements and elements.Bags
    if mouseover.Enabled == false or bags and bags.Enabled == false then
        KeepShown(skinning, 'HideBags')
    end
    skinning.BlizzardMouseover = nil
end

---Blizzard Mouseover and the hides in Tweaks became Blizzard Hide (2026-12)
---@param db NRSKNUI.DBObject
function Skinning:UpgradeSavedProfiles(db)
    -- An import still holds Skinning at its old path, Tweaks moves on the next load
    for _, profile in pairs(db.profiles) do
        if profile.Skinning then
            UpgradeMouseover(profile.Skinning)
        end
    end

    local namespaces = db.sv.namespaces
    if not namespaces then return end

    local skinning = namespaces.Skinning or {}
    namespaces.Skinning = skinning
    skinning.profiles = skinning.profiles or {}
    for _, data in pairs(skinning.profiles) do
        UpgradeMouseover(data)
    end

    -- A save only holds what differs from the defaults, so only a hide someone turned off moves
    -- Role sets are profiles of both namespaces, under the same names
    local tweaks = namespaces.Tweaks
    if not tweaks or not tweaks.profiles then return end

    for name, data in pairs(tweaks.profiles) do
        for _, key in ipairs(TWEAKS_HIDES) do
            if data[key] == false then
                skinning.profiles[name] = skinning.profiles[name] or {}
                KeepShown(skinning.profiles[name], key)
            end
            data[key] = nil
        end
    end
end
