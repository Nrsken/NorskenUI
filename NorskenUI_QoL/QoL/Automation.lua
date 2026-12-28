---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class AutomationModule
local Automation = NRSKNUI:GetModule('Automation')
local L = NRSKNUI.Libs.AL

local pcall = pcall
local hooksecurefunc = hooksecurefunc
local IsShiftKeyDown, IsAltKeyDown, IsControlKeyDown, IsMetaKeyDown = IsShiftKeyDown, IsAltKeyDown, IsControlKeyDown, IsMetaKeyDown
local CinematicFrame_CancelCinematic = CinematicFrame_CancelCinematic
local GameMovieFinished = GameMovieFinished
local ipairs = ipairs
local GetTime = GetTime
local strsplit = strsplit
local gsub = gsub
local select = select
local GetCursorInfo = GetCursorInfo
local IsInInstance = IsInInstance
local strupper = string.upper
local strfind = string.find
local pairs = pairs

-- Loot APIs
local LootSlot = LootSlot
local IsModifiedClick = IsModifiedClick
local GetNumLootItems = GetNumLootItems
local GetMoney = GetMoney
local RepairAllItems = RepairAllItems
local CanGuildBankRepair = CanGuildBankRepair
local GetRepairAllCost = GetRepairAllCost
local CanMerchantRepair = CanMerchantRepair
local GetGuildBankWithdrawMoney = GetGuildBankWithdrawMoney
local SellAllJunkItems = C_MerchantFrame.SellAllJunkItems
local GetNumJunkItems = C_MerchantFrame.GetNumJunkItems

-- Group invite APIs
local StaticPopup_FindVisible = StaticPopup_FindVisible
local IsGuildMember = IsGuildMember
local AcceptGroup = AcceptGroup

local GetAccountInfoByGUID = C_BattleNet.GetAccountInfoByGUID
local IsFriend = C_FriendList.IsFriend

-- Quest APIs
local IsQuestCompletable = IsQuestCompletable
local GetNumQuestChoices = GetNumQuestChoices
local GetQuestReward = GetQuestReward
local AcceptQuest = AcceptQuest
local CompleteQuest = CompleteQuest
local GetQuestID = GetQuestID
local QuestIsDaily = QuestIsDaily
local QuestIsWeekly = QuestIsWeekly
local QuestGetAutoAccept = QuestGetAutoAccept
local UnitCreatureID = UnitCreatureID
local CloseQuest = CloseQuest
local ConfirmAcceptQuest = ConfirmAcceptQuest
local StaticPopup_Hide = StaticPopup_Hide
local ShowQuestComplete = ShowQuestComplete
local GetQuestMoneyToGet = GetQuestMoneyToGet
local GetQuestItemInfo = GetQuestItemInfo

local IsQuestFlaggedCompleted = C_QuestLog.IsQuestFlaggedCompleted
local GetLogIndexForQuestID = C_QuestLog.GetLogIndexForQuestID
local GetQuestLogInfo = C_QuestLog.GetInfo
local GetQuestIDForLogIndex = C_QuestLog.GetQuestIDForLogIndex
local SetSelectedQuest = C_QuestLog.SetSelectedQuest
local GetSelectedQuest = C_QuestLog.GetSelectedQuest
local IsOnQuest = C_QuestLog.IsOnQuest

-- Gossip APIs for quest selection.
local GetActiveQuests = C_GossipInfo.GetActiveQuests
local GetAvailableQuests = C_GossipInfo.GetAvailableQuests
local GossipSelectAvailableQuest = C_GossipInfo.SelectAvailableQuest
local GossipSelectActiveQuest = C_GossipInfo.SelectActiveQuest
local SelectOptionByIndex = C_GossipInfo.SelectOptionByIndex
local GetGossipOptions = C_GossipInfo.GetOptions

-- Index-based greeting APIs for quest selection.
local GetNumActiveQuests = GetNumActiveQuests
local GetNumAvailableQuests = GetNumAvailableQuests
local SelectActiveQuest = SelectActiveQuest
local GetActiveTitle = GetActiveTitle
local GetAvailableTitle = GetAvailableTitle
local SelectAvailableQuest = SelectAvailableQuest
local GetAvailableQuestInfo = GetAvailableQuestInfo

local GetItemInfo = C_Item.GetItemInfo
local GetItemByID = C_TooltipInfo.GetItemByID

local IsSet = FlagsUtil.IsSet

-- Enums
local QUEST_LABEL_PREPEND = Enum.GossipOptionRecFlags.QuestLabelPrepend
local OPTION_AVAILABLE = Enum.GossipOptionStatus.Available
local FREQ_EVENT = Enum.QuestFrequency.ResetByScheduler
local FREQ_REGULAR = Enum.QuestFrequency.Default
local FREQ_WEEKLY = Enum.QuestFrequency.Weekly
local FREQ_DAILY = Enum.QuestFrequency.Daily

local GOSSIP_REOPEN_TIME = 0.5

local _G = _G
local ITEM_ACCOUNTBOUND = ITEM_ACCOUNTBOUND
local ITEM_BNETACCOUNTBOUND = ITEM_BNETACCOUNTBOUND
local ITEM_BIND_TO_BNETACCOUNT = ITEM_BIND_TO_BNETACCOUNT
local ITEM_BIND_TO_ACCOUNT = ITEM_BIND_TO_ACCOUNT
local DELETE_GOOD_ITEM = DELETE_GOOD_ITEM
local QUEST_PREPEND = QUEST_PREPEND
local DELVE_PREPEND = '(' .. DELVE_LABEL .. ')'

-- CVar APIs
local GetCVarBool = C_CVar.GetCVarBool
local SetCVar = C_CVar.SetCVar
local SetCVarBitfield = C_CVar.SetCVarBitfield
local RegisterCVar = C_CVar.RegisterCVar

--TODO: See if still needed in 12.1.0+ /yep was needed
local BONUSROLL_GOLD_QUEST_ID = 98016
local BONUSROLL_MARL_QUEST_ID = 98015
local BONUSROLL_CREST_QUEST_ID = 98012

function Automation:UpdateDB()
    self.db = self.namespace.profile
end

function Automation:GetBonusrollMode()
    if not self.db.AutoBonusRollQuest then return nil end

    local mode = self.db.AutoBonusRollMode
    if mode == 'Gold' then
        return BONUSROLL_GOLD_QUEST_ID
    elseif mode == 'Marl' then
        return BONUSROLL_MARL_QUEST_ID
    elseif mode == 'Crest' then
        return BONUSROLL_CREST_QUEST_ID
    else
        return nil
    end
end

function Automation:ShouldSkipForBonusroll(quests)
    if not self.db.AutoBonusRollQuest then return false end
    local bonusrollID = self:GetBonusrollMode()

    -- If the bonus roll quest is already completed, we don't need to skip anything.
    if IsQuestFlaggedCompleted(bonusrollID) then return false end

    -- If there are no available quests, we cannot skip anything.
    if not quests then return false end

    -- Check if the bonus roll quest is among the available quests.
    for _, quest in ipairs(quests) do
        if quest.questID == bonusrollID then return true end
    end

    -- Bonus roll quest is not available.
    return false
end

-- Quest automation helpers --

local BUGGED_CINEMATIC_SKIP_QUESTS_IDS = {
    [52042] = true, -- The Big Boom, part of the BFA war campaign, cannot be completed when the cinematic is automatically skipped, so we don't skip it.
}

local function CanSkipCinematic()
    for questID in pairs(BUGGED_CINEMATIC_SKIP_QUESTS_IDS) do
        if IsOnQuest(questID) then
            return false
        end
    end
    return true
end

--TODO: Add a custom user blocklist?
-- Quests that are risky to auto-accept (consume rare items) or teleport the player (waygates).
local blockedQuestIDs = {
    [43923] = true, -- Starlight Rose
    [43924] = true, -- Leyblood
    [43925] = true, -- Runescale Koi
    [71138] = true, -- Waygate: Rusza'thar Reach
    [71157] = true, -- Waygate: Skytop Observatory
    [71161] = true, -- Waygate: Vakthros
    [71162] = true, -- Waygate: Algeth'era
    [71165] = true, -- Waygate: Eon's Fringe
    [71178] = true, -- Waygate: Shady Sanctuary
}

local function IsQuestIDBlocked(questID)
    return questID ~= nil and blockedQuestIDs[questID] == true
end

-- True when the override key is currently suppressing automation.
function Automation:IsOverrideActive()
    local key = self.db.OverrideKey
    local down =
        (key == 'Shift' and IsShiftKeyDown()) or
        (key == 'Alt' and IsAltKeyDown()) or
        (key == 'Ctrl' and IsControlKeyDown()) or
        (key == 'Cmd' and IsMetaKeyDown()) or false

    -- Require, only automate while the key is held.
    -- Block, automate unless the key is held.
    if self.db.OverrideMode == 'Require' then
        return not down
    end
    return down
end

function Automation:IsAnyAcceptEnabled()
    return self.db.AutoAcceptRegular or self.db.AutoAcceptDaily or self.db.AutoAcceptWeekly or self.db.AutoAcceptEvent
end

-- Whether accepting a quest of the given frequency is allowed by the per-frequency toggles.
function Automation:IsFrequencyAllowed(frequency)
    if frequency == FREQ_DAILY then
        return self.db.AutoAcceptDaily
    elseif frequency == FREQ_WEEKLY then
        return self.db.AutoAcceptWeekly
    elseif frequency == FREQ_REGULAR then
        return self.db.AutoAcceptRegular
    elseif frequency == FREQ_EVENT then
        return self.db.AutoAcceptEvent
    end
    return false
end

-- True when handing in the current quest would cost the player gold.
function Automation:QuestRequiresGold()
    local goldRequired = GetQuestMoneyToGet()
    return goldRequired ~= nil and goldRequired > 0
end

-- True when a required turn-in item is account-bound, so it shouldn't be handed in blindly.
function Automation:IsItemAccountBound(itemID)
    if not GetItemByID then return false end
    local data = GetItemByID(itemID)
    if not data or not data.lines then return false end
    for _, line in ipairs(data.lines) do
        local text = line.leftText
        if text and (text == ITEM_ACCOUNTBOUND or text == ITEM_BNETACCOUNTBOUND
                or text == ITEM_BIND_TO_BNETACCOUNT or text == ITEM_BIND_TO_ACCOUNT) then
            return true
        end
    end
    return false
end

-- True when the current turn-in requires handing over currency, a crafting reagent, or an account-bound item.
function Automation:QuestRequiresCurrencyOrReagent()
    for i = 1, 6 do
        local progItem = _G['QuestProgressItem' .. i]
        if progItem and progItem:IsShown() and progItem.type == 'required' then
            if progItem.objectType == 'currency' then
                return true
            elseif progItem.objectType == 'item' then
                local name, _, _, _, _, itemID = GetQuestItemInfo('required', i)
                if name and itemID then
                    local isCraftingReagent = select(17, GetItemInfo(itemID))
                    if isCraftingReagent or self:IsItemAccountBound(itemID) then
                        return true
                    end
                end
            end
        end
    end
    return false
end

-- NPC toggle --

local NPC_BUTTON_SIZE = 16

---@class NUIQuestNPCButton : KajiIconButton
---@field dialog QuestFrame|GossipFrame
---@field event string the dialog event its window opened with

local npcButtons = {} ---@type table<Frame, NUIQuestNPCButton>

-- Objects, items and NPCs in instances have none
---@return number?
local function GetDialogNPC()
    return NRSKNUI:SafeValue(UnitCreatureID('npc'))
end

---Whether the player turned quest automation off for the NPC they're talking to
---@return boolean
function Automation:IsNPCOff()
    local creatureID = GetDialogNPC()
    return creatureID ~= nil and self.db.QuestNPCsOff[creatureID] == true
end

---@return boolean
function Automation:CanAutomateDialog()
    return not NRSKNUI:IsFullyRestricted() and not self:IsOverrideActive() and not self:IsNPCOff()
end

---@return boolean
function Automation:IsAnyQuestEnabled()
    return self.db.AutoCompleteQuest or self.db.AutoBonusRollQuest or self.db.AutoQuestGossip or self:IsAnyAcceptEnabled()
end

---@param button NUIQuestNPCButton
local function OnNPCButtonClick(button)
    local creatureID = GetDialogNPC()
    if not creatureID then return end

    local turnOn = Automation:IsNPCOff()
    Automation.db.QuestNPCsOff[creatureID] = not turnOn or nil

    Automation:UpdateNPCButton(button.dialog, button.event)
    NRSKNUI.Kaji.ShowTooltip(button)

    -- Run on the dialog that's already open
    if turnOn then
        Automation[button.event](Automation)
    end
end

---@param frame QuestFrame|GossipFrame
---@param event string
function Automation:UpdateNPCButton(frame, event)
    local GUI = NRSKNUI.GUI
    local button = npcButtons[frame]
    if not button then
        local closeButton = frame.CloseButton
        button = GUI:CreateIconButton(frame, nil, NPC_BUTTON_SIZE)
        button:NCSetPoint('RIGHT', closeButton, 'LEFT', -2, 0)
        button:SetFrameLevel(closeButton:GetFrameLevel())
        button:SetScript('OnClick', OnNPCButtonClick)
        button.dialog = frame
        npcButtons[frame] = button
    end
    button.event = event

    local off = self:IsNPCOff()
    button.icon:SetTexture(NRSKNUI.Media.GUITextures .. (off and 'power-off.png' or 'power.png'))
    button:SetRestColor(off and GUI.theme.textMuted or GUI.theme.success)
    GUI:SetTooltip(button, L['Auto Quests'], off and L['Off for this NPC, click to turn on.'] or L['On for this NPC, click to turn off.'])
    button:SetShown(GetDialogNPC() ~= nil)
end

function Automation:HideNPCButtons()
    for _, button in pairs(npcButtons) do
        button:Hide()
    end
end

-- Event handlers --

function Automation:CINEMATIC_START()
    if NRSKNUI:IsFullyRestricted() then return end
    if not self.db.SkipCinematics then return end
    if not CanSkipCinematic() then return end

    CinematicFrame_CancelCinematic()
end

function Automation:PLAY_MOVIE()
    if NRSKNUI:IsFullyRestricted() then return end
    if not self.db.SkipCinematics then return end
    if not CanSkipCinematic() then return end

    pcall(GameMovieFinished)
end

function Automation:MERCHANT_SHOW()
    if NRSKNUI:IsFullyRestricted() then return end
    if not self.db.AutoRepair and not self.db.AutoSellJunk then return end

    -- The override key skips merchant automation.
    if self:IsOverrideActive() then return end

    -- Auto-sell junk items.
    if self.db.AutoSellJunk then
        if GetNumJunkItems() > 0 then
            SellAllJunkItems()
        end
    end

    -- Auto repair items, with either guild or player money.
    if self.db.AutoRepair and CanMerchantRepair() then
        local repairCost, canRepair = GetRepairAllCost()

        if repairCost and canRepair and repairCost > 0 then
            -- Use guild money.
            if self.db.UseGuildFunds and CanGuildBankRepair() then
                local guildBankMoney = GetGuildBankWithdrawMoney()

                if guildBankMoney >= repairCost then
                    RepairAllItems(true)
                    return
                end
            end

            -- Use player money.
            local playerMoney = GetMoney()
            if playerMoney >= repairCost then
                RepairAllItems(false)
            end
        end
    end
end

function Automation:PARTY_INVITE_REQUEST(_, _, isTank, isHealer, isDamage, _, _, _, inviterGUID, questSessionActive)
    if NRSKNUI:IsFullyRestricted() then return end
    if self:IsOverrideActive() then return end

    -- Role and quest session invites open their own popups
    if isTank or isHealer or isDamage or questSessionActive then return end

    local isFriend = GetAccountInfoByGUID(inviterGUID) or IsFriend(inviterGUID)
    local fromFriend = self.db.AutoAcceptInvitesFriends and isFriend
    local fromGuild = self.db.AutoAcceptInvitesGuild and IsGuildMember(inviterGUID)
    local fromSelf = self.db.AutoAcceptInvitesSelf and NRSKNUI:GetCharacters()[inviterGUID]
    if not fromFriend and not fromGuild and not fromSelf then return end

    AcceptGroup()

    -- The popup declines on hide unless it was accepted
    local dialog = StaticPopup_FindVisible('PARTY_INVITE')
    if dialog then
        dialog.inviteAccepted = 1
    end
    StaticPopup_Hide('PARTY_INVITE')
end

function Automation:LOOT_READY()
    if not self.db.AutoLoot and not self.db.FastLoot then return end

    local throttle = self._lootThrottle or 0
    if GetTime() - throttle < 0.15 then return end
    self._lootThrottle = GetTime()

    -- If auto-loot is enabled and the player is not holding the auto-loot override key, loot all items.
    if GetCVarBool('autoLootDefault') ~= IsModifiedClick('AUTOLOOTTOGGLE') then
        for i = GetNumLootItems(), 1, -1 do
            LootSlot(i)
        end
        self._lootThrottle = GetTime()
    end
end

function Automation:QUEST_COMPLETE()
    self:UpdateNPCButton(_G.QuestFrame, 'QUEST_COMPLETE')
    if not self:CanAutomateDialog() then return end
    if not self.db.AutoCompleteQuest then return end

    -- Don't hand in quests that would cost gold, currency, reagents, or account-bound items.
    if self:QuestRequiresGold() or self:QuestRequiresCurrencyOrReagent() then return end

    -- If there's only one choice, automatically select it.
    local numChoices = GetNumQuestChoices()
    if numChoices <= 1 then
        GetQuestReward(numChoices)
    end
end

-- Greeting is index-based.
function Automation:QUEST_GREETING()
    self:UpdateNPCButton(_G.QuestFrame, 'QUEST_GREETING')
    if not self:CanAutomateDialog() then return end
    if not self.db.AutoCompleteQuest and not self:IsAnyAcceptEnabled() then return end

    -- Auto turn in completed quests
    if self.db.AutoCompleteQuest then
        for i = 1, GetNumActiveQuests() do
            local title, isComplete = GetActiveTitle(i)
            if title and isComplete then
                return SelectActiveQuest(i)
            end
        end
    end

    -- Auto accept available quests, respecting the per-frequency toggles.
    if self:IsAnyAcceptEnabled() then
        for i = 1, GetNumAvailableQuests() do
            local title, isComplete = GetAvailableTitle(i)
            if title and not isComplete then
                local frequency = select(2, GetAvailableQuestInfo(i))

                if self:IsFrequencyAllowed(frequency) then
                    return SelectAvailableQuest(i)
                end
            end
        end
    end
end

function Automation:GOSSIP_SHOW()
    -- The server reopens a dialog right after closing it, any later one is a new talk
    if self._gossipClosedAt and GetTime() - self._gossipClosedAt > GOSSIP_REOPEN_TIME then
        self._pickedOption = nil
    end
    self._gossipClosedAt = nil

    self:UpdateNPCButton(_G.GossipFrame, 'GOSSIP_SHOW')
    if not self:CanAutomateDialog() then return end
    local bonusrollID = self:GetBonusrollMode()
    if not self:IsAnyQuestEnabled() and not self.db.AutoDelveGossip then return end

    -- Bonusroll quest takes priority, accept it if offered and not yet done.
    if self.db.AutoBonusRollQuest and bonusrollID and not IsQuestFlaggedCompleted(bonusrollID) then
        local quests = GetAvailableQuests()
        if quests then
            for _, quest in ipairs(quests) do
                if quest.questID == bonusrollID then
                    return GossipSelectAvailableQuest(bonusrollID)
                end
            end
        end
    end

    -- Auto turn in completed quests.
    if self.db.AutoCompleteQuest then
        local activeGossipQuests = GetActiveQuests()

        if activeGossipQuests then
            for _, quest in ipairs(activeGossipQuests) do
                if quest.title and quest.isComplete then
                    if quest.questID then
                        return GossipSelectActiveQuest(quest.questID)
                    end
                end
            end
        end
    end

    -- Auto accept available quests, respecting per-frequency toggles and the blocklist.
    if self:IsAnyAcceptEnabled() then
        local quests = GetAvailableQuests()

        if self:ShouldSkipForBonusroll(quests) then return end

        if quests then
            for _, quest in ipairs(quests) do
                if self:IsFrequencyAllowed(quest.frequency) then
                    if quest.questID and not IsQuestIDBlocked(quest.questID) then
                        return GossipSelectAvailableQuest(quest.questID)
                    end
                end
            end
        end
    end

    -- Pick the one (Quest) or (Delve) option, two or more is a choice for the player
    if self.db.AutoQuestGossip or self.db.AutoDelveGossip then
        if select(2, IsInInstance()) == 'raid' then return end

        local pick
        for _, option in ipairs(GetGossipOptions()) do
            -- Red text warns of something you can't undo, like skipping a campaign
            local name = strupper(option.name)
            if strfind(name, '|CFFFF0000', 1, true) or strfind(name, '|CNRED_FONT_COLOR', 1, true) then return end

            -- Older NPCs have the (Quest) label written into the text instead of the flag
            local isQuest = self.db.AutoQuestGossip
                and (IsSet(option.flags, QUEST_LABEL_PREPEND) or strfind(option.name, QUEST_PREPEND, 1, true))
            -- Delves have no flag, only the label
            local isDelve = self.db.AutoDelveGossip and strfind(option.name, DELVE_PREPEND, 1, true)
            if (isQuest or isDelve) and option.status == OPTION_AVAILABLE then
                if pick then return end
                pick = option
            end
        end
        if not pick then return end

        -- An NPC that offers the same option again would loop us forever
        if pick.name == self._pickedOption then return end
        self._pickedOption = pick.name
        SelectOptionByIndex(pick.orderIndex)
    end
end

function Automation:GOSSIP_CLOSED()
    self._gossipClosedAt = GetTime()
end

function Automation:QUEST_DETAIL()
    self:UpdateNPCButton(_G.QuestFrame, 'QUEST_DETAIL')
    if not self:CanAutomateDialog() then return end

    -- Auto accept, respecting the per-frequency toggles.
    if self:IsAnyAcceptEnabled() then
        local isDaily = QuestIsDaily()
        local isWeekly = QuestIsWeekly()
        local allowed =
            (isDaily and self.db.AutoAcceptDaily) or
            (isWeekly and self.db.AutoAcceptWeekly) or
            (not isDaily and not isWeekly and self.db.AutoAcceptRegular) or
            (not isDaily and not isWeekly and self.db.AutoAcceptEvent)

        if allowed then
            -- If Wow already auto-accepted the quest, just close the window instead of re-accepting.
            if QuestGetAutoAccept() then
                return CloseQuest()
            end
            return AcceptQuest()
        end
    end

    -- Bonusroll path when the frequency toggles didn't already accept it.
    local bonusrollID = self:GetBonusrollMode()
    if self.db.AutoBonusRollQuest and bonusrollID and not IsQuestFlaggedCompleted(bonusrollID) then
        if GetQuestID and GetQuestID() == bonusrollID then
            AcceptQuest()
        end
    end
end

-- Accept quests which require confirmation, such as shared escort quests.
function Automation:QUEST_ACCEPT_CONFIRM()
    if NRSKNUI:IsFullyRestricted() then return end
    if self:IsOverrideActive() then return end
    if not self:IsAnyAcceptEnabled() then return end

    ConfirmAcceptQuest()
    StaticPopup_Hide('QUEST_ACCEPT')
end

function Automation:QUEST_PROGRESS()
    self:UpdateNPCButton(_G.QuestFrame, 'QUEST_PROGRESS')
    if not self:CanAutomateDialog() then return end

    -- Bonusroll, complete the in-progress bonus roll quest.
    if self.db.AutoBonusRollQuest then
        local bonusrollID = self:GetBonusrollMode()
        if bonusrollID and not IsQuestFlaggedCompleted(bonusrollID)
            and GetQuestID and GetQuestID() == bonusrollID
            and IsQuestCompletable and IsQuestCompletable() then
            return CompleteQuest()
        end
    end

    -- General auto-complete: press Continue on completable quests unless they cost something.
    if self.db.AutoCompleteQuest and IsQuestCompletable and IsQuestCompletable() then
        if self:QuestRequiresGold() or self:QuestRequiresCurrencyOrReagent() then return end
        CompleteQuest()
    end
end

-- Show the completion dialog for objective-tracker quests so the normal turn-in path handles them.
function Automation:QUEST_AUTOCOMPLETE(event, questID)
    if NRSKNUI:IsFullyRestricted() then return end
    if self:IsOverrideActive() then return end
    if not self.db.AutoCompleteQuest then return end

    local index = GetLogIndexForQuestID(questID)
    if not index then return end

    local info = GetQuestLogInfo(index)
    if info and info.isAutoComplete then
        SetSelectedQuest(GetQuestIDForLogIndex(index))
        ShowQuestComplete(GetSelectedQuest())
    end
end

-- Hide leftover progress item buttons once quest interaction ends, so stale state isn't read.
function Automation:QUEST_FINISHED()
    for i = 1, 6 do
        local progItem = _G['QuestProgressItem' .. i]
        if progItem and progItem:IsShown() then
            progItem:Hide()
        end
    end
end

-- Hook-based features --

-- The GroupFinder frames are load-on-demand, so keep retrying the role check hooks as addons load until both are in place.
function Automation:ADDON_LOADED()
    self:SetupAutoRoleCheck()
end

function Automation:SetupAutoRoleCheck()
    if not self.db.AutoRoleCheck then return end

    local LFGListApplicationDialog = _G.LFGListApplicationDialog
    local LFDRoleCheckPopupAcceptButton = _G.LFDRoleCheckPopupAcceptButton
    local LFDRoleCheckPopup = _G.LFDRoleCheckPopup

    -- Auto select LFG role check if the player is not holding Shift.
    if LFGListApplicationDialog and not self._lfgHooked then
        self._lfgHooked = true

        LFGListApplicationDialog:HookScript('OnShow', function()
            if not Automation.db.AutoRoleCheck then return end
            if NRSKNUI:IsFullyRestricted() then return end

            if not Automation:IsOverrideActive() and LFGListApplicationDialog.SignUpButton then
                LFGListApplicationDialog.SignUpButton:Click()
            end
        end)
    end

    -- Auto select LFD role check if the player is not holding Shift.
    if LFDRoleCheckPopup and not self._lfdHooked then
        self._lfdHooked = true

        LFDRoleCheckPopup:HookScript('OnShow', function()
            if not Automation.db.AutoRoleCheck then return end
            if NRSKNUI:IsFullyRestricted() then return end

            if not Automation:IsOverrideActive() and LFDRoleCheckPopupAcceptButton then
                LFDRoleCheckPopupAcceptButton:Click()
            end
        end)
    end

    -- Both frames are hooked, stop watching addon loads.
    if self._lfgHooked and self._lfdHooked then
        self:UnregisterEvent('ADDON_LOADED')
    end
end

function Automation:SetupAutoFillDelete()
    if not self.db.AutoFillDelete or self._deleteHooked then return end
    self._deleteHooked = true

    -- Extract the part of the DELETE_GOOD_ITEM string that comes after the first line break.
    local DeleteLine = select(2, strsplit("@", gsub(DELETE_GOOD_ITEM, "[\r\n]", "@"), 2))

    -- The dialog lands in whichever popup slot is free, so act on the one passed in.
    hooksecurefunc(StaticPopupDialogs['DELETE_GOOD_ITEM'], 'OnShow', function(dialog)
        if not Automation.db.AutoFillDelete then return end

        local editBox = dialog:GetEditBox()
        if editBox:IsShown() then
            -- Hide the edit box and enable the confirmation button to allow automatic deletion without user input.
            editBox:Hide()
            dialog:GetButton1():Enable()

            local text = dialog:GetTextFontString()
            local ngt = gsub(text:GetText(), gsub(DeleteLine, "@", ""), "")
            local link = select(3, GetCursorInfo())
            text:SetText(link and ngt .. link or ngt)
        end
    end)
end

-- Toggle features --

function Automation:ApplyAutoLoot()
    local autoLootEnabled = self.db.AutoLoot and 1 or 0

    SetCVar('autoLootDefault', autoLootEnabled)
end

function Automation:ApplyAutoHideHelptips()
    if not self.db.AutoHideHelptips then return end

    RegisterCVar("hideHelptips", 1)

    -- Close all help tips for the current session and mark them as closed for future sessions.
    for index = 1, NUM_LE_FRAME_TUTORIALS do
        SetCVarBitfield('closedInfoFrames', index, true)
    end
    for index = 1, #Enum.FrameTutorialAccount do
        SetCVarBitfield('closedInfoFramesAccountWide', index, true)
    end
end

-- Toggle an event registration on or off.
function Automation:ToggleEvent(event, enabled)
    if enabled then
        self:RegisterEvent(event)
    else
        self:UnregisterEvent(event)
    end
end

-- Sync event registrations to the current db state.
function Automation:SetupEvents()
    if not self.db.Enabled then return end

    local anyAccept = self:IsAnyAcceptEnabled()
    local anyQuest = self:IsAnyQuestEnabled()

    self:ToggleEvent('CINEMATIC_START', self.db.SkipCinematics)
    self:ToggleEvent('PLAY_MOVIE', self.db.SkipCinematics)
    self:ToggleEvent('MERCHANT_SHOW', self.db.AutoSellJunk or self.db.AutoRepair)
    self:ToggleEvent('LOOT_READY', self.db.AutoLoot and self.db.FastLoot)
    self:ToggleEvent('PARTY_INVITE_REQUEST', self.db.AutoAcceptInvites
        and (self.db.AutoAcceptInvitesFriends or self.db.AutoAcceptInvitesGuild or self.db.AutoAcceptInvitesSelf))
    -- Every dialog event also drives the NPC toggle
    self:ToggleEvent('GOSSIP_SHOW', anyQuest or self.db.AutoDelveGossip)
    self:ToggleEvent('GOSSIP_CLOSED', self.db.AutoQuestGossip or self.db.AutoDelveGossip)
    self:ToggleEvent('QUEST_GREETING', anyQuest)
    self:ToggleEvent('QUEST_DETAIL', anyQuest)
    self:ToggleEvent('QUEST_ACCEPT_CONFIRM', anyAccept)
    self:ToggleEvent('QUEST_COMPLETE', anyQuest)
    self:ToggleEvent('QUEST_AUTOCOMPLETE', self.db.AutoCompleteQuest)
    self:ToggleEvent('QUEST_FINISHED', self.db.AutoCompleteQuest)
    self:ToggleEvent('QUEST_PROGRESS', anyQuest)

    if not anyQuest then
        self:HideNPCButtons()
    end
end

function Automation:ApplySettings()
    if not self.db.Enabled then return end

    self:SetupEvents()
    self:SetupAutoRoleCheck()
    self:SetupAutoFillDelete()
    self:ApplyAutoLoot()
    self:ApplyAutoHideHelptips()
end

function Automation:OnEnable()
    self:RegisterEvent('ADDON_LOADED')
    self:ApplySettings()
end

function Automation:OnDisable()
    self:HideNPCButtons()
end
