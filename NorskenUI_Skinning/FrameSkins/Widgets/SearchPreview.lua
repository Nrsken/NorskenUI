---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local SpellSearchPreviewResultMixin = SpellSearchPreviewResultMixin
local hooksecurefunc = hooksecurefunc
local ipairs = ipairs

local LIST_GAP = 2
local MATCH_CORNER_X_OFFSET = -3

local resultMixinHooked

-- Every row template shares the search row art, which the panel behind them replaces
---@param row SearchPreviewEntry|NUISearchMatch
local function StripRowArt(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    row:SetNormalTexture(NRSKNUI.ClearTexture)
    row:SetPushedTexture(NRSKNUI.ClearTexture)
end

-- A search result, bound to new data on every keystroke
---@param row SearchPreviewResult
local function SkinResultRow(row)
    StripRowArt(row)

    -- A ring drawn over the icon, our border takes its place
    row.IconFrame:Hide()

    Skinning:HandleIcon(row.Icon, true)
    Skinning:HandleOutlineFont(row.Name)
end

-- The suggestions shown only when a search finds nothing
---@param container SearchPreviewContainer
local function SkinSuggestedRows(container)
    for row in container.suggestedResultButtonsPool:EnumerateActive() do
        ---@cast row SearchPreviewSuggestion
        StripRowArt(row)
        Skinning:HandleOutlineFont(row.Text)
    end
end

-- Match lists --

---Skin the older match list under a search box, a few fixed rows and a show all one
---@param container Frame
---@param corner Texture Blizzard moves it to the last match, so our panel ends there
---@param cornerY number From the corner's bottom to the panel's
---@param rows NUISearchMatch[]
---@param showAll NUISearchMatch
function Skinning:HandleMatchList(container, corner, cornerY, rows, showAll)
    container:NCStripTextures('ClearHide')
    local backdrop = self:CreatePanelBackdrop(container)
    ---@cast backdrop -nil
    backdrop:ClearAllPoints()
    backdrop:NCSetPoint('TOPLEFT', container, 'TOPLEFT', -1, 1)
    backdrop:NCSetPoint('BOTTOMRIGHT', corner, 'BOTTOMRIGHT', MATCH_CORNER_X_OFFSET, cornerY)

    for _, row in ipairs(rows) do
        StripRowArt(row)
        local ring = row.IconFrame or row.iconFrame
        ring:SetAlpha(0)
        self:HandleIcon(row.Icon or row.icon, true)
        self:HandleSelectedRow(row.SelectedTexture or row.selectedTexture, row)
    end
    StripRowArt(showAll)
    self:HandleSelectedRow(showAll.SelectedTexture or showAll.selectedTexture, showAll)
end

---Skin a row of the window a match list's show all opens
---@param row NUISearchMatch
---@param skipZoom boolean? For a row that crops its icon itself on every fill
function Skinning:HandleMatchRow(row, skipZoom)
    if row.NUISkinned then return end

    StripRowArt(row)
    row:SetHighlightTexture(NRSKNUI.ClearTexture)
    local ring = row.IconFrame or row.iconFrame
    ring:SetAlpha(0)
    self:HandleIcon(row.Icon or row.icon, true, skipZoom)
    self:CreatePanelBackdrop(row, nil, nil, true)
    self:AddHighlight(row)
end

-- Autocomplete --

---Skin a search autocomplete dropdown, the match list under a search box
---@param container SearchPreviewContainer? The owning frame's SearchPreviewContainer
---@param searchBox NUISkinnedEditBox? Line the list up under this box, HandleEditBox it first
function Skinning:HandleSearchPreview(container, searchBox)
    if not container or container.NUISkinned then return end
    container.NUISkinned = true

    container:NCStripTextures('Keyed')
    self:CreatePanelBackdrop(container)
    self:HandleOutlineFont(container.OverflowCount.Text)

    if searchBox then
        self:WhenEditBoxFitted(searchBox, function()
            local top = searchBox.NUIArtBottom - LIST_GAP
            container:ClearAllPoints()
            container:NCSetPoint('TOPLEFT', searchBox, 'BOTTOMLEFT', searchBox.NUIArtLeft, top)
            container:NCSetPoint('TOPRIGHT', searchBox, 'BOTTOMRIGHT', searchBox.NUIArtRight, top)
        end)
    end

    SkinSuggestedRows(container)
    hooksecurefunc(container, 'UpdateResultsDisplay', SkinSuggestedRows)

    if not resultMixinHooked then
        resultMixinHooked = true
        hooksecurefunc(SpellSearchPreviewResultMixin, 'Init', SkinResultRow)
    end
end
