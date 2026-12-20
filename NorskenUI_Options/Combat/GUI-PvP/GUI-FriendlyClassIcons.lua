---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_Combat') then return end
local Apply = NRSKNUI.Enum.Apply
local Theme = NRSKNUI.Theme
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI
local rowHL = Theme.rowHeightLast
local rowH = Theme.rowHeight

local SHAPES = {
    { key = 'diamond', text = L['Diamond'] },
    { key = 'round', text = L['Round'] },
}

local COLOR_MODES = {
    { key = 'class', text = L['Class Colored'] },
    { key = 'custom', text = L['Custom Color'] },
}

local HIGHLIGHT_STYLES = {
    { key = 'none', text = L['None'] },
    { key = 'static', text = L['Static'] },
    { key = 'animated', text = L['Animated'] },
}

---@param part NorskenCore.Apply
local function Update(part)
    NRSKNUI.FriendlyClassIcons:ApplySettings(part)
end

GUI:RegisterPage('friendlyClassIcons', {
    mode = 'clean',
    search = {},
    build = function(page)
        local db = NRSKNUI.FriendlyClassIcons.db
        if not db then return end

        page:SetEnabled(function() return db.Enabled end)
        page:SetCondition('borderColor', function() return db.BorderColorMode == 'custom' end)
        page:SetCondition('highlight', function() return db.TargetHighlight ~= 'none' end)
        page:SetCondition('highlightColor', function() return db.TargetHighlight ~= 'none' and db.HighlightColorMode == 'custom' end)
        page:SetCondition('healerIcon', function() return db.HealerIcon end)
        page:SetCondition('healerColor', function() return db.HealerIcon and db.HealerColorMode == 'custom' end)

        -- Card 1: Appearance
        local lookCard = page:Card(L['Appearance'], 'all')
        local shapeRow = lookCard:Row(rowH)
        shapeRow:Dropdown(L['Shape'], {
            width = 0.5,
            options = SHAPES,
            value = db.Shape,
            callback = function(key)
                db.Shape = key
                Update(Apply.Look)
            end,
        })

        shapeRow:Dropdown(L['Target Highlight'], {
            width = 0.5,
            options = HIGHLIGHT_STYLES,
            value = db.TargetHighlight,
            callback = function(key)
                db.TargetHighlight = key
                Update(Apply.Visibility)
                page:Refresh()
            end,
        })

        lookCard:Row(rowH):Checkbox(L['Healer Icon'], {
            width = 1,
            value = db.HealerIcon,
            tooltip = L['Healers show the healer icon in place of their class.'],
            callback = function(checked)
                db.HealerIcon = checked
                Update(Apply.Visibility)
                page:Refresh()
            end,
        })

        lookCard:Row(rowH):Checkbox(L['Healers Only'], {
            width = 1,
            value = db.HealersOnly,
            callback = function(checked)
                db.HealersOnly = checked
                Update(Apply.Visibility)
            end,
        })

        lookCard:Row(rowHL, 0):Checkbox(L['Spec Icons'], {
            width = 1,
            value = db.SpecIcons,
            tooltip = L["Each player's spec, when their tooltip names it."],
            callback = function(checked)
                db.SpecIcons = checked
                Update(Apply.Visibility)
            end,
        })

        -- Card 2: Colors
        local colorCard = page:Card(L['Colors'], 'all')
        local borderRow = colorCard:Row(rowH)
        borderRow:Dropdown(L['Border'], {
            width = 0.5,
            options = COLOR_MODES,
            value = db.BorderColorMode,
            callback = function(key)
                db.BorderColorMode = key
                Update(Apply.Color)
                page:Refresh()
            end,
        })

        borderRow:ColorPicker(L['Border Color'], {
            width = 0.5,
            value = db.BorderColor,
            conditions = { 'borderColor' },
            callback = function(r, g, b, a)
                db.BorderColor = { r, g, b, a }
                Update(Apply.Color)
            end,
        })

        local healerColorRow = colorCard:Row(rowH)
        healerColorRow:Dropdown(L['Healer'], {
            width = 0.5,
            options = COLOR_MODES,
            value = db.HealerColorMode,
            conditions = { 'healerIcon' },
            callback = function(key)
                db.HealerColorMode = key
                Update(Apply.Color)
                page:Refresh()
            end,
        })

        healerColorRow:ColorPicker(L['Healer Color'], {
            width = 0.5,
            value = db.HealerColor,
            conditions = { 'healerColor' },
            callback = function(r, g, b, a)
                db.HealerColor = { r, g, b, a }
                Update(Apply.Color)
            end,
        })

        local highlightRow = colorCard:Row(rowHL, 0)
        highlightRow:Dropdown(L['Highlight'], {
            width = 0.5,
            options = COLOR_MODES,
            value = db.HighlightColorMode,
            conditions = { 'highlight' },
            callback = function(key)
                db.HighlightColorMode = key
                Update(Apply.Color)
                page:Refresh()
            end,
        })

        highlightRow:ColorPicker(L['Highlight Color'], {
            width = 0.5,
            value = db.HighlightColor,
            conditions = { 'highlightColor' },
            callback = function(r, g, b, a)
                db.HighlightColor = { r, g, b, a }
                Update(Apply.Color)
            end,
        })

        -- Card 3: Shown In
        local zoneCard = page:Card(L['Shown In'], 'all')
        local zoneRow = zoneCard:Row(rowHL, 0)
        zoneRow:Checkbox(L['Hide in World'], {
            width = 0.5,
            value = db.HideInWorld,
            tooltip = L['Arenas always show them, dungeons and raids never can.'],
            callback = function(checked)
                db.HideInWorld = checked
                Update(Apply.Visibility)
            end,
        })

        zoneRow:Checkbox(L['Hide in Battlegrounds'], {
            width = 0.5,
            value = db.HideInBattlegrounds,
            callback = function(checked)
                db.HideInBattlegrounds = checked
                Update(Apply.Visibility)
            end,
        })

        -- Card 4: Position
        local sizeCard = page:Card(L['Position'], 'all')
        local sizeRow = sizeCard:Row(rowH)
        sizeRow:Slider(L['Icon Size'], {
            width = 0.5,
            min = 12,
            max = 100,
            step = 1,
            value = db.Size,
            callback = function(value)
                db.Size = value
                Update(Apply.Layout)
            end,
        })

        sizeRow:Slider(L['Healer Icon Size'], {
            width = 0.5,
            min = 12,
            max = 100,
            step = 1,
            value = db.HealerSize,
            conditions = { 'healerIcon' },
            callback = function(value)
                db.HealerSize = value
                Update(Apply.Layout)
            end,
        })

        local offsetRow = sizeCard:Row(rowHL, 0)
        offsetRow:Slider(L['X Offset'], {
            width = 0.5,
            min = -150,
            max = 150,
            step = 1,
            value = db.XOffset,
            callback = function(value)
                db.XOffset = value
                Update(Apply.Position)
            end,
        })

        offsetRow:Slider(L['Y Offset'], {
            width = 0.5,
            min = -100,
            max = 150,
            step = 1,
            value = db.YOffset,
            callback = function(value)
                db.YOffset = value
                Update(Apply.Position)
            end,
        })
    end,
})
