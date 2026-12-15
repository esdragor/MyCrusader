// GLORFINDEL-1329 (FORTIFICATIONS prio:251 / prio:249, plan Docs\Rapports\GLORFINDEL-1304.md points 1, 2, 3 and 6): the C++ half of the rampart rule.
// The rule stays the script's (HOLRampartRules.as); the C++ only keeps the per-unit state (FHOLOnRampartTag, UHOLUnitSubsystem::SetOnRampart / IsOnRampart,
// the segment's RampartOccupants) and applies the height percent to a blow (HOLCombat::GetDamage). No navigation here (plan point 5 is not in this lot).

// A unit put on a stone wall segment is flagged, listed in the segment's occupants, and unflagged when it comes down.
void Test_RampartUnitOnWallIsFlagged(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "a test world is created");
	if (TestWorld == nullptr)
		return;
	UHOLUnitSubsystem Units = Cast<UHOLUnitSubsystem>(HOLTestWorld::GetWorldSubsystem(TestWorld, UHOLUnitSubsystem));
	AHOLBuilding Wall = HOLTestWorld::SpawnBuilding(TestWorld, n"StoneWall", 0, FVector(2000.0, 2000.0, 0.0), EHOLConstructionState::Finished);
	T.AssertTrue(Units != nullptr && Wall != nullptr, "the test world has its unit subsystem and a finished stone wall segment");
	if (Units == nullptr || Wall == nullptr)
	{
		HOLTestWorld::DestroyTestWorld(TestWorld);
		return;
	}
	int UnitId = HOLTestWorld::AddBodylessUnit(TestWorld, n"Archer", 0);
	T.AssertTrue(UnitId > 0, "a unit is registered");
	T.AssertFalse(Units.IsOnRampart(UnitId), "on the ground: not on the rampart");

	bool bSet = Units.SetOnRampart(UnitId, Wall);
	T.AssertTrue(bSet, "the unit is put on the wall segment");
	T.AssertTrue(Units.IsOnRampart(UnitId), "it is now on the rampart");
	TArray<int> Occupants;
	Wall.GetRampartOccupants(Occupants);
	T.AssertEquals(1, Occupants.Num(), "the segment lists one occupant");
	if (Occupants.Num() == 1)
		T.AssertEquals(UnitId, Occupants[0], "the occupant is the unit");

	Units.SetOnRampart(UnitId, nullptr);
	T.AssertFalse(Units.IsOnRampart(UnitId), "back on the ground: not on the rampart any more");
	TArray<int> After;
	Wall.GetRampartOccupants(After);
	T.AssertEquals(0, After.Num(), "the segment lists nobody");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// A shooter on the wall walk hits harder: the damage of a blow with the height percent the script rule gives is the rule's HeightDamage of the plain blow.
void Test_RampartShooterOnWallHitsHarder(FUnitTest& T)
{
	int Percent = int(HOLRampart::HeightDamage(100.0, HOLGarrison::KindRangedInfantry, true, false) + 0.5) - 100;
	T.AssertTrue(Percent > 0, "the rule gives a shooter on the wall a positive height percent");
	float Plain = HOLTestWorld::GetShotDamage(100, 0);
	float OnWall = HOLTestWorld::GetShotDamage(100, Percent);
	double Expected = HOLRampart::HeightDamage(Plain, HOLGarrison::KindRangedInfantry, true, false);
	T.AssertTrue(OnWall > Plain, "the blow of a shooter on the wall is stronger than on the ground");
	T.AssertTrue(Math::Abs(OnWall - Expected) < 0.01, "and it is the rule's HeightDamage of the plain blow");
	// A soldier who is not a shooter gets no percent from the rule, so the blow is the plain one.
	int MeleePercent = int(HOLRampart::HeightDamage(100.0, HOLGarrison::KindMeleeInfantry, true, false) + 0.5) - 100;
	T.AssertEquals(0, MeleePercent, "a melee soldier on the wall has no height bonus");
}

// ELROND-1320 (prio:249, D23 / D693): a shooter on the wall walk reaches farther. The percent comes from the script rule (HOLRampart::HeightRange on a base of
// 100), the C++ combat lengthens a SHOOTER's AttackRange by it (HOLCombat::GetHeightRange, the value the fire gate and the target search read); a melee reach is left alone.
void Test_RampartShooterOnWallReachesFarther(FUnitTest& T)
{
	int Percent = int(HOLRampart::HeightRange(100.0, HOLGarrison::KindRangedInfantry, true, false) + 0.5) - 100;
	T.AssertTrue(Percent > 0, "the rule gives a shooter on the wall a positive reach percent");
	float Plain = HOLTestWorld::GetShotRange(1000.0, 0);
	float OnWall = HOLTestWorld::GetShotRange(1000.0, Percent);
	double Expected = HOLRampart::HeightRange(Plain, HOLGarrison::KindRangedInfantry, true, false);
	T.AssertTrue(OnWall > Plain, "the reach of a shooter on the wall is longer than on the ground");
	T.AssertTrue(Math::Abs(OnWall - Expected) < 0.01, "and it is the rule's HeightRange of the plain reach");
	// A melee soldier (reach under the shooters' threshold) keeps its reach whatever the percent.
	float Melee = HOLTestWorld::GetShotRange(150.0, Percent);
	T.AssertTrue(Math::Abs(Melee - 150.0) < 0.01, "a melee reach is not lengthened");
}
