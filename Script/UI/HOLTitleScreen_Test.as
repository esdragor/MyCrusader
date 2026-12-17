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
