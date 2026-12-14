---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')
local ICON_BORDER = Skinning.ICON_BORDER
local ButtonStyle = NRSKNUI.Enum.ButtonStyle

local PagedContentFrameBaseMixin = PagedContentFrameBaseMixin
local hooksecurefunc = hooksecurefunc
local ColorManager = ColorManager
local PlayerHasToy = PlayerHasToy
local CreateFrame = CreateFrame
local floor = math.floor
local ipairs = ipairs
local pairs = pairs

local GetUnassignedAtlasForSlot = C_TransmogOutfitInfo.GetUnassignedAtlasForSlot
local GetSourceInfo = C_TransmogCollection.GetSourceInfo
local PlayerHasHeirloom = C_Heirloom.PlayerHasHeirloom
local GetItemQualityByID = C_Item.GetItemQualityByID
local GetAtlasInfo = C_Texture.GetAtlasInfo

local LIGHTBLUE_FONT_COLOR = LIGHTBLUE_FONT_COLOR
local NORMAL_FONT_COLOR = NORMAL_FONT_COLOR
local RED_FONT_COLOR = RED_FONT_COLOR
local ItemQuality = Enum.ItemQuality

-- HD favorite star
local FAVORITE_ATLAS = 'transmog-icon-favorite'
-- As big as Blizzard's star shows, its art padded inside a 25px box
local FAVORITE_SIZE = 16
-- Where Blizzard's star shows on a list row, off the icon border's top left corner
local ROW_STAR_X, ROW_STAR_Y = 6, -3

local EDGE = 6
local GAP = 7
local ROW_TOP = 24
local SECOND_ROW_TOP = ROW_TOP + Skinning.CONTROL_HEIGHT + GAP
local PAGE_BUTTON_GAP = 5
local FILTER_WIDTH = 87
-- Leaves the progress tab 223 wide, as any wider crosses the Sets tab
local SEARCH_WIDTH = 132
local DROPDOWN_WIDTH = 157

local GLOW_ALPHA = 0.4
local GLOW_SIZE = 14

---@class NUIGlowSide
---@field from FramePoint
---@field to FramePoint
---@field orientation 'HORIZONTAL'|'VERTICAL'
---@field edgeFirst boolean Edge color at the start, gradients run left to right or bottom to top

-- Strips along the inside of a border, each fading in from its own edge
---@type NUIGlowSide[]
local GLOW_SIDES = {
    { from = 'TOPLEFT', to = 'TOPRIGHT', orientation = 'VERTICAL', edgeFirst = false },
    { from = 'BOTTOMLEFT', to = 'BOTTOMRIGHT', orientation = 'VERTICAL', edgeFirst = true },
    { from = 'TOPLEFT', to = 'BOTTOMLEFT', orientation = 'HORIZONTAL', edgeFirst = true },
    { from = 'TOPRIGHT', to = 'BOTTOMRIGHT', orientation = 'HORIZONTAL', edgeFirst = false },
}

-- A CollectionsBackgroundTemplate, its tile, shadows and filigree with the bevel
---@param background InsetFrameTemplate
local function StripBackground(background)
    background:NCStripTextures()
    background.NineSlice:NCStripTextures()
end

-- Only the bevel goes, so art an inset carries itself stays
---@param inset InsetFrameTemplate
local function StripInset(inset)
    inset.NineSlice:NCStripTextures()
    inset.Bg:SetAlpha(0)
end

-- Footer, the page text and both buttons against the right edge
---@param S SkinningModule
---@param paging CollectionsPagingFrameTemplate|PagingControlsHorizontalTemplate
local function PlacePaging(S, paging)
    local journal = _G.CollectionsJournal
    local border = S.PANEL_BORDER_INSET
    local height = S.CONTROL_HEIGHT
    local previous = paging.PrevPageButton
    local nextPage = paging.NextPageButton
    -- Sized before skinning, as the arrows are drawn to fit the button
    local size = height + 2 * border
    previous:NCSetSize(size, size)
    nextPage:NCSetSize(size, size)
    S:HandleNextPrevButton(previous, 'left')
    S:HandleNextPrevButton(nextPage, 'right')
    S:PlaceControl(nextPage, 'BOTTOMRIGHT', journal, 'BOTTOMRIGHT', -EDGE, EDGE, height)
    S:PlaceControl(previous, 'RIGHT', nextPage, 'LEFT', -PAGE_BUTTON_GAP, 0, height)
    paging.PageText:ClearAllPoints()
    paging.PageText:NCSetPoint('RIGHT', previous, 'LEFT', border - GAP, 0)
end

-- Row 1 from the right edge, filter then search
-- The search box is measured on screen, so this runs once it's shown
---@param S SkinningModule
---@param search EditBox
---@param filter Frame
local function PlaceSearchRow(S, search, filter)
    local journal = _G.CollectionsJournal
    S:PlaceControl(filter, 'TOPRIGHT', journal, 'TOPRIGHT', -EDGE, -ROW_TOP, FILTER_WIDTH)
    -- The Toy Box hides its filter when only collected toys can show
    if filter:IsShown() then
        S:PlaceControl(search, 'RIGHT', filter, 'LEFT', -GAP, 0, SEARCH_WIDTH)
    else
        S:PlaceControl(search, 'TOPRIGHT', journal, 'TOPRIGHT', -EDGE, -ROW_TOP, SEARCH_WIDTH)
    end
end

---@param S SkinningModule
---@param class Frame
local function PlaceClassDropdown(S, class)
    S:PlaceControl(class, 'TOPRIGHT', _G.CollectionsJournal, 'TOPRIGHT', -EDGE, -SECOND_ROW_TOP, DROPDOWN_WIDTH)
end

-- The progress bar hangs under the title as a tab, as wide as the gap before search allows
---@param S SkinningModule
---@param bar StatusBar
local function HangProgressBar(S, bar)
    local journal = _G.CollectionsJournal
    local searchLeft = journal:GetWidth() / 2 - S.PANEL_BORDER_INSET - EDGE - FILTER_WIDTH - GAP - SEARCH_WIDTH
    -- The tab's top row is the header's bar line, the header's height under the border
    local barTop = ROW_TOP - S.PortraitTabSize.Inline
    bar:NCSetWidth(2 * (searchLeft - GAP))
    S:HandleSlantedStatusBar(bar, barTop + EDGE, barTop, S.CONTROL_HEIGHT)
    journal.NUIHeader:NUIHangTab(bar)
end

---@param S SkinningModule
---@param count Frame
local function SkinCount(S, count)
    count:NCStripTextures('Keyed')
    S:CreatePanelBackdrop(count, nil, nil, true)
end

-- On the border's frame to draw over it, centered x, y off the frame's top left corner
---@param star Texture
---@param host Frame The frame holding the border
---@param x number
---@param y number
local function PlaceFavorite(star, host, x, y)
    star:SetAtlas(FAVORITE_ATLAS, false)
    star:SetSize(FAVORITE_SIZE, FAVORITE_SIZE)
    star:SetParent(host)
    star:SetDrawLayer('OVERLAY', 7)
    star:ClearAllPoints()
    star:NCSetPoint('CENTER', host, 'TOPLEFT', x, y)
end

-- Owned ones take their quality color, the rest keep our border
---@param icon Texture
---@param quality Enum.ItemQuality?
local function ColorIcon(icon, quality)
    local backdrop = icon.NUIBackdrop
    local color = quality and ColorManager.GetColorDataForItemQuality(quality)
    if color then
        backdrop:NUISetQualityColor(color.r, color.g, color.b)
    else
        backdrop:NUIResetQualityColor()
    end
end

---@class NUIGlowColors
---@field edge ColorRGBAData
---@field fade ColorRGBAData

---@param r number
---@param g number
---@param b number
---@return NUIGlowColors
local function GlowColors(r, g, b)
    return { edge = { r = r, g = g, b = b, a = GLOW_ALPHA }, fade = { r = r, g = g, b = b, a = 0 } }
end

-- Blizzard's glow along the inside of a border, as on appearances and campsites
---@param parent Frame
---@param region Region
---@return Texture[]
local function CreateEdgeGlow(parent, region)
    local glows = {}
    for i, side in ipairs(GLOW_SIDES) do
        local glow = parent:CreateTexture(nil, 'ARTWORK')
        glow:SetTexture(NRSKNUI.WhiteTexture)
        glow:SetBlendMode('ADD')
        glow:SetPoint(side.from, region, side.from)
        glow:SetPoint(side.to, region, side.to)
        if side.orientation == 'VERTICAL' then
            glow:NCSetHeight(GLOW_SIZE)
        else
            glow:NCSetWidth(GLOW_SIZE)
        end
        glow:Hide()
        glows[i] = glow
    end
    return glows
end

---@param glows Texture[]
---@param colors NUIGlowColors? Nil hides it
local function PaintEdgeGlow(glows, colors)
    for i, glow in ipairs(glows) do
        glow:SetShown(colors ~= nil)
        if colors then
            local side = GLOW_SIDES[i]
            local first, last = colors.fade, colors.edge
            if side.edgeFirst then
                first, last = colors.edge, colors.fade
            end
            glow:SetGradient(side.orientation, first, last)
        end
    end
end

-- Journal rows --

local UNUSABLE_ALPHA = 0.25
local ROW_ICON_GAP = 2
-- Mount and pet rows alike, their list views have no spacing between rows
local ROW_HEIGHT = 46

-- Blizzard tints the plate red for one it can't summon here
---@param plate Texture
---@param g number
local function UpdatePlate(plate, _, g)
    plate:SetAlpha(g == 0 and UNUSABLE_ALPHA or 0)
end

-- The panel, plate, selection and the icon beside the row, shared by every journal list
---@param row Button
---@param plate Texture
---@param selected Texture
---@param icon Texture|Frame The icon or the frame holding it
local function SkinListRow(row, plate, selected, icon)
    -- The list clips at the icon's left edge, so the panel steps right to leave the gap
    local backdrop = Skinning:CreatePanelBackdrop(row, nil, nil, true)
    backdrop:ClearAllPoints()
    backdrop:NCSetPoint('TOPLEFT', row, 'TOPLEFT', ROW_ICON_GAP, 0)
    backdrop:NCSetPoint('BOTTOMRIGHT', row, 'BOTTOMRIGHT', 0, 0)

    plate:SetTexture(NRSKNUI.WhiteTexture)
    plate:SetTexCoord(0, 1, 0, 1)
    plate:NCSetInside(backdrop)
    Skinning:AddHighlight(row, plate)

    -- Blizzard draws it over the name, which the fill would wash out
    Skinning:HandleAccentFill(selected, Skinning.SELECTED_FILL_ALPHA)
    selected:SetDrawLayer('BACKGROUND', 1)
    selected:NCSetInside(backdrop)

    -- Its border sits outside the icon and the row's inside the row, so 4 less evens them
    local size = row:GetHeight() - 4
    icon:ClearAllPoints()
    icon:NCSetPoint('RIGHT', row, 'LEFT', -1, 0)
    icon:NCSetSize(size, size)
end

-- Mount and pet rows share their keys, the button over the icon and its star are named apart
---@param row MountListButtonTemplate|CompanionListButtonTemplate
---@param drag MountListButtonTemplate_DragButton|CompanionListButtonTemplate_dragButton
---@param favorite Texture
local function SkinJournalRow(row, drag, favorite)
    if row.NUISkinned then return end
    row.NUISkinned = true

    local plate = row.background
    local icon = row.icon
    SkinListRow(row, plate, row.selectedTexture, icon)
    hooksecurefunc(plate, 'SetVertexColor', UpdatePlate)
    UpdatePlate(plate, plate:GetVertexColor())
    row:SetHighlightTexture(NRSKNUI.ClearTexture)

    Skinning:HandleIcon(icon, true)
    Skinning:HandleIconBorder(row.iconBorder, icon.NUIBackdrop)
    PlaceFavorite(favorite, icon.NUIBackdrop, ROW_STAR_X, ROW_STAR_Y)

    drag:ClearAllPoints()
    drag:SetAllPoints(icon)
    drag:SetHighlightTexture(NRSKNUI.ClearTexture)
    Skinning:AddHighlight(drag, icon)

    -- The summoned one takes the accent fill, as the selected row does
    local active = drag.ActiveTexture
    active:SetBlendMode('BLEND')
    active:SetAllPoints(icon)
    Skinning:HandleAccentFill(active, Skinning.SELECTED_FILL_ALPHA)
end

---@param row MountListButtonTemplate
local function SkinMountRow(row)
    SkinJournalRow(row, row.DragButton, row.favorite)
end

---@param row CompanionListButtonTemplate
local function SkinPetRow(row)
    SkinJournalRow(row, row.dragButton, row.dragButton.favorite)
end

-- Search, filter and the list share the column's edges, measured on screen
---@param S SkinningModule
---@param journal MountJournal|PetJournal
---@param button Button Keeps Blizzard's bottom, its line on the column's left edge
---@param equipment Frame? Under the list, taking what's left
local function PlaceColumn(S, journal, button, equipment)
    local list = journal.ScrollBox
    local search = journal.searchBox
    local filter = journal.FilterDropdown
    local listWidth = list:GetWidth()
    local top = list:GetTop()
    -- From the icon border's left edge to the row panels' right line
    local width = listWidth - 1

    local height = floor(list:GetHeight() / ROW_HEIGHT + 0.5) * ROW_HEIGHT
    local x, y = S:GetPointOffset(list, 'TOPLEFT')
    list:ClearAllPoints()
    list:NCSetPoint('TOPLEFT', journal.LeftInset, 'TOPLEFT', x, y)
    list:NCSetSize(listWidth, height)

    -- The rows' lines sit 1 inside the list's top and bottom
    if filter:IsShown() then
        S:PlaceControl(filter, 'BOTTOMRIGHT', list, 'TOPRIGHT', -1, GAP - 1, FILTER_WIDTH)
        S:PlaceControl(search, 'RIGHT', filter, 'LEFT', -GAP, 0, width - FILTER_WIDTH - GAP)
    else
        S:PlaceControl(search, 'BOTTOMLEFT', list, 'TOPLEFT', 0, GAP - 1, width)
    end

    if equipment then
        local bottom = equipment:GetBottom()
        S:PlaceControl(equipment, 'TOPLEFT', list, 'BOTTOMLEFT', 0, 1 - GAP, width, top - height - GAP - bottom)
    end

    local left = list:GetLeft() - journal:GetLeft() - S.PANEL_BORDER_INSET
    button:NCSetPoint('BOTTOMLEFT', journal, 'BOTTOMLEFT', left, 4)
end

-- Mounts --

-- Flight Style and its popup carry their icon unnamed, on the ARTWORK layer
---@param button Button
local function SkinFlyoutButton(button)
    button:SetNormalTexture(NRSKNUI.ClearTexture)
    button:NCStyleButton(ButtonStyle.Overlay)
    button:NCAddBorders()

    for _, region in ipairs({ button:GetRegions() }) do
        if region:IsObjectType('Texture') and region:GetDrawLayer() == 'ARTWORK' and region ~= button.BorderShadow then
            region:NCSetInside(button, 0, 0)
            region:NCSetZoom()
        end
    end
end

---@param S SkinningModule
local function SkinMounts(S)
    local journal = _G.MountJournal

    StripInset(journal.LeftInset)
    StripInset(journal.RightInset)
    SkinCount(S, journal.MountCount)

    -- Its lock overlay is only shown and hidden, so cleared art stays gone
    local equipment = journal.BottomLeftInset
    equipment:NCStripTextures('ClearHide')
    equipment.NineSlice:NCStripTextures()
    S:CreatePanelBackdrop(equipment, nil, nil, true)
    -- A slot button has none of the Azerite parts NUIItemButton requires
    S:HandleItemButton(equipment.SlotButton --[[@as NUIItemButton]])

    S:HandleEditBox(journal.searchBox)
    S:HandleFilterDropdown(journal.FilterDropdown)
    S:HandleTrimScrollBar(journal.ScrollBar)
    S:HookScrollBoxChildren(journal.ScrollBox, SkinMountRow)
    journal:HookScript('OnShow', function()
        PlaceColumn(S, journal, journal.MountButton, equipment)
    end)

    -- A spell button has none of the Azerite parts NUIItemButton requires
    S:HandleItemButton(journal.SummonRandomFavoriteSpellFrame.Button --[[@as NUIItemButton]])

    local flightStyle = journal.ToggleDynamicFlightFlyoutButton
    flightStyle.Border:SetAlpha(0)
    flightStyle.BorderShadow:SetAlpha(0)
    SkinFlyoutButton(flightStyle)

    local popup = journal.DynamicFlightFlyoutPopup
    popup.Background:NCStripTextures()
    SkinFlyoutButton(popup.DynamicFlightModeButton)
    SkinFlyoutButton(popup.OpenDynamicFlightSkillTreeButton)

    -- The model stands straight on the window, the curtain only gets shown and hidden
    local display = journal.MountDisplay
    display.YesMountsTex:SetAlpha(0)
    display.NoMountsTex:SetAlpha(0)
    display.ShadowOverlay:NCStripTextures()
    S:HandleCheckBox(display.ModelScene.TogglePlayer)
    display.ModelScene.TogglePlayer:NCSetSize(18, 18)
    S:HandleControlButtons(display.ModelScene.ControlFrame)

    S:HandleButton(journal.MountButton)
end

-- Pet Journal --

-- Leaves 7 clear under the pet card's line, the card 24 above the first slot's line
local SLOT_HEADER_CUT = 17

-- An empty card and a locked slot hide the icon, so our border goes with it
---@param S SkinningModule
---@param icon Texture
---@param qualityBorder Texture
---@param favorite Texture
local function SkinPetIcon(S, icon, qualityBorder, favorite)
    S:HandleIcon(icon, true)
    local backdrop = icon.NUIBackdrop
    S:HandleIconBorder(qualityBorder, backdrop)
    PlaceFavorite(favorite, backdrop, ROW_STAR_X, ROW_STAR_Y)

    backdrop:SetShown(icon:IsShown())
    hooksecurefunc(icon, 'Show', function() backdrop:Show() end)
    hooksecurefunc(icon, 'Hide', function() backdrop:Hide() end)
end

---@param S SkinningModule
local function SkinPets(S)
    local journal = _G.PetJournal

    StripInset(journal.LeftInset)
    StripInset(journal.PetCardInset)
    StripInset(journal.RightInset)
    SkinCount(S, journal.PetCount)
    journal.MainHelpButton:NCBanish()

    S:HandleEditBox(journal.searchBox)
    S:HandleFilterDropdown(journal.FilterDropdown)
    S:HandleTrimScrollBar(journal.ScrollBar)
    S:HookScrollBoxChildren(journal.ScrollBox, SkinPetRow)

    S:HandleButton(journal.SummonButton)
    S:HandleButton(journal.FindBattleButton)
    for _, frame in ipairs({ journal.SummonRandomPetSpellFrame, journal.HealPetSpellFrame }) do
        -- A spell button has none of the Azerite parts NUIItemButton requires
        S:HandleItemButton(frame.Button --[[@as NUIItemButton]])
    end

    -- Revive's border on Find Battle's right line
    -- Its button is secure and the journal can load in combat
    local heal = journal.HealPetSpellFrame
    local function PlaceRevive()
        local x, y = S:GetPointOffset(heal, 'TOPRIGHT')
        local line = journal.FindBattleButton:GetRight() - S.PANEL_BORDER_INSET
        heal:NCSetPoint('TOPRIGHT', journal, 'TOPRIGHT', x + line - heal.Button:GetRight(), y)
    end

    -- Panels on the right, by the frame they sit on
    local panels = {}

    -- The selected pet, its parchment, shadow and ability columns go
    local card = journal.PetCard
    _G.PetJournalPetCardBG:NCStripTextures()
    card.shadows:NCStripTextures()
    card.AbilitiesBG1:NCStripTextures()
    card.AbilitiesBG2:NCStripTextures()
    card.AbilitiesBG3:NCStripTextures()
    panels[card] = S:CreatePanelBackdrop(card, nil, nil, true)
    SkinPetIcon(S, card.PetInfo.icon, card.PetInfo.qualityBorder, card.PetInfo.favorite)
    S:HandleStatusBar(card.HealthFrame.healthBar, true)

    for i = 1, 6 do
        local spell = card['spell' .. i]
        S:HandleIcon(spell.icon, true)
        S:AddHighlight(spell, spell.icon)
    end

    -- The battle slots lose their frame, a locked slot's plate stays for now
    journal.loadoutBorder:NCStripTextures()

    for i = 1, 3 do
        local pet = journal.Loadout['Pet' .. i]
        _G[pet:GetName() .. 'BG']:NCStripTextures()
        pet.shadows:NCStripTextures()
        pet.iconBorder:NCStripTextures()
        panels[pet] = S:CreatePanelBackdrop(pet, nil, nil, true)
        SkinPetIcon(S, pet.icon, pet.qualityBorder, pet.favorite)
        S:HandleStatusBar(pet.healthFrame.healthBar, true)
        S:HandleStatusBar(pet.xpBar, true)

        for j = 1, 3 do
            local spell = pet['spell' .. j]
            _G[spell:GetName() .. 'Background']:NCStripTextures()
            S:HandleIcon(spell.icon, true)
        end
    end

    -- The slots' header rises off the first slot's top line, its text moved onto it
    local firstSlot = journal.Loadout.Pet1
    local header = CreateFrame('Frame', nil, journal.Loadout)
    local title = _G.PetJournalLoadoutBorderSlotHeaderText
    header:NCSetWidth(title:GetUnboundedStringWidth() + (GAP + SLOT_HEADER_CUT) * 2)
    S:CreateSlantedTab(header, SLOT_HEADER_CUT, true)
    header:NCSetPoint('BOTTOM', panels[firstSlot], 'TOP', 0, -S.PANEL_BORDER_INSET)
    header:SetFrameLevel(firstSlot:GetFrameLevel() + 1)
    title:SetParent(header)
    title:ClearAllPoints()
    title:NCSetPoint('CENTER', header, 'CENTER', 0, 0)

    journal:HookScript('OnShow', function()
        PlaceColumn(S, journal, journal.SummonButton)
        NRSKNUI:RunWhenSafe(PlaceRevive)

        -- The card and slot panels reach Find Battle's right line
        local right = journal.FindBattleButton:GetRight()
        for frame, panel in pairs(panels) do
            panel:NCSetPoint('BOTTOMRIGHT', frame, 'BOTTOMRIGHT', right - frame:GetRight(), 0)
        end
    end)
end

-- Toy Box and Heirlooms --

-- Secure buttons, so only their art and children are touched, never the button itself
-- A toy's fanfare fades its slot frame back in, so that art is cleared rather than faded
---@param S SkinningModule
---@param button CollectionsSpellButtonTemplate
local function SkinSpellButton(S, button)
    local icon = button.iconTexture
    button:SetPushedTexture(NRSKNUI.ClearTexture)
    button:SetCheckedTexture(NRSKNUI.ClearTexture)
    button:SetHighlightTexture(NRSKNUI.ClearTexture)
    button.slotFrameCollected:SetTexture(NRSKNUI.ClearTexture)
    button.slotFrameUncollected:SetTexture(NRSKNUI.ClearTexture)
    button.slotFrameUncollectedInnerGlow:SetTexture(NRSKNUI.ClearTexture)

    S:HandleIcon(icon, true)
    button.iconTextureUncollected:SetAllPoints(icon)
    button.iconTextureUncollected:NCSetZoom()
    button.cooldown:SetAllPoints(icon)
    PlaceFavorite(button.cooldownWrapper.slotFavorite, icon.NUIBackdrop, 0, 0)
    S:AddHighlight(button, icon)
end

---@param S SkinningModule
local function SkinToys(S)
    local toys = _G.ToyBox
    local search = toys.searchBox
    local filter = toys.FilterDropdown

    S:HandleEditBox(search)
    S:HandleFilterDropdown(filter)
    HangProgressBar(S, toys.ProgressTracker)
    PlacePaging(S, toys.PagingFrame)
    StripBackground(toys.iconsFrame)
    toys:HookScript('OnShow', function()
        PlaceSearchRow(S, search, filter)
    end)

    for i = 1, 18 do
        SkinSpellButton(S, toys.iconsFrame['spellButton' .. i])
    end

    hooksecurefunc('ToySpellButton_UpdateButton', function(button)
        local itemID = button.itemID
        ColorIcon(button.iconTexture, PlayerHasToy(itemID) and GetItemQualityByID(itemID) or nil)
    end)
end

---@param S SkinningModule
local function SkinHeirlooms(S)
    local heirlooms = _G.HeirloomsJournal
    local search = heirlooms.SearchBox
    local filter = heirlooms.FilterDropdown
    local class = heirlooms.ClassDropdown

    S:HandleEditBox(search)
    S:HandleFilterDropdown(filter)
    S:HandleDropdownButton(class)
    PlaceClassDropdown(S, class)
    HangProgressBar(S, heirlooms.progressBar)
    PlacePaging(S, heirlooms.PagingFrame)
    StripBackground(heirlooms.iconsFrame)
    heirlooms:HookScript('OnShow', function()
        PlaceSearchRow(S, search, filter)
    end)

    -- Buttons are made as a page needs them, so each is skinned on its first update
    hooksecurefunc(heirlooms, 'UpdateButton', function(_, button)
        if not button.NUISkinned then
            button.NUISkinned = true
            SkinSpellButton(S, button)
            button.levelBackground:SetAlpha(0)
            S:HandleOutlineFont(button.level)
            button.level:ClearAllPoints()
            button.level:NCSetPoint('TOPLEFT', button.levelBackground, 'TOPLEFT', 1, 3)
        end

        ColorIcon(button.iconTexture, PlayerHasHeirloom(button.itemID) and ItemQuality.Heirloom or nil)
    end)

    -- Slot headers are drawn for parchment and pooled as pages need them
    hooksecurefunc(heirlooms, 'LayoutCurrentPage', function()
        for _, header in ipairs(heirlooms.heirloomHeaderFrames) do
            if not header.NUISkinned then
                header.NUISkinned = true
                header.text:SetTextColor(NORMAL_FONT_COLOR:GetRGB())
            end
        end
    end)
end

-- Appearances --

local SECTION_GAP = 14
local ITEMS_TAB_GAP = 5
local ITEMS_TAB_Y = 1 - ROW_TOP -- Our portrait tab starts 1 below the window's border
local GRID_SLOT_GAP = 23
local SLOT_SPACING = 1

-- Where a slot opens a group, the off hand sits a plain gap after the main hand
local SLOT_GAPS = {
    HANDSSLOT = SECTION_GAP,
    MAINHANDSLOT = SECTION_GAP,
    SECONDARYHANDSLOT = GAP,
}

-- The gear art has no enchant entry in the API, this one sits in the same sheet
local ENCHANT_SLOT_ATLAS = 'transmog-gearSlot-unassigned-enchant'

---@class NUIModelState
---@field color ColorMixin
---@field glow NUIGlowColors

-- Blizzard marks unknown and unusable appearances with a colored edge and a glow inside it
---@type table<string, NUIModelState>
local MODEL_STATES = {
    ['transmog-wardrobe-border-uncollected'] = {
        color = LIGHTBLUE_FONT_COLOR,
        glow = GlowColors(LIGHTBLUE_FONT_COLOR:GetRGB())
    },
    ['transmog-wardrobe-border-unusable'] = {
        color = RED_FONT_COLOR,
        glow = GlowColors(RED_FONT_COLOR:GetRGB())
    },
}

---@class NUIModelBorder : Button, PublicBackdropMixin
---@field NUIGlows Texture[]
---@field NUIAtlas string?
---@field NUIUpdateSkinColors fun(self: NUIModelBorder)

-- Uncollected and unusable models take their state's color, the rest our plain border
---@param overlay NUIModelBorder
local function UpdateModelBorder(overlay)
    local state = MODEL_STATES[overlay.NUIAtlas]
    PaintEdgeGlow(overlay.NUIGlows, state and state.glow)
    if state then
        local r, g, b = state.color:GetRGB()
        overlay:SetBorderColor(r, g, b, 1)
    else
        local border = NRSKNUI:GetBorderColor(Skinning.db.General)
        overlay:SetBorderColor(border[1], border[2], border[3], border[4])
    end
end

-- The model draws over its own textures, so the border and hover sit on a frame above it
---@param S SkinningModule
---@param model WardrobeItemsModelTemplate
local function SkinItemModel(S, model)
    ---@type NUIModelBorder
    local overlay = CreateFrame('Button', nil, model)
    overlay:SetAllPoints(model)
    overlay:EnableMouse(false)
    overlay:NCAddBorders(-ICON_BORDER)

    overlay.NUIGlows = CreateEdgeGlow(overlay, overlay)
    overlay.NUIUpdateSkinColors = UpdateModelBorder
    S:AddHighlight(overlay)
    S:RegisterSkinned(overlay)

    -- The hidden mark and NEW hang over the edges, so they go above the border
    model.HideVisual:SetFrameLevel(overlay:GetFrameLevel() + 1)
    PlaceFavorite(model.Favorite.Icon, overlay, -ICON_BORDER, 0)
    model.NewGlow:SetParent(overlay)
    model.NewGlow:SetDrawLayer('OVERLAY', 6)
    model.NewString:SetParent(overlay)
    model.NewString:SetDrawLayer('OVERLAY', 7)

    -- Blizzard sets the state's atlas on every update
    local border = model.Border
    border:SetAlpha(0)
    hooksecurefunc(border, 'SetAtlas', function(_, atlas)
        overlay.NUIAtlas = atlas
        UpdateModelBorder(overlay)
    end)
    overlay.NUIAtlas = border:GetAtlas()
    UpdateModelBorder(overlay)

    model.TransmogStateTexture:SetAlpha(0)
    for _, region in ipairs({ model:GetRegions() }) do
        if region:GetDrawLayer() == 'HIGHLIGHT' then
            region:SetAlpha(0)
        end
    end
    model:HookScript('OnEnter', function() overlay:LockHighlight() end)
    model:HookScript('OnLeave', function() overlay:UnlockHighlight() end)
end

-- The new transmog window's square gear art, enchant buttons point at a weapon slot
---@param S SkinningModule
---@param button WardrobeSlotButtonTemplate
local function SkinSlotButton(S, button)
    local location = button.transmogLocation
    local normal = button.NormalTexture
    if location:IsIllusion() then
        normal:SetAtlas(ENCHANT_SLOT_ATLAS)
    else
        normal:SetAtlas(GetUnassignedAtlasForSlot(location:GetSlot()))
    end
    -- Inset so the border lands on the button's edge, an atlas zooms within its own picture
    normal:ClearAllPoints()
    normal:NCSetInside(button)
    S:HandleIcon(normal, true)

    button:SetHighlightTexture(NRSKNUI.ClearTexture)
    S:AddHighlight(button, normal)

    -- The selected slot's border takes the accent in place of Blizzard's ring
    local backdrop = normal.NUIBackdrop
    local selected = button.SelectedTexture
    selected:SetAlpha(0)
    hooksecurefunc(selected, 'SetShown', function(_, shown)
        if shown then
            local r, g, b = S:GetAccentColor()
            backdrop:NUISetQualityColor(r, g, b)
        else
            backdrop:NUIResetQualityColor()
        end
    end)
end

-- One row centered on the window, each slot after the last one shown
-- and clear of any small button hanging past it
---@param itemsFrame WardrobeCollectionFrame_ItemsCollectionFrame
---@param top number
local function PlaceSlots(itemsFrame, top)
    local first, previous
    local width = 0
    local overhang = 0
    for _, button in ipairs(itemsFrame.SlotsFrame.Buttons) do
        if button:IsShown() then
            if button.isSmallButton then
                -- Small buttons keep Blizzard's anchor on their slot's top right corner
                local _, _, _, x = button:GetPoint()
                overhang = x
            else
                if previous then
                    local gap = overhang + (SLOT_GAPS[button.transmogLocation:GetSlotName()] or SLOT_SPACING)
                    button:ClearAllPoints()
                    button:NCSetPoint('LEFT', previous, 'RIGHT', gap, 0)
                    width = width + gap
                else
                    first = button
                end
                width = width + button:GetWidth()
                previous = button
                overhang = 0
            end
        end
    end

    -- The first slot carries the rest
    width = width + overhang
    first:ClearAllPoints()
    first:NCSetPoint('TOPLEFT', _G.CollectionsJournal, 'TOP', -width / 2, -top)
end

-- Collected pieces take their quality color, the item frames come from a pool
---@param S SkinningModule
---@param itemFrame WardrobeSetsDetailsItemFrameTemplate
local function SkinSetItem(S, itemFrame)
    local icon = itemFrame.Icon
    if not itemFrame.NUISkinned then
        itemFrame.NUISkinned = true
        S:HandleIcon(icon, true)
        PlaceFavorite(itemFrame.Favorite.Icon, icon.NUIBackdrop, 0, 0)
    end

    -- DisplaySet sets its alpha on every set it shows
    itemFrame.IconBorder:SetAlpha(0)

    local source = itemFrame.collected and GetSourceInfo(itemFrame.sourceID)
    ColorIcon(icon, source and source.quality or nil)
end

-- Set rows have no unusable tint, so their plate only carries the highlight
---@param row WardrobeSetsScrollFrameButtonTemplate
local function SkinSetRow(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    local plate = row.Background
    SkinListRow(row, plate, row.SelectedTexture, row.IconFrame)
    plate:SetAlpha(0)
    row.HighlightTexture:SetAlpha(0)
    local icon = row.IconFrame.Icon
    Skinning:HandleIcon(icon, true)
    PlaceFavorite(row.IconFrame.Favorite, icon.NUIBackdrop, ROW_STAR_X, ROW_STAR_Y)
end

---@param S SkinningModule
local function SkinWardrobe(S)
    local wardrobe = _G.WardrobeCollectionFrame
    local journal = _G.CollectionsJournal
    local itemsFrame = wardrobe.ItemsCollectionFrame

    S:HandleTabRow('WardrobeCollectionFrameTab', nil, true)
    wardrobe.InfoButton:NCBanish()

    -- Top row, the tabs off our portrait tab and the rest off the right edge
    local items = wardrobe.ItemsTab
    local filter = wardrobe.FilterButton
    local search = wardrobe.SearchBox
    local class = wardrobe.ClassDropdown
    S:HandleEditBox(search)
    S:HandleFilterDropdown(filter)
    S:HandleDropdownButton(class)
    S:PlaceControl(items, 'TOPLEFT', journal.NUIHeader.NUITab, 'TOPRIGHT', ITEMS_TAB_GAP, ITEMS_TAB_Y)
    S:PlaceControl(wardrobe.SetsTab, 'LEFT', items, 'RIGHT', GAP, 0)

    -- SetTab places search and class again on every show and tab switch
    hooksecurefunc(wardrobe, 'SetTab', function()
        if not wardrobe:IsVisible() then return end

        PlaceSearchRow(S, search, filter)
        PlaceClassDropdown(S, class)
    end)

    HangProgressBar(S, wardrobe.progressBar)
    PlacePaging(S, itemsFrame.PagingFrame)
    S:HandleDropdownButton(itemsFrame.WeaponDropdown)
    S:PlaceControl(itemsFrame.WeaponDropdown, 'TOP', journal, 'TOP', 0, -SECOND_ROW_TOP, DROPDOWN_WIDTH)

    -- Models keep Blizzard's size and top
    local models = itemsFrame.Models
    StripBackground(itemsFrame)
    for _, model in ipairs(models) do
        SkinItemModel(S, model)
    end

    -- Blizzard's grid sits 4 left of the window's middle, so it's centered on the window
    local first = models[1]
    local width = first:GetWidth()
    local gap = S:GetPointOffset(itemsFrame.ModelR1C2, 'TOPLEFT')
    local columns = 1
    while itemsFrame['ModelR1C' .. (columns + 1)] do
        columns = columns + 1
    end
    local x = (width - columns * (width + gap) + gap) / 2

    local _, modelTop = S:GetPointOffset(first, 'TOP')
    local _, itemsTop = S:GetPointOffset(itemsFrame, 'TOPLEFT')
    local gridTop = -(modelTop + itemsTop)

    -- The slot row centered over the grid
    local slots = itemsFrame.SlotsFrame
    local slotTop = gridTop - ICON_BORDER - GRID_SLOT_GAP - slots.Buttons[1]:GetHeight()
    for _, button in ipairs(slots.Buttons) do
        SkinSlotButton(S, button)
    end
    hooksecurefunc(itemsFrame, 'UpdateSlotButtons', function()
        PlaceSlots(itemsFrame, slotTop)
    end)
    PlaceSlots(itemsFrame, slotTop)

    -- The rest chain off the first by whole pixels, so snapping it on each show aligns them all
    itemsFrame:HookScript('OnShow', function()
        first:NCSetGridPoint('TOP', journal, 'TOP', x, -gridTop)
    end)

    -- Sets reach down to the bottom edge, as they have no paging
    local sets = wardrobe.SetsCollectionFrame
    local border = S.PANEL_BORDER_INSET
    local list = sets.ListContainer
    local scrollBar = list.ScrollBar
    local details = sets.RightInset
    sets:ClearAllPoints()
    sets:NCSetPoint('TOPLEFT', journal, 'TOPLEFT', border + EDGE, -(border + SECOND_ROW_TOP))
    sets:NCSetPoint('BOTTOMRIGHT', journal, 'BOTTOMRIGHT', -(border + EDGE), border + EDGE)
    StripInset(sets.LeftInset)
    StripBackground(details)
    -- The details start under the class dropdown, which keeps its place on both tabs
    details:ClearAllPoints()
    details:NCSetPoint('TOPLEFT', sets.LeftInset, 'TOPRIGHT', GAP, -(S.CONTROL_HEIGHT + GAP))
    details:NCSetPoint('BOTTOMRIGHT', sets, 'BOTTOMRIGHT')
    sets.DetailsFrame.ModelFadeTexture:SetAlpha(0)
    sets.DetailsFrame.IconRowBackground:SetAlpha(0)
    hooksecurefunc(sets, 'SetItemFrameQuality', function(_, itemFrame)
        SkinSetItem(S, itemFrame)
    end)

    -- The list started lower to leave room for Blizzard's search box, now in the top row
    S:HandleTrimScrollBar(scrollBar)
    list:ClearAllPoints()
    list:NCSetPoint('TOPLEFT', sets.LeftInset, 'TOPLEFT')
    list:NCSetPoint('BOTTOMRIGHT', sets.LeftInset, 'BOTTOMRIGHT', -(scrollBar:GetWidth() + GAP), 0)
    scrollBar:ClearAllPoints()
    scrollBar:NCSetPoint('TOPLEFT', list.ScrollBox, 'TOPRIGHT', GAP, 0)
    scrollBar:NCSetPoint('BOTTOMLEFT', list.ScrollBox, 'BOTTOMRIGHT', GAP, 0)
    S:HookScrollBoxChildren(list.ScrollBox, SkinSetRow)

    -- The variant dropdown keeps its height, its right edge in line with the class dropdown's
    local variant = sets.DetailsFrame.VariantSetsDropdown
    local _, variantTop = S:GetPointOffset(variant, 'TOPRIGHT')
    local detailsRight = S:GetPointOffset(sets.DetailsFrame, 'BOTTOMRIGHT')
    S:HandleDropdownButton(variant)
    S:PlaceControl(variant, 'TOPRIGHT', sets.DetailsFrame, 'TOPRIGHT', -detailsRight, variantTop)
end

-- Campsites --

local CAMPSITE_RIM = 4

-- Blizzard's frame covered a dark rim in the art, cropped off with the picture to scale
---@param entry WarbandSceneTemplate
local function CropCampsite(entry)
    local icon = entry.Icon
    local atlas = icon:GetAtlas()
    if not atlas then return end

    -- An atlas texture's coordinates run 0 to 1 across the atlas itself, not the whole file
    local info = GetAtlasInfo(atlas)
    local x = CAMPSITE_RIM / info.width
    local y = CAMPSITE_RIM / info.height
    icon:SetTexCoord(x, 1 - x, y, 1 - y)
    icon:NCSetSize(info.width - CAMPSITE_RIM * 2, info.height - CAMPSITE_RIM * 2)
    icon:NCSetPoint('TOPLEFT', entry, 'TOPLEFT', 1 + CAMPSITE_RIM, -CAMPSITE_RIM)
end

-- Hovered, the border and glow take the accent where Blizzard's art turned blue
---@param S SkinningModule
---@param entry WarbandSceneTemplate
local function SkinCampsite(S, entry)
    if entry.NUISkinned then return end
    entry.NUISkinned = true

    entry.Border:SetAlpha(0)
    entry:SetHighlightTexture(NRSKNUI.ClearTexture)

    local icon = entry.Icon
    S:HandleIcon(icon, true, true)
    hooksecurefunc(entry, 'UpdateWarbandSceneData', CropCampsite)
    CropCampsite(entry)
    local backdrop = icon.NUIBackdrop
    local glows = CreateEdgeGlow(backdrop, icon)

    entry:HookScript('OnEnter', function()
        local r, g, b = S:GetAccentColor()
        backdrop:NUISetQualityColor(r, g, b)
        PaintEdgeGlow(glows, GlowColors(r, g, b))
    end)
    entry:HookScript('OnLeave', function()
        backdrop:NUIResetQualityColor()
        PaintEdgeGlow(glows, nil)
    end)
end

---@param S SkinningModule
local function SkinCampsites(S)
    local iconsFrame = _G.WarbandSceneJournal.IconsFrame
    local icons = iconsFrame.Icons
    local controls = icons.Controls

    StripBackground(iconsFrame)
    S:HandleCheckBox(controls.ShowOwned.Checkbox)

    -- Taken out of the paging's own layout, which would put them back on every page
    local paging = controls.PagingControls
    paging:MarkIgnoreInLayout(paging.PageText, paging.PrevPageButton, paging.NextPageButton)
    PlacePaging(S, paging)

    -- Entries come from a pool as each page fills, the callback is its own owner
    local function OnUpdate()
        for _, entry in icons:EnumerateFrames() do
            SkinCampsite(S, entry)
        end
    end
    icons:RegisterCallback(PagedContentFrameBaseMixin.Event.OnUpdate, OnUpdate, OnUpdate)
    OnUpdate()
end

Skinning:RegisterSkin('Blizzard_Collections', 'Collections', function(S)
    local journal = _G.CollectionsJournal
    S:HandlePortraitFrame(journal)
    S:HandleTabRow('CollectionsJournalTab', journal, true, 'CollectionsJournal_CheckAndDisplayTabs')

    SkinMounts(S)
    SkinPets(S)
    SkinToys(S)
    SkinHeirlooms(S)
    SkinWardrobe(S)
    SkinCampsites(S)
end)
