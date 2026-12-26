---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class MacrosModule
local Macros = NRSKNUI:GetModule('Macros')
local Theme = NRSKNUI.Theme
local L = NRSKNUI.Libs.AL
function Macros:UpdateDB() self.db = self.namespace.profile end

local GameTooltip_Hide = GameTooltip_Hide
local GenerateClosure = GenerateClosure
local hooksecurefunc = hooksecurefunc
local cocreate = coroutine.create
local coyield = coroutine.yield
local CreateFrame = CreateFrame
local ScrollUtil = ScrollUtil
local strlower = string.lower
local EventUtil = EventUtil
local strtrim = string.trim
local tIndexOf = tIndexOf
local ipairs = ipairs

local ContinueOnAddOnLoaded = EventUtil.ContinueOnAddOnLoaded
local IsAddOnLoaded = C_AddOns.IsAddOnLoaded
local NewTimer = C_Timer.NewTimer

local FILTER_TYPES = IconSelectorPopupFrameIconFilterTypes

local MACRO_UI = 'Blizzard_MacroUI'

local NO_ICONS = {}

local popup ---@type MacroPopupFrame?
local searchBox, loader, hint

local search = '' -- Trimmed and lowercase, empty while Blizzard's own list shows
local timer, thread
local resultNames = {} ---@type table<number|string, string>

-- Picker list --

---@param icons (number|string)[]
---@param text string shown in place of the icons
local function ShowIcons(icons, text)
    local selector = popup.IconSelector
    selector:SetSelectionsArray(icons)
    -- Blizzard finds the chosen icon in its own list, ours has another order
    selector:SetSelectedIndex(tIndexOf(icons, popup.BorderBox.SelectedIconArea.SelectedIconButton:GetIconTexture()))
    popup:SetSelectedIconText()
    hint:SetText(text)
end

local function ShowBlizzardIcons()
    local selector = popup.IconSelector
    selector:SetSelectionsDataProvider(GenerateClosure(popup.GetIconByIndex, popup), GenerateClosure(popup.GetNumIcons, popup))
    popup:ReevaluateSelectedIcon()
    selector:ScrollToSelectedIndex()
end

-- Icon names --

local hooked = {} ---@type table<Button, boolean>
local hovered ---@type SelectorButtonTemplate?
local loadFailed = false

local function ShowName()
    local IconSearch = NRSKNUI.IconSearch
    local icon = hovered:GetSelection()
    NRSKNUI:ShowIconTooltip(hovered, resultNames[icon] or IconSearch:GetName(icon), IconSearch.ToFileID(icon))
end

local function OnIconEnter(button)
    if not Macros:IsEnabled() or not Macros.db.IconNames or loadFailed then return end

    -- Remembered, as every icon hovered would print it again
    loadFailed = not NRSKNUI:LoadIconSearch()
    if loadFailed then return end

    hovered = button
    local IconSearch = NRSKNUI.IconSearch
    if IconSearch:IsLoaded() then
        ShowName()
    elseif not thread then
        thread = cocreate(function() IconSearch:Load() end)
        loader:Show()
    end
end

local function OnIconLeave()
    hovered = nil
    GameTooltip_Hide()
end

local function HookIcon(button)
    if not hooked[button] then
        hooked[button] = true
        button:HookScript('OnEnter', OnIconEnter)
        button:HookScript('OnLeave', OnIconLeave)
    elseif button == hovered and NRSKNUI.IconSearch:IsLoaded() then
        -- New results put another icon under the mouse
        ShowName()
    end
end

local function OnIconInitialized(_, button)
    HookIcon(button)
end

-- Search --

local CHUNK = 2000

-- What Blizzard's Items or Spells filter holds, by file ID
local filterIcons ---@type table<number|string, boolean>?
local filterShown

local function Load()
    local IconSearch = NRSKNUI.IconSearch
    IconSearch:Load()

    local filter = popup:GetIconFilter()
    if filter == filterShown then return end

    local icons
    if filter ~= FILTER_TYPES.All then
        icons = {}
        for index = 1, popup:GetNumIcons() do
            icons[IconSearch.ToFileID(popup:GetIconByIndex(index))] = true
            if index % CHUNK == 0 then
                coyield()
            end
        end
    end
    filterIcons, filterShown = icons, filter
end

-- Runs while the picker shows, so closing it pauses the load
local function ContinueSearch()
    local running = thread
    -- Stopped first, so a load that raises doesn't raise again every frame
    thread = nil
    loader:Hide()
    local done, progress = NRSKNUI.IconSearch.Continue(running)
    if not done then
        thread = running
        loader:Show()
        -- Only a search waits for the names, a hovered icon shows its own once they're in
        if progress and search ~= '' then
            if not loader.track:IsShown() then
                loader.track:Show()
                ShowIcons(NO_ICONS, L['Loading icons...'])
            end
            loader.bar:SetValue(progress)
        end
        return
    end

    if search == '' then
        if hovered then
            ShowName()
        end
        return
    end

    loader.track:Hide()
    local icons = {}
    resultNames = {}
    for index, entry in ipairs(NRSKNUI.IconSearch:Find(search, nil, filterIcons)) do
        icons[index] = entry.texture
        resultNames[entry.texture] = entry.name
    end
    ShowIcons(icons, icons[1] and '' or L['No icons found.'])
end

local function StartSearch()
    -- A new one each time, as the filter can change while its icons are read
    thread = cocreate(Load)
    ContinueSearch()
end

local function StopSearch()
    if timer then
        timer:Cancel()
        timer = nil
    end
    thread = nil
    loader:Hide()
    loader.track:Hide()
    hint:SetText('')
end

local function ClearSearch()
    if search == '' then return end

    search = ''
    StopSearch()
    searchBox:SetText('')
end

local function OnTextChanged(self)
    local text = strlower(strtrim(self:GetText()))
    if text == search then return end

    if text ~= '' and not NRSKNUI:LoadIconSearch() then return end

    search = text
    StopSearch()
    if text == '' then
        ShowBlizzardIcons()
    else
        timer = NewTimer(NRSKNUI.IconSearch.DELAY, StartSearch)
    end
end

-- Lifecycle --

local SEARCH_WIDTH = 170
local SEARCH_HEIGHT = 22
local SEARCH_GAP = 12
local LOAD_BAR_WIDTH = 240
local LOAD_BAR_HEIGHT = 10

local function UpdateSearchBox()
    local wanted = Macros:IsEnabled() and Macros.db.IconSearch
    -- Blizzard puts its drop area over the list while an icon is dragged
    searchBox:SetShown(wanted and not popup.BorderBox.IconDragArea:IsShown())
    if not wanted and search ~= '' then
        ClearSearch()
        ShowBlizzardIcons()
    end
end

local function CreateControls()
    local borderBox = popup.BorderBox
    searchBox = CreateFrame('EditBox', nil, borderBox, 'SearchBoxTemplate')
    searchBox:NCSetSize(SEARCH_WIDTH, SEARCH_HEIGHT)
    searchBox:NCSetPoint('RIGHT', borderBox.IconTypeDropdown, 'LEFT', -SEARCH_GAP, 0)
    searchBox:HookScript('OnTextChanged', OnTextChanged)

    hint = popup.IconSelector:CreateFontString(nil, 'OVERLAY', 'GameFontDisable')
    hint:NCSetPoint('TOP', popup.IconSelector, 'TOP', 0, -40)

    loader = CreateFrame('Frame', nil, popup.IconSelector)
    loader:Hide()
    loader:SetScript('OnUpdate', ContinueSearch)

    local track = CreateFrame('Frame', nil, popup.IconSelector)
    track:NCSetSize(LOAD_BAR_WIDTH, LOAD_BAR_HEIGHT)
    track:NCSetPoint('TOP', hint, 'BOTTOM', 0, -8)
    track:NCCreateBackdrop()
    track:NCAddBorders()
    track:SetBackgroundColor(0, 0, 0, 0.8)
    track:SetBorderColor(0, 0, 0, 1)
    track:Hide()
    loader.track = track

    local accent = Theme.accent
    local bar = CreateFrame('StatusBar', nil, track)
    bar:NCSetInside(track, 1, 1)
    bar:SetStatusBarTexture(NRSKNUI.WhiteTexture)
    bar:SetStatusBarColor(accent[1], accent[2], accent[3], 1)
    bar:SetMinMaxValues(0, 1)
    loader.bar = bar

    -- Match the picker when its skin ran
    if popup.NUISkinned then
        NRSKNUI.Skinning:HandleEditBox(searchBox)
    end

    local scrollBox = popup.IconSelector.ScrollBox
    ScrollUtil.AddInitializedFrameCallback(scrollBox, OnIconInitialized, OnIconInitialized)
    if scrollBox:HasView() then
        scrollBox:ForEachFrame(HookIcon)
    end

    hooksecurefunc(popup, 'SetIconFilterInternal', function()
        if search ~= '' then
            StartSearch()
        end
    end)
    -- A dropped icon is looked up in Blizzard's list, so that one has to be back by then
    local dragArea = borderBox.IconDragArea
    dragArea:HookScript('OnShow', function()
        if search ~= '' then
            ClearSearch()
            ShowBlizzardIcons()
        end
        UpdateSearchBox()
    end)
    dragArea:HookScript('OnHide', UpdateSearchBox)
    -- Blizzard fills its own list on every open
    popup:HookScript('OnHide', function()
        ClearSearch()
        filterIcons, filterShown = nil, nil
    end)
end

local function IsWanted()
    return Macros:IsEnabled() and (Macros.db.IconSearch or Macros.db.IconNames)
end

-- Everything is made on the first open, once the picker is skinned
local function Update()
    if not searchBox then
        if not popup:IsShown() or not IsWanted() then return end
        CreateControls()
    end
    UpdateSearchBox()
end

local function Setup()
    if not popup then
        if not IsWanted() then return end

        popup = MacroPopupFrame
        popup:HookScript('OnShow', Update)
    end
    Update()
end

---@param _ NorskenCore.Apply
function Macros:ApplySettings(_)
    if IsAddOnLoaded(MACRO_UI) then
        Setup()
    end
end

function Macros:OnEnable()
    ContinueOnAddOnLoaded(MACRO_UI, Setup)
end

function Macros:OnDisable()
    if popup then
        Update()
    end
end
