// The Dawn's Bastion (Bastion de l'Aube, tier 1 option A = the technology of the lane, GDD 13.2, D123, D944 Q2 = B, SAURON-1445): the walls and the towers of the
// seat that chose it are 25 % sturdier, and its BLESSED towers (a tower of that seat) heal the allies near them, 2 hit points per second within 15 m.
// One pure rule per effect, one cvar per starting value (defaults coded here, one line each; PERCENTS and counts are integers, the repo's cvars are ints).
// Nothing here reads the world: the HOOKS (the max health of a placed wall / tower and the per-step heal of the blessed tower) are C++ per entity and per
// step and are NOT written here (TYPES_A_EXPOSER, see the SAURON-1445 report). The button stays "Soon" (D686) until that lot exists. Tested in HOLDawnBastion_Test.as.
const FConsoleVariable CVar_SpecBastionBuildingHpPercent("hol.Spec.Bastion.BuildingHpPercent", 25);
const FConsoleVariable CVar_SpecBastionTowerHealPerSecond("hol.Spec.Bastion.TowerHealPerSecond", 2);
const FConsoleVariable CVar_SpecBastionTowerHealRadiusCm("hol.Spec.Bastion.TowerHealRadiusCm", 1500);

namespace HOLDawnBastion
{
	// The table order of the GDD 13.2: option A (0) of tier 1 is the Bastion, B (1) the Field Chapel (HOLSpecBuildingUnlock::FieldChapelOption).
	const int BastionOption = 0;

	// The walls and the towers the Bastion makes sturdier (D944 Q2: "murs et tours"): the stone wall, its gate, the stone tower and the wooden watchtower.
	bool IsWallOrTower(FName BuildingType)
	{
		return BuildingType == n"StoneWall" || BuildingType == n"StoneGate" || BuildingType == n"StoneTower" || BuildingType == n"TowerWood";
	}

	// The towers that bless (heal) once the Bastion is applied.
	bool IsTower(FName BuildingType)
	{
		return BuildingType == n"StoneTower" || BuildingType == n"TowerWood";
	}

	int Percent(const FConsoleVariable& CVar)
	{
		return Math::Max(0, CVar.GetInt());
	}

	// The max health of a placed wall or tower: Base + the cvar percent of Base for the seat that applied the Bastion (integer arithmetic: 1200 and +25 % give 1500).
	int BuildingMaxHealth(int Base, FName BuildingType, bool bBastionApplied)
	{
		return (bBastionApplied && IsWallOrTower(BuildingType)) ? Base + Math::IntegerDivisionTrunc(Base * Percent(CVar_SpecBastionBuildingHpPercent), 100) : Base;
	}

	// The hit points a blessed tower gives an ally over one step: the cvar per second within the cvar radius, only for a tower of a seat that applied the Bastion.
	float BlessedTowerHeal(FName BuildingType, bool bBastionApplied, float DistanceCm, float DeltaSeconds)
	{
		if (!bBastionApplied || !IsTower(BuildingType) || DistanceCm > float(Percent(CVar_SpecBastionTowerHealRadiusCm)))
		{
			return 0.f;
		}
		return float(Percent(CVar_SpecBastionTowerHealPerSecond)) * DeltaSeconds;
	}
}
