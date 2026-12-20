---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class UnitFramesModule
local UF = NRSKNUI:GetModule('UnitFrames')
local Theme = NRSKNUI.Theme

local UnregisterStateDriver = UnregisterStateDriver
local UnregisterUnitWatch = UnregisterUnitWatch
local RegisterUnitWatch = RegisterUnitWatch
local ipairs, pairs = ipairs, pairs
local wipe = wipe
local CreateFrame = CreateFrame
local format = string.format

local LABEL_SIZE = 13
local LABEL_LEVEL = 1100 -- Absolute, so it clears the top layer of any frame.

---@class UnitFramesPreview
local Preview = {}
UF.Preview = Preview

local groups = {}      -- entry-based previews, i.e. the boss chain
local groupStates = {} -- header-driven previews, keyed by config key

---@param group string
---@return table
local function GetGroup(group)
    local state = groups[group]
    if not state then
        state = { wanted = false, active = false, entries = {} }
        groups[group] = state
    end
    return state
end

---@param frame oUF.UnitFrame
---@param text string
local function ShowLabel(frame, text)
    local label = frame.nuiPreviewLabel
    if not label then
        local overlay = CreateFrame('Frame', nil, frame)
        overlay:SetAllPoints(frame)
        overlay:SetFrameLevel(LABEL_LEVEL)

        label = overlay:CreateFontString(nil, 'OVERLAY')
        label:SetPoint('TOPRIGHT', frame, 'TOPRIGHT', 0, 16)
        label:SetFontStyle(nil, LABEL_SIZE, 'OUTLINE')
        frame.nuiPreviewLabel = label
    end

    label:SetTextColor(Theme.accent[1], Theme.accent[2], Theme.accent[3], 0) --TODO: Figure our what to do with this.
    label:SetText(text)
    label:Show()
end

---@param frame oUF.UnitFrame
local function HideLabel(frame)
    if frame.nuiPreviewLabel then
        frame.nuiPreviewLabel:Hide()
    end
end

---@param entry table
local function ApplyFrame(entry)
    local frame = entry.frame
    if frame.nuiPreviewUnit then return end

    frame.nuiPreviewUnit = entry.unit
    frame.__unit = entry.unit
    frame:EnableMouse(false)
    UnregisterUnitWatch(frame)
    RegisterUnitWatch(frame, true)
    frame:Show()
    UF:ConfigureFrame(frame, frame.nrsknUnit)

    ShowLabel(frame, entry.label)
end

---@param entry table
local function RestoreFrame(entry)
    local frame = entry.frame
    if not frame.nuiPreviewUnit then return end

    frame.nuiPreviewUnit = nil
    frame.__unit = frame.nrsknUnit
    frame:EnableMouse(true)

    HideLabel(frame)

    -- Clears the asState watch mode, ConfigureFrame re-registers the normal show/hide watch.
    UnregisterUnitWatch(frame)
    UF:ConfigureFrame(frame, frame.nrsknUnit)
end

---Register a frame as previewable. Calling it again for the same frame refreshes its preview data.
---@param group string preview group, e.g. 'boss'
---@param frame oUF.UnitFrame
---@param unit string the live unit the frame renders while previewing
---@param label string text drawn over the frame while previewing
function Preview:Register(group, frame, unit, label)
    local state = GetGroup(group)
    local entries = state.entries

    for _, entry in ipairs(entries) do
        if entry.frame == frame then
            entry.unit, entry.label = unit, label
            return
        end
    end

    local entry = { frame = frame, unit = unit, label = label }
    entries[#entries + 1] = entry

    -- Position in the group, read by elements that vary their preview per frame
    frame.nuiPreviewIndex = #entries

    -- A chain turned on while its page previews joins the preview straight away
    if state.active then
        ApplyFrame(entry)
    end
end

---@param group string
---@return boolean
function Preview:IsActive(group)
    return GetGroup(group).active
end

-- The combat watch only runs while something is being previewed.
local function UpdateCombatWatch()
    for _, state in pairs(groups) do
        if state.wanted then
            UF:RegisterMessage('NRSKNUI_COMBAT_CHANGED', 'OnPreviewCombat')
            return
        end
    end
    for _, state in pairs(groupStates) do
        if state.wanted then
            UF:RegisterMessage('NRSKNUI_COMBAT_CHANGED', 'OnPreviewCombat')
            return
        end
    end
    UF:UnregisterMessage('NRSKNUI_COMBAT_CHANGED')
end

---Apply a group that is wanted but not yet showing.
---@param state table
local function Apply(state)
    if state.active or NRSKNUI:InCombat() then return end

    state.active = true
    for _, entry in ipairs(state.entries) do
        ApplyFrame(entry)
    end
end

---Take a group off the screen, leaving `wanted` for the caller to decide.
---@param state table
local function Restore(state)
    if not state.active then return end
    state.active = false

    -- The label and the element previews are unprotected, so they always come down immediately.
    -- That matters on the combat path: a fake boss cast must not survive a pull.
    for _, entry in ipairs(state.entries) do
        HideLabel(entry.frame)
        UF:ApplyElementPreviews(entry.frame, entry.frame.nrsknUnit, false)
    end

    -- Restoring the frames themselves touches protected state, so hand that to the combat queue if
    -- the lockdown already landed. They keep rendering the preview unit until then.
    local function RestoreFrames()
        for _, entry in ipairs(state.entries) do
            RestoreFrame(entry)
        end
    end

    NRSKNUI:RunWhenSafe(RestoreFrames)
end

---Ask for a group to be previewed and keep asking until it is released.
---@param group string
function Preview:Request(group)
    local state = GetGroup(group)
    state.wanted = true
    UpdateCombatWatch()
    Apply(state)
end

---Drop the request and take the group off the screen.
---@param group string
function Preview:Release(group)
    local state = GetGroup(group)
    if not state.wanted and not state.active then return end

    state.wanted = false
    UpdateCombatWatch()
    Restore(state)
end

function Preview:ReleaseAll()
    for group in pairs(groups) do
        self:Release(group)
    end
end

-- Group previews --

-- A header with no show* attribute matching builds children from startingIndex alone, so a negative
-- one makes it lay out a full column of unit-less frames. See SecureGroupHeaders configureChildren.
---@param header oUF.Header
---@return number
local function ForcedStart(header)
    local perColumn = header:GetAttribute('unitsPerColumn') or UF.GROUP_SIZE
    local columns = header:GetAttribute('maxColumns') or 1
    return -(perColumn * columns - 1)
end

---@param key string
---@return table
local function GetGroupState(key)
    local state = groupStates[key]
    if not state then
        state = { wanted = false, active = false }
        groupStates[key] = state
    end
    return state
end

---@param frame oUF.UnitFrame
---@param index number
---@param label string
local function ForceChild(frame, index, label)
    -- ForceHeader is an OnAttributeChanged hook, so only a newly forced child pays the reconfigure.
    if not frame.nuiPreviewUnit then
        frame.nuiPreviewUnit = 'player'
        frame.__unit = 'player'
        frame:EnableMouse(false)

        UnregisterUnitWatch(frame)
        RegisterUnitWatch(frame, true)

        frame:Show()
        UF:ConfigureFrame(frame, frame.nuiConfig)
    else
        frame:Show()
    end

    frame.nuiPreviewIndex = index
    ShowLabel(frame, label)
end

---@param frame oUF.UnitFrame
local function RestoreChild(frame)
    if not frame.nuiPreviewUnit then return end

    frame.nuiPreviewUnit = nil
    -- The forced children past the real roster carry no unit, so fall back rather than nil it out.
    frame.__unit = frame:GetAttribute('unit') or frame.nrsknUnit
    frame:EnableMouse(true)

    HideLabel(frame)
    UnregisterUnitWatch(frame)
    RegisterUnitWatch(frame)
    UF:ConfigureFrame(frame, frame.nuiConfig)
end

---@param header oUF.Header
---@param fn fun(child: oUF.UnitFrame, index: number)
local function ForEachChild(header, fn)
    local index = 1
    local child = header:GetAttribute('child' .. index)
    while child do
        fn(child, index)
        index = index + 1
        child = header:GetAttribute('child' .. index)
    end
end

---Drive a forced header back to the forced state. Also the OnAttributeChanged hook, since the header
---resets startingIndex whenever it re-runs its own layout.
---@param header oUF.Header
local function ForceHeader(header)
    if not header.nuiForced or not header:IsShown() then return end

    local start = ForcedStart(header)

    -- Comparing first is what stops the SetAttribute below from recursing forever.
    if header:GetAttribute('startingIndex') ~= start then
        header:SetAttribute('startingIndex', start)
    end

    -- Numbering restarts per header so dummies read as subgroup members.
    ForEachChild(header, function(child, index)
        local label = header.nuiGroup
            and format('%s %d-%d', header.nuiLabel, header.nuiGroup, index)
            or format('%s %d', header.nuiLabel, index)

        ForceChild(child, index, label)
    end)
end

---@param key string
---@param state table
local function ApplyGroup(key, state)
    local group = UF.groups[key]
    if state.active or not group or NRSKNUI:InCombat() then return end

    state.active = true
    group.container.nuiPreviewing = true

    UnregisterStateDriver(group.container, 'visibility')
    group.container:Show()

    UF:PrimeGroupChildren(key)

    for _, header in ipairs(group.headers) do
        if not header.nuiHooked then
            header.nuiHooked = true
            header:HookScript('OnAttributeChanged', ForceHeader)
        end

        for attr in pairs(header.nuiShown) do
            header:SetAttribute(attr, nil)
        end

        header.nuiForced = true
        ForceHeader(header)
    end

    -- A centered party sits in by its empty slots; the preview fills all of them.
    if group.centeredFor then UF:LayoutGroup(key) end
end

---@param key string
---@param state table
local function RestoreGroup(key, state)
    local group = UF.groups[key]
    if not state.active or not group then return end
    state.active = false

    -- Labels and element previews are unprotected, so they always come down immediately.
    for _, header in ipairs(group.headers) do
        header.nuiForced = nil
        ForEachChild(header, function(child)
            HideLabel(child)
            UF:ApplyElementPreviews(child, child.nuiConfig, false)
        end)
    end

    NRSKNUI:RunWhenSafe(function()
        for _, header in ipairs(group.headers) do
            for attr, value in pairs(header.nuiShown) do
                header:SetAttribute(attr, value)
            end
            header:SetAttribute('startingIndex', 1)
            ForEachChild(header, RestoreChild)
        end

        group.container.nuiPreviewing = nil
        -- Back to the real member count, re-centered; LayoutGroup hands visibility back as well.
        if group.centeredFor then
            UF:LayoutGroup(key)
        else
            UF:ApplyGroupVisibility(key)
        end
    end)
end

---Stop honouring the forced state while a caller rewrites header attributes.
---@param key string config key
---@return boolean suspended whether ResumeGroup has to be called
function Preview:SuspendGroup(key)
    local state = groupStates[key]
    if not state or not state.active then return false end

    local group = UF.groups[key]
    if not group then return false end

    for _, header in ipairs(group.headers) do
        header.nuiForced = nil
    end
    return true
end

---@param key string config key
function Preview:ResumeGroup(key)
    local group = UF.groups[key]
    if not group then return end

    for _, header in ipairs(group.headers) do
        header.nuiForced = true
        ForceHeader(header)
    end
end

---Ask for a group unit to be previewed and keep asking until it is released.
---@param key string config key
function Preview:RequestGroup(key)
    local state = GetGroupState(key)
    state.wanted = true
    UpdateCombatWatch()
    ApplyGroup(key, state)
end

---@param key string config key
function Preview:ReleaseGroup(key)
    local state = GetGroupState(key)
    if not state.wanted and not state.active then return end

    state.wanted = false
    UpdateCombatWatch()
    RestoreGroup(key, state)
end

function Preview:ReleaseAllGroups()
    for key in pairs(groupStates) do
        self:ReleaseGroup(key)
    end
end

-- Element previews --

-- element name -> the config keys whose frames show that element's dummies, until released
local previewUnits = { Auras = {}, Dispel = {} }

---Repaint an element on every frame a config renders, so 'boss' covers all eight of them.
---@param name string
---@param key string config key
local function RefreshElementPreview(name, key)
    UF:ForEachFrame(function(frame, unit)
        UF.Elements[name].Preview(frame, unit, UF.GetUnitDB(unit))
    end, key)
end

---Show or stop an element's dummies on a config's frames.
---@param name string 'Auras' or 'Dispel'
---@param unit string
---@param shown boolean
function Preview:SetPreviewing(name, unit, shown)
    local key, units = UF.ConfigKey(unit), previewUnits[name]
    if (units[key] == true) == shown then return end

    units[key] = shown or nil
    RefreshElementPreview(name, key)
end

function Preview:ReleaseAllElements()
    for name, units in pairs(previewUnits) do
        for key in pairs(units) do
            units[key] = nil
            RefreshElementPreview(name, key)
        end
    end
end

---@param name string
---@param unit string config key or unit token
---@return boolean
function Preview:IsPreviewing(name, unit)
    return previewUnits[name][UF.ConfigKey(unit)] == true
end

-- config key -> the placement tab the GUI has open on its aura indicator section, nil while closed.
-- Everything but the tint styles previews whenever the section is open, so this only picks the tint.
local indicatorTabs = {}

---@param key string config key
local function RefreshIndicatorPreviews(key)
    local element = UF.Elements.AuraIndicators

    UF:ForEachFrame(function(frame, unit)
        local uDB = UF.GetUnitDB(unit)

        -- Configure settles every handle, so a placement that stops previewing gets its real slots
        -- back and the preview below only has to take over the ones it wants.
        element.Configure(frame, unit, uDB, UF.db.General)
        element.Preview(frame, unit, uDB)
    end, key)
end

---Preview a unit's aura indicators, with `index` the placement tab the GUI has open.
---@param unit string
---@param index number? nil to stop previewing
function Preview:RequestAuraIndicator(unit, index)
    local key = UF.ConfigKey(unit)
    if indicatorTabs[key] == index then return end

    indicatorTabs[key] = index
    RefreshIndicatorPreviews(key)
end

function Preview:ReleaseAllAuraIndicators()
    for key in pairs(indicatorTabs) do
        indicatorTabs[key] = nil
        RefreshIndicatorPreviews(key)
    end
end

---The placement tab the GUI has open, nil while the unit's aura indicator section is closed.
---@param unit string config key or unit token
---@return number? index
function Preview:GetAuraIndicatorTab(unit)
    return indicatorTabs[UF.ConfigKey(unit)]
end

-- config key -> the uDB.Indicators key whose icon is force-shown, set from the GUI's open tab.
local indicatorKeys = {}

---@param key string config key
local function RefreshIndicators(key)
    UF:ForEachFrame(function(frame, unit)
        UF.Elements.Indicators.Preview(frame, unit, UF.GetUnitDB(unit))
    end, key)
end

---@param unit string
---@param indicator string? nil to stop previewing
function Preview:RequestIndicator(unit, indicator)
    local key = UF.ConfigKey(unit)
    if indicatorKeys[key] == indicator then return end

    indicatorKeys[key] = indicator
    RefreshIndicators(key)
end

function Preview:ReleaseAllIndicators()
    for key in pairs(indicatorKeys) do
        indicatorKeys[key] = nil
        RefreshIndicators(key)
    end
end

---@param unit string config key or unit token
---@return string? indicator
function Preview:GetIndicatorKey(unit)
    return indicatorKeys[UF.ConfigKey(unit)]
end

local previewTier
local anchorsShown = false
local sharedDispel = {} -- the config keys the General Dispel tab is previewing on

---Whether a group ignores the live roster and lays out at full size.
---@param key string config key
---@return boolean
function UF:IsGroupSizedFull(key)
    return previewTier == key or anchorsShown
end

---@param shown boolean
local function SetAnchorLayout(shown)
    if anchorsShown == shown then return end
    anchorsShown = shown

    NRSKNUI:RunWhenSafe(function()
        for key in pairs(UF.GroupConfigs) do
            if UF.GroupCounts[key] > 1 then UF:LayoutGroup(key) end
        end
    end)
end

---A group config's frames up for a preview, a raid tier laid out at its preview count.
---@param key string
local function ShowGroupPreview(key)
    if UF.GroupCounts[key] > 1 then
        previewTier = key
        UF:LayoutGroup(key)
    end
    Preview:RequestGroup(key)
end

-- Back to the live roster's count, so it relayouts rather than just hiding.
local function RestoreTier()
    if not previewTier then return end

    local previous = previewTier
    previewTier = nil
    NRSKNUI:RunWhenSafe(function()
        UF:LayoutGroup(previous)
    end)
end

-- Both sides of an arena preview together, so they can be placed against each other
local ARENA_SIDES = { arena = 'arenaParty', arenaParty = 'arena' }

---@param unit string a page's unit or group config
local function PreviewUnit(unit)
    if UF.GroupConfigs[unit] then
        ShowGroupPreview(unit)
    -- Boss and the solo frames preview as their own group, the player is always there
    elseif unit ~= 'player' then
        Preview:Request(unit)
    end
end

-- Each unit page and the everything view preview differently, so a scope change restarts it
UF.previewScoped = true
-- the General page has no anchor to find the module through, and its Dispel tab previews
UF.previewPages = 'unitFramesGeneral'
-- Like the solo units, boss, arena and party don't preview on the home page
UF.previewSkipsHome = true

---Show a preview for a page. The page is responsible for calling Release when it closes or switches away.
---Raid tiers sit out the everything view and only preview from their own page.
---@param pageId string? the page asking, e.g. 'unitFrames_target'
---@param showAll boolean? whether everything is being previewed
---@param group string? the anchors Show group, only what it lists previews
function UF:ShowPreview(pageId, showAll, group)
    SetAnchorLayout(NRSKNUI.Anchors:IsActive())

    if showAll then
        for key in pairs(UF.Chains) do
            if not group or group == UF.ShowGroup(key) then
                Preview:Request(key)
            end
        end
        for key in pairs(UF.GroupConfigs) do
            if UF.GroupCounts[key] == 1 and (not group or group == UF.ShowGroup(key)) then
                Preview:RequestGroup(key)
            end
        end
    end

    local unit = pageId and pageId:match('^unitFrames_(.+)$')
    if not unit then return end

    PreviewUnit(unit)
    -- A side that's off has nothing to show in a match
    local partner = ARENA_SIDES[unit]
    if partner and UF.GetUnitDB(partner).Enabled then
        PreviewUnit(partner)
    end
end

---Called by PreviewManager when the page changes or the window closes.
function UF:HidePreview()
    SetAnchorLayout(NRSKNUI.Anchors:IsActive())

    Preview:ReleaseAllElements()
    Preview:ReleaseAllAuraIndicators()
    Preview:ReleaseAllIndicators()
    Preview:ReleaseAll()
    Preview:ReleaseAllGroups()
    wipe(sharedDispel)
    RestoreTier()
end

---The General Dispel tab's preview: every config following the shared settings.
---The first raid tier stands in for the others, which share its frames.
---@param shown boolean
function UF:PreviewSharedDispel(shown)
    local wanted = {}
    if shown then
        for key, uDB in pairs(self.db.Units) do
            if uDB.Enabled and uDB.Dispel and uDB.Dispel.UseGlobal then
                wanted[key] = true
            end
        end
        local tier
        for _, raid in ipairs(UF.RaidTiers) do
            if wanted[raid] and tier then
                wanted[raid] = nil
            elseif wanted[raid] then
                tier = raid
            end
        end
    end

    for key in pairs(sharedDispel) do
        if not wanted[key] then
            sharedDispel[key] = nil
            Preview:SetPreviewing('Dispel', key, false)
            if UF.GroupConfigs[key] then
                Preview:ReleaseGroup(key)
            end
            if previewTier == key then
                RestoreTier()
            end
        end
    end
    for key in pairs(wanted) do
        if not sharedDispel[key] then
            sharedDispel[key] = true
            if UF.GroupConfigs[key] then
                ShowGroupPreview(key)
            end
            Preview:SetPreviewing('Dispel', key, true)
        end
    end
end

---Show a unit's aura or dispel dummies, driven by the section the GUI has open.
---@param name string 'Auras' or 'Dispel'
---@param unit string
---@param shown boolean
function UF:PreviewElement(name, unit, shown)
    Preview:SetPreviewing(name, unit, shown)
end

---Preview a unit's aura indicators, driven by the aura indicator section the GUI has open.
---@param unit string
---@param index number? the open placement tab, nil to stop previewing
function UF:PreviewAuraIndicator(unit, index)
    Preview:RequestAuraIndicator(unit, index)
end

---Force-show one indicator, driven by the indicator tab the GUI has open.
---@param unit string
---@param indicator string? nil to stop previewing
function UF:PreviewIndicator(unit, indicator)
    Preview:RequestIndicator(unit, indicator)
end

---@param inCombat boolean
function UF:OnPreviewCombat(_, inCombat)
    if not inCombat then return end

    for _, state in pairs(groups) do
        Restore(state) -- `wanted` survives, so the resume below puts it back.
    end
    for key, state in pairs(groupStates) do
        RestoreGroup(key, state)
    end

    NRSKNUI:RunWhenSafe(function()
        for _, state in pairs(groups) do
            if state.wanted then
                Apply(state)
            end
        end
        for key, state in pairs(groupStates) do
            if state.wanted then
                ApplyGroup(key, state)
            end
        end
    end)
end
