---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')
local HIGHLIGHT_INSET = Skinning.HIGHLIGHT_INSET
local FINISHED_COLOR = Skinning.FINISHED_COLOR
local CHECK_SIZE = Skinning.ROW_CHECK_SIZE
---@class BlizzardMessagesModule
local BlizzardMessages = NRSKNUI:GetModule('BlizzardMessages')

local hooksecurefunc = hooksecurefunc
local ipairs = ipairs

local HIGHLIGHT_FONT_COLOR = HIGHLIGHT_FONT_COLOR

---@param frame Frame
local function StripNineSlice(frame)
    ---@cast frame Frame & { NineSlice: Frame? }
    if frame.NineSlice then
        frame.NineSlice:NCStripTextures()
    end
end

-- A page's own background and the gold border on an unnamed child
---@param page Frame
local function StripPage(page)
    page:NCStripTextures('ClearHide')
    for _, child in ipairs({ page:GetChildren() }) do
        StripNineSlice(child)
    end
end

-- Blizzard shows and hides this frame on hover, so our highlight can't wait for the mouse
---@param frame Frame
---@param anchor Frame
local function SkinHoverFrame(frame, anchor)
    frame:NCStripTextures('ClearHide')
    Skinning:AddHighlight(frame)

    local highlight = frame.NUIHighlight
    highlight:SetDrawLayer('OVERLAY')
    highlight:NCSetInside(anchor, HIGHLIGHT_INSET, HIGHLIGHT_INSET)
end

-- Blizzard gives these texts a shadow of their own, past the font's and so past Hide Shadows
---@param text FontString
---@param color ColorMixin? For text it makes black for its parchment
local function PaintText(text, color)
    local font = text:GetFontObject()
    text:SetShadowColor(font:GetShadowColor())
    text:SetShadowOffset(font:GetShadowOffset())
    if color then
        text:SetTextColor(color:GetRGB())
    end
end

-- Achievement rows --

-- Rows on the summary overlap by 3, this keeps their borders apart
local ROW_PANEL_INSET = 2
local ACCOUNT_ATLAS = 'warbands-icon'
local ACCOUNT_EARNED_ATLAS = 'warband-completed-icon'
-- The middle of the title, on every row size
local TITLE_Y_OFFSET = -14
-- Right of the icon, which the summary and comparing draw smaller
local ACCOUNT_X_OFFSET = 70
local ACCOUNT_SMALL_X_OFFSET = 52
-- Left of the shield
local PLUS_MINUS_X_OFFSET = -76

---@class NUIAchievementRow : Button
---@field Background Texture
---@field BottomTsunami1 Texture?
---@field TopTsunami1 Texture?
---@field TitleBar Texture
---@field PlusMinus Texture?
---@field Check Texture?
---@field Description FontString?
---@field Highlight Frame?
---@field Tracked CheckButton?
---@field Icon NUIAchievementIcon
---@field accountWide boolean?
---@field saturatedStyle string? Only set on an earned achievement
---@field NUIBackdrop Frame & PublicBackdropMixin & SkinnedBackdropMixin
---@field NUIAccountMark Texture? The other player's half of a comparison has none
---@field collapsed boolean?
---@field Init function?

---@class NUIAchievementIcon : Frame
---@field bling Texture
---@field frame Texture
---@field texture Texture

-- What Blizzard sets again as it fills a row
---@param row NUIAchievementRow
local function PaintRow(row)
    -- Not banished, as the row's title hangs off it
    row.TitleBar:SetAlpha(0)

    -- An unearned row sinks into the window, dark and without the glow
    local earned = row.saturatedStyle ~= nil
    row.NUIBackdrop:NUISetWidget(earned)

    local mark = row.NUIAccountMark
    if mark then
        mark:SetShown(row.accountWide == true)
        mark:SetAtlas(earned and ACCOUNT_EARNED_ATLAS or ACCOUNT_ATLAS, false)
    end

    if row.Description then
        PaintText(row.Description, HIGHLIGHT_FONT_COLOR)
    end
    if row.PlusMinus then
        Skinning:SetPlusMinusGlyph(row.PlusMinus, row.collapsed == true)
    end
end

---@param row NUIAchievementRow
local function SkinRow(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    -- Blizzard sets their alpha again on every fill
    if row.BottomTsunami1 then
        row.BottomTsunami1:NCBanish()
        row.TopTsunami1:NCBanish()
    end

    if row.PlusMinus then
        row.PlusMinus.ncNoStrip = true
        row.Check.ncNoStrip = true
        Skinning:HandleCheckMark(row.Check, CHECK_SIZE)

        row.PlusMinus:ClearAllPoints()
        row.PlusMinus:NCSetPoint('RIGHT', row, 'TOPRIGHT', PLUS_MINUS_X_OFFSET, TITLE_Y_OFFSET)
    end
    row:NCStripTextures('ClearHide')
    StripNineSlice(row)

    local backdrop = Skinning:CreatePanelBackdrop(row, nil, nil, true)
    ---@cast backdrop -nil
    backdrop:ClearAllPoints()
    backdrop:NCSetPoint('TOPLEFT', row, 'TOPLEFT', 0, -ROW_PANEL_INSET)
    backdrop:NCSetPoint('BOTTOMRIGHT', row, 'BOTTOMRIGHT', 0, ROW_PANEL_INSET)

    -- Dimming an unearned icon also sets its frame's alpha back
    local icon = row.Icon
    icon.frame:NCBanish()
    icon.bling:NCBanish()
    Skinning:HandleIcon(icon.texture, true)

    -- Marks account-wide achievements, which Blizzard's blue title bar did
    if row.Description then
        local mark = row:CreateTexture(nil, 'OVERLAY')
        -- Gives the mark its size, as the earned atlas is bigger
        mark:SetAtlas(ACCOUNT_ATLAS, true)
        mark:NCSetPoint('LEFT', row, 'TOPLEFT', row.PlusMinus and ACCOUNT_X_OFFSET or ACCOUNT_SMALL_X_OFFSET, TITLE_Y_OFFSET)
        row.NUIAccountMark = mark
    end

    if row.Highlight then
        SkinHoverFrame(row.Highlight, backdrop)
    end
    if row.Tracked then
        Skinning:HandleCheckBox(row.Tracked, 1)
    end
end

---@param row NUIAchievementRow
local function SkinListRow(row)
    if row.NUISkinned then return end

    SkinRow(row)
    hooksecurefunc(row, 'Init', PaintRow)
    PaintRow(row)
end

-- Expanded rows --

---@class NUIAchievementObjectives : Frame
---@field criterias NUIAchievementCriteria[]
---@field progressBars StatusBar[]
---@field metas NUIAchievementMeta[]
---@field miniAchivements NUIMiniAchievement[] Blizzard's spelling

---@class NUIAchievementCriteria : Frame
---@field Check Texture
---@field Name FontString

---@class NUIAchievementMeta : Button
---@field Check Texture
---@field Border Texture
---@field Icon Texture
---@field Label FontString

---@class NUIMiniAchievement : Frame
---@field Border Texture
---@field Icon Texture

---@param meta NUIAchievementMeta
local function SkinMeta(meta)
    if meta.NUISkinned then return end
    meta.NUISkinned = true

    -- Blizzard colors it again on every fill, alpha included
    meta.Border:NCBanish()
    Skinning:HandleIcon(meta.Icon, true)
    Skinning:HandleCheckMark(meta.Check, CHECK_SIZE, FINISHED_COLOR)
    meta:SetHighlightTexture(NRSKNUI.ClearTexture)
    Skinning:AddHighlight(meta)
end

-- One pooled frame shared by every row, filled again as one expands
---@param objectives NUIAchievementObjectives
local function SkinCriteria(objectives)
    for _, bar in ipairs(objectives.progressBars) do
        Skinning:HandleStatusBar(bar)
    end

    for _, meta in ipairs(objectives.metas) do
        SkinMeta(meta)
        PaintText(meta.Label, meta.Check:IsShown() and FINISHED_COLOR or nil)
    end

    for _, criteria in ipairs(objectives.criterias) do
        Skinning:HandleCheckMark(criteria.Check, CHECK_SIZE, FINISHED_COLOR)
        PaintText(criteria.Name, criteria.Check:IsShown() and FINISHED_COLOR or nil)
    end
end

-- The earlier steps of an achievement series
---@param objectives NUIAchievementObjectives
local function SkinSeries(objectives)
    for _, step in ipairs(objectives.miniAchivements) do
        step.Border:NCStripTextures('ClearHide')
        Skinning:HandleIcon(step.Icon, true)
    end
end

-- Window --

local WINDOW_ICON = 'Interface\\Icons\\Achievement_Quests_Completed_06'
local POINTS_SHIELD_GAP = 3

---@param S SkinningModule
---@param frame AchievementFrame
local function SkinWindow(S, frame)
    -- Blizzard sets their color again for guild achievements, alpha included
    _G.AchievementFrameGuildEmblemLeft:NCBanish()
    _G.AchievementFrameGuildEmblemRight:NCBanish()
    frame:NCStripTextures('ClearHide')

    local header = S:CreatePortraitHeader(frame, S.PortraitTabSize.Small, WINDOW_ICON)
    ---@cast header -nil
    local close = _G.AchievementFrameCloseButton
    close:NCSetSize(header:GetHeight(), header:GetHeight())
    S:HandleCloseButton(close, header, 0, 0)

    -- Blizzard lowers it under our bar while comparing
    local headerLevel = header:GetFrameLevel()
    close:HookScript('OnShow', function() close:SetFrameLevel(header:GetFrameLevel() + 2) end)
    close:SetFrameLevel(headerLevel + 2)

    -- The point total in place of a title
    local banner = frame.Header
    local points = banner.Points
    local shield = banner.Shield
    shield.ncNoStrip = true
    banner:NCStripTextures('ClearHide')
    banner.Title:SetAlpha(0)
    banner:ClearAllPoints()
    banner:SetAllPoints(header)
    banner:SetFrameLevel(headerLevel + 1)
    points:ClearAllPoints()
    points:NCSetPoint('CENTER', banner, 'CENTER', -(shield:GetWidth() + POINTS_SHIELD_GAP) / 2, 0)
    shield:ClearAllPoints()
    shield:NCSetPoint('LEFT', points, 'RIGHT', POINTS_SHIELD_GAP, -1)

    -- The tabs are chained again for both sets, comparing hides the guild tab
    S:HandleTabRow('AchievementFrameTab', frame, nil, 'AchievementFrame_SetTabs')
    hooksecurefunc('AchievementFrame_SetComparisonTabs', function() S:ChainTabs('AchievementFrameTab', frame, true) end)

    -- Blizzard moves the text of every tab on a click
    ---@type (Button & { NUIUpdateSkinColors: fun(self: Button) })[]
    local tabs = { frame.Tab1, frame.Tab2, frame.Tab3 }
    hooksecurefunc('AchievementFrame_UpdateTabs', function()
        for _, tab in ipairs(tabs) do
            tab:NUIUpdateSkinColors()
        end
    end)
end

-- Search and filter --

-- From the bottom of Blizzard's corner art to the last match
local PREVIEW_CORNER_Y_OFFSET = 4

---@param S SkinningModule
---@param frame AchievementFrame
local function SkinSearch(S, frame)
    local details = frame.HeaderDetails
    local searchBox = details.Filters.SearchBox
    details:NCStripTextures()
    S:HandleButton(details.Back)
    S:HandleFilterDropdown(details.Filters.FilterDropdown)
    S:HandleEditBox(searchBox)
    S:HandleStatusBar(searchBox.SearchProgressBar)

    local preview = searchBox.SearchPreviewContainer
    S:HandleMatchList(
        preview,
        preview.BotRightCorner,
        PREVIEW_CORNER_Y_OFFSET,
        preview.searchPreviews,
        preview.ShowAllSearchResults
    )

    local results = frame.SearchResults
    S:HandleDialog(results)
    S:HandleCloseButton(results.CloseButton, results)
    S:HandleTrimScrollBar(results.ScrollBar)
    S:HookScrollBoxChildren(results.ScrollBox, function(row)
        ---@cast row NUISearchMatch
        S:HandleMatchRow(row)
    end)
end

-- Categories --

-- Clear of our portrait tab, which the list would draw over
local CATEGORY_LIST_TOP_OFFSET = -24
local CATEGORY_ROW_RIGHT_OFFSET = -5

---@class NUIAchievementCategory : Frame
---@field Button NUIAchievementCategoryButton
---@field GetElementData fun(self: NUIAchievementCategory): { selected: boolean? }
---@field UpdateSelectionState fun(self: NUIAchievementCategory, selected: boolean?)

---@class NUIAchievementCategoryButton : Button
---@field Background Texture
---@field Label FontString

---@param row NUIAchievementCategory
local function SkinCategory(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    local button = row.Button
    button.Background:NCStripTextures('ClearHide')
    button:SetHighlightTexture(NRSKNUI.ClearTexture)
    button.Label:SetJustifyV('MIDDLE')

    -- Blizzard centers the narrower subcategories, this turns that into an indent
    button:ClearAllPoints()
    button:NCSetPoint('TOPRIGHT', row, 'TOPRIGHT', CATEGORY_ROW_RIGHT_OFFSET, 0)

    local backdrop = Skinning:CreatePanelBackdrop(button, nil, nil, true)
    ---@cast backdrop -nil
    Skinning:AddHighlight(button)

    local selection = button:CreateTexture()
    Skinning:HandleSelectedRow(selection, backdrop)
    selection:SetShown(row:GetElementData().selected == true)
    hooksecurefunc(row, 'UpdateSelectionState', function(_, selected) selection:SetShown(selected == true) end)
end

---@param S SkinningModule
---@param categories Frame
local function SkinCategories(S, categories)
    ---@cast categories Frame & { ScrollBox: ScrollBox, ScrollBar: NUIScrollBar }
    StripNineSlice(categories)

    local scrollBox = categories.ScrollBox
    local scrollBar = categories.ScrollBar
    scrollBox:NCSetPoint('TOPLEFT', categories, 'TOPLEFT', 0, CATEGORY_LIST_TOP_OFFSET)
    scrollBar:NCSetPoint('TOPLEFT', categories, 'TOPRIGHT', 6, CATEGORY_LIST_TOP_OFFSET)
    S:HandleTrimScrollBar(scrollBar)
    S:HookScrollBoxChildren(scrollBox, SkinCategory)
end

-- Summary --

-- White, as gold text in the accent is lost on a bar's accent fill
---@param bar StatusBar
---@param label FontString
local function SkinCategoryBar(bar, label)
    Skinning:HandleStatusBar(bar)
    BlizzardMessages:SetOwnTextColor(label, HIGHLIGHT_FONT_COLOR:GetRGB())
end

-- Where Blizzard's rows and bars under the headers start and end
local SUMMARY_HEADER_INSET = 18

---@param S SkinningModule
local function SkinSummary(S)
    StripPage(_G.AchievementFrameSummary)

    for _, texture in ipairs({
        _G.AchievementFrameSummaryAchievementsHeaderHeader,
        _G.AchievementFrameSummaryCategoriesHeaderTexture,
    }) do
        local header = texture:GetParent()
        texture:NCStripTextures('ClearHide')
        texture:ClearAllPoints()
        texture:NCSetPoint('TOPLEFT', header, 'TOPLEFT', SUMMARY_HEADER_INSET, 0)
        texture:NCSetPoint('BOTTOMRIGHT', header, 'BOTTOMRIGHT', -SUMMARY_HEADER_INSET, 0)
        S:CreatePlate(header, texture)
    end

    SkinCategoryBar(_G.AchievementFrameSummaryCategoriesStatusBar, _G.AchievementFrameSummaryCategoriesStatusBarTitle)
    local i = 1
    local bar = _G['AchievementFrameSummaryCategoriesCategory' .. i]
    while bar do
        SkinCategoryBar(bar, bar.Label)
        SkinHoverFrame(_G[bar:GetName() .. 'ButtonHighlight'], bar)

        i = i + 1
        bar = _G['AchievementFrameSummaryCategoriesCategory' .. i]
    end

    -- The latest achievements are only made once there is something to show
    local latest = _G.AchievementFrameSummaryAchievements
    local function SkinLatest()
        if not latest.buttons then return end

        for _, row in ipairs(latest.buttons) do
            SkinRow(row)
            PaintRow(row)
        end
    end
    hooksecurefunc('AchievementFrameSummary_UpdateAchievements', SkinLatest)
    SkinLatest()
end

-- Statistics --

local STAT_ROW_SHADE_ALPHA = 0.05

---@class NUIAchievementStat : Frame
---@field Background Texture
---@field Left Texture
---@field Right Texture
---@field Left2 Texture? The friend's column while comparing
---@field Right2 Texture?
---@field NUIPlates Frame[]
---@field Init function
---@field GetElementData fun(self: NUIAchievementStat): NUIAchievementStatData

---@class NUIAchievementStatData
---@field header boolean?
---@field colorIndex number 1 on every other row, 0 between

-- Blizzard sets the row's crop, blend mode and alpha on every fill
---@param row NUIAchievementStat
---@param data NUIAchievementStatData
local function PaintStat(row, data)
    row.Background:SetAlpha(data.colorIndex == 1 and STAT_ROW_SHADE_ALPHA or 0)
    for _, plate in ipairs(row.NUIPlates) do
        plate:SetShown(data.header == true)
    end
end

---@param row NUIAchievementStat
local function SkinStat(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    row.Background.ncNoStrip = true
    row:NCStripTextures('ClearHide')
    row.Background:SetColorTexture(1, 1, 1)

    row.NUIPlates = { Skinning:CreatePlate(row, row.Left, row.Right) }
    if row.Left2 then
        row.NUIPlates[2] = Skinning:CreatePlate(row, row.Left2, row.Right2)
    end

    hooksecurefunc(row, 'Init', PaintStat)
    PaintStat(row, row:GetElementData())
end

-- Comparing --

local FRIEND_HEADER_WIDTH = 155
local FRIEND_HEADER_HEIGHT = 46
local FRIEND_PORTRAIT_INSET = 5
local FRIEND_NAME_WIDTH = 100
local FRIEND_NAME_X_OFFSET = 48
local FRIEND_NAME_Y_OFFSET = -9
local FRIEND_SEARCH_X_OFFSET = -8

---@class NUIAchievementComparison : Frame
---@field Player NUIAchievementRow
---@field Friend NUIAchievementRow
---@field Init function

---@param row NUIAchievementComparison
local function PaintComparison(row)
    PaintRow(row.Player)
    PaintRow(row.Friend)
end

---@param row NUIAchievementComparison
local function SkinComparison(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    SkinRow(row.Player)
    SkinRow(row.Friend)
    hooksecurefunc(row, 'Init', PaintComparison)
    PaintComparison(row)
end

---@param S SkinningModule
---@param frame AchievementFrame
local function SkinComparing(S, frame)
    local comparison = _G.AchievementFrameComparison
    StripPage(comparison)

    for _, side in ipairs({ comparison.Summary.Player, comparison.Summary.Friend }) do
        side:NCStripTextures('ClearHide')
        StripNineSlice(side)
        S:CreatePanelBackdrop(side, nil, nil, true)
        SkinCategoryBar(side.StatusBar, side.StatusBar.Title)
    end

    local achievements = comparison.AchievementContainer
    S:HandleTrimScrollBar(achievements.ScrollBar)
    S:HookScrollBoxChildren(achievements.ScrollBox, SkinComparison)

    local stats = comparison.StatContainer
    S:HandleTrimScrollBar(stats.ScrollBar)
    S:HookScrollBoxChildren(stats.ScrollBox, SkinStat)

    -- The other player's panel stands on the window's top right corner
    local friend = _G.AchievementFrameComparisonHeader
    local portrait = _G.AchievementFrameComparisonHeaderPortrait
    local name = _G.AchievementFrameComparisonHeaderName
    _G.AchievementFrameComparisonHeaderBG:NCStripTextures('ClearHide')
    S:CreatePanelBackdrop(friend)
    friend:NCSetSize(FRIEND_HEADER_WIDTH, FRIEND_HEADER_HEIGHT)
    friend:ClearAllPoints()
    friend:NCSetPoint('BOTTOMRIGHT', frame, 'TOPRIGHT', 0, -1)
    portrait:NCSetPoint('TOPLEFT', friend, 'TOPLEFT', FRIEND_PORTRAIT_INSET, -FRIEND_PORTRAIT_INSET)
    S:HandleIcon(portrait, true)
    name:NCSetPoint('TOPLEFT', friend, 'TOPLEFT', FRIEND_NAME_X_OFFSET, FRIEND_NAME_Y_OFFSET)
    name:NCSetWidth(FRIEND_NAME_WIDTH)

    -- Blizzard's spot for the search box is on the banner, where our bar is now
    local searchBox = frame.HeaderDetails.Filters.SearchBox
    hooksecurefunc('AchievementFrame_SetComparisonMode', function(isComparison)
        if not isComparison then return end

        searchBox:ClearAllPoints()
        searchBox:NCSetPoint('BOTTOMRIGHT', friend, 'BOTTOMLEFT', FRIEND_SEARCH_X_OFFSET, 0)
    end)
end

Skinning:RegisterSkin('Blizzard_AchievementUI', 'Achievements', function(S)
    BlizzardMessages:OutlineAchievementText()

    local frame = _G.AchievementFrame
    SkinWindow(S, frame)
    SkinSearch(S, frame)
    SkinCategories(S, _G.AchievementFrameCategories)
    SkinSummary(S)

    local achievements = _G.AchievementFrameAchievements
    StripPage(achievements)
    S:HandleTrimScrollBar(achievements.ScrollBar)
    S:HookScrollBoxChildren(achievements.ScrollBox, SkinListRow)
    hooksecurefunc('AchievementObjectives_DisplayCriteria', SkinCriteria)
    hooksecurefunc('AchievementObjectives_DisplayProgressiveAchievement', SkinSeries)

    local stats = _G.AchievementFrameStats
    StripPage(stats)
    _G.AchievementFrameStatsBG:NCStripTextures()
    S:HandleTrimScrollBar(stats.ScrollBar)
    S:HookScrollBoxChildren(stats.ScrollBox, SkinStat)

    SkinComparing(S, frame)
end)
