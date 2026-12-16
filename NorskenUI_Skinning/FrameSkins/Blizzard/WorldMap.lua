---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')
---@class BlizzardMessagesModule
local BlizzardMessages = NRSKNUI:GetModule('BlizzardMessages')

local hooksecurefunc = hooksecurefunc
local CreateFrame = CreateFrame
local ScrollUtil = ScrollUtil
local ipairs = ipairs
local _G = _G

local QuestSessionCommand = Enum.QuestSessionCommand

local SIDE_TABS = { 'QuestsTab', 'EventsTab', 'MapLegendTab' }
local REWARD_LABELS = { 'ItemChooseText', 'ItemReceiveText', 'PlayerTitleText', 'QuestSessionBonusReward' }
local NAVBAR_GAP = 2

-- The buttons under the details page start 3 left of the rewards and end 3 past them
local BUTTON_ROW_OVERHANG = 3

-- Window --

---@param S SkinningModule
---@param map table WorldMapFrame, its border and overlays aren't in the stubs
local function SkinWindow(S, map)
    local border = map.BorderFrame
    -- It sits a strata above the map, so our backdrop would cover every pin
    border:SetFrameStrata(map:GetFrameStrata())

    S:HandlePortraitFrame(border)
    -- SetBorder lays the metal frame out again on every maximize and minimize
    border.NineSlice:NCBanish()
    border.Tutorial:NCBanish()

    -- Pins climb toward the top frame level, so the border sits a strata up as Blizzard's did
    local canvas = map.ScrollContainer
    local edge = CreateFrame('Frame', nil, map)
    edge:SetFrameStrata('HIGH')
    edge:NCSetPoint('TOPLEFT', canvas, 'TOPLEFT', -2, 2)
    edge:NCSetPoint('BOTTOMRIGHT', canvas, 'BOTTOMRIGHT', 2, -2)
    local outline = S:CreatePanelBackdrop(edge)
    if outline then
        outline.NUIBgAlpha = 0
        outline:NUIUpdateSkinColors()
    end

    -- The maximized map has no portrait and its NavBar moves under the tab
    local header = border.NUIHeader
    hooksecurefunc(border, 'SetPortraitShown', function(_, shown)
        header:NUISetIconShown(shown)
    end)
    header:NUISetIconShown(not map.isMaximized)

    -- Minimize leaves room for Blizzard's smaller portrait, so the NavBar moves past our tab
    local function PlaceNavBar()
        map.NavBar:NCSetPoint('TOPLEFT', header.NUITab, 'TOPRIGHT', NAVBAR_GAP, -(header:GetHeight() + NAVBAR_GAP))
    end
    hooksecurefunc(map, 'Minimize', PlaceNavBar)
    if not map.isMaximized then
        PlaceNavBar()
    end
end

-- Map overlay --

---@param S SkinningModule
---@param map table
local function SkinOverlays(S, map)
    -- AddOverlayFrames makes the floor dropdown first, with no key of its own
    S:HandleDropdownButton(map.overlayFrames[1])

    local toggle = map.SidePanelToggle
    if toggle then
        S:HandleNextPrevButton(toggle.CloseButton, 'left')
        S:HandleNextPrevButton(toggle.OpenButton, 'right')
    end

    S:HandleNavBar(map.NavBar)
end

-- Quest list --

---@param header table A QuestLogHeaderTemplate row
local function SkinZoneHeader(header)
    if header.NUISkinned then return end
    header.NUISkinned = true

    -- Our widget plate in place of Blizzard's grey one
    header:SetNormalTexture(NRSKNUI.ClearTexture)
    header:SetHighlightTexture(NRSKNUI.ClearTexture)
    Skinning:HandleListCollapse(header.CollapseButton)

    -- Taller than the row, into the gap Blizzard's layout leaves between headers
    local backdrop = Skinning:CreatePanelBackdrop(header, nil, nil, true)
    if not backdrop then return end
    backdrop:ClearAllPoints()
    backdrop:NCSetPoint('TOPLEFT', header, 'TOPLEFT', 0, 2)
    backdrop:NCSetPoint('BOTTOMRIGHT', header, 'BOTTOMRIGHT', 0, -2)

    local inset = Skinning.HIGHLIGHT_INSET
    Skinning:AddHighlight(header)
    header.NUIHighlight:NCSetInside(backdrop, inset, inset)
end

---@param header table A CampaignHeaderMinimalTemplate, a campaign chapter under its card
local function SkinMinimalHeader(header)
    if header.NUISkinned then return end
    header.NUISkinned = true

    Skinning:HandleListCollapse(header.CollapseButton)

    -- The tab is only the top 22 of the header, the next objective's text hangs under it
    local art = header.Background
    art:SetAlpha(0)
    local backdrop = Skinning:CreatePanelBackdrop(header, nil, nil, true)
    if not backdrop then return end
    backdrop:ClearAllPoints()
    backdrop:NCSetPoint('TOPLEFT', art, 'TOPLEFT', 0, 2)
    backdrop:NCSetPoint('BOTTOMRIGHT', art, 'BOTTOMRIGHT', 0, -2)

    local inset = Skinning.HIGHLIGHT_INSET
    local highlight = header.Highlight
    highlight:ClearAllPoints()
    highlight:NCSetInside(backdrop, inset, inset)
    highlight:SetAlpha(1)
    header.NUIHighlight = highlight
    Skinning:UpdateHighlightColor(header)
end

---@param header table A CampaignHeaderTemplate card, whose art stays
local function SkinCampaignHeader(header)
    if header.NUISkinned then return end
    header.NUISkinned = true

    header.TopFiligree:NCStripTextures('ClearHide')
    Skinning:HandleListCollapse(header.CollapseButton)

    -- Only our border, drawn over the card art it frames
    local border = Skinning:CreatePanelBackdrop(header)
    if not border then return end

    local art = header.Background
    border:ClearAllPoints()
    border:NCSetPoint('TOPLEFT', art, 'TOPLEFT', -1, 1)
    border:NCSetPoint('BOTTOMRIGHT', art, 'BOTTOMRIGHT', 1, 7)
    border:SetFrameLevel(header:GetFrameLevel() + 1)
    border.NUIBgAlpha = 0
    border:NUIUpdateSkinColors()
end

---@param button table A QuestLogTitleTemplate row
local function SkinTitle(button)
    local box = button.Checkbox
    box:NCSetSize(16, 16)
    Skinning:HandleCheckMarkBox(box, box.CheckMark)
end

-- Rows come from pools that QuestLogQuests_Update fills
local function SkinQuestRows()
    local scroll = _G.QuestScrollFrame
    for header in scroll.headerFramePool:EnumerateActive() do
        SkinZoneHeader(header)
    end
    for header in scroll.campaignHeaderFramePool:EnumerateActive() do
        SkinCampaignHeader(header)
        -- Its chapter count comes with gold in the text, on every update as headers are pooled
        BlizzardMessages:ClaimGoldEscapes(header.Progress)
    end
    for header in scroll.campaignHeaderMinimalFramePool:EnumerateActive() do
        SkinMinimalHeader(header)
    end
    for header in scroll.covenantCallingsHeaderFramePool:EnumerateActive() do
        Skinning:HandleListCollapse(header.CollapseButton)
        -- Blizzard sets the text on the button, which a hook on its font string never sees
        BlizzardMessages:ClaimGoldEscapes(header)
    end
    for button in scroll.titleFramePool:EnumerateActive() do
        SkinTitle(button)
    end
end

---@param S SkinningModule
local function SkinQuestList(S)
    local scroll = _G.QuestScrollFrame
    -- The stone reads as a patch without Blizzard's frame, so both go
    scroll.Background:NCStripTextures('ClearHide')
    scroll.BorderFrame:NCStripTextures()
    scroll.Contents.Separator.Divider:NCStripTextures('ClearHide')
    scroll.Contents.StoryHeader.Divider:NCStripTextures('ClearHide')

    S:HandleEditBox(scroll.SearchBox)
    S:HandleTrimScrollBar(scroll.ScrollBar)

    local count = _G.QuestLogCount
    count:NCStripTextures('ClearHide')
    S:CreatePanelBackdrop(count, nil, nil, true)

    SkinQuestRows()
    hooksecurefunc('QuestLogQuests_Update', SkinQuestRows)
end

-- Quest details --

---@param S SkinningModule
---@param details table QuestMapFrame.QuestsFrame.DetailsFrame
local function SkinDetails(S, details)
    -- Each quest sets its parchment and seal again, alpha 0 keeps them gone
    details.Bg:NCStripTextures('ClearHide')
    details.SealMaterialBG:NCStripTextures('ClearHide')
    details.BorderFrame:NCStripTextures()
    details.BackFrame:NCStripTextures()

    S:HandleButton(details.BackFrame.BackButton)
    S:HandleButton(details.AbandonButton)
    S:HandleButton(details.ShareButton)
    S:HandleButton(details.TrackButton)

    -- Share sits between the other two, so its border covers theirs
    local share = details.ShareButton.NUIBackdrop
    share:NCSetPoint('TOPLEFT', details.ShareButton, 'TOPLEFT', -1, 0)
    share:NCSetPoint('BOTTOMRIGHT', details.ShareButton, 'BOTTOMRIGHT', 1, 0)

    S:HandleTrimScrollBar(details.ScrollFrame.ScrollBar)

    -- The quest text scrolls under the rewards, so they take the widget palette's solid fill
    local container = details.RewardsFrameContainer
    local rewards = container.RewardsFrame
    rewards:NCStripTextures('ClearHide')
    local backdrop = S:CreatePanelBackdrop(container, nil, nil, true)
    if backdrop then
        -- The container clips its children, so the backdrop hangs off the page to match the buttons
        backdrop:SetParent(details)
        backdrop:SetFrameLevel(container:GetFrameLevel() - 1)
        backdrop:ClearAllPoints()
        backdrop:NCSetPoint('TOPLEFT', container, 'TOPLEFT', -BUTTON_ROW_OVERHANG, 0)
        backdrop:NCSetPoint('BOTTOMRIGHT', container, 'BOTTOMRIGHT', BUTTON_ROW_OVERHANG, 0)
    end

    S:SkinQuestInfo(details.ScrollFrame.Contents, rewards)

    -- Outlined in the colors Blizzard gave them, which the outlined font would make white
    local labels = { rewards.Label }
    for _, key in ipairs(REWARD_LABELS) do
        labels[#labels + 1] = _G.MapQuestInfoRewardsFrame[key]
    end
    for _, label in ipairs(labels) do
        local r, g, b = label:GetTextColor()
        S:HandleOutlineFont(label)
        label:SetTextColor(r, g, b)
    end
end

---@param S SkinningModule
---@param overview table QuestMapFrame.QuestsFrame.CampaignOverview, its Header illustration stays
local function SkinCampaignOverview(S, overview)
    overview.BG:NCStripTextures('ClearHide')
    overview.BorderFrame:NCStripTextures()
    S:HandleTrimScrollBar(overview.ScrollFrame.ScrollBar)
end

-- Events --

-- Blizzard's EntryType (EventScheduler.lua) for both headers and the ongoing cards
local PLATED_ENTRIES = { [1] = true, [2] = true, [3] = true }
local SCHEDULED_EVENT = 4

---@param _ function
---@param frame table An event list row, its template picked by the entry type
---@param node table
local function SkinEventRow(_, frame, node)
    local entryType = node:GetData().entryType
    -- Its location's gold comes from XML, on every acquire as rows are pooled
    if entryType == SCHEDULED_EVENT then
        BlizzardMessages:ClaimGoldString(frame.Location)
    end
    if frame.NUISkinned then return end

    local plated = PLATED_ENTRIES[entryType]
    if not plated and entryType ~= SCHEDULED_EVENT then return end
    frame.NUISkinned = true

    -- Our widget plate where the tab and card art drew, the timeline rows keep theirs
    local plate
    if plated then
        local art = frame.Background
        art:SetAlpha(0)
        plate = Skinning:CreatePanelBackdrop(frame, nil, nil, true)
        if not plate then return end
        plate:ClearAllPoints()
        plate:NCSetPoint('TOPLEFT', art, 'TOPLEFT', 0, 0)
        plate:NCSetPoint('BOTTOMRIGHT', art, 'BOTTOMRIGHT', 0, 0)
    end

    -- Blizzard shows and hides it on hover, it only takes our color
    local highlight = frame.Highlight
    if not highlight then return end
    if plate then
        local inset = Skinning.HIGHLIGHT_INSET
        highlight:ClearAllPoints()
        highlight:NCSetInside(plate, inset, inset)
    end
    highlight:SetBlendMode('ADD')
    frame.NUIHighlight = highlight
    Skinning:UpdateHighlightColor(frame)
end

-- Party Sync --

-- The button atlases have Blizzard's frame drawn in, these are the bare icons
local SESSION_ICONS = {
    [QuestSessionCommand.Start] = 'QuestSharing-DialogIcon',
    [QuestSessionCommand.Stop] = 'QuestSharing-Stop-DialogIcon',
}

---@param session table QuestMapFrame.QuestSessionManagement
---@param command number?
local function UpdateSessionIcon(session, command)
    local button = session.ExecuteSessionCommand
    button:SetNormalTexture(NRSKNUI.ClearTexture)
    button:SetPushedTexture(NRSKNUI.ClearTexture)
    button:SetDisabledTexture(NRSKNUI.ClearTexture)

    local atlas = SESSION_ICONS[command]
    if atlas then
        button.NUISessionIcon:SetAtlas(atlas)
    end
end

---@param S SkinningModule
---@param session table
local function SkinPartySync(S, session)
    session.BG:NCStripTextures('ClearHide')
    S:CreatePanelBackdrop(session, nil, nil, true)

    -- Just the icon, with our hover over it
    local button = session.ExecuteSessionCommand
    button:SetHighlightTexture(NRSKNUI.ClearTexture)
    local icon = button:CreateTexture(nil, 'ARTWORK')
    icon:SetAllPoints(button)
    button.NUISessionIcon = icon
    S:AddHighlight(button, icon)

    -- The disabled atlas was the desaturated icon
    hooksecurefunc(button, 'SetEnabled', function(_, enabled)
        icon:SetDesaturated(not enabled)
    end)

    -- Blizzard sets the button art again whenever the session state changes
    hooksecurefunc(session, 'UpdateExecuteCommandAtlases', UpdateSessionIcon)
    UpdateSessionIcon(session, _G.QuestSessionManager:GetSessionCommand())
end

-- Side tabs --

---@param tab Frame
---@param relativeTo Frame
local function PlaceTabUnder(tab, relativeTo)
    tab:ClearAllPoints()
    tab:NCSetPoint('TOPLEFT', relativeTo, 'BOTTOMLEFT', 0, 1)
end

-- ValidateTabs moves the legend tab each time Events comes or goes
local function PlaceLegendTab()
    local questMap = _G.QuestMapFrame
    local events = questMap.EventsTab
    PlaceTabUnder(questMap.MapLegendTab, events:IsShown() and events or questMap.QuestsTab)
end

---@param S SkinningModule
---@param questMap table
---@param window Frame The map window, the column hangs off its top right corner
local function SkinSideTabs(S, questMap, window)
    for _, key in ipairs(SIDE_TABS) do
        S:HandleSideTab(questMap[key], true)
    end

    local quests = questMap.QuestsTab
    local events = questMap.EventsTab

    quests:ClearAllPoints()
    quests:NCSetPoint('TOPLEFT', window, 'TOPRIGHT', -1, 0)

    PlaceTabUnder(events, quests)
    PlaceLegendTab()

    hooksecurefunc(questMap, 'ValidateTabs', PlaceLegendTab)
end

-- Skin --

Skinning:RegisterSkin('Blizzard_WorldMap', 'WorldMap', function(S)
    local map = _G.WorldMapFrame
    local questMap = _G.QuestMapFrame

    SkinWindow(S, map)
    SkinOverlays(S, map)
    SkinQuestList(S)
    SkinDetails(S, questMap.QuestsFrame.DetailsFrame)
    SkinCampaignOverview(S, questMap.QuestsFrame.CampaignOverview)

    -- Events and the map legend share the list's stone and frame
    local events = questMap.EventsFrame
    events.ScrollBox.Background:NCStripTextures('ClearHide')
    -- Blizzard left a solid yellow fill on the frame, which the stone hid
    events:NCStripTextures('Layer', 'BACKGROUND')
    events.BorderFrame:NCStripTextures()
    S:HandleTrimScrollBar(events.ScrollBar)
    -- The callback is its own owner, as a registry keeps one callback per owner
    ScrollUtil.AddAcquiredFrameCallback(events.ScrollBox, SkinEventRow, SkinEventRow)
    questMap.MapLegend.ScrollFrame.Background:NCStripTextures('ClearHide')
    questMap.MapLegend.BorderFrame:NCStripTextures()
    S:HandleTrimScrollBar(questMap.MapLegend.ScrollFrame.ScrollBar)

    SkinPartySync(S, questMap.QuestSessionManagement)
    SkinSideTabs(S, questMap, map)
    S:SkinQuestPortrait(map, questMap.QuestsTab)
end)
