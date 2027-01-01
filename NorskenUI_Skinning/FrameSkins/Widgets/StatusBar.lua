---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')
local Pixel = NRSKNUI.Pixel

local hooksecurefunc = hooksecurefunc
local floor = math.floor
local ipairs = ipairs
local min = math.min
local Mixin = Mixin

local LOWER_RIGHT_VERTEX = LOWER_RIGHT_VERTEX
local LOWER_LEFT_VERTEX = LOWER_LEFT_VERTEX

local CENTRED_POINTS = { CENTER = true, LEFT = true, RIGHT = true }

local SkinnedStatusBarMixin = {}

function SkinnedStatusBarMixin:NUIUpdateSkinColors()
    local border = NRSKNUI:GetBorderColor(Skinning.db.General)
    self:SetBorderColor(border[1], border[2], border[3], border[4])

    if self.NUIKeepColor then return end

    local r, g, b = Skinning:GetAccentColor()
    self:SetStatusBarColor(r, g, b)
end

-- Drop the vertical nudge from text meant to sit centred on the bar
---@param bar StatusBar
local function CentreBarText(bar)
    for _, region in ipairs({ bar:GetRegions() }) do
        if region:IsObjectType('FontString') then
            local point, relativeTo, relativePoint, x = region:GetPoint()
            if point and CENTRED_POINTS[point] then
                region:NCSetPoint(point, relativeTo or bar, relativePoint or point, x or 0, 0)
            end
        end
    end
end

---@param bar StatusBar
local function AlignBarParity(bar)
    local point, relativeTo = bar:GetPoint()
    if not point or not CENTRED_POINTS[point] then return end

    relativeTo = relativeTo or bar:GetParent()
    local anchorHeight = relativeTo and NRSKNUI:SafeValue(relativeTo:GetHeight())
    local barHeight = anchorHeight and NRSKNUI:SafeValue(bar:GetHeight())
    if not barHeight or barHeight == 0 then return end

    barHeight = floor(barHeight + 0.5)
    if (floor(anchorHeight + 0.5) - barHeight) % 2 ~= 0 then
        bar:NCSetHeight(barHeight + 1)
    end
end

---Take off the crop and tiling an atlas leaves on a bar's fill
---@param bar StatusBar
function Skinning:ResetBarFill(bar)
    local fill = bar:GetStatusBarTexture()
    fill:SetTexCoord(0, 1, 0, 1)
    fill:SetHorizTile(false)
end

---Skin a StatusBar with our statusbar texture and a backdrop in place of its art
---@param bar StatusBar
---@param keepColor boolean? Keep Blizzard's bar color, as reputation bars need
function Skinning:HandleStatusBar(bar, keepColor)
    if not bar or bar.NUISkinned then return end
    bar.NUISkinned = true

    bar:NCStripTextures()
    bar:SetStatusBarTexture(NRSKNUI.Media.Statusbars.NorskenUI)
    self:CreateStatusBarBackdrop(bar)

    AlignBarParity(bar)
    -- Blizzard places these bars and ScrollBox rows land on half pixels, so snapping stays on
    bar:NCAddBorders(nil, true)
    CentreBarText(bar)

    ---@cast bar StatusBar & SkinnedStatusBarMixin
    Mixin(bar, SkinnedStatusBarMixin)

    bar.NUIKeepColor = keepColor or nil
    bar:NUIUpdateSkinColors()
    self:RegisterSkinned(bar)
end

-- Slanted --

---@class NUISlantedStatusBar : StatusBar
---@field NUITrack Texture[]
---@field NUIFill Texture[]
---@field NUIEdges (Texture|Line)[]
---@field NUIFillWidth number
---@field NUIFillHeight number
local SlantedStatusBarMixin = {}

-- Pieces of a shape wide at the top with 45 degree ends, its left end, middle and right end
---@param bar StatusBar
---@param sublevel number
---@param x number
---@param y number
---@param width number
---@param height number
---@return Texture[]
local function CreateSlant(bar, sublevel, x, y, width, height)
    local pieces = {}
    for i, offset in ipairs({ 0, height, width - height }) do
        local piece = bar:CreateTexture(nil, 'ARTWORK', nil, sublevel)
        piece:NCDisablePixelSnap()
        piece:NCSetPoint('TOPLEFT', bar, 'TOPLEFT', x + offset, y)
        pieces[i] = piece
    end
    return pieces
end

-- Draw a slant from its left end out to x
---@param pieces Texture[]
---@param width number
---@param height number
---@param x number
local function LaySlant(pieces, width, height, x)
    local left, body, right = pieces[1], pieces[2], pieces[3]

    local leftSize = min(x, height)
    left:SetShown(leftSize > 0)
    if leftSize > 0 then
        left:SetSize(leftSize, leftSize)
        left:SetVertexOffset(LOWER_LEFT_VERTEX, leftSize, 0)
    end

    local bodyWidth = min(x, width - height) - height
    body:SetShown(bodyWidth > 0)
    if bodyWidth > 0 then
        body:SetSize(bodyWidth, height)
    end

    local tip = x - (width - height)
    right:SetShown(tip > 0)
    if tip > 0 then
        right:SetSize(tip, height)
        right:SetVertexOffset(LOWER_RIGHT_VERTEX, 0, tip)
    end
end

function SlantedStatusBarMixin:NUIUpdateSkinColors()
    local general = Skinning.db.General
    local bg, border = NRSKNUI:GetBackdropColor(general, 'BackgroundColor'), NRSKNUI:GetBorderColor(general)

    for _, piece in ipairs(self.NUITrack) do
        piece:SetColorTexture(bg[1], bg[2], bg[3], bg[4])
    end
    for _, edge in ipairs(self.NUIEdges) do
        edge:SetColorTexture(border[1], border[2], border[3], border[4])
    end

    local r, g, b = Skinning:GetAccentColor()
    for _, piece in ipairs(self.NUIFill) do
        piece:SetVertexColor(r, g, b)
    end
end

function SlantedStatusBarMixin:NUIUpdateFill()
    local low, high = self:GetMinMaxValues()
    local fraction = high > low and (self:GetValue() - low) / (high - low) or 0
    LaySlant(self.NUIFill, self.NUIFillWidth, self.NUIFillHeight, Pixel.ToPixelGrid(self.NUIFillWidth * fraction))
end

---Skin a StatusBar as a bar inside it that is wide at the top with 45 degree ends
---@param bar StatusBar
---@param inset number From each side of the StatusBar to the bar's top corners
---@param top number From the StatusBar's top to the bar's
---@param height number
function Skinning:HandleSlantedStatusBar(bar, inset, top, height)
    if not bar or bar.NUISkinned then return end
    bar.NUISkinned = true

    bar:NCStripTextures()
    bar:GetStatusBarTexture():SetAlpha(0)

    ---@cast bar NUISlantedStatusBar
    Mixin(bar, SlantedStatusBarMixin)

    -- Below the top edge the ends slope from its corners, as the portrait tab's do from the bar
    local width = bar:GetWidth() - inset * 2
    bar.NUITrack = CreateSlant(bar, -1, inset, -(top + 1), width, height - 1)
    LaySlant(bar.NUITrack, width, height - 1, width)

    bar.NUIFillWidth = width - 2
    bar.NUIFillHeight = height - 2
    bar.NUIFill = CreateSlant(bar, 0, inset + 1, -(top + 1), bar.NUIFillWidth, bar.NUIFillHeight)
    for _, piece in ipairs(bar.NUIFill) do
        piece:SetTexture(NRSKNUI.Media.Statusbars.NorskenUI)
    end

    local topEdge = bar:CreateTexture(nil, 'ARTWORK', nil, 1)
    topEdge:NCDisablePixelSnap()
    topEdge:NCSetPoint('TOPLEFT', bar, 'TOPLEFT', inset, -top)
    topEdge:NCSetSize(width, 1)

    local bottomEdge = bar:CreateTexture(nil, 'ARTWORK', nil, 1)
    bottomEdge:NCDisablePixelSnap()
    bottomEdge:NCSetPoint('TOPLEFT', bar, 'TOPLEFT', inset + height - 1, -(top + height - 1))
    bottomEdge:NCSetSize(width - (height - 1) * 2, 1)

    local leftEnd = bar:CreateLine(nil, 'ARTWORK', nil, 1)
    leftEnd:NCSetDiagonal(bar, inset, -(top + 1), inset + height - 1, -(top + height))

    local rightEnd = bar:CreateLine(nil, 'ARTWORK', nil, 1)
    rightEnd:NCSetDiagonal(bar, inset + width, -(top + 1), inset + width - height + 1, -(top + height))
    bar.NUIEdges = { topEdge, bottomEdge, leftEnd, rightEnd }

    for _, region in ipairs({ bar:GetRegions() }) do
        if region:IsObjectType('FontString') then
            region:ClearAllPoints()
            region:NCSetPoint('CENTER', bar, 'TOP', 0, -(top + height / 2))
        end
    end

    hooksecurefunc(bar, 'SetValue', SlantedStatusBarMixin.NUIUpdateFill)
    hooksecurefunc(bar, 'SetMinMaxValues', SlantedStatusBarMixin.NUIUpdateFill)
    bar:NUIUpdateFill()
    bar:NUIUpdateSkinColors()
    self:RegisterSkinned(bar)
end
