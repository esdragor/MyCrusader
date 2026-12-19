// The guided skirmish's objectives (prio:310 of Tutoriel.md, HOLTutorialGuidedSkirmish.as): a typical game in order, played through the
// REAL engine (HOLTutorialObjectives::Advance) on states that grow as a game does.

void Test_GuidedSkirmishObjectivesOfATypicalGame(FUnitTest& T)
{
	const TArray<FHOLTutorialObjective> List = HOLTutorialGuidedSkirmish::Objectives();
	T.AssertEquals(List.Num(), 6, "six objectives: Peasants, resources, building, army, tier, victory");
	if (List.Num() != 6)
		return;
	T.AssertTrue(List[0].Kind == HOLTutorialObjectives::KindUnit() && List[0].Type == n"Peasant", "first: train Peasants");
	T.AssertTrue(List[1].Kind == HOLTutorialObjectives::KindResource(), "then: gather resources");
	T.AssertTrue(List[2].Kind == HOLTutorialObjectives::KindBuilding(), "then: build");
	T.AssertTrue(List[3].Kind == HOLTutorialObjectives::KindUnit() && List[3].Type != n"Peasant", "then: an army");
	T.AssertTrue(List[4].Kind == HOLTutorialObjectives::KindAge(), "then: pass a tier (the hero's level 3: the army's fights bring the XP)");
	T.AssertTrue(List[5].Kind == HOLTutorialObjectives::KindEnemyDefeated(), "last: the victory");
	for (int Index = 0; Index < List.Num(); Index++)
	{
		T.AssertFalse(List[Index].Text.IsEmpty(), f"objective {Index} has a text");
	}

	// A game that grows: the engine validates them in order, and not before their time.
	FHOLTutorialProgress Progress;
	FHOLTutorialState State;
	State.Age = 0;
	HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 0, "nothing done at the start");
	State.Units.Add(n"Peasant", 10);
	State.Resources.Add(n"Food", 1000);
	State.Resources.Add(n"Wood", 1000);
	HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 2, "Peasants and resources done, the building waits");
	State.Buildings.Add(List[2].Type, List[2].Amount);
	State.Units.Add(List[3].Type, List[3].Amount);
	State.Age = List[4].Amount;
	HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 5, "building, army and tier done, the victory waits");
	State.bEnemyDefeated = true;
	HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertTrue(HOLTutorialObjectives::IsFinished(List, Progress), "the enemy defeated ends the list");
}

// The tier is the hero's level 3 (600 XP, AHOLGameState::GetTier), which comes from fights and buildings, not from a click: a player who has
// the economy and the army but no tier yet must see the tier as the objective in front of him, with the army already credited (the panel shows
// only the current objective, the list is sequential). With the tier before the army, the army would stay hidden behind the XP.
void Test_GuidedSkirmishTierDoesNotHideTheArmy(FUnitTest& T)
{
	const TArray<FHOLTutorialObjective> List = HOLTutorialGuidedSkirmish::Objectives();
	if (List.Num() != 6)
	{
		T.AssertEquals(List.Num(), 6, "six objectives");
		return;
	}
	FHOLTutorialProgress Progress;
	FHOLTutorialState State;
	State.Age = 0;
	State.Units.Add(n"Peasant", 10);
	State.Resources.Add(n"Food", 1000);
	State.Buildings.Add(List[2].Type, List[2].Amount);
	State.Units.Add(List[3].Type, 10);
	HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 4, "economy and army done, tier 0: the tier is the objective shown");
	T.AssertTrue(List[Progress.Current].Kind == HOLTutorialObjectives::KindAge(), "the objective shown asks the tier");
	// The tier reached (the hero's level 3) then moves the list to the victory.
	State.Age = 1;
	HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 5, "tier 1: the victory is next");
}

// ---- hol.Tutorial.GuidedSkirmish: the fixed configuration, its launch line, the mark of a guided game (INTEG-IAINIT-1800) ----

// The configuration is 1 against 1 on the small map, the Dawn Order against an AI of the Initiation level, read by the REAL parser.
void Test_GuidedSkirmishConfigIsOneAgainstOneInitiation(FUnitTest& T)
{
	const FString Json = HOLTutorialGuidedSkirmish::ConfigJson();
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
	T.AssertEquals(HOLMatchConfigRead::GetNumOccupiedSlots(Json), 2, "one against one: two occupied slots");
	T.AssertEquals(States[0], 1, "slot 0 is the player (Human)");
	T.AssertEquals(States[1], 2, "slot 1 is an AI");
	T.AssertEquals(Factions[0], 0, "the player plays the Dawn Order");
	T.AssertEquals(Factions[1], 0, "the AI plays the Dawn Order too (the faction its Initiation level was written for)");
	T.AssertTrue(Colors[0] != Colors[1], "two colours");
	T.AssertEquals(MapSize, HOLMapSizeRead::GetSizeAt(0), "the smallest map size");
	T.AssertEquals(HOLMapSizeRead::GetNumPlaces(MapSize), 2, "the small map holds the two players");
	T.AssertEquals(Mode, 0, "Standard mode");
	T.AssertFalse(bNomad || bRegicide || bCatastrophe, "no option that would change the lesson");
	int FogMode = 0;
	bool bTeamsTogether = false;
	FString Biome;
	int Peasants = 0;
	TArray<int> Difficulties;
	TArray<int> AIBrains;
	T.AssertTrue(HOLNewGameRead::DescribeGlobals(Json, FogMode, bTeamsTogether, Biome, Peasants, Difficulties, AIBrains), "the globals are described");
	T.AssertTrue(Difficulties.Num() > 1, "a level for each slot");
	if (Difficulties.Num() > 1)
		T.AssertEquals(Difficulties[1], int(EHOLAIDifficulty::Initiation), "the AI's level is Initiation");
	if (AIBrains.Num() > 1)
		T.AssertTrue(AIBrains[1] != 0, "the AI thinks");
}

// The command writes the configuration to a file and launches it with the existing path (hol.UI.NewGame.Launch <file>): no second launch path.
void Test_GuidedSkirmishCommandWritesAndLaunchesTheFile(FUnitTest& T)
{
	FString Path;
	T.AssertTrue(HOLTutorialGuidedSkirmish::PrepareConfigFile(Path), "the configuration file is written");
	T.AssertFalse(Path.IsEmpty(), "with a path");
	T.AssertTrue(FPaths::FileExists(Path), "the file exists");
	FString Text;
	FFileHelper::LoadFileToString(Text, Path);
	T.AssertTrue(Text == HOLTutorialGuidedSkirmish::ConfigJson(), "the file holds the configuration");
	const FString Line = HOLTutorialGuidedSkirmish::LaunchLine(Path);
	T.AssertTrue(Line.StartsWith("hol.UI.NewGame.Launch "), "the line is the existing launch command");
	T.AssertTrue(Line.Contains(Path), "it names the file");
	T.AssertTrue(Line.Contains("\"" + Path + "\""), "the path is quoted (a folder may hold spaces)");
}

// The mark of a guided game: a slot of the Initiation level other than mine (the New game screen never offers that level).
void Test_GuidedMatchIsKnownByTheInitiationLevel(FUnitTest& T)
{
	const int Initiation = int(EHOLAIDifficulty::Initiation);
	const int Normal = int(EHOLAIDifficulty::Normal);
	T.AssertTrue(HOLTutorialGuidedSkirmish::IsGuidedLevel(Initiation), "the Initiation level is guided");
	T.AssertFalse(HOLTutorialGuidedSkirmish::IsGuidedLevel(Normal), "Normal is not");
	T.AssertFalse(HOLTutorialGuidedSkirmish::IsGuidedLevel(-1), "no AI is not");
	TArray<int> Levels;
	Levels.Add(-1);
	Levels.Add(Initiation);
	T.AssertTrue(HOLTutorialGuidedSkirmish::IsGuidedMatch(Levels, 0), "me and an Initiation AI: guided");
	Levels[1] = Normal;
	T.AssertFalse(HOLTutorialGuidedSkirmish::IsGuidedMatch(Levels, 0), "me and a Normal AI: not guided");
	Levels[0] = Initiation;
	Levels[1] = -1;
	T.AssertFalse(HOLTutorialGuidedSkirmish::IsGuidedMatch(Levels, 0), "my own slot does not count");
	TArray<int> None;
	T.AssertFalse(HOLTutorialGuidedSkirmish::IsGuidedMatch(None, 0), "no slot: not guided");
}

// The panel's read of the match (a summary of the slot) is spaced, not each frame.
void Test_GuidedSkirmishReadsTheMatchTwiceASecond(FUnitTest& T)
{
	T.AssertEquals(HOLTutorialGuidedSkirmish::ReadIntervalSeconds(), 0.5, "twice a second");
	T.AssertTrue(HOLTutorialGuidedSkirmish::ReadDue(10.0, 9.4), "0.6 s after the last read: due");
	T.AssertFalse(HOLTutorialGuidedSkirmish::ReadDue(10.0, 9.8), "0.2 s after: not yet");
	T.AssertTrue(HOLTutorialGuidedSkirmish::ReadDue(1.0, 5.0), "the clock went back (a new match): due");
}
