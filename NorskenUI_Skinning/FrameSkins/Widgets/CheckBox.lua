---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')
local AccentTintMixin = Skinning.AccentTintMixin

local hooksecurefunc = hooksecurefunc
local Mixin = Mixin

-- The backdrop's border sits on the outer edge of its own fill, and lives on a lower frame, so the
-- tick has to stop short of it rather than rely on draw order.
local BORDER_WIDTH = 1
local CHECK_TEXTURE = NRSKNUI.Media.GUITextures .. 'check.png'
local CHECK_ALPHA = 0.9
local GLYPH_SUBLEVEL = 7
local ROLE_CHECK_SIZE = 18
-- Beside a line of text
local ROW_CHECK_SIZE = 16
-- Blizzard's green for a finished criteria
local FINISHED_COLOR = NRSKNUI:CreateColor(0, 1, 0)
local DISABLED_R, DISABLED_G, DISABLED_B, DISABLED_A = 0.5, 0.5, 0.5, 0.75

---@class SkinnedCheckMixin
---@field NUILocked boolean? Paint the fill dead while the button stays clickable
---@field NUICheckGlyph Texture
local SkinnedCheckMixin = {}

-- Blizzard checks some boxes from secret data (group finder rows), so the state can't be tested here.
function SkinnedCheckMixin:NUIUpdateCheckGlyph()
    self.NUICheckGlyph:SetAlphaFromBoolean(self:GetChecked(), 1, 0)
end

-- SetCheckButtonIsRadio rewrites every state texture, so the set has to stay re-appliable.
function SkinnedCheckMixin:NUIApplyCheckTextures()
    if self.SetNormalTexture then
        self:SetNormalTexture(NRSKNUI.ClearTexture)
        self:SetPushedTexture(NRSKNUI.ClearTexture)
        self:SetHighlightTexture(NRSKNUI.ClearTexture)
    end

    -- Tracking the backdrop's fill keeps the tick centred in the box at any size.
    local inner = self.NUIBackdrop and self.NUIBackdrop.backdropBackground
    if not inner then return end

    -- Some templates ship no state textures at all, so the fill has nothing to recolor yet.
    if not self:GetCheckedTexture() then
        self:SetCheckedTexture(NRSKNUI.ClearTexture)
    end

    local checked = self:GetCheckedTexture()
    if checked then
        checked:ClearAllPoints()
        checked:NCSetPoint('TOPLEFT', inner, 'TOPLEFT', BORDER_WIDTH, -BORDER_WIDTH)
        checked:NCSetPoint('BOTTOMRIGHT', inner, 'BOTTOMRIGHT', -BORDER_WIDTH, BORDER_WIDTH)
    end

    local disabledChecked = self.GetDisabledCheckedTexture and self:GetDisabledCheckedTexture()
    if disabledChecked then
        disabledChecked:SetColorTexture(DISABLED_R, DISABLED_G, DISABLED_B, DISABLED_A)
        disabledChecked:ClearAllPoints()
        disabledChecked:NCSetPoint('TOPLEFT', inner, 'TOPLEFT', BORDER_WIDTH, -BORDER_WIDTH)
        disabledChecked:NCSetPoint('BOTTOMRIGHT', inner, 'BOTTOMRIGHT', -BORDER_WIDTH, BORDER_WIDTH)
    end

    local glyph = self.NUICheckGlyph
    glyph:SetTexture(NRSKNUI.Theme.checkTexture)
    glyph:ClearAllPoints()
    glyph:NCSetPoint('TOPLEFT', inner, 'TOPLEFT', BORDER_WIDTH, -BORDER_WIDTH)
    glyph:NCSetPoint('BOTTOMRIGHT', inner, 'BOTTOMRIGHT', -BORDER_WIDTH, BORDER_WIDTH)
    self:NUIUpdateCheckGlyph()

    self:NUIUpdateSkinColors()
end

function SkinnedCheckMixin:NUIUpdateSkinColors()
    local checked = self:GetCheckedTexture()
    if not checked then return end

    if self.NUILocked then
        checked:SetColorTexture(DISABLED_R, DISABLED_G, DISABLED_B, DISABLED_A)
        return
    end

    local r, g, b = Skinning:GetAccentColor()
    checked:SetColorTexture(r, g, b, CHECK_ALPHA)
end

---Skin a CheckButton: box backdrop with an accent-colored fill and check glyph when checked
---@param check CheckButton
---@param inset number? Shrink the panel inside the button, for boxes that overhang a tighter row
function Skinning:HandleCheckBox(check, inset)
    if not check or check.NUISkinned or not check.GetCheckedTexture then return end
    check.NUISkinned = true

    local backdrop = self:CreatePanelBackdrop(check, nil, nil, true)
    if inset and backdrop then
        backdrop:ClearAllPoints()
        backdrop:NCSetPoint('TOPLEFT', check, 'TOPLEFT', inset, -inset)
        backdrop:NCSetPoint('BOTTOMRIGHT', check, 'BOTTOMRIGHT', -inset, inset)
    end

    ---@cast check CheckButton & SkinnedCheckMixin
    Mixin(check, SkinnedCheckMixin)

    -- Over the accent fill, not instead of it, so the box reads like a Kaji toggle knob. The fill
    -- is a state texture on this same frame, so the glyph needs the top sublevel to clear it.
    check.NUICheckGlyph = check:CreateTexture(nil, 'OVERLAY', nil, GLYPH_SUBLEVEL)
    check:NUIApplyCheckTextures()

    -- The engine shows the checked texture itself, but a second layer has to be told
    hooksecurefunc(check, 'SetChecked', SkinnedCheckMixin.NUIUpdateCheckGlyph)
    -- PostClick, as addons often SetScript OnClick after skinning, which drops a hook there
    check:HookScript('PostClick', SkinnedCheckMixin.NUIUpdateCheckGlyph)
    check:HookScript('OnShow', SkinnedCheckMixin.NUIUpdateCheckGlyph)

    self:RegisterSkinned(check)
end

---Skin a role's check box, in the bottom left corner of its role icon
---@param check CheckButton
---@param icon Region
function Skinning:HandleRoleCheckBox(check, icon)
    if check.NUISkinned then return end

    -- Some templates run the box at scale 0.7, which would land our border on a half pixel
    check:SetScale(1)
    check:NCSetSize(ROLE_CHECK_SIZE, ROLE_CHECK_SIZE)
    check:ClearAllPoints()
    check:NCSetPoint('BOTTOMLEFT', icon, 'BOTTOMLEFT', 0, 0)
    check:SetFrameLevel(check:GetParent():GetFrameLevel() + 2)
    self:HandleCheckBox(check)
end

---Our check mark on a check mark texture that stands without a box
---@param check Texture
---@param size number? Blizzard's marks aren't square, without it the texture keeps its size
---@param color ColorMixin? The accent without one
function Skinning:HandleCheckMark(check, size, color)
    if check.NUISkinned then return end
    check.NUISkinned = true

    check:SetTexture(CHECK_TEXTURE)
    check:SetTexCoord(0, 1, 0, 1)
    check:NCDisablePixelSnap()
    if size then
        check:NCSetSize(size, size)
    end
    if color then
        check:SetVertexColor(color:GetRGB())
        return
    end

    ---@cast check Texture & SkinnedAccentTintMixin
    Mixin(check, AccentTintMixin)
    check:NUIUpdateSkinColors()
    self:RegisterSkinned(check)
end

---@param mark Texture & { NUICheckGlyph: Texture }
local function MirrorCheckMark(mark)
    mark.NUICheckGlyph:SetShown(mark:IsShown())
end

---The check box look on a plain frame that marks its state by showing a check mark texture
---@param box Frame
---@param mark Texture Shown while checked
function Skinning:HandleCheckMarkBox(box, mark)
    if box.NUISkinned then return end
    box.NUISkinned = true

    mark.ncNoStrip = true
    box:NCStripTextures('ClearHide')

    local backdrop = self:CreatePanelBackdrop(box, nil, nil, true)
    if not backdrop then return end

    local inner = backdrop.backdropBackground
    mark:ClearAllPoints()
    mark:NCSetPoint('TOPLEFT', inner, 'TOPLEFT', BORDER_WIDTH, -BORDER_WIDTH)
    mark:NCSetPoint('BOTTOMRIGHT', inner, 'BOTTOMRIGHT', -BORDER_WIDTH, BORDER_WIDTH)
    self:HandleAccentFill(mark, CHECK_ALPHA)

    local glyph = box:CreateTexture(nil, 'OVERLAY', nil, GLYPH_SUBLEVEL)
    glyph:SetTexture(NRSKNUI.Theme.checkTexture)
    glyph:SetAllPoints(mark)
    ---@cast mark Texture & { NUICheckGlyph: Texture }
    mark.NUICheckGlyph = glyph

    hooksecurefunc(mark, 'Show', MirrorCheckMark)
    hooksecurefunc(mark, 'Hide', MirrorCheckMark)
    hooksecurefunc(mark, 'SetShown', MirrorCheckMark)
    MirrorCheckMark(mark)
end

-- Exports --

Skinning.FINISHED_COLOR = FINISHED_COLOR
Skinning.ROW_CHECK_SIZE = ROW_CHECK_SIZE
