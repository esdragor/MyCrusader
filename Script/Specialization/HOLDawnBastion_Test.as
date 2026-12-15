// The Dawn's Bastion (D944 Q2 = B): each test asserts the EFFECT on a figure the rule computes (the max health of a placed building, the hit points a tower
// heals over a step), against the independent arithmetic of the GDD line (+25 % of 1200 = 1500; 2 hit points per second over 2 s = 4), never a predicate alone.

// EFFECT: a stone wall of the seat that applied the Bastion has 25 % more health (1200 -> 1500), a stone tower too (1500 -> 1875); a seat without it keeps the base.
void Test_BastionMakesWallsAndTowersSturdier(FUnitTest& T)
{
	T.AssertEquals(1500, HOLDawnBastion::BuildingMaxHealth(1200, n"StoneWall", true), "stone wall with the Bastion: +25 percent of 1200");
	T.AssertEquals(1875, HOLDawnBastion::BuildingMaxHealth(1500, n"StoneTower", true), "stone tower with the Bastion: +25 percent of 1500");
	T.AssertEquals(1200, HOLDawnBastion::BuildingMaxHealth(1200, n"StoneWall", false), "a seat that did not apply the Bastion: base health");
}

// EFFECT: the Bastion does not touch a building that is neither a wall nor a tower (the Forum keeps its base health).
void Test_BastionLeavesOtherBuildingsAlone(FUnitTest& T)
{
	T.AssertEquals(3000, HOLDawnBastion::BuildingMaxHealth(3000, n"Forum", true), "the Forum is not a wall or a tower: base health");
}

// EFFECT: a blessed tower heals 2 hit points per second an ally within 15 m (2 s = 4 hit points), nothing beyond the radius.
void Test_BastionBlessedTowerHealsNearbyAllies(FUnitTest& T)
{
	T.AssertEquals(4.f, HOLDawnBastion::BlessedTowerHeal(n"StoneTower", true, 1000.f, 2.f), "ally 10 m from a blessed tower: 2 hit points per second over 2 s");
	T.AssertEquals(0.f, HOLDawnBastion::BlessedTowerHeal(n"StoneTower", true, 2000.f, 2.f), "ally 20 m away: out of the 15 m radius, no heal");
}

// EFFECT: only a tower of a seat that applied the Bastion blesses: no heal without it, none from a wall.
void Test_BastionOnlyAppliedTowersBless(FUnitTest& T)
{
	T.AssertEquals(0.f, HOLDawnBastion::BlessedTowerHeal(n"StoneTower", false, 1000.f, 2.f), "a tower of a seat without the Bastion does not heal");
	T.AssertEquals(0.f, HOLDawnBastion::BlessedTowerHeal(n"StoneWall", true, 1000.f, 2.f), "a wall is not a tower: no heal");
}
