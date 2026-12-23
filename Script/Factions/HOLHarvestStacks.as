// CELEBORN-1157c (D1108, D1114, D1117; Docs/GDD/Factions/LegionsNoires/SeigneurDamne.md, passive "Moisson"): the stack rule of the Damned Lord, pure script.
// A death inside a permanent circle around the Lord (ally or enemy, 1000 cm by default) adds one stack up to a cap; the stacks last a few seconds from the LAST death
// (every death renews them); each stack gives +3 % damage and +3 % attack speed. The Great Harvest sets the stacks to the cap. Nothing here reads the world: the caller
// feeds the death places and the clock.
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
	// The cap of the stacks (D1108: 10); the Hunger talent "Faim insatiable" adds about 2 (hol.DamnedLord.HarvestHungerCapBonus).
	int CapOf(bool bHunger)
	{
		const int Base = Math::Max(0, CVar_HarvestStackCap.GetInt());
		const int Bonus = bHunger ? Math::Max(0, CVar_HarvestHungerCapBonus.GetInt()) : 0;
		return Base + Bonus;
	}

	// How long the stacks last from the last death (D1108: 20 s).
	double SecondsOf()
	{
		return double(Math::Max(0, CVar_HarvestStackSeconds.GetInt()));
	}

	// The permanent circle around the Lord (D1114, D1117: 1000 cm, the radius of the Great Harvest zone; an own cvar with the same default, so the two can be tuned apart).
	double RadiusCm()
	{
		return double(Math::Max(0, CVar_HarvestStackRadiusCm.GetInt()));
	}

	// The damage and the attack speed each stack adds, in percent (D1108: 3).
	int DamagePercentPerStack()
	{
		return Math::Max(0, CVar_HarvestStackDamagePercent.GetInt());
	}

	// The stacks still alive at NowSeconds (all of them expire together, the last death renews them).
	int CountAt(const FHOLHarvestStacks& Stacks, double NowSeconds)
	{
		if (Stacks.Count <= 0 || NowSeconds > Stacks.ExpirySeconds)
			return 0;
		return Stacks.Count;
	}

	// One death: counted when it is inside the circle around the Lord (distance <= radius); returns true when it fed the stacks.
	// Stacks that already fell start again from one; a death renews the expiry of all the stacks.
	bool OnDeath(FHOLHarvestStacks& Stacks, const FVector& LordLocation, const FVector& DeathLocation, double NowSeconds, bool bHunger)
	{
		const double Radius = RadiusCm();
		const double Dx = DeathLocation.X - LordLocation.X;
		const double Dy = DeathLocation.Y - LordLocation.Y;
		const double Dz = DeathLocation.Z - LordLocation.Z;
		if (Dx * Dx + Dy * Dy + Dz * Dz > Radius * Radius)
			return false;
		const int Alive = CountAt(Stacks, NowSeconds);
		Stacks.Count = Math::Min(Alive + 1, CapOf(bHunger));
		Stacks.ExpirySeconds = NowSeconds + SecondsOf();
		return Stacks.Count > 0;
	}

	// CELEBORN-2047: the caller's pure part. The log of deaths (HOLUnitScript::GetRecentDeaths, oldest first, Sequence rising) is read from AfterSequence on; every death in the circle
	// feeds the stacks (OnDeath). Returns the highest Sequence seen (to give back as AfterSequence next time) and how many deaths fed the stacks.
	struct FHOLHarvestFeed
	{
		int Fed = 0;
		int LastSequence = 0;
	}

	FHOLHarvestFeed FeedDeaths(FHOLHarvestStacks& Stacks, const FVector& LordLocation, const TArray<FHOLUnitDeathRecord>& Deaths, int AfterSequence, double NowSeconds, bool bHunger)
	{
		FHOLHarvestFeed Feed;
		Feed.LastSequence = AfterSequence;
		for (int I = 0; I < Deaths.Num(); I++)
		{
			if (Deaths[I].Sequence <= AfterSequence)
				continue;
			if (Deaths[I].Sequence > Feed.LastSequence)
				Feed.LastSequence = Deaths[I].Sequence;
			if (OnDeath(Stacks, LordLocation, Deaths[I].Location, NowSeconds, bHunger))
				Feed.Fed++;
		}
		return Feed;
	}

	// The percent of damage and of attack speed the stacks alive at NowSeconds give (what the C++ binding HOLUnitScript::SetUnitStatBonus lays on the Lord).
	int BonusPercentAt(const FHOLHarvestStacks& Stacks, double NowSeconds)
	{
		return CountAt(Stacks, NowSeconds) * DamagePercentPerStack();
	}

	// The Great Harvest: the stacks go to the cap, fresh.
	void SetToCap(FHOLHarvestStacks& Stacks, double NowSeconds, bool bHunger)
	{
		Stacks.Count = CapOf(bHunger);
		Stacks.ExpirySeconds = NowSeconds + SecondsOf();
	}

	// Damage multiplier of the Lord's blows for the stacks alive at NowSeconds (1.0 with none).
	double DamageMultiplier(const FHOLHarvestStacks& Stacks, double NowSeconds)
	{
		return 1.0 + double(CountAt(Stacks, NowSeconds) * DamagePercentPerStack()) / 100.0;
	}

	// Attack speed multiplier (1.0 with none); the time between blows is divided by it.
	double AttackSpeedMultiplier(const FHOLHarvestStacks& Stacks, double NowSeconds)
	{
		return 1.0 + double(CountAt(Stacks, NowSeconds) * DamagePercentPerStack()) / 100.0;
	}
}
