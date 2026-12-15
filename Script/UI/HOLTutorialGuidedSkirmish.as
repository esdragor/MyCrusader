// The guided skirmish (D1063 form 3, D1064, prio:310 of Docs/GDD/Systemes/15_Interface/Tutoriel.md), script only.
// RULES (pure, tested without a match, HOLTutorialGuidedSkirmish_Test.as): the objectives of a typical game, in order, for the
// objectives engine (HOLTutorialObjectives.as): Peasants, resources, a building, the tier passage, an army, the victory.
// Not launched yet: the console command and the panel in the match need the launch of a fixed configuration (see the report FARAMIR-1710).

namespace HOLTutorialGuidedSkirmish
{
	// The type labels shown in the objectives (fr source, en / ja in Content/Localization/Game).
	FText PeasantLabel() { return NSLOCTEXT("HOLTutorialGuidedSkirmish", "Peasants", "paysans"); }
	FText FoodLabel() { return NSLOCTEXT("HOLTutorialGuidedSkirmish", "Food", "nourriture"); }
	FText WoodLabel() { return NSLOCTEXT("HOLTutorialGuidedSkirmish", "Wood", "bois"); }
	FText HouseLabel() { return NSLOCTEXT("HOLTutorialGuidedSkirmish", "House", "maison"); }
	FText SoldierLabel() { return NSLOCTEXT("HOLTutorialGuidedSkirmish", "Spearmen", "lanciers"); }

	// The list of a typical game (the numbers are small: the first steps of a new player).
	TArray<FHOLTutorialObjective> Objectives()
	{
		// RED STUB (FARAMIR-1710): no objective yet.
		TArray<FHOLTutorialObjective> List;
		return List;
	}
}
