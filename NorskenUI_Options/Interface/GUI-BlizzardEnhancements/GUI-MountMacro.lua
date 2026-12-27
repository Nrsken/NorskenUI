---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_Interface') then return end
local Apply = NRSKNUI.Enum.Apply
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI

local function Update()
    NRSKNUI.MountMacro:ApplySettings(Apply.Visibility)
end

GUI:RegisterPage('mountMacro', {
    mode = 'clean',
    search = {},
    build = function(page)
        local db = NRSKNUI.MountMacro.db
        if not db then return end

        page:SetEnabled(function() return db.Enabled end)

        -- Card 1: Mount Macro
        page:Card(L['Mount Macro'], 'all'):SettingRows(db, {
            {
                key = 'RowMarks',
                label = L['Mount Marks'],
                tooltip = L['Marks the mounts your macro uses in the mount list.'],
            },
        }, Update)
    end,
})
