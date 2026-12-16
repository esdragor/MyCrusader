// The Factions page in script (D1062): pushed by UHOLFactionsScreen::Open (its FindScriptClass), from the title screen's « Factions », the New
// game screen's « i » and the in-game menu's « Factions ». The playable factions listed on the left (FactionButton_<Key>), the chosen one's sheet
// on the right: its name, the four tabs (PresentationTab, UnitsTab, BuildingsTab, TechnologiesTab) over its pages, « Retour » (BackButton) under
// them. Every faction's sheet is built once (SheetPages_<Key>, entries UnitEntry_<Key>_<Type>, BuildingEntry_<Key>_<Type>, TechEntry_<Key>_<Type>)
// and shown by a switcher: no widget is ever made twice under one name. What a sheet says is HOLFactionInfoRules (HOLFactionInfoRules.as).
class UHOLFactionsScreenScript : UHOLFactionsScreen
{
	// The sheet's width, the list's, the pages' height (the panel stays inside a 1920 x 1080 screen).
	const float ListWidth = 300.0;
	const float SheetWidth = 960.0;
	const float PageHeight = 620.0;
	const float IconSize = 64.0;
	const float TextWidth = 840.0;

	TArray<FName> Keys;
	TArray<UHOLButton> FactionButtons;
	TArray<UHOLButton> Tabs;
	// One switcher of 4 pages per faction (Keys' order), inside Sheets.
	TArray<UWidgetSwitcher> SheetPages;
	UWidgetSwitcher Sheets;
	UCommonTextBlock FactionTitle;
	UCommonTextBlock DifficultyLine;
	UHOLButton BackButton;
	int ShownFaction = 0;
	int ShownTab = 0;

	UFUNCTION(BlueprintOverride)
	void BuildFactions()
	{
		Keys = HOLFactionInfoRules::PlayableFactionKeys();
		FactionButtons.Empty();
		Tabs.Empty();
		SheetPages.Empty();

		UVerticalBox Column = MakeFactionsColumn();
		UCommonTextBlock Heading = MakeFactionsText(n"Heading", HOLFactionInfoRules::Heading(), 0, 0.0);
		UVerticalBoxSlot HeadingSlot = Column.AddChildToVerticalBox(Heading);
		HeadingSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Center);
		HeadingSlot.SetPadding(FMargin(0.0, 0.0, 0.0, 16.0));

		UHorizontalBox Body = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, n"Body"));
		Column.AddChildToVerticalBox(Body);

		// The list of the playable factions.
		USizeBox ListBox = Cast<USizeBox>(ConstructWidget(USizeBox, n"FactionListBox"));
		ListBox.SetWidthOverride(ListWidth);
		UVerticalBox List = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, n"FactionList"));
		ListBox.AddChild(List);
		UHorizontalBoxSlot ListSlot = Body.AddChildToHorizontalBox(ListBox);
		ListSlot.SetPadding(FMargin(0.0, 0.0, 24.0, 0.0));
		ListSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Top);
		for (int Index = 0; Index < Keys.Num(); Index++)
		{
			UHOLButton Button = MakeFactionsButton(FName("FactionButton_" + Keys[Index].ToString()), HOLFactionInfoRules::FactionName(Keys[Index]));
			MakeChoiceButton(Button);
			List.AddChildToVerticalBox(Button).SetPadding(FMargin(0.0, 4.0));
			FactionButtons.Add(Button);
		}

		// The sheet: the faction's name and difficulty, the tabs, the pages.
		USizeBox SheetBox = Cast<USizeBox>(ConstructWidget(USizeBox, n"SheetBox"));
		SheetBox.SetWidthOverride(SheetWidth);
		UVerticalBox Sheet = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, n"Sheet"));
		SheetBox.AddChild(Sheet);
		Body.AddChildToHorizontalBox(SheetBox);
		FactionTitle = MakeFactionsText(n"FactionName", FText(), 0, 0.0);
		Sheet.AddChildToVerticalBox(FactionTitle).SetPadding(FMargin(0.0, 0.0, 0.0, 4.0));
		DifficultyLine = MakeFactionsText(n"Difficulty", FText(), 1, 0.0);
		Sheet.AddChildToVerticalBox(DifficultyLine).SetPadding(FMargin(0.0, 0.0, 0.0, 12.0));

		UHorizontalBox TabRow = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, n"TabRow"));
		Sheet.AddChildToVerticalBox(TabRow).SetPadding(FMargin(0.0, 0.0, 0.0, 12.0));
		TArray<FName> TabNames;
		TabNames.Add(n"PresentationTab");
		TabNames.Add(n"UnitsTab");
		TabNames.Add(n"BuildingsTab");
		TabNames.Add(n"TechnologiesTab");
		for (int Tab = 0; Tab < TabNames.Num(); Tab++)
		{
			UHOLButton Button = MakeFactionsButton(TabNames[Tab], HOLFactionInfoRules::TabLabel(Tab));
			MakeChoiceButton(Button);
			USizeBox TabBox = Cast<USizeBox>(ConstructWidget(USizeBox, FName(TabNames[Tab].ToString() + "Box")));
			TabBox.SetMinDesiredWidth(220.0);
			TabBox.AddChild(Button);
			TabRow.AddChildToHorizontalBox(TabBox).SetPadding(FMargin(0.0, 0.0, 8.0, 0.0));
			Tabs.Add(Button);
		}

		USizeBox PagesBox = Cast<USizeBox>(ConstructWidget(USizeBox, n"PagesBox"));
		PagesBox.SetHeightOverride(PageHeight);
		Sheets = Cast<UWidgetSwitcher>(ConstructWidget(UWidgetSwitcher, n"Sheets"));
		PagesBox.AddChild(Sheets);
		Sheet.AddChildToVerticalBox(PagesBox);
		for (int Index = 0; Index < Keys.Num(); Index++)
			SheetPages.Add(BuildSheet(Keys[Index]));

		// « Retour ».
		UHorizontalBox Bottom = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, n"BottomRow"));
		UVerticalBoxSlot BottomSlot = Column.AddChildToVerticalBox(Bottom);
		BottomSlot.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Center);
		BottomSlot.SetPadding(FMargin(0.0, 24.0, 0.0, 0.0));
		BackButton = MakeFactionsButton(n"BackButton", HOLFactionInfoRules::Back());
		BackButton.OnButtonBaseClicked.AddUFunction(this, n"HandleClicked");
		USizeBox BackBox = Cast<USizeBox>(ConstructWidget(USizeBox, n"BackBox"));
		BackBox.SetMinDesiredWidth(240.0);
		BackBox.AddChild(BackButton);
		Bottom.AddChildToHorizontalBox(BackBox);

		SelectFactionIndex(0);
		UHOLFactionsScreen::FactionsLog(f"Factions screen: built, {Keys.Num()} factions");
	}

	// A faction of the list or a tab: selectable but NOT toggleable (D1062). On a click CommonUI's UCommonButtonBase::HandleButtonClicked
	// first runs OnButtonBaseClicked (HandleClicked, which selects the clicked button), then toggles the selection itself
	// (SetIsSelected(!bSelected)): a toggleable button was deselected again and nothing stayed highlighted. Not toggleable, that
	// second step never deselects; interactable when selected, so the shown one still takes the hover, the focus and a click.
	void MakeChoiceButton(UHOLButton Button)
	{
		Button.SetIsSelectable(true);
		Button.SetIsToggleable(false);
		Button.SetIsInteractableWhenSelected(true);
		Button.OnButtonBaseClicked.AddUFunction(this, n"HandleClicked");
	}

	// Buttons[Shown] highlighted, the others not. ClearSelection, not SetIsSelected(false): a button that is not toggleable
	// ignores SetIsSelected(false) (UCommonButtonBase::SetIsSelected).
	void HighlightOnly(const TArray<UHOLButton>& Buttons, int Shown)
	{
		for (int Each = 0; Each < Buttons.Num(); Each++)
		{
			if (Each == Shown)
				Buttons[Each].SetIsSelected(true, false);
			else if (Buttons[Each].GetSelected())
				Buttons[Each].ClearSelection();
		}
	}

	// A faction's four pages (Présentation, Unités, Bâtiments, Technologies), each in its scroll box.
	UWidgetSwitcher BuildSheet(FName Key)
	{
		const FString K = Key.ToString();
		UWidgetSwitcher Pages = Cast<UWidgetSwitcher>(ConstructWidget(UWidgetSwitcher, FName("SheetPages_" + K)));
		Sheets.AddChild(Pages);

		// Présentation: the text, the mechanics.
		UVerticalBox Presentation = AddPage(Pages, "PresentationPage_" + K);
		AddLine(Presentation, FName("Presentation_" + K), HOLFactionInfoRules::Presentation(Key), 1, 16.0);
		AddLine(Presentation, FName("MechanicsHeading_" + K), HOLFactionInfoRules::MechanicsHeading(), 0, 8.0);
		TArray<FHOLFactionMechanic> Mechanics = HOLFactionInfoRules::Mechanics(Key);
		for (int Index = 0; Index < Mechanics.Num(); Index++)
		{
			AddLine(Presentation, FName(f"MechanicTitle_{K}_{Index}"), Mechanics[Index].Title, 1, 0.0);
			AddLine(Presentation, FName(f"MechanicText_{K}_{Index}"), Mechanics[Index].Text, 2, 10.0);
		}

		AddEntries(AddPage(Pages, "UnitsPage_" + K), "UnitEntry_" + K + "_", HOLFactionInfoRules::Units(Key), true);
		AddEntries(AddPage(Pages, "BuildingsPage_" + K), "BuildingEntry_" + K + "_", HOLFactionInfoRules::Buildings(Key), true);
		AddEntries(AddPage(Pages, "TechnologiesPage_" + K), "TechEntry_" + K + "_", HOLFactionInfoRules::Technologies(Key), false);
		return Pages;
	}

	UVerticalBox AddPage(UWidgetSwitcher Pages, FString Name)
	{
		UScrollBox Scroll = Cast<UScrollBox>(ConstructWidget(UScrollBox, FName(Name + "Scroll")));
		UVerticalBox Page = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, FName(Name)));
		Scroll.AddChild(Page);
		Pages.AddChild(Scroll);
		return Page;
	}

	UCommonTextBlock AddLine(UVerticalBox Page, FName Name, FText Text, int Style, float Below)
	{
		UCommonTextBlock Block = MakeFactionsText(Name, Text, Style, TextWidth);
		Page.AddChildToVerticalBox(Block).SetPadding(FMargin(0.0, 0.0, 0.0, Below));
		return Block;
	}

	// One line per entry: its icon (or its two letters while there is none), its name, its figures (and a technology's effect).
	void AddEntries(UVerticalBox Page, FString Prefix, TArray<FHOLFactionSheetEntry> Entries, bool bIcons)
	{
		if (Entries.Num() == 0)
			AddLine(Page, FName(Prefix + "None"), HOLFactionInfoRules::NoneOwn(), 2, 0.0);
		for (int Index = 0; Index < Entries.Num(); Index++)
		{
			const FHOLFactionSheetEntry Entry = Entries[Index];
			const FString Name = Prefix + Entry.Type.ToString();
			UHorizontalBox Row = Cast<UHorizontalBox>(ConstructWidget(UHorizontalBox, FName(Name)));
			Page.AddChildToVerticalBox(Row).SetPadding(FMargin(0.0, 0.0, 0.0, 12.0));
			if (bIcons)
			{
				USizeBox IconBox = Cast<USizeBox>(ConstructWidget(USizeBox, FName(Name + "_IconBox")));
				IconBox.SetWidthOverride(IconSize);
				IconBox.SetHeightOverride(IconSize);
				UTexture2D Texture = Entry.IconPath != "" ? Cast<UTexture2D>(LoadObject(nullptr, Entry.IconPath)) : nullptr;
				if (Texture != nullptr)
				{
					UImage Icon = Cast<UImage>(ConstructWidget(UImage, FName(Name + "_Icon")));
					Icon.SetBrushFromTexture(Texture, false);
					IconBox.AddChild(Icon);
				}
				else
				{
					// No icon drawn yet (Placeholders.txt): a dark square with the name's first letters.
					UHOLFactionsScreen::FactionsLog(f"Factions screen: no icon for {Entry.Type} ({Entry.IconPath})");
					UBorder Fallback = Cast<UBorder>(ConstructWidget(UBorder, FName(Name + "_IconFallback")));
					Fallback.SetBrushColor(FLinearColor(0.08, 0.08, 0.1, 1.0));
					Fallback.SetHorizontalAlignment(EHorizontalAlignment::HAlign_Center);
					Fallback.SetVerticalAlignment(EVerticalAlignment::VAlign_Center);
					Fallback.AddChild(MakeFactionsText(FName(Name + "_IconLetters"), FText::FromString(HOLFactionInfoRules::IconLetters(Entry.Name)), 0, 0.0));
					IconBox.AddChild(Fallback);
				}
				UHorizontalBoxSlot IconSlot = Row.AddChildToHorizontalBox(IconBox);
				IconSlot.SetPadding(FMargin(0.0, 0.0, 16.0, 0.0));
				IconSlot.SetVerticalAlignment(EVerticalAlignment::VAlign_Top);
			}
			UVerticalBox Texts = Cast<UVerticalBox>(ConstructWidget(UVerticalBox, FName(Name + "_Texts")));
			Row.AddChildToHorizontalBox(Texts);
			const float Wrap = bIcons ? TextWidth - IconSize - 16.0 : TextWidth;
			Texts.AddChildToVerticalBox(MakeFactionsText(FName(Name + "_Name"), Entry.Name, 1, Wrap));
			Texts.AddChildToVerticalBox(MakeFactionsText(FName(Name + "_Stats"), Entry.Stats, 2, Wrap));
			if (!Entry.Effect.IsEmpty())
				Texts.AddChildToVerticalBox(MakeFactionsText(FName(Name + "_Effect"), Entry.Effect, 2, Wrap));
		}
	}

	UFUNCTION(BlueprintOverride)
	void ShowFaction(FName FactionKey)
	{
		int Index = Keys.FindIndex(FactionKey);
		if (Index < 0)
			Index = 0;
		SelectFactionIndex(Index);
		SelectTab(0);
	}

	void SelectFactionIndex(int Index)
	{
		if (Keys.Num() == 0)
			return;
		ShownFaction = Math::Clamp(Index, 0, Keys.Num() - 1);
		HighlightOnly(FactionButtons, ShownFaction);
		if (Sheets != nullptr)
			Sheets.SetActiveWidgetIndex(ShownFaction);
		const FName Key = Keys[ShownFaction];
		if (FactionTitle != nullptr)
			FactionTitle.SetText(HOLFactionInfoRules::FactionName(Key));
		if (DifficultyLine != nullptr)
			DifficultyLine.SetText(HOLFactionInfoRules::DifficultyText(HOLFactionInfoRules::Difficulty(Key)));
		FocusTarget = FactionButtons[ShownFaction];
		SelectTab(ShownTab);
		UHOLFactionsScreen::FactionsLog(f"Factions screen: faction {Key}");
	}

	void SelectTab(int Tab)
	{
		ShownTab = Math::Clamp(Tab, 0, 3);
		HighlightOnly(Tabs, ShownTab);
		if (SheetPages.IsValidIndex(ShownFaction) && SheetPages[ShownFaction] != nullptr)
			SheetPages[ShownFaction].SetActiveWidgetIndex(ShownTab);
		UHOLFactionsScreen::FactionsLog(f"Factions screen: tab {ShownTab}");
	}

	// The tests' and scenarios' reading: the faction and the tab shown.
	FName GetShownFactionKey() const
	{
		return Keys.IsValidIndex(ShownFaction) ? Keys[ShownFaction] : NAME_None;
	}

	int GetShownTab() const
	{
		return ShownTab;
	}

	UFUNCTION()
	void HandleClicked(UCommonButtonBase Button)
	{
		if (Button == nullptr)
			return;
		if (Button == BackButton)
		{
			CloseFactions();
			return;
		}
		for (int Index = 0; Index < FactionButtons.Num(); Index++)
		{
			if (Button == FactionButtons[Index])
			{
				SelectFactionIndex(Index);
				return;
			}
		}
		for (int Tab = 0; Tab < Tabs.Num(); Tab++)
		{
			if (Button == Tabs[Tab])
			{
				SelectTab(Tab);
				return;
			}
		}
	}
}
