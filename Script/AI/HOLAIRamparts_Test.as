// The AI and the ramparts (HOLAIRamparts.as, FORTIFICATIONS prio:252): the shooters of the AI go up on the wall walk when an assault comes near
// one of its stone wall segments, and the siege aims at the segment that carries units. The effect is read on the real simulation: the unit
// subsystem's IsOnRampart and the segment's RampartOccupants. The summary is a plain input (as HOLAIGarrisonCall_Test.as); the wall, the units
// and the state they take are real.

FHOLAIBuilding AirBuilding(int Owner, FName Type, FVector Place, AHOLBuilding Actor)
{
	FHOLAIBuilding Building;
	Building.OwnerPlayer = Owner;
	Building.TypeName = Type;
	Building.State = EHOLConstructionState::Finished;
	Building.Location = Place;
	Building.Actor = Actor;
	return Building;
}

FHOLAIUnit AirUnit(int Id, int Slot, FName Type, int Kind, FVector Place)
{
	FHOLAIUnit Unit;
	Unit.Id = Id;
	Unit.OwnerSlot = Slot;
	Unit.Type = Type;
	Unit.Location = Place;
	Unit.Health = 50;
	Unit.GarrisonKind = Kind;
	return Unit;
}

FHOLAISummary EntranceSummary(FVector Centre, FVector Enemy)
{
	FHOLAISummary Summary;
	Summary.bHasCentre = true;
	Summary.CentreLocation = Centre;
	Summary.bHasEnemyCentre = true;
	Summary.EnemyCentreLocation = Enemy;
	return Summary;
}

// prio:253 (2), D1093 (B): the enemy lies along +Y: the bottleneck is a gate on the axis at the fixed radius, with a wall segment on each side, across the axis (along X).
// The pieces come from the real HOLWallLine drag cells: they touch the gate, never cover its cells, and stay on the gate's row.
void Test_AIEntranceBottleneckOnTheAxis(FUnitTest& T)
{
	const double Tile = 400.0;
	const int Sub = 4;
	const double Pitch = Tile / double(Sub);
	const FVector Centre = FVector(1000.0, 1000.0, 0.0);
	FHOLAISummary Summary = EntranceSummary(Centre, Centre + FVector(0.0, 30000.0, 0.0));
	FHOLAIEntrancePlan Plan = HOLAIRamparts::PlanEntrance(Summary, Tile, Sub);
	T.AssertTrue(Plan.bOk, "an entrance is planned toward the enemy centre");
	if (!Plan.bOk)
		return;
	T.AssertTrue(Plan.bAlongX, "the enemy lies along Y: the wall runs across the axis, along X");
	T.AssertEquals(Plan.SegmentStarts.Num(), 2, "two wall segments");
	const FVector ToGate = Plan.GatePoint - Centre;
	const double Distance = Math::Sqrt(ToGate.X * ToGate.X + ToGate.Y * ToGate.Y);
	T.AssertTrue(Math::Abs(Distance - double(HOLAIRamparts::EntranceRadius())) <= Tile, "the gate lies at the one fixed radius from the centre (to the tile)");
	T.AssertTrue(Math::Abs(Plan.GatePoint.X - Centre.X) <= Tile, "the gate lies on the axis centre -> enemy centre");
	T.AssertTrue(Plan.GatePoint.Y > Centre.Y, "the gate is toward the enemy, not behind the centre");

	FHOLAIEntrancePieces Pieces = HOLAIRamparts::EntrancePieces(Plan, Tile, Sub);
	T.AssertTrue(Pieces.Walls.Num() > 8, "wall pieces are laid (two segments of several cells)");
	TArray<FIntPoint> GateCells = HOLWallLine::GateCells(FIntPoint(HOLWallLine::CellOfCoordinate(Pieces.Gate.X, Pitch), HOLWallLine::CellOfCoordinate(Pieces.Gate.Y, Pitch)), true, Sub);
	T.AssertEquals(GateCells.Num(), Sub, "the gate covers one tile of sub-cells");
	int Left = 0;
	int Right = 0;
	int OnGate = 0;
	int OffRow = 0;
	double NearestLeft = 1000000.0;
	double NearestRight = 1000000.0;
	for (int Index = 0; Index < Pieces.Walls.Num(); Index++)
	{
		const FIntPoint Cell = FIntPoint(HOLWallLine::CellOfCoordinate(Pieces.Walls[Index].X, Pitch), HOLWallLine::CellOfCoordinate(Pieces.Walls[Index].Y, Pitch));
		for (int Under = 0; Under < GateCells.Num(); Under++)
		{
			if (GateCells[Under].X == Cell.X && GateCells[Under].Y == Cell.Y)
				OnGate++;
		}
		if (Math::Abs(Pieces.Walls[Index].Y - Pieces.Gate.Y) > Pitch)
			OffRow++;
		const double Offset = Pieces.Walls[Index].X - Pieces.Gate.X;
		if (Offset < 0.0)
		{
			Left++;
			NearestLeft = Math::Min(NearestLeft, -Offset);
		}
		else
		{
			Right++;
			NearestRight = Math::Min(NearestRight, Offset);
		}
	}
	T.AssertEquals(OnGate, 0, "no wall piece covers a gate cell");
	T.AssertEquals(OffRow, 0, "every wall piece stays on the row of the gate (the wall is across the axis)");
	T.AssertTrue(Left > 0 && Right > 0, "a wall segment on each side of the gate");
	T.AssertTrue(NearestLeft <= Tile * 0.5 + Pitch * 1.01 && NearestRight <= Tile * 0.5 + Pitch * 1.01, "each segment touches the gate (no hole next to it)");
}

// The enemy lies along +X: the wall runs along Y (the gate is not along X); no enemy centre or the setting at 0: no entrance.
void Test_AIEntranceTurnsWithTheAxisAndNeedsAnEnemy(FUnitTest& T)
{
	const double Tile = 400.0;
	const int Sub = 4;
	const FVector Centre = FVector(1000.0, 1000.0, 0.0);
	FHOLAIEntrancePlan Plan = HOLAIRamparts::PlanEntrance(EntranceSummary(Centre, Centre + FVector(30000.0, 2000.0, 0.0)), Tile, Sub);
	T.AssertTrue(Plan.bOk, "an entrance is planned toward an enemy centre along X");
	if (Plan.bOk)
	{
		T.AssertFalse(Plan.bAlongX, "the enemy lies along X: the wall runs along Y");
		T.AssertTrue(Plan.GatePoint.X > Centre.X, "the gate is toward the enemy");
		FHOLAIEntrancePieces Pieces = HOLAIRamparts::EntrancePieces(Plan, Tile, Sub);
		int OffColumn = 0;
		for (int Index = 0; Index < Pieces.Walls.Num(); Index++)
		{
			if (Math::Abs(Pieces.Walls[Index].X - Pieces.Gate.X) > Tile / double(Sub))
				OffColumn++;
		}
		T.AssertTrue(Pieces.Walls.Num() > 8, "wall pieces are laid along Y");
		T.AssertEquals(OffColumn, 0, "every wall piece stays on the column of the gate");
	}
	FHOLAISummary Blind;
	Blind.bHasCentre = true;
	Blind.CentreLocation = Centre;
	FHOLAIEntrancePlan None = HOLAIRamparts::PlanEntrance(Blind, Tile, Sub);
	T.AssertFalse(None.bOk, "no enemy centre known: no entrance");
}

// D696 / D1093: Normal and Hard bottleneck their entrance, Easy never; once only (an own wall piece near the gate counts, an enemy's or a far one does not); paid.
void Test_AIEntranceWantedFromNormalOnceAndPaid(FUnitTest& T)
{
	const double Tile = 400.0;
	const FVector Centre = FVector(1000.0, 1000.0, 0.0);
	FHOLAISummary Summary = EntranceSummary(Centre, Centre + FVector(0.0, 30000.0, 0.0));
	FHOLAIEntrancePlan Plan = HOLAIRamparts::PlanEntrance(Summary, Tile, 4);
	T.AssertTrue(Plan.bOk, "a plan to judge");
	if (!Plan.bOk)
		return;
	T.AssertFalse(HOLAIRamparts::WantsEntrance(0, 1, Plan, false, 1000, 100), "Easy builds no entrance");
	T.AssertTrue(HOLAIRamparts::WantsEntrance(1, 1, Plan, false, 1000, 100), "Normal builds one");
	T.AssertTrue(HOLAIRamparts::WantsEntrance(2, 1, Plan, false, 1000, 100), "Hard builds one");
	T.AssertFalse(HOLAIRamparts::WantsEntrance(4, 1, Plan, false, 1000, 100), "the tutorial's Initiation level builds none");
	T.AssertFalse(HOLAIRamparts::WantsEntrance(1, 1, Plan, true, 1000, 100), "once only");
	T.AssertFalse(HOLAIRamparts::WantsEntrance(1, 1, Plan, false, 199, 100), "not without the wood to pay it and the reserve");
	T.AssertFalse(HOLAIRamparts::WantsEntrance(1, 0, Plan, false, 1000, 100), "not in the opening (tier 0)");
	T.AssertTrue(HOLAIRamparts::WantsEntrance(1, 1, Plan, false, 200, 100), "the price and the reserve in stock is enough");
	T.AssertFalse(HOLAIRamparts::HasEntrance(0, Summary, Plan.GatePoint, Tile), "nothing laid yet");
	Summary.Buildings.Add(AirBuilding(1, n"Palisade", Plan.GatePoint, nullptr));
	Summary.Buildings.Add(AirBuilding(0, n"Palisade", Plan.GatePoint + FVector(0.0, 90000.0, 0.0), nullptr));
	T.AssertFalse(HOLAIRamparts::HasEntrance(0, Summary, Plan.GatePoint, Tile), "an enemy piece or a far piece of its own is not its entrance");
	Summary.Buildings.Add(AirBuilding(0, n"Palisade", Plan.GatePoint + FVector(600.0, 0.0, 0.0), nullptr));
	T.AssertTrue(HOLAIRamparts::HasEntrance(0, Summary, Plan.GatePoint, Tile), "an own wall piece near the gate is its entrance (finished or under way)");
}

// An assault near the wall: the Archer near it goes up, the Spearman (not a shooter) and the Archer far away stay on the ground.
void Test_AIMansRampartWhenAssaultNear(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "a test world is created");
	if (TestWorld == nullptr)
		return;
	UHOLUnitSubsystem Units = Cast<UHOLUnitSubsystem>(HOLTestWorld::GetWorldSubsystem(TestWorld, UHOLUnitSubsystem));
	const FVector WallPlace = FVector(2000.0, 2000.0, 0.0);
	AHOLBuilding Wall = HOLTestWorld::SpawnBuilding(TestWorld, n"StoneWall", 0, WallPlace, EHOLConstructionState::Finished);
	T.AssertTrue(Units != nullptr && Wall != nullptr, "the test world has its unit subsystem and a finished stone wall segment");
	if (Units == nullptr || Wall == nullptr)
	{
		HOLTestWorld::DestroyTestWorld(TestWorld);
		return;
	}
	int Archer = HOLTestWorld::AddBodylessUnit(TestWorld, n"Archer", 0);
	int Spearman = HOLTestWorld::AddBodylessUnit(TestWorld, n"Spearman", 0);
	int FarArcher = HOLTestWorld::AddBodylessUnit(TestWorld, n"Archer", 0);

	FHOLAISummary Summary;
	Summary.Buildings.Add(AirBuilding(0, n"StoneWall", WallPlace, Wall));
	Summary.Buildings.Add(AirBuilding(0, n"StoneTower", WallPlace + FVector(400.0, 0.0, 0.0), nullptr));
	Summary.Army.Add(AirUnit(Archer, 0, n"Archer", HOLGarrison::KindRangedInfantry, WallPlace + FVector(0.0, -500.0, 0.0)));
	Summary.Army.Add(AirUnit(Spearman, 0, n"Spearman", HOLGarrison::KindMeleeInfantry, WallPlace + FVector(0.0, -600.0, 0.0)));
	Summary.Army.Add(AirUnit(FarArcher, 0, n"Archer", HOLGarrison::KindRangedInfantry, WallPlace + FVector(0.0, -30000.0, 0.0)));
	Summary.Enemies.Add(AirUnit(900, 1, n"Spearman", HOLGarrison::KindMeleeInfantry, WallPlace + FVector(0.0, 1500.0, 0.0)));

	int Sent = HOLAIRamparts::Issue(0, Summary, Units);
	T.AssertEquals(Sent, 1, "one shooter is sent up");
	T.AssertTrue(Units.IsOnRampart(Archer), "the Archer near the threatened wall stands on the rampart");
	T.AssertFalse(Units.IsOnRampart(Spearman), "the Spearman is not a shooter: he stays on the ground");
	T.AssertFalse(Units.IsOnRampart(FarArcher), "the Archer far from the wall stays on the ground");
	TArray<int> Occupants;
	Wall.GetRampartOccupants(Occupants);
	T.AssertEquals(Occupants.Num(), 1, "the segment lists one occupant");
	if (Occupants.Num() == 1)
		T.AssertEquals(Occupants[0], Archer, "the occupant is the Archer");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// No assault near, no access tower: nobody goes up; and once the assault is gone the shooters come down.
void Test_AIRampartCalmNoTowerAndStandDown(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "a test world is created");
	if (TestWorld == nullptr)
		return;
	UHOLUnitSubsystem Units = Cast<UHOLUnitSubsystem>(HOLTestWorld::GetWorldSubsystem(TestWorld, UHOLUnitSubsystem));
	const FVector WallPlace = FVector(2000.0, 2000.0, 0.0);
	AHOLBuilding Wall = HOLTestWorld::SpawnBuilding(TestWorld, n"StoneWall", 0, WallPlace, EHOLConstructionState::Finished);
	if (Units == nullptr || Wall == nullptr)
	{
		T.AssertTrue(false, "the test world has its unit subsystem and a finished stone wall segment");
		HOLTestWorld::DestroyTestWorld(TestWorld);
		return;
	}
	int Archer = HOLTestWorld::AddBodylessUnit(TestWorld, n"Archer", 0);

	FHOLAISummary Summary;
	Summary.Buildings.Add(AirBuilding(0, n"StoneWall", WallPlace, Wall));
	Summary.Army.Add(AirUnit(Archer, 0, n"Archer", HOLGarrison::KindRangedInfantry, WallPlace + FVector(0.0, -500.0, 0.0)));
	Summary.Enemies.Add(AirUnit(900, 1, n"Spearman", HOLGarrison::KindMeleeInfantry, WallPlace + FVector(0.0, 1500.0, 0.0)));

	// An assault is near but the AI has no finished stone tower: nobody can climb (HOLRampart::MayClimb).
	T.AssertEquals(HOLAIRamparts::Issue(0, Summary, Units), 0, "no access tower: nobody is sent up");
	T.AssertFalse(Units.IsOnRampart(Archer), "without a tower the Archer stays on the ground");

	// With the tower but a far enemy: calm, nobody goes up.
	Summary.Buildings.Add(AirBuilding(0, n"StoneTower", WallPlace + FVector(400.0, 0.0, 0.0), nullptr));
	Summary.Enemies.Empty();
	Summary.Enemies.Add(AirUnit(900, 1, n"Spearman", HOLGarrison::KindMeleeInfantry, WallPlace + FVector(0.0, 40000.0, 0.0)));
	T.AssertEquals(HOLAIRamparts::Issue(0, Summary, Units), 0, "a far enemy: nobody is sent up");
	T.AssertFalse(Units.IsOnRampart(Archer), "calm: the Archer stays on the ground");

	// The Archer is up (an earlier assault); the enemy is far: he comes down.
	Units.SetOnRampart(Archer, Wall);
	T.AssertTrue(Units.IsOnRampart(Archer), "the Archer is up on the wall");
	HOLAIRamparts::Issue(0, Summary, Units);
	T.AssertFalse(Units.IsOnRampart(Archer), "the assault is gone: the Archer comes down");
	TArray<int> Occupants;
	Wall.GetRampartOccupants(Occupants);
	T.AssertEquals(Occupants.Num(), 0, "the segment lists nobody again");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// The siege aims at the wall segment that carries units, even farther away; with none carrying, at the nearest one.
void Test_AISiegeAimsAtGarrisonedRampart(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "a test world is created");
	if (TestWorld == nullptr)
		return;
	UHOLUnitSubsystem Units = Cast<UHOLUnitSubsystem>(HOLTestWorld::GetWorldSubsystem(TestWorld, UHOLUnitSubsystem));
	AHOLBuilding Near = HOLTestWorld::SpawnBuilding(TestWorld, n"StoneWall", 1, FVector(3000.0, 0.0, 0.0), EHOLConstructionState::Finished);
	AHOLBuilding Far = HOLTestWorld::SpawnBuilding(TestWorld, n"StoneWall", 1, FVector(9000.0, 0.0, 0.0), EHOLConstructionState::Finished);
	if (Units == nullptr || Near == nullptr || Far == nullptr)
	{
		T.AssertTrue(false, "the test world has its unit subsystem and two finished stone wall segments");
		HOLTestWorld::DestroyTestWorld(TestWorld);
		return;
	}
	TArray<AHOLBuilding> Segments;
	Segments.Add(Near);
	Segments.Add(Far);
	AHOLBuilding Empty = HOLAIRamparts::PickAttackTarget(Segments, FVector(0.0, 0.0, 0.0));
	T.AssertTrue(Empty == Near, "no segment carries units: the nearest one");

	int Archer = HOLTestWorld::AddBodylessUnit(TestWorld, n"Archer", 1);
	Units.SetOnRampart(Archer, Far);
	AHOLBuilding Aimed = HOLAIRamparts::PickAttackTarget(Segments, FVector(0.0, 0.0, 0.0));
	T.AssertTrue(Aimed == Far, "the segment that carries an Archer is aimed at first, though farther");

	TArray<AHOLBuilding> NoSegments;
	T.AssertTrue(HOLAIRamparts::PickAttackTarget(NoSegments, FVector(0.0, 0.0, 0.0)) == nullptr, "no segment: no target");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// prio:253 (3): the AI's Ram, near an enemy wall, is sent against it; the foot soldier, the enemy barracks and the wall out of reach are not part of the call.
void Test_AIEnginesAimAtTheEnemyWallInReach(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "a test world is created");
	if (TestWorld == nullptr)
		return;
	AHOLBuilding Near = HOLTestWorld::SpawnBuilding(TestWorld, n"StoneWall", 1, FVector(3000.0, 0.0, 0.0), EHOLConstructionState::Finished);
	AHOLBuilding Far = HOLTestWorld::SpawnBuilding(TestWorld, n"StoneWall", 1, FVector(60000.0, 0.0, 0.0), EHOLConstructionState::Finished);
	if (Near == nullptr || Far == nullptr)
	{
		T.AssertTrue(false, "the test world has two finished enemy stone wall segments");
		HOLTestWorld::DestroyTestWorld(TestWorld);
		return;
	}
	int Ram = HOLTestWorld::AddBodylessUnit(TestWorld, n"Ram", 0);
	int Spearman = HOLTestWorld::AddBodylessUnit(TestWorld, n"Spearman", 0);

	FHOLAISummary Summary;
	Summary.Army.Add(AirUnit(Ram, 0, n"Ram", HOLGarrison::KindSiege, FVector(0.0, 0.0, 0.0)));
	Summary.Army.Add(AirUnit(Spearman, 0, n"Spearman", HOLGarrison::KindMeleeInfantry, FVector(0.0, 100.0, 0.0)));
	Summary.EnemyBuildings.Add(AirBuilding(1, n"Barracks", FVector(500.0, 0.0, 0.0), nullptr));
	Summary.EnemyBuildings.Add(AirBuilding(1, n"StoneWall", FVector(3000.0, 0.0, 0.0), Near));
	Summary.EnemyBuildings.Add(AirBuilding(1, n"StoneWall", FVector(60000.0, 0.0, 0.0), Far));

	TArray<FHOLAISiegeCall> Plan = HOLAIRamparts::PlanSiege(0, Summary);
	T.AssertEquals(Plan.Num(), 1, "one siege call");
	if (Plan.Num() == 1)
	{
		int Target = Plan[0].TargetIndex;
		T.AssertEquals(Target, 1, "the call aims at the enemy wall in reach (not the barracks, not the far wall)");
		T.AssertEquals(Plan[0].UnitIds.Num(), 1, "one engine in the call");
		if (Plan[0].UnitIds.Num() == 1)
			T.AssertEquals(Plan[0].UnitIds[0], Ram, "the engine is the Ram, not the Spearman");
	}

	// Without an engine (the Ram is gone) nothing is aimed at.
	Summary.Army.RemoveAt(0);
	TArray<FHOLAISiegeCall> NoEngine = HOLAIRamparts::PlanSiege(0, Summary);
	T.AssertEquals(NoEngine.Num(), 0, "no engine: no siege call");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// prio:253 (3): among the enemy walls and gates in reach, the wall that carries units comes first (HOLRampart::PickSiegeTarget); a gate alone is aimed at too.
void Test_AIEnginesPreferTheCarryingWallThenTheGate(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "a test world is created");
	if (TestWorld == nullptr)
		return;
	UHOLUnitSubsystem Units = Cast<UHOLUnitSubsystem>(HOLTestWorld::GetWorldSubsystem(TestWorld, UHOLUnitSubsystem));
	AHOLBuilding Manned = HOLTestWorld::SpawnBuilding(TestWorld, n"StoneWall", 1, FVector(7000.0, 0.0, 0.0), EHOLConstructionState::Finished);
	if (Units == nullptr || Manned == nullptr)
	{
		T.AssertTrue(false, "the test world has its unit subsystem and a finished enemy stone wall segment");
		HOLTestWorld::DestroyTestWorld(TestWorld);
		return;
	}
	int EnemyArcher = HOLTestWorld::AddBodylessUnit(TestWorld, n"Archer", 1);
	Units.SetOnRampart(EnemyArcher, Manned);
	int Ram = HOLTestWorld::AddBodylessUnit(TestWorld, n"Ram", 0);

	FHOLAISummary Summary;
	Summary.Army.Add(AirUnit(Ram, 0, n"Ram", HOLGarrison::KindSiege, FVector(0.0, 0.0, 0.0)));
	Summary.EnemyBuildings.Add(AirBuilding(1, n"PalisadeGate", FVector(2000.0, 0.0, 0.0), nullptr));
	Summary.EnemyBuildings.Add(AirBuilding(1, n"StoneWall", FVector(7000.0, 0.0, 0.0), Manned));

	TArray<FHOLAISiegeCall> Carrying = HOLAIRamparts::PlanSiege(0, Summary);
	T.AssertEquals(Carrying.Num(), 1, "one siege call");
	if (Carrying.Num() == 1)
	{
		int Target = Carrying[0].TargetIndex;
		T.AssertEquals(Target, 1, "the wall that carries an Archer is aimed at first, though the gate is nearer");
	}

	// Only the gate left: the gate is the target.
	Summary.EnemyBuildings.RemoveAt(1);
	TArray<FHOLAISiegeCall> GateOnly = HOLAIRamparts::PlanSiege(0, Summary);
	T.AssertEquals(GateOnly.Num(), 1, "one siege call against the gate");
	if (GateOnly.Num() == 1)
	{
		int GateTarget = GateOnly[0].TargetIndex;
		T.AssertEquals(GateTarget, 0, "the enemy gate is aimed at");
	}
	HOLTestWorld::DestroyTestWorld(TestWorld);
}
