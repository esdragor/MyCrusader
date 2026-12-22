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

FHOLAIBuilding EntrancePiece(int Owner, FName Type, FVector Place)
{
	FHOLAIBuilding Building;
	Building.OwnerPlayer = Owner;
	Building.TypeName = Type;
	Building.State = EHOLConstructionState::Finished;
	Building.Location = Place;
	return Building;
}

FHOLAISummary EntranceMultiSummary(FVector Centre, FVector Enemy)
{
	FHOLAISummary Summary;
	Summary.bHasCentre = true;
	Summary.CentreLocation = Centre;
	Summary.bHasEnemyCentre = true;
	Summary.EnemyCentreLocation = Enemy;
	return Summary;
}

// prio:253 (b), FARAMIR-2245d: the 2nd bottleneck, pure (no placement world: the world refuses every order off the navmesh, FARAMIR-2245c). Slot 1 stands at the
// origin and has laid its entrance toward the nearest enemy centre (+Y); that centre falls and the centre left lies along +X. HOLAIRamparts::HasEntrance, the guard
// of ThinkEntranceBuild (WantsEntrance wants !bAlreadyBuilt), is read on the REAL pieces of that first plan (PlanEntrance then EntrancePieces): the first entrance,
// 3000 cm up the Y axis, is not the entrance toward +X, whose gate is 3000 cm along X. Its reach is the extent of one entrance (the segments and the tile), not more.
void Test_AIHasEntranceIsPerGateNotPerWholeBase(FUnitTest& T)
{
	const double Tile = 400.0;
	const int Sub = 4;
	const FVector Centre = FVector(0.0, 0.0, 0.0);
	const FHOLAIEntrancePlan First = HOLAIRamparts::PlanEntrance(EntranceMultiSummary(Centre, Centre + FVector(0.0, 12000.0, 0.0)), Tile, Sub);
	const FHOLAIEntrancePlan Second = HOLAIRamparts::PlanEntrance(EntranceMultiSummary(Centre, Centre + FVector(30000.0, 0.0, 0.0)), Tile, Sub);
	T.AssertTrue(First.bOk && Second.bOk, "both entrances are planned");
	if (!First.bOk || !Second.bOk)
		return;
	T.AssertTrue(First.bAlongX && !Second.bAlongX, "the first wall runs along X (enemy along Y), the second along Y (enemy along X)");
	const FHOLAIEntrancePieces FirstPieces = HOLAIRamparts::EntrancePieces(First, Tile, Sub);
	T.AssertTrue(FirstPieces.Walls.Num() > 0, "the first entrance has wall pieces");

	// The first entrance stands: its gate and its wall pieces, the real pieces of the plan, owned by slot 1.
	FHOLAISummary Standing = EntranceMultiSummary(Centre, Centre + FVector(30000.0, 0.0, 0.0));
	Standing.Buildings.Add(EntrancePiece(1, HOLWallLine::GateTypeName(), FirstPieces.Gate));
	double Farthest = 0.0;
	FVector FarthestPiece = FirstPieces.Gate;
	for (int Index = 0; Index < FirstPieces.Walls.Num(); Index++)
	{
		Standing.Buildings.Add(EntrancePiece(1, n"Palisade", FirstPieces.Walls[Index]));
		const double DX = FirstPieces.Walls[Index].X - First.GatePoint.X;
		const double DY = FirstPieces.Walls[Index].Y - First.GatePoint.Y;
		const double Distance = Math::Sqrt(DX * DX + DY * DY);
		if (Distance > Farthest)
		{
			Farthest = Distance;
			FarthestPiece = FirstPieces.Walls[Index];
		}
	}

	// The first entrance is its own: it is found from its gate.
	T.AssertTrue(HOLAIRamparts::HasEntrance(1, Standing, First.GatePoint, Tile), "slot 1 has its first entrance (found from its own gate)");
	// Even its farthest wall piece alone is the first entrance (the reach covers the whole entrance, not less).
	FHOLAISummary OnlyFarthest = EntranceMultiSummary(Centre, Centre + FVector(30000.0, 0.0, 0.0));
	OnlyFarthest.Buildings.Add(EntrancePiece(1, n"Palisade", FarthestPiece));
	T.AssertTrue(HOLAIRamparts::HasEntrance(1, OnlyFarthest, First.GatePoint, Tile), "the farthest wall piece of the first entrance still counts as the first entrance");
	// The first entrance is NOT the entrance toward +X: the guard of the second one must say no.
	T.AssertFalse(HOLAIRamparts::HasEntrance(1, Standing, Second.GatePoint, Tile), "the first entrance (its nearest piece is about 3000 cm from the 2nd gate) is not the entrance toward +X");
	// An enemy's piece, or another slot's, is never slot 1's entrance.
	FHOLAISummary Foreign = EntranceMultiSummary(Centre, Centre + FVector(30000.0, 0.0, 0.0));
	Foreign.Buildings.Add(EntrancePiece(2, n"Palisade", Second.GatePoint));
	T.AssertFalse(HOLAIRamparts::HasEntrance(1, Foreign, Second.GatePoint, Tile), "another slot's piece on the 2nd gate is not slot 1's entrance");
	// The second entrance, once its own gate stands, is found from its gate.
	Standing.Buildings.Add(EntrancePiece(1, HOLWallLine::GateTypeName(), Second.GatePoint));
	T.AssertTrue(HOLAIRamparts::HasEntrance(1, Standing, Second.GatePoint, Tile), "slot 1 has its second entrance once its gate stands");
}