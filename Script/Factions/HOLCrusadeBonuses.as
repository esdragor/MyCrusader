// Templar crusade bonuses, pure rule (GDD 13.7, D90 / D91 / D96 / D100 / D135 / D140). No world access, tested in HOLCrusadeBonuses_Test.as.
// This is the script half of the "branching": it turns what the player owns (citadels, the Preacher marching with the column, glory ranks)
// into the BonusTroops that HOLCrusadeRules::Compose already fills the envelope with. The C++ (Mass) caller only COUNTS the citadels alive,
// reads how long the Preacher has marched alive and keeps the glory ranks; it never decides a number.
// Every number is indicative ("to be tuned in test"), one constant here, passed as a parameter by the functions below.

struct FHOLCrusadeBonusInputs
{
	int Commanderies = 0;
	int Tier = 0;
	int Citadels = 0;
	int PreacherMarchSeconds = 0;
	int GloryRanks = 0;
}

struct FHOLGloryGain
{
	int Ranks = 0;
	int Gold = 0;
	bool Capped = false;
}

namespace HOLCrusadeBonuses
{
	const int TroopsPerCitadel = 2;
	const int MaxCitadelsCounted = 4;
	const int SecondsPerPilgrim = 20;
	const int MaxPilgrims = 8;
	const int GloryTroopsPerRank = 1;
	const int MaxGloryRanksPerContingent = 2;

	// D96: each standing citadel adds troops to every call, up to MaxCounted citadels. Razing one makes all following crusades thinner.
	int CitadelBonus(int Citadels, int PerCitadel, int MaxCounted)
	{
		return Math::Min(Math::Max(Citadels, 0), Math::Max(MaxCounted, 0)) * Math::Max(PerCitadel, 0);
	}

	// D135: pilgrims join the column while the Preacher marches ALIVE (one per SecondsPerPilgrim, up to MaxPilgrims). The caller passes the
	// seconds he has marched alive: killing him early stops the growth, the pilgrims already joined stay.
	int PreacherBonus(int AliveMarchSeconds, int SecondsPerPilgrim, int MaxPilgrims)
	{
		if (SecondsPerPilgrim <= 0)
			return 0;
		return Math::Min(Math::Max(AliveMarchSeconds, 0) / SecondsPerPilgrim, Math::Max(MaxPilgrims, 0));
	}

	// D90: at most CapPerContingent glory ranks per contingent (one contingent per commandery); ranks beyond that are not kept.
	int GloryRanksKept(int Ranks, int Contingents, int CapPerContingent)
	{
		return Math::Min(Math::Max(Ranks, 0), Math::Max(Contingents, 0) * Math::Max(CapPerContingent, 0));
	}

	int GloryBonus(int Ranks, int Contingents, int CapPerContingent, int TroopsPerRank)
	{
		return GloryRanksKept(Ranks, Contingents, CapPerContingent) * Math::Max(TroopsPerRank, 0);
	}

	// D90 / D91: a successful MAIN call gives one glory rank AND the gold of the call.
	FHOLGloryGain MainCallSuccess(int Ranks, int Contingents, int CapPerContingent, int MainCallGold)
	{
		FHOLGloryGain Gain = DuelVictory(Ranks, Contingents, CapPerContingent);
		Gain.Gold = Math::Max(MainCallGold, 0);
		return Gain;
	}

	// D100: a won duel gives one glory rank like a successful call, WITHOUT the gold.
	FHOLGloryGain DuelVictory(int Ranks, int Contingents, int CapPerContingent)
	{
		FHOLGloryGain Gain;
		const int Kept = GloryRanksKept(Ranks, Contingents, CapPerContingent);
		Gain.Ranks = GloryRanksKept(Kept + 1, Contingents, CapPerContingent);
		Gain.Capped = Gain.Ranks == Kept;
		return Gain;
	}

	// The whole chain: citadels + Preacher + glory -> BonusTroops -> HOLCrusadeRules::Compose (envelope, veterancy, Maltese contingent).
	FHOLCrusadeSize ComposeCall(const FHOLCrusadeBonusInputs In)
	{
		const int Bonus = CitadelBonus(In.Citadels, TroopsPerCitadel, MaxCitadelsCounted)
			+ PreacherBonus(In.PreacherMarchSeconds, SecondsPerPilgrim, MaxPilgrims)
			+ GloryBonus(In.GloryRanks, In.Commanderies, MaxGloryRanksPerContingent, GloryTroopsPerRank);
		return HOLCrusadeRules::Compose(In.Commanderies, Bonus, In.Tier);
	}
}
