---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class UnitFramesModule
local UF = NRSKNUI:GetModule('UnitFrames')

local SpellDiminishStatusTrayItemMixin = SpellDiminishStatusTrayItemMixin
local GetSpecializationInfoByID = GetSpecializationInfoByID
local GetNumArenaOpponentSpecs = GetNumArenaOpponentSpecs
local UnregisterUnitWatch = UnregisterUnitWatch
local RegisterUnitWatch = RegisterUnitWatch
local hooksecurefunc = hooksecurefunc
local issecretvalue = issecretvalue
local IsInInstance = IsInInstance
local CreateFrame = CreateFrame
local UnitExists = UnitExists
local GetTime = GetTime
local wipe = table.wipe
local ipairs = ipairs
local select = select
local unpack = unpack
local pairs = pairs

local UpdateArenaOpponentSpecDisplay = UnitFrameUtil.UpdateArenaOpponentSpecDisplay
local GetArenaCrowdControlDuration = C_PvP.GetArenaCrowdControlDuration
local RequestCrowdControlSpell = C_PvP.RequestCrowdControlSpell
local GetActiveMatchState = C_PvP.GetActiveMatchState
local CreateDuration = C_DurationUtil.CreateDuration
local GetSpellTexture = C_Spell.GetSpellTexture
local After = C_Timer.After

local DurationTimeModifier = Enum.DurationTimeModifier
local QUESTION_MARK_ICON = QUESTION_MARK_ICON
local MatchState = Enum.PvPMatchState

-- The PvP trinket, shown in the preview and until the opponent's own is known
local TRINKET_SPELL = 336126
-- A Gladiator's Badge, greyed for an opponent with no crowd control breaker
local NO_TRINKET_ICON = 135884

-- One spec per arena frame for the preview
local PREVIEW_SPEC_IDS = { 62, 250, 105, 577, 270 }
-- A stun, an incapacitate and a disorient
local PREVIEW_DR_SPELLS = { 853, 118, 5782 }
local PREVIEW_TRINKET_SECONDS = 90
local PREVIEW_DR_SECONDS = 18

-- Blizzard's tray spaces its items 2 apart
local DR_ICON_GAP = 2
-- Blizzard's immune shield, from SpellDiminishStatusTrayItemTemplate
local DR_IMMUNE_ATLAS = 'GM-icon-role-tank'
local DR_IMMUNE_ICON_SIZE = 26

-- A missing opponent mid-match, as a stealthed one, stays on screen this faded
local MISSING_ALPHA = 0.5
-- Blizzard reports a false trinket cooldown at round start, from gear swapped before it
local TRINKET_QUIET_SECONDS = 1

---@class UnitFramesArenaIcon
---@field holder Frame
---@field icon Texture
---@field elements? table what UpdateArenaOpponentSpecDisplay draws on
---@field cooldown? Cooldown
---@field state? Texture a DR dummy's state art
---@field immune? Texture the immune DR dummy's shield
---@field previewing? boolean
---@field none? boolean an opponent with no crowd control breaker, greyed for good

-- Dummy DR icons, as Blizzard's tray only fills in a match
---@class UnitFramesArenaDRPreview
---@field holder Frame
---@field icons UnitFramesArenaIcon[]

-- One of CompactArenaFrame's members, the parts of it we take over
---@class UnitFramesBlizzardArenaMember : Frame
---@field CcRemoverFrame ArenaUnitFrameCcRemoverTemplate
---@field SpellDiminishStatusTray SpellDiminishStatusTrayTemplate

local events = NRSKNUI:EmbedEvents({})
local isListening = false
local trinketQuietUntil = 0

-- Slots whose opponent showed in this arena, as a skirmish can give no specs to count by
local seenSlots = {} ---@type table<number, boolean>

-- Blizzard's DR trays we moved, by tray
local trayFrames = {} ---@type table<Frame, oUF.UnitFrame>

---@param parent Frame
---@return UnitFramesArenaIcon
local function CreateIcon(parent)
    local holder = CreateFrame('Frame', nil, parent)
    holder:NCCreateBackdrop()
    holder:NCAddBorders()

    local icon = holder:CreateTexture(nil, 'ARTWORK')
    icon:SetAllPoints()
    icon:NCSetZoom()
    return { holder = holder, icon = icon }
end

---@param parent Frame
---@return UnitFramesArenaIcon
local function CreateCooldownIcon(parent)
    local icon = CreateIcon(parent)
    local cooldown = CreateFrame('Cooldown', nil, icon.holder, 'CooldownFrameTemplate')
    cooldown:SetAllPoints()
    cooldown:SetDrawEdge(false)
    cooldown:SetDrawBling(false)
    icon.cooldown = cooldown
    return icon
end

---@param seconds number
---@param elapsed number
local function PreviewDuration(seconds, elapsed)
    local duration = CreateDuration()
    duration:SetTimeFromStart(GetTime() - elapsed, seconds)
    return duration
end

---@param fn fun(frame: oUF.UnitFrame)
local function EachArenaFrame(fn)
    for _, unit in ipairs(UF.Chains.arena.units) do
        local frame = UF.frames[unit]
        if frame and frame.nuiArenaSpec then
            fn(frame)
        end
    end
end

-- Spec --

---@param frame oUF.UnitFrame
local function DrawSpec(frame)
    -- A previewing frame draws a dummy spec instead
    if frame.nuiPreviewUnit then return end

    UpdateArenaOpponentSpecDisplay(frame.nuiArenaSpec.elements, frame.__unitIndex)
end

-- Trinket --

---@param frame oUF.UnitFrame
local function DrawTrinketCooldown(frame)
    -- A team frame's token moves with the roster
    local unit = frame.__unit
    if frame.nuiPreviewUnit or not UnitExists(unit) or GetTime() < trinketQuietUntil then return end

    local trinket = frame.nuiArenaTrinket
    local duration = GetArenaCrowdControlDuration(unit)
    trinket.cooldown:SetCooldownFromDurationObject(duration)
    -- Greyed while it's down, IsActive can be secret and SetDesaturated takes one
    if not trinket.none then
        trinket.icon:SetDesaturated(duration:IsActive(DurationTimeModifier.RealTime))
    end
end

-- A missing breaker stays greyed
---@param trinket UnitFramesArenaIcon
local function ShowTrinketReady(trinket)
    if trinket.none then return end

    trinket.icon:SetDesaturated(false)
end

---@param frame oUF.UnitFrame
local function ClearTrinket(frame)
    local trinket = frame.nuiArenaTrinket
    trinket.none = nil
    trinket.icon:SetTexture(GetSpellTexture(TRINKET_SPELL))
    trinket.icon:SetDesaturated(false)
    trinket.cooldown:Clear()
end

local function DrawTeamTrinkets()
    UF:ForEachFrame(DrawTrinketCooldown, 'arenaParty')
end

-- DR --

---@class UnitFramesArenaDRColors
---@field running colorRGBA
---@field immune colorRGBA

local drColors = {} ---@type table<oUF.UnitFrame, UnitFramesArenaDRColors>
-- Our state art on Blizzard's tray items, also which items we follow
local itemStates = {} ---@type table<Frame, Texture>

-- The aura look's dispel art inside the black border, above the swipe so it keeps its color
---@param parent Frame
---@param cooldown Cooldown
---@return Texture
local function CreateStateArt(parent, cooldown)
    local host = CreateFrame('Frame', nil, parent)
    host:SetAllPoints()
    host:SetFrameLevel(cooldown:GetFrameLevel() + 1)

    local art = host:CreateTexture(nil, 'OVERLAY')
    art:SetTexture(NRSKNUI.AURA_OVERLAY_TEXTURE)
    art:NCSetInside(parent)
    return art
end

-- Off Blizzard's blocked arena frame, where it would stop listening for DR
---@param frame oUF.UnitFrame
local function PlaceTray(frame)
    local tray = frame.nuiArenaDR
    tray:SetParent(frame)
    tray:ClearAllPoints()
    local position = UF.GetUnitDB(frame.nuiConfig).DR.Position
    tray:NCSetPoint(position.AnchorFrom, frame, position.AnchorTo, position.XOffset, position.YOffset)
end

---@param frame oUF.UnitFrame
---@return UnitFramesArenaDRPreview
local function CreateDRPreview(frame)
    local holder = CreateFrame('Frame', nil, frame)
    local icons = {}
    for index, spellID in ipairs(PREVIEW_DR_SPELLS) do
        local dummy = CreateCooldownIcon(holder)
        dummy.icon:SetTexture(GetSpellTexture(spellID))
        dummy.state = CreateStateArt(dummy.holder, dummy.cooldown)
        icons[index] = dummy
    end

    -- The last dummy stands for an immune target, the shield on its top edge as Blizzard's
    local last = icons[#icons]
    local shield = CreateFrame('Frame', nil, last.holder)
    shield:SetFrameLevel(last.cooldown:GetFrameLevel() + 2)
    local immune = shield:CreateTexture(nil, 'ARTWORK')
    immune:SetAtlas(DR_IMMUNE_ATLAS)
    immune:NCSetSize(DR_IMMUNE_ICON_SIZE, DR_IMMUNE_ICON_SIZE)
    immune:NCSetPoint('CENTER', last.holder, 'TOP')
    last.immune = immune
    return { holder = holder, icons = icons }
end

-- Laid out and counting down as the tray would be
---@param frame oUF.UnitFrame
---@param cfg table the DR block
local function ShowDRPreview(frame, cfg)
    local preview = frame.nuiArenaDRPreview
    if not preview then
        preview = CreateDRPreview(frame)
        frame.nuiArenaDRPreview = preview
    end

    local size = cfg.Size
    local count = #preview.icons
    local holder = preview.holder
    holder:NCSetSize(count * size + (count - 1) * DR_ICON_GAP, size)
    holder:ClearAllPoints()
    holder:NCSetGridPoint(cfg.Position.AnchorFrom, frame, cfg.Position.AnchorTo, cfg.Position.XOffset, cfg.Position.YOffset)

    local colors = drColors[frame]
    for index, dummy in ipairs(preview.icons) do
        dummy.holder:NCSetSize(size, size)
        dummy.holder:ClearAllPoints()
        dummy.holder:NCSetPoint('LEFT', holder, 'LEFT', (index - 1) * (size + DR_ICON_GAP), 0)
        local elapsed = (index - 1) * PREVIEW_DR_SECONDS / count
        dummy.cooldown:SetCooldownFromDurationObject(PreviewDuration(PREVIEW_DR_SECONDS, elapsed))
        -- The last dummy stands for an immune target
        dummy.state:SetVertexColor((index == count and colors.immune or colors.running):GetRGBA())
        dummy.state:SetShown(cfg.ColorBorder)
    end
    preview.icons[count].immune:SetShown(cfg.ShowImmuneIcon)
    holder:Show()
end

---@param item SpellDiminishStatusTrayItemTemplate
---@param frame oUF.UnitFrame
---@param cfg table the DR block
local function StyleTrayItem(item, frame, cfg)
    local state = itemStates[item]
    if not state then
        -- Blizzard's layout places the items, so the edges snap as the icon does
        item:NCAddBorders(nil, true)
        item.Icon:NCSetZoom()
        -- Blizzard's CooldownFrame_Set turns the edge off on every state, the bling it leaves
        item.Cooldown:SetDrawBling(false)
        state = CreateStateArt(item, item.Cooldown)
        itemStates[item] = state
        -- Blizzard put the shield a level over the cooldown, where our state art now sits
        item.ImmunityIndicator:SetFrameLevel(item.Cooldown:GetFrameLevel() + 2)
        -- The game only says whether the target is immune, Blizzard's UpdateState shows this from it
        hooksecurefunc(item.ImmunityIndicator, 'SetShown', function(_, immune)
            -- Colored even while hidden, so turning the setting on shows the state at once
            local colors = drColors[frame]
            state:SetVertexColorFromBoolean(immune, colors.immune, colors.running)
        end)
    end

    item:NCSetSize(cfg.Size, cfg.Size)
    state:SetShown(cfg.ColorBorder)
    -- Blizzard only shows and hides the shield, so its alpha stays ours
    item.ImmunityIndicator:SetAlpha(cfg.ShowImmuneIcon and 1 or 0)
end

-- Styled as it's created, Blizzard's later methods can get the item as a secret
---@param item SpellDiminishStatusTrayItemTemplate
local function OnTrayItemLoad(item)
    local frame = trayFrames[item:GetParent()]
    if not frame then return end

    StyleTrayItem(item, frame, UF.GetUnitDB(frame.nuiConfig).DR)
end

-- Visibility --

-- Looked at next frame, as an opponent that just left still exists while its event runs
local queuedLooks = {} ---@type table<oUF.UnitFrame, boolean>
local isLookQueued = false

-- A slot holds an opponent all match, whether or not its unit exists right now
---@param frame oUF.UnitFrame
---@return boolean
local function HoldsOpponent(frame)
    local _, instanceType = IsInInstance()
    if instanceType ~= 'arena' then return false end

    local index = frame.__unitIndex
    return index <= GetNumArenaOpponentSpecs() or seenSlots[index] == true
end

-- So the last round's health, its dead color and a cast can't show through
---@param frame oUF.UnitFrame
local function ShowWarmupLook(frame)
    frame:PauseAllElements()

    local health = frame.Health
    health:SetMinMaxValues(0, 1)
    health:SetValue(1)
    health:Show()
    -- Ours, so pausing leaves them up
    health.healthBackground:SetValue(0)
    health.OverDamageAbsorb:SetValue(0)
    UF.ColorHealthPreparation(health)

    if frame.Power then
        UF.EmptyPowerPreparation(frame)
    end
    frame:UpdateTags()
end

---@param frame oUF.UnitFrame
local function ShowLiveLook(frame)
    frame.nuiArenaMissing = nil
    frame.nuiMissingAlpha = nil
    frame:SetAlpha(1)
    frame:ResumeAllElements()
end

-- Before the first round and between rounds, when whoever exists isn't this round's
---@return boolean
local function InWarmup()
    local state = GetActiveMatchState()
    return state ~= MatchState.Engaged and state ~= MatchState.Complete
end

-- Unprotected, so it follows the opponent in combat too
---@param frame oUF.UnitFrame
local function UpdateLook(frame)
    if frame.nuiPreviewUnit or not HoldsOpponent(frame) then return end

    if InWarmup() then
        frame.nuiArenaMissing = true
        frame.nuiMissingAlpha = nil
        frame:SetAlpha(1)
        ShowWarmupLook(frame)
        return
    end

    if UnitExists(frame.nrsknUnit) then
        if frame.nuiArenaMissing then
            ShowLiveLook(frame)
        end
        -- A new opponent or one back from stealth, but the frame never hid so no OnShow redraws it
        frame:UpdateAllElements('ArenaOpponentSeen')
        frame:UpdateTags()
        return
    end

    -- The range fade owns the frame's alpha and reads this while the unit is gone
    frame.nuiArenaMissing = true
    frame.nuiMissingAlpha = MISSING_ALPHA
    frame:SetAlpha(MISSING_ALPHA)
end

local function UpdateQueuedLooks()
    isLookQueued = false
    for frame in pairs(queuedLooks) do
        UpdateLook(frame)
    end
    wipe(queuedLooks)
end

---@param frame oUF.UnitFrame
local function QueueLook(frame)
    queuedLooks[frame] = true
    if isLookQueued then return end

    isLookQueued = true
    After(0, UpdateQueuedLooks)
end

-- Out of combat only, as in an arena the unit watch only reports and the slot decides
---@param frame oUF.UnitFrame
local function ApplyVisibility(frame)
    -- Arena events reach this too, past the checks ApplyFrameVisibility makes first
    if frame.nuiPreviewUnit or not UF.GetUnitDB(frame.nuiConfig).Enabled then return end

    UnregisterUnitWatch(frame)
    if HoldsOpponent(frame) then
        RegisterUnitWatch(frame, true)
        if not frame:IsShown() then
            frame:Show()
            UpdateLook(frame)
        end
        return
    end

    if frame.nuiArenaMissing then
        ShowLiveLook(frame)
    end
    RegisterUnitWatch(frame)
end

local function ApplyAllVisibility()
    EachArenaFrame(ApplyVisibility)
end

-- Events --

local TEAM_UNITS = { 'player', 'party1', 'party2', 'party3', 'party4' }

-- A new arena or none, so the last one's opponents and trinkets are gone
local function OnEnteringWorld()
    wipe(seenSlots)
    EachArenaFrame(ClearTrinket)
    UF:ForEachFrame(ClearTrinket, 'arenaParty')
    EachArenaFrame(DrawSpec)
    NRSKNUI:RunWhenSafe(ApplyAllVisibility)
end

local function OnPrepSpecs()
    EachArenaFrame(DrawSpec)
    NRSKNUI:RunWhenSafe(ApplyAllVisibility)
end

---@param _ string
---@param unit string
---@param reason string
local function OnOpponentUpdate(_, unit, reason)
    local frame = UF.frames[unit]
    if not frame or not frame.nuiArenaSpec then return end

    if reason == 'seen' then
        seenSlots[frame.__unitIndex] = true
        -- Blizzard's frame asked for the trinket here, until oUF took its events
        RequestCrowdControlSpell(unit)
    end
    DrawSpec(frame)
    NRSKNUI:RunWhenSafe(ApplyAllVisibility)
    QueueLook(frame)
end

local function OnCooldownsUpdate()
    EachArenaFrame(DrawTrinketCooldown)
    DrawTeamTrinkets()
end

---@param frame oUF.UnitFrame
local function ClearTrinketCooldown(frame)
    local trinket = frame.nuiArenaTrinket
    trinket.cooldown:Clear()
    ShowTrinketReady(trinket)
end

-- Solo Shuffle rounds change through match states, with new opponents each round
local function OnMatchState()
    local state = GetActiveMatchState()
    if state == MatchState.Engaged then
        trinketQuietUntil = GetTime() + TRINKET_QUIET_SECONDS
    elseif state ~= MatchState.Complete then
        EachArenaFrame(ClearTrinketCooldown)
        UF:ForEachFrame(ClearTrinketCooldown, 'arenaParty')
    end
    EachArenaFrame(QueueLook)
    NRSKNUI:RunWhenSafe(ApplyAllVisibility)
end

---@param _ string
---@param unit string
local function OnTrinketSpell(_, unit)
    DrawTrinketCooldown(UF.frames[unit])
end

-- Blizzard's layout puts the trays back on its own frames
local function PlaceTrays()
    EachArenaFrame(PlaceTray)
end

-- Once, with the first arena frame, so arena costs nothing while it's off
local function Listen()
    if isListening then return end
    isListening = true

    events:RegisterEvent('PLAYER_ENTERING_WORLD', OnEnteringWorld)
    events:RegisterEvent('ARENA_PREP_OPPONENT_SPECIALIZATIONS', OnPrepSpecs)
    events:RegisterEvent('ARENA_OPPONENT_UPDATE', OnOpponentUpdate)
    events:RegisterEvent('ARENA_COOLDOWNS_UPDATE', OnCooldownsUpdate)
    events:RegisterEvent('PVP_MATCH_STATE_CHANGED', OnMatchState)
    for _, unit in ipairs(UF.Chains.arena.units) do
        events:RegisterUnitEvent('ARENA_CROWD_CONTROL_SPELL_UPDATE', unit, OnTrinketSpell)
    end
    -- A teammate's token can be any of these, so the whole team redraws
    for _, unit in ipairs(TEAM_UNITS) do
        events:RegisterUnitEvent('ARENA_CROWD_CONTROL_SPELL_UPDATE', unit, DrawTeamTrinkets)
    end

    hooksecurefunc(SpellDiminishStatusTrayItemMixin, 'OnLoad', OnTrayItemLoad)
    if _G.CompactArenaFrame then
        hooksecurefunc(_G.CompactArenaFrame, 'UpdateLayout', PlaceTrays)
    end
end

-- Elements --

---@param frame oUF.UnitFrame
---@param region Frame
---@param cfg table a Size and Position block
local function Place(frame, region, cfg)
    region:NCSetSize(cfg.Size, cfg.Size)
    region:ClearAllPoints()
    -- Centered on a frame of other height parity it'd sit on a half pixel, off its own edges
    region:NCSetGridPoint(cfg.Position.AnchorFrom, frame, cfg.Position.AnchorTo, cfg.Position.XOffset, cfg.Position.YOffset)
end

-- Nil in a game mode with no arena frames, as Plunderstorm
---@param index number
---@return UnitFramesBlizzardArenaMember?
local function BlizzardMember(index)
    local blizzard = _G.CompactArenaFrame
    return blizzard and blizzard.memberUnitFrames[index]
end

---@class UnitFramesElements
---@field ArenaSpec UnitFramesArenaElement
---@field ArenaTrinket UnitFramesArenaElement
---@field ArenaDR UnitFramesArenaElement
UF.Elements = UF.Elements or {}

---@class UnitFramesArenaElement

UF.Elements.ArenaSpec = {
    ---@param self oUF.UnitFrame
    ---@param unit string
    Construct = function(self, unit)
        if unit ~= 'arena' or self.nuiArenaSpec then return end

        local spec = CreateIcon(self)
        spec.elements = { specPortrait = spec.icon }
        self.nuiArenaSpec = spec

        -- oUF's warmup turns the unit watch back on, so arena frames run their own, see Visibility
        self:SetAttribute('oUF-enableArenaPrep', false)
        self.nuiApplyVisibility = ApplyVisibility
        Listen()
    end,

    ---@param self oUF.UnitFrame
    ---@param unit string
    ---@param uDB table
    ---@param general table?
    ---@param restyle table?
    Configure = function(self, unit, uDB, general, restyle)
        local spec = self.nuiArenaSpec
        if not spec then return end

        local cfg = uDB.Spec
        spec.holder:SetShown(cfg.Enabled)
        if not cfg.Enabled then return end

        Place(self, spec.holder, cfg)
        DrawSpec(self)
    end,

    ---@param self oUF.UnitFrame
    ---@param unit string
    ---@param uDB table
    ---@param general table?
    ---@param previewing boolean
    Preview = function(self, unit, uDB, general, previewing)
        local spec = self.nuiArenaSpec
        if not spec or not previewing then return end

        local icon = select(4, GetSpecializationInfoByID(PREVIEW_SPEC_IDS[self.__unitIndex]))
        spec.icon:SetTexture(icon)
    end,
}

UF.Elements.ArenaTrinket = {
    ---@param self oUF.UnitFrame
    ---@param unit string
    Construct = function(self, unit)
        if (unit ~= 'arena' and unit ~= 'arenaParty') or self.nuiArenaTrinket then return end

        local trinket = CreateCooldownIcon(self)
        self.nuiArenaTrinket = trinket
        ClearTrinket(self)
        trinket.cooldown:SetScript('OnCooldownDone', function()
            ShowTrinketReady(trinket)
        end)
        -- A teammate has no Blizzard frame to copy an icon from, so keeps the PvP trinket
        if unit ~= 'arena' then return end

        local member = BlizzardMember(self.__unitIndex)
        if not member then return end

        -- oUF unregisters Blizzard's trinket frame, this is the event that sets its icon
        local blizzard = member.CcRemoverFrame
        blizzard:RegisterUnitEvent('ARENA_CROWD_CONTROL_SPELL_UPDATE', self.nrsknUnit)
        -- Its untainted code checks the secret spell, which ours can't, so its icon is copied
        hooksecurefunc(blizzard.Icon, 'SetTexture', function(_, texture)
            -- Its question mark means nothing to break crowd control with
            local none = not issecretvalue(texture) and texture == QUESTION_MARK_ICON
            trinket.none = none
            trinket.icon:SetTexture(none and NO_TRINKET_ICON or texture)
            trinket.icon:SetDesaturated(none)
        end)
    end,

    ---@param self oUF.UnitFrame
    ---@param unit string
    ---@param uDB table
    ---@param general table?
    ---@param restyle table?
    Configure = function(self, unit, uDB, general, restyle)
        local trinket = self.nuiArenaTrinket
        if not trinket then return end

        local cfg = uDB.Trinket
        trinket.holder:SetShown(cfg.Enabled)
        if not cfg.Enabled then return end

        Place(self, trinket.holder, cfg)
        -- Team frames are built at login, so they listen only once their config is on
        if uDB.Enabled then
            Listen()
        end
    end,

    ---@param self oUF.UnitFrame
    ---@param unit string
    ---@param uDB table
    ---@param general table?
    ---@param previewing boolean
    Preview = function(self, unit, uDB, general, previewing)
        local trinket = self.nuiArenaTrinket
        if not trinket then return end

        if previewing then
            trinket.previewing = true
            trinket.icon:SetTexture(GetSpellTexture(TRINKET_SPELL))
            trinket.icon:SetDesaturated(true)
            trinket.cooldown:SetCooldownFromDurationObject(PreviewDuration(PREVIEW_TRINKET_SECONDS, 0))
        elseif trinket.previewing then
            trinket.previewing = nil
            ClearTrinket(self)
        end
    end,
}

UF.Elements.ArenaDR = {
    ---@param self oUF.UnitFrame
    ---@param unit string
    Construct = function(self, unit)
        if unit ~= 'arena' or self.nuiArenaDR then return end

        local member = BlizzardMember(self.__unitIndex)
        if not member then return end

        local tray = member.SpellDiminishStatusTray
        trayFrames[tray] = self
        self.nuiArenaDR = tray
    end,

    ---@param self oUF.UnitFrame
    ---@param unit string
    ---@param uDB table
    ---@param general table?
    ---@param restyle table?
    Configure = function(self, unit, uDB, general, restyle)
        local tray = self.nuiArenaDR
        if not tray then return end

        local cfg = uDB.DR
        drColors[self] = {
            running = NRSKNUI:CreateColor(unpack(cfg.RunningColor)),
            immune = NRSKNUI:CreateColor(unpack(cfg.ImmuneColor)),
        }
        tray:SetShown(cfg.Enabled)
        if not cfg.Enabled then return end

        PlaceTray(self)
        for _, item in ipairs({ tray:GetChildren() }) do
            -- The tray's only children are its items
            ---@cast item SpellDiminishStatusTrayItemTemplate
            StyleTrayItem(item, self, cfg)
        end
    end,

    ---@param self oUF.UnitFrame
    ---@param unit string
    ---@param uDB table
    ---@param general table?
    ---@param previewing boolean
    Preview = function(self, unit, uDB, general, previewing)
        if not self.nuiArenaDR then return end

        if previewing and uDB.DR.Enabled then
            ShowDRPreview(self, uDB.DR)
        elseif self.nuiArenaDRPreview then
            self.nuiArenaDRPreview.holder:Hide()
        end
    end,
}

-- Exports --

UF.InArenaWarmup = InWarmup
