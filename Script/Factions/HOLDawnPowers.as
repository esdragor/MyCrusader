// The Dawn's power book rows (D859, step 1b; AubeInProgress.md): the table the power book rule (HOLPowerBook::StateOf) and the
// gauge rule (HOLFactionResource::TrySpend) read. ONE source (D839). bEffectCoded stays false: the Sacred Light has no coded
// effect yet, the book shows it "Soon" (D601) until the effect exists. MinTier: not decided, the default 0 is kept.
// Tested in Script/Tests/HOLDawnPowers_Test.as.
const FConsoleVariable CVar_DawnReinforcements("hol.Dawn.Reinforcements", 0);

namespace HOLDawnPowers
{
	// D890 (2026-11-23): the Sacred Light's cast range from the caster's origin is its OWN 1200 cm (12 m), a line apart from the Seal's
	// 800 cm (the LightSeal row of the unit ability table). Read by HOLFactionPowerCast::Decide. Tested: Test_SacredLightRangeIs1200.
	int SacredLightRangeCm()
	{
		return 1200;
	}

	// The book as the game reads it: the Dawn's Reinforcements row is added only when hol.Dawn.Reinforcements is not 0 (default 0, so
	// the player's book is unchanged until the values are decided, Retours/Q-aube-renforts-valeurs-0932e.md).
	TArray<FHOLPowerRow> Rows()
	{
		return RowsWith(CVar_DawnReinforcements.GetInt() != 0);
	}

	// Pure form of Rows(): tests pass the switch instead of touching the console variable.
	TArray<FHOLPowerRow> RowsWith(bool bReinforcements)
	{
		TArray<FHOLPowerRow> Result;
		FHOLPowerRow SacredLight;
		SacredLight.Key = "SacredLight";
		SacredLight.Cost = 25;
		SacredLight.CooldownMs = 20000;
		// S1-b: the Sacred Light now has a coded effect (HOLZoneEffect::StartSacredLight, cast by ServerCastFactionPower).
		SacredLight.bEffectCoded = true;
		Result.Add(SacredLight);
		if (bReinforcements)
		{
			// Default A of Retours/Q-aube-renforts-valeurs-0932e.md (not decided yet): 60 Honor, 120 s, tier 2. bEffectCoded stays false:
			// the order, the light column and the Knights' arrival are C++ still to do, the book shows it "Soon" (D601).
			// The squad rule is HOLDawnReinforcements (CanCall); the squad size is not a book column.
			FHOLPowerRow Reinforcements;
			Reinforcements.Key = "DawnReinforcements";
			Reinforcements.Cost = 60;
			Reinforcements.CooldownMs = 120000;
			Reinforcements.MinTier = 2;
			Reinforcements.bEffectCoded = false;
			Result.Add(Reinforcements);
		}
		return Result;
	}
}
