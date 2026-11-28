// The numbers of the Legions' L9 building effects (D933, Q-legions-l9-valeurs = A and A, LegionsInProgress.md). ONE source (D839): a constant
// of a file is not visible from another file, so each value is a function of the namespace; Tools/Data/ValueSheet.csv points at each of
// them (locator on the `return`). Nothing here decides a rule: the rules are HOLPitEffectRules (Pit, shared registry), HOLBloodAltar and
// HOLNecroTower; they take these values as parameters. Tested in Script/Tests/HOLLegionsValues_Test.as.
namespace HOLLegionsValues
{
	// Blood Altar (tier 1): corpses last PercentMore longer inside RadiusCm (cm) of a standing Altar, never stacked.
	int AltarCorpsePercentMore()
	{
		return 0;
	}

	int AltarRadiusCm()
	{
		return 0;
	}

	// Damned Pit (tier 2): the Damned Warrior costs PercentOff less, its rage lasts PercentMore longer, while one Pit stands, never stacked.
	int PitWarriorCostPercentOff()
	{
		return 0;
	}

	int PitRagePercentMore()
	{
		return 0;
	}

	// Necromancers' Tower (tier 2 technology): the raise is PercentFaster quicker, the curses PercentMore stronger.
	int TowerRaisePercentFaster()
	{
		return 0;
	}

	int TowerCursePercentMore()
	{
		return 0;
	}
}
