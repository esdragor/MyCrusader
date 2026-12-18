// The Damned Lord's death, return and XP (GALADRIEL-2140, L8a, D681 (1)). Death (HOLHeroSubsystem.cpp:173), birth at the return
// (HeroesOfLibertyGameModeBase.cpp:1021) and the sites (HOLSiteSubsystem.cpp:286) read the type of the seat's hero through the Hero ROLE
// of the faction table; the identity of a hero for the combat and the XP rules (troops' hits cut to the heroic resistance, hero kill XP, the
// "dies = the hero's death" path) is the Hero ARMOUR CATEGORY of its row in the real unit table. Two real chains, no value written by hand:
// (1) slot -> role table (Factions.csv + FactionOverrides.csv) -> hero type -> its row in the unit table (UnitTypes.uasset) -> the Hero category;
// (2) the return rules and the XP rules, which take a level and never a type name, give the Legions' hero the same delay, price and kill XP as the Paladin's.
// Not here, C++ (TYPES_A_EXPOSER, Docs\Rapports\GALADRIEL-2140.md): a Legions seat whose hero is really killed, comes back and earns XP in a world
// (FWorld of HOLHeroReturnTests.cpp places the type Hero of seat 0 only).

const int DLArmourHero = 9;     // EHOLArmorCategory::Hero (HOLUnitTypes.h)
const int DLArmourKing = 8;     // EHOLArmorCategory::King: never healed, not a hero
const int DLArmourProfane = 10; // EHOLArmorCategory::Profane: the undead, "never the Necromancer nor the hero"

// The hero type of a seat, from the real faction files.
FString DLHeroTypeOfSeat(FUnitTest& T, int Slot)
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

bool DLHasCategory(const FHOLUnitTypeSummary& Row, int Category)
{
	return Row.ArmorCategories.Contains(Category);
}

// The hero a Legions seat starts with is a hero for the rules that decide by the armour category: it carries Hero, and neither King nor Profane.
void Test_DamnedLordSeatHeroHasTheHeroArmourCategory(FUnitTest& T)
{
	const FString LegionsHero = DLHeroTypeOfSeat(T, 1);
	T.AssertEquals("DamnedLord", LegionsHero, "slot 1 (Legions) starts with the Damned Lord");
	FHOLUnitTypeSummary Row;
	const bool bFound = HOLProductionTables::FindUnitType(FName(LegionsHero), Row);
	T.AssertTrue(bFound, "the Legions seat's hero type has a row in the unit table (UnitTypes.uasset regenerated)");
	if (!bFound)
		return;
	T.AssertTrue(DLHasCategory(Row, DLArmourHero), "the seat's hero carries the Hero armour category (heroic resistance, hero kill XP, hero death)");
	T.AssertFalse(DLHasCategory(Row, DLArmourKing), "the hero is not a King (healable like the Paladin)");
	T.AssertFalse(DLHasCategory(Row, DLArmourProfane), "the hero is not Profane (not undead: the Blessing of Arms does not aim at him)");
	T.AssertTrue(Row.MaxHealth > 0, "the hero has health: his death can happen");
}

// The two seats' heroes are the same kind of hero for the rules: the Paladin (Dawn seat) and the Damned Lord (Legions seat) carry the same categories,
// the same health, so the troops' hits and the heroic resistance act on them in the same way.
void Test_DamnedLordAndPaladinAreHeroesOfTheSameKind(FUnitTest& T)
{
	const FString DawnHero = DLHeroTypeOfSeat(T, 0);
	const FString LegionsHero = DLHeroTypeOfSeat(T, 1);
	FHOLUnitTypeSummary Paladin;
	FHOLUnitTypeSummary Lord;
	const bool bPaladin = HOLProductionTables::FindUnitType(FName(DawnHero), Paladin);
	const bool bLord = HOLProductionTables::FindUnitType(FName(LegionsHero), Lord);
	T.AssertTrue(bPaladin && bLord, "both seats' heroes are in the unit table");
	if (!(bPaladin && bLord))
		return;
	T.AssertEquals(Paladin.ArmorCategories.Num(), Lord.ArmorCategories.Num(), "the same number of armour categories");
	for (int Index = 0; Index < Paladin.ArmorCategories.Num() && Index < Lord.ArmorCategories.Num(); Index++)
		T.AssertEquals(Paladin.ArmorCategories[Index], Lord.ArmorCategories[Index], "armour category " + Index + " is the same");
	T.AssertEquals(Paladin.MaxHealth, Lord.MaxHealth, "the same health (450, D681 (1)): the same hero death threshold");
	T.AssertEquals(Paladin.HeroArmor, Lord.HeroArmor, "the same armour against another hero");
}

// Return and XP take a level, never a type: the Damned Lord's return (delay, price, level-up XP) is the Paladin's by the same rules. The level the
// hero is at after a hero kill comes from the XP table, the same for both seats.
void Test_DamnedLordReturnAndXpFollowTheLevelOnly(FUnitTest& T)
{
	// Return: 38 s at level 1 (760 steps), price 150 at the ready step, back by itself 1 200 steps later.
	const int Death = 1000;
	T.AssertEquals(760, HOLHeroReturn::DelaySteps(1), "delay at level 1");
	const int Ready = HOLHeroReturn::ReadyStep(Death, 1);
	T.AssertEquals(150, HOLHeroReturn::PriceAt(Ready, Death, 1), "price at the ready step, level 1");
	T.AssertTrue(HOLHeroReturn::ShouldAutoReturn(Ready + 1200, Death, 1), "back by itself at price 0");
	// XP: the Damned Lord killed at level 1 by a level 1 hero of the other seat gives 300, at level 4 by a level 2: 600 (J8b-Q5).
	T.AssertEquals(300, HOLHeroXPRead::GetHeroKillXP(1, 1, 0), "Damned Lord level 1 killed by a level 1 hero: 300");
	T.AssertEquals(600, HOLHeroXPRead::GetHeroKillXP(4, 2, 0), "Damned Lord level 4 killed by a level 2 hero: 600");
	// Development and exploration XP still count while the hero is dead (D06): the Legions' hero earns XP in the dead state like the Paladin.
	T.AssertTrue(HOLHeroXPRead::CountsWhileDead(2), "development XP counts while dead");
	T.AssertTrue(HOLHeroXPRead::CountsWhileDead(3), "exploration XP counts while dead");
	T.AssertFalse(HOLHeroXPRead::CountsWhileDead(0), "combat XP does not count while dead");
}
