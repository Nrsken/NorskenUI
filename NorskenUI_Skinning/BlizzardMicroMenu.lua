---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class MicroMenuModule
local MM = NRSKNUI:GetModule('MicroMenu')
local L = NRSKNUI.Libs.AL
function MM:UpdateDB() self.db = NRSKNUI.Skinning.namespace.profile.MicroMenu end

local hooksecurefunc = hooksecurefunc
local UIFrameFadeOut = UIFrameFadeOut
local UIFrameFadeIn = UIFrameFadeIn
local CreateFrame = CreateFrame
local MicroMenu = MicroMenu
local ipairs = ipairs
local unpack = unpack
local _G = _G

local microButtons = {
    "CharacterMicroButton",
    "SpellbookMicroButton",
    "TalentMicroButton",
    "AchievementMicroButton",
    "QuestLogMicroButton",
    "GuildMicroButton",
    "LFDMicroButton",
    "CollectionsMicroButton",
    "EJMicroButton",
    "StoreMicroButton",
    "MainMenuMicroButton",
    "HelpMicroButton",
    "ProfessionMicroButton",
    "PlayerSpellsMicroButton",
    "HousingMicroButton"
}

local hooksApplied = false
local refreshHooked = false
local microBar

function MM:OnEnable()
    if NRSKNUI:ShouldNotLoadModule() then return end

    NRSKNUI:RunWhenSafe(function()
        self:CreateMicroBar()
        self:SetupMouseover()
        self:UpdateMicroBar()
    end)

    -- Blizzard takes the buttons back whenever its set changes
    if not refreshHooked then
        hooksecurefunc(MicroMenu, 'RefreshButtons', function()
            if self:IsEnabled() then
                self:UpdateMicroBar()
            end
        end)
        refreshHooked = true
    end
end

function MM:GetParentFrame()
    if not self.db.Enabled then return UIParent end

    local anchorType = self.db.anchorFrameType
    if anchorType == "SCREEN" or anchorType == "UIPARENT" then
        return UIParent
    end
    return _G[self.db.ParentFrame] or UIParent
end

function MM:CreateMicroBar()
    if self.microBar then return end

    microBar = CreateFrame("Frame", "NRSKNUI_MicroBar", UIParent)
    microBar:SetRolesets("microMenu")
    microBar:SetSize(250, 40)
    self.microBar = microBar

    local backdrop = CreateFrame("Frame", nil, microBar, "BackdropTemplate")
    backdrop:SetFrameLevel(microBar:GetFrameLevel() - 1)
    backdrop:SetAllPoints(microBar)
    backdrop:SetBackdrop({ bgFile = NRSKNUI.WhiteTexture })
    backdrop:SetBackdropColor(unpack(NRSKNUI:GetBackdropColor(self.db)))
    microBar.backdrop = backdrop

    local borderFrame = CreateFrame("Frame", nil, backdrop)
    borderFrame:SetAllPoints(backdrop)
    borderFrame:SetFrameStrata("DIALOG")
    borderFrame:SetFrameLevel(microBar:GetFrameLevel() + 1)
    backdrop:NCAddBorders()
    backdrop:SetBorderColor(unpack(NRSKNUI:GetBorderColor(self.db, 'BackdropBorderColor')))
    backdrop:SetBorderParent(borderFrame)
    microBar.borderFrame = borderFrame

    NRSKNUI.Anchors:Register(self, 'MicroMenu', self.microBar, 'microMenu', { groups = 'actionBars', displayName = L['Micro Menu'] })

    self:ApplySettings()
end

function MM:UpdateMicroBar()
    if not microBar then return end
    NRSKNUI:RunWhenSafe(function()
        local visibleButtons = {}
        local buttonPerRow = 15

        for _, name in ipairs(microButtons) do
            local button = _G[name]
            -- Only the buttons Blizzard's menu took keep a layoutIndex, the rest are left shown
            if button and button.layoutIndex then
                -- Hidden ones too, one left in MicroMenu has no position for its GetEdgeButton
                button:SetParent(microBar)

                if button:IsShown() then
                    table.insert(visibleButtons, button)

                    if button.Background then
                        button.Background:SetTexture(nil)
                        button.Background:Hide()
                    end
                    if button.PushedBackground then
                        button.PushedBackground:SetTexture(nil)
                        button.PushedBackground:Hide()
                    end
                end
            end
        end

        local numButtons = #visibleButtons
        if numButtons == 0 then
            microBar:SetSize(100, 40)
            microBar:NCRefreshGridPoint()
            return
        end

        local cols = math.min(numButtons, buttonPerRow)
        local rows = math.ceil(numButtons / buttonPerRow)
        local width = (self.db.ButtonWidth * cols) + (self.db.ButtonSpacing * math.max(0, cols - 1)) + (self.db.BackdropSpacing * 2)
        local height = (self.db.ButtonHeight * rows) + (self.db.ButtonSpacing * math.max(0, rows - 1)) + (self.db.BackdropSpacing * 2)
        microBar:SetSize(width, height)
        microBar:NCRefreshGridPoint()

        for i, button in ipairs(visibleButtons) do
            button:ClearAllPoints()
            button:SetSize(self.db.ButtonWidth, self.db.ButtonHeight)

            local col = (i - 1) % buttonPerRow
            if i == 1 then
                button:SetPoint("TOPLEFT", microBar, "TOPLEFT", self.db.BackdropSpacing, -self.db.BackdropSpacing)
            elseif col == 0 then
                button:SetPoint("TOPLEFT", visibleButtons[i - buttonPerRow], "BOTTOMLEFT", 0, -self.db.ButtonSpacing)
            else
                button:SetPoint("LEFT", visibleButtons[i - 1], "RIGHT", self.db.ButtonSpacing, 0)
            end
        end

        MainMenuMicroButton.MainMenuBarPerformanceBar:SetAlpha(0)
        MainMenuMicroButton.MainMenuBarPerformanceBar:SetScale(0.0001)
    end)
end

local mouseoverElapsed = 0
local function OnUpdate(self, elapsed)
    mouseoverElapsed = mouseoverElapsed + elapsed
    if mouseoverElapsed < 0.1 then return end

    mouseoverElapsed = 0
    if self:IsMouseOver() then return end

    self.IsMouseOvered = nil
    self:SetScript("OnUpdate", nil)
    if MM.db.Mouseover.Enabled then
        UIFrameFadeOut(microBar, MM.db.Mouseover.FadeOutDuration, microBar:GetAlpha(), MM.db.Mouseover.Alpha)
    end
end

local function OnEnter()
    if not MM.db.Mouseover.Enabled or microBar.IsMouseOvered then return end

    microBar.IsMouseOvered = true
    microBar:SetScript("OnUpdate", OnUpdate)
    UIFrameFadeIn(microBar, MM.db.Mouseover.FadeInDuration, microBar:GetAlpha(), 1.0)
end

function MM:SetupMouseover()
    if hooksApplied or not self.db.Mouseover.Enabled then return end

    for _, name in ipairs(microButtons) do
        local button = _G[name]
        if button then
            button:HookScript("OnEnter", OnEnter)
        end
    end
    hooksApplied = true
end

function MM:ApplySettings()
    if NRSKNUI:ShouldNotLoadModule() or not self.db.Enabled or not microBar then return end

    if self.db.Mouseover.Enabled then
        microBar:SetAlpha(microBar.IsMouseOvered and 1.0 or self.db.Mouseover.Alpha)
    else
        microBar:SetAlpha(1.0)
    end

    local pos = self.db.Position
    microBar:ClearAllPoints()
    microBar:NCSetGridPoint(pos.AnchorFrom, self:GetParentFrame(), pos.AnchorTo, pos.XOffset, pos.YOffset)
    microBar:SetFrameStrata(self.db.Strata)

    if microBar.backdrop then
        microBar.backdrop:SetShown(self.db.ShowBackdrop)
        microBar.backdrop:SetBackdropColor(unpack(NRSKNUI:GetBackdropColor(self.db)))
        local borderColor = NRSKNUI:GetBorderColor(self.db, 'BackdropBorderColor')
        microBar.backdrop:SetBorderColor(borderColor[1], borderColor[2], borderColor[3], borderColor[4])
    end

    self:SetupMouseover()
    self:UpdateMicroBar()
end

function MM:OnDisable()
    if microBar then
        microBar:Hide()
        microBar:SetAlpha(1.0)
        microBar.IsMouseOvered = nil
        microBar:SetScript("OnUpdate", nil)
    end

    if not NRSKNUI:InCombat() then
        for _, name in ipairs(microButtons) do
            local button = _G[name]
            if button then
                button:SetParent(UIParent)
            end
        end
    end
    hooksApplied = false
end
