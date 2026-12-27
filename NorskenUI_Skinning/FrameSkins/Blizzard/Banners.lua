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
local FADE_DURATION = 0.3
-- Blizzard's own (SetupBlackBGAtlas)
local BAR_ALPHA = 0.6
-- How much wider than the lines the bar is, as its art fades out sooner
local BAR_EXTRA_WIDTH = 40

---@class BannerCrest : Frame
---@field art Texture
---@field fadeIn BannerFade

---@class BannerFade : AnimationGroup
---@field alpha Alpha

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

---@param region Frame|Texture
---@param alpha number
---@return BannerFade
local function CreateFade(region, alpha)
    -- CreateAnimationGroup types a plain group, the field is set right below
    local fadeIn = region:CreateAnimationGroup() --[[@as BannerFade]]
    fadeIn:SetToFinalAlpha(true)
    fadeIn.alpha = fadeIn:CreateAnimation('Alpha')
    fadeIn.alpha:SetFromAlpha(0)
    fadeIn.alpha:SetToAlpha(alpha)
    fadeIn.alpha:SetDuration(FADE_DURATION)

    return fadeIn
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

    crest.fadeIn = CreateFade(crest, 1)

    return crest
end

---@param region Frame|Texture
---@param fadeIn BannerFade
---@param delay number
local function PlayFade(region, fadeIn, delay)
    region:SetAlpha(0)
    fadeIn.alpha:SetStartDelay(delay)
    fadeIn:Restart()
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

    -- Blizzard only sets the bottom point, which leaves the bar at its atlas height
    shell.BlackBG:SetPoint('TOP')
    local barFade = CreateFade(shell.BlackBG, BAR_ALPHA)

    -- Each toast sets the atlases again (BannerPlay) and tints the lines (SetColorTint)
    local function Paint()
        PaintBar(shell.BlackBG)
        shell.BlackBG:NCSetWidth(shell.GLine:GetWidth() + BAR_EXTRA_WIDTH)
        PaintLine(shell.GLine)
        PaintLine(shell.GLine2)
        crest.art:SetVertexColor(S:GetAccentColor())
    end

    -- Blizzard grows the bar for 3 seconds, which looks like a filling progress bar in our art
    local function PlayBar()
        shell.BlackBG.grow:Stop()
        shell.BlackBG:Show()
        PlayFade(shell.BlackBG, barFade, shell.GLine.grow.anim1:GetStartDelay())
    end

    -- Blizzard's own OnPlay hides the bar until its grow is under way
    shell.GLine.grow:HookScript('OnPlay', PlayBar)
    hooksecurefunc(shell, 'PlayAnim', function()
        Paint()
        crest:SetShown(shell.shouldAnim)
        if not shell.shouldAnim then return end

        PlayBar()
        PlayFade(crest, crest.fadeIn, shell.GLine.grow.anim1:GetStartDelay() + TOAST_LINE_GROW_DURATION)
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
local BONUS_LINE_WIDTH = 440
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
    banner.BlackBar:NCSetWidth(BONUS_LINE_WIDTH + BAR_EXTRA_WIDTH)
    banner.BlackBar:SetAlpha(BAR_ALPHA)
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
        PlayFade(crest, crest.fadeIn, BONUS_LINE_DELAY)
    end)

    banner.NUIUpdateSkinColors = Paint
    S:RegisterSkinned(banner)
end)
