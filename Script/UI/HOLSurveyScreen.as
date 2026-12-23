// PT5 (D725, D1118): the end-of-match survey screen, on the generic script screen base UHOLScriptScreen (as HOLHowToPlayScreen.as). It opens by itself when
// the statistics screen closes (HOLStatsScreen.as OnDeactivated -> HOLSurveyOpen::OpenAfterStats: hol.Survey.Enabled, a player with a slot, the match over),
// and by hol.UI.Survey. A heading, a line of instructions, 13 rows (the question, then 1 to 5 and "Sans objet"), the free note (280 characters at most) and
// Send / Skip. "Not applicable" is preselected from what is known (HOLSurvey::Preselect over HOLSurveyOpen::ReadFacts). Escape (or the gamepad's B) and Skip
// close it and write nothing; Send hands the answers to the player's RPC (HOLSurveySend::Send), then closes it. A mouse click, ClickWidget (hol.HUD.Click's
// path) and hol.UI.Survey <Button> go through the same Press. TestDir (tests only): Send writes there through HOLSurveyServer::Accept instead of the RPC.
// Tested in Script/Net/HOLSurveyServer_Test.as (Test_SurveyScreenEscapeWritesNothing).
class UHOLSurveyScreen : UHOLScriptScreen
{
	bool bOpen = false;
	TArray<int> Answers;
	// The score buttons, 6 per question (1..5 then "Sans objet"), in question order.
	TArray<UButton> ScoreButtons;
	UMultiLineEditableTextBox NoteBox;
	UButton SendButton;
	UButton SkipButton;
	// Tests only: Send writes in this folder (HOLSurveyServer::Accept, slot 0, name "Test") instead of calling the RPC.
	FString TestDir = "";
	FString TestMatchId = "Local-screen";

	void Build(const FHOLSurveyFacts& Facts)
	{
		Answers = HOLSurvey::Preselect(Facts);
		bOpen = true;
		UCanvasPanel Canvas = Cast<UCanvasPanel>(ConstructWidget(UCanvasPanel, n"SurveyRoot"));
		SetRootWidget(Canvas);
		UBorder Backdrop = Cast<UBorder>(ConstructWidget(UBorder, n"SurveyBackdrop"));
		Backdrop.SetBrushColor(FLinearColor(0.02, 0.02, 0.03, 0.88));
		UCanvasPanelSlot BackdropSlot = Canvas.AddChildToCanvas(Backdrop);
		BackdropSlot.SetAnchors(FAnchors(0.0, 0.0, 1.0, 1.0));
		BackdropSlot.SetOffsets(FMargin(0.0, 0.0, 0.0, 0.0));
		UBorder Panel = Cast<UBorder>(ConstructWidget(UBorder, n"SurveyPanel"));
		Panel.SetBrushColor(FLinearColor(0.05, 0.05, 0.08, 1.0));
		Panel.SetPadding(FMargin(20.0, 12.0, 20.0, 12.0));
		UCanvasPanelSlot PanelSlot = Canvas.AddChildToCanvas(Panel);
		PanelSlot.SetAutoSize(true);
		PanelSlot.SetAnchors(FAnchors(0.5, 0.5));
		PanelSlot.SetAlignment(FVector2D(0.5, 0.5));
		UVerticalBox Column = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, n"SurveyColumn"));
		Panel.SetContent(Column);

		Column.AddChildToVerticalBox(StyledLabel(HOLSurvey::Text("Heading"), UHOLTextStyleHeading::StaticClass()));
		UCommonTextBlock Intro = Label(HOLSurvey::Text("Intro"));
		Cast<UTextLayoutWidget>(Intro).SetAutoWrapText(true);
		Column.AddChildToVerticalBox(Sized(Intro, 900.0)).SetPadding(FMargin(0.0, 4.0, 0.0, 6.0));

		// The questions in a scrolled box: 13 rows do not fit a small window.
		UScrollBox Scroll = Cast<UScrollBox>(ConstructWidget(UScrollBox, n"SurveyQuestions"));
		USizeBox ScrollBox = Cast<USizeBox>(ConstructWidget(USizeBox));
		ScrollBox.SetWidthOverride(900.0);
		ScrollBox.SetMaxDesiredHeight(560.0);
		ScrollBox.SetContent(Scroll);
		Column.AddChildToVerticalBox(ScrollBox);
		for (int Question = 0; Question < HOLSurvey::QuestionCount(); Question++)
		{
			UHorizontalBox Row = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, FName(f"SurveyRow_{Question}")));
			Scroll.AddChild(Row);
			UCommonTextBlock Asked = Label(FText::FromString(f"{Question + 1}. " + HOLSurvey::QuestionText(Question).ToString()));
			Cast<UTextLayoutWidget>(Asked).SetAutoWrapText(true);
			UHorizontalBoxSlot AskedSlot = Row.AddChildToHorizontalBox(Sized(Asked, 470.0));
			AskedSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Center);
			AskedSlot.SetPadding(FMargin(0.0, 3.0, 8.0, 3.0));
			for (int Score = 1; Score <= HOLSurvey::MaxScore(); Score++)
				ScoreButtons.Add(MakeButton(Row, FName(f"SurveyScore_{Question}_{Score}"), FText::FromString(f"{Score}"), n"OnScoreClicked"));
			ScoreButtons.Add(MakeButton(Row, FName(f"SurveyScore_{Question}_0"), HOLSurvey::Text("NotApplicable"), n"OnScoreClicked"));
		}

		Column.AddChildToVerticalBox(Label(HOLSurvey::Text("NoteLabel"))).SetPadding(FMargin(0.0, 8.0, 0.0, 2.0));
		NoteBox = Cast<UMultiLineEditableTextBox>(ConstructWidget(UMultiLineEditableTextBox, n"SurveyNote"));
		USizeBox NoteSize = Sized(NoteBox, 900.0);
		NoteSize.SetHeightOverride(60.0);
		Column.AddChildToVerticalBox(NoteSize);

		UHorizontalBox Buttons = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox));
		Column.AddChildToVerticalBox(Buttons).SetPadding(FMargin(0.0, 8.0, 0.0, 0.0));
		SendButton = MakeButton(Buttons, n"SurveySend", HOLSurvey::Text("Send"), n"OnSend");
		SkipButton = MakeButton(Buttons, n"SurveySkip", HOLSurvey::Text("Skip"), n"OnSkip");
		ShowAnswers();
		Log(n"LogHOLMatch", f"Survey: opened, preselected {HOLSurvey::AnswersLine(Answers)}");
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

	USizeBox Sized(UWidget Child, float Width)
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
		UHorizontalBoxSlot ButtonSlot = Line.AddChildToHorizontalBox(Button);
		ButtonSlot.SetPadding(FMargin(2.0, 1.0, 2.0, 1.0));
		ButtonSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Center);
		return Button;
	}

	// The chosen score of each question drawn in gold, the others plain.
	void ShowAnswers()
	{
		for (int Question = 0; Question < Answers.Num(); Question++)
		{
			for (int Choice = 0; Choice < 6; Choice++)
			{
				const int Index = Question * 6 + Choice;
				if (!ScoreButtons.IsValidIndex(Index))
					continue;
				// Choice 0..4 = scores 1..5, choice 5 = not applicable (0).
				const int Value = Choice < 5 ? Choice + 1 : HOLSurvey::NotApplicable();
				const bool bChosen = Answers[Question] == Value;
				ScoreButtons[Index].SetBackgroundColor(bChosen ? FLinearColor(0.85, 0.65, 0.2, 1.0) : FLinearColor(0.22, 0.24, 0.34, 1.0));
			}
		}
	}

	// The score button the mouse is over when a score is clicked (UButton's OnClicked carries no sender).
	UFUNCTION()
	void OnScoreClicked()
	{
		for (int Index = 0; Index < ScoreButtons.Num(); Index++)
		{
			if (ScoreButtons[Index].IsHovered() || ScoreButtons[Index].HasAnyUserFocus())
			{
				Press(ScoreButtons[Index].GetName());
				return;
			}
		}
	}

	UFUNCTION()
	void OnSend()
	{
		Press(n"SurveySend");
	}

	UFUNCTION()
	void OnSkip()
	{
		Press(n"SurveySkip");
	}

	// SurveyScore_<question>_<value> (value 1..5, 0 not applicable), SurveySend, SurveySkip; false for an unknown name or a closed screen.
	bool Press(FName Name)
	{
		if (!bOpen)
			return false;
		const FString Text = Name.ToString();
		if (Text == "SurveySend")
		{
			Send();
			return true;
		}
		if (Text == "SurveySkip")
		{
			Skip();
			return true;
		}
		if (!Text.StartsWith("SurveyScore_"))
			return false;
		TArray<FString> Parts;
		Text.ParseIntoArray(Parts, "_", true);
		if (Parts.Num() != 3)
			return false;
		const int Question = String::Conv_StringToInt(Parts[1]);
		const int Value = String::Conv_StringToInt(Parts[2]);
		if (!Answers.IsValidIndex(Question) || Value < HOLSurvey::NotApplicable() || Value > HOLSurvey::MaxScore())
			return false;
		Answers[Question] = Value;
		ShowAnswers();
		Log(n"LogHOLMatch", f"Survey: question {Question + 1} {HOLSurvey::QuestionId(Question)} = {Value}");
		return true;
	}

	// The note as typed, cut to 280 characters (the server refuses longer).
	FString NoteText()
	{
		if (NoteBox == nullptr)
			return "";
		return NoteBox.GetText().ToString().Left(HOLSurvey::MaxNoteLength());
	}

	void Send()
	{
		const FString Note = NoteText();
		if (!TestDir.IsEmpty())
		{
			FHOLSurveyBookState Book;
			Book.MatchId = TestMatchId;
			HOLSurveyServer::Accept(Book, TestDir, 0, "Test", Answers, Note, true);
		}
		else
			HOLSurveySend::Send(GetOwningPlayer(), Answers, Note);
		Log(n"LogHOLMatch", f"Survey: sent {HOLSurvey::AnswersLine(Answers)}");
		CloseSurvey();
	}

	void Skip()
	{
		Log(n"LogHOLMatch", "Survey: skipped, nothing sent");
		CloseSurvey();
	}

	void CloseSurvey()
	{
		bOpen = false;
		RemoveFromParent();
		HOLSurveyOpen::Forget(this);
	}

	UFUNCTION(BlueprintOverride)
	bool ClickWidget(FName Name)
	{
		return Press(Name);
	}

	// Escape / the gamepad's B by the base's polled key (HOLScriptScreen.cpp's tick).
	UFUNCTION(BlueprintOverride)
	void KeyPressed(FName KeyName)
	{
		HandleScreenKey(KeyName);
	}

	// The same keys by Slate's preview key (the menu's input mode never hands the key to the controller); not while typing the note (Escape stays the skip).
	UFUNCTION(BlueprintOverride)
	FEventReply OnPreviewKeyDown(FGeometry MyGeometry, FKeyEvent InKeyEvent)
	{
		FKey Key = InKeyEvent.GetKey();
		if (InKeyEvent.IsRepeat() || (Key != EKeys::Escape && Key != EKeys::Gamepad_FaceButton_Right))
			return FEventReply::Unhandled();
		HandleScreenKey(n"ScreenBack");
		return FEventReply::Handled();
	}

	// Escape skips (public so a script test can call it).
	void HandleScreenKey(FName KeyName)
	{
		if (KeyName == n"Escape" || KeyName == n"GamepadBack" || KeyName == n"ScreenBack")
			Skip();
	}

	void FocusFirst()
	{
		APlayerController Pad = GetOwningPlayer();
		if (SendButton != nullptr && Pad != nullptr && IsInViewport())
			SendButton.SetUserFocus(Pad);
	}

	UFUNCTION(BlueprintOverride)
	FString Describe() const
	{
		return "survey: " + HOLSurvey::AnswersLine(Answers);
	}
}

// The open survey, one per world.
class UHOLSurveyEntryHolder : UScriptWorldSubsystem
{
	UHOLSurveyScreen Screen;
	// D1119: sent or skipped in this match (a new match is a new world, a new holder).
	bool bDone = false;
}

namespace HOLSurveyOpen
{
	// What is known at the end of the match (D1118: without PT1 / PT2): the Catastrophe option (replicated launch configuration) and the factions of the
	// slots held (the statistics' rows); the duels and the hero's deaths are not known on the client, their questions stay open.
	FHOLSurveyFacts ReadFacts(APlayerController Controller)
	{
		FHOLSurveyFacts Facts;
		AHOLGameState State = Cast<AHOLGameState>(Gameplay::GetGameState());
		if (State == nullptr)
			return Facts;
		Facts.bCatastropheKnown = true;
		Facts.bCatastrophe = HOLSurveyFiles::GetLaunchCatastrophe(Controller);
		TArray<FHOLStatsRowState> Rows = HOLMatchStatsRead::GetWorldStatsRows();
		TArray<int> Seen;
		for (int Index = 0; Index < Rows.Num(); Index++)
		{
			const int Faction = State.GetSlotFaction(Rows[Index].SlotIndex);
			if (!Seen.Contains(Faction))
				Seen.Add(Faction);
		}
		Facts.Factions = Seen.Num();
		return Facts;
	}

	void Open(APlayerController Controller)
	{
		UHOLSurveyEntryHolder Holder = UHOLSurveyEntryHolder::Get();
		if (Controller == nullptr || Holder == nullptr)
		{
			Log(n"LogHOLMatch", "Survey: open refused (no local player)");
			return;
		}
		if (Holder.Screen != nullptr)
			return;
		UHOLSurveyScreen Screen = Cast<UHOLSurveyScreen>(WidgetBlueprint::CreateWidget(UHOLSurveyScreen, Controller));
		Screen.Build(ReadFacts(Controller));
		Screen.AddToViewport(60);
		Screen.FocusFirst();
		Holder.Screen = Screen;
	}

	// D1118: the statistics screen closed: the survey opens when switched on, for a player (a slot) once the match is over.
	void OpenAfterStats(APlayerController Controller)
	{
		const FHOLGameMenuFacts Facts = UHOLGameMenuScreen::ReadFacts(Controller);
		if (!HOLSurvey::ShouldOpenAfterStats(HOLSurveyServer::IsEnabled(), Facts.bKnown, Facts.bMatchOver, Facts.MySlot, DoneThisMatch()))
		{
			Log(n"LogHOLMatch", f"Survey: not opened after the statistics (enabled {HOLSurveyServer::IsEnabled()}, over {Facts.bMatchOver}, slot {Facts.MySlot}, done {DoneThisMatch()})");
			return;
		}
		Open(Controller);
	}

	// D1119: sent or skipped in this world's match.
	bool DoneThisMatch()
	{
		UHOLSurveyEntryHolder Holder = UHOLSurveyEntryHolder::Get();
		return Holder != nullptr && Holder.bDone;
	}

	// The survey closed (Send or Skip): forgotten, and done for this match.
	void Forget(UHOLSurveyScreen Screen)
	{
		UHOLSurveyEntryHolder Holder = UHOLSurveyEntryHolder::Get();
		if (Holder == nullptr)
			return;
		Holder.bDone = true;
		if (Holder.Screen == Screen)
			Holder.Screen = nullptr;
	}
}

// hol.UI.Survey [<Button>]: opens the survey (hol.Survey.Enabled 0: refused); with an argument, presses that button of the open survey (SurveyScore_<q>_<v>,
// SurveySend, SurveySkip; Escape as the key). Used by Tools/Scenarios/playtest_survey.txt.
void HOLUISurveyCommand(const TArray<FString>& Args)
{
	if (!HOLSurveyServer::IsEnabled())
	{
		Log(n"LogHOLMatch", "Survey: hol.UI.Survey refused (hol.Survey.Enabled 0)");
		return;
	}
	HOLSurveyOpen::Open(Gameplay::GetPlayerController(0));
	UHOLSurveyEntryHolder Holder = UHOLSurveyEntryHolder::Get();
	if (Args.Num() == 0 || Holder == nullptr || Holder.Screen == nullptr)
		return;
	if (Args[0] == "Escape")
	{
		Holder.Screen.HandleScreenKey(n"Escape");
		return;
	}
	if (!Holder.Screen.Press(FName(Args[0])))
		Log(n"LogHOLMatch", "Survey: " + Args[0] + " refused (unknown)");
}

const FConsoleCommand HOLUISurveyConsole("hol.UI.Survey", n"HOLUISurveyCommand");
