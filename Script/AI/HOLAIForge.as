// What the AI does with the Forge (prio:253 (2), D696, FARAMIR-V4A): when it builds one. Until now the AI built no Forge at all (no `Forge` in
// HOLAIBrain.as), so the Forge technologies of HOLAITech.as (attack and armour lines) stayed passed over in a match. D696: Normal and Hard do
// everything, Easy does almost nothing but "the Forge only": every level builds ONE Forge. Pure choice, tested alone in script (HOLAIForge_Test.as);
// the brain reads the summary and calls it (HOLAIBrain::ThinkForgeBuild), as for the Watch Tower (HOLAITower.as, whose shape this follows).
// The numbers stay PROVISIONAL, one setting each.

struct FHOLAIForgeSettings
{
	// How many Forges (finished or under way) the AI wants, whatever the level: one (D696).
	int Max = 1;

	// The tier from which it builds one (the Forge is an age 1 building, BuildingTypes.csv).
	int BuildTier = 1;
}

namespace HOLAIForge
{
	// How many Forges the slot has, finished or under way.
	int CountForges(const FHOLAISummary& Summary)
	{
		int Forges = 0;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			if (Summary.Buildings[Index].TypeName == n"Forge")
			{
				Forges++;
			}
		}
		return Forges;
	}

	// Whether the slot places its Forge now: fewer than Max (finished or under way), the tier open, a centre to build around, the wood to pay.
	bool WantsForge(const FHOLAIForgeSettings& Rule, const FHOLAISummary& Summary, int WoodCost)
	{
		return Summary.bHasCentre && Summary.Tier >= Rule.BuildTier && CountForges(Summary) < Rule.Max && Summary.Wood.Stock >= WoodCost;
	}
}
