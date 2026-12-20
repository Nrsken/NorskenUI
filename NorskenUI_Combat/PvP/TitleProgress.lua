---@class NorskenUI
local NRSKNUI = _G.NorskenUI
---@class TitleProgressModule
local TitleProgress = NRSKNUI:GetModule('TitleProgress')
function TitleProgress:UpdateDB() self.db = self.namespace.profile end

local GetAchievementCriteriaInfo = GetAchievementCriteriaInfo
local GetAchievementNumCriteria = GetAchievementNumCriteria
local GetCurrentArenaSeason = GetCurrentArenaSeason
local GetPersonalRatedInfo = GetPersonalRatedInfo
local hooksecurefunc = hooksecurefunc
local pairs = pairs

local ContinueOnAddOnLoaded = EventUtil.ContinueOnAddOnLoaded

local CONQUEST_BRACKET_INDEXES = CONQUEST_BRACKET_INDEXES

-- Below Elite no win counts toward a title
local ELITE_RATING = 2300

-- A new season's achievements go here when it starts, until then the texts stay hidden
local SEASON_TITLES = {
    -- Midnight Season 2
    [42] = {
        Gladiator = 62930,
        Legend = 62932,
        Strategist = 62950
    },
}

local TITLE_ROWS = {
    Gladiator = 'Arena3v3',
    Legend = 'RatedSoloShuffle',
    Strategist = 'RatedBGBlitz',
}

local brackets = {} ---@type table<string, number>
local texts ---@type table<string, FontString>?

local function Update()
    if not texts then return end

    local titles = SEASON_TITLES[GetCurrentArenaSeason()]
    local db = TitleProgress.db
    for title, text in pairs(texts) do
        local achievementID = titles and db[title] and TitleProgress:IsEnabled() and titles[title]
        -- The game can have no criteria for it yet, when asking for one errors
        if achievementID and GetAchievementNumCriteria(achievementID) > 0 then
            -- The only criterion counts wins at Elite rating
            local _, _, completed, quantity, reqQuantity = GetAchievementCriteriaInfo(achievementID, 1)
            local color = db.ProgressingColor
            if completed then
                color = db.CompletedColor
            elseif GetPersonalRatedInfo(brackets[title]) < ELITE_RATING then
                color = db.CannotProgressColor
            end
            text:SetFormattedText('(%d/%d)', quantity, reqQuantity)
            text:SetTextColor(color[1], color[2], color[3], color[4])
            text:Show()
        else
            text:Hide()
        end
    end
end

---@param _ NorskenCore.Apply
function TitleProgress:ApplySettings(_)
    Update()
end

function TitleProgress:OnEnable()
    ContinueOnAddOnLoaded('Blizzard_PVPUI', function()
        if not self:IsEnabled() then return end

        if not texts then
            texts = {}
            for title, row in pairs(TITLE_ROWS) do
                local button = ConquestFrame[row]
                local text = button:CreateFontString(nil, 'OVERLAY')
                text:SetFontStyle(nil, 12, 'OUTLINE')
                text:NCSetPoint('RIGHT', button.Tier, 'LEFT', -4, 0)
                texts[title] = text
                brackets[title] = CONQUEST_BRACKET_INDEXES[button:GetID()]
            end
            hooksecurefunc('ConquestFrame_Update', Update)
        end
        Update()
    end)
end

function TitleProgress:OnDisable()
    Update()
end
