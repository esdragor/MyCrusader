// The Factions page (D1062): only the playable factions are listed (HOLFactionChoiceRead, the cheat's Templars never), the sheet of a faction
// shows its OWN units, buildings and technologies read from the game's tables (UnitTypes.csv, BuildingTypes.csv, Technologies.csv through
// HOLFactionSheetRead), with their figures, and the page has its four tabs. The three ways in: the title screen's « Factions » (between
// Multijoueur and Réglages), the New game screen's « i » beside each faction list, the in-game menu's « Factions ».

bool FS_Has(const TArray<FHOLFactionSheetEntry>& Entries, FName Type)
{
	for (int Index = 0; Index < Entries.Num(); Index++)
	{
		if (Entries[Index].Type == Type)
			return true;
	}
	return false;
}

FHOLFactionSheetEntry FS_Find(const TArray<FHOLFactionSheetEntry>& Entries, FName Type)
{
	for (int Index = 0; Index < Entries.Num(); Index++)
	{
		if (Entries[Index].Type == Type)
			return Entries[Index];
	}
	FHOLFactionSheetEntry None;
	return None;
}

void Test_FactionsPlayableOnly(FUnitTest& T)
{
	const bool bCheatBefore = HOLFactionChoiceRead::IsCheatOn();
	TArray<FName> Keys = HOLFactionInfoRules::PlayableFactionKeys();
	T.AssertEquals(Keys.Num(), 2, "two playable factions today");
	T.AssertTrue(Keys.Contains(n"Dawn"), "the Dawn is listed");
	T.AssertTrue(Keys.Contains(n"Legions"), "the Legions are listed");
	T.AssertFalse(Keys.Contains(n"Templars"), "the Templars are not listed");
	T.AssertFalse(Keys.Contains(n"Dragon"), "a greyed faction (no content of its own) is not listed");
	// The title's cheat makes the Templars choosable in New game: the page still leaves them out.
	HOLFactionChoiceRead::SetCheatOn(true);
	Keys = HOLFactionInfoRules::PlayableFactionKeys();
	HOLFactionChoiceRead::SetCheatOn(bCheatBefore);
	T.AssertFalse(Keys.Contains(n"Templars"), "the Templars stay out with the cheat on");
	T.AssertEquals(Keys.Num(), 2, "still two factions with the cheat on");
}

void Test_FactionsNamesAndDifficulty(FUnitTest& T)
{
	T.AssertEquals(HOLFactionInfoRules::FactionName(n"Dawn").ToString(), "Ordre de l'Aube", "the Dawn's name, as New game shows it");
	T.AssertEquals(HOLFactionInfoRules::FactionName(n"Legions").ToString(), "Légions Noires", "the Legions' name");
	T.AssertEquals(HOLFactionInfoRules::Difficulty(n"Dawn"), 1, "the Dawn: difficulty 1");
	T.AssertEquals(HOLFactionInfoRules::Difficulty(n"Legions"), 2, "the Legions: difficulty 2");
	T.AssertTrue(HOLFactionInfoRules::Presentation(n"Dawn").ToString().Contains("Honneur"), "the Dawn's presentation speaks of Honour");
	T.AssertTrue(HOLFactionInfoRules::Mechanics(n"Legions").Num() >= 3, "the Legions have their mechanics");
}

void Test_FactionsOwnUnits(FUnitTest& T)
{
	TArray<FHOLFactionSheetEntry> Dawn = HOLFactionInfoRules::Units(n"Dawn");
	T.AssertTrue(FS_Has(Dawn, n"LuminousMonk"), "the Dawn's sheet has the Luminous Monk");
	T.AssertTrue(FS_Has(Dawn, n"VirtuousKnight"), "the Dawn's sheet has the Virtuous Knight");
	T.AssertFalse(FS_Has(Dawn, n"Zombie"), "the Dawn's sheet has no Zombie (Legions)");
	T.AssertFalse(FS_Has(Dawn, n"LightInfantry"), "the Dawn's sheet has no common unit");
	T.AssertFalse(FS_Has(Dawn, n"Monk"), "the Dawn's sheet has no Templar unit");
	TArray<FHOLFactionSheetEntry> Legions = HOLFactionInfoRules::Units(n"Legions");
	T.AssertTrue(FS_Has(Legions, n"Necromancer"), "the Legions' sheet has the Necromancer");
	T.AssertFalse(FS_Has(Legions, n"LuminousMonk"), "the Legions' sheet has no Luminous Monk");

	// The figures are the table's: the Halberdier's health and cost as UnitTypes.csv gives them.
	FHOLUnitTypeSummary Row;
	T.AssertTrue(HOLProductionTables::FindUnitType(n"Halberdier", Row), "the Halberdier's row");
	const FHOLFactionSheetEntry Halberdier = FS_Find(Dawn, n"Halberdier");
	T.AssertEquals(Halberdier.Health, Row.MaxHealth, "the sheet's health is the table's");
	T.AssertEquals(Halberdier.Attack, Row.Attack, "the sheet's attack is the table's");
	T.AssertTrue(Halberdier.Stats.ToString().Contains(f"{Row.Cost.Food}"), "the stats line shows the food cost");
	T.AssertTrue(Halberdier.Stats.ToString().Contains(f"{Row.MaxHealth}"), "the stats line shows the health");
	T.AssertTrue(Halberdier.IconPath.Contains("Halberdier"), "the icon path names the type");
}

// prio:126 (pre-flight capture ecran_factions_legions_unites, 2026-12-18): the Legions' Units tab showed « SpectreAssassin », the raw
// type id, as the Spectre Assassin had no name in HOLGameNames::GetUnitName. Every own unit of both playable factions reads a name, not
// a CamelCase id (a one-word name such as Zombie or Abomination may equal its type: it has a single capital).
int FS_CapitalCount(const FString& Text)
{
	int Count = 0;
	for (int Index = 0; Index < Text.Len(); Index++)
	{
		const FString Letter = Text.Mid(Index, 1);
		if (Letter != Letter.ToLower())
			Count++;
	}
	return Count;
}

void Test_FactionsUnitNamesAreNotRawIds(FUnitTest& T)
{
	TArray<FHOLFactionSheetEntry> Legions = HOLFactionInfoRules::Units(n"Legions");
	T.AssertTrue(FS_Has(Legions, n"SpectreAssassin"), "the Legions' sheet has the Spectre Assassin (Barracks, tier 1)");
	T.AssertEquals(FS_Find(Legions, n"SpectreAssassin").Name.ToString(), "Spectre Assassin", "the Spectre Assassin reads its name");

	TArray<FName> Keys = HOLFactionInfoRules::PlayableFactionKeys();
	for (int KeyIndex = 0; KeyIndex < Keys.Num(); KeyIndex++)
	{
		TArray<FHOLFactionSheetEntry> Entries = HOLFactionInfoRules::Units(Keys[KeyIndex]);
		for (int Index = 0; Index < Entries.Num(); Index++)
		{
			const FString Name = Entries[Index].Name.ToString();
			const bool bRawId = Name == Entries[Index].Type.ToString() && FS_CapitalCount(Name) > 1;
			T.AssertFalse(bRawId, f"{Keys[KeyIndex]} / {Entries[Index].Type}: « {Name} » is a name, not the raw type id");
		}
	}
}

void Test_FactionsOwnBuildingsAndTechnologies(FUnitTest& T)
{
	TArray<FHOLFactionSheetEntry> Dawn = HOLFactionInfoRules::Buildings(n"Dawn");
	T.AssertTrue(FS_Has(Dawn, n"Sanctuary"), "the Dawn builds its Sanctuary");
	T.AssertTrue(FS_Has(Dawn, n"Chapel"), "the Chapel (Dawn;Templars) is the Dawn's own");
	T.AssertFalse(FS_Has(Dawn, n"Necropolis"), "the Necropolis is the Legions'");
	T.AssertFalse(FS_Has(Dawn, n"House"), "a common building is not listed");
	FHOLBuildingTypeRow Sanctuary;
	T.AssertTrue(HOLBuildingType::FindRow(n"Sanctuary", Sanctuary), "the Sanctuary's row");
	T.AssertEquals(FS_Find(Dawn, n"Sanctuary").Health, Sanctuary.MaxHealth, "the building's health is the table's");
	T.AssertTrue(FS_Has(HOLFactionInfoRules::Buildings(n"Legions"), n"Necropolis"), "the Legions build their Necropolis");

	TArray<FHOLFactionSheetEntry> DawnTech = HOLFactionInfoRules::Technologies(n"Dawn");
	T.AssertTrue(FS_Has(DawnTech, n"VowOfPoverty"), "the Dawn researches the Vow of Poverty");
	T.AssertFalse(FS_Has(DawnTech, n"NecroTower"), "not the Legions' technology");
	T.AssertFalse(FS_Has(DawnTech, n"MeleeAttackI"), "not a common technology");
	T.AssertFalse(FS_Find(DawnTech, n"VowOfPoverty").bSoon, "the Vow of Poverty works");
	T.AssertTrue(FS_Find(DawnTech, n"Liturgy").bSoon, "the Liturgy is still to come (Bientôt)");
	T.AssertTrue(FS_Has(HOLFactionInfoRules::Technologies(n"Legions"), n"NecroTower"), "the Legions research the Necromancers' tower");
}

// prio:124 (capture ecran_factions_legions_technologies, 2026-12-16): the Legions' technologies showed their raw statistic ids
// (« SkeletonArmor +10 % ») where the Dawn's read a title. Each effect reads a title (HOLGameNames::GetTechnologyStatName), and the Suture
// Pit, which unlocks the Abomination, reads no percentage.
void Test_FactionsLegionsTechnologyEffects(FUnitTest& T)
{
	TArray<FHOLFactionSheetEntry> Legions = HOLFactionInfoRules::Technologies(n"Legions");
	T.AssertEquals(FS_Find(Legions, n"CarvedBones").Effect.ToString(), "Armure des Squelettes +10 %", "Carved Bones: the Skeletons' armour");
	T.AssertEquals(FS_Find(Legions, n"PutridFlesh").Effect.ToString(), "Points de vie des Zombies +10 %", "Putrid Flesh: the Zombies' health");
	T.AssertEquals(FS_Find(Legions, n"FuneralRites").Effect.ToString(), "Soin des Squelettes à chaque levée +10 %", "Funeral Rites: the heal at each raise");
	T.AssertEquals(FS_Find(Legions, n"PoisonedBlades").Effect.ToString(), "Dégâts du poison des Guerriers damnés +20 %", "Poisoned Blades: the poison");
	T.AssertEquals(FS_Find(Legions, n"SuturePit").Effect.ToString(), "Débloque l'Abomination", "Suture Pit: an unlock, no percentage");

	// Every own technology of both playable factions: no effect line is a bare id (one word without a space before « + »).
	TArray<FName> Keys = HOLFactionInfoRules::PlayableFactionKeys();
	for (int KeyIndex = 0; KeyIndex < Keys.Num(); KeyIndex++)
	{
		TArray<FHOLFactionSheetEntry> Entries = HOLFactionInfoRules::Technologies(Keys[KeyIndex]);
		for (int Index = 0; Index < Entries.Num(); Index++)
		{
			TArray<FString> Lines;
			Entries[Index].Effect.ToString().ParseIntoArray(Lines, "\n");
			T.AssertTrue(Lines.Num() > 0, f"{Entries[Index].Type}: an effect is shown");
			for (int Line = 0; Line < Lines.Num(); Line++)
			{
				const int Plus = Lines[Line].Find(" +");
				const FString Title = Plus >= 0 ? Lines[Line].Left(Plus) : Lines[Line];
				T.AssertTrue(Title.Contains(" "), f"{Entries[Index].Type}: « {Lines[Line]} » reads a title, not a raw id");
			}
		}
	}
}

// The page's widgets: created through the test library (a world, a player, the screen as the game makes it); a test never passes without having looked.
UHOLFactionsScreen FS_CreateScreen(FUnitTest& T)
{
	const TSubclassOf<UHOLFactionsScreen> Found = UHOLFactionsScreen::FindScriptClass();
	if (!Found.IsValid())
	{
		T.AssertTrue(false, "the Factions page has a script class to create");
		return nullptr;
	}
	TSubclassOf<UUserWidget> Wanted = Found;
	UHOLFactionsScreen Screen = Cast<UHOLFactionsScreen>(HOLScreenTest::CreateScreenForTest(Wanted));
	if (Screen == nullptr)
		T.AssertTrue(false, "the Factions page is created");
	return Screen;
}

void Test_FactionsScreenWidgets(FUnitTest& T)
{
	UHOLFactionsScreen Screen = FS_CreateScreen(T);
	if (Screen == nullptr)
		return;
	T.AssertNotNull(HOLScreenTest::FindWidgetByName(Screen, n"FactionButton_Dawn"), "the list has the Dawn");
	T.AssertNotNull(HOLScreenTest::FindWidgetByName(Screen, n"FactionButton_Legions"), "the list has the Legions");
	T.AssertNull(HOLScreenTest::FindWidgetByName(Screen, n"FactionButton_Templars"), "the list has no Templars");
	T.AssertNotNull(HOLScreenTest::FindWidgetByName(Screen, n"PresentationTab"), "the Présentation tab");
	T.AssertNotNull(HOLScreenTest::FindWidgetByName(Screen, n"UnitsTab"), "the Unités tab");
	T.AssertNotNull(HOLScreenTest::FindWidgetByName(Screen, n"BuildingsTab"), "the Bâtiments tab");
	T.AssertNotNull(HOLScreenTest::FindWidgetByName(Screen, n"TechnologiesTab"), "the Technologies tab");
	T.AssertNotNull(HOLScreenTest::FindWidgetByName(Screen, n"BackButton"), "the Retour button");
	// Each sheet's own entries, under its faction's name.
	T.AssertNotNull(HOLScreenTest::FindWidgetByName(Screen, n"UnitEntry_Dawn_LuminousMonk"), "the Dawn's sheet shows the Luminous Monk");
	T.AssertNull(HOLScreenTest::FindWidgetByName(Screen, n"UnitEntry_Dawn_Zombie"), "the Dawn's sheet shows no Zombie");
	T.AssertNotNull(HOLScreenTest::FindWidgetByName(Screen, n"UnitEntry_Legions_Necromancer"), "the Legions' sheet shows the Necromancer");
	T.AssertNotNull(HOLScreenTest::FindWidgetByName(Screen, n"BuildingEntry_Dawn_Sanctuary"), "the Dawn's sheet shows the Sanctuary");
	T.AssertNotNull(HOLScreenTest::FindWidgetByName(Screen, n"TechEntry_Legions_NecroTower"), "the Legions' sheet shows their tower");
	HOLScreenTest::EndScreenTest();
}

// A player's click on a button of the page, through the path the mouse takes: the button's inner UButton (CommonUI's
// InternalRootButtonBase) fires OnClicked, which runs UCommonButtonBase::HandleButtonClicked (its own selection handling, then
// OnButtonBaseClicked), never the page's handler called directly. False if the button or its inner button is missing.
bool FS_Click(UHOLFactionsScreen Screen, FName Name)
{
	UCommonButtonBase Button = Cast<UCommonButtonBase>(HOLScreenTest::FindWidgetByName(Screen, Name));
	UButton Root = Button != nullptr ? Cast<UButton>(HOLScreenTest::FindWidgetByName(Button, n"InternalRootButtonBase")) : nullptr;
	if (Root == nullptr)
		return false;
	Root.OnClicked.Broadcast();
	return true;
}

// Exactly one of Names shows selected (the gold of a selected button), the one at Wanted.
void FS_AssertOnlySelected(FUnitTest& T, UHOLFactionsScreen Screen, const TArray<FName>& Names, int Wanted, FString When)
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

// D1062, the capture of 2026-12-16: after a click on a faction of the list no faction was highlighted any more (the click's own
// selection toggle undid the page's). The clicked faction, and the clicked tab, stay highlighted, alone; a second click on them too.
void Test_FactionsClickKeepsHighlight(FUnitTest& T)
{
	UHOLFactionsScreen Screen = FS_CreateScreen(T);
	if (Screen == nullptr)
		return;
	UHOLFactionsScreenScript Page = Cast<UHOLFactionsScreenScript>(Screen);
	T.AssertNotNull(Page, "the page is the script's");
	TArray<FName> Factions;
	Factions.Add(n"FactionButton_Dawn");
	Factions.Add(n"FactionButton_Legions");
	TArray<FName> TabNames;
	TabNames.Add(n"PresentationTab");
	TabNames.Add(n"UnitsTab");
	TabNames.Add(n"BuildingsTab");
	TabNames.Add(n"TechnologiesTab");
	FS_AssertOnlySelected(T, Screen, Factions, 0, "on opening");
	FS_AssertOnlySelected(T, Screen, TabNames, 0, "on opening");

	T.AssertTrue(FS_Click(Screen, n"FactionButton_Legions"), "the Legions' button is clicked");
	if (Page != nullptr)
		T.AssertEquals(Page.GetShownFactionKey(), n"Legions", "the click shows the Legions");
	FS_AssertOnlySelected(T, Screen, Factions, 1, "after a click on the Legions");
	FS_AssertOnlySelected(T, Screen, TabNames, 0, "after a click on the Legions");

	T.AssertTrue(FS_Click(Screen, n"TechnologiesTab"), "the Technologies tab is clicked");
	if (Page != nullptr)
		T.AssertEquals(Page.GetShownTab(), 3, "the click shows the Technologies");
	FS_AssertOnlySelected(T, Screen, TabNames, 3, "after a click on Technologies");
	FS_AssertOnlySelected(T, Screen, Factions, 1, "after a click on Technologies");

	// A second click on what is already shown changes nothing.
	T.AssertTrue(FS_Click(Screen, n"FactionButton_Legions"), "the Legions' button is clicked again");
	FS_AssertOnlySelected(T, Screen, Factions, 1, "after a second click on the Legions");
	T.AssertTrue(FS_Click(Screen, n"TechnologiesTab"), "the Technologies tab is clicked again");
	FS_AssertOnlySelected(T, Screen, TabNames, 3, "after a second click on Technologies");

	T.AssertTrue(FS_Click(Screen, n"FactionButton_Dawn"), "the Dawn's button is clicked");
	FS_AssertOnlySelected(T, Screen, Factions, 0, "after a click on the Dawn");
	T.AssertTrue(FS_Click(Screen, n"UnitsTab"), "the Unités tab is clicked");
	FS_AssertOnlySelected(T, Screen, TabNames, 1, "after a click on Unités");
	HOLScreenTest::EndScreenTest();
}

void Test_FactionsTitleButton(FUnitTest& T)
{
	T.AssertEquals(UHOLTitleScreen::ButtonLabel(n"FactionsButton").ToString(), "Factions", "the title's Factions button label");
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
	UWidget Factions = HOLScreenTest::FindWidgetByName(Screen, n"FactionsButton");
	UWidget Multiplayer = HOLScreenTest::FindWidgetByName(Screen, n"MultiplayerButton");
	T.AssertNotNull(Factions, "the title screen has a Factions button");
	UVerticalBox Column = Cast<UVerticalBox>(HOLScreenTest::FindWidgetByName(Screen, n"Column"));
	// What follows Factions (Apprendre, then Réglages: D1064) is HOLTitleScreen_Test's Test_TitleScreenLearnButton.
	if (Factions != nullptr && Multiplayer != nullptr && Column != nullptr)
		T.AssertEquals(Column.GetChildIndex(Factions), Column.GetChildIndex(Multiplayer) + 1, "Factions right under Multijoueur");
	HOLScreenTest::EndScreenTest();
}

void Test_FactionsNewGameInfoButton(FUnitTest& T)
{
	const TSubclassOf<UHOLNewGameScreen> Found = UHOLNewGameScreen::FindScriptClass();
	if (!Found.IsValid())
	{
		T.AssertTrue(false, "the New game screen has a script class");
		return;
	}
	TSubclassOf<UUserWidget> Wanted = Found;
	UHOLNewGameScreen Screen = Cast<UHOLNewGameScreen>(HOLScreenTest::CreateScreenForTest(Wanted));
	if (Screen == nullptr)
	{
		T.AssertTrue(false, "the New game screen is created");
		return;
	}
	T.AssertNotNull(HOLScreenTest::FindWidgetByName(Screen, n"SlotFactionInfo0"), "an « i » beside the player's faction");
	T.AssertNotNull(HOLScreenTest::FindWidgetByName(Screen, n"SlotFactionInfo7"), "an « i » beside the last slot's faction");
	// The capture of 2026-12-15 showed an empty box: the button's own label must read « i ».
	UUserWidget Info = Cast<UUserWidget>(HOLScreenTest::FindWidgetByName(Screen, n"SlotFactionInfo0"));
	UTextBlock Label = Info != nullptr ? Cast<UTextBlock>(HOLScreenTest::FindWidgetByName(Info, n"Label")) : nullptr;
	T.AssertNotNull(Label, "the « i » button has a label");
	if (Label != nullptr)
	{
		T.AssertEquals(Label.GetText().ToString(), "i", "the « i » button reads « i »");
	}
	HOLScreenTest::EndScreenTest();
}

void Test_FactionsGameMenuEntry(FUnitTest& T)
{
	const FHOLGameMenuView Standing = HOLGameMenuScript::Make(true, 0, false, false, false, false, 2, true, EHOLGameMenuBanner::None, EHOLGameMenuOrigin::Local);
	T.AssertEquals(HOLGameMenuScript::Label(Standing, n"FactionsButton"), "Factions", "the in-game menu's Factions label");
	T.AssertEquals(int(HOLGameMenuScript::Click(Standing, n"FactionsButton")), int(EHOLGameMenuAction::Factions), "Factions opens the page");
	const FHOLGameMenuView Unknown = HOLGameMenuScript::Make(false, 0, false, false, false, false, 2, true, EHOLGameMenuBanner::None, EHOLGameMenuOrigin::Local);
	T.AssertEquals(int(HOLGameMenuScript::Click(Unknown, n"FactionsButton")), int(EHOLGameMenuAction::Factions), "Factions even before the match is known");
}
