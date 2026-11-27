// Legions L9, tier 2 choice "Damned Pit" (LegionsInProgress.md L9, D127, LQ-14), pure rules. STUB: compiles, does nothing yet (red test
// first, HOLDamnedPitRules_Test.as); the real rule arrives in the next commit.
namespace HOLDamnedPit
{
	// Reading of LQ-14 kept as the coded default (to be confirmed at L9): the effect is on while at least one Pit stands, never stacked.
	bool Active(int StandingCount)
	{
		return false;
	}

	// The Damned Warrior's cost with the Pit: DiscountPercent off while a Pit stands, whole points (floor), never below 0.
	int WarriorCost(int BaseCost, int DiscountPercent, int StandingCount)
	{
		return BaseCost;
	}

	// The necrotic rage duration with the Pit: BonusMs added while a Pit stands.
	int RageDurationMs(int BaseMs, int BonusMs, int StandingCount)
	{
		return BaseMs;
	}
}
