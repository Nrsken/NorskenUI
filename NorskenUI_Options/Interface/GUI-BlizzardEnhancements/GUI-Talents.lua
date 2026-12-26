---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_Interface') then return end
local Apply = NRSKNUI.Enum.Apply
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI

local function Update()
    NRSKNUI.Talents:ApplySettings(Apply.Visibility)
end

---@param page table
---@param db NRSKNUI.DBProfile.Miscellaneous.Talents
local function BuildTab(page, db)
    page:SetEnabled(function() return db.Enabled end)

    -- Card 1: Talents
    page:Card(L['Talents'], 'all'):SettingRows(db, {
        {
            key = 'SpecButtons',
            label = L['Spec Buttons'],
            tooltip = L['Buttons on the talent tree that switch your specialization.'],
        },
        {
            key = 'HeroSwitch',
            label = L['Hero Talent Switch'],
            tooltip = L['Right-click the hero talent button to switch to your other hero talents.'],
        },
        {
            key = 'HideLearnMessages',
            label = L['Hide Learned Spell Messages'],
            tooltip = L['Hides the learned and unlearned spell lines in chat, level ups included.'],
        },
    }, Update)
end

GUI:RegisterPage('talents', {
    mode = 'clean',
    search = {},
    build = function(page)
        local db = NRSKNUI.Talents.db
        if not db then return end

        BuildTab(page, db)
    end,
})
