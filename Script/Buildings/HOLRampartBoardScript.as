// The server's rampart board (FORTIFICATIONS prio:249, D23 / D693), the script side of UHOLRampartBoard: the combat processor (C++, Mass) asks it once a
// step for the percent a shooter on the wall walk adds to its blow; the rule is HOLRampartRules.as (HOLRampart::HeightDamage, the setting
// hol.Rampart.HeightDamagePercent). Server and solo only.
class UHOLRampartBoardScript : UHOLRampartBoard
{
	UFUNCTION(BlueprintOverride)
	int RampartHeightDamagePercent()
	{
		return int(HOLRampart::HeightDamage(100.0, HOLGarrison::KindRangedInfantry, true, false) + 0.5) - 100;
	}

	UFUNCTION(BlueprintOverride)
	int RampartHeightRangePercent()
	{
		return int(HOLRampart::HeightRange(100.0, HOLGarrison::KindRangedInfantry, true, false) + 0.5) - 100;
	}

	// HALDIR-2245 (prio:249, bInTower): the same rule for a shooter garrisoned in a tower (HasHeight: wall walk or tower, never both added).
	UFUNCTION(BlueprintOverride)
	int TowerHeightDamagePercent()
	{
		return int(HOLRampart::HeightDamage(100.0, HOLGarrison::KindRangedInfantry, false, true) + 0.5) - 100;
	}

	UFUNCTION(BlueprintOverride)
	int TowerHeightRangePercent()
	{
		return int(HOLRampart::HeightRange(100.0, HOLGarrison::KindRangedInfantry, false, true) + 0.5) - 100;
	}
}
