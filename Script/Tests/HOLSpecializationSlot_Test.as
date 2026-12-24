// SP3 (ARWEN-1123c): the faction slot's specialization button (HOLSpecializationSlot in Script/UI/HOLSpecializationSlot.as) and the routing of
// hol.HUD.Click FactionBox<n> (HOLFactionSlot::BoxIndexOfName). Every view comes from the REAL rules (HOLSpecialization::Start / Advance on a real
// state, copied to the view as the board does): the button is lit, the bar is at 25 %, the click starts or cancels, because the rules say so.

namespace SpecializationSlotTest
{
	// What the owner reads of the state, as UHOLSpecializationBoardScript::ViewSpecialization copies it.
	FHOLSpecializationView ViewOf(FHOLSpecializationState State)
	{
		FHOLSpecializationView View;
		View.PendingTier = State.PendingTier;
		View.PendingOption = State.PendingTier > 0 && State.PendingTier < State.RunningOption.Num() ? State.RunningOption[State.PendingTier] : -1;
		View.RemainingMs = HOLSpecialization::RemainingMs(State);
		View.Chosen = State.Chosen;
		return View;
	}
}

void Test_FactionBoxNameGivesTheBoxIndex(FUnitTest& T)
{
	int First = HOLFactionSlot::BoxIndexOfName(n"FactionBox0");
	int Last = HOLFactionSlot::BoxIndexOfName(n"FactionBox3");
	T.AssertEquals(0, First, "FactionBox0 is box 0");
	T.AssertEquals(3, Last, "FactionBox3 is box 3");
	int Two = HOLFactionSlot::BoxIndexOfName(n"FactionBox12");
	T.AssertEquals(12, Two, "two digits read as a number");
	int Label = HOLFactionSlot::BoxIndexOfName(n"FactionBoxLabel1");
	T.AssertEquals(-1, Label, "a label is not a box");
	int Column = HOLFactionSlot::BoxIndexOfName(n"FactionBoxColumn");
	T.AssertEquals(-1, Column, "the column is not a box");
	int Bare = HOLFactionSlot::BoxIndexOfName(n"FactionBox");
	T.AssertEquals(-1, Bare, "no digit, no box");
	int Other = HOLFactionSlot::BoxIndexOfName(n"GridCell01");
	T.AssertEquals(-1, Other, "another widget is not ours");
}

void Test_SpecializationSlotDarkUntilATierIsOpen(FUnitTest& T)
{
	FHOLSpecializationState State = HOLSpecialization::NewState(2);
	FHOLSpecializationSlotView Early = HOLSpecializationSlot::Make(SpecializationSlotTest::ViewOf(State), 0, true, 2);
	T.AssertTrue(!Early.bLit, "faction tier 0: no tier reached, the button is dark");
	FHOLSpecializationSlotView NoForum = HOLSpecializationSlot::Make(SpecializationSlotTest::ViewOf(State), 1, false, 2);
	T.AssertTrue(!NoForum.bLit, "no complete Forum: the button stays out (Q-nomad-forum Q2)");
	FHOLSpecializationSlotView Open = HOLSpecializationSlot::Make(SpecializationSlotTest::ViewOf(State), 1, true, 2);
	T.AssertTrue(Open.bLit, "tier 1 reached, Forum complete: lit");
	T.AssertEquals(1, Open.OpenTier, "the open tier is 1");
	T.AssertTrue(!Open.bRunning, "nothing runs yet");
	T.AssertEquals(2, Open.OptionTexts.Num(), "two options in the panel");
	T.AssertEquals("Voie A du palier 1", Open.OptionTexts[0], "the table's text of the first option");
	T.AssertEquals("Voie B du palier 1", Open.OptionTexts[1], "the table's text of the second option");
	T.AssertEquals("spec lit tier 1 options 2", Open.Describe, "stable line");
}

void Test_SpecializationSlotTemplarsShowThreeOptions(FUnitTest& T)
{
	FHOLSpecializationState State = HOLSpecialization::NewStateFor(EHOLFaction::Templars);
	FHOLSpecializationSlotView View = HOLSpecializationSlot::Make(SpecializationSlotTest::ViewOf(State), 1, true, HOLSpecialization::OptionCountOf(EHOLFaction::Templars));
	T.AssertEquals(3, View.OptionTexts.Num(), "three options for the Templars");
	T.AssertEquals("Voie Pierre du palier 1", View.OptionTexts[2], "the third option is the Stone voie (ARWEN-1423: the Templars' panel names the voie)");
}

// ARWEN-1124sa (RECETTE-1124b): the panel's lines are the game's text table's (HOLGameNames SpecializationOptionA/B/C), so in the Japanese culture they
// read the .po's 段階{0}のルートA, not the French source (the lines were built with an f-string, never localized).
void Test_SpecializationSlotOptionTextsFollowTheCulture(FUnitTest& T)
{
	// SetLanguageName (not SetCultureName) also loads the ja .locres, like Settings > Language.
	FString Previous = HOLForumMessagesRead::SetLanguageName("ja");
	// The Dawn keeps the letter lines (ARWEN-1423: the Templars' three options now name their voie, see Test_SpecializationSlotTemplarPanelNamesTheVoiesInEveryLanguage).
	FHOLSpecializationState State = HOLSpecialization::NewStateFor(EHOLFaction::DawnOrder);
	FHOLSpecializationSlotView View = HOLSpecializationSlot::Make(SpecializationSlotTest::ViewOf(State), 1, true, HOLSpecialization::OptionCountOf(EHOLFaction::DawnOrder));
	HOLForumMessagesRead::SetLanguageName(Previous);
	T.AssertEquals(2, View.OptionTexts.Num(), "two options for the Dawn");
	T.AssertEquals("段階1のルートA", View.OptionTexts[0], "ja: the table's text of option A");
	T.AssertEquals("段階1のルートB", View.OptionTexts[1], "ja: the table's text of option B");
}

// ARWEN-1423 (Etape 6, "libelles par faction, 3 options des Templiers"): the panel names the Templars' three voies (Fer, Foi, Pierre, D132) like the
// button's chosen line does (D905), in fr / en / ja. The lines come from the REAL chain (Make with the Templars' option count under each culture); the
// voie name is read from VoieNameOf in the same culture, so the test does not copy the translation, and each line must carry it and not the letter.
void Test_SpecializationSlotTemplarPanelNamesTheVoiesInEveryLanguage(FUnitTest& T)
{
	TArray<FString> Languages;
	Languages.Add("fr");
	Languages.Add("en");
	Languages.Add("ja");
	for (int Language = 0; Language < Languages.Num(); Language++)
	{
		FString Previous = HOLForumMessagesRead::SetLanguageName(Languages[Language]);
		FHOLSpecializationState State = HOLSpecialization::NewStateFor(EHOLFaction::Templars);
		FHOLSpecializationSlotView View = HOLSpecializationSlot::Make(SpecializationSlotTest::ViewOf(State), 1, true, HOLSpecialization::OptionCountOf(EHOLFaction::Templars));
		TArray<FString> Names;
		for (int Option = 0; Option < 3; Option++)
			Names.Add(HOLSpecializationSlot::VoieNameOf(3, Option));
		HOLForumMessagesRead::SetLanguageName(Previous);
		const FString Label = Languages[Language] + ": ";
		T.AssertEquals(3, View.OptionTexts.Num(), Label + "three options for the Templars");
		if (View.OptionTexts.Num() != 3)
			continue;
		for (int Option = 0; Option < 3; Option++)
		{
			T.AssertTrue(!Names[Option].IsEmpty(), Label + f"the voie {Option} has a name in this language");
			T.AssertTrue(!Names[Option].IsEmpty() && View.OptionTexts[Option].Contains(Names[Option]), Label + f"the panel line of option {Option} carries the voie name, got: " + View.OptionTexts[Option]);
		}
		T.AssertTrue(View.OptionTexts[0] != View.OptionTexts[1] && View.OptionTexts[1] != View.OptionTexts[2] && View.OptionTexts[0] != View.OptionTexts[2], Label + "the three lines differ");
	}
	FString Previous = HOLForumMessagesRead::SetLanguageName("fr");
	FHOLSpecializationState State = HOLSpecialization::NewStateFor(EHOLFaction::Templars);
	FHOLSpecializationSlotView French = HOLSpecializationSlot::Make(SpecializationSlotTest::ViewOf(State), 1, true, 3);
	HOLForumMessagesRead::SetLanguageName(Previous);
	if (French.OptionTexts.Num() == 3)
	{
		T.AssertEquals("Voie Fer du palier 1", French.OptionTexts[0], "fr: the Iron voie");
		T.AssertEquals("Voie Foi du palier 1", French.OptionTexts[1], "fr: the Faith voie");
		T.AssertEquals("Voie Pierre du palier 1", French.OptionTexts[2], "fr: the Stone voie");
	}
}

void Test_SpecializationSlotBarCountsDownWhileTheUnlockRuns(FUnitTest& T)
{
	FHOLSpecializationState State = HOLSpecialization::NewState(2);
	int Started = HOLSpecialization::Start(State, 1, 0, 1);
	T.AssertEquals(HOLSpecialization::Ok, Started, "the rule starts tier 1 option 0");
	int Applied = HOLSpecialization::Advance(State, 7500, true);
	T.AssertEquals(0, Applied, "7.5 s of 30 s: nothing applied yet");
	FHOLSpecializationSlotView View = HOLSpecializationSlot::Make(SpecializationSlotTest::ViewOf(State), 1, true, 2);
	T.AssertTrue(View.bLit, "the button stays lit while its unlock runs");
	T.AssertTrue(View.bRunning, "the unlock runs");
	T.AssertEquals(0, View.PendingOption, "option 0 runs");
	T.AssertEquals(22500, View.RemainingMs, "22.5 s left");
	T.AssertTrue(Math::Abs(View.Fraction - 0.25) < 0.001, "the bar is at a quarter");
	T.AssertEquals("23 s", View.BarText, "the table's seconds text, rounded up");
	T.AssertEquals("spec running tier 1 option 0 23 s", View.Describe, "stable line");
}

void Test_SpecializationSlotMovesToTheNextTierOnceApplied(FUnitTest& T)
{
	FHOLSpecializationState State = HOLSpecialization::NewState(2);
	HOLSpecialization::Start(State, 1, 1, 2);
	int Applied = HOLSpecialization::Advance(State, 30000, true);
	T.AssertEquals(1, Applied, "tier 1 applies after its delay");
	FHOLSpecializationSlotView Tier1Only = HOLSpecializationSlot::Make(SpecializationSlotTest::ViewOf(State), 1, true, 2);
	T.AssertTrue(!Tier1Only.bLit, "tier 1 applied and tier 2 not reached: dark");
	FHOLSpecializationSlotView Tier2 = HOLSpecializationSlot::Make(SpecializationSlotTest::ViewOf(State), 2, true, 2);
	T.AssertTrue(Tier2.bLit, "tier 2 reached: lit again");
	T.AssertEquals(2, Tier2.OpenTier, "the open tier is 2");
	T.AssertEquals("Voie A du palier 2", Tier2.OptionTexts[0], "the panel is about tier 2");
}

void Test_SpecializationSlotClickStartsThenCancelsOnTheRealState(FUnitTest& T)
{
	FHOLSpecializationState State = HOLSpecialization::NewState(2);
	FHOLSpecializationSlotView Idle = HOLSpecializationSlot::Make(SpecializationSlotTest::ViewOf(State), 1, true, 2);
	FHOLSpecializationClick Pick = HOLSpecializationSlot::ClickOption(Idle, 1);
	T.AssertTrue(Pick.Action == EHOLSpecializationAction::Start, "a click on an option of the lit button starts it");
	T.AssertEquals(1, Pick.Tier, "tier 1");
	T.AssertEquals(1, Pick.Option, "option 1");
	int Result = HOLSpecialization::Start(State, Pick.Tier, Pick.Option, 1);
	T.AssertEquals(HOLSpecialization::Ok, Result, "the server rule accepts what the click asked");
	FHOLSpecializationSlotView Running = HOLSpecializationSlot::Make(SpecializationSlotTest::ViewOf(State), 1, true, 2);
	T.AssertTrue(Running.bRunning && Running.PendingOption == 1, "the slot now shows option 1 running");
	FHOLSpecializationClick Other = HOLSpecializationSlot::ClickOption(Running, 0);
	T.AssertTrue(Other.Action == EHOLSpecializationAction::Nothing, "another option while one runs: nothing (the rule would say Busy)");
	FHOLSpecializationClick Stop = HOLSpecializationSlot::ClickOption(Running, 1);
	T.AssertTrue(Stop.Action == EHOLSpecializationAction::Cancel, "a click on the running option cancels it");
	int Cancelled = HOLSpecialization::Cancel(State, Stop.Tier);
	T.AssertEquals(HOLSpecialization::Ok, Cancelled, "the server rule cancels");
	FHOLSpecializationSlotView After = HOLSpecializationSlot::Make(SpecializationSlotTest::ViewOf(State), 1, true, 2);
	T.AssertTrue(!After.bRunning && After.bLit, "back to a lit button with nothing running");
	FHOLSpecializationSlotView Dark = HOLSpecializationSlot::Make(SpecializationSlotTest::ViewOf(State), 0, true, 2);
	FHOLSpecializationClick Nothing = HOLSpecializationSlot::ClickOption(Dark, 0);
	T.AssertTrue(Nothing.Action == EHOLSpecializationAction::Nothing, "a dark button takes no option click");
}

// SP3 widget (ARWEN-1123d): the widget reads the owner through HOLSpecializationSlot::Resolve (ReadView or an injected read). With no controller
// ReadView is empty and the button stays dark; an injected read built from the REAL rules lights it (in game ReadView is filled from GetSpecialization / GetTier / GetSlotFaction, see the specialization_slot scenario).
void Test_SpecializationSlotWidgetReadIsDarkUntilBoundAndLitWhenInjected(FUnitTest& T)
{
	AHOLPlayerController NoController = nullptr;
	FHOLSpecializationRead NoRead;
	FHOLSpecializationSlotView Unbound = HOLSpecializationSlot::Resolve(NoController, 0, NoRead, false);
	T.AssertTrue(!Unbound.bLit, "the unbound read (ReadView) is empty: the button stays dark");
	FHOLSpecializationState State = HOLSpecialization::NewState(2);
	FHOLSpecializationRead Injected;
	Injected.View = SpecializationSlotTest::ViewOf(State);
	Injected.PlayerTier = 1;
	Injected.bForumComplete = true;
	Injected.OptionCount = 2;
	FHOLSpecializationSlotView Lit = HOLSpecializationSlot::Resolve(NoController, 0, Injected, true);
	T.AssertTrue(Lit.bLit, "an injected view with a tier open lights the button");
	T.AssertEquals(2, Lit.OptionTexts.Num(), "and its panel shows the 2 options");
	HOLSpecialization::Start(State, 1, 0, 1);
	Injected.View = SpecializationSlotTest::ViewOf(State);
	FHOLSpecializationSlotView Running = HOLSpecializationSlot::Resolve(NoController, 0, Injected, true);
	T.AssertTrue(Running.bRunning && Running.Fraction >= 0.0, "once the real rule started an unlock, the injected view shows the bar running");
	FHOLSpecializationSlotView Ignored = HOLSpecializationSlot::Resolve(NoController, 0, Injected, false);
	T.AssertTrue(!Ignored.bLit, "without the injection flag the injected read is ignored");
}

// SP3 (ELROND-1123pd): the read from the state. The test world cannot set a player's specialization (AHOLPlayerState::SetSpecialization is not a
// UFUNCTION), so the pure conversion ReadOf is tested: the view of a REAL state (rules Start / Advance) and the faction tier give the voie, its progress
// and the faction's option count; no specialization at tier 1 gives the lit "to choose" view.
void Test_SpecializationSlotReadOfShowsTheVoieAndItsProgress(FUnitTest& T)
{
	FHOLSpecializationState Fresh = HOLSpecialization::NewStateFor(EHOLFaction::Templars);
	FHOLSpecializationRead ToChoose = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(Fresh), 1, EHOLFaction::Templars, true);
	FHOLSpecializationSlotView Choose = HOLSpecializationSlot::Make(ToChoose.View, ToChoose.PlayerTier, ToChoose.bForumComplete, ToChoose.OptionCount);
	T.AssertTrue(Choose.bLit && !Choose.bRunning, "no specialization at faction tier 1: lit, to choose");
	T.AssertEquals(3, Choose.OptionTexts.Num(), "the Templars' read carries their three voies");

	HOLSpecialization::Start(Fresh, 1, 2, 1);
	HOLSpecialization::Advance(Fresh, 7500, true);
	FHOLSpecializationRead Running = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(Fresh), 1, EHOLFaction::Templars, true);
	FHOLSpecializationSlotView Voie = HOLSpecializationSlot::Make(Running.View, Running.PlayerTier, Running.bForumComplete, Running.OptionCount);
	T.AssertTrue(Voie.bRunning && Voie.PendingOption == 2, "the read carries the voie that runs (Voie C)");
	T.AssertEquals(22500, Voie.RemainingMs, "and its time left");

	FHOLSpecializationRead Early = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(Fresh), 0, EHOLFaction::Templars, true);
	T.AssertEquals(0, Early.PlayerTier, "the faction tier is the one given");
	FHOLSpecializationRead Dawn = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(Fresh), 1, EHOLFaction::DawnOrder, true);
	T.AssertEquals(HOLSpecialization::OptionCountOf(EHOLFaction::DawnOrder), Dawn.OptionCount, "the option count follows the faction");
}

// ELROND-1123pf: the Forum flag is what the owner's seat HAS (HOLSpecializationRead::IsForumCompleteForSlot feeds it in ReadView), not a constant: a read
// without a complete Forum keeps the button dark (OpenTier 0) where the same read with one lights it.
void Test_SpecializationSlotReadOfCarriesTheForumFlag(FUnitTest& T)
{
	FHOLSpecializationState Fresh = HOLSpecialization::NewState(2);
	FHOLSpecializationRead WithForum = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(Fresh), 1, EHOLFaction::Templars, true);
	FHOLSpecializationRead NoForum = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(Fresh), 1, EHOLFaction::Templars, false);
	T.AssertTrue(WithForum.bForumComplete, "the read says the Forum is complete when it is");
	T.AssertFalse(NoForum.bForumComplete, "the read says it is not when it is not (a Nomad seat before its first Forum)");
	FHOLSpecializationSlotView Lit = HOLSpecializationSlot::Resolve(nullptr, 0, WithForum, true);
	FHOLSpecializationSlotView Dark = HOLSpecializationSlot::Resolve(nullptr, 0, NoForum, true);
	T.AssertTrue(Lit.OpenTier > 0, "with the Forum the button opens a tier");
	T.AssertEquals(0, Dark.OpenTier, "without the Forum no tier is open: the button stays dark");
}

// SP3 (ELROND-1123pi): the permanent button keeps showing the player's voie once the tier is applied (before: the button, the bar and the voies all
// disappeared, the chosen voie was shown nowhere). The view is read through ReadOf from the view of a REAL state (rules Start / Advance).
void Test_SpecializationSlotKeepsShowingTheChosenVoieOnceApplied(FUnitTest& T)
{
	FHOLSpecializationState State = HOLSpecialization::NewState(2);
	HOLSpecialization::Start(State, 1, 0, 1);
	int Applied = HOLSpecialization::Advance(State, 30000, true);
	T.AssertEquals(1, Applied, "tier 1 applies with the voie 0");
	FHOLSpecializationRead Read = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(State), 1, EHOLFaction::DawnOrder, true);
	FHOLSpecializationSlotView View = HOLSpecializationSlot::Make(Read.View, Read.PlayerTier, Read.bForumComplete, Read.OptionCount);
	T.AssertTrue(View.bVisible, "tier 1 applied: the slot stays visible");
	T.AssertTrue(!View.bLit, "no tier open: the button itself is not lit");
	T.AssertEquals(1, View.ChosenTexts.Num(), "one voie taken");
	T.AssertEquals("Spécialisation : Voie A (palier 1)", View.ChosenTexts[0], "D905: the button's text of the voie taken");
	T.AssertEquals("Spécialisation : Voie A (palier 1)", View.ChosenText, "the line shown");

	HOLSpecialization::Start(State, 2, 1, 2);
	HOLSpecialization::Advance(State, 60000, true);
	FHOLSpecializationRead Next = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(State), 2, EHOLFaction::DawnOrder, true);
	FHOLSpecializationSlotView Two = HOLSpecializationSlot::Make(Next.View, Next.PlayerTier, Next.bForumComplete, Next.OptionCount);
	T.AssertEquals(2, Two.ChosenTexts.Num(), "two voies taken, one per tier");
	T.AssertEquals("Spécialisation : Voie B (palier 2)", Two.ChosenTexts[1], "tier 2 took the voie B");
}

// D905 / D132: the Templars' three voies are Fer, Foi, Pierre (GDD 13.7), so the button names the voie taken instead of "Voie A / B / C". The state is a
// REAL one (rules Start / Advance), read through ReadOf; the Dawn keeps "Voie A / B" (its voie names are not in the GDD yet).
void Test_SpecializationSlotNamesTheTemplarVoieTaken(FUnitTest& T)
{
	TArray<FString> Names;
	Names.Add("Fer");
	Names.Add("Foi");
	Names.Add("Pierre");
	for (int Option = 0; Option < 3; Option++)
	{
		FHOLSpecializationState State = HOLSpecialization::NewStateFor(EHOLFaction::Templars);
		HOLSpecialization::Start(State, 1, Option, 1);
		HOLSpecialization::Advance(State, 30000, true);
		FHOLSpecializationRead Read = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(State), 1, EHOLFaction::Templars, true);
		FHOLSpecializationSlotView View = HOLSpecializationSlot::Make(Read.View, Read.PlayerTier, Read.bForumComplete, Read.OptionCount);
		T.AssertEquals(1, View.ChosenTexts.Num(), "one voie taken");
		const FString Expected = "Spécialisation : Voie " + Names[Option] + " (palier 1)";
		T.AssertEquals(Expected, View.ChosenText, "the Templar voie is named by the table");
	}
}

void Test_SpecializationSlotSaysToChooseWhenNothingIsChosen(FUnitTest& T)
{
	FHOLSpecializationState State = HOLSpecialization::NewState(2);
	FHOLSpecializationRead Read = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(State), 1, EHOLFaction::DawnOrder, true);
	FHOLSpecializationSlotView View = HOLSpecializationSlot::Make(Read.View, Read.PlayerTier, Read.bForumComplete, Read.OptionCount);
	T.AssertTrue(View.bVisible && View.bLit, "tier 1 open, nothing chosen: visible and lit");
	T.AssertEquals(0, View.ChosenTexts.Num(), "no voie to show");
	T.AssertEquals("", View.ChosenText, "no chosen line");
	T.AssertEquals("Spécialisation : à choisir", View.ButtonText, "D905 (Q-sp3-libelles = B): the state to choose reads 'Spécialisation : à choisir'");
	FHOLSpecializationRead Early = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(State), 0, EHOLFaction::DawnOrder, true);
	FHOLSpecializationSlotView Dark = HOLSpecializationSlot::Make(Early.View, Early.PlayerTier, Early.bForumComplete, Early.OptionCount);
	T.AssertTrue(!Dark.bVisible, "faction tier 0 and nothing chosen: nothing to show");
}

// ELROND-1435a: the permanent button is also for the factions without a gauge (only the Dawn has one). The slot's view comes from the REAL chain
// (HOLSpecializationSlot::Resolve of a real state's read, then HOLFactionSlot::Make with the button flag SlotHasButton says): a Templars seat with the
// tier open gets a visible slot with the button lit, one with a voie applied keeps the slot for the chosen line, one with nothing open stays empty.
void Test_SpecializationButtonShowsInTheSlotOfAFactionWithoutAGauge(FUnitTest& T)
{
	TArray<FHOLPowerRow> Rows;
	TArray<int> Cooldowns;
	FHOLSpecializationState State = HOLSpecialization::NewStateFor(EHOLFaction::Templars);
	FHOLSpecializationRead Open = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(State), 1, EHOLFaction::Templars, true);
	FHOLSpecializationSlotView OpenView = HOLSpecializationSlot::Resolve(nullptr, 0, Open, true);
	FHOLFactionSlotView OpenSlot = HOLFactionSlot::Make(EHOLFaction::Templars, HOLFactionResource::Make(0, 0, 0), Rows, Cooldowns, 1, HOLSpecializationSlot::SlotHasButton(OpenView), OpenView.bLit);
	T.AssertTrue(OpenSlot.bVisible, "a Templars seat with a tier open: the slot shows although the faction has no gauge");
	T.AssertTrue(OpenSlot.bSpecializationLit, "and its button is lit");

	HOLSpecialization::Start(State, 1, 2, 1);
	HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(1), true);
	FHOLSpecializationRead Done = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(State), 1, EHOLFaction::Templars, true);
	FHOLSpecializationSlotView DoneView = HOLSpecializationSlot::Resolve(nullptr, 0, Done, true);
	FHOLFactionSlotView DoneSlot = HOLFactionSlot::Make(EHOLFaction::Templars, HOLFactionResource::Make(0, 0, 0), Rows, Cooldowns, 1, HOLSpecializationSlot::SlotHasButton(DoneView), DoneView.bLit);
	T.AssertTrue(DoneSlot.bVisible && !DoneSlot.bSpecializationLit, "the voie applied: the slot stays for the chosen line, the button is no longer lit");

	FHOLSpecializationState Fresh = HOLSpecialization::NewStateFor(EHOLFaction::Templars);
	FHOLSpecializationRead Early = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(Fresh), 0, EHOLFaction::Templars, true);
	FHOLSpecializationSlotView EarlyView = HOLSpecializationSlot::Resolve(nullptr, 0, Early, true);
	FHOLFactionSlotView EarlySlot = HOLFactionSlot::Make(EHOLFaction::Templars, HOLFactionResource::Make(0, 0, 0), Rows, Cooldowns, 0, HOLSpecializationSlot::SlotHasButton(EarlyView), EarlyView.bLit);
	T.AssertFalse(EarlySlot.bVisible, "faction tier 0 and nothing chosen: no gauge, no button, the slot stays empty");
}

// CELEBORN-1300 (EtapeDefini, localisation): the running option's label ended with a hard-coded French " (annuler)" in HOLGameScreenScript.as, so the
// English and Japanese panels read French there. The label now comes from HOLSpecializationSlot::OptionLabelOf (NSLOCTEXT, fr / en / ja).
// The views come from the REAL rules (Start / Advance on a real state): only the option whose unlock runs carries the hint.
void Test_SpecializationRunningOptionLabelCarriesTheCancelHint(FUnitTest& T)
{
	FHOLSpecializationState Idle = HOLSpecialization::NewState(2);
	FHOLSpecializationSlotView IdleView = HOLSpecializationSlot::Make(SpecializationSlotTest::ViewOf(Idle), 1, true, 2);
	T.AssertFalse(IdleView.bRunning, "nothing runs yet");
	T.AssertEquals("Voie A du palier 1", HOLSpecializationSlot::OptionLabelOf(IdleView, 0), "idle: the option reads its own line, no hint");
	FHOLSpecializationState State = HOLSpecialization::NewState(2);
	T.AssertEquals(HOLSpecialization::Ok, HOLSpecialization::Start(State, 1, 0, 1), "the rule starts tier 1 option 0");
	HOLSpecialization::Advance(State, 7500, true);
	FHOLSpecializationSlotView View = HOLSpecializationSlot::Make(SpecializationSlotTest::ViewOf(State), 1, true, 2);
	T.AssertTrue(View.bRunning, "the unlock runs");
	T.AssertEquals("Voie A du palier 1 (annuler)", HOLSpecializationSlot::OptionLabelOf(View, 0), "the running option says that a click cancels it");
	T.AssertEquals("Voie B du palier 1", HOLSpecializationSlot::OptionLabelOf(View, 1), "the other option carries no hint");
	T.AssertEquals("", HOLSpecializationSlot::OptionLabelOf(View, 5), "no such option: empty");
}

// The msgstr (one line) after the msgctxt "<Context>" of a Game.po; empty when the key is missing.
FString SST_PoValue(const FString& Po, const FString& Context)
{
	TArray<FString> Lines;
	Po.ParseIntoArray(Lines, "\n", true);
	const FString Wanted = "msgctxt \"" + Context + "\"";
	for (int Index = 0; Index < Lines.Num(); Index++)
	{
		if (Lines[Index].TrimStartAndEnd() != Wanted)
			continue;
		for (int Next = Index + 1; Next < Lines.Num() && Next <= Index + 3; Next++)
		{
			const FString Line = Lines[Next].TrimStartAndEnd();
			if (Line.StartsWith("msgstr \"") && Line.EndsWith("\""))
				return Line.Mid(8, Line.Len() - 9);
		}
	}
	return "";
}

// English and Japanese: the hint is translated in Game.po (read like Test_DuelWindowTranslations), and is not the French word.
void Test_SpecializationCancelHintIsTranslated(FUnitTest& T)
{
	TArray<FString> Languages;
	Languages.Add("en");
	Languages.Add("ja");
	for (const FString& Language : Languages)
	{
		FString Po;
		const bool bRead = FFileHelper::LoadFileToString(Po, FPaths::ProjectContentDir() + "Localization/Game/" + Language + "/Game.po");
		T.AssertTrue(bRead, "Game.po read for " + Language);
		const FString Hint = SST_PoValue(Po, "HOLSpecializationSlot,CancelHint");
		T.AssertFalse(Hint.IsEmpty(), Language + " translation of HOLSpecializationSlot,CancelHint");
		T.AssertFalse(Hint.Contains("annuler"), Language + " hint is not the French word, got: " + Hint);
	}
}

// The game screen keeps no French literal for the hint: it reads the label from HOLSpecializationSlot::OptionLabelOf.
void Test_SpecializationScreenUsesTheOptionLabel(FUnitTest& T)
{
	FString Source;
	const bool bRead = FFileHelper::LoadFileToString(Source, FPaths::ProjectDir() + "Script/UI/HOLGameScreenScript.as");
	T.AssertTrue(bRead, "HOLGameScreenScript.as read");
	T.AssertFalse(Source.Contains("\" (annuler)\""), "the screen holds no French (annuler) literal");
	T.AssertTrue(Source.Contains("HOLSpecializationSlot::OptionLabelOf"), "the panel labels come from HOLSpecializationSlot::OptionLabelOf");
}

// GALADRIEL-1650s (D905, the user's choice "Oui, même table"): the permanent button and its panel name the options like the Forum's grid cells, from the
// SAME table (HOLSpecializationNames.as), once the faction is read: the Dawn's tier 1 panel reads "Bastion de l'Aube (bientôt)" (its effect is not coded
// yet) and "Chapelle de campagne", the chosen line "Spécialisation : Chapelle de campagne (palier 1)", the Templars' panel their commanderies' units.
// The views come from the REAL chain (rules Start / Advance, ReadOf with the faction, Resolve), French culture.
void Test_SpecializationSlotNamesTheOptionsFromTheGridTable(FUnitTest& T)
{
	FString Previous = HOLForumMessagesRead::SetLanguageName("fr");
	FHOLSpecializationState Dawn = HOLSpecialization::NewStateFor(EHOLFaction::DawnOrder);
	FHOLSpecializationRead Open = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(Dawn), 1, EHOLFaction::DawnOrder, true);
	FHOLSpecializationSlotView OpenView = HOLSpecializationSlot::Resolve(nullptr, 0, Open, true);
	HOLSpecialization::Start(Dawn, 1, HOLSpecBuildingUnlock::FieldChapelOption, 1);
	HOLSpecialization::Advance(Dawn, HOLSpecialization::DelayMs(1), true);
	FHOLSpecializationRead Done = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(Dawn), 1, EHOLFaction::DawnOrder, true);
	FHOLSpecializationSlotView DoneView = HOLSpecializationSlot::Resolve(nullptr, 0, Done, true);
	FHOLSpecializationState Templars = HOLSpecialization::NewStateFor(EHOLFaction::Templars);
	FHOLSpecializationRead TemplarRead = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(Templars), 1, EHOLFaction::Templars, true);
	FHOLSpecializationSlotView TemplarView = HOLSpecializationSlot::Resolve(nullptr, 0, TemplarRead, true);
	HOLForumMessagesRead::SetLanguageName(Previous);

	T.AssertEquals(2, OpenView.OptionTexts.Num(), "two options for the Dawn");
	if (OpenView.OptionTexts.Num() == 2)
	{
		T.AssertEquals("Bastion de l'Aube", OpenView.OptionTexts[HOLDawnBastion::BastionOption], "the Bastion's line: its GDD name (coded, GLORFINDEL-0025a: no \"(bientôt)\")");
		T.AssertEquals("Chapelle de campagne", OpenView.OptionTexts[HOLSpecBuildingUnlock::FieldChapelOption], "the Field Chapel's line: its GDD name");
	}
	T.AssertEquals("Spécialisation : Chapelle de campagne (palier 1)", DoneView.ChosenText, "the button's chosen line names the option taken");
	T.AssertEquals(3, TemplarView.OptionTexts.Num(), "three options for the Templars");
	if (TemplarView.OptionTexts.Num() == 3)
		T.AssertEquals(HOLSpecializationNames::NameOf(int(EHOLFaction::Templars), 1, 2).ToString(), TemplarView.OptionTexts[2], "the Templars' third line: its commandery's unit");
}

// GALADRIEL-1800 (user's answer 2026-12-23 "Bloquer partout"): the permanent button's panel greys an option whose effect is not coded yet, like the grid, and a click
// on it asks nothing of the server; the coded option still starts. Real chain: a real state, ReadOf with the faction, Resolve.
void Test_SpecializationSlotGreysTheSoonOption(FUnitTest& T)
{
	FHOLSpecializationState Dawn = HOLSpecialization::NewStateFor(EHOLFaction::DawnOrder);
	FHOLSpecializationRead Read = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(Dawn), 1, EHOLFaction::DawnOrder, true);
	FHOLSpecializationSlotView View = HOLSpecializationSlot::Resolve(nullptr, 0, Read, true);
	T.AssertEquals(View.OptionTexts.Num(), View.OptionSoon.Num(), "one soon flag per panel line");
	if (View.OptionSoon.Num() == 2)
	{
		T.AssertFalse(View.OptionSoon[HOLDawnBastion::BastionOption], "the Bastion's line is not greyed (its effect is coded, GLORFINDEL-0025a)");
		T.AssertFalse(View.OptionSoon[HOLSpecBuildingUnlock::FieldChapelOption], "the Field Chapel's line is not");
	}
	FHOLSpecializationClick Bastion = HOLSpecializationSlot::ClickOption(View, HOLDawnBastion::BastionOption);
	T.AssertTrue(Bastion.Action == EHOLSpecializationAction::Start, "a click on the Bastion starts it (coded)");
	FHOLSpecializationClick Chapel = HOLSpecializationSlot::ClickOption(View, HOLSpecBuildingUnlock::FieldChapelOption);
	T.AssertTrue(Chapel.Action == EHOLSpecializationAction::Start, "a click on the Field Chapel starts it");

	FHOLSpecializationState Templars = HOLSpecialization::NewStateFor(EHOLFaction::Templars);
	Templars.Chosen[1] = 0;
	FHOLSpecializationRead Tier2 = HOLSpecializationSlot::ReadOf(SpecializationSlotTest::ViewOf(Templars), 2, EHOLFaction::Templars, true);
	FHOLSpecializationSlotView Commanderies = HOLSpecializationSlot::Resolve(nullptr, 0, Tier2, true);
	T.AssertEquals(3, Commanderies.OptionSoon.Num(), "three Templar lines");
	if (Commanderies.OptionSoon.Num() == 3)
		T.AssertTrue(Commanderies.OptionSoon[0] && !Commanderies.OptionSoon[1] && Commanderies.OptionSoon[2], "tier 2: the Mounted Sergeant and the Mason Brother are soon, the Preacher is not");
	FHOLSpecializationSlotView Generic = HOLSpecializationSlot::Make(SpecializationSlotTest::ViewOf(Dawn), 1, true, 2);
	FHOLSpecializationClick NoFaction = HOLSpecializationSlot::ClickOption(Generic, 0);
	T.AssertTrue(NoFaction.Action == EHOLSpecializationAction::Start, "no faction read: nothing is greyed (the server still decides)");
}
