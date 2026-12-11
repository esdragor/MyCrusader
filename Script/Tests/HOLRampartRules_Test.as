// Rampart rule (F12, HOLRampartRules.as; D24, D694 (3), D1002, D371, D374). Slot 0 owns the wall and its towers, slot 1 is an ally of slot 0,
// slot 2 an enemy. Values (fall damage 25 % of the maximum health) are provisional settings, not decided: the tests read them from the rule.

// Only the stone wall is walkable (D24: the wooden wall is not); a unit gets up by a stone tower, a reinforced tower or a stone gate, not a watch tower.
void Test_RampartWalkableWallAndAccessPoints(FUnitTest& T)
{
	T.AssertTrue(HOLRampart::IsWalkableWall(n"StoneWall"), "the stone wall has a wall walk");
	T.AssertFalse(HOLRampart::IsWalkableWall(n"Palisade"), "the palisade has none");
	T.AssertFalse(HOLRampart::IsWalkableWall(n"WoodWall"), "no wooden wall has one");
	T.AssertTrue(HOLRampart::IsAccessPoint(n"StoneTower"), "a stone tower is an access point");
	T.AssertTrue(HOLRampart::IsAccessPoint(n"ReinforcedTower"), "a reinforced tower is an access point");
	T.AssertFalse(HOLRampart::IsAccessPoint(n"TowerWood"), "a watch tower is not (it is the AoE4 tower, D694 (2))");
	T.AssertFalse(HOLRampart::IsAccessPoint(n"House"), "a house is not");
}

// The access points are named like the ROWS of the building type table (StoneTower, ReinforcedTower), not like a plan of names: each is a real row.
void Test_RampartAccessPointsAreTableRows(FUnitTest& T)
{
	FHOLBuildingTypeRow Stone;
	FHOLBuildingTypeRow Reinforced;
	T.AssertTrue(HOLBuildingType::FindRow(n"StoneTower", Stone) && HOLRampart::IsAccessPoint(n"StoneTower"), "the stone tower row is an access point");
	T.AssertTrue(HOLBuildingType::FindRow(n"ReinforcedTower", Reinforced) && HOLRampart::IsAccessPoint(n"ReinforcedTower"), "the reinforced tower row is an access point");
}

// Foot soldiers and shooters climb, the hero too (D1002), never cavalry nor siege (D694 (3)).
void Test_RampartOnlyFootKindsClimb(FUnitTest& T)
{
	T.AssertTrue(HOLRampart::MayClimb(HOLGarrison::KindMeleeInfantry, 0, 0, false, n"StoneTower", true), "a melee soldier climbs by his own stone tower");
	T.AssertTrue(HOLRampart::MayClimb(HOLGarrison::KindRangedInfantry, 0, 0, false, n"StoneTower", true), "a shooter climbs");
	T.AssertTrue(HOLRampart::MayClimb(HOLGarrison::KindHero, 0, 0, false, n"ReinforcedTower", true), "a hero climbs (D1002)");
	T.AssertFalse(HOLRampart::MayClimb(HOLGarrison::KindCavalry, 0, 0, false, n"StoneTower", true), "cavalry does not climb");
	T.AssertFalse(HOLRampart::MayClimb(HOLGarrison::KindSiege, 0, 0, false, n"StoneTower", true), "siege does not climb");
	T.AssertFalse(HOLRampart::MayClimb(HOLGarrison::KindRangedInfantry, 0, 0, false, n"TowerWood", true), "nobody climbs by a watch tower");
}

// An enemy does not climb unless he holds the tower (slot of the access point = his); an ally does while allied (D371) and is stuck after the rupture (D374);
// nobody climbs by an access point still being built.
void Test_RampartAccessBelongsToOwnerAndAlly(FUnitTest& T)
{
	T.AssertFalse(HOLRampart::MayClimb(HOLGarrison::KindMeleeInfantry, 2, 0, false, n"StoneTower", true), "an enemy does not climb my rampart");
	T.AssertTrue(HOLRampart::MayClimb(HOLGarrison::KindMeleeInfantry, 2, 2, false, n"StoneTower", true), "an enemy who took the tower (it is his now) climbs");
	T.AssertTrue(HOLRampart::MayClimb(HOLGarrison::KindMeleeInfantry, 1, 0, true, n"StoneTower", true), "an ally climbs my rampart");
	T.AssertFalse(HOLRampart::MayClimb(HOLGarrison::KindMeleeInfantry, 1, 0, false, n"StoneTower", true), "the same ally after the rupture does not");
	T.AssertFalse(HOLRampart::MayClimb(HOLGarrison::KindMeleeInfantry, 0, 0, false, n"StoneTower", false), "an unfinished tower gives no access");

	T.AssertTrue(HOLRampart::MayDescend(0, 0, false), "the owner comes down by his tower");
	T.AssertTrue(HOLRampart::MayDescend(1, 0, true), "an ally comes down while allied");
	T.AssertFalse(HOLRampart::MayDescend(1, 0, false), "after the rupture the ally stays stuck on the rampart (D374)");
	T.AssertFalse(HOLRampart::MayDescend(2, 0, false), "an enemy cannot use my tower to come down");
}

// A fall costs the provisional share of the maximum health (25 %); it can kill a wounded unit.
void Test_RampartFallDamage(FUnitTest& T)
{
	int Damage = HOLRampart::FallDamage(100);
	T.AssertEquals(25, Damage, "a fall costs a quarter of 100 maximum health");
	int Healthy = HOLRampart::HealthAfterFall(80, 100);
	T.AssertEquals(55, Healthy, "80 health falls to 55");
	int Dead = HOLRampart::HealthAfterFall(20, 100);
	T.AssertEquals(0, Dead, "20 health does not survive a 25 fall: 0, never below");
	int Tiny = HOLRampart::FallDamage(2);
	T.AssertTrue(Tiny >= 1, "a fall always costs at least 1");
}

// The units standing on the destroyed segment fall, the ones farther along the wall do not.
void Test_RampartSegmentDownDropsItsOccupants(FUnitTest& T)
{
	TArray<FVector> Positions;
	Positions.Add(FVector(50, 0, 300));
	Positions.Add(FVector(-190, 20, 300));
	Positions.Add(FVector(500, 0, 300));
	TArray<int> Falling = HOLRampart::FallingUnits(Positions, FVector(0, 0, 0), 200);
	T.AssertEquals(2, Falling.Num(), "two of the three units are on the segment's span");
	T.AssertTrue(Falling.Contains(0) && Falling.Contains(1), "the two units on the walk fall");
	T.AssertFalse(Falling.Contains(2), "the unit 500 cm along the wall stays");
}

// A segment that carries units is aimed first, even if a bare one is nearer; among carrying segments the nearest; with none carrying, the nearest.
void Test_RampartSiegeAimsAtOccupiedSegmentFirst(FUnitTest& T)
{
	TArray<int> Occupants;
	TArray<double> Distances;
	Occupants.Add(0); Distances.Add(100);
	Occupants.Add(2); Distances.Add(500);
	Occupants.Add(0); Distances.Add(50);
	int First = HOLRampart::PickSiegeTarget(Occupants, Distances);
	T.AssertEquals(1, First, "the far segment with two occupants beats the near bare ones");

	TArray<int> Both;
	TArray<double> Far;
	Both.Add(1); Far.Add(300);
	Both.Add(1); Far.Add(100);
	int Nearest = HOLRampart::PickSiegeTarget(Both, Far);
	T.AssertEquals(1, Nearest, "among two occupied segments the nearest");

	TArray<int> Bare;
	TArray<double> Spread;
	Bare.Add(0); Spread.Add(400);
	Bare.Add(0); Spread.Add(90);
	int Plain = HOLRampart::PickSiegeTarget(Bare, Spread);
	T.AssertEquals(1, Plain, "with nobody on a wall the nearest segment");

	TArray<int> None;
	TArray<double> NoDistances;
	int Nothing = HOLRampart::PickSiegeTarget(None, NoDistances);
	T.AssertEquals(-1, Nothing, "no segment, no target");
}

// Height bonus (prio:249, D23, D693): a shooter on the wall walk or garrisoned in a tower deals +20 % damage and reaches +10 % farther (provisional
// settings); the same shooter on the ground, and a melee soldier on the wall, get nothing. Tests read the effect from the rule on a base of 100.
void Test_RampartHeightBonusForShootersOnly(FUnitTest& T)
{
	double OnWall = HOLRampart::HeightDamage(100, HOLGarrison::KindRangedInfantry, true, false);
	T.AssertTrue(Math::Abs(OnWall - 120) < 0.001, "a shooter on the wall walk deals 120 for a base of 100");
	double InTower = HOLRampart::HeightDamage(100, HOLGarrison::KindRangedInfantry, false, true);
	T.AssertTrue(Math::Abs(InTower - 120) < 0.001, "a shooter garrisoned in a tower deals 120 too");
	double OnGround = HOLRampart::HeightDamage(100, HOLGarrison::KindRangedInfantry, false, false);
	T.AssertTrue(Math::Abs(OnGround - 100) < 0.001, "on the ground: the base damage");
	double Melee = HOLRampart::HeightDamage(100, HOLGarrison::KindMeleeInfantry, true, false);
	T.AssertTrue(Math::Abs(Melee - 100) < 0.001, "a melee soldier on the wall gets no bonus (shooters only)");
	double Both = HOLRampart::HeightDamage(100, HOLGarrison::KindRangedInfantry, true, true);
	T.AssertTrue(Math::Abs(Both - 120) < 0.001, "the bonus does not stack when both flags are set");
}

void Test_RampartHeightBonusReach(FUnitTest& T)
{
	double Up = HOLRampart::HeightRange(1000, HOLGarrison::KindRangedInfantry, true, false);
	T.AssertTrue(Math::Abs(Up - 1100) < 0.001, "a shooter on the wall walk reaches 1100 cm for a base of 1000");
	double Down = HOLRampart::HeightRange(1000, HOLGarrison::KindRangedInfantry, false, false);
	T.AssertTrue(Math::Abs(Down - 1000) < 0.001, "on the ground: the base reach");
	double Melee = HOLRampart::HeightRange(150, HOLGarrison::KindMeleeInfantry, false, true);
	T.AssertTrue(Math::Abs(Melee - 150) < 0.001, "a melee soldier in a tower reaches no farther");
}
