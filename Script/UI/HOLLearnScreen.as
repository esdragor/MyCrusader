// The "Learn" screen (Tutoriel.md prio:308, D1063, D1064), on the generic script screen base UHOLScriptScreen: the title screen's
// "Apprendre" button (LearnButton, Script/UI/HOLTitleScreen.as) opens it over the menu. A heading and three entries:
// - Tutorial: the scripted tutorial's own launch (prio:311, HOLTutorialChapters::PrepareLaunch, the command hol.Tutorial.Start's path);
// - Guided skirmish: the guided skirmish's own launch (HOLTutorialGuidedSkirmish::PrepareLaunch, the command hol.Tutorial.GuidedSkirmish's
//   path: the configuration file, then hol.UI.NewGame.Launch <file>); the screen closes as the match starts;
// - How to play: the How to play screen (HOLHowToPlayScreen.as) over this one, whose Back uncovers this screen again;
// and Back, which closes it (the title screen is under it). Like How to play, it sits on the viewport (z 40, How to play at 50): hol.Mouse.Click
// <name> does not find it, hol.UI.Learn [Button] presses its buttons by the click's path (Press). Describe reports "learn: open" / "learn: closed".

namespace HOLLearnRules
{
	FName TutorialName() { return n"LearnTutorial"; }
	FName GuidedSkirmishName() { return n"LearnGuidedSkirmish"; }
	FName HowToPlayName() { return n"LearnHowToPlay"; }
	FName BackName() { return n"LearnBack"; }

	// The entries in their order on screen (Back is not an entry).
	TArray<FName> Entries()
	{
		TArray<FName> List;
		List.Add(TutorialName());
		List.Add(GuidedSkirmishName());
		List.Add(HowToPlayName());
		return List;
	}

	// Every entry is available since the scripted tutorial's lot 1 (prio:311).
	bool IsAvailable(FName Entry)
	{
		return Entries().Contains(Entry);
	}

	// The action of a button's name (NAME_None: not a button of this screen).
	FName ActionOf(FName Name)
	{
		if (Name == TutorialName()) return n"Tutorial";
		if (Name == GuidedSkirmishName()) return n"GuidedSkirmish";
		if (Name == HowToPlayName()) return n"HowToPlay";
		if (Name == BackName()) return n"Back";
		return NAME_None;
	}

	// The label key of an entry's button.
	FString LabelKey(FName Entry)
	{
		if (Entry == TutorialName()) return "Tutorial";
		if (Entry == GuidedSkirmishName()) return "GuidedSkirmish";
		if (Entry == HowToPlayName()) return "HowToPlay";
		return "Back";
	}

	// French source (NSLOCTEXT, namespace HOLLearn, gathered from Script/), English and Japanese in Content/Localization/Game/{en,ja}/Game.po
	// (Tools/Localization/fill_po.py).
	FText Text(const FString& Key)
	{
		if (Key == "Heading") return NSLOCTEXT("HOLLearn", "Heading", "Apprendre");
		if (Key == "Tutorial") return NSLOCTEXT("HOLLearn", "Tutorial", "Tutoriel");
		if (Key == "GuidedSkirmish") return NSLOCTEXT("HOLLearn", "GuidedSkirmish", "Escarmouche guidée");
		if (Key == "HowToPlay") return NSLOCTEXT("HOLLearn", "HowToPlay", "Comment jouer");
		if (Key == "Back") return NSLOCTEXT("HOLLearn", "Back", "Retour");
		return FText::FromString("");
	}

	TArray<FString> TextKeys()
	{
		TArray<FString> Keys;
		Keys.Add("Heading");
		Keys.Add("Tutorial");
		Keys.Add("GuidedSkirmish");
		Keys.Add("HowToPlay");
		Keys.Add("Back");
		return Keys;
	}
}

// The colour of a menu button (Learn, How to play): the plain blue-grey, or the gold of the one holding the pad / keyboard focus (CELEBORN-2215).
namespace HOLFocusStyle
{
	FLinearColor ColorOf(bool bFocused)
	{
		return bFocused ? FLinearColor(0.95, 0.72, 0.2, 1.0) : FLinearColor(0.22, 0.24, 0.34, 1.0);
	}
}

class UHOLLearnScreen : UHOLScriptScreen
{
	// Tests: the actions are recorded, the match is not started and How to play is not opened (no viewport in a test world).
	bool bDryRun = false;
	bool bClosed = false;
	FName LastAction;
	FString LastLaunchLine;
	UButton TutorialButton;
	UButton GuidedSkirmishButton;
	UButton HowToPlayButton;
	UButton BackButton;

	void Build()
	{
		UCanvasPanel Canvas = Cast<UCanvasPanel>(ConstructWidget(UCanvasPanel, n"LearnRoot"));
		SetRootWidget(Canvas);
		// A dark backdrop over the whole screen: the title menu under it does not show through nor take the clicks.
		UBorder Backdrop = Cast<UBorder>(ConstructWidget(UBorder, n"LearnBackdrop"));
		Backdrop.SetBrushColor(FLinearColor(0.02, 0.02, 0.03, 0.92));
		UCanvasPanelSlot BackdropSlot = Canvas.AddChildToCanvas(Backdrop);
		BackdropSlot.SetAnchors(FAnchors(0.0, 0.0, 1.0, 1.0));
		BackdropSlot.SetOffsets(FMargin(0.0, 0.0, 0.0, 0.0));
		UBorder Panel = Cast<UBorder>(ConstructWidget(UBorder, n"LearnPanel"));
		Panel.SetBrushColor(FLinearColor(0.05, 0.05, 0.08, 1.0));
		Panel.SetPadding(FMargin(32.0, 20.0, 32.0, 20.0));
		UCanvasPanelSlot PanelSlot = Canvas.AddChildToCanvas(Panel);
		PanelSlot.SetAutoSize(true);
		PanelSlot.SetAnchors(FAnchors(0.5, 0.5));
		PanelSlot.SetAlignment(FVector2D(0.5, 0.5));
		UVerticalBox Column = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, n"LearnColumn"));
		Panel.SetContent(Column);

		UCommonTextBlock Heading = Label(HOLLearnRules::Text("Heading"), UHOLTextStyleHeading::StaticClass());
		UVerticalBoxSlot HeadingSlot = Column.AddChildToVerticalBox(Heading);
		HeadingSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Center);
		HeadingSlot.SetPadding(FMargin(0.0, 0.0, 0.0, 16.0));

		TutorialButton = MakeEntry(Column, HOLLearnRules::TutorialName(), 4.0);
		GuidedSkirmishButton = MakeEntry(Column, HOLLearnRules::GuidedSkirmishName(), 4.0);
		HowToPlayButton = MakeEntry(Column, HOLLearnRules::HowToPlayName(), 4.0);
		// Back a little apart from the entries.
		BackButton = MakeEntry(Column, HOLLearnRules::BackName(), 20.0);
		ChainNavigation();
	}

	// Arrow keys / D-pad stay inside the column (CELEBORN-1145, prio:312): the screen sits over the title in the same window, and Slate's
	// spatial navigation left it as soon as a neighbour behind was closer (seen: Down from Comment jouer went to the title's Learn button, then
	// Enter opened the Factions page). Up / Down go to the next enabled-or-not entry in the column's order, the ends and Left / Right stop.
	void ChainNavigation()
	{
		// Only the ENABLED entries are in the chain (CELEBORN-1235): an explicit rule onto a greyed button would hand it the focus, and a greyed
		// button cannot press nor give the focus back (Tutorial or Guided skirmish greyed = "soon").
		TArray<UButton> Candidates;
		Candidates.Add(TutorialButton);
		Candidates.Add(GuidedSkirmishButton);
		Candidates.Add(HowToPlayButton);
		Candidates.Add(BackButton);
		TArray<UButton> Chain;
		for (int I = 0; I < Candidates.Num(); I++)
		{
			Candidates[I].SetNavigationRuleBase(EUINavigation::Up, EUINavigationRule::Stop);
			Candidates[I].SetNavigationRuleBase(EUINavigation::Down, EUINavigationRule::Stop);
			if (Candidates[I].GetIsEnabled())
				Chain.Add(Candidates[I]);
		}
		for (int I = 0; I < Chain.Num(); I++)
		{
			Chain[I].SetNavigationRuleBase(EUINavigation::Left, EUINavigationRule::Stop);
			Chain[I].SetNavigationRuleBase(EUINavigation::Right, EUINavigationRule::Stop);
			if (I > 0)
				Chain[I].SetNavigationRuleExplicit(EUINavigation::Up, Chain[I - 1]);
			else
				Chain[I].SetNavigationRuleBase(EUINavigation::Up, EUINavigationRule::Stop);
			if (I < Chain.Num() - 1)
				Chain[I].SetNavigationRuleExplicit(EUINavigation::Down, Chain[I + 1]);
			else
				Chain[I].SetNavigationRuleBase(EUINavigation::Down, EUINavigationRule::Stop);
		}
	}

	UCommonTextBlock Label(FText Text, TSubclassOf<UCommonTextStyle> Style)
	{
		UCommonTextBlock Shown = Cast<UCommonTextBlock>(ConstructWidget(UCommonTextBlock));
		Shown.SetStyle(Style);
		Shown.SetText(Text);
		return Shown;
	}

	// One entry: a button of fixed width (the column stays even).
	UButton MakeEntry(UVerticalBox Column, FName Name, float Top)
	{
		UButton Button = Cast<UButton>(ConstructWidget(UButton, Name));
		Button.SetBackgroundColor(FLinearColor(0.22, 0.24, 0.34, 1.0));
		UCommonTextBlock Text = Label(HOLLearnRules::Text(HOLLearnRules::LabelKey(Name)), UHOLTextStyleHUDHeading::StaticClass());
		Button.SetContent(Text);
		Button.OnClicked.AddUFunction(this, Name == HOLLearnRules::TutorialName() ? n"OnTutorial"
			: (Name == HOLLearnRules::GuidedSkirmishName() ? n"OnGuidedSkirmish" : (Name == HOLLearnRules::HowToPlayName() ? n"OnHowToPlay" : n"OnBack")));
		USizeBox Box = Cast<USizeBox>(ConstructWidget(USizeBox));
		Box.SetWidthOverride(320.0);
		Box.SetContent(Button);
		Button.SetIsEnabled(Name == HOLLearnRules::BackName() || HOLLearnRules::IsAvailable(Name));
		UVerticalBoxSlot BoxSlot = Column.AddChildToVerticalBox(Box);
		BoxSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Center);
		BoxSlot.SetPadding(FMargin(0.0, Top, 0.0, 4.0));
		return Button;
	}

	void Close()
	{
		bClosed = true;
		RemoveFromParent();
		if (!bDryRun)
			HOLLearnOpen::Forget(this);
		Log(n"LogHOLUI", "Learn: learn: closed");
	}

	void Act(FName Action)
	{
		LastAction = Action;
		if (Action == n"Tutorial")
		{
			// The scripted tutorial's own launch (the command hol.Tutorial.Start's path).
			LastLaunchLine = HOLTutorialChapters::PrepareLaunch();
			Log(n"LogHOLUI", "Learn: tutorial");
			Close();
			if (!bDryRun && !LastLaunchLine.IsEmpty())
				System::ExecuteConsoleCommand(LastLaunchLine);
		}
		else if (Action == n"GuidedSkirmish")
		{
			// The guided skirmish's own launch (the command hol.Tutorial.GuidedSkirmish's path), no second way to start it.
			LastLaunchLine = HOLTutorialGuidedSkirmish::PrepareLaunch();
			Log(n"LogHOLUI", "Learn: guided skirmish");
			Close();
			if (!bDryRun && !LastLaunchLine.IsEmpty())
				System::ExecuteConsoleCommand(LastLaunchLine);
		}
		else if (Action == n"HowToPlay")
		{
			Log(n"LogHOLUI", "Learn: how to play");
			if (!bDryRun)
				HOLHowToPlayOpen::Open();
		}
		else if (Action == n"Back")
		{
			Close();
		}
	}

	UFUNCTION()
	void OnTutorial()
	{
		Press(HOLLearnRules::TutorialName());
	}

	UFUNCTION()
	void OnGuidedSkirmish()
	{
		Press(HOLLearnRules::GuidedSkirmishName());
	}

	UFUNCTION()
	void OnHowToPlay()
	{
		Press(HOLLearnRules::HowToPlayName());
	}

	UFUNCTION()
	void OnBack()
	{
		Press(HOLLearnRules::BackName());
	}

	UFUNCTION(BlueprintOverride)
	bool ClickWidget(FName Name)
	{
		return Press(Name);
	}

	// Escape / the gamepad's B (CELEBORN-1155, prio:312): outside the menu's screen stack (AddToViewport), so Common UI's Back never reaches this
	// screen; UHOLScriptScreen's tick hands the polled key here. How to play opens over this screen and gets the same key: while it is open,
	// it alone goes Back (the key would otherwise close both).
	UFUNCTION(BlueprintOverride)
	void KeyPressed(FName KeyName)
	{
		HandleScreenKey(KeyName);
	}

	// The same keys by Slate's preview key (CELEBORN-1025, prio:312): on the title screen the menu's input mode is UI only, the viewport never hands the
	// key to the player controller, so the tick's WasInputKeyJustPressed stays false and Escape did nothing (seen: celeborn_learn_escape). The preview key
	// goes down the focus path from this screen (the focused button is its descendant), once per press; Handled keeps the key from the game's own handling.
	UFUNCTION(BlueprintOverride)
	FEventReply OnPreviewKeyDown(FGeometry MyGeometry, FKeyEvent InKeyEvent)
	{
		FKey Key = InKeyEvent.GetKey();
		if (InKeyEvent.IsRepeat() || (Key != EKeys::Escape && Key != EKeys::Gamepad_FaceButton_Right))
			return FEventReply::Unhandled();
		HandleScreenKey(n"ScreenBack");
		return FEventReply::Handled();
	}

	// The key rule of KeyPressed, public so a script test can call it (the BlueprintImplementableEvent KeyPressed is not callable from script).
	void HandleScreenKey(FName KeyName)
	{
		if (KeyName != n"Escape" && KeyName != n"GamepadBack" && KeyName != n"ScreenBack")
			return;
		UHOLHowToPlayEntry Entry = UHOLHowToPlayEntry::Get();
		if (!bDryRun && Entry != nullptr && Entry.Screen != nullptr)
			return;
		Press(HOLLearnRules::BackName());
	}

	// The button the gamepad / keyboard focus starts on (CELEBORN-2005, prio:312): the first ENABLED one of the column, Back last. A UButton keeps
	// Slate's default focus navigation, so once one holds the focus the D-pad / arrows move between the others and A / Enter presses it.
	UButton FocusTarget()
	{
		if (TutorialButton != nullptr && TutorialButton.GetIsEnabled()) return TutorialButton;
		if (GuidedSkirmishButton != nullptr && GuidedSkirmishButton.GetIsEnabled()) return GuidedSkirmishButton;
		if (HowToPlayButton != nullptr && HowToPlayButton.GetIsEnabled()) return HowToPlayButton;
		return BackButton;
	}

	// Gives the focus to FocusTarget: only on the viewport (a test world or a closed screen has no Slate focus to give).
	void FocusFirst()
	{
		FocusButton(FocusTarget());
	}

	// The button the screen last asked the focus for (CELEBORN-2240): a headless test world has no Slate focus to read back, so the request is kept.
	UButton FocusAsked;

	void FocusButton(UButton Target)
	{
		FocusAsked = Target;
		APlayerController Pad = GetOwningPlayer();
		if (Target != nullptr && Pad != nullptr && IsInViewport())
			Target.SetUserFocus(Pad);
	}

	// How to play was closed over this screen (CELEBORN-2240, prio:312): its Back button held the focus and is gone, so the pad would have
	// nothing to move. The focus goes back to the button the player pressed to open it (How to play), else to the first enabled one.
	void ReturnFocus()
	{
		if (HowToPlayButton != nullptr && HowToPlayButton.GetIsEnabled())
			FocusButton(HowToPlayButton);
		else
			FocusFirst();
	}

	// The focus style (CELEBORN-2215): the button holding the pad / keyboard focus shows apart from the others (a UButton draws no focus
	// by itself); Focused null: every button plain.
	void ShowFocus(UButton Focused)
	{
		TutorialButton.SetBackgroundColor(HOLFocusStyle::ColorOf(Focused == TutorialButton));
		GuidedSkirmishButton.SetBackgroundColor(HOLFocusStyle::ColorOf(Focused == GuidedSkirmishButton));
		HowToPlayButton.SetBackgroundColor(HOLFocusStyle::ColorOf(Focused == HowToPlayButton));
		BackButton.SetBackgroundColor(HOLFocusStyle::ColorOf(Focused == BackButton));
	}

	// Each frame: the button that holds the user focus (Slate moves it with the D-pad / arrows) is the one drawn apart.
	UFUNCTION(BlueprintOverride)
	void Tick(FGeometry MyGeometry, float DeltaTime)
	{
		UButton Focused = nullptr;
		if (TutorialButton.HasAnyUserFocus()) Focused = TutorialButton;
		else if (GuidedSkirmishButton.HasAnyUserFocus()) Focused = GuidedSkirmishButton;
		else if (HowToPlayButton.HasAnyUserFocus()) Focused = HowToPlayButton;
		else if (BackButton.HasAnyUserFocus()) Focused = BackButton;
		ShowFocus(Focused);
		KeepFocus(Focused, HoveredButton());
	}

	UButton HoveredButton()
	{
		if (TutorialButton.IsHovered()) return TutorialButton;
		if (GuidedSkirmishButton.IsHovered()) return GuidedSkirmishButton;
		if (HowToPlayButton.IsHovered()) return HowToPlayButton;
		if (BackButton.IsHovered()) return BackButton;
		return nullptr;
	}

	// Pad navigation (CELEBORN-2250, prio:312): Common UI's gamepad cursor drops the user focus as soon as the D-pad moves it (log: "focus none /
	// hover G" one frame after the first Down), so the pad moved ONE step and then nothing. No button holds the focus while one is under the
	// pointer: the focus follows it. Left alone while How to play is open over this screen (its buttons hold the focus then).
	void KeepFocus(UButton Focused, UButton Hovered)
	{
		if (Focused != nullptr || Hovered == nullptr || bClosed || !Hovered.GetIsEnabled())
			return;
		UHOLHowToPlayEntry HowTo = UHOLHowToPlayEntry::Get();
		if (HowTo != nullptr && HowTo.Screen != nullptr)
			return;
		FocusButton(Hovered);
	}

	// The button named Name pressed (a greyed or unknown one: false, nothing changes); the mouse click, ClickWidget and hol.UI.Learn <Button> come here.
	bool Press(FName Name)
	{
		UButton Button = nullptr;
		if (Name == HOLLearnRules::TutorialName()) Button = TutorialButton;
		else if (Name == HOLLearnRules::GuidedSkirmishName()) Button = GuidedSkirmishButton;
		else if (Name == HOLLearnRules::HowToPlayName()) Button = HowToPlayButton;
		else if (Name == HOLLearnRules::BackName()) Button = BackButton;
		if (bClosed || Button == nullptr || !Button.GetIsEnabled())
			return false;
		Act(HOLLearnRules::ActionOf(Name));
		return true;
	}

	// What the screen shows, for the tests and hol.HUD.Report's line (Describe is not callable from script).
	FString ReportLine() const
	{
		return bClosed ? "learn: closed" : "learn: open";
	}

	UFUNCTION(BlueprintOverride)
	FString Describe() const
	{
		return ReportLine();
	}
}

// The open screen, one per world (the title's button opens it once; Back and Guided skirmish forget it).
class UHOLLearnEntry : UScriptWorldSubsystem
{
	UHOLLearnScreen Screen;
}

namespace HOLLearnOpen
{
	void Open()
	{
		APlayerController Controller = Gameplay::GetPlayerController(0);
		UHOLLearnEntry Entry = UHOLLearnEntry::Get();
		if (Controller == nullptr || Entry == nullptr)
		{
			Log(n"LogHOLUI", "Learn: open refused (no local player)");
			return;
		}
		if (Entry.Screen == nullptr)
		{
			UHOLLearnScreen Screen = Cast<UHOLLearnScreen>(WidgetBlueprint::CreateWidget(UHOLLearnScreen, Controller));
			Screen.Build();
			Screen.AddToViewport(40);
			Screen.FocusFirst();
			Entry.Screen = Screen;
		}
		Log(n"LogHOLUI", "Learn: learn: open");
	}

	// Back (hol.UI.Learn Back, CELEBORN-2215): while How to play is open over Learn, Back is How to play's (it closes and uncovers Learn, as its own
	// Back button does); otherwise Learn's own Back.
	bool PressBack(UHOLLearnScreen Screen)
	{
		UHOLHowToPlayEntry HowTo = UHOLHowToPlayEntry::Get();
		if (HowTo != nullptr && HowTo.Screen != nullptr)
			return HowTo.Screen.Press(n"HowToPlayBack");
		return Screen.Press(HOLLearnRules::BackName());
	}

	// How to play just closed (its Act calls this): the Learn screen under it, if it is open, takes the focus back.
	void Uncovered()
	{
		UHOLLearnEntry Entry = UHOLLearnEntry::Get();
		if (Entry != nullptr && Entry.Screen != nullptr && !Entry.Screen.bClosed)
			Entry.Screen.ReturnFocus();
	}

	void Forget(UHOLLearnScreen Screen)
	{
		UHOLLearnEntry Entry = UHOLLearnEntry::Get();
		if (Entry != nullptr && Entry.Screen == Screen)
			Entry.Screen = nullptr;
	}
}

// hol.UI.Learn [Tutorial|GuidedSkirmish|HowToPlay|Back]: opens the screen (the title's Learn button's path); with an argument, presses that
// button of the open screen (Press, the mouse click's path: a greyed button does nothing). Used by Tools/Scenarios/ecran_apprendre.txt.
void HOLUILearnCommand(const TArray<FString>& Args)
{
	HOLLearnOpen::Open();
	UHOLLearnEntry Entry = UHOLLearnEntry::Get();
	if (Args.Num() > 0 && Entry != nullptr && Entry.Screen != nullptr)
	{
		const FName Wanted = FName("Learn" + Args[0]);
		const bool bDone = Wanted == HOLLearnRules::BackName() ? HOLLearnOpen::PressBack(Entry.Screen) : Entry.Screen.Press(Wanted);
		if (!bDone)
			Log(n"LogHOLUI", "Learn: " + Args[0] + " refused (greyed or unknown)");
	}
}

const FConsoleCommand HOLUILearnConsole("hol.UI.Learn", n"HOLUILearnCommand");
