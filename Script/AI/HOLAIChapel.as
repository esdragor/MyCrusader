// What the AI does with the Dawn's Field Chapel (Priorite_Socle point 6, ELROND-1455): when it places one. Until now no AI script named FieldChapel, so
// an AI seat that held the Chapelle de campagne lane (option B of tier 1, HOLSpecBuildingUnlock.as) never built the building. Pure choice, tested alone in
// script (HOLAIChapel_Test.as); the brain reads the summary and the seat's specialization read and calls it (HOLAIBrain::ThinkChapelBuild), as for the Watch
// Tower (HOLAITower.as, whose shape this follows). The lane is read through HOLSpecBuildingUnlock::CanBuild, the gate the server applies to a placement,
// so the AI never asks for an order the server refuses. WHETHER the AI chooses option B at tier 1 is not decided here (Retours\Q-ai-chapelle-1455.md):
// without the lane this rule never asks for a Chapel, and the AI that never picks it behaves as before.
struct FHOLAIChapelSettings
{
	// How many Field Chapels (finished or under way) the AI wants: one (PROVISIONAL, one setting).
	int Max = 1;
}

namespace HOLAIChapel
{
	// Whether the slot places a Field Chapel now: the seat's lane opens it, it has fewer than Max (finished or under way), a centre to build around, the wood to pay.
	bool WantsChapel(const FHOLAIChapelSettings& Rule, EHOLFaction Faction, const FHOLSpecializationView& Spec, int Chapels, bool bHasCentre, int WoodStock, int WoodCost)
	{
		return bHasCentre && Chapels < Rule.Max && WoodStock >= WoodCost && HOLSpecBuildingUnlock::CanBuild(n"FieldChapel", Spec, Faction);
	}
}
