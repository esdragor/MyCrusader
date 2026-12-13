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

	// STUB (red commit): the Bastion does not change the health yet.
	int BuildingMaxHealth(int Base, FName BuildingType, bool bBastionApplied)
	{
		return Base;
	}

	// STUB (red commit): the blessed tower does not heal yet.
	float BlessedTowerHeal(FName BuildingType, bool bBastionApplied, float DistanceCm, float DeltaSeconds)
	{
		return 0.f;
	}
}
