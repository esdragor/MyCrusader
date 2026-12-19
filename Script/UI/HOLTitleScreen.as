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
	// and sent to the Learn screen's Back (How to play first when it is open over Learn, as hol.UI.Learn Back does). The first B puts Common UI on
	// the Gamepad input type, whose router gives the focus to the title's PlayButton, under Learn and out of its focus path: Learn's and How to
	// play's own OnPreviewKeyDown never see the next B, this one (the title is on the focus path) does.
	bool ForwardBackToLearn(FKey Key, bool bRepeat)
	{
		if (bRepeat || (Key != EKeys::Escape && Key != EKeys::Gamepad_FaceButton_Right))
			return false;
		UHOLLearnEntry Entry = UHOLLearnEntry::Get();
		if (Entry == nullptr || Entry.Screen == nullptr || Entry.Screen.bClosed)
			return false;
		return HOLLearnOpen::PressBack(Entry.Screen);
	}

	// Slate's preview key, once per press: the title is on the focus path of the PlayButton the router focuses (see ForwardBackToLearn).
	UFUNCTION(BlueprintOverride)
	FEventReply OnPreviewKeyDown(FGeometry MyGeometry, FKeyEvent InKeyEvent)
	{
		if (ForwardBackToLearn(InKeyEvent.GetKey(), InKeyEvent.IsRepeat()))
			return FEventReply::Handled();
		return FEventReply::Unhandled();
	}
	// CELEBORN-V4C: the title button drawn gold (Slate hover) while a pad plays. Seen at the journal (celeborn_learn_pad_b): the first B
	// switches Common UI to Gamepad, whose analog cursor moves the (script) cursor to the centre of the focused Learn button
	// (960,638 -> 960,583); when Learn closes, the title button under that stale cursor (Factions) is drawn hovered although the pad focus is on Play.
	// With the Escape key the cursor stays on Learn (real mouse position) and Learn is the hovered one: that is a true hover.
	FString LastTitleState = "";

	FString HoveredTitleButtons()
	{
		FString Out = "";
		if (PlayButton != nullptr && PlayButton.IsHovered()) Out += " Play";
		if (MultiplayerButton != nullptr && MultiplayerButton.IsHovered()) Out += " Multiplayer";
		if (FactionsButton != nullptr && FactionsButton.IsHovered()) Out += " Factions";
		if (LearnButton != nullptr && LearnButton.IsHovered()) Out += " Learn";
		if (SettingsButton != nullptr && SettingsButton.IsHovered()) Out += " Settings";
		if (QuitButton != nullptr && QuitButton.IsHovered()) Out += " Quit";
		if (Out == "")
			return " none";
		return Out;
	}

	bool IsGamepadInput()
	{
		UCommonInputSubsystem Input = UCommonInputSubsystem::Get(GetOwningLocalPlayer());
		return Input != nullptr && Input.GetCurrentInputType() == ECommonInputType::Gamepad;
	}

	bool bPadHitTest = false;

	void SetTitleHitTest(bool bPad)
	{
		if (bPad == bPadHitTest)
			return;
		bPadHitTest = bPad;
		ESlateVisibility Mode = ESlateVisibility::Visible;
		if (bPad) Mode = ESlateVisibility::HitTestInvisible;
		TArray<UHOLButton> Buttons;
		Buttons.Add(PlayButton); Buttons.Add(MultiplayerButton); Buttons.Add(FactionsButton);
		Buttons.Add(LearnButton); Buttons.Add(SettingsButton); Buttons.Add(QuitButton);
		for (UHOLButton Button : Buttons)
		{
			if (Button != nullptr)
				Button.SetVisibility(Mode);
		}
	}

	// Once a frame: one journal line per change of (input type, Learn open, hovered buttons), for the scenarios.
	UFUNCTION(BlueprintOverride)
	void Tick(FGeometry MyGeometry, float DeltaTime)
	{
		// The fix: on the pad the cursor is not the player's, so no title button takes part in the hit test (no stale hover); the mouse gives it back.
		SetTitleHitTest(IsGamepadInput());
		UHOLLearnEntry Entry = UHOLLearnEntry::Get();
		bool bLearnOpen = Entry != nullptr && Entry.Screen != nullptr && !Entry.Screen.bClosed;
		FString InputName = "Mouse";
		if (IsGamepadInput()) InputName = "Gamepad";
		FString LearnName = "closed";
		if (bLearnOpen) LearnName = "open";
		FString Now = f"input={InputName} learn={LearnName} hover={HoveredTitleButtons()}";
		if (Now != LastTitleState)
		{
			LastTitleState = Now;
			Log(n"LogHOLMatch", f"Title: {Now}");
		}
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
