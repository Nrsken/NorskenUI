---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')
local L = NRSKNUI.Libs.AL

local GetInventoryItemTexture = GetInventoryItemTexture
local GetLootRollItemInfo = GetLootRollItemInfo
local GroupLootContainer = GroupLootContainer
local hooksecurefunc = hooksecurefunc
local ColorManager = ColorManager
local CreateFrame = CreateFrame
local UIParent = UIParent
local wipe = table.wipe
local ipairs = ipairs
local select = select
local _G = _G

local GetCurrencyInfo = C_CurrencyInfo.GetCurrencyInfo

local BONUS_ROLL_CURRENT_COUNT = BONUS_ROLL_CURRENT_COUNT
local INVSLOT_FIRST_EQUIPPED = INVSLOT_FIRST_EQUIPPED
local INVSLOT_LAST_EQUIPPED = INVSLOT_LAST_EQUIPPED
local BONUS_ROLL_COST = BONUS_ROLL_COST

-- NUM_GROUP_LOOT_FRAMES is local to GroupLootFrame.lua
local ROLL_FRAMES = 4
-- Blizzard's art leaves 3 round its inner panel, where its own white fade sits
local BONUS_INSET = 3

-- Blizzard's buttons stay, with our hover over them
---@param S SkinningModule
---@param button Button
local function SkinRollButton(S, button)
    button:SetHighlightTexture(NRSKNUI.ClearTexture)
    S:AddHighlight(button)
end

-- Blizzard drops the timer under its frame on every show, where our panel sits now
---@param timer table A skinned Blizzard timer
---@param frame Frame
local function RaiseTimer(timer, frame)
    local level = frame:GetFrameLevel()
    timer:SetFrameLevel(level + 1)
    timer.NUIBackdrop:SetFrameLevel(level)
end

---@param frame table A skinned roll frame
---@param quality Enum.ItemQuality
local function ColorRollIcon(frame, quality)
    local color = ColorManager.GetColorDataForItemQuality(quality)
    local backdrop = frame.IconFrame.Icon.NUIBackdrop
    if color then
        backdrop:NUISetQualityColor(color.r, color.g, color.b)
    else
        backdrop:NUIResetQualityColor()
    end
end

-- Need/Greed --

---@param frame table
local function UpdateRollFrame(frame)
    -- Its OnShow closes a frame with no roll behind it
    if not frame:IsShown() then return end

    RaiseTimer(frame.Timer, frame)
    ColorRollIcon(frame, select(4, GetLootRollItemInfo(frame.rollID)))
end

---@param S SkinningModule
---@param frame table One of Blizzard's roll frames or our preview
local function SkinRollFrame(S, frame)
    frame:NCStripTextures('ClearHide')
    frame.IconFrame.Border:NCStripTextures('ClearHide')
    frame.NeedRollAnim:NCStripTextures('Hide')
    S:CreatePanelBackdrop(frame)

    S:HandleIcon(frame.IconFrame.Icon, true)
    S:HandleStatusBar(frame.Timer)
    for _, button in ipairs(frame.LootButtonContainer.LootButtons) do
        SkinRollButton(S, button)
    end
end

-- Bonus roll --

---@param frame table
local function UpdateBonusFrame(frame)
    RaiseTimer(frame.PromptFrame.Timer, frame)
end

-- An item's icon is set over the chest atlas's crop
---@param icon Texture
local function ZoomBonusIcon(icon)
    icon:NCSetZoom()
end

---@param S SkinningModule
---@param frame table
local function SkinBonusFrame(S, frame)
    local prompt = frame.PromptFrame
    local rolling = frame.RollingFrame

    -- Blizzard shows these again on every roll, so the art goes and the alpha holds them off
    frame:NCStripTextures('ClearHide')
    frame.BlackBackgroundHoist:NCStripTextures('ClearHide')
    rolling.LootSpinner:NCStripTextures('ClearHide')
    rolling.LootSpinnerFinal:NCStripTextures('ClearHide')
    -- Its finish animation fades the alpha back in
    frame.WhiteFade:NCStripTextures('Hide')

    local backdrop = S:CreatePanelBackdrop(frame)
    backdrop:NCSetInside(frame, BONUS_INSET, BONUS_INSET)
    frame.NUIPanelInset = {
        left = BONUS_INSET,
        right = BONUS_INSET,
        top = BONUS_INSET,
        bottom = BONUS_INSET
    }

    -- The chest is an atlas, which brings its own crop
    S:HandleIcon(prompt.Icon, true, true)
    hooksecurefunc(prompt.Icon, 'SetTexture', ZoomBonusIcon)

    S:HandleStatusBar(prompt.Timer)
    SkinRollButton(S, prompt.RollButton)
    SkinRollButton(S, prompt.PassButton)
end

-- Skin --

Skinning:RegisterSkin(nil, 'LootRolls', function(S)
    -- Bound in XML, so a hook on the globals never runs
    for index = 1, ROLL_FRAMES do
        local frame = _G['GroupLootFrame' .. index]
        SkinRollFrame(S, frame)
        frame:HookScript('OnShow', UpdateRollFrame)
    end

    local bonus = _G.BonusRollFrame
    SkinBonusFrame(S, bonus)
    bonus:HookScript('OnShow', UpdateBonusFrame)
end)

-- Anchor --

local holder

-- Our bonus roll prompt, shown while the settings preview
local preview
local previewing = false

local rolls = {}

-- The container stays where the game's layout keeps it, moving it made the two fight
local function StackRolls()
    local db = Skinning.db.LootRolls
    if not db.Enabled then return end

    -- Bonus roll prompts and their won toasts take a slot here too
    wipe(rolls)
    for index = 1, GroupLootContainer.maxIndex do
        local frame = GroupLootContainer.rollFrames[index]
        if frame then
            rolls[#rolls + 1] = frame
        end
    end
    if previewing then
        rolls[#rolls + 1] = preview
    end
    Skinning:StackPanels(rolls, holder, db)
end

-- Filled as BonusRollFrame_StartBonusRoll fills it, with an equipped item's icon
-- Its events and scripts go, as they'd answer real bonus rolls
---@return table bonus
local function BuildPreview()
    local bonus = CreateFrame('Frame', nil, holder, 'BonusRollFrameTemplate')
    bonus:UnregisterAllEvents()
    for _, script in ipairs({ 'OnEvent', 'OnShow', 'OnHide', 'OnUpdate' }) do
        bonus:SetScript(script, nil)
    end

    local prompt = bonus.PromptFrame
    if Skinning.db.Frames.LootRolls ~= false then
        SkinBonusFrame(Skinning, bonus)
        RaiseTimer(prompt.Timer, bonus)
    end

    -- After the skin, whose hook zooms what's set
    for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
        local texture = GetInventoryItemTexture('player', slot)
        if texture then
            prompt.Icon:SetTexture(texture)
            break
        end
    end

    local coin = GetCurrencyInfo(NRSKNUI.BONUS_ROLL_CURRENCY)
    prompt.InfoFrame.Cost:SetFormattedText(BONUS_ROLL_COST, 1, coin.iconFileID)
    bonus.CurrentCountFrame.Text:SetFormattedText(BONUS_ROLL_CURRENT_COUNT, coin.quantity, coin.iconFileID)
    prompt.Timer:SetMinMaxValues(0, 1)
    prompt.Timer:SetValue(0.6)
    prompt:Show()

    bonus.SpecIcon:Hide()
    bonus.SpecRing:Hide()

    prompt.RollButton:EnableMouse(false)
    prompt.PassButton:EnableMouse(false)
    prompt.EncounterJournalLinkButton:EnableMouse(false)
    -- Its tooltip reads a currencyID only a real roll sets
    bonus.CurrentCountFrame:EnableMouse(false)
    return bonus
end

function Skinning:UpdateLootRollAnchor()
    local db = self.db.LootRolls
    if not holder then
        if not db.Enabled then return end

        holder = CreateFrame('Frame', 'NRSKNUI_LootRollAnchor', UIParent)
        -- A roll frame's width
        holder:NCSetSize(277, 20)
        -- Every add, remove and bonus refresh places them on the container through it
        hooksecurefunc('GroupLootContainer_Update', StackRolls)
        NRSKNUI.Anchors:Register(self, 'LootRolls', holder, 'frameSkins', {
            groups = 'interface',
            displayName = L['Loot Rolls'],
            guiContext = 'lootRolls',
            db = function(aceModule) return aceModule.db.LootRolls end,
            apply = 'UpdateLootRollAnchor',
            shown = function(aceModule) return aceModule.db.LootRolls.Enabled end,
        })
    end

    holder:NCApplyPosition(db)

    previewing = self.previewWanted and db.Enabled
    if previewing and not preview then
        preview = BuildPreview()
    end
    if preview then
        preview:SetShown(previewing)
    end
    StackRolls()
end
