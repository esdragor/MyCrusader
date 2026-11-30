// What the AI does with the Dawn's Field Chapel (Priorite_Socle point 6, ELROND-1455): when it places one. STUB (red first, ELROND-1455): the rule
// refuses everything; the real rule comes in the next commit.
struct FHOLAIChapelSettings
{
	// How many Field Chapels (finished or under way) the AI wants.
	int Max = 1;
}

namespace HOLAIChapel
{
	bool WantsChapel(const FHOLAIChapelSettings& Rule, EHOLFaction Faction, const FHOLSpecializationView& Spec, int Chapels, bool bHasCentre, int WoodStock, int WoodCost)
	{
		return false;
	}
}
