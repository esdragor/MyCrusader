// The guided skirmish (D1063 form 3, D1064, prio:310 of Docs/GDD/Systemes/15_Interface/Tutoriel.md), script only.
// RULES (pure, tested without a match, HOLTutorialGuidedSkirmish_Test.as): the objectives of a typical game, in order, for the
// objectives engine (HOLTutorialObjectives.as): Peasants, resources, a building, an army, the tier passage, the victory.
// LAUNCH (INTEG-IAINIT-1800, script only): the console command hol.Tutorial.GuidedSkirmish starts the fixed configuration; the mark of a guided
// game (an AI slot of the Initiation level) shows the objectives panel in the match (HOLGameScreenScript.as).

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
		List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindUnit(), n"Halberdier", 5,
			HOLTutorialObjectives::UnitText(5, SoldierLabel())));
		// The age is the slot's tier (HOLTutorialStateRead: FHOLAISummary::Tier): the first passage reaches tier 1. It is the hero's level 3
		// (600 XP, AHOLGameState::GetTier), brought by buildings and fights, so it comes after the army: the list is sequential and the panel
		// shows the current objective only (before the army, the XP would hide it), like the last chapter of the scripted tutorial.
		List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindAge(), NAME_None, 1,
			HOLTutorialObjectives::AgeText(1)));
		List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindEnemyDefeated(), NAME_None, 1,
			HOLTutorialObjectives::EnemyDefeatedText()));
		return List;
	}

	// ---- The launch (hol.Tutorial.GuidedSkirmish) and the mark of a guided game ----
	// One launch path: the command writes the fixed configuration to a file and gives it to the existing hol.UI.NewGame.Launch <file> (the New game
	// screen's own Launch, Dev/HOLUIOpen.cpp); no C++ here, no second way to start a match. It starts from the menu, as the New game screen does.

	// 1 against 1 on the small map (two places), the Dawn Order against an AI of the Initiation level (HOLAIInitiation.as). The Initiation level
	// is never offered by the New game screen: it only comes from here, which is what marks a guided game (IsGuidedMatch). The seed, the
	// starting peasants and the options are the game's own (the places are the map's, slot i at place i).
	FString ConfigJson()
	{
		return "{ \"map\": \"/Game/Maps/Plain.Plain\", \"mapSize\": \"Small\", \"slots\": [ "
			+ "{ \"state\": \"Human\", \"faction\": \"DawnOrder\", \"colorIndex\": 0 }, "
			+ "{ \"state\": \"AI\", \"faction\": \"DawnOrder\", \"colorIndex\": 1, \"difficulty\": \"Initiation\" } ] }";
	}

	FString ConfigPath()
	{
		return FPaths::ConvertRelativePathToFull(FPaths::ProjectSavedDir() + "Tutorial/GuidedSkirmish.json");
	}

	// The path in quotes: a project folder may hold spaces (the console command reads quoted words as one).
	FString LaunchLine(FString Path)
	{
		return "hol.UI.NewGame.Launch \"" + Path + "\"";
	}

	// A configuration written to its file (the guided skirmish's and the scripted tutorial's, HOLTutorialChapters::PrepareLaunch).
	bool WriteConfig(FString Json, FString Path)
	{
		return FFileHelper::SaveStringToFile(Json, Path, FFileHelper::EEncodingOptions::ForceUTF8WithoutBOM);
	}

	bool PrepareConfigFile(FString& OutPath)
	{
		OutPath = ConfigPath();
		return WriteConfig(ConfigJson(), OutPath);
	}

	// The configuration file written, the launch line to run (empty: the file could not be written). Start and the Learn screen's
	// "Escarmouche guidée" entry (HOLLearnScreen.as) both go through it: one launch path.
	FString PrepareLaunch()
	{
		FString Path;
		if (!PrepareConfigFile(Path))
		{
			Log(n"LogHOLUI", "hol.Tutorial.GuidedSkirmish: cannot write the configuration file");
			return "";
		}
		// Not the scripted tutorial: its flag cleared (the same Initiation AI plays both, HOLTutorialChapters::IsScriptedMatch).
		HOLTutorialChapters::SetStartedByTheTutorial(false);
		Log(n"LogHOLUI", f"hol.Tutorial.GuidedSkirmish: launching {Path}");
		return LaunchLine(Path);
	}

	void Start()
	{
		const FString Line = PrepareLaunch();
		if (!Line.IsEmpty())
			System::ExecuteConsoleCommand(Line);
	}

	// The mark of a guided game: a slot other than mine plays the Initiation level (GetSlotLevel: -1 for a slot that is no AI).
	bool IsGuidedLevel(int Code)
	{
		return Code == int(EHOLAIDifficulty::Initiation);
	}

	bool IsGuidedMatch(const TArray<int>& SlotLevels, int LocalSlot)
	{
		for (int Slot = 0; Slot < SlotLevels.Num(); Slot++)
		{
			if (Slot != LocalSlot && IsGuidedLevel(SlotLevels[Slot]))
				return true;
		}
		return false;
	}

	TArray<int> ReadSlotLevels()
	{
		TArray<int> Levels;
		for (int Slot = 0; Slot < 8; Slot++)
			Levels.Add(HOLAITools::GetSlotLevel(Slot));
		return Levels;
	}

	// The panel reads the match (a summary of the slot) twice a second, not each frame; a clock that went back (a new match) reads at once.
	float ReadIntervalSeconds() { return 0.5; }

	bool ReadDue(float Now, float LastRead)
	{
		return Now < LastRead || Now - LastRead >= ReadIntervalSeconds();
	}
}

void HOLTutorialGuidedSkirmishCommand(const TArray<FString>& Args)
{
	HOLTutorialGuidedSkirmish::Start();
}

const FConsoleCommand HOLTutorialGuidedSkirmishConsole("hol.Tutorial.GuidedSkirmish", n"HOLTutorialGuidedSkirmishCommand");
