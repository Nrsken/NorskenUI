---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local SpellSearchPreviewResultMixin = SpellSearchPreviewResultMixin
local hooksecurefunc = hooksecurefunc

local LIST_GAP = 2

local resultMixinHooked

-- Both row templates share the search row art, which the panel behind them replaces
---@param row SearchPreviewEntry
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
