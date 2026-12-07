// D202 / D804 B: the minor events the HUD reads (UHOLScriptScreen::ObserveMinorEvents, the rule behind GetMinorEventsNow): the counter goes up by one
// when a finished building of the player appears, and by the researches gained; the first observation only takes the baseline.
// Not compiled when written (GLORFINDEL-1120i): the stub counts nothing, so both tests are red on the first commit.

// A finished House arrives after the baseline (a build that ends, or one that reaches a client replicated finished): the count is 1 and the place is its own.
void Test_MinorEventsBuildingFinished(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "test world ready");
	if (TestWorld == nullptr)
		return;
	AHOLGameState State = HOLTestWorld::SpawnGameState(TestWorld, 1, 1);
	AHOLBuilding Centre = HOLTestWorld::SpawnBuilding(TestWorld, n"MainCentre", 1, FVector(0.0, 0.0, 0.0), EHOLConstructionState::Finished);
	T.AssertTrue(State != nullptr && Centre != nullptr, "game state and centre spawned");

	FHOLMinorEventsWatch Watch;
	TArray<AHOLBuilding> Finished;
	Finished.Add(Centre);
	// Baseline: the centre already there counts for nothing.
	UHOLScriptScreen::ObserveMinorEvents(Watch, Finished, 0, FVector2D(0.0, 0.0));
	int AtBaseline = Watch.BuildingsFinished;
	T.AssertEquals(0, AtBaseline, "the baseline counts nothing");

	AHOLBuilding House = HOLTestWorld::SpawnBuilding(TestWorld, n"House", 1, FVector(2000.0, 500.0, 0.0), EHOLConstructionState::Finished);
	T.AssertTrue(House != nullptr, "house spawned");
	Finished.Add(House);
	UHOLScriptScreen::ObserveMinorEvents(Watch, Finished, 0, FVector2D(0.0, 0.0));
	int AfterHouse = Watch.BuildingsFinished;
	T.AssertEquals(1, AfterHouse, "one finished building appeared: the count went up by one");
	T.AssertTrue(Watch.LastBuildingLocation.X > 1000.0, "the last place is the house's, computed from the building");
	// AR6-d: its type too (the ConstructionSound of the building that ends rings).
	T.AssertTrue(Watch.LastBuildingType == n"House", f"the last type is the house's (got {Watch.LastBuildingType})");

	// The same buildings again: nothing more.
	UHOLScriptScreen::ObserveMinorEvents(Watch, Finished, 0, FVector2D(0.0, 0.0));
	int AfterAgain = Watch.BuildingsFinished;
	T.AssertEquals(1, AfterAgain, "a building is counted once");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// The researches: the first count is the baseline, a later one counts the difference.
void Test_MinorEventsResearchDone(FUnitTest& T)
{
	FHOLMinorEventsWatch Watch;
	TArray<AHOLBuilding> None;
	UHOLScriptScreen::ObserveMinorEvents(Watch, None, 2, FVector2D(0.0, 0.0));
	int AtBaseline = Watch.ResearchesDone;
	T.AssertEquals(0, AtBaseline, "the researches already done at the baseline count for nothing");
	UHOLScriptScreen::ObserveMinorEvents(Watch, None, 3, FVector2D(0.0, 0.0));
	int AfterOne = Watch.ResearchesDone;
	T.AssertEquals(1, AfterOne, "one research more: the count went up by one");
}

// The research place: the building that finishes a research (the production's end) is recorded with the player's technologies (replicated to him), and the
// minor events watch hands it out for the minimap ping. Chain: AddTechnology(.., Place) -> the player state's record -> ObserveMinorEvents.
void Test_MinorEventsResearchPlace(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "test world ready");
	if (TestWorld == nullptr)
		return;
	AHOLGameState State = HOLTestWorld::SpawnGameState(TestWorld, 1, 1);
	AHOLPlayerState Player = HOLTestWorld::SpawnPlayerState(TestWorld, 0, 0, "Alice");
	T.AssertTrue(State != nullptr && Player != nullptr, "game state and player spawned");
	if (Player == nullptr)
	{
		HOLTestWorld::DestroyTestWorld(TestWorld);
		return;
	}

	FHOLMinorEventsWatch Watch;
	TArray<AHOLBuilding> None;
	// Baseline: nothing researched yet.
	UHOLScriptScreen::ObserveMinorEvents(Watch, None, HOLGameStateTest::GetTechnologyCount(Player), HOLGameStateTest::GetLastResearchPlace(Player));
	// A research ends in a building standing at (3000, 1200).
	T.AssertTrue(HOLGameStateTest::AddTechnologyAt(Player, n"PloughI", FVector2D(3000.0, 1200.0)), "the research is new");
	FVector2D Recorded = HOLGameStateTest::GetLastResearchPlace(Player);
	T.AssertTrue(Recorded.X > 2999.0 && Recorded.X < 3001.0 && Recorded.Y > 1199.0 && Recorded.Y < 1201.0, f"the player state keeps the researching building's place (got {Recorded})");
	UHOLScriptScreen::ObserveMinorEvents(Watch, None, HOLGameStateTest::GetTechnologyCount(Player), Recorded);
	int AfterOne = Watch.ResearchesDone;
	T.AssertEquals(1, AfterOne, "one research counted");
	T.AssertTrue(Watch.LastResearchBuildingLocation.X > 2999.0 && Watch.LastResearchBuildingLocation.X < 3001.0, f"the watch's research place is the building's, not zero (got {Watch.LastResearchBuildingLocation})");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}
