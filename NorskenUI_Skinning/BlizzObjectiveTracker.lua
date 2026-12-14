---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class BlizzObjectiveTrackerModule
local ObjectiveTracker = NRSKNUI:GetModule('BlizzObjectiveTracker')
function ObjectiveTracker:UpdateDB()
    self.skinDB = NRSKNUI.Skinning.namespace.profile.BlizzardElements
    self.db = self.skinDB.ObjectiveTracker
end

---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')
---@class BlizzardMessagesModule
local BlizzardMessages = NRSKNUI:GetModule('BlizzardMessages')

local hooksecurefunc = hooksecurefunc
local CreateFrame = CreateFrame
local select = select
local max = math.max
local min = math.min
local pairs = pairs

local GetAffixInfo = C_ChallengeMode.GetAffixInfo

local CHALLENGE_MODE_EXTRA_AFFIX_INFO = CHALLENGE_MODE_EXTRA_AFFIX_INFO
local OBJECTIVE_TRACKER_COLOR = OBJECTIVE_TRACKER_COLOR

ObjectiveTracker.coloredHeaders = {}
ObjectiveTracker.coloredProgressBars = {}
ObjectiveTracker.coloredBlocks = {}

-- Blizzard's own hover step, from its 0.749 title gold to 1
local QUEST_HOVER_SCALE = 1.35
-- Least hover blend toward white, bright colors can't brighten
local QUEST_HOVER_WHITE = 0.45

-- Filled in place, so STYLE_COLORS keeps pointing at them
local titleColor = { 0, 0, 0 }
local titleHoverColor = { 0, 0, 0 }
local objectiveColor = { 0, 0, 0 }
local objectiveHoverColor = { 0, 0, 0 }

local TITLE_COLORS = { titleColor, titleHoverColor }
local OBJECTIVE_COLORS = { objectiveColor, objectiveHoverColor }

-- Resting and hover color for each style, a style's own hover one included
local STYLE_COLORS = {
    [OBJECTIVE_TRACKER_COLOR.Header] = TITLE_COLORS,
    [OBJECTIVE_TRACKER_COLOR.HeaderHighlight] = TITLE_COLORS,
    [OBJECTIVE_TRACKER_COLOR.Normal] = OBJECTIVE_COLORS,
    [OBJECTIVE_TRACKER_COLOR.NormalHighlight] = OBJECTIVE_COLORS,
}

-- The tracker only ever colors by RGB, so the alpha is dropped here rather than at every call.
---@return number r, number g, number b
local function TrackerColor()
    local objDb = ObjectiveTracker.db
    local r, g, b = NRSKNUI:GetAccentColor(objDb.ColorMode, objDb.CustomColor)
    return r, g, b
end

-- Brighter first, what a channel already at full can't take goes toward white
---@param color number[]
---@param hover number[]
local function FillHoverColor(color, hover)
    local r, g, b = color[1], color[2], color[3]
    local scale = min(QUEST_HOVER_SCALE, 1 / max(r, g, b, 0.01))
    local toWhite = max(QUEST_HOVER_WHITE, 1 - scale / QUEST_HOVER_SCALE)
    hover[1], hover[2], hover[3] = NRSKNUI:ColorGradient(toWhite, 1, r * scale, g * scale, b * scale, 1, 1, 1)
end

local function ReadTextColors()
    local objDb = ObjectiveTracker.db
    titleColor[1], titleColor[2], titleColor[3] = NRSKNUI:GetAccentColor(objDb.QuestTitleColorMode, objDb.QuestTitleCustomColor)
    objectiveColor[1], objectiveColor[2], objectiveColor[3] = NRSKNUI:GetAccentColor(objDb.ObjectiveColorMode, objDb.ObjectiveCustomColor)
    FillHoverColor(titleColor, titleHoverColor)
    FillHoverColor(objectiveColor, objectiveHoverColor)
end

function ObjectiveTracker:OnEnable()
    if NRSKNUI:ShouldNotLoadModule() then return end

    self:SkinObjectiveTracker()
    NRSKNUI.GUI.RegisterCallback(self, 'ThemeChanged', function()
        local objDb = self.db
        local themed = objDb.ColorMode == 'theme' or objDb.QuestTitleColorMode == 'theme' or objDb.ObjectiveColorMode == 'theme'
        if not themed then return end
        self:ApplySettings()
    end)
end

local function ReskinQuestIcon(button, skipBorder)
    if not button then return end
    if not button.SetNormalTexture then return end
    if button.styled then return end

    button:SetNormalTexture(0)
    button:SetPushedTexture(0)

    local highlight = button:GetHighlightTexture()
    if highlight then highlight:SetColorTexture(1, 1, 1, 0.25) end

    local icon = button.icon or button.Icon
    if icon and not skipBorder then
        icon:NCSetZoom()
        button:NCAddBorders()
    end

    button.styled = true
end

local function ReskinQuestIcons(_, block)
    ReskinQuestIcon(block.ItemButton)
    ReskinQuestIcon(block.rightEdgeFrame, true)
end

-- Quest text colors --

---@class TrackerTextString : FontString
---@field colorStyle table?

-- Complete, failed, timed and difficulty colors have no entry and stay Blizzard's
---@param fs TrackerTextString
---@param hovered boolean?
local function PaintString(fs, hovered)
    local colors = STYLE_COLORS[fs.colorStyle]
    if not colors then return end
    local color = hovered and colors[2] or colors[1]
    BlizzardMessages:SetOwnTextColor(fs, color[1], color[2], color[3])
end

-- Hover is read off the block, as Blizzard only swaps styles on quest blocks
local function PaintHeader(block)
    -- Some blocks have no title, as Blizzard's own UpdateHighlight checks too
    if not block.HeaderText then return end
    PaintString(block.HeaderText, block.isHighlighted)
end

local function PaintLine(block, line)
    PaintString(line.Text, block.isHighlighted)
    if line.Dash then
        local dash = block.isHighlighted and objectiveHoverColor or objectiveColor
        BlizzardMessages:SetOwnTextColor(line.Dash, dash[1], dash[2], dash[3])
    end
end

local function PaintBlock(block)
    PaintHeader(block)
    for _, line in pairs(block.usedLines) do
        PaintLine(block, line)
    end
end

local function OnAddObjective(block, objectiveKey)
    PaintLine(block, block.usedLines[objectiveKey])
end

local function HookBlockColors(_, block)
    -- The fixed scenario blocks don't take Blizzard's block methods
    if not block.UpdateHighlight then return end
    if ObjectiveTracker.coloredBlocks[block] then return end

    hooksecurefunc(block, 'SetHeader', PaintHeader)
    hooksecurefunc(block, 'AddObjective', OnAddObjective)
    hooksecurefunc(block, 'UpdateHighlight', PaintBlock)
    ObjectiveTracker.coloredBlocks[block] = true
    PaintBlock(block)
end

local function ReskinHeader(header, r, g, b)
    if not header then return end

    if header.styled then
        if header.Text then header.Text:SetTextColor(r, g, b) end
        if header.bg then header.bg:SetVertexColor(r, g, b, 1) end
        return
    end

    header.Text:SetTextColor(r, g, b)
    header.Background:SetTexture(nil)

    -- Creates a shadow background
    local shadow = header:CreateTexture(nil, 'BORDER')
    shadow:SetAtlas('UI-Journeys-Paragon-Level-divider')
    shadow:SetDesaturated(true)
    shadow:SetVertexColor(0, 0, 0, 1)
    shadow:SetPoint('CENTER', -11, -12)
    shadow:SetSize(37, 320)
    shadow:SetRotation(math.pi / 2)
    header.shadow = shadow

    local bg = header:CreateTexture(nil, 'ARTWORK')
    bg:SetAtlas('UI-Journeys-Paragon-Level-divider')
    bg:SetDesaturated(true)
    bg:SetVertexColor(r, g, b, 1)
    bg:SetPoint('CENTER', -11, -12)
    bg:SetSize(31, 320)
    bg:SetRotation(math.pi / 2)
    header.bg = bg

    ObjectiveTracker.coloredHeaders[header] = true
    header.styled = true
end

local function ReskinProgressBar(bar, r, g, b)
    if not bar then return end

    if bar.styled then
        bar:SetStatusBarColor(r, g, b)
        return
    end

    -- The tracker drives the fill colour itself, so the shared handler is told to leave it be.
    Skinning:HandleStatusBar(bar, true)
    bar:SetStatusBarColor(r, g, b)

    ObjectiveTracker.coloredProgressBars[bar] = true
    bar.styled = true
end

local function ApplyLabelFont(label)
    local fontDB = ObjectiveTracker.db
    if not fontDB or not fontDB.FontStyling then return end

    local fontPath = NRSKNUI:ResolveMediaPath('font', ObjectiveTracker.skinDB.FontFace)
    local outline = 'OUTLINE'

    label:SetFont(fontPath, fontDB.QuestTextSize or 12, outline)

    local shadowDb = ObjectiveTracker.skinDB.FontShadow
    if shadowDb and shadowDb.Enabled then
        local c = shadowDb.Color or { 0, 0, 0, 1 }
        label:SetShadowColor(c[1] or 0, c[2] or 0, c[3] or 0, c[4] or 1)
        label:SetShadowOffset(shadowDb.OffsetX or 1, shadowDb.OffsetY or -1)
    else
        label:SetShadowColor(0, 0, 0, 0)
        label:SetShadowOffset(0, 0)
    end
end

local function ProgressBarHook(tracker, key)
    local progressBar = tracker.usedProgressBars and tracker.usedProgressBars[key]
    local bar = progressBar and progressBar.Bar
    if bar then
        ReskinProgressBar(bar, TrackerColor())

        local icon = bar.Icon
        if icon and icon:IsShown() and not icon.styled then
            icon:SetMask('')
            Skinning:HandleIcon(icon, true)

            icon:SetSize(24, 24)
            icon:ClearAllPoints()
            icon:SetPoint('LEFT', bar, 'RIGHT', 4, 0)

            icon.styled = true
        end

        if icon and icon.NUIBackdrop then
            icon.NUIBackdrop:SetShown(icon:IsShown() and icon:GetTexture() ~= nil)
        end

        local label = bar.Label
        if label then
            label:ClearAllPoints()
            label:SetPoint('CENTER', bar, 'CENTER', 0, 0)
            ApplyLabelFont(label)
        end
    end
end

local function TimerBarHook(tracker, key)
    local timerBar = tracker.usedTimerBars and tracker.usedTimerBars[key]
    local bar = timerBar and timerBar.Bar
    if bar then
        ReskinProgressBar(bar, TrackerColor())
    end
end

function ObjectiveTracker:SkinObjectiveTracker()
    if self.skinned then return end
    if not ObjectiveTrackerFrame then return end

    local objDb = self.db
    if not objDb or not objDb.Enabled then return end

    local r, g, b = TrackerColor()
    ReadTextColors()

    local mainHeader = ObjectiveTrackerFrame.Header
    if mainHeader then
        for i = 1, mainHeader:GetNumRegions() do
            local region = select(i, mainHeader:GetRegions())
            if region and region:IsObjectType('Texture') then
                region:SetTexture(nil)
            end
        end

        local mainMinimize = mainHeader.MinimizeButton
        if mainMinimize then
            Skinning:ReskinCollapse(mainMinimize)
            ---@cast mainMinimize Button & NUICollapseButtonMixin
            if mainHeader.SetCollapsed then
                hooksecurefunc(mainHeader, 'SetCollapsed', function(_, collapsed)
                    -- Blizzard sets the atlas on the textures themselves, which the button hooks never see
                    mainMinimize:SetNormalTexture(NRSKNUI.ClearTexture)
                    mainMinimize:SetPushedTexture(NRSKNUI.ClearTexture)
                    mainMinimize:NUIDoCollapse(collapsed)
                end)
            end
        end
    end

    local trackers = {
        ScenarioObjectiveTracker,
        UIWidgetObjectiveTracker,
        CampaignQuestObjectiveTracker,
        QuestObjectiveTracker,
        AdventureObjectiveTracker,
        AchievementObjectiveTracker,
        MonthlyActivitiesObjectiveTracker,
        ProfessionsRecipeTracker,
        BonusObjectiveTracker,
        WorldQuestObjectiveTracker,
        InitiativeTasksObjectiveTracker,
    }

    for _, tracker in pairs(trackers) do
        if tracker then
            if tracker.Header then
                ReskinHeader(tracker.Header, r, g, b)
            end
            hooksecurefunc(tracker, 'AddBlock', ReskinQuestIcons)
            hooksecurefunc(tracker, 'AddBlock', HookBlockColors)
            hooksecurefunc(tracker, 'GetProgressBar', ProgressBarHook)
            hooksecurefunc(tracker, 'GetTimerBar', TimerBarHook)
        end
    end

    self:SkinScenarioTracker()

    self.skinned = true
end

--- Lets addon-owned tracker modules opt their header into the accent colouring.
---@param header Frame
function ObjectiveTracker:SkinModuleHeader(header)
    if not self.skinned then return end

    ReskinHeader(header, TrackerColor())
end

function ObjectiveTracker:SkinScenarioTracker()
    if not ScenarioObjectiveTracker then return end

    local stageBlock = ScenarioObjectiveTracker.StageBlock
    if stageBlock then
        hooksecurefunc(stageBlock, 'UpdateStageBlock', function(block)
            if block.NormalBG then
                block.NormalBG:SetTexture('')
            end
            if not block.bg and block.GlowTexture then
                local bg = CreateFrame('Frame', nil, block, 'BackdropTemplate')
                bg:SetPoint('TOPLEFT', block.GlowTexture, 0, -2)
                bg:SetPoint('BOTTOMRIGHT', block.GlowTexture, 4, 2)
                bg:SetBackdrop({ bgFile = NRSKNUI.WhiteTexture })
                bg:SetBackdropColor(0, 0, 0, 0.5)
                bg:SetFrameLevel(block:GetFrameLevel() - 1)
                bg:NCAddBorders()
                block.bg = bg
            end
        end)

        hooksecurefunc(stageBlock, 'UpdateWidgetRegistration', function(stageBlockSelf)
            local widgetContainer = stageBlockSelf.WidgetContainer
            if widgetContainer and widgetContainer.widgetFrames then
                for _, widgetFrame in pairs(widgetContainer.widgetFrames) do
                    if widgetFrame.Frame then
                        widgetFrame.Frame:SetAlpha(0)
                    end

                    local bar = widgetFrame.TimerBar
                    if bar and not bar.bg then
                        local bg = CreateFrame('Frame', nil, bar, 'BackdropTemplate')
                        bg:SetAllPoints(bar)
                        bg:SetBackdrop({ bgFile = NRSKNUI.WhiteTexture })
                        bg:SetBackdropColor(0, 0, 0, 0.25)
                        bg:SetFrameLevel(bar:GetFrameLevel() - 1)
                        bar.bg = bg
                    end

                    if widgetFrame.CurrencyContainer and widgetFrame.currencyPool then
                        for currencyFrame in widgetFrame.currencyPool:EnumerateActive() do
                            if currencyFrame.Icon and not currencyFrame.styled then
                                currencyFrame.Icon:NCSetZoom()
                                currencyFrame:NCAddBorders()
                                currencyFrame.styled = true
                            end
                        end
                    end
                end
            end
        end)
    end

    local challengeBlock = ScenarioObjectiveTracker.ChallengeModeBlock
    if challengeBlock then
        hooksecurefunc(challengeBlock, 'SetUpAffixes', function(challengeBlockSelf)
            if not challengeBlockSelf.affixPool then return end
            for frame in challengeBlockSelf.affixPool:EnumerateActive() do
                if frame.Border then
                    frame.Border:SetTexture(nil)
                end
                if frame.Portrait and not frame.styled then
                    frame.Portrait:NCSetZoom()
                    frame:NCAddBorders()
                    frame.styled = true
                end

                if frame.Portrait then
                    if frame.info then
                        local info = CHALLENGE_MODE_EXTRA_AFFIX_INFO[frame.info.key]
                        if info then
                            frame.Portrait:SetTexture(info.texture)
                        end
                    elseif frame.affixID then
                        local filedataid = select(3, GetAffixInfo(frame.affixID))
                        frame.Portrait:SetTexture(filedataid)
                    end
                end
            end
        end)

        hooksecurefunc(challengeBlock, 'Activate', function(block)
            if block.styled then return end

            if block.TimerBG then block.TimerBG:Hide() end
            if block.TimerBGBack then block.TimerBGBack:Hide() end

            if block.TimerBGBack then
                local timerbg = CreateFrame('Frame', nil, block, 'BackdropTemplate')
                timerbg:SetPoint('TOPLEFT', block.TimerBGBack, 6, -2)
                timerbg:SetPoint('BOTTOMRIGHT', block.TimerBGBack, -6, -5)
                timerbg:SetBackdrop({ bgFile = NRSKNUI.WhiteTexture })
                timerbg:SetBackdropColor(0, 0, 0, 0.3)
                timerbg:SetFrameLevel(block:GetFrameLevel() - 1)
                block.timerbg = timerbg
            end

            if block.StatusBar then
                block.StatusBar:SetStatusBarTexture(NRSKNUI.Media.Statusbars.NorskenUI)
                block.StatusBar:SetStatusBarColor(TrackerColor())
                block.StatusBar:SetHeight(10)
            end

            local region3 = select(3, block:GetRegions())
            if region3 then region3:Hide() end

            local bg = CreateFrame('Frame', nil, block, 'BackdropTemplate')
            bg:SetPoint('TOPLEFT', block, 4, -2)
            bg:SetPoint('BOTTOMRIGHT', block, -4, 0)
            bg:SetBackdrop({ bgFile = NRSKNUI.WhiteTexture })
            bg:SetBackdropColor(0, 0, 0, 0.5)
            bg:SetFrameLevel(block:GetFrameLevel() - 1)
            bg:NCAddBorders()
            block.bg = bg

            block.styled = true
        end)
    end

    hooksecurefunc(ScenarioObjectiveTracker, 'UpdateSpellCooldowns', function(scenarioSelf)
        if not scenarioSelf.spellFramePool then return end
        for spellFrame in scenarioSelf.spellFramePool:EnumerateActive() do
            local spellButton = spellFrame.SpellButton
            if spellButton and not spellButton.styled then
                if spellButton.Icon then
                    spellButton.Icon:NCSetZoom()
                    spellButton:NCAddBorders()
                end
                spellButton:SetNormalTexture(0)
                spellButton:SetPushedTexture(0)

                local hl = spellButton:GetHighlightTexture()
                if hl then
                    hl:SetColorTexture(1, 1, 1, 0.25)
                end

                spellButton.styled = true
            end
        end
    end)
end

function ObjectiveTracker:StyleFonts()
    local fontDB = self.db
    if not fontDB or not fontDB.Enabled or not fontDB.FontStyling then return end

    local fontPath = NRSKNUI:ResolveMediaPath('font', self.skinDB.FontFace)
    local outline = 'OUTLINE'

    local function ApplyFont(fontObject, size)
        if not fontObject then return end
        fontObject:SetFont(fontPath, size, outline)

        local shadowDb = self.skinDB.FontShadow
        if shadowDb and shadowDb.Enabled then
            local c = shadowDb.Color or { 0, 0, 0, 1 }
            fontObject:SetShadowColor(c[1] or 0, c[2] or 0, c[3] or 0, c[4] or 1)
            fontObject:SetShadowOffset(shadowDb.OffsetX or 1, shadowDb.OffsetY or -1)
        else
            fontObject:SetShadowColor(0, 0, 0, 0)
            fontObject:SetShadowOffset(0, 0)
        end
    end

    ApplyFont(_G.ObjectiveTrackerLineFont, fontDB.QuestTextSize)
    ApplyFont(_G.ObjectiveTrackerHeaderFont, fontDB.QuestTitleSize)

    for bar in pairs(self.coloredProgressBars) do
        if bar.Label then
            ApplyFont(bar.Label, fontDB.QuestTextSize)
        end
    end
end

function ObjectiveTracker:UpdateColors()
    local objDb = self.db
    if not objDb then return end

    local r, g, b = TrackerColor()

    for header in pairs(self.coloredHeaders) do
        if header.Text then header.Text:SetTextColor(r, g, b) end
        if header.bg then header.bg:SetVertexColor(r, g, b, 1) end
    end

    for bar in pairs(self.coloredProgressBars) do
        bar:SetStatusBarColor(r, g, b)
    end

    local challengeBlock = ScenarioObjectiveTracker and ScenarioObjectiveTracker.ChallengeModeBlock
    if challengeBlock and challengeBlock.StatusBar then
        challengeBlock.StatusBar:SetStatusBarColor(r, g, b)
    end

    ReadTextColors()
    for block in pairs(self.coloredBlocks) do
        PaintBlock(block)
    end
end

function ObjectiveTracker:ApplySettings()
    if NRSKNUI:ShouldNotLoadModule() then return end
    if not self.db.Enabled then return end

    self:SkinObjectiveTracker()
    self:UpdateColors()
    self:StyleFonts()
end

function ObjectiveTracker:OnDisable()
    NRSKNUI.GUI.UnregisterCallback(self, 'ThemeChanged')
end
