---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_QoL') then return end
---@class TweaksModule
local Tweaks = NRSKNUI:GetModule('Tweaks')
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI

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
        page:Card(L['Misc Tweaks'], 'all')
            :SettingRows(db, {
                {
                    key = 'FixBlizzardBugs',
                    label = L['Fix Blizzard Bugs'],
                    tooltip = L['On login, untracks hidden quests and completed achievements stuck in the tracker, and keeps the dressing room maximized after a reset.'],
                },
            }, ApplySettings)
            :SettingRows(db, {
                { key = 'EnterAccept', label = L['Confirm Popups with Enter'] },
            }, function()
                ApplySettings()
                if not db.EnterAccept then
                    GUI:ReloadPrompt(L['Disabling this setting requires a UI reload to take effect. Reload now?'])
                end
            end)

        -- Card 2: Whisper Sound Alerts
        page:Card(L['Whisper Sound Alerts'], 'all')
            :SettingRows(ws, {
                { key = 'Enabled', label = L['Enable Whisper Sounds'] },
            }, ApplySettings)
            :SettingRows(ws, {
                { key = 'WhisperSound',     label = L['Whisper Sound'],            media = 'sound', conditions = { 'whisperSounds' } },
                { key = 'BNetWhisperSound', label = L['Battle.net Whisper Sound'], media = 'sound', conditions = { 'whisperSounds' } },
            })
    end,
})
