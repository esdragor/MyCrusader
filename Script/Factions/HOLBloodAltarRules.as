// Legions L9, tier 1 choice "Blood Altar" (GDD 13.3, D126, LQ-14), pure rule: corpses last longer inside the radius of a standing
// Altar, never stacked. Several Altars may stand; the percentage maths is the shared building-effect rule (HOLPitEffectRules.as), this
// file only decides which Altars are near. The radius and the percentage are the caller's inputs (L9 values, Retours/Q-legions-l9-valeurs.md).
// Not here: the anti-rush placement refusal (already C++, HOLConstructionRules AntiRushRadius) and the Altar's production (data / C++).
// Tested in Script/Tests/HOLBloodAltarRules_Test.as.
namespace HOLBloodAltar
{
	// A corpse's lifetime with the Altars: BaseMs lengthened once by PercentMore when at least one Altar of the list is within Radius
	// (inclusive) of the corpse, whatever the number of Altars near. Altars = the positions of the standing Altars of the owner.
	int CorpseLifetimeMs(const TArray<FVector2D>& Altars, FVector2D Corpse, int BaseMs, int PercentMore, double Radius)
	{
		// One shared rule: a registry with an entry per Altar that reaches the corpse; ScaledDurationMs lengthens once whatever the count.
		FHOLPitRegistry Near;
		for (int Index = 0; Index < Altars.Num(); Index++)
		{
			const double Dx = Altars[Index].X - Corpse.X;
			const double Dy = Altars[Index].Y - Corpse.Y;
			if (Dx * Dx + Dy * Dy <= Radius * Radius)
			{
				HOLPitEffectRules::Built(Near, 0, Index);
			}
		}
		return HOLPitEffectRules::ScaledDurationMs(Near, 0, BaseMs, PercentMore);
	}
}
