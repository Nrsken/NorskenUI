---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SkinningModule
local Skinning = NRSKNUI:GetModule('Skinning')

local BigWigsLoader = BigWigsLoader

local ADDON_NAME = 'BigWigs'

---@param frame Frame
---@param name string 'QueueTimer', 'AltPower' or 'Proximity'
local function OnFrameCreated(_, frame, name)
    if name ~= 'QueueTimer' then return end

    ---@cast frame StatusBar
    Skinning:HandleStatusBar(frame)
end

Skinning:RegisterSkin(ADDON_NAME, 'BigWigsQueueTimer', function()
    -- BigWigs builds the bar at load but only announces it on the first queue pop
    BigWigsLoader.RegisterMessage({}, 'BigWigs_FrameCreated', OnFrameCreated)
end)
