---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')
local ToPixelGrid = NRSKNUI.Pixel.ToPixelGrid
local GetStep = NRSKNUI.Pixel.GetStep

local hooksecurefunc = hooksecurefunc
local floor = math.floor
local max = math.max
local _G = _G

local ADDON_NAME = 'RareScanner'
local STOP_TEXTURE = NRSKNUI.Media.GUITextures .. 'power-off.png'
local GO_TEXTURE = NRSKNUI.Media.GUITextures .. 'power.png'
local GLYPH_SIZE = 12
-- RSLootTemplate's size
local LOOT_ITEM_SIZE = 21

-- RareScanner's scale isn't the UI's, so our art takes the popup's own pixel grid
---@param art Frame
---@param relativeTo Frame
local function SnapArt(art, relativeTo)
    local step = GetStep(art)
    art:ClearAllPoints()
    art:SetSize(ToPixelGrid(relativeTo:GetWidth(), step), ToPixelGrid(relativeTo:GetHeight(), step))
    art:NCSetGridPoint('TOPLEFT', relativeTo)
    art:NCSnapBackdrop()
end

-- The hover highlight sits inside the edges on the same grid
---@param widget RareScannerButton|RareScannerFilterButton
local function SnapWidget(widget)
    local art = widget.NUIBackdrop
    SnapArt(art, widget)

    local inset = Skinning.HIGHLIGHT_INSET * GetStep(art)
    local highlight = widget.NUIHighlight
    highlight:ClearAllPoints()
    highlight:SetPoint('TOPLEFT', art, 'TOPLEFT', inset, -inset)
    highlight:SetPoint('BOTTOMRIGHT', art, 'BOTTOMRIGHT', -inset, inset)
end

---@param button RareScannerFilterButton
---@param texture string
local function SkinFilterButton(button, texture)
    Skinning:HandleButton(button)

    local glyph = button:CreateTexture(nil, 'ARTWORK')
    glyph:SetTexture(texture)
    glyph:NCSetSize(GLYPH_SIZE, GLYPH_SIZE)
    glyph:NCSetPoint('CENTER', button.NUIBackdrop, 'CENTER', 0, 0)
end

---@param pool RareScannerLootPool
local function SkinLootItems(pool)
    for item in pool:EnumerateActive() do
        if not item.NUISkinned then
            item.NUISkinned = true
            Skinning:HandleIcon(item.Icon, true)
        end
    end
end

Skinning:RegisterSkin(ADDON_NAME, ADDON_NAME, function(S)
    local popup = _G.RARESCANNER_BUTTON
    if not popup then return end

    -- The parchment is the normal texture and the title bar the only BORDER art
    popup:ClearBackdrop()
    popup:GetNormalTexture():SetAlpha(0)
    popup:NCStripTextures('Layer', 'BORDER')
    S:CreatePanelBackdrop(popup)
    S:AddHighlight(popup)

    S:HandleCloseButton(popup.CloseButton)
    SkinFilterButton(popup.FilterEntityButton, STOP_TEXTURE)
    SkinFilterButton(popup.UnFilterEntityButton, GO_TEXTURE)

    local bar = popup.LootBar
    local pool = bar.itemFramesPool
    hooksecurefunc(pool, 'ShowIfReady', SkinLootItems)

    -- The popup is secure, so art anchored to it moves out of combat only
    local function Snap()
        SnapWidget(popup)
        SnapWidget(popup.FilterEntityButton)
        SnapWidget(popup.UnFilterEntityButton)

        -- Items a 21 unit item apart fall between pixels at most scales, so they go onto whole ones
        local gap = GetStep(bar)
        local size = ToPixelGrid(LOOT_ITEM_SIZE, gap)
        local stride = size + gap
        local columns = 0
        for item in pool:EnumerateActive() do
            -- Rounds to the right column from RareScanner's flush layout and from our gapped one alike
            local _, _, _, x, y = item:GetPoint(1)
            local column = floor(x / (item:GetWidth() + gap) + 0.5)
            local row = floor(-y / (item:GetHeight() + gap) + 0.5)
            item:SetSize(size, size)
            item:SetPoint('TOPLEFT', column * stride, -row * stride)
            columns = max(columns, column + 1)
        end
        if columns == 0 then return end

        -- Keeps the row centred under the popup
        bar:SetWidth(columns * stride - gap)

        -- The icon's border covers the whole item, the icon fills it inside the edges
        for item in pool:EnumerateActive() do
            local icon = item.Icon
            local art = icon.NUIBackdrop
            SnapArt(art, item)

            local step = GetStep(art)
            icon:ClearAllPoints()
            icon:SetPoint('TOPLEFT', art, 'TOPLEFT', step, -step)
            icon:SetPoint('BOTTOMRIGHT', art, 'BOTTOMRIGHT', -step, step)
        end
    end
    local function QueueSnap()
        NRSKNUI:RunWhenSafe(Snap)
    end

    -- ShowButton sets the scale on every show, a drag and the loot move what hangs off it
    hooksecurefunc(popup, 'ShowButton', QueueSnap)
    popup:HookScript('OnDragStop', QueueSnap)
    hooksecurefunc(pool, 'ShowIfReady', QueueSnap)
end)
