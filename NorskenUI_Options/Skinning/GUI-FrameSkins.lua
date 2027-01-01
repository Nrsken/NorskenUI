---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_Skinning') then return end
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning', true)
local Apply = NRSKNUI.Enum.Apply
local Theme = NRSKNUI.Theme
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI
local rowHL = Theme.rowHeightLast
local rowH = Theme.rowHeight

local format = string.format
local min = math.min

local TOGGLE_ROW_HEIGHT = 24

local BLIZZARD_TOGGLES = {
    { key = 'Achievements',     label = L['Achievements'] },
    { key = 'EncounterJournal', label = L['Adventure Guide'] },
    { key = 'Banners',          label = L['Banners'] },
    { key = 'CharacterFrame',   label = L['Character Frame'] },
    { key = 'Collections',      label = L['Collections'] },
    { key = 'Communities',      label = L['Guild & Communities'] },
    { key = 'GameMenu',         label = L['Game Menu'] },
    { key = 'GossipFrame',      label = L['Gossip Frame'] },
    { key = 'GroupFinder',      label = L['Group Finder'] },
    { key = 'HousingDashboard', label = L['Housing Dashboard'] },
    { key = 'InspectFrame',     label = L['Inspect Frame'] },
    { key = 'MacroFrame',       label = L['Macros'] },
    { key = 'MerchantFrame',    label = L['Merchant'] },
    { key = 'Menus',            label = L['Right-Click Menus'] },
    { key = 'PlayerSpells',     label = L['Spellbook & Talents'] },
    { key = 'Professions',      label = L['Professions'] },
    { key = 'QuestFrame',       label = L['Quest Frame'] },
    { key = 'ReadyCheck',       label = L['Ready Check'] },
    { key = 'Runeforge',        label = L['Runecarver'] },
    { key = 'StaticPopups',     label = L['Static Popups'] },
    { key = 'WorldMap',         label = L['Map & Quest Log'] },
}

local ADDON_TOGGLES = {
    { key = 'Ace3',               label = L['Ace3 Config Windows'] },
    { key = 'Baganator',          label = L['Baganator'] },
    { key = 'BigWigsKeystones',   label = L['BigWigs Keystones'] },
    { key = 'BigWigsPopups',      label = L['BigWigs Popups'] },
    { key = 'BigWigsQueueTimer',  label = L['BigWigs Queue Timer'] },
    { key = 'BugSack',            label = L['BugSack'] },
    { key = 'KeystoneLoot',       label = L['KeystoneLoot'] },
    { key = 'MMRTracker',         label = L['MMRTracker'] },
    { key = 'RaiderIO',           label = L['Raider.IO'] },
    { key = 'SimpleAddonManager', label = L['Simple Addon Manager'] },
    { key = 'TalentLoadoutsEx',   label = L['Talent Loadout Ex'] },
    { key = 'TeleportMenu',       label = L['Teleport Menu'] },
}

local GROWTH = {
    { value = 'UP',   text = L['Up'] },
    { value = 'DOWN', text = L['Down'] },
}

-- Skins with an anchor of their own, by sidebar item, key names their settings
local ANCHORED = {
    toasts = {
        key = 'Toasts',
        title = L['Toasts'],
        skin = L['Skin Toasts'],
        move = L['Move Toasts'],
        tooltip = L['Places the toasts on their own anchor, off keeps where Blizzard puts them.'],
        apply = 'UpdateToastAnchor',
    },
    lootRolls = {
        key = 'LootRolls',
        title = L['Loot Rolls'],
        skin = L['Skin Loot Rolls'],
        move = L['Move Loot Rolls'],
        tooltip = L['Places the loot rolls on their own anchor, off keeps where Blizzard puts them.'],
        apply = 'UpdateLootRollAnchor',
    },
}

local SIDEBAR = {
    { type = 'label', key = 'general',  text = L['General'] },
    { key = 'style',                    text = L['Style Settings'] },
    { key = 'font',                     text = L['Font Settings'] },
    { type = 'label', key = 'blizzard', text = L['Blizzard'] },
    { key = 'allFrames',                text = L['All Frames'] },
    { key = 'toasts',                   text = L['Toasts'] },
    { key = 'lootRolls',                text = L['Loot Rolls'] },
    { type = 'label', key = 'addons',   text = L['Addons'] },
    { key = 'allAddons',                text = L['All Addons'] },
}

local fontSizes = {
    { label = L['Tab Text'],   dbKey = 'FontTabSize' },
    { label = L['Panel Text'], dbKey = 'FontMediumSize' },
    { label = L['Search Box'], dbKey = 'FontEditBoxSize' },
}

---@param part NorskenCore.Apply
local function ApplySettings(part)
    Skinning:ApplySettings(part)
end

-- Skins only come off with a reload
---@param db table
---@param key string
---@param label string
---@param checked boolean
local function ToggleSkin(db, key, label, checked)
    db.Frames[key] = checked
    if checked then
        ApplySettings(Apply.All)
    else
        NRSKNUI.GUI:ReloadPrompt(format(L['Restoring the default %s requires a reload to take full effect.'], label))
    end
end

-- Style Settings
local function BuildStylePage(page, db)
    page:SetCondition('customAccent', function() return db.General.AccentMode == 'custom' end)

    -- Card 1: Frame Colors
    page:PremadeCard('BackdropColorsCard', {
        db = db.General,
        title = L['Frame Colors'],
        backdropKey = 'BackgroundColor',
        onChangeCallback = function() ApplySettings(Apply.Color) end,
    })

    -- Card 2: Skin Colors
    local colorCard = page:Card(L['Skin Colors'], 'all')
    local widgetRow = colorCard:Row(rowH)
    widgetRow:ColorPicker(L['Widget Border Color'], {
        width = 0.5,
        value = db.General.WidgetBorderColor,
        callback = function(r, g, b, a)
            db.General.WidgetBorderColor = { r, g, b, a }
            ApplySettings(Apply.Color)
        end,
    })
    widgetRow:ColorPicker(L['Widget Background Color'], {
        width = 0.5,
        value = db.General.WidgetBackgroundColor,
        callback = function(r, g, b, a)
            db.General.WidgetBackgroundColor = { r, g, b, a }
            ApplySettings(Apply.Color)
        end,
    })

    local glowRow = colorCard:Row(rowH)
    glowRow:ColorPicker(L['Widget Glow'], {
        width = 1,
        value = db.General.WidgetGlowColor,
        callback = function(r, g, b, a)
            db.General.WidgetGlowColor = { r, g, b, a }
            ApplySettings(Apply.Color)
        end,
    })

    colorCard:Separator()

    local accentRow = colorCard:Row(rowHL, 0)
    accentRow:Dropdown(L['Accent Mode'], {
        width = 0.5,
        options = NRSKNUI.ColorModeOptions,
        value = db.General.AccentMode,
        tooltip = L['Color used for the highlights and accents on the skinned frames.'],
        callback = function(key)
            db.General.AccentMode = key
            ApplySettings(Apply.Color)
            page:Refresh()
        end,
    })
    accentRow:ColorPicker(L['Custom Accent'], {
        width = 0.5,
        conditions = { 'customAccent' },
        value = db.General.CustomAccentColor,
        callback = function(r, g, b, a)
            db.General.CustomAccentColor = { r, g, b, a }
            ApplySettings(Apply.Color)
        end,
    })
end

-- Toggle cards
---@param card any Card the toggles are laid into, three per row
---@param specs table[] { key, label } pairs keyed under db.Frames
local function BuildToggleCard(card, db, specs)
    local count = #specs

    for i = 1, count, 3 do
        local row = card:Row(TOGGLE_ROW_HEIGHT, 0)

        for j = i, min(i + 2, count) do
            local spec = specs[j]

            row:SlimCheckbox(spec.label, {
                width = (1 / 3),
                value = db.Frames[spec.key] ~= false,
                callback = function(checked)
                    ToggleSkin(db, spec.key, spec.label, checked)
                end,
            })
        end
    end
end

-- Toasts and Loot Rolls
---@param spec table One of ANCHORED
local function BuildAnchoredPage(page, db, spec)
    local anchorDB = db[spec.key]
    page:SetCondition('moving', function() return anchorDB.Enabled end)

    local function ApplyAnchor()
        Skinning[spec.apply](Skinning)
    end

    -- Card 1: Toasts or Loot Rolls
    local skinCard = page:Card(spec.title, 'all')
    local toggleRow = skinCard:Row(rowHL, 0)
    toggleRow:Checkbox(spec.skin, {
        width = 0.5,
        value = db.Frames[spec.key] ~= false,
        callback = function(checked)
            ToggleSkin(db, spec.key, spec.title, checked)
        end,
    })
    toggleRow:Checkbox(spec.move, {
        width = 0.5,
        value = anchorDB.Enabled,
        tooltip = spec.tooltip,
        callback = function(checked)
            anchorDB.Enabled = checked
            ApplyAnchor()
            page:Refresh()
        end,
    })

    -- Card 2: Layout
    local layoutCard = page:Card(L['Layout'], 'moving')
    local layoutRow = layoutCard:Row(rowHL, 0)
    layoutRow:Dropdown(L['Growth Direction'], {
        width = 0.5,
        options = GROWTH,
        value = anchorDB.GrowthDirection,
        callback = function(key)
            anchorDB.GrowthDirection = key
            ApplyAnchor()
        end,
    })
    layoutRow:Slider(L['Spacing'], {
        width = 0.5,
        min = 0,
        max = 40,
        step = 1,
        value = anchorDB.Spacing,
        callback = function(value)
            anchorDB.Spacing = value
            ApplyAnchor()
        end,
    })

    -- Card 3: Position
    page:PremadeCard('PositionCard', {
        db = anchorDB,
        showAnchorFrameType = false,
        showStrata = false,
        onChangeCallback = ApplyAnchor,
    }, 'moving')
end

-- Font Settings
local function BuildFontPage(page, db)
    page:PremadeCard('FontSettingsCard', {
        db = db,
        fontSizes = fontSizes,
        fontSizeRange = { 8, 24 },
        includeSoftOutline = false,
        onChangeCallback = function() ApplySettings(Apply.Text) end,
    })
end

GUI:RegisterPage('frameSkins', {
    mode = 'tabs',
    search = {},
    sidebar = {
        items = SIDEBAR,
        default = 'style',
    },
    tabs = function()
        return {}
    end,
    build = function(page, _, itemKey)
        if NRSKNUI:ShouldNotLoadModule() then return end
        local db = NRSKNUI.Skinning.namespace.profile.BlizzardElements
        if not db then return end
        page:SetEnabled(function() return db.Enabled ~= false end)

        if itemKey == 'style' then
            BuildStylePage(page, db)
        elseif itemKey == 'font' then
            BuildFontPage(page, db)
        elseif itemKey == 'allFrames' then
            BuildToggleCard(page:Card(L['Blizzard Frames'], 'all'), db, BLIZZARD_TOGGLES)
        elseif ANCHORED[itemKey] then
            BuildAnchoredPage(page, db, ANCHORED[itemKey])
        elseif itemKey == 'allAddons' then
            BuildToggleCard(page:Card(L['Addons'], 'all'), db, ADDON_TOGGLES)
        end
    end,
})

-- The skins come off the frames only with a reload
NRSKNUI.ModuleHeader:OnToggle('Skinning', function(enabled)
    if enabled then
        ApplySettings(Apply.All)
        return
    end
    NRSKNUI.GUI:ReloadPrompt(L['Restoring the default frames requires a reload to take full effect.'])
end)
