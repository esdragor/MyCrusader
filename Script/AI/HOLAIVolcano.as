// What the AI decides about the volcano besides the altar (V11, D427; Docs/GDD/Systemes/12_EvenementsMondiaux/Volcan.md). Pure: the brain reads the
// sites (HOLVolcano::GetSiteView) and calls these rules. The evacuation itself is the simulation's (HOLAIOrder::IssueAIVolcanoEvacuation, which orders
// every unit out of a corridor in its alert or eruption); the rules here only say WHEN a slot asks for it.

// The numbers of the rules, all PROVISIONAL (to tune in real games).
struct FHOLAIVolcanoData
{
	// Easy leaves late (D427): it asks for the evacuation only when this many seconds or fewer are left in the alert.
	float EasyLateSeconds = 20.f;
}

namespace HOLAIVolcano
{
	// EHOLVolcanoPhase as the site view gives it: 2 Warning (the alert), 3 Erupting.
	const int PhaseWarning = 2;
	const int PhaseErupting = 3;

	// Does a slot of this level ask for the evacuation now? Sites: the views of the match's sites.
	// Normal and Hard ask as soon as a site is in its alert or its eruption; Easy asks in the eruption, or in the alert once EasyLateSeconds or fewer are left.
	bool ShouldEvacuate(EHOLAIDifficulty Level, const TArray<FHOLVolcanoSiteView>& Sites, const FHOLAIVolcanoData& Data)
	{
		for (int Index = 0; Index < Sites.Num(); Index++)
		{
			if (Sites[Index].Phase == PhaseErupting)
			{
				return true;
			}
			if (Sites[Index].Phase == PhaseWarning)
			{
				if (Level != EHOLAIDifficulty::Easy || float(Sites[Index].SecondsToErupt) <= Data.EasyLateSeconds)
				{
					return true;
				}
			}
		}
		return false;
	}

	// The slot's sites as the world gives them now (empty without the Catastrophe option, on a client or in a map without site).
	TArray<FHOLVolcanoSiteView> ReadSites()
	{
		TArray<FHOLVolcanoSiteView> Sites;
		const int Count = HOLVolcano::GetSiteCount();
		for (int Index = 0; Index < Count; Index++)
		{
			Sites.Add(HOLVolcano::GetSiteView(Index));
		}
		return Sites;
	}
}
