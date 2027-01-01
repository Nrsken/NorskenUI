---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local hooksecurefunc = hooksecurefunc
local ipairs = ipairs
local type = type
local Mixin = Mixin

local PanelTemplates_SelectTab = PanelTemplates_SelectTab
local PanelTemplates_DeselectTab = PanelTemplates_DeselectTab
local PanelTemplates_SetDisabledTabState = PanelTemplates_SetDisabledTabState

local SkinnedTabMixin = {}

---@param selected boolean
---@param disabled boolean?
function SkinnedTabMixin:NUISetTabSelected(selected, disabled)
    self.NUISelected = selected
    self.NUIDisabled = disabled
    local text = self.Text or (self.GetFontString and self:GetFontString())
    if not text then return end

    -- Style tab text, blizzard moves it a lot on the Y axis for selected tabs so take control and center it.
    text:ClearAllPoints()
    text:SetPoint('CENTER', self.NUIBackdrop, 'CENTER', 0, 0)
    text:SetFontStyle(Skinning.db, Skinning.db.FontTabSize, nil, nil, nil, true)

    -- Selected tabs have their text colored in accent, non selected have white color.
    if disabled then
        local dim = Skinning.db.General.DisabledColor[4]
        text:SetTextColor(dim, dim, dim)
    elseif selected then
        local r, g, b = Skinning:GetAccentColor()
        text:SetTextColor(r, g, b)
    else
        text:SetTextColor(1, 1, 1)
    end
end

function SkinnedTabMixin:NUIUpdateSkinColors()
    Skinning:UpdateHighlightColor(self)
    self:NUISetTabSelected(self.NUISelected or false, self.NUIDisabled)
end

local panelTabsHooked = false
local function EnsurePanelTabHooks()
    if panelTabsHooked then return end
    panelTabsHooked = true

    if PanelTemplates_SelectTab then
        hooksecurefunc('PanelTemplates_SelectTab', function(tab)
            if tab.NUISkinned and tab.NUISetTabSelected then tab:NUISetTabSelected(true) end
        end)
    end
    if PanelTemplates_DeselectTab then
        hooksecurefunc('PanelTemplates_DeselectTab', function(tab)
            if tab.NUISkinned and tab.NUISetTabSelected then tab:NUISetTabSelected(false) end
        end)
    end
    if PanelTemplates_SetDisabledTabState then
        hooksecurefunc('PanelTemplates_SetDisabledTabState', function(tab)
            if tab.NUISkinned and tab.NUISetTabSelected then
                tab:NUISetTabSelected(tab.NUISelected or false, tab.isDisabled)
            end
        end)
    end
end

---Skin a panel tab (bottom PanelTabButtonTemplate or top TabSystem tab)
---@param tab Button
---@param isWidget boolean? Color it from the Widget palette and give it the widget glow
function Skinning:HandleTab(tab, isWidget)
    if not tab or tab.NUISkinned then return end
    tab.NUISkinned = true

    local wasActive = tab.LeftActive ~= nil and tab.LeftActive:IsShown()

    tab:NCStripTextures()
    local backdrop = self:CreatePanelBackdrop(tab, nil, nil, isWidget)
    if backdrop then
        backdrop:ClearAllPoints()
        backdrop:SetPoint('TOPLEFT', tab, 0, 0)
        backdrop:SetPoint('BOTTOMRIGHT', tab, 0, 1)
    end

    ---@cast tab Button & SkinnedTabMixin
    Mixin(tab, SkinnedTabMixin)

    if tab.SetTabSelected then
        hooksecurefunc(tab, 'SetTabSelected', SkinnedTabMixin.NUISetTabSelected)
    else
        EnsurePanelTabHooks()
    end

    self:AddHighlight(tab)

    tab:NUISetTabSelected(tab.isSelected or wasActive)
    self:RegisterSkinned(tab)
end

-- About as wide as the map's glyph tabs
local SIDE_TAB_SIZE = 38
local SIDE_TAB_ICON_INSET = Skinning.PANEL_BORDER_INSET + Skinning.ICON_BORDER

---Skin an icon tab on a window's edge, accent filled while selected
---@param tab NUISideTab|CommunitiesFrameTabTemplate|LargeSideTabButtonTemplate
---@param glyph boolean? Blizzard's atlas glyph, drawn at its own size on our panel, not a bordered icon
function Skinning:HandleSideTab(tab, glyph)
    if tab.NUISkinned then return end
    tab.NUISkinned = true

    tab:NCStripTextures('Layer', { 'BACKGROUND', 'HIGHLIGHT' })
    if tab.TabGlow then
        tab.TabGlow:NCStripTextures('ClearHide')
    end

    local icon = tab.Icon
    if tab.Mask then
        icon:RemoveMaskTexture(tab.Mask)
    end

    -- Blizzard shows and hides it with the selection, only its look is ours
    local selected = tab.SelectedTexture
    -- RightSideTabTemplate is a check button, its frame art on BORDER
    if not selected and tab.GetCheckedTexture then
        tab:NCStripTextures('Layer', 'BORDER')
        selected = tab:GetCheckedTexture()

        tab:NCSetSize(SIDE_TAB_SIZE, SIDE_TAB_SIZE)
        -- Its border lands where a panel's would, so StackSideTabs spaces both kinds alike
        icon:NCSetInside(tab, SIDE_TAB_ICON_INSET, SIDE_TAB_ICON_INSET)
    end
    if selected then
        selected:SetBlendMode('BLEND')
        selected:ClearAllPoints()
    end

    if glyph then
        local backdrop = self:CreatePanelBackdrop(tab, nil, nil, true)
        if not backdrop then return end

        -- The tab's width holds its art's empty right edge, the glyph sits half of it left
        local trim = tab:GetIconAnchorOffsetsForTabArt() * 2
        local inset = self.HIGHLIGHT_INSET

        backdrop:NCSetPoint('BOTTOMRIGHT', tab, 'BOTTOMRIGHT', trim, 0)
        self:AddHighlight(tab)
        tab.NUIHighlight:NCSetPoint('BOTTOMRIGHT', tab, 'BOTTOMRIGHT', trim - inset, inset)

        -- It sits a level above our edges, so it stays inside them
        if selected then
            selected:SetDrawLayer('BACKGROUND')
            selected:NCSetInside(backdrop.backdropBackground)
        end
    else
        self:HandleIcon(icon, true)
        self:AddHighlight(tab, icon)

        if selected then
            -- Some templates put it on the icon's layer, where it could draw under the icon
            selected:SetDrawLayer('OVERLAY')
            selected:SetAllPoints(icon)
        end
    end

    if selected then
        self:HandleAccentFill(selected, self.SELECTED_FILL_ALPHA)
    end
end

---Hang a column of side tabs off a window's top right corner, sharing their borders
---@param tabs Frame[] From the top
---@param window Frame
---@param skipHidden boolean only when the column is stacked again as its tabs show
function Skinning:StackSideTabs(tabs, window, skipHidden)
    local previous
    for _, tab in ipairs(tabs) do
        if not skipHidden or tab:IsShown() then
            tab:ClearAllPoints()
            if previous then
                tab:NCSetPoint('TOPLEFT', previous, 'BOTTOMLEFT', 0, 1)
            else
                tab:NCSetPoint('TOPLEFT', window, 'TOPRIGHT', -1, 0)
            end
            previous = tab
        end
    end
end

---@param prefix string
---@return Button[]
local function GetNumberedTabs(prefix)
    local tabs = {}
    local tab = _G[prefix .. 1]
    while tab do
        tabs[#tabs + 1] = tab
        tab = _G[prefix .. (#tabs + 1)]
    end
    return tabs
end

---Chain a row of tabs under the anchor's bottom edge, sharing their borders
---@param source string|Button[] The tabs or their global name before its number, from 1
---@param anchor Frame
---@param skipHidden boolean only when the row is chained again as its tabs show
function Skinning:ChainTabs(source, anchor, skipHidden)
    local tabs = type(source) == 'string' and GetNumberedTabs(source) or source

    local previous
    ---@cast tabs Button[]
    for _, tab in ipairs(tabs) do
        if not skipHidden or tab:IsShown() then
            tab:ClearAllPoints()
            if previous then
                tab:NCSetPoint('TOPLEFT', previous, 'TOPRIGHT', -1, 0)
            else
                tab:NCSetPoint('TOPLEFT', anchor, 'BOTTOMLEFT', 0, 1)
            end
            previous = tab
        end
    end
end

---Skin a row of tabs, optionally moving the row under the anchor's bottom edge
---@param source string|NUITabSystem|Frame Global name prefix or a TabSystemTemplate frame
---@param anchor Frame? Frame to hang the row under, omit to skin the tabs where Blizzard put them
---@param isWidget boolean? Color the tabs from the Widget palette and give them the widget glow
---@param relayout string? Blizzard function that places the tabs again, chained after
function Skinning:HandleTabRow(source, anchor, isWidget, relayout)
    if not source then return end

    if type(source) == 'string' then
        for _, tab in ipairs(GetNumberedTabs(source)) do
            self:HandleTab(tab, isWidget)
        end
        if not anchor then return end

        self:ChainTabs(source, anchor, relayout ~= nil)
        if relayout then
            hooksecurefunc(relayout, function() self:ChainTabs(source, anchor, true) end)
        end
        return
    end

    if not source.tabs then return end
    for _, tab in ipairs(source.tabs) do
        self:HandleTab(tab, isWidget)
    end

    -- Hidden tabs drop out of the layout on their own, so there are no gaps to chain around.
    source.spacing = -1
    if anchor then
        source:ClearAllPoints()
        source:NCSetPoint('TOPLEFT', anchor, 'BOTTOMLEFT', 0, 1)
    end
    source:MarkDirty()
end
