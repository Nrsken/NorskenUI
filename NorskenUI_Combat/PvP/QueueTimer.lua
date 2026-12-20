---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class QueueTimerModule
local QueueTimer = NRSKNUI:GetModule('QueueTimer')
local Anchors = NRSKNUI.Anchors
local L = NRSKNUI.Libs.AL
function QueueTimer:UpdateDB() self.db = self.namespace.profile end

local GetBattlefieldEstimatedWaitTime = GetBattlefieldEstimatedWaitTime
local GetBattlefieldPortExpiration = GetBattlefieldPortExpiration
local GetBattlefieldTimeWaited = GetBattlefieldTimeWaited
local GetBattlefieldStatus = GetBattlefieldStatus
local GetMaxBattlefieldID = GetMaxBattlefieldID
local hooksecurefunc = hooksecurefunc
local CreateFrame = CreateFrame
local format = string.format
local tconcat = table.concat
local PlaySound = PlaySound
local UIParent = UIParent
local wipe = table.wipe
local ipairs = ipairs

local LFG_STATISTIC_AVERAGE_WAIT = LFG_STATISTIC_AVERAGE_WAIT
local TIME_IN_QUEUE = TIME_IN_QUEUE
local SOUNDKIT = SOUNDKIT

local TIME_FORMAT = 'MM:SS'
local UPDATE_INTERVAL = 0.2

-- Ready popup --

-- The time left turns the hurry color under the first and urgent under the second
local HURRY_SECONDS = 20
local URGENT_SECONDS = 10
local ALARM_SECONDS = { 20, 10, 5 }

local countdown ---@type Frame?
local countdownText ---@type FontString?
local readyIndex ---@type number?
local lastSeconds ---@type number?

local function UpdateCountdown()
    local db = QueueTimer.db
    local seconds = GetBattlefieldPortExpiration(readyIndex)
    local color = db.SafeColor
    if seconds <= URGENT_SECONDS then
        color = db.UrgentColor
    elseif seconds <= HURRY_SECONDS then
        color = db.HurryColor
    end
    countdownText:SetFormattedText(L['Expires in %s'], NRSKNUI:ColorText(NRSKNUI:FormatTime(seconds, TIME_FORMAT), color))

    if db.CountdownSound and lastSeconds then
        for _, alarm in ipairs(ALARM_SECONDS) do
            if lastSeconds > alarm and seconds <= alarm then
                PlaySound(SOUNDKIT.ALARM_CLOCK_WARNING_3, 'Master')
                break
            end
        end
    end
    lastSeconds = seconds
end

local function OnCountdownHide()
    PVPReadyDialog.label:SetAlpha(1)
    lastSeconds = nil
end

-- Blizzard runs it for every status update while a queue waits to be accepted
---@param index number
local function ShowCountdown(_, index)
    readyIndex = index
    if not QueueTimer:IsEnabled() or not QueueTimer.db.Countdown then return end

    if not countdown then
        local label = PVPReadyDialog.label
        countdown = CreateFrame('Frame', nil, PVPReadyDialog)
        countdown:SetAllPoints()
        countdownText = countdown:CreateFontString(nil, 'OVERLAY')
        countdownText:SetFontObject(label:GetFontObject())
        countdownText:SetPoint('TOP', label, 'TOP')
        countdownText:SetWidth(PVPReadyDialog:GetWidth())
        countdown:SetScript('OnHide', OnCountdownHide)
        countdown:NCApplyOnUpdate(UPDATE_INTERVAL, UpdateCountdown)
    end
    -- Ours takes the label's place, Blizzard's text stays as it is
    PVPReadyDialog.label:SetAlpha(0)
    countdown:Show()
    UpdateCountdown()
end

-- Queued text --

local PREVIEW_NAME = 'Rated Battleground Blitz'
local PREVIEW_LINES = '\n' .. format(LFG_STATISTIC_AVERAGE_WAIT, '10:30') .. '\n' .. format(TIME_IN_QUEUE, '09:12')

local queued = {} ---@type number[] battlefield indexes waiting in a queue
local lines = {} ---@type string[]
local isPreview = false
local hooked = false
local frame ---@type Frame?
local queueText ---@type FontString?

local function RenderQueues()
    local db = QueueTimer.db
    local text
    if isPreview then
        text = NRSKNUI:ColorText(PREVIEW_NAME, db.TitleColor) .. PREVIEW_LINES
    elseif #queued == 0 then
        frame:Hide()
        return
    else
        wipe(lines)
        for _, index in ipairs(queued) do
            local _, mapName = GetBattlefieldStatus(index)
            -- A queue can have no name yet, Blizzard's queue status leaves its title blank then
            if mapName then
                lines[#lines + 1] = NRSKNUI:ColorText(mapName, db.TitleColor)
            end
            -- The stub takes no index, Blizzard's QueueStatusFrame passes one
            ---@diagnostic disable-next-line: redundant-parameter
            local wait = GetBattlefieldEstimatedWaitTime(index) / 1000
            -- Blizzard leaves the average out when it has none
            if wait > 0 then
                lines[#lines + 1] = format(LFG_STATISTIC_AVERAGE_WAIT, NRSKNUI:FormatTime(wait, TIME_FORMAT))
            end
            local waited = GetBattlefieldTimeWaited(index) / 1000
            lines[#lines + 1] = format(TIME_IN_QUEUE, NRSKNUI:FormatTime(waited, TIME_FORMAT))
        end
        text = tconcat(lines, '\n')
    end

    frame:NCFitBackdropToText(queueText, text, 0, 0)
    queueText:SetText(text)
    frame:Show()
end

function QueueTimer:UpdateQueues()
    wipe(queued)
    for index = 1, GetMaxBattlefieldID() do
        local status, _, _, _, suspended = GetBattlefieldStatus(index)
        if status == 'queued' and not suspended then
            queued[#queued + 1] = index
        end
    end
    RenderQueues()
end

function QueueTimer:CreateFrame()
    if frame then return end

    frame = CreateFrame('Frame', 'NRSKNUI_QueueTimer', UIParent)
    frame:SetRolesets('pvp')
    frame:EnableMouse(false)
    queueText = frame:CreateFontString(nil, 'OVERLAY')
    -- Only runs while a queue shows
    frame:NCApplyOnUpdate(UPDATE_INTERVAL, RenderQueues)
    frame:Hide()
    self.frame = frame
    Anchors:Register(self, 'QueueTimer', frame, 'queueTimer', { groups = 'alerts', displayName = L['Queue Timer'] })
end

-- Settings --

---@param _ NorskenCore.Apply
function QueueTimer:ApplySettings(_)
    local db = self.db
    if countdown and not (self:IsEnabled() and db.Countdown) then
        countdown:Hide()
    end
    if not frame then return end

    frame:NCApplyPosition(db)
    queueText:SetFontStyle(db)
    queueText:SetFontJustify(db)
    local c = db.TextColor
    queueText:SetTextColor(c[1], c[2], c[3], c[4])
    -- The fit only measures a new shape, so a font change has to force one
    frame:NCFitBackdropToText(queueText, PREVIEW_NAME .. PREVIEW_LINES, 0, 0, true)

    if self:IsEnabled() and db.QueuedText then
        self:RegisterEvent('UPDATE_BATTLEFIELD_STATUS', 'UpdateQueues')
        self:UpdateQueues()
    else
        self:UnregisterEvent('UPDATE_BATTLEFIELD_STATUS')
        wipe(queued)
        RenderQueues()
    end
end

-- Lifecycle --

function QueueTimer:OnEnable()
    if not hooked then
        hooked = true
        hooksecurefunc('PVPReadyDialog_Display', ShowCountdown)
    end
    self:CreateFrame()
    self:ApplySettings(NRSKNUI.Enum.Apply.All)
end

function QueueTimer:OnDisable()
    isPreview = false
    self:ApplySettings(NRSKNUI.Enum.Apply.All)
end

-- Preview --

function QueueTimer:ShowPreview()
    self:CreateFrame()
    isPreview = true
    self:ApplySettings(NRSKNUI.Enum.Apply.All)
end

function QueueTimer:HidePreview()
    if not isPreview then return end

    isPreview = false
    RenderQueues()
end
