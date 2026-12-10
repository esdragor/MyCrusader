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

// The window rule: protected from the cast until DurationMs later, only at the covered centres.
void Test_BlessedRampartProtectionWindow(FUnitTest& T)
{
	HOLBlessedRampart::ClearProtection();
	TArray<FVector> Centres;
	Centres.Add(FVector(2000.0, 2000.0, 0.0));
	Centres.Add(FVector(2150.0, 2000.0, 0.0));
	HOLBlessedRampart::Protect(Centres, 1000);
	T.AssertTrue(HOLBlessedRampart::IsProtectedAt(FVector(2000.0, 2000.0, 0.0), 1000), "the first covered segment is protected at the cast");
	T.AssertTrue(HOLBlessedRampart::IsProtectedAt(FVector(2150.0, 2000.0, 0.0), 1000 + HOLBlessedRampart::DurationMs() - 1), "the second one until the last millisecond");
	T.AssertFalse(HOLBlessedRampart::IsProtectedAt(FVector(2150.0, 2000.0, 0.0), 1000 + HOLBlessedRampart::DurationMs()), "and no longer once DurationMs has run");
	T.AssertFalse(HOLBlessedRampart::IsProtectedAt(FVector(2300.0, 2000.0, 0.0), 1000), "a segment that was not covered is not protected");
	HOLBlessedRampart::ClearProtection();
	T.AssertFalse(HOLBlessedRampart::IsProtectedAt(FVector(2000.0, 2000.0, 0.0), 1000), "cleared: nothing is protected");
}

// The effect: the real DamageBuilding deals nothing to a protected segment and still hurts the one next to the stretch.
void Test_BlessedRampartWallTakesNoDamage(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "test world ready");
	if (TestWorld == nullptr)
		return;
	HOLBlessedRampart::ClearProtection();
	AHOLBuilding Covered = RampartPiece(TestWorld, FVector(2000.0, 2000.0, 0.0));
	AHOLBuilding Bare = RampartPiece(TestWorld, FVector(4000.0, 2000.0, 0.0));
	T.AssertTrue(Covered != nullptr && Bare != nullptr, "both wall pieces spawned");
	if (Covered != nullptr && Bare != nullptr)
	{
		const int Full = HOLTestWorld::GetBuildingHealth(Covered);
		T.AssertTrue(Full > 1, "a finished wall piece has health");
		TArray<FVector> Centres;
		Centres.Add(Covered.GetActorLocation());
		HOLBlessedRampart::Protect(Centres, 0);
		const int Dealt = HOLTestWorld::DamageBuildingByAttack(Covered, 50, false);
		T.AssertEquals(0, Dealt, "a protected segment takes no damage");
		T.AssertEquals(Full, HOLTestWorld::GetBuildingHealth(Covered), "its health is untouched");
		const int BareDealt = HOLTestWorld::DamageBuildingByAttack(Bare, 50, false);
		T.AssertTrue(BareDealt > 0, "a segment outside the stretch is hurt as before");
		T.AssertEquals(Full - BareDealt, HOLTestWorld::GetBuildingHealth(Bare), "its health fell by what was dealt");
	}
	HOLBlessedRampart::ClearProtection();
	HOLTestWorld::DestroyTestWorld(TestWorld);
}
