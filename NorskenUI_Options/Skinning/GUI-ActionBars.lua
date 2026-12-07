---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_Skinning') then return end
---@class ActionBarsModule
local ActionBars = NRSKNUI:GetModule('ActionBars', true)
local ButtonStyle = NRSKNUI.Enum.ButtonStyle
local Apply = NRSKNUI.Enum.Apply
local Theme = NRSKNUI.Theme
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI
local rowHL = Theme.rowHeightLast
local rowH = Theme.rowHeight

local ipairs = ipairs
local min = math.min

local PAGE = 'actionBars'
local GLOBAL = 'global'

local anchorOptions = NRSKNUI.AnchorOptions

local barList = {
    { key = 'Bar1',      text = L['Action Bar 1'] },
    { key = 'Bar2',      text = L['Action Bar 2'] },
    { key = 'Bar3',      text = L['Action Bar 3'] },
    { key = 'Bar4',      text = L['Action Bar 4'] },
    { key = 'Bar5',      text = L['Action Bar 5'] },
    { key = 'Bar6',      text = L['Action Bar 6'] },
    { key = 'Bar7',      text = L['Action Bar 7'] },
    { key = 'Bar8',      text = L['Action Bar 8'] },
    { key = 'PetBar',    text = L['Pet Bar'] },
    { key = 'StanceBar', text = L['Stance Bar'] },
}

local layoutOptions = {
    { key = 'HORIZONTAL', text = L['Horizontal'] },
    { key = 'VERTICAL',   text = L['Vertical'] },
}

local growthOptions = {
    { key = 'RIGHT', text = L['Grow Right'] },
    { key = 'LEFT',  text = L['Grow Left'] },
}

local flyoutOptions = {
    { key = 'AUTO',  text = L['Auto'] },
    { key = 'UP',    text = L['Up'] },
    { key = 'DOWN',  text = L['Down'] },
    { key = 'LEFT',  text = L['Left'] },
    { key = 'RIGHT', text = L['Right'] },
}

local buttonStyleOptions = {
    { key = ButtonStyle.Overlay,       text = L['Overlay'] },
    { key = ButtonStyle.Border,        text = L['Border'] },
    { key = ButtonStyle.BorderOverlay, text = L['Border + Overlay'] },
}

local outlineOptions = {
    { key = 'NONE',         text = L['None'] },
    { key = 'OUTLINE',      text = L['Outline'] },
    { key = 'THICKOUTLINE', text = L['Thick'] },
    { key = 'SLUG',         text = L['Slug'] },
    { key = 'SLUG,OUTLINE', text = L['Slug Outline'] },
}

-- Redraws the sidebar in place so bar names dim with their Enabled state
-- Rebuilding the page would release the checkbox still running its own callback
local function RefreshSidebar()
    local window = NRSKNUI.GUIFrame
    local miniSidebar = window and window.content and window.content.miniSidebar
    if miniSidebar then
        miniSidebar:Render()
    end
end

-- The pet and stance bars aren't numbered action bars, so they caption apart
local OTHER_BARS = { PetBar = true, StanceBar = true }

local function SidebarItems()
    local items = {
        { type = 'label', key = 'general',            text = L['General'] },
        { key = GLOBAL,   text = L['Global Settings'] },
        { type = 'label', key = 'bars',               text = L['Action Bars'] },
    }
    for _, bar in ipairs(barList) do
        if not OTHER_BARS[bar.key] then
            items[#items + 1] = { key = bar.key, text = bar.text }
        end
    end
    items[#items + 1] = { type = 'label', key = 'otherBars', text = L['Other Bars'] }
    for _, bar in ipairs(barList) do
        if OTHER_BARS[bar.key] then
            items[#items + 1] = { key = bar.key, text = bar.text }
        end
    end

    return items
end

-- Items are pooled, so both branches always set the alpha back
local function RenderItem(itemFrame, item)
    local bars = ActionBars.namespace.profile.Bars
    local barDB = bars and bars[item.key]
    local enabled = not barDB or barDB.Enabled
    itemFrame.label:SetAlpha(enabled and 1 or 0.5)
end

-- The master toggle and everything every bar shares
local function BuildGlobalPage(page, db)
    page:SetCondition('customFont', function() return not db.UseGlobalFont end)

    -- Card 1: General
    local generalCard = page:Card(L['General Settings'], 'all')
    local textRow = generalCard:Row(rowH)
    textRow:Checkbox(L['Hide Profession Texture'], {
        width = 0.5,
        value = db.HideProfTexture,
        callback = function(checked)
            db.HideProfTexture = checked
            ActionBars:ApplySettings(Apply.Visibility)
        end,
    })
    textRow:Checkbox(L['Hide Macro Text'], {
        width = 0.5,
        value = db.HideMacroText,
        callback = function(checked)
            db.HideMacroText = checked
            ActionBars:ApplySettings(Apply.Text)
        end,
    })

    local textRow2 = generalCard:Row(rowH)
    textRow2:Checkbox(L['Hide Keybind Text'], {
        width = 0.5,
        value = db.HideKeybindText,
        callback = function(checked)
            db.HideKeybindText = checked
            ActionBars:ApplySettings(Apply.Text)
        end,
    })
    textRow2:Checkbox(L['Hide Charge Text'], {
        width = 0.5,
        value = db.HideChargeText,
        callback = function(checked)
            db.HideChargeText = checked
            ActionBars:ApplySettings(Apply.Text)
        end,
    })

    local textRow3 = generalCard:Row(rowH)
    textRow3:Checkbox(L['Hide Zero'], {
        width = 0.5,
        value = db.HideZeroCount,
        tooltip = L['Charge and item counts show nothing instead of 0.'],
        callback = function(checked)
            db.HideZeroCount = checked
            ActionBars:ApplySettings(Apply.Text)
        end,
    })
    textRow3:Checkbox(L['Desaturate On Cooldown'], {
        width = 0.5,
        value = db.DesaturateOnCooldown,
        tooltip = L['Greys out buttons while their action is on cooldown, ignoring the global cooldown.'],
        callback = function(checked)
            db.DesaturateOnCooldown = checked
            ActionBars:ApplySettings(Apply.Look)
        end,
    })

    generalCard:Separator()

    local colorRow = generalCard:Row(rowH)
    colorRow:ColorPicker(L['Keybind Color'], {
        width = 0.5,
        value = db.KeybindColor,
        callback = function(r, g, b, a)
            db.KeybindColor = { r, g, b, a }
            ActionBars:ApplySettings(Apply.Color)
        end,
    })
    colorRow:ColorPicker(L['Out of Range Color'], {
        width = 0.5,
        value = db.RangeColor,
        tooltip = L['Icon color while the action is out of range.'],
        callback = function(r, g, b, a)
            db.RangeColor = { r, g, b, a }
            ActionBars:ApplySettings(Apply.Color)
        end,
    })

    local rangeRow = generalCard:Row(rowH)
    rangeRow:Checkbox(L['Color Keybind Out of Range'], {
        width = 0.5,
        value = db.ColorKeybindOutOfRange,
        tooltip = L['Keybind text takes the Out of Range Color too.'],
        callback = function(checked)
            db.ColorKeybindOutOfRange = checked
            ActionBars:ApplySettings(Apply.Color)
        end,
    })

    generalCard:Separator()

    local styleRow = generalCard:Row(rowHL, 0)
    styleRow:Dropdown(L['Button Style'], {
        width = 0.5,
        options = buttonStyleOptions,
        value = db.ButtonStyle,
        tooltip = L['How a button lights up while hovered, pressed or active.'],
        callback = function(key)
            db.ButtonStyle = key
            ActionBars:ApplySettings(Apply.Look)
        end,
    })

    -- Card 2: Global Font
    -- Hand built rather than a FontSettingsCard, as the module clears every text shadow
    -- and the premade card's shadow controls would be dead settings here
    local fontCard = page:Card(L['Global Font Settings'], 'all')
    local overrideRow = fontCard:Row(rowH)
    overrideRow:Checkbox(L['Use Global Font'], {
        width = 1,
        value = db.UseGlobalFont,
        callback = function(checked)
            db.UseGlobalFont = checked
            ActionBars:ApplySettings(Apply.Text)
            page:Refresh()
        end,
    })

    fontCard:Separator()

    local faceRow = fontCard:Row(rowH)
    faceRow:Dropdown(L['Font'], {
        width = 0.5,
        media = 'font',
        searchable = true,
        conditions = { 'customFont' },
        value = db.FontFace,
        callback = function(key)
            db.FontFace = key
            ActionBars:ApplySettings(Apply.Text)
        end,
    })
    faceRow:Dropdown(L['Outline'], {
        width = 0.5,
        options = outlineOptions,
        value = db.FontOutline,
        callback = function(key)
            db.FontOutline = key
            ActionBars:ApplySettings(Apply.Text)
        end,
    })

    fontCard:Separator()

    local sizeRow = fontCard:Row(rowH)
    sizeRow:Slider(L['Keybind Size'], {
        width = 0.5,
        min = 6,
        max = 24,
        step = 1,
        value = db.FontSizes.KeybindSize,
        callback = function(val)
            db.FontSizes.KeybindSize = val
            ActionBars:ApplySettings(Apply.Text)
        end,
    })
    sizeRow:Slider(L['Cooldown Size'], {
        width = 0.5,
        min = 6,
        max = 24,
        step = 1,
        value = db.FontSizes.CooldownSize,
        callback = function(val)
            db.FontSizes.CooldownSize = val
            ActionBars:ApplySettings(Apply.Text)
        end,
    })

    local sizeRow2 = fontCard:Row(rowHL, 0)
    sizeRow2:Slider(L['Charge Size'], {
        width = 0.5,
        min = 6,
        max = 24,
        step = 1,
        value = db.FontSizes.ChargeSize,
        callback = function(val)
            db.FontSizes.ChargeSize = val
            ActionBars:ApplySettings(Apply.Text)
        end,
    })
    sizeRow2:Slider(L['Macro Size'], {
        width = 0.5,
        min = 6,
        max = 24,
        step = 1,
        value = db.FontSizes.MacroSize,
        callback = function(val)
            db.FontSizes.MacroSize = val
            ActionBars:ApplySettings(Apply.Text)
        end,
    })

    -- Card 3: Global Mouseover
    local mouseoverCard = page:Card(L['Global Mouseover Settings'], 'all')
    local toggleRow = mouseoverCard:Row(rowH)
    toggleRow:Checkbox(L['Enable Global Mouseover'], {
        width = 0.5,
        value = db.Mouseover.Enabled,
        callback = function(checked)
            db.Mouseover.Enabled = checked
            ActionBars:ApplySettings(Apply.Visibility)
        end,
    })
    toggleRow:Checkbox(L['Override When Mounted/Vehicle'], {
        width = 0.5,
        value = db.MouseoverOverride,
        tooltip = L['Keeps the bar visible while an override bar is active, such as while dragonriding.'],
        callback = function(checked)
            db.MouseoverOverride = checked
            ActionBars:ApplySettings(Apply.Visibility)
        end,
    })

    mouseoverCard:Separator()

    local alphaRow = mouseoverCard:Row(rowH)
    alphaRow:Slider(L['Fade Out Alpha'], {
        width = 1,
        min = 0,
        max = 1,
        step = 0.05,
        value = db.Mouseover.Alpha,
        callback = function(val)
            db.Mouseover.Alpha = val
            ActionBars:ApplySettings(Apply.Visibility)
        end,
    })

    local fadeRow = mouseoverCard:Row(rowHL, 0)
    fadeRow:Slider(L['Fade In Duration'], {
        width = 0.5,
        min = 0,
        max = 2,
        step = 0.1,
        value = db.Mouseover.FadeInDuration,
        callback = function(val)
            db.Mouseover.FadeInDuration = val
            ActionBars:ApplySettings(Apply.Visibility)
        end,
    })
    fadeRow:Slider(L['Fade Out Duration'], {
        width = 0.5,
        min = 0,
        max = 2,
        step = 0.1,
        value = db.Mouseover.FadeOutDuration,
        callback = function(val)
            db.Mouseover.FadeOutDuration = val
            ActionBars:ApplySettings(Apply.Visibility)
        end,
    })

    -- Card 4: Bar toggles
    local barsCard = page:Card(L['Bar Enable/Disable'], 'all')
    for i = 1, #barList, 2 do
        local last = i + 2 > #barList
        local row = barsCard:Row(last and rowHL or rowH, last and 0 or nil)

        for index = i, min(i + 1, #barList) do
            local bar = barList[index]
            row:Checkbox(bar.text, {
                width = 0.5,
                value = db.Bars[bar.key].Enabled,
                callback = function(checked)
                    db.Bars[bar.key].Enabled = checked
                    ActionBars:ApplySettings(Apply.Visibility, bar.key)
                    if checked then
                        NRSKNUI.GUI:ReloadPrompt(L['Enabling bars requires a reload to take full effect.'])
                    end
                    RefreshSidebar()
                end,
            })
        end
    end
end

-- Bar Layout tab
local function BuildBarLayoutTab(page, db, barKey, barDB)
    page:SetCondition('bar', function() return barDB.Enabled end)
    page:SetCondition('perBarMouseover', function() return not barDB.Mouseover.GlobalOverride end)
    page:SetCondition('perBarMouseoverOn', function()
        return not barDB.Mouseover.GlobalOverride and barDB.Mouseover.Enabled
    end)

    -- Card 1: Enable
    local enableCard = page:Card(L['Bar'])
    local enableRow = enableCard:Row(rowHL, 0)
    enableRow:Checkbox(L['Enable Bar'], {
        width = 1,
        master = true,
        value = barDB.Enabled,
        callback = function(checked)
            barDB.Enabled = checked
            ActionBars:ApplySettings(Apply.Visibility, barKey)
            if checked then
                NRSKNUI.GUI:ReloadPrompt(L['Enabling bars requires a reload to take full effect.'])
            end
            RefreshSidebar()
            page:Refresh()
        end,
    })

    -- Card 2: Layout
    local layoutCard = page:Card(L['Layout'], 'bar')
    local sizeRow = layoutCard:Row(rowH)
    sizeRow:Slider(L['Button Size'], {
        width = 0.5,
        min = 20,
        max = 80,
        step = 1,
        value = barDB.ButtonSize,
        callback = function(val)
            barDB.ButtonSize = val
            ActionBars:ApplySettings(Apply.Layout, barKey)
        end,
    })
    sizeRow:Slider(L['Spacing'], {
        width = 0.5,
        min = -10,
        max = 20,
        step = 1,
        value = barDB.Spacing,
        callback = function(val)
            barDB.Spacing = val
            ActionBars:ApplySettings(Apply.Layout, barKey)
        end,
    })

    local countRow = layoutCard:Row(rowH)
    countRow:Slider(L['Total Buttons'], {
        width = 0.5,
        min = 1,
        max = 12,
        step = 1,
        value = barDB.TotalButtons,
        callback = function(val)
            barDB.TotalButtons = val
            ActionBars:ApplySettings(Apply.Layout, barKey)
        end,
    })
    countRow:Slider(L['Buttons Per Line'], {
        width = 0.5,
        min = 1,
        max = 12,
        step = 1,
        value = barDB.ButtonsPerLine,
        callback = function(val)
            barDB.ButtonsPerLine = val
            ActionBars:ApplySettings(Apply.Layout, barKey)
        end,
    })

    local isActionBar = barKey:match('^Bar%d$') ~= nil
    local directionRow = layoutCard:Row(isActionBar and rowH or rowHL, not isActionBar and 0 or nil)
    directionRow:Dropdown(L['Layout Direction'], {
        width = 0.5,
        options = layoutOptions,
        value = barDB.Layout,
        callback = function(key)
            barDB.Layout = key
            ActionBars:ApplySettings(Apply.Layout, barKey)
        end,
    })
    directionRow:Dropdown(L['Growth Direction'], {
        width = 0.5,
        options = growthOptions,
        value = barDB.GrowthDirection,
        callback = function(key)
            barDB.GrowthDirection = key
            ActionBars:ApplySettings(Apply.Layout, barKey)
        end,
    })

    if isActionBar then
        local flyoutRow = layoutCard:Row(rowHL, 0)
        flyoutRow:Dropdown(L['Flyout Direction'], {
            width = 1,
            options = flyoutOptions,
            value = barDB.FlyoutDirection,
            callback = function(key)
                barDB.FlyoutDirection = key
                ActionBars:ApplySettings(Apply.Layout, barKey)
            end,
        })
    end

    -- Card 3: Position
    page:PremadeCard('PositionCard', {
        db = barDB,
        showAnchorFrameType = false,
        onChangeCallback = function() ActionBars:ApplySettings(Apply.Position, barKey) end,
    }, 'bar')

    -- Card 4: Mouseover
    local mouseoverCard = page:Card(L['Mouseover'], 'bar')
    local toggleRow = mouseoverCard:Row(rowH)
    toggleRow:Checkbox(L['Use Global Mouseover Settings'], {
        width = 0.5,
        value = barDB.Mouseover.GlobalOverride,
        callback = function(checked)
            barDB.Mouseover.GlobalOverride = checked
            ActionBars:ApplySettings(Apply.Visibility, barKey)
            page:Refresh()
        end,
    })
    toggleRow:Checkbox(L['Enable Mouseover'], {
        width = 0.5,
        conditions = { 'perBarMouseover' },
        value = barDB.Mouseover.Enabled,
        callback = function(checked)
            barDB.Mouseover.Enabled = checked
            ActionBars:ApplySettings(Apply.Visibility, barKey)
            page:Refresh()
        end,
    })

    mouseoverCard:Separator()

    local alphaRow = mouseoverCard:Row(rowHL, 0)
    alphaRow:Slider(L['Fade Out Alpha'], {
        width = 1,
        conditions = { 'perBarMouseoverOn' },
        min = 0,
        max = 1,
        step = 0.05,
        value = barDB.Mouseover.Alpha,
        callback = function(val)
            barDB.Mouseover.Alpha = val
            ActionBars:ApplySettings(Apply.Visibility, barKey)
        end,
    })
end

-- Bar Texts tab
local function BuildBarTextsTab(page, db, barKey, barDB)
    page:SetCondition('bar', function() return barDB.Enabled end)
    page:SetCondition('customSizes', function() return not barDB.FontSizes.GlobalOverride end)
    page:SetCondition('customPositions', function() return not barDB.TextPositions.GlobalOverride end)
    page:SetCondition('customVisibility', function() return not barDB.TextVisibility.GlobalOverride end)

    -- Card 1: Font Sizes
    local sizeCard = page:Card(L['Font Sizes'], 'bar')
    local overrideRow = sizeCard:Row(rowH)
    overrideRow:Checkbox(L['Use Global Font Sizes'], {
        width = 1,
        value = barDB.FontSizes.GlobalOverride,
        callback = function(checked)
            barDB.FontSizes.GlobalOverride = checked
            ActionBars:ApplySettings(Apply.Text, barKey)
            page:Refresh()
        end,
    })

    sizeCard:Separator()

    local sizeRow = sizeCard:Row(rowH)
    sizeRow:Slider(L['Keybind Size'], {
        width = 0.5,
        conditions = { 'customSizes' },
        min = 6,
        max = 24,
        step = 1,
        value = barDB.FontSizes.KeybindSize,
        callback = function(val)
            barDB.FontSizes.KeybindSize = val
            ActionBars:ApplySettings(Apply.Text, barKey)
        end,
    })
    sizeRow:Slider(L['Cooldown Size'], {
        width = 0.5,
        conditions = { 'customSizes' },
        min = 6,
        max = 24,
        step = 1,
        value = barDB.FontSizes.CooldownSize,
        callback = function(val)
            barDB.FontSizes.CooldownSize = val
            ActionBars:ApplySettings(Apply.Text, barKey)
        end,
    })

    local sizeRow2 = sizeCard:Row(rowHL, 0)
    sizeRow2:Slider(L['Charge Size'], {
        width = 0.5,
        conditions = { 'customSizes' },
        min = 6,
        max = 24,
        step = 1,
        value = barDB.FontSizes.ChargeSize,
        callback = function(val)
            barDB.FontSizes.ChargeSize = val
            ActionBars:ApplySettings(Apply.Text, barKey)
        end,
    })
    sizeRow2:Slider(L['Macro Size'], {
        width = 0.5,
        conditions = { 'customSizes' },
        min = 6,
        max = 24,
        step = 1,
        value = barDB.FontSizes.MacroSize,
        callback = function(val)
            barDB.FontSizes.MacroSize = val
            ActionBars:ApplySettings(Apply.Text, barKey)
        end,
    })

    -- Card 2: Text Positions
    local positionCard = page:Card(L['Text Positions'], 'bar')
    local positionOverrideRow = positionCard:Row(rowH)
    positionOverrideRow:Checkbox(L['Use Global Text Positions'], {
        width = 1,
        value = barDB.TextPositions.GlobalOverride,
        callback = function(checked)
            barDB.TextPositions.GlobalOverride = checked
            ActionBars:ApplySettings(Apply.Text, barKey)
            page:Refresh()
        end,
    })

    local texts = {
        { label = L['Keybind Anchor'], anchor = 'KeybindAnchor', x = 'KeybindXOffset', y = 'KeybindYOffset' },
        { label = L['Charge Anchor'],  anchor = 'ChargeAnchor',  x = 'ChargeXOffset',  y = 'ChargeYOffset' },
        { label = L['Macro Anchor'],   anchor = 'MacroAnchor',   x = 'MacroXOffset',   y = 'MacroYOffset' },
    }

    for index, text in ipairs(texts) do
        positionCard:Separator()

        local last = index == #texts
        local row = positionCard:Row(last and rowHL or rowH, last and 0 or nil)
        row:Dropdown(text.label, {
            width = 1 / 3,
            conditions = { 'customPositions' },
            options = anchorOptions,
            value = barDB.TextPositions[text.anchor],
            callback = function(key)
                barDB.TextPositions[text.anchor] = key
                ActionBars:ApplySettings(Apply.Text, barKey)
            end,
        })
        row:Slider(L['X'], {
            width = 1 / 3,
            conditions = { 'customPositions' },
            min = -20,
            max = 20,
            step = 1,
            value = barDB.TextPositions[text.x],
            callback = function(val)
                barDB.TextPositions[text.x] = val
                ActionBars:ApplySettings(Apply.Text, barKey)
            end,
        })
        row:Slider(L['Y'], {
            width = 1 / 3,
            conditions = { 'customPositions' },
            min = -20,
            max = 20,
            step = 1,
            value = barDB.TextPositions[text.y],
            callback = function(val)
                barDB.TextPositions[text.y] = val
                ActionBars:ApplySettings(Apply.Text, barKey)
            end,
        })
    end

    -- Card 3: Text Visibility
    local visibilityCard = page:Card(L['Text Visibility'], 'bar')
    local visibilityOverrideRow = visibilityCard:Row(rowH)
    visibilityOverrideRow:Checkbox(L['Use Global Text Visibility'], {
        width = 1,
        value = barDB.TextVisibility.GlobalOverride,
        callback = function(checked)
            barDB.TextVisibility.GlobalOverride = checked
            -- The text hides are Text, the profession texture Visibility
            ActionBars:ApplySettings(Apply.Text, barKey)
            ActionBars:ApplySettings(Apply.Visibility, barKey)
            page:Refresh()
        end,
    })

    visibilityCard:Separator()

    local visibilityRow = visibilityCard:Row(rowH)
    visibilityRow:Checkbox(L['Hide Keybind Text'], {
        width = 0.5,
        conditions = { 'customVisibility' },
        value = barDB.TextVisibility.HideKeybindText,
        callback = function(checked)
            barDB.TextVisibility.HideKeybindText = checked
            ActionBars:ApplySettings(Apply.Text, barKey)
        end,
    })
    visibilityRow:Checkbox(L['Hide Macro Text'], {
        width = 0.5,
        conditions = { 'customVisibility' },
        value = barDB.TextVisibility.HideMacroText,
        callback = function(checked)
            barDB.TextVisibility.HideMacroText = checked
            ActionBars:ApplySettings(Apply.Text, barKey)
        end,
    })

    local visibilityRow2 = visibilityCard:Row(rowHL, 0)
    visibilityRow2:Checkbox(L['Hide Charge Text'], {
        width = 0.5,
        conditions = { 'customVisibility' },
        value = barDB.TextVisibility.HideChargeText,
        callback = function(checked)
            barDB.TextVisibility.HideChargeText = checked
            ActionBars:ApplySettings(Apply.Text, barKey)
        end,
    })
    visibilityRow2:Checkbox(L['Hide Profession Texture'], {
        width = 0.5,
        conditions = { 'customVisibility' },
        value = barDB.TextVisibility.HideProfTexture,
        callback = function(checked)
            barDB.TextVisibility.HideProfTexture = checked
            ActionBars:ApplySettings(Apply.Visibility, barKey)
        end,
    })
end

-- Bar Style tab
local function BuildBarStyleTab(page, db, barKey, barDB)
    page:SetCondition('bar', function() return barDB.Enabled end)

    local backdropCard = page:Card(L['Backdrop'], 'bar')
    local hideRow = backdropCard:Row(rowHL, 0)
    hideRow:Checkbox(L['Hide Empty Backdrops'], {
        width = 1,
        value = barDB.HideEmptyBackdrops,
        tooltip = L['Hides the backdrop behind buttons that hold no action.'],
        callback = function(checked)
            barDB.HideEmptyBackdrops = checked
            ActionBars:ApplySettings(Apply.Look, barKey)
        end,
    })

    page:PremadeCard('BackdropColorsCard', { db = barDB, title = L['Colors'], onChangeCallback = function() ActionBars:ApplySettings(Apply.Color, barKey) end }, 'bar')
end

GUI:RegisterPage(PAGE, {
    mode = 'tabs',
    search = {},
    sidebar = {
        items = SidebarItems,
        renderItem = RenderItem,
        default = GLOBAL,
    },
    tabs = function(itemKey)
        if itemKey == GLOBAL then
            return {}
        end

        return {
            { id = 'layout', text = L['Layout'] },
            { id = 'texts',  text = L['Texts'] },
            { id = 'style',  text = L['Style'] },
        }
    end,
    build = function(page, tabId, itemKey)
        local db = ActionBars.namespace.profile
        if not db then return end
        page:SetEnabled(function() return db.Enabled end)

        if itemKey == GLOBAL then
            return BuildGlobalPage(page, db)
        end

        local barDB = db.Bars[itemKey]
        if not barDB then return end

        if tabId == 'layout' then
            BuildBarLayoutTab(page, db, itemKey, barDB)
        elseif tabId == 'texts' then
            BuildBarTextsTab(page, db, itemKey, barDB)
        elseif tabId == 'style' then
            BuildBarStyleTab(page, db, itemKey, barDB)
        end
    end,
})

NRSKNUI.ModuleHeader:OnToggle('ActionBars', function()
    NRSKNUI.GUI:ReloadPrompt(L['Enabling/Disabling Action Bars requires a reload to take full effect.'])
end)
