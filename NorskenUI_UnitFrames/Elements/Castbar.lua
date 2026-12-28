---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class UnitFramesModule
local UF = NRSKNUI:GetModule('UnitFrames')
local L = NRSKNUI.Libs.AL

local CreateFrame = CreateFrame
local UnitClass = UnitClass
local GetTime = GetTime
local select = select
local pairs = pairs
local next = next

local C_Timer = C_Timer
local UnitShouldDisplaySpellTargetName = UnitShouldDisplaySpellTargetName
local UnitSpellTargetName, UnitSpellTargetClass = UnitSpellTargetName, UnitSpellTargetClass
local UnitNameFromGUID, UnitClassFromGUID = UnitNameFromGUID, UnitClassFromGUID
local IsSpellImportant = C_Spell.IsSpellImportant
local INTERRUPTED = INTERRUPTED

local EvaluateColorFromBoolean = C_CurveUtil.EvaluateColorFromBoolean
local CreateDuration = C_DurationUtil.CreateDuration
local ShouldUnitIdentityBeSecret = C_Secrets.ShouldUnitIdentityBeSecret
local ElapsedTime = Enum.StatusBarTimerDirection.ElapsedTime

local FALLBACK_ICON = 136243
local PREVIEW_DURATION = 10
local TEXT_INSET = 4

---Empowered-cast stage separator.
---@param element table Castbar element
---@return Texture
local function CreatePip(element)
    local pip = element:CreateTexture(nil, 'OVERLAY')
    pip:SetColorTexture(0, 0, 0, 1)
    pip:SetWidth(2)
    return pip
end

---Evaluate the castbar color.
---@param element table Castbar element
---@param unit string
---@return ColorRGBAData | colorRGBA
local function CastNormalColor(element, unit)
    local color = element.nuiColor
    if element.nuiColorByClass and not ShouldUnitIdentityBeSecret(unit) then
        local classColor = NRSKNUI:GetClassColor(select(2, UnitClass(unit)))
        if classColor then
            color = NRSKNUI:CreateColor(classColor) --[[@as colorRGBA]]
        end
    end

    if element.nuiColorImportant and element.nuiImportant ~= nil then
        return EvaluateColorFromBoolean(element.nuiImportant, element.nuiImportantColor, color)
    end
    return color
end

---Color the bar for the interruptible state stored on the element.
---oUF keeps its own cast state private, so we track the flag ourselves.
---@param element table Castbar element
---@param unit string
local function ApplyCastColor(element, unit)
    element:SetStatusBarColor(EvaluateColorFromBoolean(element.nuiNotInterruptible, element.nuiShieldColor, CastNormalColor(element, unit)):GetRGB())
end

---Post cast start handler, color the bar based on interruptibility.
---@param element table Castbar element
---@param unit string
---@param spellID number
---@param notInterruptible boolean
---@param name string
local function PostCastStart(element, unit, spellID, notInterruptible, name)
    element.nuiNotInterruptible = notInterruptible
    element.nuiImportant = IsSpellImportant(spellID)
    element.nuiContainer:Show() -- Runs on every cast start, before oUF shows the bar
    ApplyCastColor(element, unit)

    -- The plain flag gates the target name query, which is secret on enemies.
    if not (element.nuiShowTarget and UnitShouldDisplaySpellTargetName(unit)) then return end

    local target = UnitSpellTargetName(unit)
    if target == nil then return end

    local color = NRSKNUI:GetClassColor(UnitSpellTargetClass(unit))
    if color then target = color:WrapTextInColorCode(target) end
    element.Text:SetFormattedText('%s %s %s', name, UF.TagSeparator, target)
end

---Post cast interruptible handler, recolor when a cast flips interruptibility mid-cast.
---@param element table Castbar element
---@param unit string
---@param notInterruptible boolean
local function PostCastInterruptible(element, unit, _, notInterruptible)
    element.nuiNotInterruptible = notInterruptible
    ApplyCastColor(element, unit)
end

---Post cast fail handler, color the bars in fail color.
---@param element table Castbar element
local function PostCastFail(element)
    element:SetStatusBarColor(element.nuiFailColor:GetRGBA())
end

---@param element table Castbar element
---@param interruptedBy string GUID
local function PostCastInterrupted(element, _, _, interruptedBy)
    PostCastFail(element)
    if not element.nuiShowInterrupter then return end

    local name = UnitNameFromGUID(interruptedBy)
    if name == nil then return end

    local color = NRSKNUI:GetClassColor(select(2, UnitClassFromGUID(interruptedBy)))
    if color then name = color:WrapTextInColorCode(name) end
    element.Text:SetFormattedText('%s (%s)', INTERRUPTED, name)
end

-- Preview --

-- Previewed frames borrow an idle unit, so their castbar has nothing to draw. These run a fake cast instead,
-- driven by the same duration object oUF feeds a real one, so the bar fill and the time text update
-- natively and nothing here has to reimplement them.
local previewBars = {}
local previewTicker

---@param element table Castbar element
local function StartPreviewCast(element)
    local duration = CreateDuration()
    duration:SetTimeFromStart(GetTime(), PREVIEW_DURATION)

    -- oUF keeps its cast state private and its OnUpdate hides any bar without one, so park the
    -- script for the preview. The duration object drives the bar on its own meanwhile.
    element.nuiPreviewOnUpdate = element.nuiPreviewOnUpdate or element:GetScript('OnUpdate')
    element:SetScript('OnUpdate', nil)

    element:SetTimerDuration(duration, element.smoothing, ElapsedTime)
    if element.Icon then element.Icon:SetTexture(FALLBACK_ICON) end
    if element.Spark then element.Spark:Show() end
    if element.Text then element.Text:SetText(L['Preview Cast']) end
    if element.Time then element.Time.binding:SetDuration(duration) end

    element.nuiContainer:Show()
    element.nuiImportant = nil
    ApplyCastColor(element, element.nuiCastPreviewUnit)
    element:Show()
end

---@param element table Castbar element
local function StopPreviewCast(element)
    element:SetScript('OnUpdate', element.nuiPreviewOnUpdate)
    element.nuiPreviewOnUpdate = nil
    element.nuiCastPreviewUnit = nil
    element:Hide() -- The OnHide hook takes the container with it.
end

local function RestartPreviewCasts()
    for element in pairs(previewBars) do
        StartPreviewCast(element)
    end
end

-- Update the ticker based on whether any frames are previewing casts.
local function UpdatePreviewTicker()
    local shouldRun = next(previewBars) ~= nil
    if shouldRun and not previewTicker then
        previewTicker = C_Timer.NewTicker(PREVIEW_DURATION, RestartPreviewCasts)
    elseif not shouldRun and previewTicker then
        previewTicker:Cancel()
        previewTicker = nil
    end
end

---@class UnitFramesElements
---@field Castbar UnitFramesCastbarElement
UF.Elements = UF.Elements or {}

---@class UnitFramesCastbarElement
UF.Elements.Castbar = {
    ---@param self oUF.UnitFrame
    ---@param unit string
    Construct = function(self, unit)
        if self.Castbar then return end

        -- Container frame for the castbar and icon.
        local container = CreateFrame('Frame', nil, self)
        container:NCCreateBackdrop()
        container:NCAddBorders()
        container:Hide()
        self.CastbarContainer = container

        -- Icon texture, sits in the container's left square.
        local icon = container:CreateTexture(nil, 'ARTWORK', nil, 7)
        icon:NCSetZoom()

        -- Main castbar frame, oUF handles the bar's min/max values and OnUpdate.
        local castBar = CreateFrame('StatusBar', nil, container) --[[@as oUF.Castbar]]
        castBar:NCDisablePixelSnap()
        castBar.nuiContainer = container -- PostCastStart shows it, OnHide hides it with the bar
        castBar:HookScript('OnHide', function() container:Hide() end)
        castBar.CreatePip = CreatePip
        castBar.PostCastStart = PostCastStart
        castBar.PostCastInterruptible = PostCastInterruptible
        castBar.PostCastFail = PostCastFail
        castBar.PostCastInterrupted = PostCastInterrupted
        castBar.Icon = icon -- oUF sets its texture on cast start

        -- Its texture comes from the global spark media in Configure
        castBar.Spark = NRSKNUI:CreateSpark(castBar)

        -- The texts' own frame sits above the spark's, so the spark never draws over them
        local textFrame = CreateFrame('Frame', nil, castBar)
        textFrame:SetAllPoints()
        textFrame:SetFrameLevel(castBar.Spark:GetParent():GetFrameLevel() + 1)

        -- Safe zone texture for latency, player only, oUF handles positioning.
        -- Kept on nuiSafeZone as well: disabling it clears the element field oUF reads.
        local safeZone = castBar:CreateTexture(nil, 'ARTWORK', nil, 1)
        safeZone:SetColorTexture(0.8, 0.1, 0.1, 0.35)
        castBar.SafeZone = safeZone
        castBar.nuiSafeZone = safeZone

        -- Cast name text
        local text = textFrame:CreateFontString(nil, 'OVERLAY')
        text:SetWordWrap(false)
        castBar.Text = text

        -- Cast time text
        local time = textFrame:CreateFontString(nil, 'OVERLAY')
        castBar.Time = time

        self.Castbar = castBar
    end,

    ---@param self oUF.UnitFrame
    ---@param unit string
    ---@param uDB table
    ---@param general table
    Configure = function(self, unit, uDB, general)
        local castBar = self.Castbar
        if not castBar then return end
        local container = self.CastbarContainer
        local icon = castBar.Icon
        local cDB = uDB.Castbar
        local pos = cDB.Position

        -- The whole colour set comes from General unless the unit overrides it.
        local classColor, colorImportant, color, shieldColor, importantColor, failColor, background
        if cDB.UseGlobalColors then
            classColor = general.CastbarColorByClass
            colorImportant = general.CastbarColorImportant
            color = general.Colors.Castbar
            shieldColor = general.Colors.CastbarNonInterruptible
            importantColor = general.Colors.CastbarImportant
            failColor = general.Colors.CastbarFail
            background = general.Colors.CastbarBackground
        else
            classColor = cDB.ColorByClass
            colorImportant = cDB.ColorImportant
            color = cDB.Color
            shieldColor = cDB.NonInterruptibleColor
            importantColor = cDB.ImportantColor
            failColor = cDB.FailColor
            background = cDB.Background
        end

        -- The safe zone carries its own override: it toggles a feature, not just a colour.
        local safeZoneDB = cDB.SafeZone.UseGlobal and general.SafeZone or cDB.SafeZone

        -- Position and size the container.
        container:ClearAllPoints()
        container:NCSetPoint('TOPLEFT', self, 'BOTTOMLEFT', pos.XOffset, pos.YOffset)
        container:NCSetPoint('TOPRIGHT', self, 'BOTTOMRIGHT', pos.XOffset, pos.YOffset)
        container:NCSetHeight(cDB.Height)
        container:SetBackgroundColor(background[1], background[2], background[3], background[4])

        -- Icon sits in the container's left square, the bar starts just right of it.
        local barLeftInset = 1
        if cDB.ShowIcon then
            icon:ClearAllPoints()
            icon:NCSetPoint('TOPLEFT', container, 'TOPLEFT', 1, -1)
            icon:NCSetPoint('BOTTOMLEFT', container, 'BOTTOMLEFT', 1, 1)
            icon:NCSetWidth(cDB.Height - 2)
            icon:Show()
            barLeftInset = cDB.Height - 1
        else
            icon:Hide()
        end

        -- Position and size the castbar inside the container, with a 1px inset on all sides.
        castBar:ClearAllPoints()
        castBar:NCSetPoint('TOPLEFT', container, 'TOPLEFT', barLeftInset, -1)
        castBar:NCSetPoint('BOTTOMRIGHT', container, 'BOTTOMRIGHT', -1, 1)
        castBar:SetStatusBarTexture(NRSKNUI:GetStatusbar(general, cDB.StatusBarTexture))
        castBar.smoothing = Enum.StatusBarInterpolation.Immediate -- Easing would lag the cast progress.
        castBar.timeToHold = cDB.TimeToHold

        -- Cast colours read by the PostCast handlers.
        castBar.nuiColorByClass = classColor
        castBar.nuiColor = NRSKNUI:CreateColor(color[1], color[2], color[3], color[4])
        castBar.nuiShieldColor = NRSKNUI:CreateColor(shieldColor[1], shieldColor[2], shieldColor[3], shieldColor[4])
        castBar.nuiColorImportant = colorImportant
        castBar.nuiImportantColor = NRSKNUI:CreateColor(importantColor[1], importantColor[2], importantColor[3], importantColor[4])
        castBar.nuiShowTarget = cDB.ShowTarget
        castBar.nuiShowInterrupter = cDB.ShowInterrupter
        castBar.nuiFailColor = NRSKNUI:CreateColor(failColor[1], failColor[2], failColor[3], failColor[4])

        -- Latency safe zone, player only (oUF positions it on cast start and skips a nil field).
        local safeZone = castBar.nuiSafeZone
        local safeZoneColor = safeZoneDB.Color
        safeZone:SetColorTexture(safeZoneColor[1], safeZoneColor[2], safeZoneColor[3], safeZoneColor[4])
        safeZone:SetShown(safeZoneDB.Enabled)
        castBar.SafeZone = safeZoneDB.Enabled and safeZone or nil

        -- Spark sits on the right edge of the bar, SetSpark sizes it to suit the chosen texture.
        local spark = castBar.Spark
        spark:ClearAllPoints()
        spark:SetPoint('CENTER', castBar:GetStatusBarTexture(), 'RIGHT', 0, 0)
        NRSKNUI:SetSpark(spark, general, cDB.Height)

        local time = castBar.Time
        time:SetFontStyle(general, 11, general.FontOutline)
        time:SetFontJustify('RIGHT', castBar, -TEXT_INSET, 0)
        time:SetShown(cDB.ShowTime)

        -- Cut a long name short before it runs into the time
        local text = castBar.Text
        local stopAt = cDB.ShowTime and time or castBar
        text:SetFontStyle(general, 11, general.FontOutline)
        text:SetFontJustify('LEFT', castBar, TEXT_INSET, 0, nil,
            NRSKNUI:GetBoundEdge('LEFT', 'LEFT', stopAt, not cDB.ShowTime, TEXT_INSET, 0))
        text:SetShown(cDB.ShowSpellName)
    end,

    ---@param self oUF.UnitFrame
    ---@param unit string
    ---@param uDB table
    ---@param general table
    ---@param previewing boolean
    Preview = function(self, unit, uDB, general, previewing)
        local castBar = self.Castbar
        if not castBar then return end

        -- No duration API means no synthetic cast, the rest of the preview still works.
        if previewing and uDB.Castbar.Enabled and CreateDuration then
            castBar.nuiCastPreviewUnit = self.__unit
            -- Alternating frames preview a shielded cast, so both configured colours are on screen.
            castBar.nuiNotInterruptible = (self.nuiPreviewIndex or 1) % 2 == 0

            previewBars[castBar] = true
            StartPreviewCast(castBar)
        elseif previewBars[castBar] then
            previewBars[castBar] = nil
            StopPreviewCast(castBar)
        end

        UpdatePreviewTicker()
    end,
}
