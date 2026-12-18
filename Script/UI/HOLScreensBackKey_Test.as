// Escape and the gamepad's B (the key name "ScreenBack" that UHOLScriptScreen's tick hands to KeyPressed, HOLScriptScreen.cpp) go Back on the "Learn"
// and "How to play" screens (CELEBORN-1155, Tutoriel prio:312). Both are UHOLScriptScreen opened by AddToViewport, outside the menu's screen
// stack, so Common UI's Back never reaches them: the key arrives through KeyPressed. KeyPressed is a BlueprintImplementableEvent, not callable
// from script, so the tests call HandleScreenKey, the public rule KeyPressed delegates to. Helpers are prefixed BKY_ (a function name twice in the
// script folder drops the whole compilation).

UHOLHowToPlayScreen BKY_MakeHowToPlay(FUnitTest& T)
{
	TSubclassOf<UUserWidget> Wanted = UHOLHowToPlayScreen::StaticClass();
	UHOLHowToPlayScreen Screen = Cast<UHOLHowToPlayScreen>(HOLScreenTest::CreateScreenForTest(Wanted));
	if (Screen == nullptr)
	{
		T.AssertTrue(false, "the How to play screen is created");
		return nullptr;
	}
	Screen.Build();
	return Screen;
}

UHOLLearnScreen BKY_MakeLearn(FUnitTest& T)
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

// ScreenBack (Escape or the gamepad's B, one name from the C++ tick) on How to play (any page) closes it.
void Test_HowToPlayEscapeGoesBack(FUnitTest& T)
{
	UHOLHowToPlayScreen Screen = BKY_MakeHowToPlay(T);
	if (Screen == nullptr)
		return;
	Screen.Press(n"HowToPlayNext");
	T.AssertTrue(Screen.State.bOpen, "open on page 2");
	Screen.HandleScreenKey(n"ScreenBack");
	T.AssertFalse(Screen.State.bOpen, "ScreenBack closes How to play");
	UHOLHowToPlayScreen Other = BKY_MakeHowToPlay(T);
	if (Other == nullptr)
		return;
	Other.HandleScreenKey(n"T");
	T.AssertTrue(Other.State.bOpen, "another key changes nothing");
}

// ScreenBack on Learn closes it (the title menu is under it); a key that is not Back does nothing.
void Test_LearnEscapeGoesBack(FUnitTest& T)
{
	UHOLLearnScreen Other = BKY_MakeLearn(T);
	if (Other == nullptr)
		return;
	Other.HandleScreenKey(n"T");
	T.AssertFalse(Other.bClosed, "another key leaves Learn open");
	UHOLLearnScreen Screen = BKY_MakeLearn(T);
	if (Screen == nullptr)
		return;
	Screen.HandleScreenKey(n"ScreenBack");
	T.AssertTrue(Screen.bClosed, "ScreenBack closes Learn");
}
