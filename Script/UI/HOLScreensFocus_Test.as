// Gamepad / keyboard focus on the "Learn" and "How to play" screens (CELEBORN-2005, Tutoriel prio:312). Both are UHOLScriptScreen opened by
// AddToViewport; their buttons are focusable (a UButton), but nothing gave one the focus, so the D-pad and the A button had nothing to move.
// The screens now name the button the focus starts on (FocusTarget: the first ENABLED button) and give it the focus when opened and when a page
// change greys the focused one. A headless test world has no viewport, so the test asserts the choice, computed from the real built screen.
// Helpers are prefixed FCS_ (a function name twice in the script folder drops the whole compilation).

UHOLLearnScreen FCS_MakeLearn(FUnitTest& T)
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

UHOLHowToPlayScreen FCS_MakeHowToPlay(FUnitTest& T)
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

// Learn: the focus starts on an enabled button, the first one of the column (Tutorial, Guided skirmish, How to play, Back); a greyed entry is skipped.
void Test_LearnFocusStartsOnFirstEnabledButton(FUnitTest& T)
{
	UHOLLearnScreen Screen = FCS_MakeLearn(T);
	if (Screen == nullptr)
		return;
	UButton Target = Screen.FocusTarget();
	T.AssertTrue(Target != nullptr, "Learn names a button to focus");
	if (Target == nullptr)
		return;
	T.AssertTrue(Target.GetIsEnabled(), "the focused button is enabled (a greyed one cannot hold the focus)");
	if (Screen.TutorialButton.GetIsEnabled())
		T.AssertTrue(Target == Screen.TutorialButton, "the first enabled button is the Tutorial one");
	else if (Screen.GuidedSkirmishButton.GetIsEnabled())
		T.AssertTrue(Target == Screen.GuidedSkirmishButton, "Tutorial is greyed: the Guided skirmish one");
	else if (Screen.HowToPlayButton.GetIsEnabled())
		T.AssertTrue(Target == Screen.HowToPlayButton, "the first two are greyed: the How to play one");
	else
		T.AssertTrue(Target == Screen.BackButton, "only Back is left");
}

// How to play: page 1 has Previous greyed, so the focus starts on Next; on the last page Next is greyed, so it falls to Back (a greyed
// button loses the focus, and the pad would have nothing to move).
void Test_HowToPlayFocusFollowsEnabledButtons(FUnitTest& T)
{
	UHOLHowToPlayScreen Screen = FCS_MakeHowToPlay(T);
	if (Screen == nullptr)
		return;
	T.AssertTrue(Screen.FocusTarget() == Screen.NextButton, "page 1: Next is the first enabled button after Previous (greyed)");
	for (int Page = 1; Page < HOLHowToPlayRules::PageCount(); Page++)
		Screen.Press(n"HowToPlayNext");
	T.AssertFalse(Screen.NextButton.GetIsEnabled(), "the last page greys Next");
	T.AssertTrue(Screen.FocusTarget() == Screen.BackButton, "last page: the focus falls to Back");
}
