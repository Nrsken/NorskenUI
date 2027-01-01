---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local hooksecurefunc = hooksecurefunc
local strlower = string.lower
local ipairs = ipairs

local GetItemQualityByID = C_Item.GetItemQualityByID
local IsDecorItem = C_Item.IsDecorItem

local HIGHLIGHT_FONT_COLOR = HIGHLIGHT_FONT_COLOR
local NORMAL_FONT_COLOR = NORMAL_FONT_COLOR
local ItemQuality = Enum.ItemQuality

-- Around the controls over the boss list and the pages beside it
local CONTROL_GAP = 7
-- Between a page row's outer lines, wider than Blizzard's to start where the model page does
local PAGE_ROW_WIDTH = 368
local PAGE_ROW_EXTRA_WIDTH = 44

-- Text Blizzard made dark for its parchment
---@param text FontString
local function PaintBody(text)
    text:SetTextColor(HIGHLIGHT_FONT_COLOR:GetRGB())
end

-- Its font object stays without an outline, as other windows still show it on parchment
---@param text FontString
local function OutlineBody(text)
    Skinning:HandleOutlineFont(text)
    PaintBody(text)
end

---@param text FontString
local function PaintTitle(text)
    text:SetTextColor(NORMAL_FONT_COLOR:GetRGB())
end

-- Blizzard cuts some icons round on every fill, where SetTexCoord errors on a masked one
---@param icon Texture
local function ClearMask(icon)
    icon:SetMask('')
    icon:NCSetZoom()
end

-- Window --

-- Blizzard caps a tab at a seventh of the window, which cuts off the longest name
---@param tab PanelTabButtonTemplate
local function FitTab(tab)
    local missing = tab.Text:GetUnboundedStringWidth() - tab.Text:GetWidth()
    if missing <= 0 then return end

    tab.Text:SetWidth(0)
    tab:NCSetWidth(tab:GetWidth() + missing)
end

---@param S SkinningModule
---@param frame EncounterJournal
local function SkinWindow(S, frame)
    S:HandlePortraitFrame(frame)
    S:HandleNavBar(frame.navBar)
    S:PlaceNavBar(frame.navBar, frame.NUIHeader)
    S:HandleDropdownButton(frame.LootJournalViewDropdown)

    local tabs = {
        frame.JourneysTab,
        frame.MonthlyActivitiesTab,
        frame.suggestTab,
        frame.dungeonsTab,
        frame.raidsTab,
        frame.LootJournalTab,
        frame.TutorialsTab,
    }
    for _, tab in ipairs(tabs) do
        S:HandleTab(tab)
        -- Both size the tab again
        tab:HookScript('OnShow', FitTab)
        tab:HookScript('OnEvent', FitTab)
        FitTab(tab)
    end

    -- Blizzard places them again on every show, leaving out what the player has no access to
    local function PlaceTabs()
        S:ChainTabs(tabs, frame, true)
    end
    frame:HookScript('OnShow', PlaceTabs)
    PlaceTabs()
end

-- Search --

-- From the bottom of Blizzard's corner art to the last match
local PREVIEW_CORNER_Y_OFFSET = 7

---@param S SkinningModule
---@param frame EncounterJournal
local function SkinSearch(S, frame)
    local searchBox = frame.searchBox
    S:HandleEditBox(searchBox)

    local preview = searchBox.searchPreviewContainer
    S:HandleMatchList(
        preview,
        preview.botRightCorner,
        PREVIEW_CORNER_Y_OFFSET,
        searchBox.searchButtons,
        searchBox.showAllResults
    )
    searchBox.searchProgress:NCStripTextures('ClearHide')
    S:HandleStatusBar(searchBox.searchProgress.bar)

    local results = frame.searchResults
    S:HandleDialog(results)
    S:HandleCloseButton(_G.EncounterJournalSearchResultsCloseButton, results)
    S:HandleTrimScrollBar(results.ScrollBar)
    S:HookScrollBoxChildren(results.ScrollBox, function(row)
        ---@cast row NUISearchMatch
        S:HandleMatchRow(row, true)
    end)
end

-- Instance list --

-- The picture fades out toward the tile's edges, so it starts inside them
local TILE_LEFT_INSET = 4
local TILE_RIGHT_INSET = 5
local TILE_TOP_INSET = 4
local TILE_BOTTOM_INSET = 3
-- Off each side, enough to lose the picture's round corners
local TILE_PICTURE_ZOOM = 0.05

---@class NUIJournalInstance : Button
---@field bgImage Texture

---@param tile NUIJournalInstance
local function SkinInstance(tile)
    if tile.NUISkinned then return end
    tile.NUISkinned = true

    tile:SetNormalTexture(NRSKNUI.ClearTexture)
    tile:SetPushedTexture(NRSKNUI.ClearTexture)
    tile:SetHighlightTexture(NRSKNUI.ClearTexture)

    local picture = tile.bgImage
    picture:ClearAllPoints()
    picture:NCSetPoint('TOPLEFT', tile, 'TOPLEFT', TILE_LEFT_INSET, -TILE_TOP_INSET)
    picture:NCSetPoint('BOTTOMRIGHT', tile, 'BOTTOMRIGHT', -TILE_RIGHT_INSET, TILE_BOTTOM_INSET)

    -- The file is wider and taller than the picture in it, so the crop runs off Blizzard's own
    local width, height = tile:GetSize()
    local _, _, _, bottom, right = picture:GetTexCoord()
    local cropX = (width - TILE_LEFT_INSET - TILE_RIGHT_INSET) * TILE_PICTURE_ZOOM
    local cropY = (height - TILE_TOP_INSET - TILE_BOTTOM_INSET) * TILE_PICTURE_ZOOM
    picture:SetTexCoord(
        (TILE_LEFT_INSET + cropX) / width * right,
        (width - TILE_RIGHT_INSET - cropX) / width * right,
        (TILE_TOP_INSET + cropY) / height * bottom,
        (height - TILE_BOTTOM_INSET - cropY) / height * bottom
    )

    Skinning:HandleIcon(picture, true, true)
    Skinning:AddHighlight(tile, picture.NUIBackdrop)
end

---@param S SkinningModule
---@param list EncounterJournalInstanceSelect
local function SkinInstanceList(S, list)
    -- Every tab sets one of the two again and shows it
    list.bg:NCStripTextures('ClearHide')
    list.evergreenBg:NCStripTextures('ClearHide')

    S:HandleDropdownButton(list.ExpansionDropdown)
    S:HandleTrimScrollBar(list.ScrollBar)
    S:HookScrollBoxChildren(list.ScrollBox, SkinInstance)
end

-- Instance page --

---@param S SkinningModule
---@param page EncounterJournalEncounterFrameInstanceFrame
local function SkinInstancePage(S, page)
    S:HandleIcon(page.loreBG, true, true)
    page.titleBG:NCStripTextures('ClearHide')
    S:HandleOutlineFont(page.title)
    PaintTitle(page.title)
    S:HandleOutlineFont(page.LoreScrollingFont:GetFontString())
    page.LoreScrollingFont:SetTextColor(HIGHLIGHT_FONT_COLOR)
    S:HandleTrimScrollBar(page.LoreScrollBar)

    local mapButton = page.mapButton
    mapButton:NCStripTextures('Layer', { 'BACKGROUND', 'HIGHLIGHT' })
    S:AddHighlight(mapButton, mapButton.texture)
end

-- Bosses --

local BOSS_TEXT_LEFT_OFFSET = 105

---@class NUIJournalBoss : Button
---@field text FontString
---@field encounterID number
---@field Init function

---@param row NUIJournalBoss
local function SkinBoss(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    row:SetNormalTexture(NRSKNUI.ClearTexture)
    row:SetPushedTexture(NRSKNUI.ClearTexture)
    row:SetHighlightTexture(NRSKNUI.ClearTexture)

    -- Blizzard's sits low, by the shadow of its own art
    row.text:ClearAllPoints()
    row.text:NCSetPoint('LEFT', row, 'LEFT', BOSS_TEXT_LEFT_OFFSET, 0)
    PaintBody(row.text)

    local backdrop = Skinning:CreateRowPanel(row)
    local selection = row:CreateTexture()
    Skinning:HandleSelectedRow(selection, backdrop)

    -- Blizzard only locks the highlight of the open boss
    local function PaintSelection()
        selection:SetShown(_G.EncounterJournal.encounterID == row.encounterID)
    end
    hooksecurefunc(row, 'Init', PaintSelection)
    PaintSelection()
end

-- A round portrait with a ring for its button art
---@param button Button
---@param icon Texture
local function SkinPortrait(button, icon)
    if button.NUISkinned then return end
    button.NUISkinned = true

    Skinning:RemoveIconMasks(icon)
    icon.ncNoStrip = true
    button:NCStripTextures('ClearHide')
    Skinning:HandleIcon(icon, true, nil, true)
    Skinning:AddHighlight(button, icon)
end

-- Side tabs --

local SIDE_TAB_WIDTH = 50
local SIDE_TAB_HEIGHT = 46

---@class NUIJournalSideTab : Button
---@field selected Texture
---@field unselected Texture
---@field NUISelection Texture

---@param tab NUIJournalSideTab
local function SkinJournalTab(tab)
    -- The two glyphs are the tab's icon, Blizzard swaps them with the selection
    local glyphs = { tab.selected, tab.unselected }
    for _, glyph in ipairs(glyphs) do
        glyph.ncNoStrip = true
        glyph:ClearAllPoints()
        glyph:NCSetPoint('CENTER', tab, 'CENTER', 0, 0)
    end
    tab:NCStripTextures('ClearHide')
    tab:NCSetSize(SIDE_TAB_WIDTH, SIDE_TAB_HEIGHT)

    local backdrop = Skinning:CreateRowPanel(tab)
    tab.NUISelection = tab:CreateTexture()
    Skinning:HandleSelectedRow(tab.NUISelection, backdrop)
end

---@param S SkinningModule
---@param frame EncounterJournal
---@param info EncounterJournalEncounterFrameInfo
local function SkinSideTabs(S, frame, info)
    ---@type NUIJournalSideTab[]
    local tabs = { info.overviewTab, info.lootTab, info.bossTab, info.modelTab }
    for _, tab in ipairs(tabs) do
        SkinJournalTab(tab)
    end

    local function PaintTabs()
        for _, tab in ipairs(tabs) do
            tab.NUISelection:SetShown(tab.selected:IsShown())
        end
    end
    hooksecurefunc('EncounterJournal_SetTab', PaintTabs)
    PaintTabs()

    -- An instance without overviews hides the abilities tab and closes the gap
    local function PlaceTabs()
        S:StackSideTabs(tabs, frame, true)
    end
    hooksecurefunc('EncounterJournal_DisplayInstance', PlaceTabs)
    PlaceTabs()
end

-- Sections --

local SECTION_PAGE_WIDTH = PAGE_ROW_WIDTH + 2 * Skinning.PANEL_BORDER_INSET
-- Up to 5 from the window's edge, the scroll bar's room included
local SECTION_SCROLL_WIDTH = SECTION_PAGE_WIDTH + 20
-- Blizzard's is taller than its row
local SECTION_PORTRAIT_SIZE = 18
-- The section rows' height
local OVERVIEW_HEADER_HEIGHT = 24
-- Blizzard's 6 and half of what its taller bar loses, so the page keeps its length
local OVERVIEW_HEADER_GAP = 9
-- Where Blizzard starts the page's texts
local OVERVIEW_TEXT_INSET = 2

---@class NUIJournalHeader : Frame
---@field button NUIJournalHeaderButton
---@field description FontString
---@field descriptionBG Texture
---@field descriptionBGBottom Texture
---@field expanded boolean?

---@class NUIJournalHeaderButton : Button
---@field expandedIcon FontString
---@field abilityIcon Texture
---@field title FontString
---@field portrait Button & { icon: Texture }
---@field NUIGlyph Texture

---@class NUIJournalDescription : Frame
---@field Text SimpleHTML

-- Blizzard colors the title and writes its own plus and minus as a section opens
---@param header NUIJournalHeader
local function PaintHeader(header)
    local button = header.button
    PaintTitle(button.title)
    button.expandedIcon:SetAlpha(0)
    Skinning:SetPlusMinusGlyph(button.NUIGlyph, not header.expanded)

    local icon = button.abilityIcon
    icon.NUIBackdrop:SetShown(icon:IsShown())
end

---@param header NUIJournalHeader
local function SkinHeader(header)
    if header.NUISkinned then return end
    header.NUISkinned = true

    local button = header.button
    button.abilityIcon.ncNoStrip = true
    button:NCStripTextures('ClearHide')
    Skinning:CreateRowPanel(button)
    Skinning:HandleIcon(button.abilityIcon, true)
    button.portrait:NCSetSize(SECTION_PORTRAIT_SIZE, SECTION_PORTRAIT_SIZE)
    button.portrait.icon:NCSetSize(SECTION_PORTRAIT_SIZE, SECTION_PORTRAIT_SIZE)
    SkinPortrait(button.portrait, button.portrait.icon)

    button.NUIGlyph = button:CreateTexture(nil, 'OVERLAY')
    button.NUIGlyph:NCSetPoint('CENTER', button.expandedIcon, 'CENTER', 0, 0)

    -- Flashes on a section opened from a link or the search
    local glow = _G[button:GetName() .. 'Glow']
    glow:NCStripTextures('ClearHide')
    local flash = glow:CreateTexture(nil, 'OVERLAY')
    flash:SetAllPoints(button)
    Skinning:HandleAccentFill(flash, Skinning.SELECTED_FILL_ALPHA)

    header.descriptionBG:NCStripTextures('ClearHide')
    header.descriptionBGBottom:NCStripTextures('ClearHide')
    OutlineBody(header.description)

    -- XML binds Blizzard's painting to both, past any hook on the global
    local function Repaint()
        PaintHeader(header)
    end
    button:HookScript('OnShow', Repaint)
    button:HookScript('OnClick', Repaint)
end

---@param html SimpleHTML
local function PaintHTML(html)
    if not html.NUISkinned then
        html.NUISkinned = true
        html:SetFontObject('P', Skinning:GetOutlineFont(_G.GameFontBlack))
    end
    html:SetTextColor('P', HIGHLIGHT_FONT_COLOR:GetRGB())
end

---@param description Frame & { Text: SimpleHTML }
local function PaintDescription(description)
    PaintHTML(description.Text)

    ---@type { Bullets: NUIJournalDescription[]? }
    local owner = description:GetParent()
    if not owner.Bullets then return end

    for _, bullet in ipairs(owner.Bullets) do
        PaintHTML(bullet.Text)
    end
end

---@param S SkinningModule
---@param encounter EncounterJournalEncounterFrame
local function SkinSections(S, encounter)
    local info = encounter.info
    -- Blizzard fits every section and text to its page's width
    for _, scroll in ipairs({ info.detailsScroll, info.overviewScroll }) do
        S:HandleTrimScrollBar(scroll.ScrollBar)
        scroll:NCSetWidth(SECTION_SCROLL_WIDTH)
        scroll.child:NCSetWidth(SECTION_PAGE_WIDTH)
    end
    OutlineBody(info.detailsScroll.child.description)

    local overview = info.overviewScroll.child
    OutlineBody(overview.loreDescription)
    PaintHTML(overview.overviewDescription.Text)

    -- Wider than the page, so its left end was cut off
    local bar, lore = overview.header, overview.loreDescription
    bar:NCStripTextures('ClearHide')
    bar:NCSetSize(SECTION_PAGE_WIDTH, OVERVIEW_HEADER_HEIGHT)
    bar:ClearAllPoints()
    bar:NCSetPoint('TOPLEFT', lore, 'BOTTOMLEFT', -OVERVIEW_TEXT_INSET, -OVERVIEW_HEADER_GAP)
    S:CreatePlate(overview, bar)

    local title = _G.EncounterJournalEncounterFrameInfoOverviewScrollFrameScrollChildTitle
    PaintTitle(title)
    title:ClearAllPoints()
    title:NCSetPoint('LEFT', bar, 'LEFT', 8, 0)

    local description = overview.overviewDescription
    description:ClearAllPoints()
    description:NCSetPoint('TOPLEFT', bar, 'BOTTOMLEFT', OVERVIEW_TEXT_INSET, -OVERVIEW_HEADER_GAP)

    hooksecurefunc('EncounterJournal_SetBullets', PaintDescription)

    -- Sections are made as a boss needs them and used again for the next
    local function SkinHeaders()
        ---@type NUIJournalHeader[][]
        local lists = { encounter.usedHeaders, encounter.overviewFrame.overviews }
        for _, headers in ipairs(lists) do
            for _, header in ipairs(headers) do
                SkinHeader(header)
                PaintHeader(header)
            end
        end
    end
    hooksecurefunc('EncounterJournal_ToggleHeaders', SkinHeaders)
    SkinHeaders()
end

-- Loot --

local FILTER_PANEL_LEFT_INSET = 14
local FILTER_PANEL_RIGHT_INSET = 15
-- The first loot row overlaps the filter's bottom by 7
local FILTER_PANEL_BOTTOM_INSET = 8

local SLOT_DROPDOWN_WIDTH = 95
local DIFFICULTY_DROPDOWN_WIDTH = 115
local CLASS_DROPDOWN_WIDTH = PAGE_ROW_WIDTH - SLOT_DROPDOWN_WIDTH - DIFFICULTY_DROPDOWN_WIDTH - 2 * CONTROL_GAP

-- The row's 45 less our border around the icon and the panel's inset
local LOOT_ICON_SIZE = 41

---@class NUIJournalLoot : Button
---@field icon Texture
---@field bossTexture Texture? Only on items, not on the dividers between them
---@field bosslessTexture Texture
---@field name FontString
---@field armorType FontString
---@field slot FontString
---@field boss FontString
---@field IconBorder Texture
---@field IconOverlay Texture
---@field link string?
---@field Init function

-- Housing decor gets a wooden frame, drawn just inside our border
---@param row NUIJournalLoot
local function PaintLoot(row)
    local isDecor = row.link and IsDecorItem(row.link)
    row.IconOverlay:SetAlpha(isDecor and 0 or 1)
end

---@param row NUIJournalLoot
local function SkinLoot(row)
    if row.NUISkinned or not row.bossTexture then return end
    row.NUISkinned = true

    row.bossTexture:NCStripTextures('ClearHide')
    row.bosslessTexture:NCStripTextures('ClearHide')
    Skinning:CreateRowPanel(row)
    row.icon:NCSetSize(LOOT_ICON_SIZE, LOOT_ICON_SIZE)
    Skinning:HandleIcon(row.icon, true)
    Skinning:HandleIconBorder(row.IconBorder, row.icon.NUIBackdrop)

    row.name:NCSetWidth(row.name:GetWidth() + PAGE_ROW_EXTRA_WIDTH)
    local x, y = Skinning:GetPointOffset(row.armorType, 'BOTTOMRIGHT')
    row.armorType:NCSetPoint('BOTTOMRIGHT', row.name, 'TOPLEFT', x + PAGE_ROW_EXTRA_WIDTH, y)

    OutlineBody(row.armorType)
    OutlineBody(row.slot)
    OutlineBody(row.boss)

    hooksecurefunc(row, 'Init', PaintLoot)
    PaintLoot(row)
end

---@param S SkinningModule
---@param info EncounterJournalEncounterFrameInfo
local function SkinLootPage(S, info)
    local loot = info.LootContainer
    loot:NCSetWidth(loot:GetWidth() + PAGE_ROW_EXTRA_WIDTH)
    loot.classClearFilter:NCSetWidth(loot.classClearFilter:GetWidth() + PAGE_ROW_EXTRA_WIDTH)

    S:HandleDropdownButton(loot.filter)
    S:HandleDropdownButton(loot.slotFilter)
    S:HandleDropdownButton(info.difficulty)

    -- One row from the loot's left line to its right one, the last also over the other pages
    S:PlaceControl(loot.filter, 'BOTTOMLEFT', loot, 'TOPLEFT', 0, CONTROL_GAP, CLASS_DROPDOWN_WIDTH)
    S:PlaceControl(loot.slotFilter, 'LEFT', loot.filter, 'RIGHT', CONTROL_GAP, 0, SLOT_DROPDOWN_WIDTH)
    S:PlaceControl(info.difficulty, 'BOTTOMRIGHT', loot, 'TOPLEFT', PAGE_ROW_WIDTH, CONTROL_GAP, DIFFICULTY_DROPDOWN_WIDTH)
    S:HandleTrimScrollBar(loot.ScrollBar)
    S:HookScrollBoxChildren(loot.ScrollBox, SkinLoot)

    -- Names the class the loot is filtered by, with a button to clear it
    local filter = loot.classClearFilter
    filter:NCStripTextures('ClearHide')
    local backdrop = S:CreatePanelBackdrop(filter, nil, nil, true)
    ---@cast backdrop -nil
    backdrop:ClearAllPoints()
    backdrop:NCSetPoint('TOPLEFT', filter, 'TOPLEFT', FILTER_PANEL_LEFT_INSET, 0)
    backdrop:NCSetPoint('BOTTOMRIGHT', filter, 'BOTTOMRIGHT', -FILTER_PANEL_RIGHT_INSET, FILTER_PANEL_BOTTOM_INSET)

    filter.text:ClearAllPoints()
    filter.text:NCSetPoint('LEFT', backdrop, 'LEFT', 8, 0)
    local clear = _G.EncounterJournalEncounterFrameInfoClassFilterClearFrameExitButton
    clear:ClearAllPoints()
    clear:NCSetPoint('RIGHT', backdrop, 'RIGHT', -2, 0)

    -- Without a filter Blizzard starts the rows 1 further in
    hooksecurefunc('EncounterJournal_UpdateFilterString', function()
        if not filter:IsShown() then
            loot.ScrollBox:NCSetPoint('TOPLEFT', loot, 'TOPLEFT', -1, 0)
        end
    end)
end

-- Boss page --

local INSTANCE_BUTTON_SIZE = 36
local INSTANCE_ICON_SIZE = INSTANCE_BUTTON_SIZE - 2 * Skinning.ICON_BORDER

---@param S SkinningModule
---@param info EncounterJournalEncounterFrameInfo
local function SkinPageHeader(S, info)
    PaintTitle(info.encounterTitle)
    PaintTitle(info.instanceTitle)

    local button = info.instanceButton
    ClearMask(button.icon)
    SkinPortrait(button, button.icon)

    -- In line with the boss rows, its bottom level with the dropdowns
    button:NCSetSize(INSTANCE_BUTTON_SIZE, INSTANCE_BUTTON_SIZE)
    button.icon:NCSetSize(INSTANCE_ICON_SIZE, INSTANCE_ICON_SIZE)
    button:ClearAllPoints()
    button:NCSetPoint('BOTTOMLEFT', info.BossesScrollBox, 'TOPLEFT', S.PANEL_BORDER_INSET, CONTROL_GAP)
    info.difficultyIcon:ClearAllPoints()
    info.difficultyIcon:NCSetPoint('LEFT', button, 'RIGHT', CONTROL_GAP, 0)

    -- Centered on the dropdowns
    local titleY = CONTROL_GAP + S.CONTROL_HEIGHT / 2
    info.encounterTitle:ClearAllPoints()
    info.encounterTitle:NCSetPoint('LEFT', info.LootContainer, 'TOPLEFT', 2, titleY)

    local function PaintInstance()
        ClearMask(button.icon)
        if not info.difficultyIcon:IsShown() then
            info.instanceTitle:ClearAllPoints()
            info.instanceTitle:NCSetPoint('LEFT', button, 'RIGHT', CONTROL_GAP, 0)
        end
    end
    hooksecurefunc('EncounterJournal_DisplayInstance', PaintInstance)
    PaintInstance()
end

---@param S SkinningModule
---@param frame EncounterJournal
local function SkinBossPage(S, frame)
    local encounter = frame.encounter
    local info = encounter.info

    -- Hidden by alpha, as the pages show the shadows again
    _G.EncounterJournalEncounterFrameInfoBG:NCStripTextures('ClearHide')
    info.leftShadow:NCStripTextures('ClearHide')
    info.rightShadow:NCStripTextures('ClearHide')
    SkinPageHeader(S, info)

    S:HandleTrimScrollBar(info.BossesScrollBar)
    S:HookScrollBoxChildren(info.BossesScrollBox, SkinBoss)

    SkinSideTabs(S, frame, info)
    SkinSections(S, encounter)
    SkinLootPage(S, info)

    -- The paper frame and the shadow under the name share a layer
    info.model:NCStripTextures('Layer', 'OVERLAY')
    S:HandleIcon(info.model.dungeonBG, true, true)

    local function SkinCreatures()
        for _, button in ipairs(info.creatureButtons) do
            SkinPortrait(button, button.creature)
        end
    end
    hooksecurefunc('EncounterJournal_GetCreatureButton', SkinCreatures)
    SkinCreatures()
end

-- Traveler's Log --

local LOG_ROW_PANEL_INSET = 2
-- The one opened from the objective tracker or a link
local LOG_SELECTED_ATLAS = 'activities-incomplete-active'

---@class NUILogFilter : Button
---@field Label FontString
---@field Texture Texture
---@field UpdateStateInternal function

---@class NUILogRow : Button
---@field NormalTexture Texture
---@field HighlightTexture Texture
---@field HeaderCollapseIndicator Texture? Rows that hold others only
---@field RibbonStacked Texture?
---@field TextContainer Frame & { NameText: FontString, ConditionsText: FontString }
---@field NUIBackdrop Frame & SkinnedBackdropMixin
---@field GetData fun(self: NUILogRow): { completed: boolean? }?
---@field GetElementData fun(self: NUILogRow): { IsCollapsed: fun(self): boolean }
---@field UpdateButtonState function

---@param row NUILogFilter
local function SkinLogFilter(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    row.Texture:NCStripTextures('ClearHide')
    Skinning:AddHighlight(row)

    -- Blizzard turns the selected one's gold label white
    local selection = row:CreateTexture()
    Skinning:HandleSelectedRow(selection, row)
    selection:SetShown(row.Label:GetFontObject() == _G.GameFontHighlight)
    hooksecurefunc(row, 'UpdateStateInternal', function(_, selected) selection:SetShown(selected == true) end)
end

---@param row NUILogRow
local function PaintLogRow(row)
    local data = row:GetData()
    if not data then return end

    -- An unfinished row sinks into the window, as in the achievements
    local completed = data.completed == true
    row.NUIBackdrop:NUISetWidget(completed)
    if completed then
        PaintBody(row.TextContainer.NameText)
        PaintBody(row.TextContainer.ConditionsText)
    end

    if row.HeaderCollapseIndicator then
        Skinning:SetPlusMinusGlyph(row.HeaderCollapseIndicator, row:GetElementData():IsCollapsed())
    end
end

---@param row NUILogRow
local function SkinLogRow(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    local atlas = row.NormalTexture:GetAtlas()
    row.NormalTexture:NCStripTextures('ClearHide')
    row.HighlightTexture:NCStripTextures('ClearHide')

    local backdrop = Skinning:CreateRowPanel(row)
    backdrop:ClearAllPoints()
    backdrop:NCSetPoint('TOPLEFT', row, 'TOPLEFT', 0, -LOG_ROW_PANEL_INSET)
    backdrop:NCSetPoint('BOTTOMRIGHT', row, 'BOTTOMRIGHT', 0, LOG_ROW_PANEL_INSET)
    row.NUIHighlight:NCSetInside(backdrop, Skinning.HIGHLIGHT_INSET, Skinning.HIGHLIGHT_INSET)

    if row.HeaderCollapseIndicator then
        row.HeaderCollapseIndicator:ClearAllPoints()
        row.HeaderCollapseIndicator:NCSetPoint('RIGHT', row.RibbonStacked, 'LEFT', 0, 0)
    end

    local selection = row:CreateTexture()
    Skinning:HandleSelectedRow(selection, backdrop)
    selection:SetShown(atlas ~= nil and strlower(atlas) == LOG_SELECTED_ATLAS)
    hooksecurefunc(row, 'SetNormalAtlas', function(_, newAtlas) selection:SetShown(newAtlas == LOG_SELECTED_ATLAS) end)

    hooksecurefunc(row, 'UpdateButtonState', PaintLogRow)
    PaintLogRow(row)
end

---@param S SkinningModule
---@param log MonthlyActivitiesFrameTemplate
local function SkinTravelersLog(S, log)
    log:NCStripTextures('ClearHide')
    log.ThemeContainer:NCStripTextures('ClearHide')
    log.HelpButton:NCBanish()

    local progress = log.ThresholdContainer
    progress:NCStripTextures('ClearHide')
    for _, bar in ipairs({ progress.ThresholdBar, progress.BonusThresholdBar }) do
        S:HandleStatusBar(bar)
        S:ResetBarFill(bar)
    end

    -- The bonus bar lies under the other one, so both share one background below them
    local bonusBackdrop = S:CreateStatusBarBackdrop(progress.BonusThresholdBar)
    S:CreateStatusBarBackdrop(progress.ThresholdBar):Hide()
    bonusBackdrop:SetParent(progress)
    bonusBackdrop:SetFrameLevel(progress.BonusThresholdBar:GetFrameLevel() - 1)

    local filters = log.FilterList
    filters:NCStripTextures('ClearHide')
    S:CreatePanelBackdrop(filters)
    S:HandleTrimScrollBar(filters.ScrollBar)
    S:HookScrollBoxChildren(filters.ScrollBox, SkinLogFilter)

    S:HandleTrimScrollBar(log.ScrollBar)
    S:HookScrollBoxChildren(log.ScrollBox, SkinLogRow)
end

-- Journeys --

-- Blizzard's check boxes pad their art inside the button
local CHECK_INSET = 4

---@class NUIJourneyCard : Button
---@field WatchedFactionToggleFrame (Frame & { WatchFactionCheckbox: CheckButton })? Renown cards only

---@param S SkinningModule
---@param journeys JourneysFrameTemplate
local function SkinJourneys(S, journeys)
    journeys.BorderFrame:NCStripTextures('Keyed', 'ClearHide')
    S:HandleTrimScrollBar(journeys.ScrollBar)

    -- The cards are painted per faction, so only their check box is ours
    S:HookScrollBoxChildren(journeys.JourneysList, function(card)
        ---@cast card NUIJourneyCard
        if card.WatchedFactionToggleFrame then
            S:HandleCheckBox(card.WatchedFactionToggleFrame.WatchFactionCheckbox, CHECK_INSET)
        end
    end)

    S:HandleButton(journeys.JourneyProgress.OverviewBtn)
    S:HandleButton(journeys.JourneyProgress.LevelSkipButton)
    S:HandleButton(journeys.JourneyOverview.OverviewBtn)
end

-- Suggested content --

-- Around the icon that hangs out of the smaller cards
local SUGGESTION_PANEL_LEFT_OFFSET = -18
local SUGGESTION_PANEL_TOP_OFFSET = 6
-- Level with the smaller cards
local SUGGESTION_LARGE_PANEL_TOP_OFFSET = 2

---@class NUISuggestion : Frame
---@field bg Texture
---@field icon Texture
---@field iconRing Texture
---@field centerDisplay NUISuggestionDisplay
---@field button Button? The large one's, the others keep theirs in centerDisplay
---@field reward NUISuggestionReward

---@class NUISuggestionDisplay : Frame
---@field title Frame & { text: FontString }
---@field description Frame & { text: FontString }
---@field button Button?

---@class NUISuggestionReward : Frame
---@field icon Texture
---@field iconRing Texture
---@field iconRingHighlight Texture
---@field text FontString? The large one's

-- Blizzard sets the fonts again on every refresh too
---@param suggestion NUISuggestion
local function PaintSuggestion(suggestion)
    local icon = suggestion.icon
    ClearMask(icon)
    icon.NUIBackdrop:SetShown(icon:IsShown())

    PaintTitle(suggestion.centerDisplay.title.text)
    PaintBody(suggestion.centerDisplay.description.text)
end

---@param suggestion NUISuggestion
local function PaintReward(suggestion)
    ClearMask(suggestion.reward.icon)
end

---@param S SkinningModule
---@param suggestion NUISuggestion
local function SkinSuggestion(S, suggestion)
    suggestion.bg:NCStripTextures('ClearHide')
    suggestion.iconRing:NCStripTextures('ClearHide')
    local backdrop = S:CreatePanelBackdrop(suggestion, nil, nil, true)
    ---@cast backdrop -nil
    backdrop:ClearAllPoints()
    if suggestion.button then
        backdrop:NCSetPoint('TOPLEFT', suggestion, 'TOPLEFT', 0, SUGGESTION_LARGE_PANEL_TOP_OFFSET)
    else
        backdrop:NCSetPoint('TOPLEFT', suggestion, 'TOPLEFT', SUGGESTION_PANEL_LEFT_OFFSET, SUGGESTION_PANEL_TOP_OFFSET)
    end
    backdrop:NCSetPoint('BOTTOMRIGHT', suggestion, 'BOTTOMRIGHT', 0, 0)

    ClearMask(suggestion.icon)
    S:HandleIcon(suggestion.icon, true)
    PaintSuggestion(suggestion)

    local reward = suggestion.reward
    PaintReward(suggestion)
    S:HandleIcon(reward.icon, true)
    reward.iconRing:NCStripTextures('ClearHide')
    reward.iconRingHighlight:NCStripTextures('ClearHide')
    S:AddHighlight(reward, reward.icon)
    if reward.text then
        PaintBody(reward.text)
    end

    S:HandleButton(suggestion.button or suggestion.centerDisplay.button)
end

---@param S SkinningModule
---@param frame EncounterJournalSuggestFrame
local function SkinSuggestions(S, frame)
    local large = frame.Suggestion1
    S:HandleNextPrevButton(large.prevButton, 'left')
    S:HandleNextPrevButton(large.nextButton, 'right')

    ---@type NUISuggestion[]
    local suggestions = { large, frame.Suggestion2, frame.Suggestion3 }
    for _, suggestion in ipairs(suggestions) do
        SkinSuggestion(S, suggestion)
    end
    hooksecurefunc('EJSuggestFrame_RefreshDisplay', function()
        for _, suggestion in ipairs(suggestions) do
            PaintSuggestion(suggestion)
        end
    end)
    hooksecurefunc('EJSuggestFrame_UpdateRewards', PaintReward)
end

-- Item sets --

---@class NUIItemSetRow : Button
---@field Background Texture
---@field ItemLevel FontString
---@field ItemButtons NUIItemSetButton[]
---@field Init function

---@class NUIItemSetButton : Button
---@field Icon Texture
---@field Border Texture
---@field itemID number?

---@param button NUIItemSetButton
local function PaintSetItem(button)
    if not button.NUISkinned then
        button.NUISkinned = true

        -- Its atlas is set again for the quality on every fill
        button.Border:NCStripTextures('ClearHide')
        Skinning:HandleIcon(button.Icon, true)
        Skinning:AddHighlight(button, button.Icon)
    end
    if not button.itemID then return end

    -- Blizzard's own guess until the item is loaded
    Skinning:SetIconQuality(button.Icon, GetItemQualityByID(button.itemID) or ItemQuality.Epic)
end

---@param row NUIItemSetRow
local function PaintSetRow(row)
    for _, button in ipairs(row.ItemButtons) do
        PaintSetItem(button)
    end
end

---@param row NUIItemSetRow
local function SkinSetRow(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    row.Background:NCStripTextures('ClearHide')
    Skinning:CreatePanelBackdrop(row, nil, nil, true)
    PaintBody(row.ItemLevel)

    hooksecurefunc(row, 'Init', PaintSetRow)
    PaintSetRow(row)
end

---@param S SkinningModule
---@param frame EncounterJournal
local function SkinItemSets(S, frame)
    frame.LootJournalItems:NCStripTextures('ClearHide')
    local sets = frame.LootJournalItems.ItemSetsFrame
    S:HandleDropdownButton(sets.ClassDropdown)
    S:HandleTrimScrollBar(sets.ScrollBar)
    S:HookScrollBoxChildren(sets.ScrollBox, SkinSetRow)
    -- Reached only as an item loads late, the rows kept the function from before our hook
    hooksecurefunc(sets, 'ConfigureItemButton', function(_, button) PaintSetItem(button) end)

    -- The Shadowlands legendary powers, their round art stays
    local powers = frame.LootJournal
    powers:NCStripTextures('ClearHide')
    S:HandleDropdownButton(powers.ClassDropdown)
    S:HandleDropdownButton(powers.RuneforgePowerDropdown)
    S:HandleTrimScrollBar(powers.ScrollBar)
end

-- Reward tooltip --

---@param S SkinningModule
local function SkinTooltip(S)
    local tooltip = _G.EncounterJournalTooltip
    tooltip.NineSlice:NCStripTextures()
    S:CreatePanelBackdrop(tooltip)

    for _, item in ipairs({ tooltip.Item1, tooltip.Item2 }) do
        S:HandleIcon(item.icon, true)
        S:HandleIconBorder(item.IconBorder, item.icon.NUIBackdrop)
    end
end

Skinning:RegisterSkin('Blizzard_EncounterJournal', 'EncounterJournal', function(S)
    local frame = _G.EncounterJournal
    SkinWindow(S, frame)
    SkinSearch(S, frame)
    SkinInstanceList(S, frame.instanceSelect)
    SkinInstancePage(S, frame.encounter.instance)
    SkinBossPage(S, frame)
    SkinTravelersLog(S, frame.MonthlyActivitiesFrame)
    SkinJourneys(S, frame.JourneysFrame)
    SkinSuggestions(S, frame.suggestFrame)
    SkinItemSets(S, frame)
    S:HandleButton(frame.TutorialsFrame.Contents.StartButton)
    SkinTooltip(S)
end)
