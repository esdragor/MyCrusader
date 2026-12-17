// The "Learn" screen (HOLLearnScreen.as, Tutoriel.md prio:308, D1064): three entries (Tutorial greyed until prio:311, Guided skirmish,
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

// Three entries in order, Tutorial greyed (the scripted tutorial is prio:311), every text in French.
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
	T.AssertFalse(HOLLearnRules::IsAvailable(HOLLearnRules::TutorialName()), "Tutorial greyed until the scripted tutorial exists");
	T.AssertTrue(HOLLearnRules::IsAvailable(HOLLearnRules::GuidedSkirmishName()), "Guided skirmish available");
	T.AssertTrue(HOLLearnRules::IsAvailable(HOLLearnRules::HowToPlayName()), "How to play available");
	TArray<FString> Keys = HOLLearnRules::TextKeys();
	T.AssertEquals(Keys.Num(), 6, "the heading, the three entries, the soon note and Back");
	for (const FString& Key : Keys)
		T.AssertFalse(HOLLearnRules::Text(Key).ToString().IsEmpty(), "French text of " + Key);
	const FString Heading = HOLLearnRules::Text("Heading").ToString();
	T.AssertEquals(Heading, "Apprendre", "the screen's heading");
}

// The built screen: the four buttons by name, Tutorial greyed and a click on it does nothing.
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
		T.AssertFalse(HOLScreenTest::IsWidgetEnabled(Tutorial), "Tutorial greyed");
	if (Guided != nullptr)
		T.AssertTrue(HOLScreenTest::IsWidgetEnabled(Guided), "Guided skirmish enabled");
	if (HowTo != nullptr)
		T.AssertTrue(HOLScreenTest::IsWidgetEnabled(HowTo), "How to play enabled");
	const bool bPressed = Screen.Press(n"LearnTutorial");
	T.AssertFalse(bPressed, "a click on the greyed Tutorial does nothing");
	T.AssertTrue(Screen.LastAction.IsNone(), "no action taken");
	T.AssertFalse(Screen.bClosed, "the screen stays open");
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
