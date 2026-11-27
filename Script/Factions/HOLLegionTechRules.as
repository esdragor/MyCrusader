// Legions L10, faction technologies (GDD 13.3, LegionsInProgress.md L10), pure rules. Tier 1: Carved Bones (Skeletons +armor),
// Putrid Flesh (Zombies +health). Tier 2: Funeral Rites (each raise heals the nearby Skeletons), Poisoned Blades (Damned Warriors
// poison). Researched flag per owner and every number are the CALLER's inputs (values to propose, nothing decided here); the research
// building (D583) and the Technologies.csv rows are data / C++ wiring, described in LegionsInProgress.md.
// Tested in Script/Tests/HOLLegionTechRules_Test.as.
enum EHOLLegionTech
{
	CarvedBones,
	PutridFlesh,
	FuneralRites,
	PoisonedBlades
}

namespace HOLLegionTech
{
	int TierOf(EHOLLegionTech Tech)
	{
		if (Tech == EHOLLegionTech::CarvedBones || Tech == EHOLLegionTech::PutridFlesh)
		{
			return 1;
		}
		return 2;
	}

	// Offered only to the Legions, and only once their tier reaches the technology's tier.
	bool OfferedTo(EHOLLegionTech Tech, bool bOwnerIsLegions, int OwnerTier)
	{
		if (!bOwnerIsLegions)
		{
			return false;
		}
		return OwnerTier >= TierOf(Tech);
	}

	int SkeletonArmor(bool bCarvedBones, int BaseArmor, int ArmorBonus)
	{
		if (!bCarvedBones || ArmorBonus < 0)
		{
			return BaseArmor;
		}
		return BaseArmor + ArmorBonus;
	}

	int ZombieHealth(bool bPutridFlesh, int BaseHealth, int PercentMore)
	{
		if (!bPutridFlesh || PercentMore < 0)
		{
			return BaseHealth;
		}
		return (BaseHealth * (100 + PercentMore)) / 100;
	}

	// Health of one nearby Skeleton after a raise: healed by PercentHeal of its maximum, never above the maximum, the dead stay dead.
	int FuneralHeal(bool bFuneralRites, int CurrentHealth, int MaxHealth, int PercentHeal)
	{
		if (!bFuneralRites || CurrentHealth <= 0 || PercentHeal <= 0)
		{
			return CurrentHealth;
		}
		int Healed = CurrentHealth + (MaxHealth * PercentHeal) / 100;
		if (Healed > MaxHealth)
		{
			Healed = MaxHealth;
		}
		if (Healed < CurrentHealth)
		{
			return CurrentHealth;
		}
		return Healed;
	}

	// Total damage of one poisoning: damage per tick times the whole ticks in the duration; never stacks (the caller refreshes it).
	int PoisonTotalDamage(bool bPoisonedBlades, int DamagePerTick, int DurationMs, int TickMs)
	{
		if (!bPoisonedBlades || TickMs <= 0 || DurationMs <= 0 || DamagePerTick <= 0)
		{
			return 0;
		}
		return DamagePerTick * (DurationMs / TickMs);
	}
}
