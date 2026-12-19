// The Damned Lord and the abilities (GALADRIEL-2240, L8a, D681 (1) "sans kit"; task "verifier que les capacites du Paladin ne suivent pas le type").
// Chain read (brief_commun 3f): a UNIT ability is bound to a unit TYPE by the UnitType column of Tools/Data/UnitAbilities.csv (HOLUnitAbilityTable.as, generated), and the grid
// asks the selected types by name (HOLCommandGrid.cpp:128 NoteSelectedUnitType: DamnedWarrior, Monk types, VirtuousKnight, Necromancer). The two HERO abilities
// (CloseRanks, Banner) are not bound to a type: they are the seat's (HOLHero::GetHeroAbilityReadyStep(Slot, Ability)) and the grid shows them when the selection holds a unit
// of the Hero ARMOUR CATEGORY (AHOLPlayerController::GetCommandHero, HOLPlayerController.cpp:2582) : see Retours\Q-seigneur-damne-capacites-heros-2240.md.
// Here, on the real tables: no unit ability names a hero type (so the Damned Lord, like the Paladin, owns no unit ability), and the Legions' rage stays the Damned Warrior's.

const int DLAArmourHero = 9; // EHOLArmorCategory::Hero (HOLUnitTypes.h)

// The Hero-role type of a seat, from the real faction files (Factions.csv + FactionOverrides.csv).
FString DLAHeroTypeOfSeat(FUnitTest& T, int Slot)
{
	FString RolesText;
	FString OverridesText;
	const bool bRoles = HOLMatchConfigRead::LoadProjectFileText("Tools/Data/Factions.csv", RolesText);
	const bool bOverrides = HOLMatchConfigRead::LoadProjectFileText("Tools/Data/FactionOverrides.csv", OverridesText);
	T.AssertTrue(bRoles && bOverrides, "the real faction files are there");
	if (!bRoles || !bOverrides)
		return "";
	return HOLFactionRulesRead::GetSlotStartType(RolesText, OverridesText, Slot, "Hero");
}

// No row of the unit-ability table is bound to a seat's hero type: the Paladin (Dawn seat) and the Damned Lord (Legions seat) own no unit ability, a hero's abilities are the seat's.
void Test_NoUnitAbilityIsBoundToAHeroType(FUnitTest& T)
{
	const FString DawnHero = DLAHeroTypeOfSeat(T, 0);
	const FString LegionsHero = DLAHeroTypeOfSeat(T, 1);
	T.AssertEquals("DamnedLord", LegionsHero, "slot 1 (Legions) starts with the Damned Lord");
	T.AssertTrue(HOLUnitAbilityTable::Count > 0, "the table has abilities");
	int BoundToDawnHero = 0;
	int BoundToLegionsHero = 0;
	for (int Id = 0; Id < HOLUnitAbilityTable::Count; Id++)
	{
		const HOLUnitAbilityTable::FHOLUnitAbilityRow Row = HOLUnitAbilityTable::Row(Id);
		if (Row.UnitType == DawnHero)
			BoundToDawnHero++;
		if (Row.UnitType == LegionsHero)
			BoundToLegionsHero++;
	}
	T.AssertEquals(0, BoundToDawnHero, "no unit ability is bound to the Dawn's hero type");
	T.AssertEquals(0, BoundToLegionsHero, "no unit ability is bound to the Damned Lord: the Paladin's abilities do not follow the type");
}

// Every unit ability is bound to a real unit type of the table that is NOT a hero (no row carries the Hero armour category): an ability never makes a hero out of a type, nor the other way.
void Test_EveryUnitAbilityTypeIsARealNonHeroType(FUnitTest& T)
{
	for (int Id = 0; Id < HOLUnitAbilityTable::Count; Id++)
	{
		const HOLUnitAbilityTable::FHOLUnitAbilityRow Row = HOLUnitAbilityTable::Row(Id);
		FHOLUnitTypeSummary Unit;
		const bool bFound = HOLProductionTables::FindUnitType(FName(Row.UnitType), Unit);
		T.AssertTrue(bFound, f"{Row.Key}: its unit type {Row.UnitType} has a row in the unit table");
		if (!bFound)
			continue;
		T.AssertFalse(Unit.ArmorCategories.Contains(DLAArmourHero), f"{Row.Key}: {Row.UnitType} is not a hero (the hero's abilities are the seat's)");
	}
}

// D1081 (GALADRIEL-0950): the generic hero abilities (Serrez les rangs on A, Etendard on Z) belong to the Paladin alone. The chain: the real Factions.csv ->
// FTable::CarriesHeroAbilities (the rule AHOLPlayerController::GetCommandHero asks of the selected unit's type) -> the grid context's bHero -> the real grid cells.
FString DLARolesText(FUnitTest& T)
{
	FString RolesText;
	T.AssertTrue(HOLMatchConfigRead::LoadProjectFileText("Tools/Data/Factions.csv", RolesText), "the real Factions.csv is there");
	return RolesText;
}

// Whether the grid of a selection holding this unit type, of this faction, shows the cry on A AND the banner on Z (a hero of level 4: both open).
bool DLAGridShowsGenericAbilities(FUnitTest& T, const FString& Faction, const FString& UnitType)
{
	FHOLGridContextView Context;
	Context.bOwnUnits = true;
	Context.bSoldiers = true;
	Context.HeroLevel = 4;
	Context.bHero = HOLFactionRulesRead::CarriesHeroAbilities(DLARolesText(T), Faction, UnitType);
	const FHOLGridCommandView Cry = HOLCommandGridRules::GetCommand(Context, HOLCommandGridRules::GetHeroAbilityCell(HOLCommandGridRead::GetHeroAbilityCloseRanks()));
	const FHOLGridCommandView Banner = HOLCommandGridRules::GetCommand(Context, HOLCommandGridRules::GetHeroAbilityCell(HOLCommandGridRead::GetHeroAbilityBanner()));
	const bool bCry = Cry.Command == EHOLGridCommandKind::HeroAbility;
	const bool bBanner = Banner.Command == EHOLGridCommandKind::HeroAbility;
	T.AssertEquals(bCry, bBanner, f"{Faction}/{UnitType}: the cry (A) and the banner (Z) come and go together");
	return bCry && bBanner;
}

// The Damned Lord (Hero armour category, Legions) selected: no A, no Z. The Paladin (Dawn, Templars): both.
void Test_DamnedLordGridHasNoGenericHeroAbilities(FUnitTest& T)
{
	const FString LegionsHero = HOLFactionRulesRead::FindRoleType(DLARolesText(T), "Legions", "Hero");
	T.AssertEquals("DamnedLord", LegionsHero, "the Legions' hero is the Damned Lord");
	T.AssertFalse(DLAGridShowsGenericAbilities(T, "Legions", LegionsHero), "the Damned Lord: no Serrez les rangs (A), no Etendard (Z)");
	T.AssertTrue(DLAGridShowsGenericAbilities(T, "Dawn", "Hero"), "the Paladin of the Dawn: Serrez les rangs (A) and Etendard (Z)");
	T.AssertTrue(DLAGridShowsGenericAbilities(T, "Templars", "Hero"), "the Templars' Paladin: Serrez les rangs (A) and Etendard (Z)");
}

// The rule is per faction and per type (one data row per faction): the Paladin type in the Legions' hands, or the Damned Lord in the Dawn's, carries nothing;
// a unit that is no hero never does.
void Test_GenericHeroAbilitiesFollowTheFactionsRow(FUnitTest& T)
{
	const FString RolesText = DLARolesText(T);
	T.AssertEquals("Hero", HOLFactionRulesRead::FindRoleType(RolesText, "Dawn", "HeroAbilities"), "the Dawn's row names the Paladin");
	T.AssertEquals("Hero", HOLFactionRulesRead::FindRoleType(RolesText, "Templars", "HeroAbilities"), "the Templars' row names the Paladin");
	T.AssertFalse(HOLFactionRulesRead::CarriesHeroAbilities(RolesText, "Dawn", "DamnedLord"), "the Damned Lord of a Dawn seat carries nothing");
	T.AssertFalse(HOLFactionRulesRead::CarriesHeroAbilities(RolesText, "Legions", "Hero"), "the Legions have no carrier row: not even the Paladin type");
	T.AssertFalse(HOLFactionRulesRead::CarriesHeroAbilities(RolesText, "Dawn", "Spearman"), "a soldier never carries them");
}

// The Legions' rage is the Damned Warrior's, read from the C++ rule: it is not the Damned Lord's, and the table row of the rage names the same type.
void Test_LegionsRageStaysTheDamnedWarriors(FUnitTest& T)
{
	const FString LegionsHero = DLAHeroTypeOfSeat(T, 1);
	const FString RageType = HOLUnitAbilityRead::GetRageUnitType().ToString();
	T.AssertFalse(RageType.IsEmpty(), "the rage has a unit type");
	T.AssertTrue(RageType != LegionsHero, "the rage is not the Legions hero's");
	const HOLUnitAbilityTable::FHOLUnitAbilityRow RageRow = HOLUnitAbilityTable::Row(HOLUnitAbilityTable::NecroticRage);
	T.AssertEquals(RageType, RageRow.UnitType, "the table's rage row names the rule's type");
}
