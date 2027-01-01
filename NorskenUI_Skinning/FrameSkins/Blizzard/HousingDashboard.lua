---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')
local HIGHLIGHT_INSET = Skinning.HIGHLIGHT_INSET
local FINISHED_COLOR = Skinning.FINISHED_COLOR
local CHECK_SIZE = Skinning.ROW_CHECK_SIZE

local hooksecurefunc = hooksecurefunc
local ipairs = ipairs
local pairs = pairs

-- Around the controls and pages, as in the collections
local EDGE = 6
local GAP = 7
local ROW_TOP = 24
-- Where Blizzard's pages start
local PAGE_TOP = 55

-- Window --

local HOUSE_DROPDOWN_WIDTH = 200

---@param S SkinningModule
---@param frame HousingDashboardFrame
local function SkinWindow(S, frame)
    S:HandlePortraitFrame(frame)

    for _, tab in ipairs(frame.TabButtons) do
        S:HandleSideTab(tab, true)
    end
    S:StackSideTabs(frame.TabButtons, frame, false)

    local house = frame.HouseDropdown
    S:HandleDropdownButton(house.Dropdown)
    S:PlaceControl(house, 'TOPRIGHT', frame, 'TOPRIGHT', -EDGE, -ROW_TOP, HOUSE_DROPDOWN_WIDTH)

    local finder = frame.HouseInfoContent.HouseFinderButton
    S:HandleButton(finder)
    S:PlaceControl(finder, 'RIGHT', house, 'LEFT', -GAP, 0)
end

-- House info --

-- Blizzard leaves 1 between them, this shares their border
local TOP_TAB_OVERLAP = 2

---@param S SkinningModule
---@param info HousingDashboardHouseInfoTemplate
local function SkinHouseInfo(S, info)
    S:HandleButton(info.DashboardNoHousesFrame.NoHouseButton)

    -- Blizzard makes them once the player's houses are known
    -- Its spacing stays, as our value there could reach the teleport button's code
    local content = info.ContentFrame
    local function SkinTabs()
        for i, tab in ipairs(content.TabSystem.tabs) do
            S:HandleTab(tab, true)
            if i > 1 then
                tab.NUIBackdrop:NCSetPoint('TOPLEFT', tab, 'TOPLEFT', -TOP_TAB_OVERLAP, 0)
            end
        end
    end
    hooksecurefunc(content, 'UpdateTabs', SkinTabs)
    SkinTabs()
end

-- House upgrades --

-- Blizzard's check box pads its art inside the button
local FAVOR_CHECK_INSET = 3

---@class NUIHouseReward : Frame
---@field Background Texture
---@field PortraitFrame NUIHouseRewardPortrait
---@field ValueIncreaseReward Frame & { Divider: Texture }

---@class NUIHouseRewardPortrait : Frame
---@field Background Texture
---@field Overlay Texture
---@field Portrait Texture

---@param reward NUIHouseReward
local function SkinReward(reward)
    local portrait = reward.PortraitFrame.Portrait
    if not reward.NUISkinned then
        reward.NUISkinned = true

        reward.Background:NCStripTextures('ClearHide')
        reward.PortraitFrame.Background:NCStripTextures('ClearHide')
        reward.PortraitFrame.Overlay:NCStripTextures('ClearHide')
        reward.ValueIncreaseReward.Divider:NCStripTextures('ClearHide')
        Skinning:CreateRowPanel(reward)
        Skinning:HandleIcon(portrait, true, true, true)
    end

    -- An atlas brings its own crop, an icon keeps the one before it
    if not portrait:GetAtlas() then
        portrait:NCSetZoom()
    end
end

---@param S SkinningModule
---@param page HousingUpgradeFrameTemplate
local function SkinUpgrades(S, page)
    page:NCStripTextures('ClearHide')
    page.TrackFrame:NCStripTextures('ClearHide')
    S:HandleCheckBox(page.WatchFavorButton, FAVOR_CHECK_INSET)

    local function SkinRewards()
        for _, pool in ipairs({ page.rewardPoolLarge, page.rewardPoolSmall }) do
            for reward in pool:EnumerateActive() do
                ---@cast reward NUIHouseReward
                SkinReward(reward)
            end
        end
    end
    hooksecurefunc(page, 'SetRewards', SkinRewards)
    SkinRewards()
end

-- Endeavors --

-- Where Blizzard's task list starts under the page's top
local LISTS_TOP = 170
local TASKS_WIDTH = 505
local LIST_TITLE_HEIGHT = 24
local LIST_TITLE_TEXT_INSET = 8
local LIST_INSET = 5
-- Room for the scroll bar
local LIST_RIGHT_INSET = 20
local LIST_SCROLL_GAP = 4

local ROW_MARK_X_OFFSET = 10
local ROW_TEXT_GAP = 6
-- The points' center from the row's right edge
local TASK_POINTS_X_OFFSET = -24
local TASK_COLLAPSE_X_OFFSET = -56

---@class NUIHousingTask : Button
---@field BG Texture
---@field BGAlphaAdd Texture
---@field Title FontString
---@field ActivityXP FontString
---@field TrackingCheckmark Texture
---@field Checkmark Texture? Tasks only, a subtask has none of these
---@field EntryFlag Texture?
---@field CollapseIcon Texture?
---@field CollapseIconAlphaAdd Texture?
---@field NUIBackdrop Frame & SkinnedBackdropMixin
---@field GetData fun(self: NUIHousingTask): { completed: boolean? }?
---@field GetElementData fun(self: NUIHousingTask): { IsCollapsed: fun(self: table): boolean }
---@field SetCollapseState function

---@class NUIHousingActivity : Frame
---@field Divider Texture
---@field EntryFlag Texture
---@field Checkmark Texture
---@field ActivityMessage FontString

---@param row NUIHousingTask
local function PaintTask(row)
    local data = row:GetData()
    if not data then return end

    -- An unfinished row sinks into the window, as in the achievements
    row.NUIBackdrop:NUISetWidget(data.completed == true)
end

---@param row NUIHousingTask
---@param collapsed boolean
local function PaintTaskCollapse(row, collapsed)
    Skinning:SetPlusMinusGlyph(row.CollapseIcon, collapsed)
end

---@param row NUIHousingTask
local function SkinTask(row)
    if row.NUISkinned then
        PaintTask(row)
        return
    end
    row.NUISkinned = true

    row.BG:NCStripTextures('ClearHide')
    row.BGAlphaAdd:NCStripTextures('ClearHide')
    Skinning:CreateRowPanel(row)

    -- Blizzard keeps the left end free for its painted row
    local mark, title = row.TrackingCheckmark, row.Title
    Skinning:HandleCheckMark(mark, CHECK_SIZE)
    mark:ClearAllPoints()
    mark:NCSetPoint('LEFT', row, 'LEFT', ROW_MARK_X_OFFSET, 0)
    title:SetJustifyV('MIDDLE')
    title:ClearAllPoints()
    title:NCSetPoint('LEFT', mark, 'RIGHT', ROW_TEXT_GAP, 0)

    row.ActivityXP:ClearAllPoints()
    row.ActivityXP:NCSetPoint('CENTER', row, 'RIGHT', TASK_POINTS_X_OFFSET, 0)

    if row.CollapseIcon then
        row.EntryFlag:NCStripTextures('ClearHide')
        row.CollapseIconAlphaAdd:NCStripTextures('ClearHide')
        Skinning:HandleCheckMark(row.Checkmark, CHECK_SIZE, FINISHED_COLOR)
        row.Checkmark:ClearAllPoints()
        row.Checkmark:NCSetPoint('CENTER', row, 'RIGHT', TASK_POINTS_X_OFFSET, 0)

        row.CollapseIcon:ClearAllPoints()
        row.CollapseIcon:NCSetPoint('CENTER', row, 'RIGHT', TASK_COLLAPSE_X_OFFSET, 0)
        hooksecurefunc(row, 'SetCollapseState', PaintTaskCollapse)
        PaintTaskCollapse(row, row:GetElementData():IsCollapsed())
    end

    PaintTask(row)
end

---@param row NUIHousingActivity
local function SkinActivity(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    row.Divider:NCStripTextures('ClearHide')
    row.EntryFlag:NCStripTextures('ClearHide')
    local mark, message = row.Checkmark, row.ActivityMessage
    Skinning:HandleCheckMark(mark, CHECK_SIZE, FINISHED_COLOR)
    mark:ClearAllPoints()
    mark:NCSetPoint('LEFT', row, 'LEFT', ROW_MARK_X_OFFSET, 0)
    message:SetJustifyV('MIDDLE')
    message:ClearAllPoints()
    message:NCSetPoint('LEFT', mark, 'RIGHT', ROW_TEXT_GAP, 0)

    local backdrop = Skinning:CreateRowPanel(row)
    backdrop:ClearAllPoints()
    backdrop:NCSetPoint('TOPLEFT', row, 'TOPLEFT', 0, -1)
    backdrop:NCSetPoint('BOTTOMRIGHT', row, 'BOTTOMRIGHT', 0, 1)
end

-- The first row clears the title by the padding Blizzard gives the list
---@param S SkinningModule
---@param panel Frame
---@param header Frame & { Title: FontString, TitleTextureM: Texture }
---@param list Frame
---@param scrollBar MinimalScrollBar
local function SkinListPanel(S, panel, header, list, scrollBar)
    panel:NCStripTextures('ClearHide')
    S:CreatePanelBackdrop(panel)

    header:NCStripTextures('ClearHide')
    local title = header.Title
    title:ClearAllPoints()
    title:NCSetPoint('TOPLEFT', panel, 'TOPLEFT', LIST_TITLE_TEXT_INSET, 0)
    title:NCSetPoint('TOPRIGHT', panel, 'TOPRIGHT', -LIST_TITLE_TEXT_INSET, 0)
    title:NCSetHeight(LIST_TITLE_HEIGHT)
    title:SetJustifyH('LEFT')
    title:SetJustifyV('MIDDLE')

    local bar = header.TitleTextureM
    bar:ClearAllPoints()
    bar:NCSetPoint('TOPLEFT', panel, 'TOPLEFT', 0, 0)
    bar:NCSetPoint('TOPRIGHT', panel, 'TOPRIGHT', 0, 0)
    bar:NCSetHeight(LIST_TITLE_HEIGHT)
    S:CreatePlate(header, bar)

    list:ClearAllPoints()
    list:NCSetPoint('TOPLEFT', panel, 'TOPLEFT', LIST_INSET, 0)
    list:NCSetPoint('BOTTOMRIGHT', panel, 'BOTTOMRIGHT', -LIST_RIGHT_INSET, 1)

    S:HandleTrimScrollBar(scrollBar)
    scrollBar:ClearAllPoints()
    scrollBar:NCSetPoint('TOPLEFT', list, 'TOPRIGHT', LIST_SCROLL_GAP, -(LIST_TITLE_HEIGHT + LIST_INSET))
    scrollBar:NCSetPoint('BOTTOMLEFT', list, 'BOTTOMRIGHT', LIST_SCROLL_GAP, LIST_INSET)
end

---@param S SkinningModule
---@param page HousingDashboardHouseInfoTemplate_ContentFrame_InitiativesFrame
local function SkinEndeavors(S, page)
    page.InitiativesArt:NCStripTextures('ClearHide')
    page.InitiativesArt.BorderArt:NCStripTextures('ClearHide')

    local set = page.InitiativeSetFrame
    set.InitiativeTimer.TimerBG:NCStripTextures('ClearHide')

    local bar = set.ProgressBar
    S:HandleStatusBar(bar)
    S:ResetBarFill(bar)
    bar.BarEnd:NCStripTextures('ClearHide')

    local tasks = set.InitiativeTasks
    tasks:ClearAllPoints()
    tasks:NCSetPoint('TOPLEFT', set, 'TOPLEFT', 1, -LISTS_TOP)
    tasks:NCSetPoint('BOTTOMLEFT', set, 'BOTTOMLEFT', 1, EDGE)
    tasks:NCSetWidth(TASKS_WIDTH)
    SkinListPanel(S, tasks, tasks.TaskListTitleContainer, tasks.TaskList, tasks.ScrollBar)
    S:HookScrollBoxChildren(tasks.TaskList, SkinTask)

    local activity = set.InitiativeActivity
    activity:ClearAllPoints()
    activity:NCSetPoint('TOPLEFT', tasks, 'TOPRIGHT', GAP, 0)
    activity:NCSetPoint('BOTTOMRIGHT', set, 'BOTTOMRIGHT', -3, EDGE)
    SkinListPanel(S, activity, activity.ActivityLogTitleContainer, activity.ActivityLog, activity.ScrollBar)
    S:HookScrollBoxChildren(activity.ActivityLog, SkinActivity)

    -- In place of both lists while another neighborhood is the active one
    local switcher = set.InitiativeActiveNeighborhoodSwitcher
    switcher:NCStripTextures('ClearHide')
    switcher:ClearAllPoints()
    switcher:NCSetPoint('TOPLEFT', tasks, 'TOPLEFT', 0, 0)
    switcher:NCSetPoint('BOTTOMRIGHT', activity, 'BOTTOMRIGHT', 0, 0)
    S:CreatePanelBackdrop(switcher)
    S:HandleButton(switcher.SwitchActiveNeighborhoodBtn)
end

-- Catalog and blueprint pages --

---@param S SkinningModule
---@param page Frame
---@param categories Frame The icon column on the left
---@param details Frame The page's right half
local function SkinSplitPage(S, page, categories, details)
    page:NCStripTextures('ClearHide')

    -- Another atlas is set as a category opens
    categories:NCStripTextures('ClearHide')
    categories:NCSetPoint('TOPLEFT', page, 'TOPLEFT', EDGE, -PAGE_TOP)
    categories:NCSetPoint('BOTTOMLEFT', page, 'BOTTOMLEFT', EDGE, EDGE)
    S:CreatePaneBackdrop(categories)

    details:NCStripTextures('ClearHide')
    details:NCSetPoint('BOTTOMRIGHT', page, 'BOTTOMRIGHT', -EDGE, EDGE)
    S:CreatePaneBackdrop(details)
end

-- Catalog --

local CATALOG_FILTER_WIDTH = 87
local CATALOG_SEARCH_WIDTH = 150

---@class NUIHousingEntry : Button
---@field Background Texture
---@field HoverBackground Texture? Only on decor and rooms

---@param entry NUIHousingEntry
local function SkinEntry(entry)
    if entry.NUISkinned or not entry.HoverBackground then return end
    entry.NUISkinned = true

    entry.Background:NCStripTextures('ClearHide')
    entry.HoverBackground:NCStripTextures('ClearHide')
    Skinning:CreateRowPanel(entry)
end

---@param button BaseHousingCatalogSubcategoryTemplate
---@param column Frame
local function SkinSubcategory(button, column)
    if button.NUISkinned then return end
    button.NUISkinned = true

    -- Blizzard shows and hides the frame that holds both
    local selected = button.SelectedBackground
    selected.FlipbookSparkle:NCStripTextures('ClearHide')

    local fill = selected.Highlight
    Skinning:HandleAccentFill(fill, Skinning.SELECTED_FILL_ALPHA)
    fill:SetDrawLayer('BACKGROUND')
    fill:ClearAllPoints()
    fill:NCSetPoint('TOP', button, 'TOP', 0, 0)
    fill:NCSetPoint('BOTTOM', button, 'BOTTOM', 0, 0)
    fill:NCSetPoint('LEFT', column, 'LEFT', 1, 0)
    fill:NCSetPoint('RIGHT', column, 'RIGHT', -1, 0)
end

---@param S SkinningModule
---@param preview HousingModelPreviewTemplate
local function SkinPreview(S, preview)
    S:HandleControlButtons(preview.ModelSceneControls)

    local arrows = { left = preview.VariantLeftButton, right = preview.VariantRightButton }
    for direction, arrow in pairs(arrows) do
        arrow:NCSetSize(S.CONTROL_HEIGHT, S.CONTROL_HEIGHT)
        S:HandleNextPrevButton(arrow, direction)
    end
end

---@param S SkinningModule
---@param page HousingCatalogFrameTemplate
local function SkinCatalog(S, page)
    local categories = page.Categories
    SkinSplitPage(S, page, categories, page.PreviewFrame)
    SkinPreview(S, page.PreviewFrame)

    local filter = page.Filters
    S:HandleFilterDropdown(filter.FilterDropdown)
    S:PlaceControl(filter, 'TOPRIGHT', page, 'TOPRIGHT', -EDGE, -ROW_TOP, CATALOG_FILTER_WIDTH)

    local search = page.SearchBox
    S:HandleEditBox(search)
    S:WhenEditBoxFitted(search, function()
        S:PlaceControl(search, 'RIGHT', filter, 'LEFT', -GAP, 0, CATALOG_SEARCH_WIDTH)
    end)

    S:HandleTrimScrollBar(page.OptionsContainer.ScrollBar)
    S:HookScrollBoxChildren(page.OptionsContainer.ScrollBox, SkinEntry)

    SkinSubcategory(categories.AllSubcategoriesStandIn, categories)
    hooksecurefunc(categories, 'DisplaySubcategoriesUnderCategory', function()
        for _, button in pairs(categories.subcategoryFramesByID) do
            SkinSubcategory(button, categories)
        end
    end)
end

-- Blueprint lists --

local LIST_HEADER_GLYPH_X_OFFSET = -14

---@class NUIBlueprintRow : Button
---@field Header NUIBlueprintHeader? Groups only
---@field IsCollapsed (fun(self: NUIBlueprintRow): boolean)?
---@field HighlightBackground Texture? Everything else
---@field IsSelected (fun(self: NUIBlueprintRow): boolean)? Not on a blueprint's contents
---@field UpdateStateVisuals function?

---@class NUIBlueprintHeader : Button
---@field UpdateCollapsedState function

---@param header NUIBlueprintHeader
---@param collapsed boolean
local function SkinListHeader(header, collapsed)
    -- The right piece changes atlas with the state
    header:NCStripTextures('ClearHide')
    Skinning:CreateRowPanel(header)

    local glyph = header:CreateTexture(nil, 'ARTWORK')
    glyph:NCSetPoint('CENTER', header, 'RIGHT', LIST_HEADER_GLYPH_X_OFFSET, 0)
    Skinning:SetPlusMinusGlyph(glyph, collapsed)
    hooksecurefunc(header, 'UpdateCollapsedState', function(_, newState) Skinning:SetPlusMinusGlyph(glyph, newState) end)
end

---@param row NUIBlueprintRow
local function SkinBlueprintRow(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    if row.Header then
        SkinListHeader(row.Header, row:IsCollapsed())
        return
    end

    -- Blizzard keeps it shown while the row's menu is open
    local highlight = row.HighlightBackground
    highlight:SetAlpha(1)
    highlight:SetBlendMode('ADD')
    row.NUIHighlight = highlight
    Skinning:UpdateHighlightColor(row)

    if not row.IsSelected then return end

    local selection = row:CreateTexture()
    Skinning:HandleSelectedRow(selection, row)
    local function PaintSelection()
        selection:SetShown(row:IsSelected())
    end
    hooksecurefunc(row, 'UpdateStateVisuals', PaintSelection)
    PaintSelection()
end

---@param S SkinningModule
---@param summary HousingBlueprintContentSummaryTemplate
local function SkinBlueprintSummary(S, summary)
    S:HandleButton(summary.ContentsListButton)

    local budgets = summary.BudgetsContainer
    local art = budgets.Background
    art:NCStripTextures('ClearHide')
    budgets.InteriorBudgets.Divider:NCStripTextures('ClearHide')
    budgets.ExteriorBudgets.Divider:NCStripTextures('ClearHide')

    local backdrop = S:CreatePanelBackdrop(budgets, nil, nil, true)
    ---@cast backdrop -nil
    backdrop:SetAllPoints(art)
end

---@param S SkinningModule
---@param page HousingDashboardCollectionFrameTemplate
local function SkinBlueprints(S, page)
    SkinSplitPage(S, page, page.Categories, page.BlueprintDetails)
    SkinBlueprintSummary(S, page.BlueprintDetails.ContentSummary)

    local collection = page.BlueprintCollection
    collection.Divider:NCStripTextures('ClearHide')
    S:HandleTrimScrollBar(collection.ScrollBar)
    S:HookScrollBoxChildren(collection.ScrollBox, SkinBlueprintRow)
end

-- Blueprint windows --

---@alias NUIBlueprintWindow HousingBlueprintContentListFrameType|HousingBlueprintImportFrameType|HousingBlueprintExportFrameType|HousingBlueprintRenameFrameType

---@param S SkinningModule
---@param frame NUIBlueprintWindow
local function SkinBlueprintWindow(S, frame)
    frame:NCStripTextures('ClearHide')

    -- Blizzard's art reaches past the frame, which sizes itself by its children
    local backdrop = S:CreatePanelBackdrop(frame)
    ---@cast backdrop Frame & { ignoreInLayout: boolean }
    backdrop.ignoreInLayout = true
    backdrop:SetAllPoints(frame.Background)

    local plate = S:CreatePlate(frame, frame.Header)
    ---@cast plate Frame & { ignoreInLayout: boolean }
    plate.ignoreInLayout = true

    local size = frame.Header:GetHeight()
    frame.CloseButton:NCSetSize(size, size)
    S:HandleCloseButton(frame.CloseButton, plate, 0, 0)
end

Skinning:RegisterSkin('Blizzard_HousingBlueprint', 'HousingDashboard', function(S)
    local contents = _G.HousingBlueprintContentListFrame
    SkinBlueprintWindow(S, contents)
    S:HandleCheckBox(contents.MissingOnlyCheckbox.Checkbox, HIGHLIGHT_INSET)
    S:HandleButton(contents.BottomCloseButton)
    S:HandleTrimScrollBar(contents.ScrollBar)
    S:HookScrollBoxChildren(contents.ScrollBox, SkinBlueprintRow)

    local import = _G.HousingBlueprintImportFrame
    SkinBlueprintWindow(S, import)
    S:HandleInputScroll(import.InputContent.ShareCodeBox)
    S:HandleButton(import.InputContent.NextButton)
    SkinBlueprintSummary(S, import.ValidationContent.ContentSummary)
    S:HandleButton(import.ValidationContent.ImportButton)

    local export = _G.HousingBlueprintExportFrame
    local success = export.SuccessContent
    SkinBlueprintWindow(S, export)
    S:HandleDropdownButton(export.InputContent.TypeDropdown)
    S:HandleEditBox(export.InputContent.NameInputBox)
    S:HandleButton(export.InputContent.SaveButton)
    S:HandleButton(success.BlueprintsCollectionButton)
    S:HandleInputScroll(success.ShareCodeBox)
    S:HandleButton(success.ChatLinkButton)
    S:HandleButton(success.ClipboardButton)

    local rename = _G.HousingBlueprintRenameFrame
    SkinBlueprintWindow(S, rename)
    S:HandleEditBox(rename.NameInputBox)
    S:HandleButton(rename.SaveButton)
end)

Skinning:RegisterSkin('Blizzard_HousingDashboard', 'HousingDashboard', function(S)
    local frame = _G.HousingDashboardFrame
    local info = frame.HouseInfoContent
    SkinWindow(S, frame)
    SkinHouseInfo(S, info)
    SkinUpgrades(S, info.ContentFrame.HouseUpgradeFrame)
    SkinEndeavors(S, info.ContentFrame.InitiativesFrame)
    SkinCatalog(S, frame.CatalogContent)
    SkinBlueprints(S, frame.CollectionContent)
end)
