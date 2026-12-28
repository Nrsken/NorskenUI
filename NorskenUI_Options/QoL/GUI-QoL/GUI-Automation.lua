---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_QoL') then return end
---@class AutomationModule
local Automation = NRSKNUI:GetModule('Automation')
local Theme = NRSKNUI.Theme
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI
local rowHL = Theme.rowHeightLast

local overrideTag = '|cffffffff' .. '*' .. '|r'

local function ApplySettings()
    Automation:ApplySettings()
end

-- General Settings Tab
local function BuildGeneralSettingsTab(page, db)
    local overrideCard = page:Card(L['Override Key'], 'all')
    local overrideRow = overrideCard:Row(rowHL, 0)
    overrideRow:Dropdown(L['Override Key'], {
        width = 0.5,
        value = db.OverrideKey,
        options = {
            { text = L['Shift'], value = 'Shift' },
            { text = L['Alt'],   value = 'Alt' },
            { text = L['Ctrl'],  value = 'Ctrl' },
            { text = L['Cmd'],   value = 'Cmd' },
        },
        callback = function(key)
            db.OverrideKey = key
            ApplySettings()
        end
    })

    overrideRow:Dropdown(L['Override Behaviour'], {
        width = 0.5,
        value = db.OverrideMode,
        options = {
            { text = L['Hold to Skip'],   value = 'Block' },
            { text = L['Hold to Enable'], value = 'Require' },
        },
        callback = function(value)
            db.OverrideMode = value
            ApplySettings()
        end
    })

    overrideCard:Separator()

    local textRowSize = 32
    local infoRow = overrideCard:Row(textRowSize)
    infoRow:Text(GUI:AccentText(L['Override Info']), {
        width = 1,
        height = textRowSize,
        autoHeight = true,
        bgMode = 'hide',
        text = GUI:AccentText('• ') ..
            L['Automation features that has override support are marked with'] .. ' ' .. overrideTag,
    })
end

-- Cinematics & Dialogs Settings Tab
local function BuildCinematicsSettingsTab(page, db)
    page:Card(L['Cinematics & Dialogs'], 'all'):SettingRows(db, {
        {
            key = 'SkipCinematics',
            label = L['Auto Skip Cinematics & Movies'],
        },
        {
            key = 'HideHelptips',
            label = L['Auto Hide Spammy Tutorial Helptips'],
        },
    }, ApplySettings)
end

-- Merchant Settings Tab
local function BuildMerchantSettingsTab(page, db)
    page:Card(L['Merchant Automation'], 'all'):SettingRows(db, {
        {
            key = 'AutoSellJunk',
            label = L['Auto Sell Junk/Grey Items'] .. ' ' .. overrideTag,
        },
        {
            key = 'AutoRepair',
            label = L['Auto Repair Gear'] .. ' ' .. overrideTag,
        },
        {
            key = 'UseGuildFunds',
            label = L['Use Guild Funds for Repair'],
            conditions = { 'autoRepair' },
        },
    }, ApplySettings)
end

-- Group Finder Settings Tab
local function BuildGroupFinderSettingsTab(page, db)
    page:Card(L['Group Finder'], 'all'):SettingRows(db, {
        {
            key = 'AutoRoleCheck',
            label = L['Auto Accept Group Finder Role Check'] .. ' ' .. overrideTag,
            tooltip = L['Role based on selected roles in the Group Finder.'],
        },
    }, ApplySettings)

    page:Card(L['Group Invites'], 'all'):SettingRows(db, {
        {
            key = 'AutoAcceptInvites',
            label = L['Auto Accept Group Invites'] .. ' ' .. overrideTag,
        },
        {
            key = 'AutoAcceptInvitesFriends',
            label = L['From Friends'],
            tooltip = L['Battle.net and character friends.'],
            conditions = { 'autoAcceptInvites' },
        },
        {
            key = 'AutoAcceptInvitesGuild',
            label = L['From Guild Members'],
            conditions = { 'autoAcceptInvites' },
        },
        {
            key = 'AutoAcceptInvitesSelf',
            label = L['From Self'],
            tooltip = L['Your own characters on other accounts, once each has logged in with NorskenUI.'],
            conditions = { 'autoAcceptInvites' },
        },
    }, ApplySettings)
end

-- Convenience Settings Tab
local function BuildConvenienceSettingsTab(page, db)
    page:Card(L['Convenience'], 'all'):SettingRows(db, {
        {
            key = 'AutoFillDelete',
            label = L['Auto-Fill DELETE Text'],
        },
        {
            key = 'AutoLoot',
            label = L['Auto Loot'],
        },
        {
            key = 'FastLoot',
            label = L['Fast Loot'],
            conditions = { 'autoLoot' },
        },
    }, ApplySettings)
end

-- Quests Settings Tab
local function BuildQuestsSettingsTab(page, db)
    page:Card(L['Quests'], 'all'):SettingRows(db, {
        {
            key = 'AutoAcceptRegular',
            label = L['Auto Accept Regular Quests'] .. ' ' .. overrideTag,
        },
        {
            key = 'AutoAcceptEvent',
            label = L['Auto Accept Event Quests'] .. ' ' .. overrideTag,
        },
        {
            key = 'AutoAcceptDaily',
            label = L['Auto Accept Daily Quests'] .. ' ' .. overrideTag,
        },
        {
            key = 'AutoAcceptWeekly',
            label = L['Auto Accept Weekly Quests'] .. ' ' .. overrideTag,
        },
        {
            key = 'AutoCompleteQuest',
            label = L['Auto Complete Quests'] .. ' ' .. overrideTag,
            tooltip = L['Automatically complete and turn in quests when there is no reward choice.'],
        },
        {
            key = 'AutoQuestGossip',
            label = L['Auto Select Quest Dialog'] .. ' ' .. overrideTag,
            tooltip = L['Automatically picks the |cffffffff(Quest)|r dialog option when an NPC offers only one.'],
        },
        {
            key = 'AutoDelveGossip',
            label = L['Auto Select Delve Dialog'] .. ' ' .. overrideTag,
            tooltip = L['Automatically picks the |cffffffff(Delve)|r dialog option when an NPC offers only one.'],
        },
        {
            key = 'AutoBonusRollQuest',
            label = L['Auto Bonus Roll Quest'] .. ' ' .. overrideTag,
            tooltip = L['Automatically accept and complete the weekly |cffffffffBonus Roll|r quest from Decimus.'],
        },
        {
            key = 'AutoBonusRollMode',
            label = L['Auto Bonus Roll Mode'],
            options = {
                { text = L['Gold'],  value = 'Gold' },
                { text = L['Marl'],  value = 'Marl' },
                { text = L['Crest'], value = 'Crest' },
            },
            conditions = { 'bonusRollQuest' },
        },
    }, ApplySettings)
end

GUI:RegisterPage('automation', {
    mode = 'tabs',
    search = {},
    tabs = {
        { id = 'general',     text = L['General Settings'] },
        { id = 'cinematics',  text = L['Cinematics & Dialogs'] },
        { id = 'merchant',    text = L['Merchant'] },
        { id = 'groupFinder', text = L['Group Finder'] },
        { id = 'convenience', text = L['Convenience'] },
        { id = 'quests',      text = L['Quests'] },
    },
    build = function(page, tabId)
        local db = NRSKNUI.Automation.db
        if not db then return end
        page:SetEnabled(function() return db.Enabled end)
        page:SetCondition('bonusRollQuest', function() return db.AutoBonusRollQuest end)
        page:SetCondition('autoRepair', function() return db.AutoRepair end)
        page:SetCondition('autoLoot', function() return db.AutoLoot end)
        page:SetCondition('autoAcceptInvites', function() return db.AutoAcceptInvites end)

        if tabId == 'general' then
            BuildGeneralSettingsTab(page, db)
        elseif tabId == 'cinematics' then
            BuildCinematicsSettingsTab(page, db)
        elseif tabId == 'merchant' then
            BuildMerchantSettingsTab(page, db)
        elseif tabId == 'groupFinder' then
            BuildGroupFinderSettingsTab(page, db)
        elseif tabId == 'convenience' then
            BuildConvenienceSettingsTab(page, db)
        elseif tabId == 'quests' then
            BuildQuestsSettingsTab(page, db)
        end
    end,
})
