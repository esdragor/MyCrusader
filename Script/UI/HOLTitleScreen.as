// The title screen's widget in script (ECR-1, D840/D839): the menu's controller pushes the class UHOLTitleScreen::FindScriptClass finds, the one
// of this file, as the root of the menu layer. Its column (the game's name, Play, Multiplayer, Factions, Learn, Settings, Quit) and the version are
// built here (BuildTitle, in place of BuildLayout), with the same widget names the scenarios and hol.UI.Click / hol.Mouse.Click use; a click goes to
// the actions kept in the base (the New game, Multiplayer, Factions and Settings screens, the quit confirmation), Learn to the script's Learn screen
// (HOLLearnScreen.as, D1064). The triple click of the faction cheat, the
// focus and the localised labels stay in the base (C++).
class UHOLTitleScreenScript : UHOLTitleScreen
{
	UFUNCTION(BlueprintOverride)
	void BuildTitle()
	{
		UVerticalBox Column = MakeTitleColumn();
		// The game's name is not translated.
		Title = AddTitleText(Column, n"Title", FText::FromString("Heroes of Liberty"), true);
		// Hit-testable, so that a click on the title reaches the screen (the faction cheat, the base's NativeOnMouseButtonDown).
		if (Title != nullptr)
			Title.SetVisibility(ESlateVisibility::Visible);
		PlayButton = AddTitleButtonNamed(Column, n"PlayButton");
		MultiplayerButton = AddTitleButtonNamed(Column, n"MultiplayerButton");
		// D1062: the Factions page.
		FactionsButton = AddTitleButtonNamed(Column, n"FactionsButton");
		// D1064: the Learn screen (Tutorial, Guided skirmish, How to play).
		LearnButton = AddTitleButtonNamed(Column, n"LearnButton");
		SettingsButton = AddTitleButtonNamed(Column, n"SettingsButton");
		QuitButton = AddTitleButtonNamed(Column, n"QuitButton");
		// The version (R1.7), small in the bottom right corner.
		AddVersionText();
	}

	UHOLButton AddTitleButtonNamed(UVerticalBox Column, FName Name)
	{
		UHOLButton Button = AddTitleButton(Column, Name, UHOLTitleScreen::ButtonLabel(Name));
		if (Button != nullptr)
			Button.OnButtonBaseClicked.AddUFunction(this, n"HandleButtonClicked");
		return Button;
	}

	// Back (Escape / the gamepad's B) while the Learn screen is open over the title (CELEBORN-1115, prio:312): returns true when the key was taken
	// and sent to the Learn screen's Back. STUB (red): not written yet.
	bool ForwardBackToLearn(FKey Key, bool bRepeat)
	{
		return false;
	}
	UFUNCTION()
	void HandleButtonClicked(UCommonButtonBase Button)
	{
		if (Button == nullptr)
			return;
		if (Button == PlayButton)
			OpenNewGame();
		else if (Button == MultiplayerButton)
			OpenMultiplayer();
		else if (Button == FactionsButton)
			OpenFactions();
		else if (Button == LearnButton)
			HOLLearnOpen::Open();
		else if (Button == SettingsButton)
			OpenSettings();
		else if (Button == QuitButton)
			AskQuit();
	}
}
