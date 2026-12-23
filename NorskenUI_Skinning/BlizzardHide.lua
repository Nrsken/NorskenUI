---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class BlizzardHideModule
local BlizzardHide = NRSKNUI:GetModule('BlizzardHide')
local Apply = NRSKNUI.Enum.Apply

local tconcat = table.concat
local ipairs = ipairs
local _G = _G

local BOSS_BANNER_EVENTS = { 'ENCOUNTER_LOOT_RECEIVED', 'BOSS_KILL' }

-- The bag bar's own rolesets, kept from its first hide until it's shown again
---@type string[]?
local bagRolesets

function BlizzardHide:UpdateDB()
    self.db = NRSKNUI.Skinning.namespace.profile.BlizzardHide
end

---@param key 'HideBags'|'HideTalkingHead'|'HideBossBanner'
---@return boolean
local function IsHidden(key)
    return BlizzardHide:IsEnabled() and BlizzardHide.db.Enabled and BlizzardHide.db[key]
end

-- alwaysBlocked is engine-side, so no UI mode shows the bar again
---@param hidden boolean
local function ApplyBags(hidden)
    local bags = _G.BagsBar

    if hidden then
        if bagRolesets then return end
        bagRolesets = bags:GetRolesetNames()
        NRSKNUI:RunWhenSafe(function() bags:SetRolesets('alwaysBlocked') end)
        return
    end

    local saved = bagRolesets
    if not saved then return end
    bagRolesets = nil

    local names = saved[1] ~= 'roleless' and tconcat(saved, ',') or nil
    NRSKNUI:RunWhenSafe(function() bags:SetRolesets(names) end)
end

-- CloseImmediately over Hide, it also stops the voice-over and clears isPlaying
---@param frame TalkingHeadFrame
local function CloseTalkingHead(frame)
    if IsHidden('HideTalkingHead') then
        frame:CloseImmediately()
    end
end

---@param hidden boolean
local function ApplyBossBanner(hidden)
    local banner = _G.BossBanner
    for _, event in ipairs(BOSS_BANNER_EVENTS) do
        if hidden then
            banner:UnregisterEvent(event)
        else
            banner:RegisterEvent(event)
        end
    end
end

-- Every setting here is what shows, so every part runs them all
---@param part NorskenCore.Apply
function BlizzardHide:ApplySettings(part)
    if NRSKNUI:ShouldNotLoadModule() then return end -- ElvUI owns these, don't fight it

    ApplyBags(IsHidden('HideBags'))
    ApplyBossBanner(IsHidden('HideBossBanner'))

    if IsHidden('HideTalkingHead') and not self:IsHooked(_G.TalkingHeadFrame, 'PlayCurrent') then
        self:SecureHook(_G.TalkingHeadFrame, 'PlayCurrent', CloseTalkingHead)
    end
end

function BlizzardHide:OnEnable()
    self:ApplySettings(Apply.All)
end

-- IsEnabled already reads false, so everything shows again
function BlizzardHide:OnDisable()
    self:ApplySettings(Apply.All)
end
