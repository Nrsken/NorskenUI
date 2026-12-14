---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_Skinning') then return end
---@class BlizzObjectiveTrackerModule
local BOT = NRSKNUI:GetModule('BlizzObjectiveTracker', true)
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI
local Theme = NRSKNUI.Theme
local rowH = Theme.rowHeight
local rowHL = Theme.rowHeightLast

local function ApplySettings()
    if BOT then BOT:ApplySettings() end
end

local function BuildPage(page, db)
    local objDb = db.ObjectiveTracker
    page:SetCondition('fontEnabled', function() return objDb.FontStyling end)
    page:SetCondition('customColor', function() return objDb.ColorMode == 'custom' end)
    page:SetCondition('customTitleColor', function() return objDb.QuestTitleColorMode == 'custom' end)
    page:SetCondition('customObjectiveColor', function() return objDb.ObjectiveColorMode == 'custom' end)

    -- Card 1: Color
    local colorCard = page:Card(L['Color'], 'all')
    local colorRow = colorCard:Row(rowH, 0)
    colorRow:Dropdown(L['Header Color Mode'], {
        width = 0.5,
        options = NRSKNUI.ColorModeOptions,
        value = objDb.ColorMode,
        callback = function(key)
            objDb.ColorMode = key
            ApplySettings()
            page:Refresh()
        end,
    })
    colorRow:ColorPicker(L['Custom Header Color'], {
        width = 0.5,
        conditions = { 'customColor' },
        value = objDb.CustomColor,
        callback = function(r, g, b, a)
            objDb.CustomColor = { r, g, b, a }
            ApplySettings()
        end,
    })

    local titleColorRow = colorCard:Row(rowH, 0)
    titleColorRow:Dropdown(L['Quest Title Color Mode'], {
        width = 0.5,
        options = NRSKNUI.ColorModeOptions,
        value = objDb.QuestTitleColorMode,
        callback = function(key)
            objDb.QuestTitleColorMode = key
            ApplySettings()
            page:Refresh()
        end,
    })
    titleColorRow:ColorPicker(L['Custom Quest Title Color'], {
        width = 0.5,
        conditions = { 'customTitleColor' },
        value = objDb.QuestTitleCustomColor,
        callback = function(r, g, b, a)
            objDb.QuestTitleCustomColor = { r, g, b, a }
            ApplySettings()
        end,
    })

    local objectiveColorRow = colorCard:Row(rowHL, 0)
    objectiveColorRow:Dropdown(L['Objective Color Mode'], {
        width = 0.5,
        options = NRSKNUI.ColorModeOptions,
        value = objDb.ObjectiveColorMode,
        callback = function(key)
            objDb.ObjectiveColorMode = key
            ApplySettings()
            page:Refresh()
        end,
    })
    objectiveColorRow:ColorPicker(L['Custom Objective Color'], {
        width = 0.5,
        conditions = { 'customObjectiveColor' },
        value = objDb.ObjectiveCustomColor,
        callback = function(r, g, b, a)
            objDb.ObjectiveCustomColor = { r, g, b, a }
            ApplySettings()
        end,
    })

    -- Card 2: Font Styling
    local fontCard = page:Card(L['Font Styling'], 'all')
    local fontToggleRow = fontCard:Row(rowH)
    fontToggleRow:Checkbox(L['Enable Font Styling'], {
        width = 1,
        value = objDb.FontStyling,
        tooltip = L['The font face and shadow are taken from Skinning > Frames > Font Settings.'],
        callback = function(checked)
            objDb.FontStyling = checked
            ApplySettings()
            page:Refresh()
        end,
    })

    fontCard:Separator()

    local fontSizeRow = fontCard:Row(rowHL, 0)
    fontSizeRow:Slider(L['Quest Title Size'], {
        width = 0.5,
        min = 8,
        max = 20,
        step = 1,
        conditions = { 'fontEnabled' },
        value = objDb.QuestTitleSize,
        callback = function(val)
            objDb.QuestTitleSize = val; ApplySettings()
        end,
    })
    fontSizeRow:Slider(L['Quest Text Size'], {
        width = 0.5,
        min = 8,
        max = 20,
        step = 1,
        conditions = { 'fontEnabled' },
        value = objDb.QuestTextSize,
        callback = function(val)
            objDb.QuestTextSize = val; ApplySettings()
        end,
    })
end

GUI:RegisterPage('objectiveTracker', {
    mode = 'clean',
    search = {},
    build = function(page)
        if NRSKNUI:ShouldNotLoadModule() then return end
        -- Still nested under the frame-skinning table, the font face and shadow are shared.
        local db = NRSKNUI.Skinning.namespace.profile.BlizzardElements
        if not db then return end
        page:SetEnabled(function() return db.ObjectiveTracker.Enabled end)

        BuildPage(page, db)
    end,
})

-- the tracker's own look comes back only with a reload
NRSKNUI.ModuleHeader:OnToggle('BlizzObjectiveTracker', function(enabled)
    if enabled then
        ApplySettings()
        return
    end
    NRSKNUI.GUI:ReloadPrompt(L['Restoring the default Objective Tracker requires a reload to take full effect.'])
end)
