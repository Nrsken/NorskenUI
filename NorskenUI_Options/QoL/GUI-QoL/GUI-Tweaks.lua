---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_QoL') then return end
---@class TweaksModule
local Tweaks = NRSKNUI:GetModule('Tweaks')
local Theme = NRSKNUI.Theme
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI
local rowHL = Theme.rowHeightLast
local rowH = Theme.rowHeight

local ipairs = ipairs

local function ApplySettings()
    Tweaks:ApplySettings()
end

GUI:RegisterPage('tweaks', {
    mode = 'clean',
    search = {},
    build = function(page)
        local db = NRSKNUI.Tweaks.db
        if not db then return end

        local ws = db.WhisperSounds
        page:SetEnabled(function() return db.Enabled end)
        page:SetCondition('whisperSounds', function() return ws.Enabled end)

        -- Card 1: Misc Tweaks
        local miscCard = page:Card(L['Misc Tweaks'], 'all')
        miscCard:Row(rowH):Checkbox(L['Fix Blizzard Bugs'], {
            width = 1,
            tooltip = L['On login, untracks hidden quests and completed achievements stuck in the tracker, and keeps the dressing room maximized after a reset.'],
            value = db.FixBlizzardBugs,
            callback = function(checked)
                db.FixBlizzardBugs = checked
                ApplySettings()
            end
        })

        miscCard:Separator()

        local confirmPopupsRow = miscCard:Row(rowHL, 0)
        confirmPopupsRow:Checkbox(L['Confirm Popups with Enter'], {
            width = 1,
            value = db.EnterAccept,
            callback = function(checked)
                db.EnterAccept = checked
                ApplySettings()
                if not checked then
                    NRSKNUI.GUI:ReloadPrompt(L['Disabling this setting requires a UI reload to take effect. Reload now?'])
                end
            end
        })

        -- Card 2: Whisper Sound Alerts
        local enableCard = page:Card(L['Whisper Sound Alerts'], 'all')
        local enableRow = enableCard:Row(rowHL, 0)
        enableRow:Checkbox(L['Enable Whisper Sounds'], {
            width = 1,
            value = ws.Enabled,
            callback = function(checked)
                ws.Enabled = checked
                ApplySettings()
                page:Refresh()
            end,
        })

        -- Card 3: Sound Selection
        local soundCard = page:Card(L['Sound Selection'], 'all')
        local sounds = {
            { label = L['Whisper Sound'],          dbKey = 'WhisperSound' },
            { label = L['Battle.net Whisper Sound'], dbKey = 'BNetWhisperSound', last = true },
        }

        for _, sound in ipairs(sounds) do
            local row = soundCard:Row(sound.last and rowHL or rowH, sound.last and 0 or nil)
            row:Dropdown(sound.label, {
                width = 1,
                media = 'sound',
                searchable = true,
                conditions = { 'whisperSounds' },
                value = ws[sound.dbKey],
                callback = function(key) ws[sound.dbKey] = key end,
            })
        end
    end,
})
