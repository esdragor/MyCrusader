// Tutorial objectives engine (D1063, prio:309, HOLTutorialObjectives.as): each condition read on a state handed in, the chaining, the end.

void Test_TutorialObjectiveConditions(FUnitTest& T)
{
	FHOLTutorialState State;
	State.Resources.Add(n"Food", 150);
	State.Buildings.Add(n"House", 2);
	State.Units.Add(n"Villager", 3);
	State.Age = 2;
	State.DuelsWon = 1;

	bool bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindResource(), n"Food", 100, FText()), State);
	T.AssertTrue(bMet, "150 food: at least 100 food is met");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindResource(), n"Food", 200, FText()), State);
	T.AssertFalse(bMet, "150 food: at least 200 food is not met");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindResource(), n"Wood", 1, FText()), State);
	T.AssertFalse(bMet, "no wood at all: not met");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindBuilding(), n"House", 2, FText()), State);
	T.AssertTrue(bMet, "two houses built: two houses met");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindBuilding(), n"Barracks", 1, FText()), State);
	T.AssertFalse(bMet, "no barracks: not met");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindUnit(), n"Villager", 4, FText()), State);
	T.AssertFalse(bMet, "three villagers: four not met");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindUnit(), n"Villager", 3, FText()), State);
	T.AssertTrue(bMet, "three villagers: three met");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindAge(), NAME_None, 2, FText()), State);
	T.AssertTrue(bMet, "age 2: age 2 reached");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindAge(), NAME_None, 3, FText()), State);
	T.AssertFalse(bMet, "age 2: age 3 not reached");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindDuelWon(), NAME_None, 1, FText()), State);
	T.AssertTrue(bMet, "one duel won: met");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindEnemyDefeated(), NAME_None, 1, FText()), State);
	T.AssertFalse(bMet, "enemy standing: not defeated");
	State.bEnemyDefeated = true;
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindEnemyDefeated(), NAME_None, 1, FText()), State);
	T.AssertTrue(bMet, "enemy defeated: met");
}

void Test_TutorialObjectiveChaining(FUnitTest& T)
{
	TArray<FHOLTutorialObjective> List;
	List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindResource(), n"Food", 100, FText()));
	List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindBuilding(), n"House", 1, FText()));
	List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindAge(), NAME_None, 2, FText()));
	FHOLTutorialProgress Progress;
	FHOLTutorialState State;

	int Moved = HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Moved, 0, "nothing met: no objective validated");
	T.AssertEquals(Progress.Current, 0, "still on the first objective");

	// A house alone does not skip the first objective: the order holds.
	State.Buildings.Add(n"House", 1);
	Moved = HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 0, "a house before the food: still on the food");

	State.Resources.Add(n"Food", 120);
	Moved = HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Moved, 2, "food then the house already built: two objectives validated in order");
	T.AssertEquals(Progress.Current, 2, "now on the age objective");
	bool bDone = HOLTutorialObjectives::IsFinished(List, Progress);
	T.AssertFalse(bDone, "the age is left: not finished");

	// A met objective stays met: losing the food later does not move back.
	State.Resources.Add(n"Food", 0);
	State.Age = 2;
	Moved = HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Moved, 1, "age 2 reached: the last objective validated");
	bDone = HOLTutorialObjectives::IsFinished(List, Progress);
	T.AssertTrue(bDone, "all validated: finished");
	Moved = HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Moved, 0, "finished: nothing more to validate");
	T.AssertEquals(Progress.Current, 3, "the index stays at the end");
}

// The reading: a slot's FHOLAISummary (the HOLAIBrain read) becomes the state, then the chain validates on it.
void Test_TutorialObjectiveReadsSummary(FUnitTest& T)
{
	FHOLAISummary Summary;
	Summary.Food.Stock = 120;
	Summary.Tier = 1;
	FHOLAIBuilding Built;
	Built.TypeName = n"House";
	Built.State = EHOLConstructionState::Finished;
	Summary.Buildings.Add(Built);
	FHOLAIBuilding Rising;
	Rising.TypeName = n"Barracks";
	Rising.State = EHOLConstructionState::UnderConstruction;
	Summary.Buildings.Add(Rising);
	FHOLAIUnit Peasant;
	Peasant.Type = n"Peasant";
	Summary.Peasants.Add(Peasant);
	Summary.Peasants.Add(Peasant);

	FHOLTutorialState State = HOLTutorialStateRead::FromSummary(Summary, false, 0);
	TArray<FHOLTutorialObjective> List;
	List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindResource(), n"Food", 100, FText()));
	List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindUnit(), n"Peasant", 2, FText()));
	List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindBuilding(), n"House", 1, FText()));
	List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindAge(), NAME_None, 1, FText()));
	List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindBuilding(), n"Barracks", 1, FText()));
	FHOLTutorialProgress Progress;
	int Moved = HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Moved, 4, "food, two peasants, a finished house, tier 1: four validated");
	T.AssertEquals(Progress.Current, 4, "stopped on the barracks still under construction");
}

// FARAMIR-1400 (D1064, prio:310): the two reads of the match through the real C++ chain. EFFECT: slot 1 defeated by the game state
// (AHOLGameState::DefeatSlot) makes "enemy defeated" true for slot 0, and two won duels handed to the crusade bridge
// (UHOLCrusadeSubsystem::NoteDuelWon) make slot 0's objective "2 duels won" met.
void Test_TutorialStateReadsDefeatAndDuelsFromTheWorld(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "the test world");
	if (TestWorld == nullptr)
		return;
	{
		UObject WorldObject = HOLTestWorld::GetWorldObject(TestWorld);
		FAngelscriptGameThreadScopeWorldContext Scope(WorldObject);
		AHOLGameState GameState = HOLTestWorld::SpawnGameState(TestWorld, 1, 1);
		T.AssertTrue(GameState != nullptr, "the game state (1 human, 1 AI)");
		UHOLCrusadeSubsystem Crusade = UHOLCrusadeSubsystem::Get();
		T.AssertTrue(Crusade != nullptr, "the crusade subsystem of the test world");
		if (GameState != nullptr && Crusade != nullptr)
		{
			FHOLAISummary Summary;
			FHOLTutorialState Before = HOLTutorialStateRead::FromWorld(WorldObject, Summary, 0);
			T.AssertFalse(Before.bEnemyDefeated, "nobody defeated yet: the enemy stands");
			T.AssertEquals(Before.DuelsWon, 0, "no duel won yet");

			bool bDefeated = HOLGameStateTest::DefeatSlot(GameState, 1, 1);
			T.AssertTrue(bDefeated, "the AI's slot 1 surrenders");
			Crusade.NoteDuelWon(0);
			Crusade.NoteDuelWon(0);

			FHOLTutorialState After = HOLTutorialStateRead::FromWorld(WorldObject, Summary, 0);
			T.AssertTrue(After.bEnemyDefeated, "slot 1 defeated: the enemy of slot 0 is defeated");
			T.AssertEquals(After.DuelsWon, 2, "two duels handed to the crusade bridge: two won");
			FHOLTutorialState Loser = HOLTutorialStateRead::FromWorld(WorldObject, Summary, 1);
			T.AssertFalse(Loser.bEnemyDefeated, "for the defeated slot itself, no enemy is defeated");
			T.AssertEquals(Loser.DuelsWon, 0, "slot 1 won no duel");

			TArray<FHOLTutorialObjective> List;
			List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindDuelWon(), NAME_None, 2, FText()));
			List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindEnemyDefeated(), NAME_None, 1, FText()));
			FHOLTutorialProgress Progress;
			int Moved = HOLTutorialObjectives::Advance(List, Progress, After);
			T.AssertEquals(Moved, 2, "two duels won then the enemy defeated: both objectives validated");
		}
	}
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// FARAMIR-1400 (D1063): the Initiation level exists after the four saved ones (numbers 0-3 unchanged) and has its own name.
void Test_AIDifficultyInitiationIsNamed(FUnitTest& T)
{
	T.AssertEquals(int(EHOLAIDifficulty::Evolving), 3, "Evolving keeps its saved number");
	T.AssertEquals(int(EHOLAIDifficulty::Initiation), 4, "Initiation comes last");
	FString Name = HOLForumMessagesRead::GetDifficultyName(int(EHOLAIDifficulty::Initiation)).ToString();
	T.AssertEquals(Name, "Initiation", "the level's name (IA Initiation)");
	FString Hard = HOLForumMessagesRead::GetDifficultyName(int(EHOLAIDifficulty::Hard)).ToString();
	T.AssertEquals(Hard, "Difficile", "the other names unchanged");
	FString Line = HOLAILives::LevelNameFr(EHOLAIDifficulty::Initiation);
	T.AssertEquals(Line, "Initiation", "the HUD line names it too");
}