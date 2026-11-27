// Sources of the Dawn's Honor (AubeInProgress.md A5a "Defend" and A5c "Duels"), pure rules on the gauge of
// HOLFactionResourceRules.as. Every amount is a PARAMETER of FHOLHonorSourceValues (the real values are not decided: D345);
// nothing here reads the world. Only the Dawn has an Honor gauge (HOLFactionResource::HasResource): other factions never gain.
// STUB (red first): compiles, does nothing.

enum EHOLHonorDuelEvent
{
	Accepted,
	Won,
	Refused
}

struct FHOLHonorSourceValues
{
	float DefendRadius = 0.f;
	int DefendGain = 0;
	int DuelAcceptGain = 0;
	int DuelWinGain = 0;
	int DuelRefuseLoss = 0;
}

namespace HOLHonorSources
{
	// D35 / D76: winning gives more than accepting, refusing costs less than accepting gives, nothing negative.
	bool ValuesAreCoherent(const FHOLHonorSourceValues& Values)
	{
		return true;
	}

	// A5a: an enemy killed within DefendRadius of one of the faction's structures. Returns the Honor really added.
	int ApplyDefendKill(FHOLFactionResource& Gauge, EHOLFaction Faction, const FVector& VictimAt, const TArray<FVector>& Structures, const FHOLHonorSourceValues& Values)
	{
		return 0;
	}

	// A5c: a duel event. Returns the signed change really applied (negative for the refusal, stopped at the floor).
	int ApplyDuel(FHOLFactionResource& Gauge, EHOLFaction Faction, EHOLHonorDuelEvent Event, const FHOLHonorSourceValues& Values)
	{
		return 0;
	}
}
