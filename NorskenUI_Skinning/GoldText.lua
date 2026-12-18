---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class BlizzardMessagesModule
local BlizzardMessages = NRSKNUI:GetModule('BlizzardMessages')

local hooksecurefunc = hooksecurefunc
local issecretvalue = issecretvalue
local getmetatable = getmetatable
local setmetatable = setmetatable
local gmatch = string.gmatch
local GetFonts = GetFonts
local UIParent = UIParent
local gsub = string.gsub
local wipe = table.wipe
local ipairs = ipairs
local abs = math.abs
local pairs = pairs
local _G = _G

local IsAddOnLoaded = C_AddOns.IsAddOnLoaded
local After = C_Timer.After

local BRONZE_MATERIAL_TITLETEXT_COLOR = BRONZE_MATERIAL_TITLETEXT_COLOR
local MARBLE_MATERIAL_TITLETEXT_COLOR = MARBLE_MATERIAL_TITLETEXT_COLOR
local SILVER_MATERIAL_TITLETEXT_COLOR = SILVER_MATERIAL_TITLETEXT_COLOR
local EVENT_SCHEDULER_LOCATION_COLOR = EVENT_SCHEDULER_LOCATION_COLOR
local NORMAL_FONT_COLOR = NORMAL_FONT_COLOR

-- Blizzard writes its gold both as NORMAL_FONT_COLOR and as 1, 0.82, 0
local GOLD_TOLERANCE = 0.01

-- Event locations and panel titles have darker golds of their own
local GOLDS = {
    { NORMAL_FONT_COLOR:GetRGB() },
    { EVENT_SCHEDULER_LOCATION_COLOR:GetRGB() },
    { BRONZE_MATERIAL_TITLETEXT_COLOR:GetRGB() },
    { MARBLE_MATERIAL_TITLETEXT_COLOR:GetRGB() },
    { SILVER_MATERIAL_TITLETEXT_COLOR:GetRGB() },
}

-- Blizzard writes gold into a text both as NORMAL_FONT_COLOR's hex and by its name
local GOLD_ESCAPES = { '|c[fF][fF][fF][fF][dD][12]00', '|cnNORMAL_FONT_COLOR:' }

local events = NRSKNUI:EmbedEvents({})

local active = false
local hooked = false
local recoloring = false
local claimQueued = false
local colorEscape = ''
local colorR, colorG, colorB = 0, 0, 0

-- What we recolored and the gold each had, for a color change or turning off
local fonts = {} ---@type table<Font, number[]>
local painted = setmetatable({}, { __mode = 'k' }) ---@type table<FontString, number[]>
-- The text Blizzard last gave each string with gold written in
local escaped = setmetatable({}, { __mode = 'k' }) ---@type table<FontString|Button, string>

---@return number[]?
local function MatchGold(r, g, b)
    -- Any addon may color from a secret, which can't be compared
    if issecretvalue(r) then return end
    for i = 1, #GOLDS do
        local gold = GOLDS[i]
        if abs(r - gold[1]) < GOLD_TOLERANCE then
            if issecretvalue(g) or issecretvalue(b) then return end
            if abs(g - gold[2]) < GOLD_TOLERANCE and abs(b - gold[3]) < GOLD_TOLERANCE then
                return gold
            end
        end
    end
end

---@param text string
---@return string text
---@return number count
local function RecolorEscapes(text)
    local count = 0
    for i = 1, #GOLD_ESCAPES do
        local found
        text, found = gsub(text, GOLD_ESCAPES[i], colorEscape)
        count = count + found
    end
    return text, count
end

local function Paint(r, g, b)
    recoloring = true
    for font in pairs(fonts) do
        local _, _, _, a = font:GetTextColor()
        font:SetTextColor(r, g, b, a)
    end
    for fs in pairs(painted) do
        local _, _, _, a = fs:GetTextColor()
        fs:SetTextColor(r, g, b, a)
    end
    for fs, text in pairs(escaped) do
        fs:SetText((RecolorEscapes(text)))
    end
    recoloring = false
end

-- Runs with the hook already off, so nothing here comes back through it
local function Restore()
    for font, gold in pairs(fonts) do
        local _, _, _, a = font:GetTextColor()
        font:SetTextColor(gold[1], gold[2], gold[3], a)
    end
    for fs, gold in pairs(painted) do
        local _, _, _, a = fs:GetTextColor()
        fs:SetTextColor(gold[1], gold[2], gold[3], a)
    end
    for fs, text in pairs(escaped) do
        fs:SetText(text)
    end
    wipe(fonts)
    wipe(painted)
    wipe(escaped)
end

-- Hook --

---@param fs FontString
local function OnSetTextColor(fs, r, g, b, a)
    if not active or recoloring then return end
    local gold = MatchGold(r, g, b)
    if gold then
        recoloring = true
        fs:SetTextColor(colorR, colorG, colorB, a)
        recoloring = false
    end
    painted[fs] = gold
end

---Color text that has a color setting of its own, which Gold Text then leaves alone
---@param fs FontString
---@param r number
---@param g number
---@param b number
function BlizzardMessages:SetOwnTextColor(fs, r, g, b)
    recoloring = true
    fs:SetTextColor(r, g, b)
    recoloring = false
    painted[fs] = nil
end

-- Font objects --

local function ClaimFonts()
    for _, name in ipairs(GetFonts()) do
        local font = _G[name] ---@type Font
        if not fonts[font] then
            local r, g, b, a = font:GetTextColor()
            local gold = MatchGold(r, g, b)
            if gold then
                fonts[font] = gold
                font:SetTextColor(colorR, colorG, colorB, a)
            end
        end
    end
end

local function ClaimQueued()
    claimQueued = false
    if active then
        ClaimFonts()
    end
end

-- XML strings --

-- Gold set in their XML, which neither the hook nor a font object sees
local XML_GOLD = {
    Blizzard_Collections = {
        'WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.Name',
        'WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LongName',
    },
    Blizzard_GroupFinder = {
        'LFGListFrame.CategorySelection.Label',
        'LFGListFrame.NothingAvailable.Label',
        'LFGListFrame.SearchPanel.CategoryName',
        'LFGListFrame.ApplicationViewer.EntryName',
        'LFGListFrame.EntryCreation.Label',
    },
    Blizzard_UIPanels_Game = {
        'QuestMapFrame.QuestSessionManagement.HelpText',
    },
    Blizzard_WeeklyRewards = {
        'WeeklyRewardsFrame.RaidFrame.Name',
        'WeeklyRewardsFrame.MythicFrame.Name',
        'WeeklyRewardsFrame.PVPFrame.Name',
        'WeeklyRewardsFrame.WorldFrame.Name',
        'WeeklyRewardsFrame.ConcessionsFrame.HeaderText',
    },
}

-- Nil once Blizzard renames or drops one, which only leaves that string gold
---@param path string
---@return FontString?
local function FindString(path)
    local object = _G
    for key in gmatch(path, '[^.]+') do
        object = object[key]
        if not object then return end
    end
    return object
end

---Recolor a string whose gold came from its XML, which no SetTextColor call reports
---@param fs FontString
function BlizzardMessages:ClaimGoldString(fs)
    if not active or painted[fs] then return end
    local r, g, b, a = fs:GetTextColor()
    local gold = MatchGold(r, g, b)
    if not gold then return end

    recoloring = true
    fs:SetTextColor(colorR, colorG, colorB, a)
    recoloring = false
    painted[fs] = gold
end

---@param addonName string
local function ClaimXMLStrings(addonName)
    local paths = XML_GOLD[addonName]
    if not paths then return end

    for _, path in ipairs(paths) do
        local fs = FindString(path)
        if fs then
            BlizzardMessages:ClaimGoldString(fs)
        end
    end
end

-- Text escapes --

-- Strings handed text with gold written in, which no color call reaches
local ESCAPE_GOLD = {
    Blizzard_Collections = {
        'MountJournal.MountDisplay.InfoButton.Source',
    },
    Blizzard_UIPanels_Game = {
        'QuestMapFrame.QuestsFrame.CampaignOverview.Header.Progress',
        'QuestScrollFrame.Contents.StoryHeader.Progress',
    },
}

local escapeHooked = {} ---@type table<FontString|Button, true>

---@param fs FontString|Button
---@param text string?
local function OnSetText(fs, text)
    if not active or recoloring or not text then return end
    local recolored, count = RecolorEscapes(text)
    if count == 0 then
        escaped[fs] = nil
        return
    end

    escaped[fs] = text
    recoloring = true
    fs:SetText(recolored)
    recoloring = false
end

-- It's handed a format, so the text is read back once it's set
---@param fs FontString|Button
local function OnSetFormattedText(fs)
    OnSetText(fs, fs:GetText())
end

---Recolor gold written into a string's text, now and whenever Blizzard sets it again
---@param fs FontString|Button A button when Blizzard sets the text through it
function BlizzardMessages:ClaimGoldEscapes(fs)
    if not active or escaped[fs] then return end
    if not escapeHooked[fs] then
        escapeHooked[fs] = true
        hooksecurefunc(fs, 'SetText', OnSetText)
        hooksecurefunc(fs, 'SetFormattedText', OnSetFormattedText)
    end
    OnSetText(fs, fs:GetText())
end

---@param addonName string
local function ClaimEscapeStrings(addonName)
    local paths = ESCAPE_GOLD[addonName]
    if not paths then return end

    for _, path in ipairs(paths) do
        local fs = FindString(path)
        if fs then
            BlizzardMessages:ClaimGoldEscapes(fs)
        end
    end
end

-- Events --

-- Addons load in bursts, so one font pass a frame covers them all
local function OnAddonLoaded(_, addonName)
    ClaimXMLStrings(addonName)
    ClaimEscapeStrings(addonName)
    if claimQueued then return end
    claimQueued = true
    After(0, ClaimQueued)
end

local function OnThemeChanged()
    if BlizzardMessages.db.GoldText.ColorMode ~= 'theme' then return end
    BlizzardMessages:ApplyGoldText()
end

-- Apply --

function BlizzardMessages:ApplyGoldText()
    local db = self.db
    local settings = db.GoldText
    if NRSKNUI:ShouldNotLoadModule() or not (db.Enabled and settings.Enabled) then
        if not active then return end
        active = false
        events:UnregisterAllEvents()
        NRSKNUI.GUI.UnregisterCallback(events, 'ThemeChanged')
        Restore()
        return
    end

    local r, g, b = NRSKNUI:GetAccentColor(settings.ColorMode, settings.CustomColor)
    if active and r == colorR and g == colorG and b == colorB then return end
    colorR, colorG, colorB = r, g, b
    colorEscape = '|cff' .. NRSKNUI:RGBAToHex(r, g, b)
    if active then
        Paint(r, g, b)
        return
    end

    active = true
    if not hooked then
        hooked = true
        -- Every font string shares one method table, so this reaches all of them
        -- A hook can't come off, so turning off only leaves it idle until a reload
        hooksecurefunc(getmetatable(UIParent:CreateFontString()).__index, 'SetTextColor', OnSetTextColor)
    end
    events:RegisterEvent('ADDON_LOADED', OnAddonLoaded)
    NRSKNUI.GUI.RegisterCallback(events, 'ThemeChanged', OnThemeChanged)
    ClaimFonts()
    for addonName in pairs(XML_GOLD) do
        if IsAddOnLoaded(addonName) then
            ClaimXMLStrings(addonName)
        end
    end
    for addonName in pairs(ESCAPE_GOLD) do
        if IsAddOnLoaded(addonName) then
            ClaimEscapeStrings(addonName)
        end
    end
end
