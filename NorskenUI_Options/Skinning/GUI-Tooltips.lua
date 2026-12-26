---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_Skinning') then return end
---@class TooltipsModule
local Tooltips = NRSKNUI:GetModule('Tooltips', true)
local Theme = NRSKNUI.Theme
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI
local rowHL = Theme.rowHeightLast
local rowH = Theme.rowHeight

local modOptions = {
    { key = 'SHIFT', text = L['Shift'] },
    { key = 'CTRL', text = L['Ctrl'] },
    { key = 'ALT', text = L['Alt'] },
}

local function ApplySettings()
    if Tooltips then
        Tooltips:ApplySettings()
    end
end

-- General Settings Tab
local function BuildGeneralSettingsTab(page, db)
    -- Card 1: Override Key
    local overrideCard = page:Card(L['Override Key'], 'all')
    -- The card's title names it, so the text runs without a label of its own
    local inforRowHeight = 68
    local overrideKeyRow = overrideCard:Row(inforRowHeight, 0)
    overrideKeyRow:Text(nil, {
        text = L['This key is used to temporarily show: '] .. '\n' ..
            GUI:AccentText('  • ') .. L['Tooltips in combat'] .. '\n' ..
            GUI:AccentText('  • ') .. L['Mount tooltips on mounted players'],
        width = 0.5,
        tooltip = L['The key that must be held down to temporarily show tooltips while in combat.'],
        autoHeight = true,
    })
    overrideKeyRow:Dropdown(L['Override Key'], {
        width = 0.5,
        options = modOptions,
        conditions = { 'combatHide' },
        value = db.Mod,
        callback = function(key) db.Mod = key end,
    })

    -- Card 2: General
    local generalCard = page:Card(L['General Settings'], 'all')
    generalCard:SettingRows(db, {
        {
            key = 'SkinAuraContainer',
            label = L['Skin Aura Container Tooltips'],
        },
    }, function()
        GUI:ReloadPrompt(L['Changing the aura container skin requires a reload to take full effect.'])
    end)
    generalCard:SettingRows(db, {
        {
            key = 'ShowAuraContainerSpellID',
            label = L['Show Spell ID On Aura Container Tooltips'],
        },
        {
            key = 'HideThreatLine',
            label = L['Hide Threat Line'],
            tooltip = L['Hides the current threat line on tooltips for units that you are in combat with.'],
        },
        {
            key = 'ShowMountInfo',
            label = L['Show Mount'],
            tooltip = L['Shows the mount a player is currently riding on their tooltip when holding shift.'],
        },
        {
            key = 'ShowItemQualityBorder',
            label = L['Item Quality Borders'],
            tooltip = L['Color tooltip borders by item quality, falls back to the border color for everything else.'],
        },
    }, ApplySettings)

    -- Card 3: Backdrop
    page:PremadeCard('BackdropColorsCard', { db = db, title = L['Backdrop'], backdropKey = 'BackgroundColor', onChangeCallback = ApplySettings })
end

-- StatusBar Settings Tab
local function BuildStatusBarSettingsTab(page, db)
    page:SetCondition('statusBarShow', function() return db.ShowStatusBar end)
    page:SetCondition('customBar', function() return db.ShowStatusBar and not db.UseGlobalBar end)

    local statusCard = page:Card(L['StatusBar Settings'], 'all')
    local showRow = statusCard:Row(rowH)
    showRow:Checkbox(L['Show StatusBar'], {
        width = 1,
        value = db.ShowStatusBar,
        tooltip = L['Toggles health statusbar on unit tooltips.'],
        callback = function(checked)
            db.ShowStatusBar = checked
            ApplySettings()
            page:Refresh()
        end,
    })

    statusCard:Separator()

    local barRow = statusCard:Row(rowHL, 0)
    barRow:Checkbox(L['Use Global Bar'], {
        width = 0.5,
        conditions = { 'statusBarShow' },
        value = db.UseGlobalBar,
        callback = function(checked)
            db.UseGlobalBar = checked
            ApplySettings()
            page:Refresh()
        end,
    })
    barRow:Dropdown(L['Bar Texture'], {
        width = 0.5,
        media = 'statusbar',
        searchable = true,
        conditions = { 'customBar' },
        value = db.StatusBarTexture,
        callback = function(key)
            db.StatusBarTexture = key
            ApplySettings()
        end,
    })
end

-- Combat Visibility Tab
local function BuildCombatSettingsTab(page, db)
    page:SetCondition('combatHide', function() return db.HideInCombat end)

    local combatCard = page:Card(L['Combat Visibility'], 'all')
    combatCard:SettingRows(db, {
        {
            key = 'HideInCombat',
            label = L['Hide Tooltips in Combat'],
            tooltip = L['Hides the selected tooltip types during combat. Hold the override key to temporarily show them.'],
        },
    })
    combatCard:SettingRows(db.HideInCombatTypes, {
        {
            key = 'Units',
            label = L['Units'],
            conditions = { 'combatHide' },
        },
        {
            key = 'Items',
            label = L['Items'],
            tooltip = L['Includes toys and equipment sets.'],
            conditions = { 'combatHide' },
        },
        {
            key = 'Spells',
            label = L['Spells'],
            tooltip = L['Includes mounts, macros and flyouts.'],
            conditions = { 'combatHide' },
        },
        {
            key = 'Auras',
            label = L['Auras'],
            conditions = { 'combatHide' },
        },
    })
end

-- Font Settings Tab
local function BuildFontSettingsTab(page, db)
    page:PremadeCard('FontSettingsCard', {
        db = db,
        includeSoftOutline = false,
        onChangeCallback = ApplySettings,
        fontSizes = {
            { label = L['Header Text'], dbKey = 'HeaderTextSize' },
            { label = L['Normal Text'], dbKey = 'TextSize' },
            { label = L['Small Text'], dbKey = 'TextSmallSize' },
        },
    })
end

-- Position Settings Tab
local function BuildPositionSettingsTab(page, db)
    page:PremadeCard('PositionCard', { db = db, showAnchorFrameType = false, showStrata = false, onChangeCallback = ApplySettings, })
end

GUI:RegisterPage('tooltip', {
    mode = 'tabs',
    search = {},
    tabs = {
        { id = 'general', text = L['General Settings'] },
        { id = 'statusbar', text = L['StatusBar Settings'] },
        { id = 'combat', text = L['Combat Visibility'] },
        { id = 'font', text = L['Font Settings'] },
        { id = 'position', text = L['Position Settings'] },
    },
    build = function(page, tabId)
        local db = NRSKNUI.Skinning.namespace.profile.Tooltips
        if not db then return end
        page:SetEnabled(function() return db.Enabled ~= false end)

        if tabId == 'general' then
            BuildGeneralSettingsTab(page, db)
        elseif tabId == 'statusbar' then
            BuildStatusBarSettingsTab(page, db)
        elseif tabId == 'combat' then
            BuildCombatSettingsTab(page, db)
        elseif tabId == 'font' then
            BuildFontSettingsTab(page, db)
        elseif tabId == 'position' then
            BuildPositionSettingsTab(page, db)
        end
    end,
})

-- Blizzard's tooltip look comes back only with a reload
NRSKNUI.ModuleHeader:OnToggle('Tooltips', function(enabled)
    if enabled then return end

    NRSKNUI.GUI:ReloadPrompt(L['Enabling Blizzard UI elements requires a reload to take full effect.'])
end)
