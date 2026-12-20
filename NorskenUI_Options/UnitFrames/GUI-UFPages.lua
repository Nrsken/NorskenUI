---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_UnitFrames') then return end
---@class UnitFramesModule
local UF = NRSKNUI:GetModule('UnitFrames')
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI

local ipairs = ipairs
local type = type

-- Mini sidebar, in order. Power, Castbar and Group drop out for the units that never have them.
local SECTIONS = {
    { key = 'frame',          text = L['Frame'] },
    { key = 'group',          text = L['Group'] },
    { key = 'health',         text = L['Health'] },
    { key = 'power',          text = L['Power'] },
    { key = 'castbar',        text = L['Castbar'] },
    { key = 'arenaspec',      text = L['Spec'], units = { arena = true } },
    { key = 'arenatrinket',   text = L['Trinket'], units = { arena = true, arenaParty = true } },
    { key = 'arenadr',        text = L['Diminishing Returns'], units = { arena = true } },
    { key = 'tags',           text = L['Tags'] },
    { key = 'dispel',         text = L['Dispel'] },
    { key = 'indicators',     text = L['Status Icons'] },
    { key = 'aurabuffs',      text = L['Aura Buffs'] },
    { key = 'auradebuffs',    text = L['Aura Debuffs'] },
    { key = 'auradefensives', text = L['Aura Defensives'] },
    { key = 'auraindicators', text = L['Aura Indicators'] },
}

-- Only these sections answer a right-click in the mini sidebar.
local SECTION_MENUS = {
    auraindicators = UF.GUIAuraIndicatorContext,
}

-- Only these sections carry a sub-tab strip.
local SECTION_TABS = {
    tags = UF.GUITagTabs,
    indicators = UF.GUIIndicatorTabs,
    aurabuffs = UF.GUIAuras.tabs,
    auradebuffs = UF.GUIAuras.tabs,
    auradefensives = UF.GUIAuras.tabs,
    auraindicators = UF.GUIAuraIndicatorTabs,
}

---@param unit string
---@return table items
local function SectionItems(unit)
    local isGroup = UF.GroupConfigs[unit]
    -- Captioned with the unit, like the Missing Buffs sections, so the list says whose frame it edits.
    local items = { { type = 'label', key = 'unit', text = UF.UnitLabels[unit] or unit } }
    for _, section in ipairs(SECTIONS) do
        local skip = UF.NoPower[unit] and (section.key == 'power' or section.key == 'castbar')
        -- Group units are deliberately castbar-free, and only they have a header to configure.
        skip = skip or (isGroup and section.key == 'castbar') or (not isGroup and section.key == 'group')
        -- Defensives only exist on party and raid frames
        skip = skip or (not isGroup and section.key == 'auradefensives')
        skip = skip or (section.units and not section.units[unit])

        if not skip then
            items[#items + 1] = { key = section.key, text = section.text }
        end
    end
    return items
end

-- Search terms and their associated section
---@param unit string
local function SearchTerms(unit)
    local terms = {
        { text = L['Frame'],             itemKey = 'frame' },
        { text = L['Width'],             itemKey = 'frame' },
        { text = L['Height'],            itemKey = 'frame' },
        { text = L['Boss Frames'],       itemKey = 'frame' },
        { text = L['Spacing'],           itemKey = 'frame' },
        { text = L['Growth Direction'],  itemKey = 'frame' },
        { text = L['Health'],            itemKey = 'health' },
        { text = L['Inverse Fill'],      itemKey = 'health' },
        { text = L['Heal Absorb'],       itemKey = 'health' },
        { text = L['Damage Absorb'],     itemKey = 'health' },
        { text = L['Use Global Colors'], itemKey = 'health' },
        { text = L['Power'],             itemKey = 'power' },
        { text = L['Enable Power Bar'],  itemKey = 'power' },
        { text = L['Castbar'],           itemKey = 'castbar' },
        { text = L['Enable Castbar'],    itemKey = 'castbar' },
        { text = L['Safe Zone'],         itemKey = 'castbar' },
        { text = L['Tags'],              itemKey = 'tags' },
        { text = L['Tag Text'],          itemKey = 'tags' },
        { text = L['Insert Tag'],        itemKey = 'tags' },
        { text = L['Bound To'],          itemKey = 'tags' },
        { text = L['Status Icons'],      itemKey = 'indicators' },
    }

    -- Each indicator is its own tab, so name them all and land on the right one.
    for _, name in ipairs(UF.GUIIndicatorNames()) do
        terms[#terms + 1] = { text = name.text, itemKey = 'indicators', tabId = name.key }
    end

    -- The aura terms apply to both displays
    terms[#terms + 1] = { text = L['Aura Buffs'], itemKey = 'aurabuffs' }
    terms[#terms + 1] = { text = L['Aura Debuffs'], itemKey = 'auradebuffs' }
    terms[#terms + 1] = { text = L['Aura Defensives'], itemKey = 'auradefensives' }
    terms[#terms + 1] = { text = L['Aura Indicators'], itemKey = 'auraindicators' }
    terms[#terms + 1] = { text = L['Dispel'], itemKey = 'dispel' }
    terms[#terms + 1] = { text = L['Dispel Highlight'], itemKey = 'dispel' }
    for _, term in ipairs(UF.GUIAuras.search) do
        terms[#terms + 1] = { text = term, itemKey = 'aurabuffs' }
    end

    for _, term in ipairs(UF.GUIGroupSearch) do
        terms[#terms + 1] = { text = term, itemKey = 'group' }
    end

    for _, section in ipairs(SECTIONS) do
        if section.units and section.units[unit] then
            terms[#terms + 1] = { text = section.text, itemKey = section.key }
        end
    end

    return terms
end

---@param unit string
---@return string
function UF.GUIPageID(unit)
    return 'unitFrames_' .. unit
end

do
    for _, unit in ipairs(UF.Units) do
        GUI:RegisterPage(UF.GUIPageID(unit), {
            mode = 'tabs',
            noHarvest = true,
            search = SearchTerms(unit),
            sidebar = {
                items = SectionItems(unit),
                default = 'frame',
                onContextMenu = function(sectionKey)
                    local menu = SECTION_MENUS[sectionKey]
                    if menu then menu(unit) end
                end,
            },
            tabs = function(sectionKey)
                local tabs = SECTION_TABS[sectionKey]
                if type(tabs) == 'function' then return tabs(unit) end
                return tabs or {}
            end,
            build = function(page, tabId, sectionKey)
                if not sectionKey then return end

                local db = UF.db
                local uDB = db.Units[unit]

                UF:PreviewAuraIndicator(unit, sectionKey == 'auraindicators' and tonumber(tabId) or nil)
                UF:PreviewIndicator(unit, sectionKey == 'indicators' and tabId or nil)

                local auraDef = UF.GUIAuraSections[sectionKey]
                UF:PreviewElement('Auras', unit, auraDef ~= nil)
                UF:PreviewElement('Dispel', unit, sectionKey == 'dispel')

                if auraDef then
                    -- The aura sections own their SetEnabled chain, which gates on the display too.
                    UF.GUIAuras.Build(page, auraDef, tabId, unit)
                    return
                end

                local builder = UF.GUISections[sectionKey]
                if not builder then return end

                page:SetEnabled(function() return db.Enabled and not NRSKNUI.UFBlocked end)
                page:SetCondition('unitOn', function() return uDB.Enabled end)

                builder(page, uDB, unit, tabId)
            end,
        })
    end
end
