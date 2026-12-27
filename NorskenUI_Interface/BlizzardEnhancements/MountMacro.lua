---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class MountMacroModule
local MountMacro = NRSKNUI:GetModule('MountMacro')
local Theme = NRSKNUI.Theme
local L = NRSKNUI.Libs.AL
function MountMacro:UpdateDB() self.db = self.namespace.profile end

local GetMacroIndexByName = GetMacroIndexByName
local GameTooltip_Hide = GameTooltip_Hide
local InCombatLockdown = InCombatLockdown
local GetNumMacros = GetNumMacros
local CreateFrame = CreateFrame
local CreateMacro = CreateMacro
local GameTooltip = GameTooltip
local PickupMacro = PickupMacro
local ScrollUtil = ScrollUtil
local format = string.format
local tconcat = table.concat
local EditMacro = EditMacro
local EventUtil = EventUtil
local ipairs = ipairs
local Menu = Menu

local ContinueOnAddOnLoaded = EventUtil.ContinueOnAddOnLoaded
local GetMountInfoByID = C_MountJournal.GetMountInfoByID
local IsAddOnLoaded = C_AddOns.IsAddOnLoaded
local GetSpellName = C_Spell.GetSpellName

local MAX_ACCOUNT_MACROS = Constants.MacroConsts.MAX_ACCOUNT_MACROS

local COLLECTIONS_UI = 'Blizzard_Collections'

---@class MountMacroUse
---@field key 'Flying'|'Ground'|'Swimming'
---@field label string
---@field menuText string
---@field mark string
---@field markText string

---@class NUIMountMark : Frame
---@field text string

---@class NUIMountRow : MountListButtonTemplate
---@field mountID number

---@type MountMacroUse[]
local USES = {
    {
        key = 'Flying',
        label = L['Flying'],
        menuText = L['Use as Flying Mount'],
        mark = NRSKNUI.MediaPath .. 'GUITextures\\mount-flying.tga',
        markText = L['Your macro uses this as its flying mount.'],
    },
    {
        key = 'Ground',
        label = L['Ground'],
        menuText = L['Use as Ground Mount'],
        mark = NRSKNUI.MediaPath .. 'GUITextures\\mount-ground.tga',
        markText = L['Your macro uses this as its ground mount.'],
    },
    {
        key = 'Swimming',
        label = L['Swimming'],
        menuText = L['Use as Swimming Mount'],
        mark = NRSKNUI.MediaPath .. 'GUITextures\\mount-swimming.tga',
        markText = L['Your macro uses this as its swimming mount.'],
    },
}

local journal ---@type MountJournal?
local macroButton

-- Picks are account wide, as the macro is
local function GetPicks()
    return NRSKNUI.db.global.MountMacro
end

-- The mount shown on the drag button, nil while nothing is picked
local function GetShownPick()
    local picks = GetPicks()
    return picks.Flying or picks.Ground or picks.Swimming
end

-- Macro --

local MACRO_NAME = 'NUI Mount'
local MACRO_TEXT = '#showtooltip\n/dismount [mounted]\n%s/leavevehicle'

---@param mountID number?
---@return string?
local function GetCastName(mountID)
    if not mountID then return end

    local _, spellID = GetMountInfoByID(mountID)
    return GetSpellName(spellID)
end

local function GetMacroText()
    local picks = GetPicks()
    local swimming = GetCastName(picks.Swimming)
    local flying = GetCastName(picks.Flying)
    local ground = GetCastName(picks.Ground)

    -- The first one that applies is cast
    local casts = {}
    if swimming then
        casts[#casts + 1] = '[swimming,nocombat] ' .. swimming
    end
    if flying and ground and flying ~= ground then
        casts[#casts + 1] = '[flyable,nocombat] ' .. flying
    end
    -- A flying mount alone is the ground mount too
    if ground or flying then
        casts[#casts + 1] = '[nocombat] ' .. (ground or flying)
    end
    return format(MACRO_TEXT, casts[1] and '/cast ' .. tconcat(casts, '; ') .. '\n' or '')
end

local function UpdateMacro()
    local index = GetMacroIndexByName(MACRO_NAME)
    -- Not made until it's first dragged
    if index == 0 then return end

    EditMacro(index, nil, nil, GetMacroText())
end

-- Row marks --

local MARK_SIZE = 20
local MARK_INSET = 2

local rowMarks = {} ---@type table<Button, table<string, NUIMountMark>>

---@param self NUIMountMark
local function OnMarkEnter(self)
    GameTooltip:SetOwner(self, 'ANCHOR_RIGHT')
    GameTooltip:SetText(L['Mount Macro'], 1, 1, 1)
    GameTooltip:AddLine(self.text)
    GameTooltip:Show()
end

---@param row NUIMountRow
local function UpdateRow(row)
    local marks = rowMarks[row]
    if not marks then
        marks = {}
        for _, use in ipairs(USES) do
            -- Keeps the row's hover, SetPropagateMouseMotion can't be called in combat
            ---@type NUIMountMark
            local mark = CreateFrame('Frame', nil, row, 'InsecureMouseMotionPropagatorTemplate')
            mark:NCSetSize(MARK_SIZE, MARK_SIZE)
            mark:SetScript('OnEnter', OnMarkEnter)
            mark:SetScript('OnLeave', GameTooltip_Hide)
            -- Clicks go to the row
            mark:SetMouseClickEnabled(false)
            mark.text = use.markText

            local texture = mark:CreateTexture(nil, 'OVERLAY')
            texture:SetAllPoints()
            texture:SetTexture(use.mark)
            marks[use.key] = mark
        end
        rowMarks[row] = marks
    end

    local wanted = MountMacro:IsEnabled() and MountMacro.db.RowMarks
    local picks = GetPicks()
    local offset = -MARK_INSET
    for _, use in ipairs(USES) do
        local mark = marks[use.key]
        local shown = wanted and picks[use.key] == row.mountID
        mark:SetShown(shown)
        if shown then
            mark:ClearAllPoints()
            mark:NCSetPoint('TOPRIGHT', row, 'TOPRIGHT', offset, -MARK_INSET)
            offset = offset - MARK_SIZE
        end
    end
end

local function OnRowInitialized(_, row)
    UpdateRow(row)
end

-- Drag button --

local MACRO_BUTTON_SIZE = 33 -- Blizzard's summon button above it
local MACRO_BUTTON_BORDER_SIZE = 35
local MACRO_BUTTON_GAP = 7
local MACRO_BUTTON_LABEL_GAP = 4 -- textPadRight in UIPanelSpellButtonFrame.xml

local function OnMacroButtonEnter(self)
    local picks = GetPicks()
    local accent = Theme.accent
    GameTooltip:SetOwner(self, 'ANCHOR_RIGHT')
    GameTooltip:SetText(L['Mount Macro'], 1, 1, 1)
    for _, use in ipairs(USES) do
        local mountID = picks[use.key]
        local name = mountID and GetMountInfoByID(mountID) or L['None']
        GameTooltip:AddDoubleLine(use.label, name, accent[1], accent[2], accent[3], 1, 1, 1)
    end
    if picks.Swimming then
        GameTooltip:AddLine(L['The swimming mount is also used at the surface.'])
    end
    if GetShownPick() then
        GameTooltip:AddLine(L['Drag this to your action bar.'])
    else
        GameTooltip:AddLine(L['Right-click a mount to pick it.'])
    end
    GameTooltip:Show()
end

local function OnDragStart()
    if InCombatLockdown() or not GetShownPick() then return end

    local index = GetMacroIndexByName(MACRO_NAME)
    if index == 0 then
        if GetNumMacros() >= MAX_ACCOUNT_MACROS then
            NRSKNUI:Print(L['Your general macros are full, delete one to make the mount macro.'])
            return
        end
        index = CreateMacro(MACRO_NAME, NRSKNUI.QuestionMarkTexture, GetMacroText())
    end
    PickupMacro(index)
end

local function CreateMacroButton()
    macroButton = CreateFrame('Button', nil, journal)
    macroButton:NCSetSize(MACRO_BUTTON_SIZE, MACRO_BUTTON_SIZE)
    macroButton:NCSetPoint('TOPRIGHT', journal.SummonRandomFavoriteSpellFrame, 'BOTTOMRIGHT', 0, -MACRO_BUTTON_GAP)
    -- The model under it takes the mouse
    macroButton:SetFrameLevel(journal.MountDisplay:GetFrameLevel() + 10)
    macroButton:RegisterForDrag('LeftButton')
    macroButton:SetScript('OnDragStart', OnDragStart)
    macroButton:SetScript('OnEnter', OnMacroButtonEnter)
    macroButton:SetScript('OnLeave', GameTooltip_Hide)

    local icon = macroButton:CreateTexture(nil, 'ARTWORK')
    icon:SetAllPoints()
    macroButton.Icon = icon

    -- Blizzard's own look, which the skin strips
    local border = macroButton:CreateTexture(nil, 'OVERLAY', 'ActionBarFlyoutButton-IconFrame')
    border:NCSetSize(MACRO_BUTTON_BORDER_SIZE, MACRO_BUTTON_BORDER_SIZE)
    border:SetPoint('CENTER')

    local label = macroButton:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
    label:SetJustifyH('RIGHT')
    label:NCSetPoint('RIGHT', border, 'LEFT', -MACRO_BUTTON_LABEL_GAP, 0)
    label:SetText(L['Mount Macro'])

    macroButton:SetPushedTexture('Interface\\Buttons\\UI-Quickslot-Depress')
    macroButton:SetHighlightTexture('Interface\\Buttons\\ButtonHilight-Square', 'ADD')

    -- Match the summon button when the journal's skin ran
    if CollectionsJournal.NUISkinned then
        -- It has none of the Azerite parts NUIItemButton requires
        NRSKNUI.Skinning:HandleItemButton(macroButton --[[@as NUIItemButton]])
    end
end

local function UpdateMacroButton()
    macroButton:SetShown(MountMacro:IsEnabled())

    local mountID = GetShownPick()
    local texture = NRSKNUI.QuestionMarkTexture
    if mountID then
        local _, _, mountIcon = GetMountInfoByID(mountID)
        texture = mountIcon
    end
    macroButton.Icon:SetTexture(texture)
    macroButton.Icon:SetDesaturated(not mountID)
end

-- Lifecycle --

-- Everything is made on the first open, once the journal is skinned
local function Update()
    if not macroButton then
        if not journal:IsVisible() or not MountMacro:IsEnabled() then return end

        CreateMacroButton()
        ScrollUtil.AddInitializedFrameCallback(journal.ScrollBox, OnRowInitialized, OnRowInitialized)
    end
    UpdateMacroButton()
    journal.ScrollBox:ForEachFrame(UpdateRow)
end

local function Setup()
    if not journal then
        if not MountMacro:IsEnabled() then return end

        journal = MountJournal
        journal:HookScript('OnShow', Update)
    end
    Update()
end

-- The menu opens from the row or from the button over its icon
---@param owner NUIMountRow|MountListButtonTemplate_DragButton
local function AddMenuEntries(owner, rootDescription)
    -- The checker only knows a parent as a plain frame
    local row = owner.mountID and owner or owner:GetParent() --[[@as NUIMountRow]]
    local mountID = row.mountID

    local function IsPicked(key)
        return GetPicks()[key] == mountID
    end

    local function TogglePick(key)
        local picks = GetPicks()
        if picks[key] == mountID then
            picks[key] = nil
        else
            picks[key] = mountID
        end
        NRSKNUI:RunWhenSafe(UpdateMacro)
        Update()
    end

    rootDescription:CreateDivider()
    for _, use in ipairs(USES) do
        rootDescription:CreateCheckbox(use.menuText, IsPicked, TogglePick, use.key)
    end
end

---@param _ NorskenCore.Apply
function MountMacro:ApplySettings(_)
    if IsAddOnLoaded(COLLECTIONS_UI) then
        Setup()
    end
end

function MountMacro:OnEnable()
    self.mountMenu = Menu.ModifyMenu('MENU_MOUNT_COLLECTION_MOUNT', AddMenuEntries)
    ContinueOnAddOnLoaded(COLLECTIONS_UI, Setup)
end

function MountMacro:OnDisable()
    if self.mountMenu then
        self.mountMenu:Unregister()
        self.mountMenu = nil
    end
    if journal then
        Update()
    end
end
