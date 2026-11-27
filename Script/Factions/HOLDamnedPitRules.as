// Legions L9, tier 2 choice "Damned Pit" (LegionsInProgress.md L9, D127, LQ-14), pure rules: the Pit is a real building, buildable in
// several copies; its effect is on while at least one copy stands, never stacked. The choice of the Pit (and the closing of the other
// option, the Necromancers' Tower) is the common mechanism HOLSpecialization (D690); this file only says what a standing Pit does.
// The values (discount, rage bonus) are the caller's inputs: they are still to be proposed (L9 "Valeurs a proposer"). Tested in
// Script/Tests/HOLDamnedPitRules_Test.as.
namespace HOLDamnedPit
{
	// Reading of LQ-14 kept as the coded default (to be confirmed at L9): the effect is on while at least one Pit stands, never stacked.
	bool Active(int StandingCount)
	{
		return StandingCount > 0;
	}

	// The Damned Warrior's cost with the Pit: DiscountPercent off while a Pit stands, whole points (the discount floors), never below 0.
	int WarriorCost(int BaseCost, int DiscountPercent, int StandingCount)
	{
		if (!Active(StandingCount))
		{
			return BaseCost;
		}
		const int Discount = (BaseCost * DiscountPercent) / 100;
		return Math::Max(0, BaseCost - Discount);
	}

	// The necrotic rage duration with the Pit: BonusMs added while a Pit stands.
	int RageDurationMs(int BaseMs, int BonusMs, int StandingCount)
	{
		if (!Active(StandingCount))
		{
			return BaseMs;
		}
		return BaseMs + BonusMs;
	}
}
