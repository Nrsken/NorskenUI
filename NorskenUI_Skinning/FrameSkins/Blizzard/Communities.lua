---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')
local ROW_STAR_X = Skinning.ROW_STAR_X
local ROW_STAR_Y = Skinning.ROW_STAR_Y

local hooksecurefunc = hooksecurefunc
local ipairs = ipairs

-- Blizzard's check boxes pad their art inside the button
local CHECK_INSET = 4

---@param S SkinningModule
---@param frame TooltipBackdropTemplate
local function SkinTooltipPanel(S, frame)
    frame.NineSlice:NCStripTextures()
    S:CreatePanelBackdrop(frame, nil, nil, true)
end

-- A community's round avatar as a square icon
---@param icon Texture
---@param ring Texture
local function SkinAvatar(icon, ring)
    ring:SetAlpha(0)
    Skinning:RemoveIconMasks(icon)
    Skinning:HandleIcon(icon, true, icon:GetAtlas() ~= nil)
end

-- Headers come from a pool every time the columns change
---@param S SkinningModule
---@param display ColumnDisplayTemplate
local function SkinColumns(S, display)
    display:NCStripTextures()

    local function SkinHeaders()
        for header in display.columnHeaders:EnumerateActive() do
            S:HandleButton(header)
        end
    end
    hooksecurefunc(display, 'LayoutColumns', SkinHeaders)
    SkinHeaders()
end

---@param row Button
local function SkinPlainRow(row)
    row:SetHighlightTexture(NRSKNUI.ClearTexture)
    Skinning:AddHighlight(row)
end

-- Window header --

-- In line with the chat pane's left edge
local STREAM_DROPDOWN_X_OFFSET = 191
local STREAM_DROPDOWN_Y_OFFSET = -31

-- Blizzard's avatar and tabard move onto our tab, still shown and hidden by Blizzard
---@param frame CommunitiesFrame
local function MovePortrait(frame)
    local overlay = frame.PortraitOverlay
    local portrait = overlay.Portrait
    local background = overlay.TabardBackground
    local emblem = overlay.TabardEmblem
    local header = frame.NUIHeader
    local slot = header.NUIIconTexture

    Skinning:RemoveIconMasks(portrait)
    for _, texture in ipairs({ portrait, background, emblem }) do
        texture:SetParent(header.NUIIcon)
        texture:ClearAllPoints()
    end
    portrait:SetAllPoints(slot)

    -- Blizzard only colors it from here on
    background:SetTexture(NRSKNUI.WhiteTexture)
    background:SetTexCoord(0, 1, 0, 1)
    background:SetAllPoints(slot)

    -- Blizzard sets its width from its height
    emblem:NCSetPoint('CENTER', slot, 'CENTER', 0, 0)
    emblem:NCSetHeight(header.NUIIcon:GetHeight() - 2)

    local function ZoomPortrait()
        portrait:NCSetZoom()
    end
    hooksecurefunc(frame, 'UpdatePortrait', ZoomPortrait)
    ZoomPortrait()

    -- Hidden while the window is minimized
    local function OnMaximized()
        header:NUISetIconShown(true)
        frame.StreamDropdown:NCSetPoint('TOPLEFT', frame, 'TOPLEFT', STREAM_DROPDOWN_X_OFFSET, STREAM_DROPDOWN_Y_OFFSET)
    end
    hooksecurefunc(overlay, 'Show', OnMaximized)
    hooksecurefunc(overlay, 'Hide', function() header:NUISetIconShown(false) end)
    if overlay:IsShown() then
        OnMaximized()
    else
        header:NUISetIconShown(false)
    end
end

local CALENDAR_TEXTURE = NRSKNUI.MediaPath .. 'GUITextures\\calendar.tga'

---@param button Button
local function SkinCalendarButton(button)
    local normal = button:GetNormalTexture()
    local pushed = button:GetPushedTexture()
    local highlight = button:GetHighlightTexture()

    for _, texture in ipairs({ normal, pushed, highlight }) do
        texture:SetTexture(CALENDAR_TEXTURE)
        texture:SetTexCoord(0, 1, 0, 1)
        texture:NCSetInside(button, 2, 2)
    end
    pushed:SetVertexColor(0.6, 0.6, 0.6)
    -- Blizzard's highlight blends with ADD, so the art brightens itself
    highlight:SetAlpha(0.3)
end

-- Community list --

local LIST_PANEL_SIDE_INSET = 4
local LIST_PANEL_TOP_INSET = 2
local LIST_ICON_SIZE = 38
local LIST_ICON_X_OFFSET = 11
local LIST_ICON_Y_OFFSET = -15

-- Blizzard sets the art again on every row it fills
---@param row CommunitiesListEntryTemplate
local function UpdateListRow(row)
    local icon = row.Icon
    local selection = row.Selection
    ---@cast selection Texture & SkinnedAccentFillMixin
    selection:NUIUpdateSkinColors()
    if not icon:GetAtlas() then
        icon:NCSetZoom()
    end

    -- The guild finder's row shows its tabard without an emblem, behind a faction icon
    local hasTabard = row.GuildTabardEmblem:IsShown()
    row.GuildTabardBackground:SetAlpha(hasTabard and 1 or 0)
    icon.NUIBackdrop:SetShown(hasTabard or row.IconRing:IsShown())
end

---@param row CommunitiesListEntryTemplate
local function SkinListRow(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    local backdrop = Skinning:CreatePanelBackdrop(row, nil, nil, true)
    ---@cast backdrop -nil
    backdrop:ClearAllPoints()
    backdrop:NCSetPoint('TOPLEFT', row, 'TOPLEFT', LIST_PANEL_SIDE_INSET, -LIST_PANEL_TOP_INSET)
    backdrop:NCSetPoint('BOTTOMRIGHT', row, 'BOTTOMRIGHT', -LIST_PANEL_SIDE_INSET, LIST_PANEL_TOP_INSET)

    local selection = row.Selection
    row.Background:SetAlpha(0)
    row:SetHighlightTexture(NRSKNUI.ClearTexture)
    Skinning:HandleSelectedRow(selection, backdrop)
    Skinning:AddHighlight(row, selection)

    -- Blizzard fades it in and out on a community just joined
    local flash = row.NewCommunityFlash
    flash:SetBlendMode('BLEND')
    flash:ClearAllPoints()
    flash:SetAllPoints(selection)
    Skinning:HandleAccentFill(flash, Skinning.SELECTED_FILL_ALPHA)

    local icon = row.Icon
    SkinAvatar(icon, row.IconRing)
    Skinning:PlaceFavorite(row.FavoriteIcon, icon.NUIBackdrop, ROW_STAR_X, ROW_STAR_Y)
    row.FavoriteIcon:SetScale(1)

    -- The guild's tabard as a square icon, Blizzard only colors its background
    local tabard = row.GuildTabardBackground
    tabard:SetTexture(NRSKNUI.WhiteTexture)
    tabard:SetTexCoord(0, 1, 0, 1)
    tabard:ClearAllPoints()
    tabard:NCSetPoint('TOPLEFT', row, 'TOPLEFT', LIST_ICON_X_OFFSET, LIST_ICON_Y_OFFSET)
    tabard:NCSetSize(LIST_ICON_SIZE, LIST_ICON_SIZE)
    row.GuildTabardBorder:NCStripTextures()

    local emblem = row.GuildTabardEmblem
    emblem:ClearAllPoints()
    emblem:NCSetPoint('CENTER', tabard, 'CENTER', 0, 0)
    emblem:NCSetHeight(LIST_ICON_SIZE)

    hooksecurefunc(row, 'Init', UpdateListRow)
    UpdateListRow(row)
end

---@param S SkinningModule
---@param list CommunitiesListFrameTemplate
local function SkinCommunitiesList(S, list)
    list:NCStripTextures('Keyed')
    S:HandleTrimScrollBar(list.ScrollBar)
    S:HookScrollBoxChildren(list.ScrollBox, SkinListRow)
end

-- Chat --

-- Ends the pane above the edit box, which Blizzard's inset runs behind
local CHAT_PANE_BOTTOM_OFFSET = 24
-- The input art is 32 high and would touch the buttons under it
local CHAT_INPUT_LEFT_OFFSET = -6
local CHAT_INPUT_RIGHT_OFFSET = 7
local CHAT_INPUT_TOP_OFFSET = -3
local CHAT_INPUT_BOTTOM_OFFSET = 7

---@param editBox NUISkinnedEditBox
local function FitChatInput(editBox)
    local backdrop = editBox.NUIBackdrop
    backdrop:ClearAllPoints()
    backdrop:NCSetPoint('TOPLEFT', editBox, 'TOPLEFT', CHAT_INPUT_LEFT_OFFSET, CHAT_INPUT_TOP_OFFSET)
    backdrop:NCSetPoint('BOTTOMRIGHT', editBox, 'BOTTOMRIGHT', CHAT_INPUT_RIGHT_OFFSET, CHAT_INPUT_BOTTOM_OFFSET)

    -- Text centers between its insets, so this lifts it to the panel's middle
    local left, right, top, bottom = editBox:GetTextInsets()
    editBox:SetTextInsets(left, right, top, bottom + CHAT_INPUT_TOP_OFFSET + CHAT_INPUT_BOTTOM_OFFSET)
end

---@param S SkinningModule
---@param frame CommunitiesFrame
local function SkinChat(S, frame)
    local chat = frame.Chat
    local inset = chat.InsetFrame
    S:StripInset(inset)
    local pane = S:CreatePaneBackdrop(inset)
    pane:ClearAllPoints()
    pane:NCSetPoint('TOPLEFT', inset, 'TOPLEFT', 0, 0)
    pane:NCSetPoint('BOTTOMRIGHT', inset, 'BOTTOMRIGHT', 0, CHAT_PANE_BOTTOM_OFFSET)

    S:HandleTrimScrollBar(chat.ScrollBar)
    S:HandleButton(_G.JumpToUnreadButton)

    local editBox = frame.ChatEditBox
    S:HandleEditBox(editBox)
    -- HandleEditBox mixed the skinned fields in, which the checker can't follow
    S:WhenEditBoxFitted(editBox --[[@as NUISkinnedEditBox]], FitChatInput)
end

-- Members and applicants --

---@param row CommunitiesMemberListEntryTemplate
local function SkinMemberRow(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    row:SetNormalTexture(NRSKNUI.ClearTexture)
    SkinPlainRow(row)
    Skinning:HandleButton(row.CancelInvitationButton, nil, nil, true)

    -- Hidden rather than cleared, the icons and text are anchored to its left piece
    local header = row.ProfessionHeader
    header:NCStripTextures('Layer', { 'BACKGROUND', 'BORDER' })
    Skinning:CreatePanelBackdrop(header, nil, nil, true)
    Skinning:AddHighlight(header)
    Skinning:SetPlusMinusGlyph(header.CollapsedIcon, true)
    Skinning:SetPlusMinusGlyph(header.ExpandedIcon, false)
    Skinning:HandleIcon(header.Icon, true)
end

---@param row ClubFinderApplicantEntryTemplate
local function SkinApplicantRow(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    row:SetNormalTexture(NRSKNUI.ClearTexture)
    SkinPlainRow(row)
    Skinning:HandleButton(row.CancelInvitationButton, nil, nil, true)
    Skinning:HandleButton(row.InviteButton)
end

---@param S SkinningModule
---@param frame CommunitiesFrame
local function SkinMembers(S, frame)
    local members = frame.MemberList
    S:StripInset(members.InsetFrame)
    members.WatermarkFrame:SetAlpha(0)
    SkinColumns(S, members.ColumnDisplay)
    S:HandleCheckBox(members.ShowOfflineButton, CHECK_INSET)
    S:HandleTrimScrollBar(members.ScrollBar)
    S:HookScrollBoxChildren(members.ScrollBox, SkinMemberRow)

    local applicants = frame.ApplicantList
    S:StripInset(applicants.InsetFrame)
    SkinColumns(S, applicants.ColumnDisplay)
    S:HandleTrimScrollBar(applicants.ScrollBar)
    S:HookScrollBoxChildren(applicants.ScrollBox, SkinApplicantRow)

    -- The window for one guild member, beside the list
    local detail = frame.GuildMemberDetailFrame
    S:HandleDialog(detail)
    S:HandleCloseButton(detail.CloseButton, detail)
    S:HandleButton(detail.RemoveButton)
    S:HandleButton(detail.GroupInviteButton)
    S:HandleDropdownButton(detail.RankDropdown)
    SkinTooltipPanel(S, detail.NoteBackground)
    SkinTooltipPanel(S, detail.OfficerNoteBackground)
end

-- Guild perks and rewards --

local ICON_PANEL_GAP = 2
-- Clear of the panel's left line, Blizzard's sits against the icon
local REWARD_TEXT_OFFSET = 54
local REWARD_TEXT_WIDTH = 235

-- The icon in the row's left end, its border as high as the panel beside it
---@param row Button
---@param icon Texture
---@return Frame backdrop
local function SkinIconRow(row, icon)
    local size = row:GetHeight() - 4
    icon:ClearAllPoints()
    icon:NCSetPoint('LEFT', row, 'LEFT', 1, 0)
    icon:NCSetSize(size, size)
    Skinning:HandleIcon(icon, true)

    local backdrop = Skinning:CreatePanelBackdrop(row, nil, nil, true)
    ---@cast backdrop -nil
    backdrop:ClearAllPoints()
    backdrop:NCSetPoint('TOPLEFT', row, 'TOPLEFT', size + 1 + ICON_PANEL_GAP, 0)
    backdrop:NCSetPoint('BOTTOMRIGHT', row, 'BOTTOMRIGHT', 0, 0)
    return backdrop
end

---@param row CommunitiesGuildPerksButtonTemplate
local function SkinPerkRow(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    -- Hidden rather than cleared, the name is anchored to its left piece
    row:NCStripTextures('Layer', { 'BACKGROUND', 'BORDER' })
    row.NormalBorder:NCStripTextures()
    row.DisabledBorder:NCStripTextures()
    SkinIconRow(row, row.Icon)
end

---@param row CommunitiesGuildRewardsButtonTemplate
local function SkinRewardRow(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    row:SetNormalTexture(NRSKNUI.ClearTexture)
    row:SetHighlightTexture(NRSKNUI.ClearTexture)
    local backdrop = SkinIconRow(row, row.Icon)

    -- Dims a reward still locked
    local disabled = row.DisabledBG
    disabled:ClearAllPoints()
    disabled:NCSetInside(backdrop)
    Skinning:AddHighlight(row, disabled)

    row.Name:NCSetPoint('TOPLEFT', row, 'TOPLEFT', REWARD_TEXT_OFFSET, -7)
    row.SubText:NCSetPoint('LEFT', row, 'LEFT', REWARD_TEXT_OFFSET, -8)
    row.SubText:NCSetWidth(REWARD_TEXT_WIDTH)
end

---@param S SkinningModule
---@param benefits GuildBenefitsFrameTemplate
local function SkinBenefits(S, benefits)
    benefits:NCStripTextures('Layer', 'OVERLAY')

    local perks = benefits.Perks
    perks:NCStripTextures()
    S:HandleTrimScrollBar(perks.ScrollBar)
    S:HookScrollBoxChildren(perks.ScrollBox, SkinPerkRow)

    local rewards = benefits.Rewards
    rewards:NCStripTextures()
    S:HandleTrimScrollBar(rewards.ScrollBar)
    S:HookScrollBoxChildren(rewards.ScrollBox, SkinRewardRow)

    -- A plain frame with a fill Blizzard widens, its color is the reputation's own
    local bar = benefits.FactionFrame.Bar
    bar:NCStripTextures('Layer', 'BORDER')
    bar.BG:SetAlpha(0)
    bar.Shadow:SetAlpha(0)
    bar.Progress:SetTexture(NRSKNUI.Media.Statusbars.NorskenUI)

    -- The fill leaves Blizzard's border room around it
    local backdrop = S:CreatePanelBackdrop(bar, nil, nil, true)
    ---@cast backdrop -nil
    backdrop:ClearAllPoints()
    backdrop:NCSetPoint('TOPLEFT', bar, 'TOPLEFT', -1, -2)
    backdrop:NCSetPoint('BOTTOMRIGHT', bar, 'BOTTOMRIGHT', 0, 0)
end

-- Guild info and news --

---@param row CommunitiesGuildNewsButtonTemplate
local function SkinNewsRow(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    row.header:NCStripTextures()
    SkinPlainRow(row)
end

---@param S SkinningModule
---@param details GuildDetailsFrameTemplate
local function SkinDetails(S, details)
    details:NCStripTextures('Layer', 'OVERLAY')

    local info = details.Info
    info:NCStripTextures()
    S:CreatePlate(info, info.Header1)
    S:CreatePlate(info, _G.CommunitiesFrameGuildDetailsFrameInfoHeader3)
    S:HandleTrimScrollBar(info.MOTDScrollFrame.ScrollBar)
    S:HandleTrimScrollBar(info.DetailsFrame.ScrollBar)

    -- Without guild challenges Blizzard hides their header for good
    local challenges = S:CreatePlate(info, info.Header2)
    challenges:SetShown(info.Header2:IsShown())
    hooksecurefunc('CommunitiesGuildInfoFrame_HideChallenges', function() challenges:Hide() end)

    local news = details.News
    news:NCStripTextures()
    S:CreatePlate(news, news.Header)
    SkinPlainRow(news.GMImpeachButton)
    S:HandleTrimScrollBar(news.ScrollBar)
    S:HookScrollBoxChildren(news.ScrollBox, SkinNewsRow)

    -- One panel round the boss and the text under it
    local model = news.BossModel
    model:NCStripTextures()
    model.TextFrame:NCStripTextures()
    local backdrop = S:CreatePanelBackdrop(model)
    ---@cast backdrop -nil
    backdrop:NCSetPoint('BOTTOMRIGHT', model.TextFrame, 'BOTTOMRIGHT', 0, 0)
end

-- Guild and community finder --

---@param S SkinningModule
---@param frame ClubFinderRequestToJoinTemplate
local function SkinJoinRequest(S, frame)
    S:HandleDialog(frame)
    frame.MessageFrame:NCStripTextures('Layer', 'BACKGROUND')
    S:HandleInputScroll(frame.MessageFrame.MessageScroll)
    S:HandleButton(frame.Apply)
    S:HandleButton(frame.Cancel)

    -- One check box per spec, taken from a pool each time it opens
    hooksecurefunc(frame, 'Initialize', function(dialog)
        if not dialog.SpecsPool then return end

        for spec in dialog.SpecsPool:EnumerateActive() do
            S:HandleCheckBox(spec.Checkbox, CHECK_INSET)
        end
    end)
end

---@param S SkinningModule
---@param cards ClubFinderGuildCardsFrameTemplate
local function SkinGuildCards(S, cards)
    for _, card in ipairs(cards.Cards) do
        card.CardBackground:SetAlpha(0)
        S:CreatePanelBackdrop(card, nil, nil, true)
        S:HandleButton(card.RequestJoin)
    end
    S:HandleNextPrevButton(cards.PreviousPage, 'left')
    S:HandleNextPrevButton(cards.NextPage, 'right')
end

---@param row ClubFinderCommunitiesCardTemplate
local function SkinCommunityCard(row)
    -- Blizzard sets its avatar again on every fill
    row.CommunityLogo:NCSetZoom()
    if row.NUISkinned then return end
    row.NUISkinned = true

    row.Background:SetAlpha(0)
    SkinAvatar(row.CommunityLogo, row.LogoBorder)
    Skinning:CreatePanelBackdrop(row, nil, nil, true)
    SkinPlainRow(row)
end

---@param S SkinningModule
---@param cards ClubFinderCommunitiesCardFrameTemplate
local function SkinCommunityCards(S, cards)
    S:HandleTrimScrollBar(cards.ScrollBar)
    S:HookScrollBoxChildren(cards.ScrollBox, SkinCommunityCard)
end

---@param S SkinningModule
---@param finder ClubFinderGuildAndCommunityFrameTemplate
local function SkinFinder(S, finder)
    S:StripInset(finder.InsetFrame)
    S:StripBackground(finder.DisabledFrame)
    S:HandleSideTab(finder.ClubFinderSearchTab)
    S:HandleSideTab(finder.ClubFinderPendingTab)
    S:StackSideTabs({ finder.ClubFinderSearchTab, finder.ClubFinderPendingTab }, _G.CommunitiesFrame, false)

    local options = finder.OptionsList
    S:HandleDropdownButton(options.ClubFilterDropdown)
    S:HandleDropdownButton(options.ClubSizeDropdown)
    S:HandleDropdownButton(options.SortByDropdown)
    S:HandleEditBox(options.SearchBox)
    S:HandleButton(options.Search)
    for _, role in ipairs({ options.TankRoleFrame, options.HealerRoleFrame, options.DpsRoleFrame }) do
        S:HandleRoleCheckBox(role.Checkbox, role.Icon)
    end

    SkinGuildCards(S, finder.GuildCards)
    SkinGuildCards(S, finder.PendingGuildCards)
    SkinCommunityCards(S, finder.CommunityCards)
    SkinCommunityCards(S, finder.PendingCommunityCards)
    SkinJoinRequest(S, finder.RequestToJoinFrame)
end

-- Invitations --

---@param S SkinningModule
---@param frame CommunitiesInvitationFrameTemplate|ClubFinderInvitationsFrameTemplate
local function SkinInvitation(S, frame)
    frame:NCStripTextures('Layer', 'BACKGROUND')
    S:StripInset(frame.InsetFrame)
    SkinAvatar(frame.Icon, frame.IconRing)
    S:HandleButton(frame.AcceptButton)
    S:HandleButton(frame.DeclineButton)
end

---@param S SkinningModule
---@param frame CommunitiesFrame
local function SkinInvitations(S, frame)
    SkinInvitation(S, frame.InvitationFrame)
    SkinInvitation(S, frame.TicketFrame)

    local finder = frame.ClubFinderInvitationFrame
    SkinInvitation(S, finder)
    S:HandleButton(finder.ApplyButton)
    SkinJoinRequest(S, finder.RequestToJoinFrame)

    local warning = finder.WarningDialog
    S:HandleDialog(warning)
    S:HandleButton(warning.Accept)
    S:HandleButton(warning.Cancel)

    -- A guild shows its banner instead of the icon
    local icon = finder.Icon
    icon.NUIBackdrop:SetShown(icon:IsShown())
    hooksecurefunc(finder, 'DisplayInvitation', function()
        icon.NUIBackdrop:SetShown(icon:IsShown())
    end)
end

-- Notices --

---@param S SkinningModule
---@param frame CommunitiesFrame
local function SkinNotices(S, frame)
    local alert = frame.GuildNameAlertFrame
    alert:NCStripTextures('Layer', 'BACKGROUND')
    S:CreatePanelBackdrop(alert)
    S:AddHighlight(alert)

    for _, notice in ipairs({
        frame.GuildNameChangeFrame,
        frame.CommunityNameChangeFrame,
        frame.GuildPostingChangeFrame,
        frame.CommunityPostingChangeFrame,
    }) do
        notice:NCStripTextures('Layer', 'BACKGROUND')
        S:CreatePanelBackdrop(notice)
        S:HandleCloseButton(notice.CloseButton, notice)
        S:HandleButton(notice.Button)
    end
    S:HandleEditBox(frame.GuildNameChangeFrame.EditBox)
end

-- Dialogs --

---@param S SkinningModule
---@param dialog ClubsRecruitmentDialogTemplate|CommunitiesSettingsDialog
local function SkinPostingOptions(S, dialog)
    S:HandleCheckBox(dialog.ShouldListClub.Button, CHECK_INSET)
    S:HandleCheckBox(dialog.MaxLevelOnly.Button, CHECK_INSET)
    S:HandleCheckBox(dialog.MinIlvlOnly.Button, CHECK_INSET)
    S:HandleEditBox(dialog.MinIlvlOnly.EditBox)
    S:HandleDropdownButton(dialog.ClubFocusDropdown)
    S:HandleDropdownButton(dialog.LookingForDropdown)
    S:HandleDropdownButton(dialog.LanguageDropdown)
    S:HandleButton(dialog.Accept)
    S:HandleButton(dialog.Cancel)
end

---@param S SkinningModule
---@param dialog CommunitiesNotificationSettingsDialogTemplate
local function SkinNotificationSettings(S, dialog)
    local child = dialog.ScrollFrame.Child
    S:HandleDialog(dialog)
    dialog.Selector:NCStripTextures('ClearHide')
    S:HandleButton(dialog.Selector.OkayButton)
    S:HandleButton(dialog.Selector.CancelButton)
    S:HandleDropdownButton(dialog.CommunitiesListDropdown)
    S:HandleTrimScrollBar(dialog.ScrollFrame.ScrollBar)
    S:HandleCheckBox(child.QuickJoinButton, CHECK_INSET)
    S:HandleButton(child.NoneButton)
    S:HandleButton(child.AllButton)

    hooksecurefunc(dialog, 'Refresh', function(settings)
        for row in settings.buttonPool:EnumerateActive() do
            S:HandleCheckBox(row.ShowNotificationsButton)
            S:HandleCheckBox(row.HideNotificationsButton)
        end
    end)
end

---@param S SkinningModule
---@param frame CommunitiesFrame
local function SkinDialogs(S, frame)
    local recruitment = frame.RecruitmentDialog
    S:HandleDialog(recruitment)
    SkinPostingOptions(S, recruitment)
    recruitment.RecruitmentMessageFrame:NCStripTextures('Layer', 'BACKGROUND')
    S:HandleInputScroll(recruitment.RecruitmentMessageFrame.RecruitmentMessageInput)

    local stream = frame.EditStreamDialog
    S:HandleDialog(stream)
    S:HandleEditBox(stream.NameEdit)
    S:HandleInputScroll(stream.Description)
    S:HandleCheckBox(stream.TypeCheckbox)
    S:HandleButton(stream.Accept)
    S:HandleButton(stream.Delete)
    S:HandleButton(stream.Cancel)

    SkinNotificationSettings(S, frame.NotificationSettingsDialog)
end

---@param S SkinningModule
local function SkinSettings(S)
    local dialog = _G.CommunitiesSettingsDialog
    dialog.IconPreview.ncNoStrip = true
    S:HandleDialog(dialog)
    SkinAvatar(dialog.IconPreview, dialog.IconPreviewRing)
    S:HandleEditBox(dialog.NameEdit)
    S:HandleEditBox(dialog.ShortNameEdit)
    S:HandleButton(dialog.ChangeAvatarButton)
    S:HandleInputScroll(dialog.MessageOfTheDay)
    S:HandleInputScroll(dialog.Description)
    S:HandleCheckBox(dialog.CrossFactionToggle.CheckButton, CHECK_INSET)
    S:HandleCheckBox(dialog.AutoAcceptApplications.Button, CHECK_INSET)
    SkinPostingOptions(S, dialog)
    S:HandleButton(dialog.Delete)
end

---@param button AvatarButtonTemplate
local function SkinAvatarButton(button)
    local icon = button.Icon
    -- Blizzard sets its avatar again on every fill
    icon:NCSetZoom()
    if button.NUISkinned then return end
    button.NUISkinned = true

    Skinning:HandleIcon(icon, true)
    button:SetHighlightTexture(NRSKNUI.ClearTexture)
    Skinning:AddHighlight(button, icon)

    local selected = button.Selected
    selected:ClearAllPoints()
    selected:SetAllPoints(icon)
    Skinning:HandleAccentFill(selected, Skinning.SELECTED_FILL_ALPHA)
end

---@param S SkinningModule
local function SkinAvatarPicker(S)
    local picker = _G.CommunitiesAvatarPickerDialog
    S:HandleDialog(picker)
    picker.Selector:NCStripTextures('ClearHide')
    S:HandleButton(picker.Selector.OkayButton)
    S:HandleButton(picker.Selector.CancelButton)
    S:HandleTrimScrollBar(picker.ScrollBar)
    S:HookScrollBoxChildren(picker.ScrollBox, SkinAvatarButton)
end

---@param row CommunitiesTicketEntryTemplate
local function SkinTicketRow(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    row.Stripe:NCStripTextures()
    SkinPlainRow(row)
    Skinning:HandleButton(row.CopyLinkButton)
    Skinning:HandleButton(row.RevokeButton, nil, nil, true)
end

---@param S SkinningModule
local function SkinTicketManager(S)
    local dialog = _G.CommunitiesTicketManagerDialog
    dialog.Icon.ncNoStrip = true
    dialog.Separator.ncNoStrip = true
    S:HandleDialog(dialog)
    SkinAvatar(dialog.Icon, dialog.IconRing)
    S:HandleButton(dialog.LinkToChat)
    S:HandleButton(dialog.Copy)
    S:HandleDropdownButton(dialog.ExpiresDropdown)
    S:HandleDropdownButton(dialog.UsesDropdown)
    S:HandleButton(dialog.GenerateLinkButton)
    S:HandleButton(dialog.Close)

    -- Blizzard flips its arrow as the list opens and closes
    local maximize = dialog.MaximizeButton
    maximize.icon.ncNoStrip = true
    S:HandleButton(maximize)

    local manager = dialog.InviteManager
    manager.ArtOverlay:NCStripTextures()
    manager.ScrollBox.Background:NCStripTextures()
    SkinColumns(S, manager.ColumnDisplay)
    S:HandleTrimScrollBar(manager.ScrollBar)
    S:HookScrollBoxChildren(manager.ScrollBox, SkinTicketRow)
end

-- Guild text editor, log and news filters --

---@param S SkinningModule
---@param frame CommunitiesGuildTextEditFrame|CommunitiesGuildLogFrame
local function SkinTextWindow(S, frame)
    S:HandleDialog(frame)
    SkinTooltipPanel(S, frame.Container)
    S:HandleTrimScrollBar(frame.Container.ScrollFrame.ScrollBar)

    -- The X and the close button share one global name, only the second has text
    for _, child in ipairs({ frame:GetChildren() }) do
        if child:IsObjectType('Button') then
            ---@cast child Button
            if child:GetText() then
                S:HandleButton(child)
            else
                S:HandleCloseButton(child, frame)
            end
        end
    end
end

---@param S SkinningModule
local function SkinNewsFilters(S)
    local filters = _G.CommunitiesGuildNewsFiltersFrame
    S:HandleDialog(filters)
    S:HandleCloseButton(filters.CloseButton, filters)
    for _, check in ipairs(filters.GuildNewsFilterButtons) do
        S:HandleCheckBox(check, CHECK_INSET)
    end
end

Skinning:RegisterSkin('Blizzard_Communities', 'Communities', function(S)
    local frame = _G.CommunitiesFrame
    -- The window's strip reaches the portrait, which moves onto our header
    local overlay = frame.PortraitOverlay
    overlay.Portrait.ncNoStrip = true
    overlay.TabardBackground.ncNoStrip = true
    overlay.TabardEmblem.ncNoStrip = true
    S:HandlePortraitFrame(frame)
    MovePortrait(frame)

    -- Blizzard lays the metal border out again each time the window is maximized or minimized
    frame.NineSlice:NCBanish()

    local tabs = {
        frame.ChatTab,
        frame.RosterTab,
        frame.GuildBenefitsTab,
        frame.GuildInfoTab,
        frame.GuildPreferredPlaySettingsTab,
    }
    for _, tab in ipairs(tabs) do
        S:HandleSideTab(tab)
    end

    -- A community has fewer tabs than a guild
    local function StackTabs()
        S:StackSideTabs(tabs, frame, true)
    end
    hooksecurefunc(frame, 'UpdateCommunitiesTabs', StackTabs)
    StackTabs()

    SkinCalendarButton(frame.CommunitiesCalendarButton)

    S:HandleDropdownButton(frame.StreamDropdown)
    S:HandleDropdownButton(frame.GuildMemberListDropdown)
    S:HandleDropdownButton(frame.CommunityMemberListDropdown)
    S:HandleDropdownButton(frame.CommunitiesListDropdown)

    -- Only as big as its arrow
    local addToChat = frame.AddToChatButton
    S:HandleDropdownButton(addToChat)
    ---@cast addToChat NUIArrowButton
    addToChat.NUIArrow:ClearAllPoints()
    addToChat.NUIArrow:NCSetPoint('CENTER', addToChat, 'CENTER', 0, 0)

    local controls = frame.CommunitiesControlFrame
    S:HandleButton(frame.InviteButton)
    S:HandleButton(frame.GuildLogButton)
    S:HandleButton(controls.CommunitiesSettingsButton)
    S:HandleButton(controls.GuildControlButton)
    S:HandleButton(controls.GuildRecruitmentButton)

    local playSettings = frame.GuildPreferredPlaySettingsFrame
    S:HandleDropdownButton(playSettings.LocaleDropdown)
    S:HandleButton(playSettings.LocaleApplyButton)
    S:HandleDropdownButton(playSettings.DatacenterDropdown)
    S:HandleButton(playSettings.DatacenterApplyButton)

    SkinCommunitiesList(S, frame.CommunitiesList)
    SkinChat(S, frame)
    SkinMembers(S, frame)
    SkinBenefits(S, frame.GuildBenefitsFrame)
    SkinDetails(S, frame.GuildDetailsFrame)
    SkinFinder(S, frame.GuildFinderFrame)
    SkinFinder(S, frame.CommunityFinderFrame)
    SkinInvitations(S, frame)
    SkinNotices(S, frame)
    SkinDialogs(S, frame)

    SkinSettings(S)
    SkinAvatarPicker(S)
    SkinTicketManager(S)
    SkinTextWindow(S, _G.CommunitiesGuildTextEditFrame)
    SkinTextWindow(S, _G.CommunitiesGuildLogFrame)
    SkinNewsFilters(S)
end)
