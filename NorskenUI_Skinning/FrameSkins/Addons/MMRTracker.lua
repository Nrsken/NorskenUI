---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local hooksecurefunc = hooksecurefunc
local strmatch = string.match
local ipairs = ipairs
local _G = _G

local ADDON_NAME = 'MMRTracker'
local TAB_PREFIX = 'MMRTrackerTabsTab'

-- The table runs over the filter labels and its row count is private to lib-st. The table
-- hangs off the window's top and the filters off its bottom, so the window grows instead
local WINDOW_EXTRA_HEIGHT = 20

-- A lib-st row, its highlight made on the row's first update
---@class LibSTRow : Button
---@field highlight Texture?

local selectionFills = {} ---@type table<Texture, Texture>

-- lib-st paints hover and selection on one texture, at alpha 0 when neither
---@param highlight Texture
---@param alpha number
local function ShowSelection(highlight, _, _, _, alpha)
    selectionFills[highlight]:SetShown(alpha > 0)
end

---@param row LibSTRow
local function SkinRow(row)
    local highlight = row.highlight
    if not highlight then
        highlight = row:CreateTexture(nil, 'OVERLAY')
        highlight:SetAllPoints(row)
        row.highlight = highlight
    end
    highlight:SetAlpha(0)

    local fill = row:CreateTexture(nil, 'OVERLAY')
    fill:SetAllPoints(row)
    fill:Hide()
    Skinning:HandleAccentFill(fill, Skinning.SELECTED_FILL_ALPHA)
    selectionFills[highlight] = fill
    hooksecurefunc(highlight, 'SetColorTexture', ShowSelection)
end

Skinning:RegisterSkin(ADDON_NAME, 'MMRTracker', function()
    ---@type AceGUIFrameHost
    local window = _G.MMRTrackerTabs:GetParent()
    window.obj:SetHeight(window:GetHeight() + WINDOW_EXTRA_HEIGHT)

    -- MMRTracker chains its tabs again on every zone change, showing or hiding each one
    local function ChainTabs()
        Skinning:ChainTabs(TAB_PREFIX, window, true)
    end
    Skinning:HandleTabRow(TAB_PREFIX)
    local i = 1
    local tab = _G[TAB_PREFIX .. i]
    while tab do
        hooksecurefunc(tab, 'Show', ChainTabs)
        hooksecurefunc(tab, 'Hide', ChainTabs)
        i = i + 1
        tab = _G[TAB_PREFIX .. i]
    end
    ChainTabs()

    -- lib-st numbers its tables across every addon using it
    for _, child in ipairs({ _G.MMRTrackerHeader:GetParent():GetChildren() }) do
        local name = child:GetName()
        if name and strmatch(name, '^ScrollTable%d+$') then
            ---@cast child Frame & BackdropTemplate
            child:SetBackdrop(nil)
            Skinning:CreatePaneBackdrop(child)
            _G[name .. 'ScrollTrough']:NCStripTextures()
            Skinning:HandleScrollBar(_G[name .. 'ScrollFrame'].ScrollBar)

            local index = 1
            local row = _G[name .. 'Row' .. index]
            while row do
                SkinRow(row)
                index = index + 1
                row = _G[name .. 'Row' .. index]
            end
        end
    end
end)
