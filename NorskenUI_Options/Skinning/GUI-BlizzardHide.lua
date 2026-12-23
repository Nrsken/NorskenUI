---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_Skinning') then return end
---@class BlizzardHideModule
local BlizzardHide = NRSKNUI:GetModule('BlizzardHide')
local Apply = NRSKNUI.Enum.Apply
local Theme = NRSKNUI.Theme
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI
local rowHL = Theme.rowHeightLast
local rowH = Theme.rowHeight

local ipairs = ipairs

local HIDES = {
    { label = L['Hide Bag Bar'],            dbKey = 'HideBags' },
    { label = L['Hide Talking Head Frame'], dbKey = 'HideTalkingHead' },
    { label = L['Hide Boss Banner'],        dbKey = 'HideBossBanner' },
}

local searchTerms = {}
for index, hide in ipairs(HIDES) do
    searchTerms[index] = hide.label
end

GUI:RegisterPage('blizzardHide', {
    mode = 'clean',
    search = searchTerms,
    build = function(page)
        if NRSKNUI:ShouldNotLoadModule() then return end
        local db = NRSKNUI.Skinning.namespace.profile.BlizzardHide
        if not db then return end

        page:SetEnabled(function() return db.Enabled end)

        -- Card 1: Hide Misc Elements
        local hideCard = page:Card(L['Hide Misc Elements'], 'all')
        for index, hide in ipairs(HIDES) do
            local last = index == #HIDES
            if index > 1 then
                hideCard:Separator()
            end

            local row = hideCard:Row(last and rowHL or rowH, last and 0 or nil)
            row:Checkbox(hide.label, {
                width = 1,
                value = db[hide.dbKey],
                callback = function(checked)
                    db[hide.dbKey] = checked
                    BlizzardHide:ApplySettings(Apply.Visibility)
                end,
            })
        end
    end,
})
