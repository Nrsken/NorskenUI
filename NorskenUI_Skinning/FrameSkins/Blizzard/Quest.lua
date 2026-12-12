---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local GetMaterialTextColors = GetMaterialTextColors
local hooksecurefunc = hooksecurefunc
local strmatch = string.match
local format = string.format
local strsub = string.sub
local ipairs = ipairs
local select = select
local Mixin = Mixin
local _G = _G

local COMPLETED_COLOR = QUEST_OBJECTIVE_COMPLETED_FONT_COLOR_DARK_BACKGROUND
local NORMAL_FONT_COLOR = NORMAL_FONT_COLOR
local COMPLETE = COMPLETE

local PANELS = { 'QuestFrameDetailPanel', 'QuestFrameProgressPanel', 'QuestFrameRewardPanel', 'QuestFrameGreetingPanel' }
local SCROLL_FRAMES = { 'QuestDetailScrollFrame', 'QuestProgressScrollFrame', 'QuestRewardScrollFrame', 'QuestGreetingScrollFrame' }
local BUTTONS = {
    'QuestFrameAcceptButton', 'QuestFrameDeclineButton',
    'QuestFrameCompleteButton', 'QuestFrameGoodbyeButton',
    'QuestFrameCompleteQuestButton', 'QuestFrameGreetingGoodbyeButton',
}
-- The map's rewards make money and XP buttons too, the dialog's are plain text
local REWARD_FRAMES = { 'HonorFrame', 'SkillPointFrame', 'ArtifactXPFrame', 'WarModeBonusFrame', 'XPFrame', 'MoneyFrame' }

-- faction seals colour their text for parchment, the light twins read on a dark panel
local SEAL_COLORS = {
    ['480404'] = 'c20606',
    ['042c54'] = '1c86ee',
}
local SEAL_FALLBACK = '99ccff'

-- Outlined first, as swapping the font object resets the color
---@param fontString FontString
local function SetTitleColor(fontString)
    Skinning:HandleOutlineFont(fontString)
    fontString:SetTextColor(NORMAL_FONT_COLOR:GetRGB())
end

---@param fontString FontString
local function SetBodyColor(fontString)
    Skinning:HandleOutlineFont(fontString)
    fontString:SetTextColor(1, 1, 1)
end

-- Rewards --

---@param button table? a reward or required-item button, Blizzard's own fields aren't in the stubs
local function SkinRewardButton(button)
    if not button or button.NUISkinned then return end
    button.NUISkinned = true

    local icon = button.Icon
    if icon then
        Skinning:HandleIcon(icon, true)
        if button.IconBorder then
            Skinning:HandleIconBorder(button.IconBorder, icon.NUIBackdrop)
        end
    end
    -- the brown name plate is parchment art, the name reads fine without it
    if button.NameFrame then
        button.NameFrame:SetAlpha(0)
    end
end

---@param rewardsFrame table QuestInfoRewardsFrame, its pools aren't in the stubs
local function SkinRewards(rewardsFrame)
    for _, button in ipairs(rewardsFrame.RewardButtons) do
        SkinRewardButton(button)
        SetBodyColor(button.Name)
    end
    for _, key in ipairs(REWARD_FRAMES) do
        SkinRewardButton(rewardsFrame[key])
    end
    for button in rewardsFrame.spellRewardPool:EnumerateActive() do
        SkinRewardButton(button)
    end
    for button in rewardsFrame.reputationRewardPool:EnumerateActive() do
        SkinRewardButton(button)
    end
    for header in rewardsFrame.spellHeaderPool:EnumerateActive() do
        header:SetVertexColor(1, 1, 1)
    end
end

-- Quest text --

-- The frames QuestInfo_Display fills inside a window whose parchment a skin removed
local skinnedHosts = {}
local infoTitles, infoTexts
local recolored = false -- The shared quest text carries our colors now
local COMPLETE_SUFFIX = ' (' .. COMPLETE .. ')'

-- Blizzard colors objectives for parchment, a finished one ends in its Complete suffix
local function PaintObjectives()
    for _, objective in ipairs(_G.QuestInfoObjectivesFrame.Objectives) do
        local text = objective:GetText()
        if text and strsub(text, - #COMPLETE_SUFFIX) == COMPLETE_SUFFIX then
            objective:SetTextColor(COMPLETED_COLOR:GetRGB())
        else
            SetBodyColor(objective)
        end
    end
end

local function RecolorSeal()
    local seal = _G.QuestInfoSealFrame
    if not (seal and seal:IsShown()) then return end

    local color, text = strmatch(seal.Text:GetText() or '', '|c[fF][fF](%x%x%x%x%x%x)(.-)|r')
    if not color then return end

    seal.Text:SetText(format('|cff%s%s|r', SEAL_COLORS[color:lower()] or SEAL_FALLBACK, text))
end

---@param r number
---@param g number
---@param b number
---@param tr number
---@param tg number
---@param tb number
local function PaintInfo(r, g, b, tr, tg, tb)
    for _, fontString in ipairs(infoTitles) do
        fontString:SetTextColor(r, g, b)
    end
    for _, fontString in ipairs(infoTexts) do
        fontString:SetTextColor(tr, tg, tb)
    end
end

-- Outlines read on our panels but smudge on parchment, so they come off for the popup
---@param outlined boolean
local function OutlineInfo(outlined)
    local swap = outlined and Skinning.HandleOutlineFont or Skinning.RemoveOutlineFont
    for _, list in ipairs({ infoTitles, infoTexts, _G.QuestInfoObjectivesFrame.Objectives }) do
        for _, fontString in ipairs(list) do
            swap(Skinning, fontString)
        end
    end
    for _, button in ipairs(_G.QuestInfoRewardsFrame.RewardButtons) do
        swap(Skinning, button.Name)
    end
    swap(Skinning, _G.QuestInfoQuestType)
end

-- Every quest window shares this text but the quest log popup keeps its parchment
---@param _template table
---@param parentFrame Frame
local function OnQuestInfoDisplay(_template, parentFrame)
    local infoFrame = _G.QuestInfoFrame
    if not skinnedHosts[parentFrame] then
        -- Blizzard only recolors when the material changes, so hand its colors back itself
        if not recolored then return end
        recolored = false

        local textColor, titleColor = GetMaterialTextColors(infoFrame.material)
        if QuestTextContrast.UseLightText() then
            textColor, titleColor = GetMaterialTextColors('Stone')
        end
        OutlineInfo(false)
        PaintInfo(titleColor[1], titleColor[2], titleColor[3], textColor[1], textColor[2], textColor[3])
        return
    end

    recolored = true
    local r, g, b = NORMAL_FONT_COLOR:GetRGB()
    OutlineInfo(true)
    PaintInfo(r, g, b, 1, 1, 1)
    SetBodyColor(_G.QuestInfoQuestType)
    PaintObjectives()
    RecolorSeal()
    SkinRewards(infoFrame.rewardsFrame)
end

---Our colors on the quest text QuestInfo_Display puts into these frames
---@param ... Frame
function Skinning:SkinQuestInfo(...)
    for index = 1, select('#', ...) do
        skinnedHosts[select(index, ...)] = true
    end
    if infoTitles then return end

    local rewardsFrame = _G.QuestInfoRewardsFrame
    infoTitles = {
        _G.QuestInfoTitleHeader,
        _G.QuestInfoDescriptionHeader,
        _G.QuestInfoObjectivesHeader,
        rewardsFrame.Header,
    }
    infoTexts = {
        _G.QuestInfoDescriptionText,
        _G.QuestInfoObjectivesText,
        _G.QuestInfoGroupSize,
        _G.QuestInfoRewardText,
        _G.QuestInfoTimerText,
        _G.QuestInfoSpellObjectiveLearnLabel,
        rewardsFrame.ItemChooseText,
        rewardsFrame.ItemReceiveText,
        rewardsFrame.PlayerTitleText,
        rewardsFrame.QuestSessionBonusReward,
        rewardsFrame.XPFrame.ReceiveText,
    }
    hooksecurefunc('QuestInfo_Display', OnQuestInfoDisplay)
end

-- the greeting titles carry colour codes for parchment, a fixed colour ignores them as Blizzard's dark mode does
local function PaintGreetingTitles()
    local panel = _G.QuestFrameGreetingPanel --[[@as table]]
    for button in panel.titleButtonPool:EnumerateActive() do
        local text = button:GetFontString()
        text:SetFixedColor(true)
        text:SetTextColor(1, 1, 1)
    end
end

local function PaintProgressMoney()
    SetBodyColor(_G.QuestProgressRequiredMoneyText)
end

-- Skin --

-- Quest portrait --

-- Windows whose quest portrait hangs off another frame's top right corner, by window
local portraitAnchors = {}
---@type Frame
local portraitBackdrop

---@param parentFrame Frame The window QuestFrame_ShowQuestPortrait put the portrait on
local function OnShowQuestPortrait(parentFrame)
    local scene = _G.QuestModelScene
    -- Every show lifts the scene to level 1000, which carries our backdrop over the model
    portraitBackdrop:SetFrameLevel(scene:GetFrameLevel() - 1)

    local anchor = portraitAnchors[parentFrame]
    if not anchor then return end

    scene:ClearAllPoints()
    scene:NCSetPoint('TOPLEFT', anchor, 'TOPRIGHT', 0, 0)
end

---The quest NPC's model, name and text as one panel, beside the window from its top
---@param owner Frame The window that shows the portrait
---@param anchor Frame What the panel hangs off, its top right corner
function Skinning:SkinQuestPortrait(owner, anchor)
    portraitAnchors[owner] = anchor

    local scene = _G.QuestModelScene
    if scene.NUISkinned then return end
    scene.NUISkinned = true

    scene:NCStripTextures('Keyed') -- Main 3d model backdrop texture and border

    local text = scene.ModelTextFrame
    text:NCStripTextures('Keyed') -- The texture behind the text, the name and scroll frame
    text:ClearAllPoints()
    text:NCSetPoint('TOPLEFT', scene, 'BOTTOMLEFT', 0, 0)
    text:NCSetWidth(scene:GetWidth()) -- Sync width with the model, they diff sligtly

    local scroll = _G.QuestNPCModelTextScrollFrame
    if scroll then
        self:HandleTrimScrollBar(scroll.ScrollBar)
        scroll:ClearAllPoints()
        scroll:NCSetPoint('TOPLEFT', text, 'TOPLEFT', 8, -16)
        scroll:NCSetPoint('BOTTOMRIGHT', text, 'BOTTOMRIGHT', -12, 16)
    end

    local npcName = _G.QuestNPCModelNameText
    if npcName then
        npcName:ClearAllPoints()
        npcName:NCSetPoint('TOP', scene, 'TOP', 0, -6)
    end

    local backdrop = self:CreatePanelBackdrop(scene)
    if not backdrop then return end
    backdrop:ClearAllPoints()
    backdrop:NCSetPoint('TOPLEFT', scene, 'TOPLEFT')
    backdrop:NCSetPoint('BOTTOMRIGHT', text, 'BOTTOMRIGHT')
    portraitBackdrop = backdrop

    -- Splits the model from the name and text under it
    local art = scene.ModelBackground
    local divider = backdrop:CreateTexture(nil, 'ARTWORK')
    ---@cast divider Texture & SkinnedDividerMixin
    Mixin(divider, self.DividerMixin)
    divider:SetColorTexture(1, 1, 1, 1)
    divider:NCSetPoint('BOTTOMLEFT', art, 2)
    divider:NCSetPoint('BOTTOMRIGHT', art, -2)
    divider:SetHeight(1)
    divider:NUIUpdateSkinColors()
    self:RegisterSkinned(divider)

    hooksecurefunc('QuestFrame_ShowQuestPortrait', OnShowQuestPortrait)
end

Skinning:RegisterSkin('Blizzard_UIPanels_Game', 'QuestFrame', function(S)
    local frame = _G.QuestFrame
    if not frame then return end

    S:HandlePortraitFrame(frame)

    -- every panel re-atlases its parchment on show, ClearHide keeps it at alpha 0 through that
    for _, name in ipairs(PANELS) do
        _G[name]:NCStripTextures('ClearHide')
    end
    for _, name in ipairs(SCROLL_FRAMES) do
        local scroll = _G[name]
        scroll:NCStripTextures('ClearHide')
        S:HandleTrimScrollBar(scroll.ScrollBar)
    end
    for _, name in ipairs(BUTTONS) do
        S:HandleButton(_G[name])
    end
    _G.QuestGreetingFrameHorizontalBreak:SetAlpha(0)

    for index = 1, 6 do
        SkinRewardButton(_G['QuestProgressItem' .. index])
    end
    S:SkinQuestPortrait(frame, frame)
    S:SkinQuestInfo(_G.QuestDetailScrollChildFrame, _G.QuestRewardScrollChildFrame)

    -- Only QuestFrame.lua calls these two, so they never reach text outside the dialog
    hooksecurefunc('QuestFrame_SetTitleTextColor', SetTitleColor)
    hooksecurefunc('QuestFrame_SetTextColor', SetBodyColor)
    hooksecurefunc('QuestFrameProgressItems_Update', PaintProgressMoney)

    -- OnShow is bound in XML, the global hook only sees the QUEST_LOG_UPDATE refresh
    _G.QuestFrameGreetingPanel:HookScript('OnShow', PaintGreetingTitles)
    hooksecurefunc('QuestFrameGreetingPanel_OnShow', PaintGreetingTitles)
end)
