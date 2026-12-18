---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class ActionBarsModule
local ActionBars = NRSKNUI:GetModule('ActionBars')
function ActionBars:UpdateDB() self.db = self.namespace.profile end

local GCD_SPELL = NRSKNUI.GCD_SPELL
local Apply = NRSKNUI.Enum.Apply
local L = NRSKNUI.Libs.AL

local GetNumShapeshiftForms = GetNumShapeshiftForms
local GetShapeshiftFormInfo = GetShapeshiftFormInfo
local SecureCmdOptionParse = SecureCmdOptionParse
local RegisterStateDriver = RegisterStateDriver
local GetCursorPosition = GetCursorPosition
local GetPetActionInfo = GetPetActionInfo
local PetHasActionBar = PetHasActionBar
local hooksecurefunc = hooksecurefunc
local GetActionInfo = GetActionInfo
local issecretvalue = issecretvalue
local getmetatable = getmetatable
local setmetatable = setmetatable
local CreateFrame = CreateFrame
local floor = math.floor
local ceil = math.ceil
local ipairs = ipairs
local max = math.max
local min = math.min
local pairs = pairs
local _G = _G

local GetActionCooldownDuration = C_ActionBar.GetActionCooldownDuration
local GetActionDisplayCount = C_ActionBar.GetActionDisplayCount
local IsConsumableAction = C_ActionBar.IsConsumableAction
local GetActionCooldown = C_ActionBar.GetActionCooldown
local GetActionUseCount = C_ActionBar.GetActionUseCount
local IsStackableAction = C_ActionBar.IsStackableAction
local TruncateWhenZero = C_StringUtil.TruncateWhenZero
local GetActionCharges = C_ActionBar.GetActionCharges
local CreateDuration = C_DurationUtil.CreateDuration
local IsActionInRange = C_ActionBar.IsActionInRange
local GetSpellCooldown = C_Spell.GetSpellCooldown
local GetItemCooldown = C_Item.GetItemCooldown
local HasAction = C_ActionBar.HasAction
local SetCVar = C_CVar.SetCVar

local RANGE_INDICATOR = RANGE_INDICATOR

-- Every skyriding press starts this 1.5 s lockout, its own GCD that ignoreGCD doesn't skip
local SKYRIDING_RECOVERY_CATEGORY = 2316

-- DB key to frame name and button prefix
local BAR_FRAME_MAP = {
    Bar1 = { frame = 'MainActionBar', prefix = 'ActionButton', name = L['Action Bar 1'] },
    Bar2 = { frame = 'MultiBarBottomLeft', prefix = 'MultiBarBottomLeftButton', name = L['Action Bar 2'] },
    Bar3 = { frame = 'MultiBarBottomRight', prefix = 'MultiBarBottomRightButton', name = L['Action Bar 3'] },
    Bar4 = { frame = 'MultiBarRight', prefix = 'MultiBarRightButton', name = L['Action Bar 4'] },
    Bar5 = { frame = 'MultiBarLeft', prefix = 'MultiBarLeftButton', name = L['Action Bar 5'] },
    Bar6 = { frame = 'MultiBar5', prefix = 'MultiBar5Button', name = L['Action Bar 6'] },
    Bar7 = { frame = 'MultiBar6', prefix = 'MultiBar6Button', name = L['Action Bar 7'] },
    Bar8 = { frame = 'MultiBar7', prefix = 'MultiBar7Button', name = L['Action Bar 8'] },
    PetBar = { frame = 'PetActionBar', prefix = 'PetActionButton', name = L['Pet Bar'] },
    StanceBar = { frame = 'StanceBar', prefix = 'StanceButton', name = L['Stance Bar'] },
}

-- Every button with a backdrop, in the order they were skinned
---@type ActionBarButtonTemplate[]
local skinnedButtons = {}

---@param fn fun(button: ActionBarButtonTemplate)
local function ForButtons(fn)
    for _, button in ipairs(skinnedButtons) do
        fn(button)
    end
end

-- A bar's own settings or the global ones while it follows them
local function BarOrGlobal(own, global)
    return own.GlobalOverride and global or own
end

local function GetTextVisibility(barKey)
    return BarOrGlobal(ActionBars.db.Bars[barKey].TextVisibility, ActionBars.db)
end

local function GetContainerName(barKey)
    return 'NRSKNUI_' .. barKey .. '_Container'
end

-- Whole units, so the glow stays on the pixel grid
local function PlaceProcGlow(button)
    local alert = button.SpellActivationAlert
    local glowOverflow = floor(button:GetWidth() * 0.2 + 0.5)
    alert:ClearAllPoints()
    alert:SetPoint('TOPLEFT', button, 'TOPLEFT', -glowOverflow, glowOverflow)
    alert:SetPoint('BOTTOMRIGHT', button, 'BOTTOMRIGHT', glowOverflow, -glowOverflow)
end

-- Out of range wins, otherwise the usable color Blizzard keeps on its own icon
---@param button ActionBarButtonTemplate
local function PaintIcon(button)
    local icon = button._nrsknIcon
    if button._nrsknOutOfRange then
        local color = ActionBars.db.RangeColor
        icon:SetVertexColor(color[1], color[2], color[3], color[4])
    else
        -- Not its alpha, which reads back the 0 that hides Blizzard's icon
        local r, g, b = button.icon:GetVertexColor()
        icon:SetVertexColor(r, g, b)
    end
end

-- The metatable's method gets past our own SetVertexColor hook
---@param button ActionBarButtonTemplate
local function PaintKeybind(button)
    local db = ActionBars.db
    local color = db.ColorKeybindOutOfRange and button._nrsknOutOfRange and db.RangeColor or db.KeybindColor
    local hotkey = button.HotKey
    getmetatable(hotkey).__index.SetVertexColor(hotkey, color[1], color[2], color[3], color[4])
end

---@param button ActionBarButtonTemplate
local function PaintButton(button)
    if button._nrsknIcon then
        PaintIcon(button)
    end
    PaintKeybind(button)
end

local function StepFade(fader, elapsed)
    fader._elapsed = fader._elapsed + elapsed
    local progress = min(fader._elapsed / fader._duration, 1)
    fader._frame:SetAlpha(fader._startAlpha + fader._diff * progress)
    if progress >= 1 then
        fader:Hide()
    end
end

-- Fades by alpha alone, which is allowed in combat
local function CombatSafeFade(frame, targetAlpha, duration)
    local fader = frame._fadeTimer
    if fader then
        fader:Hide()
    end

    local startAlpha = frame:GetAlpha()
    local diff = targetAlpha - startAlpha
    if diff == 0 or duration <= 0 then
        frame:SetAlpha(targetAlpha)
        return
    end

    if not fader then
        fader = CreateFrame('Frame')
        fader._frame = frame
        fader:SetScript('OnUpdate', StepFade)
        frame._fadeTimer = fader
    end
    fader._elapsed = 0
    fader._duration = duration
    fader._startAlpha = startAlpha
    fader._diff = diff
    fader:Show()
end

-- Cooldown desaturation --

local cooldownHooked = false

---@param button ActionBarButtonTemplate
local function UpdateCooldownDesaturation(button)
    local icon = button._nrsknIcon
    if icon._nrsknBlizzDesaturated or not ActionBars.db.DesaturateOnCooldown then
        icon:SetDesaturated(icon._nrsknBlizzDesaturated)
        return
    end

    local action = button.action
    local duration
    if action and HasAction(action) then
        local actionType, actionID = GetActionInfo(action)
        if actionType == 'item' then
            local start, length = GetItemCooldown(actionID)
            if length > 0 then
                -- A bag item has no GCD flag, its cooldown is the GCD while it matches the GCD spell's
                local gcd = GetSpellCooldown(GCD_SPELL)
                ---@diagnostic disable-next-line: secret-comparison
                if start ~= gcd.startTime or length ~= gcd.duration then
                    duration = button._nrsknItemDuration or CreateDuration()
                    button._nrsknItemDuration = duration
                    duration:SetTimeFromStart(start, length)
                end
            end
        else
            -- A ready button needs no duration object
            local cooldown = GetActionCooldown(action)
            if cooldown.isActive then
                -- A normal spell's category can be secret during a GCD, so that one never matches
                local category = cooldown.activeCategory
                if issecretvalue(category) or category ~= SKYRIDING_RECOVERY_CATEGORY then
                    duration = GetActionCooldownDuration(action, true)
                end
            end
        end
    end

    local desaturation = 0
    if duration then
        -- A number curve gives a number, the stub can't tell it from a color curve
        desaturation = duration:EvaluateRemainingDuration(NRSKNUI.curves.ActionDesaturation) --[[@as number]]
    end
    icon:SetDesaturation(desaturation)
end

-- Blizzard updates every button on each cooldown event and one press fires a burst of them
-- Each read makes new tables, so a button is read once on the next frame
local pending = {} ---@type table<ActionBarButtonTemplate, true>
local flusher ---@type Frame?

local function FlushDesaturation()
    for button in pairs(pending) do
        pending[button] = nil
        UpdateCooldownDesaturation(button)
    end
end

---@param button ActionBarButtonTemplate
local function QueueDesaturation(button)
    if not flusher then
        flusher = CreateFrame('Frame')
        flusher:NCSetScheduledUpdate(FlushDesaturation)
    end
    pending[button] = true
    flusher:NCScheduleUpdate()
end

-- Hooked the first time the setting is on, the hooks read it from then on
---@param button ActionBarButtonTemplate
local function RefreshCooldownDesaturation(button)
    if not button.UpdateAction then return end

    if ActionBars.db.DesaturateOnCooldown and not button._nrsknWatchesCooldown then
        button._nrsknWatchesCooldown = true
        hooksecurefunc(button, 'UpdateAction', QueueDesaturation)
        button.cooldown:HookScript('OnCooldownDone', function()
            QueueDesaturation(button)
        end)

        -- Blizzard runs it on each button for every cooldown and loss of control change
        if not cooldownHooked then
            cooldownHooked = true
            hooksecurefunc('ActionButton_UpdateCooldown', function(actionButton)
                if actionButton._nrsknWatchesCooldown then
                    QueueDesaturation(actionButton)
                end
            end)
        end
    end

    if button._nrsknWatchesCooldown then
        UpdateCooldownDesaturation(button)
    end
end

-- Icon copy --

-- A paged in slot gets no range event when another button already checks it
---@param button ActionBarButtonTemplate
local function ReadRange(button)
    local action = button.action
    button._nrsknOutOfRange = action and HasAction(action) and IsActionInRange(action) == false
    PaintButton(button)
end

-- Our own copy, as Blizzard repaints its icon and a secret desaturation would taint it
---@param button ActionBarButtonTemplate
local function MirrorIcon(button)
    local original = button.icon
    local layer, sublevel = original:GetDrawLayer()
    local icon = button:CreateTexture(nil, layer, nil, sublevel)
    icon:SetAllPoints(original)
    icon:NCDisablePixelSnap()
    icon:NCSetZoom()
    icon:SetTexture(original:GetTexture())
    icon._nrsknBlizzDesaturated = original:IsDesaturated()
    icon:SetDesaturated(icon._nrsknBlizzDesaturated)
    icon:SetShown(original:IsShown())
    original:SetAlpha(0)
    button._nrsknIcon = icon
    PaintIcon(button)

    hooksecurefunc(original, 'SetTexture', function(_, texture) icon:SetTexture(texture) end)
    hooksecurefunc(original, 'SetVertexColor', function() PaintIcon(button) end)
    hooksecurefunc(original, 'Show', function() icon:Show() end)
    hooksecurefunc(original, 'Hide', function() icon:Hide() end)
    hooksecurefunc(original, 'SetDesaturated', function(_, desaturated)
        icon._nrsknBlizzDesaturated = desaturated
        if button.UpdateAction then
            QueueDesaturation(button)
        else
            icon:SetDesaturated(desaturated)
        end
    end)
    if button.UpdateAction then
        hooksecurefunc(button, 'UpdateAction', ReadRange)
    end
end

-- Zero counts --

-- Blizzard's count text is secret in combat, so the number behind it is written instead
-- Max charges and the item flags are never secret
---@param button ActionBarButtonTemplate
local function HideZeroCount(button)
    local action = button.action
    if not ActionBars.db.HideZeroCount or not action or not HasAction(action) then return end

    local charges = GetActionCharges(action)
    if charges.maxCharges > 1 then
        button.Count:SetText(TruncateWhenZero(charges.currentCharges))
    elseif IsConsumableAction(action) or IsStackableAction(action) then
        button.Count:SetText(TruncateWhenZero(GetActionUseCount(action)))
    end
end

-- Hooked the first time the setting is on, turning it off writes Blizzard's own count line
-- Calling its UpdateCount from here would taint and Blizzard never reads the text back
---@param button ActionBarButtonTemplate
local function RefreshZeroCount(button)
    if not button.UpdateCount then return end

    if ActionBars.db.HideZeroCount then
        if not button._nrsknZeroCount then
            button._nrsknZeroCount = true
            hooksecurefunc(button, 'UpdateCount', HideZeroCount)
        end
        HideZeroCount(button)
    elseif button._nrsknZeroCount and button.action and HasAction(button.action) then
        button.Count:SetText(GetActionDisplayCount(button.action, button.maxDisplayCount))
    end
end

-- Empty backdrops --

local isDraggingSpell = false

-- Whether an empty slot's backdrop can hide
local function ButtonHasContent(button)
    local barKey = button._nrsknBarKey
    if barKey == 'PetBar' then
        return GetPetActionInfo(button:GetID()) ~= nil
    elseif barKey == 'StanceBar' then
        return GetShapeshiftFormInfo(button:GetID()) ~= nil
    end
    return button.action and HasAction(button.action)
end

-- Shown while a spell is dragged, so it can be dropped on an empty slot
---@param button ActionBarButtonTemplate
local function UpdateBackdropVisibility(button)
    local hide = not isDraggingSpell and ActionBars.db.Bars[button._nrsknBarKey].HideEmptyBackdrops and not ButtonHasContent(button)
    button.nrsknui_backdrop:SetAlpha(hide and 0 or 1)
end

local BACKDROP_EVENTS = {
    'ACTIONBAR_SLOT_CHANGED',
    'ACTIONBAR_PAGE_CHANGED',
    'UPDATE_BONUS_ACTIONBAR',
    'ACTIONBAR_SHOWGRID',
    'ACTIONBAR_HIDEGRID',
    'PET_BAR_UPDATE',
    'UPDATE_SHAPESHIFT_FORMS',
}

-- Events only one bar's buttons care about
local BACKDROP_EVENT_BARS = {
    PET_BAR_UPDATE = 'PetBar',
    UPDATE_SHAPESHIFT_FORMS = 'StanceBar',
}

local backdropEvents = NRSKNUI:EmbedEvents({})

local function OnBackdropEvent(event, slot)
    if event == 'ACTIONBAR_SHOWGRID' or event == 'ACTIONBAR_HIDEGRID' then
        isDraggingSpell = event == 'ACTIONBAR_SHOWGRID'
    end

    local onlyBar = BACKDROP_EVENT_BARS[event]
    -- Slot 0 means every slot, so only a real slot is filtered
    local onlySlot = event == 'ACTIONBAR_SLOT_CHANGED' and slot ~= 0 and slot
    for _, button in ipairs(skinnedButtons) do
        if (not onlyBar or button._nrsknBarKey == onlyBar) and (not onlySlot or button.action == onlySlot) then
            UpdateBackdropVisibility(button)
        end
    end
end

-- Button style --

-- RANGE_INDICATOR is the square Blizzard shows on an unbound button
local function HasValidKeybindText(text)
    if not text or text == '' then return false end
    if text == RANGE_INDICATOR then return false end
    return true
end

-- Shorter keybind text in capitals without spaces, Middle Mouse becomes M3
local function RemapKeyText(button)
    local text = button.HotKey:GetText()
    if not text or text == '' then return end
    text = text:upper()
    text = text:gsub(' ', '')
    text = text:gsub('%-', '')
    text = text:gsub('SPACEBAR', 'SP')
    text = text:gsub('MIDDLEMOUSE', 'M3')
    text = text:gsub('MOUSEWHEELUP', 'MWU')
    text = text:gsub('MOUSEWHEELDOWN', 'MWD')
    text = text:gsub('MOUSEBUTTON4', 'M4')
    text = text:gsub('MOUSEBUTTON5', 'M5')
    text = text:gsub('NUMPAD%s*(%d)', 'NP%1')
    text = text:gsub('NUMPAD', 'NP')
    button.HotKey:SetText(text)
end

local function ShouldHideKeybind(button)
    return GetTextVisibility(button._nrsknBarKey).HideKeybindText
end

local function StyleButtonText(button, barKey)
    local db = ActionBars.db
    local barDB = db.Bars[barKey]
    local hotkey = button.HotKey
    local name = button.Name
    local count = button.Count
    local cooldown = button.cooldown
    local fontpath = NRSKNUI:ResolveMediaPath('font', db.FontFace)
    local outline = NRSKNUI:ResolveFlags(db.FontOutline)

    local fontSizes = BarOrGlobal(barDB.FontSizes, db.FontSizes)
    local textPos = BarOrGlobal(barDB.TextPositions, db)
    local textVis = GetTextVisibility(barKey)

    if cooldown then
        local fontSize = max(8, fontSizes.CooldownSize)
        local text = cooldown:GetCountdownFontString()
        text:ClearAllPoints()
        text:SetPoint(textPos.CooldownAnchor, button, textPos.CooldownAnchor, textPos.CooldownXOffset, textPos.CooldownYOffset)
        text:SetFont(fontpath, fontSize, outline)
        text:SetTextColor(1, 1, 1, 1)
        text:SetShadowOffset(0, 0)
        text:SetShadowColor(0, 0, 0, 0)
        text:SetAlpha(1)
        text:SetJustifyH('CENTER')
    end

    if hotkey then
        local fontSize = max(6, fontSizes.KeybindSize)
        hotkey:ClearAllPoints()
        hotkey:SetPoint(textPos.KeybindAnchor, button, textPos.KeybindAnchor, textPos.KeybindXOffset, textPos.KeybindYOffset)
        hotkey:SetWidth(button:GetWidth() - 2)
        hotkey:SetFont(fontpath, fontSize, outline)
        hotkey:SetShadowColor(0, 0, 0, 0)
        hotkey:SetJustifyH('RIGHT')
        hotkey:SetWordWrap(false)

        -- UpdateHotkeys puts these back after Blizzard moves the text
        hotkey._nrsknAnchor = textPos.KeybindAnchor
        hotkey._nrsknXOffset = textPos.KeybindXOffset
        hotkey._nrsknYOffset = textPos.KeybindYOffset
        hotkey._nrsknFontPath = fontpath
        hotkey._nrsknFontSize = fontSize
        hotkey._nrsknFontOutline = outline

        -- The metatable's methods get past our own hooks
        local meta = getmetatable(hotkey).__index

        -- Our color over Blizzard's, hidden while the setting hides it
        if not hotkey._nrsknColorHooked then
            hotkey._nrsknColorHooked = true

            hooksecurefunc(hotkey, 'SetVertexColor', function()
                PaintKeybind(button)
            end)

            hooksecurefunc(hotkey, 'SetAlpha', function(text, alpha)
                if ShouldHideKeybind(button) and alpha > 0 then
                    meta.SetAlpha(text, 0)
                end
            end)

            hooksecurefunc(hotkey, 'Show', function(text)
                if ShouldHideKeybind(button) or not HasValidKeybindText(text:GetText()) then
                    meta.Hide(text)
                end
            end)

            hooksecurefunc(hotkey, 'SetShown', function(text, shown)
                if shown and (ShouldHideKeybind(button) or not HasValidKeybindText(text:GetText())) then
                    meta.Hide(text)
                end
            end)
        end
        PaintKeybind(button)

        -- Pet buttons write their keybind in SetHotkeys, the others in UpdateHotkeys
        local hotkeyMethod = button.UpdateHotkeys and 'UpdateHotkeys' or button.SetHotkeys and 'SetHotkeys'
        if hotkeyMethod and not button._nrsknHotkeyHooked then
            button._nrsknHotkeyHooked = true
            hooksecurefunc(button, hotkeyMethod, function(btn)
                local hk = btn.HotKey
                if ShouldHideKeybind(btn) or not HasValidKeybindText(hk:GetText()) then
                    meta.SetAlpha(hk, 0)
                    meta.Hide(hk)
                else
                    meta.Show(hk)
                    meta.SetAlpha(hk, 1)
                    hk:ClearAllPoints()
                    hk:SetPoint(hk._nrsknAnchor, btn, hk._nrsknAnchor, hk._nrsknXOffset, hk._nrsknYOffset)
                    hk:SetWidth(btn:GetWidth() - 2)
                    hk:SetFont(hk._nrsknFontPath, hk._nrsknFontSize, hk._nrsknFontOutline)
                    hk:SetWordWrap(false)
                    RemapKeyText(btn)
                end
            end)
        end

        if textVis.HideKeybindText or not HasValidKeybindText(hotkey:GetText()) then
            meta.SetAlpha(hotkey, 0)
            meta.Hide(hotkey)
        else
            meta.Show(hotkey)
            meta.SetAlpha(hotkey, 1)
            RemapKeyText(button)
        end
    end

    if name then
        if textVis.HideMacroText then
            name:SetAlpha(0)
        else
            name:SetAlpha(1)
            local fontSize = max(6, fontSizes.MacroSize)
            name:ClearAllPoints()
            name:SetPoint(textPos.MacroAnchor, button, textPos.MacroAnchor, textPos.MacroXOffset, textPos.MacroYOffset)
            name:SetFont(fontpath, fontSize, outline)
            name:SetTextColor(1, 1, 1, 1)
            name:SetShadowColor(0, 0, 0, 0)
            name:SetJustifyH('CENTER')
        end
    end

    if count then
        if textVis.HideChargeText then
            count:SetAlpha(0)
        else
            count:SetAlpha(1)
            local fontSize = max(6, fontSizes.ChargeSize)
            count:ClearAllPoints()
            count:SetPoint(textPos.ChargeAnchor, button, textPos.ChargeAnchor, textPos.ChargeXOffset, textPos.ChargeYOffset)
            count:SetFont(fontpath, fontSize, outline)
            count:SetTextColor(1, 1, 1, 1)
            count:SetShadowColor(0, 0, 0, 0)
            count:SetJustifyH('RIGHT')
        end
    end
end

---@param button Button
local function StyleButtonStates(button)
    button:NCStyleButton(ActionBars.db.ButtonStyle)
end

local artHooked = setmetatable({}, { __mode = 'k' })

local function StyleButtonTextures(button)
    -- Equipped border, out of mana flash, new action glow and slot background
    button:NCBanish('Border')
    button:NCBanish('Flash')
    button:NCBanish('NewActionTexture')
    button:NCBanish('SpellHighlightTexture')
    button:NCBanish('SlotBackground')
    -- Banished as UpdateButtonArt shows Bar 1's slot art again on every Edit Mode layout apply
    button:NCBanish('SlotArt')

    -- The same UpdateButtonArt swaps Blizzard's pushed atlas back in
    if button.UpdateButtonArt and not artHooked[button] then
        artHooked[button] = true
        hooksecurefunc(button, 'UpdateButtonArt', StyleButtonStates)
    end

    local normalTex = button:GetNormalTexture()
    if normalTex then
        normalTex:SetAlpha(0)
    end

    StyleButtonStates(button)
end

-- Blizzard makes and shows the overlay here, the first time an action has a quality
---@param button ActionBarButtonTemplate
local function SetProfessionQualityAlpha(button)
    local overlay = button.ProfessionQualityOverlayFrame
    if overlay then
        overlay:SetAlpha(GetTextVisibility(button._nrsknBarKey).HideProfTexture and 0 or 1)
    end
end

---@param backdrop Frame
---@param barKey string
local function ColorBackdrop(backdrop, barKey)
    local barConfig = ActionBars.db.Bars[barKey]
    local backdropColor = NRSKNUI:GetBackdropColor(barConfig)
    local borderColor = NRSKNUI:GetBorderColor(barConfig)
    backdrop:SetBackgroundColor(backdropColor[1], backdropColor[2], backdropColor[3], backdropColor[4])
    backdrop:SetBorderColor(borderColor[1], borderColor[2], borderColor[3], borderColor[4])
end

local function CreateButtonBackdrop(button, barKey, index, buttonSize)
    local backdrop = CreateFrame('Frame', 'NRSKNUI_' .. barKey .. 'Backdrop' .. index, UIParent)
    backdrop:SetRolesets('actionBars')
    backdrop:NCDisablePixelSnap()
    backdrop:SetSize(buttonSize, buttonSize)
    backdrop:SetFrameStrata('BACKGROUND')
    backdrop:SetFrameLevel(1)
    backdrop:NCCreateBackdrop(0)

    -- The edges sit a level above the backdrop
    local borderFrame = CreateFrame('Frame', nil, backdrop)
    borderFrame:SetAllPoints(backdrop)
    borderFrame:SetFrameLevel(backdrop:GetFrameLevel() + 1)

    backdrop:NCAddBorders()
    backdrop:SetBorderParent(borderFrame)
    ColorBackdrop(backdrop, barKey)

    button:SetParent(backdrop)
    button:ClearAllPoints()
    button:NCDisablePixelSnap()
    button:SetSize(buttonSize, buttonSize)
    button:SetPoint('CENTER', backdrop, 'CENTER', 0, 0)
    button._nrsknBarKey = barKey
    button.nrsknui_backdrop = backdrop
    skinnedButtons[#skinnedButtons + 1] = button

    if button.Update then
        hooksecurefunc(button, 'Update', UpdateBackdropVisibility)
    end
    if button.UpdateAction then
        hooksecurefunc(button, 'UpdateAction', UpdateBackdropVisibility)
    end
    UpdateBackdropVisibility(button)

    if button.UpdateProfessionQuality then
        hooksecurefunc(button, 'UpdateProfessionQuality', SetProfessionQualityAlpha)
    end
    SetProfessionQualityAlpha(button)

    -- The default circular icon mask
    if button.IconMask then
        button.IconMask:Hide()
    end
    -- No cast shine, interrupt slash or target reticle, a nil write doesn't taint
    button.enableSpellFX = nil
    button.icon:NCDisablePixelSnap()
    button.icon:SetAllPoints(button)
    if button.cooldown then
        button.cooldown:NCDisablePixelSnap()
        button.cooldown:SetAllPoints(button)
    end
    if button.SpellHighlightTexture then
        button.SpellHighlightTexture:NCDisablePixelSnap()
        button.SpellHighlightTexture:SetAllPoints(button)
    end
    -- The autocast glow above the icon
    if button.AutoCastable then
        button.AutoCastable:SetDrawLayer('OVERLAY', 7)
    end

    if button.AutoCastOverlay then
        button.AutoCastOverlay:ClearAllPoints()
        button.AutoCastOverlay:SetPoint('TOPLEFT', button, 'TOPLEFT', -2, 2)
        button.AutoCastOverlay:SetPoint('BOTTOMRIGHT', button, 'BOTTOMRIGHT', 2, -2)
        if button.AutoCastOverlay.Shine then
            button.AutoCastOverlay.Shine:ClearAllPoints()
            button.AutoCastOverlay.Shine:SetPoint('TOPLEFT', button, 'TOPLEFT', 0, 0)
            button.AutoCastOverlay.Shine:SetPoint('BOTTOMRIGHT', button, 'BOTTOMRIGHT', 0, 0)
        end
    end

    if button.SpellActivationAlert then
        PlaceProcGlow(button)
    end

    -- Crops the edge Blizzard's own border covered
    button.icon:NCSetZoom()
    -- Stance buttons never check range
    if barKey ~= 'StanceBar' and not button._nrsknIcon then
        MirrorIcon(button)
    end
    RefreshCooldownDesaturation(button)
    RefreshZeroCount(button)

    return backdrop
end

-- Vehicle exit button --

-- Crops the bevel drawn into Blizzard's art
local EXIT_ICON_ZOOM = 0.88

-- In Bar 1's colors, Edit Mode keeps its place
local function StyleVehicleExitButton()
    local button = MainMenuBarVehicleLeaveButton
    if not button._nrsknIcon then
        -- Under ARTWORK, where the pushed look draws
        local icon = button:CreateTexture(nil, 'BORDER')
        icon:SetAllPoints(button)
        icon:SetTexture(button:GetNormalTexture():GetTexture())
        icon:NCSetZoom(EXIT_ICON_ZOOM)
        button:GetNormalTexture():SetAlpha(0)
        button._nrsknIcon = icon

        button:NCCreateBackdrop(0)
        button:NCAddBorders(nil, true)

        -- Both put Blizzard's highlight back, a click on a taxi also locks it on
        hooksecurefunc(button, 'Update', StyleButtonStates)
        button:HookScript('OnClick', StyleButtonStates)
    end

    ColorBackdrop(button, 'Bar1')
    StyleButtonStates(button)
end

-- Mouseover --

local function IsCursorOver(frame)
    local left, bottom, width, height = frame:GetRect()
    if not left then return false end

    local scale = frame:GetEffectiveScale()
    local x, y = GetCursorPosition()
    x, y = x / scale, y / scale
    return x >= left and x <= (left + width) and y >= bottom and y <= (bottom + height)
end

-- The flyout keeps only the bar whose button opened it shown
---@param container Frame
local function IsMouseOverFlyout(container)
    local flyout = SpellFlyout
    if not flyout or not flyout:IsShown() then return false end

    local owner = flyout.flyoutButton
    local backdrop = owner and owner.nrsknui_backdrop
    if not backdrop or backdrop:GetParent() ~= container then return false end

    return IsCursorOver(flyout)
end

-- Polls the cursor so the bar never blocks clicks or drags
local function PollMouseover(container)
    local isOver = IsMouseOverFlyout(container) or IsCursorOver(container)
    if isOver == container._isMouseOver then return end
    container._isMouseOver = isOver

    if isOver then
        -- Pet and stance bars stay hidden without a pet or stance, nil on every other bar
        if container._hasPetOrStance == false then return end
        -- Faster in combat, where the info is wanted sooner
        CombatSafeFade(container, 1, NRSKNUI:InCombat() and 0.1 or container._fadeInDur)
    elseif container._bonusBarActive then
        return
    elseif container._hasPetOrStance == false then
        CombatSafeFade(container, 0, 0.3)
    else
        CombatSafeFade(container, container._fadeAlpha, container._fadeOutDur)
    end
end

-- Vehicle --

-- Skyriding is bonusbar 5
local BONUS_BAR_STATES = '[bonusbar:5][vehicleui][overridebar][possessbar] vehicle; normal'

-- Bar 1 shows in full while in a vehicle or skyriding
local function SetupBonusBarOverride(bar1Container)
    if bar1Container._stateFrame then return end

    local stateFrame = CreateFrame('Frame', 'NRSKNUI_BonusBarStateFrame', UIParent, 'SecureHandlerStateTemplate')
    stateFrame:SetSize(1, 1)
    stateFrame:Hide()
    stateFrame.container = bar1Container

    stateFrame:SetAttribute('_onstate-bonusbar', [[ self:CallMethod("OnBonusBarChange", newstate)]])

    function stateFrame:OnBonusBarChange(state)
        local container = self.container
        if not container._bonusBarOverrideEnabled then
            container._bonusBarActive = false
            return
        end

        if state == 'vehicle' then
            container._bonusBarActive = true
            CombatSafeFade(container, 1, 0.3)
        else
            container._bonusBarActive = false
            if not container._isMouseOver then
                CombatSafeFade(container, container._mouseoverEnabled and container._fadeAlpha or 1, 0)
            end
        end
    end

    RegisterStateDriver(stateFrame, 'bonusbar', BONUS_BAR_STATES)
    bar1Container._stateFrame = stateFrame
end

function ActionBars:UpdateBonusBarOverride()
    -- The options can change it before the bars are built
    local bar1Container = _G[GetContainerName('Bar1')]
    if not bar1Container then return end

    local enabled = self.db.MouseoverOverride
    bar1Container._bonusBarOverrideEnabled = enabled

    if not enabled then
        bar1Container._bonusBarActive = false
        if not bar1Container._isMouseOver then
            CombatSafeFade(bar1Container, bar1Container._mouseoverEnabled and bar1Container._fadeAlpha or 1, 0)
        end
    elseif bar1Container._stateFrame then
        bar1Container._stateFrame:OnBonusBarChange(SecureCmdOptionParse(BONUS_BAR_STATES))
    end
end

-- Setup --

local PET_BAR_EVENTS = {
    'PET_BAR_UPDATE',
    'UNIT_PET',
    'PLAYER_CONTROL_GAINED',
    'PLAYER_CONTROL_LOST',
    'PLAYER_FARSIGHT_FOCUS_CHANGED',
}
local STANCE_BAR_EVENTS = {
    'UPDATE_SHAPESHIFT_FORMS',
    'UPDATE_SHAPESHIFT_FORM',
    'PLAYER_ENTERING_WORLD',
}

local function HasStances()
    return GetNumShapeshiftForms() > 0
end

-- Pet and stance bars hide by alpha, so the mouseover keeps working
local function SetupSpecialBarVisibility(container, events, visibilityCheckFn, barKey)
    if container._visibilityEvents then return end
    container._hasPetOrStance = false

    local function UpdateVisibility()
        local hasPetOrStance = ActionBars.db.Bars[barKey].Enabled and visibilityCheckFn()
        container._hasPetOrStance = hasPetOrStance

        local targetAlpha = 1
        if not hasPetOrStance then
            targetAlpha = 0
        elseif container._mouseoverEnabled and not container._isMouseOver then
            targetAlpha = container._fadeAlpha
        end
        CombatSafeFade(container, targetAlpha, 0.3)
    end

    container._updatePetVisibility = UpdateVisibility

    -- Not the module, whose own PLAYER_ENTERING_WORLD this would replace
    local owner = NRSKNUI:EmbedEvents({})
    for _, event in ipairs(events) do
        owner:RegisterEvent(event, UpdateVisibility)
    end
    UpdateVisibility()
    container._visibilityEvents = owner
end

local function HideMainBarArt()
    local bar = MainActionBar
    if bar._nrsknArtHidden then return end
    bar._nrsknArtHidden = true

    bar:NCBanish('BorderArt')
    bar:NCBanish('EndCaps')
    bar:NCBanish('ActionBarPageNumber')

    local function HideDividers(selfBar)
        for _, pool in ipairs({ selfBar.HorizontalDividersPool, selfBar.VerticalDividersPool }) do
            for divider in pool:EnumerateActive() do
                divider:Hide()
            end
        end
    end

    hooksecurefunc(bar, 'UpdateDividers', HideDividers)
    if bar.HorizontalDividersPool then
        HideDividers(bar)
    end
end

-- Off screen rather than hidden, so they keep updating for our bars
local function HideBlizzardBars()
    -- Bar 1 can't be turned off properly, so it would take clicks meant for ours
    for _, frameInfo in pairs(BAR_FRAME_MAP) do
        _G[frameInfo.frame]:EnableMouse(false)
    end

    for _, frame in ipairs({ PetActionBar, StanceBar, MultiBar5, MultiBar6, MultiBar7 }) do
        frame:SetParent(UIParent)
        frame:ClearAllPoints()
        frame:SetPoint('TOP', UIParent, 'BOTTOM', 0, -500)
    end

    HideMainBarArt()
end

local function InitializeBars()
    for barKey in pairs(BAR_FRAME_MAP) do
        -- Reused, re-enabling the module would otherwise leave the first one behind, still shown
        local containerName = GetContainerName(barKey)
        local container = _G[containerName] or CreateFrame('Frame', containerName, UIParent)
        container:SetRolesets('actionBars')
        container._isMouseOver = false

        if barKey == 'Bar1' then
            SetupBonusBarOverride(container)
        elseif barKey == 'PetBar' then
            SetupSpecialBarVisibility(container, PET_BAR_EVENTS, PetHasActionBar, 'PetBar')
        elseif barKey == 'StanceBar' then
            SetupSpecialBarVisibility(container, STANCE_BAR_EVENTS, HasStances, 'StanceBar')
        end
    end

    -- Every step on the empty containers builds the buttons into them
    ActionBars:ApplySettings(Apply.All)

    SetCVar('countdownForCooldowns', 1)

    for _, event in ipairs(BACKDROP_EVENTS) do
        backdropEvents:RegisterEvent(event, OnBackdropEvent)
    end

    -- Hooked once, the module can be enabled again from the options
    if not ActionBars._hooksSetup then
        ActionBars._hooksSetup = true

        -- The proc glow sized to the button, without its start flash
        hooksecurefunc(ActionButtonSpellAlertManager, 'ShowAlert', function(_, button)
            if not button.nrsknui_backdrop then return end

            local alert = button.SpellActivationAlert
            if alert.ProcStartFlipbook then
                alert.ProcStartFlipbook:SetAlpha(0)
            end
            PlaceProcGlow(button)
        end)

        -- Shared by the action and pet bars, Blizzard has just colored the keybind
        hooksecurefunc('ActionButton_UpdateRangeIndicator', function(button, checksRange, inRange)
            if not button.nrsknui_backdrop then return end

            button._nrsknOutOfRange = checksRange and not inRange
            PaintButton(button)
        end)
    end
end

function ActionBars:OnEnable()
    if NRSKNUI:ShouldNotLoadModule() then return end

    NRSKNUI:RunWhenSafe(function()
        if NRSKNUI.enteredWorld then
            -- Enabled later from the options, Blizzard's setup is long done
            InitializeBars()
        else
            -- Blizzard's bars are set up by then and a reload in combat enters lockdown right after it
            self:RegisterEvent('PLAYER_ENTERING_WORLD', function()
                self:UnregisterEvent('PLAYER_ENTERING_WORLD')
                NRSKNUI:RunWhenSafe(InitializeBars)
            end)
        end
    end)
end

-- Updates --

-- Each step takes one bar and waits for the bars, as the options can open before them

-- Resolved live, a profile switch guts the captured bar table and drags write into it
local function RegisterBarAnchor(barKey)
    NRSKNUI.Anchors:Register(ActionBars, 'ActionBars_' .. barKey, nil, 'actionBars', {
        groups = 'actionBars',
        displayName = BAR_FRAME_MAP[barKey].name,
        frameName = GetContainerName(barKey),
        guiContext = barKey,
        db = function(aceModule) return aceModule.db.Bars[barKey] end,
        apply = function(aceModule) aceModule:ApplySettings(Apply.Position, barKey) end,
    })
end

-- The corner the first button sits in
local function GetBarPoint(barDB)
    if barDB.Layout == 'HORIZONTAL' then
        return barDB.GrowthDirection == 'LEFT' and 'BOTTOMRIGHT' or 'BOTTOMLEFT'
    end
    return barDB.GrowthDirection == 'LEFT' and 'TOPRIGHT' or 'TOPLEFT'
end

-- Buttons per row and the container size they fill
local function GetBarGrid(buttonSize, spacing, totalButtons, buttonsPerLine)
    local columns = max(1, min(buttonsPerLine, totalButtons))
    local rows = ceil(totalButtons / columns)
    return columns, columns * buttonSize + (columns - 1) * spacing, rows * buttonSize + (rows - 1) * spacing
end

-- Each backdrop hangs off the one before it, a new row off the first of the last row
local function PositionBackdrop(bar, backdrop, index, buttonsPerRow, point, buttonSpacing, lastBackdrop, lastRowBackdrop)
    local anchorUp = point == 'BOTTOMLEFT' or point == 'BOTTOMRIGHT'
    local anchorLeft = point == 'BOTTOMRIGHT' or point == 'TOPRIGHT'
    local anchorPoint, relFrame, relPoint, x, y

    if index == 1 then
        anchorPoint = point
        relFrame = bar
        relPoint = point
        x, y = 0, 0
    elseif (index - 1) % buttonsPerRow == 0 then
        anchorPoint, relFrame, relPoint, x, y = 'TOP', lastRowBackdrop, 'BOTTOM', 0, -buttonSpacing
        if anchorUp then
            anchorPoint, relPoint, y = 'BOTTOM', 'TOP', buttonSpacing
        end
    else
        anchorPoint, relFrame, relPoint, x, y = 'LEFT', lastBackdrop, 'RIGHT', buttonSpacing, 0
        if anchorLeft then
            anchorPoint, relPoint, x = 'RIGHT', 'LEFT', -buttonSpacing
        end
    end

    backdrop:ClearAllPoints()
    backdrop:SetPoint(anchorPoint, relFrame, relPoint, x, y)
end

-- Auto opens away from the screen edge the bar hangs from
---@param barKey string
---@param container Frame
---@return string direction
local function GetEffectiveFlyoutDirection(barKey, container)
    local barDB = ActionBars.db.Bars[barKey]
    if barDB.FlyoutDirection ~= 'AUTO' then
        return barDB.FlyoutDirection
    end

    local anchorPoint = barDB.Position.AnchorTo
    local width, height = container:GetSize()
    if width < height then
        return anchorPoint:find('RIGHT') and 'LEFT' or 'RIGHT'
    end
    return anchorPoint:find('TOP') and 'DOWN' or 'UP'
end

-- Fonts, sizes and anchors
---@param barKey string
function ActionBars:UpdateBarTexts(barKey)
    local barDB = self.db.Bars[barKey]
    if not _G[GetContainerName(barKey)] or not barDB.Enabled then return end

    local prefix = BAR_FRAME_MAP[barKey].prefix
    for i = 1, barDB.TotalButtons do
        local button = _G[prefix .. i]
        if button then
            StyleButtonText(button, barKey)
        end
    end
end

---@param barKey string
function ActionBars:UpdateBarProfessionTextures(barKey)
    for _, button in ipairs(skinnedButtons) do
        if button._nrsknBarKey == barKey then
            SetProfessionQualityAlpha(button)
        end
    end
end

---@param barKey string
function ActionBars:UpdateBarPosition(barKey)
    local container = _G[GetContainerName(barKey)]
    if not container then return end

    container:NCApplyPosition(self.db.Bars[barKey])
    -- Auto picks its side from the screen point the bar hangs from
    self:UpdateBarFlyoutDirection(barKey)
end

---@param barKey string
function ActionBars:UpdateBarMouseover(barKey)
    local container = _G[GetContainerName(barKey)]
    if not container then return end

    -- A bar's own mouseover still takes the global fade durations
    local global = self.db.Mouseover
    local mouseover = BarOrGlobal(self.db.Bars[barKey].Mouseover, global)
    container._fadeAlpha = mouseover.Alpha
    container._fadeInDur = global.FadeInDuration
    container._fadeOutDur = global.FadeOutDuration
    container._mouseoverEnabled = mouseover.Enabled

    if mouseover.Enabled then
        container:NCApplyOnUpdate(0.1, PollMouseover)
    else
        container:NCApplyOnUpdate()
        container._isMouseOver = false
    end

    if container._isMouseOver or container._bonusBarActive then return end

    local alpha = mouseover.Enabled and mouseover.Alpha or 1
    CombatSafeFade(container, container._hasPetOrStance == false and 0 or alpha, 0)
end

---@param barKey string
function ActionBars:UpdateBarLayout(barKey)
    local container = _G[GetContainerName(barKey)]
    if not container then return end

    local barDB = self.db.Bars[barKey]
    local buttonSize = barDB.ButtonSize
    local buttonSpacing = barDB.Spacing
    local totalButtons = barDB.TotalButtons
    local frameInfo = BAR_FRAME_MAP[barKey]
    local point = GetBarPoint(barDB)
    local buttonsPerRow, containerWidth, containerHeight = GetBarGrid(buttonSize, buttonSpacing, totalButtons, barDB.ButtonsPerLine)

    container:SetSize(containerWidth, containerHeight)
    -- A profile switch places the bar before sizing it, so the grid point is worked out again
    container:NCRefreshGridPoint()

    local lastBackdrop = nil
    local lastRowBackdrop = nil

    for i = 1, totalButtons do
        local button = _G[frameInfo.prefix .. i]
        if button then
            local backdrop = button.nrsknui_backdrop

            -- A button the bar didn't show before
            if not backdrop then
                StyleButtonTextures(button)
                backdrop = CreateButtonBackdrop(button, barKey, i, buttonSize)
                backdrop:SetParent(container)
            end

            backdrop:Show()
            button:SetSize(buttonSize, buttonSize)
            backdrop:SetSize(buttonSize, buttonSize)
            PositionBackdrop(container, backdrop, i, buttonsPerRow, point, buttonSpacing, lastBackdrop, lastRowBackdrop)

            if i == 1 or (i - 1) % buttonsPerRow == 0 then
                lastRowBackdrop = backdrop
            end
            lastBackdrop = backdrop

            if button.SpellActivationAlert then
                PlaceProcGlow(button)
            end

            -- The keybind width follows the button
            StyleButtonText(button, barKey)
        end
    end

    for i = totalButtons + 1, 12 do
        local button = _G[frameInfo.prefix .. i]
        if button and button.nrsknui_backdrop then
            button.nrsknui_backdrop:Hide()
        end
    end

    -- Auto reads the size just set
    self:UpdateBarFlyoutDirection(barKey)
end

---@param barKey string
function ActionBars:UpdateBarFlyoutDirection(barKey)
    if NRSKNUI:InCombat() then return end
    -- Only Bar1 to Bar8 open flyouts
    if not barKey:match('^Bar%d$') then return end

    local container = _G[GetContainerName(barKey)]
    if not container then return end

    local flyoutDirection = GetEffectiveFlyoutDirection(barKey, container)
    local prefix = BAR_FRAME_MAP[barKey].prefix
    for i = 1, 12 do
        _G[prefix .. i]:SetAttribute('flyoutDirection', flyoutDirection)
    end
end

-- Pet and stance bars also hide by alpha through their own visibility check
---@param barKey string
function ActionBars:UpdateBarEnabled(barKey)
    local container = _G[GetContainerName(barKey)]
    if not container then return end

    local enabled = self.db.Bars[barKey].Enabled
    container:SetShown(enabled)
    if container._updatePetVisibility then
        container._updatePetVisibility()
    end

    if enabled then
        RegisterBarAnchor(barKey)
    else
        NRSKNUI.Anchors:Unregister('ActionBars_' .. barKey)
    end
end

-- Colors and the empty slot setting
---@param barKey string
function ActionBars:UpdateBarBackdropColors(barKey)
    for _, button in ipairs(skinnedButtons) do
        if button._nrsknBarKey == barKey then
            ColorBackdrop(button.nrsknui_backdrop, barKey)
            UpdateBackdropVisibility(button)
        end
    end

    if barKey == 'Bar1' then
        StyleVehicleExitButton()
    end
end

---@param step fun(self: ActionBarsModule, barKey: string)
---@param barKey string?
local function ForBars(step, barKey)
    if barKey then
        step(ActionBars, barKey)
        return
    end
    for key in pairs(BAR_FRAME_MAP) do
        step(ActionBars, key)
    end
end

-- Without a barKey the part covers every bar and the settings every bar shares
---@param part NorskenCore.Apply
---@param barKey string?
function ActionBars:ApplySettings(part, barKey)
    if NRSKNUI:ShouldNotLoadModule() or not self:IsEnabled() then return end

    NRSKNUI:RunWhenSafe(function()
        if part == Apply.All then
            HideBlizzardBars()
            ForBars(self.UpdateBarEnabled)
            ForBars(self.UpdateBarPosition)
            ForBars(self.UpdateBarMouseover)
            ForBars(self.UpdateBarLayout)
            ForBars(self.UpdateBarProfessionTextures)
            ForBars(self.UpdateBarBackdropColors)
            ForButtons(PaintButton)
            ForButtons(StyleButtonStates)
            ForButtons(RefreshCooldownDesaturation)
            ForButtons(RefreshZeroCount)
            self:UpdateBonusBarOverride()
        elseif part == Apply.Position then
            ForBars(self.UpdateBarPosition, barKey)
        elseif part == Apply.Layout then
            ForBars(self.UpdateBarLayout, barKey)
        elseif part == Apply.Text then
            ForBars(self.UpdateBarTexts, barKey)
            if not barKey then
                ForButtons(RefreshZeroCount)
            end
        elseif part == Apply.Look then
            ForBars(self.UpdateBarBackdropColors, barKey)
            if not barKey then
                ForButtons(StyleButtonStates)
                ForButtons(RefreshCooldownDesaturation)
            end
        elseif part == Apply.Color then
            ForBars(self.UpdateBarBackdropColors, barKey)
            if not barKey then
                ForButtons(PaintButton)
            end
        elseif part == Apply.Visibility then
            ForBars(self.UpdateBarEnabled, barKey)
            ForBars(self.UpdateBarMouseover, barKey)
            ForBars(self.UpdateBarProfessionTextures, barKey)
            self:UpdateBonusBarOverride()
        end
    end)
end

---Flips Enable Global Mouseover, for a macro to call
function ActionBars:ToggleMouseover()
    self.db.Mouseover.Enabled = not self.db.Mouseover.Enabled
    self:ApplySettings(Apply.Visibility)
end
