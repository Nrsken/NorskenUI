---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_QoL') then return end
---@class MiscVarsModule
local MiscVars = NRSKNUI:GetModule('MiscVars')
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI

local setmetatable = setmetatable
local ipairs = ipairs

-- Reads and sets the game's own value, so setting rows take it as they take a db
local CVARS = setmetatable({}, {
    __index = function(_, key) return MiscVars:GetCVar(key) end,
    __newindex = function(_, key, value) MiscVars:SetCVar(key, value) end,
})

local SPELL_QUEUE = setmetatable({}, {
    __index = function(_, key) return MiscVars:GetSQW(key) end,
    __newindex = function(_, key, value) MiscVars:SetSQW(key, value) end,
})

local function GetDefs(category)
    local defs = {}
    for _, def in ipairs(MiscVars.DEFS) do
        if def.category == category then
            defs[#defs + 1] = def
        end
    end
    return defs
end

---@return KajiGUISetting
local function CVarSetting(def)
    return {
        key = def.key,
        label = def.label,
        tooltip = def.description,
        default = def.default,
        slider = def.type == 'number' and def or nil,
    }
end

local function AddCVars(card, defs, onChange)
    local settings = {}
    for i, def in ipairs(defs) do
        settings[i] = CVarSetting(def)
    end
    card:SettingRows(CVARS, settings, onChange)
end

-- Sections --

local Sections = {}

function Sections.general(page)
    AddCVars(page:Card(L['General']), GetDefs())
end

function Sections.sqwCvars(page)
    local card = page:Card(L['Spell Queue Window'])
    local position = NRSKNUI.MySpec and NRSKNUI.MySpec.position

    local settings = {}
    for i, def in ipairs(MiscVars.SQW_DEFS) do
        local active = position == def.position
        settings[i] = CVarSetting(def)
        settings[i].label = def.label .. ' ' .. (active and '|cff00ff00' .. L['(Active)'] .. '|r' or '|cffaaaaaa' .. L['(Inactive)'] .. '|r')
    end
    card:SettingRows(SPELL_QUEUE, settings)
    card:Separator()

    local infoHeight = 70
    local infoRow = card:Row(infoHeight, 0)
    infoRow:Text(GUI:AccentText(L['Learn More']), {
        width = 0.65,
        text =
        L["The spell queue window determines how early you can\nqueue your next ability before your current cast finishes.\nVisit |cff8788EEXerwo|r's maxroll guide for more information."],
        height = infoHeight,
        autoHeight = true,
        bgMode = 'hide',
    })
    infoRow:Button(L['Open Guide'], {
        width = 0.35,
        height = 36,
        callback = function()
            GUI:CopyDialog(
                L['Spell Queue Window Guide'],
                'https://maxroll.gg/wow/resources/spell-queue-window',
                L['Copy to clipboard by pressing CTRL + C']
            )
        end,
    })
end

function Sections.combatTextCvars(page)
    AddCVars(page:Card(L['Combat Text']), GetDefs('combatTexts'))
end

function Sections.devCvars(page)
    local defs = GetDefs('dev')

    page:Card(L['Addon Restrictions']):Rebuild(function(card)
        local all = { On = true }
        for _, def in ipairs(defs) do
            if not CVARS[def.key] then
                all.On = false
                break
            end
        end

        -- Rebuilt on each change, as the first toggle and the rest follow each other
        local function Refresh() card:Rebuild() end

        card:SettingRows(all, {
            { key = 'On', label = L['All Dev CVars'], tooltip = L['Turn every dev CVar on or off at once.'] },
        }, function()
            for _, def in ipairs(defs) do
                CVARS[def.key] = all.On
            end
            Refresh()
        end)
        AddCVars(card, defs, Refresh)
    end)
end

GUI:RegisterPage('miscVars', {
    mode = 'clean',
    search = {},
    sidebar = {
        items = {
            { type = 'label',          key = 'generalSection',         text = L['General CVars'] },
            { key = 'general',         text = L['General'] },
            { key = 'combatTextCvars', text = L['Combat Text'] },
            { key = 'sqwCvars',        text = L['Spell Queue Window'] },
            { type = 'label',          key = 'devSection',             text = L['Dev CVars'] },
            { key = 'devCvars',        text = L['Addon Restrictions'] },
        },
    },
    build = function(page, _, itemKey)
        local db = NRSKNUI.MiscVars.db
        if not db then return end

        page:SetEnabled(function() return db.Enabled end)
        Sections[itemKey](page)
    end,
})
