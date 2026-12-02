---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_Interface') then return end
local Apply = NRSKNUI.Enum.Apply
local Theme = NRSKNUI.Theme
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI
local rowHL = Theme.rowHeightLast
local rowH = Theme.rowHeight

local function Update()
    NRSKNUI.Talents:ApplySettings(Apply.Visibility)
end

---@param page table
---@param db NRSKNUI.DBProfile.Miscellaneous.Talents
local function BuildTab(page, db)
    page:SetEnabled(function() return db.Enabled end)

    -- Card 1: Talents
    local talentsCard = page:Card(L['Talents'], 'all')
    local buttonsRow = talentsCard:Row(rowH)
    buttonsRow:Checkbox(L['Spec Buttons'], {
        width = 0.5,
        value = db.SpecButtons,
        tooltip = L['Buttons on the talent tree that switch your specialization.'],
        callback = function(checked)
            db.SpecButtons = checked
            Update()
        end,
    })
    buttonsRow:Checkbox(L['Hero Talent Switch'], {
        width = 0.5,
        value = db.HeroSwitch,
        tooltip = L['Right-click the hero talent button to switch to your other hero talents.'],
        callback = function(checked)
            db.HeroSwitch = checked
            Update()
        end,
    })

    local chatRow = talentsCard:Row(rowHL, 0)
    chatRow:Checkbox(L['Hide Learned Spell Messages'], {
        width = 0.5,
        value = db.HideLearnMessages,
        tooltip = L['Hides the learned and unlearned spell lines in chat, level ups included.'],
        callback = function(checked)
            db.HideLearnMessages = checked
            Update()
        end,
    })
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
