---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class UnitFramesModule
local UF = NRSKNUI:GetModule('UnitFrames')

function UF:UpdateDB()
    self.db = self.namespace.profile
end

-- another UI addon owns the unit frames, so ours stay off whatever the profile says
function UF:IsBlocked()
    return NRSKNUI.UFBlocked
end

---@class NorskenUF
local oUF = NRSKNUI.oUF
local Anchors = NRSKNUI.Anchors
local L = NRSKNUI.Libs.AL
local Apply = NRSKNUI.Enum.Apply

local UnregisterStateDriver = UnregisterStateDriver
local UnregisterUnitWatch = UnregisterUnitWatch
local RegisterUnitWatch = RegisterUnitWatch
local CreateFrame = CreateFrame
local format = string.format
local upper = string.upper
local ipairs = ipairs
local pairs = pairs
local error = error

UF.Elements = UF.Elements or {} -- name -> { Construct, Configure }, populated by element files.

---@param owner table frame or element the colour is cached on
---@param key string field name to cache under
---@param src table {r, g, b, a} read from the DB
---@return table cached
function UF.CacheColor(owner, key, src)
    local cached = owner[key]
    if not cached then
        cached = {}
        owner[key] = cached
    end
    cached[1], cached[2], cached[3], cached[4] = src[1], src[2], src[3], src[4]
    return cached
end

---Global show tooltip handler for all unit frames.
---@param unit string
function UF:ShowTooltip(unit)
    if GameTooltip:IsForbidden() then return end

    GameTooltip:SetOwner(UIParent, 'ANCHOR_NONE')
    GameTooltip:SetPoint('BOTTOMRIGHT', _G.NRSKNUI_TooltipAnchorFrame or GameTooltipDefaultContainer) -- Use my own anchor from 'Modules\AdvancedSkinning\Tooltips.lua' or fallback to default.

    if GameTooltip:SetUnit(unit) then
        GameTooltip:Show()
    end
end

---Global hide tooltip handler for all unit frames.
function UF:HideTooltip()
    GameTooltip:Hide()
end

---Construct a new oUF frame and apply the style function to it.
---@param name string
---@param frame oUF.UnitFrame
---@param unit string
function UF:ConstructElement(name, frame, unit)
    local def = UF.Elements[name]

    if def and def.Construct then
        def.Construct(frame, unit)
    end
end

---Turn an oUF element on or off. oUF registers its unit events for `__unit`, which a preview
---points at its stand-in, so a previewing frame switches under its own unit.
---@param frame oUF.UnitFrame
---@param name string
---@param enabled boolean
local function ToggleElement(frame, name, enabled)
    if frame:IsElementEnabled(name) == enabled then return end

    local previewUnit = frame.__unit
    if frame.nuiPreviewUnit then
        -- a forced group child past the roster has none; oUF registers it once it gets one
        frame.__unit = frame:GetAttribute('unit') or frame.nrsknUnit
    end
    if enabled then
        frame:EnableElement(name)
    else
        frame:DisableElement(name)
    end
    frame.__unit = previewUnit
end

---Set enabled/disabled for a constructed element on a frame.
---@param frame oUF.UnitFrame
---@param name string
---@param widget oUF.ToggleWidget?
---@param enabled boolean
local function SetElement(frame, name, widget, enabled)
    if not widget then return end

    ToggleElement(frame, name, enabled)
    widget:SetShown(enabled)
end

---Apply the DB Enabled flags to a frame's constructed elements.
---@param frame oUF.UnitFrame
---@param unit string
---@param uDB table
function UF:ApplyElementStates(frame, unit, uDB)
    -- Handle power element
    SetElement(frame, 'Power', frame.Power, uDB.Power.Enabled)
    if frame.powerBackground then frame.powerBackground:SetShown(uDB.Power.Enabled) end
    if frame.powerBorderFrame then frame.powerBorderFrame:SetShown(uDB.Power.Enabled) end

    -- Handle castbar element
    SetElement(frame, 'Castbar', frame.Castbar, uDB.Castbar.Enabled)

    -- Handle the native indicator elements.
    for _, def in ipairs(UF.UnitIndicators(frame.nuiConfig or unit)) do
        local tex = frame[def.element]
        local enabled = uDB.Indicators[def.key].Enabled

        if tex then
            ToggleElement(frame, def.element, enabled)
            if not enabled then
                tex:Hide()
            end
        end
    end

    -- oUF's Range element is a plain options table rather than a widget, so it cannot go through
    -- SetElement. Group frames are the only ones that carry it, see Elements/Range.lua.
    if frame.Range then
        local enabled = self.db.General.Range.Enabled
        ToggleElement(frame, 'Range', enabled)
        if not enabled then
            frame:SetAlpha(1) -- oUF's Disable leaves the frame at insideAlpha, which is not always opaque
        end
    end
end

-- Anchor pair and offset sign a frame chains off its predecessor with, by growth direction
local CHAIN_GROWTH = {
    UP = { from = 'BOTTOMLEFT', to = 'TOPLEFT', x = 0, y = 1 },
    DOWN = { from = 'TOPLEFT', to = 'BOTTOMLEFT', x = 0, y = -1 },
    LEFT = { from = 'TOPRIGHT', to = 'TOPLEFT', x = -1, y = 0 },
    RIGHT = { from = 'TOPLEFT', to = 'TOPRIGHT', x = 1, y = 0 },
}

-- Corner of the first frame a chain grows away from and the axis it grows along
local CHAIN_SPAN = {
    UP = { point = 'BOTTOMLEFT', vertical = true },
    DOWN = { point = 'TOPLEFT', vertical = true },
    LEFT = { point = 'TOPRIGHT', vertical = false },
    RIGHT = { point = 'TOPLEFT', vertical = false },
}

local chainSpans = {} ---@type table<string, Frame>

---What a chain's mover covers, the whole chain, so it can be grabbed anywhere
---@param key string chain key
---@return Frame
function UF:GetChainSpan(key)
    local span = chainSpans[key]
    if not span then
        span = CreateFrame('Frame', nil, UIParent)
        chainSpans[key] = span
    end
    return span
end

---Size the span to the whole chain, whether or not its units exist now
---@param key string chain key
function UF:UpdateChainSpan(key)
    local units = UF.Chains[key].units
    local first = UF.frames[units[1]]
    if not first then return end

    local uDB = UF.GetUnitDB(key)
    local growth = CHAIN_SPAN[uDB.GrowthDirection] or CHAIN_SPAN.DOWN
    local count = #units
    local size = growth.vertical and uDB.Height or uDB.Width
    local extent = count * size + (count - 1) * (uDB.Spacing or 0)

    local span = self:GetChainSpan(key)
    span:ClearAllPoints()
    span:SetPoint(growth.point, first, growth.point, 0, 0)
    span:SetSize(growth.vertical and uDB.Width or extent, growth.vertical and extent or uDB.Height)
end

---Place one frame from the DB. A chain frame past the first follows its predecessor instead
---@param frame oUF.UnitFrame
---@param unit string
---@param uDB table
function UF:ApplyUnitPosition(frame, unit, uDB)
    local key, index = UF.ChainIndex(unit)
    local previous = index and index > 1 and UF.frames[key .. (index - 1)]
    if not previous then
        frame:NCApplyPosition(uDB)
        return
    end

    local growth = CHAIN_GROWTH[uDB.GrowthDirection] or CHAIN_GROWTH.DOWN
    local spacing = uDB.Spacing or 0

    frame:ClearAllPoints()
    frame:NCSetPoint(growth.from, previous, growth.to, growth.x * spacing, growth.y * spacing)
    frame:SetFrameStrata(uDB.Strata or 'MEDIUM')
end

---Which elements run and whether the frame shows at all.
---@param frame oUF.UnitFrame
---@param unit string
---@param uDB table
function UF:ApplyFrameVisibility(frame, unit, uDB)
    if not frame.nuiBuilt then return end

    self:ApplyElementStates(frame, unit, uDB)
    if not frame.nuiPreviewUnit and not frame.nuiGroupChild then
        if uDB.Enabled and frame.nuiApplyVisibility then
            frame.nuiApplyVisibility(frame)
        elseif uDB.Enabled then
            RegisterUnitWatch(frame)
        else
            UnregisterUnitWatch(frame)
            frame:Hide()
        end
    end
end

---The whole DB on one frame: geometry, every element, then one ForceUpdate.
---@param frame oUF.UnitFrame
---@param unit string
---@param restyle table? redraw its aura buttons too, which spawning and previews never need: the
---pass's look stamps by config (UF:ApplySettings)
function UF:ConfigureFrame(frame, unit, restyle)
    local uDB = UF.GetUnitDB(frame.nuiConfig or unit)
    local general = self.db.General

    if not frame.nuiGroupChild then
        frame:NCSetSize(uDB.Width, uDB.Height)
        self:ApplyUnitPosition(frame, unit, uDB)
    elseif frame.nuiBuilt and not NRSKNUI:InCombat() then
        frame:NCSetSize(uDB.Width, uDB.Height)
    end

    for _, def in pairs(UF.Elements) do
        if def.Configure then
            def.Configure(frame, unit, uDB, general, restyle)
        end
    end
    -- After the elements, since some build their frames lazily in Configure.
    UF.ApplyFrameLayers(frame, UF.GetLayerMap())
    self:ApplyFrameVisibility(frame, unit, uDB)

    frame:UpdateAllElements('ForceUpdate')

    -- Preview overrides land last. They hand-drive elements that the pass above resets (the castbar
    -- has nothing to draw when its unit is idle), so they have to run after the final repaint.
    self:ApplyElementPreviews(frame, unit, frame.nuiPreviewUnit ~= nil)
end

---Run every element's preview hook for one frame. Everything these hooks touch is unprotected, so
---this is also the part of a preview that can be torn down mid-combat.
---@param frame oUF.UnitFrame
---@param unit string
---@param previewing boolean
function UF:ApplyElementPreviews(frame, unit, previewing)
    local uDB = UF.GetUnitDB(frame.nuiConfig or unit)
    local general = self.db.General

    for _, def in pairs(UF.Elements) do
        if def.Preview then
            def.Preview(frame, unit, uDB, general, previewing)
        end
    end
end

---Title-case a unit into a readable label, e.g. 'targettarget' -> 'TargetTarget'.
---@param unit string
---@return string
local function UnitLabel(unit)
    local label = unit:gsub('^%l', upper)    -- Player, Targettarget, ...
    return (label:gsub('target$', 'Target')) -- TargetTarget, FocusTarget, PetTarget
end

---Generate a global name for a unit frame, e.g. 'NUF_Player' or 'NUF_TargetTarget'.
---@param unit string
---@return string
local function GlobalName(unit)
    return 'NUF_' .. UnitLabel(unit)
end

---Spawn one unit, wire it up, and settle its visibility.
---@param unit string
---@param opts table? anchor overrides: skipAnchor, displayName, overlayFrame
---@return oUF.UnitFrame
function UF:SpawnUnit(unit, opts)
    opts = opts or {}

    local frame = UF.frames[unit]
    if not frame then
        frame = oUF:Spawn(unit, GlobalName(unit))
        UF.frames[unit] = frame

        if not opts.skipAnchor then
            -- db is resolved live rather than captured: UF.db is reassigned by UpdateDB()
            -- on a profile switch, so a captured table would write to the old profile.
            Anchors:Register(self, 'UnitFrame_' .. unit, frame, 'unitFrames_' .. UF.NormalizeUnit(unit), {
                displayName = opts.displayName or UF.UnitLabels[unit] or UnitLabel(unit),
                db = function() return UF.GetUnitDB(unit) end,
                apply = function() UF:ApplySettings(Apply.Position, UF.ConfigKey(unit)) end,
                groups = UF.ShowGroup(unit),
                guiContext = 'frame',
                overlayFrame = opts.overlayFrame,
            })
        end

        frame:UpdateAllElements('ForceUpdate')
    elseif not frame.nuiPreviewUnit then
        RegisterUnitWatch(frame)
    end

    -- oUF:Spawn registers the unit watch after the style ran, so visibility is settled again
    self:ApplyFrameVisibility(frame, unit, UF.GetUnitDB(unit))

    return frame
end

---Spawn a chain only once it's on, as spawning takes Blizzard's own frames for its units
---@param key string chain key
function UF:SpawnChain(key)
    local chain = UF.Chains[key]
    if UF.frames[chain.units[1]] or not UF.GetUnitDB(key).Enabled then return end

    oUF:SetActiveStyle(self.styleName)
    -- Each anchors to the one before, so they spawn in order and only the first gets a mover
    for index, unit in ipairs(chain.units) do
        local frame = self:SpawnUnit(unit, {
            skipAnchor = index > 1,
            displayName = chain.label,
            overlayFrame = index == 1 and self:GetChainSpan(key) or nil,
        })
        if index <= chain.previewCount then
            UF.Preview:Register(key, frame, 'player', format(chain.unitLabel, index))
        end
    end
    self:UpdateChainSpan(key)
end

-- Spawn units and register them with anchors
function UF:SpawnUnits()
    oUF:SetActiveStyle(self.styleName)

    for _, unit in ipairs(UF.SoloUnits) do
        local frame = self:SpawnUnit(unit)
        -- Shown as the player while its page is open, so its previews have a frame to draw on
        if unit ~= 'player' then
            UF.Preview:Register(unit, frame, 'player', UF.UnitLabels[unit])
        end
    end

    for key in pairs(UF.Chains) do
        self:SpawnChain(key)
    end
    self:SpawnGroups()
end

---@param target table
---@param source table<any, ColorMixin>
local function CopyColors(target, source)
    for key, color in next, source do
        target[key] = oUF:CreateColor(color:GetRGB())
    end
end

-- Core's palette into oUF.colors, rebuilt as oUF colors so the elements keep their curves
local function PushColors()
    local palette, colors = NRSKNUI.Colors, oUF.colors
    CopyColors(colors.power, palette.power)
    CopyColors(colors.runes, palette.runes)
    colors.power.STAGGER = colors.power.STAGGER or {}
    CopyColors(colors.power.STAGGER, palette.stagger)
    CopyColors(colors.reaction, palette.reaction)
    CopyColors(colors.class, palette.class)
    CopyColors(colors.dispel, palette.dispel)

    local status = palette.status
    colors.tapped = oUF:CreateColor(status.Tapped[1], status.Tapped[2], status.Tapped[3])
    colors.disconnected = oUF:CreateColor(status.Disconnected[1], status.Disconnected[2], status.Disconnected[3])
end

function UF:OnEnable()
    -- Main.lua already skips us on login, this catches the GUI toggle re-enabling us in session.
    if NRSKNUI.UFBlocked then return end

    self:UpdateDB()
    PushColors()
    self:RegisterMessage('NRSKNUI_COLORS_UPDATED', PushColors)

    -- List of unit frames that we tell SCM that we created, so SCM can find them easily by typing 'NUF' in the anchor search box.
    -- SCM only shows the labels and saves the frame name, so they can follow the language.
    self.NRSKNUFAnchors = {
        [L['Player']] = "NUF_Player",
        [L['Target']] = "NUF_Target",
        [L['Pet']] = "NUF_Pet",
        [L['Focus']] = "NUF_Focus",
        [L['Focus Target']] = "NUF_FocusTarget",
        [L['Target of Target']] = "NUF_TargetTarget",
    }
    for _, chain in pairs(UF.Chains) do
        for index, unit in ipairs(chain.units) do
            self.NRSKNUFAnchors[format(chain.unitLabel, index)] = GlobalName(unit)
        end
    end
    if SCMAPI and SCMAPI.RegisterAnchorParents then
        SCMAPI.RegisterAnchorParents("NorskenUI", self.NRSKNUFAnchors)
    end

    self.TagSeparator = self.db.TagSettings.Separator
    self.styleName = NRSKNUI.oUFPrefix .. 'Solo'

    if not self.styleRegistered then
        oUF:RegisterStyle(self.styleName, function(frame, unit) UF:BuildStyle(frame, unit) end)
        oUF:RegisterInitCallback(function(frame)
            local key = frame.nuiConfig -- only our own style sets this
            if key then
                UF:ApplyElementStates(frame, key, UF.GetUnitDB(key))
                -- Again after the auto-enable, since a preview forces elements off to hold an icon up.
                UF:ApplyElementPreviews(frame, key, frame.nuiPreviewUnit ~= nil)
            end
        end)

        self.styleRegistered = true
    end

    NRSKNUI.AuraTriggers.RegisterCallback(self, 'Invalidated', function() self:ReapplyAuraFilters() end)
    NRSKNUI.AuraIndicators.RegisterCallback(self, 'Invalidated', function(_, key) self:ReapplyAuraIndicators(key) end)

    self:RegisterEvent('GROUP_ROSTER_UPDATE')
    self:RegisterEvent('PLAYER_ENTERING_WORLD', 'UpdateArenaParty')
    self:RegisterEvent('UPDATE_ACTIVE_BATTLEFIELD', 'UpdateArenaParty')

    if NSAPI then
        NSAPI.RegisterCallback(self, 'NSRT_NICKNAME_UPDATED', function() NRSKNUI:RefreshAllTags() end)
    end

    -- Deferring the spawn of units until combat has ended.
    NRSKNUI:RunWhenSafe(function() self:SpawnUnits() end)

    self:HideBlizzardRaidFrames()
end

---@alias UF.ElementName 'Health'|'Power'|'Castbar'|'Tags'|'Indicators'|'Auras'|'AuraIndicators'|'Dispel'|'Range'|'ArenaSpec'|'ArenaTrinket'|'ArenaDR'
---@alias UF.AuraKind 'Buffs'|'Debuffs'|'Defensives'

-- the parts that redraw an element's aura buttons; the rest only place and re-point them
local RESTYLES = { [Apply.Look] = true, [Apply.Text] = true, [Apply.Color] = true }
-- frame-wide, only the shared settings send these: a font, the duration text or a colour,
-- which the buttons read too (a frame-wide Look is a bar texture, which they don't)
local FRAME_RESTYLES = { [Apply.Text] = true, [Apply.Color] = true }

---Apply what an edit changed. Each argument left out widens it: no key is the whole element,
---no element the frame, no configKey every frame.
---@param part NorskenCore.Apply
---@param configKey string? one config's frames
---@param element UF.ElementName? one element of them
---@param key UF.AuraKind? one aura kind of the Auras element
function UF:ApplySettings(part, configKey, element, key)
    local def = element and UF.Elements[element]
    if element and not def then
        error('UF:ApplySettings: no element ' .. element)
    end

    self:UpdateDB()
    self.TagSeparator = self.db.TagSettings.Separator
    NRSKNUI:RunWhenSafe(function()
        local general = self.db.General
        -- a redraw stamps each config's look once, as many frames share one
        local restyle = (part == Apply.All or (def and RESTYLES or FRAME_RESTYLES)[part]) and {} or nil
        UF:ForEachFrame(function(frame, unit)
            local uDB = UF.GetUnitDB(frame.nuiConfig or unit)
            if def then
                def.Configure(frame, unit, uDB, general, restyle, key)
                -- turning an element on can build its frames, as in ConfigureFrame
                UF.ApplyFrameLayers(frame, UF.GetLayerMap())
                if part == Apply.Visibility then
                    self:ApplyFrameVisibility(frame, unit, uDB)
                end
                frame:UpdateAllElements('ForceUpdate')
                -- after the repaint, as ApplyElementPreviews runs
                if def.Preview then
                    def.Preview(frame, unit, uDB, general, frame.nuiPreviewUnit ~= nil)
                end
            elseif part == Apply.Position then
                if not frame.nuiGroupChild then
                    self:ApplyUnitPosition(frame, unit, uDB)
                end
            elseif part == Apply.Visibility then
                self:ApplyFrameVisibility(frame, unit, uDB)
            else
                self:ConfigureFrame(frame, unit, restyle)
            end
        end, configKey)
        if def then return end

        -- Party and Friendly Arena both decide which group draws an arena team
        local arenaTeam = part == Apply.Visibility and (configKey == 'party' or configKey == 'arenaParty')
        for groupKey in pairs(UF.GroupConfigs) do
            if not configKey or configKey == groupKey or arenaTeam then
                if part == Apply.Visibility then
                    self:ApplyGroupVisibility(groupKey)
                else
                    self:LayoutGroup(groupKey)
                end
            end
        end
        for chainKey in pairs(UF.Chains) do
            if not configKey or configKey == chainKey then
                -- Turning a chain on spawns it, as does a profile that has it on
                if part == Apply.Visibility or part == Apply.All then
                    self:SpawnChain(chainKey)
                end
                -- Size, spacing and growth all move the chain's footprint
                if part ~= Apply.Visibility then
                    self:UpdateChainSpan(chainKey)
                end
            end
        end
    end)
end

function UF:OnDisable()
    NRSKNUI.AuraTriggers.UnregisterCallback(self, 'Invalidated')
    NRSKNUI.AuraIndicators.UnregisterCallback(self, 'Invalidated')
    if NSAPI then
        NSAPI.UnregisterCallback(self, 'NSRT_NICKNAME_UPDATED')
    end
    UF.Preview:ReleaseAll()
    NRSKNUI:RunWhenSafe(function()
        for _, frame in pairs(UF.frames) do
            UnregisterUnitWatch(frame)
            frame:Hide()
        end
        for _, group in pairs(UF.groups) do
            UnregisterStateDriver(group.container, 'visibility')
            group.container:Hide()
        end
    end)
end
