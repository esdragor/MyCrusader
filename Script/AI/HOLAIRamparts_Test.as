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
