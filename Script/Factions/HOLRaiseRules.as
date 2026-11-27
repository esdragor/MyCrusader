// The Necromancer's raise (GDD 13.3, D86, D391, LQ-10, LegionsInProgress.md L6), pure rules: one corpse in range becomes one Skeleton,
// after a channel; the Skeleton counts in the population and does not arrive when the room is missing. Nothing here reads the world:
// the caller passes the store of HOLCorpseRules, the time, the position and the population. Tested in Script/Tests/HOLRaiseRules_Test.as.
// STUB (red commit): the bodies below do nothing, the next commit writes the rules.
enum EHOLRaiseResult
{
	Raised,
	NoCorpse,
	PopulationFull
}

namespace HOLRaiseRules
{
	// LQ-10 (decided): 3 s of channel; the talent "Levee prompte" removes it.
	float DefaultChannelSeconds() { return 0.0f; }
	int DefaultPopulationCost() { return 0; }

	float ChannelOf(bool bQuickRaise) { return 0.0f; }

	float FinishTime(float StartTime, bool bQuickRaise) { return 0.0f; }

	// Checks a raise without consuming anything (start of the channel).
	EHOLRaiseResult CanRaise(const FHOLCorpseStore& Store, const FVector& From, float Range, float Now, int PopulationUsed, int PopulationCap, int Cost)
	{
		return EHOLRaiseResult::NoCorpse;
	}

	// End of the channel: consumes the nearest corpse in range and adds Cost to PopulationUsed, only when both succeed.
	EHOLRaiseResult CompleteRaise(FHOLCorpseStore& Store, const FVector& From, float Range, float Now, int& PopulationUsed, int PopulationCap, int Cost)
	{
		return EHOLRaiseResult::NoCorpse;
	}
}
