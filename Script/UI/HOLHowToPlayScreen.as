// The "How to play" screen (Tutoriel.md prio:308, D1063 form 4, D1064), on the generic script screen base UHOLScriptScreen: a heading,
// the page's title, an image frame (empty: Placeholders.txt), a short text, the Factions note, and three buttons Previous / Next / Back.
// What it shows and where the buttons lead is HOLHowToPlayRules (HOLHowToPlayRules.as). Opened by hol.UI.HowToPlay (declared here, no
// C++) and by the Learn screen's "Comment jouer" entry (HOLLearnScreen.as, over which it opens: its Back uncovers the Learn screen). A mouse click and ClickWidget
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
		// A dark backdrop over the whole screen: the title menu under it no longer shows through the panel (CHECK2-CELEBORN-1200 capture).
		UBorder Backdrop = Cast<UBorder>(ConstructWidget(UBorder, n"HowToPlayBackdrop"));
		Backdrop.SetBrushColor(FLinearColor(0.02, 0.02, 0.03, 0.92));
		UCanvasPanelSlot BackdropSlot = Canvas.AddChildToCanvas(Backdrop);
		BackdropSlot.SetAnchors(FAnchors(0.0, 0.0, 1.0, 1.0));
		BackdropSlot.SetOffsets(FMargin(0.0, 0.0, 0.0, 0.0));
		UBorder Panel = Cast<UBorder>(ConstructWidget(UBorder, n"HowToPlayPanel"));
		Panel.SetBrushColor(FLinearColor(0.05, 0.05, 0.08, 1.0));
		Panel.SetPadding(FMargin(24.0, 16.0, 24.0, 16.0));
		UCanvasPanelSlot PanelSlot = Canvas.AddChildToCanvas(Panel);
		PanelSlot.SetAutoSize(true);
		PanelSlot.SetAnchors(FAnchors(0.5, 0.5));
		PanelSlot.SetAlignment(FVector2D(0.5, 0.5));
		UVerticalBox Column = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, n"HowToPlayColumn"));
		Panel.SetContent(Column);

		Column.AddChildToVerticalBox(StyledLabel(HOLHowToPlayRules::Text("Heading"), UHOLTextStyleHeading::StaticClass()));
		// The page's title under the screen's heading, a step smaller than it and above the body (2026-12-15: both were the body's style).
		PageTitle = StyledLabel(FText::FromString(""), UHOLTextStyleHUDHeading::StaticClass());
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
		// A fixed height for the text (5 lines): the panel keeps its size and the buttons stay in place from one page to the next.
		USizeBox BodyBox = Sized(PageBody, 560.0);
		BodyBox.SetHeightOverride(110.0);
		Column.AddChildToVerticalBox(BodyBox).SetPadding(FMargin(0.0, 8.0, 0.0, 8.0));
		UCommonTextBlock FactionsNote = Label(HOLHowToPlayRules::Text("Factions"));
		Cast<UTextLayoutWidget>(FactionsNote).SetAutoWrapText(true);
		Column.AddChildToVerticalBox(Sized(FactionsNote, 560.0));

		UHorizontalBox Buttons = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox));
		Column.AddChildToVerticalBox(Buttons).SetPadding(FMargin(0.0, 10.0, 0.0, 0.0));
		PreviousButton = MakeButton(Buttons, n"HowToPlayPrevious", HOLHowToPlayRules::Text("Previous"), n"OnPrevious");
		PageNumber = Label(FText::FromString(""));
		// Centred on the buttons' height: at the top of the row it stood about 3 px above the buttons' text (2026-12-15).
		UHorizontalBoxSlot NumberSlot = Buttons.AddChildToHorizontalBox(PageNumber);
		NumberSlot.SetPadding(FMargin(8.0, 0.0, 8.0, 0.0));
		NumberSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Center);
		NextButton = MakeButton(Buttons, n"HowToPlayNext", HOLHowToPlayRules::Text("Next"), n"OnNext");
		BackButton = MakeButton(Buttons, n"HowToPlayBack", HOLHowToPlayRules::Text("Back"), n"OnBack");
		Show();
	}

	UCommonTextBlock Label(FText Text)
	{
		return StyledLabel(Text, UHOLTextStyleHUDLabel::StaticClass());
	}

	UCommonTextBlock StyledLabel(FText Text, TSubclassOf<UCommonTextStyle> Style)
	{
		UCommonTextBlock Shown = Cast<UCommonTextBlock>(ConstructWidget(UCommonTextBlock));
		Shown.SetStyle(Style);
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
		ChainNavigation();
	}

	// Arrow keys / D-pad stay inside the row (CELEBORN-1235, prio:312): this screen sits over the title in the same window and Slate's spatial
	// navigation left it as soon as a neighbour behind was closer (seen: Up from Next went to the title's Settings button, then Enter opened it).
	// Up / Down stop; Left / Right walk the ENABLED buttons in row order (a greyed one cannot hold the focus), the ends stop.
	void ChainNavigation()
	{
		TArray<UButton> Row;
		Row.Add(PreviousButton);
		Row.Add(NextButton);
		Row.Add(BackButton);
		TArray<UButton> Enabled;
		for (int I = 0; I < Row.Num(); I++)
		{
			Row[I].SetNavigationRuleBase(EUINavigation::Up, EUINavigationRule::Stop);
			Row[I].SetNavigationRuleBase(EUINavigation::Down, EUINavigationRule::Stop);
			Row[I].SetNavigationRuleBase(EUINavigation::Left, EUINavigationRule::Stop);
			Row[I].SetNavigationRuleBase(EUINavigation::Right, EUINavigationRule::Stop);
			if (Row[I].GetIsEnabled())
				Enabled.Add(Row[I]);
		}
		for (int I = 0; I < Enabled.Num(); I++)
		{
			if (I > 0)
				Enabled[I].SetNavigationRuleExplicit(EUINavigation::Left, Enabled[I - 1]);
			if (I < Enabled.Num() - 1)
				Enabled[I].SetNavigationRuleExplicit(EUINavigation::Right, Enabled[I + 1]);
		}
	}

	void Act(FName Action)
	{
		State = HOLHowToPlayRules::Apply(State, Action);
		if (!State.bOpen)
		{
			RemoveFromParent();
			HOLHowToPlayOpen::Forget(this);
			// Opened over the Learn screen, whose button opened this one: it takes the focus back (CELEBORN-2240).
			HOLLearnOpen::Uncovered();
			return;
		}
		Show();
		// The last page greys Next, which held the focus: hand it on (no-op outside the viewport).
		FocusFirst();
		Log(n"LogHOLMatch", f"HowToPlay: howtoplay: page {State.Page + 1} {HOLHowToPlayRules::PageId(State.Page)}");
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
		return Press(Name);
	}

	// Escape / the gamepad's B (CELEBORN-1155, prio:312): this screen sits on the viewport, outside the menu's screen stack, so Common UI's Back
	// never reaches it. UHOLScriptScreen's tick (HOLScriptScreen.cpp) hands the polled key here; Back, as the button.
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
		if (KeyName == n"Escape" || KeyName == n"GamepadBack" || KeyName == n"ScreenBack")
			Act(n"Back");
	}

	// The button the gamepad / keyboard focus starts on (CELEBORN-2005, prio:312): Next while there is a next page, else Back (a greyed button
	// loses the focus, so on the last page the pad would have nothing to move). Slate's default navigation then moves between the buttons.
	UButton FocusTarget()
	{
		if (NextButton != nullptr && NextButton.GetIsEnabled()) return NextButton;
		return BackButton;
	}

	// Gives the focus to FocusTarget: only on the viewport (a test world or a closed screen has no Slate focus to give).
	void FocusFirst()
	{
		UButton Target = FocusTarget();
		APlayerController Pad = GetOwningPlayer();
		if (Target != nullptr && Pad != nullptr && IsInViewport())
			Target.SetUserFocus(Pad);
	}

	// The focus style (CELEBORN-2215, same gold as the Learn screen): the button holding the user focus is drawn apart; Focused null: all plain.
	void ShowFocus(UButton Focused)
	{
		PreviousButton.SetBackgroundColor(HOLFocusStyle::ColorOf(Focused == PreviousButton));
		NextButton.SetBackgroundColor(HOLFocusStyle::ColorOf(Focused == NextButton));
		BackButton.SetBackgroundColor(HOLFocusStyle::ColorOf(Focused == BackButton));
	}

	UFUNCTION(BlueprintOverride)
	void Tick(FGeometry MyGeometry, float DeltaTime)
	{
		UButton Focused = nullptr;
		if (PreviousButton.HasAnyUserFocus()) Focused = PreviousButton;
		else if (NextButton.HasAnyUserFocus()) Focused = NextButton;
		else if (BackButton.HasAnyUserFocus()) Focused = BackButton;
		ShowFocus(Focused);
		UButton Hovered = nullptr;
		if (PreviousButton.IsHovered()) Hovered = PreviousButton;
		else if (NextButton.IsHovered()) Hovered = NextButton;
		else if (BackButton.IsHovered()) Hovered = BackButton;
		KeepFocus(Focused, Hovered);
	}

	// The button the screen last asked the focus for (a headless test world has no Slate focus to read back, so the request is kept).
	UButton FocusAsked;

	// Pad navigation (CELEBORN-2250, same cause as the Learn screen): Common UI's gamepad cursor drops the user focus as the D-pad moves it, the
	// moved-to button is only hovered; the focus follows the hovered button when no button holds it.
	void KeepFocus(UButton Focused, UButton Hovered)
	{
		if (Focused != nullptr || Hovered == nullptr || !Hovered.GetIsEnabled())
			return;
		FocusAsked = Hovered;
		APlayerController Pad = GetOwningPlayer();
		if (Pad != nullptr && IsInViewport())
			Hovered.SetUserFocus(Pad);
	}

	// The button named Name pressed (a greyed or unknown one: false, nothing changes); ClickWidget and hol.UI.HowToPlay <Button> come here.
	bool Press(FName Name)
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
			Screen.FocusFirst();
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

// hol.UI.HowToPlay [Next|Previous|Back]: opens the screen; with an argument, presses that button of the open screen (Press, the
// mouse click's path: a greyed button does nothing). Used by Tools/Scenarios/ecran_comment_jouer.txt for the English and Japanese pages.
void HOLUIHowToPlayCommand(const TArray<FString>& Args)
{
	HOLHowToPlayOpen::Open();
	UHOLHowToPlayEntry Entry = UHOLHowToPlayEntry::Get();
	if (Args.Num() > 0 && Entry != nullptr && Entry.Screen != nullptr)
	{
		const bool bDone = Entry.Screen.Press(FName("HowToPlay" + Args[0]));
		if (!bDone)
			Log(n"LogHOLMatch", "HowToPlay: " + Args[0] + " refused (greyed or unknown)");
	}
}

const FConsoleCommand HOLUIHowToPlayConsole("hol.UI.HowToPlay", n"HOLUIHowToPlayCommand");
