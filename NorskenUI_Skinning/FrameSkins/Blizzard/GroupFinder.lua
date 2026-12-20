---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local ipairs = ipairs
local select = select
local unpack = unpack
local tonumber = tonumber
local strmatch = strmatch
local hooksecurefunc = hooksecurefunc
local _G = _G

local After = C_Timer.After

local NORMAL_FONT_COLOR = NORMAL_FONT_COLOR

local ROW_FILTERED_COLOR = { 0.70, 0.10, 0.10, 0.25 }
local ROW_APPLIED_COLOR = { 0.10, 0.70, 0.25, 0.22 }
local ROW_BG_COLOR = { 1, 1, 1, 0.03 }
local ROW_RIGHT_NUDGE = 3
local CATEGORY_SELECTED_ALPHA = 0.15
local CATEGORY_ART_INSET = 2
-- Blizzard's anchor for the first category button, from LFGList.xml
local CATEGORY_BUTTON_X_OFFSET = -3
local CATEGORY_BUTTON_Y_OFFSET = -77
local COVER_DIM_ALPHA = 0.5

local ROLE_CHECK_SIZE = 18
local LIST_CHECK_INSET = 3
local REFRESH_BUTTON_SIZE = 24
local INSET_LEFT_NUDGE = 2
local SEARCH_ROW_HEIGHT = 22
local SEARCH_ROW_GAP = 1
local SEARCH_ROW_EDGE_GAP = 0
local CATEGORY_NAME_GAP = 4
local GROUP_BUTTON_ICON_SIZE = 40
local GROUP_BUTTON_ICON_GAP = 10
local GROUP_BUTTON_TEXT_GAP = 10
local DUNGEON_ICON_GAP = 4
local DUNGEON_ICON_TEXT_SIZE = 20
local WEEKLY_AFFIX_SIZE = 46

local RESET_ATLAS = 'GM-raidMarker-reset'

---@param button NUIIconButton?
---@param size number? Square size to force once the button art is gone
local function SkinIconButton(S, button, size)
    if not button or button.NUISkinned then return end

    S:HandleButton(button, nil, nil, true)

    if size then
        button:NCSetSize(size, size)
    end
end

-- The role atlas and its plate stay Blizzard's, only the tick box and incentive border are ours.
---@param button NUIRoleButton|PVPRoleButtonTemplate?
local function SkinRoleButton(S, button)
    if not button then return end

    if button.shortageBorder then button.shortageBorder:NCStripTextures() end

    local incentive = button.incentiveIcon
    if incentive and not incentive.NUISkinned then
        incentive.NUISkinned = true

        if incentive.border then incentive.border:NCStripTextures() end
        if incentive.CircleMask then incentive.CircleMask:Hide() end
        S:HandleIcon(incentive.texture, true)
    end

    -- Some templates run the box at scale 0.7, which would land our border on a half pixel.
    local check = button.CheckButton or button.checkButton
    if not check or check.NUISkinned then return end

    check:SetScale(1)
    check:NCSetSize(ROLE_CHECK_SIZE, ROLE_CHECK_SIZE)
    check:ClearAllPoints()
    check:NCSetPoint('BOTTOMLEFT', button, 'BOTTOMLEFT', 0, 0)
    check:SetFrameLevel(button:GetFrameLevel() + 2)
    S:HandleCheckBox(check)
end

---@param check CheckButton?
local function ReapplyCheckBox(check)
    if check and check.NUIApplyCheckTextures then
        check:NUIApplyCheckTextures()
    end
end

-- Varargs rather than a table: a nil hole would cut an ipairs walk short.
local function SkinRoleButtons(S, ...)
    for i = 1, select('#', ...) do
        SkinRoleButton(S, (select(i, ...)))
    end
end

-- Only the icon gets a border, the template's name plate would put the quality ring over it.
---@param button NUIIconButton?
local function SkinRewardItem(S, button)
    if not button or button.NUISkinned then return end
    button.NUISkinned = true

    if button.NameFrame then button.NameFrame:NCStripTextures() end
    if button.shortageBorder then button.shortageBorder:NCStripTextures() end
    if button.IconBorder then button.IconBorder:SetAlpha(0) end

    S:HandleIcon(button.Icon, true)
end

-- Reward rows are built on demand, so the item buttons are skinned from Blizzard's setter.
local function UpdateRewardItem(parentFrame, _, index)
    local name = parentFrame:GetName()
    if not name then return end

    SkinRewardItem(Skinning, _G[name .. 'Item' .. index])
end

-- The money button sits outside the item loop, so a gold-only dungeon never reaches the setter.
---@param scrollFrame NUIScrollFrame?
local function SkinRewardsPanel(S, scrollFrame)
    local rewards = scrollFrame and scrollFrame:GetScrollChild() --[[@as NUIRewardsFrame?]]
    if not rewards then return end

    SkinRewardItem(S, rewards.MoneyReward)
end

-- Group buttons --

-- The PvE groups and the PvP categories, one template under two key casings
---@param button GroupFinderGroupButtonTemplate|PVPQueueFrameButtonTemplate
---@param icon Texture
---@param label FontString
local function SkinGroupButton(S, button, icon, label)
    -- Spared by the strip, so an atlas icon keeps its art
    icon.ncNoStrip = true
    button.CircleMask:Hide()
    S:HandleButton(button)

    icon:NCSetSize(GROUP_BUTTON_ICON_SIZE, GROUP_BUTTON_ICON_SIZE)
    icon:ClearAllPoints()
    icon:NCSetPoint('LEFT', button, 'LEFT', GROUP_BUTTON_ICON_GAP, 0)
    S:HandleIcon(icon, true)

    -- The label hung off the ring HandleButton strips, so it rides the icon instead
    label:ClearAllPoints()
    label:NCSetPoint('LEFT', icon, 'RIGHT', GROUP_BUTTON_TEXT_GAP, 0)
end

-- HandleButton clears the art Blizzard marks the selection with, so the label carries it
---@param button Button
---@param label FontString
---@param selected boolean
local function PaintGroupLabel(button, label, selected)
    -- Disabling swaps the font object, which an explicit text color would mask
    if not button:IsEnabled() then
        local dim = Skinning.db.General.DisabledColor[4]
        label:SetTextColor(dim, dim, dim)
    elseif selected then
        local r, g, b = Skinning:GetAccentColor()
        label:SetTextColor(r, g, b)
    else
        label:SetTextColor(1, 1, 1)
    end
end

-- Search panel --

local function SkinAutoCompleteButton(button)
    if not button or button.NUISkinned then return end
    button.NUISkinned = true

    if button.SetNormalTexture then
        button:SetNormalTexture(NRSKNUI.ClearTexture)
        button:SetPushedTexture(NRSKNUI.ClearTexture)
    end

    local highlight = button:GetHighlightTexture()
    if highlight then highlight:SetColorTexture(unpack(NRSKNUI.Colors.highlightColor)) end
    if button.Selected then button.Selected:SetColorTexture(unpack(NRSKNUI.Colors.selectedColor)) end
end

local function SkinAutoComplete(S, frame)
    if not frame then return end

    frame:NCStripTextures('ClearHide')
    S:CreatePanelBackdrop(frame)

    for _, button in ipairs(frame.Results or {}) do
        SkinAutoCompleteButton(button)
    end
end

---@param region Frame|Texture
---@param point string
---@return ScriptRegion? relativeTo, string? relativePoint, number? x, number? y
local function GetAnchor(region, point)
    for i = 1, region:GetNumPoints() do
        local anchor, relativeTo, relativePoint, x, y = region:GetPoint(i)
        if anchor == point then
            return relativeTo, relativePoint, x, y
        end
    end
end

-- Every row fill is inset three a side, but the row already ends where the list does on the right.
---@param texture Texture?
local function NudgeRowRight(texture)
    if not texture then return end

    local relativeTo, relativePoint, x, y = GetAnchor(texture, 'BOTTOMRIGHT')
    if not relativePoint then return end

    texture:NCSetPoint('BOTTOMRIGHT', relativeTo or texture:GetParent(), relativePoint, x + ROW_RIGHT_NUDGE, y)
end

-- Blizzard leaves both insets two pixels right of the button sitting under them.
---@param inset Frame
local function NudgeInsetLeft(inset)
    local relativeTo, relativePoint, x, y = GetAnchor(inset, 'TOPLEFT')
    if not relativePoint then return end

    inset:NCSetPoint('TOPLEFT', relativeTo or inset:GetParent(), relativePoint, x - INSET_LEFT_NUDGE, y)
end

-- The category atlas sizes InfoBackground, so its right edge stops wherever the art happens to end.
-- Both hang off the same panel corner, so the difference in their offsets is the gap to keep.
---@param info Texture
---@param inset Frame
local function MatchInfoToInset(info, inset)
    local _, _, _, infoY = GetAnchor(info, 'TOPLEFT')
    local _, _, _, insetY = GetAnchor(inset, 'TOPLEFT')
    if not infoY or not insetY then return end

    local gap = infoY - insetY

    info:ClearAllPoints()
    info:NCSetPoint('TOPLEFT', inset, 'TOPLEFT', 0, gap)
    info:NCSetPoint('TOPRIGHT', inset, 'TOPRIGHT', 0, gap)
end

---@param row NUISearchEntry
local function SkinSearchEntry(S, row)
    row.NUISkinned = true

    if row.ResultBG then
        row.ResultBG:SetColorTexture(unpack(ROW_BG_COLOR))
        NudgeRowRight(row.ResultBG)
    end

    if row.Highlight then
        row.Highlight:SetColorTexture(unpack(NRSKNUI.Colors.highlightColor))
        NudgeRowRight(row.Highlight)
    end

    NudgeRowRight(row.BackgroundTexture)

    SkinIconButton(S, row.CancelButton) -- Cancel application button
end

-- Blizzard re-drives the state atlas on every pass, so the flat fill has to be re-applied there.
---@param row NUISearchEntry
local function UpdateSearchEntry(row)
    if not row.NUISkinned then SkinSearchEntry(Skinning, row) end

    local background = row.BackgroundTexture
    if not background or not background:IsShown() then return end

    if row.isNowFilteredOut then
        background:SetColorTexture(unpack(ROW_FILTERED_COLOR))
    elseif row.isApplication then
        background:SetColorTexture(unpack(ROW_APPLIED_COLOR))
    else
        local r, g, b = Skinning:GetAccentColor()
        background:SetColorTexture(r, g, b, 0.22)
    end
end

-- Blizzard repaints the shown rows this way too, on its own passes
local function RecolorSearchEntries(panel)
    panel.ScrollBox:ForEachFrame(UpdateSearchEntry)
end

-- Blizzard appends its own "Start a Group" row to the result list from an unnamed template with no
-- initializer, so it is skinned as the list hands it out; the button is the row's only child.
---@param row Frame
---@param elementData table?
local function UpdateStartGroupRow(row, elementData)
    if not elementData or not elementData.startGroup then return end

    local button = row:GetChildren()
    ---@cast button Button
    Skinning:HandleButton(button)
end

local function SkinSearchPanel(S, panel)
    if not panel then return end

    local box = panel.SearchBox
    local filter = panel.FilterButton
    local refresh = panel.RefreshButton
    local inset = panel.ResultsInset
    local rowTop = SEARCH_ROW_GAP + SEARCH_ROW_HEIGHT

    S:HandleEditBox(box)
    S:HandleFilterDropdown(filter)
    S:HandleButton(panel.BackButton)
    S:HandleButton(panel.BackToGroupButton)
    S:HandleButton(panel.SignUpButton)

    SkinIconButton(S, refresh)
    refresh.Icon:SetAtlas(RESET_ATLAS)
    refresh.Icon:SetDesaturated(true)

    inset:NCStripTextures('Keyed')
    S:CreatePanelBackdrop(inset, 'Transparent')
    NudgeInsetLeft(inset)

    filter:NCSetHeight(REFRESH_BUTTON_SIZE)
    filter:NCSetPoint('TOPRIGHT', inset, 'TOPRIGHT', 0, rowTop + 1)

    -- Search again takes the box's visible height, its frame is taller than its art
    S:WhenEditBoxFitted(box, function()
        local size = SEARCH_ROW_HEIGHT + box.NUIArtTop - box.NUIArtBottom
        local overhang = box.NUIArtLeft
        refresh:NCSetSize(size, size)
        box:NCSetHeight(SEARCH_ROW_HEIGHT)
        box:NCSetPoint('TOPLEFT', inset, 'TOPLEFT', SEARCH_ROW_EDGE_GAP - overhang, rowTop)
        panel.CategoryName:ClearAllPoints()
        panel.CategoryName:NCSetPoint('BOTTOMLEFT', box, 'TOPLEFT', overhang + 2, CATEGORY_NAME_GAP)
    end)

    S:HandleTrimScrollBar(panel.ScrollBar)
    SkinAutoComplete(S, panel.AutoCompleteFrame)
    S:HandleButton(panel.ScrollBox.StartGroupButton)
    S:HookScrollBoxChildren(panel.ScrollBox, UpdateStartGroupRow)

    panel.NUIUpdateSkinColors = RecolorSearchEntries
    S:RegisterSkinned(panel)
end

-- Category selection --

-- Art and state fills all land smaller than the button, so stretch each to the same rect.
---@param texture Texture?
---@param button Button
local function FillCategoryRow(texture, button)
    if not texture then return end

    texture:ClearAllPoints()
    texture:NCSetPoint('TOPLEFT', button, 'TOPLEFT', CATEGORY_ART_INSET, -CATEGORY_ART_INSET)
    texture:NCSetPoint('BOTTOMRIGHT', button, 'BOTTOMRIGHT', -CATEGORY_ART_INSET, CATEGORY_ART_INSET)
end

-- Blizzard shows and hides SelectedTexture, so its color is all the selected state needs
local function TintCategoryButton(button)
    if not button.SelectedTexture then return end
    local r, g, b = Skinning:GetAccentColor()
    button.SelectedTexture:SetColorTexture(r, g, b, CATEGORY_SELECTED_ALPHA)
end

local function RecolorCategoryButtons(selection)
    for _, button in ipairs(selection.CategoryButtons) do
        TintCategoryButton(button)
    end
end

local function UpdateCategoryButton(selection, btnIndex)
    local button = selection.CategoryButtons and selection.CategoryButtons[btnIndex]
    if not button then return end

    local S = Skinning

    if not button.NUISkinned then
        button.NUISkinned = true
        S:CreatePanelBackdrop(button)

        if button.Cover then button.Cover:SetAlpha(0) end
        if button.Icon then
            button.Icon:SetDrawLayer('BACKGROUND', 2)
            FillCategoryRow(button.Icon, button)
        end

        if button.HighlightTexture then
            button.HighlightTexture:SetColorTexture(unpack(NRSKNUI.Colors.highlightColor))
            FillCategoryRow(button.HighlightTexture, button)
        end
        FillCategoryRow(button.SelectedTexture, button)
    end

    -- AddButton re-sets the atlas on every pass, which takes the crop with it.
    if button.Icon then button.Icon:NCSetZoom() end

    local label = button.Label
    if label then
        local base = button:GetNormalFontObject() or label:GetFontObject() or GameFontNormal
        button.NUIOutlineFont = button.NUIOutlineFont or S:GetOutlineFont(base)

        button:SetNormalFontObject(button.NUIOutlineFont)
        label:SetFontObject(button.NUIOutlineFont)
    end

    TintCategoryButton(button)
end

local function SkinCategorySelection(S, selection)
    if not selection then return end

    if selection.Inset then
        selection.Inset:NCStripTextures('Keyed')
    end

    S:HandleButton(selection.FindGroupButton)
    S:HandleButton(selection.StartGroupButton)

    -- The PvP stub is 339 wide to the PvE one's 338, which centers the buttons on half pixels
    -- Both stubs hang the list in with SetAllPoints, so the snap follows each move
    hooksecurefunc(selection:GetParent(), 'SetAllPoints', function()
        selection.CategoryButtons[1]:NCSetGridPoint('TOP', selection, 'TOP', CATEGORY_BUTTON_X_OFFSET,
            CATEGORY_BUTTON_Y_OFFSET)
    end)

    selection.NUIUpdateSkinColors = RecolorCategoryButtons
    S:RegisterSkinned(selection)
end

-- Entry creation --

---@param requirement NUIRequirementRow?
local function SkinRequirement(S, requirement)
    if not requirement then return end

    S:HandleCheckBox(requirement.CheckButton)
    S:HandleEditBox(requirement.EditBox)
end

-- A ScrollFrame rather than an EditBox, so HandleEditBox cannot own it.
---@param scrollFrame NUIScrollFrame?
local function SkinInputScroll(S, scrollFrame)
    if not scrollFrame or scrollFrame.NUISkinned then return end
    scrollFrame.NUISkinned = true

    scrollFrame:NCStripTextures('Layer', 'BACKGROUND')

    -- Matches HandleEditBox, these are inputs rather than panels.
    local backdrop = S:CreatePanelBackdrop(scrollFrame, nil, nil, true)
    if backdrop then
        backdrop:ClearAllPoints()
        backdrop:NCSetPoint('TOPLEFT', scrollFrame, 'TOPLEFT', -5, 5)
        backdrop:NCSetPoint('BOTTOMRIGHT', scrollFrame, 'BOTTOMRIGHT', 5, -5)
    end

    S:HandleTrimScrollBar(scrollFrame.ScrollBar)
end

local function SkinEntryCreation(S, creation)
    if not creation then return end

    if creation.Inset then
        creation.Inset:NCStripTextures('Keyed')
    end

    S:HandleEditBox(creation.Name)
    SkinInputScroll(S, creation.Description)

    S:HandleDropdownButton(creation.GroupDropdown)
    S:HandleDropdownButton(creation.ActivityDropdown)
    S:HandleDropdownButton(creation.PlayStyleDropdown)

    SkinRequirement(S, creation.ItemLevel)
    SkinRequirement(S, creation.PvpItemLevel)
    SkinRequirement(S, creation.PVPRating)
    SkinRequirement(S, creation.MythicPlusRating)
    SkinRequirement(S, creation.VoiceChat)

    if creation.CrossFactionGroup then
        S:HandleCheckBox(creation.CrossFactionGroup.CheckButton)
    end
    if creation.PrivateGroup then
        S:HandleCheckBox(creation.PrivateGroup.CheckButton)
    end

    S:HandleButton(creation.ListGroupButton)
    S:HandleButton(creation.CancelButton)

    local finder = creation.ActivityFinder
    local dialog = finder and finder.Dialog
    if dialog then
        dialog:NCStripTextures('Keyed')
        S:CreatePanelBackdrop(dialog)

        S:HandleEditBox(dialog.EntryBox)
        S:HandleTrimScrollBar(dialog.ScrollBar)
        S:HandleButton(dialog.SelectButton)
        S:HandleButton(dialog.CancelButton)
    end
end

-- Application viewer --

---@param applicant NUIApplicantRow
local function UpdateApplicant(applicant)
    local S = Skinning

    SkinIconButton(S, applicant.DeclineButton)
    SkinIconButton(S, applicant.InviteButtonSmall)
    S:HandleButton(applicant.InviteButton)
end

-- LFGListColumnHeaderTemplate disables itself on load, these sort nothing and are never pressed.
---@param header Button?
local function SkinColumnHeader(S, header)
    if not header then return end

    S:HandleButton(header, nil, nil, nil, true)
end

-- The forming/unempowered cover washes the applicant list in Blizzard navy, which reads as
-- unskinned over our panel. Only the hue changes, the dim keeps Blizzard's own weight.
---@param background Texture
local function UpdateCoverBackground(background)
    local color = NRSKNUI:GetBackdropColor(Skinning.db.General, 'BackgroundColor')

    background:SetColorTexture(color[1], color[2], color[3], COVER_DIM_ALPHA)
end

local function SkinApplicationViewer(S, viewer)
    if not viewer then return end

    local inset = viewer.Inset
    if inset then
        inset:NCStripTextures('Keyed')
        S:CreatePanelBackdrop(inset, 'Transparent')
        NudgeInsetLeft(inset)
    end

    -- UpdateInfo re-picks a category atlas on every pass.
    local info = viewer.InfoBackground
    if info then
        info:NCStripTextures('ClearHide')

        if inset then MatchInfoToInset(info, inset) end

        -- A bare texture can't own a backdrop, so it hangs off the viewer and takes the info rect.
        local backdrop = S:CreatePanelBackdrop(viewer, 'Transparent')
        if backdrop then
            backdrop:ClearAllPoints()
            backdrop:NCSetPoint('TOPLEFT', info, 'TOPLEFT', 0, 0)
            backdrop:NCSetPoint('BOTTOMRIGHT', info, 'BOTTOMRIGHT', 0, 0)
        end
    end

    S:HandleCheckBox(viewer.AutoAcceptButton)

    -- Sits over the list whenever the group is forming or the player can't manage applicants.
    local cover = viewer.UnempoweredCover
    if cover then
        local background = cover.Background
        if background then
            background.NUIUpdateSkinColors = UpdateCoverBackground
            UpdateCoverBackground(background)
            S:RegisterSkinned(background)
        end
    end

    SkinColumnHeader(S, viewer.NameColumnHeader)
    SkinColumnHeader(S, viewer.RoleColumnHeader)
    SkinColumnHeader(S, viewer.ItemLevelColumnHeader)
    SkinColumnHeader(S, viewer.RatingColumnHeader)

    local refresh = viewer.RefreshButton
    if refresh then
        SkinIconButton(S, refresh, REFRESH_BUTTON_SIZE)
        refresh.Icon:SetAtlas(RESET_ATLAS)
        refresh.Icon:SetDesaturated(true)

        -- Blizzard hangs it 21px past the inset, clear of art the strip has already taken off.
        if inset then
            refresh:ClearAllPoints()
            refresh:NCSetPoint('BOTTOMRIGHT', inset, 'TOPRIGHT', 0, 0)
        end
    end

    S:HandleButton(viewer.RemoveEntryButton)
    S:HandleButton(viewer.EditButton)
    S:HandleButton(viewer.BrowseGroupsButton)

    S:HandleTrimScrollBar(viewer.ScrollBar)
end

-- Queue frames --

---@param row NUIDungeonListRow
local function SkinDungeonListRow(row)
    local S = Skinning

    S:HandleCheckBox(row.enableButton, LIST_CHECK_INSET)
    ReapplyCheckBox(row.enableButton)

    S:ReskinCollapse(row.expandOrCollapseButton)
end

local function SkinDungeonFinder(S)
    local parent = _G.LFDParentFrame
    local queue = _G.LFDQueueFrame
    if not parent or not queue then return end

    parent:NCStripTextures('Keyed')
    -- Each LFDQueueFrame_SetType* re-textures the background.
    queue:NCStripTextures('ClearHide')

    SkinRoleButtons(S,
        _G.LFDQueueFrameRoleButtonTank,
        _G.LFDQueueFrameRoleButtonHealer,
        _G.LFDQueueFrameRoleButtonDPS,
        _G.LFDQueueFrameRoleButtonLeader)

    S:HandleDropdownButton(queue.TypeDropdown)
    S:HandleButton(_G.LFDQueueFrameFindGroupButton)

    local random = _G.LFDQueueFrameRandomScrollFrame --[[@as NUIScrollFrame]]
    if random then
        S:HandleTrimScrollBar(random.ScrollBar)
        SkinRewardsPanel(S, random)
    end

    if queue.Specific then
        S:HandleTrimScrollBar(queue.Specific.ScrollBar)
        S:HookScrollBoxChildren(queue.Specific.ScrollBox, SkinDungeonListRow)
    end
    if queue.Follower then
        S:HandleTrimScrollBar(queue.Follower.ScrollBar)
        S:HookScrollBoxChildren(queue.Follower.ScrollBox, SkinDungeonListRow)
    end

    S:HandleButton(_G.LFDQueueFramePartyBackfillBackfillButton)
    S:HandleButton(_G.LFDQueueFramePartyBackfillNoBackfillButton)
end

local function SkinRaidFinder(S)
    local frame = _G.RaidFinderFrame
    local queue = _G.RaidFinderQueueFrame
    if not frame or not queue then return end

    frame:NCStripTextures('Keyed')
    queue:NCStripTextures()

    SkinRoleButtons(S,
        _G.RaidFinderQueueFrameRoleButtonTank,
        _G.RaidFinderQueueFrameRoleButtonHealer,
        _G.RaidFinderQueueFrameRoleButtonDPS,
        _G.RaidFinderQueueFrameRoleButtonLeader)

    S:HandleDropdownButton(queue.SelectionDropdown)

    local scroll = _G.RaidFinderQueueFrameScrollFrame --[[@as NUIScrollFrame]]
    if scroll then
        S:HandleTrimScrollBar(scroll.ScrollBar)
        SkinRewardsPanel(S, scroll)
    end

    S:HandleButton(_G.RaidFinderFrameFindRaidButton)
    S:HandleButton(_G.RaidFinderQueueFramePartyBackfillBackfillButton)
    S:HandleButton(_G.RaidFinderQueueFramePartyBackfillNoBackfillButton)
end

local function SkinScenarioFinder(S)
    local frame = _G.ScenarioFinderFrame
    local queue = _G.ScenarioQueueFrame
    if not frame or not queue then return end

    frame:NCStripTextures('Keyed')
    -- ScenarioQueueFrame_SetType re-textures Bg the same way.
    queue:NCStripTextures('ClearHide')

    S:HandleDropdownButton(queue.Dropdown)
    S:HandleButton(_G.ScenarioQueueFrameFindGroupButton)

    local random = queue.Random and queue.Random.ScrollFrame --[[@as NUIScrollFrame]]
    if random then
        S:HandleTrimScrollBar(random.ScrollBar)
        SkinRewardsPanel(S, random)
    end
    if queue.Specific and queue.Specific.ScrollFrame then
        queue.Specific.ScrollFrame:NCStripTextures()
        S:HandleTrimScrollBar(queue.Specific.ScrollBar)
        S:HookScrollBoxChildren(queue.Specific.ScrollFrame, SkinDungeonListRow)
    end
end

-- Dialogs and popups --

---@param frame Frame? A DialogBorderTemplate window
local function SkinDialog(S, frame)
    if not frame then return end

    frame:NCStripTextures('Keyed')
    S:CreatePanelBackdrop(frame)
end

---@param dialog LFGDungeonReadyDialog|PVPReadyDialog
---@param closeButton Button
local function SkinReadyDialog(S, dialog, closeButton)
    SkinDialog(S, dialog)
    -- Every proposal swaps in that dungeon's or battleground's art
    dialog.background:NCStripTextures('ClearHide')
    S:HandleButton(dialog.enterButton)
    S:HandleButton(dialog.leaveButton)
    S:HandleCloseButton(closeButton, dialog)
end

local function SkinDialogs(S)
    local application = _G.LFGListApplicationDialog
    if application then
        SkinDialog(S, application)
        SkinInputScroll(S, application.Description --[[@as NUIScrollFrame]])
        S:HandleButton(application.SignUpButton)
        S:HandleButton(application.CancelButton)
        SkinRoleButtons(S, application.TankButton, application.HealerButton, application.DamagerButton)
    end

    local invite = _G.LFGListInviteDialog
    if invite then
        SkinDialog(S, invite)
        S:HandleButton(invite.AcceptButton)
        S:HandleButton(invite.DeclineButton)
        S:HandleButton(invite.AcknowledgeButton)
    end

    local popup = _G.LFGInvitePopup
    if popup then
        SkinDialog(S, popup)
        for _, roleButton in ipairs(popup.RoleButtons or {}) do
            SkinRoleButton(S, roleButton --[[@as NUIRoleButton]])
        end
        S:HandleButton(_G.LFGInvitePopupAcceptButton)
        S:HandleButton(_G.LFGInvitePopupDeclineButton)
    end

    local rolePoll = _G.RolePollPopup
    if rolePoll then
        SkinDialog(S, rolePoll)
        SkinRoleButtons(S,
            _G.RolePollPopupRoleButtonTank,
            _G.RolePollPopupRoleButtonHealer,
            _G.RolePollPopupRoleButtonDPS)
        S:HandleButton(rolePoll.acceptButton)
        S:HandleCloseButton(_G.RolePollPopupCloseButton, rolePoll)
    end

    local status = _G.LFGDungeonReadyStatus
    if status then
        SkinDialog(S, status)
        S:HandleCloseButton(_G.LFGDungeonReadyStatusCloseButton, status)
    end

    SkinReadyDialog(S, _G.LFGDungeonReadyDialog, _G.LFGDungeonReadyDialogCloseButton)
    SkinReadyDialog(S, _G.PVPReadyDialog, _G.PVPReadyDialogCloseButton)

    -- Brawl and Solo Shuffle share the PvP ready popup.
    local pvpStatus = _G.ReadyStatus
    if pvpStatus then
        SkinDialog(S, pvpStatus)
        S:HandleCloseButton(pvpStatus.CloseButton, pvpStatus)
    end
end

-- PVEFrame shell --

local selectedGroupIndex

local function UpdateGroupButtonLabels()
    local groupFinder = _G.GroupFinderFrame
    if not groupFinder then return end

    local index = 1
    local button = groupFinder['groupButton' .. index]
    while button do
        PaintGroupLabel(button, button.name, index == selectedGroupIndex)
        index = index + 1
        button = groupFinder['groupButton' .. index]
    end
end

---@param index number
local function OnGroupButtonSelected(index)
    selectedGroupIndex = index
    UpdateGroupButtonLabels()
end

local function SkinShell(S)
    local frame = _G.PVEFrame
    if not frame then return end

    S:HandlePortraitFrame(frame)

    -- The shadows come back whenever the Mythic+ tab is toggled, so clearing is not enough.
    if frame.shadows then
        frame.shadows:NCStripTextures('Kill')
    end

    S:HandleTabRow('PVEFrameTab', frame, true)

    local groupFinder = _G.GroupFinderFrame
    if not groupFinder then return end

    local index = 1
    local button = groupFinder['groupButton' .. index]
    while button do
        SkinGroupButton(S, button, button.icon, button.name)
        index = index + 1
        button = groupFinder['groupButton' .. index]
    end

    -- The labels are plain regions, so the button mixin never sees them, recolor via the parent.
    groupFinder.NUIUpdateSkinColors = UpdateGroupButtonLabels
    S:RegisterSkinned(groupFinder)

    selectedGroupIndex = groupFinder.selectionIndex
    UpdateGroupButtonLabels()
    hooksecurefunc('GroupFinderFrame_SelectGroupButton', OnGroupButtonSelected)
    hooksecurefunc('GroupFinderFrameButton_SetEnabled', UpdateGroupButtonLabels)
end

Skinning:RegisterSkin(nil, 'GroupFinder', function(S)
    SkinShell(S)

    SkinDungeonFinder(S)
    SkinRaidFinder(S)
    SkinScenarioFinder(S)
    SkinDialogs(S)

    local frame = _G.LFGListFrame
    if frame then
        SkinCategorySelection(S, frame.CategorySelection)
        SkinEntryCreation(S, frame.EntryCreation)
        SkinApplicationViewer(S, frame.ApplicationViewer)
        SkinSearchPanel(S, frame.SearchPanel)

        local nothing = frame.NothingAvailable and frame.NothingAvailable.Inset
        if nothing then
            nothing:NCStripTextures('Keyed')
            S:CreatePanelBackdrop(nothing, 'Transparent')
        end

        hooksecurefunc('LFGListCategorySelection_AddButton', UpdateCategoryButton)
        hooksecurefunc('LFGListApplicationViewer_UpdateApplicant', UpdateApplicant)
        hooksecurefunc('LFGListSearchEntry_Update', UpdateSearchEntry)
    end

    -- Shared by the dungeon, raid and scenario reward panels.
    hooksecurefunc('LFGRewardsFrame_SetItemButton', UpdateRewardItem)

    -- LFGInvitePopup_Update re-textures its role boxes on every invite, undoing the skin.
    hooksecurefunc('SetCheckButtonIsRadio', ReapplyCheckBox)
end)

-- Season notices --

-- Its parchment colors are black and dark red, unreadable on our panel
---@param text FontString
local function LightenNoticeText(text)
    Skinning:HandleOutlineFont(text)
    text:SetTextColor(1, 1, 1)
end

---@param notice ChallengesFrame_SeasonChangeNoticeFrame|PVPSeasonChangesNoticeTemplate
local function SkinSeasonNotice(S, notice)
    notice:NCStripTextures('Keyed')
    S:CreatePanelBackdrop(notice, nil, nil, true)
    S:HandleButton(notice.Leave)
    S:HandleOutlineFont(notice.NewSeason)
    notice.NewSeason:SetTextColor(NORMAL_FONT_COLOR:GetRGB())
end

-- Mythic+ tab --

---@param frame NUIAffixHolder Affix holder, either the keystone frame or the weekly info child
---@param iconSize number? Resize the affix frames.
local function SkinAffixes(S, frame, iconSize)
    local container = frame.AffixesContainer or frame
    local affixes = container.Affixes
    if not affixes then return end

    for _, affix in ipairs(affixes) do
        if not affix.NUISkinned then
            affix.NUISkinned = true

            if affix.Border then affix.Border:NCStripTextures() end
            if affix.CircleMask then affix.CircleMask:Hide() end

            S:HandleIcon(affix.Portrait, true)
        end

        if iconSize then
            affix:NCSetSize(iconSize, iconSize)
            -- The template insets the portrait by a pixel a side, which is where our border lands.
            if affix.Portrait then affix.Portrait:NCSetSize(iconSize - 2, iconSize - 2) end
        end

        if affix.Percent then
            local size = (affix.info and affix.info.pct > 999) and S.db.FontMediumSize or S.db.FontLargeSize
            affix.Percent:SetFontStyle(S.db, size)
        end
    end

    -- The layout frame placed them from their old sizes, so it has to run again after the resize.
    if iconSize and container.Layout then container:Layout() end
end

---Take control over the positioning and sizing of dungeon icons within the challenges frame.
---@param frame ChallengesFrame
local function LineUpDungeonIcons(frame)
    local icons = frame.DungeonIcons
    local num = icons and #icons or 0
    if num == 0 or not frame.WeeklyInfo then return end

    local rowWidth = frame.WeeklyInfo:GetWidth()
    local size = (rowWidth - DUNGEON_ICON_GAP * num) / num

    for i = 1, num do
        local icon = icons[i]

        icon:NCSetSize(size, size)
        if icon.Icon then icon.Icon:NCSetSize(size, size) end

        icon:ClearAllPoints()
        if i == 1 then
            icon:NCSetPoint('BOTTOMLEFT', frame, 'BOTTOM', -rowWidth / 2, 5)
        else
            icon:NCSetPoint('LEFT', icons[i - 1], 'RIGHT', DUNGEON_ICON_GAP, 0)
        end
    end
end

---BigWigs' keyless score string, matched on its font so its dungeon name string is never taken.
---@param icon ChallengesDungeonIconFrameTemplate
---@return FontString?
local function FindScoreText(icon)
    local scoreFont = _G.SystemFont_Huge1_Outline
    local regions = { icon:GetRegions() }

    for i = 1, #regions do
        local region = regions[i]
        if region ~= icon.HighestLevel and region:GetObjectType() == 'FontString' then
            local text = region --[[@as FontString]]
            if text:GetFontObject() == scoreFont then
                return text
            end
        end
    end
end

---@param text FontString
---@param isLevel boolean? keystone level, tiered by level rather than by score
local function PaintScoreColor(text, isLevel)
    if text.NUIPainting then return end

    local value = tonumber(strmatch(text:GetText() or '', '%d+'))
    if not value then return end

    local color
    if isLevel then
        color = C_ChallengeMode.GetKeystoneLevelRarityColor(value)
    else
        color = C_ChallengeMode.GetSpecificDungeonOverallScoreRarityColor(value)
    end
    if not color then return end

    text.NUIPainting = true
    text:SetTextColor(color.r, color.g, color.b)
    text.NUIPainting = false
end

---Blizzard and BigWigs both repaint after any Update hook, so follow the strings' own setters.
---@param text FontString?
---@param isLevel boolean?
local function TakeOverScoreText(text, isLevel)
    if not text or text.NUIScoreHooked then return end
    text.NUIScoreHooked = true

    -- Off the shared font object, which BlizzardFonts gives slug, onto our own without it.
    text:SetFontStyle(Skinning.db, DUNGEON_ICON_TEXT_SIZE)
    text:SetShadowOffset(0, 0) -- the string's own shadow, a font object swap never clears it
    text:SetShadowColor(0, 0, 0, 0)

    -- BigWigs clears the text before it sets it, so the color only lands off the SetText pass.
    hooksecurefunc(text, 'SetText', function(self) PaintScoreColor(self, isLevel) end)
    hooksecurefunc(text, 'SetTextColor', function(self) PaintScoreColor(self, isLevel) end)
    PaintScoreColor(text, isLevel)
end

local function UpdateDungeonIcons(frame)
    local S = Skinning

    for _, icon in ipairs(frame.DungeonIcons or {}) do
        if not icon.NUISkinned then
            icon.NUISkinned = true

            icon:NCStripTextures('Atlas', 'ChallengeMode-DungeonIconFrame')
            S:HandleIcon(icon.Icon, true)
            TakeOverScoreText(icon.HighestLevel, true)
        end

        -- BigWigs builds its score string in its own OnShow hook, after Blizzard's Update.
        if not icon.NUIScoreText then
            icon.NUIScoreText = FindScoreText(icon)
            TakeOverScoreText(icon.NUIScoreText)
        end
    end

    -- Update re-runs LineUpFrames every pass, so the row has to be redone every pass too.
    LineUpDungeonIcons(frame)
end

Skinning:RegisterSkin('Blizzard_ChallengesUI', 'GroupFinder', function(S)
    local frame = _G.ChallengesFrame
    frame:DisableDrawLayer('BACKGROUND')
    hooksecurefunc(frame, 'Update', UpdateDungeonIcons)

    -- One more pass once BigWigs' OnShow hook has built its score strings
    frame:HookScript('OnShow', function(self)
        After(0, function() UpdateDungeonIcons(self) end)
    end)

    UpdateDungeonIcons(frame)

    _G.ChallengesFrameInset:NCStripTextures('Keyed')

    local weeklyFrame = frame.WeeklyInfo
    weeklyFrame:ClearAllPoints()
    weeklyFrame:SetPoint('TOPLEFT', frame, 'TOPLEFT', 0, 0)
    hooksecurefunc(weeklyFrame, 'SetUp', function(info)
        SkinAffixes(S, info.Child, WEEKLY_AFFIX_SIZE)
    end)
    SkinAffixes(S, weeklyFrame.Child, WEEKLY_AFFIX_SIZE)

    local notice = frame.SeasonChangeNoticeFrame
    SkinSeasonNotice(S, notice)
    LightenNoticeText(notice.SeasonDescription)
    LightenNoticeText(notice.SeasonDescription2)
    LightenNoticeText(notice.SeasonDescription3)

    local keystone = _G.ChallengesKeystoneFrame
    S:CreatePanelBackdrop(keystone)
    S:HandleButton(keystone.StartButton)
    S:HandleCloseButton(keystone.CloseButton, keystone)
    S:HandleIcon(keystone.KeystoneSlot.Texture, false)
    hooksecurefunc(keystone, 'OnKeystoneSlotted', function(self) SkinAffixes(S, self) end)

    -- Most of the keystone art stays, it reads better than a bare panel
    hooksecurefunc(keystone, 'Reset', function(keyFrame)
        keyFrame:GetRegions():SetAlpha(0)
        keyFrame.InstructionBackground:SetAlpha(0)
        keyFrame.SlotBG:Hide()
        keyFrame.Divider:Hide()
    end)
end)

-- PvP tab --

local ROLE_CHECK_OFFSET = -4
local CONQUEST_REWARD_GAP = 4
local REWARD_BADGE_SIZE = 16

local selectedCategoryIndex

local function UpdateCategoryLabels()
    for index, button in ipairs(_G.PVPQueueFrame.CategoryButtons) do
        PaintGroupLabel(button, button.Name, index == selectedCategoryIndex)
    end
end

---@param index number
local function OnCategorySelected(index)
    selectedCategoryIndex = index
    UpdateCategoryLabels()
end

-- Every round icon here, squared and without its ring
---@param icon Texture
---@param checkMark Texture? Kept, it marks an earned reward
local function SkinRoundIcon(S, icon, checkMark)
    S:RemoveIconMasks(icon)

    icon.ncNoStrip = true
    if checkMark then
        checkMark.ncNoStrip = true
    end
    icon:GetParent():NCStripTextures()

    S:HandleIcon(icon, true)
end

-- The fill's atlas is set on every update, by season, week or cap
---@param bar PVPConquestBarTemplate
local function PaintConquestBar(bar)
    bar:SetStatusBarTexture(NRSKNUI.Media.Statusbars.NorskenUI)

    -- The atlas leaves its crop and tiling behind
    local fill = bar:GetStatusBarTexture()
    fill:SetTexCoord(0, 1, 0, 1)
    fill:SetHorizTile(false)
    bar:SetStatusBarColor(Skinning:GetAccentColor())
end

---@param panel HonorFrame|ConquestFrame|TrainingGroundsFrame
---@param joinButton Button
local function SkinQueuePanel(S, panel, joinButton)
    panel.Inset:NCStripTextures('Keyed')
    S:HandleButton(joinButton)

    for _, roleIcon in ipairs(panel.RoleList.RoleIcons) do
        SkinRoleButton(S, roleIcon)
        -- Hung past the icon, it's small enough for the box to cover half of it
        roleIcon.checkButton:NCSetPoint('BOTTOMLEFT', roleIcon, 'BOTTOMLEFT', ROLE_CHECK_OFFSET, 0)
    end

    local bar = panel.ConquestBar
    S:HandleStatusBar(bar)
    hooksecurefunc(bar, 'Update', PaintConquestBar)

    -- Its ring overlapped the bar's end
    local reward = bar.Reward
    SkinRoundIcon(S, reward.Icon, reward.CheckMark)
    reward:ClearAllPoints()
    reward:NCSetPoint('LEFT', bar, 'RIGHT', CONQUEST_REWARD_GAP, 0)
end

-- Cleared in place, as the rows and shadows hang off the art
---@param art Texture
---@param shadow Frame
local function ClearPanelArt(art, shadow)
    art:NCStripTextures('ClearHide')
    shadow:NCStripTextures()
end

---@param row Button
---@param selected Texture Blizzard only shows and hides it
local function SkinQueueRow(S, row, selected)
    row:NCStripTextures()
    local backdrop = S:CreatePanelBackdrop(row, nil, nil, true)
    S:AddHighlight(row)
    S:HandleSelectedRow(selected, backdrop)
end

---@param row PVPCasualStandardButtonTemplate|PVPRatedActivityButtonTemplate
local function SkinActivityRow(S, row)
    SkinQueueRow(S, row, row.SelectedTexture)

    local reward = row.Reward
    SkinRoundIcon(S, reward.Icon)

    -- The bonus badges share the icon's top right corner, only one shows at a time
    for _, badge in ipairs({ reward.EnlistmentBonus, reward.RoleShortageBonus }) do
        SkinRoundIcon(S, badge.Icon)
        badge:NCSetSize(REWARD_BADGE_SIZE, REWARD_BADGE_SIZE)
        badge:ClearAllPoints()
        badge:NCSetPoint('CENTER', reward.Icon, 'TOPRIGHT', 0, 0)
        badge.Icon:ClearAllPoints()
        badge.Icon:SetAllPoints(badge)
    end
end

---@param row PVPInstanceListEntryButtonTemplate
local function SkinInstanceRow(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    -- Already showing its battleground by the time the list hands the row out
    row.Icon.ncNoStrip = true
    SkinQueueRow(Skinning, row, row.SelectedTexture)
    Skinning:HandleIcon(row.Icon, true)
end

---@param S SkinningModule
local function SkinHonorInset(S)
    local inset = _G.PVPQueueFrame.HonorInset
    inset:NCStripTextures('Keyed')
    -- Its atlas is set again on every tab
    inset.Background:NCStripTextures('ClearHide')

    local reward = inset.RatedPanel.SeasonRewardFrame
    SkinRoundIcon(S, reward.Icon, reward.CheckMark)
    S:HandleButton(inset.PlunderstormPanel.PlunderstoreButton)
end

---@param S SkinningModule
local function SkinSeasonPopup(S)
    local popup = _G.PVPQueueFrame.NewSeasonPopup
    SkinSeasonNotice(S, popup)
    SkinRoundIcon(S, popup.SeasonRewardFrame.Icon, popup.SeasonRewardFrame.CheckMark)
    LightenNoticeText(popup.SeasonDescriptionHeader)
    LightenNoticeText(popup.SeasonRewardText)

    -- Its other lines are made as a season needs them
    popup:HookScript('OnShow', function(self)
        for _, text in ipairs(self.SeasonDescriptions) do
            LightenNoticeText(text)
        end
    end)
end

Skinning:RegisterSkin('Blizzard_PVPUI', 'GroupFinder', function(S)
    local queue = _G.PVPQueueFrame

    for _, button in ipairs(queue.CategoryButtons) do
        SkinGroupButton(S, button, button.Icon, button.Name)
    end

    queue.NUIUpdateSkinColors = UpdateCategoryLabels
    S:RegisterSkinned(queue)

    UpdateCategoryLabels()
    hooksecurefunc('PVPQueueFrame_SelectButton', OnCategorySelected)
    hooksecurefunc('PVPQueueFrame_SetCategoryButtonState', UpdateCategoryLabels)

    -- Quick Match
    local honor = _G.HonorFrame
    local bonus = honor.BonusFrame
    SkinQueuePanel(S, honor, honor.QueueButton)
    S:HandleDropdownButton(honor.TypeDropdown)
    ClearPanelArt(bonus.WorldBattlesTexture, bonus.ShadowOverlay)
    SkinActivityRow(S, bonus.RandomBGButton)
    SkinActivityRow(S, bonus.RandomEpicBGButton)
    SkinActivityRow(S, bonus.Arena1Button)
    SkinActivityRow(S, bonus.BrawlButton)
    SkinActivityRow(S, bonus.BrawlButton2)
    S:HookScrollBoxChildren(honor.SpecificScrollBox, SkinInstanceRow)
    S:HandleTrimScrollBar(honor.SpecificScrollBar)

    -- Rated
    local conquest = _G.ConquestFrame
    SkinQueuePanel(S, conquest, conquest.JoinButton)
    ClearPanelArt(conquest.RatedBGTexture, conquest.ShadowOverlay)
    SkinActivityRow(S, conquest.RatedSoloShuffle)
    SkinActivityRow(S, conquest.RatedBGBlitz)
    SkinActivityRow(S, conquest.Arena2v2)
    SkinActivityRow(S, conquest.Arena3v3)
    SkinActivityRow(S, conquest.RatedBG)
    for _, message in ipairs({ conquest.NoSeason, conquest.Disabled }) do
        message:NCStripTextures()
        S:CreatePanelBackdrop(message, nil, nil, true)
    end

    -- Training Grounds
    local training = _G.TrainingGroundsFrame
    local trainingBonus = training.BonusTrainingGroundList
    local trainingList = training.SpecificTrainingGroundList
    SkinQueuePanel(S, training, training.QueueButton)
    S:HandleDropdownButton(training.TypeDropdown)
    ClearPanelArt(trainingBonus.WorldBattlesTexture, trainingBonus.ShadowOverlay)
    for _, row in ipairs(trainingBonus.BonusTrainingGroundButtons) do
        SkinActivityRow(S, row)
    end
    S:HookScrollBoxChildren(trainingList.ScrollBox, SkinInstanceRow)
    S:HandleTrimScrollBar(trainingList.ScrollBar)

    -- Plunderstorm, its art stays as it's drawn for the event
    local plunderstorm = _G.PlunderstormFrame
    plunderstorm.Inset:NCStripTextures('Keyed')
    S:HandleButton(plunderstorm.StartQueue)

    SkinHonorInset(S)
    SkinSeasonPopup(S)
end)
