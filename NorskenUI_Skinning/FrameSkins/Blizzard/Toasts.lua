---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')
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
local wipe = table.wipe
local ipairs = ipairs
local select = select
local unpack = unpack
local pairs = pairs
local type = type
local _G = _G

local GetItemInfo = C_Item.GetItemInfo

local INVSLOT_FIRST_EQUIPPED = INVSLOT_FIRST_EQUIPPED
local INVSLOT_LAST_EQUIPPED = INVSLOT_LAST_EQUIPPED
local ItemQuality = Enum.ItemQuality

-- Child frames holding art, the rest (reward icons, shields, portraits) keep theirs
local ART_FRAMES = { 'lootItem', 'Icon', 'glowFrame' }

---@class ToastInset How far in from each edge of Blizzard's frame the panel sits
---@field left number
---@field right number
---@field top number
---@field bottom number

---@class ToastSpec
---@field icon? string|fun(frame: table): Texture Gets our border
---@field keepCoords? boolean Blizzard crops the icon off a sheet, so no zoom
---@field border? string The quality atlas the icon border takes its color from
---@field quality? Enum.ItemQuality A fixed quality color for the icon border
---@field title? string A label drawn black for Blizzard's banner
---@field keep? string[] Art that stays
---@field inset? ToastInset

---@type ToastSpec
local LOOT_WON = {
    icon = 'lootItem.Icon',
    border = 'lootItem.IconBorder',
    keep = { 'RollTypeIcon', 'lootItem.SpecIcon', 'lootItem.SpecRing', 'lootItem.IconOverlay', 'lootItem.IconOverlay2' },
    inset = {
        left = 12,
        right = 12,
        top = 12,
        bottom = 10
    },
}
---@type ToastSpec
local MONEY = {
    icon = 'Icon',
    inset = {
        left = 10,
        right = 10,
        top = 10,
        bottom = 10
    },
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
    if not frame.NUISkinned then
        frame.NUISkinned = true

        local kept = {}
        if icon then
            kept[icon] = true
        end
        if spec.keep then
            for _, path in ipairs(spec.keep) do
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
        frame.NUIPanelInset = spec.inset

        local backdrop = S:CreatePanelBackdrop(frame)
        local inset = spec.inset
        if inset then
            backdrop:ClearAllPoints()
            backdrop:NCSetPoint('TOPLEFT', frame, 'TOPLEFT', inset.left, -inset.top)
            backdrop:NCSetPoint('BOTTOMRIGHT', frame, 'BOTTOMRIGHT', -inset.right, inset.bottom)
        end
        S:HandleIcon(icon, true, true)
        -- Drawn black and tiny for Blizzard's gold banner, unreadable on our panel
        if spec.title then
            Resolve(frame, spec.title):SetFontObject(GameFontNormalSmall)
        end
    end

    -- Read before the art is cleared, the quality border is part of it
    local color
    if spec.border then
        color = qualityByAtlas[Resolve(frame, spec.border):GetAtlas()]
    elseif spec.quality then
        color = ColorManager.GetColorDataForItemQuality(spec.quality)
    end

    -- Cleared in place on every toast, as text anchors to it and setup sets it again
    for _, region in ipairs(frame.NUIArt) do
        region:NCStripTextures('ClearHide')
    end

    if not icon then return end

    if not icon:GetAtlas() and not spec.keepCoords then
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
    border = 'IconBorder',
    keep = { 'IconOverlay' },
    inset = {
        left = 12,
        right = 12,
        top = 12,
        bottom = 8
    },
}
---@type ToastSpec
local ACHIEVEMENT = {
    icon = 'Icon.Texture',
    title = 'Unlocked',
    inset = {
        left = 5,
        right = 5,
        top = 5,
        bottom = 9
    },
}
---@type ToastSpec
local ICON = { icon = 'Icon' }

-- Its text starts 25 down, above the icon, so the top is set by the text
---@type ToastInset
local HOUSING_INSET = {
    left = 30,
    right = 25,
    top = 15,
    bottom = 24
}

---@type table<string, ToastSpec>
local TOASTS = {
    -- Achievements
    AchievementAlertSystem = {
        icon = 'Icon.Texture',
        title = 'Unlocked',
        keep = { 'GuildBanner', 'GuildBorder' },
        inset = {
            left = 0,
            right = 0,
            top = 14,
            bottom = 12
        },
    },
    CriteriaAlertSystem = ACHIEVEMENT,
    MonthlyActivityAlertSystem = ACHIEVEMENT,

    -- Instances, reward circles straddle the top edge as on Blizzard's art
    DungeonCompletionAlertSystem = {
        icon = 'dungeonTexture',
        keep = { 'heroicIcon' },
        inset = {
            left = 3,
            right = 20,
            top = 7,
            bottom = 8
        },
    },
    ScenarioAlertSystem = {
        icon = 'dungeonTexture',
        keep = { 'BonusStar' },
        inset = {
            left = 7,
            right = 8,
            top = 5,
            bottom = 6
        },
    },
    InvasionAlertSystem = {
        -- Its icon has no key, the second region in ScenarioLegionInvasionAlertFrameTemplate
        icon = function(frame) return (select(2, frame:GetRegions())) end,
        keep = { 'BonusStar' },
        inset = {
            left = 5,
            right = 8,
            top = 5,
            bottom = 5
        },
    },
    WorldQuestCompleteAlertSystem = {
        icon = 'QuestTexture',
        inset = {
            left = 3,
            right = 20,
            top = 5,
            bottom = 8
        },
    },

    -- Guild
    GuildChallengeAlertSystem = {
        -- The guild's own colors, cropped off a sheet by SetLargeGuildTabardTextures
        icon = 'EmblemBackground',
        keepCoords = true,
        keep = { 'EmblemIcon' },
        inset = {
            left = 4,
            right = 8,
            top = 9,
            bottom = 9
        },
    },
    GuildRenameAlertSystem = {
        -- The banner hangs off the bottom left as it did off Blizzard's card
        keep = { 'GuildTabardBackground', 'GuildTabardBorder', 'GuildTabardEmblem' },
        inset = {
            left = 0,
            right = 12,
            top = 4,
            bottom = 4
        },
    },

    -- Loot
    LootAlertSystem = LOOT_WON,
    LootUpgradeAlertSystem = {
        icon = 'Icon',
        border = 'UpgradeQualityBorder',
        inset = {
            left = 12,
            right = 12,
            top = 12,
            bottom = 10
        },
    },
    LegendaryItemAlertSystem = {
        icon = 'Icon',
        quality = ItemQuality.Legendary,
        -- Its icon sits 48 in and 32 down, so this keeps the loot toasts' 10 round it
        inset = {
            left = 38,
            right = 16,
            top = 22,
            bottom = 25
        },
    },
    MoneyWonAlertSystem = MONEY,
    HonorAwardedAlertSystem = MONEY,

    -- Collections
    NewPetAlertSystem = ITEM,
    NewMountAlertSystem = ITEM,
    NewToyAlertSystem = ITEM,
    NewWarbandSceneAlertSystem = ITEM,
    NewCosmeticAlertFrameSystem = ITEM,
    NewRuneforgePowerAlertSystem = ITEM,

    -- Housing
    HousingItemEarnedAlertFrameSystem = {
        icon = 'Icon',
        inset = HOUSING_INSET,
    },
    InitiativeTaskCompleteAlertFrameSystem = {
        keep = { 'Banner', 'Checkmark' },
        inset = HOUSING_INSET,
    },

    -- Other
    DigsiteCompleteAlertSystem = {
        keep = { 'DigsiteTypeTexture' },
        inset = {
            left = 3,
            right = 20,
            top = 12,
            bottom = 16
        },
    },
    NewRecipeLearnedAlertSystem = ICON,
    SkillLineSpecsUnlockedAlertSystem = ICON,
    EntitlementDeliveredAlertSystem = ICON,
    RafRewardDeliveredAlertSystem = ICON,

    -- Garrison
    GarrisonBuildingAlertSystem = {
        icon = 'Icon',
        inset = {
            left = 10,
            right = 10,
            top = 9,
            bottom = 13
        },
    },
    GarrisonTalentAlertSystem = ICON,
    GarrisonMissionAlertSystem = {},
    GarrisonShipMissionAlertSystem = {},
    GarrisonRandomMissionAlertSystem = { keep = { 'MissionType' } },
    GarrisonFollowerAlertSystem = { keep = { 'DieIcon' } },
    GarrisonShipFollowerAlertSystem = { keep = { 'Portrait' } },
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
-- Blizzard's own point for AlertFrame, put back when moving is turned off
local home

-- Our copies of two loot toasts and a money toast, shown while the settings preview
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
    -- On the anchor's strata, under the anchors popup, where live toasts sit above it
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
        home = { AlertFrame:GetPoint(1) }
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
        AlertFrame:SetPoint(unpack(home))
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
