// The "Learn" screen (Tutoriel.md prio:308, D1063, D1064), on the generic script screen base UHOLScriptScreen: the title screen's
// "Apprendre" button (LearnButton, Script/UI/HOLTitleScreen.as) opens it over the menu. A heading and three entries:
// - Tutorial: greyed with a "soon" note until the scripted tutorial exists (prio:311);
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

	// The scripted tutorial does not exist yet (prio:311): its entry is greyed.
	bool IsAvailable(FName Entry)
	{
		return Entry != TutorialName();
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
		if (Key == "Soon") return NSLOCTEXT("HOLLearn", "Soon", "bientôt");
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
		Keys.Add("Soon");
		Keys.Add("GuidedSkirmish");
		Keys.Add("HowToPlay");
		Keys.Add("Back");
		return Keys;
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
	}

	UCommonTextBlock Label(FText Text, TSubclassOf<UCommonTextStyle> Style)
	{
		UCommonTextBlock Shown = Cast<UCommonTextBlock>(ConstructWidget(UCommonTextBlock));
		Shown.SetStyle(Style);
		Shown.SetText(Text);
		return Shown;
	}

	// One entry: a button of fixed width (the column stays even), greyed with the "soon" note beside it when not available yet.
	UButton MakeEntry(UVerticalBox Column, FName Name, float Top)
	{
		const bool bAvailable = Name == HOLLearnRules::BackName() || HOLLearnRules::IsAvailable(Name);
		UButton Button = Cast<UButton>(ConstructWidget(UButton, Name));
		Button.SetBackgroundColor(FLinearColor(0.22, 0.24, 0.34, 1.0));
		// A greyed entry's text in the disabled style (a disabled UButton dims its brush, not its text).
		TSubclassOf<UCommonTextStyle> Style = bAvailable ? UHOLTextStyleHUDHeading::StaticClass() : UHOLTextStyleDisabled::StaticClass();
		UCommonTextBlock Text = Label(HOLLearnRules::Text(HOLLearnRules::LabelKey(Name)), Style);
		Button.SetContent(Text);
		Button.OnClicked.AddUFunction(this, Name == HOLLearnRules::TutorialName() ? n"OnTutorial"
			: (Name == HOLLearnRules::GuidedSkirmishName() ? n"OnGuidedSkirmish" : (Name == HOLLearnRules::HowToPlayName() ? n"OnHowToPlay" : n"OnBack")));
		USizeBox Box = Cast<USizeBox>(ConstructWidget(USizeBox));
		Box.SetWidthOverride(320.0);
		Box.SetContent(Button);
		Button.SetIsEnabled(bAvailable);
		if (bAvailable)
		{
			UVerticalBoxSlot BoxSlot = Column.AddChildToVerticalBox(Box);
			BoxSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Center);
			BoxSlot.SetPadding(FMargin(0.0, Top, 0.0, 4.0));
			return Button;
		}
		// Greyed: the note "soon" beside the button, the row centred like the others (the note's width balanced by an empty box on the left).
		UHorizontalBox Row = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox));
		UCommonTextBlock Soon = Label(HOLLearnRules::Text("Soon"), UHOLTextStyleHUDLabel::StaticClass());
		USizeBox SoonBox = Cast<USizeBox>(ConstructWidget(USizeBox));
		SoonBox.SetWidthOverride(110.0);
		SoonBox.SetContent(Soon);
		USizeBox Balance = Cast<USizeBox>(ConstructWidget(USizeBox));
		Balance.SetWidthOverride(120.0);
		Row.AddChildToHorizontalBox(Balance);
		Row.AddChildToHorizontalBox(Box);
		UHorizontalBoxSlot SoonSlot = Row.AddChildToHorizontalBox(SoonBox);
		SoonSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Center);
		SoonSlot.SetPadding(FMargin(10.0, 0.0, 0.0, 0.0));
		UVerticalBoxSlot RowSlot = Column.AddChildToVerticalBox(Row);
		RowSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Center);
		RowSlot.SetPadding(FMargin(0.0, Top, 0.0, 4.0));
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
		if (Action == n"GuidedSkirmish")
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
			Entry.Screen = Screen;
		}
		Log(n"LogHOLUI", "Learn: learn: open");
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
		const bool bDone = Entry.Screen.Press(FName("Learn" + Args[0]));
		if (!bDone)
			Log(n"LogHOLUI", "Learn: " + Args[0] + " refused (greyed or unknown)");
	}
}

const FConsoleCommand HOLUILearnConsole("hol.UI.Learn", n"HOLUILearnCommand");
