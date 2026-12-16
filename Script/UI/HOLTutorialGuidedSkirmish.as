// The guided skirmish (D1063 form 3, D1064, prio:310 of Docs/GDD/Systemes/15_Interface/Tutoriel.md), script only.
// RULES (pure, tested without a match, HOLTutorialGuidedSkirmish_Test.as): the objectives of a typical game, in order, for the
// objectives engine (HOLTutorialObjectives.as): Peasants, resources, a building, the tier passage, an army, the victory.
// RED STUB (INTEG-IAINIT-1800): the launch (hol.Tutorial.GuidedSkirmish) and the "guided game" mark are stubs, the tests below fail.

namespace HOLTutorialGuidedSkirmish
{
	// The type labels shown in the objectives (fr source, en / ja in Content/Localization/Game).
	FText PeasantLabel() { return NSLOCTEXT("HOLTutorialGuidedSkirmish", "Peasants", "paysans"); }
	FText FoodLabel() { return NSLOCTEXT("HOLTutorialGuidedSkirmish", "Food", "nourriture"); }
	FText HouseLabel() { return NSLOCTEXT("HOLTutorialGuidedSkirmish", "House", "maison"); }
	FText SoldierLabel() { return NSLOCTEXT("HOLTutorialGuidedSkirmish", "Halberdiers", "hallebardiers"); }

	// The list of a typical game (the numbers are small: the first steps of a new player).
	TArray<FHOLTutorialObjective> Objectives()
	{
		TArray<FHOLTutorialObjective> List;
		List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindUnit(), n"Peasant", 8,
			HOLTutorialObjectives::UnitText(8, PeasantLabel())));
		List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindResource(), n"Food", 200,
			HOLTutorialObjectives::ResourceText(200, FoodLabel())));
		List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindBuilding(), n"House", 1,
			HOLTutorialObjectives::BuildingText(1, HouseLabel())));
		// The age is the slot's tier (HOLTutorialStateRead: FHOLAISummary::Tier): the first passage reaches tier 1.
		List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindAge(), NAME_None, 1,
			HOLTutorialObjectives::AgeText(1)));
		List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindUnit(), n"Halberdier", 5,
			HOLTutorialObjectives::UnitText(5, SoldierLabel())));
		List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindEnemyDefeated(), NAME_None, 1,
			HOLTutorialObjectives::EnemyDefeatedText()));
		return List;
	}

	// ---- The launch and the mark of a guided game: stubs ----
	FString ConfigJson() { return ""; }
	FString ConfigPath() { return ""; }
	FString LaunchLine(FString Path) { return ""; }
	bool PrepareConfigFile(FString& OutPath) { return false; }
	void Start() {}
	bool IsGuidedLevel(int Code) { return false; }
	bool IsGuidedMatch(const TArray<int>& SlotLevels, int LocalSlot) { return false; }
	float ReadIntervalSeconds() { return 0.0; }
	bool ReadDue(float Now, float LastRead) { return false; }
}
