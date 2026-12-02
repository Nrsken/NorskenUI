---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class TalentsModule
local Talents = NRSKNUI:GetModule('Talents')
local ButtonStyle = NRSKNUI.Enum.ButtonStyle
local L = NRSKNUI.Libs.AL
function Talents:UpdateDB() self.db = self.namespace.profile end

local GetNumSpecializations = GetNumSpecializations
local CreateAtlasMarkup = CreateAtlasMarkup
local GameTooltip_Hide = GameTooltip_Hide
local hooksecurefunc = hooksecurefunc
local issecretvalue = issecretvalue
local CreateFrame = CreateFrame
local GameTooltip = GameTooltip
local format = string.format
local EventUtil = EventUtil
local strfind = string.find
local UnitLevel = UnitLevel
local gsub = string.gsub
local ipairs = ipairs

local GetHeroTalentSpecsForClassSpec = C_ClassTalents.GetHeroTalentSpecsForClassSpec
local CanPlayerUseTalentSpecUI = C_SpecializationInfo.CanPlayerUseTalentSpecUI
local GetSpecializationInfo = C_SpecializationInfo.GetSpecializationInfo
local RemoveMessageEventFilter = ChatFrameUtil.RemoveMessageEventFilter
local GetActiveHeroTalentSpec = C_ClassTalents.GetActiveHeroTalentSpec
local AddMessageEventFilter = ChatFrameUtil.AddMessageEventFilter
local SetSpecialization = C_SpecializationInfo.SetSpecialization
local ContinueOnAddOnLoaded = EventUtil.ContinueOnAddOnLoaded
local GetActiveConfigID = C_ClassTalents.GetActiveConfigID
local GetSubTreeInfo = C_Traits.GetSubTreeInfo
local GetEntryInfo = C_Traits.GetEntryInfo
local SetSelection = C_Traits.SetSelection
local GetNodeInfo = C_Traits.GetNodeInfo

local ERR_SPELL_UNLEARNED_S = ERR_SPELL_UNLEARNED_S
local ERR_LEARN_ABILITY_S = ERR_LEARN_ABILITY_S
local ERR_LEARN_PASSIVE_S = ERR_LEARN_PASSIVE_S
local ERR_LEARN_SPELL_S = ERR_LEARN_SPELL_S

local talentsFrame
local buttons = {}

-- Spec Buttons --

local BUTTON_SIZE = 40
local SPACING = 4

local function OnEnter(self)
    GameTooltip:SetOwner(self, 'ANCHOR_RIGHT')
    GameTooltip:SetText(self.specName)
    GameTooltip:Show()
end

local function OnClick(self)
    if NRSKNUI:InCombat() then return end
    SetSpecialization(self.specIndex)
end

-- Hero Switch --

local RIGHT_CLICK = CreateAtlasMarkup('NPE_RightClick', 18, 18)

-- The hero tree the player isn't on, with what SetSelection needs to switch to it
local function FindOtherHeroTree()
    local configID = GetActiveConfigID()
    if not configID then return end

    local trees, requiredLevel = GetHeroTalentSpecsForClassSpec(configID)
    local activeTree = GetActiveHeroTalentSpec()
    if not trees or not activeTree or not requiredLevel or requiredLevel > UnitLevel('player') then return end

    for _, treeID in ipairs(trees) do
        if treeID ~= activeTree then
            local tree = GetSubTreeInfo(configID, treeID)
            for _, nodeID in ipairs(tree.subTreeSelectionNodeIDs) do
                local node = GetNodeInfo(configID, nodeID)
                if node.isVisible and node.isAvailable then
                    for _, entryID in ipairs(node.entryIDs) do
                        if GetEntryInfo(configID, entryID).subTreeID == treeID then
                            return configID, nodeID, entryID, tree
                        end
                    end
                end
            end
        end
    end
end

local function OnOverlayEnter(self)
    local configID, _, _, tree = FindOtherHeroTree()
    if not configID then return end

    local name = CreateAtlasMarkup(tree.iconElementID, 16, 16) .. ' ' .. NRSKNUI:ColorTextByClass(tree.name, NRSKNUI.MyClass)
    GameTooltip:SetOwner(self, 'ANCHOR_RIGHT')
    GameTooltip:SetText(format(L['%s Switch to %s'], RIGHT_CLICK, name))
    GameTooltip:Show()
end

local function OnOverlayClick(self)
    if NRSKNUI:InCombat() then return end

    local configID, nodeID, entryID = FindOtherHeroTree()
    if not configID then return end

    SetSelection(configID, nodeID, entryID)
    OnOverlayEnter(self)
end

-- Made at load as SetPassThroughButtons is protected, parented once the talents UI loads
local heroOverlay = CreateFrame('Button')
heroOverlay:RegisterForClicks('RightButtonUp')
-- Left clicks still reach Blizzard's button and open its hero talent dialog
heroOverlay:SetPassThroughButtons('LeftButton')
heroOverlay:SetPropagateMouseMotion(true)
heroOverlay:SetScript('OnEnter', OnOverlayEnter)
heroOverlay:SetScript('OnLeave', GameTooltip_Hide)
heroOverlay:SetScript('OnClick', OnOverlayClick)
heroOverlay:Hide()

-- Learn Messages --

local function ToPattern(text)
    local escaped = gsub(text, '[%(%)%.%+%-%*%?%[%]%^%$]', '%%%0')
    return '^' .. gsub(escaped, '%%s', '.+') .. '$'
end

local LEARN_PATTERNS = {
    ToPattern(ERR_LEARN_SPELL_S),
    ToPattern(ERR_LEARN_ABILITY_S),
    ToPattern(ERR_LEARN_PASSIVE_S),
    ToPattern(ERR_SPELL_UNLEARNED_S),
}

local filtering = false

local function FilterLearnMessage(_, _, message)
    -- Chat can turn secret during an encounter
    if issecretvalue(message) then return false end

    for _, pattern in ipairs(LEARN_PATTERNS) do
        if strfind(message, pattern) then return true end
    end
    return false
end

local function UpdateLearnFilter()
    local wanted = Talents:IsEnabled() and Talents.db.HideLearnMessages
    if wanted == filtering then return end

    filtering = wanted
    if wanted then
        AddMessageEventFilter('CHAT_MSG_SYSTEM', FilterLearnMessage)
    else
        RemoveMessageEventFilter('CHAT_MSG_SYSTEM', FilterLearnMessage)
    end
end

-- Lifecycle --

-- The talents frame also shows inspected and linked builds
local function UpdateButtons()
    local db = Talents.db
    local shown = Talents:IsEnabled() and not talentsFrame:IsInspecting()
    local canSwitch = CanPlayerUseTalentSpecUI()
    local activeSpec = NRSKNUI.MySpec.id
    for _, button in ipairs(buttons) do
        local active = button.specID == activeSpec
        button:SetShown(shown and db.SpecButtons)
        button:SetEnabled(canSwitch and not active)
        button:SetAlpha(active and 1 or 0.5)
    end
    heroOverlay:SetShown(shown and db.HeroSwitch)
end

local function Setup()
    if talentsFrame then return end

    talentsFrame = PlayerSpellsFrame.TalentsFrame
    for index = 1, GetNumSpecializations() do
        local specID, name, _, icon = GetSpecializationInfo(index)
        local button = CreateFrame('Button', nil, talentsFrame, 'BackdropTemplate')
        button:NCSetSize(BUTTON_SIZE, BUTTON_SIZE)
        button:NCStyleButton(ButtonStyle.Overlay)
        button:NCAddBorders()
        if index == 1 then
            button:NCSetPoint('RIGHT', talentsFrame.PvPTalentSlotTray.Label, 'LEFT', -20, 0)
        else
            button:NCSetPoint('RIGHT', buttons[index - 1], 'LEFT', -SPACING, 0)
        end

        local texture = button:CreateTexture(nil, 'BORDER')
        texture:NCSetInside(button, 0, 0)
        texture:NCSetZoom()
        texture:SetTexture(icon)

        button:SetScript('OnEnter', OnEnter)
        button:SetScript('OnLeave', GameTooltip_Hide)
        button:SetScript('OnClick', OnClick)
        button.specIndex = index
        button.specID = specID
        button.specName = name
        buttons[index] = button
    end

    heroOverlay:SetParent(talentsFrame.HeroTalentsContainer.HeroSpecButton)
    heroOverlay:SetAllPoints()

    hooksecurefunc(talentsFrame, 'UpdateInspecting', UpdateButtons)
    -- Whether specs can be switched changes with level, so read it again on each open
    talentsFrame:HookScript('OnShow', UpdateButtons)
end

---@param _ NorskenCore.Apply
function Talents:ApplySettings(_)
    UpdateLearnFilter()
    if not talentsFrame then return end

    UpdateButtons()
end

function Talents:OnEnable()
    UpdateLearnFilter()
    ContinueOnAddOnLoaded('Blizzard_PlayerSpells', function()
        if not self:IsEnabled() then return end

        Setup()
        self:RegisterMessage('NRSKNUI_SPEC_UPDATED', UpdateButtons)
        UpdateButtons()
    end)
end

function Talents:OnDisable()
    UpdateLearnFilter()
    if not talentsFrame then return end

    UpdateButtons()
end
