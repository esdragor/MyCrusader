// Legions L10, faction technologies (GDD 13.3, LegionsInProgress.md L10), pure rules. Tier 1: Carved Bones (Skeletons +armor),
// Putrid Flesh (Zombies +health). Tier 2: Funeral Rites (each raise heals the nearby Skeletons), Poisoned Blades (Damned Warriors
// poison). Researched flag per owner and every number are the CALLER's inputs (values to propose, nothing decided here); the research
// building (D583) and the Technologies.csv rows are data / C++ wiring, described in LegionsInProgress.md. Stub: compiles, applies nothing.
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
		return 0;
	}

	// Offered only to the Legions, and only once their tier reaches the technology's tier.
	bool OfferedTo(EHOLLegionTech Tech, bool bOwnerIsLegions, int OwnerTier)
	{
		return true;
	}

	int SkeletonArmor(bool bCarvedBones, int BaseArmor, int ArmorBonus)
	{
		return BaseArmor;
	}

	int ZombieHealth(bool bPutridFlesh, int BaseHealth, int PercentMore)
	{
		return BaseHealth;
	}

	// Health of one nearby Skeleton after a raise: healed by PercentHeal of its maximum, never above the maximum, the dead stay dead.
	int FuneralHeal(bool bFuneralRites, int CurrentHealth, int MaxHealth, int PercentHeal)
	{
		return CurrentHealth;
	}

	// Total damage of one poisoning: damage per tick times the whole ticks in the duration; never stacks (the caller refreshes it).
	int PoisonTotalDamage(bool bPoisonedBlades, int DamagePerTick, int DurationMs, int TickMs)
	{
		return 0;
	}
}
