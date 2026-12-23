// The game screen's part in script (J8a.5 loop 2): made by UHOLGameScreen (UHOLScriptScreen::FindScriptClass) over its
// whole frame; the HUD's blocks move here one by one. First of them, the hero's block, bottom left above the selection's
// block and the control groups' bar (J8a.5 loop 5): his portrait (the emblem over the player's colour, loop 7; a click: as F4), his level, his HP's bar, his XP's bar
// and three abilities' boxes (greyed until they exist); dead the delay, ready the return's button (a click buys it);
// read from his public sheet (HOLHero::, every machine). A mouse click and hol.HUD.Click (ClickWidget) go through the
// same functions; a hidden or greyed widget is not clicked. The buttons stop their clicks, the rest lets them through.
// Hidden for a spectator, a defeated player and a slot without a hero (state None). Refreshed 4 times a second (Refresh).
// Its texts are not localised yet (FText::FromString): a string table will hold them.
class UHOLGameScreenScript : UHOLScriptScreen
{
	UBorder HeroPanel;
	// Its place (EtapeDefini T): read anew on every refresh, the bottom bar's scale may change with the window.
	UOverlaySlot HeroPanelSlot;
	UButton HeroPortrait;
	UBorder HeroPortraitFill;
	UImage HeroPortraitEmblem;
	UCommonTextBlock HeroLevelText;
	UProgressBar HeroHealthBar;
	UCommonTextBlock HeroHealthText;
	UProgressBar HeroXPBar;
	TArray<UBorder> HeroAbilities;
	TArray<UImage> HeroAbilityIcons;
	TArray<USizeBox> HeroAbilityCurtains;
	TArray<UCommonTextBlock> HeroAbilitySeconds;
	// The delay ("Prêt dans 0:23", "…").
	UCommonTextBlock HeroStatusText;
	// The return's button: its label and its price (red without the gold), its tooltip when it cannot be bought.
	UButton HeroReturnButton;
	UCommonTextBlock HeroReturnLabel;
	UCommonTextBlock HeroReturnPrice;
// T5: the reminder of a talent point not spent, a button taking the advised choice (D105).
UButton HeroTalentButton;
UCommonTextBlock HeroTalentLabel;
// What the talent line shows (HOLTalentPanel::Make), and its texts for hol.HUD.Report.
FHOLTalentPanelView TalentView;
FString TalentTexts = "";
// The faction slot (A6a, D201, GALADRIEL-1120d): the gauge's text and bar and the power boxes' lines, above the hero's block; its view
// (HOLFactionSlot::FromGameState) and its text for hol.HUD.Report. Provisional look: a text, a bar, one line per power.
UBorder FactionPanel;
UOverlaySlot FactionPanelSlot;
UProgressBar FactionBar;
UCommonTextBlock FactionGaugeText;
UCommonTextBlock FactionPowersText;
FHOLFactionSlotView FactionView;
// S1-c (ARWEN-1123a): one button per power box (HOLFactionAim: a click arms the controller's aim, the next ground click casts), and the last aim line for the log.
UVerticalBox FactionBoxColumn;
TArray<UButton> FactionBoxButtons;
TArray<UCommonTextBlock> FactionBoxLabels;
const int FactionBoxMax = 4;
// SP3 (ARWEN-1123d): the permanent specialization button, its option panel (up to 3 lines) and its countdown bar, inside the faction slot's column.
UButton SpecButton;
UCommonTextBlock SpecLabel;
UVerticalBox SpecOptionColumn;
TArray<UButton> SpecOptionButtons;
TArray<UCommonTextBlock> SpecOptionLabels;
UProgressBar SpecBar;
UCommonTextBlock SpecBarText;
	UCommonTextBlock SpecChosenText;
FHOLSpecializationSlotView SpecView;
bool bSpecPanelOpen = false;
FHOLSpecializationRead SpecInjected;
bool bSpecInjected = false;
FString FactionSlotTexts = "";
// Provisional (Placeholders.txt): the slot's rise above the bottom left place, to clear the hero's block.
const float FactionSlotRise = 150.0;
// TQ4 = A: the talent tree window (5 rows x 3 cells, Guardian / Captain / Champion, names and effects on hover), opened by the reminder, the icons
// of the talents taken or the T key; a click on a pickable cell sends RequestHeroTalent. TQ5 = A (D618): one icon per talent taken under the list, its
// hover the talent's name and effect. The views are HOLTalentTree's.
UBorder TalentWindow;
UCommonTextBlock TalentWindowTitle;
UCommonTextBlock TalentWindowPoints;
UButton TalentWindowClose;
UCommonTextBlock TalentWindowCloseLabel;
UButton TalentWindowAdvised;
UCommonTextBlock TalentWindowAdvisedLabel;
TArray<UCommonTextBlock> TalentWindowFamilyHeads;
TArray<UCommonTextBlock> TalentWindowRowLabels;
TArray<UButton> TalentCellButtons;
TArray<UCommonTextBlock> TalentCellLabels;
UHorizontalBox HeroTalentIcons;
TArray<UButton> TalentIconButtons;
// The talents' images (Tools/Editor/make_talent_icons.py, frame A of Q-talents-icons): the hero block's icons, the tree's cells.
TArray<UImage> TalentIconImages;
TArray<UImage> TalentCellImages;
TArray<FHOLTalentCellView> TalentCells;
bool bTalentWindowOpen = false;
FString TalentWindowTexts = "";
FString TalentIconTexts = "";
const float TalentCellWidth = 170.0;
const float TalentCellImageSize = 32.0;
// T5 (the trial of 2026-10-31: a point spent changed nothing the eye could see): the talents taken by name, and a notice in the accent colour
// for a few seconds when one is taken (with a sound), both from HOLTalentNames' one table.
UCommonTextBlock HeroTalentListLabel;
UCommonTextBlock HeroTalentNoticeLabel;
// The talents the sheet showed at the last refresh (-1: not seen yet, a hero seen for the first time raises no notice), the server step the
// notice lasts until, and the texts of both lines and of the family buttons' tooltips, for hol.HUD.Report.
int TalentSeenCount = -1;
int TalentNoticeUntilStep = 0;
FString TalentListText = "";
FString TalentNoticeText = "";
FString TalentTipTexts = "";

	// What the hero's block shows (the view applied last); Describe writes its line.
	FHOLHeroBlockView HeroView;
	// The texts its widgets show, in the current language (Describe's second line, "hero texts: ...").
	FString HeroTexts = "";

	// The pause screen (P5, D513): a dim layer over the whole match (it takes the clicks: nothing reaches the game or the
	// HUD under it) and a panel in the middle: the title, who paused, the timer, the pauses left, « Reprendre ».
	UBorder PauseLayer;
	UCommonTextBlock PauseTitleText;
	UCommonTextBlock PauseByText;
	UCommonTextBlock PauseTimerText;
	UCommonTextBlock PauseLeftText;
	UButton PauseResumeButton;
	UCommonTextBlock PauseResumeLabel;
	FHOLPauseScreenView PauseView;
	FString PauseTexts = "";

	// The duel's challenge window (D8, D117; DuelInProgress.md): top centre, no dim layer, the game goes on under it. A challenge received shows the
	// challenger, the countdown (a bar and the seconds, flashing in the last instants) and « Accepter » / « Refuser »; a challenge sent shows
	// « Défi envoyé » and the same countdown, with no button (the challenger cannot cancel, D80). Read from the local hero's public sheet; the
	// rules are HOLDuel::SheetWindowView. Its texts are not localised yet (provisional, like the hero block's).
	UBorder DuelPanel;
	UCommonTextBlock DuelTitleText;
	UCommonTextBlock DuelTimerText;
	UProgressBar DuelBar;
	UHorizontalBox DuelButtons;
	UButton DuelAcceptButton;
	UButton DuelRefuseButton;
	FHOLDuelWindowView DuelView;
	FString DuelTexts = "";

	// The AI level line (EV-Q1 = B, D620; AIInProgress.md), top left under the top bar: one line per AI slot, "IA 3 : Évolutive, joue Normal".
	// A trial tool: shown only while the times of the Evolving AI are set (hol.AI.SetEvolveTimes), so that a trial reads the stage on the screen.
	UBorder AILevelPanel;
	UOverlaySlot AILevelSlot;
	UCommonTextBlock AILevelText;
	// Where the line sits: under the cheats' panel (C++ widget, over this one: folded or open, its height changes), never behind it
	// (the line was hidden by it, ai_level_line scenario and the "HUD overlap" check). Top margin and gap in px at 1080p.
	const float AILevelTopMin = 72.0;
	const float AILevelGap = 6.0;
	float AILevelTop = 72.0;
	FString AILevelTexts = "";

	// The volcano's lines (V10, HOLVolcanoBanner.as), top left under the cheats' panel and the AI level line (the top right holds the players' lives):
	// the alert's countdown, the lava, the altar being held. Hidden when no site speaks (no Catastrophe, a client, a site that is only armed).
	UBorder VolcanoPanel;
	UOverlaySlot VolcanoSlot;
	UCommonTextBlock VolcanoText;
	UHOLTopBarPanel TopBar;
	UHOLCheatPanelScript CheatPanel;
	// D807: the chat field (Enter opens it), bottom left above the hero block.
	UHOLChatInputScreen ChatInput;
	// HUD H-4: the players' table (HOLPlayerTable.as), drawn into the C++ screen's PlayersPanel.
	UHOLPlayerTablePanel PlayerTable;
	// HUD H-6: the control groups' bar (HOLGroupBar.as), drawn into the C++ screen's GroupsPanel.
	UHOLGroupBarPanel GroupBar;
	// HUD H-7: the production queue (HOLQueuePanel.as), drawn into the C++ screen's QueuePanel (the member is not called QueuePanel: no widget of that name here).
	UHOLProductionQueuePanel QueueView;
	// HUD H-10: the command grid (HOLCommandGridPanel.as), 3 x 4 cells put in the C++ screen's GridPanelHost (under the queue panel, before the age panels).
	UHOLCommandGridPanel CommandGrid;

	// HUD H-8: the builders' age panels (HOLAgePanels.as), drawn into the C++ screen's AgePanelsHost.
	UHOLAgePanelsPanel AgePanels;
	// HUD H-9: the selection block, bottom left of the bar (HOLSelection.as: the panel, kinds 0, 1 and 4; HOLSelectionUnit.as: kind 2; HOLSelectionChips.as: the chips and kind 3).
	// Built into the C++ screen's SelectionHost (an empty box where the C++ block was: it keeps the bar's order). Not named SelectionPanel: that is the widget's name.
	UHOLSelectionPanel SelectionBlock;
	UHOLSelectionUnitPanel SelectionUnitBlock;
	UHOLSelectionChipsPanel SelectionChipsBlock;
	// The path the block drew last (HOLSelectionRead::GetSelectionKind), -1 before the first refresh.
	int SelectionPath = -1;
	FString VolcanoTexts = "";
	// ELROND-2245c (brief 3g instrumentation, prio:64 rest "HUD 0:16 where the journal says 15 s"): the text last logged by RefreshVolcano and the time of its previous call.
	FString VolcanoLoggedText = "";
	float VolcanoLastRefreshTime = -1.0;
	// H-1: the wait and absence banners (HOLWaitBanner.as).
	UHOLWaitBannerPanel WaitBanner;
// H-5a: the major alert's banner (HOLAlertBanner.as); the state machine stays C++ (UHOLGameScreen::Alert).
UHOLAlertBannerPanel AlertBanner;
	// H-5b: the thread of messages (HOLMessageFeed.as), drawn into the C++ screen's MessagesList; its state and source stay C++ (MessageThread).
	UHOLMessageFeedPanel MessageFeed;

// H-11b: the test scenario's panel (HOLScenarioPanelScript.as), under the top bar; the state is C++ (HOLTestHooks::GetScenarioDisplay).
UHOLScenarioPanelScript ScenarioPanel;

	// Tutorial, guided skirmish (prio:310, HOLTutorialGuidedSkirmish.as): the objectives panel, built the first time the match is a guided one
	// (an AI slot of the Initiation level, started by hol.Tutorial.GuidedSkirmish), then read twice a second.
	UOverlay ScriptFrame;
	UHOLTutorialObjectivesPanel TutorialObjectives;
	// The scripted tutorial (prio:311, HOLTutorialChapters.as): its chapters panel instead, when hol.Tutorial.Start launched the match.
	UHOLTutorialChaptersPanel TutorialChapters;
	float TutorialLastRead = -100.0;

	// H-2 (D313, D829): the short message and the held production note (HOLShortMessage.as).
	FHOLShortMessageParts MessageParts;
	FHOLShortMessageState MessageState;
// CELEBORN-0830: the last zone end seen on each slot's public sheet (Dernier Rempart's announcement).
TArray<int> LastBulwarkSeenEnd;
	FHOLPopulationHeldWatch HeldWatch;
	// The AI line's height with its gap (px at 1080p), when it is shown.
	const float VolcanoAfterAILine = 34.0;
	float VolcanoTop = 72.0;

	// Sizes of the block (px at 1080p, the HUD's scale).
	const float PortraitSize = 64.0;
	// The column's width: the panel as wide as the selection's block under it, the return's button fitting in it.
	const float BarWidth = 240.0;
	const float AbilitySize = 26.0;

	// The minimap (InterfaceInProgress.md, the prototype's, AoE4's manner): bottom right in the place MinimapPlace keeps in the
	// C++ screen. The rules are HOLMinimapRules.as; UHOLMinimapView reads the game, acts and paints.
	UHOLMinimapView Minimap;
	FHOLMinimapFrame MinimapFrame;
	bool bMinimapFrame = false;
	// The own things as the last refresh saw them (the alerts compare two readings), the alerts, the time of the last refresh.
	TArray<FHOLMinimapSeen> MinimapSeenBefore;
	TArray<FHOLMinimapAlert> MinimapAlerts;
	// The camera's footprint on the ground at the last refresh and the focus then.
	TArray<FVector2D> MinimapQuad;
	FVector2D MinimapQuadFocus;
	float MinimapLastTime = -1.0;
	int MinimapTerrainWait = 0;
	int MinimapLitAlerts = 0;
	// N7: the camp dots last logged ("Minimap camps: N seen, M alive"), -1 before the first reading.
	int MinimapCampsLogged = -1;
	int MinimapCampsAliveLogged = -1;
	FString MinimapLastClick = "none";
	// The picture's side (px at 1080p) and the margin of the screen, as the C++ screen's MinimapPlace.
	const float MinimapSize = 240.0;
	const float MinimapMargin = 16.0;

	// The Diplomacy panel (D7 of DiplomacyInProgress.md, GDD D387): a button at the top, Ctrl + D, and a panel over the game, a line per player (colour,
	// name, faction, lives; stance; vision; tribute; private message). Three presentations behind hol.UI.DiplomacyLayout 0|1|2 (the rows are the
	// same, HOLDiplomacyPanel.as; only the places of the controls differ): 0 stance in three buttons, the panel wide and centred; 1 the stance
	// cycled on a coloured chip, the panel narrow at the right under the players' table; 2 the stance in a drop-down, the panel compact bottom
	// left over the hero's block. The discussion itself (D385) is another chantier: « Message » only notes whom it is for.
	const int DipMaxRows = 8;
	const int DipKindMenu = 4;
	const int DipKindVision = 5;
	const int DipKindMessage = 7;
	// D872: a click on the line itself (HOLDiplomacyPanel::KindRow).
	const int DipKindRow = 10;
	const int DipKindChip = 3;
	// The tribute (E-diplomacy_locked, 2026-11-05): four buttons a line, one per resource (HOLDiplomacyPanel::TributeResource), the click's kind
	// HOLDiplomacyPanel::TributeKind; the tax is written once in the panel's foot and, without a finished Market, why the buttons are greyed.
	UCommonTextBlock DipTaxText;
	UCommonTextBlock DipReasonText;
	UBorder DipButtonPanel;
	UOverlaySlot DipButtonSlot;
	UButton DipOpenButton;
	UCommonTextBlock DipOpenLabel;
	USizeBox DipPanelBox;
	UScrollBox DipScroll;
	UBorder DipPanel;
	UOverlaySlot DipPanelSlot;
	UCommonTextBlock DipTitleText;
	UCommonTextBlock DipLockedText;
	UButton DipCloseButton;
	UCommonTextBlock DipCloseLabel;
	UVerticalBox DipRowsBox;
	TArray<UVerticalBox> DipRowBoxes;
	TArray<UButton> DipRowButtons;
	TArray<UHorizontalBox> DipLines;
	TArray<UHorizontalBox> DipMenuBoxes;
	TArray<UBorder> DipSwatches;
	TArray<USizeBox> DipSwatchBoxes;
	TArray<UCommonTextBlock> DipNames;
	TArray<UCommonTextBlock> DipFactions;
	TArray<UCommonTextBlock> DipInfos;
	TArray<UButton> DipStanceButtons;
	TArray<UButton> DipChips;
	TArray<UButton> DipMenuButtons;
	TArray<UCommonTextBlock> DipTheirs;
	TArray<UButton> DipVisionButtons;
	// Four a line: [Slot * 4 + button index].
	TArray<UButton> DipTributeButtons;
	TArray<UButton> DipMessageButtons;
	TArray<UHOLDiplomacyClick> DipHandlers;
	TArray<FHOLDiplomacyRowView> DipRows;
	bool bDipOpen = false;
	// The match is in the Diplomacy mode (set by RefreshDiplomacy): outside it the panel keeps the players, tribute and message but has no
	// posture control and no vision box (the user's answer of 2026-11-04: they are not there, not greyed).
	bool bDipModeNow = false;
	int DipLayout = -1;
	// The line whose drop-down is open (layout 2), -1 none; the player the last « Message » was for.
	int DipMenuSlot = -1;
	int DipMessageSlot = -1;
	FString DipTexts = "";
	float DipPanelTop = -1.0;
	float DipPanelBottom = -1.0;
	float DipButtonRight = -1.0;

	// The sounds of the screen (AudioInProgress.md A2b, Script/Audio): one player, asked by the clicks and the alerts below.
	UHOLAudioPlayer Audio;

	// Audio B5: the C++ screen says a finished building was selected alone; its family's elected sound rings (silent for Stone and Metal: no
	// election yet, SelectEventFor says -1). The event is the table's (HOLAudioBuildings.as), the player's cooldown spares a double click.
	UFUNCTION(BlueprintOverride)
	void BuildingSelected(const FString& TypeName)
	{
		// AR6-a: the building's art asset sound first, then its family's table cue. AR6-b: the local player's faction variant
		// (DA_Art_<Type>_<Faction>, HOLFactionRulesRead::GetFactionKey of his slot's faction), field by field over the common asset.
		const int Event = HOLAudioBuildings::SelectEventFor(TypeName);
		if (Audio != nullptr)
			Audio.PlayTyped(Event, FName(TypeName), LocalFactionName(), n"Selection");
	}

	// AR6-b: the local player's faction key (FName, NAME_None without a slot or a game state).
	FName LocalFactionName()
	{
		AHOLGameState State = Cast<AHOLGameState>(Gameplay::GetGameState());
		const int Slot = GetLocalSlot();
		const int FactionIndex = State != nullptr && Slot >= 0 ? State.GetSlotFaction(Slot) : -1;
		return FactionIndex < 0 ? NAME_None : FName(HOLFactionRulesRead::GetFactionKey(FactionIndex));
	}
	bool bVolcanoShown = false;

	// The cue of an event (HOLAudioEvent::), played in 2D; false when the player is not made yet or the cue is in its cooldown.
	bool Sound(int Event)
	{
		if (Audio == nullptr)
			return false;
		return Audio.Play(Event);
	}

	UFUNCTION()
	void HandleCombatSound(FName TypeName, FName Faction, FName Slot, FVector Location)
	{
		if (Audio != nullptr)
			Audio.PlayCombat(TypeName, Faction, Slot, Location);
	}

	// AR6-d: an order of the local player (UHOLCombatSoundSubsystem::OnOrderSound): the Order sound of the type that answers (its art asset first; the
	// table's order cues are silent by the user's choice), or the building's Construction sound for a foundation laid (Kind Place).
	UFUNCTION()
	void HandleOrderSound(FName Kind, FName TypeName, FVector Point)
	{
		Log(n"LogHOLMatch", f"Order sound: {Kind} {TypeName}");
		if (Audio != nullptr)
			Audio.PlayTyped(HOLArtSound::OrderEventFor(Kind), TypeName, LocalFactionName(), HOLArtSound::OrderSlotFor(Kind));
	}

	UFUNCTION(BlueprintOverride)
	void OnInitialized()
	{
		Audio = Cast<UHOLAudioPlayer>(NewObject(this, UHOLAudioPlayer));
		// AR6-c: a blow or a death of the simulation (UHOLCombatSoundSubsystem, never on a dedicated server) plays the type's art sound.
		UHOLCombatSoundSubsystem CombatSounds = UHOLCombatSoundSubsystem::Get();
		if (CombatSounds != nullptr)
		{
			CombatSounds.OnCombatSound.AddUFunction(this, n"HandleCombatSound");
			// AR6-d: the local player's orders and foundations laid ring the type's Order / Construction sound.
			CombatSounds.OnOrderSound.AddUFunction(this, n"HandleOrderSound");
		}
		UOverlay Frame = Cast<UOverlay>(ConstructWidget(UOverlay, n"ScriptFrame"));
		SetRootWidget(Frame);
		ScriptFrame = Frame;
		BuildHeroBlock(Frame);
		BuildFactionSlot(Frame);
		BuildDiplomacyPanel(Frame);
		BuildDuelWindow(Frame);
		BuildAILevelLine(Frame);
		BuildVolcanoBanner(Frame);
		TopBar = Cast<UHOLTopBarPanel>(NewObject(this, UHOLTopBarPanel));
		TopBar.Build(this, Frame);
		WaitBanner = Cast<UHOLWaitBannerPanel>(NewObject(this, UHOLWaitBannerPanel));
		WaitBanner.Build(this, Frame);
		AlertBanner = Cast<UHOLAlertBannerPanel>(NewObject(this, UHOLAlertBannerPanel));
		AlertBanner.Build(this, Frame);
		ScenarioPanel = Cast<UHOLScenarioPanelScript>(NewObject(this, UHOLScenarioPanelScript));
		ScenarioPanel.Build(this, Frame, TopBar.TopBar);
		MessageParts = HOLShortMessage::Build(this, Frame);
		PlayerTable = Cast<UHOLPlayerTablePanel>(NewObject(this, UHOLPlayerTablePanel));
		PlayerTable.Build(this, GetPlayersPanel());
		MessageFeed = Cast<UHOLMessageFeedPanel>(NewObject(this, UHOLMessageFeedPanel));
		MessageFeed.Build(this);
		GroupBar = Cast<UHOLGroupBarPanel>(NewObject(this, UHOLGroupBarPanel));
		GroupBar.Build(this, GetGroupsPanel());
		QueueView = Cast<UHOLProductionQueuePanel>(NewObject(this, UHOLProductionQueuePanel));
		QueueView.Build(this, GetQueuePanel());
		// H-10: after the queue panel (the grid is under it in the command column), before the age panels; Build registers the cells with the C++ screen.
		CommandGrid = Cast<UHOLCommandGridPanel>(NewObject(this, UHOLCommandGridPanel));
		CommandGrid.Build(this);
		AgePanels = Cast<UHOLAgePanelsPanel>(NewObject(this, UHOLAgePanelsPanel));
		AgePanels.Build(this);
		// HUD H-9: A first (its two hosts), then B and C into them.
		SelectionBlock = Cast<UHOLSelectionPanel>(NewObject(this, UHOLSelectionPanel));
		SelectionBlock.Build(this, GetSelectionHost());
		SelectionUnitBlock = Cast<UHOLSelectionUnitPanel>(NewObject(this, UHOLSelectionUnitPanel));
		SelectionUnitBlock.Build(this, SelectionBlock);
		SelectionChipsBlock = Cast<UHOLSelectionChipsPanel>(NewObject(this, UHOLSelectionChipsPanel));
		SelectionChipsBlock.Build(this, SelectionBlock);
		BuildMinimap(Frame);
		BuildTalentWindow(Frame);
		// D807: the chat field, in a column at the bottom left (above the hero block); the pause screen and the cheats stay over it.
		UVerticalBox ChatHost = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, n"ChatInputHost"));
		UOverlaySlot ChatSlot = Frame.AddChildToOverlay(ChatHost);
		ChatSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Left);
		ChatSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Bottom);
		ChatSlot.SetPadding(FMargin(12.0, 0.0, 0.0, 220.0));
		ChatInput = Cast<UHOLChatInputScreen>(NewObject(this, UHOLChatInputScreen));
		ChatInput.Build(this, ChatHost);
		// Last: over the other blocks.
		BuildPauseScreen(Frame);
		// H-11a: the cheats panel, built last so it stays over every other panel (the C++ panel was a viewport layer at z 1).
		CheatPanel = Cast<UHOLCheatPanelScript>(NewObject(this, UHOLCheatPanelScript));
		CheatPanel.Build(this, Frame, TopBar.TopBar);
	}

	void BuildDuelWindow(UOverlay Frame)
	{
		DuelPanel = MakePanel(n"DuelPanel");
		DuelPanel.SetVisibility(ESlateVisibility::Collapsed);
		UOverlaySlot PanelSlot = Frame.AddChildToOverlay(DuelPanel);
		PanelSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Center);
		PanelSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Top);
		PanelSlot.SetPadding(FMargin(0.0, 140.0, 0.0, 0.0));
		UVerticalBox Column = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, n"DuelColumn"));
		DuelPanel.SetContent(Column);
		DuelTitleText = MakeText(n"DuelTitle", UHOLTextStyleHUD);
		Column.AddChildToVerticalBox(DuelTitleText).SetHorizontalAlignment(EHorizontalAlignment::HAlign_Center);
		DuelBar = MakeBar(n"DuelBar", FLinearColor(0.85, 0.65, 0.15, 1.0));
		Column.AddChildToVerticalBox(SizedBar(n"DuelBarBox", DuelBar, 10.0)).SetPadding(FMargin(0.0, 8.0, 0.0, 0.0));
		DuelTimerText = MakeText(n"DuelTimer", UHOLTextStyleHUDLabel);
		Column.AddChildToVerticalBox(DuelTimerText).SetHorizontalAlignment(EHorizontalAlignment::HAlign_Center);
		DuelButtons = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, n"DuelButtons"));
		Column.AddChildToVerticalBox(DuelButtons).SetPadding(FMargin(0.0, 8.0, 0.0, 0.0));
		DuelAcceptButton = MakeButton(n"DuelAcceptButton");
		DuelAcceptButton.OnClicked.AddUFunction(this, n"HandleDuelAcceptClicked");
		DuelButtons.AddChildToHorizontalBox(DuelAcceptButton).SetPadding(FMargin(0.0, 0.0, 8.0, 0.0));
		UCommonTextBlock AcceptLabel = MakeText(n"DuelAcceptLabel", UHOLTextStyleHUDLabel);
		AcceptLabel.SetText(HOLDuelWindowTexts::Text("Accept"));
		DuelAcceptButton.AddChild(AcceptLabel);
		DuelRefuseButton = MakeButton(n"DuelRefuseButton");
		DuelRefuseButton.OnClicked.AddUFunction(this, n"HandleDuelRefuseClicked");
		DuelButtons.AddChildToHorizontalBox(DuelRefuseButton);
		UCommonTextBlock RefuseLabel = MakeText(n"DuelRefuseLabel", UHOLTextStyleHUDLabel);
		RefuseLabel.SetText(HOLDuelWindowTexts::Text("Refuse"));
		DuelRefuseButton.AddChild(RefuseLabel);
	}

	// The window from the local hero's sheet (HOLDuel::SheetWindowView); nothing for a spectator, a defeated player or a hero in no challenge.
	void RefreshDuel()
	{
		const int PlayerSlot = GetLocalSlot();
		FHOLDuelWindowView View;
		int LeftMs = 0;
		if (PlayerSlot >= 0 && !HOLHero::IsSlotDefeated(PlayerSlot))
		{
			const int Rate = Math::Max(1, HOLHero::GetSimulationRateHz());
			LeftMs = Math::Max(0, HOLHero::GetHeroDuelEndStep(PlayerSlot) - HOLHero::GetServerStep()) * 1000 / Rate;
			View = HOLDuel::SheetWindowView(HOLDuel::Preset(), HOLHero::GetHeroDuelCode(PlayerSlot), HOLHero::GetHeroDuelOpponent(PlayerSlot), LeftMs);
		}
		ShowDuel(View, LeftMs);
	}

	void ShowDuel(FHOLDuelWindowView View, int LeftMs)
	{
		DuelView = View;
		DuelTexts = "";
		const bool bShown = View.Kind != EHOLDuelWindowKind::None;
		DuelPanel.SetVisibility(bShown ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
		if (!bShown)
			return;
		// Localised (CELEBORN-1155): the texts come from HOLDuelWindowTexts (NSLOCTEXT HOLDuelWindow, fr / en / ja).
		const FText TitleText = HOLDuelWindowTexts::Title(View.Kind == EHOLDuelWindowKind::Incoming, View.OpponentSlot);
		const FText TimerText = HOLDuelWindowTexts::Timer(View.SecondsLeft);
		const FString Title = TitleText.ToString();
		const FString Timer = TimerText.ToString();
		DuelTitleText.SetText(TitleText);
		// D117: the last instants flash, so that the window cannot be missed.
		const bool bFlashOff = View.bUrgent && ((LeftMs / 250) % 2) == 1;
		DuelTitleText.SetColorAndOpacity(bFlashOff ? FLinearColor(0.9, 0.2, 0.15, 1.0) : UHOLScriptScreen::GetTextColor());
		DuelTimerText.SetText(TimerText);
		DuelBar.SetPercent(float(View.FillPermille) / 1000.0);
		DuelButtons.SetVisibility(View.bCanAnswer ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
		DuelTexts = Title + " | " + Timer + " | " + (View.bCanAnswer ? "Accepter / Refuser" : "sans bouton");
	}

	// A click on « Accepter » or « Refuser »: the answer sent (the server decides, D80: final). No window to answer: nothing.
	bool ClickDuelAnswer(bool bAccept)
	{
		if (DuelView.Kind != EHOLDuelWindowKind::Incoming || !DuelView.bCanAnswer)
			return false;
		AHOLPlayerController Controller = Cast<AHOLPlayerController>(GetOwningPlayer());
		if (Controller == nullptr)
			return false;
		Controller.RequestDuelAnswer(bAccept);
		Sound(bAccept ? HOLAudioEvent::UiConfirm : HOLAudioEvent::UiBack);
		return true;
	}

	UFUNCTION()
	void HandleDuelAcceptClicked()
	{
		ClickDuelAnswer(true);
	}

	UFUNCTION()
	void HandleDuelRefuseClicked()
	{
		ClickDuelAnswer(false);
	}

	// ---- The Diplomacy panel (see the members above) ----

	// A button with its label (a child text); the label is found again by DipLabelOf.
	UButton MakeDipButton(FName Name)
	{
		UButton Button = MakeButton(Name);
		UCommonTextBlock Label = MakeText(FName(f"{Name}Label"), UHOLTextStyleHUDSmall);
		Label.SetVisibility(ESlateVisibility::HitTestInvisible);
		// Small: the label's own margin is cut to a few pixels, so a player's two lines stay low (the panel's 8 players must fit).
		UButtonSlot LabelSlot = Cast<UButtonSlot>(Button.AddChild(Label));
		if (LabelSlot != nullptr)
			LabelSlot.SetPadding(FMargin(5.0, 0.0, 5.0, 0.0));
		return Button;
	}

	UCommonTextBlock DipLabelOf(UButton Button)
	{
		return Cast<UCommonTextBlock>(Button.GetChildAt(0));
	}

	// One object a control: its clicks come back to PanelClick with the line's slot and the control's kind.
	UButton BindDipButton(UButton Button, int Slot, int Kind)
	{
		UHOLDiplomacyClick Handler = Cast<UHOLDiplomacyClick>(NewObject(this, UHOLDiplomacyClick));
		Handler.Screen = this;
		Handler.Slot = Slot;
		Handler.Kind = Kind;
		DipHandlers.Add(Handler);
		Button.OnClicked.AddUFunction(Handler, n"Clicked");
		return Button;
	}

	void BuildDiplomacyPanel(UOverlay Frame)
	{
		// The button at the top, left of the menu's (the place follows the menu's box, RefreshDiplomacy).
		DipButtonPanel = MakePanel(n"DiplomacyButtonPanel");
		DipButtonPanel.SetPadding(FMargin(4.0, 2.0));
		DipButtonPanel.SetVisibility(ESlateVisibility::Collapsed);
		DipButtonSlot = Frame.AddChildToOverlay(DipButtonPanel);
		DipButtonSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Right);
		DipButtonSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Top);
		DipButtonSlot.SetPadding(FMargin(0.0, 16.0, 300.0, 0.0));
		DipOpenButton = MakeDipButton(n"DiplomacyButton");
		BindDipButton(DipOpenButton, -1, 9);
		DipOpenLabel = DipLabelOf(DipOpenButton);
		DipButtonPanel.SetContent(DipOpenButton);

		// The panel itself: a box limiting its height (the rows scroll beyond it), the title and the close button, the locked note, the rows.
		DipPanelBox = Cast<USizeBox>(ConstructWidget(USizeBox, n"DiplomacyPanelBox"));
		DipPanelBox.SetVisibility(ESlateVisibility::Collapsed);
		DipPanelSlot = Frame.AddChildToOverlay(DipPanelBox);
		DipPanel = MakePanel(n"DiplomacyPanel");
		DipPanelBox.SetContent(DipPanel);
		UVerticalBox Column = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, n"DiplomacyColumn"));
		DipPanel.SetContent(Column);
		UHorizontalBox Head = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, n"DiplomacyHead"));
		Column.AddChildToVerticalBox(Head);
		DipTitleText = MakeText(n"DiplomacyTitle", UHOLTextStyleHUD);
		Head.AddChildToHorizontalBox(DipTitleText).SetVerticalAlignment(EVerticalAlignment::VAlign_Center);
		DipLockedText = MakeText(n"DiplomacyLocked", UHOLTextStyleHUDLabel);
		UHorizontalBoxSlot LockedSlot = Head.AddChildToHorizontalBox(DipLockedText);
		LockedSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Center);
		LockedSlot.SetPadding(FMargin(16.0, 0.0, 16.0, 0.0));
		DipCloseButton = MakeDipButton(n"DiplomacyClose");
		BindDipButton(DipCloseButton, -1, 8);
		DipCloseLabel = DipLabelOf(DipCloseButton);
		Head.AddChildToHorizontalBox(DipCloseButton);

		UScrollBox Scroll = Cast<UScrollBox>(ConstructWidget(UScrollBox, n"DiplomacyScroll"));
		// The rows take what the head and the foot leave (a Fill slot): the box's height limit then makes them scroll, instead of the
		// foot running out of the panel (layout 2, the cheats' panel open: 17 px at 1920x1080, more in a low window).
		DipScroll = Scroll;
		UVerticalBoxSlot ScrollSlot = Column.AddChildToVerticalBox(Scroll);
		ScrollSlot.SetPadding(FMargin(0.0, 4.0, 0.0, 0.0));
		FSlateChildSize FillSize;
		FillSize.SizeRule = ESlateSizeRule::Fill;
		FillSize.Value = 1.0;
		ScrollSlot.SetSize(FillSize);
		DipRowsBox = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, n"DiplomacyRows"));
		Scroll.AddChild(DipRowsBox);

		for (int Slot = 0; Slot < DipMaxRows; ++Slot)
		{
			UVerticalBox RowBox = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, FName(f"DipRow_{Slot}")));
			// D872: the whole line is a transparent button, a click on it chooses the player as the private chat target (PanelClick, DipKindRow); the line's own buttons take their clicks first.
			UButton RowButton = BindDipButton(MakeButton(FName(f"DipRowButton_{Slot}")), Slot, DipKindRow);
			RowButton.SetBackgroundColor(FLinearColor(1.0, 1.0, 1.0, 0.0));
			UButtonSlot RowButtonSlot = Cast<UButtonSlot>(RowButton.AddChild(RowBox));
			if (RowButtonSlot != nullptr)
				RowButtonSlot.SetPadding(FMargin(0.0, 0.0, 0.0, 0.0));
			DipRowsBox.AddChildToVerticalBox(RowButton).SetPadding(FMargin(0.0, 0.0, 0.0, 2.0));
			DipRowButtons.Add(RowButton);
			DipRowBoxes.Add(RowBox);
			// Two lines a player (the user's answer of 2026-11-05): the first holds the colour, name, faction, lives, posture, vision and message; the second the four tribute buttons, under the name. Lines 2 and 3 stay empty (no size); DescribeDipFit counts the lines drawn.
			for (int Line = 0; Line < 4; ++Line)
			{
				UHorizontalBox LineBox = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, FName(f"DipLine_{Slot}_{Line}")));
				RowBox.AddChildToVerticalBox(LineBox).SetPadding(FMargin(Line > 0 ? 22.0 : 0.0, 0.0, 0.0, 0.0));
				DipLines.Add(LineBox);
			}
			UHorizontalBox MenuBox = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, FName(f"DipMenuBox_{Slot}")));
			RowBox.AddChildToVerticalBox(MenuBox).SetPadding(FMargin(0.0, 3.0, 0.0, 0.0));
			DipMenuBoxes.Add(MenuBox);

			USizeBox SwatchBox = Cast<USizeBox>(ConstructWidget(USizeBox, FName(f"DipSwatchBox_{Slot}")));
			SwatchBox.SetWidthOverride(14.0);
			SwatchBox.SetHeightOverride(14.0);
			UBorder Swatch = Cast<UBorder>(ConstructWidget(UBorder, FName(f"DipSwatch_{Slot}")));
			SwatchBox.SetContent(Swatch);
			DipSwatchBoxes.Add(SwatchBox);
			DipSwatches.Add(Swatch);
			DipNames.Add(MakeText(FName(f"DipName_{Slot}"), UHOLTextStyleHUDLabel));
			DipFactions.Add(MakeText(FName(f"DipFaction_{Slot}"), UHOLTextStyleHUDSmall));
			DipInfos.Add(MakeText(FName(f"DipInfo_{Slot}"), UHOLTextStyleHUDSmall));
			DipTheirs.Add(MakeText(FName(f"DipTheir_{Slot}"), UHOLTextStyleHUDSmall));
			// The three stance buttons (layouts 0 and 2), the chip (1) and the drop-down's head (2): Enemy 0, Neutral 1, Ally 2 as the stances.
			DipStanceButtons.Add(BindDipButton(MakeDipButton(FName(f"DipEnemy_{Slot}")), Slot, HOLDiplomacyRead::GetStanceEnemy()));
			DipStanceButtons.Add(BindDipButton(MakeDipButton(FName(f"DipNeutral_{Slot}")), Slot, HOLDiplomacyRead::GetStanceNeutral()));
			DipStanceButtons.Add(BindDipButton(MakeDipButton(FName(f"DipAlly_{Slot}")), Slot, HOLDiplomacyRead::GetStanceAlly()));
			DipChips.Add(BindDipButton(MakeDipButton(FName(f"DipChip_{Slot}")), Slot, DipKindChip));
			DipMenuButtons.Add(BindDipButton(MakeDipButton(FName(f"DipMenu_{Slot}")), Slot, DipKindMenu));
			DipVisionButtons.Add(BindDipButton(MakeDipButton(FName(f"DipVision_{Slot}")), Slot, DipKindVision));
			for (int Button = 0; Button < HOLDiplomacyPanel::TributeButtonCount; ++Button)
			{
				const int Resource = HOLDiplomacyPanel::TributeResource(Button);
				DipTributeButtons.Add(BindDipButton(MakeDipButton(HOLDiplomacyPanel::TributeControlName(Slot, Resource)), Slot, HOLDiplomacyPanel::TributeKind(Resource)));
			}
			DipMessageButtons.Add(BindDipButton(MakeDipButton(FName(f"DipMessage_{Slot}")), Slot, DipKindMessage));
		}
		for (int Slot = 0; Slot < DipMaxRows; ++Slot)
			DipRows.Add(FHOLDiplomacyRowView());

		// The foot: the tax, written once (the user's answer of 2026-11-04), and the reason of the greyed tributes when there is no Market.
		UHorizontalBox Foot = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, n"DiplomacyFoot"));
		Column.AddChildToVerticalBox(Foot).SetPadding(FMargin(0.0, 4.0, 0.0, 0.0));
		DipTaxText = MakeText(n"DiplomacyTax", UHOLTextStyleHUDLabel);
		DipAdd(Foot, DipTaxText, 0.0);
		UHorizontalBox Reason = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, n"DiplomacyReason"));
		Column.AddChildToVerticalBox(Reason).SetPadding(FMargin(0.0, 0.0, 0.0, 0.0));
		DipReasonText = MakeText(n"DiplomacyReasonText", UHOLTextStyleHUDLabel);
		DipAdd(Reason, DipReasonText, 0.0);
	}

	// A control of a line: added to a line with its gap.
	void DipAdd(UHorizontalBox Line, UWidget Widget, float Gap = 8.0)
	{
		UHorizontalBoxSlot Added = Line.AddChildToHorizontalBox(Widget);
		Added.SetVerticalAlignment(EVerticalAlignment::VAlign_Center);
		Added.SetPadding(FMargin(0.0, 0.0, Gap, 0.0));
	}

	USizeBox DipWide(UWidget Widget, float Width, FName BoxName)
	{
		USizeBox Box = Cast<USizeBox>(ConstructWidget(USizeBox, BoxName));
		Box.SetMinDesiredWidth(Width);
		Box.SetContent(Widget);
		return Box;
	}

	// Where the controls of a line go, by layout (the same widgets every time: ClearChildren only detaches them).
	void PlaceDipRow(int Slot, int Layout)
	{
		for (int Line = 0; Line < 4; ++Line)
			DipLines[Slot * 4 + Line].ClearChildren();
		DipMenuBoxes[Slot].ClearChildren();
		UHorizontalBox First = DipLines[Slot * 4];
		UHorizontalBox Second = DipLines[Slot * 4 + 1];
		DipAdd(First, DipSwatchBoxes[Slot], 8.0);
		// The four tribute buttons, the player's second line in every layout.
		for (int Button = 0; Button < HOLDiplomacyPanel::TributeButtonCount; ++Button)
			DipAdd(Second, DipTributeButtons[Slot * 4 + Button], Button + 1 < HOLDiplomacyPanel::TributeButtonCount ? 4.0 : 14.0);
		// D768: how the other considers the viewer ("Sa posture : Neutre"), at the end of the same second line in every layout.
		DipAdd(Second, DipTheirs[Slot], 0.0);
		if (Layout == 0)
		{
			// One wide line: colour, name, faction, lives | three buttons, the wait | vision, message; the tributes under.
			DipAdd(First, DipWide(DipNames[Slot], 110.0, FName(f"DipNameBox_{Slot}")), 10.0);
			DipAdd(First, DipWide(DipFactions[Slot], 150.0, FName(f"DipFactionBox_{Slot}")), 10.0);
			DipAdd(First, DipWide(DipInfos[Slot], 60.0, FName(f"DipInfoBox_{Slot}")), 14.0);
			DipAdd(First, DipStanceButtons[Slot * 3 + 2], 4.0);
			DipAdd(First, DipStanceButtons[Slot * 3 + 1], 4.0);
			DipAdd(First, DipStanceButtons[Slot * 3 + 0], 14.0);
			DipAdd(First, DipVisionButtons[Slot], 6.0);
			DipAdd(First, DipMessageButtons[Slot], 0.0);
		}
		else if (Layout == 1)
		{
			// Narrow: colour, name, faction, lives, the chip, vision, message on one line; the tributes under.
			DipAdd(First, DipWide(DipNames[Slot], 70.0, FName(f"DipNameBox_{Slot}")), 6.0);
			DipAdd(First, DipFactions[Slot], 6.0);
			DipAdd(First, DipInfos[Slot], 8.0);
			DipAdd(First, DipChips[Slot], 6.0);
			DipAdd(First, DipVisionButtons[Slot], 4.0);
			DipAdd(First, DipMessageButtons[Slot], 0.0);
		}
		else
		{
			// Compact: colour, name, faction, lives, the drop-down's head, vision, message on one line; the tributes under; the drop-down opens under them.
			DipAdd(First, DipWide(DipNames[Slot], 70.0, FName(f"DipNameBox_{Slot}")), 6.0);
			DipAdd(First, DipFactions[Slot], 6.0);
			DipAdd(First, DipInfos[Slot], 8.0);
			DipAdd(First, DipMenuButtons[Slot], 6.0);
			DipAdd(First, DipVisionButtons[Slot], 4.0);
			DipAdd(First, DipMessageButtons[Slot], 0.0);
			DipAdd(DipMenuBoxes[Slot], DipStanceButtons[Slot * 3 + 2], 4.0);
			DipAdd(DipMenuBoxes[Slot], DipStanceButtons[Slot * 3 + 1], 4.0);
			DipAdd(DipMenuBoxes[Slot], DipStanceButtons[Slot * 3 + 0], 0.0);
		}
	}

	// Tints over the buttons' dark: a stance's colour on its active button or chip (the brush is nearly black, so the factors are large).
	FLinearColor DipStanceTint(int Stance) const
	{
		if (Stance == HOLDiplomacyRead::GetStanceAlly())
			return FLinearColor(2.6, 8.0, 2.8, 1.0);
		if (Stance == HOLDiplomacyRead::GetStanceNeutral())
			return FLinearColor(8.5, 7.1, 1.7, 1.0);
		return FLinearColor(8.5, 2.1, 1.7, 1.0);
	}

	// The text colours of the stances (the tints above are for the buttons' near-black brush): green, yellow, red.
	FLinearColor DipStanceTextColor(int Stance) const
	{
		if (Stance == HOLDiplomacyRead::GetStanceAlly())
			return FLinearColor(0.45, 0.85, 0.5, 1.0);
		if (Stance == HOLDiplomacyRead::GetStanceNeutral())
			return FLinearColor(0.95, 0.82, 0.35, 1.0);
		return FLinearColor(0.95, 0.4, 0.35, 1.0);
	}

	// A control shown or not (collapsed: no room), greyed or not (its click ignored), its label and tooltip.
	void DipSetButton(UButton Button, bool bShown, bool bEnabled, FText Label, FText Tip, FLinearColor Tint)
	{
		Button.SetVisibility(bShown ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
		if (!bShown)
			return;
		UHOLScriptScreen::SetButtonGreyed(Button, !bEnabled);
		// Greyed: the whole control dimmed (the muted label alone was too close to the normal one to tell them apart).
		Button.SetRenderOpacity(bEnabled ? 1.0 : 0.45);
		Button.SetBackgroundColor(Tint);
		UCommonTextBlock LabelText = DipLabelOf(Button);
		LabelText.SetText(Label);
		LabelText.SetColorAndOpacity(bEnabled ? UHOLScriptScreen::GetTextColor() : UHOLScriptScreen::GetMutedColor());
		Button.SetToolTipText(Tip);
	}

	void RefreshDiplomacy()
	{
		const int Viewer = GetLocalSlot();
		const bool bPlays = Viewer >= 0;
		DipTexts = "";
		DipButtonPanel.SetVisibility(bPlays ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
		DipOpenLabel.SetText(HOLDiplomacyPanelText::PatternText(HOLDiplomacyPanelText::Button));
		DipOpenButton.SetToolTipText(HOLDiplomacyPanelText::PatternText(HOLDiplomacyPanelText::ButtonTip));
		DipOpenLabel.SetColorAndOpacity(bDipOpen ? UHOLScriptScreen::GetMutedColor() : UHOLScriptScreen::GetTextColor());
		// Left of the menu's buttons (the C++ screen's box), at their height.
		FVector2D MenuLow;
		FVector2D MenuHigh;
		const FVector2D Room = GetViewportSlateSize();
		if (TopBar != nullptr && GetWidgetBox(TopBar.MenuPanel, MenuLow, MenuHigh))
		{
			const float Right = Math::Max(0.0, Room.X - MenuLow.X + 6.0);
			if (Math::Abs(Right - DipButtonRight) > 0.5 || Math::Abs(MenuLow.Y - DipPanelTop) > 0.5)
			{
				DipButtonRight = Right;
				DipPanelTop = MenuLow.Y;
				DipButtonSlot.SetPadding(FMargin(0.0, Math::Max(4.0, MenuLow.Y), Right, 0.0));
			}
		}
		if (!bPlays)
			bDipOpen = false;
		DipPanelBox.SetVisibility(bDipOpen ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
		if (!bDipOpen)
			return;

		const int Layout = HOLDiplomacyRead::GetPanelLayout();
		const bool bDipMode = HOLDiplomacyRead::IsDiplomacyMode();
		bDipModeNow = bDipMode;
		if (Layout != DipLayout)
		{
			DipLayout = Layout;
			DipMenuSlot = -1;
			for (int Slot = 0; Slot < DipMaxRows; ++Slot)
				PlaceDipRow(Slot, Layout);
		}
		PlaceDipPanel(Layout, Room);
		DipTitleText.SetText(HOLDiplomacyPanelText::PatternText(HOLDiplomacyPanelText::Title));
		DipLockedText.SetText(FText());
		DipLockedText.SetColorAndOpacity(UHOLScriptScreen::GetMutedColor());
		DipCloseLabel.SetText(HOLDiplomacyPanelText::PatternText(HOLDiplomacyPanelText::Close));

		const bool bViewerDefeated = HOLHero::IsSlotDefeated(Viewer);
		const bool bMarket = HOLDiplomacyRead::HasFinishedMarket(Viewer);
		const int Tax = HOLDiplomacyRead::GetTributeTaxPercent();
		DipTaxText.SetText(FText::FromString(HOLDiplomacyPanelText::Format(HOLDiplomacyPanelText::TaxNote, f"{Tax}")));
		DipTaxText.SetColorAndOpacity(UHOLScriptScreen::GetMutedColor());
		// Without a finished Market the tributes are greyed: the reason is written here, not only in a tooltip.
		DipReasonText.SetText(bMarket ? FText() : HOLDiplomacyPanelText::PatternText(HOLDiplomacyPanelText::TributeNoMarket));
		DipReasonText.SetVisibility(bMarket ? ESlateVisibility::Collapsed : ESlateVisibility::HitTestInvisible);
		DipReasonText.SetColorAndOpacity(UHOLScriptScreen::GetTextColor());
		for (int Slot = 0; Slot < DipMaxRows; ++Slot)
		{
			const bool bThere = HOLDiplomacyRead::IsSlotInMatch(Slot);
			DipRowBoxes[Slot].SetVisibility(bThere ? ESlateVisibility::SelfHitTestInvisible : ESlateVisibility::Collapsed);
			DipRowButtons[Slot].SetVisibility(bThere ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
			if (!bThere)
			{
				DipRows[Slot] = FHOLDiplomacyRowView();
				continue;
			}
			FHOLDiplomacyRowView Row = HOLDiplomacyPanel::MakeRow(bDipMode, Viewer, bViewerDefeated, Slot, HOLDiplomacyRead::IsSlotAI(Slot),
				HOLHero::IsSlotDefeated(Slot), HOLDiplomacyRead::GetStance(Viewer, Slot), HOLDiplomacyRead::GetStance(Slot, Viewer),
				HOLDiplomacyRead::GetVision(Viewer, Slot), bMarket, Tax);
			DipRows[Slot] = Row;
			ShowDipRow(Slot, Row, Layout, Viewer);
		}
	}

	// The height the whole panel would take with every player's two lines shown (px at the HUD's scale): the rows' own height plus what the
	// head and the foot take around the scrolling area. 0 while the boxes are not drawn yet.
	float DipNeededHeight() const
	{
		FVector2D PanelLow;
		FVector2D PanelHigh;
		FVector2D ScrollLow;
		FVector2D ScrollHigh;
		FVector2D RowsLow;
		FVector2D RowsHigh;
		if (!GetWidgetBox(DipPanel, PanelLow, PanelHigh) || !GetWidgetBox(DipScroll, ScrollLow, ScrollHigh) || !GetWidgetBox(DipRowsBox, RowsLow, RowsHigh))
			return 0.0;
		return (PanelHigh.Y - PanelLow.Y) - (ScrollHigh.Y - ScrollLow.Y) + (RowsHigh.Y - RowsLow.Y) + 4.0;
	}

	// The panel's place and room by layout, from where the other blocks are now (px at the HUD's scale). Once a player takes two lines only,
	// the frame is lengthened so that all the players fit (up into the room kept for the thread's lines in the narrow layout, never over the
	// table, the top bar, the minimap or the hero's block); where even that is short, the rows scroll.
	void PlaceDipPanel(int Layout, FVector2D Room)
	{
		const float Needed = DipNeededHeight();
		float Top = 150.0;
		float MaxHeight = 400.0;
		EHorizontalAlignment Horizontal = EHorizontalAlignment::HAlign_Center;
		EVerticalAlignment Vertical = EVerticalAlignment::VAlign_Top;
		FMargin Margin = FMargin(0.0);
		if (Layout == 0)
		{
			// Centred, high: clear of the top bar, the table at the right and the bottom bar (330 px kept below).
			MaxHeight = Math::Max(160.0, Room.Y - Top - 330.0);
			if (Needed > MaxHeight)
			{
				const float Limit = Top + MaxHeight;
				Top = Math::Max(80.0, Limit - Needed);
				MaxHeight = Limit - Top;
			}
			Margin = FMargin(0.0, Top, 0.0, 0.0);
		}
		else if (Layout == 1)
		{
			// At the right, under the players' table and the thread's five lines (they fade; the place stays), over the minimap's.
			FVector2D TableLow;
			FVector2D TableHigh;
			float Under = 72.0;
			if (GetGameScreenBox(n"PlayersPanel", TableLow, TableHigh))
				Under = TableHigh.Y;
			Top = Under + 6.0 + 5.0 * 26.0 + 6.0;
			MaxHeight = Math::Max(160.0, Room.Y - Top - 262.0);
			if (Needed > MaxHeight)
			{
				const float Limit = Top + MaxHeight;
				Top = Math::Max(Under + 6.0, Limit - Needed);
				MaxHeight = Limit - Top;
			}
			Horizontal = EHorizontalAlignment::HAlign_Right;
			Margin = FMargin(0.0, Top, 16.0, 0.0);
		}
		else
		{
			// Bottom left, over the hero's block (its top edge, or the bottom bar's place when it is hidden), under the cheats' panel.
			FVector2D HeroLow;
			FVector2D HeroHigh;
			float Limit = Room.Y - GetBottomLeftPlace().Bottom;
			if (GetWidgetBox(HeroPanel, HeroLow, HeroHigh))
				Limit = HeroLow.Y;
			Top = Math::Max(CheatBottom() + 8.0, 80.0);
			MaxHeight = Math::Max(120.0, Limit - 8.0 - Top);
			Horizontal = EHorizontalAlignment::HAlign_Left;
			Vertical = EVerticalAlignment::VAlign_Bottom;
			Margin = FMargin(16.0, 0.0, 0.0, Math::Max(0.0, Room.Y - Limit + 8.0));
		}
		DipPanelSlot.SetHorizontalAlignment(Horizontal);
		DipPanelSlot.SetVerticalAlignment(Vertical);
		DipPanelSlot.SetPadding(Margin);
		DipPanelBox.SetMaxDesiredHeight(MaxHeight);
	}

	// One line from its row.
	void ShowDipRow(int Slot, FHOLDiplomacyRowView Row, int Layout, int Viewer)
	{
		DipRowBoxes[Slot].SetRenderOpacity(Row.bDefeated ? 0.45 : 1.0);
		DipSwatches[Slot].SetBrushColor(HOLDiplomacyRead::GetSlotColor(Slot));
		DipNames[Slot].SetText(FText::FromString(HOLDiplomacyRead::GetSlotNameText(Viewer, Slot)));
		DipNames[Slot].SetColorAndOpacity(HOLDiplomacyRead::GetSlotColor(Slot));
		DipFactions[Slot].SetText(FText::FromString(HOLDiplomacyRead::GetSlotFactionText(Slot)));
		DipFactions[Slot].SetColorAndOpacity(UHOLScriptScreen::GetMutedColor());
		FString Info = HOLDiplomacyRead::GetSlotLivesText(Viewer, Slot);
		if (Info.IsEmpty())
			Info = HOLDiplomacyRead::GetSlotStateText(Viewer, Slot);
		DipInfos[Slot].SetText(FText::FromString(Info));
		DipInfos[Slot].SetColorAndOpacity(UHOLScriptScreen::GetMutedColor());

		// The posture controls: none on the viewer's own line; greyed when locked (the standard modes, an AI, a defeated player).
		const bool bControls = !Row.bSelf;
		const bool bStances = bControls && bDipModeNow;
		for (int Stance = HOLDiplomacyRead::GetStanceEnemy(); Stance <= HOLDiplomacyRead::GetStanceAlly(); ++Stance)
		{
			const bool bActive = Row.MyStance == Stance;
			DipSetButton(DipStanceButtons[Slot * 3 + Stance], bStances && (Layout == 0 || (Layout == 2 && DipMenuSlot == Slot)), Row.bStanceEditable,
				HOLDiplomacyPanelText::StanceLabel(Stance), FText(), bActive ? DipStanceTint(Stance) : FLinearColor(1.0, 1.0, 1.0, 1.0));
		}
		DipSetButton(DipChips[Slot], bStances && Layout == 1, Row.bStanceEditable, HOLDiplomacyPanelText::StanceLabel(Row.MyStance), FText(), DipStanceTint(Row.MyStance));
		DipSetButton(DipMenuButtons[Slot], bStances && Layout == 2, Row.bStanceEditable,
			FText::FromString(HOLDiplomacyPanelText::StanceLabel(Row.MyStance).ToString() + " v"), FText(), DipStanceTint(Row.MyStance));
		// No waiting state (2026-11-04): only the alliance needs both sides. D768: instead, how the other considers the viewer, "Sa posture : Neutre".
		DipTheirs[Slot].SetVisibility(Row.bShowTheirStance ? ESlateVisibility::SelfHitTestInvisible : ESlateVisibility::Collapsed);
		DipTheirs[Slot].SetText(FText::FromString(HOLDiplomacyPanelText::TheirStanceText(Row.TheirStance)));
		DipTheirs[Slot].SetColorAndOpacity(DipStanceTextColor(Row.TheirStance));

		// Vision (checked: [x]), tribute (with the tax, greyed without a Market), private message.
		const FString Mark = Row.bVisionChecked ? "[x] " : "[ ] ";
		DipSetButton(DipVisionButtons[Slot], bStances, Row.bVisionEnabled, FText::FromString(Mark + HOLDiplomacyPanelText::Format(HOLDiplomacyPanelText::Vision)),
			HOLDiplomacyPanelText::PatternText(HOLDiplomacyPanelText::VisionTip), Row.bVisionChecked ? DipStanceTint(HOLDiplomacyRead::GetStanceAlly()) : FLinearColor(1.0, 1.0, 1.0, 1.0));
		// The four tributes: one button a resource, each greyed without a Market or toward a player out of the match, the reason in a tooltip (and in the foot).
		for (int Button = 0; Button < HOLDiplomacyPanel::TributeButtonCount; ++Button)
		{
			const FString ResourceName = HOLDiplomacyPanelText::ResourceName(HOLDiplomacyPanel::TributeResource(Button));
			DipSetButton(DipTributeButtons[Slot * 4 + Button], bControls, Row.bTributeEnabled, FText::FromString(HOLDiplomacyPanelText::Format(HOLDiplomacyPanelText::Tribute, ResourceName)),
				Row.bNoMarket ? HOLDiplomacyPanelText::PatternText(HOLDiplomacyPanelText::TributeNoMarket) : FText::FromString(HOLDiplomacyPanelText::Format(HOLDiplomacyPanelText::TributeTip, ResourceName, f"{Row.TaxPercent}")),
				FLinearColor(1.0, 1.0, 1.0, 1.0));
		}
		DipSetButton(DipMessageButtons[Slot], bControls, Row.bMessageEnabled, HOLDiplomacyPanelText::PatternText(HOLDiplomacyPanelText::Message),
			HOLDiplomacyPanelText::PatternText(HOLDiplomacyPanelText::MessageTip), FLinearColor(1.0, 1.0, 1.0, 1.0));
		DipMenuBoxes[Slot].SetVisibility(Layout == 2 && DipMenuSlot == Slot ? ESlateVisibility::SelfHitTestInvisible : ESlateVisibility::Collapsed);
		DipTexts += (DipTexts.IsEmpty() ? "" : " || ") + HOLDiplomacyRead::GetSlotNameText(Viewer, Slot) + " (" + HOLDiplomacyRead::GetSlotFactionText(Slot) + ") "
			+ Info + " | " + HOLDiplomacyPanelText::StanceLabel(Row.MyStance).ToString()
			+ " | " + Row.Describe;
	}

	// A click on a control of the panel (the mouse's, through UHOLDiplomacyClick, or hol.HUD.Click by the control's name): Kind 0..2 a stance
	// (Enemy, Neutral, Ally), 3 the chip (the next stance), 4 the drop-down, 5 vision, 7 message, 8 close, 9 the top button, 20 + a resource a tribute button.
	// A hidden or greyed control does nothing (false). The server decides the rest (the order is taken at the next step).
	bool PanelClick(int Slot, int Kind)
	{
		if (Kind == 9)
			return ToggleDiplomacy();
		if (!bDipOpen)
			return false;
		if (Kind == 8)
		{
			bDipOpen = false;
			DipPanelBox.SetVisibility(ESlateVisibility::Collapsed);
			return true;
		}
		if (Slot < 0 || Slot >= DipMaxRows)
			return false;
		const FHOLDiplomacyRowView Row = DipRows[Slot];
		AHOLPlayerController Controller = Cast<AHOLPlayerController>(GetOwningPlayer());
		if (Row.Slot != Slot || Row.bSelf || Controller == nullptr)
			return false;
		if (Kind >= HOLDiplomacyRead::GetStanceEnemy() && Kind <= HOLDiplomacyRead::GetStanceAlly())
		{
			if (!Row.bStanceEditable || !DipStanceButtons[Slot * 3 + Kind].IsVisible())
				return false;
			HOLRpc::RequestStance(Controller, Slot, Kind);
			DipMenuSlot = -1;
			return true;
		}
		if (Kind == DipKindChip)
		{
			if (!Row.bStanceEditable || !DipChips[Slot].IsVisible())
				return false;
			HOLRpc::RequestStance(Controller, Slot, HOLDiplomacyPanel::NextStance(Row.MyStance));
			return true;
		}
		if (Kind == DipKindMenu)
		{
			if (!Row.bStanceEditable || !DipMenuButtons[Slot].IsVisible())
				return false;
			DipMenuSlot = DipMenuSlot == Slot ? -1 : Slot;
			return true;
		}
		if (Kind == DipKindVision)
		{
			if (!Row.bVisionEnabled || !DipVisionButtons[Slot].IsVisible())
				return false;
			HOLRpc::RequestVision(Controller, Slot, !Row.bVisionChecked);
			return true;
		}
		// A tribute button (E-diplomacy_locked): its kind says its resource; greyed (no Market, out of the match) it does nothing.
		const int TributeResource = HOLDiplomacyPanel::TributeResourceOfKind(Kind);
		if (TributeResource >= 0)
		{
			if (!Row.bTributeEnabled)
				return false;
			Controller.RequestPanelTribute(Slot, TributeResource, 100);
			return true;
		}
		// The Message button and the whole line (D872) both choose the private chat target; greyed (an AI, a defeated player) they choose nobody.
		if (Kind == DipKindMessage || Kind == DipKindRow)
		{
			const int Chosen = HOLDiplomacyPanel::ChatTargetOfClick(Kind, Slot, Row.bMessageEnabled);
			if (Chosen < 0)
				return false;
			DipMessageSlot = Chosen;
			RefreshChatInput();
			return true;
		}
		return false;
	}

	bool ToggleDiplomacy()
	{
		if (GetLocalSlot() < 0)
			return false;
		bDipOpen = !bDipOpen;
		Sound(bDipOpen ? HOLAudioEvent::UiOpen : HOLAudioEvent::UiClose);
		DipMenuSlot = -1;
		DipPanelBox.SetVisibility(bDipOpen ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
		return true;
	}

	// hol.HUD.Click names: DiplomacyButton, DiplomacyClose, Dip<Enemy|Neutral|Ally|Chip|Menu|Vision|Message>_<slot>, DipTribute_<slot>_<resource 0 food 1 wood 2 stone 3 gold>, DiplomacyKey (Ctrl + D).
	bool ClickDiplomacyName(FName WidgetName)
	{
		if (WidgetName == n"DiplomacyButton" || WidgetName == n"DiplomacyKey")
			return ToggleDiplomacy();
		// The rows' scrolling (what the mouse wheel does), for the scenarios: DipScrollEnd, DipScrollTop.
		if (WidgetName == n"DipScrollEnd" || WidgetName == n"DipScrollTop")
		{
			if (!bDipOpen)
				return false;
			if (WidgetName == n"DipScrollEnd")
				DipScroll.ScrollToEnd();
			else
				DipScroll.ScrollToStart();
			return true;
		}
		if (WidgetName == n"DiplomacyClose")
			return PanelClick(-1, 8);
		for (int Slot = 0; Slot < DipMaxRows; ++Slot)
		{
			if (WidgetName == FName(f"DipEnemy_{Slot}"))
				return PanelClick(Slot, HOLDiplomacyRead::GetStanceEnemy());
			if (WidgetName == FName(f"DipNeutral_{Slot}"))
				return PanelClick(Slot, HOLDiplomacyRead::GetStanceNeutral());
			if (WidgetName == FName(f"DipAlly_{Slot}"))
				return PanelClick(Slot, HOLDiplomacyRead::GetStanceAlly());
			if (WidgetName == FName(f"DipChip_{Slot}"))
				return PanelClick(Slot, DipKindChip);
			if (WidgetName == FName(f"DipMenu_{Slot}"))
				return PanelClick(Slot, DipKindMenu);
			if (WidgetName == FName(f"DipVision_{Slot}"))
				return PanelClick(Slot, DipKindVision);
			for (int Resource = 0; Resource < HOLDiplomacyPanel::TributeButtonCount; ++Resource)
			{
				if (WidgetName == HOLDiplomacyPanel::TributeControlName(Slot, Resource))
					return PanelClick(Slot, HOLDiplomacyPanel::TributeKind(Resource));
			}
			if (WidgetName == FName(f"DipMessage_{Slot}"))
				return PanelClick(Slot, DipKindMessage);
			if (WidgetName == FName(f"DipRowButton_{Slot}"))
				return PanelClick(Slot, DipKindRow);
		}
		return false;
	}

	void BuildVolcanoBanner(UOverlay Frame)
	{
		VolcanoPanel = MakePanel(n"VolcanoPanel");
		VolcanoPanel.SetVisibility(ESlateVisibility::Collapsed);
		VolcanoSlot = Frame.AddChildToOverlay(VolcanoPanel);
		VolcanoSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Left);
		VolcanoSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Top);
		VolcanoSlot.SetPadding(FMargin(16.0, VolcanoTop, 0.0, 0.0));
		VolcanoText = MakeText(n"VolcanoText", UHOLTextStyleHUDLabel);
		VolcanoPanel.SetContent(VolcanoText);
	}

	// The sacred sites' banner (S10): the previous second count (for the 60 s and 10 s announcements), the announcement shown and until when
	// (seconds of the match), its text and the line of Describe. The wording is provisional (Placeholders.txt).
	int SitePreviousSeconds = -1;
	int SiteAnnounceThreshold = 0;
	float SiteAnnounceUntil = 0.0;
	FString SiteAnnounceText = "";
	FString SiteTexts = "";
	const float SiteAnnounceSeconds = 8.0;

	// One line per site that has something to read (HOLVolcanoBanner::Make, from the library's views: the alert, the lava, the altar), then the
	// sacred sites' count.
	void RefreshVolcano()
	{
		TArray<FHOLVolcanoSiteView> Sites;
		const int Count = HOLVolcano::GetSiteCount();
		for (int Index = 0; Index < Count; Index++)
		{
			Sites.Add(HOLVolcano::GetSiteView(Index));
		}
		const FHOLVolcanoBannerView VolcanoView = HOLVolcanoBanner::Make(Sites);
		// ELROND-2245c (brief 3g instrumentation): one line each time the volcano line the HUD draws changes, with the server step and the game time, to compare with the
		// brain's "volcano bait trace" lines (same step = same view seconds, since both read the CeilToInt of the true seconds; H1 the HUD is refreshed less often than the brain thinks,
		// see "since last refresh"; H2 the HUD reads a replicated view that lags the server's; H3 the capture of the scenario is taken some frames after the evacuation line).
		const float VolcanoRefreshNow = Gameplay::GetTimeSeconds();
		if (VolcanoView.Text != VolcanoLoggedText)
		{
			VolcanoLoggedText = VolcanoView.Text;
			int HudSeconds = -1;
			for (int HudIndex = 0; HudIndex < Sites.Num(); HudIndex++)
			{
				if (Sites[HudIndex].Phase == 2)
					HudSeconds = Sites[HudIndex].SecondsToErupt;
			}
			const FString HudLine = VolcanoView.Text.Replace("\n", " / ");
			Log(n"LogHOLMatch", f"HUD volcano line: '{HudLine}' view seconds {HudSeconds} step {HOLHero::GetServerStep()} game time {VolcanoRefreshNow} s since last refresh {VolcanoRefreshNow - VolcanoLastRefreshTime} s");
		}
		VolcanoLastRefreshTime = VolcanoRefreshNow;
		// The sacred sites' count (S10): its lines go under the volcano's, in the same panel. The numbers are the game state's (UHOLSiteRulesLibrary,
		// namespace HOLSiteRules in script: the world context is implicit), the same on a client and on the server.
		int SiteLeader = -1;
		int SiteSeconds = -1;
		bool bSiteFrozen = false;
		int SiteWinner = -1;
		HOLSiteRules::GetVictoryCount(SiteLeader, SiteSeconds, bSiteFrozen, SiteWinner);
		const int SiteViewer = GetLocalSlot();
		const int SiteNameSlot = SiteWinner >= 0 ? SiteWinner : SiteLeader;
		const FString SiteName = (SiteNameSlot >= 0 && SiteViewer >= 0) ? HOLDiplomacyRead::GetSlotNameText(SiteViewer, SiteNameSlot) : "";
		const FHOLSiteBannerView SiteView = HOLSiteBanner::Make(SiteLeader, SiteSeconds, bSiteFrozen, SiteWinner, SiteName);
		const float SiteNow = float(Math::Max(0, HOLHero::GetServerStep())) / float(Math::Max(1, HOLHero::GetSimulationRateHz()));
		const int SiteThreshold = HOLSiteBanner::Announce(SitePreviousSeconds, SiteSeconds);
		if (SiteThreshold > 0)
		{
			SiteAnnounceThreshold = SiteThreshold;
			SiteAnnounceText = HOLSiteBanner::AnnounceText(SiteThreshold, SiteName);
			SiteAnnounceUntil = SiteNow + SiteAnnounceSeconds;
			Sound(HOLAudioEvent::AlertVolcano);
		}
		SitePreviousSeconds = SiteSeconds;
		const bool bSiteAnnouncing = SiteAnnounceThreshold > 0 && SiteNow < SiteAnnounceUntil && SiteWinner < 0;
		if (!bSiteAnnouncing)
			SiteAnnounceThreshold = 0;
		SiteTexts = SiteView.bVisible ? (SiteView.Describe + " | " + SiteView.Text + (bSiteAnnouncing ? f" | announce {SiteAnnounceThreshold} | " + SiteAnnounceText : "")) : "";
		FHOLVolcanoBannerView View = VolcanoView;
		if (SiteView.bVisible)
		{
			View.bVisible = true;
			View.Text = (VolcanoView.bVisible ? VolcanoView.Text + "\n" : "") + SiteView.Text + (bSiteAnnouncing ? "\n" + SiteAnnounceText : "");
		}
		VolcanoTexts = VolcanoView.Text.Replace("\n", " / ");
		// Under the cheats' panel (folded or open) and under the AI level line when it is there.
		const float Top = Math::Max(AILevelTopMin, CheatBottom() + AILevelGap) + (AILevelPanel.GetVisibility() == ESlateVisibility::Collapsed ? 0.0 : VolcanoAfterAILine);
		if (Math::Abs(Top - VolcanoTop) > 0.5)
		{
			VolcanoTop = Top;
			VolcanoSlot.SetPadding(FMargin(16.0, VolcanoTop, 0.0, 0.0));
		}
		VolcanoPanel.SetVisibility(View.bVisible ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
		VolcanoText.SetText(FText::FromString(View.Text));
		// The alert: a bell when the volcano's line appears (a site that speaks), not at each refresh.
		if (View.bVisible && !bVolcanoShown)
			Sound(HOLAudioEvent::AlertVolcano);
		bVolcanoShown = View.bVisible;
	}

	void BuildAILevelLine(UOverlay Frame)
	{
		AILevelPanel = MakePanel(n"AILevelPanel");
		AILevelPanel.SetVisibility(ESlateVisibility::Collapsed);
		AILevelSlot = Frame.AddChildToOverlay(AILevelPanel);
		AILevelSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Left);
		AILevelSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Top);
		AILevelSlot.SetPadding(FMargin(16.0, AILevelTop, 0.0, 0.0));
		AILevelText = MakeText(n"AILevelText", UHOLTextStyleHUDLabel);
		AILevelPanel.SetContent(AILevelText);
	}

	// One line per AI slot: its level, and for an Evolving one the stage it plays now (HOLAILives::Played, the brain's own rule, from the match's
	// clock). Hidden unless the trial tool set the times, and when the match has no AI.
	// The guided skirmish's objectives (HOLTutorialGuidedSkirmish.as, HOLTutorialObjectives.as): nothing in an ordinary match. In a guided one
	// the panel is built once, then the state of my slot is read twice a second and the engine moves on.
	void RefreshTutorialObjectives()
	{
		const float Now = Gameplay::GetTimeSeconds();
		if (!HOLTutorialGuidedSkirmish::ReadDue(Now, TutorialLastRead))
			return;
		TutorialLastRead = Now;
		const int Slot = GetLocalSlot();
		if (Slot < 0 || ScriptFrame == nullptr)
			return;
		if (TutorialObjectives == nullptr && TutorialChapters == nullptr)
		{
			const TArray<int> Levels = HOLTutorialGuidedSkirmish::ReadSlotLevels();
			if (HOLTutorialChapters::IsScriptedMatch(Levels, Slot, HOLTutorialChapters::IsStartedByTheTutorial()))
			{
				TutorialChapters = Cast<UHOLTutorialChaptersPanel>(NewObject(this, UHOLTutorialChaptersPanel));
				TutorialChapters.BuildChapters(this, ScriptFrame, HOLTutorialChapters::Chapters());
			}
			else if (HOLTutorialGuidedSkirmish::IsGuidedMatch(Levels, Slot))
			{
				TutorialObjectives = Cast<UHOLTutorialObjectivesPanel>(NewObject(this, UHOLTutorialObjectivesPanel));
				TutorialObjectives.Build(this, ScriptFrame, HOLTutorialGuidedSkirmish::Objectives());
			}
			else
				return;
		}
		const FHOLTutorialState State = HOLTutorialStateRead::FromWorld(this, HOLAISummary::ReadAISummary(Slot), Slot);
		if (TutorialChapters != nullptr)
			TutorialChapters.TickChapters(State);
		else
			TutorialObjectives.Tick(State);
	}

	void RefreshAILevel()
	{
		FString Text = "";
		if (HOLAITools::HasEvolveTimes())
		{
			const float Now = float(Math::Max(0, HOLHero::GetServerStep())) / float(Math::Max(1, HOLHero::GetSimulationRateHz()));
			const FHOLAILivesData Times;
			for (int Slot = 0; Slot < 8; Slot++)
			{
				const int Code = HOLAITools::GetSlotLevel(Slot);
				if (Code < 0)
					continue;
				const EHOLAIDifficulty Configured = EHOLAIDifficulty(Code);
				Text += (Text.IsEmpty() ? "" : "\n") + HOLAILives::LevelLine(Slot, Configured, HOLAILives::Played(Configured, Now, Times));
			}
		}
		AILevelTexts = Text.Replace("\n", " / ");
		// Under the cheats' panel, as tall as it is now (folded or open).
		const float Top = Math::Max(AILevelTopMin, CheatBottom() + AILevelGap);
		if (Math::Abs(Top - AILevelTop) > 0.5)
		{
			AILevelTop = Top;
			AILevelSlot.SetPadding(FMargin(16.0, AILevelTop, 0.0, 0.0));
		}
		AILevelPanel.SetVisibility(Text.IsEmpty() ? ESlateVisibility::Collapsed : ESlateVisibility::HitTestInvisible);
		AILevelText.SetText(FText::FromString(Text));
	}

	void BuildPauseScreen(UOverlay Frame)
	{
		PauseLayer = Cast<UBorder>(ConstructWidget(UBorder, n"PauseLayer"));
		PauseLayer.SetBrushColor(FLinearColor(0.0, 0.0, 0.0, 0.45));
		PauseLayer.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Center);
		PauseLayer.SetVerticalAlignment(EVerticalAlignment::VAlign_Center);
		PauseLayer.SetVisibility(ESlateVisibility::Collapsed);
		UOverlaySlot LayerSlot = Frame.AddChildToOverlay(PauseLayer);
		LayerSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Fill);
		LayerSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Fill);

		UBorder Panel = MakePanel(n"PausePanel");
		PauseLayer.SetContent(Panel);
		UVerticalBox Column = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, n"PauseColumn"));
		Panel.SetContent(Column);
		PauseTitleText = MakeText(n"PauseTitle", UHOLTextStyleHUD);
		PauseTitleText.SetText(HOLPauseScreenText::PatternText(HOLPauseScreenText::Title));
		Column.AddChildToVerticalBox(PauseTitleText).SetHorizontalAlignment(EHorizontalAlignment::HAlign_Center);
		PauseByText = MakeText(n"PauseBy", UHOLTextStyleHUDLabel);
		Column.AddChildToVerticalBox(PauseByText).SetPadding(FMargin(0.0, 8.0, 0.0, 0.0));
		PauseTimerText = MakeText(n"PauseTimer", UHOLTextStyleHUDLabel);
		Column.AddChildToVerticalBox(PauseTimerText).SetPadding(FMargin(0.0, 4.0, 0.0, 0.0));
		PauseLeftText = MakeText(n"PauseLeft", UHOLTextStyleHUDLabel);
		Column.AddChildToVerticalBox(PauseLeftText).SetPadding(FMargin(0.0, 4.0, 0.0, 0.0));
		PauseResumeButton = MakeButton(n"PauseResumeButton");
		PauseResumeButton.OnClicked.AddUFunction(this, n"HandlePauseResumeClicked");
		UVerticalBoxSlot ButtonSlot = Column.AddChildToVerticalBox(PauseResumeButton);
		ButtonSlot.SetPadding(FMargin(0.0, 12.0, 0.0, 0.0));
		ButtonSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Center);
		PauseResumeLabel = MakeText(n"PauseResumeLabel", UHOLTextStyleHUDLabel);
		PauseResumeLabel.SetText(HOLPauseScreenText::PatternText(HOLPauseScreenText::Resume));
		PauseResumeButton.AddChild(PauseResumeLabel);
	}

	// The hero's block: a panel bottom left (UHOLScriptScreen::GetBottomLeftPlace), the portrait left of a column (level,
	// HP's bar and text, XP's bar, abilities, the delay or the return's button).
	void BuildHeroBlock(UOverlay Frame)
	{
		HeroPanel = MakePanel(n"HeroPanel");
		HeroPanel.SetVisibility(ESlateVisibility::Collapsed);
		HeroPanelSlot = Frame.AddChildToOverlay(HeroPanel);
		HeroPanelSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Left);
		HeroPanelSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Bottom);
		HeroPanelSlot.SetPadding(GetBottomLeftPlace());

		UHorizontalBox Row = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, n"HeroRow"));
		HeroPanel.SetContent(Row);

		// The portrait: a square button, the player's colour with the hero's emblem over it (loop 7, one texture for all
		// the players: its room around the shield is transparent).
		USizeBox PortraitBox = Cast<USizeBox>(ConstructWidget(USizeBox, n"HeroPortraitBox"));
		PortraitBox.SetWidthOverride(PortraitSize);
		PortraitBox.SetHeightOverride(PortraitSize);
		UHorizontalBoxSlot PortraitSlot = Row.AddChildToHorizontalBox(PortraitBox);
		PortraitSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Top);
		PortraitSlot.SetPadding(FMargin(0.0, 0.0, 10.0, 0.0));
		HeroPortrait = MakeButton(n"HeroPortrait");
		HeroPortrait.OnClicked.AddUFunction(this, n"HandlePortraitClicked");
		PortraitBox.SetContent(HeroPortrait);
		HeroPortraitFill = Cast<UBorder>(ConstructWidget(UBorder, n"HeroPortraitFill"));
		HeroPortraitFill.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Fill);
		HeroPortraitFill.SetVerticalAlignment(EVerticalAlignment::VAlign_Fill);
		HeroPortraitFill.SetPadding(FMargin(2.0));
		HeroPortraitFill.SetVisibility(ESlateVisibility::HitTestInvisible);
		UButtonSlot FillSlot = Cast<UButtonSlot>(HeroPortrait.AddChild(HeroPortraitFill));
		FillSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Fill);
		FillSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Fill);
		FillSlot.SetPadding(FMargin(0.0));
		HeroPortraitEmblem = Cast<UImage>(ConstructWidget(UImage, n"HeroPortraitEmblem"));
		HeroPortraitEmblem.SetVisibility(ESlateVisibility::HitTestInvisible);
		UTexture2D Emblem = HOLHeroBlock::LoadEmblem();
		if (Emblem != nullptr)
			HeroPortraitEmblem.SetBrushFromTexture(Emblem, false);
		else
			Warning(f"Hero block: no emblem at {HOLHeroBlock::EmblemPath}");
		HeroPortraitFill.SetContent(HeroPortraitEmblem);

		UVerticalBox Column = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, n"HeroColumn"));
		Row.AddChildToHorizontalBox(Column);
		HeroLevelText = MakeText(n"HeroLevel", UHOLTextStyleHUD);
		Column.AddChildToVerticalBox(HeroLevelText);
		HeroHealthBar = MakeBar(n"HeroHealthBar", FLinearColor(0.25, 0.7, 0.2, 1.0));
		Column.AddChildToVerticalBox(SizedBar(n"HeroHealthBarBox", HeroHealthBar, 8.0)).SetPadding(FMargin(0.0, 3.0, 0.0, 1.0));
		HeroHealthText = MakeText(n"HeroHealth", UHOLTextStyleHUDLabel);
		Column.AddChildToVerticalBox(HeroHealthText);
		// The XP (J8b.4): gold, filled within the level, its numbers on hover; greyed while unknown.
		HeroXPBar = MakeBar(n"HeroXPBar", FLinearColor(0.85, 0.65, 0.15, 1.0));
		HeroXPBar.SetRenderOpacity(0.5);
		Column.AddChildToVerticalBox(SizedBar(n"HeroXPBarBox", HeroXPBar, 5.0)).SetPadding(FMargin(0.0, 3.0, 0.0, 3.0));
		// Three abilities' boxes (J8c.4): aura, cry, banner; each its icon, a dark curtain from the top over the share of its
		// cool-down left, the seconds left on it; its tooltip says what it does.
		UHorizontalBox Abilities = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, n"HeroAbilities"));
		Column.AddChildToVerticalBox(Abilities);
		for (int Index = 0; Index < 3; ++Index)
		{
			USizeBox AbilityBox = Cast<USizeBox>(ConstructWidget(USizeBox, FName(f"HeroAbilityBox{Index}")));
			AbilityBox.SetWidthOverride(AbilitySize);
			AbilityBox.SetHeightOverride(AbilitySize);
			UBorder Ability = Cast<UBorder>(ConstructWidget(UBorder, FName(f"HeroAbility{Index}")));
			Ability.SetBrushColor(FLinearColor(0.09, 0.09, 0.11, 1.0));
			Ability.SetPadding(FMargin(0.0));
			AbilityBox.SetContent(Ability);
			UOverlay Layers = Cast<UOverlay>(ConstructWidget(UOverlay, FName(f"HeroAbilityLayers{Index}")));
			Ability.SetContent(Layers);
			UImage Icon = Cast<UImage>(ConstructWidget(UImage, FName(f"HeroAbilityIcon{Index}")));
			UTexture2D IconTexture = HOLHeroBlock::LoadAbilityIcon(HOLHeroBlock::AbilityAt(Index));
			if (IconTexture != nullptr)
				Icon.SetBrushFromTexture(IconTexture, false);
			else
				Warning(f"Hero block: no icon for ability {Index}");
			UOverlaySlot IconSlot = Layers.AddChildToOverlay(Icon);
			IconSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Fill);
			IconSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Fill);
			IconSlot.SetPadding(FMargin(2.0));
			USizeBox Curtain = Cast<USizeBox>(ConstructWidget(USizeBox, FName(f"HeroAbilityCurtain{Index}")));
			Curtain.SetHeightOverride(0.0);
			UBorder CurtainFill = Cast<UBorder>(ConstructWidget(UBorder, FName(f"HeroAbilityCurtainFill{Index}")));
			CurtainFill.SetBrushColor(FLinearColor(0.0, 0.0, 0.0, 0.6));
			Curtain.SetContent(CurtainFill);
			UOverlaySlot CurtainSlot = Layers.AddChildToOverlay(Curtain);
			CurtainSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Fill);
			CurtainSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Top);
			UCommonTextBlock Seconds = MakeText(FName(f"HeroAbilitySeconds{Index}"), UHOLTextStyleHUDLabel);
			UOverlaySlot SecondsSlot = Layers.AddChildToOverlay(Seconds);
			SecondsSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Center);
			SecondsSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Center);
			HeroAbilityIcons.Add(Icon);
			HeroAbilityCurtains.Add(Curtain);
			HeroAbilitySeconds.Add(Seconds);
			Abilities.AddChildToHorizontalBox(AbilityBox).SetPadding(FMargin(0.0, 0.0, 4.0, 0.0));
			HeroAbilities.Add(Ability);
		}
		HeroStatusText = MakeText(n"HeroStatus", UHOLTextStyleHUDLabel);
		HeroStatusText.SetVisibility(ESlateVisibility::Collapsed);
		Column.AddChildToVerticalBox(HeroStatusText).SetPadding(FMargin(0.0, 4.0, 0.0, 0.0));

		// The return's button, under the abilities (ready only).
		HeroReturnButton = MakeButton(n"HeroReturnButton");
		HeroReturnButton.SetVisibility(ESlateVisibility::Collapsed);
		HeroReturnButton.OnClicked.AddUFunction(this, n"HandleReturnClicked");
		Column.AddChildToVerticalBox(HeroReturnButton).SetPadding(FMargin(0.0, 4.0, 0.0, 0.0));
		UHorizontalBox ReturnRow = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, n"HeroReturnRow"));
		ReturnRow.SetVisibility(ESlateVisibility::HitTestInvisible);
		HeroReturnButton.AddChild(ReturnRow);
		HeroReturnLabel = MakeText(n"HeroReturnLabel", UHOLTextStyleHUDLabel);
		ReturnRow.AddChildToHorizontalBox(HeroReturnLabel);
		HeroReturnPrice = MakeText(n"HeroReturnPrice", UHOLTextStyleHUDLabel);
		ReturnRow.AddChildToHorizontalBox(HeroReturnPrice);

		// T5: the talent point's reminder under the abilities, a button while the advised choice exists; hidden with no point.
		HeroTalentButton = MakeButton(n"HeroTalentButton");
		HeroTalentButton.SetVisibility(ESlateVisibility::Collapsed);
		HeroTalentButton.OnClicked.AddUFunction(this, n"HandleTalentClicked");
		Column.AddChildToVerticalBox(HeroTalentButton).SetPadding(FMargin(0.0, 4.0, 0.0, 0.0));
		HeroTalentLabel = MakeText(n"HeroTalentLabel", UHOLTextStyleHUDLabel);
		HeroTalentLabel.SetVisibility(ESlateVisibility::HitTestInvisible);
		HeroTalentButton.AddChild(HeroTalentLabel);

		// The notice and the list wrap at the block's width (a long effect would otherwise widen the whole block when a talent is taken).
		HeroTalentNoticeLabel = MakeText(n"HeroTalentNoticeLabel", UHOLTextStyleHUDLabel);
		HeroTalentNoticeLabel.SetVisibility(ESlateVisibility::Collapsed);
		HeroTalentNoticeLabel.SetWrapTextAt(BarWidth);
		Column.AddChildToVerticalBox(WrappedBox(n"HeroTalentNoticeBox", HeroTalentNoticeLabel)).SetPadding(FMargin(0.0, 4.0, 0.0, 0.0));
		HeroTalentListLabel = MakeText(n"HeroTalentListLabel", UHOLTextStyleHUDLabel);
		HeroTalentListLabel.SetVisibility(ESlateVisibility::Collapsed);
		HeroTalentListLabel.SetWrapTextAt(BarWidth);
		Column.AddChildToVerticalBox(WrappedBox(n"HeroTalentListBox", HeroTalentListLabel)).SetPadding(FMargin(0.0, 2.0, 0.0, 0.0));
		// TQ5 = A: one icon per talent taken (a click opens the tree), its hover the talent's name and effect.
		HeroTalentIcons = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, n"HeroTalentIcons"));
		HeroTalentIcons.SetVisibility(ESlateVisibility::Collapsed);
		Column.AddChildToVerticalBox(HeroTalentIcons).SetPadding(FMargin(0.0, 3.0, 0.0, 0.0));
		const int IconCount = HOLTalent::PointsEarned(HOLHero::GetMaxLevel());
		for (int Index = 0; Index < IconCount; ++Index)
		{
			USizeBox IconBox = Cast<USizeBox>(ConstructWidget(USizeBox, FName(f"HeroTalentIconBox{Index}")));
			IconBox.SetWidthOverride(AbilitySize);
			IconBox.SetHeightOverride(AbilitySize);
			UButton Icon = MakeButton(FName(f"HeroTalentIcon{Index}"));
			Icon.OnClicked.AddUFunction(this, n"HandleTalentClicked");
			Icon.SetVisibility(ESlateVisibility::Collapsed);
			IconBox.SetContent(Icon);
			UImage Picture = Cast<UImage>(ConstructWidget(UImage, FName(f"HeroTalentIconImage{Index}")));
			Picture.SetVisibility(ESlateVisibility::HitTestInvisible);
			UButtonSlot PictureSlot = Cast<UButtonSlot>(Icon.AddChild(Picture));
			PictureSlot.SetPadding(FMargin(0.0));
			PictureSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Fill);
			PictureSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Fill);
			HeroTalentIcons.AddChildToHorizontalBox(IconBox).SetPadding(FMargin(0.0, 0.0, 4.0, 0.0));
			TalentIconButtons.Add(Icon);
			TalentIconImages.Add(Picture);
		}
	}

	// The tree window (TQ4 = A): a panel in the middle of the screen, no dim layer (the game goes on under it, only the panel takes the clicks). A
	// title and a close button, the points kept, the three family heads, then 5 rows of 3 cells (the row's number at the left); each cell a button
	// whose label is the talent's name and whose hover is its name and effect; the advised choice (D105) at the foot.
	void BuildTalentWindow(UOverlay Frame)
	{
		TalentWindow = MakePanel(n"TalentWindow");
		TalentWindow.SetVisibility(ESlateVisibility::Collapsed);
		UOverlaySlot WindowSlot = Frame.AddChildToOverlay(TalentWindow);
		WindowSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Center);
		WindowSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Center);
		UVerticalBox Column = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, n"TalentWindowColumn"));
		TalentWindow.SetContent(Column);

		UHorizontalBox Head = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, n"TalentWindowHead"));
		Column.AddChildToVerticalBox(Head);
		TalentWindowTitle = MakeText(n"TalentWindowTitle", UHOLTextStyleHUD);
		Head.AddChildToHorizontalBox(TalentWindowTitle).SetVerticalAlignment(EVerticalAlignment::VAlign_Center);
		TalentWindowPoints = MakeText(n"TalentWindowPoints", UHOLTextStyleHUDLabel);
		UHorizontalBoxSlot PointsSlot = Head.AddChildToHorizontalBox(TalentWindowPoints);
		PointsSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Center);
		PointsSlot.SetPadding(FMargin(24.0, 0.0, 24.0, 0.0));
		TalentWindowClose = MakeButton(n"TalentWindowClose");
		TalentWindowClose.OnClicked.AddUFunction(this, n"HandleTalentWindowClose");
		Head.AddChildToHorizontalBox(TalentWindowClose);
		TalentWindowCloseLabel = MakeText(n"TalentWindowCloseLabel", UHOLTextStyleHUDLabel);
		TalentWindowCloseLabel.SetVisibility(ESlateVisibility::HitTestInvisible);
		TalentWindowClose.AddChild(TalentWindowCloseLabel);

		// The family heads, over the columns (after the width of the row label).
		UHorizontalBox Heads = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, n"TalentWindowHeads"));
		Column.AddChildToVerticalBox(Heads).SetPadding(FMargin(0.0, 10.0, 0.0, 2.0));
		Heads.AddChildToHorizontalBox(TalentRowLabelBox(n"TalentWindowHeadsPad", nullptr));
		for (int Family = 0; Family < HOLTalent::FamilyCount; ++Family)
		{
			UCommonTextBlock FamilyHead = MakeText(FName(f"TalentWindowFamily{Family}"), UHOLTextStyleHUD);
			FamilyHead.SetJustification(ETextJustify::Center);
			USizeBox HeadBox = Cast<USizeBox>(ConstructWidget(USizeBox, FName(f"TalentWindowFamilyBox{Family}")));
			HeadBox.SetWidthOverride(TalentCellWidth);
			HeadBox.SetContent(FamilyHead);
			Heads.AddChildToHorizontalBox(HeadBox).SetPadding(FMargin(0.0, 0.0, 4.0, 0.0));
			TalentWindowFamilyHeads.Add(FamilyHead);
		}

		// All the game's rows (2 to 9): the ones past the prototype's maximum level are drawn greyed "plus tard" (HOLTalentTree::MakeWithLater).
		const int Rows = HOLTalent::RowCount;
		for (int Index = 0; Index < Rows; ++Index)
		{
			const int Row = HOLTalent::FirstRow + Index;
			UHorizontalBox RowBox = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, FName(f"TalentWindowRow{Row}")));
			Column.AddChildToVerticalBox(RowBox).SetPadding(FMargin(0.0, 3.0, 0.0, 0.0));
			UCommonTextBlock RowLabel = MakeText(FName(f"TalentWindowRowLabel{Row}"), UHOLTextStyleHUDLabel);
			RowBox.AddChildToHorizontalBox(TalentRowLabelBox(FName(f"TalentWindowRowLabelBox{Row}"), RowLabel)).SetVerticalAlignment(EVerticalAlignment::VAlign_Center);
			TalentWindowRowLabels.Add(RowLabel);
			for (int Family = 0; Family < HOLTalent::FamilyCount; ++Family)
			{
				USizeBox CellBox = Cast<USizeBox>(ConstructWidget(USizeBox, FName(f"HeroTalentCellBox_{Row}_{Family}")));
				CellBox.SetWidthOverride(TalentCellWidth);
				CellBox.SetMinDesiredHeight(40.0);
				UButton Cell = MakeButton(TalentCellName(Row, Family));
				// One handler a cell (a button's click does not say which): HandleCell0 .. HandleCell23, the row and the column from the number.
				Cell.OnClicked.AddUFunction(this, FName(f"HandleCell{Index * HOLTalent::FamilyCount + Family}"));
				CellBox.SetContent(Cell);
				// The talent's image (32 px) at the left of its name (REGLAGE talents_icons_compare, Q-talents-icons = A).
				UHorizontalBox CellLine = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, FName(f"HeroTalentCellLine_{Row}_{Family}")));
				CellLine.SetVisibility(ESlateVisibility::HitTestInvisible);
				Cell.AddChild(CellLine);
				USizeBox PictureBox = Cast<USizeBox>(ConstructWidget(USizeBox, FName(f"HeroTalentCellImageBox_{Row}_{Family}")));
				PictureBox.SetWidthOverride(TalentCellImageSize);
				PictureBox.SetHeightOverride(TalentCellImageSize);
				UImage CellPicture = Cast<UImage>(ConstructWidget(UImage, FName(f"HeroTalentCellImage_{Row}_{Family}")));
				PictureBox.SetContent(CellPicture);
				CellLine.AddChildToHorizontalBox(PictureBox).SetVerticalAlignment(EVerticalAlignment::VAlign_Center);
				UCommonTextBlock CellLabel = MakeText(FName(f"HeroTalentCellLabel_{Row}_{Family}"), UHOLTextStyleHUDLabel);
				CellLabel.SetJustification(ETextJustify::Center);
				CellLabel.SetWrapTextAt(TalentCellWidth - TalentCellImageSize - 26.0);
				UHorizontalBoxSlot LabelSlot = CellLine.AddChildToHorizontalBox(CellLabel);
				LabelSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Center);
				LabelSlot.SetPadding(FMargin(4.0, 0.0, 0.0, 0.0));
				RowBox.AddChildToHorizontalBox(CellBox).SetPadding(FMargin(0.0, 0.0, 4.0, 0.0));
				TalentCellButtons.Add(Cell);
				TalentCellLabels.Add(CellLabel);
				TalentCellImages.Add(CellPicture);
			}
		}

		TalentWindowAdvised = MakeButton(n"TalentWindowAdvised");
		TalentWindowAdvised.OnClicked.AddUFunction(this, n"HandleTalentAdvisedClicked");
		UVerticalBoxSlot AdvisedSlot = Column.AddChildToVerticalBox(TalentWindowAdvised);
		AdvisedSlot.SetPadding(FMargin(0.0, 10.0, 0.0, 0.0));
		AdvisedSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Center);
		TalentWindowAdvisedLabel = MakeText(n"TalentWindowAdvisedLabel", UHOLTextStyleHUDLabel);
		TalentWindowAdvisedLabel.SetVisibility(ESlateVisibility::HitTestInvisible);
		TalentWindowAdvised.AddChild(TalentWindowAdvisedLabel);
	}

	// The room at the left of a row (its number) and of the family heads: the same width.
	USizeBox TalentRowLabelBox(FName BoxName, UCommonTextBlock Label)
	{
		USizeBox Box = Cast<USizeBox>(ConstructWidget(USizeBox, BoxName));
		Box.SetWidthOverride(80.0);
		if (Label != nullptr)
			Box.SetContent(Label);
		return Box;
	}

	// The name of a cell's button (hol.HUD.Click): HeroTalentCell_<row>_<family>.
	FName TalentCellName(int Row, int Family) const
	{
		return FName(f"HeroTalentCell_{Row}_{Family}");
	}

	// A text in a box no wider than the block's bars (BarWidth), so that it wraps there.
	USizeBox WrappedBox(FName BoxName, UCommonTextBlock Text)
	{
		USizeBox Box = Cast<USizeBox>(ConstructWidget(USizeBox, BoxName));
		Box.SetMaxDesiredWidth(BarWidth);
		Box.SetContent(Text);
		return Box;
	}

	// A bar in a box of the block's width and of Height.
	USizeBox SizedBar(FName BoxName, UProgressBar Bar, float Height)
	{
		USizeBox Box = Cast<USizeBox>(ConstructWidget(USizeBox, BoxName));
		Box.SetWidthOverride(BarWidth);
		Box.SetHeightOverride(Height);
		Box.SetContent(Bar);
		return Box;
	}

	// D807: the local player has an ally when some other slot of the match is Ally both ways (HOLChatInputScreen::HasAlly on the real stances).
	bool LocalPlayerHasAlly()
	{
		const int Viewer = GetLocalSlot();
		TArray<int> Mine;
		TArray<int> Theirs;
		TArray<bool> There;
		for (int Slot = 0; Slot < DipMaxRows; ++Slot)
		{
			const bool bOther = Viewer >= 0 && Slot != Viewer && HOLDiplomacyRead::IsSlotInMatch(Slot);
			There.Add(bOther);
			Mine.Add(bOther ? HOLDiplomacyRead::GetStance(Viewer, Slot) : HOLDiplomacyRead::GetStanceEnemy());
			Theirs.Add(bOther ? HOLDiplomacyRead::GetStance(Slot, Viewer) : HOLDiplomacyRead::GetStanceEnemy());
		}
		return HOLChatInputScreen::HasAlly(Viewer, Mine, Theirs, There);
	}

	// The private target (A of the 2026-11-20 answer): the player whose line was clicked in the Diplomacy panel (its Message button, DipMessageSlot), only while
	// he is still in the match and is not the viewer; -1 and no name otherwise, so Tab skips Private. B: "/w Name message" names any other player of the match
	// (SetWhisperDirectory, the names the panel shows).
	void RefreshChatInput()
	{
		if (ChatInput == nullptr)
			return;
		const int Viewer = GetLocalSlot();
		TArray<FString> Names;
		TArray<int> Slots;
		for (int Slot = 0; Slot < DipMaxRows; ++Slot)
		{
			if (Viewer >= 0 && Slot != Viewer && HOLDiplomacyRead::IsSlotInMatch(Slot))
			{
				Names.Add(HOLDiplomacyRead::GetSlotNameText(Viewer, Slot));
				Slots.Add(Slot);
			}
		}
		const int Chosen = HOLChatInputScreen::ChosenTarget(Slots, DipMessageSlot);
		ChatInput.SetWhisperDirectory(Names, Slots);
		ChatInput.SetContext(LocalPlayerHasAlly(), Chosen, Chosen >= 0 ? HOLDiplomacyRead::GetSlotNameText(Viewer, Chosen) : "");
	}

	UFUNCTION(BlueprintOverride)
	void Refresh()
	{
		// The block's place follows the bottom bar's scale (EtapeDefini T).
		if (HeroPanelSlot != nullptr)
			HeroPanelSlot.SetPadding(GetBottomLeftPlace());
		RefreshChatInput();
		RefreshHero();
		RefreshFactionSlot();
		if (CommandGrid != nullptr)
			CommandGrid.RefreshIfLockChanged();
		RefreshDuel();
		RefreshAILevel();
		RefreshVolcano();
		if (TopBar != nullptr)
			TopBar.Refresh();
		if (ScenarioPanel != nullptr)
			ScenarioPanel.Refresh();
		RefreshTutorialObjectives();
		// RECETTE-1121sd: the top bar drops its income tooltips under the "Scenario" banner (no banner shown = empty rectangle).
		if (TopBar != nullptr)
		{
			FVector2D BannerLow;
			FVector2D BannerHigh;
			if (ScenarioPanel != nullptr && ScenarioPanel.bShown && GetWidgetBox(ScenarioPanel.ScenarioPanel, BannerLow, BannerHigh))
				TopBar.SetBannerRect(BannerLow.X, BannerHigh.X, BannerHigh.Y);
			else
				TopBar.SetBannerRect(0.0, 0.0, 0.0);
		}
		if (WaitBanner != nullptr)
			WaitBanner.Refresh();
		if (PlayerTable != nullptr)
			PlayerTable.Refresh();
		if (MessageFeed != nullptr)
			MessageFeed.Refresh();
		if (GroupBar != nullptr)
			GroupBar.Refresh();
		if (QueueView != nullptr)
			QueueView.Refresh();
		if (AgePanels != nullptr)
			AgePanels.Refresh();
		RefreshSelectionBlock();
		RingUnitSelection();
		if (Audio != nullptr)
			Audio.PlayDueRepeats();
		RefreshDiplomacy();
		RefreshPause();
		RefreshMinimap();
		RefreshPopulationAlert();
		RefreshMinorAlerts();
		RefreshAttackedElsewhere();
		RefreshShortMessage();
		if (CheatPanel != nullptr)
		{
			CheatPanel.Refresh(HeroView.bVisible);
			SetCheatsReport(CheatPanel.Describe());
		}
	}

	// HUD H-9: the selection block, one refresh (the C++ UHOLGameScreen::Refresh's path, then RefreshChips). The ONLY writer of ShownSelection / ShownActivity / ShownHealth is
	// SelectionBlock (UHOLSelectionPanel::SetShown*, which pushes them by SetSelectionReport); B and C pass it their fragments. Order: A (kinds 0, 1, 4), then B (kind 2 only: its
	// Refresh would write "none" over a group of buildings' report), then C (it hides the name when there are chips, and draws the group of buildings, kind 3).
	void RefreshSelectionBlock()
	{
		if (SelectionBlock == nullptr || SelectionUnitBlock == nullptr || SelectionChipsBlock == nullptr)
			return;
		const int Path = HOLSelectionRead::GetSelectionKind();
		if (Path != SelectionPath)
		{
			// Leaving the units: their stats, health and activity go (before A or C draws the new path); their memos forget what they sent, since A or C wrote since.
			if (SelectionPath == 2)
				SelectionUnitBlock.Hide();
			SelectionUnitBlock.Invalidate();
			SelectionPath = Path;
		}
		SelectionBlock.Refresh();
		// A and C draw kinds 0, 1, 3, 4 and 2: kinds 2 and 3 show the panel here (A's Refresh only hides its progress and lives rows for them).
		if (Path == 2 || Path == 3)
			SelectionBlock.SetPanelShown(true);
		if (Path == 2)
			SelectionUnitBlock.Refresh();
		SelectionChipsBlock.Refresh();
		SendSelectionStats();
		SetSelectionLive(SelectionBlock.IsFrameLive() || SelectionUnitBlock.IsFrameLive());
	}

	// The report read by "HUD stats:" and "HUD stats tip:" (the C++ copies, UHOLScriptScreen::SetStatsReport), sent only when it changed.
	void SendSelectionStats()
	{
		if (SelectionUnitBlock.TakeStatsReportChange())
			SetStatsReport(SelectionUnitBlock.ShownStats, SelectionUnitBlock.ShownStatTipList);
	}

	// Once a frame, ONLY while SetSelectionLive(true) (the C++ NativeTick calls it): a selected source's remaining amount (A), one unit's health, activity and stats (B).
	UFUNCTION(BlueprintOverride)
	void SelectionFrameTick()
	{
		if (SelectionBlock == nullptr || SelectionUnitBlock == nullptr)
			return;
		if (SelectionBlock.IsFrameLive())
			SelectionBlock.FrameTick();
		if (SelectionUnitBlock.IsFrameLive())
		{
			SelectionUnitBlock.RefreshFrame();
			SendSelectionStats();
			HOLMoraleView::Refresh(this, SelectionBlock.StatsHost);
		}
	}

	// HUD H-8: the age panels alone, drawn again at once (the C++ screen's grid, chosen age and tier changes). Not the whole Refresh: the
	// population alert and the other blocks read the HUD's real time once per timer step, not at every grid change.
	UFUNCTION(BlueprintOverride)
	void RefreshAges()
	{
		if (AgePanels != nullptr)
			AgePanels.Refresh();
	}

	// HUD H-10: the command grid alone, drawn again from the frame the C++ screen just computed (selection, stock, hero / rage / deploy tick).
	UFUNCTION(BlueprintOverride)
	void RefreshGridCells()
	{
		if (CommandGrid != nullptr)
			CommandGrid.Refresh();
		// The grid redraws when the selection changes: its sound rings now rather than at the next timer step (the same memo, rung once).
		RingUnitSelection();
	}

	// SAURON-1127ar1 (ArtistesInProgress.md, Reprise defect 2): the local player's own selected units, as last read (HOLUnitSelectSound).
	TArray<int> LastSelectedUnitIds;

	// A NEW selection of the local player's own units (HOLUnitSelectSound::IsNewSelection) rings the Selection sound of its most numerous
	// type (SoundingType) by the buildings' path: the art asset's SelectionSound for the local faction, else nothing (event -1: the table
	// has no unit selection cue). The same selection reaffirmed, or one that only lost units, stays silent. Read at each Refresh and grid redraw.
	void RingUnitSelection()
	{
		AHOLPlayerController Controller = Cast<AHOLPlayerController>(GetOwningPlayer());
		if (Controller == nullptr)
			return;
		TArray<int> Ids;
		HOLControllerCommand::OwnSelectedUnitIds(Controller, Ids);
		const bool bNew = HOLUnitSelectSound::IsNewSelection(LastSelectedUnitIds, Ids);
		LastSelectedUnitIds = Ids;
		if (!bNew || Audio == nullptr)
			return;
		TArray<FName> Types;
		for (int Id : Ids)
			Types.Add(HOLUnitScript::GetUnitType(Id));
		const FName TypeName = HOLUnitSelectSound::SoundingType(Types);
		if (TypeName != NAME_None)
			Audio.PlayTyped(-1, TypeName, LocalFactionName(), n"Selection");
	}

	// D202, Q-alerts-minor default A: the population full line in the thread of messages (muted, no ping), once when the population
	// becomes full, not again sooner than HOLAlertRules::PopulationRepeatSeconds. Nothing for a spectator (no player state shown).
	FHOLPopulationAlertWatch PopulationWatch;

	void RefreshPopulationAlert()
	{
		int Used = 0;
		int Cap = 0;
		// The C++ float is a float32 in script.
		float32 Now = 0;
		if (!GetPopulationNow(Used, Cap, Now))
			return;
		if (HOLAlertRules::ShouldAlertPopulationFull(PopulationWatch, Used, Cap, Now, HOLAlertRules::PopulationRepeatSeconds))
		{
			// D833: the line stays HOLAlertRules::PopulationFullLineSeconds (15 s; the C++ wrapper takes the duration, GLORFINDEL-1120c).
			AddThreadLine(HOLAlertRules::PopulationFullText(), HOLAlertRules::PopulationFullLineSeconds);
			// D833 / D804 B: the short alert sound, the same one as the attacked elsewhere alert (provisional ping).
			PlayAlertSound();
		}
	}

	// D804 B (Q-alerts-minor = B), the minor alerts that come from an event: a finished building or a finished research of the shown player
	// (UHOLScriptScreen::GetMinorEventsNow, cumulative counters) is a line in the thread, the short alert sound and a ping on the minimap, one line
	// per kind every 30 s (HOLAlertRules::MinorStep). Nothing for a spectator.
	FHOLMinorWatch MinorWatch;
	// AR6-d: the finished buildings already heard (their ConstructionSound rings once each, outside the alert's 30 s window); -1 = not primed yet.
	int BuildingsHeard = -1;
	// AR6-d: a building's own Construction sound rang this refresh: the minor alert of that refresh plays no provisional ping over it.
	bool bConstructionSoundRang = false;

	void RefreshMinorAlerts()
	{
		int Buildings = 0;
		int Researches = 0;
		FVector2D BuildingPlace;
		FVector2D ResearchPlace;
		if (!GetMinorEventsNow(Buildings, Researches, BuildingPlace, ResearchPlace))
			return;
		// AR6-d: a build that ended (the counter went up): the last finished building's ConstructionSound (its art asset only; -1 = no table cue).
		bConstructionSoundRang = false;
		if (BuildingsHeard >= 0 && Buildings > BuildingsHeard && Audio != nullptr)
			bConstructionSoundRang = Audio.PlayTyped(-1, GetLastFinishedBuildingType(), LocalFactionName(), n"Construction");
		BuildingsHeard = Buildings;
		const float Now = Gameplay::GetTimeSeconds();
		FHOLMinorStep Step = HOLAlertRules::MinorStep(MinorWatch, Buildings, Researches, Now);
		if (Step.Building.bShow)
			ShowMinorAlert(EHOLMinorAlertKind::BuildingDone, Step.Building, BuildingPlace);
		if (Step.Research.bShow)
			ShowMinorAlert(EHOLMinorAlertKind::ResearchDone, Step.Research, ResearchPlace);
	}

	// D804 B "attaque ailleurs" (GALADRIEL-1036): the shown player's buildings were hit (UHOLScriptScreen::GetHitsReceivedNow, cumulative) at a place
	// the camera's ground quad (UHOLMinimapView::GetCameraGround) does not cover: a line in the thread, the short alert sound and a minimap ping at
	// the hit's place, once per 30 s (HOLAlertRules::ShouldAlertNewHits). A hit in view says nothing: the player sees it.
	FHOLHitsAlertWatch HitsAlertWatch;

	void RefreshAttackedElsewhere()
	{
		int Hits = 0;
		FVector2D Place;
		double HitSeconds = 0.0;
		if (!GetHitsReceivedNow(Hits, Place, HitSeconds))
			return;
		TArray<FVector2D> Corners;
		if (Minimap != nullptr)
			Minimap.GetCameraGround(Corners);
		const bool bInView = HOLAlertRules::GroundPlaceInView(Corners, Place);
		if (!HOLAlertRules::ShouldAlertNewHits(HitsAlertWatch, Hits, bInView, Gameplay::GetTimeSeconds()))
			return;
		// 8 s: the minor alerts' line time (HOLAlertRules::MinorLineSeconds).
		AddThreadLine(HOLAlertRules::AttackedElsewhereText(), 8.0);
		PlayAlertSound();
		FHOLMinimapAlert Ping;
		Ping.X = Place.X;
		Ping.Y = Place.Y;
		MinimapAlerts.Add(Ping);
	}

	// The line (for the alert's own seconds), the sound (the provisional ping until D804 B's own sounds exist: Alert.SoundKey is reserved for them),
	// and the minimap ping at the place of the event when it is known (the accessor leaves the research's place at (0, 0), which is no place).
	void ShowMinorAlert(EHOLMinorAlertKind Kind, const FHOLMinorAlert& Alert, const FVector2D& Place)
	{
		AddThreadLine(HOLAlertRules::MinorAlertText(Kind), Alert.LineSeconds);
		// The kind's own sound of the audio table (D804 B); the provisional ping when it cannot play (no player, cooldown, sound missing).
		// AR6-d: no ping over a finished building's own Construction sound (one sound, not two).
		const bool bOwnSound = Kind == EHOLMinorAlertKind::BuildingDone && bConstructionSoundRang;
		if (!bOwnSound && (Audio == nullptr || !Audio.Play(Alert.AudioEvent)))
			PlayAlertSound();
		if (Alert.bPingMinimap && (Math::Abs(Place.X) > 1.0 || Math::Abs(Place.Y) > 1.0))
		{
			FHOLMinimapAlert Ping;
			Ping.X = Place.X;
			Ping.Y = Place.Y;
			MinimapAlerts.Add(Ping);
		}
	}
	// H-2: the short message's place and the held production note (read from the C++ here, 4 times a second, the message and its journal lines at the front).
	// CELEBORN-0830 (prio:53): Dernier Rempart's announcement on every machine: a slot's zone end (public sheet) that changes to a step still ahead is a new launch.
	void CheckLastBulwarkAnnounce()
	{
		const int NumSlots = HOLCommandScript::GetMaxSlots();
		while (LastBulwarkSeenEnd.Num() < NumSlots)
			LastBulwarkSeenEnd.Add(-1);
		const int Step = HOLHero::GetServerStep();
		const int Viewer = GetLocalSlot();
		for (int Slot = 0; Slot < NumSlots; Slot++)
		{
			const int EndStep = HOLHero::GetHeroLastBulwarkEndStep(Slot);
			if (EndStep == LastBulwarkSeenEnd[Slot])
				continue;
			LastBulwarkSeenEnd[Slot] = EndStep;
			if (EndStep <= Step)
				continue;
			FString Text = "Dernier Rempart !";
			if (Viewer >= 0 && Slot != Viewer)
				Text = "Dernier Rempart de " + HOLDiplomacyRead::GetSlotNameText(Viewer, Slot) + " !";
			HOLShortMessage::ShowText(MessageParts, MessageState, "LastBulwark", FText::FromString(Text));
			SetShownMessageKey("LastBulwark");
		}
	}

	void RefreshShortMessage()
	{
		CheckLastBulwarkAnnounce();
		HOLShortMessage::Place(this, MessageParts);
		if (HOLShortMessage::CheckPopulationHeld(this, MessageParts, MessageState, HeldWatch, IsProductionHeldForRoom()))
			SetShownMessageKey(HOLShortMessage::PopulationKey);
	}

	// A command did not go through (the C++ GetFeedbackKey / GetFeedbackText): the key and the text; the C++ already set the Describe mirror.
	UFUNCTION(BlueprintOverride)
	void ShortMessage(const FString& Key, const FText& Text)
	{
		HOLShortMessage::ShowText(MessageParts, MessageState, Key, Text);
		SetShownMessageKey(Key);
	}

	// Only while the C++ state shows a major alert, and once more when it ends (the C++ NativeTick): the banner's fade and its end.
	UFUNCTION(BlueprintOverride)
	void AlertFrameTick(float32 DeltaSeconds)
	{
		if (AlertBanner != nullptr)
			AlertBanner.Refresh();
	}

	// H-7: once a frame, ONLY while the queue panel shows a queue (SetQueueLive): the head's bar moves each frame, as the C++ UpdateHead did.
	UFUNCTION(BlueprintOverride)
	void MessageFrameTick(float32 DeltaSeconds)
	{
		if (MessageFeed != nullptr)
			MessageFeed.Refresh();
	}

	UFUNCTION(BlueprintOverride)
	void QueueFrameTick()
	{
		if (QueueView != nullptr)
			QueueView.FrameTick();
	}

	// Only while a message with a key is shown (the C++ NativeTick): the fade, then the end (the mirrored key is cleared).
	UFUNCTION(BlueprintOverride)
	void FrameTick(float32 DeltaSeconds)
	{
		if (HOLShortMessage::Tick(MessageParts, MessageState, DeltaSeconds))
			SetShownMessageKey("");
	}

	// The lit control group changed (HUD H-6): the C++ NativeTick sees it each frame (a recall, the 0.5 s end) and calls this, so the chip lights on the very frame.
	UFUNCTION(BlueprintOverride)
	void GroupLitChanged()
	{
		if (GroupBar != nullptr)
			GroupBar.RefreshLit();
	}

	void BuildMinimap(UOverlay Frame)
	{
		Minimap = Cast<UHOLMinimapView>(ConstructWidget(UHOLMinimapView, n"Minimap"));
		Minimap.SetSide(MinimapSize);
		Minimap.SetVisibility(ESlateVisibility::Collapsed);
		Minimap.OnPressed.AddUFunction(this, n"HandleMinimapPressed");
		Minimap.OnTicked.AddUFunction(this, n"HandleMinimapTicked");
		UOverlaySlot MinimapSlot = Frame.AddChildToOverlay(Minimap);
		MinimapSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Right);
		MinimapSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Bottom);
		MinimapSlot.SetPadding(FMargin(MinimapMargin));
	}

	// The picture again from the game: the terrain (the fog, the explored sources) twice a second, the dots, the alerts and the
	// camera's frame at every refresh. Hidden when the map has no bounds.
	// SG3: the signals' marks last logged (a scenario waits for "Minimap signals: 1" then "Minimap signals: 0").
	int MinimapSignalsLogged = 0;

	void RefreshMinimap()
	{
		if (Minimap == nullptr)
			return;
		FVector2D Low;
		FVector2D High;
		if (!Minimap.GetMapArea(Low, High))
		{
			Minimap.SetVisibility(ESlateVisibility::Collapsed);
			return;
		}
		if (!bMinimapFrame || MinimapFrame.MinX != Low.X || MinimapFrame.MaxX != High.X || MinimapFrame.MinY != Low.Y || MinimapFrame.MaxY != High.Y)
		{
			MinimapFrame = HOLMinimap::MakeFrame(Low.X, Low.Y, High.X, High.Y, MinimapSize);
			Minimap.SetFrame(Low, High);
			bMinimapFrame = true;
			MinimapTerrainWait = 0;
		}
		Minimap.SetVisibility(ESlateVisibility::Visible);
		const int PlayerSlot = GetLocalSlot();
		if (MinimapTerrainWait <= 0)
		{
			Minimap.RefreshTerrain(PlayerSlot);
			MinimapTerrainWait = 2;
		}
		MinimapTerrainWait -= 1;

		TArray<FHOLMinimapEntity> Entities;
		Minimap.GatherEntities(PlayerSlot, Entities);
		TArray<FHOLMinimapMark> Marks;
		TArray<FHOLMinimapSeen> Seen;
		// N7 (Q2 B): the neutral camps the player's camp has seen (Q1 C: the server sends him those alone), red alive, grey cleared,
		// under the buildings and the units.
		TArray<FHOLMinimapCamp> CampsSeen;
		Minimap.GatherCamps(PlayerSlot, CampsSeen);
		int CampsAlive = 0;
		for (int Index = 0; Index < CampsSeen.Num(); Index++)
		{
			Marks.Add(HOLCampMarks::Mark(MinimapFrame, CampsSeen[Index].Location, CampsSeen[Index].bCleared));
			if (!CampsSeen[Index].bCleared)
				CampsAlive++;
		}
		if (CampsSeen.Num() != MinimapCampsLogged || CampsAlive != MinimapCampsAliveLogged)
		{
			MinimapCampsLogged = CampsSeen.Num();
			MinimapCampsAliveLogged = CampsAlive;
			Log(n"LogHOLMatch", f"Minimap camps: {CampsSeen.Num()} seen, {CampsAlive} alive");
		}
		// Buildings first, the units over them.
		for (int Pass = 0; Pass < 2; Pass++)
		{
			for (int Index = 0; Index < Entities.Num(); Index++)
			{
				FHOLMinimapEntity Entity = Entities[Index];
				if (Entity.bBuilding != (Pass == 0))
					continue;
				FHOLMinimapMark Mark;
				Mark.Position = HOLMinimap::ToPicture(MinimapFrame, Entity.Location);
				Mark.Color = Entity.Color;
				Mark.Size = Entity.bBuilding ? 6.0 : 3.0;
				Marks.Add(Mark);
				if (Entity.bOwn)
				{
					FHOLMinimapSeen Own;
					Own.Id = Entity.Id;
					Own.X = Entity.Location.X;
					Own.Y = Entity.Location.Y;
					Own.Health = Entity.Health;
					Seen.Add(Own);
				}
			}
		}
		// SG3 (GDD 15, D386): the received signals' icons while they live (hol.Signal.IconSeconds; look: Retours/Q-signals-ui.md).
		AHOLPlayerController SignalViewer = Cast<AHOLPlayerController>(GetOwningPlayer());
		if (SignalViewer != nullptr)
		{
			TArray<FHOLReceivedSignal> Signals = SignalViewer.GetActiveSignals();
			for (int Index = 0; Index < Signals.Num(); Index++)
			{
				// D860 H2: the square pulses like the ground's mark, on the game's clock (the one Expire reads).
				FHOLMinimapMark SignalMark = HOLSignalMarks::Mark(MinimapFrame, Signals[Index].Location, Signals[Index].Color, Signals[Index].ReceivedAt, Gameplay::GetTimeSeconds());
				Marks.Add(SignalMark);
				if (Signals.Num() != MinimapSignalsLogged)
					Log(n"LogHOLMatch", f"Minimap signal mark at ({SignalMark.Position.X}, {SignalMark.Position.Y}) px of {MinimapSize}, received at {Signals[Index].ReceivedAt} s");
			}
			if (Signals.Num() != MinimapSignalsLogged)
			{
				MinimapSignalsLogged = Signals.Num();
				Log(n"LogHOLMatch", f"Minimap signals: {Signals.Num()} (world {Gameplay::GetTimeSeconds()} s)");
			}
		}
		// The alerts: what lost health since the last reading, aged by the game's clock.
		const float Now = Gameplay::GetTimeSeconds();
		HOLMinimap::Age(MinimapAlerts, MinimapLastTime < 0.0 ? 0.0 : Math::Max(0.0, Now - MinimapLastTime), Minimap.GetAlertSeconds());
		MinimapLastTime = Now;
		HOLMinimap::Detect(MinimapSeenBefore, Seen, MinimapAlerts);
		MinimapSeenBefore = Seen;
		TArray<FVector2D> Lit;
		TArray<double> LitAges;
		for (int Index = 0; Index < MinimapAlerts.Num(); Index++)
		{
			if (HOLMinimap::IsLit(MinimapAlerts[Index], Minimap.GetAlertBlink()))
			{
				Lit.Add(HOLMinimap::ToPicture(MinimapFrame, FVector2D(MinimapAlerts[Index].X, MinimapAlerts[Index].Y)));
				LitAges.Add(MinimapAlerts[Index].Age);
			}
		}
		MinimapLitAlerts = Lit.Num();
		Minimap.SetLayers(Marks, Lit, LitAges);
		// The camera's ground as the view sees it now (the frame then follows the focus every frame, HandleMinimapTicked).
		MinimapQuad.Reset();
		if (Minimap.GetCameraGround(MinimapQuad))
			MinimapQuadFocus = Minimap.GetCameraFocus();
		else
			MinimapQuad.Reset();
		HandleMinimapTicked();
	}

	// Every frame: the camera's frame is the last measured ground quad moved by what the focus has moved since (the camera has no
	// rotation and keeps its height between two refreshes, so its footprint only slides: edge scrolling, a drag, a click).
	UFUNCTION()
	void HandleMinimapTicked()
	{
		if (Minimap == nullptr || !bMinimapFrame || MinimapQuad.Num() != 4)
			return;
		const FVector2D Shift = Minimap.GetCameraFocus() - MinimapQuadFocus;
		TArray<FVector2D> Moved;
		for (int Index = 0; Index < MinimapQuad.Num(); Index++)
			Moved.Add(MinimapQuad[Index] + Shift);
		Minimap.SetCameraFrame(HOLMinimap::ToPictureAll(MinimapFrame, Moved));
	}

	// A press on the picture (Position in px from its upper left): left, the camera goes there (held and dragged, it follows);
	// right, the selected units go there (HOLMinimap::ClickAction). The same function serves hol.HUD.Click (MinimapClick...).
	UFUNCTION()
	void HandleMinimapPressed(FVector2D Position, bool bRight, bool bDrag)
	{
		if (Minimap == nullptr || !bMinimapFrame || (bRight && bDrag))
			return;
		AHOLPlayerController Presser = Cast<AHOLPlayerController>(GetOwningPlayer());
		const bool bAlt = Presser != nullptr && (Presser.IsInputKeyDown(EKeys::LeftAlt) || Presser.IsInputKeyDown(EKeys::RightAlt));
		const int Action = HOLMinimap::ClickAction(bRight, Minimap.HasOrderableSelection(), bAlt);
		const FVector2D Ground = HOLMinimap::ToWorld(MinimapFrame, Position);
		if (Action == HOLMinimap::ClickSignal)
		{
			// D860 H3: Alt + click places the neutral signal (the controller's Alt + click on the ground: HOLSignal::Neutral, a brief click),
			// by the same entry as hol.Signal.Post (ServerPostSignal). Alt + drag places nothing: only the press itself does.
			if (bDrag)
			{
				MinimapLastClick = "nothing";
				return;
			}
			AHOLRpcPlayer SignalRpc = Cast<AHOLRpcPlayer>(HOLRpcBridge::FindPlayerActor(Presser));
			if (SignalRpc != nullptr)
				SignalRpc.ServerPostSignal(HOLSignal::Neutral, FVector(Ground.X, Ground.Y, 0.0));
			MinimapLastClick = f"signal {Math::RoundToInt(Ground.X)} {Math::RoundToInt(Ground.Y)}";
		}
		else if (Action == HOLMinimap::ClickCamera)
		{
			Minimap.FocusCamera(Ground);
			MinimapLastClick = f"camera {Math::RoundToInt(Ground.X)} {Math::RoundToInt(Ground.Y)}";
		}
		else if (Action == HOLMinimap::ClickMove)
		{
			Minimap.OrderMove(Ground);
			MinimapLastClick = f"move {Math::RoundToInt(Ground.X)} {Math::RoundToInt(Ground.Y)}";
		}
		else
			MinimapLastClick = "nothing";
	}

	// A whole number written in digits ("120"); anything else counts as 0.
	float ParseWhole(FString Digits)
	{
		float Value = 0.0;
		for (int Index = 0; Index < Digits.Len(); Index++)
		{
			const int Digit = FString("0123456789").Find(Digits.Mid(Index, 1));
			if (Digit < 0)
				return 0.0;
			Value = Value * 10.0 + Digit;
		}
		return Value;
	}

	// hol.HUD.Click "MinimapClickL120x80" / "MinimapClickR120x80": a press at that picture point (px), the left or the right button.
	bool ClickMinimapName(FName WidgetName)
	{
		FString Text = WidgetName.ToString();
		if (!Text.StartsWith("MinimapClick") || Text.Len() < 15)
			return false;
		const bool bRight = Text.Mid(12, 1) == "R";
		FString Rest = Text.Mid(13);
		int XAt = Rest.Find("x");
		if (XAt <= 0)
			return false;
		const float Px = ParseWhole(Rest.Left(XAt));
		const float Py = ParseWhole(Rest.Mid(XAt + 1));
		HandleMinimapPressed(FVector2D(Px, Py), bRight, false);
		return true;
	}
	// The view (HOLPauseScreen::Make) from the game state's copy of the pause.
	void RefreshPause()
	{
		const int PlayerSlot = GetLocalSlot();
		ShowPause(HOLPauseScreen::Make(HOLPause::IsMatchPaused(), HOLPause::IsPauseFree(), HOLPause::GetPausedByName(),
			HOLPause::GetTimerSecondsLeft(), HOLPause::GetPausesLeft(), HOLPause::CanResumeNow(PlayerSlot)));
	}

	void ShowPause(FHOLPauseScreenView View)
	{
		PauseView = View;
		PauseTexts = "";
		PauseLayer.SetVisibility(View.bVisible ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
		if (!View.bVisible)
			return;
		const FString By = HOLPauseScreenText::ByText(View);
		const FString Timer = HOLPauseScreenText::TimerText(View);
		const FString Left = HOLPauseScreenText::LeftText(View);
		PauseByText.SetText(FText::FromString(By));
		PauseByText.SetVisibility(By.IsEmpty() ? ESlateVisibility::Collapsed : ESlateVisibility::Visible);
		PauseTimerText.SetText(FText::FromString(Timer));
		PauseTimerText.SetVisibility(Timer.IsEmpty() ? ESlateVisibility::Collapsed : ESlateVisibility::Visible);
		PauseLeftText.SetText(FText::FromString(Left));
		PauseLeftText.SetVisibility(Left.IsEmpty() ? ESlateVisibility::Collapsed : ESlateVisibility::Visible);
		PauseResumeLabel.SetColorAndOpacity(View.bCanResume ? UHOLScriptScreen::GetTextColor() : UHOLScriptScreen::GetMutedColor());
		UHOLScriptScreen::SetButtonGreyed(PauseResumeButton, !View.bCanResume);
		PauseTexts = HOLPauseScreenText::Format(HOLPauseScreenText::Title) + " | " + By + " | " + Timer + " | " + Left + " | "
			+ HOLPauseScreenText::Format(HOLPauseScreenText::Resume);
	}

	// A click on « Reprendre »: asked of the server (it decides). Hidden or greyed: nothing.
	bool ClickPauseResume()
	{
		if (!PauseView.bVisible || !PauseView.bCanResume)
			return false;
		AHOLPlayerController Controller = Cast<AHOLPlayerController>(GetOwningPlayer());
		if (Controller == nullptr)
			return false;
		Controller.RequestResume();
		Sound(HOLAudioEvent::UiClick);
		return true;
	}

	UFUNCTION()
	void HandlePauseResumeClicked()
	{
		ClickPauseResume();
	}

	// The faction slot's widgets (collapsed until the slot has something to show).
	void BuildFactionSlot(UOverlay Frame)
	{
		FactionPanel = MakePanel(n"FactionPanel");
		FactionPanel.SetVisibility(ESlateVisibility::Collapsed);
		FactionPanelSlot = Frame.AddChildToOverlay(FactionPanel);
		FactionPanelSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Left);
		FactionPanelSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Bottom);
		FactionPanelSlot.SetPadding(FactionSlotPlace());
		UVerticalBox Column = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, n"FactionColumn"));
		FactionPanel.SetContent(Column);
		FactionGaugeText = MakeText(n"FactionGauge", UHOLTextStyleHUDLabel);
		Column.AddChildToVerticalBox(FactionGaugeText);
		FactionBar = MakeBar(n"FactionBar", FLinearColor(0.9, 0.8, 0.3, 1.0));
		Column.AddChildToVerticalBox(SizedBar(n"FactionBarBox", FactionBar, 8.0)).SetPadding(FMargin(0.0, 3.0, 0.0, 1.0));
		FactionPowersText = MakeText(n"FactionPowers", UHOLTextStyleHUDLabel);
		// The boxes are buttons (S1-c): the panel itself stays click-through (SelfHitTestInvisible), only the buttons take a click.
		FactionBoxColumn = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, n"FactionBoxColumn"));
		Column.AddChildToVerticalBox(FactionBoxColumn);
		for (int Box = 0; Box < FactionBoxMax; ++Box)
		{
			UButton BoxButton = MakeButton(FName(f"FactionBox{Box}"));
			BoxButton.SetVisibility(ESlateVisibility::Collapsed);
			BoxButton.OnClicked.AddUFunction(this, FName(f"HandleFactionBox{Box}"));
			FactionBoxColumn.AddChildToVerticalBox(BoxButton).SetPadding(FMargin(0.0, 2.0, 0.0, 0.0));
			UCommonTextBlock BoxLabel = MakeText(FName(f"FactionBoxLabel{Box}"), UHOLTextStyleHUDLabel);
			BoxLabel.SetVisibility(ESlateVisibility::HitTestInvisible);
			BoxButton.AddChild(BoxLabel);
			FactionBoxButtons.Add(BoxButton);
			FactionBoxLabels.Add(BoxLabel);
		}
		// SP3: the specialization button (dark until a tier opens), its panel and its bar.
		SpecButton = MakeButton(n"SpecButton");
		SpecButton.SetVisibility(ESlateVisibility::Collapsed);
		SpecButton.OnClicked.AddUFunction(this, n"HandleSpecButton");
		Column.AddChildToVerticalBox(SpecButton).SetPadding(FMargin(0.0, 4.0, 0.0, 0.0));
		SpecLabel = MakeText(n"SpecLabel", UHOLTextStyleHUDLabel);
		SpecLabel.SetVisibility(ESlateVisibility::HitTestInvisible);
		SpecButton.AddChild(SpecLabel);
		SpecChosenText = MakeText(n"SpecChosenText", UHOLTextStyleHUDLabel);
		SpecChosenText.SetVisibility(ESlateVisibility::Collapsed);
		Column.AddChildToVerticalBox(SpecChosenText);
		SpecBar = MakeBar(n"SpecBar", FLinearColor(0.3, 0.7, 0.9, 1.0));
		SpecBar.SetVisibility(ESlateVisibility::Collapsed);
		Column.AddChildToVerticalBox(SizedBar(n"SpecBarBox", SpecBar, 12.0)).SetPadding(FMargin(0.0, 2.0, 0.0, 0.0));
		SpecBarText = MakeText(n"SpecBarText", UHOLTextStyleHUDLabel);
		SpecBarText.SetVisibility(ESlateVisibility::Collapsed);
		Column.AddChildToVerticalBox(SpecBarText);
		SpecOptionColumn = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, n"SpecOptionColumn"));
		SpecOptionColumn.SetVisibility(ESlateVisibility::Collapsed);
		Column.AddChildToVerticalBox(SpecOptionColumn);
		for (int Option = 0; Option < 3; ++Option)
		{
			UButton OptionButton = MakeButton(FName(f"SpecOption{Option}"));
			OptionButton.OnClicked.AddUFunction(this, FName(f"HandleSpecOption{Option}"));
			SpecOptionColumn.AddChildToVerticalBox(OptionButton).SetPadding(FMargin(0.0, 2.0, 0.0, 0.0));
			UCommonTextBlock OptionLabel = MakeText(FName(f"SpecOptionLabel{Option}"), UHOLTextStyleHUDLabel);
			OptionLabel.SetVisibility(ESlateVisibility::HitTestInvisible);
			OptionButton.AddChild(OptionLabel);
			SpecOptionButtons.Add(OptionButton);
			SpecOptionLabels.Add(OptionLabel);
		}
	}

	// SP3: the specialization widgets from the view (HOLSpecializationSlot::Resolve): the button shows while a tier is open, the panel its options,
	// the bar the unlock's countdown. A panel left open closes by itself when the tier closes.
	void RefreshSpecializationSlot()
	{
		SpecView = HOLSpecializationSlot::Resolve(Cast<AHOLPlayerController>(GetOwningPlayer()), GetLocalSlot(), SpecInjected, bSpecInjected);
		if (!SpecView.bLit)
			bSpecPanelOpen = false;
		SpecButton.SetVisibility(SpecView.bLit ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
		if (SpecView.bLit)
			SpecLabel.SetText(FText::FromString(SpecView.ButtonText));
		SpecChosenText.SetVisibility(SpecView.ChosenTexts.Num() > 0 ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
		SpecChosenText.SetText(FText::FromString(SpecView.ChosenText));
		SpecOptionColumn.SetVisibility(SpecView.bLit && bSpecPanelOpen ? ESlateVisibility::SelfHitTestInvisible : ESlateVisibility::Collapsed);
		for (int Option = 0; Option < SpecOptionButtons.Num(); ++Option)
		{
			const bool bOption = Option < SpecView.OptionTexts.Num();
			SpecOptionButtons[Option].SetVisibility(bOption ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
			if (bOption)
				SpecOptionLabels[Option].SetText(FText::FromString(HOLSpecializationSlot::OptionLabelOf(SpecView, Option)));
			// GALADRIEL-1800: a soon option (effect not coded yet) is greyed like its grid cell and takes no click.
			SpecOptionButtons[Option].SetIsEnabled(!(SpecView.OptionSoon.IsValidIndex(Option) && SpecView.OptionSoon[Option]));
		}
		SpecBar.SetVisibility(SpecView.bRunning ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
		SpecBarText.SetVisibility(SpecView.bRunning ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
		SpecBar.SetPercent(SpecView.Fraction);
		SpecBarText.SetText(FText::FromString(SpecView.BarText));
	}

	// SP3: the button toggles the panel; a click on an option starts it or cancels the running one (the server decides again).
	bool ClickSpecButton()
	{
		if (!SpecView.bLit)
			return false;
		bSpecPanelOpen = !bSpecPanelOpen;
		RefreshSpecializationSlot();
		return true;
	}

	bool ClickSpecOption(int Option)
	{
		const FHOLSpecializationClick Click = HOLSpecializationSlot::ClickOption(SpecView, Option);
		if (Click.Action == EHOLSpecializationAction::Nothing)
			return false;
		AHOLRpcPlayer Rpc = Cast<AHOLRpcPlayer>(HOLRpcBridge::FindPlayerActor(Cast<AHOLPlayerController>(GetOwningPlayer())));
		if (Rpc != nullptr)
		{
			if (Click.Action == EHOLSpecializationAction::Start)
				Rpc.ServerStartSpecialization(Click.Tier, Click.Option);
			else
				Rpc.ServerCancelSpecialization();
		}
		Log(n"LogHOLMatch", f"SpecializationSlot: {Click.Describe}");
		return true;
	}

	UFUNCTION()
	void HandleSpecButton()
	{
		ClickSpecButton();
	}

	UFUNCTION()
	void HandleSpecOption0()
	{
		ClickSpecOption(0);
	}

	UFUNCTION()
	void HandleSpecOption1()
	{
		ClickSpecOption(1);
	}

	UFUNCTION()
	void HandleSpecOption2()
	{
		ClickSpecOption(2);
	}

	FMargin FactionSlotPlace()
	{
		// Over the hero's block, whose height grows with the talent icons row: its real top edge (as the diplomacy panel does), the rise as a floor.
		FMargin Place = GetBottomLeftPlace();
		FVector2D HeroLow;
		FVector2D HeroHigh;
		const bool bHeroKnown = GetWidgetBox(HeroPanel, HeroLow, HeroHigh) && HeroHigh.Y > HeroLow.Y;
		Place.Bottom = HOLFactionSlotRule::BottomPadding(Place.Bottom, FactionSlotRise, GetViewportSlateSize().Y, HeroLow.Y, bHeroKnown);
		// HALDIR-1925: the slot grows upward (the unlock's bar, "N s" and the lanes' panel): past the cheats' panel (open, bottom ~443 px) it would
		// go under it, so it moves to the right of it (its real box of the last layout, as the hero's block above).
		FVector2D FactionLow;
		FVector2D FactionHigh;
		const bool bFactionKnown = FactionPanel != nullptr && GetWidgetBox(FactionPanel, FactionLow, FactionHigh) && FactionHigh.Y > FactionLow.Y;
		Place.Left = HOLFactionSlotRule::LeftPadding(Place.Left, FactionLow.Y, bFactionKnown, CheatBottom(), CheatRight(), 8.0);
		return Place;
	}

	// The slot's view (HOLFactionSlot::FromGameState: the state's gauge value, the Honor cap, the Dawn's rows; cool-downs 0 until the state
	// keeps them) shown: text "30 / 100", bar, one line per power box. Hidden for a spectator and a faction without a gauge.
	// The permanent specialization button shares the slot (HOLSpecializationSlot::SlotHasButton), so a faction without a gauge shows the slot for it.
	void RefreshFactionSlot()
	{
		const int PlayerSlot = GetLocalSlot();
		FactionView = FHOLFactionSlotView();
		FactionSlotTexts = "";
		if (PlayerSlot >= 0)
		{
			// ELROND-1435a: the slot also shows for a faction without a gauge when the specialization button (or the chosen voie) has something to show.
			const FHOLSpecializationSlotView Spec = HOLSpecializationSlot::Resolve(Cast<AHOLPlayerController>(GetOwningPlayer()), PlayerSlot, SpecInjected, bSpecInjected);
			FactionView = HOLFactionSlot::FromGameState(Cast<AHOLGameState>(Gameplay::GetGameState()), PlayerSlot, HOLSpecializationSlot::SlotHasButton(Spec), Spec.bLit);
		}
		FactionPanelSlot.SetPadding(FactionSlotPlace());
		FactionPanel.SetVisibility(FactionView.bVisible ? ESlateVisibility::SelfHitTestInvisible : ESlateVisibility::Collapsed);
		if (!FactionView.bVisible)
			return;
		RefreshSpecializationSlot();
		FString Lines = "";
		for (int Index = 0; Index < FactionView.Powers.Num(); ++Index)
			Lines += (Lines.IsEmpty() ? "" : "\n") + HOLPowerDisplay::LineOf(FactionView.Powers[Index]);
		FactionBar.SetPercent(FactionView.Fraction);
		FactionGaugeText.SetText(FText::FromString(FactionView.GaugeText));
		FactionPowersText.SetText(FText::FromString(Lines));
		for (int Box = 0; Box < FactionBoxButtons.Num(); ++Box)
		{
			const bool bBox = Box < FactionView.Powers.Num();
			FactionBoxButtons[Box].SetVisibility(bBox ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
			if (bBox)
				FactionBoxLabels[Box].SetText(FText::FromString(HOLPowerDisplay::LineOf(FactionView.Powers[Box])));
		}
		FactionSlotTexts = FactionView.Describe;
	}

	// S1-c: the controller's aim and the cast (HOLFactionAim): arm or end the aim, send the kept ground click to the server (the server decides again).
	void ApplyFactionAim(AHOLPlayerController Controller, FHOLFactionAimStep Step)
	{
		if (Step.bSetAim)
			Controller.SetFactionAim(Step.AimIndex, Step.RangeCm);
		if (Step.bSend)
		{
			AHOLRpcPlayer Rpc = Cast<AHOLRpcPlayer>(HOLRpcBridge::FindPlayerActor(Controller));
			if (Rpc != nullptr)
				Rpc.ServerCastFactionPower(Step.Slot, Step.PowerIndex, Step.Point);
		}
		if (Step.Click.Action != EHOLFactionClickAction::Nothing)
			Log(n"LogHOLMatch", f"FactionAim: {Step.Click.Describe} send {Step.bSend} slot {Step.Slot} at {Step.Point.ToString()}");
	}

	bool ClickFactionBox(int Box)
	{
		AHOLPlayerController Controller = Cast<AHOLPlayerController>(GetOwningPlayer());
		if (Controller == nullptr || !FactionView.bVisible)
			return false;
		ApplyFactionAim(Controller, HOLFactionAim::OnBoxFor(FactionView, Controller.GetFactionAim(), Box, GetLocalSlot()));
		return true;
	}

	UFUNCTION()
	void HandleFactionBox0()
	{
		ClickFactionBox(0);
	}

	UFUNCTION()
	void HandleFactionBox1()
	{
		ClickFactionBox(1);
	}

	UFUNCTION()
	void HandleFactionBox2()
	{
		ClickFactionBox(2);
	}

	UFUNCTION()
	void HandleFactionBox3()
	{
		ClickFactionBox(3);
	}

	// A non-negative decimal such as "0.4375" (the test cursor's text), 0 when it is not one.
	double ParseCursorFraction(const FString& Text)
	{
		const FString Digits = "0123456789";
		double Value = 0.0;
		double Divisor = 0.0;
		for (int I = 0; I < Text.Len(); I++)
		{
			const FString Ch = Text.Mid(I, 1);
			if (Ch == ".")
				Divisor = 1.0;
			else
			{
				const int Digit = Digits.Find(Ch);
				if (Digit < 0)
					continue;
				if (Divisor == 0.0)
					Value = Value * 10.0 + double(Digit);
				else
				{
					Divisor *= 10.0;
					Value += double(Digit) / Divisor;
				}
			}
		}
		return Value;
	}

	// ARWEN-1124a (REGLAGE 2026-11-23): PLACEHOLDER debug circle under the mouse while a power is aimed (one frame; HOLFactionAim::PreviewOf says radius and colour).
	// The origin is the hero's place (HOLHero::GetHeroLocation); unknown, the point counts as in reach. The mouse ray meets the plane of the hero's height.
	void DrawFactionAimPreview(AHOLPlayerController Controller)
	{
		FVector Origin = FVector::ZeroVector;
		const bool bHero = HOLHero::GetHeroLocation(GetLocalSlot(), Origin);
		FVector RayStart;
		FVector RayDirection;
		// Scripted checks (hol.Camera.TestCursor "X Y" in 0..1): the ray goes through that virtual cursor, as the controller's own reads do; else the real mouse.
		const FConsoleVariable TestCursorVar("hol.Camera.TestCursor", "");
		TArray<FString> CursorParts;
		TestCursorVar.GetString().ParseIntoArray(CursorParts, " ");
		bool bRay = false;
		if (CursorParts.Num() == 2)
		{
			int SizeX = 0;
			int SizeY = 0;
			Controller.GetViewportSize(SizeX, SizeY);
			bRay = Controller.DeprojectScreenPositionToWorld(float(SizeX) * float(ParseCursorFraction(CursorParts[0])), float(SizeY) * float(ParseCursorFraction(CursorParts[1])), RayStart, RayDirection);
		}
		else
			bRay = Controller.DeprojectMousePositionToWorld(RayStart, RayDirection);
		if (!bRay || Math::Abs(RayDirection.Z) < 0.0001)
			return;
		const double Along = ((bHero ? Origin.Z : 0.0) - RayStart.Z) / RayDirection.Z;
		if (Along < 0.0)
			return;
		const FVector Point = RayStart + RayDirection * Along;
		const FHOLFactionAimPreview Preview = HOLFactionAim::PreviewOf(bHero ? Origin : Point, Point);
		System::DrawDebugCircle(FVector(Point.X, Point.Y, Point.Z + 30.0), float(Preview.Radius), 48, Preview.Colour, 0.f, 20.f, FVector(1.0, 0.0, 0.0), FVector(0.0, 1.0, 0.0), false);
		// ARWEN-1124sf (PLACEHOLDER white 60 cm ring): where the hero will stop to cast when the point is out of reach.
		if (Preview.bWalks)
			System::DrawDebugCircle(FVector(Preview.StopPoint.X, Preview.StopPoint.Y, Preview.StopPoint.Z + 30.0), 60.f, 24, FLinearColor(1.0, 1.0, 1.0, 1.0), 0.f, 20.f, FVector(1.0, 0.0, 0.0), FVector(0.0, 1.0, 0.0), false);
	}

	// Every frame: the ground click the controller kept while a power is aimed (ConsumeFactionAimClick) casts it (or cancels it if no longer ready).
	UFUNCTION(BlueprintOverride)
	void Tick(FGeometry MyGeometry, float32 InDeltaTime)
	{
		AHOLPlayerController Controller = Cast<AHOLPlayerController>(GetOwningPlayer());
		// ELROND-1125mc (G-3): an armed grid mode (100 attack-move, 101 Banner, 102 Seal) is the grid's, not a faction power's.
		if (Controller != nullptr && Controller.GetFactionAim() >= HOLCommandGridAction::GetAimAttackMove())
		{
			FText Refusal;
			HOLGridGroundClick::ConsumeGridGroundClick(Controller, GetLocalSlot(), Refusal);
			// ARWEN-1940: a crusade click that hit no enemy building is refused with a short line; the aim stays armed.
			if (!Refusal.IsEmpty())
				AddThreadLine(Refusal, HOLAlertRules::PopulationFullLineSeconds);
			return;
		}
		if (!FactionView.bVisible)
			return;
		if (Controller == nullptr || Controller.GetFactionAim() < 0)
			return;
		DrawFactionAimPreview(Controller);
		FVector Point;
		int Aimed = -1;
		if (Controller.ConsumeFactionAimClick(Point, Aimed))
			ApplyFactionAim(Controller, HOLFactionAim::OnGround(FactionView, Aimed, GetLocalSlot(), Point));
	}

	// The view (HOLHeroBlock::Make) from the public sheet, the slot and the return's quote for an order sent now.
	void RefreshHero()
	{
		const int PlayerSlot = GetLocalSlot();
		FHOLHeroBlockView View;
		if (PlayerSlot < 0)
			View = HOLHeroBlock::Make(true, false, EHOLHeroState::None, 0, 0, 0, -1, FHOLHeroReturnQuote());
		else
		{
			View = HOLHeroBlock::Make(false, HOLHero::IsSlotDefeated(PlayerSlot), HOLHero::GetHeroState(PlayerSlot), HOLHero::GetHeroLevel(PlayerSlot),
				HOLHero::GetHeroHealth(PlayerSlot), HOLHero::GetHeroMaxHealth(PlayerSlot), HOLHero::GetHeroXP(PlayerSlot), HOLHeroReturnQuote::ReadNow(PlayerSlot));
			// J8c.4: the abilities' boxes from the private sheet's ready steps (the owner's, J8-Q5) and the server's step.
			TArray<int> ReadySteps;
			ReadySteps.Add(0);
			ReadySteps.Add(HOLHero::GetHeroAbilityReadyStep(PlayerSlot, EHOLHeroAbility::CloseRanks));
			ReadySteps.Add(HOLHero::GetHeroAbilityReadyStep(PlayerSlot, EHOLHeroAbility::Banner));
			if (View.bVisible)
				HOLHeroBlock::SetAbilities(View, HOLHero::GetHeroState(PlayerSlot) == EHOLHeroState::Alive, View.Level, ReadySteps,
					HOLHero::GetServerStep(), HOLHero::GetSimulationRateHz(), HOLHeroBlock::CarriesGenericAbilities(LocalFactionName().ToString()));
		}
		ShowHero(View);
		ShowTalents(PlayerSlot, View);
		// The talent row changes the hero block's height: the faction slot follows it (its geometry is read again on the next refresh).
		RefreshFactionSlot();
	}

	// T5: the talent point's reminder (HOLTalentPanel::Make from the level and the picks the sheet knows: -1 picks, unknown here, shows
	// nothing); a button opening the tree while a point is kept (D105, TQ4 = A), the tree window and the icons of the talents taken (TQ5 = A).
	void ShowTalents(int PlayerSlot, FHOLHeroBlockView View)
	{
		TalentView = FHOLTalentPanelView();
		TalentTexts = "";
		TalentListText = "";
		TalentWindowTexts = "";
		TalentIconTexts = "";
		const int Count = PlayerSlot >= 0 ? HOLHero::GetHeroTalentCount(PlayerSlot) : -1;
		if (!View.bVisible || Count < 0)
		{
			HeroTalentButton.SetVisibility(ESlateVisibility::Collapsed);
			HeroTalentListLabel.SetVisibility(ESlateVisibility::Collapsed);
			HeroTalentNoticeLabel.SetVisibility(ESlateVisibility::Collapsed);
			HeroTalentIcons.SetVisibility(ESlateVisibility::Collapsed);
			bTalentWindowOpen = false;
			TalentWindow.SetVisibility(ESlateVisibility::Collapsed);
			return;
		}
		TArray<int> Picks;
		for (int Index = 0; Index < Count; ++Index)
			Picks.Add(HOLHero::GetHeroTalentFamily(PlayerSlot, Index));
		ShowTalentFeedback(PlayerSlot, Count, Picks);
		TalentView = HOLTalentPanel::Make(View.Level, Picks);
		TalentCells = HOLTalentTree::MakeWithLater(HOLHero::GetMaxLevel(), View.Level, Picks);
		ShowTalentIcons(View.Level, Picks);
		ShowTalentWindow();
		HeroTalentButton.SetVisibility(TalentView.bReminder ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
		if (!TalentView.bReminder)
			return;
		TalentTexts = HOLTalentText::ReminderText(TalentView);
		HeroTalentLabel.SetText(FText::FromString(TalentTexts));
		HeroTalentLabel.SetColorAndOpacity(UHOLScriptScreen::GetTextColor());
		UHOLScriptScreen::SetButtonGreyed(HeroTalentButton, false);
		HeroTalentButton.SetToolTipText(HOLTalentText::OpenTooltip());
	}

	// TQ5 = A (D618): one icon per talent taken, in the order of the rows; the glyph over the family's colour, the hover the name and effect.
	void ShowTalentIcons(int Level, const TArray<int>& Picks)
	{
		const TArray<FHOLTalentCellView> Taken = HOLTalentTree::TakenEntries(Level, Picks);
		HeroTalentIcons.SetVisibility(Taken.Num() > 0 ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
		for (int Index = 0; Index < TalentIconButtons.Num(); ++Index)
		{
			const bool bShown = Index < Taken.Num();
			TalentIconButtons[Index].SetVisibility(bShown ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
			if (!bShown)
				continue;
			const FString Shown = ShowTalentImage(TalentIconImages[Index], Taken[Index].Row, Taken[Index].Family);
			TalentIconButtons[Index].SetBackgroundColor(FLinearColor(1.0, 1.0, 1.0, 1.0));
			TalentIconButtons[Index].SetToolTipText(FText::FromString(Taken[Index].Tooltip));
			TalentIconTexts += (Index > 0 ? " || " : "") + Shown + " = " + Taken[Index].Tooltip;
		}
	}

	// The talent's image (Tools/Editor/make_talent_icons.py, /Game/UI/Icons/Talents/T_Talent_<row><family>, frame A of Q-talents-icons) set on
	// Picture; the name of the texture set, "none" when it is missing (the HUD report says which image each icon shows).
	FString ShowTalentImage(UImage Picture, int Row, int Family)
	{
		const FString Name = f"T_Talent_{Row}{Family}";
		UTexture2D Texture = Cast<UTexture2D>(LoadObject(nullptr, f"/Game/UI/Icons/Talents/{Name}.{Name}"));
		if (Texture == nullptr)
		{
			Picture.SetVisibility(ESlateVisibility::Collapsed);
			return "none";
		}
		Picture.SetBrushFromTexture(Texture, false);
		Picture.SetVisibility(ESlateVisibility::HitTestInvisible);
		return Texture.GetName().ToString();
	}

	// A colour for each family column (Guardian, Captain, Champion), over the buttons' dark: icons and taken cells.
	FLinearColor TalentFamilyColour(int Family) const
	{
		if (Family == 0)
			return FLinearColor(0.35, 0.6, 1.0, 1.0);
		if (Family == 1)
			return FLinearColor(1.0, 0.8, 0.3, 1.0);
		return FLinearColor(1.0, 0.45, 0.4, 1.0);
	}

	// The tree window as the cells say (HOLTalentTree::Make): shown while open (the hero shown), every cell its name, its colour by state, its hover.
	void ShowTalentWindow()
	{
		TalentWindow.SetVisibility(bTalentWindowOpen ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
		if (!bTalentWindowOpen)
			return;
		TalentWindowTitle.SetText(HOLTalentText::WindowTitle());
		TalentWindowPoints.SetText(FText::FromString(HOLTalentText::ReminderText(TalentView)));
		TalentWindowPoints.SetColorAndOpacity(UHOLScriptScreen::GetMutedColor());
		TalentWindowCloseLabel.SetText(HOLTalentText::CloseLabel());
		TalentWindowCloseLabel.SetColorAndOpacity(UHOLScriptScreen::GetTextColor());
		for (int Family = 0; Family < TalentWindowFamilyHeads.Num(); ++Family)
		{
			TalentWindowFamilyHeads[Family].SetText(FText::FromString(HOLTalentText::FamilyName(Family)));
			TalentWindowFamilyHeads[Family].SetColorAndOpacity(TalentFamilyColour(Family));
		}
		for (int Index = 0; Index < TalentWindowRowLabels.Num(); ++Index)
		{
			TalentWindowRowLabels[Index].SetText(FText::FromString(HOLTalentText::RowLabel(HOLTalent::FirstRow + Index)));
			TalentWindowRowLabels[Index].SetColorAndOpacity(UHOLScriptScreen::GetMutedColor());
		}
		int Pictured = 0;
		FString FirstPicture = "none";
		FString LastPicture = "none";
		for (int Index = 0; Index < TalentCellButtons.Num() && Index < TalentCells.Num(); ++Index)
		{
			const FHOLTalentCellView Cell = TalentCells[Index];
			const bool bTaken = Cell.State == EHOLTalentCellState::Taken;
			const FString Picture = ShowTalentImage(TalentCellImages[Index], Cell.Row, Cell.Family);
			// The image as faint as its name: full for a cell taken or pickable, dimmed for the others, fainter "plus tard".
			TalentCellImages[Index].SetOpacity(bTaken || Cell.bPickable ? 1.0 : (Cell.State == EHOLTalentCellState::Locked ? 0.35 : 0.6));
			if (Picture != "none")
			{
				Pictured += 1;
				if (FirstPicture == "none")
					FirstPicture = Picture;
				LastPicture = Picture;
			}
			TalentCellLabels[Index].SetText(FText::FromString(Cell.Name));
			TalentCellLabels[Index].SetColorAndOpacity(bTaken || Cell.bPickable ? UHOLScriptScreen::GetTextColor() : UHOLScriptScreen::GetMutedColor());
			if (Cell.State == EHOLTalentCellState::Locked)
			{
				// "Plus tard": fainter than the rows still to come in this game (their hover says the level).
				FLinearColor Faint = UHOLScriptScreen::GetMutedColor();
				Faint.A = 0.45;
				TalentCellLabels[Index].SetColorAndOpacity(Faint);
			}
			TalentCellButtons[Index].SetBackgroundColor(bTaken ? TalentFamilyColour(Cell.Family) : FLinearColor(1.0, 1.0, 1.0, 1.0));
			UHOLScriptScreen::SetButtonGreyed(TalentCellButtons[Index], !bTaken && !Cell.bPickable);
			TalentCellButtons[Index].SetToolTipText(FText::FromString(Cell.Tooltip));
		}
		TalentWindowAdvisedLabel.SetText(HOLTalentText::AdvisedLabel());
		TalentWindowAdvisedLabel.SetColorAndOpacity(TalentView.bAdviceEnabled ? UHOLScriptScreen::GetTextColor() : UHOLScriptScreen::GetMutedColor());
		UHOLScriptScreen::SetButtonGreyed(TalentWindowAdvised, !TalentView.bAdviceEnabled);
		TalentWindowAdvised.SetToolTipText(FText::FromString(HOLTalentText::TooltipText(TalentView)));
		TalentWindowTexts = HOLTalentText::ReminderText(TalentView) + " | " + HOLTalentTree::Describe(TalentCells)
			+ f" | images {Pictured}/{TalentCells.Num()} {FirstPicture} .. {LastPicture}";
	}

	// T5: what a spent point shows. The talents taken, by name, stay under the reminder; a talent taken since the last refresh raises a notice
	// "Talent pris : <name> — <effect>" in the accent colour for 8 s and a sound (the hero's own slot only: the sheet of an adversary's picks
	// is not sent). Names and effects: HOLTalentNames, the one table.
	void ShowTalentFeedback(int PlayerSlot, int Count, const TArray<int>& Picks)
	{
		if (TalentSeenCount >= 0 && Count > TalentSeenCount)
		{
			TalentNoticeText = HOLTalentText::NoticeText(HOLTalent::FirstRow + Count - 1, Picks[Count - 1]);
			TalentNoticeUntilStep = HOLHero::GetServerStep() + 8 * HOLHero::GetSimulationRateHz();
			HOLHero::PlayTalentTakenSound();
		}
		TalentSeenCount = Count;
		TalentListText = HOLTalentText::ListText(Picks);
		HeroTalentListLabel.SetVisibility(Count > 0 ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
		HeroTalentListLabel.SetText(FText::FromString(TalentListText));
		HeroTalentListLabel.SetColorAndOpacity(UHOLScriptScreen::GetMutedColor());
		const bool bNotice = !TalentNoticeText.IsEmpty() && HOLHero::GetServerStep() < TalentNoticeUntilStep;
		if (!bNotice)
			TalentNoticeText = "";
		HeroTalentNoticeLabel.SetVisibility(bNotice ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
		HeroTalentNoticeLabel.SetText(FText::FromString(TalentNoticeText));
		HeroTalentNoticeLabel.SetColorAndOpacity(FLinearColor(1.0, 0.82, 0.25, 1.0));
	}

	// The view applied to the block's widgets.
	void ShowHero(FHOLHeroBlockView View)
	{
		HeroView = View;
		HeroTexts = "";
		HeroPanel.SetVisibility(View.bVisible ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
		if (!View.bVisible)
			return;
		// The portrait: the player's colour and the emblem, both darkened while dead (its click does nothing then).
		const FLinearColor Colour = GetLocalColor();
		const float Shade = View.bPortraitDark ? 0.3 : 1.0;
		HeroPortraitFill.SetBrushColor(FLinearColor(Colour.R * Shade, Colour.G * Shade, Colour.B * Shade, 1.0));
		HeroPortraitEmblem.SetColorAndOpacity(FLinearColor(Shade, Shade, Shade, 1.0));
		UHOLScriptScreen::SetButtonGreyed(HeroPortrait, View.bPortraitDark);

		HeroLevelText.SetText(FText::FromString(HOLHeroBlockText::LevelText(View)));
		HeroHealthBar.SetPercent(View.HealthFraction);
		HeroHealthText.SetText(FText::FromString(HOLHeroBlockText::HealthText(View)));
		HeroXPBar.SetPercent(View.XPFraction);
		HeroXPBar.SetRenderOpacity(View.bXPGreyed ? 0.5 : 1.0);
		HeroXPBar.SetToolTipText(FText::FromString(View.XPText));
		for (int Index = 0; Index < HeroAbilities.Num(); ++Index)
		{
			HeroAbilities[Index].SetVisibility(Index < View.NumAbilities ? ESlateVisibility::Visible : ESlateVisibility::Hidden);
			// No box known (never set): dark, as a locked one.
			FHOLHeroAbilityBox Box;
			Box.bLocked = true;
			if (View.Abilities.IsValidIndex(Index))
				Box = View.Abilities[Index];
			// Lit: full; cooling down or off: dimmed; locked: faint.
			const float Shade = Box.bLit ? 1.0 : Box.bLocked ? 0.3 : 0.55;
			HeroAbilityIcons[Index].SetColorAndOpacity(FLinearColor(Shade, Shade, Shade, Box.bLocked ? 0.6 : 1.0));
			HeroAbilityCurtains[Index].SetHeightOverride(AbilitySize * Box.CooldownFraction);
			HeroAbilitySeconds[Index].SetText(FText::FromString(Box.SecondsLeft > 0 ? f"{Box.SecondsLeft}" : ""));
			HeroAbilities[Index].SetToolTipText(FText::FromString(View.Abilities.IsValidIndex(Index) ? HOLHeroBlockText::AbilityTooltip(Box) : ""));
		}

		const FString Delay = HOLHeroBlockText::DelayText(View);
		HeroStatusText.SetText(FText::FromString(Delay));
		HeroStatusText.SetVisibility(Delay.IsEmpty() ? ESlateVisibility::Collapsed : ESlateVisibility::Visible);

		HeroReturnButton.SetVisibility(View.bButtonVisible ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
		HeroTexts = HOLHeroBlockText::LevelText(View) + " | " + HOLHeroBlockText::HealthText(View) + " | " + Delay;
		if (!View.bButtonVisible)
			return;
		// "Ramener le héros — {0} or": the label before the price; the price and what follows it in their own text.
		FString Before;
		FString After;
		FString PriceText;
		if (HOLHeroBlockText::Pattern(View.ButtonKey).Split("{0}", Before, After))
			PriceText = f"{View.Price}" + After;
		else
			Before = HOLHeroBlockText::ButtonText(View);
		HeroReturnLabel.SetText(FText::FromString(Before));
		HeroReturnPrice.SetText(FText::FromString(PriceText));
		HeroReturnLabel.SetColorAndOpacity(View.bButtonEnabled ? UHOLScriptScreen::GetTextColor() : UHOLScriptScreen::GetMutedColor());
		HeroReturnPrice.SetColorAndOpacity(View.bPriceRed ? UHOLScriptScreen::GetMissingColor() : (View.bButtonEnabled ? UHOLScriptScreen::GetTextColor() : UHOLScriptScreen::GetMutedColor()));
		UHOLScriptScreen::SetButtonGreyed(HeroReturnButton, !View.bButtonEnabled);
		HeroReturnButton.SetToolTipText(FText::FromString(HOLHeroBlockText::TooltipText(View)));
		HeroTexts += " | " + Before + PriceText + " | " + HOLHeroBlockText::TooltipText(View);
	}

	// A click on the portrait (the mouse's or hol.HUD.Click): as F4, the hero selected, again the camera on him. Hidden
	// or dead: nothing (false).
	bool ClickPortrait()
	{
		if (!HeroView.bVisible || HeroView.bPortraitDark)
			return false;
		AHOLPlayerController Controller = Cast<AHOLPlayerController>(GetOwningPlayer());
		if (Controller == nullptr)
			return false;
		Controller.SelectHero();
		Sound(HOLAudioEvent::UiClick);
		return true;
	}

	// A click on the return's button: the order sent (the server prices it at the next step). Hidden or greyed: nothing.
	bool ClickReturn()
	{
		if (!HeroView.bVisible || !HeroView.bButtonVisible || !HeroView.bButtonEnabled)
			return false;
		AHOLPlayerController Controller = Cast<AHOLPlayerController>(GetOwningPlayer());
		if (Controller == nullptr)
			return false;
		Controller.RequestReturnHero();
		Sound(HOLAudioEvent::UiConfirm);
		return true;
	}

	UFUNCTION()
	void HandlePortraitClicked()
	{
		ClickPortrait();
	}

	UFUNCTION()
	void HandleReturnClicked()
	{
		ClickReturn();
	}

	// A click on the talent line, an icon of a talent taken, or the T key (TQ4 = A): the tree opens, or closes if it was open. Nothing without a hero.
	bool ClickTalent()
	{
		if (!HeroView.bVisible || TalentSeenCount < 0)
			return false;
		bTalentWindowOpen = !bTalentWindowOpen;
		Sound(bTalentWindowOpen ? HOLAudioEvent::UiOpen : HOLAudioEvent::UiClose);
		ShowTalentWindow();
		return true;
	}

	UFUNCTION()
	void HandleTalentClicked()
	{
		ClickTalent();
	}

	bool ClickTalentClose()
	{
		if (!bTalentWindowOpen)
			return false;
		bTalentWindowOpen = false;
		Sound(HOLAudioEvent::UiClose);
		ShowTalentWindow();
		return true;
	}

	UFUNCTION()
	void HandleTalentWindowClose()
	{
		ClickTalentClose();
	}

	// A click on the cell (Row, Family): only a pickable cell asks, for its own family (HOLTalentTree::ClickedFamily); the server checks it.
	bool ClickTalentCell(int Row, int Family)
	{
		if (!bTalentWindowOpen)
			return false;
		const int Asked = HOLTalentTree::ClickedFamily(TalentCells, Row, Family);
		if (Asked == HOLTalent::FamilyNone)
			return false;
		AHOLPlayerController Controller = Cast<AHOLPlayerController>(GetOwningPlayer());
		if (Controller == nullptr)
			return false;
		Controller.RequestHeroTalent(Asked);
		Sound(HOLAudioEvent::UiConfirm);
		return true;
	}

	UFUNCTION()
	void HandleCell0()
	{
		ClickTalentCell(HOLTalent::FirstRow + 0, 0);
	}

	UFUNCTION()
	void HandleCell1()
	{
		ClickTalentCell(HOLTalent::FirstRow + 0, 1);
	}

	UFUNCTION()
	void HandleCell2()
	{
		ClickTalentCell(HOLTalent::FirstRow + 0, 2);
	}

	UFUNCTION()
	void HandleCell3()
	{
		ClickTalentCell(HOLTalent::FirstRow + 1, 0);
	}

	UFUNCTION()
	void HandleCell4()
	{
		ClickTalentCell(HOLTalent::FirstRow + 1, 1);
	}

	UFUNCTION()
	void HandleCell5()
	{
		ClickTalentCell(HOLTalent::FirstRow + 1, 2);
	}

	UFUNCTION()
	void HandleCell6()
	{
		ClickTalentCell(HOLTalent::FirstRow + 2, 0);
	}

	UFUNCTION()
	void HandleCell7()
	{
		ClickTalentCell(HOLTalent::FirstRow + 2, 1);
	}

	UFUNCTION()
	void HandleCell8()
	{
		ClickTalentCell(HOLTalent::FirstRow + 2, 2);
	}

	UFUNCTION()
	void HandleCell9()
	{
		ClickTalentCell(HOLTalent::FirstRow + 3, 0);
	}

	UFUNCTION()
	void HandleCell10()
	{
		ClickTalentCell(HOLTalent::FirstRow + 3, 1);
	}

	UFUNCTION()
	void HandleCell11()
	{
		ClickTalentCell(HOLTalent::FirstRow + 3, 2);
	}

	UFUNCTION()
	void HandleCell12()
	{
		ClickTalentCell(HOLTalent::FirstRow + 4, 0);
	}

	UFUNCTION()
	void HandleCell13()
	{
		ClickTalentCell(HOLTalent::FirstRow + 4, 1);
	}

	UFUNCTION()
	void HandleCell14()
	{
		ClickTalentCell(HOLTalent::FirstRow + 4, 2);
	}

	UFUNCTION()
	void HandleCell15()
	{
		ClickTalentCell(HOLTalent::FirstRow + 5, 0);
	}

	UFUNCTION()
	void HandleCell16()
	{
		ClickTalentCell(HOLTalent::FirstRow + 5, 1);
	}

	UFUNCTION()
	void HandleCell17()
	{
		ClickTalentCell(HOLTalent::FirstRow + 5, 2);
	}

	UFUNCTION()
	void HandleCell18()
	{
		ClickTalentCell(HOLTalent::FirstRow + 6, 0);
	}

	UFUNCTION()
	void HandleCell19()
	{
		ClickTalentCell(HOLTalent::FirstRow + 6, 1);
	}

	UFUNCTION()
	void HandleCell20()
	{
		ClickTalentCell(HOLTalent::FirstRow + 6, 2);
	}

	UFUNCTION()
	void HandleCell21()
	{
		ClickTalentCell(HOLTalent::FirstRow + 7, 0);
	}

	UFUNCTION()
	void HandleCell22()
	{
		ClickTalentCell(HOLTalent::FirstRow + 7, 1);
	}

	UFUNCTION()
	void HandleCell23()
	{
		ClickTalentCell(HOLTalent::FirstRow + 7, 2);
	}

	// The advised choice (D105), now at the foot of the window: the family most filled, the order sent. Greyed or closed: nothing.
	bool ClickTalentAdvised()
	{
		if (!bTalentWindowOpen || !TalentView.bAdviceEnabled)
			return false;
		AHOLPlayerController Controller = Cast<AHOLPlayerController>(GetOwningPlayer());
		if (Controller == nullptr)
			return false;
		Controller.RequestHeroTalent(TalentView.AdvisedFamily);
		Sound(HOLAudioEvent::UiConfirm);
		return true;
	}

	UFUNCTION()
	void HandleTalentAdvisedClicked()
	{
		ClickTalentAdvised();
	}

	// The T key (read in UHOLScriptScreen::NativeTick).
	UFUNCTION(BlueprintOverride)
	void KeyPressed(FName KeyName)
	{
		if (KeyName == n"T")
			ClickTalent();
		if (KeyName == n"CtrlD")
			ToggleDiplomacy();
		if (ChatInput != nullptr)
		{
			RefreshChatInput();
			ChatInput.KeyPressed(KeyName);
		}
	}

	// H-11a: the cheats panel's bottom edge (0 before it is built): the AI level line and the diplomacy panel stack under it.
	float CheatBottom() const
	{
		return CheatPanel != nullptr ? CheatPanel.GetBottom() : 0.0;
	}

	// HALDIR-1925: the cheats panel's right edge (0 before it is built).
	float CheatRight() const
	{
		return CheatPanel != nullptr ? CheatPanel.GetRight() : 0.0;
	}

	// hol.HUD.Cheats <0|1> (HOLUIHUD.cpp): folded or open, the choice not kept.
	UFUNCTION(BlueprintOverride)
	void ApplyCheatsOpen(bool bOpen)
	{
		if (CheatPanel != nullptr)
			CheatPanel.SetOpen(bOpen, false);
	}

	UFUNCTION(BlueprintOverride)
	bool ClickWidget(FName WidgetName)
	{
		// The view of now, as the mouse would see it (the tests' waits draw no frame).
		RefreshNow();
		if (AlertBanner != nullptr && AlertBanner.ClickName(WidgetName))
			return true;
		if (MessageFeed != nullptr && MessageFeed.ClickName(WidgetName))
			return true;
		if (ScenarioPanel != nullptr && ScenarioPanel.ClickName(WidgetName))
			return true;
		// hol.HUD.Click FactionBox<n> (ARWEN-1123c): the faction slot's power buttons, as the mouse reaches them.
		const int FactionBoxIndex = HOLFactionSlot::BoxIndexOfName(WidgetName);
		if (FactionBoxIndex >= 0)
			return ClickFactionBox(FactionBoxIndex);
		if (WidgetName == n"SpecButton")
			return ClickSpecButton();
		if (WidgetName == n"SpecOption0" || WidgetName == n"SpecOption1" || WidgetName == n"SpecOption2")
			return ClickSpecOption(WidgetName == n"SpecOption0" ? 0 : (WidgetName == n"SpecOption1" ? 1 : 2));
		if (WidgetName == n"HeroPortrait")
			return ClickPortrait();
		if (WidgetName == n"HeroReturnButton")
			return ClickReturn();
		if (ClickMinimapName(WidgetName))
			return true;
		if (WidgetName.ToString().StartsWith("Dip"))
			return ClickDiplomacyName(WidgetName);
		if (WidgetName == n"HeroTalentButton" || WidgetName == n"TalentKey")
			return ClickTalent();
		if (WidgetName == n"TalentWindowClose")
			return ClickTalentClose();
		if (WidgetName == n"TalentWindowAdvised")
			return ClickTalentAdvised();
		for (int Index = 0; Index < TalentIconButtons.Num(); ++Index)
		{
			if (WidgetName == FName(f"HeroTalentIcon{Index}"))
				return TalentIconButtons[Index].IsVisible() && ClickTalent();
		}
		for (int Row = HOLTalent::FirstRow; Row < HOLTalent::FirstRow + TalentWindowRowLabels.Num(); ++Row)
		{
			for (int Family = 0; Family < HOLTalent::FamilyCount; ++Family)
			{
				if (WidgetName == TalentCellName(Row, Family))
					return ClickTalentCell(Row, Family);
			}
		}
		if (WidgetName == n"DuelAcceptButton")
			return ClickDuelAnswer(true);
		if (WidgetName == n"DuelRefuseButton")
			return ClickDuelAnswer(false);
		if (WidgetName == n"PauseResumeButton")
			return ClickPauseResume();
		if (TopBar != nullptr && TopBar.ClickName(WidgetName))
			return true;
		if (CheatPanel != nullptr && CheatPanel.ClickName(WidgetName))
			return true;
		if (GroupBar != nullptr && GroupBar.ClickName(WidgetName))
			return true;
		if (QueueView != nullptr && QueueView.ClickName(WidgetName))
			return true;
		if (CommandGrid != nullptr && CommandGrid.ClickName(WidgetName))
			return true;
		if (AgePanels != nullptr && AgePanels.ClickName(WidgetName))
			return true;
		// HUD H-9: SelectionChip0 to SelectionChip11 (a mouse click goes through the chip's own handler).
		if (SelectionChipsBlock != nullptr && SelectionChipsBlock.ClickName(WidgetName))
			return true;
		return false;
	}

	// "aura on, cry 42 s, banner locked 4 | <the cry's tooltip, one line>" (hol.HUD.Report).
	// "focus (-14000, 0), ground [(x, y) x4]": where the camera looks and the ground its four corners reach (the frame's source).
	FString DescribeMinimapCamera() const
	{
		FString Line = f"focus ({Math::RoundToInt(MinimapQuadFocus.X)}, {Math::RoundToInt(MinimapQuadFocus.Y)}), ground";
		for (int Index = 0; Index < MinimapQuad.Num(); Index++)
			Line += f" ({Math::RoundToInt(MinimapQuad[Index].X)}, {Math::RoundToInt(MinimapQuad[Index].Y)})";
		return Line;
	}

	FString DescribeAbilities() const
	{
		FString Line;
		for (int Index = 0; Index < HeroView.Abilities.Num(); ++Index)
			Line += (Index > 0 ? ", " : "") + HeroView.Abilities[Index].Describe;
		if (HeroView.Abilities.Num() > 1)
			Line += " | " + HOLHeroBlockText::AbilityTooltip(HeroView.Abilities[1]).Replace("\n", " / ");
		return Line;
	}

	// Where the open Diplomacy panel lies against what it must not cover or leave (px at the HUD's scale, 0 = in place): its foot
	// (the tax line) must be inside the panel's own box (the rows scroll, the content does not run out), the panel inside the window,
	// clear of the cheats' panel and of the hero's block. Read by hol.HUD.Report ("fit ..."), asserted by the scenario diplomacy_fit.
	FString DescribeDipFit() const
	{
		FVector2D PanelLow;
		FVector2D PanelHigh;
		if (!GetWidgetBox(DipPanel, PanelLow, PanelHigh))
			return "fit unread";
		float FootOut = 0.0;
		FVector2D FootLow;
		FVector2D FootHigh;
		if (GetWidgetBox(DipTaxText, FootLow, FootHigh))
			FootOut = Math::Max(0.0, FootHigh.Y - PanelHigh.Y);
		const FVector2D Room = GetViewportSlateSize();
		const float WindowOut = Math::Max(0.0, PanelHigh.Y - Room.Y) + Math::Max(0.0, -PanelLow.Y);
		float HeroOver = 0.0;
		FVector2D HeroLow;
		FVector2D HeroHigh;
		if (GetWidgetBox(HeroPanel, HeroLow, HeroHigh) && Math::Min(PanelHigh.X, HeroHigh.X) > Math::Max(PanelLow.X, HeroLow.X))
			HeroOver = Math::Max(0.0, Math::Min(PanelHigh.Y, HeroHigh.Y) - Math::Max(PanelLow.Y, HeroLow.Y));
		const float CheatOver = Math::Max(0.0, CheatBottom() - PanelLow.Y);
		// The last player's line against the bottom of the scrolling area: how far it is still below it (0 once scrolled to the end).
		float LastOut = 0.0;
		int LastSlot = -1;
		FVector2D ScrollLow;
		FVector2D ScrollHigh;
		if (GetWidgetBox(DipScroll, ScrollLow, ScrollHigh))
		{
			for (int Slot = DipMaxRows - 1; Slot >= 0; --Slot)
			{
				FVector2D RowLow;
				FVector2D RowHigh;
				if (GetWidgetBox(DipRowBoxes[Slot], RowLow, RowHigh))
				{
					LastOut = Math::Max(0.0, RowHigh.Y - ScrollHigh.Y);
					LastSlot = Slot;
					break;
				}
			}
		}
		// A player's lines: how many of its line boxes are drawn (an empty line has no size), the most over the shown players, and the
		// tallest player's height ("2 lines at most a player", the user's answer of 2026-11-05).
		int MostLines = 0;
		float TallestRow = 0.0;
		for (int Slot = 0; Slot < DipMaxRows; ++Slot)
		{
			FVector2D RowLow;
			FVector2D RowHigh;
			if (!GetWidgetBox(DipRowBoxes[Slot], RowLow, RowHigh))
				continue;
			TallestRow = Math::Max(TallestRow, RowHigh.Y - RowLow.Y);
			int Lines = 0;
			for (int Line = 0; Line < 4; ++Line)
			{
				FVector2D LineLow;
				FVector2D LineHigh;
				if (GetWidgetBox(DipLines[Slot * 4 + Line], LineLow, LineHigh) && LineHigh.Y - LineLow.Y > 1.0)
					++Lines;
			}
			MostLines = Math::Max(MostLines, Lines);
		}
		return f"fit overflow {Math::RoundToInt(FootOut)} px, window {Math::RoundToInt(WindowOut)} px, hero {Math::RoundToInt(HeroOver)} px, cheats {Math::RoundToInt(CheatOver)} px, rows scroll {Math::RoundToInt(DipScroll.GetScrollOffsetOfEnd())} px, last row out {Math::RoundToInt(LastOut)} px (slot {LastSlot}), row lines {MostLines}, row height {Math::RoundToInt(TallestRow)} px";
	}

	UFUNCTION(BlueprintOverride)
	FString Describe() const
	{
		return "hero: " + HeroView.Describe + (HeroTexts.IsEmpty() ? "" : "\nhero texts: " + HeroTexts)
			+ (HeroView.bVisible ? "\nhero xp: " + HeroView.XPDescribe + f" bar {Math::RoundToInt(HeroView.XPFraction * 100.0)}%" : "")
			+ (HeroView.Abilities.Num() > 0 ? "\nhero abilities: " + DescribeAbilities() : "")
			+ (Minimap != nullptr ? "\n" + Minimap.Describe() + f", lit {MinimapLitAlerts}, alerts {MinimapAlerts.Num()}, area x {Math::RoundToInt(MinimapFrame.MinX)}..{Math::RoundToInt(MinimapFrame.MaxX)} y {Math::RoundToInt(MinimapFrame.MinY)}..{Math::RoundToInt(MinimapFrame.MaxY)}, last click {MinimapLastClick}, camera " + DescribeMinimapCamera() : "")
			+ (HeroView.bVisible && TalentView.Rows.Num() > 0 ? "\nhero talents: " + TalentView.Describe + (TalentTexts.IsEmpty() ? "" : " | " + TalentTexts) + f" | next row {TalentView.NextRow}" : "")
			+ (HeroView.bVisible && TalentSeenCount >= 0 ? "\nhero talent texts: list " + TalentListText + " | notice " + TalentNoticeText + " | icons " + TalentIconTexts : "")
			+ (HeroView.bVisible && TalentSeenCount >= 0 ? "\ntalent window: " + (bTalentWindowOpen ? "open | " + TalentWindowTexts : "closed") : "")
			+ (FactionSlotTexts.IsEmpty() ? "" : "\nfaction slot: " + FactionSlotTexts)
			+ (DuelView.Kind != EHOLDuelWindowKind::None ? "\nduel window: " + DuelTexts : "")
			// HALDIR-1127ar6: the window's kind and opponent in words of no culture (the scenarios wait for this line, not the shown title).
			+ (DuelView.Kind != EHOLDuelWindowKind::None ? "\nduel window id: " + (DuelView.Kind == EHOLDuelWindowKind::Incoming ? "incoming from" : "sent to") + f" slot {DuelView.OpponentSlot}" + (DuelView.bCanAnswer ? " answer" : " no button") : "")
			+ (AILevelTexts.IsEmpty() ? "" : "\nai level: " + AILevelTexts)
			+ (VolcanoTexts.IsEmpty() ? "" : "\nvolcano: " + VolcanoTexts)
			+ (SiteTexts.IsEmpty() ? "" : "\nsacred: " + SiteTexts)
			+ (ChatInput != nullptr ? "\n" + ChatInput.Describe() : "")
			+ "\ndiplomacy: " + (bDipOpen ? f"open layout {DipLayout}" + (DipMenuSlot >= 0 ? f" menu {DipMenuSlot}" : "") + (DipMessageSlot >= 0 ? f" message to {DipMessageSlot}" : "") + " | " + DescribeDipFit() + " | " + DipTexts : "closed")
			+ "\npause: " + PauseView.Describe + (PauseTexts.IsEmpty() ? "" : "\npause texts: " + PauseTexts);
	}
}

// The faction slot's bottom padding (FARAMIR-1121se): the bottom left place plus the rise, and never under the hero block's top edge (plus 8 px).
namespace HOLFactionSlotRule
{
	float BottomPadding(float BaseBottom, float Rise, float RoomHeight, float HeroTop, bool bHeroKnown)
	{
		float Bottom = BaseBottom + Rise;
		if (bHeroKnown)
			Bottom = Math::Max(Bottom, RoomHeight - HeroTop + 8.0);
		return Bottom;
	}

	// HALDIR-1925: the left padding. The slot's top edge (last layout) above the cheats' bottom plus the gap = it would overlap the cheats' panel:
	// it moves right of it (cheats' right edge plus the gap); otherwise (cheats folded, slot short, box not known yet) the base place.
	float LeftPadding(float BaseLeft, float SlotTop, bool bSlotKnown, float CheatsBottom, float CheatsRight, float Gap)
	{
		if (bSlotKnown && CheatsBottom > 0.0 && SlotTop < CheatsBottom + Gap)
			return Math::Max(BaseLeft, CheatsRight + Gap);
		return BaseLeft;
	}
}
