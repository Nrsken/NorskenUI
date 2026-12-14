---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')
local Pixel = NRSKNUI.Pixel

local SetPortraitTexture = SetPortraitTexture
local hooksecurefunc = hooksecurefunc
local issecretvalue = issecretvalue
local CreateFrame = CreateFrame
local tinsert = table.insert
local tonumber = tonumber
local floor = math.floor
local ipairs = ipairs
local select = select
local max = math.max
local Mixin = Mixin

local GetAddOnMetadata = C_AddOns.GetAddOnMetadata
local DoesAddOnExist = C_AddOns.DoesAddOnExist

local LOWER_RIGHT_VERTEX = LOWER_RIGHT_VERTEX
local UPPER_RIGHT_VERTEX = UPPER_RIGHT_VERTEX
local LOWER_LEFT_VERTEX = LOWER_LEFT_VERTEX
local UPPER_LEFT_VERTEX = UPPER_LEFT_VERTEX

local HEADER_HEIGHT = 21
local PLATE_INSET = 2
local ICON_PAD_RATIO = 0.12
local TAB_LEVEL_OFFSET = 10

Skinning.PortraitTabSize = {
    Default = 50,
    Small = 36,
    Inline = HEADER_HEIGHT,
}

---@class NUISlantedShape : Frame
---@field NUIFills Texture[]
---@field NUILines (Texture|Line)[]
local SlantedShapeMixin = {}

function SlantedShapeMixin:NUIUpdateSkinColors()
    local general = Skinning.db.General
    local bg, border = general.WidgetBackgroundColor, NRSKNUI:GetBorderColor(general)

    for _, fill in ipairs(self.NUIFills) do
        fill:SetVertexColor(bg[1], bg[2], bg[3], bg[4])
    end
    for _, line in ipairs(self.NUILines) do
        line:SetColorTexture(border[1], border[2], border[3], border[4])
    end
end

---@class NUIPortraitHeader : NUISlantedShape
---@field NUITab Frame Everything that only exists while there is a portrait
---@field NUITabSize number
---@field NUIOwner PortraitFrameTemplate The skinned window, whose content the tab has to clear
---@field NUIIcon Frame & PublicBackdropMixin
---@field NUIIconTexture Texture
---@field NUIBarLine Texture
local HeaderMixin = {}

function HeaderMixin:NUIUpdateSkinColors()
    SlantedShapeMixin.NUIUpdateSkinColors(self)

    local border = NRSKNUI:GetBorderColor(Skinning.db.General)
    self.NUIIcon:SetBorderColor(border[1], border[2], border[3], border[4])
end

---@param top number
---@param strata string
---@param skip Frame?
---@param ... Frame
---@return number
local function GetTopLevel(top, strata, skip, ...)
    for i = 1, select('#', ...) do
        local child = select(i, ...)
        if child ~= skip and not child:IsForbidden() then
            local childStrata, level = child:GetFrameStrata(), child:GetFrameLevel()
            if not issecretvalue(childStrata) and childStrata == strata and not issecretvalue(level) then
                if level > top then
                    top = level
                end
                top = GetTopLevel(top, strata, skip, child:GetChildren())
            end
        end
    end
    return top
end

function HeaderMixin:NUIRaiseTab()
    local owner = self.NUIOwner
    local strata = owner:GetFrameStrata()
    if issecretvalue(strata) then return end

    self.NUITab:SetFrameLevel(GetTopLevel(self:GetFrameLevel(), strata, self:GetParent(), owner:GetChildren()) + 1)
end

---@param shown boolean
function HeaderMixin:NUISetIconShown(shown)
    self.NUITab:SetShown(shown)

    local size = self.NUITabSize
    local line = self.NUIBarLine
    line:ClearAllPoints()
    line:NCSetPoint('BOTTOMRIGHT', self, 'BOTTOMRIGHT', 0, 0)
    line:NCSetPoint('BOTTOMLEFT', self, 'BOTTOMLEFT', (shown and size > HEADER_HEIGHT) and size * 2 - HEADER_HEIGHT or 0, 0)
end

---@param texture string|number?
function HeaderMixin:NUISetIconTexture(texture)
    self.NUIIconTexture:SetTexture(texture)
    self.NUIIconTexture:NCSetZoom()
    self:NUISetIconShown(texture ~= nil)
end

---@param atlas string?
function HeaderMixin:NUISetIconAtlas(atlas)
    local shown = atlas ~= nil and atlas ~= ''
    -- An atlas carries its own texcoords, so no zoom here
    if shown then
        self.NUIIconTexture:SetAtlas(atlas)
    end
    self:NUISetIconShown(shown)
end

---@class NUIPortraitTexture : Texture
---@field NUIHeader NUIPortraitHeader?

hooksecurefunc('SetPortraitTexture', function(texture, unit)
    -- MirrorPortrait marks Blizzard's portrait with our header, which the stubs don't know
    local header = texture and (texture --[[@as NUIPortraitTexture]]).NUIHeader
    if not header then return end

    -- Secret tokens only work from untainted code, so hide rather than keep the last face
    if issecretvalue(unit) then
        header:NUISetIconShown(false)
        return
    end

    SetPortraitTexture(header.NUIIconTexture, unit, true)
    header.NUIIconTexture:NCSetZoom()
    header:NUISetIconShown(true)
end)

if SetPortraitToTexture then
    hooksecurefunc('SetPortraitToTexture', function(texture, asset)
        -- MirrorPortrait marks Blizzard's portrait with our header, which the stubs don't know
        local header = texture and (texture --[[@as NUIPortraitTexture]]).NUIHeader
        if header then
            header:NUISetIconTexture(asset)
        end
    end)
end

---@param frame Frame
---@return Frame?
local function FindMinMaxFrame(frame)
    for _, child in ipairs({ frame:GetChildren() }) do
        if child.MaximizeButton and child.MinimizeButton then
            return child
        end
    end
end

---A max/min button as the same square as the close button, butted against its left edge
---@param minMax Frame
---@param relativeTo Frame the close button or the header when there is none
---@param relativePoint FramePoint
function Skinning:PlaceMinMaxButton(minMax, relativeTo, relativePoint)
    minMax:ClearAllPoints()
    minMax:NCSetSize(HEADER_HEIGHT, HEADER_HEIGHT)
    minMax:NCSetPoint('TOPRIGHT', relativeTo, relativePoint, 0, 0)
    self:HandleMinMaxButton(minMax)
end

---@param header NUISlantedShape
---@param parent Frame
---@return Texture
local function CreateFill(header, parent)
    local fill = parent:CreateTexture(nil, 'BACKGROUND')
    fill:NCDisablePixelSnap()
    fill:SetColorTexture(1, 1, 1, 1)
    tinsert(header.NUIFills, fill)
    return fill
end

---@param header NUISlantedShape
---@param parent Frame
---@return Texture
local function CreateEdge(header, parent)
    local edge = parent:CreateTexture(nil, 'BORDER')
    edge:NCDisablePixelSnap()
    tinsert(header.NUILines, edge)
    return edge
end

-- A square with one corner pulled onto the other on its side, the triangle beside a cut
---@param header NUISlantedShape
---@param parent Frame
---@param size number
---@param vertex number The corner pulled across
---@return Texture
local function CreateWedge(header, parent, size, vertex)
    local wedgeSize = Pixel.ToPixelGrid(size)
    local wedge = CreateFill(header, parent)
    wedge:SetSize(wedgeSize, wedgeSize)
    local left = vertex == LOWER_LEFT_VERTEX or vertex == UPPER_LEFT_VERTEX
    wedge:SetVertexOffset(vertex, left and wedgeSize or -wedgeSize, 0)
    return wedge
end

---@param header NUISlantedShape
---@param parent Frame
---@param relativeTo Frame
---@param startX number
---@param startY number
---@param endX number
---@param endY number
local function CreateSlope(header, parent, relativeTo, startX, startY, endX, endY)
    local slope = parent:CreateLine(nil, 'BORDER')
    slope:NCSetDiagonal(relativeTo, startX, startY, endX, endY)
    tinsert(header.NUILines, slope)
end

---@param header NUIPortraitHeader
---@param tab Frame
---@param size number
---@param cut number How far the tab reaches below the bar
local function BuildCut(header, tab, size, cut)
    local tabFill = CreateFill(header, tab)
    tabFill:NCSetPoint('TOPLEFT', header, 'BOTTOMLEFT', 0, 0)
    tabFill:NCSetSize(size, cut)

    CreateWedge(header, tab, cut, LOWER_RIGHT_VERTEX):NCSetPoint('TOPLEFT', header, 'BOTTOMLEFT', size, 0)

    local tabLine = CreateEdge(header, tab)
    tabLine:NCSetHeight(1)
    tabLine:NCSetWidth(size)
    tabLine:NCSetPoint('BOTTOMLEFT', header, 'TOPLEFT', 0, -size)

    CreateSlope(header, tab, header, size, -size, size + cut, -HEADER_HEIGHT)
end

-- Sides at 45° from the long side, whose row covers the line the tab sits on
---@param shape NUISlantedShape Holds the fills and lines to color
---@param frame Frame Drawn on, its width the long side's
---@param cut number How far each side cuts in, the tab's height less that row
---@param rising boolean? The long side at the bottom
local function DrawTab(shape, frame, cut, rising)
    local width = frame:GetWidth()
    local long = rising and 'BOTTOM' or 'TOP'
    local short = rising and 'TOP' or 'BOTTOM'
    local inward = rising and 1 or -1
    frame:NCSetHeight(cut + 1)

    local row = CreateFill(shape, frame)
    row:NCSetPoint(long .. 'LEFT', frame, long .. 'LEFT', 0, 0)
    row:NCSetPoint(long .. 'RIGHT', frame, long .. 'RIGHT', 0, 0)
    row:NCSetHeight(1)

    local body = CreateFill(shape, frame)
    body:NCSetPoint(long .. 'LEFT', frame, long .. 'LEFT', cut, inward)
    body:NCSetPoint(short .. 'RIGHT', frame, short .. 'RIGHT', -cut, 0)

    local leftWedge = CreateWedge(shape, frame, cut, rising and UPPER_LEFT_VERTEX or LOWER_LEFT_VERTEX)
    leftWedge:NCSetPoint(long .. 'LEFT', frame, long .. 'LEFT', 0, inward)
    local rightWedge = CreateWedge(shape, frame, cut, rising and UPPER_RIGHT_VERTEX or LOWER_RIGHT_VERTEX)
    rightWedge:NCSetPoint(long .. 'RIGHT', frame, long .. 'RIGHT', 0, inward)

    local edge = CreateEdge(shape, frame)
    edge:NCSetPoint(short .. 'LEFT', frame, short .. 'LEFT', cut, 0)
    edge:NCSetPoint(short .. 'RIGHT', frame, short .. 'RIGHT', -cut, 0)
    edge:NCSetHeight(1)

    local longY = rising and -cut or -1
    local shortY = rising and 0 or -(cut + 1)
    CreateSlope(shape, frame, frame, 0, longY, cut, shortY)
    CreateSlope(shape, frame, frame, width, longY, width - cut, shortY)
end

---Hang a frame under the title as a second tab, cut in as deep as the portrait tab
---@param frame Frame Drawn on and shown with, its width the tab's at the bar
function HeaderMixin:NUIHangTab(frame)
    -- Its top row is the bar's line, which the fill covers as the portrait tab's does
    frame:ClearAllPoints()
    frame:NCSetPoint('TOP', self, 'BOTTOM', 0, 1)
    frame:SetFrameLevel(self:GetFrameLevel() + 1)
    DrawTab(self, frame, self.NUITabSize - HEADER_HEIGHT)

    self:NUIUpdateSkinColors()
end

---Draw a tab with 45° sides on a frame, its long side's row covering the line it sits on
---@param frame Frame Its width is the long side's, its height is set to cut + 1
---@param cut number How far each side cuts in
---@param rising boolean? The long side at the bottom, rising off a line
function Skinning:CreateSlantedTab(frame, cut, rising)
    ---@cast frame NUISlantedShape
    Mixin(frame, SlantedShapeMixin)
    frame.NUIFills, frame.NUILines = {}, {}
    DrawTab(frame, frame, cut, rising)

    frame:NUIUpdateSkinColors()
    self:RegisterSkinned(frame)
end

---@param header NUIPortraitHeader
---@param tab Frame
---@param size number
local function BuildTab(header, tab, size)
    local cut = size - HEADER_HEIGHT
    if cut > 0 then
        BuildCut(header, tab, size, cut)
    end

    local pad = floor(size * ICON_PAD_RATIO + 0.5)
    local icon = CreateFrame('Frame', nil, tab)
    icon:NCSetPoint('TOPLEFT', header, 'TOPLEFT', pad, -pad)
    icon:NCSetSize(size - pad * 2)
    icon:NCAddBorders()
    -- NCAddBorders mixes the border methods in, which the checker can't follow
    header.NUIIcon = icon --[[@as Frame & PublicBackdropMixin]]

    local iconTexture = icon:CreateTexture(nil, 'ARTWORK')
    iconTexture:NCSetPoint('TOPLEFT', icon, 'TOPLEFT', 1, -1)
    iconTexture:NCSetPoint('BOTTOMRIGHT', icon, 'BOTTOMRIGHT', -1, 1)
    header.NUIIconTexture = iconTexture
end

-- Blizzard leans the title right of its portrait, ours takes the wider inset both sides
---@param frame PortraitFrameTemplate
local function CenterTitle(frame)
    local title = frame.TitleContainer
    local left, y = Skinning:GetPointOffset(title, 'TOPLEFT')
    local right = Skinning:GetPointOffset(title, 'TOPRIGHT')
    -- An addon can hold its title some other way, which is its own to place
    if not left or not right then return end
    if left == -right then return end

    local inset = max(left, -right)
    title:ClearAllPoints()
    title:NCSetPoint('TOPLEFT', frame, 'TOPLEFT', inset, y)
    title:NCSetPoint('TOPRIGHT', frame, 'TOPRIGHT', -inset, y)
end

-- Both put Blizzard's title insets back
---@param frame PortraitFrameTemplate
local function RecenterTitle(frame)
    if frame.NUIHeader and frame.TitleContainer then
        CenterTitle(frame)
    end
end
hooksecurefunc('ButtonFrameTemplate_HidePortrait', RecenterTitle)
hooksecurefunc('ButtonFrameTemplate_ShowPortrait', RecenterTitle)

---@param frame PortraitFrameTemplate
---@param backdrop Frame
---@param size number
---@return NUIPortraitHeader
local function CreateHeader(frame, backdrop, size)
    local header = CreateFrame('Frame', nil, backdrop)
    ---@cast header NUIPortraitHeader
    Mixin(header, HeaderMixin)
    header.NUIFills, header.NUILines = {}, {}
    header.NUITabSize = size
    header.NUIOwner = frame
    header:NCSetPoint('TOPLEFT', backdrop, 'TOPLEFT', PLATE_INSET, -PLATE_INSET)
    header:NCSetPoint('TOPRIGHT', backdrop, 'TOPRIGHT', -PLATE_INSET, -PLATE_INSET)
    header:NCSetHeight(HEADER_HEIGHT)
    header:SetFrameLevel(frame:GetFrameLevel() + TAB_LEVEL_OFFSET)

    CreateFill(header, header):SetAllPoints(header)

    local barLine = CreateEdge(header, header)
    barLine:NCSetHeight(1)
    header.NUIBarLine = barLine

    local tab = CreateFrame('Frame', nil, header)
    tab:NCSetPoint('TOPLEFT', header, 'TOPLEFT', 0, 0)
    tab:NCSetSize(size * 2 - HEADER_HEIGHT, size)
    header.NUITab = tab
    header:NUIRaiseTab()
    -- Content can be built or re-levelled between shows, so measure again each time
    frame:HookScript('OnShow', function() header:NUIRaiseTab() end)

    BuildTab(header, tab, size)

    if frame.TitleContainer then
        CenterTitle(frame)
        if frame.SetTitleOffsets then
            hooksecurefunc(frame, 'SetTitleOffsets', CenterTitle)
        end
    end

    local close = frame.CloseButton
    if close then
        close:NCSetSize(HEADER_HEIGHT, HEADER_HEIGHT)
        Skinning:HandleCloseButton(close, header, 0, 0)
    end

    local minMax = FindMinMaxFrame(frame)
    if minMax then
        if close then
            Skinning:PlaceMinMaxButton(minMax, close, 'TOPLEFT')
        else
            Skinning:PlaceMinMaxButton(minMax, header, 'TOPRIGHT')
        end
    end

    header:NUIUpdateSkinColors()
    Skinning:RegisterSkinned(header)

    return header
end

---@param frame PortraitFrameTemplate
---@param header NUIPortraitHeader
---@param atlas string? What the portrait showed before the strip cleared it
---@param texture string|number?
local function MirrorPortrait(frame, header, atlas, texture)
    local portrait = frame.PortraitContainer and frame.PortraitContainer.portrait
    if not portrait then
        header:NUISetIconTexture(texture)
        return
    end

    -- Hooked after the strip, so its clear never reaches the icon
    portrait.NUIHeader = header
    hooksecurefunc(portrait, 'SetTexture', function(_, tex) header:NUISetIconTexture(tex) end)
    hooksecurefunc(portrait, 'SetAtlas', function(_, name) header:NUISetIconAtlas(name) end)

    -- Alpha survives SetPortraitShown showing the container again
    frame.PortraitContainer:SetAlpha(0)

    if atlas then
        header:NUISetIconAtlas(atlas)
    else
        header:NUISetIconTexture(texture)
    end
end

---@param addonName string?
---@return string|number?
function Skinning:GetAddOnIcon(addonName)
    if not addonName or not DoesAddOnExist(addonName) then return end

    local icon = GetAddOnMetadata(addonName, 'IconTexture')
    return tonumber(icon) or icon
end

---@param frame Frame
---@param tabSize number? A Skinning.PortraitTabSize entry
---@param icon string|number? Shown in the tab, a plain bar until one is set
---@return NUIPortraitHeader?
function Skinning:CreatePortraitHeader(frame, tabSize, icon)
    if not frame then return end
    if frame.NUIHeader then
        return frame.NUIHeader
    end

    local backdrop = self:CreatePanelBackdrop(frame)
    if not backdrop then return end

    -- Read for its close button and portrait, which a frame without them leaves nil
    local header = CreateHeader(frame --[[@as PortraitFrameTemplate]], backdrop, tabSize or self.PortraitTabSize.Default)
    frame.NUIHeader = header
    header:NUISetIconTexture(icon)
    return header
end

---@param frame Frame
---@param tabSize number|false? A Skinning.PortraitTabSize entry, false keeps the bare shell
---@param icon string|number? For a window without a portrait or with an empty one
function Skinning:HandlePortraitFrame(frame, tabSize, icon)
    if not frame or frame.NUISkinned then return end
    frame.NUISkinned = true

    local portrait = frame.PortraitContainer and frame.PortraitContainer.portrait
    local atlas, texture
    if portrait and tabSize ~= false then
        atlas, texture = portrait:GetAtlas(), portrait:GetTexture()
    end
    if not atlas and not texture then
        texture = icon
    end

    frame:NCStripTextures('Keyed')

    local backdrop = self:CreatePanelBackdrop(frame)

    if tabSize == false or not backdrop then
        if frame.CloseButton then
            self:HandleCloseButton(frame.CloseButton, frame)
        end
        self:HandleMinMaxButton(FindMinMaxFrame(frame))
        return frame
    end

    -- Read for its close button and portrait, which a frame without them leaves nil
    local shell = frame --[[@as PortraitFrameTemplate]]
    local header = CreateHeader(shell, backdrop, tabSize or self.PortraitTabSize.Default)
    frame.NUIHeader = header
    MirrorPortrait(shell, header, atlas, texture)

    return frame
end
