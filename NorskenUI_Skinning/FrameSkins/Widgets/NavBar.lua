---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local hooksecurefunc = hooksecurefunc
local ipairs = ipairs

local NAVBAR_GAP = 2

local addButtonHooked = false

-- The home and overflow buttons have the next crumb pulled over their right end
---@param button NUINavButton
local function TrimOverlap(button)
    local overlap = button.xoffset
    if not overlap then return end

    local inset = Skinning.HIGHLIGHT_INSET
    local backdrop = button.NUIBackdrop
    backdrop:NCSetPoint('BOTTOMRIGHT', button, 'BOTTOMRIGHT', overlap, 0)
    button.NUIHighlight:NCSetPoint('BOTTOMRIGHT', button, 'BOTTOMRIGHT', overlap - inset, inset)

    local arrow = button.NUIArrow
    if arrow then
        arrow:ClearAllPoints()
        arrow:NCSetPoint('CENTER', backdrop, 'CENTER', 0, 0)
    end
end

---@param button NUINavButton
---@param first boolean? The home button, which has no crumb on its left
local function SkinCrumb(button, first)
    if button.NUISkinned then return end

    -- The current crumb is disabled, it keeps the resting look
    Skinning:HandleButton(button, nil, nil, nil, true)

    -- Crumbs sit edge to edge, so each one's border covers the one before it
    if not first then
        button.NUIBackdrop:NCSetPoint('TOPLEFT', button, 'TOPLEFT', -1, 0)
    end
    TrimOverlap(button)

    -- Our dropdown arrow, pointing down as Blizzard's does
    local menu = button.MenuArrowButton
    if menu then
        local size = Skinning.DROPDOWN_ARROW_SIZE
        menu:NCStripTextures()
        Skinning:CreateArrowTexture(menu, 'down', size, size, nil, nil, nil, nil, nil, true)
    end
end

---Put a window's breadcrumb bar under its header bar, past our portrait tab
---@param navBar Frame
---@param header Frame & { NUITab: Frame }
function Skinning:PlaceNavBar(navBar, header)
    navBar:NCSetPoint('TOPLEFT', header.NUITab, 'TOPRIGHT', NAVBAR_GAP, -(header:GetHeight() + NAVBAR_GAP))
end

---@param navBar NUINavBar
local function SkinNewCrumb(navBar)
    if not navBar.NUISkinned then return end

    SkinCrumb(navBar.navList[#navBar.navList])
end

---Skin a NavBarTemplate breadcrumb bar, crumbs it adds later included
---@param navBar NUINavBar?
function Skinning:HandleNavBar(navBar)
    if not navBar or navBar.NUISkinned then return end
    navBar.NUISkinned = true

    navBar:NCStripTextures()
    if navBar.overlay then
        navBar.overlay:NCStripTextures()
    end

    -- The home button is the first in the list
    for index, button in ipairs(navBar.navList) do
        SkinCrumb(button, index == 1)
    end
    self:HandleNextPrevButton(navBar.overflow, 'left')
    TrimOverlap(navBar.overflow)

    -- One hook for every bar, it skips the bars no skin has handled
    if not addButtonHooked then
        addButtonHooked = true
        hooksecurefunc('NavBar_AddButton', SkinNewCrumb)
    end
end
