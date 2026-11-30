// Legions L9, tier 2 choice "Necromancers' Tower" (GDD 13.3, D127, LQ-14), pure rules: a TECHNOLOGY, not a building, so no count and no
// stacking question: researched or not, per owner. Necromancers raise faster and their curses are stronger once it is researched.
// Percentages are the caller's inputs (L9 values, Retours/Q-legions-l9-valeurs.md). The choice itself and the closing of the Damned Pit
// is the common mechanism HOLSpecialization (D690), the raise and curse numbers are applied by the caller (C++ Mass, see LegionsInProgress.md).
// Tested in Script/Tests/HOLNecroTowerRules_Test.as.
namespace HOLNecroTower
{
	// Whether a seat researched the Tower: its list of finished technologies (UHOLAITechnologyLibrary::ReadAITechnologiesDone, any slot) holds NecroTower
	// (Technologies.csv, the Tower is a technology of the Legions, D682). STUB of the red commit: always false.
	bool IsResearched(const TArray<FName>& Done)
	{
		return false;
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
}
