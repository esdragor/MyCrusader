// The scripted tutorial's chapters (prio:311 lot 1 of Tutoriel.md, HOLTutorialChapters.as): the four chapters of lot 1 played through the REAL
// engine (HOLTutorialChapters::Advance, HOLTutorialObjectives::IsMetSince) on states that grow as a game does; the camera and selection
// conditions; the launch configuration (1 against 1, the Dawn Order against an Initiation AI); the mark of a scripted tutorial; the texts.
// Helpers are prefixed TCH_ (a function name twice in the script folder drops the whole compilation).

// The state at the start of a match: some food, six Peasants, the camera over the base.
FHOLTutorialState TCH_StartState()
{
	FHOLTutorialState State;
	State.Resources.Add(n"Food", 200);
	State.Units.Add(n"Peasant", 6);
	State.CameraLocation = FVector(1000.0, 2000.0, 1500.0);
	State.CameraYaw = 45.0;
	return State;
}

bool TCH_HasKind(const FHOLTutorialChapter& Chapter, int Kind)
{
	for (int Index = 0; Index < Chapter.Conditions.Num(); Index++)
	{
		if (Chapter.Conditions[Index].Kind == Kind)
			return true;
	}
	return false;
}

// Lot 1: four chapters in order (camera and selection, gathering, building, training); lot 2 (prio:311): army, combat, hero and duel, tier
// passage; each with a title, an instruction and a condition.
void Test_TutorialChaptersOfLotOne(FUnitTest& T)
{
	const TArray<FHOLTutorialChapter> List = HOLTutorialChapters::Chapters();
	T.AssertEquals(List.Num(), 8, "four chapters in lot 1, four in lot 2");
	if (List.Num() != 8)
		return;
	T.AssertTrue(List[0].Key == n"CameraAndSelection", "chapter 1: camera and selection");
	T.AssertTrue(List[1].Key == n"Gathering", "chapter 2: gathering");
	T.AssertTrue(List[2].Key == n"Building", "chapter 3: building");
	T.AssertTrue(List[3].Key == n"Training", "chapter 4: training");
	T.AssertTrue(List[4].Key == n"Army", "chapter 5: the army (Barracks and Halberdiers)");
	T.AssertTrue(List[5].Key == n"Combat", "chapter 6: combat, the wave repelled");
	T.AssertTrue(List[6].Key == n"Duel", "chapter 7: hero and duel");
	T.AssertTrue(List[7].Key == n"Age", "chapter 8: the tier passage");
	T.AssertTrue(TCH_HasKind(List[4], HOLTutorialObjectives::KindBuilding()) && TCH_HasKind(List[4], HOLTutorialObjectives::KindUnit()), "chapter 5 counts a building and units");
	T.AssertTrue(TCH_HasKind(List[5], HOLTutorialObjectives::KindWaveRepelled()), "chapter 6 reads the wave repelled");
	T.AssertTrue(TCH_HasKind(List[6], HOLTutorialObjectives::KindDuelWon()), "chapter 7 reads a duel won");
	T.AssertTrue(TCH_HasKind(List[7], HOLTutorialObjectives::KindAge()), "chapter 8 reads the tier");
	// The Dawn Order's own types (Tools/Data/BuildingTypes.csv Barracks; UnitTypes.csv Halberdier of the faction Dawn, tier 0, D79).
	T.AssertTrue(List[4].Conditions[0].Type == n"Barracks", "the Barracks");
	T.AssertTrue(List[4].Conditions[1].Type == n"Halberdier", "the Halberdiers");
	for (int Index = 0; Index < List.Num(); Index++)
	{
		T.AssertFalse(List[Index].Title.IsEmpty(), f"chapter {Index + 1} has a title");
		T.AssertFalse(List[Index].Instruction.IsEmpty(), f"chapter {Index + 1} has an instruction");
		T.AssertTrue(List[Index].Conditions.Num() > 0, f"chapter {Index + 1} has a condition");
	}
	T.AssertTrue(TCH_HasKind(List[0], HOLTutorialObjectives::KindCamera()), "chapter 1 reads the camera");
	T.AssertTrue(TCH_HasKind(List[0], HOLTutorialObjectives::KindUnitsSelected()), "chapter 1 reads the selection");
	T.AssertTrue(TCH_HasKind(List[1], HOLTutorialObjectives::KindResource()), "chapter 2 counts a resource");
	T.AssertTrue(TCH_HasKind(List[2], HOLTutorialObjectives::KindBuilding()), "chapter 3 counts a building");
	T.AssertTrue(TCH_HasKind(List[3], HOLTutorialObjectives::KindUnit()), "chapter 4 counts units");
	// The Dawn Order's own types (Tools/Data/BuildingTypes.csv House, UnitTypes.csv Peasant of the faction Dawn).
	T.AssertTrue(List[2].Conditions[0].Type == n"House", "the house");
	T.AssertTrue(List[3].Conditions[0].Type == n"Peasant", "the Peasants");
}

// The chapters follow each other on real states: the next one only when every condition of the current one is met, never skipped, one per
// read, counts from the chapter's start, then the end.
void Test_TutorialChaptersChainInOrder(FUnitTest& T)
{
	const TArray<FHOLTutorialChapter> List = HOLTutorialChapters::Chapters();
	T.AssertEquals(List.Num(), 8, "the chapters exist");
	if (List.Num() != 8)
		return;
	FHOLTutorialChapterProgress Progress;
	FHOLTutorialState State = TCH_StartState();
	// The tier at the start of a match (FHOLAISummary::Tier: 0 below the hero's level 3).
	State.Age = 0;
	T.AssertFalse(HOLTutorialChapters::Advance(List, Progress, State), "the first read takes the start and validates nothing");
	T.AssertEquals(Progress.Current, 0, "chapter 1 at the start");

	// Everything the later chapters ask is done, chapter 1 is not: no skipping.
	State.Resources.Add(n"Food", 1000);
	State.Gatherers.Add(n"Food", 5);
	State.Buildings.Add(n"House", 2);
	State.Units.Add(n"Peasant", 20);
	HOLTutorialChapters::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 0, "later chapters met, chapter 1 not: still chapter 1");

	// The camera moved, nothing selected: still chapter 1 (all the conditions).
	State.CameraLocation = State.CameraLocation + FVector(3000.0, 0.0, 0.0);
	HOLTutorialChapters::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 0, "the camera alone does not close chapter 1");
	State.bUnitsSelected = true;
	T.AssertTrue(HOLTutorialChapters::Advance(List, Progress, State), "camera moved and units selected: chapter 1 done");
	T.AssertEquals(Progress.Current, 1, "chapter 2 now");

	// Chapter 2 counts from its own start: the food already in stock is not gathered food.
	T.AssertFalse(HOLTutorialChapters::Advance(List, Progress, State), "nothing gathered since chapter 2 began");
	T.AssertEquals(Progress.Current, 1, "still chapter 2");
	State.Resources.Add(n"Food", 1099);
	HOLTutorialChapters::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 1, "99 food is not enough");
	State.Resources.Add(n"Food", 1100);
	T.AssertTrue(HOLTutorialChapters::Advance(List, Progress, State), "100 food gathered by the Peasants: chapter 2 done");
	T.AssertEquals(Progress.Current, 2, "chapter 3 now, not further in the same read");

	// Chapter 3: one house more than at its start.
	HOLTutorialChapters::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 2, "the two houses from before do not count");
	State.Buildings.Add(n"House", 3);
	T.AssertTrue(HOLTutorialChapters::Advance(List, Progress, State), "a house built: chapter 3 done");
	T.AssertEquals(Progress.Current, 3, "chapter 4 now");

	// Chapter 4: three Peasants more than at its start.
	State.Units.Add(n"Peasant", 22);
	HOLTutorialChapters::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 3, "two Peasants trained is not three");
	T.AssertFalse(HOLTutorialChapters::IsFinished(List, Progress), "not finished yet");
	State.Units.Add(n"Peasant", 23);
	T.AssertTrue(HOLTutorialChapters::Advance(List, Progress, State), "three Peasants trained: chapter 4 done");
	T.AssertEquals(Progress.Current, 4, "chapter 5 now");
	T.AssertFalse(HOLTutorialChapters::IsFinished(List, Progress), "lot 2 follows");

	// Lot 2. Chapter 5: one Barracks and three Halberdiers more than at its start; what the later chapters ask does not close it.
	State.bWaveRepelled = true;
	State.DuelsWon = 1;
	State.Age = 1;
	HOLTutorialChapters::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 4, "wave repelled, duel won and tier 1 before the army: still chapter 5");
	State.bWaveRepelled = false;
	State.DuelsWon = 0;
	State.Age = 0;
	State.Buildings.Add(n"Barracks", 1);
	HOLTutorialChapters::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 4, "the Barracks alone does not close chapter 5");
	State.Units.Add(n"Halberdier", 3);
	T.AssertTrue(HOLTutorialChapters::Advance(List, Progress, State), "a Barracks and three Halberdiers: chapter 5 done");
	T.AssertEquals(Progress.Current, 5, "chapter 6 now");

	// Chapter 6: the tutorial's wave repelled (fallen back or over, written by the AI, HOLAITutorial.as).
	HOLTutorialChapters::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 5, "no wave repelled yet: still chapter 6");
	State.bWaveRepelled = true;
	T.AssertTrue(HOLTutorialChapters::Advance(List, Progress, State), "the wave repelled: chapter 6 done");
	T.AssertEquals(Progress.Current, 6, "chapter 7 now");

	// Chapter 7: a duel won.
	HOLTutorialChapters::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 6, "no duel won: still chapter 7");
	State.DuelsWon = 1;
	T.AssertTrue(HOLTutorialChapters::Advance(List, Progress, State), "a duel won: chapter 7 done");
	T.AssertEquals(Progress.Current, 7, "chapter 8 now");

	// Chapter 8: tier 1 (the hero's level 3).
	HOLTutorialChapters::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 7, "tier 0: still chapter 8");
	State.Age = 1;
	T.AssertTrue(HOLTutorialChapters::Advance(List, Progress, State), "tier 1: chapter 8 done");
	T.AssertTrue(HOLTutorialChapters::IsFinished(List, Progress), "the tutorial is finished");
	T.AssertFalse(HOLTutorialChapters::Advance(List, Progress, State), "nothing after the end");
	T.AssertEquals(Progress.Current, 8, "it stays finished");
}

// The chapters the AI follows (HOLAITutorial.as through UHOLTutorialSession): the combat chapter reached (and after), the duel chapter now.
void Test_TutorialChaptersTellTheAI(FUnitTest& T)
{
	const TArray<FHOLTutorialChapter> List = HOLTutorialChapters::Chapters();
	FHOLTutorialChapterProgress Progress;
	Progress.Current = 4;
	T.AssertFalse(HOLTutorialChapters::IsAtOrPast(List, Progress, n"Combat"), "chapter 5: not the combat chapter yet");
	Progress.Current = 5;
	T.AssertTrue(HOLTutorialChapters::IsAtOrPast(List, Progress, n"Combat"), "chapter 6: the combat chapter");
	T.AssertFalse(HOLTutorialChapters::IsAt(List, Progress, n"Duel"), "chapter 6: not the duel");
	Progress.Current = 6;
	T.AssertTrue(HOLTutorialChapters::IsAtOrPast(List, Progress, n"Combat"), "chapter 7: past the combat chapter");
	T.AssertTrue(HOLTutorialChapters::IsAt(List, Progress, n"Duel"), "chapter 7: the duel");
	Progress.Current = 8;
	T.AssertFalse(HOLTutorialChapters::IsAt(List, Progress, n"Duel"), "finished: no duel any more");

	// The development jump (hol.Tutorial.Chapter <n>, scenarios): straight to chapter n, its start taken from the state handed in.
	FHOLTutorialChapterProgress Jumped;
	FHOLTutorialState State = TCH_StartState();
	HOLTutorialChapters::JumpTo(List, Jumped, 5, State);
	T.AssertEquals(Jumped.Current, 4, "hol.Tutorial.Chapter 5: chapter 5");
	T.AssertTrue(Jumped.bStarted, "its start is taken");
	HOLTutorialChapters::JumpTo(List, Jumped, 99, State);
	T.AssertEquals(Jumped.Current, List.Num(), "past the last: the end of the tutorial");
	T.AssertTrue(HOLTutorialChapters::IsFinished(List, Jumped), "finished");
}

// The end: "Tutoriel terminé", and the way back to the menu is the game menu's own (HOLGameMenuScript): in a match still going, Échap offers
// « Abandonner » (no quit button before the match is over), then « Quitter vers le menu ».
void Test_TutorialEndAndWayBack(FUnitTest& T)
{
	const TArray<FHOLTutorialChapter> List = HOLTutorialChapters::Chapters();
	FHOLTutorialChapterProgress Progress;
	Progress.Current = List.Num();
	T.AssertEquals(HOLTutorialChapters::Describe(List, Progress), f"Tutorial: all {List.Num()} chapters done", "the end line");
	T.AssertEquals(HOLTutorialChapters::Text("DoneTitle").ToString(), "Tutoriel terminé", "the title at the end");
	const FString Done = HOLTutorialChapters::Text("DoneText").ToString();
	const FHOLGameMenuView Standing = HOLGameMenuScript::Make(true, 0, false, false, false, false, 2, true, EHOLGameMenuBanner::None, EHOLGameMenuOrigin::Local);
	const FString Surrender = HOLGameMenuScript::Label(Standing, n"SurrenderButton");
	T.AssertTrue(Done.Contains(Surrender), "the end text names the game menu's surrender button: " + Surrender);
	T.AssertEquals(int(HOLGameMenuScript::Click(Standing, n"SurrenderButton")), int(EHOLGameMenuAction::Surrender), "offered in the tutorial still going");
	const FHOLGameMenuView Defeated = HOLGameMenuScript::Make(true, 0, true, false, false, false, 2, false, EHOLGameMenuBanner::Defeat, EHOLGameMenuOrigin::Local);
	const FString Quit = HOLGameMenuScript::Label(Defeated, n"QuitButton");
	T.AssertTrue(Done.Contains(Quit), "the end text names the game menu's quit button: " + Quit);
	T.AssertEquals(int(HOLGameMenuScript::Click(Defeated, n"QuitButton")), int(EHOLGameMenuAction::QuitToMenu), "which goes back to the menu");
}

// Chapter 1's conditions: the camera moved (15 m) or turned (20 degrees, across north too) since the start; units selected; and the
// gatherers and the counts since the start read by the other chapters.
void Test_TutorialCameraAndSelectionConditions(FUnitTest& T)
{
	const FHOLTutorialObjective Camera = HOLTutorialObjectives::Make(HOLTutorialObjectives::KindCamera(), NAME_None, 15, FText());
	const FHOLTutorialState Start = TCH_StartState();
	FHOLTutorialState Now = Start;
	T.AssertFalse(HOLTutorialObjectives::IsMetSince(Camera, Now, Start), "the camera did not move");
	Now.CameraLocation = Start.CameraLocation + FVector(1000.0, 0.0, 0.0);
	T.AssertFalse(HOLTutorialObjectives::IsMetSince(Camera, Now, Start), "10 m is not enough");
	Now.CameraLocation = Start.CameraLocation + FVector(1200.0, 900.0, 0.0);
	T.AssertTrue(HOLTutorialObjectives::IsMetSince(Camera, Now, Start), "15 m: the camera moved");
	Now = Start;
	Now.CameraYaw = Start.CameraYaw + 10.0;
	T.AssertFalse(HOLTutorialObjectives::IsMetSince(Camera, Now, Start), "turned 10 degrees: not enough");
	Now.CameraYaw = Start.CameraYaw - 30.0;
	T.AssertTrue(HOLTutorialObjectives::IsMetSince(Camera, Now, Start), "turned 30 degrees: the camera moved");
	FHOLTutorialState North = Start;
	North.CameraYaw = 350.0;
	Now = North;
	Now.CameraYaw = 5.0;
	T.AssertFalse(HOLTutorialObjectives::IsMetSince(Camera, Now, North), "350 to 5 degrees is a 15 degree turn");
	Now.CameraYaw = 20.0;
	T.AssertTrue(HOLTutorialObjectives::IsMetSince(Camera, Now, North), "350 to 20 degrees is a 30 degree turn");

	const FHOLTutorialObjective Selected = HOLTutorialObjectives::Make(HOLTutorialObjectives::KindUnitsSelected(), NAME_None, 1, FText());
	Now = Start;
	T.AssertFalse(HOLTutorialObjectives::IsMetSince(Selected, Now, Start), "nothing selected");
	Now.bUnitsSelected = true;
	T.AssertTrue(HOLTutorialObjectives::IsMetSince(Selected, Now, Start), "units selected");

	// The gatherers come from the slot's summary (FHOLAIResourceSummary::Peasants).
	FHOLAISummary Summary;
	Summary.Food.Peasants = 3;
	Summary.Wood.Peasants = 1;
	const FHOLTutorialState Read = HOLTutorialStateRead::FromSummary(Summary, false, 0);
	const FHOLTutorialObjective Gatherers = HOLTutorialObjectives::Make(HOLTutorialObjectives::KindGatherers(), n"Food", 3, FText());
	T.AssertTrue(HOLTutorialObjectives::IsMetSince(Gatherers, Read, Read), "three Peasants on the food, read from the summary");
	const FHOLTutorialObjective WoodGatherers = HOLTutorialObjectives::Make(HOLTutorialObjectives::KindGatherers(), n"Wood", 3, FText());
	T.AssertFalse(HOLTutorialObjectives::IsMetSince(WoodGatherers, Read, Read), "one Peasant on the wood is not three");

	// A count since the start against the same count from zero.
	const FHOLTutorialObjective Since = HOLTutorialObjectives::MakeSince(HOLTutorialObjectives::KindResource(), n"Food", 100, FText());
	const FHOLTutorialObjective Absolute = HOLTutorialObjectives::Make(HOLTutorialObjectives::KindResource(), n"Food", 100, FText());
	Now = Start;
	T.AssertTrue(HOLTutorialObjectives::IsMetSince(Absolute, Now, Start), "200 food in stock is 100 food");
	T.AssertFalse(HOLTutorialObjectives::IsMetSince(Since, Now, Start), "but none gathered since the start");
	Now.Resources.Add(n"Food", 300);
	T.AssertTrue(HOLTutorialObjectives::IsMetSince(Since, Now, Start), "100 gathered since the start");
}

// hol.Tutorial.Start: 1 against 1, the Dawn Order against an Initiation AI, on the tutorial's map; written to its own file and launched by the
// guided skirmish's path (hol.UI.NewGame.Launch <file>), read back by the REAL parser.
void Test_TutorialStartConfigIsOneAgainstOneDawn(FUnitTest& T)
{
	const FString Json = HOLTutorialChapters::ConfigJson();
	FString Error;
	T.AssertTrue(HOLMatchConfigRead::CanRead(Json, Error), f"the configuration reads ({Error})");
	int Version = 0;
	int Seed = 0;
	FString Map;
	int MapSize = 0;
	bool bDrawPlaces = false;
	int Mode = 0;
	bool bNomad = false;
	bool bRegicide = false;
	bool bCatastrophe = false;
	bool bSacredSites = false;
	TArray<int> States;
	TArray<int> Factions;
	TArray<int> Colors;
	TArray<int> Teams;
	TArray<FString> Names;
	const bool bDescribed = HOLMatchConfigRead::Describe(Json, Version, Seed, Map, MapSize, bDrawPlaces, Mode, bNomad, bRegicide, bCatastrophe,
		bSacredSites, States, Factions, Colors, Teams, Names);
	T.AssertTrue(bDescribed, "the configuration is described");
	if (!bDescribed || States.Num() < 2)
		return;
	T.AssertEquals(HOLMatchConfigRead::GetNumOccupiedSlots(Json), 2, "one against one");
	T.AssertEquals(States[0], 1, "slot 0 is the player");
	T.AssertEquals(States[1], 2, "slot 1 is an AI");
	T.AssertEquals(Factions[0], 0, "the player plays the Dawn Order (D1065)");
	T.AssertFalse(HOLTutorialChapters::MapPath().IsEmpty(), "the tutorial has a map");
	T.AssertTrue(Map.Contains(HOLTutorialChapters::MapPath()), "on the tutorial's map");
	T.AssertEquals(HOLTutorialChapters::MapPath(), HOLMapRulesRead::GetTutorialAssetPath(), "its own map outside the table (D1066 C)");
	T.AssertEquals(MapSize, HOLMapSizeRead::GetSizeAt(0), "the smallest size (its one file, Tutorial_Small)");
	T.AssertFalse(bNomad || bRegicide || bCatastrophe, "no option that would change the lesson");
	int FogMode = 0;
	bool bTeamsTogether = false;
	FString Biome;
	int Peasants = 0;
	TArray<int> Difficulties;
	TArray<int> AIBrains;
	T.AssertTrue(HOLNewGameRead::DescribeGlobals(Json, FogMode, bTeamsTogether, Biome, Peasants, Difficulties, AIBrains), "the globals are described");
	if (Difficulties.Num() > 1)
		T.AssertEquals(Difficulties[1], int(EHOLAIDifficulty::Initiation), "the AI's level is Initiation (no attack before hol.AI.InitiationAttackDelay)");

	// The launch: its own file, the guided skirmish's launch line.
	const FString Path = HOLTutorialChapters::ConfigPath();
	T.AssertFalse(Path.IsEmpty(), "a file of its own");
	T.AssertTrue(Path != HOLTutorialGuidedSkirmish::ConfigPath(), "not the guided skirmish's file");
	FFileHelper::SaveStringToFile("", Path);
	const FString Line = HOLTutorialChapters::PrepareLaunch();
	T.AssertEquals(Line, HOLTutorialGuidedSkirmish::LaunchLine(Path), "the launch line of the guided skirmish's path");
	FString Written;
	FFileHelper::LoadFileToString(Written, Path);
	T.AssertTrue(Written == Json, "the configuration file is written");
}

// The mark of a scripted tutorial: started by hol.Tutorial.Start (the flag the guided skirmish's launch clears) and an Initiation AI.
void Test_TutorialScriptedMatchMark(FUnitTest& T)
{
	TArray<int> Levels;
	Levels.Add(-1);
	Levels.Add(int(EHOLAIDifficulty::Initiation));
	T.AssertTrue(HOLTutorialChapters::IsScriptedMatch(Levels, 0, true), "started by the tutorial with an Initiation AI: the scripted tutorial");
	T.AssertFalse(HOLTutorialChapters::IsScriptedMatch(Levels, 0, false), "the same match from the guided skirmish: not the tutorial");
	Levels[1] = int(EHOLAIDifficulty::Normal);
	T.AssertFalse(HOLTutorialChapters::IsScriptedMatch(Levels, 0, true), "an ordinary match after a tutorial: not the tutorial");
}

// The line of the journal and of hol.HUD.Report: the chapter and its title, then the end.
void Test_TutorialChaptersReportLine(FUnitTest& T)
{
	const TArray<FHOLTutorialChapter> List = HOLTutorialChapters::Chapters();
	FHOLTutorialChapterProgress Progress;
	const FString First = HOLTutorialChapters::Describe(List, Progress);
	T.AssertTrue(First.StartsWith("Tutorial chapter 1/8 "), "chapter 1 of 8: " + First);
	Progress.Current = 5;
	const FString Sixth = HOLTutorialChapters::Describe(List, Progress);
	T.AssertEquals(Sixth, "Tutorial chapter 6/8 Combat", "chapter 6 of 8");
	Progress.Current = 8;
	const FString Done = HOLTutorialChapters::Describe(List, Progress);
	T.AssertEquals(Done, "Tutorial: all 8 chapters done", "the end");
}

// The line after the msgctxt "<Context>" whose msgstr is filled: true when the .po translates the key.
bool TCH_PoTranslates(const FString& Po, const FString& Context)
{
	TArray<FString> Lines;
	Po.ParseIntoArray(Lines, "\n", true);
	const FString Wanted = "msgctxt \"" + Context + "\"";
	for (int Index = 0; Index < Lines.Num(); Index++)
	{
		if (Lines[Index].TrimStartAndEnd() != Wanted)
			continue;
		for (int Next = Index + 1; Next < Lines.Num() && Next <= Index + 3; Next++)
		{
			const FString Line = Lines[Next].TrimStartAndEnd();
			if (Line.StartsWith("msgstr \""))
				return Line != "msgstr \"\"";
		}
	}
	return false;
}

// English and Japanese: the texts of lot 2 (named here, not read from the list: a missing chapter must not hide a missing translation).
void Test_TutorialLotTwoTranslations(FUnitTest& T)
{
	TArray<FString> Contexts;
	Contexts.Add("HOLTutorialChapters,DoneText");
	TArray<FString> Keys;
	Keys.Add("Army");
	Keys.Add("Combat");
	Keys.Add("Duel");
	Keys.Add("Age");
	for (const FString& Key : Keys)
	{
		Contexts.Add("HOLTutorialChapters,Title_" + Key);
		Contexts.Add("HOLTutorialChapters,Instruction_" + Key);
		T.AssertFalse(HOLTutorialChapters::Text("Title_" + Key).IsEmpty(), "a French title for " + Key);
		T.AssertFalse(HOLTutorialChapters::Text("Instruction_" + Key).IsEmpty(), "a French instruction for " + Key);
	}
	TArray<FString> Languages;
	Languages.Add("en");
	Languages.Add("ja");
	for (const FString& Language : Languages)
	{
		FString Po;
		FFileHelper::LoadFileToString(Po, FPaths::ProjectContentDir() + "Localization/Game/" + Language + "/Game.po");
		for (const FString& Context : Contexts)
			T.AssertTrue(TCH_PoTranslates(Po, Context), Language + " translation of " + Context);
	}
}

// The map written in a configuration (the REAL reader).
FString TCH_MapOf(const FString& Json)
{
	int Version = 0;
	int Seed = 0;
	FString Map;
	int MapSize = 0;
	bool bDrawPlaces = false;
	int Mode = 0;
	bool bNomad = false;
	bool bRegicide = false;
	bool bCatastrophe = false;
	bool bSacredSites = false;
	TArray<int> States;
	TArray<int> Factions;
	TArray<int> Colors;
	TArray<int> Teams;
	TArray<FString> Names;
	HOLMatchConfigRead::Describe(Json, Version, Seed, Map, MapSize, bDrawPlaces, Mode, bNomad, bRegicide, bCatastrophe, bSacredSites, States, Factions,
		Colors, Teams, Names);
	return Map;
}

// D1066 C: the tutorial's map is outside the table: not listed by the New game screen (nor the lobbies, which read the same table), kept by
// UHOLNewGameScreen::SetConfig (the launch path of hol.UI.NewGame.Launch), while any other map the table does not know still becomes the first map.
void Test_TutorialMapOutsideTheTable(FUnitTest& T)
{
	const FString Tutorial = HOLMapRulesRead::GetTutorialAssetPath();
	T.AssertEquals(Tutorial, "/Game/Maps/Tutorial.Tutorial", "the tutorial's map");
	FHOLMapInfoValue Found;
	T.AssertFalse(HOLMapRulesRead::FindByAsset(Tutorial, Found), "not in the table of maps (Tools/Data/Maps.csv)");
	const TArray<FHOLMapInfoValue> Maps = HOLMapRulesRead::GetMaps();
	for (int Index = 0; Index < Maps.Num(); Index++)
		T.AssertTrue(HOLMapRulesRead::GetAssetPath(Maps[Index].Key) != Tutorial, "the table does not list it: " + Maps[Index].Key);

	const TSubclassOf<UHOLNewGameScreen> Found_ = UHOLNewGameScreen::FindScriptClass();
	if (!Found_.IsValid())
	{
		T.AssertTrue(false, "the New game screen has a script class");
		return;
	}
	TSubclassOf<UUserWidget> Wanted = Found_;
	UHOLNewGameScreen Screen = Cast<UHOLNewGameScreen>(HOLScreenTest::CreateScreenForTest(Wanted));
	if (Screen == nullptr)
	{
		T.AssertTrue(false, "the New game screen is created");
		return;
	}
	const TArray<FText> Names = Screen.GetMapNames();
	T.AssertEquals(Names.Num(), Maps.Num(), "the New game screen lists the table's maps only");
	for (int Index = 0; Index < Names.Num(); Index++)
		T.AssertTrue(Names[Index].ToString() != "Tutorial", "no Tutorial in the list");

	// The tutorial's configuration on its map: kept.
	const FString Json = HOLTutorialChapters::ConfigJson().Replace(HOLTutorialChapters::MapPath(), Tutorial);
	T.AssertTrue(Screen.SetConfigJson(Json), "the tutorial's configuration is read");
	T.AssertEquals(TCH_MapOf(Screen.GetConfigJson()), Tutorial, "SetConfig keeps the tutorial's map");
	// Another map outside the table: replaced by the first map of the list, as before.
	const FString Other = HOLTutorialChapters::ConfigJson().Replace(HOLTutorialChapters::MapPath(), "/Game/Maps/StressTest.StressTest");
	T.AssertTrue(Screen.SetConfigJson(Other), "another configuration is read");
	T.AssertEquals(TCH_MapOf(Screen.GetConfigJson()), HOLMapRulesRead::GetAssetPath(Maps[0].Key), "any other map outside the table becomes the first map");
	HOLScreenTest::EndScreenTest();
}

// English and Japanese: every title, instruction and panel text of the tutorial is translated in Game.po.
void Test_TutorialChaptersTranslations(FUnitTest& T)
{
	const TArray<FString> Contexts = HOLTutorialChapters::TextContexts();
	T.AssertTrue(Contexts.Num() >= 10, "the panel's texts and a title and an instruction per chapter");
	TArray<FString> Languages;
	Languages.Add("en");
	Languages.Add("ja");
	for (const FString& Language : Languages)
	{
		FString Po;
		const bool bRead = FFileHelper::LoadFileToString(Po, FPaths::ProjectContentDir() + "Localization/Game/" + Language + "/Game.po");
		T.AssertTrue(bRead, "Game.po read for " + Language);
		for (const FString& Context : Contexts)
			T.AssertTrue(TCH_PoTranslates(Po, Context), Language + " translation of " + Context);
	}
}
