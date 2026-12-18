// The settings screen's widget in script (D840 lot 2): UHOLSettingsScreen::Open (the title's Settings button, hol.UI.Open Settings) pushes the
// class FindScriptClass finds, the one of Script/UI/HOLSettingsScreen.as. The values its rotators offer come from the base (OptionsOf), the way
// a change reaches the settings from UHOLGameUserSettings (the rotator's handler calls the same functions; nothing is saved here).

void Test_SettingsScreenScriptClass(FUnitTest& T)
{
	const TSubclassOf<UHOLSettingsScreen> Found = UHOLSettingsScreen::FindScriptClass();
	T.AssertTrue(Found.IsValid(), "the settings screen opened by the title has a script class");
	if (Found.IsValid())
		T.AssertEquals(Found.Get().GetName().ToString(), "HOLSettingsScreenScript", "the settings screen opened by the title is HOLSettingsScreen.as's");
}

void Test_SettingsOptions(FUnitTest& T)
{
	T.AssertEquals(UHOLSettingsScreen::OptionsOf(n"Level").Num(), 5, "5 quality levels per group");
	T.AssertEquals(UHOLSettingsScreen::OptionsOf(n"Quality").Num(), 6, "the overall quality adds Custom to the 5 levels");
	T.AssertEquals(UHOLSettingsScreen::OptionsOf(n"Volume").Num(), 11, "a volume goes from 0 to 100 % in 10 steps");
	T.AssertEquals(UHOLSettingsScreen::OptionsOf(n"WindowMode").Num(), 3, "fullscreen, borderless window, window");
	T.AssertEquals(UHOLSettingsScreen::OptionsOf(n"Language").Num(), 3, "French, English, Japanese");
	T.AssertEquals(UHOLSettingsScreen::OptionsOf(n"FrameRate").Num(), 6, "5 frame rate limits and unlimited");
	T.AssertEquals(UHOLSettingsScreen::OptionsOf(n"RenderScale").Num(), 6, "6 render scales from 50 to 100 %");
	T.AssertTrue(!UHOLSettingsScreen::TextOf(n"Heading").IsEmpty(), "the screen's heading has a text");
	T.AssertTrue(!UHOLSettingsScreen::TextOf(n"Volume_Music").IsEmpty(), "a volume's label comes from its name");
}

void Test_SettingsVolumeEffect(FUnitTest& T)
{
	UHOLGameUserSettings Settings = UHOLGameUserSettings::Get();
	if (Settings == nullptr)
		return;
	const float Before = Settings.GetVolumeAt(1);
	// What the Music rotator's handler does at the step 3 of 10 (SettingChanged: SetVolumeAt(1, 3 / 10)), without saving.
	Settings.SetVolumeAt(1, float(3) / 10.0);
	T.AssertEquals(Math::RoundToInt(Settings.GetVolumeAt(1) * 10.0), 3, "the music volume read back is the step chosen");
	Settings.SetVolumeAt(1, Before);
	T.AssertEquals(Math::RoundToInt(Settings.GetVolumeAt(1) * 10.0), Math::RoundToInt(Before * 10.0), "the volume is put back");
}

void Test_SettingsQualityChoice(FUnitTest& T)
{
	T.AssertEquals(UHOLSettingsScreen::ResolveQualityChoice(2), 2, "a level of the 5 is taken as it is");
	const int Chosen = UHOLSettingsScreen::ResolveQualityChoice(5);
	T.AssertTrue(Chosen >= 0 && Chosen < 5, "Custom cannot be chosen: the rotator passes over it");
}

// prio:125 (as the Factions page's prio:123, Script/UI/HOLFactionsScreen_Test.as FS_Click): a player's click on a button of the screen through
// the path the mouse takes, the button's inner UButton (CommonUI's InternalRootButtonBase) firing OnClicked, which runs
// UCommonButtonBase::HandleButtonClicked (OnButtonBaseClicked, then its own selection toggle), never the screen's handler called
// directly. False if the button or its inner button is missing.
bool SET_Click(UUserWidget Screen, FName Name)
{
	UCommonButtonBase Button = Cast<UCommonButtonBase>(HOLScreenTest::FindWidgetByName(Screen, Name));
	UButton Root = Button != nullptr ? Cast<UButton>(HOLScreenTest::FindWidgetByName(Button, n"InternalRootButtonBase")) : nullptr;
	if (Root == nullptr)
		return false;
	Root.OnClicked.Broadcast();
	return true;
}

// Exactly one of Names shows selected (the gold of a selected button), the one at Wanted.
void SET_AssertOnlySelected(FUnitTest& T, UUserWidget Screen, const TArray<FName>& Names, int Wanted, FString When)
{
	for (int Index = 0; Index < Names.Num(); Index++)
	{
		UCommonButtonBase Button = Cast<UCommonButtonBase>(HOLScreenTest::FindWidgetByName(Screen, Names[Index]));
		T.AssertNotNull(Button, f"{Names[Index]} exists ({When})");
		if (Button == nullptr)
			continue;
		if (Index == Wanted)
			T.AssertTrue(Button.GetSelected(), f"{Names[Index]} is highlighted {When}");
		else
			T.AssertFalse(Button.GetSelected(), f"{Names[Index]} is not highlighted {When}");
	}
}

// prio:125: a click on a tab of the settings left no tab highlighted (the click's own selection toggle undid SelectTab's, as on the
// Factions page). Each of the 4 tabs clicked shows its page and stays highlighted, alone; a second click on it too.
void Test_SettingsTabClickKeepsHighlight(FUnitTest& T)
{
	const TSubclassOf<UHOLSettingsScreen> Found = UHOLSettingsScreen::FindScriptClass();
	if (!Found.IsValid())
	{
		T.AssertTrue(false, "the settings screen has a script class to create");
		return;
	}
	TSubclassOf<UUserWidget> Wanted = Found;
	UHOLSettingsScreen Screen = Cast<UHOLSettingsScreen>(HOLScreenTest::CreateScreenForTest(Wanted));
	if (Screen == nullptr)
	{
		T.AssertTrue(false, "the settings screen is created");
		return;
	}
	TArray<FName> TabNames;
	TabNames.Add(n"VideoTab");
	TabNames.Add(n"SoundTab");
	TabNames.Add(n"ControlsTab");
	TabNames.Add(n"LanguageTab");
	SET_AssertOnlySelected(T, Screen, TabNames, 0, "on opening");

	// Sound, Controls, Language, then Video again: each one alone highlighted, its page shown.
	TArray<int> Order;
	Order.Add(1);
	Order.Add(2);
	Order.Add(3);
	Order.Add(0);
	for (int Step = 0; Step < Order.Num(); Step++)
	{
		const int Tab = Order[Step];
		T.AssertTrue(SET_Click(Screen, TabNames[Tab]), f"{TabNames[Tab]} is clicked");
		T.AssertEquals(Screen.GetActiveTab(), Tab, f"the click on {TabNames[Tab]} shows its page");
		SET_AssertOnlySelected(T, Screen, TabNames, Tab, f"after a click on {TabNames[Tab]}");
	}

	// A second click on the tab already shown changes nothing.
	T.AssertTrue(SET_Click(Screen, n"VideoTab"), "VideoTab is clicked again");
	T.AssertEquals(Screen.GetActiveTab(), 0, "the second click keeps the Video page");
	SET_AssertOnlySelected(T, Screen, TabNames, 0, "after a second click on VideoTab");
	HOLScreenTest::EndScreenTest();
}
