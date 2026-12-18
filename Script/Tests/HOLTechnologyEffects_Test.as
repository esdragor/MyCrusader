// prio:130 (D695, ARWEN-1940): which technology statistic each type reads for its health, from the REAL unit table through the C++ rule (HOLSiege::GetHealthStat,
// IsCoreUnit, GetBuildingMaxHealth; HOLSiegeCheck bindings). The effect on a live unit, a wall and a repair is tested in C++ (the Mass simulation, D838):
// HeroesOfLiberty.Technologies.HealthEffects and HeroesOfLiberty.Buildings.RepairMasonry.

// A unit of the base reads CoreUnitHealth (Veterans); the engines, the heroes, the king and the workers do not (the Ram keeps RamHealth).
void Test_TechnologyEffects_CoreUnitStat(FUnitTest& T)
{
	T.AssertTrue(HOLSiegeCheck::GetHealthStatOfType(n"ManAtArms") == n"CoreUnitHealth", "a man-at-arms is a unit of the base");
	T.AssertTrue(HOLSiegeCheck::GetHealthStatOfType(n"Spearman") == n"CoreUnitHealth", "a Spearman is a unit of the base");
	T.AssertTrue(HOLSiegeCheck::GetHealthStatOfType(n"Archer") == n"CoreUnitHealth", "an Archer is a unit of the base");
	T.AssertTrue(HOLSiegeCheck::GetHealthStatOfType(n"Ram") == n"RamHealth", "the Ram keeps RamHealth, it is not a unit of the base");
	T.AssertTrue(HOLSiegeCheck::GetHealthStatOfType(n"Mangonel") == NAME_None, "the Mangonel has no health technology");
	T.AssertTrue(HOLSiegeCheck::GetHealthStatOfType(n"Peasant") == NAME_None, "a Peasant (a worker) is not a unit of the base");
	T.AssertTrue(HOLSiegeCheck::GetHealthStatOfType(n"Hero") == NAME_None, "a hero is not a unit of the base");
	T.AssertTrue(HOLSiegeCheck::GetHealthStatOfType(n"King") == NAME_None, "the King is not a unit of the base");
	// The one-argument rule, the engines' (D1068), is unchanged.
	T.AssertTrue(HOLSiegeCheck::GetHealthStat(n"Spearman") == NAME_None, "without the table, a Spearman reads nothing");
}

// A wall, a gate or a tower reads WallTowerHealth (Masonry, Fortifications); a house does not; the percent is added to the maximum, rounded once.
void Test_TechnologyEffects_WallTowerStat(FUnitTest& T)
{
	T.AssertTrue(HOLSiegeCheck::GetHealthStat(n"StoneWall") == n"WallTowerHealth", "a stone wall");
	T.AssertTrue(HOLSiegeCheck::GetHealthStat(n"Palisade") == n"WallTowerHealth", "a palisade");
	T.AssertTrue(HOLSiegeCheck::GetHealthStat(n"StoneGate") == n"WallTowerHealth", "a stone gate");
	T.AssertTrue(HOLSiegeCheck::GetHealthStat(n"StoneTower") == n"WallTowerHealth", "a stone tower");
	T.AssertTrue(HOLSiegeCheck::GetHealthStat(n"TowerWood") == n"WallTowerHealth", "a wooden tower");
	T.AssertTrue(HOLSiegeCheck::GetHealthStat(n"House") == NAME_None, "a house is not a wall");
	T.AssertEquals(1200, HOLSiegeCheck::GetBuildingMaxHealth(1000, 20), "Masonry: +20 % on 1000");
	T.AssertEquals(1600, HOLSiegeCheck::GetBuildingMaxHealth(1000, 60), "Masonry and Fortifications: +60 % on 1000");
	T.AssertEquals(1000, HOLSiegeCheck::GetBuildingMaxHealth(1000, -5), "a negative percent is no loss");
	T.AssertEquals(1000, HOLSiegeCheck::GetBuildingMaxHealth(1000, 0), "no technology: the table's");
}
