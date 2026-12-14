---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local strfind = string.find

local CONTROL_HEIGHT = 23

---@class NUIPlacedControl : Frame
---@field NUIBackdrop Frame?

---The offsets a region is anchored at by one of its points, nil when it has no such point
---@param region Region|Frame
---@param point FramePoint
---@return number? x
---@return number? y
function Skinning:GetPointOffset(region, point)
    for i = 1, region:GetNumPoints() do
        local anchor, _, _, x, y = region:GetPoint(i)
        if anchor == point then
            return x, y
        end
    end
end

-- How far in from each edge of a frame its visible border sits, a plain frame's is its edge
---@param frame Frame
---@return number left
---@return number right
---@return number top
---@return number bottom
local function BorderInsets(frame)
    ---@cast frame NUIPlacedControl
    local box = frame.NUIBackdrop
    if not box or frame:NCHasBackdrop() then
        return 0, 0, 0, 0
    end

    local left, top = Skinning:GetPointOffset(box, 'TOPLEFT')
    local right, bottom = Skinning:GetPointOffset(box, 'BOTTOMRIGHT')
    local inset = Skinning.PANEL_BORDER_INSET
    return left + inset, -right + inset, -top + inset, bottom + inset
end

-- How far a point moves when its LEFT or TOP side moves by low and the other side by high
---@param point FramePoint
---@param lowSide string
---@param highSide string
---@param low number
---@param high number
---@return number
local function PointShift(point, lowSide, highSide, low, high)
    if strfind(point, lowSide) then
        return low
    elseif strfind(point, highSide) then
        return high
    end
    return (low + high) / 2
end

---Place a control by its visible border, x and y run to relativeTo's border when it has one
---@param control Frame
---@param point FramePoint
---@param relativeTo Frame
---@param relativePoint FramePoint
---@param x number
---@param y number
---@param width number? The border's width, the control keeps its own without one
---@param height number? The border's height, CONTROL_HEIGHT without one
function Skinning:PlaceControl(control, point, relativeTo, relativePoint, x, y, width, height)
    if control:IsObjectType('EditBox') then
        self.FitEditBoxArt(control)
    end

    local left, right, top, bottom = BorderInsets(control)
    if width then
        control:NCSetWidth(width + left + right)
    end
    control:NCSetHeight((height or CONTROL_HEIGHT) + top + bottom)

    local toLeft, toRight, toTop, toBottom = BorderInsets(relativeTo)
    x = x + PointShift(point, 'LEFT', 'RIGHT', -left, right) + PointShift(relativePoint, 'LEFT', 'RIGHT', toLeft, -toRight)
    y = y + PointShift(point, 'TOP', 'BOTTOM', top, -bottom) + PointShift(relativePoint, 'TOP', 'BOTTOM', -toTop, toBottom)
    control:ClearAllPoints()
    control:NCSetPoint(point, relativeTo, relativePoint, x, y)
end

-- Exports --

Skinning.CONTROL_HEIGHT = CONTROL_HEIGHT
