---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local hooksecurefunc = hooksecurefunc
local CreateFrame = CreateFrame
local ipairs = ipairs
local _G = _G

local CREST_BACK_TEXTURE = NRSKNUI.MediaPath .. 'Banners\\BannerCrestBack.png'
local CREST_TEXTURE = NRSKNUI.MediaPath .. 'Banners\\BannerCrest.png'
local LINE_TEXTURE = NRSKNUI.MediaPath .. 'Banners\\BannerLine.png'
local BAR_TEXTURE = NRSKNUI.MediaPath .. 'Banners\\BannerBar.png'

-- Odd, so it centers on a 1px line without landing between pixels
local CREST_SIZE = 21
local CREST_FADE_DURATION = 0.3

---@class BannerCrest : Frame
---@field art Texture
---@field fadeIn AnimationGroup
---@field fade Alpha

local function PaintBar(bar)
    bar:SetTexture(BAR_TEXTURE)
    bar:SetTexCoord(0, 1, 0, 1)
    bar:SetVertexColor(0, 0, 0)
end

local function PaintLine(line)
    line:SetTexture(LINE_TEXTURE)
    line:SetTexCoord(0, 1, 0, 1)
    line:NCSetHeight(1)
    line:SetVertexColor(Skinning:GetAccentColor())
end

-- The crest sits on the line, its black backing hiding the line under it
---@param parent Frame
---@param line Texture
---@return BannerCrest
local function CreateCrest(parent, line)
    -- CreateFrame types a plain Frame, the fields are set right below
    local crest = CreateFrame('Frame', nil, parent) --[[@as BannerCrest]]
    crest:NCSetSize(CREST_SIZE, CREST_SIZE)
    crest:SetPoint('CENTER', line, 'CENTER')
    crest:SetAlpha(0)

    local back = crest:CreateTexture(nil, 'BACKGROUND')
    back:SetAllPoints()
    back:SetTexture(CREST_BACK_TEXTURE)
    back:SetVertexColor(0, 0, 0)

    crest.art = crest:CreateTexture(nil, 'ARTWORK')
    crest.art:SetAllPoints()
    crest.art:SetTexture(CREST_TEXTURE)

    crest.fadeIn = crest:CreateAnimationGroup()
    crest.fadeIn:SetToFinalAlpha(true)
    crest.fade = crest.fadeIn:CreateAnimation('Alpha')
    crest.fade:SetFromAlpha(0)
    crest.fade:SetToAlpha(1)
    crest.fade:SetDuration(CREST_FADE_DURATION)

    return crest
end

---@param crest BannerCrest
---@param delay number
local function PlayCrest(crest, delay)
    crest:SetAlpha(0)
    crest.fade:SetStartDelay(delay)
    crest.fadeIn:Restart()
end

-- Event toasts --

-- The shell's lines grow for this long after their start delay (EventToastManager.xml)
local TOAST_LINE_GROW_DURATION = 0.5

-- Plain toasts (level up, a new zone) draw the shell's bar and lines
-- Toasts with their own art hide them through SetAnimationState
Skinning:RegisterSkin(nil, 'Banners', function(S)
    local shell = _G.EventToastManagerFrame
    local crest = CreateCrest(shell, shell.GLine)
    crest:Hide()

    -- Each toast sets the atlases again (BannerPlay) and tints the lines (SetColorTint)
    local function Paint()
        PaintBar(shell.BlackBG)
        PaintLine(shell.GLine)
        PaintLine(shell.GLine2)
        crest.art:SetVertexColor(S:GetAccentColor())
    end

    hooksecurefunc(shell, 'PlayAnim', function()
        Paint()
        crest:SetShown(shell.shouldAnim)
        if not shell.shouldAnim then return end

        PlayCrest(crest, shell.GLine.grow.anim1:GetStartDelay() + TOAST_LINE_GROW_DURATION)
    end)
    hooksecurefunc(shell, 'SetColorTint', Paint)
    hooksecurefunc(shell, 'Reset', function()
        crest:Hide()
    end)

    shell.NUIUpdateSkinColors = Paint
    S:RegisterSkinned(shell)
end)

-- Bonus objective banner --

-- Wider than Blizzard's 330, so the fades have room around a long quest name
local BONUS_BAR_WIDTH = 480
local BONUS_LINE_WIDTH = 440
-- The toasts' bar alpha (SetupBlackBGAtlas)
local BONUS_BAR_ALPHA = 0.6
-- PopAnim fades the lines in this far in
local BONUS_LINE_DELAY = 0.5

local BONUS_CLEARED = { 'UpLineGlow', 'DownLineGlow', 'Filigree', 'FiligreeGlow', 'Spark' }

-- PlayBanner only resets alphas, so the art set here holds
Skinning:RegisterSkin('Blizzard_ObjectiveTracker', 'Banners', function(S)
    local banner = _G.ObjectiveTrackerTopBannerFrame
    local crest = CreateCrest(banner, banner.DownLine)

    for _, key in ipairs(BONUS_CLEARED) do
        banner[key]:NCStripTextures()
    end
    banner.BlackBar:NCSetWidth(BONUS_BAR_WIDTH)
    banner.BlackBar:SetAlpha(BONUS_BAR_ALPHA)
    banner.UpLine:NCSetWidth(BONUS_LINE_WIDTH)
    banner.DownLine:NCSetWidth(BONUS_LINE_WIDTH)

    local function Paint()
        PaintBar(banner.BlackBar)
        PaintLine(banner.UpLine)
        PaintLine(banner.DownLine)
        crest.art:SetVertexColor(S:GetAccentColor())
    end
    Paint()

    hooksecurefunc(banner, 'PlayBanner', function()
        PlayCrest(crest, BONUS_LINE_DELAY)
    end)

    banner.NUIUpdateSkinColors = Paint
    S:RegisterSkinned(banner)
end)
