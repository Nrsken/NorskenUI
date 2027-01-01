---@meta

-- Annotations for NorskenUI addon

---@class GUIFrame : KajiGUIWindow
---@field ReloadText string
---@field mainFrame Frame
---@field SidebarConfig table

---@class FocusCastbar
---@field casting boolean?
---@field channeling boolean?
---@field empowering boolean?
---@field notInterruptible boolean
---@field castBarID number?
---@field spellID number?
---@field spellName string?
---@field holdTime number Seconds left of the post cast hold, counted down in OnUpdate
---@field textElapsed number Accumulator for the throttled time text
---@field interruptId number? The player's known interrupt, nil when the class has none
---@field isPreview boolean?
---@field glowInitialized boolean?
---@field previewTimer FunctionContainer?
---@field pips Texture[]
---@field colCast colorRGBA
---@field colUninterruptible colorRGBA
---@field colNotReady colorRGBA
---@field durationFormatter table The shared aura duration NumericFormatter, re-fetched on every ApplySettings

---@class SkinEntry
---@field addonName string?
---@field key string
---@field func fun(S: table)
---@field ran boolean

---@class NUIListRow : Frame
---@field NUISkinned boolean?
---@field Name FontString?
---@field Background Texture?
---@field icon Texture?
---@field BgTop Texture?
---@field BgMiddle Texture?
---@field BgBottom Texture?
---@field HighlightBar Texture?
---@field SelectedBar Texture?
---@field Content NUIListRow?
---@field ReputationBar StatusBar?
---@field CurrencyIcon Texture?
---@field Right Texture?
---@field HighlightRight Texture?
---@field ToggleCollapseButton Button?

---@class NUIIconButton : Button
---@field NUISkinned boolean?
---@field Icon Texture?
---@field NameFrame Frame?
---@field shortageBorder Frame?
---@field IconBorder Texture?

---@class NUIScrollFrame : ScrollFrame
---@field NUISkinned boolean?
---@field ScrollBar Frame?

---@class NUISearchEntry : Button
---@field NUISkinned boolean?
---@field Name FontString?
---@field ResultBG Texture?
---@field Highlight Texture?
---@field CancelButton NUIIconButton?
---@field BackgroundTexture Texture?
---@field isNowFilteredOut boolean?
---@field isApplication boolean?
---@field resultID number?
---@field DataDisplay table?

---@class NUISearchPanel : LFGListFrame_SearchPanel
---@field results number[]?
---@field totalResults number?
---@field filters number?
---@field searching boolean?
---@field searchFailed boolean?

---@class NUIApplicantRow : Button
---@field DeclineButton NUIIconButton?
---@field InviteButtonSmall NUIIconButton?
---@field InviteButton Button?

---@class NUIRequirementRow : Frame
---@field CheckButton CheckButton?
---@field EditBox EditBox?

---@class NUIRewardsFrame : Frame
---@field MoneyReward NUIIconButton?
---@field title FontString?
---@field rewardsLabel FontString?

---@class NUIRoleIncentive : Frame
---@field NUISkinned boolean?
---@field border Texture?
---@field texture Texture?
---@field CircleMask MaskTexture?

---@class NUIRoleButton : Button
---@field background Texture?
---@field shortageBorder Texture?
---@field incentiveIcon NUIRoleIncentive?
---@field CheckButton CheckButton?
---@field checkButton CheckButton?

---@class NUIDungeonListRow : Frame
---@field enableButton CheckButton?
---@field expandOrCollapseButton Button?

---@class NUIAffixHolder : Frame
---@field AffixesContainer Frame?
---@field Affixes table?

---@class ChallengesFrame_WeeklyInfo_Child : NUIAffixHolder

---@class ChallengesDungeonIconFrameTemplate
---@field NUIScoreText FontString? BigWigs' score string, which carries no parent key
---@field NUISkinned boolean?

---@class ActionBarButtonTemplate
---@field action number? Set at runtime by the action paging code
---@field enableSpellFX boolean?
---@field Count FontString Copied up from TextOverlayContainer at load (ActionButton.lua)
---@field HotKey FontString Copied up from TextOverlayContainer at load (ActionButton.lua)
---@field maxDisplayCount number?
---@field nrsknui_backdrop Frame Set when the button is skinned, before anything reads it
---@field _nrsknBarKey string Set with nrsknui_backdrop
---@field _nrsknIcon Texture? Our copy of .icon, drawn in its place
---@field _nrsknWatchesCooldown boolean? Desaturate On Cooldown has hooked this button
---@field _nrsknOutOfRange boolean?
---@field _nrsknItemDuration LuaDurationObject?
---@field _nrsknZeroCount boolean?

-- what NorskenUI sets on widgets, the methods Core injects are typed in NorskenCore/.Types/.InjectAPI.lua
---@class Frame ---@diagnostic disable-line: class-shadows-builtin
---@field NUIGlow Texture? The widget glow texture attached by CreatePanelBackdrop
---@field NUIHighlight Texture? Set by Skinning:AddHighlight
---@field NUIHeader NUIPortraitHeader? Set by Skinning:HandlePortraitFrame

---@class Button ---@diagnostic disable-line: class-shadows-builtin
---@field RegisterCallback fun(self: table, event: string, callback: fun(btn: any), owner: table)

---@class Texture ---@diagnostic disable-line: class-shadows-builtin
---@field NUIBackdrop (Frame & PublicBackdropMixin & SkinnedIconBackdropMixin)? Set by Skinning:HandleIcon

---@class _G
---@field StaticPopup1Button1 Button
---@field WorldMapFrameHomeButtonText FontString
---@field Number12FontOutline Font
---@field Game15Font_Shadow Font
---@field SystemFont16_Shadow_ThickOutline Font
---@field SystemFont22_Shadow_ThickOutline Font
---@field UserScaledFontSystem15Shadow Font
---@field CharacterFrameTitleText FontString
---@field RaiderIO_ProfileTooltipAnchor Frame
---@field RaiderIO_ExportButton Button
---@field SimpleAddonManager SAMFrame
---@field TalentLoadoutExMainFrame TLEMainFrame
---@field KeystoneLootAPI KSLApi
---@field KeystoneLootFrame KSLMainFrame
---@field KeystoneLootReminderFrame KSLReminderFrame
---@field KeystoneLootDropNotificationFrame KSLDropNotificationFrame
---@field KeystoneLootMythicPlusNotificationFrame KSLMythicPlusNotificationFrame
---@field KSLMenu { GetManager: fun(): table }
---@field KSLMenuVariants table
---@field KSLCompositorMixin table
---@field KSLMenuTemplates table

---@class InspectFrame
---@field unit string

---@class QuestScrollFrame
---@field Contents Frame & { Separator: Frame & { Divider: Texture }, StoryHeader: Frame & { Divider: Texture } }

---@class LFGListFrame_SearchPanel
---@field categoryID number
---@field preferredFilters number

---@class LFGListApplicationViewer : Frame
---@field DataDisplay table?

---@class SkinnedBackdropMixin : PublicBackdropMixin
---@field NUIBgAlpha number?
---@field NUIPrimary boolean?
---@field NUIPrimaryTint Texture?
---@field NUIIsWidget boolean?
---@field NUIGlow Texture?

---@class SkinnedIconBackdropMixin : Frame, PublicBackdropMixin

---@class SkinnedButtonMixin : Button
---@field NUIBackdrop Frame & PublicBackdropMixin & SkinnedBackdropMixin
---@field NUIHighlight Texture?
---@field NUIMenuOpen boolean?

-- The arrow API Skinning:CreateArrowTexture installs on a button.
---@class NUIArrowButton : Button
---@field NUIArrow Texture
---@field NUIUpdateArrowState fun(self: NUIArrowButton)
---@field NUISetArrowDirection fun(self: NUIArrowButton, dir: string, open: boolean?)

---@class SkinnedCloseButtonMixin : Button
---@field NUIBtnCross Texture

---@class SkinnedTabMixin : Button
---@field NUIBackdrop Frame & PublicBackdropMixin
---@field NUIHighlight Texture?
---@field NUISelected boolean?
---@field NUIDisabled boolean?

---@class SkinnedThumbMixin : Frame
---@field NUIBackdrop Frame & PublicBackdropMixin
---@field NUIHover boolean?
---@field NUIActive boolean?

---@class ScrollBox : Frame
---@field ForEachFrame fun(self: ScrollBox, callback: fun(child: Frame))
---@field Update fun(self: ScrollBox)
---@field NUIHooked? boolean

-- WowTrimScrollBar/MinimalScrollBar. The steppers are template-optional, MinimalScrollBar has neither.
---@class NUIScrollBar : Frame
---@field Back Button?
---@field Forward Button?

-- Blizzard's UIPanelScrollBarTemplate. The steppers are children on newer templates and
-- globals named off the bar on older ones, so neither is guaranteed to be there.
---@class NUILegacyScrollBar : Slider
---@field ScrollUpButton Button?
---@field ScrollDownButton Button?
---@field NUISkinned boolean?

---@class MenuInset
---@field left number
---@field top number
---@field right number
---@field bottom number

-- Blizzard_Menu MenuTemplateBase, the menu style mixin supplies GetInset.
---@class MenuFrame : Frame
---@field ScrollBar Frame
---@field GetInset fun(self: MenuFrame): MenuInset

-- Menu row. Its regions are pooled attachments, released and reset when the menu closes.
---@class MenuElement : Frame
---@field highlight Texture?
---@field arrow Texture?
---@field attachments (Texture|FontString|Frame)[]
---@field leftTexture1 Texture? A check box or radio row's box, set by its variant
---@field leftTexture2 Texture? The tick, added only to a selected row

-- TabSystemTemplate: TabSystemMixin on a HorizontalLayoutFrame, so it owns its tabs' anchors.
---@class NUITabSystem : Frame
---@field tabs Button[] Ordered by tabID, unlike the unordered tabPool
---@field spacing number? Gap the layout leaves between tabs
---@field MarkDirty fun(self: NUITabSystem) From LayoutMixin, schedules a re-layout

---@class SkinnedEditBoxMixin : EditBox
---@field NUIBackdrop Frame & PublicBackdropMixin
---@field NUIFocused boolean?

---@class SkinnedCheckMixin : CheckButton

---@class SkinnedAccentFillMixin
---@field NUIAlpha number

---@class SkinnedItemButtonMixin : Button
---@field NUIQualityShown boolean?
---@field NUISlotBg Texture
---@field NUIArtFrame Frame & PublicBackdropMixin carries the borders and the icon, the button unless it's off the grid

---@class SkinnedStatusBarMixin : StatusBar
---@field NUIKeepColor boolean?

---@class NUICollapseButtonMixin: Button
---@field NUICollapseIcon Texture
---@field NUICollapseHighlight Texture
---@field NUIContainer Frame
---@field NUISettingTexture boolean?
---@field NUISkinned boolean?

-- ListHeaderVisualTemplate's CollapseButton, its mixin keeps the state in collapsed
---@class NUIListCollapseButton : Button
---@field Icon Texture
---@field collapsed boolean?
---@field NUISkinned boolean?

-- An icon tab on a window's edge, LargeSideTabButtonTemplate or an addon's own
---@class NUISideTab : Frame
---@field Icon Texture
---@field Background Texture?
---@field HighlightTexture Texture?
---@field SelectedTexture Texture?
---@field TabGlow Texture?
---@field Mask MaskTexture?
---@field GetIconAnchorOffsetsForTabArt fun(self): number, number SidePanelTabButtonMixin's, glyph tabs only
---@field NUISkinned boolean?

---@class NUINavButton : Button
---@field text FontString
---@field MenuArrowButton Button?
---@field xoffset number? How far the next crumb is pulled over this one's right end
---@field NUIBackdrop Frame?
---@field NUIArrow Texture? The overflow button's, from HandleNextPrevButton

-- NavBarTemplate, as the world map, Encounter Journal and Help frame use it
---@class NUINavBar : Frame
---@field home NUINavButton
---@field overflow NUINavButton
---@field overlay Frame?
---@field navList NUINavButton[]
---@field NUISkinned boolean?

---Blizzard ItemButton/paperdoll slot fields we touch (all optional per template)
---@class NUIItemButton : Button
---@field icon Texture?
---@field Icon Texture?
---@field ItemIcon Texture?
---@field IconBorder Texture?
---@field IconOverlay Texture?
---@field IconOverlay2 Texture?
---@field searchOverlay Texture?
---@field SearchOverlay Texture?
---@field ignoreTexture Texture?
---@field UpgradeIcon Texture?
---@field NewItemTexture Texture?
---@field LevelLinkLockTexture Texture?
---@field BlackCover Texture?
---@field LockIcon Texture?
---@field ProfessionQualityOverlay Texture?
---@field AzeriteTexture Texture
---@field RankFrame Frame|{ Texture: Texture }
---@field DisplayAsAzeriteItem function?
---@field DisplayAsAzeriteEmpoweredItem function?
---@field NUIAzeriteSkinned boolean?
---@field NUISkinned boolean?
---@field NUISlotBg Texture?

-- Character Frame Skinning

---@class NUIStatFrame : Frame
---@field Background Texture
---@field NUILeftGrad Texture?
---@field NUIRightGrad Texture?

---@class NUIStatsPane : CharacterStatsPane
---@field statsFramePool { EnumerateActive: fun(self): (fun(): NUIStatFrame?) }?

---The flyout's pooled item buttons are absent from the generated stub. They carry the
---packed equipment location and, once HandleItemButton has run, the item button mixin.
---@class NUIEquipmentFlyoutButton : NUIItemButton, SkinnedItemButtonMixin
---@field location integer?

---@class NUIEquipmentFlyout : EquipmentFlyoutFrame
---@field buttons NUIEquipmentFlyoutButton[]

-- An icon in Blizzard's icon grids or the picker's chosen one
---@alias NUISelectorButton SelectorButtonTemplate|IconSelectorPopupFrameTemplate_BorderBox_SelectedIconArea_SelectedIconButton

---@class HeroSpecOption : Frame
---@field SpecName FontString?
---@field Description FontString?
---@field ActivateButton Button?
---@field ApplyChangesButton Button?

---@class SpecContentFrame : Frame
---@field ActivateButton Button?
---@field SampleAbilityText FontString?
---@field SpellButtonPool table?

---@class SpecSpellButton : Frame
---@field Icon Texture?
---@field Ring Texture?
---@field spellID number?

---Both Blizzard_SpellSearch row templates: suggested rows carry Text, result rows Name + Icon.
---A three-slice header's right end cap, repurposed as the collapse glyph.
---@class NUICollapseArrow : Texture
---@field NUIAnchored boolean?

---@class SearchPreviewEntry : Button
---@field NUISkinned boolean?

---SpellSearchPreviewResultTemplate
---@class SearchPreviewResult : SearchPreviewEntry
---@field Icon Texture
---@field IconFrame Texture
---@field Name FontString

---SpellSearchSuggestedResultButtonTemplate
---@class SearchPreviewSuggestion : SearchPreviewEntry
---@field Text FontString

---@class SearchPreviewContainer : Frame
---@field NUISkinned boolean?
---@field OverflowCount { Text: FontString }
---@field suggestedResultButtonsPool table Set by SpellSearchPreviewContainerMixin:OnLoad

---An edit box that has been through HandleEditBox, which measures and records its input art.
---@class NUISkinnedEditBox : EditBox
---@field NUIArtLeft number?
---@field NUIArtRight number?
---@field NUIArtTop number?
---@field NUIArtBottom number?
---@field NUIArtFitted boolean?
---@field NUIOnFitted (fun(editBox: NUISkinnedEditBox))[]? Waiting in WhenEditBoxFitted for the first fit
---@field NUIBackdrop (Frame & PublicBackdropMixin)?
---@field searchIcon Texture?
---@field clearButton Button?

-- Game Menu Skinning

---@class NUIGameMenuHeader : Frame
---@field Text FontString?

---The esc menu's button pool and header frame are absent from the generated stub.
---@class NUIGameMenuFrame : Frame
---@field Header NUIGameMenuHeader?
---@field buttonPool { EnumerateActive: fun(self): (fun(): (Button & SkinnedButtonMixin)?) }?
---@field InitButtons fun(self: NUIGameMenuFrame)

-- Professions Skinning. Built from Blizzard_Professions/ and Blizzard_ProfessionsTemplates/;
-- only the parts our skin touches are described here.

---@class NUINumericSpinner : EditBox
---@field IncrementButton Button?
---@field DecrementButton Button?

---Slot buttons substitute an uppercase Icon for the ItemButton intrinsic's lowercase one.
---@class NUIProfessionsSlotButton : Button
---@field Icon Texture?
---@field IconBorder Texture?
---@field SlotBackground Texture?
---@field CropFrame Texture?
---@field ColorOverlay Texture?
---@field CircleMask Texture?
---@field InputOverlay Frame?
---@field NUISkinned boolean?

---@class NUIProfessionsReagentSlot : Frame
---@field Button NUIProfessionsSlotButton?
---@field Checkbox CheckButton?

---@class NUIProfessionsRecraftSlot : Frame
---@field InputSlot NUIProfessionsSlotButton?
---@field OutputSlot NUIProfessionsSlotButton?

---@class NUIProfessionsQualityContainer : Frame
---@field Button NUIProfessionsSlotButton?
---@field EditBox NUINumericSpinner?

---@class NUIProfessionsQualityDialog : Frame
---@field NUISkinned boolean?
---@field TitleContainer { TitleText: FontString? }|nil
---@field ClosePanelButton Button?
---@field AcceptButton Button?
---@field CancelButton Button?
---@field Container1 NUIProfessionsQualityContainer?
---@field Container2 NUIProfessionsQualityContainer?
---@field Container3 NUIProfessionsQualityContainer?

---@class NUIProfessionsStatLine : Frame
---@field LeftLabel FontString?
---@field RightLabel FontString?

---@class NUIProfessionsCrafterDetails : Frame
---@field BackgroundTop Texture?
---@field BackgroundMiddle Texture?
---@field BackgroundBottom Texture?
---@field BackgroundMinimized Texture?
---@field Label FontString?
---@field StatLines table<string, NUIProfessionsStatLine>?
---@field CraftingChoicesContainer { ConcentrateContainer: { ConcentrateToggleButton: NUIProfessionsSlotButton? }? }|nil

---@class NUIProfessionsSchematicForm : Frame
---@field Details NUIProfessionsCrafterDetails?
---@field NUISkinned boolean?
---@field Background Texture?
---@field MinimalBackground Texture?
---@field TrackRecipeCheckbox CheckButton?
---@field AllocateBestQualityCheckbox CheckButton?
---@field OutputText FontString?
---@field RecraftingOutputText FontString?
---@field RequiredTools FontString?
---@field RecraftingRequiredTools FontString?
---@field OutputSubText FontString?
---@field OutputIcon NUIProfessionsSlotButton?
---@field QualityDialog NUIProfessionsQualityDialog?
---@field RecipeLevelDropdown WowStyle1DropdownTemplate?
---@field RecipeLevelBar StatusBar?
---@field reagentSlotPool { EnumerateActive: fun(self): (fun(): NUIProfessionsReagentSlot?) }?
---@field salvageSlot NUIProfessionsReagentSlot?
---@field enchantSlot NUIProfessionsReagentSlot?
---@field recraftSlot NUIProfessionsRecraftSlot?
---@field Init fun(self: NUIProfessionsSchematicForm)

---Category headers and recipe rows share the list's element pool, so every key is optional.
---@class NUIProfessionsRecipeRow : Button
---@field NUISkinned boolean?
---@field SelectedOverlay Texture?
---@field HighlightOverlay Texture?
---@field CollapseButton NUIListCollapseButton?
---@field NUIUpdateSkinColors fun(self: NUIProfessionsRecipeRow)

---@class NUIProfessionsRecipeList : Frame
---@field NUISkinned boolean?
---@field BackgroundNineSlice Frame?
---@field SearchBox NUISkinnedEditBox?
---@field ScrollBar Frame?
---@field ScrollBox Frame?
---@field FilterDropdown WowStyle1FilterDropdownTemplate?

---@class NUIProfessionsExpansionDropdown : Button
---@field Texture Texture?

---@class NUIProfessionsRankBar : Frame
---@field NUISkinned boolean?
---@field Fill Texture?
---@field Border Texture?
---@field Background Texture?
---@field Rank { Text: FontString? }|nil
---@field ExpansionDropdownButton NUIProfessionsExpansionDropdown?

---@class NUIProfessionsOutputItem : Frame
---@field Item NUIItemButton?
---@field Text FontString?
---@field NameFrame Texture?
---@field BorderFrame Texture?
---@field HighlightNameFrame Texture?
---@field PushedNameFrame Texture?

---@class NUIProfessionsOutputRow : Frame
---@field ItemContainer NUIProfessionsOutputItem?
---@field itemButtonPool { EnumerateActive: fun(self): (fun(): NUIProfessionsSlotButton?) }?
---@field Rows { Bracket: Texture?, Item: NUIItemButton? }[]?

---@class NUIProfessionsOutputLog : Frame
---@field NUISkinned boolean?
---@field TitleContainer { TitleText: FontString? }|nil
---@field ClosePanelButton Button?
---@field ScrollBar Frame?
---@field ScrollBox Frame & { Shadows: Frame }

---@class NUIProfessionsScrollHost : Frame
---@field ScrollBar Frame?

---@class NUIProfessionsGuildFrame : Frame
---@field Title FontString?
---@field Container NUIProfessionsScrollHost?

---@class NUIProfessionsCraftingPage : Frame
---@field CreateButton Button?
---@field CreateAllButton Button?
---@field ViewGuildCraftersButton Button?
---@field CreateMultipleInputBox NUINumericSpinner?
---@field MinimizedSearchBox EditBox?
---@field MinimizedSearchResults NUIProfessionsScrollHost?
---@field ConcentrationDisplay { Icon: Texture? }|nil
---@field TutorialButton { Ring: Texture? }|nil
---@field LinkButton Button?
---@field GuildFrame NUIProfessionsGuildFrame?
---@field GearSlotDivider Frame?
---@field RecipeList NUIProfessionsRecipeList?
---@field SchematicForm NUIProfessionsSchematicForm?
---@field RankBar NUIProfessionsRankBar?
---@field CraftingOutputLog NUIProfessionsOutputLog?

---@class NUIProfessionsTreeView : Frame
---@field Background Texture?
---@field TreeName FontString?
---@field TreeDescription FontString?

---@class NUIProfessionsDetailedView : Frame
---@field Background Texture?
---@field UnlockPathButton Button?
---@field SpendPointsButton Button?
---@field PathName FontString?
---@field PointsText FontString?
---@field UnspentPoints { Icon: Texture? }|nil

---@class NUIProfessionsTreePreview : Frame
---@field Background Texture?
---@field Title FontString?
---@field Description FontString?

---@class NUIProfessionsSpecTab : Button
---@field StateIcon Texture?

---@class NUIProfessionsSpecPage : Frame
---@field tabsPool { EnumerateActive: fun(self): (fun(): NUIProfessionsSpecTab?) }?
---@field UndoButton Button?
---@field PanelFooter Frame?
---@field TreeView NUIProfessionsTreeView?
---@field DetailedView NUIProfessionsDetailedView?
---@field TreePreview NUIProfessionsTreePreview?
---@field UpdateTabs fun(self: NUIProfessionsSpecPage)

---The order note panels disagree on where the border art lives and how the title is keyed.
---@class NUIProfessionsNoteBox : Frame
---@field Background { Border: Texture? }|Frame|nil
---@field Border Texture?
---@field NoteTitle FontString?
---@field TitleBox { Title: FontString? }|nil
---@field ScrollingEditBox Frame?

---@class NUIProfessionsRewards : Frame
---@field Background Texture?
---@field RewardText FontString?
---@field RewardItems NUIProfessionsSlotButton[]?

---@class NUIProfessionsOrderInfo : Frame
---@field BackButton Button?
---@field StartOrderButton Button?
---@field DeclineOrderButton Button?
---@field ReleaseOrderButton Button?
---@field SocialDropdown (Button & { icon: Texture? })?
---@field NoteBox NUIProfessionsNoteBox?
---@field NPCRewardsFrame NUIProfessionsRewards?

---@class NUIProfessionsFulfillmentForm : Frame
---@field ItemIcon NUIProfessionsSlotButton?
---@field NoteEditBox NUIProfessionsNoteBox?
---@field ItemName FontString?
---@field RecraftSlot NUIProfessionsRecraftSlot?

---@class NUIProfessionsOrderDetails : Frame
---@field Background Texture?
---@field MinimumQualityIcon Texture?
---@field SchematicForm NUIProfessionsSchematicForm?
---@field FulfillmentForm NUIProfessionsFulfillmentForm?

---@class NUIProfessionsDeclineDialog : Frame
---@field TitleContainer { TitleText: FontString? }|nil
---@field ConfirmationText FontString?
---@field NoteEditBox NUIProfessionsNoteBox?
---@field ConfirmButton Button?
---@field CancelButton Button?

---@class NUIProfessionsOrdersRemaining : Frame
---@field Background Texture?
---@field OrdersRemaining FontString?

---@class NUIProfessionsOrderList : Frame
---@field ScrollBar Frame?
---@field HeaderContainer Frame?

---@class NUIProfessionsBrowseFrame : Frame
---@field SearchButton Button?
---@field FavoritesSearchButton Button?
---@field BackButton Button?
---@field OrdersRemainingDisplay NUIProfessionsOrdersRemaining?
---@field RecipeList NUIProfessionsRecipeList?
---@field OrderList NUIProfessionsOrderList?

---@class NUIProfessionsOrderView : Frame
---@field ConcentrationDisplay { Icon: Texture? }|nil
---@field RankBar NUIProfessionsRankBar?
---@field CraftingOutputLog NUIProfessionsOutputLog?
---@field OrderInfo NUIProfessionsOrderInfo?
---@field OrderDetails NUIProfessionsOrderDetails?
---@field DeclineOrderDialog NUIProfessionsDeclineDialog?

---@class NUIProfessionsOrdersPage : Frame
---@field BrowseFrame NUIProfessionsBrowseFrame?
---@field OrderView NUIProfessionsOrderView?

---The flyout is one frame private to Blizzard_ProfessionsTemplates, reachable only off the behavior.
---@class NUIProfessionsFlyout : Frame
---@field NUISkinned boolean?
---@field NUIBackdrop (Frame & PublicBackdropMixin & SkinnedBackdropMixin)? Set by Skinning:CreatePanelBackdrop
---@field ScrollBar Frame?
---@field ScrollBox Frame?
---@field HideUnownedCheckbox CheckButton?
---@field UndoButton Button?
---@field UndoItem NUIProfessionsSlotButton?

---@class NUIProfessionsFlyoutBehavior
---@field flyout NUIProfessionsFlyout?

---@class NUIProfessionBookAnchor
---@field point string
---@field relativeTo Frame
---@field relativePoint string
---@field x number
---@field y number

---@class NUIProfessionBookButton : CheckButton
---@field NUISkinned boolean?
---@field NUIBaseAnchor NUIProfessionBookAnchor?
---@field IconTexture Texture?
---@field spellString FontString?
---@field subSpellString FontString?
---@field UpdateButton fun(self: NUIProfessionBookButton)

---@class NUIProfessionBookPanel : Frame
---@field ProfessionName FontString?
---@field missingHeader FontString?
---@field missingText FontString?
---@field specialization FontString?
---@field Rank FontString?
---@field icon Texture?
---@field CircleMask Texture?
---@field SpellButton1 NUIProfessionBookButton?
---@field SpellButton2 NUIProfessionBookButton?
---@field StatusBar (StatusBar & { rankText: FontString? })?
---@field UnlearnButton Button?

-- 12.1.7 moved the panels under it, the stubs predate that
---@class ProfessionsBookFrame
---@field ProfessionsContentFrame Frame & table<string, NUIProfessionBookPanel>

-- Runeforge Skinning. Built from Blizzard_RuneforgeUI/; only the parts our skin touches.

---@class NUIRuneforgePowerButton : Button
---@field Icon Texture?
---@field Border Texture?
---@field CircleMask Texture?
---@field NUISkinned boolean?

---@class NUIRuneforgePowerList : Frame
---@field elements NUIRuneforgePowerButton[]?
---@field GetNumElementFrames fun(self: NUIRuneforgePowerList): number
---@field RefreshListDisplay fun(self: NUIRuneforgePowerList)

---@class NUIRuneforgePageControl : Frame
---@field BackwardButton Button?
---@field ForwardButton Button?
---@field PageText FontString?

---@class NUIRuneforgePowerFrame : Frame
---@field PowerList NUIRuneforgePowerList?
---@field PageControl NUIRuneforgePageControl?

---@class NUIRuneforgeFrame : Frame
---@field Title FontString?
---@field CloseButton Button?
---@field CreateFrame { CraftItemButton: Button? }|nil
---@field CraftingFrame { PowerFrame: NUIRuneforgePowerFrame? }|nil

-- AceGUI-3.0. The widgets themselves are plain Lua tables, so only the frames they own
-- and the fields our skin reads are described here.

---AceGUI back-references its widget object on every frame it builds.
---@class AceWidgetFrame : Button
---@field obj table

---TabGroup tab. AceGUI drives it with a PanelTemplates clone of its own.
---@class AceTabButton : Button
---@field HighlightTexture Texture

---TreeGroup row, rewritten from scratch by UpdateButton on every refresh.
---@class AceTreeRow : Button
---@field toggle Button & NUIPlusMinusButtonMixin
---@field text FontString

-- SimpleAddonManager. The addon builds its panels in Lua, so only the parts our skin
-- touches are described here.

---Enable toggle of a list row. Only the addon list's template carries the lock badge.
---@class SAMEnabledButton : CheckButton, SkinnedCheckMixin
---@field LockIcon Frame?
---@field NUIBackdrop Frame?

---Row of the addon/category lists. The expander only exists on rows that have children.
---@class SAMListRow : Button
---@field EnabledButton SAMEnabledButton
---@field ExpandOrCollapseButton Button?
---@field HighlightTexture Texture?
---@field PushedTexture Texture?
---@field NUISkinned boolean?

---HybridScrollFrame: `buttons` is the row pool, absent until it first has data.
---@class SAMScrollFrame : Frame
---@field buttons SAMListRow[]?
---@field ScrollBar NUILegacyScrollBar
---@field update fun()

---@class SAMCategoryFrame : Frame
---@field NewButton Button
---@field SelectAllButton Button
---@field ClearSelectionButton Button
---@field ScrollFrame SAMScrollFrame

---@class SAMProfilerFrame : Frame
---@field Divider Texture
---@field Left { CurrentCPUButton: Button, AverageCPUButton: Button }
---@field Right { EncounterCPUButton: Button, PeakCPUButton: Button }

---@class SAMFrame : Frame
---@field CharacterDropDown WowStyle1DropdownTemplate
---@field SetsButton Button
---@field SearchBox EditBox
---@field ResultOptionsButton Button
---@field ConfigButton Button
---@field CategoryButton Button
---@field EnableAllButton Button
---@field DisableAllButton Button
---@field OkButton Button
---@field CancelButton Button
---@field CategoryFrame SAMCategoryFrame
---@field AddonListFrame { ScrollFrame: SAMScrollFrame }
---@field ProfilerFrame SAMProfilerFrame

-- TalentLoadoutsEx. Built from frames/main.xml and frames/list.xml; only the parts our
-- skin touches are described here.

---@class TLEListButton : Button
---@field NUISkinned boolean?
---@field NUIUpdateSkinColors fun(button: TLEListButton)?
---@field addDataType string? set on the two "Add ..." rows
---@field data { text: string?, isExpanded: boolean? }? absent until the row is first initialized
---@field Text FontString
---@field BgTop Texture
---@field BgBottom Texture
---@field BgMiddle Texture
---@field SelectedBar Texture
---@field Check Texture
---@field Icon Texture
---@field ToggleButton Button & NUIPlusMinusButtonMixin & { isExpanded: boolean? }

---@class TLEIconButton : Button
---@field texture Texture

---@class TLEDialogHeader : Frame
---@field Text FontString?

---@class TLEPresetAddonFrame : Frame
---@field Title FontString
---@field CategoryCheckButtons CheckButton[]

---@class TLETalentTextMain : Frame
---@field EditBox EditBox

---@class TLETalentTextFrame : Frame
---@field Main TLETalentTextMain

---@class TLEEditPopupFrame : IconSelectorPopupFrameTemplate
---@field CloseButton Button?
---@field SearchBox EditBox?
---@field TalentTextFrame TLETalentTextFrame?
---@field IconListFrame Frame?

---@class TLETextPopupMain : Frame
---@field ScrollFrame NUIScrollFrame
---@field ImportButton Button
---@field CancelButton Button
---@field CloseButton Button

---@class TLETextPopupFrame : Frame
---@field Header TLEDialogHeader
---@field Main TLETextPopupMain

---@class TLEPresetPopupMain : Frame
---@field CombineCheckButton CheckButton
---@field PresetAddons TLEPresetAddonFrame[]

---@class TLEPresetPopupFrame : Frame
---@field Header TLEDialogHeader
---@field Main TLEPresetPopupMain

---@class TLEPvpFrame : Frame
---@field CheckButton CheckButton

---@class TLEMainFrame : Frame
---@field Title FontString
---@field PvpFrame TLEPvpFrame
---@field ScrollBox Frame
---@field ScrollBar Frame
---@field EditPopupFrame TLEEditPopupFrame
---@field TextPopupFrame TLETextPopupFrame
---@field PresetPopupFrame TLEPresetPopupFrame

---@class TLETalentsFrame : Frame
---@field InspectCopyButton Button?

-- BigWigs Keystones (/key). The panel is a file local in BigWigs/Tools/Keystones.lua with no name,
-- so the skin finds it by these keys; only the parts it touches are described here.

---@class BWKeystonePanel : Frame
---@field PortraitContainer Frame
---@field TitleText FontString?
---@field TitleContainer { TitleText: FontString }?
---@field tip Frame
---@field teleportBar Texture

---PanelTabButtonTemplate. LeftActive is the active-state art BigWigs toggles in place of a selection call.
---@class BWKeystoneTab : Button
---@field LeftActive Texture
---@field Text FontString
---@field NUISetTabSelected fun(self: BWKeystoneTab, selected: boolean, disabled: boolean?)

---One column of a keystone row. Cells are pooled and reused across tabs.
---@class BWKeystoneCell : Button
---@field bg Texture
---@field text FontString
---@field NUISkinned boolean?

---Its fill is the one region BigWigs does not keep a key for.
---@class BWTeleportButton : Button
---@field icon Texture
---@field cdbar Texture
---@field NUISkinned boolean?

-- KeystoneLoot. Built from ui/**/*.xml; only the parts our skin touches are described here.

---Public API table, exposed as _G.KeystoneLootAPI.
---@class KSLApi
---@field RegisterCallback fun(self: KSLApi, event: string, callback: fun(event: string, ...), owner: any?): boolean

---Icon holder of one loot button. The badges sit above the icon, below its border.
---@class KSLLootIconContent : Frame
---@field Icon Texture
---@field IconEmpty Texture
---@field IconBorder Texture
---@field FavoriteIcon Texture
---@field OwnedIcon Texture
---@field VoidcoreIcon Texture

---Shared by the dungeon/raid rows and by both side panels.
---@class KSLLootIconButton : Button
---@field Content KSLLootIconContent
---@field NUISkinned boolean?

---@class KSLTeleportButton : Button
---@field Icon Texture
---@field IconBorder Texture

---One dungeon or boss row: a teleport button, a label and a carousel of loot icons.
---@class KSLEntryFrame : Frame
---@field TeleportButton KSLTeleportButton
---@field Divider Texture
---@field BackButton Button
---@field NextButton Button
---@field IconScrollBox Frame
---@field NUISkinned boolean?

---The tiled inset and the border frame pinned over it draw one panel between them.
---@class KSLInsetOwner : Frame
---@field Inset Frame
---@field BorderFrame Frame

---@class KSLDungeonsFrame : KSLInsetOwner
---@field entryPool ObjectPool

---@class KSLRaidBlock : KSLInsetOwner
---@field TitleText FontString
---@field Divider Texture
---@field entryPool ObjectPool
---@field NUISkinned boolean?

---Bare DropdownButton: the arrow is its NormalTexture rather than an Arrow key.
---@class KSLRaidDropdown : WowStyle1DropdownTemplate
---@field NormalTexture Texture
---@field HighlightTexture Texture
---@field Text FontString
---@field Event table
---@field NUISkinned boolean?

---@class KSLRaidsFrame : Frame
---@field DropdownButton KSLRaidDropdown
---@field blockPool ObjectPool

---DialogBorderTemplate column hanging off the side of the main window.
---@class KSLSidePanel : Frame
---@field iconPool ObjectPool

---@class KSLMainFrame : Frame
---@field TitleText FontString?
---@field TitleContainer { TitleText: FontString }?
---@field TabSystem NUITabSystem
---@field ClassDropdown WowStyle1DropdownTemplate
---@field SlotDropdown WowStyle1DropdownTemplate
---@field ItemLevelDropdown WowStyle1DropdownTemplate
---@field DungeonsFrame KSLDungeonsFrame
---@field RaidsFrame KSLRaidsFrame
---@field CatalystFrame KSLSidePanel
---@field CustomItemFrame KSLSidePanel

---SimplePanelTemplate shell shared by the three popups.
---@class KSLPopupFrame : Frame
---@field CloseButton Button
---@field Title FontString

---The looting_itemcard art, shared by the drop rows and the mythic plus card.
---@class KSLItemCard : Button
---@field Icon Texture
---@field IconBorder Texture
---@field HighlightTexture Texture

---@class KSLDropRow : KSLItemCard
---@field IconFrame { Icon: Texture, IconBorder: Texture, FavoriteIcon: Texture }
---@field NUISkinned boolean?

---@class KSLDropNotificationFrame : KSLPopupFrame
---@field rowPool ObjectPool

---@class KSLMythicPlusNotificationFrame : KSLPopupFrame
---@field Card KSLItemCard

---@class KSLReminderIcon : Button
---@field Icon Texture
---@field IconBorder Texture
---@field NUISkinned boolean?

---InsetFrameTemplate card. Init re-atlases Bg to the spec thumbnail on every acquire.
---@class KSLSpecCard : Frame
---@field Title FontString
---@field LootSpecButton Button
---@field iconPool ObjectPool
---@field NUISkinned boolean?

---@class KSLReminderFrame : KSLPopupFrame
---@field specPool ObjectPool

-- Blizzard object pools: the generated stubs declare ObjectPoolBaseMixin (Acquire/Release)
-- and ObjectPoolMixin separately but lose the CreateFromMixins inheritance, and pool
-- constructors (CreateObjectPool etc.) return the undeclared class 'ObjectPool'.
-- Stitch the pieces back together here.
---@class ObjectPool : ObjectPoolBaseMixin, ObjectPoolMixin

---Chat window fields Blizzard sets at runtime on temporary/popped-out windows, plus Chatv2's AddMessage stash.
---@class NUIChatFrame : FloatingChatFrameTemplate
---@field chatType string?
---@field chatTarget string?
---@field isTemporary boolean?
---@field minFrame Frame?
---@field nrsknMessageHooked boolean?

---Chatv2 persists which chat window the panel snapped to; not a default, so the generator never sees it.
---@class NRSKNUI.DBProfile.Skinning.Chatv2
---@field panelSnapID number?

---nil means a flat backdrop, so there is no default for the generator to see.
---@class NorskenCore.GlobalMedia.profileBar
---@field backgroundTexture string?

---The checker's stubs predate the toy box progress bar of live 12.1.7
---@class ToyBox
---@field ProgressTracker StatusBar

---@class CommunitiesFrame
---@field GuildPreferredPlaySettingsTab CommunitiesFrameTabTemplate
---@field GuildPreferredPlaySettingsFrame NUIGuildPlaySettingsFrame

---@class NUIGuildPlaySettingsFrame : Frame CommunitiesGuildPreferredPlaySettingsFrameTemplate
---@field LocaleDropdown WowStyle1DropdownTemplate
---@field LocaleApplyButton Button
---@field DatacenterDropdown WowStyle1DropdownTemplate
---@field DatacenterApplyButton Button

---@class WardrobeSetsDetailsItemFrameTemplate
---@field sourceID number Set by WardrobeSetsCollectionMixin:DisplaySet

---@class WardrobeSlotButtonTemplate
---@field transmogLocation TransmogLocationMixin Set by WardrobeItemsCollectionMixin:CreateSlotButtons

---The stubs type SlotsFrame as a plain Frame, its parentArray included
---@class NUIWardrobeSlotsFrame : Frame
---@field Buttons WardrobeSlotButtonTemplate[]

---@class WardrobeCollectionFrame_ItemsCollectionFrame
---@field SlotsFrame NUIWardrobeSlotsFrame

---The stubs miss its keyed children
---@class AchievementFrame
---@field HeaderDetails NUIAchievementHeaderDetails

---@class NUIAchievementHeaderDetails : Frame
---@field Back Button
---@field Filters NUIAchievementFilters

---@class NUIAchievementFilters : Frame
---@field FilterDropdown WowStyle1FilterDropdownTemplate
---@field SearchBox NUIAchievementSearchBox

---@class NUIAchievementSearchBox : EditBox
---@field SearchProgressBar StatusBar
---@field SearchPreviewContainer NUIAchievementSearchPreviews

---@class NUIAchievementSearchPreviews : Frame
---@field searchPreviews NUISearchMatch[]
---@field ShowAllSearchResults NUISearchMatch
---@field BotRightCorner Texture

---@class PanelTabButtonTemplate
---@field Text FontString

---Made in its OnLoad or missing from the stubs
---@class EncounterJournal
---@field LootJournal NUIRuneforgePowers
---@field LootJournalItems Frame & { ItemSetsFrame: NUIItemSetsFrame }

---@class NUIRuneforgePowers : Frame
---@field ClassDropdown WowStyle1DropdownTemplate
---@field RuneforgePowerDropdown WowStyle1DropdownTemplate
---@field ScrollBar MinimalScrollBar

---@class NUIItemSetsFrame : Frame
---@field ClassDropdown WowStyle1DropdownTemplate
---@field ScrollBox Frame
---@field ScrollBar MinimalScrollBar
---@field ConfigureItemButton function

---@class EncounterJournalEncounterFrame
---@field usedHeaders NUIJournalHeader[]
---@field overviewFrame Frame & { overviews: NUIJournalHeader[] }

---@class EncounterJournalNavBar : NUINavBar

---@class HousingDashboardFrame
---@field TabButtons LargeSideTabButtonTemplate[]
---@field HouseDropdown HousingDashboardHouseDropdownTemplate
---@field CollectionContent HousingDashboardCollectionFrameTemplate

---@class HousingModelPreviewTemplate
---@field VariantLeftButton Button
---@field VariantRightButton Button

---@class HousingCatalogFrameTemplate_SearchBox : NUISkinnedEditBox

---@class HousingBlueprintContentListFrameType : HousingBlueprintBaseFrameTemplate

---@class SearchBoxListMixin
---@field showAllResults NUISearchMatch

---A row of an older search list, keyed in either case. The show all button has no icon
---@class NUISearchMatch : Button
---@field SelectedTexture Texture?
---@field selectedTexture Texture?
---@field IconFrame Texture?
---@field iconFrame Texture?
---@field Icon Texture?
---@field icon Texture?
---@field NUISkinned boolean?
