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
    NRSKNUI.QueueTimer:ApplySettings(part)
end

---@param page table
---@param db NRSKNUI.DBProfile.QueueTimer
local function BuildGeneralTab(page, db)
    page:SetCondition('countdown', function() return db.Countdown end)
    page:SetCondition('queuedText', function() return db.QueuedText end)

    -- Card 1: Ready Popup
    local popupCard = page:Card(L['Ready Popup'], 'all')
    popupCard:Row(rowH):Checkbox(L['Countdown'], {
        width = 1,
        value = db.Countdown,
        tooltip = L['The time left to accept, in place of the popup title.'],
        callback = function(checked)
            db.Countdown = checked
            Update(Apply.Visibility)
            page:Refresh()
        end,
    })

    popupCard:Row(rowH):Checkbox(L['Alarm Sound'], {
        width = 1,
        value = db.CountdownSound,
        tooltip = L['Plays at 20, 10 and 5 seconds left.'],
        conditions = { 'countdown' },
        callback = function(checked)
            db.CountdownSound = checked
        end,
    })

    popupCard:Separator()

    popupCard:Row(rowH):ColorPicker(L['Over 20 Seconds'], {
        width = 1,
        value = db.SafeColor,
        conditions = { 'countdown' },
        callback = function(r, g, b, a)
            db.SafeColor = { r, g, b, a }
            Update(Apply.Color)
        end,
    })

    popupCard:Row(rowH):ColorPicker(L['Under 20 Seconds'], {
        width = 1,
        value = db.HurryColor,
        conditions = { 'countdown' },
        callback = function(r, g, b, a)
            db.HurryColor = { r, g, b, a }
            Update(Apply.Color)
        end,
    })

    popupCard:Row(rowHL, 0):ColorPicker(L['Under 10 Seconds'], {
        width = 1,
        value = db.UrgentColor,
        conditions = { 'countdown' },
        callback = function(r, g, b, a)
            db.UrgentColor = { r, g, b, a }
            Update(Apply.Color)
        end,
    })

    -- Card 2: Queued Text
    local queuedCard = page:Card(L['Queued Text'], 'all')
    queuedCard:Row(rowH):Checkbox(L['Queued Text'], {
        width = 1,
        value = db.QueuedText,
        tooltip = L['Each queue with its average wait and time in queue.'],
        callback = function(checked)
            db.QueuedText = checked
            Update(Apply.Visibility)
            page:Refresh()
        end,
    })

    queuedCard:Row(rowH):ColorPicker(L['Queue Name'], {
        width = 1,
        value = db.TitleColor,
        conditions = { 'queuedText' },
        callback = function(r, g, b, a)
            db.TitleColor = { r, g, b, a }
            Update(Apply.Color)
        end,
    })

    queuedCard:Row(rowHL, 0):ColorPicker(L['Text Color'], {
        width = 1,
        value = db.TextColor,
        conditions = { 'queuedText' },
        callback = function(r, g, b, a)
            db.TextColor = { r, g, b, a }
            Update(Apply.Color)
        end,
    })
end

GUI:RegisterPage('queueTimer', {
    mode = 'tabs',
    search = {},
    tabs = {
        { id = 'general', text = L['General Settings'] },
        { id = 'font', text = L['Font Settings'] },
        { id = 'position', text = L['Position Settings'] },
    },
    build = function(page, tabId)
        local db = NRSKNUI.QueueTimer.db
        if not db then return end

        page:SetEnabled(function() return db.Enabled end)

        if tabId == 'general' then
            BuildGeneralTab(page, db)
        elseif tabId == 'font' then
            page:PremadeCard('FontSettingsCard', { db = db, onChangeCallback = Update })
        elseif tabId == 'position' then
            page:PremadeCard('PositionCard', { db = db, showAnchorFrameType = true, showStrata = true, onChangeCallback = Update })
        end
    end,
})
