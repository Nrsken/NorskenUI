---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local hooksecurefunc = hooksecurefunc
local RunNextFrame = RunNextFrame
local ipairs = ipairs
local _G = _G

local ADDON_NAME = 'TeleportMenu'

local COLUMNS = {
    { name = 'TeleportMeButtonsFrameLeft',  x = 0, y = -3 },
    { name = 'TeleportMeButtonsFrameRight', x = 0, y = -3 },
}

---@param frame Frame
---@param offsetX number
---@param offsetY number
local function OffsetColumn(frame, offsetX, offsetY)
    local point, relativeTo, relativePoint, x, y = frame:GetPoint(1)
    if not point then return end

    if x == frame.NUIOffsetX and y == frame.NUIOffsetY then return end

    x, y = x + offsetX, y + offsetY
    frame:SetPoint(point, relativeTo, relativePoint, x, y)
    frame.NUIOffsetX, frame.NUIOffsetY = x, y
end

---A column child, either a button or a flyout frame holding more buttons
---@class TeleportMenuButton : Frame
---@field icon Texture?

---@param frame Frame
local function SkinButtons(frame)
    for _, child in ipairs({ frame:GetChildren() }) do
        ---@cast child TeleportMenuButton
        local icon = child.icon
        if icon then
            local atlas = icon:GetAtlas()
            if atlas then
                icon:SetAtlas(atlas)
                Skinning:HandleIcon(icon, true, true)
            else
                Skinning:HandleIcon(icon, true)
            end
        else
            SkinButtons(child)
        end
    end
end

local queued = false
local QueueSkin

local function SkinTeleportMenu()
    if not _G.GameMenuFrame:IsShown() then return end

    for _, column in ipairs(COLUMNS) do
        local frame = _G[column.name]
        if frame then
            -- Every rebuild counts its buttons here after resetting their crop and the column's place
            if not frame.NUIHooked then
                frame.NUIHooked = true
                hooksecurefunc(frame, 'IncrementButtons', QueueSkin)
            end

            OffsetColumn(frame, column.x, column.y)
            SkinButtons(frame)
        end
    end
end

local function RunQueuedSkin()
    queued = false
    NRSKNUI:RunWhenSafe(SkinTeleportMenu)
end

---Skin once the rebuild is done, however many buttons it counts
function QueueSkin()
    if queued then return end

    queued = true
    RunNextFrame(RunQueuedSkin)
end

Skinning:RegisterSkin(ADDON_NAME, 'TeleportMenu', function()
    -- The micro menu opens it without ToggleGameMenu
    _G.GameMenuFrame:HookScript('OnShow', QueueSkin)
end)
