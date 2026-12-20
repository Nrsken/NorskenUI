---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')
local L = NRSKNUI.Libs.AL

local hooksecurefunc = hooksecurefunc
local CreateColor = CreateColor
local CreateFrame = CreateFrame
local ipairs = ipairs
local select = select
local unpack = unpack
local Mixin = Mixin
local _G = _G

local CHECK_INSET = 4

-- List rows --

local OLD_ARROW_ATLASES = { Options_ListExpand_Right = true, Options_ListExpand_Right_Expanded = true }
local ARROW_INSET = 6

---@param texture Texture
---@param atlas string?
local function UpdateCollapseArrow(texture, atlas)
    if atlas and not OLD_ARROW_ATLASES[atlas] then return end

    local header = texture:GetParent()
    if not header.IsCollapsed then return end

    ---@cast texture NUICollapseArrow
    if not texture.NUIAnchored then
        texture.NUIAnchored = true
        texture:ClearAllPoints()
        texture:NCSetPoint('RIGHT', header, 'RIGHT', -ARROW_INSET, 0)
    end

    Skinning:SetPlusMinusGlyph(texture, header:IsCollapsed())
end

---@param button Button
local function UpdateToggleCollapseButton(button)
    local header = button.GetHeader and button:GetHeader()
    if not header or not header.IsCollapsed then return end

    Skinning:ReskinPlusMinus(button)
    ---@cast button Button & NUIPlusMinusButtonMixin
    button:NUISetCollapsed(header:IsCollapsed())
end

-- The reputation and currency lists' headers, any other row passes through untouched
---@param row NUIListRow
local function SkinHeaderRow(row)
    if row.Right and row.HighlightRight then
        row:NCStripTextures('Keyed')
        Skinning:CreatePanelBackdrop(row, nil, nil, true)

        UpdateCollapseArrow(row.Right)
        UpdateCollapseArrow(row.HighlightRight)
        hooksecurefunc(row.Right, 'SetAtlas', UpdateCollapseArrow)
        hooksecurefunc(row.HighlightRight, 'SetAtlas', UpdateCollapseArrow)
    end

    local toggle = row.ToggleCollapseButton
    if toggle and toggle.RefreshIcon then
        hooksecurefunc(toggle, 'RefreshIcon', UpdateToggleCollapseButton)
        UpdateToggleCollapseButton(toggle)
    end
end

-- Title search --

local HINT_COLOR = { 0.6, 0.6, 0.6, 0.7 }

-- Lowercased, read by the edit box and the data provider filter alike
local titleSearchText = ''

local function FilterTitleProvider()
    if titleSearchText == '' then return end

    local dataProvider = _G.PaperDollFrame.TitleManagerPane.ScrollBox:GetDataProvider()
    if not dataProvider then return end

    dataProvider:RemoveAllByPredicate(function(elementData)
        local title = elementData.playerTitle
        return title.id ~= -1 and not title.name:lower():find(titleSearchText, 1, true)
    end)
end

local function TitleSearch()
    local scrollBox = _G.PaperDollFrame.TitleManagerPane.ScrollBox
    local scrollParent = scrollBox:GetParent()
    scrollBox:NCSetPoint('TOPLEFT', scrollParent, 'TOPLEFT', 4, -24)
    scrollBox:NCSetPoint('BOTTOMRIGHT', scrollParent, 'BOTTOMRIGHT', 4, 1)

    local db = Skinning.db
    local background = db.General.WidgetBackgroundColor
    local r, g, b, a = Skinning:GetAccentColor()

    local frame = CreateFrame('Frame', nil, scrollParent)
    frame:NCSetSize(scrollBox:GetWidth(), 24)
    frame:NCSetPoint('TOPLEFT', scrollParent, 'TOPLEFT', 4, 0)
    frame:NCCreateBackdrop()
    frame:NCAddBorders(1)
    frame:SetBackgroundColor(background[1], background[2], background[3], background[4])

    local editBox = CreateFrame('EditBox', nil, frame)
    editBox:SetPoint('TOPLEFT', frame, 'TOPLEFT', 6, -4)
    editBox:SetPoint('BOTTOMRIGHT', frame, 'BOTTOMRIGHT', -6, 4)
    editBox:SetFontStyle(db, db.FontEditBoxSize)
    editBox:SetTextColor(r, g, b, a)
    editBox:SetAutoFocus(false)

    -- Shown whenever the box is empty
    local hint = editBox:CreateFontString(nil, 'ARTWORK')
    hint:SetFontStyle(db, db.FontEditBoxSize)
    hint:SetTextColor(unpack(HINT_COLOR))
    hint:SetPoint('LEFT', editBox, 'LEFT', 0, 0)
    hint:SetText(L['Search Titles...'])

    local function ClearSearch()
        editBox:ClearFocus()
        editBox:SetText('')
        titleSearchText = ''
        hint:Show()
        _G.PaperDollTitlesPane_Update()
    end

    editBox:SetScript('OnEscapePressed', ClearSearch)
    editBox:SetScript('OnEditFocusGained', function()
        editBox:SetTextColor(r, g, b, a)
    end)
    editBox:SetScript('OnEditFocusLost', function()
        editBox:SetTextColor(unpack(HINT_COLOR))
    end)
    editBox:SetScript('OnTextChanged', function(self)
        local text = self:GetText()
        hint:SetShown(text == '')
        titleSearchText = text:lower()

        -- Blizzard fills the list again, our hook filters it after
        _G.PaperDollTitlesPane_UpdateScrollBox()
    end)

    hooksecurefunc('PaperDollTitlesPane_UpdateScrollBox', FilterTitleProvider)
    hooksecurefunc('PlayerTitleButton_OnClick', ClearSearch)
end

-- Paper doll --

local SLOT_NAMES = {
    'Head', 'Neck', 'Shoulder', 'Back', 'Chest', 'Shirt', 'Tabard',
    'Wrist', 'Hands', 'Waist', 'Legs', 'Feet', 'Finger0', 'Finger1', 'Trinket0',
    'Trinket1', 'MainHand', 'SecondaryHand',
}

local flyoutOpenButton

---@param S SkinningModule
local function SkinShell(S)
    local character = _G.CharacterFrame
    S:HandlePortraitFrame(character)

    -- The inset behind the item level, Attributes and Enhancements rows
    local insetRight = character.InsetRight
    insetRight:NCStripTextures('Keyed')
    insetRight.NineSlice:NCStripTextures('Keyed')
    insetRight.Bg:SetAlpha(0)
end

-- Item slots and the popout buttons the equipment manager opens from
---@param S SkinningModule
local function SkinSlots(S)
    for _, name in ipairs(SLOT_NAMES) do
        local slot = _G['Character' .. name .. 'Slot']
        local popout = slot.popoutButton

        if slot.verticalFlyout then
            S:HandleArrowButton(popout, 'down')
            popout.NUIClosedDir, popout.NUIOpenDir = 'down', 'up'
            popout:NCSetPoint('TOP', slot, 'BOTTOM', 0, 3)
        else
            S:HandleArrowButton(popout, 'right')
            popout.NUIClosedDir, popout.NUIOpenDir = 'right', 'left'
            popout:NCSetPoint('LEFT', slot, 'RIGHT', -3, 0)
        end

        S:HandleItemButton(slot)
    end
end

-- The open slot's popout arrow turns while its flyout shows
local function HookFlyoutArrows()
    local flyout = _G.EquipmentFlyoutFrame
    flyout:HookScript('OnShow', function(self)
        flyoutOpenButton = self.button and self.button.popoutButton
        if flyoutOpenButton then
            flyoutOpenButton:NUISetArrowDirection(flyoutOpenButton.NUIOpenDir, true)
        end
    end)
    flyout:HookScript('OnHide', function()
        if flyoutOpenButton then
            flyoutOpenButton:NUISetArrowDirection(flyoutOpenButton.NUIClosedDir, false)
        end
        flyoutOpenButton = nil
    end)
end

---@param S SkinningModule
local function SkinModelScene(S)
    local scene = _G.CharacterModelScene
    scene:NCStripTextures('Keyed')

    -- The race's own backdrop behind the model
    for _, corner in ipairs({ 'TopLeft', 'TopRight', 'BotLeft', 'BotRight' }) do
        _G['CharacterModelFrameBackground' .. corner]:SetAlpha(0)
    end
    _G.CharacterModelFrameBackgroundOverlay:Hide()

    S:HandleControlButtons(scene.ControlFrame)
end

-- Stats --

local GRAD_BRIGHT = CreateColor(0.6, 0.6, 0.6, 0.25)
local GRAD_FADE = CreateColor(0.6, 0.6, 0.6, 0)

-- Fades out from the middle both ways
---@param frame NUIStatFrame
local function AddStatGradients(frame)
    local height = frame:GetHeight()

    local left = frame:CreateTexture(nil, 'BORDER')
    left:NCSetSize(80, height)
    left:NCSetPoint('LEFT', frame, 'CENTER')
    left:SetTexture(NRSKNUI.WhiteTexture)
    left:SetGradient('HORIZONTAL', GRAD_BRIGHT, GRAD_FADE)
    frame.NUILeftGrad = left

    local right = frame:CreateTexture(nil, 'BORDER')
    right:NCSetSize(80, height)
    right:NCSetPoint('RIGHT', frame, 'CENTER')
    right:SetTexture(NRSKNUI.WhiteTexture)
    right:SetGradient('HORIZONTAL', GRAD_FADE, GRAD_BRIGHT)
    frame.NUIRightGrad = right
end

local function UpdateStatFrames()
    ---@type NUIStatsPane
    local pane = _G.CharacterStatsPane
    for frame in pane.statsFramePool:EnumerateActive() do
        if not frame.NUILeftGrad then
            frame.Background:SetAlpha(0)
            AddStatGradients(frame)
        end

        local shown = frame.Background:IsShown()
        frame.NUILeftGrad:SetShown(shown)
        frame.NUIRightGrad:SetShown(shown)
    end
end

---@param S SkinningModule
local function SkinStatsPane(S)
    local pane = _G.CharacterStatsPane
    pane:NCStripTextures('Keyed')

    for _, key in ipairs({ 'ItemLevelCategory', 'AttributesCategory', 'EnhancementsCategory' }) do
        local category = pane[key]
        category:NCStripTextures('Keyed')
        S:RegisterSkinned(category.Title)

        -- Slim centered header plate
        local backdrop = S:CreatePanelBackdrop(category, nil, nil, true)
        backdrop:ClearAllPoints()
        backdrop:NCSetPoint('CENTER')
        backdrop:NCSetSize(150, 18)
    end

    ---@type NUIStatFrame
    local ilvl = pane.ItemLevelFrame
    ilvl.Background:SetAlpha(0)
    AddStatGradients(ilvl)

    hooksecurefunc('PaperDollFrame_UpdateStats', UpdateStatFrames)
    UpdateStatFrames()
end

-- Sidebar --

-- The '+ New Set' icon, which never takes an icon border
local NEW_SET_ICON = 514607

-- Blizzard keeps setting the full sheet on the first tab, the 0.16001 stops this recursing
---@param tex Texture
---@param x1 number
local function ReassertTabTexCoord(tex, x1)
    if x1 ~= 0.16001 then
        tex:SetTexCoord(0.16001, 0.86, 0.16, 0.86)
    end
end

-- Character stats, Titles and Equipment Manager in the top right
local function SkinSidebarTabs()
    local i = 1
    local tab = _G['PaperDollSidebarTab' .. i]
    while tab do
        if not tab.NUISkinned then
            tab.NUISkinned = true

            -- 2 outside the tab, so its borders show
            local backdrop = Skinning:CreatePanelBackdrop(tab, nil, nil, true)
            backdrop:ClearAllPoints()
            backdrop:NCSetPoint('TOPLEFT', tab, 'TOPLEFT', -2, 2)
            backdrop:NCSetPoint('BOTTOMRIGHT', tab, 'BOTTOMRIGHT', 2, -2)

            tab.Icon:SetAllPoints(tab)
            tab.Highlight:SetColorTexture(unpack(NRSKNUI.Colors.highlightColor))
            tab.Highlight:SetAllPoints(tab)
            tab.Hider:SetColorTexture(unpack(NRSKNUI.Colors.blackBgColor))
            tab.Hider:SetAllPoints(tab)
            tab.TabBg:SetAlpha(0)

            -- The stats icon shares a texture sheet, so it's cropped
            if i == 1 then
                for _, region in ipairs({ tab:GetRegions() }) do
                    if region:IsObjectType('Texture') then
                        region:SetTexCoord(0.16, 0.86, 0.16, 0.86)
                        hooksecurefunc(region, 'SetTexCoord', ReassertTabTexCoord)
                    end
                end
            end
        end

        i = i + 1
        tab = _G['PaperDollSidebarTab' .. i]
    end

    _G.PaperDollSidebarTabs:NCStripTextures('Keyed')
end

---@param S SkinningModule
---@param pane PaperDollFrame_TitleManagerPane|PaperDollFrame_EquipmentManagerPane
---@param skinRow fun(row: NUIListRow)
local function SkinSidebarPane(S, pane, skinRow)
    S:HandleTrimScrollBar(pane.ScrollBar)
    S:HookScrollBoxChildren(pane.ScrollBox, skinRow)
end

---@param row NUIListRow
local function SkinTitleRow(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    row:DisableDrawLayer('BACKGROUND')
end

---@param row NUIListRow
local function SkinEquipSetRow(row)
    local icon = row.icon
    if not row.NUISkinned then
        row.NUISkinned = true

        local db = Skinning.db
        for _, key in ipairs({ 'BgTop', 'BgMiddle', 'BgBottom' }) do
            local texture = row[key]
            texture:SetTexture(nil)
            texture:SetAlpha(0)
        end

        -- Rows are pooled between the gear sets and '+ New Set', so the border shows per update
        local frame = CreateFrame('Frame', nil, row)
        frame:NCSetPoint('TOPLEFT', icon, 'TOPLEFT', 0, 0)
        frame:NCSetPoint('BOTTOMRIGHT', icon, 'BOTTOMRIGHT', 0, 0)
        frame:NCAddBorders()
        frame:SetBorderLayer('ARTWORK', 7)
        frame:SetBorderParent(icon:GetParent())
        row.NUIIconBorder = frame

        for i = 1, row:GetNumRegions() do
            local region = select(i, row:GetRegions())
            if region:GetObjectType() == 'FontString' then
                region:SetFontStyle(db, db.FontMediumSize)
            end
        end

        icon:NCSetZoom()

        row.HighlightBar:SetColorTexture(unpack(NRSKNUI.Colors.highlightColor))
        row.HighlightBar:SetDrawLayer('BACKGROUND')
        row.SelectedBar:SetColorTexture(unpack(NRSKNUI.Colors.selectedColor))
        row.SelectedBar:SetDrawLayer('BACKGROUND')
    end

    row.NUIIconBorder:SetBorderShown(icon:GetTexture() ~= NEW_SET_ICON)
end

---@param S SkinningModule
local function SkinGearManagerPopup(S)
    local popup = _G.GearManagerPopupFrame
    popup:HookScript('OnShow', function(frame)
        ---@cast frame NUIGearManagerPopup
        if frame.NUISkinned then return end
        frame.NUISkinned = true

        frame:NCStripTextures('Keyed')
        S:CreatePanelBackdrop(frame)
        S:HandleCloseButton(frame.CloseButton, frame)

        local borderBox = frame.BorderBox
        borderBox:NCStripTextures('Keyed')
        S:HandleEditBox(borderBox.IconSelectorEditBox)
        S:HandleButton(borderBox.OkayButton)
        S:HandleButton(borderBox.CancelButton)
        S:HandleTrimScrollBar(frame.IconSelector.ScrollBar)
    end)
end

-- Reputation --

---@param row NUIListRow
local function SkinReputationRow(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    SkinHeaderRow(row)

    -- Entries and sub headers carry a bar, top headers don't
    if row.Content then
        Skinning:HandleStatusBar(row.Content.ReputationBar, true)
    end
end

---@param S SkinningModule
local function SkinReputation(S)
    local rep = _G.ReputationFrame
    rep:NCStripTextures('Keyed')
    S:HandleTrimScrollBar(rep.ScrollBar)
    S:HookScrollBoxChildren(rep.ScrollBox, SkinReputationRow)
    S:HandleDropdownButton(rep.filterDropdown)

    local detail = rep.ReputationDetailFrame
    detail:NCStripTextures('Keyed')
    S:CreatePanelBackdrop(detail)
    S:HandleCloseButton(detail.CloseButton, detail)
    S:HandleCheckBox(detail.AtWarCheckbox, CHECK_INSET)
    S:HandleCheckBox(detail.MakeInactiveCheckbox, CHECK_INSET)
    S:HandleCheckBox(detail.WatchFactionCheckbox, CHECK_INSET)
    S:HandleButton(detail.ViewRenownButton)
    S:HandleTrimScrollBar(detail.ScrollingDescriptionScrollBar)
end

-- Equipment flyout --

local FLYOUT_POS = {
    [0xFFFFFFFF] = true, -- PLACEINBAGS
    [0xFFFFFFFE] = true, -- IGNORESLOT
    [0xFFFFFFFD] = true, -- UNIGNORESLOT
}

local function UpdateItemButtons()
    ---@type NUIEquipmentFlyout
    local flyout = _G.EquipmentFlyoutFrame
    local buttonFrame = flyout.buttonFrame
    buttonFrame:NCStripTextures('Keyed')
    Skinning:CreatePanelBackdrop(buttonFrame)

    local width, height = buttonFrame:GetSize()
    buttonFrame:NCSetSize(width + 3, height)

    for _, button in ipairs(flyout.buttons) do
        Skinning:HandleItemButton(button)

        -- A pooled button reused as an action slot keeps the quality color it last showed
        if FLYOUT_POS[button.location] then
            button:NUIResetQualityColor()
        end
    end
end

local function UpdateFlyoutNavigation()
    local navigation = _G.EquipmentFlyoutFrame.NavigationFrame
    local buttons = _G.EquipmentFlyoutFrameButtons
    navigation:ClearAllPoints()
    navigation:NCSetPoint('TOPLEFT', buttons, 'BOTTOMLEFT', 0, 0)
    navigation:NCSetPoint('TOPRIGHT', buttons, 'BOTTOMRIGHT', 0, 0)
    navigation:NCStripTextures('Keyed')
    Skinning:CreatePanelBackdrop(navigation)
end

---@param S SkinningModule
local function SkinEquipmentFlyout(S)
    local flyout = _G.EquipmentFlyoutFrame
    local buttons = _G.EquipmentFlyoutFrameButtons
    _G.EquipmentFlyoutFrameHighlight:NCStripTextures('Keyed')
    buttons.bg1:SetAlpha(0)
    buttons:DisableDrawLayer('ARTWORK')

    S:HandleNextPrevButton(flyout.NavigationFrame.PrevButton, 'left')
    S:HandleNextPrevButton(flyout.NavigationFrame.NextButton, 'right')

    hooksecurefunc('EquipmentFlyout_SetBackgroundTexture', UpdateFlyoutNavigation)
    hooksecurefunc('EquipmentFlyout_UpdateItems', UpdateItemButtons)
end

-- Skin --

Skinning:RegisterSkin('Blizzard_UIPanels_Game', 'CharacterFrame', function(S)
    local paperDoll = _G.PaperDollFrame

    SkinShell(S)
    S:HandleTabRow('CharacterFrameTab', _G.CharacterFrame, true)
    SkinSlots(S)
    HookFlyoutArrows()
    SkinModelScene(S)
    SkinStatsPane(S)
    TitleSearch()

    -- Tabs are created lazily
    SkinSidebarTabs()
    hooksecurefunc('PaperDollFrame_UpdateSidebarTabs', SkinSidebarTabs)

    SkinSidebarPane(S, paperDoll.TitleManagerPane, SkinTitleRow)
    SkinSidebarPane(S, paperDoll.EquipmentManagerPane, SkinEquipSetRow)
    S:HandleButton(_G.PaperDollFrameEquipSet)
    S:HandleButton(_G.PaperDollFrameSaveSet)
    SkinGearManagerPopup(S)
    SkinReputation(S)
    SkinEquipmentFlyout(S)

    -- Blizzard sets the slot highlight again on every update
    hooksecurefunc('PaperDollItemSlotButton_Update', function(slot)
        slot:GetHighlightTexture():SetColorTexture(unpack(NRSKNUI.Colors.highlightColor))
    end)
end)

-- Currency --

local AMOUNT_BUTTON_GAP = 2
local LONG_ARROW_TEXTURE = NRSKNUI.MediaPath .. 'GUITextures\\right-arrow.png'
local LONG_ARROW_SIZE = 32

---@param row NUIListRow
local function SkinTokenRow(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    SkinHeaderRow(row)

    -- Only entries carry a currency icon, headers have no content frame
    if row.Content then
        Skinning:HandleIcon(row.Content.CurrencyIcon)
    end
end

---@param row NUIListRow
local function SkinTransferLogRow(row)
    if row.NUISkinned then return end
    row.NUISkinned = true

    Skinning:HandleIcon(row.CurrencyIcon)
end

-- Blizzard_TokenUI loads on demand
Skinning:RegisterSkin('Blizzard_TokenUI', 'CharacterFrame', function(S)
    local token = _G.TokenFrame
    S:HandleTrimScrollBar(token.ScrollBar)
    S:HookScrollBoxChildren(token.ScrollBox, SkinTokenRow)
    S:HandleDropdownButton(token.filterDropdown)

    local logToggle = token.CurrencyTransferLogToggleButton
    logToggle.NormalTexture:SetDesaturated(true)
    logToggle.PushedTexture:SetDesaturated(true)

    -- The options a currency opens
    local popup = _G.TokenFramePopup
    popup:NCStripTextures('Keyed')
    S:CreatePanelBackdrop(popup)
    S:HandleCheckBox(popup.InactiveCheckbox, CHECK_INSET)
    S:HandleCheckBox(popup.BackpackCheckbox, CHECK_INSET)
    S:HandleButton(popup.CurrencyTransferToggleButton)
    S:HandleCloseButton(popup['$parent.CloseButton'], popup)

    -- Warband transfer log
    local log = _G.CurrencyTransferLog
    S:HandlePortraitFrame(log)
    S:HandleTrimScrollBar(log.ScrollBar)
    S:HookScrollBoxChildren(log.ScrollBox, SkinTransferLogRow)

    -- Warband currency transfer
    local menu = _G.CurrencyTransferMenu
    local content = menu.Content
    menu:NCStripTextures('Keyed')
    S:CreatePanelBackdrop(menu)
    S:HandleCloseButton(menu.CloseButton, menu)
    S:HandleButton(content.ConfirmButton)
    S:HandleButton(content.CancelButton)
    S:HandleIcon(content.SourceBalancePreview.BalanceInfo.CurrencyIcon)
    S:HandleIcon(content.PlayerBalancePreview.BalanceInfo.CurrencyIcon)

    local dropdown = content.SourceSelector.Dropdown
    local arrow = dropdown.LongArrow
    S:HandleDropdownButton(dropdown)
    arrow:SetTexture(LONG_ARROW_TEXTURE)
    arrow:SetTexCoord(0, 1, 0, 1)
    arrow:NCSetSize(LONG_ARROW_SIZE, LONG_ARROW_SIZE)
    arrow:NCDisablePixelSnap()
    Mixin(arrow, Skinning.AccentTintMixin)
    ---@cast arrow Texture & SkinnedAccentTintMixin
    S:RegisterSkinned(arrow)
    arrow:NUIUpdateSkinColors()

    local amount = content.AmountSelector
    ---@type NUISkinnedEditBox
    local box = amount.InputBox
    local button = amount.MaxQuantityButton
    S:HandleButton(button)
    S:HandleEditBox(box)

    S:WhenEditBoxFitted(box, function()
        local top, bottom = box.NUIArtTop, box.NUIArtBottom
        button:NCSetHeight(box:GetHeight() + top - bottom)
        button:ClearAllPoints()
        button:NCSetPoint('RIGHT', box, 'LEFT', box.NUIArtLeft - AMOUNT_BUTTON_GAP, (top + bottom) / 2)
    end)
end)
