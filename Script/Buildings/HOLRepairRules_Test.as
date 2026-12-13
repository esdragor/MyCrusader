// Repair of a damaged building by Peasants (D694 (4)): each test asserts the EFFECT on a figure the rule computes (health points, resource cost, permission),
// against the independent arithmetic written by hand in the comment (2 % of 1000 per Peasant per second; 50 % of the cost for the whole health).

// EFFECT: health restored: 2 Peasants for 3 s on a 1000-point building = 1000 * 2 % * 2 * 3 = 120 points; capped by the damage; no Peasant, nothing.
void Test_RepairRestoresHealthPoints(FUnitTest& T)
{
	T.AssertEquals(120.f, HOLRepairRules::PointsRepaired(1000, 400, 2, 3.f), "2 Peasants, 3 s: 120 points");
	T.AssertEquals(50.f, HOLRepairRules::PointsRepaired(1000, 50, 2, 3.f), "never more than the damage taken");
	T.AssertEquals(0.f, HOLRepairRules::PointsRepaired(1000, 400, 0, 3.f), "no Peasant: nothing");
	T.AssertEquals(0.f, HOLRepairRules::PointsRepaired(1000, 0, 2, 3.f), "no damage: nothing");
}

// EFFECT: the crew is capped: 9 Peasants repair as many points as MaxWorkers (5): 1000 * 2 % * 5 * 1 = 100 points in 1 s.
void Test_RepairCrewIsCapped(FUnitTest& T)
{
	T.AssertEquals(100.f, HOLRepairRules::PointsRepaired(1000, 900, 9, 1.f), "9 Peasants count as 5");
	T.AssertEquals(100.f, HOLRepairRules::PointsRepaired(1000, 900, 5, 1.f), "5 Peasants: the same");
}

// EFFECT: resources taken: the whole health of a 1000-point building costing 200 = 200 * 50 % = 100; half the health = 50; rounded up (1 point = 1 unit at least).
void Test_RepairCostsAShareOfTheBuildingCost(FUnitTest& T)
{
	T.AssertEquals(100, HOLRepairRules::ResourceCost(200, 1000, 1000), "all the health: 50 percent of 200");
	T.AssertEquals(50, HOLRepairRules::ResourceCost(200, 1000, 500), "half the health: 25 percent of 200");
	T.AssertEquals(1, HOLRepairRules::ResourceCost(200, 1000, 1), "a point costs 0.1: rounded up to 1");
	T.AssertEquals(0, HOLRepairRules::ResourceCost(200, 1000, 0), "no point, no cost");
}

// EFFECT: the right click only repairs an own, finished, damaged building with a Peasant on it.
void Test_RepairPermission(FUnitTest& T)
{
	T.AssertTrue(HOLRepairRules::CanRepair(true, true, 10, 1), "own, finished, damaged, one Peasant");
	T.AssertFalse(HOLRepairRules::CanRepair(false, true, 10, 1), "an enemy building is not repaired");
	T.AssertFalse(HOLRepairRules::CanRepair(true, false, 10, 1), "a site is built, not repaired");
	T.AssertFalse(HOLRepairRules::CanRepair(true, true, 0, 1), "an intact building needs nothing");
	T.AssertFalse(HOLRepairRules::CanRepair(true, true, 10, 0), "no Peasant");
}

// EFFECT (prio:82): with the Masonry researched the Peasants repair faster (+50 % by default, hol.Repair.MasonrySpeedPercent) and the repair costs less (-25 %, hol.Repair.MasonryCostPercent).
// By hand: 2 Peasants, 3 s, 1000 points: 120 * 1.5 = 180; whole health of a building costing 200: 100 * 0.75 = 75; without the Masonry nothing changes.
void Test_MasonryRepairsFasterAndCheaper(FUnitTest& T)
{
	T.AssertEquals(180.f, HOLRepairRules::PointsRepaired(1000, 400, 2, 3.f, true), "Masonry: 180 points instead of 120");
	T.AssertEquals(120.f, HOLRepairRules::PointsRepaired(1000, 400, 2, 3.f, false), "no Masonry: as before");
	T.AssertEquals(75, HOLRepairRules::ResourceCost(200, 1000, 1000, true), "Masonry: 75 instead of 100");
	T.AssertEquals(100, HOLRepairRules::ResourceCost(200, 1000, 1000, false), "no Masonry: as before");
	T.AssertEquals(60.f, HOLRepairRules::PointsRepaired(1000, 60, 2, 3.f, true), "Masonry never repairs more than the damage");
}

// EFFECT (prio:82): the Masonry changes neither the crew cap nor the permission: 9 Peasants still count as 5 (1000 * 2 % * 1.5 * 5 = 150 in 1 s).
void Test_MasonryKeepsCrewCap(FUnitTest& T)
{
	T.AssertEquals(150.f, HOLRepairRules::PointsRepaired(1000, 900, 9, 1.f, true), "9 Peasants count as 5, with Masonry 150 points");
	T.AssertTrue(HOLRepairRules::CanRepair(true, true, 10, 1), "the permission reads no technology");
}
