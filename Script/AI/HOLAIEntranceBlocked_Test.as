// prio:253 (D1106, Retours\Q-ia-entree-obstacle answered A): the AI's entrance gate falls on an obstacle (the rocks of the decor: refused, off the navmesh). With
// hol.AI.EntranceBlocked 1 (A, default) the AI lays NOTHING when its gate is refused and tries again at the next think with the gate shifted along the wall by one
// segment length, alternating + and -; 2 (B) lays nothing and never retries; 0 keeps the old behaviour. Real chain: the real plan (HOLAIRamparts::PlanEntranceShifted),
// the real placement check of the game (HOLTestWorld::CheckAIPlacement, the same CheckAIPlacement the brain asks) on a test world with a real building on the gate.

FHOLAISummary BlockedSummary(FVector Centre, FVector Enemy)
{
	FHOLAISummary Summary;
	Summary.bHasCentre = true;
	Summary.CentreLocation = Centre;
	Summary.bHasEnemyCentre = true;
	Summary.EnemyCentreLocation = Enemy;
	return Summary;
}

// The tries alternate along the wall: try 1 is one segment length to one side of try 0's gate, try 2 the same length to the other side, try 3 two segments, on the
// line of the wall (the enemy lies along +Y: the wall runs along X, the gates differ in X only).
void Test_AIEntranceTriesShiftTheGateAlongTheWall(FUnitTest& T)
{
	const double Tile = 400.0;
	const int Sub = 4;
	const FVector Centre = FVector(1000.0, 1000.0, 0.0);
	const FHOLAISummary Summary = BlockedSummary(Centre, Centre + FVector(0.0, 30000.0, 0.0));
	const FHOLAIEntrancePlan First = HOLAIRamparts::PlanEntranceShifted(Summary, Tile, Sub, 0);
	const FHOLAIEntrancePlan Second = HOLAIRamparts::PlanEntranceShifted(Summary, Tile, Sub, 1);
	const FHOLAIEntrancePlan Third = HOLAIRamparts::PlanEntranceShifted(Summary, Tile, Sub, 2);
	const FHOLAIEntrancePlan Fourth = HOLAIRamparts::PlanEntranceShifted(Summary, Tile, Sub, 3);
	T.AssertTrue(First.bOk && Second.bOk && Third.bOk && Fourth.bOk, "every try is planned");
	if (!(First.bOk && Second.bOk && Third.bOk && Fourth.bOk))
		return;
	T.AssertTrue(First.bAlongX && Second.bAlongX && Third.bAlongX, "the wall keeps running along X whatever the try");
	T.AssertTrue(Math::Abs(Second.GatePoint.Y - First.GatePoint.Y) < 1.0 && Math::Abs(Third.GatePoint.Y - First.GatePoint.Y) < 1.0, "the shifted gates stay on the line of the wall (same Y)");
	const double Step1 = Second.GatePoint.X - First.GatePoint.X;
	const double Step2 = Third.GatePoint.X - First.GatePoint.X;
	const double Step3 = Fourth.GatePoint.X - First.GatePoint.X;
	T.AssertTrue(Math::Abs(Math::Abs(Step1) - 1200.0) <= Tile / double(Sub) + 1.0, f"try 1 is one segment length (1200) from try 0 ({Step1})");
	T.AssertTrue(Step1 * Step2 < 0.0 && Math::Abs(Math::Abs(Step2) - Math::Abs(Step1)) < 1.0, f"try 2 is the same length on the other side ({Step1}, {Step2})");
	T.AssertTrue(Step3 * Step1 > 0.0 && Math::Abs(Math::Abs(Step3) - 2400.0) <= Tile / double(Sub) + 1.0, f"try 3 is two segment lengths on the side of try 1 ({Step3})");
}

// The decision of the brain after asking the gate's placement.
void Test_AIEntranceBlockedModesDecideTheNextTry(FUnitTest& T)
{
	T.AssertEquals(3, HOLAIRamparts::EntranceTryAfter(1, 3, false), "a gate that passes keeps its try");
	T.AssertEquals(0, HOLAIRamparts::EntranceTryAfter(1, 0, true) - 1, "mode 1 (A): a refused gate goes to the next try (0 -> 1)");
	T.AssertEquals(-1, HOLAIRamparts::EntranceTryAfter(2, 0, true), "mode 2 (B): a refused gate is given up for good");
	T.AssertEquals(0, HOLAIRamparts::EntranceTryAfter(0, 0, true), "mode 0 (the old behaviour): the try never moves");
	int Try = 0;
	int Asked = 0;
	while (Try >= 0 && Asked < 50)
	{
		Try = HOLAIRamparts::EntranceTryAfter(1, Try, true);
		Asked++;
	}
	T.AssertEquals(-1, Try, "mode 1 gives up after a bounded number of refused tries");
	T.AssertTrue(Asked >= 2 && Asked <= 12, f"and after a handful of tries ({Asked})");
	T.AssertEquals(-1, HOLAIRamparts::EntranceTryAfter(1, -1, false), "a side given up stays given up");
}

// The real chain: a finished House stands on the gate of try 0 (an obstacle: the placement of the gate is refused as on a building); the refusal moves the AI to
// try 1, whose gate is NOT on the House and passes the placement check; mode 2 stops there and then.
void Test_AIEntranceRefusedGateRetriesBesideTheObstacle(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "a test world is created");
	if (TestWorld == nullptr)
		return;
	AHOLGameState State = HOLTestWorld::SpawnGameState(TestWorld, 1, 1);
	const FVector Own = FVector(1000.0, 1000.0, 0.0);
	AHOLBuilding Centre0 = HOLTestWorld::SpawnBuilding(TestWorld, n"MainCentre", 0, Own, EHOLConstructionState::Finished);
	AHOLBuilding Centre1 = HOLTestWorld::SpawnBuilding(TestWorld, n"MainCentre", 1, Own + FVector(0.0, 12000.0, 0.0), EHOLConstructionState::Finished);
	if (State == nullptr || Centre0 == nullptr || Centre1 == nullptr)
	{
		T.AssertTrue(false, "the test world has its game state and two main centres");
		HOLTestWorld::DestroyTestWorld(TestWorld);
		return;
	}
	const double Tile = 400.0;
	const int Sub = 4;
	const FHOLAISummary Summary = HOLTestWorld::ReadAISummary(TestWorld, 0);
	T.AssertTrue(Summary.bHasCentre && Summary.bHasEnemyCentre, "slot 0 reads its centre and the enemy's");
	const FHOLAIEntrancePlan Free = HOLAIRamparts::PlanEntranceShifted(Summary, Tile, Sub, 0);
	T.AssertTrue(Free.bOk, "a plan toward the enemy");
	if (!Free.bOk)
	{
		HOLTestWorld::DestroyTestWorld(TestWorld);
		return;
	}
	const FName Gate = HOLWallLine::GateTypeName();
	T.AssertEquals(0, HOLTestWorld::CheckAIPlacement(TestWorld, 0, Gate, Free.GatePoint), "the gate of try 0 passes on bare ground");
	AHOLBuilding Obstacle = HOLTestWorld::SpawnBuilding(TestWorld, n"House", 0, Free.GatePoint, EHOLConstructionState::Finished);
	T.AssertTrue(Obstacle != nullptr, "an obstacle stands on the gate");
	const int Refused = HOLTestWorld::CheckAIPlacement(TestWorld, 0, Gate, Free.GatePoint);
	T.AssertEquals(HOLTestWorld::GetPlacementRefusalBuilding(), Refused, "the gate of try 0 is now refused (on a building)");

	const int Next = HOLAIRamparts::EntranceTryAfter(1, 0, Refused != 0);
	T.AssertTrue(Next > 0, "mode 1 (A): the refusal moves the AI to a later try");
	const FHOLAIEntrancePlan Beside = HOLAIRamparts::PlanEntranceShifted(Summary, Tile, Sub, Next);
	T.AssertTrue(Beside.bOk && Math::Abs(Beside.GatePoint.X - Free.GatePoint.X) > Tile, "the next gate is planned beside the obstacle, along the wall");
	T.AssertEquals(0, HOLTestWorld::CheckAIPlacement(TestWorld, 0, Gate, Beside.GatePoint), "and that gate passes the placement check: the AI closes its entrance beside the obstacle");
	T.AssertEquals(-1, HOLAIRamparts::EntranceTryAfter(2, 0, Refused != 0), "mode 2 (B): the same refusal gives up for good");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}
