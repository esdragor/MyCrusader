// Tutorial, the player's objectives engine (D1063 forms 1 and 3, prio:309 of Docs/GDD/Systemes/15_Interface/Tutoriel.md), script only.
// RULES (pure, tested without a match, HOLTutorialObjectives_Test.as): an ordered list of objectives, each with a localised text and a
// condition read on a game state handed in (FHOLTutorialState); a met objective moves to the next one; finished when all are met.
// The READING of the match (UHOLTutorialStateReader) fills FHOLTutorialState; the panel (UHOLTutorialObjectivesPanel) draws the list.
// Used by the guided skirmish (prio:310, the objectives panel) and the scripted tutorial (prio:311, HOLTutorialChapters.as: conditions read against
// the state at a chapter's start, IsMetSince: the camera's gesture, the units selected, the gatherers, counts since the start).

namespace HOLTutorialObjectives
{
	// Condition kinds as ints (a constant of a file is not visible from another one).
	int KindResource() { return 0; }      // resource Type at least Amount in stock
	int KindBuilding() { return 1; }      // at least Amount finished buildings of Type
	int KindUnit() { return 2; }          // at least Amount trained units of Type
	int KindAge() { return 3; }           // age Amount reached (1 = first age)
	int KindEnemyDefeated() { return 4; } // the enemy is defeated
	int KindDuelWon() { return 5; }       // at least Amount duels won
	// The scripted tutorial (prio:311, HOLTutorialChapters.as): read against the state at the chapter's start (IsMetSince).
	int KindCamera() { return 6; }        // the camera moved Amount metres, or turned CameraTurnDegrees, since the start
	int KindUnitsSelected() { return 7; } // the player has units selected
	int KindGatherers() { return 8; }     // at least Amount Peasants gather resource Type
	// The scripted tutorial's combat chapter (prio:311 lot 2): the AI's one wave fell back or ended (HOLAITutorial.as, UHOLTutorialSession).
	int KindWaveRepelled() { return 9; }

	// The turn of the camera that counts as a camera gesture, whatever the distance.
	float CameraTurnDegrees() { return 20.0; }
}

// One objective: its text and its condition.
struct FHOLTutorialObjective
{
	int Kind = 0;
	FName Type;
	int Amount = 1;
	FText Text;
	// Resource, building and unit counts measured from the chapter's start (IsMetSince): what the player gathered, built or trained since.
	bool bSinceStart = false;
}

// The game state the conditions read (filled by UHOLTutorialStateReader in a match, by hand in the tests).
struct FHOLTutorialState
{
	TMap<FName, int> Resources;
	TMap<FName, int> Buildings;
	TMap<FName, int> Units;
	int Age = 1;
	bool bEnemyDefeated = false;
	int DuelsWon = 0;
	// Peasants gathering each resource (FHOLAIResourceSummary::Peasants), keys as Resources.
	TMap<FName, int> Gatherers;
	// The local player's view (HOLTutorialStateRead::ReadViewer): units selected, the camera's place and yaw (degrees).
	bool bUnitsSelected = false;
	FVector CameraLocation = FVector::ZeroVector;
	float CameraYaw = 0.0;
	// The scripted tutorial's wave repelled (UHOLTutorialSession::bWaveRepelled, written by the AI's brain).
	bool bWaveRepelled = false;
}

// Where the player is in the list: the index of the current objective (= Num when finished).
struct FHOLTutorialProgress
{
	int Current = 0;
}

namespace HOLTutorialObjectives
{
	FHOLTutorialObjective Make(int Kind, FName Type, int Amount, FText Text)
	{
		FHOLTutorialObjective Objective;
		Objective.Kind = Kind;
		Objective.Type = Type;
		Objective.Amount = Amount;
		Objective.Text = Text;
		return Objective;
	}

	// An objective whose count is measured from the chapter's start (bSinceStart).
	FHOLTutorialObjective MakeSince(int Kind, FName Type, int Amount, FText Text)
	{
		FHOLTutorialObjective Objective = Make(Kind, Type, Amount, Text);
		Objective.bSinceStart = true;
		return Objective;
	}

	// The condition against the state at the chapter's start (Start): the camera's gesture, and the counts of a bSinceStart objective.
	bool IsMetSince(const FHOLTutorialObjective& Objective, const FHOLTutorialState& State, const FHOLTutorialState& Start)
	{
		if (Objective.Kind == KindCamera())
		{
			const float Metres = (State.CameraLocation - Start.CameraLocation).Size() / 100.0;
			return Metres >= float(Objective.Amount) || TurnDegrees(Start.CameraYaw, State.CameraYaw) >= CameraTurnDegrees();
		}
		if (Objective.bSinceStart)
		{
			if (Objective.Kind == KindResource())
				return CountOf(State.Resources, Objective.Type) - CountOf(Start.Resources, Objective.Type) >= Objective.Amount;
			if (Objective.Kind == KindBuilding())
				return CountOf(State.Buildings, Objective.Type) - CountOf(Start.Buildings, Objective.Type) >= Objective.Amount;
			if (Objective.Kind == KindUnit())
				return CountOf(State.Units, Objective.Type) - CountOf(Start.Units, Objective.Type) >= Objective.Amount;
		}
		return IsMet(Objective, State);
	}

	// The turn between two yaws (degrees), across north too: 350 to 20 is 30.
	float TurnDegrees(float From, float To)
	{
		float Delta = To - From;
		while (Delta > 180.0)
			Delta -= 360.0;
		while (Delta < -180.0)
			Delta += 360.0;
		return Math::Abs(Delta);
	}

	int CountOf(const TMap<FName, int>& Counts, FName Type)
	{
		int Value = 0;
		if (Counts.Find(Type, Value))
			return Value;
		return 0;
	}

	// The condition of one objective on the state handed in.
	bool IsMet(const FHOLTutorialObjective& Objective, const FHOLTutorialState& State)
	{
		if (Objective.Kind == KindResource())
			return CountOf(State.Resources, Objective.Type) >= Objective.Amount;
		if (Objective.Kind == KindBuilding())
			return CountOf(State.Buildings, Objective.Type) >= Objective.Amount;
		if (Objective.Kind == KindUnit())
			return CountOf(State.Units, Objective.Type) >= Objective.Amount;
		if (Objective.Kind == KindAge())
			return State.Age >= Objective.Amount;
		if (Objective.Kind == KindEnemyDefeated())
			return State.bEnemyDefeated;
		if (Objective.Kind == KindDuelWon())
			return State.DuelsWon >= Objective.Amount;
		if (Objective.Kind == KindUnitsSelected())
			return State.bUnitsSelected;
		if (Objective.Kind == KindGatherers())
			return CountOf(State.Gatherers, Objective.Type) >= Objective.Amount;
		if (Objective.Kind == KindWaveRepelled())
			return State.bWaveRepelled;
		// KindCamera needs the state at the start: IsMetSince.
		return false;
	}

	// The current objective is validated when met, then the next one is checked the same frame (in order, never skipped);
	// a validated objective stays validated. Returns how many were validated by this call.
	int Advance(const TArray<FHOLTutorialObjective>& Objectives, FHOLTutorialProgress& Progress, const FHOLTutorialState& State)
	{
		int Validated = 0;
		while (Progress.Current < Objectives.Num() && IsMet(Objectives[Progress.Current], State))
		{
			Progress.Current++;
			Validated++;
		}
		return Validated;
	}

	bool IsFinished(const TArray<FHOLTutorialObjective>& Objectives, const FHOLTutorialProgress& Progress)
	{
		return Progress.Current >= Objectives.Num();
	}

	// The texts (fr source, en / ja in Content/Localization/Game and Tools/Localization/fill_po.py). The type's label comes from the caller
	// (the name already shown by the HUD for that resource, building or unit).
	FText PanelTitle() { return NSLOCTEXT("HOLTutorialObjectives", "Title", "Objectifs"); }
	FText AllDoneText() { return NSLOCTEXT("HOLTutorialObjectives", "AllDone", "Tous les objectifs sont atteints"); }
	FText ResourceText(int Amount, FText Label)
	{
		return FText::Format(NSLOCTEXT("HOLTutorialObjectives", "Resource", "Amassez {0} {1}"), FText::FromString(f"{Amount}"), Label);
	}
	FText BuildingText(int Amount, FText Label)
	{
		return FText::Format(NSLOCTEXT("HOLTutorialObjectives", "Building", "Construisez : {1} ({0})"), FText::FromString(f"{Amount}"), Label);
	}
	FText UnitText(int Amount, FText Label)
	{
		return FText::Format(NSLOCTEXT("HOLTutorialObjectives", "Unit", "Formez : {1} ({0})"), FText::FromString(f"{Amount}"), Label);
	}
	FText AgeText(int Age)
	{
		return FText::Format(NSLOCTEXT("HOLTutorialObjectives", "Age", "Atteignez l'âge {0}"), FText::FromString(f"{Age}"));
	}
	FText EnemyDefeatedText() { return NSLOCTEXT("HOLTutorialObjectives", "EnemyDefeated", "Vainquez l'ennemi"); }
	FText DuelWonText(int Count)
	{
		return FText::Format(NSLOCTEXT("HOLTutorialObjectives", "DuelWon", "Gagnez {0} duel(s)"), FText::FromString(f"{Count}"));
	}

	// "Objective 2/5: <text>" for the journal and hol.HUD.Report.
	FString Describe(const TArray<FHOLTutorialObjective>& Objectives, const FHOLTutorialProgress& Progress)
	{
		if (IsFinished(Objectives, Progress))
			return f"Tutorial objectives: all {Objectives.Num()} done";
		return f"Tutorial objectives: {Progress.Current + 1}/{Objectives.Num()} " + Objectives[Progress.Current].Text.ToString();
	}
}

// READING of the match: the state the conditions read, from what the script already reads (no C++).
namespace HOLTutorialStateRead
{
	// From the slot's FHOLAISummary (HOLAISummary::ReadAISummary(PlayerIndex), the read used by HOLAIBrain.as): stock, finished buildings,
	// living units (army and peasants) by type, the tier as the age (FHOLAISummary::Tier, AHOLGameState::GetTier).
	// Resource keys: n"Food", n"Wood", n"Stone", n"Gold".
	FHOLTutorialState FromSummary(const FHOLAISummary& Summary, bool bEnemyDefeated, int DuelsWon)
	{
		FHOLTutorialState State;
		State.Resources.Add(n"Food", Summary.Food.Stock);
		State.Resources.Add(n"Wood", Summary.Wood.Stock);
		State.Resources.Add(n"Stone", Summary.Stone.Stock);
		State.Resources.Add(n"Gold", Summary.Gold.Stock);
		State.Gatherers.Add(n"Food", Summary.Food.Peasants);
		State.Gatherers.Add(n"Wood", Summary.Wood.Peasants);
		State.Gatherers.Add(n"Stone", Summary.Stone.Peasants);
		State.Gatherers.Add(n"Gold", Summary.Gold.Peasants);
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			if (Summary.Buildings[Index].State == EHOLConstructionState::Finished)
				AddOne(State.Buildings, Summary.Buildings[Index].TypeName);
		}
		for (int Index = 0; Index < Summary.Army.Num(); Index++)
			AddOne(State.Units, Summary.Army[Index].Type);
		for (int Index = 0; Index < Summary.Peasants.Num(); Index++)
			AddOne(State.Units, Summary.Peasants[Index].Type);
		State.Age = Summary.Tier;
		// "Enemy defeated" and "duels won" are handed in: FromWorld reads them (defeated slots of AHOLGameState, duels won counted by
		// UHOLCrusadeSubsystem::NoteDuelWon); the pure tests pass them by hand.
		State.bEnemyDefeated = bEnemyDefeated;
		State.DuelsWon = DuelsWon;
		return State;
	}

	// FARAMIR-1400 (D1064): the enemy is defeated when another slot than PlayerIndex is defeated (HOLVictoryRead::GetDefeatedMaskIn, AHOLGameState)
	// and PlayerIndex is not; the duels won are the slot's count (UHOLCrusadeSubsystem::GetDuelsWonForSlot, each won duel the ledger hands to
	// NoteDuelWon). One opponent in the guided skirmish: "another slot defeated" is that enemy.
	bool EnemyDefeatedIn(UObject WorldObject, int PlayerIndex)
	{
		const int Mask = HOLVictoryRead::GetDefeatedMaskIn(WorldObject);
		const int Own = 1 << PlayerIndex;
		return (Mask & Own) == 0 && (Mask & ~Own) != 0;
	}

	int DuelsWonBy(int PlayerIndex)
	{
		UHOLCrusadeSubsystem Crusade = UHOLCrusadeSubsystem::Get();
		return Crusade != nullptr ? Crusade.GetDuelsWonForSlot(PlayerIndex) : 0;
	}

	FHOLTutorialState FromWorld(UObject WorldObject, const FHOLAISummary& Summary, int PlayerIndex)
	{
		FHOLTutorialState State = FromSummary(Summary, EnemyDefeatedIn(WorldObject, PlayerIndex), DuelsWonBy(PlayerIndex));
		ReadViewer(State);
		// The scripted tutorial's wave (prio:311 lot 2): written by the AI's brain in the game instance's session (HOLAITutorial.as).
		UHOLTutorialSession Session = UHOLTutorialSession::Get();
		State.bWaveRepelled = Session != nullptr && Session.bWaveRepelled;
		return State;
	}

	// The local player's view: units selected (HOLSelectionRead::GetSelectionKind 2), the camera's place and yaw (the player camera manager).
	void ReadViewer(FHOLTutorialState& State)
	{
		State.bUnitsSelected = HOLSelectionRead::GetSelectionKind() == 2;
		APlayerCameraManager Camera = Gameplay::GetPlayerCameraManager(0);
		if (Camera == nullptr)
			return;
		State.CameraLocation = Camera.GetCameraLocation();
		State.CameraYaw = Camera.GetCameraRotation().Yaw;
	}

	void AddOne(TMap<FName, int>& Counts, FName Type)
	{
		int Value = 0;
		Counts.Find(Type, Value);
		Counts.Add(Type, Value + 1);
	}
}

// The on-screen panel, HUD style (model HOLScenarioPanelScript.as): the title, the current objective, a counter; "all done" at the end.
// Not hooked yet: the guided skirmish (prio:310) calls Build on its screen's overlay, then Tick(State) each frame.
class UHOLTutorialObjectivesPanel : UObject
{
	UHOLScriptScreen Screen;
	UBorder Panel;
	UCommonTextBlock Title;
	UCommonTextBlock Current;
	UCommonTextBlock Counter;

	TArray<FHOLTutorialObjective> Objectives;
	FHOLTutorialProgress Progress;
	// What is drawn, for the report and the tests (a script test cannot read a widget).
	FString LastLine = "";

	void Build(UHOLScriptScreen InScreen, UOverlay Frame, TArray<FHOLTutorialObjective> InObjectives)
	{
		Objectives = InObjectives;
		Progress.Current = 0;
		BuildFrame(InScreen, Frame);
		Title.SetText(HOLTutorialObjectives::PanelTitle());
		Draw();
	}

	// The frame on the right of the screen: a title, the current line, a counter (the scripted tutorial's chapters panel uses it too,
	// UHOLTutorialChaptersPanel in HOLTutorialChapters.as).
	void BuildFrame(UHOLScriptScreen InScreen, UOverlay Frame)
	{
		Screen = InScreen;
		USizeBox WidthBox = Cast<USizeBox>(Screen.ConstructWidget(USizeBox, n"TutorialObjectivesWidth"));
		WidthBox.SetMaxDesiredWidth(420.0);
		WidthBox.SetVisibility(ESlateVisibility::SelfHitTestInvisible);
		UOverlaySlot WidthSlot = Frame.AddChildToOverlay(WidthBox);
		WidthSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Right);
		WidthSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Center);
		WidthSlot.SetPadding(FMargin(16.0));

		Panel = Screen.MakePanel(n"TutorialObjectivesPanel");
		Panel.SetPadding(FMargin(14.0, 8.0, 14.0, 12.0));
		WidthBox.SetContent(Panel);

		UVerticalBox Column = Cast<UVerticalBox>(Screen.ConstructWidget(UVerticalBox, n"TutorialObjectivesColumn"));
		Column.SetVisibility(ESlateVisibility::SelfHitTestInvisible);
		Panel.SetContent(Column);

		Title = Screen.MakeText(n"TutorialObjectivesTitle", UHOLTextStyleHUDHeading);
		Column.AddChildToVerticalBox(Title);

		Current = Cast<UCommonTextBlock>(Screen.ConstructWidget(UCommonTextBlock, n"TutorialObjectivesCurrent"));
		Current.SetStyle(UHOLTextStyleBody);
		Cast<UTextLayoutWidget>(Current).SetAutoWrapText(true);
		Column.AddChildToVerticalBox(Current).SetPadding(FMargin(0.0, 6.0, 0.0, 0.0));

		Counter = Screen.MakeText(n"TutorialObjectivesCounter", UHOLTextStyleHUDHeading);
		Counter.SetColorAndOpacity(UHOLScriptScreen::GetMutedColor());
		Column.AddChildToVerticalBox(Counter).SetPadding(FMargin(0.0, 6.0, 0.0, 0.0));
	}

	// Each frame: the rules move on with the state read, the panel is redrawn when an objective is validated.
	void Tick(const FHOLTutorialState& State)
	{
		if (HOLTutorialObjectives::Advance(Objectives, Progress, State) > 0)
			Draw();
	}

	void Draw()
	{
		const bool bDone = HOLTutorialObjectives::IsFinished(Objectives, Progress);
		Current.SetText(bDone ? HOLTutorialObjectives::AllDoneText() : Objectives[Progress.Current].Text);
		Current.SetColorAndOpacity(bDone ? UHOLScriptScreen::GetAccentColor() : FLinearColor::White);
		Counter.SetText(FText::FromString(f"{Progress.Current}/{Objectives.Num()}"));
		LastLine = HOLTutorialObjectives::Describe(Objectives, Progress);
		UHOLGameMenuScreen::MenuLog(LastLine);
	}
}