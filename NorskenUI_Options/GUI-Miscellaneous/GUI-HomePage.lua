---@class NorskenUI
local NRSKNUI = _G.NorskenUI
local SharedPages = NRSKNUI.GUISharedPages
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI

GUI:RegisterPage('homePage', {
    mode = 'clean',
    search = {},
    build = function(page)
        local db = NRSKNUI.db.profile
        if not db then return end

        -- Card 1: Welcome
        SharedPages:WelcomeCard(page, NRSKNUI, L['Welcome to NorskenUI'], {
            L['Active Profile: '] .. GUI:AccentText(NRSKNUI.db:GetCurrentProfile()),
        })

        -- Card 2: Settings
        local settings = page:Card(L['Settings'])
        SharedPages:AddonSettings(settings, NRSKNUI)
        settings:SettingRows(db.Minimap, {
            { key = 'hideMessage', label = L['Hide Login Message'] },
        })
        settings:SettingRows(db.UseElvUI, {
            {
                key = 'Enabled',
                label = L['Use ElvUI Skinning'],
                tooltip = L['Disables all skinning modules when ElvUI is loaded, the rest of the addon keeps working.'],
            },
        }, function() GUI:ReloadPrompt(NRSKNUI.GUIFrame.ReloadText) end)

        -- Card 3: Help & Support
        SharedPages:SupportCard(page, NRSKNUI)
    end,
})
