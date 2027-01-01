---@meta

-- Written by Tools/generate_db_annotations.py, rerun it after a defaults change

-- BEGIN GENERATED DB TYPES --
---@class NRSKNUI.DBGlobal
---@field [string] any
---@field CDMLayoutCache NRSKNUI.DBGlobal.CDMLayoutCache
---@field CombatLogStarted boolean
---@field FontsUpgraded NRSKNUI.DBGlobal.FontsUpgraded
---@field GUIState NRSKNUI.DBGlobal.GUIState
---@field GlobalProfile string
---@field MountMacro table<string, number?>
---@field NamespacePaths table<string, string>
---@field SidebarCollapsed NRSKNUI.DBGlobal.SidebarCollapsed
---@field SpellAlertCVars table<string, string?>
---@field UseGlobalProfile boolean
---@field XPTable NRSKNUI.DBGlobal.XPTable

---@class NRSKNUI.DBGlobal.CDMLayoutCache
---@field [string] any

---@class NRSKNUI.DBGlobal.FontsUpgraded
---@field [string] any

---@class NRSKNUI.DBGlobal.GUIState
---@field [string] any
---@field frame NRSKNUI.DBGlobal.GUIState.frame
---@field sidebarExpanded nil

---@class NRSKNUI.DBGlobal.GUIState.frame
---@field [string] any
---@field height nil
---@field point nil
---@field relativePoint nil
---@field width nil
---@field xOffset nil
---@field yOffset nil

---@class NRSKNUI.DBGlobal.SidebarCollapsed
---@field [string] any

---@class NRSKNUI.DBGlobal.XPTable
---@field [string] any

---@class NRSKNUI.DBProfile
---@field [string] any
---@field AuraIndicatorGroups NRSKNUI.DBProfile.AuraIndicatorGroups
---@field AuraIndicators NRSKNUI.DBProfile.AuraIndicators
---@field Auras NRSKNUI.DBProfile.Auras
---@field BattleRes NRSKNUI.DBProfile.BattleRes
---@field BigWigsTimers NRSKNUI.DBProfile.BigWigsTimers
---@field BlizzardRM NRSKNUI.DBProfile.BlizzardRM
---@field CharacterPanel NRSKNUI.DBProfile.CharacterPanel
---@field CombatCross NRSKNUI.DBProfile.CombatCross
---@field CombatTimer NRSKNUI.DBProfile.CombatTimer
---@field DungeonCasts NRSKNUI.DBProfile.DungeonCasts
---@field FriendlyClassIcons NRSKNUI.DBProfile.FriendlyClassIcons
---@field HealerCCSound NRSKNUI.DBProfile.HealerCCSound
---@field HealerMana NRSKNUI.DBProfile.HealerMana
---@field InstanceReset NRSKNUI.DBProfile.InstanceReset
---@field Macros NRSKNUI.DBProfile.Macros
---@field Minimap NRSKNUI.DBProfile.Minimap
---@field Miscellaneous NRSKNUI.DBProfile.Miscellaneous
---@field MissingBuffs NRSKNUI.DBProfile.MissingBuffs
---@field MissingItems NRSKNUI.DBProfile.MissingItems
---@field MountMacro NRSKNUI.DBProfile.MountMacro
---@field QueueTimer NRSKNUI.DBProfile.QueueTimer
---@field RangeChecker NRSKNUI.DBProfile.RangeChecker
---@field RerollKeystone NRSKNUI.DBProfile.RerollKeystone
---@field Skinning NRSKNUI.DBProfile.Skinning
---@field Theme KajiThemeStore
---@field TitleProgress NRSKNUI.DBProfile.TitleProgress
---@field UIScale NRSKNUI.DBProfile.UIScale
---@field UnitFrames NRSKNUI.DBProfile.UnitFrames
---@field UseElvUI NRSKNUI.DBProfile.UseElvUI
---@field UseOtherUF NRSKNUI.DBProfile.UseOtherUF
---@field globalMedia NRSKNUI.DBProfile.globalMedia

---@class NRSKNUI.DBProfile.AuraIndicatorGroups
---@field [string] any

---@class NRSKNUI.DBProfile.AuraIndicators
---@field [string] any

---@class NRSKNUI.DBProfile.Auras
---@field [string] any
---@field Buffs NRSKNUI.DBProfile.Auras.Buffs
---@field Debuffs NRSKNUI.DBProfile.Auras.Debuffs
---@field Enabled boolean

---@class NRSKNUI.DBProfile.Auras.Buffs
---@field [string] any
---@field Layout NRSKNUI.DBProfile.Auras.Buffs.Layout
---@field Position NorskenCore.Position
---@field Style NRSKNUI.DBProfile.Auras.Buffs.Style
---@field Trigger NRSKNUI.DBProfile.Auras.Buffs.Trigger
---@field anchorFrameType string
---@field groupLineSpacing number
---@field groupSpacing number
---@field maxFrameCount number
---@field previewLimit number
---@field showWeaponEnchants boolean
---@field sortDirection string
---@field sortMethod string

---@class NRSKNUI.DBProfile.Auras.Buffs.Layout
---@field [string] any
---@field Align string
---@field GridType string
---@field GridWidth number
---@field Grow string
---@field RowSpacing number
---@field Spacing number

---@class NRSKNUI.DBProfile.Auras.Buffs.Style
---@field [string] any
---@field DispelIcon boolean
---@field DispelIconSize number
---@field DrawSwipe boolean
---@field Height number
---@field Reverse boolean
---@field Tooltip boolean
---@field TooltipHideInCombat boolean
---@field Width number

---@class NRSKNUI.DBProfile.Auras.Buffs.Trigger
---@field [string] any
---@field Base string
---@field Type string
---@field branches table

---@class NRSKNUI.DBProfile.Auras.Debuffs
---@field [string] any
---@field Layout NRSKNUI.DBProfile.Auras.Debuffs.Layout
---@field Position NorskenCore.Position
---@field Style NRSKNUI.DBProfile.Auras.Debuffs.Style
---@field Trigger NRSKNUI.DBProfile.Auras.Debuffs.Trigger
---@field anchorFrameType string
---@field maxFrameCount number
---@field previewLimit number
---@field sortDirection string
---@field sortMethod string

---@class NRSKNUI.DBProfile.Auras.Debuffs.Layout
---@field [string] any
---@field Align string
---@field GridType string
---@field GridWidth number
---@field Grow string
---@field RowSpacing number
---@field Spacing number

---@class NRSKNUI.DBProfile.Auras.Debuffs.Style
---@field [string] any
---@field DispelIcon boolean
---@field DispelIconSize number
---@field DrawSwipe boolean
---@field Height number
---@field Reverse boolean
---@field Tooltip boolean
---@field TooltipHideInCombat boolean
---@field Width number

---@class NRSKNUI.DBProfile.Auras.Debuffs.Trigger
---@field [string] any
---@field Base string
---@field Type string
---@field branches table

---@class NRSKNUI.DBProfile.BattleRes
---@field [string] any
---@field BackdropEnabled boolean
---@field BackdropHeight number
---@field BackdropWidth number
---@field BackgroundColor table
---@field BorderColor table
---@field ColorChargeAvailable table
---@field ColorChargeUnavailable table
---@field ColorFormat table
---@field ColorSeparator table
---@field ColorTimer table
---@field Enabled boolean
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.BattleRes.FontShadow
---@field FontSize number
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Separator string
---@field Strata string
---@field TextCharge string
---@field TextFormat string
---@field TextSeparator string
---@field TextTimer string
---@field TimeFormat string
---@field UseGlobalBackdrop boolean
---@field UseGlobalBorder boolean
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.BattleRes.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.BigWigsTimers
---@field [string] any
---@field Bars NRSKNUI.DBProfile.BigWigsTimers.Bars
---@field Enabled boolean
---@field Instances NRSKNUI.DBProfile.BigWigsTimers.Instances
---@field Texts NRSKNUI.DBProfile.BigWigsTimers.Texts
---@field TriggerDefaults NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults

---@class NRSKNUI.DBProfile.BigWigsTimers.Bars
---@field [string] any
---@field BackdropColor table
---@field BorderColor table
---@field Config NorskenCore.DynamicGroupConfig
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.BigWigsTimers.Bars.FontShadow
---@field FontSize number
---@field Height number
---@field Icon NRSKNUI.DBProfile.BigWigsTimers.Bars.Icon
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field StatusBarTexture string
---@field Strata string
---@field UseGlobalBackdrop boolean
---@field UseGlobalBar boolean
---@field UseGlobalBorder boolean
---@field Width number
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.BigWigsTimers.Bars.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.BigWigsTimers.Bars.Icon
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.BigWigsTimers.Instances
---@field [string] any

---@class NRSKNUI.DBProfile.BigWigsTimers.Texts
---@field [string] any
---@field Config NorskenCore.DynamicGroupConfig
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.BigWigsTimers.Texts.FontShadow
---@field FontSize number
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Strata string
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.BigWigsTimers.Texts.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults
---@field [string] any
---@field ActionOnHideChannel string
---@field ActionOnHideSound string
---@field ActionOnShowChannel string
---@field ActionOnShowSound string
---@field BarColor table
---@field BossId number
---@field Count string
---@field DecimalThreshold number
---@field DisplayType string
---@field Duration number
---@field Enabled boolean
---@field LeftText string
---@field LoadConditions NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions
---@field Message string
---@field MessageOperator string
---@field Name string
---@field Offset number
---@field Remaining number
---@field RemainingOperator string
---@field RightText string
---@field ShowCasts string
---@field ShowDecimals boolean
---@field SpellId string
---@field Text string
---@field TextColor table
---@field TriggerType string
---@field UseBigWigsColors boolean
---@field UseRemaining boolean

---@class NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions
---@field [string] any
---@field Group NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions.Group
---@field Instance NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions.Instance
---@field Position NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions.Position
---@field Role NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions.Role

---@class NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions.Group
---@field [string] any
---@field Types NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions.Group.Types

---@class NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions.Group.Types
---@field [string] any

---@class NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions.Instance
---@field [string] any
---@field Types NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions.Instance.Types

---@class NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions.Instance.Types
---@field [string] any

---@class NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions.Position
---@field [string] any
---@field Types NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions.Position.Types

---@class NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions.Position.Types
---@field [string] any

---@class NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions.Role
---@field [string] any
---@field Types NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions.Role.Types

---@class NRSKNUI.DBProfile.BigWigsTimers.TriggerDefaults.LoadConditions.Role.Types
---@field [string] any

---@class NRSKNUI.DBProfile.BlizzardRM
---@field [string] any
---@field Alpha number
---@field Enabled boolean
---@field FadeInDuration number
---@field FadeOnMouseOut boolean
---@field FadeOutDuration number
---@field Position NRSKNUI.DBProfile.BlizzardRM.Position
---@field Strata string

---@class NRSKNUI.DBProfile.BlizzardRM.Position
---@field [string] any
---@field YOffset number

---@class NRSKNUI.DBProfile.CharacterPanel
---@field [string] any
---@field CategoryColor table
---@field CategoryColorMode string
---@field CategoryFontSize number
---@field DecimalItemLevel boolean
---@field Enabled boolean
---@field Enchants NRSKNUI.DBProfile.CharacterPanel.Enchants
---@field FactionTag boolean
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.CharacterPanel.FontShadow
---@field IlvlValueSize number
---@field LevelTextSize number
---@field NameTextSize number
---@field ShowRaceText boolean
---@field Sockets NRSKNUI.DBProfile.CharacterPanel.Sockets
---@field StatsFontSize number
---@field TrackIndicators NRSKNUI.DBProfile.CharacterPanel.TrackIndicators

---@class NRSKNUI.DBProfile.CharacterPanel.Enchants
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.CharacterPanel.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.CharacterPanel.Sockets
---@field [string] any
---@field ButtonSize number
---@field ButtonSpacing number
---@field Enabled boolean
---@field ShowOnlyEmpty boolean

---@class NRSKNUI.DBProfile.CharacterPanel.TrackIndicators
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.CombatCross
---@field [string] any
---@field CenterDotSize number
---@field Color table
---@field ColorMode string
---@field CrossCenterDotEnabled boolean
---@field CrossGap number
---@field CrossLength number
---@field CrossThickness number
---@field DiamondSize number
---@field Enabled boolean
---@field Mode string
---@field OutOfRangeColor table
---@field Outline boolean
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field RangeColorMeleeEnabled boolean
---@field RangeColorRangedEnabled boolean
---@field Strata string
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.CombatTimer
---@field [string] any
---@field BackdropEnabled boolean
---@field BackdropHeight number
---@field BackdropWidth number
---@field BackgroundColor table
---@field BorderColor table
---@field ColorInCombat table
---@field ColorOutOfCombat table
---@field CombatOnly boolean
---@field Enabled boolean
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.CombatTimer.FontShadow
---@field FontSize number
---@field Format string
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field PrintEnd boolean
---@field Strata string
---@field UseGlobalBackdrop boolean
---@field UseGlobalBorder boolean
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.CombatTimer.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.DungeonCasts
---@field [string] any
---@field BackdropColor table
---@field BorderColor table
---@field CastColor table
---@field ChannelColor table
---@field Config NorskenCore.DynamicGroupConfig
---@field Enabled boolean
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.DungeonCasts.FontShadow
---@field FontSize number
---@field Height number
---@field Icon NRSKNUI.DBProfile.DungeonCasts.Icon
---@field NotInterruptibleColor table
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field RaidIcon NRSKNUI.DBProfile.DungeonCasts.RaidIcon
---@field RequireCombat boolean
---@field ShowTime boolean
---@field SparkColor table
---@field SparkScale number
---@field SparkTexture string
---@field SparkWidth number
---@field StatusBarTexture string
---@field Strata string
---@field Target NRSKNUI.DBProfile.DungeonCasts.Target
---@field TextColor table
---@field UseGlobalBackdrop boolean
---@field UseGlobalBar boolean
---@field UseGlobalBorder boolean
---@field UseGlobalSpark boolean
---@field Width number
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.DungeonCasts.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.DungeonCasts.Icon
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.DungeonCasts.RaidIcon
---@field [string] any
---@field Anchor string
---@field Enabled boolean
---@field Size number
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.DungeonCasts.Target
---@field [string] any
---@field Enabled boolean
---@field Position string
---@field Separator string
---@field ShowClassColor boolean

---@class NRSKNUI.DBProfile.FriendlyClassIcons
---@field [string] any
---@field BorderColor table
---@field BorderColorMode string
---@field Enabled boolean
---@field HealerColor table
---@field HealerColorMode string
---@field HealerIcon boolean
---@field HealerSize number
---@field HealersOnly boolean
---@field HideInBattlegrounds boolean
---@field HideInWorld boolean
---@field HighlightColor table
---@field HighlightColorMode string
---@field Shape string
---@field Size number
---@field SpecIcons boolean
---@field TargetHighlight string
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.HealerCCSound : NorskenCore.AuraSoundEvent
---@field [string] any
---@field Categories NRSKNUI.DBProfile.HealerCCSound.Categories
---@field Channel string
---@field Enabled boolean
---@field Sound string
---@field Throttle number

---@class NRSKNUI.DBProfile.HealerCCSound.Categories
---@field [string] any
---@field disarm boolean
---@field disorient boolean
---@field incapacitate boolean
---@field knockback boolean
---@field root boolean
---@field silence boolean
---@field stun boolean
---@field taunt boolean

---@class NRSKNUI.DBProfile.HealerMana
---@field [string] any
---@field EnableInRaid boolean
---@field Enabled boolean
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.HealerMana.FontShadow
---@field FrameSpacing number
---@field FrameWidth number
---@field GrowDirection string
---@field HighManaColor table
---@field IconSize number
---@field ManaFontSize number
---@field ManaYOffset number
---@field MaxHealers number
---@field NameFontSize number
---@field NameYOffset number
---@field ParentFrame string
---@field PartyPosition NRSKNUI.DBProfile.HealerMana.PartyPosition
---@field RaidPosition NRSKNUI.DBProfile.HealerMana.RaidPosition
---@field SplitPositioning boolean
---@field Strata string
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.HealerMana.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.HealerMana.PartyPosition
---@field [string] any
---@field AnchorFrom string
---@field AnchorTo string
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.HealerMana.RaidPosition
---@field [string] any
---@field AnchorFrom string
---@field AnchorTo string
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.InstanceReset
---@field [string] any
---@field Enabled boolean
---@field Message string

---@class NRSKNUI.DBProfile.Macros
---@field [string] any
---@field Enabled boolean
---@field IconNames boolean
---@field IconSearch boolean

---@class NRSKNUI.DBProfile.Minimap
---@field [string] any
---@field hide boolean
---@field hideMessage boolean

---@class NRSKNUI.DBProfile.Miscellaneous
---@field [string] any
---@field AuctionHouseFilter NRSKNUI.DBProfile.Miscellaneous.AuctionHouseFilter
---@field Automation NRSKNUI.DBProfile.Miscellaneous.Automation
---@field CombatLogging NRSKNUI.DBProfile.Miscellaneous.CombatLogging
---@field CooldownStrings NRSKNUI.DBProfile.Miscellaneous.CooldownStrings
---@field CopyAnything NRSKNUI.DBProfile.Miscellaneous.CopyAnything
---@field CursorCircle NRSKNUI.DBProfile.Miscellaneous.CursorCircle
---@field FocusCastbar NRSKNUI.DBProfile.Miscellaneous.FocusCastbar
---@field GroupFinder NRSKNUI.DBProfile.Miscellaneous.GroupFinder
---@field MiscVars NRSKNUI.DBProfile.Miscellaneous.MiscVars
---@field Recuperate NRSKNUI.DBProfile.Miscellaneous.Recuperate
---@field SkyRiding NRSKNUI.DBProfile.Miscellaneous.SkyRiding
---@field SpellAlert NRSKNUI.DBProfile.Miscellaneous.SpellAlert
---@field Talents NRSKNUI.DBProfile.Miscellaneous.Talents
---@field Tweaks NRSKNUI.DBProfile.Miscellaneous.Tweaks
---@field Vendor NRSKNUI.DBProfile.Miscellaneous.Vendor
---@field XPBar NRSKNUI.DBProfile.Miscellaneous.XPBar

---@class NRSKNUI.DBProfile.Miscellaneous.AuctionHouseFilter
---@field [string] any
---@field AuctionHouse NRSKNUI.DBProfile.Miscellaneous.AuctionHouseFilter.AuctionHouse
---@field Auctionator NRSKNUI.DBProfile.Miscellaneous.AuctionHouseFilter.Auctionator
---@field CraftOrders NRSKNUI.DBProfile.Miscellaneous.AuctionHouseFilter.CraftOrders
---@field Enabled boolean

---@class NRSKNUI.DBProfile.Miscellaneous.AuctionHouseFilter.AuctionHouse
---@field [string] any
---@field CurrentExpansion boolean
---@field FocusSearchBar boolean

---@class NRSKNUI.DBProfile.Miscellaneous.AuctionHouseFilter.Auctionator
---@field [string] any
---@field FocusSearchBar boolean

---@class NRSKNUI.DBProfile.Miscellaneous.AuctionHouseFilter.CraftOrders
---@field [string] any
---@field CurrentExpansion boolean
---@field FocusSearchBar boolean

---@class NRSKNUI.DBProfile.Miscellaneous.Automation
---@field [string] any
---@field AutoAcceptDaily boolean
---@field AutoAcceptEvent boolean
---@field AutoAcceptInvites boolean
---@field AutoAcceptInvitesFriends boolean
---@field AutoAcceptInvitesGuild boolean
---@field AutoAcceptInvitesSelf boolean
---@field AutoAcceptRegular boolean
---@field AutoAcceptWeekly boolean
---@field AutoBonusRollMode string
---@field AutoBonusRollQuest boolean
---@field AutoCompleteQuest boolean
---@field AutoDelveGossip boolean
---@field AutoFillDelete boolean
---@field AutoHideHelptips boolean
---@field AutoLoot boolean
---@field AutoQuestGossip boolean
---@field AutoRepair boolean
---@field AutoRoleCheck boolean
---@field AutoSellJunk boolean
---@field Enabled boolean
---@field FastLoot boolean
---@field OverrideKey string
---@field OverrideMode string
---@field QuestNPCsOff table<number, true>
---@field SkipCinematics boolean
---@field UseGuildFunds boolean

---@class NRSKNUI.DBProfile.Miscellaneous.CombatLogging
---@field [string] any
---@field AdvancedLogging boolean
---@field ChatMessages boolean
---@field Enabled boolean
---@field MythicPlus boolean
---@field Raids NRSKNUI.DBProfile.Miscellaneous.CombatLogging.Raids
---@field RatedArena boolean
---@field RatedBattleground boolean
---@field RatedBlitz boolean
---@field SkipOldRaids boolean
---@field UnratedArena boolean

---@class NRSKNUI.DBProfile.Miscellaneous.CombatLogging.Raids
---@field [string] any
---@field Heroic boolean
---@field LFR boolean
---@field Mythic boolean
---@field Normal boolean

---@class NRSKNUI.DBProfile.Miscellaneous.CooldownStrings
---@field [string] any
---@field Enabled boolean
---@field Profiles NRSKNUI.DBProfile.Miscellaneous.CooldownStrings.Profiles

---@class NRSKNUI.DBProfile.Miscellaneous.CooldownStrings.Profiles
---@field [string] any

---@class NRSKNUI.DBProfile.Miscellaneous.CopyAnything
---@field [string] any
---@field Enabled boolean
---@field key string
---@field modifier string

---@class NRSKNUI.DBProfile.Miscellaneous.CursorCircle
---@field [string] any
---@field Color table
---@field ColorMode string
---@field Enabled boolean
---@field GCD NRSKNUI.DBProfile.Miscellaneous.CursorCircle.GCD
---@field Size number
---@field Texture string
---@field VisibilityMode string

---@class NRSKNUI.DBProfile.Miscellaneous.CursorCircle.GCD
---@field [string] any
---@field HideOutOfCombat boolean
---@field Mode string
---@field Reverse boolean
---@field RingColor table
---@field RingColorMode string
---@field Size number
---@field SwipeColor table
---@field SwipeColorMode string
---@field Texture string

---@class NRSKNUI.DBProfile.Miscellaneous.FocusCastbar : NorskenCore.PositionedSettings
---@field [string] any
---@field BackdropColor table
---@field BorderColor table
---@field CastColor table
---@field Enabled boolean
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.Miscellaneous.FocusCastbar.FontShadow
---@field FontSize number
---@field Height number
---@field HideNotInterruptible boolean
---@field HoldTimer NRSKNUI.DBProfile.Miscellaneous.FocusCastbar.HoldTimer
---@field ImportantGlow NorskenCore.GlowSettings
---@field KickIndicator NRSKNUI.DBProfile.Miscellaneous.FocusCastbar.KickIndicator
---@field NotInterruptibleColor table
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field SparkColor table
---@field SparkScale number
---@field SparkTexture string
---@field SparkWidth number
---@field StatusBarTexture string
---@field Strata string
---@field TargetMarker NRSKNUI.DBProfile.Miscellaneous.FocusCastbar.TargetMarker
---@field TargetNames NRSKNUI.DBProfile.Miscellaneous.FocusCastbar.TargetNames
---@field TextColor table
---@field UseGlobalBackdrop boolean
---@field UseGlobalBar boolean
---@field UseGlobalBorder boolean
---@field UseGlobalSpark boolean
---@field Width number
---@field anchorFrameType string
---@field timeToHold number

---@class NRSKNUI.DBProfile.Miscellaneous.FocusCastbar.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.Miscellaneous.FocusCastbar.HoldTimer
---@field [string] any
---@field Duration number
---@field Enabled boolean
---@field InterruptedColor table
---@field SuccessColor table

---@class NRSKNUI.DBProfile.Miscellaneous.FocusCastbar.KickIndicator
---@field [string] any
---@field Enabled boolean
---@field NotReadyColor table
---@field TickColor table
---@field TickWidth number

---@class NRSKNUI.DBProfile.Miscellaneous.FocusCastbar.TargetMarker
---@field [string] any
---@field Anchor string
---@field Enabled boolean
---@field Size number
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.Miscellaneous.FocusCastbar.TargetNames
---@field [string] any
---@field Anchor string
---@field FontSize number
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.Miscellaneous.GroupFinder
---@field [string] any
---@field AccentMode string
---@field CustomAccentColor table
---@field Enabled boolean
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.Miscellaneous.GroupFinder.FontShadow
---@field FontSize number
---@field PanelWidth number
---@field RoleIconStyle string
---@field ScoreColorSource string
---@field ShowLeaderScore boolean
---@field ShowPanel boolean
---@field SortBy string
---@field SortDescending boolean

---@class NRSKNUI.DBProfile.Miscellaneous.GroupFinder.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.Miscellaneous.MiscVars
---@field [string] any
---@field Enabled boolean
---@field SpellQueueWindowMelee nil
---@field SpellQueueWindowRanged nil

---@class NRSKNUI.DBProfile.Miscellaneous.Recuperate
---@field [string] any
---@field Enabled boolean
---@field LoadInParty boolean
---@field LoadInRaid boolean
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Size number
---@field Strata string
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.Miscellaneous.SkyRiding
---@field [string] any
---@field BackgroundColor table
---@field BarHeight number
---@field BorderColor table
---@field BorderEnabled boolean
---@field Enabled boolean
---@field Grow string
---@field PillSpacing number
---@field Position NorskenCore.Position
---@field SecondWind NRSKNUI.DBProfile.Miscellaneous.SkyRiding.SecondWind
---@field Spacing number
---@field SpeedText NRSKNUI.DBProfile.Miscellaneous.SkyRiding.SpeedText
---@field StatusBarTexture string
---@field Strata string
---@field UseGlobalBackdrop boolean
---@field UseGlobalBar boolean
---@field UseGlobalBorder boolean
---@field Vigor NRSKNUI.DBProfile.Miscellaneous.SkyRiding.Vigor
---@field WhirlingSurge NRSKNUI.DBProfile.Miscellaneous.SkyRiding.WhirlingSurge
---@field Width number

---@class NRSKNUI.DBProfile.Miscellaneous.SkyRiding.SecondWind
---@field [string] any
---@field Color table
---@field ColorMode string
---@field Enabled boolean

---@class NRSKNUI.DBProfile.Miscellaneous.SkyRiding.SpeedText
---@field [string] any
---@field Enabled boolean
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.Miscellaneous.SkyRiding.SpeedText.FontShadow
---@field FontSize number
---@field TextColor table
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.Miscellaneous.SkyRiding.SpeedText.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.Miscellaneous.SkyRiding.Vigor
---@field [string] any
---@field Color table
---@field ColorMode string
---@field Enabled boolean
---@field ThrillColor table
---@field ThrillColorMode string
---@field ThrillEnabled boolean

---@class NRSKNUI.DBProfile.Miscellaneous.SkyRiding.WhirlingSurge
---@field [string] any
---@field Color table
---@field ColorMode string
---@field Enabled boolean

---@class NRSKNUI.DBProfile.Miscellaneous.SpellAlert
---@field [string] any
---@field Enabled boolean
---@field Global NRSKNUI.DBProfile.Miscellaneous.SpellAlert.Global
---@field Specs NRSKNUI.DBProfile.Miscellaneous.SpellAlert.Specs
---@field UseGlobal boolean

---@class NRSKNUI.DBProfile.Miscellaneous.SpellAlert.Global
---@field [string] any
---@field Alpha number
---@field Scale number

---@class NRSKNUI.DBProfile.Miscellaneous.SpellAlert.Specs
---@field [string] any

---@class NRSKNUI.DBProfile.Miscellaneous.Talents
---@field [string] any
---@field Enabled boolean
---@field HeroSwitch boolean
---@field HideLearnMessages boolean
---@field SpecButtons boolean

---@class NRSKNUI.DBProfile.Miscellaneous.Tweaks
---@field [string] any
---@field Enabled boolean
---@field EnterAccept boolean
---@field FixBlizzardBugs boolean
---@field WhisperSounds NRSKNUI.DBProfile.Miscellaneous.Tweaks.WhisperSounds

---@class NRSKNUI.DBProfile.Miscellaneous.Tweaks.WhisperSounds
---@field [string] any
---@field BNetWhisperSound string
---@field Enabled boolean
---@field WhisperSound string

---@class NRSKNUI.DBProfile.Miscellaneous.Vendor
---@field [string] any
---@field Blocks number
---@field Enabled boolean
---@field Expanded boolean
---@field Hidden NRSKNUI.DBProfile.Miscellaneous.Vendor.Hidden
---@field HideCollected boolean

---@class NRSKNUI.DBProfile.Miscellaneous.Vendor.Hidden
---@field [string] boolean
---@field Consumables boolean
---@field Gear boolean
---@field Housing boolean
---@field Mounts boolean
---@field Other boolean
---@field Pets boolean
---@field Profession boolean
---@field Recipes boolean
---@field Tabards boolean
---@field Toys boolean
---@field Transmog boolean

---@class NRSKNUI.DBProfile.Miscellaneous.XPBar
---@field [string] any
---@field BackgroundColor table
---@field BorderColor table
---@field ColorMode string
---@field ColorModeQuest string
---@field ColorModeRested string
---@field Enabled boolean
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.Miscellaneous.XPBar.FontShadow
---@field FontSize number
---@field HideBlizzardBar boolean
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field QuestColor table
---@field QuestShow boolean
---@field QuestTexture string
---@field RestedColor table
---@field RestedShow boolean
---@field RestedTexture string
---@field StatusBarTexture string
---@field StatusColor table
---@field Strata string
---@field TextColor table
---@field UseGlobalBackdrop boolean
---@field UseGlobalBar boolean
---@field UseGlobalBorder boolean
---@field anchorFrameType string
---@field height number
---@field hideWhenMax boolean
---@field width number

---@class NRSKNUI.DBProfile.Miscellaneous.XPBar.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.MissingBuffs
---@field [string] any
---@field Buffs NRSKNUI.DBProfile.MissingBuffs.Buffs
---@field ClickToCast boolean
---@field Enabled boolean
---@field FlyoutDirection string
---@field FlyoutModifier string
---@field Groups NRSKNUI.DBProfile.MissingBuffs.Groups
---@field RaidBuffMode string
---@field Remembered NRSKNUI.DBProfile.MissingBuffs.Remembered
---@field Runeforge NRSKNUI.DBProfile.MissingBuffs.Runeforge

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs
---@field [string] NRSKNUI.DBProfile.MissingBuffs.Buff
---@field ArcaneIntellect NRSKNUI.DBProfile.MissingBuffs.Buffs.ArcaneIntellect
---@field AugmentRune NRSKNUI.DBProfile.MissingBuffs.Buffs.AugmentRune
---@field BattleShout NRSKNUI.DBProfile.MissingBuffs.Buffs.BattleShout
---@field BeaconOfFaith NRSKNUI.DBProfile.MissingBuffs.Buffs.BeaconOfFaith
---@field BeaconOfLight NRSKNUI.DBProfile.MissingBuffs.Buffs.BeaconOfLight
---@field BlessingOfTheBronze NRSKNUI.DBProfile.MissingBuffs.Buffs.BlessingOfTheBronze
---@field BlisteringScales NRSKNUI.DBProfile.MissingBuffs.Buffs.BlisteringScales
---@field DelveFood NRSKNUI.DBProfile.MissingBuffs.Buffs.DelveFood
---@field EarthShield NRSKNUI.DBProfile.MissingBuffs.Buffs.EarthShield
---@field Flask NRSKNUI.DBProfile.MissingBuffs.Buffs.Flask
---@field Food NRSKNUI.DBProfile.MissingBuffs.Buffs.Food
---@field GrimoireOfSacrifice NRSKNUI.DBProfile.MissingBuffs.Buffs.GrimoireOfSacrifice
---@field Healthstone NRSKNUI.DBProfile.MissingBuffs.Buffs.Healthstone
---@field InkyBlackPotion NRSKNUI.DBProfile.MissingBuffs.Buffs.InkyBlackPotion
---@field LinkedSpirits NRSKNUI.DBProfile.MissingBuffs.Buffs.LinkedSpirits
---@field MageFood NRSKNUI.DBProfile.MissingBuffs.Buffs.MageFood
---@field MarkOfTheWild NRSKNUI.DBProfile.MissingBuffs.Buffs.MarkOfTheWild
---@field PowerWordFortitude NRSKNUI.DBProfile.MissingBuffs.Buffs.PowerWordFortitude
---@field RoguePoisons NRSKNUI.DBProfile.MissingBuffs.Buffs.RoguePoisons
---@field Skyfury NRSKNUI.DBProfile.MissingBuffs.Buffs.Skyfury
---@field SourceOfMagic NRSKNUI.DBProfile.MissingBuffs.Buffs.SourceOfMagic
---@field SymbioticRelationship NRSKNUI.DBProfile.MissingBuffs.Buffs.SymbioticRelationship
---@field Timelessness NRSKNUI.DBProfile.MissingBuffs.Buffs.Timelessness
---@field WeaponOil NRSKNUI.DBProfile.MissingBuffs.Buffs.WeaponOil
---@field WeaponOilOffHand NRSKNUI.DBProfile.MissingBuffs.Buffs.WeaponOilOffHand
---@field Weyrnstone NRSKNUI.DBProfile.MissingBuffs.Buffs.Weyrnstone

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.ArcaneIntellect
---@field [string] any
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.AugmentRune
---@field [string] any
---@field Expiring number

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.BattleShout
---@field [string] any
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.BeaconOfFaith
---@field [string] any
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.BeaconOfLight
---@field [string] any
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.BlessingOfTheBronze
---@field [string] any
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.BlisteringScales
---@field [string] any
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.DelveFood
---@field [string] any
---@field Expiring number

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.EarthShield
---@field [string] any
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.Flask
---@field [string] any
---@field Expiring number
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.Food
---@field [string] any
---@field Expiring number

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.GrimoireOfSacrifice
---@field [string] any
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.Healthstone
---@field [string] any
---@field Expiring number

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.InkyBlackPotion
---@field [string] any
---@field EmptyBagMode string
---@field Enabled boolean

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.LinkedSpirits
---@field [string] any
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.MageFood
---@field [string] any
---@field Enabled boolean
---@field Expiring number

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.MarkOfTheWild
---@field [string] any
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.PowerWordFortitude
---@field [string] any
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.RoguePoisons
---@field [string] any
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.Skyfury
---@field [string] any
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.SourceOfMagic
---@field [string] any
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.SymbioticRelationship
---@field [string] any
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.Timelessness
---@field [string] any
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.WeaponOil
---@field [string] any
---@field Expiring number

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.WeaponOilOffHand
---@field [string] any
---@field Expiring number

---@class NRSKNUI.DBProfile.MissingBuffs.Buffs.Weyrnstone
---@field [string] any
---@field Glow NorskenCore.GlowSettings

---@class NRSKNUI.DBProfile.MissingBuffs.Groups
---@field [string] any
---@field Raid NRSKNUI.DBProfile.MissingBuffs.Groups.Raid
---@field Targeted NRSKNUI.DBProfile.MissingBuffs.Groups.Targeted

---@class NRSKNUI.DBProfile.MissingBuffs.Groups.Raid
---@field [string] any
---@field BorderColor table
---@field Config NorskenCore.DynamicGroupConfig
---@field CountText NRSKNUI.DBProfile.MissingBuffs.Groups.Raid.CountText
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.MissingBuffs.Groups.Raid.FontShadow
---@field FontSize number
---@field IconSize number
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Strata string
---@field TimerText NRSKNUI.DBProfile.MissingBuffs.Groups.Raid.TimerText
---@field UseGlobalBorder boolean
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.MissingBuffs.Groups.Raid.CountText
---@field [string] any
---@field Position NRSKNUI.DBProfile.MissingBuffs.Groups.Raid.CountText.Position

---@class NRSKNUI.DBProfile.MissingBuffs.Groups.Raid.CountText.Position
---@field [string] any
---@field AnchorFrom string
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.MissingBuffs.Groups.Raid.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.MissingBuffs.Groups.Raid.TimerText
---@field [string] any
---@field Position NRSKNUI.DBProfile.MissingBuffs.Groups.Raid.TimerText.Position

---@class NRSKNUI.DBProfile.MissingBuffs.Groups.Raid.TimerText.Position
---@field [string] any
---@field AnchorFrom string
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.MissingBuffs.Groups.Targeted
---@field [string] any
---@field BorderColor table
---@field Config NorskenCore.DynamicGroupConfig
---@field CountText NRSKNUI.DBProfile.MissingBuffs.Groups.Targeted.CountText
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.MissingBuffs.Groups.Targeted.FontShadow
---@field FontSize number
---@field IconSize number
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Strata string
---@field TimerText NRSKNUI.DBProfile.MissingBuffs.Groups.Targeted.TimerText
---@field UseGlobalBorder boolean
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.MissingBuffs.Groups.Targeted.CountText
---@field [string] any
---@field Position NRSKNUI.DBProfile.MissingBuffs.Groups.Targeted.CountText.Position

---@class NRSKNUI.DBProfile.MissingBuffs.Groups.Targeted.CountText.Position
---@field [string] any
---@field AnchorFrom string
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.MissingBuffs.Groups.Targeted.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.MissingBuffs.Groups.Targeted.TimerText
---@field [string] any
---@field Position NRSKNUI.DBProfile.MissingBuffs.Groups.Targeted.TimerText.Position

---@class NRSKNUI.DBProfile.MissingBuffs.Groups.Targeted.TimerText.Position
---@field [string] any
---@field AnchorFrom string
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.MissingBuffs.Remembered
---@field [string] any

---@class NRSKNUI.DBProfile.MissingBuffs.Runeforge
---@field [string] any
---@field [number] any

---@class NRSKNUI.DBProfile.MissingItems
---@field [string] any
---@field ActiveGroup string
---@field Display NRSKNUI.DBProfile.MissingItems.Display
---@field Enabled boolean
---@field Groups table
---@field Items NRSKNUI.DBProfile.MissingItems.Items

---@class NRSKNUI.DBProfile.MissingItems.Display
---@field [string] any
---@field DefaultColor table
---@field FontFace string
---@field FontOutline string
---@field FontSize number
---@field LineSpacing number
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Strata string
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.MissingItems.Items
---@field [string] any

---@class NRSKNUI.DBProfile.MountMacro
---@field [string] any
---@field Enabled boolean
---@field RowMarks boolean

---@class NRSKNUI.DBProfile.QueueTimer : NorskenCore.PositionedSettings
---@field [string] any
---@field Countdown boolean
---@field CountdownSound boolean
---@field Enabled boolean
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.QueueTimer.FontShadow
---@field FontSize number
---@field HurryColor table
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field QueuedText boolean
---@field SafeColor table
---@field Strata string
---@field TextColor table
---@field TitleColor table
---@field UrgentColor table
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.QueueTimer.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.RangeChecker
---@field [string] any
---@field ColorFour table
---@field ColorOne table
---@field ColorThree table
---@field ColorTwo table
---@field CombatOnly boolean
---@field Enabled boolean
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.RangeChecker.FontShadow
---@field FontSize number
---@field MaxRange number
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Strata string
---@field UpdateThrottle number
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.RangeChecker.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.RerollKeystone : NorskenCore.PositionedSettings
---@field [string] any
---@field Enabled boolean
---@field FontColor table
---@field FontColorKey table
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.RerollKeystone.FontShadow
---@field FontSize number
---@field FontSizeKey number
---@field Glow NorskenCore.GlowSettings
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Size number
---@field Strata string
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.RerollKeystone.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.Skinning
---@field [string] any
---@field ActionBars? NRSKNUI.DBProfile.Skinning.ActionBars
---@field Battlenet NRSKNUI.DBProfile.Skinning.Battlenet
---@field BlizzardElements NRSKNUI.DBProfile.Skinning.BlizzardElements
---@field BlizzardHide NRSKNUI.DBProfile.Skinning.BlizzardHide
---@field BlizzardRM NRSKNUI.DBProfile.Skinning.BlizzardRM
---@field Chatv2 NRSKNUI.DBProfile.Skinning.Chatv2
---@field DetailsBackdrop NRSKNUI.DBProfile.Skinning.DetailsBackdrop
---@field MicroMenu NRSKNUI.DBProfile.Skinning.MicroMenu
---@field Minimap NRSKNUI.DBProfile.Skinning.Minimap
---@field Tooltips NRSKNUI.DBProfile.Skinning.Tooltips
---@field UICleanup NRSKNUI.DBProfile.Skinning.UICleanup
---@field UIWidgets NRSKNUI.DBProfile.Skinning.UIWidgets

---@class NRSKNUI.DBProfile.Skinning.ActionBars
---@field [string] any
---@field Bars NRSKNUI.DBProfile.Skinning.ActionBars.Bars
---@field ButtonStyle NorskenCore.ButtonStyle
---@field ChargeAnchor string
---@field ChargeXOffset number
---@field ChargeYOffset number
---@field ColorKeybindOutOfRange boolean
---@field CooldownAnchor string
---@field CooldownXOffset number
---@field CooldownYOffset number
---@field DesaturateOnCooldown boolean
---@field Enabled boolean
---@field FontFace string
---@field FontOutline string
---@field FontSizes NRSKNUI.DBProfile.Skinning.ActionBars.FontSizes
---@field HideChargeText boolean
---@field HideKeybindText boolean
---@field HideMacroText boolean
---@field HideProfTexture boolean
---@field HideZeroCount boolean
---@field KeybindAnchor string
---@field KeybindColor table
---@field KeybindXOffset number
---@field KeybindYOffset number
---@field MacroAnchor string
---@field MacroXOffset number
---@field MacroYOffset number
---@field Mouseover NRSKNUI.DBProfile.Skinning.ActionBars.Mouseover
---@field MouseoverOverride boolean
---@field RangeColor table

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars
---@field [string] any
---@field Bar1 NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar1
---@field Bar2 NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar2
---@field Bar3 NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar3
---@field Bar4 NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar4
---@field Bar5 NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar5
---@field Bar6 NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar6
---@field Bar7 NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar7
---@field Bar8 NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar8
---@field PetBar NRSKNUI.DBProfile.Skinning.ActionBars.Bars.PetBar
---@field StanceBar NRSKNUI.DBProfile.Skinning.ActionBars.Bars.StanceBar

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar1
---@field [string] any
---@field BackdropColor table
---@field BorderColor table
---@field ButtonSize number
---@field ButtonsPerLine number
---@field Enabled boolean
---@field FlyoutDirection string
---@field FontSizes NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar1.FontSizes
---@field GrowthDirection string
---@field HideEmptyBackdrops boolean
---@field Layout string
---@field Mouseover NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar1.Mouseover
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Spacing number
---@field Strata string
---@field TextPositions NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar1.TextPositions
---@field TextVisibility NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar1.TextVisibility
---@field TotalButtons number
---@field UseGlobalBackdrop boolean
---@field UseGlobalBorder boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar1.FontSizes
---@field [string] any
---@field ChargeSize number
---@field CooldownSize number
---@field GlobalOverride boolean
---@field KeybindSize number
---@field MacroSize number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar1.Mouseover
---@field [string] any
---@field Alpha number
---@field Enabled boolean
---@field GlobalOverride boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar1.TextPositions
---@field [string] any
---@field ChargeAnchor string
---@field ChargeXOffset number
---@field ChargeYOffset number
---@field CooldownAnchor string
---@field CooldownXOffset number
---@field CooldownYOffset number
---@field GlobalOverride boolean
---@field KeybindAnchor string
---@field KeybindXOffset number
---@field KeybindYOffset number
---@field MacroAnchor string
---@field MacroXOffset number
---@field MacroYOffset number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar1.TextVisibility
---@field [string] any
---@field GlobalOverride boolean
---@field HideChargeText boolean
---@field HideKeybindText boolean
---@field HideMacroText boolean
---@field HideProfTexture boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar2
---@field [string] any
---@field BackdropColor table
---@field BorderColor table
---@field ButtonSize number
---@field ButtonsPerLine number
---@field Enabled boolean
---@field FlyoutDirection string
---@field FontSizes NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar2.FontSizes
---@field GrowthDirection string
---@field HideEmptyBackdrops boolean
---@field Layout string
---@field Mouseover NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar2.Mouseover
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Spacing number
---@field Strata string
---@field TextPositions NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar2.TextPositions
---@field TextVisibility NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar2.TextVisibility
---@field TotalButtons number
---@field UseGlobalBackdrop boolean
---@field UseGlobalBorder boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar2.FontSizes
---@field [string] any
---@field ChargeSize number
---@field CooldownSize number
---@field GlobalOverride boolean
---@field KeybindSize number
---@field MacroSize number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar2.Mouseover
---@field [string] any
---@field Alpha number
---@field Enabled boolean
---@field GlobalOverride boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar2.TextPositions
---@field [string] any
---@field ChargeAnchor string
---@field ChargeXOffset number
---@field ChargeYOffset number
---@field CooldownAnchor string
---@field CooldownXOffset number
---@field CooldownYOffset number
---@field GlobalOverride boolean
---@field KeybindAnchor string
---@field KeybindXOffset number
---@field KeybindYOffset number
---@field MacroAnchor string
---@field MacroXOffset number
---@field MacroYOffset number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar2.TextVisibility
---@field [string] any
---@field GlobalOverride boolean
---@field HideChargeText boolean
---@field HideKeybindText boolean
---@field HideMacroText boolean
---@field HideProfTexture boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar3
---@field [string] any
---@field BackdropColor table
---@field BorderColor table
---@field ButtonSize number
---@field ButtonsPerLine number
---@field Enabled boolean
---@field FlyoutDirection string
---@field FontSizes NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar3.FontSizes
---@field GrowthDirection string
---@field HideEmptyBackdrops boolean
---@field Layout string
---@field Mouseover NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar3.Mouseover
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Spacing number
---@field Strata string
---@field TextPositions NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar3.TextPositions
---@field TextVisibility NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar3.TextVisibility
---@field TotalButtons number
---@field UseGlobalBackdrop boolean
---@field UseGlobalBorder boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar3.FontSizes
---@field [string] any
---@field ChargeSize number
---@field CooldownSize number
---@field GlobalOverride boolean
---@field KeybindSize number
---@field MacroSize number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar3.Mouseover
---@field [string] any
---@field Alpha number
---@field Enabled boolean
---@field GlobalOverride boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar3.TextPositions
---@field [string] any
---@field ChargeAnchor string
---@field ChargeXOffset number
---@field ChargeYOffset number
---@field CooldownAnchor string
---@field CooldownXOffset number
---@field CooldownYOffset number
---@field GlobalOverride boolean
---@field KeybindAnchor string
---@field KeybindXOffset number
---@field KeybindYOffset number
---@field MacroAnchor string
---@field MacroXOffset number
---@field MacroYOffset number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar3.TextVisibility
---@field [string] any
---@field GlobalOverride boolean
---@field HideChargeText boolean
---@field HideKeybindText boolean
---@field HideMacroText boolean
---@field HideProfTexture boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar4
---@field [string] any
---@field BackdropColor table
---@field BorderColor table
---@field ButtonSize number
---@field ButtonsPerLine number
---@field Enabled boolean
---@field FlyoutDirection string
---@field FontSizes NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar4.FontSizes
---@field GrowthDirection string
---@field HideEmptyBackdrops boolean
---@field Layout string
---@field Mouseover NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar4.Mouseover
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Spacing number
---@field Strata string
---@field TextPositions NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar4.TextPositions
---@field TextVisibility NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar4.TextVisibility
---@field TotalButtons number
---@field UseGlobalBackdrop boolean
---@field UseGlobalBorder boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar4.FontSizes
---@field [string] any
---@field ChargeSize number
---@field CooldownSize number
---@field GlobalOverride boolean
---@field KeybindSize number
---@field MacroSize number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar4.Mouseover
---@field [string] any
---@field Alpha number
---@field Enabled boolean
---@field GlobalOverride boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar4.TextPositions
---@field [string] any
---@field ChargeAnchor string
---@field ChargeXOffset number
---@field ChargeYOffset number
---@field CooldownAnchor string
---@field CooldownXOffset number
---@field CooldownYOffset number
---@field GlobalOverride boolean
---@field KeybindAnchor string
---@field KeybindXOffset number
---@field KeybindYOffset number
---@field MacroAnchor string
---@field MacroXOffset number
---@field MacroYOffset number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar4.TextVisibility
---@field [string] any
---@field GlobalOverride boolean
---@field HideChargeText boolean
---@field HideKeybindText boolean
---@field HideMacroText boolean
---@field HideProfTexture boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar5
---@field [string] any
---@field BackdropColor table
---@field BorderColor table
---@field ButtonSize number
---@field ButtonsPerLine number
---@field Enabled boolean
---@field FlyoutDirection string
---@field FontSizes NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar5.FontSizes
---@field GrowthDirection string
---@field HideEmptyBackdrops boolean
---@field Layout string
---@field Mouseover NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar5.Mouseover
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Spacing number
---@field Strata string
---@field TextPositions NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar5.TextPositions
---@field TextVisibility NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar5.TextVisibility
---@field TotalButtons number
---@field UseGlobalBackdrop boolean
---@field UseGlobalBorder boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar5.FontSizes
---@field [string] any
---@field ChargeSize number
---@field CooldownSize number
---@field GlobalOverride boolean
---@field KeybindSize number
---@field MacroSize number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar5.Mouseover
---@field [string] any
---@field Alpha number
---@field Enabled boolean
---@field GlobalOverride boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar5.TextPositions
---@field [string] any
---@field ChargeAnchor string
---@field ChargeXOffset number
---@field ChargeYOffset number
---@field CooldownAnchor string
---@field CooldownXOffset number
---@field CooldownYOffset number
---@field GlobalOverride boolean
---@field KeybindAnchor string
---@field KeybindXOffset number
---@field KeybindYOffset number
---@field MacroAnchor string
---@field MacroXOffset number
---@field MacroYOffset number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar5.TextVisibility
---@field [string] any
---@field GlobalOverride boolean
---@field HideChargeText boolean
---@field HideKeybindText boolean
---@field HideMacroText boolean
---@field HideProfTexture boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar6
---@field [string] any
---@field BackdropColor table
---@field BorderColor table
---@field ButtonSize number
---@field ButtonsPerLine number
---@field Enabled boolean
---@field FlyoutDirection string
---@field FontSizes NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar6.FontSizes
---@field GrowthDirection string
---@field HideEmptyBackdrops boolean
---@field Layout string
---@field Mouseover NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar6.Mouseover
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Spacing number
---@field Strata string
---@field TextPositions NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar6.TextPositions
---@field TextVisibility NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar6.TextVisibility
---@field TotalButtons number
---@field UseGlobalBackdrop boolean
---@field UseGlobalBorder boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar6.FontSizes
---@field [string] any
---@field ChargeSize number
---@field CooldownSize number
---@field GlobalOverride boolean
---@field KeybindSize number
---@field MacroSize number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar6.Mouseover
---@field [string] any
---@field Alpha number
---@field Enabled boolean
---@field GlobalOverride boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar6.TextPositions
---@field [string] any
---@field ChargeAnchor string
---@field ChargeXOffset number
---@field ChargeYOffset number
---@field CooldownAnchor string
---@field CooldownXOffset number
---@field CooldownYOffset number
---@field GlobalOverride boolean
---@field KeybindAnchor string
---@field KeybindXOffset number
---@field KeybindYOffset number
---@field MacroAnchor string
---@field MacroXOffset number
---@field MacroYOffset number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar6.TextVisibility
---@field [string] any
---@field GlobalOverride boolean
---@field HideChargeText boolean
---@field HideKeybindText boolean
---@field HideMacroText boolean
---@field HideProfTexture boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar7
---@field [string] any
---@field BackdropColor table
---@field BorderColor table
---@field ButtonSize number
---@field ButtonsPerLine number
---@field Enabled boolean
---@field FlyoutDirection string
---@field FontSizes NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar7.FontSizes
---@field GrowthDirection string
---@field HideEmptyBackdrops boolean
---@field Layout string
---@field Mouseover NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar7.Mouseover
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Spacing number
---@field Strata string
---@field TextPositions NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar7.TextPositions
---@field TextVisibility NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar7.TextVisibility
---@field TotalButtons number
---@field UseGlobalBackdrop boolean
---@field UseGlobalBorder boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar7.FontSizes
---@field [string] any
---@field ChargeSize number
---@field CooldownSize number
---@field GlobalOverride boolean
---@field KeybindSize number
---@field MacroSize number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar7.Mouseover
---@field [string] any
---@field Alpha number
---@field Enabled boolean
---@field GlobalOverride boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar7.TextPositions
---@field [string] any
---@field ChargeAnchor string
---@field ChargeXOffset number
---@field ChargeYOffset number
---@field CooldownAnchor string
---@field CooldownXOffset number
---@field CooldownYOffset number
---@field GlobalOverride boolean
---@field KeybindAnchor string
---@field KeybindXOffset number
---@field KeybindYOffset number
---@field MacroAnchor string
---@field MacroXOffset number
---@field MacroYOffset number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar7.TextVisibility
---@field [string] any
---@field GlobalOverride boolean
---@field HideChargeText boolean
---@field HideKeybindText boolean
---@field HideMacroText boolean
---@field HideProfTexture boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar8
---@field [string] any
---@field BackdropColor table
---@field BorderColor table
---@field ButtonSize number
---@field ButtonsPerLine number
---@field Enabled boolean
---@field FlyoutDirection string
---@field FontSizes NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar8.FontSizes
---@field GrowthDirection string
---@field HideEmptyBackdrops boolean
---@field Layout string
---@field Mouseover NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar8.Mouseover
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Spacing number
---@field Strata string
---@field TextPositions NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar8.TextPositions
---@field TextVisibility NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar8.TextVisibility
---@field TotalButtons number
---@field UseGlobalBackdrop boolean
---@field UseGlobalBorder boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar8.FontSizes
---@field [string] any
---@field ChargeSize number
---@field CooldownSize number
---@field GlobalOverride boolean
---@field KeybindSize number
---@field MacroSize number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar8.Mouseover
---@field [string] any
---@field Alpha number
---@field Enabled boolean
---@field GlobalOverride boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar8.TextPositions
---@field [string] any
---@field ChargeAnchor string
---@field ChargeXOffset number
---@field ChargeYOffset number
---@field CooldownAnchor string
---@field CooldownXOffset number
---@field CooldownYOffset number
---@field GlobalOverride boolean
---@field KeybindAnchor string
---@field KeybindXOffset number
---@field KeybindYOffset number
---@field MacroAnchor string
---@field MacroXOffset number
---@field MacroYOffset number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.Bar8.TextVisibility
---@field [string] any
---@field GlobalOverride boolean
---@field HideChargeText boolean
---@field HideKeybindText boolean
---@field HideMacroText boolean
---@field HideProfTexture boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.PetBar
---@field [string] any
---@field BackdropColor table
---@field BorderColor table
---@field ButtonSize number
---@field ButtonsPerLine number
---@field Enabled boolean
---@field FontSizes NRSKNUI.DBProfile.Skinning.ActionBars.Bars.PetBar.FontSizes
---@field GrowthDirection string
---@field HideEmptyBackdrops boolean
---@field Layout string
---@field Mouseover NRSKNUI.DBProfile.Skinning.ActionBars.Bars.PetBar.Mouseover
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Spacing number
---@field Strata string
---@field TextPositions NRSKNUI.DBProfile.Skinning.ActionBars.Bars.PetBar.TextPositions
---@field TextVisibility NRSKNUI.DBProfile.Skinning.ActionBars.Bars.PetBar.TextVisibility
---@field TotalButtons number
---@field UseGlobalBackdrop boolean
---@field UseGlobalBorder boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.PetBar.FontSizes
---@field [string] any
---@field ChargeSize number
---@field CooldownSize number
---@field GlobalOverride boolean
---@field KeybindSize number
---@field MacroSize number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.PetBar.Mouseover
---@field [string] any
---@field Alpha number
---@field Enabled boolean
---@field GlobalOverride boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.PetBar.TextPositions
---@field [string] any
---@field ChargeAnchor string
---@field ChargeXOffset number
---@field ChargeYOffset number
---@field CooldownAnchor string
---@field CooldownXOffset number
---@field CooldownYOffset number
---@field GlobalOverride boolean
---@field KeybindAnchor string
---@field KeybindXOffset number
---@field KeybindYOffset number
---@field MacroAnchor string
---@field MacroXOffset number
---@field MacroYOffset number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.PetBar.TextVisibility
---@field [string] any
---@field GlobalOverride boolean
---@field HideChargeText boolean
---@field HideKeybindText boolean
---@field HideMacroText boolean
---@field HideProfTexture boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.StanceBar
---@field [string] any
---@field BackdropColor table
---@field BorderColor table
---@field ButtonSize number
---@field ButtonsPerLine number
---@field Enabled boolean
---@field FontSizes NRSKNUI.DBProfile.Skinning.ActionBars.Bars.StanceBar.FontSizes
---@field GrowthDirection string
---@field HideEmptyBackdrops boolean
---@field Layout string
---@field Mouseover NRSKNUI.DBProfile.Skinning.ActionBars.Bars.StanceBar.Mouseover
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Spacing number
---@field Strata string
---@field TextPositions NRSKNUI.DBProfile.Skinning.ActionBars.Bars.StanceBar.TextPositions
---@field TextVisibility NRSKNUI.DBProfile.Skinning.ActionBars.Bars.StanceBar.TextVisibility
---@field TotalButtons number
---@field UseGlobalBackdrop boolean
---@field UseGlobalBorder boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.StanceBar.FontSizes
---@field [string] any
---@field ChargeSize number
---@field CooldownSize number
---@field GlobalOverride boolean
---@field KeybindSize number
---@field MacroSize number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.StanceBar.Mouseover
---@field [string] any
---@field Alpha number
---@field Enabled boolean
---@field GlobalOverride boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.StanceBar.TextPositions
---@field [string] any
---@field ChargeAnchor string
---@field ChargeXOffset number
---@field ChargeYOffset number
---@field CooldownAnchor string
---@field CooldownXOffset number
---@field CooldownYOffset number
---@field GlobalOverride boolean
---@field KeybindAnchor string
---@field KeybindXOffset number
---@field KeybindYOffset number
---@field MacroAnchor string
---@field MacroXOffset number
---@field MacroYOffset number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Bars.StanceBar.TextVisibility
---@field [string] any
---@field GlobalOverride boolean
---@field HideChargeText boolean
---@field HideKeybindText boolean
---@field HideMacroText boolean
---@field HideProfTexture boolean

---@class NRSKNUI.DBProfile.Skinning.ActionBars.FontSizes
---@field [string] any
---@field ChargeSize number
---@field CooldownSize number
---@field KeybindSize number
---@field MacroSize number

---@class NRSKNUI.DBProfile.Skinning.ActionBars.Mouseover
---@field [string] any
---@field Alpha number
---@field Enabled boolean
---@field FadeInDuration number
---@field FadeOutDuration number

---@class NRSKNUI.DBProfile.Skinning.Battlenet
---@field [string] any
---@field Enabled boolean
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.Skinning.BlizzardElements
---@field [string] any
---@field Enabled boolean
---@field FontButtonSize number
---@field FontEditBoxSize number
---@field FontFace string
---@field FontLargeSize number
---@field FontMediumSize number
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.Skinning.BlizzardElements.FontShadow
---@field FontSmallSize number
---@field FontTabSize number
---@field Frames NRSKNUI.DBProfile.Skinning.BlizzardElements.Frames
---@field General NRSKNUI.DBProfile.Skinning.BlizzardElements.General
---@field LootRolls NRSKNUI.DBProfile.Skinning.BlizzardElements.LootRolls
---@field ObjectiveTracker NRSKNUI.DBProfile.Skinning.BlizzardElements.ObjectiveTracker
---@field Toasts NRSKNUI.DBProfile.Skinning.BlizzardElements.Toasts

---@class NRSKNUI.DBProfile.Skinning.BlizzardElements.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.Skinning.BlizzardElements.Frames
---@field [string] any
---@field Ace3 boolean
---@field Achievements boolean
---@field Baganator boolean
---@field Banners boolean
---@field BigWigsKeystones boolean
---@field BigWigsPopups boolean
---@field BigWigsQueueTimer boolean
---@field BugSack boolean
---@field CharacterFrame boolean
---@field Collections boolean
---@field Communities boolean
---@field EncounterJournal boolean
---@field GameMenu boolean
---@field GossipFrame boolean
---@field GroupFinder boolean
---@field HousingDashboard boolean
---@field InspectFrame boolean
---@field KeystoneLoot boolean
---@field LootRolls boolean
---@field MMRTracker boolean
---@field MacroFrame boolean
---@field Menus boolean
---@field MerchantFrame boolean
---@field PlayerSpells boolean
---@field Professions boolean
---@field QuestFrame boolean
---@field RaiderIO boolean
---@field ReadyCheck boolean
---@field Runeforge boolean
---@field SimpleAddonManager boolean
---@field StaticPopups boolean
---@field TalentLoadoutsEx boolean
---@field TeleportMenu boolean
---@field Toasts boolean
---@field WorldMap boolean

---@class NRSKNUI.DBProfile.Skinning.BlizzardElements.General
---@field [string] any
---@field AccentMode string
---@field BackgroundColor table
---@field BorderColor table
---@field CustomAccentColor table
---@field DisabledColor table
---@field HighlightColor table
---@field PanelColor table
---@field UseGlobalBackdrop boolean
---@field UseGlobalBorder boolean
---@field WidgetBackgroundColor table
---@field WidgetBorderColor table
---@field WidgetGlowColor table

---@class NRSKNUI.DBProfile.Skinning.BlizzardElements.LootRolls
---@field [string] any
---@field Enabled boolean
---@field GrowthDirection string
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Spacing number
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.Skinning.BlizzardElements.ObjectiveTracker
---@field [string] any
---@field ColorMode string
---@field CustomColor table
---@field Enabled boolean
---@field FontStyling boolean
---@field ObjectiveColorMode string
---@field ObjectiveCustomColor table
---@field QuestTextSize number
---@field QuestTitleColorMode string
---@field QuestTitleCustomColor table
---@field QuestTitleSize number

---@class NRSKNUI.DBProfile.Skinning.BlizzardElements.Toasts
---@field [string] any
---@field Enabled boolean
---@field GrowthDirection string
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Spacing number
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.Skinning.BlizzardHide
---@field [string] any
---@field Enabled boolean
---@field HideBags boolean
---@field HideBossBanner boolean
---@field HideTalkingHead boolean

---@class NRSKNUI.DBProfile.Skinning.BlizzardRM
---@field [string] any
---@field Alpha number
---@field Enabled boolean
---@field FadeInDuration number
---@field FadeOnMouseOut boolean
---@field FadeOutDuration number
---@field Position NRSKNUI.DBProfile.Skinning.BlizzardRM.Position
---@field Strata string

---@class NRSKNUI.DBProfile.Skinning.BlizzardRM.Position
---@field [string] any
---@field YOffset number

---@class NRSKNUI.DBProfile.Skinning.Chatv2
---@field [string] any
---@field Backdrop NRSKNUI.DBProfile.Skinning.Chatv2.Backdrop
---@field EditBox NRSKNUI.DBProfile.Skinning.Chatv2.EditBox
---@field EditBoxFontSize number
---@field EditBoxPosition string
---@field Enabled boolean
---@field FadeAlpha number
---@field FadeEnabled boolean
---@field FadeTabs boolean
---@field FadeTime number
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.Skinning.Chatv2.FontShadow
---@field FontSize number
---@field Height number
---@field MaxLines number
---@field NumScrollMessages number
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field ShortChannels boolean
---@field TabBackdrop NRSKNUI.DBProfile.Skinning.Chatv2.TabBackdrop
---@field TabFontFace nil
---@field TabFontOutline string
---@field TabFontSize number
---@field TabSelectedTextColor NRSKNUI.DBProfile.Skinning.Chatv2.TabSelectedTextColor
---@field TabSelectedTextEnabled boolean
---@field TabSelector string
---@field TabSelectorColor NRSKNUI.DBProfile.Skinning.Chatv2.TabSelectorColor
---@field TabTextColor NRSKNUI.DBProfile.Skinning.Chatv2.TabTextColor
---@field TabTextColorMode string
---@field TimestampColor NRSKNUI.DBProfile.Skinning.Chatv2.TimestampColor
---@field TimestampColorEnabled boolean
---@field TimestampFormat string
---@field UseLocalTime boolean
---@field Width number
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.Skinning.Chatv2.Backdrop
---@field [string] any
---@field BorderColor table
---@field Color table
---@field Enabled boolean
---@field UseGlobalBackdrop boolean
---@field UseGlobalBorder boolean

---@class NRSKNUI.DBProfile.Skinning.Chatv2.EditBox
---@field [string] any
---@field BackdropColor table
---@field BorderColor table
---@field UseGlobalBackdrop boolean
---@field UseGlobalBorder boolean

---@class NRSKNUI.DBProfile.Skinning.Chatv2.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.Skinning.Chatv2.TabBackdrop
---@field [string] any
---@field BorderColor table
---@field Color table
---@field Enabled boolean
---@field UseGlobalBackdrop boolean
---@field UseGlobalBorder boolean

---@class NRSKNUI.DBProfile.Skinning.Chatv2.TabSelectedTextColor
---@field [string] any
---@field b number
---@field g number
---@field r number

---@class NRSKNUI.DBProfile.Skinning.Chatv2.TabSelectorColor
---@field [string] any
---@field b number
---@field g number
---@field r number

---@class NRSKNUI.DBProfile.Skinning.Chatv2.TabTextColor
---@field [string] any
---@field b number
---@field g number
---@field r number

---@class NRSKNUI.DBProfile.Skinning.Chatv2.TimestampColor
---@field [string] any
---@field b number
---@field g number
---@field r number

---@class NRSKNUI.DBProfile.Skinning.DetailsBackdrop
---@field [string] any
---@field Enabled boolean
---@field backdrops NRSKNUI.DBProfile.Skinning.DetailsBackdrop.backdrops

---@class NRSKNUI.DBProfile.Skinning.DetailsBackdrop.backdrops
---@field [string] any
---@field [number] any

---@class NRSKNUI.DBProfile.Skinning.MicroMenu
---@field [string] any
---@field BackdropBorderColor table
---@field BackdropColor table
---@field BackdropSpacing number
---@field ButtonHeight number
---@field ButtonSpacing number
---@field ButtonWidth number
---@field Enabled boolean
---@field Mouseover NRSKNUI.DBProfile.Skinning.MicroMenu.Mouseover
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field ShowBackdrop boolean
---@field Strata string
---@field UseGlobalBackdrop boolean
---@field UseGlobalBorder boolean
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.Skinning.MicroMenu.Mouseover
---@field [string] any
---@field Alpha number
---@field Enabled boolean
---@field FadeInDuration number
---@field FadeOutDuration number

---@class NRSKNUI.DBProfile.Skinning.Minimap
---@field [string] any
---@field AddOnComp NRSKNUI.DBProfile.Skinning.Minimap.AddOnComp
---@field Border NRSKNUI.DBProfile.Skinning.Minimap.Border
---@field BugSack NRSKNUI.DBProfile.Skinning.Minimap.BugSack
---@field Enabled boolean
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.Skinning.Minimap.FontShadow
---@field InstanceDifficulty NRSKNUI.DBProfile.Skinning.Minimap.InstanceDifficulty
---@field LandingPage NRSKNUI.DBProfile.Skinning.Minimap.LandingPage
---@field Mail NRSKNUI.DBProfile.Skinning.Minimap.Mail
---@field Position NRSKNUI.DBProfile.Skinning.Minimap.Position
---@field QueueStatus NRSKNUI.DBProfile.Skinning.Minimap.QueueStatus
---@field Scale number
---@field Size number

---@class NRSKNUI.DBProfile.Skinning.Minimap.AddOnComp
---@field [string] any
---@field Anchor string
---@field Enabled boolean
---@field Size number
---@field X number
---@field Y number

---@class NRSKNUI.DBProfile.Skinning.Minimap.Border
---@field [string] any
---@field Color table
---@field Thickness number

---@class NRSKNUI.DBProfile.Skinning.Minimap.BugSack
---@field [string] any
---@field Anchor string
---@field Enabled boolean
---@field Size number
---@field X number
---@field Y number

---@class NRSKNUI.DBProfile.Skinning.Minimap.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.Skinning.Minimap.InstanceDifficulty
---@field [string] any
---@field Anchor string
---@field Enabled boolean
---@field Scale number
---@field X number
---@field Y number

---@class NRSKNUI.DBProfile.Skinning.Minimap.LandingPage
---@field [string] any
---@field Anchor string
---@field Enabled boolean
---@field Size number
---@field X number
---@field Y number

---@class NRSKNUI.DBProfile.Skinning.Minimap.Mail
---@field [string] any
---@field Anchor string
---@field Enabled boolean
---@field Scale number
---@field X number
---@field Y number

---@class NRSKNUI.DBProfile.Skinning.Minimap.Position
---@field [string] any
---@field AnchorFrom string
---@field AnchorTo string
---@field X number
---@field Y number

---@class NRSKNUI.DBProfile.Skinning.Minimap.QueueStatus
---@field [string] any
---@field Anchor string
---@field Enabled boolean
---@field Scale number
---@field X number
---@field Y number

---@class NRSKNUI.DBProfile.Skinning.Tooltips
---@field [string] any
---@field BackgroundColor table
---@field BorderColor table
---@field Enabled boolean
---@field FontFace string
---@field FontOutline string
---@field FontShadow NRSKNUI.DBProfile.Skinning.Tooltips.FontShadow
---@field GuildNameColor table
---@field GuildRankColor table
---@field HeaderTextSize number
---@field HideInCombat boolean
---@field HideInCombatTypes NRSKNUI.DBProfile.Skinning.Tooltips.HideInCombatTypes
---@field HideThreatLine boolean
---@field MinionColor table
---@field Mod string
---@field NameRealmColor table
---@field Position NorskenCore.Position
---@field ShowAuraContainerSpellID boolean
---@field ShowItemQualityBorder boolean
---@field ShowMountInfo boolean
---@field ShowStatusBar boolean
---@field SkinAuraContainer boolean
---@field StatusBarTexture string
---@field TextSize number
---@field TextSmallSize number
---@field UseGlobalBackdrop boolean
---@field UseGlobalBar boolean
---@field UseGlobalBorder boolean

---@class NRSKNUI.DBProfile.Skinning.Tooltips.FontShadow
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field OffsetX number
---@field OffsetY number

---@class NRSKNUI.DBProfile.Skinning.Tooltips.HideInCombatTypes
---@field [string] any
---@field Auras boolean
---@field Items boolean
---@field Spells boolean
---@field Units boolean

---@class NRSKNUI.DBProfile.Skinning.UICleanup
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.Skinning.UIWidgets
---@field [string] any
---@field Enabled boolean
---@field FontFace string
---@field FontOutline string
---@field StatusBar NRSKNUI.DBProfile.Skinning.UIWidgets.StatusBar
---@field TextWidget NRSKNUI.DBProfile.Skinning.UIWidgets.TextWidget

---@class NRSKNUI.DBProfile.Skinning.UIWidgets.StatusBar
---@field [string] any
---@field BackdropColor table
---@field BarTextSize number
---@field BorderColor table
---@field Enabled boolean
---@field LabelSize number
---@field StripTextures boolean
---@field StyleBarText boolean
---@field StyleLabel boolean
---@field Width number

---@class NRSKNUI.DBProfile.Skinning.UIWidgets.TextWidget
---@field [string] any
---@field Enabled boolean
---@field Size number
---@field StyleText boolean
---@field Width number

---@class NRSKNUI.DBProfile.TitleProgress
---@field [string] any
---@field CannotProgressColor table
---@field CompletedColor table
---@field Enabled boolean
---@field Gladiator boolean
---@field Legend boolean
---@field ProgressingColor table
---@field Strategist boolean

---@class NRSKNUI.DBProfile.UIScale
---@field [string] any
---@field Enabled boolean
---@field Scale number

---@class NRSKNUI.DBProfile.UnitFrames
---@field [string] any
---@field Enabled boolean
---@field General NRSKNUI.DBProfile.UnitFrames.General
---@field HideBlizzardRaidFrames boolean
---@field TagSettings NRSKNUI.DBProfile.UnitFrames.TagSettings
---@field Units NRSKNUI.DBProfile.UnitFrames.Units

---@class NRSKNUI.DBProfile.UnitFrames.General
---@field [string] any
---@field BackgroundTexture string
---@field CastbarColorByClass boolean
---@field CastbarColorImportant boolean
---@field ColorByClass boolean
---@field ColorByPower boolean
---@field Colors NRSKNUI.DBProfile.UnitFrames.General.Colors
---@field DamageAbsorb NRSKNUI.DBProfile.UnitFrames.General.DamageAbsorb
---@field Dispel NRSKNUI.DBProfile.UnitFrames.General.Dispel
---@field FontFace string
---@field FontOutline string
---@field ForegroundAlphaWhenColorByClass number
---@field HealAbsorb NRSKNUI.DBProfile.UnitFrames.General.HealAbsorb
---@field HealPrediction NRSKNUI.DBProfile.UnitFrames.General.HealPrediction
---@field Highlight NRSKNUI.DBProfile.UnitFrames.General.Highlight
---@field Layers NRSKNUI.DBProfile.UnitFrames.General.Layers
---@field Range NRSKNUI.DBProfile.UnitFrames.General.Range
---@field SafeZone NRSKNUI.DBProfile.UnitFrames.General.SafeZone
---@field Smooth boolean
---@field SparkColor table
---@field SparkScale number
---@field SparkTexture string
---@field SparkWidth number
---@field StatusBarTexture string
---@field TempLoss NRSKNUI.DBProfile.UnitFrames.General.TempLoss
---@field UseGlobalBar boolean
---@field UseGlobalSpark boolean

---@class NRSKNUI.DBProfile.UnitFrames.General.Colors
---@field [string] any
---@field Background table
---@field BackgroundWhenColorByClass table
---@field Castbar table
---@field CastbarBackground table
---@field CastbarFail table
---@field CastbarImportant table
---@field CastbarNonInterruptible table
---@field Foreground table
---@field Power table

---@class NRSKNUI.DBProfile.UnitFrames.General.DamageAbsorb
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field StatusBarTexture string
---@field UseGlobalBar boolean

---@class NRSKNUI.DBProfile.UnitFrames.General.Dispel
---@field [string] any
---@field Alpha number
---@field Attach string
---@field BorderSize number
---@field Enabled boolean
---@field IconPosition NRSKNUI.DBProfile.UnitFrames.General.Dispel.IconPosition
---@field IconSize number
---@field IgnoreTypes NRSKNUI.DBProfile.UnitFrames.General.Dispel.IgnoreTypes
---@field ShowIcon boolean
---@field ShowWithoutDispelType boolean
---@field Source string
---@field Style string

---@class NRSKNUI.DBProfile.UnitFrames.General.Dispel.IconPosition
---@field [string] any
---@field AnchorFrom string
---@field AnchorTo string
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.UnitFrames.General.Dispel.IgnoreTypes
---@field [string] any

---@class NRSKNUI.DBProfile.UnitFrames.General.HealAbsorb
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field StatusBarTexture string
---@field UseGlobalBar boolean

---@class NRSKNUI.DBProfile.UnitFrames.General.HealPrediction
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field StatusBarTexture string
---@field UseGlobalBar boolean

---@class NRSKNUI.DBProfile.UnitFrames.General.Highlight
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field StatusBarTexture string
---@field UseGlobalBar boolean

---@class NRSKNUI.DBProfile.UnitFrames.General.Layers
---@field [string] any
---@field Border number
---@field Buffs number
---@field Castbar number
---@field DamageAbsorb number
---@field Debuffs number
---@field Defensives number
---@field Dispel number
---@field HealAbsorb number
---@field HealPrediction number
---@field Highlight number
---@field IndicatorIcons number
---@field IndicatorTints number
---@field Power number
---@field RaidMark number
---@field Status number
---@field Tags number

---@class NRSKNUI.DBProfile.UnitFrames.General.Range
---@field [string] any
---@field Enabled boolean
---@field InsideAlpha number
---@field OutsideAlpha number

---@class NRSKNUI.DBProfile.UnitFrames.General.SafeZone
---@field [string] any
---@field Color table
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.General.TempLoss
---@field [string] any
---@field Color table
---@field Enabled boolean
---@field StatusBarTexture string
---@field UseGlobalBar boolean

---@class NRSKNUI.DBProfile.UnitFrames.TagSettings
---@field [string] any
---@field Separator string
---@field UpdateInterval number

---@class NRSKNUI.DBProfile.UnitFrames.Units
---@field [string] any
---@field arena NRSKNUI.DBProfile.UnitFrames.Units.arena
---@field arenaParty NRSKNUI.DBProfile.UnitFrames.Units.arenaParty
---@field boss NRSKNUI.DBProfile.UnitFrames.Units.boss
---@field focus NRSKNUI.DBProfile.UnitFrames.Units.focus
---@field focustarget NRSKNUI.DBProfile.UnitFrames.Units.focustarget
---@field party NRSKNUI.DBProfile.UnitFrames.Units.party
---@field pet NRSKNUI.DBProfile.UnitFrames.Units.pet
---@field pettarget NRSKNUI.DBProfile.UnitFrames.Units.pettarget
---@field player NRSKNUI.DBProfile.UnitFrames.Units.player
---@field raid1 NRSKNUI.DBProfile.UnitFrames.Units.raid1
---@field raid2 NRSKNUI.DBProfile.UnitFrames.Units.raid2
---@field raid3 NRSKNUI.DBProfile.UnitFrames.Units.raid3
---@field target NRSKNUI.DBProfile.UnitFrames.Units.target
---@field targettarget NRSKNUI.DBProfile.UnitFrames.Units.targettarget

---@class NRSKNUI.DBProfile.UnitFrames.Units.arena
---@field [string] any
---@field Auras NRSKNUI.DBProfile.UnitFrames.Units.arena.Auras
---@field Castbar NRSKNUI.DBProfile.UnitFrames.Units.arena.Castbar
---@field DR NRSKNUI.DBProfile.UnitFrames.Units.arena.DR
---@field Enabled boolean
---@field GrowthDirection string
---@field Height number
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Power NRSKNUI.DBProfile.UnitFrames.Units.arena.Power
---@field Spacing number
---@field Spec NRSKNUI.DBProfile.UnitFrames.Units.arena.Spec
---@field Tags NRSKNUI.DBProfile.UnitFrames.Units.arena.Tags
---@field Trinket NRSKNUI.DBProfile.UnitFrames.Units.arena.Trinket
---@field Width number
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.UnitFrames.Units.arena.Auras
---@field [string] any
---@field Buffs NRSKNUI.DBProfile.UnitFrames.Units.arena.Auras.Buffs
---@field Debuffs NRSKNUI.DBProfile.UnitFrames.Units.arena.Auras.Debuffs

---@class NRSKNUI.DBProfile.UnitFrames.Units.arena.Auras.Buffs
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.arena.Auras.Debuffs
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.arena.Castbar
---@field [string] any
---@field Position NorskenCore.Position

---@class NRSKNUI.DBProfile.UnitFrames.Units.arena.DR
---@field [string] any
---@field ColorBorder boolean
---@field Enabled boolean
---@field ImmuneColor table
---@field Position NorskenCore.Position
---@field RunningColor table
---@field ShowImmuneIcon boolean
---@field Size number

---@class NRSKNUI.DBProfile.UnitFrames.Units.arena.Power
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.arena.Spec
---@field [string] any
---@field Enabled boolean
---@field Position NorskenCore.Position
---@field Size number

---@class NRSKNUI.DBProfile.UnitFrames.Units.arena.Tags
---@field [string] any
---@field TagOne NRSKNUI.DBProfile.UnitFrames.Units.arena.Tags.TagOne

---@class NRSKNUI.DBProfile.UnitFrames.Units.arena.Tags.TagOne
---@field [string] any
---@field Tag string

---@class NRSKNUI.DBProfile.UnitFrames.Units.arena.Trinket
---@field [string] any
---@field Enabled boolean
---@field Position NorskenCore.Position
---@field Size number

---@class NRSKNUI.DBProfile.UnitFrames.Units.arenaParty
---@field [string] any
---@field Auras NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Auras
---@field Castbar NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Castbar
---@field Enabled boolean
---@field Group NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Group
---@field Height number
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Power NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Power
---@field Tags NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Tags
---@field Trinket NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Trinket
---@field Width number
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Auras
---@field [string] any
---@field Buffs NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Auras.Buffs
---@field Debuffs NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Auras.Debuffs

---@class NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Auras.Buffs
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Auras.Debuffs
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Castbar
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Group
---@field [string] any
---@field GrowthDirection string
---@field HorizontalSpacing number
---@field RoleOrder table
---@field ShowPlayer boolean
---@field SortBy string
---@field SortDirection string
---@field SortMethod string
---@field StartFromCenter boolean
---@field VerticalSpacing number

---@class NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Power
---@field [string] any
---@field Classes NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Power.Classes
---@field Enabled boolean
---@field Roles NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Power.Roles

---@class NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Power.Classes
---@field [string] any

---@class NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Power.Roles
---@field [string] any
---@field DAMAGER boolean
---@field HEALER boolean
---@field TANK boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Tags
---@field [string] any
---@field TagOne NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Tags.TagOne

---@class NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Tags.TagOne
---@field [string] any
---@field Tag string

---@class NRSKNUI.DBProfile.UnitFrames.Units.arenaParty.Trinket
---@field [string] any
---@field Enabled boolean
---@field Position NorskenCore.Position
---@field Size number

---@class NRSKNUI.DBProfile.UnitFrames.Units.boss
---@field [string] any
---@field Auras NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras
---@field Castbar NRSKNUI.DBProfile.UnitFrames.Units.boss.Castbar
---@field GrowthDirection string
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Power NRSKNUI.DBProfile.UnitFrames.Units.boss.Power
---@field Spacing number
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras
---@field [string] any
---@field Buffs NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras.Buffs
---@field Debuffs NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras.Debuffs

---@class NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras.Buffs
---@field [string] any
---@field Layout NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras.Buffs.Layout
---@field Position NorskenCore.Position
---@field Style NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras.Buffs.Style
---@field Trigger NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras.Buffs.Trigger
---@field maxFrameCount number
---@field previewLimit number

---@class NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras.Buffs.Layout
---@field [string] any
---@field GridType string
---@field GridWidth number

---@class NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras.Buffs.Style
---@field [string] any
---@field Height number
---@field Width number

---@class NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras.Buffs.Trigger
---@field [string] any
---@field Preset string
---@field Type string

---@class NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras.Debuffs
---@field [string] any
---@field Layout NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras.Debuffs.Layout
---@field Position NorskenCore.Position
---@field Style NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras.Debuffs.Style
---@field Trigger NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras.Debuffs.Trigger
---@field maxFrameCount number
---@field previewLimit number

---@class NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras.Debuffs.Layout
---@field [string] any
---@field GridType string
---@field GridWidth number

---@class NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras.Debuffs.Style
---@field [string] any
---@field Height number
---@field Width number

---@class NRSKNUI.DBProfile.UnitFrames.Units.boss.Auras.Debuffs.Trigger
---@field [string] any
---@field Preset string
---@field Type string

---@class NRSKNUI.DBProfile.UnitFrames.Units.boss.Castbar
---@field [string] any
---@field Position NorskenCore.Position

---@class NRSKNUI.DBProfile.UnitFrames.Units.boss.Power
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.focus
---@field [string] any
---@field Auras NRSKNUI.DBProfile.UnitFrames.Units.focus.Auras
---@field Castbar NRSKNUI.DBProfile.UnitFrames.Units.focus.Castbar
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Power NRSKNUI.DBProfile.UnitFrames.Units.focus.Power
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.UnitFrames.Units.focus.Auras
---@field [string] any
---@field Buffs NRSKNUI.DBProfile.UnitFrames.Units.focus.Auras.Buffs
---@field Debuffs NRSKNUI.DBProfile.UnitFrames.Units.focus.Auras.Debuffs

---@class NRSKNUI.DBProfile.UnitFrames.Units.focus.Auras.Buffs
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.focus.Auras.Debuffs
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.focus.Castbar
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.focus.Power
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.focustarget
---@field [string] any
---@field Auras NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Auras
---@field Castbar NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Castbar
---@field Height number
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Power NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Power
---@field Tags NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Tags
---@field Width number
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Auras
---@field [string] any
---@field Buffs NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Auras.Buffs
---@field Debuffs NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Auras.Debuffs

---@class NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Auras.Buffs
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Auras.Debuffs
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Castbar
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Power
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Tags
---@field [string] any
---@field TagOne NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Tags.TagOne
---@field TagThree NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Tags.TagThree
---@field TagTwo NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Tags.TagTwo

---@class NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Tags.TagOne
---@field [string] any
---@field BoundTo string
---@field Position NorskenCore.Position

---@class NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Tags.TagThree
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.focustarget.Tags.TagTwo
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.party
---@field [string] any
---@field Auras NRSKNUI.DBProfile.UnitFrames.Units.party.Auras
---@field Castbar NRSKNUI.DBProfile.UnitFrames.Units.party.Castbar
---@field Dispel NRSKNUI.DBProfile.UnitFrames.Units.party.Dispel
---@field Group NRSKNUI.DBProfile.UnitFrames.Units.party.Group
---@field Height number
---@field Indicators NRSKNUI.DBProfile.UnitFrames.Units.party.Indicators
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Power NRSKNUI.DBProfile.UnitFrames.Units.party.Power
---@field Tags NRSKNUI.DBProfile.UnitFrames.Units.party.Tags
---@field Width number
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Auras
---@field [string] any
---@field Buffs NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Buffs
---@field Debuffs NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Debuffs
---@field Defensives NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Defensives

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Buffs
---@field [string] any
---@field Layout NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Buffs.Layout
---@field Position NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Buffs.Position
---@field Style NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Buffs.Style
---@field Trigger NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Buffs.Trigger
---@field maxFrameCount number
---@field previewLimit number

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Buffs.Layout
---@field [string] any
---@field GridWidth number

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Buffs.Position
---@field [string] any
---@field AnchorTo string
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Buffs.Style
---@field [string] any
---@field Height number
---@field Width number

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Buffs.Trigger
---@field [string] any
---@field Preset string
---@field Type string

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Debuffs
---@field [string] any
---@field Position NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Debuffs.Position
---@field Style NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Debuffs.Style
---@field Trigger NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Debuffs.Trigger
---@field maxFrameCount number
---@field previewLimit number

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Debuffs.Position
---@field [string] any
---@field AnchorTo string
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Debuffs.Style
---@field [string] any
---@field Height number
---@field Width number

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Debuffs.Trigger
---@field [string] any
---@field Preset string
---@field Type string

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Auras.Defensives
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Castbar
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Dispel
---@field [string] any
---@field UseGlobal boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Group
---@field [string] any
---@field GrowthDirection string
---@field HorizontalSpacing number
---@field RoleOrder table
---@field ShowPlayer boolean
---@field SortBy string
---@field SortDirection string
---@field SortMethod string
---@field StartFromCenter boolean
---@field VerticalSpacing number
---@field Visibility string

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Indicators
---@field [string] any
---@field Leader NRSKNUI.DBProfile.UnitFrames.Units.party.Indicators.Leader
---@field Phase NRSKNUI.DBProfile.UnitFrames.Units.party.Indicators.Phase
---@field RaidIcon NRSKNUI.DBProfile.UnitFrames.Units.party.Indicators.RaidIcon
---@field ReadyCheck NRSKNUI.DBProfile.UnitFrames.Units.party.Indicators.ReadyCheck
---@field Resurrect NRSKNUI.DBProfile.UnitFrames.Units.party.Indicators.Resurrect
---@field Role NRSKNUI.DBProfile.UnitFrames.Units.party.Indicators.Role
---@field Summon NRSKNUI.DBProfile.UnitFrames.Units.party.Indicators.Summon

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Indicators.Leader
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Indicators.Phase
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Indicators.RaidIcon
---@field [string] any
---@field Size number

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Indicators.ReadyCheck
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Indicators.Resurrect
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Indicators.Role
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Indicators.Summon
---@field [string] any
---@field Enabled boolean
---@field Position NorskenCore.Position

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Power
---@field [string] any
---@field Classes NRSKNUI.DBProfile.UnitFrames.Units.party.Power.Classes
---@field Enabled boolean
---@field Roles NRSKNUI.DBProfile.UnitFrames.Units.party.Power.Roles

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Power.Classes
---@field [string] any

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Power.Roles
---@field [string] any
---@field DAMAGER boolean
---@field HEALER boolean
---@field TANK boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Tags
---@field [string] any
---@field TagOne NRSKNUI.DBProfile.UnitFrames.Units.party.Tags.TagOne
---@field TagThree NRSKNUI.DBProfile.UnitFrames.Units.party.Tags.TagThree
---@field TagTwo NRSKNUI.DBProfile.UnitFrames.Units.party.Tags.TagTwo

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Tags.TagOne
---@field [string] any
---@field Position NorskenCore.Position

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Tags.TagThree
---@field [string] any
---@field Enabled boolean
---@field Position NorskenCore.Position
---@field Tag string

---@class NRSKNUI.DBProfile.UnitFrames.Units.party.Tags.TagTwo
---@field [string] any
---@field Position NorskenCore.Position
---@field Tag string

---@class NRSKNUI.DBProfile.UnitFrames.Units.pet
---@field [string] any
---@field Auras NRSKNUI.DBProfile.UnitFrames.Units.pet.Auras
---@field Height number
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Power NRSKNUI.DBProfile.UnitFrames.Units.pet.Power
---@field Tags NRSKNUI.DBProfile.UnitFrames.Units.pet.Tags
---@field Width number
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.UnitFrames.Units.pet.Auras
---@field [string] any
---@field Buffs NRSKNUI.DBProfile.UnitFrames.Units.pet.Auras.Buffs
---@field Debuffs NRSKNUI.DBProfile.UnitFrames.Units.pet.Auras.Debuffs

---@class NRSKNUI.DBProfile.UnitFrames.Units.pet.Auras.Buffs
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.pet.Auras.Debuffs
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.pet.Power
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.pet.Tags
---@field [string] any
---@field TagOne NRSKNUI.DBProfile.UnitFrames.Units.pet.Tags.TagOne
---@field TagThree NRSKNUI.DBProfile.UnitFrames.Units.pet.Tags.TagThree
---@field TagTwo NRSKNUI.DBProfile.UnitFrames.Units.pet.Tags.TagTwo

---@class NRSKNUI.DBProfile.UnitFrames.Units.pet.Tags.TagOne
---@field [string] any
---@field BoundTo string
---@field Position NorskenCore.Position

---@class NRSKNUI.DBProfile.UnitFrames.Units.pet.Tags.TagThree
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.pet.Tags.TagTwo
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.pettarget
---@field [string] any
---@field Auras NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Auras
---@field Castbar NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Castbar
---@field Height number
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Power NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Power
---@field Tags NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Tags
---@field Width number
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Auras
---@field [string] any
---@field Buffs NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Auras.Buffs
---@field Debuffs NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Auras.Debuffs

---@class NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Auras.Buffs
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Auras.Debuffs
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Castbar
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Power
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Tags
---@field [string] any
---@field TagOne NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Tags.TagOne
---@field TagThree NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Tags.TagThree
---@field TagTwo NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Tags.TagTwo

---@class NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Tags.TagOne
---@field [string] any
---@field BoundTo string
---@field Position NorskenCore.Position

---@class NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Tags.TagThree
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.pettarget.Tags.TagTwo
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.player
---@field [string] any
---@field Auras NRSKNUI.DBProfile.UnitFrames.Units.player.Auras
---@field Castbar NRSKNUI.DBProfile.UnitFrames.Units.player.Castbar
---@field Indicators NRSKNUI.DBProfile.UnitFrames.Units.player.Indicators
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Power NRSKNUI.DBProfile.UnitFrames.Units.player.Power
---@field Tags NRSKNUI.DBProfile.UnitFrames.Units.player.Tags
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.UnitFrames.Units.player.Auras
---@field [string] any
---@field Buffs NRSKNUI.DBProfile.UnitFrames.Units.player.Auras.Buffs
---@field Debuffs NRSKNUI.DBProfile.UnitFrames.Units.player.Auras.Debuffs

---@class NRSKNUI.DBProfile.UnitFrames.Units.player.Auras.Buffs
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.player.Auras.Debuffs
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.player.Castbar
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.player.Indicators
---@field [string] any
---@field Combat NRSKNUI.DBProfile.UnitFrames.Units.player.Indicators.Combat
---@field Leader NRSKNUI.DBProfile.UnitFrames.Units.player.Indicators.Leader
---@field Resting NRSKNUI.DBProfile.UnitFrames.Units.player.Indicators.Resting
---@field Summon NRSKNUI.DBProfile.UnitFrames.Units.player.Indicators.Summon

---@class NRSKNUI.DBProfile.UnitFrames.Units.player.Indicators.Combat
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.player.Indicators.Leader
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.player.Indicators.Resting
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.player.Indicators.Summon
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.player.Power
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.player.Tags
---@field [string] any
---@field TagOne NRSKNUI.DBProfile.UnitFrames.Units.player.Tags.TagOne
---@field TagThree NRSKNUI.DBProfile.UnitFrames.Units.player.Tags.TagThree

---@class NRSKNUI.DBProfile.UnitFrames.Units.player.Tags.TagOne
---@field [string] any
---@field Color table
---@field Tag string

---@class NRSKNUI.DBProfile.UnitFrames.Units.player.Tags.TagThree
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1
---@field [string] any
---@field Auras NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras
---@field Castbar NRSKNUI.DBProfile.UnitFrames.Units.raid1.Castbar
---@field Dispel NRSKNUI.DBProfile.UnitFrames.Units.raid1.Dispel
---@field Group NRSKNUI.DBProfile.UnitFrames.Units.raid1.Group
---@field Height number
---@field Indicators NRSKNUI.DBProfile.UnitFrames.Units.raid1.Indicators
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Power NRSKNUI.DBProfile.UnitFrames.Units.raid1.Power
---@field Tags NRSKNUI.DBProfile.UnitFrames.Units.raid1.Tags
---@field Width number
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras
---@field [string] any
---@field Buffs NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Buffs
---@field Debuffs NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Debuffs
---@field Defensives NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Defensives

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Buffs
---@field [string] any
---@field Layout NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Buffs.Layout
---@field Position NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Buffs.Position
---@field Style NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Buffs.Style
---@field Trigger NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Buffs.Trigger
---@field maxFrameCount number
---@field previewLimit number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Buffs.Layout
---@field [string] any
---@field GridWidth number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Buffs.Position
---@field [string] any
---@field AnchorTo string
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Buffs.Style
---@field [string] any
---@field Height number
---@field Width number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Buffs.Trigger
---@field [string] any
---@field Preset string
---@field Type string

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Debuffs
---@field [string] any
---@field Position NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Debuffs.Position
---@field Style NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Debuffs.Style
---@field Trigger NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Debuffs.Trigger
---@field maxFrameCount number
---@field previewLimit number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Debuffs.Position
---@field [string] any
---@field AnchorTo string
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Debuffs.Style
---@field [string] any
---@field Height number
---@field Width number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Debuffs.Trigger
---@field [string] any
---@field Preset string
---@field Type string

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Auras.Defensives
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Castbar
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Dispel
---@field [string] any
---@field UseGlobal boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Group
---@field [string] any
---@field AutoGroups boolean
---@field GroupGrowthDirection string
---@field GroupSpacing number
---@field GroupsPerRowColumn number
---@field GrowthDirection string
---@field HorizontalSpacing number
---@field NumGroups number
---@field RoleOrder table
---@field ShowPlayer boolean
---@field SortBy string
---@field SortDirection string
---@field SortMethod string
---@field StartFromCenter boolean
---@field VerticalSpacing number
---@field Visibility string

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Indicators
---@field [string] any
---@field Leader NRSKNUI.DBProfile.UnitFrames.Units.raid1.Indicators.Leader
---@field Phase NRSKNUI.DBProfile.UnitFrames.Units.raid1.Indicators.Phase
---@field RaidIcon NRSKNUI.DBProfile.UnitFrames.Units.raid1.Indicators.RaidIcon
---@field ReadyCheck NRSKNUI.DBProfile.UnitFrames.Units.raid1.Indicators.ReadyCheck
---@field Resurrect NRSKNUI.DBProfile.UnitFrames.Units.raid1.Indicators.Resurrect
---@field Role NRSKNUI.DBProfile.UnitFrames.Units.raid1.Indicators.Role
---@field Summon NRSKNUI.DBProfile.UnitFrames.Units.raid1.Indicators.Summon

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Indicators.Leader
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Indicators.Phase
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Indicators.RaidIcon
---@field [string] any
---@field Size number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Indicators.ReadyCheck
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Indicators.Resurrect
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Indicators.Role
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Indicators.Summon
---@field [string] any
---@field Enabled boolean
---@field Position NorskenCore.Position

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Power
---@field [string] any
---@field Classes NRSKNUI.DBProfile.UnitFrames.Units.raid1.Power.Classes
---@field Enabled boolean
---@field Roles NRSKNUI.DBProfile.UnitFrames.Units.raid1.Power.Roles

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Power.Classes
---@field [string] any

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Power.Roles
---@field [string] any
---@field DAMAGER boolean
---@field HEALER boolean
---@field TANK boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Tags
---@field [string] any
---@field TagOne NRSKNUI.DBProfile.UnitFrames.Units.raid1.Tags.TagOne
---@field TagThree NRSKNUI.DBProfile.UnitFrames.Units.raid1.Tags.TagThree
---@field TagTwo NRSKNUI.DBProfile.UnitFrames.Units.raid1.Tags.TagTwo

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Tags.TagOne
---@field [string] any
---@field Position NorskenCore.Position

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Tags.TagThree
---@field [string] any
---@field Enabled boolean
---@field Position NorskenCore.Position
---@field Tag string

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid1.Tags.TagTwo
---@field [string] any
---@field Position NorskenCore.Position
---@field Tag string

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2
---@field [string] any
---@field Auras NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras
---@field Castbar NRSKNUI.DBProfile.UnitFrames.Units.raid2.Castbar
---@field Dispel NRSKNUI.DBProfile.UnitFrames.Units.raid2.Dispel
---@field Group NRSKNUI.DBProfile.UnitFrames.Units.raid2.Group
---@field Height number
---@field Indicators NRSKNUI.DBProfile.UnitFrames.Units.raid2.Indicators
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Power NRSKNUI.DBProfile.UnitFrames.Units.raid2.Power
---@field Tags NRSKNUI.DBProfile.UnitFrames.Units.raid2.Tags
---@field Width number
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras
---@field [string] any
---@field Buffs NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Buffs
---@field Debuffs NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Debuffs
---@field Defensives NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Defensives

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Buffs
---@field [string] any
---@field Layout NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Buffs.Layout
---@field Position NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Buffs.Position
---@field Style NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Buffs.Style
---@field Trigger NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Buffs.Trigger
---@field maxFrameCount number
---@field previewLimit number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Buffs.Layout
---@field [string] any
---@field GridWidth number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Buffs.Position
---@field [string] any
---@field AnchorTo string
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Buffs.Style
---@field [string] any
---@field Height number
---@field Width number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Buffs.Trigger
---@field [string] any
---@field Preset string
---@field Type string

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Debuffs
---@field [string] any
---@field Position NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Debuffs.Position
---@field Style NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Debuffs.Style
---@field Trigger NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Debuffs.Trigger
---@field maxFrameCount number
---@field previewLimit number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Debuffs.Position
---@field [string] any
---@field AnchorTo string
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Debuffs.Style
---@field [string] any
---@field Height number
---@field Width number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Debuffs.Trigger
---@field [string] any
---@field Preset string
---@field Type string

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Auras.Defensives
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Castbar
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Dispel
---@field [string] any
---@field UseGlobal boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Group
---@field [string] any
---@field AutoGroups boolean
---@field GroupGrowthDirection string
---@field GroupSpacing number
---@field GroupsPerRowColumn number
---@field GrowthDirection string
---@field HorizontalSpacing number
---@field NumGroups number
---@field RoleOrder table
---@field ShowPlayer boolean
---@field SortBy string
---@field SortDirection string
---@field SortMethod string
---@field StartFromCenter boolean
---@field VerticalSpacing number
---@field Visibility string

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Indicators
---@field [string] any
---@field Leader NRSKNUI.DBProfile.UnitFrames.Units.raid2.Indicators.Leader
---@field Phase NRSKNUI.DBProfile.UnitFrames.Units.raid2.Indicators.Phase
---@field RaidIcon NRSKNUI.DBProfile.UnitFrames.Units.raid2.Indicators.RaidIcon
---@field ReadyCheck NRSKNUI.DBProfile.UnitFrames.Units.raid2.Indicators.ReadyCheck
---@field Resurrect NRSKNUI.DBProfile.UnitFrames.Units.raid2.Indicators.Resurrect
---@field Role NRSKNUI.DBProfile.UnitFrames.Units.raid2.Indicators.Role
---@field Summon NRSKNUI.DBProfile.UnitFrames.Units.raid2.Indicators.Summon

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Indicators.Leader
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Indicators.Phase
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Indicators.RaidIcon
---@field [string] any
---@field Size number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Indicators.ReadyCheck
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Indicators.Resurrect
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Indicators.Role
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Indicators.Summon
---@field [string] any
---@field Enabled boolean
---@field Position NorskenCore.Position

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Power
---@field [string] any
---@field Classes NRSKNUI.DBProfile.UnitFrames.Units.raid2.Power.Classes
---@field Enabled boolean
---@field Roles NRSKNUI.DBProfile.UnitFrames.Units.raid2.Power.Roles

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Power.Classes
---@field [string] any

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Power.Roles
---@field [string] any
---@field DAMAGER boolean
---@field HEALER boolean
---@field TANK boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Tags
---@field [string] any
---@field TagOne NRSKNUI.DBProfile.UnitFrames.Units.raid2.Tags.TagOne
---@field TagThree NRSKNUI.DBProfile.UnitFrames.Units.raid2.Tags.TagThree
---@field TagTwo NRSKNUI.DBProfile.UnitFrames.Units.raid2.Tags.TagTwo

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Tags.TagOne
---@field [string] any
---@field Position NorskenCore.Position

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Tags.TagThree
---@field [string] any
---@field Enabled boolean
---@field Position NorskenCore.Position
---@field Tag string

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid2.Tags.TagTwo
---@field [string] any
---@field Position NorskenCore.Position
---@field Tag string

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3
---@field [string] any
---@field Auras NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras
---@field Castbar NRSKNUI.DBProfile.UnitFrames.Units.raid3.Castbar
---@field Dispel NRSKNUI.DBProfile.UnitFrames.Units.raid3.Dispel
---@field Group NRSKNUI.DBProfile.UnitFrames.Units.raid3.Group
---@field Height number
---@field Indicators NRSKNUI.DBProfile.UnitFrames.Units.raid3.Indicators
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Power NRSKNUI.DBProfile.UnitFrames.Units.raid3.Power
---@field Tags NRSKNUI.DBProfile.UnitFrames.Units.raid3.Tags
---@field Width number
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras
---@field [string] any
---@field Buffs NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Buffs
---@field Debuffs NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Debuffs
---@field Defensives NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Defensives

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Buffs
---@field [string] any
---@field Layout NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Buffs.Layout
---@field Position NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Buffs.Position
---@field Style NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Buffs.Style
---@field Trigger NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Buffs.Trigger
---@field maxFrameCount number
---@field previewLimit number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Buffs.Layout
---@field [string] any
---@field GridWidth number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Buffs.Position
---@field [string] any
---@field AnchorTo string
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Buffs.Style
---@field [string] any
---@field Height number
---@field Width number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Buffs.Trigger
---@field [string] any
---@field Preset string
---@field Type string

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Debuffs
---@field [string] any
---@field Position NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Debuffs.Position
---@field Style NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Debuffs.Style
---@field Trigger NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Debuffs.Trigger
---@field maxFrameCount number
---@field previewLimit number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Debuffs.Position
---@field [string] any
---@field AnchorTo string
---@field XOffset number
---@field YOffset number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Debuffs.Style
---@field [string] any
---@field Height number
---@field Width number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Debuffs.Trigger
---@field [string] any
---@field Preset string
---@field Type string

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Auras.Defensives
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Castbar
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Dispel
---@field [string] any
---@field UseGlobal boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Group
---@field [string] any
---@field AutoGroups boolean
---@field GroupGrowthDirection string
---@field GroupSpacing number
---@field GroupsPerRowColumn number
---@field GrowthDirection string
---@field HorizontalSpacing number
---@field NumGroups number
---@field RoleOrder table
---@field ShowPlayer boolean
---@field SortBy string
---@field SortDirection string
---@field SortMethod string
---@field StartFromCenter boolean
---@field VerticalSpacing number
---@field Visibility string

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Indicators
---@field [string] any
---@field Leader NRSKNUI.DBProfile.UnitFrames.Units.raid3.Indicators.Leader
---@field Phase NRSKNUI.DBProfile.UnitFrames.Units.raid3.Indicators.Phase
---@field RaidIcon NRSKNUI.DBProfile.UnitFrames.Units.raid3.Indicators.RaidIcon
---@field ReadyCheck NRSKNUI.DBProfile.UnitFrames.Units.raid3.Indicators.ReadyCheck
---@field Resurrect NRSKNUI.DBProfile.UnitFrames.Units.raid3.Indicators.Resurrect
---@field Role NRSKNUI.DBProfile.UnitFrames.Units.raid3.Indicators.Role
---@field Summon NRSKNUI.DBProfile.UnitFrames.Units.raid3.Indicators.Summon

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Indicators.Leader
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Indicators.Phase
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Indicators.RaidIcon
---@field [string] any
---@field Size number

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Indicators.ReadyCheck
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Indicators.Resurrect
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Indicators.Role
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Indicators.Summon
---@field [string] any
---@field Enabled boolean
---@field Position NorskenCore.Position

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Power
---@field [string] any
---@field Classes NRSKNUI.DBProfile.UnitFrames.Units.raid3.Power.Classes
---@field Enabled boolean
---@field Roles NRSKNUI.DBProfile.UnitFrames.Units.raid3.Power.Roles

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Power.Classes
---@field [string] any

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Power.Roles
---@field [string] any
---@field DAMAGER boolean
---@field HEALER boolean
---@field TANK boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Tags
---@field [string] any
---@field TagOne NRSKNUI.DBProfile.UnitFrames.Units.raid3.Tags.TagOne
---@field TagThree NRSKNUI.DBProfile.UnitFrames.Units.raid3.Tags.TagThree
---@field TagTwo NRSKNUI.DBProfile.UnitFrames.Units.raid3.Tags.TagTwo

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Tags.TagOne
---@field [string] any
---@field Position NorskenCore.Position

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Tags.TagThree
---@field [string] any
---@field Enabled boolean
---@field Position NorskenCore.Position
---@field Tag string

---@class NRSKNUI.DBProfile.UnitFrames.Units.raid3.Tags.TagTwo
---@field [string] any
---@field Position NorskenCore.Position
---@field Tag string

---@class NRSKNUI.DBProfile.UnitFrames.Units.target
---@field [string] any
---@field Auras NRSKNUI.DBProfile.UnitFrames.Units.target.Auras
---@field Castbar NRSKNUI.DBProfile.UnitFrames.Units.target.Castbar
---@field Indicators NRSKNUI.DBProfile.UnitFrames.Units.target.Indicators
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Power NRSKNUI.DBProfile.UnitFrames.Units.target.Power
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.UnitFrames.Units.target.Auras
---@field [string] any
---@field Buffs NRSKNUI.DBProfile.UnitFrames.Units.target.Auras.Buffs
---@field Debuffs NRSKNUI.DBProfile.UnitFrames.Units.target.Auras.Debuffs

---@class NRSKNUI.DBProfile.UnitFrames.Units.target.Auras.Buffs
---@field [string] any
---@field Trigger NRSKNUI.DBProfile.UnitFrames.Units.target.Auras.Buffs.Trigger

---@class NRSKNUI.DBProfile.UnitFrames.Units.target.Auras.Buffs.Trigger
---@field [string] any
---@field Preset string
---@field Type string

---@class NRSKNUI.DBProfile.UnitFrames.Units.target.Auras.Debuffs
---@field [string] any
---@field Trigger NRSKNUI.DBProfile.UnitFrames.Units.target.Auras.Debuffs.Trigger

---@class NRSKNUI.DBProfile.UnitFrames.Units.target.Auras.Debuffs.Trigger
---@field [string] any
---@field Preset string
---@field Type string

---@class NRSKNUI.DBProfile.UnitFrames.Units.target.Castbar
---@field [string] any
---@field Position NorskenCore.Position

---@class NRSKNUI.DBProfile.UnitFrames.Units.target.Indicators
---@field [string] any
---@field Leader NRSKNUI.DBProfile.UnitFrames.Units.target.Indicators.Leader
---@field Quest NRSKNUI.DBProfile.UnitFrames.Units.target.Indicators.Quest
---@field Summon NRSKNUI.DBProfile.UnitFrames.Units.target.Indicators.Summon

---@class NRSKNUI.DBProfile.UnitFrames.Units.target.Indicators.Leader
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.target.Indicators.Quest
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.target.Indicators.Summon
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.target.Power
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.targettarget
---@field [string] any
---@field Auras NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Auras
---@field Castbar NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Castbar
---@field Height number
---@field ParentFrame string
---@field Position NorskenCore.Position
---@field Power NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Power
---@field Tags NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Tags
---@field Width number
---@field anchorFrameType string

---@class NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Auras
---@field [string] any
---@field Buffs NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Auras.Buffs
---@field Debuffs NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Auras.Debuffs

---@class NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Auras.Buffs
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Auras.Debuffs
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Castbar
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Power
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Tags
---@field [string] any
---@field TagOne NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Tags.TagOne
---@field TagThree NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Tags.TagThree
---@field TagTwo NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Tags.TagTwo

---@class NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Tags.TagOne
---@field [string] any
---@field BoundTo string
---@field Position NorskenCore.Position

---@class NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Tags.TagThree
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UnitFrames.Units.targettarget.Tags.TagTwo
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UseElvUI
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.UseOtherUF
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.globalMedia
---@field [string] any
---@field blizzardFonts NRSKNUI.DBProfile.globalMedia.blizzardFonts

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts
---@field [string] any
---@field Enabled boolean
---@field Families NRSKNUI.DBProfile.globalMedia.blizzardFonts.Families
---@field FontFace string
---@field GoldText NRSKNUI.DBProfile.globalMedia.blizzardFonts.GoldText
---@field HideShadow boolean
---@field Outline string
---@field Overrides NRSKNUI.DBProfile.globalMedia.blizzardFonts.Overrides
---@field Specials NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials
---@field UIFontEnabled boolean

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.Families
---@field [string] any

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.GoldText
---@field [string] any
---@field ColorMode string
---@field CustomColor table
---@field Enabled boolean

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.Overrides
---@field [string] any

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials
---@field [string] any
---@field ActionStatus NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.ActionStatus
---@field ChatBubbles NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.ChatBubbles
---@field CombatFont NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.CombatFont
---@field CombatText NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.CombatText
---@field CooldownNumbers NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.CooldownNumbers
---@field ErrorText NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.ErrorText
---@field NameFont NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.NameFont
---@field Nameplates NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.Nameplates
---@field PvPZoneText NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.PvPZoneText
---@field SubZoneText NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.SubZoneText
---@field ZoneText NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.ZoneText

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.ActionStatus
---@field [string] any
---@field Enabled boolean
---@field Hide boolean
---@field Position NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.ActionStatus.Position
---@field Size number

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.ActionStatus.Position
---@field [string] any
---@field Anchor string
---@field X number
---@field Y number

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.ChatBubbles
---@field [string] any
---@field Enabled boolean
---@field Size number

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.CombatFont
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.CombatText
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.CooldownNumbers
---@field [string] any
---@field Enabled boolean
---@field Size number

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.ErrorText
---@field [string] any
---@field Enabled boolean
---@field Hide boolean
---@field Position NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.ErrorText.Position
---@field Size number

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.ErrorText.Position
---@field [string] any
---@field Anchor string
---@field X number
---@field Y number

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.NameFont
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.Nameplates
---@field [string] any
---@field Enabled boolean

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.PvPZoneText
---@field [string] any
---@field Enabled boolean
---@field Size number

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.SubZoneText
---@field [string] any
---@field Enabled boolean
---@field Size number

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.ZoneText
---@field [string] any
---@field Enabled boolean
---@field Hide boolean
---@field Position NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.ZoneText.Position
---@field Size number

---@class NRSKNUI.DBProfile.globalMedia.blizzardFonts.Specials.ZoneText.Position
---@field [string] any
---@field Anchor string
---@field X number
---@field Y number

---@class NRSKNUI.DBChar
---@field [string] any
---@field SpellAlertCVars table<string, string?>
---@field XPBar NRSKNUI.DBChar.XPBar

---@class NRSKNUI.DBChar.XPBar
---@field [string] any
---@field LevelAccumulationTime number
---@field SessionAccumulationTime number
---@field StartTime number
---@field StartTimeLevel number
---@field TotalAccumulationTime number
---@field XPGained number
---@field XPLast number
---@field XPMax number

-- One buff's settings, which the Buffs '**' default gives every buff in full
---@class NRSKNUI.DBProfile.MissingBuffs.Buff
---@field Enabled boolean
---@field Expiring number minutes left before a present buff shows, 0 is off
---@field EmptyBagMode string
---@field GlowMode 'always'|'expiration'
---@field Glow NorskenCore.GlowSettings
---@field LoadConditions table

---@class NRSKNUI.DBDefaults : AceDB.Schema
---@field global NRSKNUI.DBGlobal
---@field profile NRSKNUI.DBProfile
---@field char NRSKNUI.DBChar

---@alias NRSKNUI.DBObject NRSKNUI.DBDefaults & AceDBObject-3.0

-- END GENERATED DB TYPES --
