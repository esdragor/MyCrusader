// The "Learn" screen (HOLLearnScreen.as, Tutoriel.md prio:308, D1064): three entries (Tutorial, the scripted tutorial of prio:311; Guided skirmish,
// How to play) and Back. The screen is built in a test world (HOLScreenTest) with bDryRun: Guided skirmish runs the guided skirmish's own
// launch preparation (HOLTutorialGuidedSkirmish::PrepareLaunch: the configuration file written, the hol.UI.NewGame.Launch line) without
// starting the match; How to play only records its action. Helpers are prefixed LRN_ (a function name twice in the script folder drops
// the whole compilation).

UHOLLearnScreen LRN_MakeScreen(FUnitTest& T)
{
	TSubclassOf<UUserWidget> Wanted = UHOLLearnScreen::StaticClass();
	UHOLLearnScreen Screen = Cast<UHOLLearnScreen>(HOLScreenTest::CreateScreenForTest(Wanted));
	if (Screen == nullptr)
	{
		T.AssertTrue(false, "the Learn screen is created");
		return nullptr;
	}
	Screen.bDryRun = true;
	Screen.Build();
	return Screen;
}

// Three entries in order, all available (the scripted tutorial exists since prio:311 lot 1), every text in French.
void Test_LearnEntries(FUnitTest& T)
{
	TArray<FName> Entries = HOLLearnRules::Entries();
	T.AssertEquals(Entries.Num(), 3, "three entries: Tutorial, Guided skirmish, How to play");
	if (Entries.Num() == 3)
	{
		T.AssertTrue(Entries[0] == HOLLearnRules::TutorialName(), "Tutorial first");
		T.AssertTrue(Entries[1] == HOLLearnRules::GuidedSkirmishName(), "Guided skirmish second");
		T.AssertTrue(Entries[2] == HOLLearnRules::HowToPlayName(), "How to play third");
	}
	T.AssertTrue(HOLLearnRules::IsAvailable(HOLLearnRules::TutorialName()), "Tutorial available (prio:311)");
	T.AssertTrue(HOLLearnRules::IsAvailable(HOLLearnRules::GuidedSkirmishName()), "Guided skirmish available");
	T.AssertTrue(HOLLearnRules::IsAvailable(HOLLearnRules::HowToPlayName()), "How to play available");
	TArray<FString> Keys = HOLLearnRules::TextKeys();
	T.AssertEquals(Keys.Num(), 5, "the heading, the three entries and Back (no more soon note)");
	for (const FString& Key : Keys)
		T.AssertFalse(HOLLearnRules::Text(Key).ToString().IsEmpty(), "French text of " + Key);
	const FString Heading = HOLLearnRules::Text("Heading").ToString();
	T.AssertEquals(Heading, "Apprendre", "the screen's heading");
}

// The built screen: the four buttons by name, all enabled.
void Test_LearnScreenButtons(FUnitTest& T)
{
	UHOLLearnScreen Screen = LRN_MakeScreen(T);
	if (Screen == nullptr)
		return;
	UWidget Tutorial = HOLScreenTest::FindWidgetByName(Screen, n"LearnTutorial");
	UWidget Guided = HOLScreenTest::FindWidgetByName(Screen, n"LearnGuidedSkirmish");
	UWidget HowTo = HOLScreenTest::FindWidgetByName(Screen, n"LearnHowToPlay");
	UWidget Back = HOLScreenTest::FindWidgetByName(Screen, n"LearnBack");
	T.AssertNotNull(Tutorial, "the Tutorial button");
	T.AssertNotNull(Guided, "the Guided skirmish button");
	T.AssertNotNull(HowTo, "the How to play button");
	T.AssertNotNull(Back, "the Back button");
	if (Tutorial != nullptr)
		T.AssertTrue(HOLScreenTest::IsWidgetEnabled(Tutorial), "Tutorial enabled");
	if (Guided != nullptr)
		T.AssertTrue(HOLScreenTest::IsWidgetEnabled(Guided), "Guided skirmish enabled");
	if (HowTo != nullptr)
		T.AssertTrue(HOLScreenTest::IsWidgetEnabled(HowTo), "How to play enabled");
	HOLScreenTest::EndScreenTest();
}

// Tutorial goes through the tutorial's own launch (HOLTutorialChapters::PrepareLaunch, the command hol.Tutorial.Start's path): its configuration
// file written, the guided skirmish's launch line; the screen closes as the match starts.
void Test_LearnTutorialLaunches(FUnitTest& T)
{
	UHOLLearnScreen Screen = LRN_MakeScreen(T);
	if (Screen == nullptr)
		return;
	const FString Path = HOLTutorialChapters::ConfigPath();
	T.AssertFalse(Path.IsEmpty(), "the tutorial has a configuration file");
	// Emptied first: the file another test wrote must not pass for this one.
	FFileHelper::SaveStringToFile("", Path);
	const bool bPressed = Screen.Press(n"LearnTutorial");
	T.AssertTrue(bPressed, "Tutorial is pressed");
	T.AssertTrue(Screen.LastAction == n"Tutorial", "the tutorial's action");
	const FString Expected = HOLTutorialGuidedSkirmish::LaunchLine(Path);
	T.AssertEquals(Screen.LastLaunchLine, Expected, "the tutorial's launch line (hol.UI.NewGame.Launch <file>)");
	FString Written;
	FFileHelper::LoadFileToString(Written, Path);
	T.AssertTrue(!Written.IsEmpty() && Written == HOLTutorialChapters::ConfigJson(), "the configuration file is written by the press");
	T.AssertTrue(Screen.bClosed, "the Learn screen closes as the match starts");
	HOLScreenTest::EndScreenTest();
}

// Guided skirmish goes through the guided skirmish's own launch: the configuration file written, the existing launch line.
void Test_LearnGuidedSkirmishLaunches(FUnitTest& T)
{
	UHOLLearnScreen Screen = LRN_MakeScreen(T);
	if (Screen == nullptr)
		return;
	const FString Path = HOLTutorialGuidedSkirmish::ConfigPath();
	// Emptied first: the file another test wrote must not pass for this one.
	FFileHelper::SaveStringToFile("", Path);
	const bool bPressed = Screen.Press(n"LearnGuidedSkirmish");
	T.AssertTrue(bPressed, "Guided skirmish is pressed");
	T.AssertTrue(Screen.LastAction == n"GuidedSkirmish", "the guided skirmish's action");
	const FString Expected = HOLTutorialGuidedSkirmish::LaunchLine(Path);
	T.AssertEquals(Screen.LastLaunchLine, Expected, "the guided skirmish's own launch line (hol.UI.NewGame.Launch <file>)");
	FString Written;
	FFileHelper::LoadFileToString(Written, Path);
	T.AssertTrue(Written == HOLTutorialGuidedSkirmish::ConfigJson(), "the configuration file is written by the press");
	T.AssertTrue(Screen.bClosed, "the Learn screen closes as the match starts");
	HOLScreenTest::EndScreenTest();
}

// How to play opens over the Learn screen, which stays open (How to play's Back comes back to it); Back closes the Learn screen.
void Test_LearnHowToPlayAndBack(FUnitTest& T)
{
	UHOLLearnScreen Screen = LRN_MakeScreen(T);
	if (Screen == nullptr)
		return;
	const bool bHowTo = Screen.Press(n"LearnHowToPlay");
	T.AssertTrue(bHowTo, "How to play is pressed");
	T.AssertTrue(Screen.LastAction == n"HowToPlay", "the How to play action");
	T.AssertFalse(Screen.bClosed, "the Learn screen stays under How to play");
	const bool bBack = Screen.Press(n"LearnBack");
	T.AssertTrue(bBack, "Back is pressed");
	T.AssertTrue(Screen.bClosed, "Back closes the Learn screen");
	const FString Shown = Screen.ReportLine();
	T.AssertEquals(Shown, "learn: closed", "the report says it is closed");
	HOLScreenTest::EndScreenTest();
}

bool LRN_SameColor(const FLinearColor& A, const FLinearColor& B)
{
	return Math::IsNearlyEqual(A.R, B.R) && Math::IsNearlyEqual(A.G, B.G) && Math::IsNearlyEqual(A.B, B.B);
}

// CELEBORN-2215: the focused button shows apart from the others (the pad's focus was invisible: the four buttons had the same colour).
void Test_LearnFocusStyleShowsTheFocusedButton(FUnitTest& T)
{
	UHOLLearnScreen Screen = LRN_MakeScreen(T);
	if (Screen == nullptr)
		return;
	Screen.ShowFocus(Screen.TutorialButton);
	T.AssertFalse(LRN_SameColor(Screen.TutorialButton.BackgroundColor, Screen.BackButton.BackgroundColor), "the focused Tutorial differs from Back");
	T.AssertFalse(LRN_SameColor(Screen.TutorialButton.BackgroundColor, Screen.HowToPlayButton.BackgroundColor), "the focused Tutorial differs from How to play");
	T.AssertTrue(LRN_SameColor(Screen.BackButton.BackgroundColor, Screen.HowToPlayButton.BackgroundColor), "the others keep the same colour");
	Screen.ShowFocus(Screen.BackButton);
	T.AssertFalse(LRN_SameColor(Screen.BackButton.BackgroundColor, Screen.TutorialButton.BackgroundColor), "the focus moved: Back differs now");
	T.AssertTrue(LRN_SameColor(Screen.TutorialButton.BackgroundColor, Screen.HowToPlayButton.BackgroundColor), "Tutorial is back to the plain colour");
	HOLScreenTest::EndScreenTest();
}

// CELEBORN-2215: hol.UI.Learn Back (and the Back key) while How to play is open over Learn closes How to play and leaves Learn on screen.
void Test_LearnBackFromHowToPlayReturnsToLearn(FUnitTest& T)
{
	UHOLLearnScreen Screen = LRN_MakeScreen(T);
	if (Screen == nullptr)
		return;
	UHOLHowToPlayScreen HowTo = Cast<UHOLHowToPlayScreen>(HOLScreenTest::CreateScreenForTest(UHOLHowToPlayScreen::StaticClass()));
	UHOLHowToPlayEntry Entry = UHOLHowToPlayEntry::Get();
	if (HowTo == nullptr || Entry == nullptr)
	{
		T.AssertTrue(false, "the How to play screen and its entry exist in the test world");
		HOLScreenTest::EndScreenTest();
		return;
	}
	HowTo.Build();
	Entry.Screen = HowTo;
	const bool bDone = HOLLearnOpen::PressBack(Screen);
	T.AssertTrue(bDone, "Back is handled");
	T.AssertFalse(HowTo.State.bOpen, "How to play is closed by Back");
	T.AssertFalse(Screen.bClosed, "the Learn screen stays open under it");
	Entry.Screen = nullptr;
	HOLScreenTest::EndScreenTest();
}

// CELEBORN-2240: Back from How to play (opened over Learn) hands the focus back to Learn, on the button that opened How to play; before, the
// focus died with the closed screen and Learn showed no focused button. The real chain: How to play's Back press -> Act -> Learn's entry.
void Test_LearnTakesFocusBackWhenHowToPlayCloses(FUnitTest& T)
{
	UHOLLearnScreen Screen = LRN_MakeScreen(T);
	if (Screen == nullptr)
		return;
	UHOLLearnEntry LearnEntry = UHOLLearnEntry::Get();
	UHOLHowToPlayEntry HowToEntry = UHOLHowToPlayEntry::Get();
	UHOLHowToPlayScreen HowTo = Cast<UHOLHowToPlayScreen>(HOLScreenTest::CreateScreenForTest(UHOLHowToPlayScreen::StaticClass()));
	if (LearnEntry == nullptr || HowToEntry == nullptr || HowTo == nullptr)
	{
		T.AssertTrue(false, "the Learn and How to play entries exist in the test world");
		HOLScreenTest::EndScreenTest();
		return;
	}
	HowTo.Build();
	LearnEntry.Screen = Screen;
	HowToEntry.Screen = HowTo;
	Screen.FocusAsked = nullptr;
	const bool bDone = HowTo.Press(n"HowToPlayBack");
	T.AssertTrue(bDone, "the How to play Back button is pressed");
	T.AssertFalse(HowTo.State.bOpen, "How to play is closed");
	T.AssertTrue(Screen.FocusAsked != nullptr, "Learn asked for the focus when How to play closed");
	T.AssertTrue(Screen.FocusAsked == Screen.HowToPlayButton, "the focus returns to the button that opened How to play");
	LearnEntry.Screen = nullptr;
	HowToEntry.Screen = nullptr;
	HOLScreenTest::EndScreenTest();
}

// CELEBORN-2250: Common UI's gamepad cursor dropped the user focus after ONE D-pad step (log: "focus none / hover G"), the pad then moved nothing.
// A frame where no button holds the focus but one is under the pointer: the focus follows that button; a held focus is left alone.
void Test_LearnFocusFollowsTheHoveredButtonWhenNoneHoldsIt(FUnitTest& T)
{
	UHOLLearnScreen Screen = LRN_MakeScreen(T);
	if (Screen == nullptr)
		return;
	Screen.FocusAsked = nullptr;
	Screen.KeepFocus(Screen.TutorialButton, Screen.GuidedSkirmishButton);
	T.AssertTrue(Screen.FocusAsked == nullptr, "a button holds the focus: nothing is asked");
	Screen.KeepFocus(nullptr, Screen.GuidedSkirmishButton);
	T.AssertTrue(Screen.FocusAsked == Screen.GuidedSkirmishButton, "no focus, Guided skirmish hovered: the focus goes to it");
	Screen.KeepFocus(nullptr, Screen.HowToPlayButton);
	T.AssertTrue(Screen.FocusAsked == Screen.HowToPlayButton, "the D-pad moved on to How to play: the focus follows");
	HOLScreenTest::EndScreenTest();
}

// CELEBORN-2250: with How to play open over Learn, its buttons hold the focus: Learn (no focus of its own then) must not take it back.
void Test_LearnLeavesTheFocusToHowToPlayOverIt(FUnitTest& T)
{
	UHOLLearnScreen Screen = LRN_MakeScreen(T);
	if (Screen == nullptr)
		return;
	UHOLHowToPlayEntry HowToEntry = UHOLHowToPlayEntry::Get();
	UHOLHowToPlayScreen HowTo = Cast<UHOLHowToPlayScreen>(HOLScreenTest::CreateScreenForTest(UHOLHowToPlayScreen::StaticClass()));
	if (HowToEntry == nullptr || HowTo == nullptr)
	{
		T.AssertTrue(false, "the How to play entry exists in the test world");
		HOLScreenTest::EndScreenTest();
		return;
	}
	HowTo.Build();
	HowToEntry.Screen = HowTo;
	Screen.FocusAsked = nullptr;
	Screen.KeepFocus(nullptr, Screen.GuidedSkirmishButton);
	T.AssertTrue(Screen.FocusAsked == nullptr, "How to play is open over Learn: Learn asks for no focus");
	HowToEntry.Screen = nullptr;
	HOLScreenTest::EndScreenTest();
}

// CELEBORN-2250: the same rule on How to play (Previous / Next / Back).
void Test_HowToPlayFocusFollowsTheHoveredButtonWhenNoneHoldsIt(FUnitTest& T)
{
	UHOLHowToPlayScreen HowTo = Cast<UHOLHowToPlayScreen>(HOLScreenTest::CreateScreenForTest(UHOLHowToPlayScreen::StaticClass()));
	if (HowTo == nullptr)
	{
		T.AssertTrue(false, "the How to play screen is created");
		return;
	}
	HowTo.Build();
	HowTo.FocusAsked = nullptr;
	HowTo.KeepFocus(HowTo.NextButton, HowTo.BackButton);
	T.AssertTrue(HowTo.FocusAsked == nullptr, "a button holds the focus: nothing is asked");
	HowTo.KeepFocus(nullptr, HowTo.BackButton);
	T.AssertTrue(HowTo.FocusAsked == HowTo.BackButton, "no focus, Back hovered: the focus goes to Back");
	HOLScreenTest::EndScreenTest();
}

// The line after the msgctxt "<Context>" whose msgstr is filled: true when the .po translates the key.
bool LRN_PoTranslates(const FString& Po, const FString& Context)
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
			if (Line.StartsWith("msgstr \""))
				return Line != "msgstr \"\"";
		}
	}
	return false;
}

// English and Japanese: the title's Learn button and every text of the screen are translated in Game.po.
void Test_LearnTranslations(FUnitTest& T)
{
	TArray<FString> Contexts;
	Contexts.Add("HOLTitleScreen,Learn");
	TArray<FString> Keys = HOLLearnRules::TextKeys();
	T.AssertTrue(Keys.Num() > 0, "the screen has texts");
	for (const FString& Key : Keys)
		Contexts.Add("HOLLearn," + Key);
	TArray<FString> Languages;
	Languages.Add("en");
	Languages.Add("ja");
	for (const FString& Language : Languages)
	{
		FString Po;
		const bool bRead = FFileHelper::LoadFileToString(Po, FPaths::ProjectContentDir() + "Localization/Game/" + Language + "/Game.po");
		T.AssertTrue(bRead, "Game.po read for " + Language);
		for (const FString& Context : Contexts)
			T.AssertTrue(LRN_PoTranslates(Po, Context), Language + " translation of " + Context);
	}
}
