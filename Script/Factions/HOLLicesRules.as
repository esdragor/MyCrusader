// Dawn A10, the Lices de l'Aube (tier 2 option, a technology; GDD 13.2, D124): once applied, Virtuous Knights are trained faster.
// Pure rule, no engine type. The choice is the common mechanism HOLSpecialization (D690); the percentage is the CALLER's input (the game's
// value is still to be proposed, D345), nothing is decided here. Tested in Script/Tests/HOLLicesRules_Test.as.
namespace HOLLices
{
	// True when the tier 2 option APPLIED in State is LicesOption (a countdown still running, the other option, or an unset option -1 is not).
	bool IsActive(const FHOLSpecializationState& State, int LicesOption)
	{
		if (LicesOption < 0)
			return false;
		return HOLSpecialization::ChosenOption(State, 2) == LicesOption;
	}

	// The Virtuous Knight's production time with the Lices: reduced once by PercentFaster when applied, never slower (a negative percentage
	// counts as 0), never below 0, rounded down; not applied = the base time.
	int KnightTrainTimeMs(const FHOLSpecializationState& State, int LicesOption, int BaseMs, int PercentFaster)
	{
		if (!IsActive(State, LicesOption))
			return BaseMs;
		const int Kept = Math::Clamp(100 - PercentFaster, 0, 100);
		return (BaseMs * Kept) / 100;
	}

	// SAURON-1330 (prio:42, D1058): the Knight's Challenge radius with the Lices, widened by PercentBigger when applied (0 or less = as before); not applied = BaseCm.
	int ChallengeRadiusCm(const FHOLSpecializationState& State, int LicesOption, int BaseCm, int PercentBigger)
	{
		if (!IsActive(State, LicesOption))
			return BaseCm;
		return (BaseCm * (100 + Math::Max(PercentBigger, 0))) / 100;
	}
}
