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

// FARAMIR-1007: the READ of the seat's walls (WallCentresOf) and the whole cast (CastAt) in a TEST world, through the real enumeration
// (HOLConstructionRead::GetStandingBuildingCells, which takes its world from the script's world context: the scope gives it the test world).
// Only the seat's FINISHED wall pieces count: an enemy wall and an unfinished own wall are not read.
void Test_BlessedRampartWallCentresOfReadsTheTestWorld(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "test world ready");
	if (TestWorld == nullptr)
		return;
	FAngelscriptGameThreadScopeWorldContext Scope(HOLTestWorld::GetWorldObject(TestWorld));
	UHOLConstructionBoardScript Board = RampartBoard(TestWorld);
	T.AssertTrue(Board != nullptr, "the test world has the script construction board");
	HOLBlessedRampart::ClearProtection(Board);
	AHOLBuilding OwnA = RampartPiece(TestWorld, FVector(2000.0, 2000.0, 0.0));
	AHOLBuilding OwnB = RampartPiece(TestWorld, FVector(2150.0, 2000.0, 0.0));
	AHOLBuilding Unfinished = HOLTestWorld::SpawnBuilding(TestWorld, n"StoneWall", 0, FVector(2300.0, 2000.0, 0.0), EHOLConstructionState::UnderConstruction);
	AHOLBuilding Enemy = HOLTestWorld::SpawnBuilding(TestWorld, n"StoneWall", 1, FVector(2000.0, 2300.0, 0.0), EHOLConstructionState::Finished);
	T.AssertTrue(OwnA != nullptr && OwnB != nullptr && Unfinished != nullptr && Enemy != nullptr, "the four wall pieces spawned");
	if (OwnA != nullptr && OwnB != nullptr && Unfinished != nullptr && Enemy != nullptr)
	{
		HOLTestWorld::SetBuildingConstructionWork(Enemy, HOLTestWorld::GetBuildingTotalWork(Enemy));
		const TArray<FVector> Read = HOLBlessedRampart::WallCentresOf(0);
		T.AssertEquals(2, Read.Num(), "seat 0 reads its two finished wall pieces, not the unfinished one, not the enemy's");
		T.AssertEquals(1, HOLBlessedRampart::WallCentresOf(1).Num(), "seat 1 reads its own wall piece only");
		const int Full = HOLTestWorld::GetBuildingHealth(OwnA);
		const int Covered = HOLBlessedRampart::CastAt(0, FVector(2000.0, 2000.0, 0.0), 0);
		T.AssertEquals(2, Covered, "the cast in the test world covers the two own pieces of the stretch");
		T.AssertEquals(0, HOLTestWorld::DamageBuildingByAttack(OwnA, 50, false), "a covered own piece takes no damage");
		T.AssertEquals(Full, HOLTestWorld::GetBuildingHealth(OwnA), "its health is untouched");
		T.AssertTrue(HOLTestWorld::DamageBuildingByAttack(Enemy, 50, false) > 0, "the enemy wall beside the stretch is hurt");
		T.AssertEquals(0, HOLBlessedRampart::CastAt(0, FVector(9000.0, 9000.0, 0.0), 0), "a click far from every wall covers nothing");
	}
	HOLBlessedRampart::ClearProtection(Board);
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// FARAMIR-1007: the windows live on the world's board, so a match starts clean by construction: a fresh world's board protects nothing,
// whatever an earlier world's board held (no hook is needed at the start of a match).
void Test_BlessedRampartFreshWorldStartsClean(FUnitTest& T)
{
	UHOLTestWorldHandle First = HOLTestWorld::CreateTestWorld();
	UHOLConstructionBoardScript FirstBoard = RampartBoard(First);
	T.AssertTrue(FirstBoard != nullptr, "first world has its board");
	if (FirstBoard != nullptr)
	{
		TArray<FVector> Centres;
		Centres.Add(FVector(2000.0, 2000.0, 0.0));
		HOLBlessedRampart::Protect(FirstBoard, Centres, 0);
		T.AssertTrue(HOLBlessedRampart::IsProtectedAt(FirstBoard, FVector(2000.0, 2000.0, 0.0), 0), "the first world protects the centre");
	}
	HOLTestWorld::DestroyTestWorld(First);
	UHOLTestWorldHandle Second = HOLTestWorld::CreateTestWorld();
	UHOLConstructionBoardScript SecondBoard = RampartBoard(Second);
	T.AssertTrue(SecondBoard != nullptr, "second world has its board");
	if (SecondBoard != nullptr)
	{
		T.AssertFalse(HOLBlessedRampart::IsProtectedAt(SecondBoard, FVector(2000.0, 2000.0, 0.0), 0), "a new world starts with no protected wall");
		T.AssertEquals(0, SecondBoard.RampartCentres.Num(), "and no window");
	}
	HOLTestWorld::DestroyTestWorld(Second);
}

// FARAMIR-1700: what the cast reports, so a scenario SEES the effect: the number of protected segments, counted from the real windows of the board
// (never the number the cast was asked for), while the real DamageBuilding deals nothing to them. A second cast on a covered centre renews it, it does not add one.
// The count falls to 0 the millisecond the windows end, and a segment outside the stretch is never counted.
void Test_BlessedRampartCountsTheProtectedSegments(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	UHOLConstructionBoardScript Board = RampartBoard(TestWorld);
	T.AssertTrue(Board != nullptr, "the test world has the script construction board");
	if (Board == nullptr)
		return;
	HOLBlessedRampart::ClearProtection(Board);
	AHOLBuilding Wall = RampartPiece(TestWorld, FVector(2000.0, 2000.0, 0.0));
	AHOLBuilding Next = RampartPiece(TestWorld, FVector(2150.0, 2000.0, 0.0));
	AHOLBuilding Far = RampartPiece(TestWorld, FVector(5000.0, 2000.0, 0.0));
	T.AssertTrue(Wall != nullptr && Next != nullptr && Far != nullptr, "the three wall pieces spawned");
	if (Wall != nullptr && Next != nullptr && Far != nullptr)
	{
		TArray<FVector> Walls;
		Walls.Add(Wall.GetActorLocation());
		Walls.Add(Next.GetActorLocation());
		Walls.Add(Far.GetActorLocation());
		T.AssertEquals(0, HOLBlessedRampart::ProtectedCount(Board, 1000), "nothing is protected before the cast");
		const int Asked = HOLBlessedRampart::CastOver(Board, Walls, FVector(2000.0, 2000.0, 0.0), 1000);
		T.AssertEquals(2, Asked, "the cast covers the two pieces of the stretch, not the far one");
		T.AssertEquals(Asked, HOLBlessedRampart::ProtectedCount(Board, 1000), "the count read from the windows is the number the cast covered");
		T.AssertEquals(0, HOLTestWorld::DamageBuildingByAttack(Wall, 50, false), "and the real damage chain deals nothing to them");
		HOLBlessedRampart::CastOver(Board, Walls, FVector(2000.0, 2000.0, 0.0), 3000);
		T.AssertEquals(2, HOLBlessedRampart::ProtectedCount(Board, 3000), "a second cast renews the two windows, it does not add two");
		T.AssertEquals(2, HOLBlessedRampart::ProtectedCount(Board, 3000 + HOLBlessedRampart::DurationMs() - 1), "still two until the last millisecond of the renewed window");
		T.AssertEquals(0, HOLBlessedRampart::ProtectedCount(Board, 3000 + HOLBlessedRampart::DurationMs()), "none once the windows have ended");
		T.AssertTrue(HOLTestWorld::GetBuildingHealth(Far) > 1, "the far piece was never counted nor touched");
	}
	HOLBlessedRampart::ClearProtection(Board);
	HOLTestWorld::DestroyTestWorld(TestWorld);
}