// The "How to play" screen (Tutoriel.md prio:308, D1063 form 4, D1064), on the generic script screen base UHOLScriptScreen: a heading,
// the page's title, an image frame (empty: Placeholders.txt), a short text, the Factions note, and three buttons Previous / Next / Back.
// What it shows and where the buttons lead is HOLHowToPlayRules (HOLHowToPlayRules.as). Opened by hol.UI.HowToPlay (declared here, no
// C++); the title screen's "Apprendre" button that will open it is a later task (prio:308 wt:libre). A mouse click and ClickWidget
// (hol.HUD.Click's path) go through the same Act; Describe reports "howtoplay: page <n> <id>" for the tests' reports.
class UHOLHowToPlayScreen : UHOLScriptScreen
{
	FHOLHowToPlayState State;
	UCommonTextBlock PageTitle;
	UCommonTextBlock PageBody;
	UCommonTextBlock PageNumber;
	UButton PreviousButton;
	UButton NextButton;
	UButton BackButton;

	void Build()
	{
		State = HOLHowToPlayRules::Open();
		UCanvasPanel Canvas = Cast<UCanvasPanel>(ConstructWidget(UCanvasPanel, n"HowToPlayRoot"));
		SetRootWidget(Canvas);
		UBorder Panel = Cast<UBorder>(ConstructWidget(UBorder, n"HowToPlayPanel"));
		Panel.SetBrushColor(FLinearColor(0.05, 0.05, 0.08, 0.95));
		Panel.SetPadding(FMargin(24.0, 16.0, 24.0, 16.0));
		UCanvasPanelSlot PanelSlot = Canvas.AddChildToCanvas(Panel);
		PanelSlot.SetAutoSize(true);
		PanelSlot.SetAnchors(FAnchors(0.5, 0.5));
		PanelSlot.SetAlignment(FVector2D(0.5, 0.5));
		UVerticalBox Column = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, n"HowToPlayColumn"));
		Panel.SetContent(Column);

		Column.AddChildToVerticalBox(Label(HOLHowToPlayRules::Text("Heading")));
		PageTitle = Label(FText::FromString(""));
		Column.AddChildToVerticalBox(PageTitle).SetPadding(FMargin(0.0, 8.0, 0.0, 4.0));
		// The page's image: an empty frame until the images exist (Placeholders.txt, HOLHowToPlayRules::ImageKey).
		USizeBox ImageFrame = Cast<USizeBox>(ConstructWidget(USizeBox, n"HowToPlayImage"));
		ImageFrame.SetWidthOverride(560.0);
		ImageFrame.SetHeightOverride(220.0);
		UBorder ImageFill = Cast<UBorder>(ConstructWidget(UBorder));
		ImageFill.SetBrushColor(FLinearColor(0.15, 0.15, 0.2, 1.0));
		ImageFrame.SetContent(ImageFill);
		Column.AddChildToVerticalBox(ImageFrame);
		PageBody = Label(FText::FromString(""));
		Cast<UTextLayoutWidget>(PageBody).SetAutoWrapText(true);
		Column.AddChildToVerticalBox(Sized(PageBody, 560.0)).SetPadding(FMargin(0.0, 8.0, 0.0, 8.0));
		UCommonTextBlock FactionsNote = Label(HOLHowToPlayRules::Text("Factions"));
		Cast<UTextLayoutWidget>(FactionsNote).SetAutoWrapText(true);
		Column.AddChildToVerticalBox(Sized(FactionsNote, 560.0));

		UHorizontalBox Buttons = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox));
		Column.AddChildToVerticalBox(Buttons).SetPadding(FMargin(0.0, 10.0, 0.0, 0.0));
		PreviousButton = MakeButton(Buttons, n"HowToPlayPrevious", HOLHowToPlayRules::Text("Previous"), n"OnPrevious");
		PageNumber = Label(FText::FromString(""));
		Buttons.AddChildToHorizontalBox(PageNumber).SetPadding(FMargin(8.0, 0.0, 8.0, 0.0));
		NextButton = MakeButton(Buttons, n"HowToPlayNext", HOLHowToPlayRules::Text("Next"), n"OnNext");
		BackButton = MakeButton(Buttons, n"HowToPlayBack", HOLHowToPlayRules::Text("Back"), n"OnBack");
		Show();
	}

	UCommonTextBlock Label(FText Text)
	{
		UCommonTextBlock Shown = Cast<UCommonTextBlock>(ConstructWidget(UCommonTextBlock));
		Shown.SetStyle(UHOLTextStyleHUDLabel);
		Shown.SetText(Text);
		return Shown;
	}

	USizeBox Sized(UWidget Child, double Width)
	{
		USizeBox Box = Cast<USizeBox>(ConstructWidget(USizeBox));
		Box.SetWidthOverride(Width);
		Box.SetContent(Child);
		return Box;
	}

	UButton MakeButton(UHorizontalBox Line, FName Name, FText Text, FName Handler)
	{
		UButton Button = Cast<UButton>(ConstructWidget(UButton, Name));
		Button.SetBackgroundColor(FLinearColor(0.22, 0.24, 0.34, 1.0));
		Button.SetContent(Label(Text));
		Button.OnClicked.AddUFunction(this, Handler);
		Line.AddChildToHorizontalBox(Button).SetPadding(FMargin(3.0, 0.0, 3.0, 0.0));
		return Button;
	}

	// The page of State: its title, its text, its number, Previous and Next greyed on the first and last page.
	void Show()
	{
		PageTitle.SetText(HOLHowToPlayRules::Title(State.Page));
		PageBody.SetText(HOLHowToPlayRules::Body(State.Page));
		PageNumber.SetText(FText::FromString(f"{State.Page + 1} / {HOLHowToPlayRules::PageCount()}"));
		PreviousButton.SetIsEnabled(!HOLHowToPlayRules::IsFirst(State.Page));
		NextButton.SetIsEnabled(!HOLHowToPlayRules::IsLast(State.Page));
	}

	void Act(FName Action)
	{
		State = HOLHowToPlayRules::Apply(State, Action);
		if (!State.bOpen)
		{
			RemoveFromParent();
			HOLHowToPlayOpen::Forget(this);
			return;
		}
		Show();
	}

	UFUNCTION()
	void OnPrevious()
	{
		Act(n"Previous");
	}

	UFUNCTION()
	void OnNext()
	{
		Act(n"Next");
	}

	UFUNCTION()
	void OnBack()
	{
		Act(n"Back");
	}

	UFUNCTION(BlueprintOverride)
	bool ClickWidget(FName Name)
	{
		UButton Button = nullptr;
		if (Name == n"HowToPlayPrevious") Button = PreviousButton;
		else if (Name == n"HowToPlayNext") Button = NextButton;
		else if (Name == n"HowToPlayBack") Button = BackButton;
		if (Button == nullptr || !Button.GetIsEnabled())
			return false;
		Act(Name == n"HowToPlayPrevious" ? n"Previous" : (Name == n"HowToPlayNext" ? n"Next" : n"Back"));
		return true;
	}

	UFUNCTION(BlueprintOverride)
	FString Describe() const
	{
		return f"howtoplay: page {State.Page + 1} {HOLHowToPlayRules::PageId(State.Page)}";
	}
}

// The open screen, one per world (the command opens it once; Back forgets it).
class UHOLHowToPlayEntry : UScriptWorldSubsystem
{
	UHOLHowToPlayScreen Screen;
}

namespace HOLHowToPlayOpen
{
	void Open()
	{
		APlayerController Controller = Gameplay::GetPlayerController(0);
		UHOLHowToPlayEntry Entry = UHOLHowToPlayEntry::Get();
		if (Controller == nullptr || Entry == nullptr)
		{
			Log(n"LogHOLMatch", "HowToPlay: open refused (no local player)");
			return;
		}
		if (Entry.Screen == nullptr)
		{
			UHOLHowToPlayScreen Screen = Cast<UHOLHowToPlayScreen>(WidgetBlueprint::CreateWidget(UHOLHowToPlayScreen, Controller));
			Screen.Build();
			Screen.AddToViewport(50);
			Entry.Screen = Screen;
		}
		Log(n"LogHOLMatch", f"HowToPlay: howtoplay: page {Entry.Screen.State.Page + 1} {HOLHowToPlayRules::PageId(Entry.Screen.State.Page)}");
	}

	void Forget(UHOLHowToPlayScreen Screen)
	{
		UHOLHowToPlayEntry Entry = UHOLHowToPlayEntry::Get();
		if (Entry != nullptr && Entry.Screen == Screen)
			Entry.Screen = nullptr;
	}
}

void HOLUIHowToPlayCommand(const TArray<FString>& Args)
{
	HOLHowToPlayOpen::Open();
}

const FConsoleCommand HOLUIHowToPlayConsole("hol.UI.HowToPlay", n"HOLUIHowToPlayCommand");
