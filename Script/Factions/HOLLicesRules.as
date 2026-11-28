// Dawn A10, the Lices de l'Aube (tier 2 option, a technology; GDD 13.2, D124): once applied, Virtuous Knights are trained faster.
// Pure rule, no engine type. The choice is the common mechanism HOLSpecialization (D690); the percentage is the CALLER's input (the game's
// value is still to be proposed, D345), nothing is decided here. Tested in Script/Tests/HOLLicesRules_Test.as.
namespace HOLLices
{
	// STUB (red first): the time is never changed.
	int KnightTrainTimeMs(const FHOLSpecializationState& State, int LicesOption, int BaseMs, int PercentFaster)
	{
		return BaseMs;
	}
}
