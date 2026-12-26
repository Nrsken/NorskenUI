---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_Interface') then return end
local Apply = NRSKNUI.Enum.Apply
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI

local function Update()
    NRSKNUI.Macros:ApplySettings(Apply.Visibility)
end

GUI:RegisterPage('macros', {
    mode = 'clean',
    search = {},
    build = function(page)
        local db = NRSKNUI.Macros.db
        if not db then return end

        page:SetEnabled(function() return db.Enabled end)

        -- Card 1: Macros
        page:Card(L['Macros'], 'all'):SettingRows(db, {
            {
                key = 'IconSearch',
                label = L['Icon Search'],
                tooltip = L['A search box in the macro icon picker, for spell names, icon names and IDs.'],
            },
            {
                key = 'IconNames',
                label = L['Icon Names'],
                tooltip = L['Shows the name and ID of the icon you hover in the macro icon picker.'],
            },
        }, Update)
    end,
})
