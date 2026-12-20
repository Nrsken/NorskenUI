---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_Combat') then return end
local Apply = NRSKNUI.Enum.Apply
local Theme = NRSKNUI.Theme
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI
local rowHL = Theme.rowHeightLast
local rowH = Theme.rowHeight

local ipairs = ipairs

local CATEGORY_LABELS = {
    stun = L['Stuns'],
    incapacitate = L['Incapacitates'],
    disorient = L['Disorients'],
    silence = L['Silences'],
    root = L['Roots'],
    disarm = L['Disarms'],
    knockback = L['Knockbacks'],
    taunt = L['Taunts'],
}

---@param part NorskenCore.Apply
local function Update(part)
    NRSKNUI.HealerCCSound:ApplySettings(part)
end

GUI:RegisterPage('healerCCSound', {
    mode = 'clean',
    search = {},
    build = function(page)
        local db = NRSKNUI.HealerCCSound.db
        if not db then return end

        page:SetEnabled(function() return db.Enabled end)

        -- Card 1: Sound
        local soundCard = page:Card(L['Sound'], 'all')
        NRSKNUI.GUISounds.SoundRow(soundCard, {
            label = L['Sound'],
            db = db,
            soundKey = 'Sound',
            channelKey = 'Channel',
            set = function(key, value)
                db[key] = value
                Update(Apply.Look)
            end,
        })

        -- Each change registers every sound again
        soundCard:Row(rowHL, 0):Slider(L['Throttle'], {
            width = 1,
            min = 0,
            max = 5,
            step = 0.5,
            value = db.Throttle,
            tooltip = L['Seconds before the same spell can play the sound again, for CC that keeps reapplying.'],
            callbackOnRelease = true,
            callback = function(value)
                db.Throttle = value
                Update(Apply.Visibility)
            end,
        })

        -- Card 2: Crowd Control, two to a row
        local categories = NRSKNUI.HealerCCSound.CATEGORIES
        local ccCard = page:Card(L['Crowd Control'], 'all')
        local row
        for index, category in ipairs(categories) do
            if index % 2 == 1 then
                if index + 1 >= #categories then
                    row = ccCard:Row(rowHL, 0)
                else
                    row = ccCard:Row(rowH)
                end
            end
            row:Checkbox(CATEGORY_LABELS[category], {
                width = 0.5,
                value = db.Categories[category],
                callback = function(checked)
                    db.Categories[category] = checked
                    Update(Apply.Visibility)
                end,
            })
        end
    end,
})
