---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class FriendlyClassIconsModule
local FriendlyClassIcons = NRSKNUI:GetModule('FriendlyClassIcons')
local WhiteTexture = NRSKNUI.WhiteTexture
local Apply = NRSKNUI.Enum.Apply
function FriendlyClassIcons:UpdateDB() self.db = self.namespace.profile end

local UnitGroupRolesAssigned = UnitGroupRolesAssigned
local GetBackgroundForRole = GetBackgroundForRole
local issecretvalue = issecretvalue
local IsInInstance = IsInInstance
local UnitIsFriend = UnitIsFriend
local UnitIsPlayer = UnitIsPlayer
local CreateFrame = CreateFrame
local UnitIsUnit = UnitIsUnit
local UnitClass = UnitClass
local UnitGUID = UnitGUID
local wipe = table.wipe
local ipairs = ipairs
local pairs = pairs

local ShouldUnitComparisonBeSecret = C_Secrets.ShouldUnitComparisonBeSecret
local ShouldUnitIdentityBeSecret = C_Secrets.ShouldUnitIdentityBeSecret
local GetNamePlateForUnit = C_NamePlate.GetNamePlateForUnit
local GetNamePlates = C_NamePlate.GetNamePlates
local GetUnitTooltip = C_TooltipInfo.GetUnit

local LOCALIZED_CLASS_NAMES_FEMALE = LOCALIZED_CLASS_NAMES_FEMALE
local LOCALIZED_CLASS_NAMES_MALE = LOCALIZED_CLASS_NAMES_MALE

-- Every part has a fixed size and the icon's scale sizes them, so they move as one
local ICON_SIZE = 40

---@class FriendlyClassIconShape : Frame
---@field art Texture
---@field artSize number the size the art fills the shape at, the healer's leaf is drawn larger
---@field cross Texture the healer's, over Blizzard's healer background
---@field border Texture
---@field highlight Texture
---@field pulse AnimationGroup the highlight's, while it moves

---@class FriendlyClassIcon : Frame
---@field shapes table<string, FriendlyClassIconShape> by Shape setting, each built when first used
---@field active FriendlyClassIconShape?

local icons = {} ---@type table<Frame, FriendlyClassIcon> by nameplate, made once per plate
local shown = {} ---@type table<string, FriendlyClassIcon> by unit token

-- Specs --

---@class FriendlyClassIconSpec
---@field icon number
---@field role string

local specLines ---@type table<string, FriendlyClassIconSpec>? by the tooltip's spec line, Frost Mage
local specByGUID = {} ---@type table<string, FriendlyClassIconSpec> specs found, until the next zone

---@return table<string, FriendlyClassIconSpec>
local function SpecLines()
    if specLines then
        return specLines
    end

    specLines = {}
    for _, class in ipairs(NRSKNUI:GetClassSpecs()) do
        local male = LOCALIZED_CLASS_NAMES_MALE[class.file]
        local female = LOCALIZED_CLASS_NAMES_FEMALE[class.file]
        for _, spec in ipairs(class.specs) do
            specLines[spec.name .. ' ' .. male] = spec
            specLines[spec.name .. ' ' .. female] = spec
        end
    end
    return specLines
end

-- No API gives another player's spec, but their tooltip names it
---@param unit string
---@return FriendlyClassIconSpec?
local function GetSpec(unit)
    local guid = UnitGUID(unit)
    if not guid then return nil end

    -- Only called once the unit's identity is known plain, so its GUID is too
    ---@diagnostic disable-next-line: secret-table-key
    local spec = specByGUID[guid]
    if spec then
        return spec
    end

    local tooltip = GetUnitTooltip(unit)
    if not tooltip then return nil end

    local lines = SpecLines()
    for _, line in ipairs(tooltip.lines) do
        local text = line.leftText
        if not issecretvalue(text) and text and lines[text] then
            ---@diagnostic disable-next-line: secret-table-key
            specByGUID[guid] = lines[text]
            return lines[text]
        end
    end
end

-- Shapes --

local CIRCLE_MASK = 'Interface\\Masks\\CircleMaskScalable'
local PVP_MEDIA = NRSKNUI.MediaPath .. 'PvP\\'
local HEALER_CROSS_TEXTURE = PVP_MEDIA .. 'icon_healer.tga'
local SHAPE_PULSE_ALPHA = 0.35
local SHAPE_PULSE_DURATION = 0.55
-- Tools/make_icon_shapes.py bakes each glow's shape at 1 / 1.6 of its texture
local SHAPE_GLOW_SCALE = 1.6
-- The leaf drawn larger than the shape cuts it, so only its middle shows
local HEALER_LEAF_ZOOM = 1.1

-- Each across, as Tools/make_icon_shapes.py bakes the border's widths for that size
-- The art's cut edge sits under the border's band, a whole number in from it
local SHAPES = {
    diamond = {
        size = 50,
        artSize = 42,
        mask = PVP_MEDIA .. 'icon_diamond.tga',
        border = PVP_MEDIA .. 'icon_diamond_border.tga',
        glow = PVP_MEDIA .. 'icon_diamond_glow.tga',
    },
    round = {
        size = 40,
        artSize = 34,
        mask = CIRCLE_MASK,
        border = PVP_MEDIA .. 'icon_round_border.tga',
        glow = PVP_MEDIA .. 'icon_round_glow.tga',
    },
}

---@param icon FriendlyClassIcon
---@param kind string
---@return FriendlyClassIconShape
local function BuildShape(icon, kind)
    local def = SHAPES[kind]
    -- CreateFrame gives a plain Frame, the shape keeps its parts on it
    local shape = CreateFrame('Frame', nil, icon) --[[@as FriendlyClassIconShape]]
    shape:SetAllPoints()
    shape:Hide()

    shape.highlight = shape:CreateTexture(nil, 'BACKGROUND')
    shape.highlight:SetTexture(def.glow)
    shape.highlight:SetSize(def.size * SHAPE_GLOW_SCALE, def.size * SHAPE_GLOW_SCALE)
    shape.highlight:SetPoint('CENTER')
    shape.highlight:NCDisablePixelSnap()

    -- Sized on its own, so art drawn larger is cut to the same shape
    local mask = shape:CreateMaskTexture()
    mask:SetTexture(def.mask, 'CLAMPTOBLACKADDITIVE', 'CLAMPTOBLACKADDITIVE')
    mask:SetSize(def.artSize, def.artSize)
    mask:SetPoint('CENTER')
    -- Each part rounding to the grid on its own made them shift apart as the plate moved
    mask:NCDisablePixelSnap()

    local backdrop = shape:CreateTexture(nil, 'ARTWORK', nil, -1)
    backdrop:SetTexture(WhiteTexture)
    backdrop:SetVertexColor(0, 0, 0, 0.8)
    backdrop:SetSize(def.artSize, def.artSize)
    backdrop:SetPoint('CENTER')
    backdrop:AddMaskTexture(mask)
    backdrop:NCDisablePixelSnap()

    shape.artSize = def.artSize
    shape.art = shape:CreateTexture(nil, 'ARTWORK')
    shape.art:SetSize(def.artSize, def.artSize)
    shape.art:SetPoint('CENTER')
    shape.art:AddMaskTexture(mask)
    shape.art:NCDisablePixelSnap()

    shape.cross = shape:CreateTexture(nil, 'ARTWORK', nil, 1)
    shape.cross:SetTexture(HEALER_CROSS_TEXTURE)
    shape.cross:SetSize(def.artSize, def.artSize)
    shape.cross:SetPoint('CENTER')
    shape.cross:NCDisablePixelSnap()
    shape.cross:Hide()

    -- A baked frame over the art's cut edge, as a mask alone steps at this size
    shape.border = shape:CreateTexture(nil, 'OVERLAY')
    shape.border:SetTexture(def.border)
    shape.border:SetSize(def.size, def.size)
    shape.border:SetPoint('CENTER')
    shape.border:NCDisablePixelSnap()

    shape.pulse = shape.highlight:CreateAnimationGroup()
    shape.pulse:SetLooping('BOUNCE')
    local fade = shape.pulse:CreateAnimation('Alpha')
    fade:SetFromAlpha(1)
    fade:SetToAlpha(SHAPE_PULSE_ALPHA)
    fade:SetDuration(SHAPE_PULSE_DURATION)
    return shape
end

---@param shape FriendlyClassIconShape
---@param animate boolean
local function SetAnimating(shape, animate)
    if animate then
        shape.pulse:Play()
    else
        shape.pulse:Stop()
    end
end

-- Icons --

-- Painted like the spec icons, named so they can't be built from the token
local CLASS_ICON_PREFIX = 'Interface\\Icons\\ClassIcon_'
local CLASS_ICONS = {
    DEATHKNIGHT = CLASS_ICON_PREFIX .. 'DeathKnight',
    DEMONHUNTER = CLASS_ICON_PREFIX .. 'DemonHunter',
    DRUID = CLASS_ICON_PREFIX .. 'Druid',
    EVOKER = CLASS_ICON_PREFIX .. 'Evoker',
    HUNTER = CLASS_ICON_PREFIX .. 'Hunter',
    MAGE = CLASS_ICON_PREFIX .. 'Mage',
    MONK = CLASS_ICON_PREFIX .. 'Monk',
    PALADIN = CLASS_ICON_PREFIX .. 'Paladin',
    PRIEST = CLASS_ICON_PREFIX .. 'Priest',
    ROGUE = CLASS_ICON_PREFIX .. 'Rogue',
    SHAMAN = CLASS_ICON_PREFIX .. 'Shaman',
    WARLOCK = CLASS_ICON_PREFIX .. 'Warlock',
    WARRIOR = CLASS_ICON_PREFIX .. 'Warrior',
}

---@param instanceType string?
---@return boolean
local function ZoneAllows(instanceType)
    local db = FriendlyClassIcons.db
    if instanceType == 'arena' then return true end

    if instanceType == 'pvp' then
        return not db.HideInBattlegrounds
    end
    return instanceType == 'none' and not db.HideInWorld
end

---@param mode string
---@param custom table
---@param class string
---@return number r, number g, number b, number a
local function PickColor(mode, custom, class)
    local color = mode == 'class' and NRSKNUI:GetClassColor(class)
    if color then
        return color.r, color.g, color.b, 1
    end
    return custom[1], custom[2], custom[3], custom[4]
end

---@param icon FriendlyClassIcon
---@param plate Frame
local function PlaceIcon(icon, plate)
    local db = FriendlyClassIcons.db
    -- Offsets are in the icon's own scaled units
    local scale = icon:GetScale()
    icon:ClearAllPoints()
    icon:SetPoint('BOTTOM', plate, 'TOP', db.XOffset / scale, db.YOffset / scale)
end

---@param plate Frame
---@return FriendlyClassIcon
local function GetIcon(plate)
    local icon = icons[plate]
    if icon then
        return icon
    end

    -- CreateFrame gives a plain Frame, the icon keeps its shapes on it
    icon = CreateFrame('Frame', nil, plate) --[[@as FriendlyClassIcon]]
    icon:SetMouseClickEnabled(false)
    -- Plates fade when they aren't the target, the icons stay readable
    icon:SetIgnoreParentAlpha(true)
    icon:SetFrameStrata('HIGH')
    icon:SetSize(ICON_SIZE, ICON_SIZE)
    icon.shapes = {}
    icons[plate] = icon
    return icon
end

-- Each shape is built the first time it shows on this plate
---@param icon FriendlyClassIcon
---@return FriendlyClassIconShape
local function UseShape(icon)
    local kind = FriendlyClassIcons.db.Shape
    icon.shapes[kind] = icon.shapes[kind] or BuildShape(icon, kind)
    local shape = icon.shapes[kind]
    if icon.active ~= shape then
        if icon.active then
            SetAnimating(icon.active, false)
            icon.active:Hide()
        end
        icon.active = shape
        shape:Show()
    end
    return shape
end

---@param icon FriendlyClassIcon
---@param unit string
local function UpdateHighlight(icon, unit)
    local style = FriendlyClassIcons.db.TargetHighlight
    local shape = icon.active
    shape.highlight:SetAlpha(1)
    if style == 'none' then
        shape.highlight:Hide()
        SetAnimating(shape, false)
        return
    end

    -- A secret answer can only reach the alphas, so the highlight stays still then
    if ShouldUnitComparisonBeSecret(unit, 'target') then
        local isTarget = UnitIsUnit(unit, 'target')
        shape.highlight:Show()
        shape.highlight:SetAlphaFromBoolean(isTarget, 1, 0)
        SetAnimating(shape, false)
        return
    end

    local isTarget = UnitIsUnit(unit, 'target')
    shape.highlight:SetShown(isTarget)
    SetAnimating(shape, isTarget and style == 'animated')
end

---@param unit string
local function HideUnit(unit)
    local icon = shown[unit]
    if not icon then return end

    SetAnimating(icon.active, false)
    icon:Hide()
    shown[unit] = nil
end

local function HideAll()
    for unit in pairs(shown) do
        HideUnit(unit)
    end
end

---@param unit string
local function UpdateUnit(unit)
    HideUnit(unit)

    local plate = GetNamePlateForUnit(unit)
    local _, instanceType = IsInInstance()
    if not plate or not ZoneAllows(instanceType) or not UnitIsPlayer(unit) or not UnitIsFriend('player', unit) then return end
    -- A restricted unit's class and role read secret
    if ShouldUnitIdentityBeSecret(unit) then return end

    local db = FriendlyClassIcons.db
    local spec = GetSpec(unit)
    local role = UnitGroupRolesAssigned(unit)
    -- Out of a group no role is assigned, so the spec's says it
    if role == 'NONE' and spec then
        role = spec.role
    end
    local isHealer = role == 'HEALER'
    if db.HealersOnly and not isHealer then return end

    local icon = GetIcon(plate)
    local shape = UseShape(icon)
    local _, class = UnitClass(unit)
    local size = db.Size
    local healerIcon = isHealer and db.HealerIcon
    local artSize = healerIcon and shape.artSize * HEALER_LEAF_ZOOM or shape.artSize
    shape.art:SetSize(artSize, artSize)
    shape.cross:SetShown(healerIcon)
    if healerIcon then
        size = db.HealerSize
        shape.art:SetAtlas(GetBackgroundForRole('HEALER'))
        shape.cross:SetVertexColor(PickColor(db.HealerColorMode, db.HealerColor, class))
    else
        shape.art:SetTexture(db.SpecIcons and spec and spec.icon or CLASS_ICONS[class])
        -- The healer's atlas set before leaves its coords behind
        shape.art:SetTexCoord(0, 1, 0, 1)
    end
    icon:SetScale(size / ICON_SIZE)
    PlaceIcon(icon, plate)

    shape.border:SetVertexColor(PickColor(db.BorderColorMode, db.BorderColor, class))
    shape.highlight:SetVertexColor(PickColor(db.HighlightColorMode, db.HighlightColor, class))
    icon:Show()
    UpdateHighlight(icon, unit)
    shown[unit] = icon
end

-- Events --

function FriendlyClassIcons:UpdateAll()
    HideAll()
    for _, plate in ipairs(GetNamePlates()) do
        UpdateUnit(plate:GetUnit())
    end
end

---@param unit string
function FriendlyClassIcons:NAME_PLATE_UNIT_ADDED(_, unit)
    UpdateUnit(unit)
end

---@param unit string
function FriendlyClassIcons:NAME_PLATE_UNIT_REMOVED(_, unit)
    HideUnit(unit)
end

-- A new match can bring the same players on other specs
function FriendlyClassIcons:PLAYER_ENTERING_WORLD()
    wipe(specByGUID)
    self:UpdateAll()
end

function FriendlyClassIcons:PLAYER_TARGET_CHANGED()
    for unit, icon in pairs(shown) do
        UpdateHighlight(icon, unit)
    end
end

-- Settings --

---@param part NorskenCore.Apply
function FriendlyClassIcons:ApplySettings(part)
    if part == Apply.Position then
        for plate, icon in pairs(icons) do
            PlaceIcon(icon, plate)
        end
        return
    end
    if not self:IsEnabled() then return end

    self:UpdateAll()
end

-- Lifecycle --

function FriendlyClassIcons:OnEnable()
    self:RegisterEvent('NAME_PLATE_UNIT_ADDED')
    self:RegisterEvent('NAME_PLATE_UNIT_REMOVED')
    self:RegisterEvent('PLAYER_TARGET_CHANGED')
    -- Roles and the zone settle after the plates can already be up
    self:RegisterEvent('GROUP_ROSTER_UPDATE', 'UpdateAll')
    self:RegisterEvent('PLAYER_ENTERING_WORLD')
    self:RegisterEvent('ZONE_CHANGED_NEW_AREA', 'UpdateAll')
    self:UpdateAll()
end

function FriendlyClassIcons:OnDisable()
    HideAll()
end
