// The Damned Lord, hero of the Legions without a kit (GALADRIEL-1550, L8a, D681 (1); HOLAIHero.as, Tools/Data/UnitTypes.csv). Two real chains:
// (1) the AI asks "is this a hero" by ROLE (the Hero-role type of each faction), not by the name `Hero`: an enemy `DamnedLord` is found as the enemy hero of
// its slot, a Zombie never is, and the Paladin's slot keeps its own `Hero`; (2) the real UnitTypes.csv holds a `DamnedLord` row with the Paladin's
// figures (D681 (1): "the same figures as the Paladin-Commander"), of the Legions column, under its own name.
// Not here, C++ (TYPES_A_EXPOSER, Docs\Rapports\GALADRIEL-1550.md): a Legions seat starting with DamnedLord (Factions.csv Legions_Hero + HOLFactionRules.cpp copy +
// HOLStartRules::HeroTypeName), death / return / XP of that hero, the shown name; the C++ lot adds its role test (FindRoleType(Legions, Hero) == DamnedLord).

FHOLAIUnit DLEnemy(int Slot, FName Type, double X)
{
	FHOLAIUnit Unit;
	Unit.OwnerSlot = Slot;
	Unit.Type = Type;
	Unit.Location = FVector(X, 0.0, 0.0);
	return Unit;
}

FHOLAISummary DLSummary()
{
	FHOLAISummary Summary;
	Summary.Enemies.Add(DLEnemy(1, n"Zombie", 100.0));
	Summary.Enemies.Add(DLEnemy(1, n"DamnedLord", 500.0));
	Summary.Enemies.Add(DLEnemy(2, n"Hero", 900.0));
	return Summary;
}

// The Legions' hero is the DamnedLord and the other two are Hero (the roles table as D681 (1) wants it): the AI finds the Legions seat's hero in the
// summary of the enemies, and the Dawn seat's hero too.
void Test_AIFindsTheDamnedLordAsAnEnemyHeroByRole(FUnitTest& T)
{
	const TArray<FName> Types = HOLAIHero::HeroTypesFrom("Hero", "DamnedLord", "Hero");
	const FHOLAISummary Summary = DLSummary();
	const int OfSlotOne = HOLAIHero::FindEnemyHeroIndex(Summary, 1, Types);
	T.AssertEquals(1, OfSlotOne, "slot 1 (a Legions seat): its hero is the DamnedLord (index 1), not the Zombie before it");
	const int OfSlotTwo = HOLAIHero::FindEnemyHeroIndex(Summary, 2, Types);
	T.AssertEquals(2, OfSlotTwo, "slot 2 (a Dawn seat): its hero is the Hero");
	const int OfAny = HOLAIHero::FindEnemyHeroIndex(Summary, -1, Types);
	T.AssertEquals(2, OfAny, "no slot asked: the last enemy hero seen");
	const int OfNobody = HOLAIHero::FindEnemyHeroIndex(Summary, 3, Types);
	T.AssertEquals(-1, OfNobody, "slot 3 has no hero in the summary: none");
}

void Test_AIIsHeroTypeFollowsTheRolesNotTheName(FUnitTest& T)
{
	const TArray<FName> Types = HOLAIHero::HeroTypesFrom("Hero", "DamnedLord", "Hero");
	T.AssertTrue(HOLAIHero::IsHeroType(n"DamnedLord", Types), "the Legions' Hero-role type is a hero");
	T.AssertTrue(HOLAIHero::IsHeroType(n"Hero", Types), "the Dawn's and the Templars' Hero-role type is a hero");
	T.AssertFalse(HOLAIHero::IsHeroType(n"Zombie", Types), "a Zombie is no hero");
	T.AssertFalse(HOLAIHero::IsHeroType(n"DamnedWarrior", Types), "a Damned Warrior is no hero");
	// While the Legions' role still names `Hero` (before the switch), the DamnedLord is no hero: the answer comes from the roles, nothing else.
	const TArray<FName> Before = HOLAIHero::HeroTypesFrom("Hero", "Hero", "Hero");
	T.AssertFalse(HOLAIHero::IsHeroType(n"DamnedLord", Before), "roles all `Hero`: the DamnedLord is no hero (the role decides, not the name)");
	T.AssertTrue(HOLAIHero::IsHeroType(n"Hero", Before), "roles all `Hero`: the Hero is one");
}

// The built-in roles table (what a match reads) gives the AI the Hero type of each faction: the list holds exactly what the table names, whatever it is today.
void Test_AIHeroTypesAreTheBuiltInRolesTable(FUnitTest& T)
{
	const TArray<FName> Types = HOLAIHero::HeroTypes();
	T.AssertTrue(Types.Contains(FName(HOLFactionRulesRead::FindBuiltInRoleType("Dawn", "Hero"))), "the Dawn's Hero-role type is in the AI's list");
	T.AssertTrue(Types.Contains(FName(HOLFactionRulesRead::FindBuiltInRoleType("Legions", "Hero"))), "the Legions' Hero-role type is in the AI's list");
	T.AssertTrue(Types.Contains(FName(HOLFactionRulesRead::FindBuiltInRoleType("Templars", "Hero"))), "the Templars' Hero-role type is in the AI's list");
	T.AssertFalse(Types.Contains(n"Zombie"), "the Zombie (a Worker role) is not in the list");
}

TArray<FString> DLCells(const FString& Text, const FString& Name)
{
	TArray<FString> Lines;
	Text.ParseIntoArray(Lines, "\n");
	TArray<FString> Cells;
	for (int Line = 0; Line < Lines.Num(); Line++)
	{
		if (Lines[Line].StartsWith(Name + ","))
		{
			Lines[Line].TrimStartAndEnd().ParseIntoArray(Cells, ",", false);
			return Cells;
		}
	}
	return Cells;
}

// D681 (1): the Damned Lord's sheet is the Paladin's (450 HP, attack 30, 1.25 s, speed and armours of the Paladin), kit aside: the real rows are
// compared cell by cell, the Name and DisplayName cells apart and the Faction cell (Common -> Legions) the one difference.
void Test_DamnedLordRowHasThePaladinsFigures(FUnitTest& T)
{
	FString UnitText;
	const bool bRead = HOLMatchConfigRead::LoadProjectFileText("Tools/Data/UnitTypes.csv", UnitText);
	T.AssertTrue(bRead, "Tools/Data/UnitTypes.csv is readable");
	const TArray<FString> Hero = DLCells(UnitText, "Hero");
	const TArray<FString> Lord = DLCells(UnitText, "DamnedLord");
	T.AssertTrue(Hero.Num() > 20, "the Hero row is in the unit table");
	T.AssertTrue(Lord.Num() > 20, "the DamnedLord row is in the unit table");
	if (Lord.Num() != Hero.Num() || Hero.Num() == 0)
		return;
	T.AssertTrue(Lord[1] != Hero[1] && Lord[1].Len() > 0, "the Damned Lord has a name of his own, not the Paladin-Commander's");
	int Different = 0;
	int Legions = 0;
	for (int Cell = 2; Cell < Hero.Num(); Cell++)
	{
		if (Hero[Cell] == Lord[Cell])
			continue;
		Different++;
		if (Hero[Cell] == "Common" && Lord[Cell] == "Legions")
			Legions++;
	}
	T.AssertEquals(1, Different, "the DamnedLord row differs from the Hero row by one cell only (the Faction column)");
	T.AssertEquals(1, Legions, "that cell is the Faction column: Common for the Paladin, Legions for the Damned Lord");
}
