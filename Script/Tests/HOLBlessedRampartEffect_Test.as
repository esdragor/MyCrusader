// FARAMIR-0918: the EFFECT of the Dawn's Blessed Rampart (D1009, Docs/GDD/Factions/OrdreDeLAube.md): a wall segment covered by the cast takes no damage
// for HOLBlessedRampart::DurationMs, through the real chain (UHOLConstructionSubsystem::DamageBuilding, which asks the script board whether the segment is
// protected). The damage dealt is read back from the test world, never recopied. Red first: Protect is a stub, and DamageBuilding has no hook yet.

// A finished wall piece of seat 0 at Location, full health.
AHOLBuilding RampartPiece(UHOLTestWorldHandle TestWorld, FVector Location)
{
	AHOLBuilding Piece = HOLTestWorld::SpawnBuilding(TestWorld, n"StoneWall", 0, Location, EHOLConstructionState::Finished);
	HOLTestWorld::SetBuildingConstructionWork(Piece, HOLTestWorld::GetBuildingTotalWork(Piece));
	return Piece;
}

// The world's board (its script subclass) of a test world: the Rampart windows live there, never in a global (the compiler refuses mutable globals).
UHOLConstructionBoardScript RampartBoard(UHOLTestWorldHandle TestWorld)
{
	return Cast<UHOLConstructionBoardScript>(HOLTestWorld::GetWorldSubsystem(TestWorld, UHOLConstructionBoardScript));
}
// The window rule: protected from the cast until DurationMs later, only at the covered centres.
void Test_BlessedRampartProtectionWindow(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	UHOLConstructionBoardScript Board = RampartBoard(TestWorld);
	T.AssertTrue(Board != nullptr, "the test world has the script construction board");
	if (Board == nullptr)
		return;
	HOLBlessedRampart::ClearProtection(Board);
	TArray<FVector> Centres;
	Centres.Add(FVector(2000.0, 2000.0, 0.0));
	Centres.Add(FVector(2150.0, 2000.0, 0.0));
	HOLBlessedRampart::Protect(Board, Centres, 1000);
	T.AssertTrue(HOLBlessedRampart::IsProtectedAt(Board, FVector(2000.0, 2000.0, 0.0), 1000), "the first covered segment is protected at the cast");
	T.AssertTrue(HOLBlessedRampart::IsProtectedAt(Board, FVector(2150.0, 2000.0, 0.0), 1000 + HOLBlessedRampart::DurationMs() - 1), "the second one until the last millisecond");
	T.AssertFalse(HOLBlessedRampart::IsProtectedAt(Board, FVector(2150.0, 2000.0, 0.0), 1000 + HOLBlessedRampart::DurationMs()), "and no longer once DurationMs has run");
	T.AssertFalse(HOLBlessedRampart::IsProtectedAt(Board, FVector(2300.0, 2000.0, 0.0), 1000), "a segment that was not covered is not protected");
	HOLBlessedRampart::ClearProtection(Board);
	T.AssertFalse(HOLBlessedRampart::IsProtectedAt(Board, FVector(2000.0, 2000.0, 0.0), 1000), "cleared: nothing is protected");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// The effect: the real DamageBuilding deals nothing to a protected segment and still hurts the one next to the stretch.
void Test_BlessedRampartWallTakesNoDamage(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	UHOLConstructionBoardScript Board = RampartBoard(TestWorld);
	T.AssertTrue(TestWorld != nullptr, "test world ready");
	if (TestWorld == nullptr)
		return;
	HOLBlessedRampart::ClearProtection(Board);
	AHOLBuilding Covered = RampartPiece(TestWorld, FVector(2000.0, 2000.0, 0.0));
	AHOLBuilding Bare = RampartPiece(TestWorld, FVector(4000.0, 2000.0, 0.0));
	T.AssertTrue(Covered != nullptr && Bare != nullptr, "both wall pieces spawned");
	if (Covered != nullptr && Bare != nullptr)
	{
		const int Full = HOLTestWorld::GetBuildingHealth(Covered);
		T.AssertTrue(Full > 1, "a finished wall piece has health");
		TArray<FVector> Centres;
		Centres.Add(Covered.GetActorLocation());
		HOLBlessedRampart::Protect(Board, Centres, 0);
		const int Dealt = HOLTestWorld::DamageBuildingByAttack(Covered, 50, false);
		T.AssertEquals(0, Dealt, "a protected segment takes no damage");
		T.AssertEquals(Full, HOLTestWorld::GetBuildingHealth(Covered), "its health is untouched");
		const int BareDealt = HOLTestWorld::DamageBuildingByAttack(Bare, 50, false);
		T.AssertTrue(BareDealt > 0, "a segment outside the stretch is hurt as before");
		T.AssertEquals(Full - BareDealt, HOLTestWorld::GetBuildingHealth(Bare), "its health fell by what was dealt");
	}
	HOLBlessedRampart::ClearProtection(Board);
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// FARAMIR-0943: the CAST through the world's real enumeration (HOLBlessedRampart::CastAt reads the seat's walls from the test world): the seat's walls within the
// stretch around the click are covered and take no damage; an enemy wall beside them, and the seat's own wall farther than the stretch, are hurt as before.
void Test_BlessedRampartCastCoversOwnWallsOnly(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	UHOLConstructionBoardScript Board = RampartBoard(TestWorld);
	T.AssertTrue(TestWorld != nullptr, "test world ready");
	if (TestWorld == nullptr)
		return;
	HOLBlessedRampart::ClearProtection(Board);
	AHOLBuilding OwnA = RampartPiece(TestWorld, FVector(2000.0, 2000.0, 0.0));
	AHOLBuilding OwnB = RampartPiece(TestWorld, FVector(2150.0, 2000.0, 0.0));
	AHOLBuilding OwnFar = RampartPiece(TestWorld, FVector(5000.0, 2000.0, 0.0));
	AHOLBuilding Enemy = HOLTestWorld::SpawnBuilding(TestWorld, n"StoneWall", 1, FVector(2000.0, 2300.0, 0.0), EHOLConstructionState::Finished);
	HOLTestWorld::SetBuildingConstructionWork(Enemy, HOLTestWorld::GetBuildingTotalWork(Enemy));
	T.AssertTrue(OwnA != nullptr && OwnB != nullptr && OwnFar != nullptr && Enemy != nullptr, "the four wall pieces spawned");
	TArray<FVector> Walls;
	Walls.Add(FVector(2000.0, 2000.0, 0.0));
	Walls.Add(FVector(2150.0, 2000.0, 0.0));
	Walls.Add(FVector(5000.0, 2000.0, 0.0));
	if (OwnA != nullptr && OwnB != nullptr && OwnFar != nullptr && Enemy != nullptr)
	{
		T.AssertEquals(0, HOLBlessedRampart::CastOver(Board, Walls, FVector(9000.0, 9000.0, 0.0), 0), "a click far from every wall covers nothing");
		const int Covered = HOLBlessedRampart::CastOver(Board, Walls, FVector(2000.0, 2000.0, 0.0), 0);
		T.AssertEquals(2, Covered, "the two own pieces of the stretch are covered, not the enemy's, not the far one");
		T.AssertEquals(0, HOLTestWorld::DamageBuildingByAttack(OwnA, 50, false), "a covered own piece takes no damage");
		T.AssertEquals(0, HOLTestWorld::DamageBuildingByAttack(OwnB, 50, false), "the second one too");
		T.AssertTrue(HOLTestWorld::DamageBuildingByAttack(Enemy, 50, false) > 0, "the enemy wall beside the stretch is hurt");
		T.AssertTrue(HOLTestWorld::DamageBuildingByAttack(OwnFar, 50, false) > 0, "the own wall beyond the stretch is hurt");
	}
	HOLBlessedRampart::ClearProtection(Board);
	HOLTestWorld::DestroyTestWorld(TestWorld);
}