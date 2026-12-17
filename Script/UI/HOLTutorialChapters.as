// The scripted tutorial (D1063 form 1, D1064, D1065, prio:311 of Docs/GDD/Systemes/15_Interface/Tutoriel.md), script only.
// RULES (pure, tested without a match, HOLTutorialChapters_Test.as): an ordered list of chapters, each a title, a short instruction and the
// conditions of the objectives engine (HOLTutorialObjectives.as) that close it, all of them, read against the state at the chapter's start
// (IsMetSince: the camera's gesture, what was gathered, built or trained since). One chapter at most is closed per read (never skipped), the
// next one starts from that state; finished when all are closed. Lot 1: camera and selection, gathering, building, training. Lot 2 appends its
// chapters to Chapters() (tier passage, combat with the scripted AI, hero and duel) and may add condition kinds; nothing else changes.
// LAUNCH: hol.Tutorial.Start (and the Learn screen's "Tutoriel" entry) writes the fixed configuration (1 against 1, the Dawn Order, D1065,
// against an AI of the Initiation level, which does not attack before hol.AI.InitiationAttackDelay) to Saved/Tutorial/Tutorial.json and runs
// the guided skirmish's launch line (hol.UI.NewGame.Launch <file>): one launch path. MARK: the launch sets a flag of the game instance
// (UHOLTutorialSession, kept across the travel); the guided skirmish's launch clears it; a match with an Initiation AI and the flag is the
// scripted tutorial (HOLGameScreenScript.as RefreshTutorialObjectives then shows the chapters panel instead of the objectives panel).
// MAP (D1066): Plain at the small size, as the guided skirmish, in lot 1; lot 2 draws a dedicated map OUTSIDE the table (a map of the table
// is listed by the New game screen and the lobbies and needs its five sizes; UHOLNewGameScreen::SetConfig keeps only the table's maps, so lot 2
// needs a small C++ exception there); MapPath is the one line to change.

// One chapter: a title, a short instruction, the conditions that close it (all of them).
struct FHOLTutorialChapter
{
	FName Key;
	FText Title;
	FText Instruction;
	TArray<FHOLTutorialObjective> Conditions;
}

// Where the player is: the current chapter (= Num when finished) and the state read when it began (its conditions count from there).
struct FHOLTutorialChapterProgress
{
	int Current = 0;
	bool bStarted = false;
	FHOLTutorialState Start;
}

// The flag of a launch by the tutorial, kept by the game instance across the travel to the match.
class UHOLTutorialSession : UScriptGameInstanceSubsystem
{
	bool bStartedByTheTutorial = false;
}

namespace HOLTutorialChapters
{
	// ---- The chapters of lot 1 ----

	FHOLTutorialChapter MakeChapter(FName Key, TArray<FHOLTutorialObjective> Conditions)
	{
		FHOLTutorialChapter Chapter;
		Chapter.Key = Key;
		Chapter.Title = Text("Title_" + Key.ToString());
		Chapter.Instruction = Text("Instruction_" + Key.ToString());
		Chapter.Conditions = Conditions;
		return Chapter;
	}

	// The camera's gesture that counts: 15 m (or a turn of HOLTutorialObjectives::CameraTurnDegrees).
	int CameraMetres() { return 15; }

	TArray<FHOLTutorialChapter> Chapters()
	{
		TArray<FHOLTutorialChapter> List;

		TArray<FHOLTutorialObjective> CameraAndSelection;
		CameraAndSelection.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindCamera(), NAME_None, CameraMetres(), FText()));
		CameraAndSelection.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindUnitsSelected(), NAME_None, 1, FText()));
		List.Add(MakeChapter(n"CameraAndSelection", CameraAndSelection));

		// Three Peasants on the food, and 100 food more in stock than when the chapter began.
		TArray<FHOLTutorialObjective> Gathering;
		Gathering.Add(HOLTutorialObjectives::MakeSince(HOLTutorialObjectives::KindResource(), n"Food", 100, FText()));
		Gathering.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindGatherers(), n"Food", 3, FText()));
		List.Add(MakeChapter(n"Gathering", Gathering));

		// One finished House more (Tools/Data/BuildingTypes.csv House, "Maison", 50 wood).
		TArray<FHOLTutorialObjective> Building;
		Building.Add(HOLTutorialObjectives::MakeSince(HOLTutorialObjectives::KindBuilding(), n"House", 1, FText()));
		List.Add(MakeChapter(n"Building", Building));

		// Three Peasants more (Tools/Data/UnitTypes.csv Peasant, faction Dawn, trained at the Forum for 50 food).
		TArray<FHOLTutorialObjective> Training;
		Training.Add(HOLTutorialObjectives::MakeSince(HOLTutorialObjectives::KindUnit(), n"Peasant", 3, FText()));
		List.Add(MakeChapter(n"Training", Training));
		return List;
	}

	// ---- The rules ----

	bool IsChapterMet(const FHOLTutorialChapter& Chapter, const FHOLTutorialState& State, const FHOLTutorialState& Start)
	{
		if (Chapter.Conditions.Num() == 0)
			return false;
		for (int Index = 0; Index < Chapter.Conditions.Num(); Index++)
		{
			if (!HOLTutorialObjectives::IsMetSince(Chapter.Conditions[Index], State, Start))
				return false;
		}
		return true;
	}

	// The first read takes the start; then the current chapter closes when all its conditions are met, and the next one starts from this
	// state. At most one chapter per read. Returns true when a chapter was closed.
	bool Advance(const TArray<FHOLTutorialChapter>& List, FHOLTutorialChapterProgress& Progress, const FHOLTutorialState& State)
	{
		if (!Progress.bStarted)
		{
			Progress.Start = State;
			Progress.bStarted = true;
			return false;
		}
		if (IsFinished(List, Progress) || !IsChapterMet(List[Progress.Current], State, Progress.Start))
			return false;
		Progress.Current++;
		Progress.Start = State;
		return true;
	}

	// The chapter Key is the current one, or one before it (the AI follows them, HOLAITutorial.as).
	bool IsAtOrPast(const TArray<FHOLTutorialChapter>& List, const FHOLTutorialChapterProgress& Progress, FName Key)
	{
		return false;
	}

	bool IsAt(const TArray<FHOLTutorialChapter>& List, const FHOLTutorialChapterProgress& Progress, FName Key)
	{
		return false;
	}

	// The development jump (hol.Tutorial.Chapter <n>, 1 = the first chapter): chapter n now, its start taken from State.
	void JumpTo(const TArray<FHOLTutorialChapter>& List, FHOLTutorialChapterProgress& Progress, int Number, const FHOLTutorialState& State)
	{
	}

	bool IsFinished(const TArray<FHOLTutorialChapter>& List, const FHOLTutorialChapterProgress& Progress)
	{
		return Progress.Current >= List.Num();
	}

	// "Tutorial chapter 2/4 Gathering" for the journal and hol.HUD.Report.
	FString Describe(const TArray<FHOLTutorialChapter>& List, const FHOLTutorialChapterProgress& Progress)
	{
		if (IsFinished(List, Progress))
			return f"Tutorial: all {List.Num()} chapters done";
		return f"Tutorial chapter {Progress.Current + 1}/{List.Num()} " + List[Progress.Current].Key.ToString();
	}

	// ---- The texts: French source (NSLOCTEXT, namespace HOLTutorialChapters, gathered from Script/), English and Japanese in
	// Content/Localization/Game/{en,ja}/Game.po (Tools/Localization/fill_po.py). One line per key: the gather reads the literals. ----

	FText Text(const FString& Key)
	{
		if (Key == "Counter") return NSLOCTEXT("HOLTutorialChapters", "Counter", "Tutoriel : chapitre {0} / {1}");
		if (Key == "DoneTitle") return NSLOCTEXT("HOLTutorialChapters", "DoneTitle", "Tutoriel terminé");
		if (Key == "DoneText") return NSLOCTEXT("HOLTutorialChapters", "DoneText", "Vous connaissez les bases : récolter, construire, former. Continuez la partie librement.");
		if (Key == "Title_CameraAndSelection") return NSLOCTEXT("HOLTutorialChapters", "Title_CameraAndSelection", "Caméra et sélection");
		if (Key == "Instruction_CameraAndSelection") return NSLOCTEXT("HOLTutorialChapters", "Instruction_CameraAndSelection", "Déplacez la caméra : poussez la souris contre un bord de l'écran ou tournez la molette. Puis choisissez vos paysans d'un clic gauche ou d'un rectangle.");
		if (Key == "Title_Gathering") return NSLOCTEXT("HOLTutorialChapters", "Title_Gathering", "Récolte");
		if (Key == "Instruction_Gathering") return NSLOCTEXT("HOLTutorialChapters", "Instruction_Gathering", "Paysans choisis, faites un clic droit sur des buissons de baies : envoyez 3 paysans à la nourriture et amassez 100 nourriture.");
		if (Key == "Title_Building") return NSLOCTEXT("HOLTutorialChapters", "Title_Building", "Construction");
		if (Key == "Instruction_Building") return NSLOCTEXT("HOLTutorialChapters", "Instruction_Building", "Choisissez un paysan, puis la Maison dans la grille en bas de l'écran, et posez-la sur le sol. Attendez qu'elle soit finie : les maisons logent votre population.");
		if (Key == "Title_Training") return NSLOCTEXT("HOLTutorialChapters", "Title_Training", "Formation");
		if (Key == "Instruction_Training") return NSLOCTEXT("HOLTutorialChapters", "Instruction_Training", "Choisissez le Forum et formez 3 paysans : chacun de plus récoltera pour vous.");
		return FText::FromString("");
	}

	FText CounterText(int Shown, int Count)
	{
		return FText::Format(Text("Counter"), FText::FromString(f"{Shown}"), FText::FromString(f"{Count}"));
	}

	// "Namespace,Key" of every text, for the translation test.
	TArray<FString> TextContexts()
	{
		TArray<FString> Contexts;
		Contexts.Add("HOLTutorialChapters,Counter");
		Contexts.Add("HOLTutorialChapters,DoneTitle");
		Contexts.Add("HOLTutorialChapters,DoneText");
		const TArray<FHOLTutorialChapter> List = Chapters();
		for (int Index = 0; Index < List.Num(); Index++)
		{
			Contexts.Add("HOLTutorialChapters,Title_" + List[Index].Key.ToString());
			Contexts.Add("HOLTutorialChapters,Instruction_" + List[Index].Key.ToString());
		}
		return Contexts;
	}

	// ---- The launch (hol.Tutorial.Start, the Learn screen's Tutorial entry) and the mark of a scripted tutorial ----

	// Plain, small size (D1066, lot 1): the one line to change for the dedicated map of lot 2.
	FString MapPath() { return "/Game/Maps/Plain.Plain"; }

	// 1 against 1 on the small map, the Dawn Order (D1065) against the Dawn Order at the Initiation level (HOLAIInitiation.as).
	FString ConfigJson()
	{
		return "{ \"map\": \"" + MapPath() + "\", \"mapSize\": \"Small\", \"slots\": [ "
			+ "{ \"state\": \"Human\", \"faction\": \"DawnOrder\", \"colorIndex\": 0 }, "
			+ "{ \"state\": \"AI\", \"faction\": \"DawnOrder\", \"colorIndex\": 1, \"difficulty\": \"Initiation\" } ] }";
	}

	FString ConfigPath()
	{
		return FPaths::ConvertRelativePathToFull(FPaths::ProjectSavedDir() + "Tutorial/Tutorial.json");
	}

	void SetStartedByTheTutorial(bool bStarted)
	{
		UHOLTutorialSession Session = UHOLTutorialSession::Get();
		if (Session != nullptr)
			Session.bStartedByTheTutorial = bStarted;
	}

	bool IsStartedByTheTutorial()
	{
		UHOLTutorialSession Session = UHOLTutorialSession::Get();
		return Session != nullptr && Session.bStartedByTheTutorial;
	}

	// The configuration file written (the guided skirmish's writer), the flag set, the launch line to run (empty: the file could not be
	// written). hol.Tutorial.Start and the Learn screen both go through it.
	FString PrepareLaunch()
	{
		const FString Path = ConfigPath();
		if (!HOLTutorialGuidedSkirmish::WriteConfig(ConfigJson(), Path))
		{
			Log(n"LogHOLUI", "hol.Tutorial.Start: cannot write the configuration file");
			return "";
		}
		SetStartedByTheTutorial(true);
		Log(n"LogHOLUI", f"hol.Tutorial.Start: launching {Path}");
		return HOLTutorialGuidedSkirmish::LaunchLine(Path);
	}

	void Start()
	{
		const FString Line = PrepareLaunch();
		if (!Line.IsEmpty())
			System::ExecuteConsoleCommand(Line);
	}

	// The scripted tutorial: launched by it (the flag) and played against an Initiation AI (a guided match, HOLTutorialGuidedSkirmish).
	bool IsScriptedMatch(const TArray<int>& SlotLevels, int LocalSlot, bool bStartedByTheTutorial)
	{
		return bStartedByTheTutorial && HOLTutorialGuidedSkirmish::IsGuidedMatch(SlotLevels, LocalSlot);
	}
}

// The chapters panel: the objectives panel's frame (UHOLTutorialObjectivesPanel::BuildFrame), the chapter's title, its instruction and
// "Tutoriel : chapitre n / N"; at the end "Tutoriel terminé". Built by HOLGameScreenScript.as in a scripted tutorial, read twice a second.
class UHOLTutorialChaptersPanel : UHOLTutorialObjectivesPanel
{
	TArray<FHOLTutorialChapter> Chapters;
	FHOLTutorialChapterProgress ChapterProgress;

	void BuildChapters(UHOLScriptScreen InScreen, UOverlay Frame, TArray<FHOLTutorialChapter> InChapters)
	{
		Chapters = InChapters;
		ChapterProgress = FHOLTutorialChapterProgress();
		BuildFrame(InScreen, Frame);
		DrawChapter();
	}

	void TickChapters(const FHOLTutorialState& State)
	{
		if (HOLTutorialChapters::Advance(Chapters, ChapterProgress, State))
			DrawChapter();
	}

	void DrawChapter()
	{
		const bool bDone = HOLTutorialChapters::IsFinished(Chapters, ChapterProgress);
		const int Shown = Math::Min(ChapterProgress.Current + 1, Chapters.Num());
		Title.SetText(bDone ? HOLTutorialChapters::Text("DoneTitle") : Chapters[ChapterProgress.Current].Title);
		Current.SetText(bDone ? HOLTutorialChapters::Text("DoneText") : Chapters[ChapterProgress.Current].Instruction);
		Current.SetColorAndOpacity(bDone ? UHOLScriptScreen::GetAccentColor() : FLinearColor::White);
		Counter.SetText(HOLTutorialChapters::CounterText(Shown, Chapters.Num()));
		LastLine = HOLTutorialChapters::Describe(Chapters, ChapterProgress);
		UHOLGameMenuScreen::MenuLog(LastLine);
	}
}

void HOLTutorialStartCommand(const TArray<FString>& Args)
{
	HOLTutorialChapters::Start();
}

const FConsoleCommand HOLTutorialStartConsole("hol.Tutorial.Start", n"HOLTutorialStartCommand");
