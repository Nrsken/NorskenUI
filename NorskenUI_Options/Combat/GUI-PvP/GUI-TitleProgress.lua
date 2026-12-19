---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_Combat') then return end
local Apply = NRSKNUI.Enum.Apply
local Theme = NRSKNUI.Theme
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI
local rowHL = Theme.rowHeightLast
local rowH = Theme.rowHeight

---@param part NorskenCore.Apply
local function Update(part)
    NRSKNUI.TitleProgress:ApplySettings(part)
end

GUI:RegisterPage('titleProgress', {
    mode = 'clean',
    search = {},
    build = function(page)
        local db = NRSKNUI.TitleProgress.db
        if not db then return end

        page:SetEnabled(function() return db.Enabled end)

        -- Card 1: Rated Rows
        local rowsCard = page:Card(L['Rated Rows'], 'all')
        rowsCard:Row(rowH):Checkbox(L['3v3 Gladiator'], {
            width = 1,
            value = db.Gladiator,
            tooltip = L['Wins toward Gladiator on the 3v3 row.'],
            callback = function(checked)
                db.Gladiator = checked
                Update(Apply.Visibility)
            end,
        })

        rowsCard:Row(rowH):Checkbox(L['Solo Shuffle Legend'], {
            width = 1,
            value = db.Legend,
            tooltip = L['Round wins toward Legend on the Solo Shuffle row.'],
            callback = function(checked)
                db.Legend = checked
                Update(Apply.Visibility)
            end,
        })

        rowsCard:Row(rowHL, 0):Checkbox(L['Blitz Strategist'], {
            width = 1,
            value = db.Strategist,
            tooltip = L['Wins toward Strategist on the Battleground Blitz row.'],
            callback = function(checked)
                db.Strategist = checked
                Update(Apply.Visibility)
            end,
        })

        -- Card 2: Text Colors
        local colorCard = page:Card(L['Text Colors'], 'all')
        colorCard:Row(rowH):ColorPicker(L['Cannot Progress'], {
            width = 1,
            value = db.CannotProgressColor,
            callback = function(r, g, b, a)
                db.CannotProgressColor = { r, g, b, a }
                Update(Apply.Color)
            end,
        })

        colorCard:Row(rowH):ColorPicker(L['Progressing'], {
            width = 1,
            value = db.ProgressingColor,
            callback = function(r, g, b, a)
                db.ProgressingColor = { r, g, b, a }
                Update(Apply.Color)
            end,
        })

        colorCard:Row(rowHL, 0):ColorPicker(L['Completed'], {
            width = 1,
            value = db.CompletedColor,
            callback = function(r, g, b, a)
                db.CompletedColor = { r, g, b, a }
                Update(Apply.Color)
            end,
        })
    end,
})
