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
	UWidget Settings = HOLScreenTest::FindWidgetByName(Screen, n"SettingsButton");
	T.AssertNotNull(Factions, "the title screen has a Factions button");
	UVerticalBox Column = Cast<UVerticalBox>(HOLScreenTest::FindWidgetByName(Screen, n"Column"));
	if (Factions != nullptr && Multiplayer != nullptr && Settings != nullptr && Column != nullptr)
	{
		T.AssertEquals(Column.GetChildIndex(Factions), Column.GetChildIndex(Multiplayer) + 1, "Factions right under Multijoueur");
		T.AssertEquals(Column.GetChildIndex(Settings), Column.GetChildIndex(Factions) + 1, "Réglages right under Factions");
	}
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
