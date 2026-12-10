// Legions L9, tier 2 research (D1026) "Necromancers' Tower" (D957: at the Necropolis) (GDD 13.3, D127, LQ-14), pure rules: a TECHNOLOGY, not a building, so no count and no
// stacking question: researched or not, per owner. Necromancers raise faster and their curses are stronger once it is researched.
// Percentages are the caller's inputs (L9 values, Retours/Q-legions-l9-valeurs.md). The choice itself and the closing of the Damned Pit
// is the common mechanism HOLSpecialization (D690), the raise and curse numbers are applied by the caller (C++ Mass, see LegionsInProgress.md).
// Tested in Script/Tests/HOLNecroTowerRules_Test.as.
namespace HOLNecroTower
{
	// Whether a seat researched the Tower: its list of finished technologies (UHOLAITechnologyLibrary::ReadAITechnologiesDone, any slot) holds NecroTower
	// (Technologies.csv, the Tower is a technology of the Legions, D682).
	bool IsResearched(const TArray<FName>& Done)
	{
		return Done.Contains(n"NecroTower");
	}

	// The raise (channel) time with the Tower: reduced once by PercentFaster when researched, never below 0, rounded down.
	int RaiseTimeMs(bool bResearched, int BaseMs, int PercentFaster)
	{
		if (!bResearched)
		{
			return BaseMs;
		}
		int Kept = 100 - PercentFaster;
		if (Kept < 0)
		{
			Kept = 0;
		}
		if (Kept > 100)
		{
			Kept = 100;
		}
		return (BaseMs * Kept) / 100;
	}

	// A curse's strength (damage over time, slow, ...) with the Tower: increased once by PercentMore when researched.
	int CurseStrength(bool bResearched, int BaseStrength, int PercentMore)
	{
		if (!bResearched)
		{
			return BaseStrength;
		}
		int More = PercentMore;
		if (More < 0)
		{
			More = 0;
		}
		return (BaseStrength * (100 + More)) / 100;
	}

	int NecropolisCount(const TArray<FName>& StandingBuildings)
	{
		int Count = 0;
		for (int I = 0; I < StandingBuildings.Num(); I++)
		{
			if (StandingBuildings[I] == n"Necropolis")
			{
				Count++;
			}
		}
		return Count;
	}

	// D957 Q2 A (GALADRIEL-1415): the Tower is researched at the Necropolis, from tier 1, in ANY standing Necropolis (several may be built):
	// true when one of the seat's standing buildings is a Necropolis. A Necropolis still under construction or destroyed is not in the list.
	bool CanResearchAt(const TArray<FName>& StandingBuildings)
	{
		return NecropolisCount(StandingBuildings) > 0;
	}
}
