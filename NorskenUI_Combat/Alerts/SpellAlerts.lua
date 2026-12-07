---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class SpellAlertModule
local SpellAlert = NRSKNUI:GetModule('SpellAlert')
function SpellAlert:UpdateDB() self.db = self.namespace.profile end

local LS = NRSKNUI.Libs.LS

local tonumber = tonumber
local select = select
local ipairs = ipairs
local _G = _G

local GetSpecializationInfo = C_SpecializationInfo.GetSpecializationInfo
local GetSpecialization = C_SpecializationInfo.GetSpecialization
local GetCVarInfo = C_CVar.GetCVarInfo
local GetCVar = C_CVar.GetCVar
local SetCVar = C_CVar.SetCVar

local OVERRIDDEN_CVARS = {
    'displaySpellActivationOverlays',
    'spellActivationOverlayOpacity',
}

---The active specialization, or nothing while the player has none. The name and icon are what the
---config shows so the scope the sliders write to is named rather than implied.
---@return integer? specID
---@return string? name
---@return number|string? icon
function SpellAlert:GetSpecInfo()
    local index = GetSpecialization()
    if not index or index <= 0 then return nil end

    local specID, name, _, icon = GetSpecializationInfo(index)
    return specID, name, icon
end

---@param specID integer?
function SpellAlert:EnsureSpecEntry(specID)
    if not specID then return end

    if not self.db.Specs[specID] then
        self.db.Specs[specID] = {
            Scale = self.db.Global.Scale,
            Alpha = self.db.Global.Alpha,
        }
    end
end

function SpellAlert:GetCurrentSettings()
    if self.db.UseGlobal then return self.db.Global end

    local specID = self:GetSpecInfo()
    self:EnsureSpecEntry(specID)

    return specID and self.db.Specs[specID] or self.db.Global
end

-- Kept where the game keeps it, the on/off is per character and the opacity account wide
---@param cvar string
---@return table<string, string?>
local function SnapshotOf(cvar)
    local perCharacter = select(4, GetCVarInfo(cvar))
    return perCharacter and NRSKNUI.db.char.SpellAlertCVars or NRSKNUI.db.global.SpellAlertCVars
end

---Remembers the player's own CVars before the first override
---@param settings NRSKNUI.DBProfile.Miscellaneous.SpellAlert.Global
function SpellAlert:CaptureCVars(settings)
    for _, cvar in ipairs(OVERRIDDEN_CVARS) do
        local saved = SnapshotOf(cvar)
        if saved[cvar] == nil then
            saved[cvar] = GetCVar(cvar)

            -- Adopt the running opacity, so turning the module on changes nothing by itself
            if cvar == 'spellActivationOverlayOpacity' and settings.Alpha == 1 then
                settings.Alpha = tonumber(saved[cvar]) or 1
            end
        end
    end
end

function SpellAlert:RestoreCVars()
    for _, cvar in ipairs(OVERRIDDEN_CVARS) do
        local saved = SnapshotOf(cvar)
        if saved[cvar] then
            SetCVar(cvar, saved[cvar])
            saved[cvar] = nil
        end
    end
end

function SpellAlert:ApplySettings()
    if not self:IsEnabled() then return end

    local frame = _G.SpellActivationOverlayFrame
    if not frame then return end

    local settings = self:GetCurrentSettings()
    if not settings then return end

    self:CaptureCVars(settings)

    -- A write fires CVAR_UPDATE for every listener, so only write what differs
    for _, cvar in ipairs(OVERRIDDEN_CVARS) do
        if tonumber(GetCVar(cvar)) ~= 1 then
            SetCVar(cvar, 1)
        end
    end

    frame:SetScale(settings.Scale)
    frame:SetAlpha(settings.Alpha)
end

function SpellAlert:OnEnable()
    self:ApplySettings()

    LS.RegisterPlayerSpecChange(self, function() self:ApplySettings() end)
    self:RegisterMessage('NRSKNUI_WORLD_READY', 'ApplySettings')
end

function SpellAlert:OnDisable()
    LS.UnregisterPlayerSpecChange(self)

    local frame = _G.SpellActivationOverlayFrame
    if frame then
        frame:SetScale(1.0)
        frame:SetAlpha(1.0)
    end

    self:RestoreCVars()
end

SpellAlert:RegisterMessage('NRSKNUI_WORLD_READY', function()
    if SpellAlert:IsEnabled() then return end

    SpellAlert:RestoreCVars()
end)
