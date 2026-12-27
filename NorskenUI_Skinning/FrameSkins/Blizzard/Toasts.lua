---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')
local PANEL_BORDER_INSET = Skinning.PANEL_BORDER_INSET
local ICON_BORDER = Skinning.ICON_BORDER
---@class BlizzardMessagesModule
local BlizzardMessages = NRSKNUI:GetModule('BlizzardMessages')
local L = NRSKNUI.Libs.AL

local GetInventoryItemQuality = GetInventoryItemQuality
local GetInventoryItemLink = GetInventoryItemLink
local GameFontNormalSmall = GameFontNormalSmall
local GetMoneyString = GetMoneyString
local hooksecurefunc = hooksecurefunc
local ColorManager = ColorManager
local CreateFrame = CreateFrame
local AlertFrame = AlertFrame
local gmatch = string.gmatch
local UIParent = UIParent
local floor = math.floor
local wipe = table.wipe
local ipairs = ipairs
local select = select
local unpack = unpack
local pairs = pairs
local type = type
local _G = _G

local GetItemInfo = C_Item.GetItemInfo

local HIGHLIGHT_FONT_COLOR = HIGHLIGHT_FONT_COLOR
local INVSLOT_FIRST_EQUIPPED = INVSLOT_FIRST_EQUIPPED
local INVSLOT_LAST_EQUIPPED = INVSLOT_LAST_EQUIPPED
local ItemQuality = Enum.ItemQuality

-- Child frames holding art, the rest (reward icons, shields, portraits) keep theirs
local ART_FRAMES = { 'lootItem', 'Icon', 'glowFrame' }

-- Item toasts draw as one card, the icon on the left and the text in a column beside it
local CARD_ICON_SIZE = 44
local CARD_INSET = 8
-- Blizzard's text column on the loot toasts
local CARD_TEXT_WIDTH = 167
local CARD_LABEL_HEIGHT = 14
-- Blizzard's count sat 4 in and 6 up on a 52 icon
local CARD_COUNT_INSET = 2
local CARD_NAME_HEIGHT = CARD_ICON_SIZE - CARD_LABEL_HEIGHT
local CARD_ICON_INSET = PANEL_BORDER_INSET + CARD_INSET + ICON_BORDER
local CARD_TEXT_GAP = ICON_BORDER + CARD_INSET
local CARD_WIDTH = CARD_ICON_INSET + CARD_ICON_SIZE + CARD_TEXT_GAP + CARD_TEXT_WIDTH + CARD_INSET + PANEL_BORDER_INSET
local CARD_HEIGHT = CARD_ICON_INSET * 2 + CARD_ICON_SIZE

---@class ToastCard Our own layout, the icon and text at fixed spots in one panel size
---@field label string|fun(frame: table): FontString
---@field name string
---@field iconFrame? string The frame the icon sits in, which moves to the icon spot instead
---@field nameOverlays? string[] Texts Blizzard fades in over the name
---@field corner? string Art kept in the top right corner, on the label's line

---@class ToastInset How far in from each edge of Blizzard's frame the panel sits
---@field left number
---@field right number
---@field top number
---@field bottom number

---@class ToastSpec Either a card or Blizzard's layout in a panel inset when given one
---@field icon? string|fun(frame: table): Texture Gets our border
---@field round? boolean Blizzard's setup cuts the icon round with SetMask
---@field noZoom? boolean Blizzard crops the icon off a sheet
---@field qualityBorder? string Blizzard's quality border, whose atlas colors ours
---@field quality? Enum.ItemQuality A fixed quality color for our border
---@field keepArt? string[]
---@field bannerText? string A label drawn black for Blizzard's banner
---@field card? ToastCard
---@field inset? ToastInset

---@type ToastSpec
local LOOT_WON = {
    icon = 'lootItem.Icon',
    qualityBorder = 'lootItem.IconBorder',
    keepArt = { 'lootItem.SpecIcon', 'lootItem.SpecRing', 'lootItem.IconOverlay', 'lootItem.IconOverlay2' },
    card = { label = 'Label', name = 'ItemName', iconFrame = 'lootItem', corner = 'RollTypeIcon' },
}
---@type ToastSpec
local MONEY = {
    icon = 'Icon',
    card = { label = 'Label', name = 'Amount' },
}

local qualityByAtlas = {}

---@param frame table
---@param path string|fun(frame: table): Texture
---@return any region A texture or font string off an untyped Blizzard frame
local function Resolve(frame, path)
    if type(path) == 'function' then
        return path(frame)
    end

    local object = frame
    for key in gmatch(path, '[^.]+') do
        object = object and object[key]
    end
    return object
end

---@param S SkinningModule
---@param frame table A pooled toast or one of the bonus roll frames
---@param spec ToastSpec
local function SkinToast(S, frame, spec)
    local icon = spec.icon and Resolve(frame, spec.icon)
    local card = spec.card
    if not frame.NUISkinned then
        frame.NUISkinned = true

        local corner = card and card.corner and Resolve(frame, card.corner)
        local kept = {}
        if icon then
            kept[icon] = true
        end
        if corner then
            kept[corner] = true
        end
        if spec.keepArt then
            for _, path in ipairs(spec.keepArt) do
                kept[Resolve(frame, path)] = true
            end
        end

        local art = {}
        local holders = { frame }
        for _, key in ipairs(ART_FRAMES) do
            local child = frame[key]
            if child and child.GetRegions then
                holders[#holders + 1] = child
            end
        end
        for _, holder in ipairs(holders) do
            for _, region in ipairs({ holder:GetRegions() }) do
                if region:GetObjectType() == 'Texture' and not kept[region] then
                    art[#art + 1] = region
                end
            end
        end
        frame.NUIArt = art

        local inset = spec.inset
        -- Centered, as Blizzard's frame size has nothing to do with its art
        if card then
            local width, height = frame:GetSize()
            local left = floor((width - CARD_WIDTH) / 2)
            local top = floor((height - CARD_HEIGHT) / 2)
            inset = {
                left = left,
                right = width - left - CARD_WIDTH,
                top = top,
                bottom = height - top - CARD_HEIGHT
            }
        end
        frame.NUIPanelInset = inset

        local backdrop = S:CreatePanelBackdrop(frame)
        if inset then
            backdrop:ClearAllPoints()
            backdrop:NCSetPoint('TOPLEFT', frame, 'TOPLEFT', inset.left, -inset.top)
            backdrop:NCSetPoint('BOTTOMRIGHT', frame, 'BOTTOMRIGHT', -inset.right, inset.bottom)
        end

        if card then
            local moved = card.iconFrame and Resolve(frame, card.iconFrame) or icon
            moved:ClearAllPoints()
            moved:NCSetPoint('TOPLEFT', backdrop, 'TOPLEFT', CARD_ICON_INSET, -CARD_ICON_INSET)
            -- lootItem's icon has a size of its own
            if moved ~= icon then
                moved:NCSetSize(CARD_ICON_SIZE, CARD_ICON_SIZE)
            end
            -- No setup moves it, as SetIconQuantity only sets its text
            if moved.Count then
                moved.Count:ClearAllPoints()
                moved.Count:NCSetPoint('BOTTOMRIGHT', icon, 'BOTTOMRIGHT', -CARD_COUNT_INSET, CARD_COUNT_INSET)
            end
            icon:NCSetSize(CARD_ICON_SIZE, CARD_ICON_SIZE)
            local label = Resolve(frame, card.label)
            -- The legendary label is centered
            label:SetJustifyH('LEFT')
            -- White, as an accent label clashed with the quality colored name
            BlizzardMessages:SetOwnTextColor(label, HIGHLIGHT_FONT_COLOR:GetRGB())

            if card.nameOverlays then
                local name = Resolve(frame, card.name)
                for _, path in ipairs(card.nameOverlays) do
                    local overlay = Resolve(frame, path)
                    overlay:ClearAllPoints()
                    overlay:SetAllPoints(name)
                end
            end
            if corner then
                corner:ClearAllPoints()
                corner:NCSetPoint('RIGHT', backdrop, 'TOPRIGHT', -CARD_ICON_INSET, -CARD_ICON_INSET - CARD_LABEL_HEIGHT / 2)
            end
        end
        S:HandleIcon(icon, true, true)
        -- Drawn black and tiny for Blizzard's gold banner, unreadable on our panel
        if spec.bannerText then
            Resolve(frame, spec.bannerText):SetFontObject(GameFontNormalSmall)
        end
    end

    -- Read before the art is cleared, the quality border is part of it
    local color
    if spec.qualityBorder then
        color = qualityByAtlas[Resolve(frame, spec.qualityBorder):GetAtlas()]
    elseif spec.quality then
        color = ColorManager.GetColorDataForItemQuality(spec.quality)
    end

    -- Cleared in place on every toast, as text anchors to it and setup sets it again
    for _, region in ipairs(frame.NUIArt) do
        region:NCStripTextures('ClearHide')
    end

    if not icon then return end

    -- On every toast, as loot won's setup anchors its label again
    if card then
        local label = Resolve(frame, card.label)
        label:ClearAllPoints()
        label:NCSetPoint('TOPLEFT', icon, 'TOPRIGHT', CARD_TEXT_GAP, 0)
        label:NCSetSize(CARD_TEXT_WIDTH, CARD_LABEL_HEIGHT)

        local name = Resolve(frame, card.name)
        name:ClearAllPoints()
        name:NCSetPoint('BOTTOMLEFT', icon, 'BOTTOMRIGHT', CARD_TEXT_GAP, 0)
        name:NCSetSize(CARD_TEXT_WIDTH, CARD_NAME_HEIGHT)
    end

    -- Every setup sets the mask again, and SetTexCoord errors while there is one
    if spec.round then
        icon:SetMask('')
    end
    if not icon:GetAtlas() and not spec.noZoom then
        icon:NCSetZoom()
    end

    local backdrop = icon.NUIBackdrop
    if color then
        backdrop:NUISetQualityColor(color.r, color.g, color.b)
    else
        backdrop:NUIResetQualityColor()
    end
end

-- Skin --

---@type ToastSpec
local ITEM = {
    icon = 'Icon',
    qualityBorder = 'IconBorder',
    keepArt = { 'IconOverlay' },
    card = { label = 'Label', name = 'Name' },
}
---@type ToastSpec
local ACHIEVEMENT = {
    icon = 'Icon.Texture',
    bannerText = 'Unlocked',
    inset = { left = 5, right = 5, top = 5, bottom = 9 },
}
---@type ToastSpec
local ICON = { icon = 'Icon' }
---@type ToastSpec
local ROUND_ICON = { icon = 'Icon', round = true }

-- The housing toasts' text starts 25 down, above the icon, so the top inset follows the text
---@type ToastInset
local HOUSING_INSET = { left = 30, right = 25, top = 15, bottom = 24 }

---@type table<string, ToastSpec>
local TOASTS = {
    -- Loot cards
    LootAlertSystem = LOOT_WON,
    LootUpgradeAlertSystem = {
        icon = 'Icon',
        qualityBorder = 'UpgradeQualityBorder',
        card = {
            label = 'TitleText',
            name = 'BaseQualityItemName',
            nameOverlays = { 'UpgradeQualityItemName', 'WhiteText', 'WhiteText2' },
        },
    },
    LegendaryItemAlertSystem = {
        icon = 'Icon',
        quality = ItemQuality.Legendary,
        card = {
            -- Its label has no key, the tenth region in LegendaryItemAlertFrameTemplate
            label = function(frame) return (select(10, frame:GetRegions())) end,
            name = 'ItemName',
        },
    },
    MoneyWonAlertSystem = MONEY,
    HonorAwardedAlertSystem = MONEY,

    -- Collection cards
    NewPetAlertSystem = ITEM,
    NewMountAlertSystem = ITEM,
    NewToyAlertSystem = ITEM,
    NewWarbandSceneAlertSystem = ITEM,
    NewCosmeticAlertFrameSystem = ITEM,
    NewRuneforgePowerAlertSystem = ITEM,

    -- Achievement panels
    AchievementAlertSystem = {
        icon = 'Icon.Texture',
        bannerText = 'Unlocked',
        keepArt = { 'GuildBanner', 'GuildBorder' },
        inset = { left = 0, right = 0, top = 14, bottom = 12 },
    },
    CriteriaAlertSystem = ACHIEVEMENT,
    MonthlyActivityAlertSystem = ACHIEVEMENT,

    -- Instance panels, reward circles straddle the top edge as on Blizzard's art
    DungeonCompletionAlertSystem = {
        icon = 'dungeonTexture',
        keepArt = { 'heroicIcon' },
        inset = { left = 3, right = 20, top = 7, bottom = 8 },
    },
    ScenarioAlertSystem = {
        icon = 'dungeonTexture',
        keepArt = { 'BonusStar' },
        inset = { left = 7, right = 8, top = 5, bottom = 6 },
    },
    InvasionAlertSystem = {
        -- Its icon has no key, the second region in ScenarioLegionInvasionAlertFrameTemplate
        icon = function(frame) return (select(2, frame:GetRegions())) end,
        keepArt = { 'BonusStar' },
        inset = { left = 5, right = 8, top = 5, bottom = 5 },
    },
    WorldQuestCompleteAlertSystem = {
        icon = 'QuestTexture',
        inset = { left = 3, right = 20, top = 5, bottom = 8 },
    },

    -- Guild panels
    GuildChallengeAlertSystem = {
        -- The guild's own colors, cropped off a sheet by SetLargeGuildTabardTextures
        icon = 'EmblemBackground',
        noZoom = true,
        keepArt = { 'EmblemIcon' },
        inset = { left = 4, right = 8, top = 9, bottom = 9 },
    },
    GuildRenameAlertSystem = {
        -- The banner hangs off the bottom left as it did off Blizzard's card
        keepArt = { 'GuildTabardBackground', 'GuildTabardBorder', 'GuildTabardEmblem' },
        inset = { left = 0, right = 12, top = 4, bottom = 4 },
    },

    -- Housing panels
    HousingItemEarnedAlertFrameSystem = {
        icon = 'Icon',
        inset = HOUSING_INSET,
    },
    InitiativeTaskCompleteAlertFrameSystem = {
        keepArt = { 'Banner', 'Checkmark' },
        inset = HOUSING_INSET,
    },

    -- Other panels
    DigsiteCompleteAlertSystem = {
        keepArt = { 'DigsiteTypeTexture' },
        inset = { left = 3, right = 20, top = 12, bottom = 16 },
    },
    NewRecipeLearnedAlertSystem = ROUND_ICON,
    SkillLineSpecsUnlockedAlertSystem = ROUND_ICON,
    EntitlementDeliveredAlertSystem = ICON,
    RafRewardDeliveredAlertSystem = ICON,

    -- Garrison panels
    GarrisonBuildingAlertSystem = {
        icon = 'Icon',
        inset = { left = 10, right = 10, top = 9, bottom = 13 },
    },
    GarrisonTalentAlertSystem = ICON,
    GarrisonMissionAlertSystem = {},
    GarrisonShipMissionAlertSystem = {},
    GarrisonRandomMissionAlertSystem = { keepArt = { 'MissionType' } },
    GarrisonFollowerAlertSystem = { keepArt = { 'DieIcon' } },
    GarrisonShipFollowerAlertSystem = { keepArt = { 'Portrait' } },
}

Skinning:RegisterSkin(nil, 'Toasts', function(S)
    for _, quality in pairs(ItemQuality) do
        local atlas = ColorManager.GetAtlasDataForLootBorderItemQuality(quality)
        if atlas then
            qualityByAtlas[atlas] = ColorManager.GetColorDataForItemQuality(quality)
        end
    end

    for name, spec in pairs(TOASTS) do
        hooksecurefunc(_G[name], 'setUpFunction', function(frame)
            SkinToast(S, frame, spec)
        end)
    end

    -- Bonus rolls call these straight from GroupLootFrame.lua, which the system hooks don't see
    hooksecurefunc('LootWonAlertFrame_SetUp', function(frame)
        SkinToast(S, frame, LOOT_WON)
    end)
    hooksecurefunc('MoneyWonAlertFrame_SetUp', function(frame)
        SkinToast(S, frame, MONEY)
    end)
end)

-- Anchor --

local holder
local blizzardPoint

local previews
local previewing = false

local stack = {}

-- Blizzard always stacks up 10 apart, this stacks the panels Spacing apart either way
local function StackToasts()
    local db = Skinning.db.Toasts
    -- The Trading Post and the shop start the stack on their own frames
    if not db.Enabled or AlertFrame.baseAnchorFrame ~= AlertFrame then return end

    -- Loot rolls and the talking head have no pool, so toasts never stack on them
    wipe(stack)
    for _, subSystem in ipairs(AlertFrame.alertFrameSubSystems) do
        local pool = subSystem.alertFramePool
        if pool then
            for toast in pool:EnumerateActive() do
                stack[#stack + 1] = toast
            end
        end
    end
    if previewing then
        for _, toast in ipairs(previews) do
            stack[#stack + 1] = toast
        end
    end
    Skinning:StackPanels(stack, holder, db)
end

-- Skinned once filled, as filling sets the quality border again
---@param template string
---@param spec ToastSpec
---@param fill fun(toast: table)
local function NewPreview(template, spec, fill)
    -- On the holder's strata, so previews stay under the anchors popup as live toasts don't
    local toast = CreateFrame('ContainedAlertFrame', nil, holder, template)
    toast:EnableMouse(false)
    fill(toast)
    if Skinning.db.Frames.Toasts ~= false then
        SkinToast(Skinning, toast, spec)
    end
    previews[#previews + 1] = toast
end

-- Filled by hand, as every setup function also plays the toast's sound
local function BuildPreviews()
    previews = {}

    for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
        local link = GetInventoryItemLink('player', slot)
        local name = link and GetItemInfo(link)
        if name then
            NewPreview('LootWonAlertFrameTemplate', LOOT_WON, function(toast)
                toast.lootItem:Init(link, 1, nil, false, false, true, false, 'BORDER')
                toast.ItemName:SetText(name)
                local color = ColorManager.GetColorDataForItemQuality(GetInventoryItemQuality('player', slot))
                toast.ItemName:SetVertexColor(color.r, color.g, color.b)
            end)
            if #previews == 2 then break end
        end
    end

    NewPreview('MoneyWonAlertFrameTemplate', MONEY, function(toast)
        toast.Amount:SetText(GetMoneyString(1234567))
    end)
end

function Skinning:UpdateToastAnchor()
    local db = self.db.Toasts
    if not holder then
        if not db.Enabled then return end

        holder = CreateFrame('Frame', 'NRSKNUI_ToastAnchor', UIParent)
        holder:NCSetSize(250, 20)
        blizzardPoint = { AlertFrame:GetPoint(1) }
        -- A post-hook, as replacing Blizzard's AdjustAnchors would taint its alert code
        hooksecurefunc(AlertFrame, 'UpdateAnchors', StackToasts)
        NRSKNUI.Anchors:Register(self, 'Toasts', holder, 'frameSkins', {
            groups = 'interface',
            displayName = L['Toasts'],
            guiContext = 'toasts',
            db = function(aceModule) return aceModule.db.Toasts end,
            apply = 'UpdateToastAnchor',
            shown = function(aceModule) return aceModule.db.Toasts.Enabled end,
        })
    end

    AlertFrame:ClearAllPoints()
    if db.Enabled then
        holder:NCApplyPosition(db)
        AlertFrame:SetAllPoints(holder)
    else
        AlertFrame:SetPoint(unpack(blizzardPoint))
    end

    previewing = self.previewWanted and db.Enabled
    if previewing and not previews then
        BuildPreviews()
    end
    if previews then
        for _, toast in ipairs(previews) do
            toast:SetShown(previewing)
        end
    end
    StackToasts()
end
