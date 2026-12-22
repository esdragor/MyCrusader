// prio:253 (c), FARAMIR-2245: the AI's entrance bottleneck with SEVERAL adversaries. The summary the brain reads (HOLAISummary::Read, here through the test world's
// ReadAISummary) carries ONE enemy centre, the nearest hostile one that is not defeated; HOLAIRamparts::PlanEntrance aims the gate at it. Real chain: a test world
// with a game state (slot 0 human, slots 1 and 2 AI), three real main centres, the real summary, the real plan.

// Slot 0 at (1000, 1000); slot 1's centre is FAR along +X (30000), slot 2's centre is NEAR along +Y (12000): the nearest is slot 2's.
void Test_AIEntranceAimsAtTheNearestOfSeveralEnemyCentres(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "a test world is created");
	if (TestWorld == nullptr)
		return;
	AHOLGameState State = HOLTestWorld::SpawnGameState(TestWorld, 1, 2);
	const FVector Own = FVector(1000.0, 1000.0, 0.0);
	AHOLBuilding Centre0 = HOLTestWorld::SpawnBuilding(TestWorld, n"MainCentre", 0, Own, EHOLConstructionState::Finished);
	AHOLBuilding Centre1 = HOLTestWorld::SpawnBuilding(TestWorld, n"MainCentre", 1, Own + FVector(30000.0, 0.0, 0.0), EHOLConstructionState::Finished);
	AHOLBuilding Centre2 = HOLTestWorld::SpawnBuilding(TestWorld, n"MainCentre", 2, Own + FVector(0.0, 12000.0, 0.0), EHOLConstructionState::Finished);
	if (State == nullptr || Centre0 == nullptr || Centre1 == nullptr || Centre2 == nullptr)
	{
		T.AssertTrue(false, "the test world has its game state and three main centres");
		HOLTestWorld::DestroyTestWorld(TestWorld);
		return;
	}
	const double Tile = 400.0;
	const int Sub = 4;

	FHOLAISummary Summary = HOLTestWorld::ReadAISummary(TestWorld, 0);
	T.AssertTrue(Summary.bHasCentre && Summary.bHasEnemyCentre, "slot 0 reads its own centre and an enemy centre");
	T.AssertTrue(Math::Abs(Summary.EnemyCentreLocation.Y - (Own.Y + 12000.0)) < 1.0, "the enemy centre read is the nearest one: slot 2's, along +Y");
	FHOLAIEntrancePlan Plan = HOLAIRamparts::PlanEntrance(Summary, Tile, Sub);
	T.AssertTrue(Plan.bOk, "an entrance is planned with two adversaries");
	if (Plan.bOk)
	{
		T.AssertTrue(Plan.bAlongX, "the nearest enemy lies along Y: the wall runs across that axis, along X (slot 1's far centre along X would turn it)");
		T.AssertTrue(Plan.GatePoint.Y > Own.Y && Math::Abs(Plan.GatePoint.X - Own.X) <= Tile, "the gate sits on the axis toward slot 2's centre");
	}

	// Slot 2 is defeated: the entrance turns toward the adversary that is left, slot 1 along +X (the wall then runs along Y).
	T.AssertTrue(HOLTestWorld::DefeatGameStateSlot(State, 2, EHOLDefeatReason::Surrender), "slot 2 is defeated");
	Summary = HOLTestWorld::ReadAISummary(TestWorld, 0);
	T.AssertTrue(Summary.bHasEnemyCentre && Math::Abs(Summary.EnemyCentreLocation.X - (Own.X + 30000.0)) < 1.0, "the defeated slot's centre is left out: slot 1's is read");
	FHOLAIEntrancePlan Left = HOLAIRamparts::PlanEntrance(Summary, Tile, Sub);
	T.AssertTrue(Left.bOk, "an entrance is planned toward the adversary left");
	if (Left.bOk)
	{
		T.AssertFalse(Left.bAlongX, "slot 1 lies along X: the wall runs along Y");
		T.AssertTrue(Left.GatePoint.X > Own.X, "the gate is toward slot 1");
	}
	HOLTestWorld::DestroyTestWorld(TestWorld);
}
