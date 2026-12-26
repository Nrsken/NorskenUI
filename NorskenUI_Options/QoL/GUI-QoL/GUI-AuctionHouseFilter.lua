---@class NorskenUI
local NRSKNUI = _G.NorskenUI
if not C_AddOns.IsAddOnLoaded('NorskenUI_QoL') then return end
local L = NRSKNUI.Libs.AL
local GUI = NRSKNUI.GUI

local IsAddOnLoaded = C_AddOns.IsAddOnLoaded

local function BuildTab(page, db)
    local auctionatorLoaded = IsAddOnLoaded('Auctionator')
    page:SetCondition('auctionator', function() return auctionatorLoaded end)
    page:SetEnabled(function() return db.Enabled end)

    -- Card 1: Blizzard Auction House
    page:Card(L['Blizzard Auction House'], 'all'):SettingRows(db.AuctionHouse, {
        {
            key = 'CurrentExpansion',
            label = L['Current Expansion Only'],
        },
        {
            key = 'FocusSearchBar',
            label = L['Auto Focus Search Bar'],
        },
    })

    -- Card 2: Crafting Orders
    page:Card(L['Crafting Orders'], 'all'):SettingRows(db.CraftOrders, {
        {
            key = 'CurrentExpansion',
            label = L['Current Expansion Only'],
        },
        {
            key = 'FocusSearchBar',
            label = L['Auto Focus Search Bar'],
        },
    })

    -- Card 3: Auctionator
    local addonName = L['Auctionator, ']
    local loadedText = L['|cff00FF00Loaded|r']
    local notLoadedText = L['|cffFF0000Not Loaded|r']
    local title = auctionatorLoaded and addonName .. loadedText or addonName .. notLoadedText

    page:Card(title, 'all'):SettingRows(db.Auctionator, {
        {
            key = 'FocusSearchBar',
            label = L['Auto Focus Search Bar'],
            conditions = { 'auctionator' },
        },
    })
end

GUI:RegisterPage('auctionHouseFilter', {
    mode = 'clean',
    search = {},
    build = function(page)
        local db = NRSKNUI.AuctionHouseFilter.db
        if not db then return end

        BuildTab(page, db)
    end,
})
