// The Necromancer's raise (GDD 13.3, D86, D391, LQ-10, LegionsInProgress.md L6), pure rules: one corpse in range becomes one Skeleton,
// after a channel; the Skeleton counts in the population and does not arrive when the room is missing. Nothing here reads the world:
// the caller passes the store of HOLCorpseRules, the time, the position and the population. Tested in Script/Tests/HOLRaiseRules_Test.as.
// The C++ side (order, channel timer, spawn of the Skeleton, population of the match) is the C++ batch of a later session
// (LegionsInProgress.md L6) and must call these functions, not copy them.
enum EHOLRaiseResult
{
	Raised,
	NoCorpse,
	PopulationFull
}

namespace HOLRaiseRules
{
	// LQ-10 (decided): 3 s of channel; the talent "Levee prompte" removes it. A Skeleton takes 1 population (D86).
	float DefaultChannelSeconds() { return 3.0f; }
	int DefaultPopulationCost() { return 1; }

	float ChannelOf(bool bQuickRaise)
	{
		if (bQuickRaise)
			return 0.0f;
		return DefaultChannelSeconds();
	}

	// GALADRIEL-1110 (D937, D1029): the channel of a raise in milliseconds, the ONE place the caller reads: 3 s, 2.25 s with the Necromancers' Tower
	// (HOLNecroTower::RaiseTimeMs, HOLLegionsValues::TowerRaisePercentFaster), 0 with the quick-raise talent.
	int ChannelMs(bool bTowerResearched, bool bQuickRaise)
	{
		if (bQuickRaise)
		{
			return 0;
		}
		return HOLNecroTower::RaiseTimeMs(bTowerResearched, int(DefaultChannelSeconds() * 1000.0f), HOLLegionsValues::TowerRaisePercentFaster());
	}
	float FinishTime(float StartTime, bool bQuickRaise)
	{
		return StartTime + ChannelOf(bQuickRaise);
	}

	// Checks a raise without consuming anything (start of the channel). No corpse comes first: with nothing to raise the
	// population does not matter.
	EHOLRaiseResult CanRaise(const FHOLCorpseStore& Store, const FVector& From, float Range, float Now, int PopulationUsed, int PopulationCap, int Cost)
	{
		if (HOLCorpseRules::FindNearest(Store, From, Range, Now) < 0)
			return EHOLRaiseResult::NoCorpse;
		if (PopulationUsed + Cost > PopulationCap)
			return EHOLRaiseResult::PopulationFull;
		return EHOLRaiseResult::Raised;
	}

	// End of the channel: consumes the nearest corpse in range and adds Cost to PopulationUsed, only when both succeed
	// (a blocked raise keeps its corpse).
	EHOLRaiseResult CompleteRaise(FHOLCorpseStore& Store, const FVector& From, float Range, float Now, int& PopulationUsed, int PopulationCap, int Cost)
	{
		const EHOLRaiseResult Check = CanRaise(Store, From, Range, Now, PopulationUsed, PopulationCap, Cost);
		if (Check != EHOLRaiseResult::Raised)
			return Check;
		HOLCorpseRules::ConsumeNearest(Store, From, Range, Now);
		PopulationUsed += Cost;
		return EHOLRaiseResult::Raised;
	}

	// Funeral rites (talent, D317, GDD 972): each raise heals the nearby Skeletons by ~10 % of their max health. Which Skeletons are
	// "nearby" (radius) is not decided: the caller chooses the set, this gives the new health of one of them.
	float DefaultFuneralRitesPercent() { return 0.1f; }

	float HealthAfterFuneralRites(float MaxHealth, float Health, float Percent)
	{
		if (Health <= 0.0f)
			return Health;
		const float Healed = Health + MaxHealth * Percent;
		if (Healed > MaxHealth)
			return MaxHealth;
		return Healed;
	}
}
