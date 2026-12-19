// The title screen's widget in script (ECR-1): UHOLTitleScreen::FindScriptClass (the class the menu's controller pushes as the root of the
// menu layer) finds Script/UI/HOLTitleScreen.as's class; the button labels are the base's (localised in C++, namespace HOLTitleScreen), the
// same words as before the switch. The screen on top in the running menu ("menu=HOLTitleScreenScript") is checked by quick_check's captures.

void Test_TitleScreenScriptClass(FUnitTest& T)
{
	const TSubclassOf<UHOLTitleScreen> Found = UHOLTitleScreen::FindScriptClass();
	T.AssertTrue(Found.IsValid(), "the title screen pushed by the menu has a script class");
	if (Found.IsValid())
		T.AssertEquals(Found.Get().GetName().ToString(), "HOLTitleScreenScript", "the title screen pushed by the menu is HOLTitleScreen.as's");
}

void Test_TitleScreenLabels(FUnitTest& T)
{
	T.AssertEquals(UHOLTitleScreen::ButtonLabel(n"PlayButton").ToString(), "Jouer", "the Play button's label");
	T.AssertEquals(UHOLTitleScreen::ButtonLabel(n"MultiplayerButton").ToString(), "Multijoueur", "the Multiplayer button's label");
	T.AssertEquals(UHOLTitleScreen::ButtonLabel(n"SettingsButton").ToString(), "Réglages", "the Settings button's label");
	T.AssertEquals(UHOLTitleScreen::ButtonLabel(n"QuitButton").ToString(), "Quitter", "the Quit button's label");
	T.AssertEquals(UHOLTitleScreen::ButtonLabel(n"Title").ToString(), "", "a name that is not a button has no label");
}

// D1064: the Learn button (the Learn screen: Tutorial, Guided skirmish, How to play), labelled "Apprendre", between Factions and Settings.
void Test_TitleScreenLearnButton(FUnitTest& T)
{
	const FString Label = UHOLTitleScreen::ButtonLabel(n"LearnButton").ToString();
	T.AssertEquals(Label, "Apprendre", "the Learn button's label");
	const TSubclassOf<UHOLTitleScreen> Found = UHOLTitleScreen::FindScriptClass();
	if (!Found.IsValid())
	{
		T.AssertTrue(false, "the title screen has a script class");
		return;
	}
	TSubclassOf<UUserWidget> Wanted = Found;
	UHOLTitleScreen Screen = Cast<UHOLTitleScreen>(HOLScreenTest::CreateScreenForTest(Wanted));
	if (Screen == nullptr)
	{
		T.AssertTrue(false, "the title screen is created");
		return;
	}
	UWidget Learn = HOLScreenTest::FindWidgetByName(Screen, n"LearnButton");
	UWidget Factions = HOLScreenTest::FindWidgetByName(Screen, n"FactionsButton");
	UWidget Settings = HOLScreenTest::FindWidgetByName(Screen, n"SettingsButton");
	T.AssertNotNull(Learn, "the title screen has a Learn button");
	T.AssertTrue(Screen.LearnButton != nullptr, "the screen keeps it in LearnButton");
	UVerticalBox Column = Cast<UVerticalBox>(HOLScreenTest::FindWidgetByName(Screen, n"Column"));
	if (Learn != nullptr && Factions != nullptr && Settings != nullptr && Column != nullptr)
	{
		T.AssertEquals(Column.GetChildIndex(Learn), Column.GetChildIndex(Factions) + 1, "Apprendre right under Factions");
		T.AssertEquals(Column.GetChildIndex(Settings), Column.GetChildIndex(Learn) + 1, "Réglages right under Apprendre");
	}
	HOLScreenTest::EndScreenTest();
}

// CELEBORN-1115 (prio:312): the gamepad's B on the title with Learn open over it. The first B hands Common UI to the Gamepad input type, which puts
// the focus on the title's PlayButton (under Learn, out of its focus path): Learn's own OnPreviewKeyDown never sees the second B (seen:
// celeborn_learn_pad_b). The title forwards Back to the open Learn screen through HOLLearnOpen::PressBack (How to play first, then Learn).
void Test_TitleForwardsBackToTheOpenLearnScreen(FUnitTest& T)
{
	const TSubclassOf<UHOLTitleScreen> Found = UHOLTitleScreen::FindScriptClass();
	if (!Found.IsValid())
	{
		T.AssertTrue(false, "the title screen has a script class");
		return;
	}
	TSubclassOf<UUserWidget> Wanted = Found;
	UHOLTitleScreenScript Title = Cast<UHOLTitleScreenScript>(HOLScreenTest::CreateScreenForTest(Wanted));
	UHOLLearnScreen Learn = Cast<UHOLLearnScreen>(HOLScreenTest::CreateScreenForTest(UHOLLearnScreen::StaticClass()));
	UHOLHowToPlayScreen HowTo = Cast<UHOLHowToPlayScreen>(HOLScreenTest::CreateScreenForTest(UHOLHowToPlayScreen::StaticClass()));
	UHOLLearnEntry LearnEntry = UHOLLearnEntry::Get();
	UHOLHowToPlayEntry HowToEntry = UHOLHowToPlayEntry::Get();
	if (Title == nullptr || Learn == nullptr || HowTo == nullptr || LearnEntry == nullptr || HowToEntry == nullptr)
	{
		T.AssertTrue(false, "the title, Learn and How to play screens and their entries exist in the test world");
		HOLScreenTest::EndScreenTest();
		return;
	}
	Learn.bDryRun = true;
	Learn.Build();
	HowTo.Build();
	// Nothing open: the key is not the title's.
	const bool bNoneOpen = Title.ForwardBackToLearn(EKeys::Gamepad_FaceButton_Right, false);
	T.AssertFalse(bNoneOpen, "with no Learn screen open the title leaves B alone");
	LearnEntry.Screen = Learn;
	// A key that is not Back, and a repeat of B, are left alone.
	const bool bOtherKey = Title.ForwardBackToLearn(EKeys::Gamepad_FaceButton_Bottom, false);
	T.AssertFalse(bOtherKey, "A is not Back");
	const bool bRepeat = Title.ForwardBackToLearn(EKeys::Gamepad_FaceButton_Right, true);
	T.AssertFalse(bRepeat, "a repeat of B is not a second press");
	T.AssertFalse(Learn.bClosed, "neither of those closed Learn");
	// How to play over Learn: B closes How to play only, then the next B closes Learn.
	HowToEntry.Screen = HowTo;
	const bool bFirst = Title.ForwardBackToLearn(EKeys::Gamepad_FaceButton_Right, false);
	T.AssertTrue(bFirst, "the first B is taken by the title");
	T.AssertFalse(HowTo.State.bOpen, "the first B closes How to play");
	T.AssertFalse(Learn.bClosed, "the first B leaves Learn open");
	const bool bSecond = Title.ForwardBackToLearn(EKeys::Gamepad_FaceButton_Right, false);
	T.AssertTrue(bSecond, "the second B is taken by the title");
	T.AssertTrue(Learn.bClosed, "the second B closes Learn");
	// Escape does the same (a keyboard on the title with Learn open).
	Learn.bClosed = false;
	const bool bEscape = Title.ForwardBackToLearn(EKeys::Escape, false);
	T.AssertTrue(bEscape, "Escape is Back as well");
	T.AssertTrue(Learn.bClosed, "Escape closes Learn");
	LearnEntry.Screen = nullptr;
	HowToEntry.Screen = nullptr;
	HOLScreenTest::EndScreenTest();
}

// CELEBORN-V5-1515 (prio:312): after B closes Learn the title drew Factions hovered (gold) under Common UI's stale analog cursor although the
// pad focus was on Play (seen: celeborn_learn_pad_b_hover). The fix: while Common UI is on Gamepad the six title buttons take no part in the hit
// test (HitTestInvisible), the mouse gives them back (Visible). The scenario covers the live Common UI switch; this checks the rule the Tick applies.
void Test_TitleButtonsLeaveTheHitTestOnGamepad(FUnitTest& T)
{
	const TSubclassOf<UHOLTitleScreen> Found = UHOLTitleScreen::FindScriptClass();
	if (!Found.IsValid())
	{
		T.AssertTrue(false, "the title screen has a script class");
		return;
	}
	TSubclassOf<UUserWidget> Wanted = Found;
	UHOLTitleScreenScript Title = Cast<UHOLTitleScreenScript>(HOLScreenTest::CreateScreenForTest(Wanted));
	if (Title == nullptr)
	{
		T.AssertTrue(false, "the title screen is created");
		return;
	}
	TArray<UHOLButton> Buttons;
	Buttons.Add(Title.PlayButton); Buttons.Add(Title.MultiplayerButton); Buttons.Add(Title.FactionsButton);
	Buttons.Add(Title.LearnButton); Buttons.Add(Title.SettingsButton); Buttons.Add(Title.QuitButton);
	Title.SetTitleHitTest(true);
	int PadInvisible = 0;
	for (UHOLButton Button : Buttons)
	{
		if (Button != nullptr && Button.GetVisibility() == ESlateVisibility::HitTestInvisible)
			PadInvisible++;
	}
	T.AssertEquals(PadInvisible, 6, "on the pad all six title buttons are out of the hit test (no stale hover)");
	Title.SetTitleHitTest(false);
	int MouseVisible = 0;
	for (UHOLButton Button : Buttons)
	{
		if (Button != nullptr && Button.GetVisibility() == ESlateVisibility::Visible)
			MouseVisible++;
	}
	T.AssertEquals(MouseVisible, 6, "with the mouse all six title buttons take the hit test again");
	HOLScreenTest::EndScreenTest();
}