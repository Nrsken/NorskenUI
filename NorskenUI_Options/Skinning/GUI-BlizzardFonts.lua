---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_Skinning') then return end
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI
local Theme = NRSKNUI.Theme
local rowH = Theme.rowHeight
local rowHL = Theme.rowHeightLast
---@class BlizzardMessagesModule
local BlizzardMessages = NRSKNUI:GetModule('BlizzardMessages')
local function ApplySettings()
    BlizzardMessages:ApplySettings()
end

local ipairs = ipairs
local format = string.format

local ANCHOR_POINTS = NRSKNUI.AnchorOptions
local BUBBLE_SKIN_URL = 'https://github.com/Luckyone961/ChatBubbleReplacements'

local function BuildBlizzardView(page)
    local blizzDB = BlizzardMessages.db

    page:SetCondition('uiFontOn', function() return blizzDB.UIFontEnabled end)

    local blizzCard = page:Card(L['Blizzard UI Font'], 'all')
    blizzCard:Row(rowH):Checkbox(L['Enable'], {
        width = 1,
        value = blizzDB.UIFontEnabled,
        msgPopup = true,
        msgText = L['Blizzard UI Font'],
        callback = function(checked)
            blizzDB.UIFontEnabled = checked
            BlizzardMessages:ApplyBlizzardFonts(true)
            page:Refresh()
        end,
    })
    blizzCard:Separator()

    blizzCard:Row(rowH):Checkbox(L['Hide Shadows'], {
        width = 1,
        conditions = { 'uiFontOn' },
        value = blizzDB.HideShadow,
        tooltip = L['Remove the drop shadow from styled fonts for a flatter look. Native shadows return when unchecked.'],
        callback = function(checked)
            blizzDB.HideShadow = checked
            BlizzardMessages:ApplyBlizzardFonts()
        end,
    })

    local blizzFontRow = blizzCard:Row(rowH)
    blizzFontRow:Dropdown(L['Font'], {
        width = 0.5,
        media = 'font',
        options = { NRSKNUI:GetFollowOption('font') },
        value = blizzDB.FontFace,
        searchable = true,
        conditions = { 'uiFontOn' },
        callback = function(key)
            blizzDB.FontFace = key
            BlizzardMessages:ApplyBlizzardFonts()
        end,
    })
    blizzFontRow:Dropdown(L['Outline'], {
        width = 0.5,
        conditions = { 'uiFontOn' },
        options = NRSKNUI:GetOutlineOptions(NRSKNUI:GetFollowOption('outline')),
        value = blizzDB.Outline,
        callback = function(key)
            blizzDB.Outline = key
            BlizzardMessages:ApplyBlizzardFonts()
        end,
    })

    blizzCard:Separator()

    local function FamilySlider(row, famKey, label, tooltip)
        row:Slider(label, {
            width = 0.5,
            min = -8,
            max = 8,
            step = 1,
            conditions = { 'uiFontOn' },
            value = blizzDB.Families[famKey] or 0,
            tooltip = tooltip,
            callback = function(val)
                blizzDB.Families[famKey] = val
                BlizzardMessages:ApplyBlizzardFonts(true)
            end,
        })
    end

    local blizzRow3 = blizzCard:Row(rowH)
    FamilySlider(blizzRow3, 'tiny', L['Tiny Size'], L['native sizes 9 and below'])
    FamilySlider(blizzRow3, 'small', L['Small Size'], L['native sizes 10 to 11'])

    local blizzRow4 = blizzCard:Row(rowH)
    FamilySlider(blizzRow4, 'medium', L['Medium Size'], L['native sizes 12 to 14'])
    FamilySlider(blizzRow4, 'large', L['Large Size'], L['native sizes 15 to 18'])

    local blizzRow5 = blizzCard:Row(rowHL, 0)
    FamilySlider(blizzRow5, 'huge', L['Huge Size'], L['native sizes 19 to 24'])
    FamilySlider(blizzRow5, 'display', L['Display Size'], L['native sizes above 24'])

    blizzCard:Separator()

    blizzCard:Row(22, 0):Text(GUI:AccentText(L['Blizzard Font Info']), {
        width = 1,
        height = 22,
        autoHeight = true,
        bgMode = 'hide',
        text = {
            L['Font sizes have been split into 6 different size families, tiny, small, medium, large, huge and display.'],
            L['by default all families are set to 0, this means they use native size.'],
            L['Changing the value either adds or subtracts from native size, e.g a native size of 16 with slider value of 2, becomes 18.'],
        },
    })
end

local function BuildGoldTextView(page)
    local goldDB = BlizzardMessages.db.GoldText

    page:SetCondition('goldOn', function() return goldDB.Enabled end)
    page:SetCondition('goldCustom', function() return goldDB.ColorMode == 'custom' end)

    local card = page:Card(L['Gold Text'])
    card:Row(rowH):Checkbox(L['Enable'], {
        width = 1,
        value = goldDB.Enabled,
        msgPopup = true,
        msgText = L['Gold Text'],
        tooltip = L['Recolors the gold text Blizzard uses for labels and headers, tooltips excepted.'],
        callback = function(checked)
            goldDB.Enabled = checked
            BlizzardMessages:ApplyGoldText()
            page:Refresh()
            if not checked then
                GUI:ReloadPrompt(L['A UI reload is recommended to fully restore the gold text.'])
            end
        end,
    })
    card:Separator()

    local colorRow = card:Row(rowHL, 0)
    colorRow:Dropdown(L['Color Mode'], {
        width = 0.5,
        options = NRSKNUI.ColorModeOptions,
        value = goldDB.ColorMode,
        conditions = { 'goldOn' },
        callback = function(key)
            goldDB.ColorMode = key
            BlizzardMessages:ApplyGoldText()
            page:Refresh()
        end,
    })
    colorRow:ColorPicker(L['Custom Color'], {
        width = 0.5,
        value = goldDB.CustomColor,
        conditions = { 'goldOn', 'goldCustom' },
        callback = function(r, g, b, a)
            goldDB.CustomColor = { r, g, b, a }
            BlizzardMessages:ApplyGoldText()
        end,
    })
end

local function BuildSpecialView(page, entry)
    local blizzDB = BlizzardMessages.db
    local sdb = blizzDB.Specials[entry.key]

    local function Apply()
        BlizzardMessages:ApplySpecialFonts()
        if (entry.position or entry.hideLabel) then
            ApplySettings()
        end
    end

    page:SetCondition('spEnabled', function() return sdb.Enabled end)

    local card = page:Card(entry.label)
    local enableRow = card:Row(rowH)
    enableRow:Checkbox(L['Enable'], {
        width = entry.preview and (2 / 3) or 1,
        value = sdb.Enabled,
        msgPopup = true,
        msgText = format('%s %s', entry.label, L['Font']),
        callback = function(checked)
            sdb.Enabled = checked
            Apply()
            page:Refresh()
        end,
    })
    if entry.preview then
        enableRow:Button(L['Preview'], {
            width = (1 / 3),
            height = 30,
            yOffset = -6,
            conditions = { 'spEnabled' },
            callback = function()
                if BlizzardMessages[entry.preview] then
                    BlizzardMessages[entry.preview](BlizzardMessages)
                end
            end,
        })
    end
    card:Separator()

    local fontRow = card:Row(rowH)
    fontRow:Dropdown(L['Font'], {
        width = entry.noOutline and 1 or 0.5,
        media = 'font',
        options = { NRSKNUI:GetFollowOption('font') },
        value = sdb.FontFace,
        searchable = true,
        conditions = { 'spEnabled' },
        callback = function(key)
            sdb.FontFace = key
            Apply()
        end,
    })
    if not entry.noOutline then
        fontRow:Dropdown(L['Outline'], {
            width = 0.5,
            options = NRSKNUI:GetOutlineOptions(NRSKNUI:GetFollowOption('outline')),
            value = sdb.Outline,
            conditions = { 'spEnabled' },
            callback = function(key)
                sdb.Outline = key
                Apply()
            end,
        })
    end

    if entry.sizeRange then
        local sizeRow = card:Row(rowH)
        sizeRow:Slider(L['Font Size'], {
            width = 1,
            min = entry.sizeRange[1],
            max = entry.sizeRange[2],
            step = 1,
            value = sdb.Size,
            conditions = { 'spEnabled' },
            callback = function(val)
                sdb.Size = val
                Apply()
            end,
        })
    end

    if entry.hideLabel then
        local hideRow = card:Row(rowH)
        hideRow:Checkbox(entry.hideLabel, {
            width = 1,
            value = sdb.Hide,
            conditions = { 'spEnabled' },
            callback = function(checked)
                sdb.Hide = checked
                Apply()
            end,
        })
    end

    if entry.note then
        local noteHeight = 20
        local noteRow = card:Row(noteHeight, 0)
        noteRow:Text(nil, {
            width = 1,
            text = entry.note,
            height = noteHeight,
            autoHeight = true,
            bgMode = 'hide',
        })
    end

    -- We only style the bubble's font, its backdrop comes from a skin
    if entry.key == 'ChatBubbles' then
        local byline = format(L['ChatBubbleReplacements by %s'], '|cff00e0ffLuckyone|r')
        local skinRow = page:Card(L['Recommended'], 'spEnabled'):Row(100, 0)
        skinRow:Text(GUI:AccentText(L['Chat Bubble Replacements']), {
            width = 0.6,
            autoHeight = true,
            bgMode = 'hide',
            text = function()
                local bullet = GUI:AccentText('• ')
                return byline .. '\n' .. L['Replaces backdrop with custom styling.'] .. '\n\n'
                    .. GUI:AccentText(L['Available modes']) .. '\n'
                    .. bullet .. L['Invisible Backdrop'] .. '\n'
                    .. bullet .. L['Small Backdrop'] .. '\n'
                    .. bullet .. L['Medium Backdrop'] .. '\n'
                    .. bullet .. L['Large Backdrop']
            end,
        })
        skinRow:Button(L['Get Skin Here'], {
            width = 0.4,
            height = 36,
            callback = function()
                GUI:CopyDialog(byline, BUBBLE_SKIN_URL)
            end,
        })
    end

    if entry.position then
        local posCard = page:Card(L['Position'], 'spEnabled')
        local anchorRow = posCard:Row(rowH)
        anchorRow:Dropdown(L['Anchor'], {
            width = 1,
            options = ANCHOR_POINTS,
            value = sdb.Position.Anchor,
            callback = function(key)
                sdb.Position.Anchor = key
                Apply()
            end,
        })
        posCard:Separator()
        local offsetRow = posCard:Row(rowHL, 0)
        offsetRow:Slider(L['X Offset'], {
            width = 0.5,
            min = -500,
            max = 500,
            step = 1,
            value = sdb.Position.X,
            callback = function(val)
                sdb.Position.X = val
                Apply()
            end,
        })
        offsetRow:Slider(L['Y Offset'], {
            width = 0.5,
            min = -500,
            max = 500,
            step = 1,
            value = sdb.Position.Y,
            callback = function(val)
                sdb.Position.Y = val
                Apply()
            end,
        })
    end
end

-- the special fonts captioned by where they show up, in the order they're listed in
local GROUPS = {
    { key = 'zones',    text = L['Zone Names'], fonts = { ZoneText = true, SubZoneText = true, PvPZoneText = true } },
    { key = 'messages', text = L['Messages'],   fonts = { ErrorText = true, ActionStatus = true } },
    { key = 'world',    text = L['In World'],   fonts = { ChatBubbles = true, Nameplates = true, CombatText = true, CombatFont = true, NameFont = true } },
    { key = 'cooldowns', text = L['Cooldowns'], fonts = { CooldownNumbers = true } },
}

local items = {
    { type = 'label', key = 'general', text = L['General'] },
    { key = 'blizzardFonts', text = L['Blizzard UI Font'] },
    { key = 'goldText', text = L['Gold Text'] },
}
for _, group in ipairs(GROUPS) do
    items[#items + 1] = { type = 'label', key = group.key, text = group.text }
    for _, entry in ipairs(BlizzardMessages.SpecialFonts) do
        if group.fonts[entry.key] then
            items[#items + 1] = { key = entry.key, text = entry.label }
        end
    end
end

GUI:RegisterPage('blizzardFonts', {
    mode = 'clean',
    search = {
        L['Outline'],
        L['Hide Shadows'], L['Tiny Size'], L['Small Size'], L['Medium Size'], L['Large Size'],
        L['Huge Size'], L['Display Size'], L['Font Size'], L['Gold Text'],
    },
    sidebar = { items = items },
    build = function(page, _, itemKey)
        -- the header's switch is every font's parent, the special ones' own toggles included
        page:SetEnabled(function() return BlizzardMessages.db.Enabled end)

        if not itemKey or itemKey == 'blizzardFonts' then
            BuildBlizzardView(page)
            return
        end
        if itemKey == 'goldText' then
            BuildGoldTextView(page)
            return
        end
        for _, entry in ipairs(BlizzardMessages.SpecialFonts) do
            if entry.key == itemKey then
                BuildSpecialView(page, entry)
                return
            end
        end
    end,
})

-- the fonts restyle or go back to Blizzard's at once, the special frames with them
NRSKNUI.ModuleHeader:OnToggle('BlizzardMessages', function(enabled)
    BlizzardMessages:ApplyBlizzardFonts(true)
    ApplySettings()
    if not enabled and BlizzardMessages.db.GoldText.Enabled then
        GUI:ReloadPrompt(L['A UI reload is recommended to fully restore the gold text.'])
    end
end)
