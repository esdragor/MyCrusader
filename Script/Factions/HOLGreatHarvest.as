// GALADRIEL-V4A (D681 (2), D36, D55; Docs/GDD/Factions/LegionsNoires/SeigneurDamne.md, "Grande Moisson"): the SELECTION rule of the Damned Lord's level 10 ultimate, pure script.
// In the announced zone the ORDINARY enemy units under ~25 % of their health are EXECUTED (heroes never: D37, D57); the caller (the later kit of the Damned Lord, D681 (2))
// passes the health of the enemies of the zone and applies the executions. Nothing here reads the world. Tested in Script/Tests/HOLGreatHarvest_Test.as.
// Not written here, still to decide (Retours/Q-grande-moisson-valeurs-V4A.md): the health the Lord regains per execution, the Moisson stacks set to the maximum, the elite units.
const FConsoleVariable CVar_GreatHarvestPercent("hol.DamnedLord.GreatHarvestPercent", 25);

namespace HOLGreatHarvest
{
	// The share of health (in percent of the maximum) under which an ordinary enemy is executed; "~25 %" of the fiche, one line to change (hol.DamnedLord.GreatHarvestPercent).
	int ThresholdPercent()
	{
		return Math::Min(100, Math::Max(0, CVar_GreatHarvestPercent.GetInt()));
	}

	// One target: executed when it is alive, is not a hero, and its health is STRICTLY under the threshold share of its maximum.
	bool IsExecuted(float Health, float MaxHealth, bool bIsHero)
	{
		if (bIsHero || MaxHealth <= 0.f || Health <= 0.f)
			return false;
		return Health * 100.f < MaxHealth * float(ThresholdPercent());
	}

	// The whole zone: one answer per target (health, maximum and hero flag are parallel lists); a target without a maximum or a flag is left alone.
	TArray<bool> Plan(const TArray<float>& Health, const TArray<float>& MaxHealth, const TArray<bool>& IsHero)
	{
		TArray<bool> Executed;
		for (int I = 0; I < Health.Num(); I++)
		{
			const bool bKnown = I < MaxHealth.Num() && I < IsHero.Num();
			Executed.Add(bKnown && IsExecuted(Health[I], MaxHealth[I], IsHero[I]));
		}
		return Executed;
	}

	// How many the plan executes (the Lord's heal and the Moisson count follow it).
	int CountOf(const TArray<bool>& Executed)
	{
		int Count = 0;
		for (int I = 0; I < Executed.Num(); I++)
		{
			if (Executed[I])
				Count++;
		}
		return Count;
	}
}
