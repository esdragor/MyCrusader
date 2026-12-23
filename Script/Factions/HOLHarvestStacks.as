// CELEBORN-1157c (D1108, D1114, D1117; Docs/GDD/Factions/LegionsNoires/SeigneurDamne.md, passive "Moisson"): the stack rule of the Damned Lord, pure script.
// A death inside a permanent circle around the Lord (ally or enemy, 1000 cm by default) adds one stack up to a cap; the stacks last a few seconds from the LAST death
// (every death renews them); each stack gives +3 % damage and +3 % attack speed. The Great Harvest sets the stacks to the cap. Nothing here reads the world: the caller
// feeds the death places and the clock. STUBS on the first commit (the test is red): the rule is filled in on the second.
const FConsoleVariable CVar_HarvestStackCap("hol.DamnedLord.HarvestStackCap", 10);
const FConsoleVariable CVar_HarvestStackSeconds("hol.DamnedLord.HarvestStackSeconds", 20);
const FConsoleVariable CVar_HarvestStackDamagePercent("hol.DamnedLord.HarvestStackDamagePercent", 3);
const FConsoleVariable CVar_HarvestStackRadiusCm("hol.DamnedLord.HarvestStackRadiusCm", 1000);
const FConsoleVariable CVar_HarvestHungerCapBonus("hol.DamnedLord.HarvestHungerCapBonus", 2);

struct FHOLHarvestStacks
{
	int Count = 0;
	double ExpirySeconds = 0.0;
}

namespace HOLHarvest
{
	int CapOf(bool bHunger)
	{
		return 0;
	}

	double SecondsOf()
	{
		return 0.0;
	}

	double RadiusCm()
	{
		return 0.0;
	}

	int DamagePercentPerStack()
	{
		return 0;
	}

	// The stacks still alive at NowSeconds (all of them expire together, the last death renews them).
	int CountAt(const FHOLHarvestStacks& Stacks, double NowSeconds)
	{
		return 0;
	}

	// One death: counted when it is inside the circle around the Lord; returns true when it fed the stacks.
	bool OnDeath(FHOLHarvestStacks& Stacks, const FVector& LordLocation, const FVector& DeathLocation, double NowSeconds, bool bHunger)
	{
		return false;
	}

	// The Great Harvest: the stacks go to the cap, fresh.
	void SetToCap(FHOLHarvestStacks& Stacks, double NowSeconds, bool bHunger)
	{
	}

	// Damage multiplier of the Lord's blows for the stacks alive at NowSeconds (1.0 with none).
	double DamageMultiplier(const FHOLHarvestStacks& Stacks, double NowSeconds)
	{
		return 1.0;
	}

	// Attack speed multiplier (1.0 with none); the time between blows is divided by it.
	double AttackSpeedMultiplier(const FHOLHarvestStacks& Stacks, double NowSeconds)
	{
		return 1.0;
	}
}
