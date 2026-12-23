// CELEBORN-1605i (D1104, GrilleDeCommandes.md task prio:5 step 4): a grid cell's tooltip says the command's name AND its explanation (what it does for the player), in
// fr / en / ja. The explanation of a unit or a building is HOLCommandExplanation (Script/UI/HOLCommandExplanation.as): the text already written for the player (the Factions
// page's mechanics, the Lay Brother's line), else the phrases its row of the game's tables tells. Through the real chain: the rows are the shipped tables
// (HOLProductionTables / HOLBuildingType, Tools/Data/*.csv read through the project file reader for the lists), the translations the shipped Game.locres
// (HOLScreenTest::GetLocalizedTextIn). The tests run in French (the game's native culture).
// RED while HOLCommandExplanation gives no text (the stub of the red commit). To SEE RED again: make HOLCommandExplanation::Unit / Building return FText().
// The cell's line itself (under the name, before the cost, cleared by SetTooltip, read by hol.HUD.Report) is the C++ test HeroesOfLiberty.UI.GridCell.TooltipExplanation.

// The first cell (the Name) of every data row of a table of Tools/Data.
TArray<FName> CERowNames(const FString& Table)
{
	TArray<FName> Names;
	FString Text;
	if (!HOLMatchConfigRead::LoadProjectFileText("Tools/Data/" + Table, Text))
		return Names;
	TArray<FString> Lines;
	Text.ParseIntoArray(Lines, "\n");
	for (int Line = 1; Line < Lines.Num(); Line++)
	{
		TArray<FString> Cells;
		Lines[Line].TrimStartAndEnd().ParseIntoArray(Cells, ",", false);
		if (Cells.Num() > 0 && Cells[0].Len() > 0)
			Names.Add(FName(Cells[0]));
	}
	return Names;
}

// Units: what their row tells, in the player's words.
void Test_CEUnitsSayWhatTheirRowTells(FUnitTest& T)
{
	T.AssertEquals("Récolte et bâtit", HOLCommandExplanation::Unit(n"Peasant").ToString(), "the Peasant gathers and builds (its gather rates)");
	T.AssertEquals("Combat au corps à corps ; efficace contre : cavalerie", HOLCommandExplanation::Unit(n"Spearman").ToString(), "the Spearman: melee, its bonus against cavalry");
	T.AssertEquals("Tire à distance ; efficace contre : infanterie légère, tireurs à poudre", HOLCommandExplanation::Unit(n"Archer").ToString(), "the Archer: ranged, its two bonuses");
	T.AssertEquals("Tire à distance ; efficace contre : unités lourdes", HOLCommandExplanation::Unit(n"Crossbowman").ToString(), "the Crossbowman: its bonus against heavy units");
	T.AssertEquals("Tire à distance ; ignore 50 % de l'armure", HOLCommandExplanation::Unit(n"Arquebusier").ToString(), "the Arquebusier: the armour its shot ignores");
	T.AssertEquals("Cavalerie ; combat au corps à corps ; efficace contre : tireurs, engins de siège", HOLCommandExplanation::Unit(n"LightCavalry").ToString(),
		"the Light Cavalry: a cavalry unit, its bonuses against ranged units and siege engines");
	T.AssertEquals("Unité lourde ; combat au corps à corps", HOLCommandExplanation::Unit(n"ManAtArms").ToString(), "the Man-at-arms: a heavy unit, melee");
	T.AssertEquals("Engin de siège : n'attaque que les bâtiments", HOLCommandExplanation::Unit(n"Ram").ToString(), "the Ram: no attack on units, only on buildings");
	T.AssertEquals("Engin de siège : tire de loin, dégâts de zone", HOLCommandExplanation::Unit(n"Mangonel").ToString(), "the Mangonel: its blow's area");
	T.AssertEquals("Soigne les unités alliées proches", HOLCommandExplanation::Unit(n"Monk").ToString(), "the Monk heals (its heal rate)");
	T.AssertTrue(HOLCommandExplanation::Unit(n"NoSuchUnit").IsEmpty(), "a type the table does not hold: no explanation");
}

// Units and buildings whose role is already written for the player take that text (one source: the Factions page, the Lay Brother's former C++ line).
void Test_CEOwnTextsAreTheFactionPages(FUnitTest& T)
{
	T.AssertEquals(HOLFactionInfoRules::DawnMonkText().ToString(), HOLCommandExplanation::Unit(n"LuminousMonk").ToString(), "the Luminous Monk: the Factions page's text");
	T.AssertEquals(HOLFactionInfoRules::DawnChallengeText().ToString(), HOLCommandExplanation::Unit(n"VirtuousKnight").ToString(), "the Virtuous Knight: the Factions page's text");
	T.AssertEquals(HOLFactionInfoRules::LegionsNecromancyText().ToString(), HOLCommandExplanation::Unit(n"Necromancer").ToString(), "the Necromancer: the Factions page's text");
	T.AssertEquals(HOLFactionInfoRules::LegionsZombiesText().ToString(), HOLCommandExplanation::Unit(n"Zombie").ToString(), "the Zombie: the Factions page's text");
	T.AssertEquals(HOLFactionInfoRules::LegionsRageText().ToString(), HOLCommandExplanation::Unit(n"DamnedWarrior").ToString(), "the Damned Warrior: the Factions page's text");
	T.AssertEquals("Se défend bien ; collecte plus vite pendant une croisade", HOLCommandExplanation::Unit(n"LayBrother").ToString(), "the Lay Brother: its former tooltip line");
	T.AssertEquals("Recherche des technologies\n" + HOLFactionInfoRules::DawnSanctuaryText().ToString(), HOLCommandExplanation::Building(n"Sanctuary").ToString(),
		"the Sanctuary: what its row tells, then the Factions page's text on its own line");
	T.AssertEquals("Forme des unités\n" + HOLFactionInfoRules::DawnSanctuaryText().ToString(), HOLCommandExplanation::Building(n"FieldChapel").ToString(),
		"the Field Chapel: the units it trains, then the farms near it (the Factions page)");
}

// Buildings: what their row tells.
void Test_CEBuildingsSayWhatTheirRowTells(FUnitTest& T)
{
	T.AssertEquals("Augmente la population maximale", HOLCommandExplanation::Building(n"House").ToString(), "the House: the population it gives");
	T.AssertEquals("Les récoltes y sont déposées", HOLCommandExplanation::Building(n"LumberCamp").ToString(), "the Lumber Camp: a deposit");
	T.AssertEquals("Forme des unités", HOLCommandExplanation::Building(n"Barracks").ToString(), "the Barracks: it trains units (the effect line lists them)");
	T.AssertEquals("Crée un champ à récolter", HOLCommandExplanation::Building(n"Farm").ToString(), "the Farm: a field");
	T.AssertEquals("Recherche des technologies", HOLCommandExplanation::Building(n"Forge").ToString(), "the Forge: a technological building");
	T.AssertEquals("Abrite jusqu'à 3 unités ; tire sur les ennemis proches", HOLCommandExplanation::Building(n"TowerWood").ToString(), "the wooden tower: its garrison, its shots");
	T.AssertEquals("Augmente la population maximale ; les récoltes y sont déposées ; forme des unités ; abrite jusqu'à 10 unités ; tire sur les ennemis proches",
		HOLCommandExplanation::Building(n"MainCentre").ToString(), "the Forum: every fact of its row, one line");
	T.AssertTrue(HOLCommandExplanation::Building(n"NoSuchBuilding").IsEmpty(), "a type the table does not hold: no explanation");
}

// The grid's cells: a unit type gets the unit's explanation, a building type the building's, anything else (technology, order, ability) none; the three tables never
// share a name (ForGridType tells them apart by the table that holds the name).
void Test_CEGridTypeTellsUnitsBuildingsApart(FUnitTest& T)
{
	T.AssertEquals(HOLCommandExplanation::Unit(n"Spearman").ToString(), HOLCommandExplanation::ForGridType(n"Spearman").ToString(), "a unit type: the unit's explanation");
	T.AssertEquals(HOLCommandExplanation::Building(n"House").ToString(), HOLCommandExplanation::ForGridType(n"House").ToString(), "a building type: the building's explanation");
	T.AssertTrue(HOLCommandExplanation::ForGridType(n"LightSeal").IsEmpty(), "an ability: none here (its tooltip has its effect line)");
	T.AssertTrue(HOLCommandExplanation::ForGridType(NAME_None).IsEmpty(), "no type: none");
	TArray<FName> Units = CERowNames("UnitTypes.csv");
	TArray<FName> Buildings = CERowNames("BuildingTypes.csv");
	TArray<FName> Technologies = CERowNames("Technologies.csv");
	T.AssertTrue(Units.Num() > 30 && Buildings.Num() > 25 && Technologies.Num() > 10, "the three tables are read");
	FString Shared;
	for (int Index = 0; Index < Units.Num(); Index++)
	{
		if (Buildings.Contains(Units[Index]) || Technologies.Contains(Units[Index]))
			Shared += " " + Units[Index].ToString();
	}
	for (int Index = 0; Index < Buildings.Num(); Index++)
	{
		if (Technologies.Contains(Buildings[Index]))
			Shared += " " + Buildings[Index].ToString();
	}
	T.AssertEquals("", Shared, "no name is both a unit, a building or a technology");
}

// CELEBORN-1715 (D1104): the nine commands whose row tells nothing have their own text, the sentences the user validated on 2026-12-23 (what the code does today: the
// Stone Gate lets the owner alone through, D1055 not wired; the Cemetery raises the units of any other player, no diplomacy read). Their figures are the code's values
// (HOLLegionsValues, HOLCursedCemetery, HOLCrusadeBonuses), so a value changed in one line changes the sentence too.
// RED while the texts are stubs. To SEE RED again: make HOLCommandExplanation::MarketText (or any of the eight) return FText().
void Test_CENineOwnTextsAreTheValidatedSentences(FUnitTest& T)
{
	T.AssertEquals("Achète et vend de la nourriture, du bois et de la pierre contre de l'or ; le cours, commun à tous les joueurs, bouge à chaque échange.",
		HOLCommandExplanation::Building(n"Market").ToString(), "the Market: buy and sell for gold, the shared price");
	T.AssertEquals("Mur de bois posé en ligne : bloque le passage.", HOLCommandExplanation::Building(n"Palisade").ToString(), "the Palisade blocks the way");
	T.AssertEquals("Mur de pierre posé en ligne : bloque le passage, plus solide que la palissade.", HOLCommandExplanation::Building(n"StoneWall").ToString(),
		"the Stone Wall blocks the way, sturdier");
	T.AssertEquals("Porte dans le mur : laisse passer vos unités, reste fermée aux autres joueurs.", HOLCommandExplanation::Building(n"PalisadeGate").ToString(),
		"the Palisade Gate: the owner's units only");
	T.AssertEquals("Porte dans le mur : laisse passer vos unités, reste fermée aux autres joueurs.", HOLCommandExplanation::Building(n"StoneGate").ToString(),
		"the Stone Gate: the owner's units only (D1055 not wired)");
	T.AssertEquals("Tant qu'une Fosse tient debout, le Guerrier damné coûte 20 % de moins ; on y recherche les Lames empoisonnées.",
		HOLCommandExplanation::Building(n"DamnedPit").ToString(), "the Damned Pit: the Damned Warrior's cost, Poisoned Blades");
	T.AssertEquals("Une unité d'un autre joueur qui meurt à 20 m ou moins du Cimetière se relève en Squelette de votre camp pendant 30 s (5 au plus à la fois).",
		HOLCommandExplanation::Building(n"CursedCemetery").ToString(), "the Cursed Cemetery: its zone, its lifetime, its cap");
	T.AssertEquals("Ne combat pas. Tant qu'il est en vie, un pèlerin rejoint vos croisades toutes les 20 s (8 au plus).",
		HOLCommandExplanation::Unit(n"CrusadePreacher").ToString(), "the Crusade Preacher: no fight, the pilgrims");
	T.AssertEquals("Ne combat pas ; son étendard n'a pas encore d'effet.", HOLCommandExplanation::Unit(n"StandardBearer").ToString(), "the Standard Bearer: no fight, no effect yet");
}

// Every building of the table and every unit a building trains has an explanation (CELEBORN-1715: the nine rows that told nothing have their own text now).
void Test_CEEveryGridCommandHasAnExplanationButTheListed(FUnitTest& T)
{
	TArray<FName> Buildings = CERowNames("BuildingTypes.csv");
	FString BuildingsWithout;
	TArray<FName> Trained;
	for (int Index = 0; Index < Buildings.Num(); Index++)
	{
		if (HOLCommandExplanation::Building(Buildings[Index]).IsEmpty())
			BuildingsWithout += " " + Buildings[Index].ToString();
		FHOLBuildingProductionSummary Row;
		if (HOLProductionTables::FindBuildingType(Buildings[Index], Row))
		{
			for (int Unit = 0; Unit < Row.Produces.Num(); Unit++)
			{
				if (!Trained.Contains(Row.Produces[Unit]))
					Trained.Add(Row.Produces[Unit]);
			}
		}
	}
	T.AssertEquals("", BuildingsWithout, "the buildings without an explanation (none)");
	FString UnitsWithout;
	for (int Index = 0; Index < Trained.Num(); Index++)
	{
		if (HOLCommandExplanation::Unit(Trained[Index]).IsEmpty())
			UnitsWithout += " " + Trained[Index].ToString();
	}
	T.AssertTrue(Trained.Num() >= 25, "the units the buildings train are read (" + Trained.Num() + ")");
	T.AssertEquals("", UnitsWithout, "the trained units without an explanation (none)");
}

// The phrases are translated: each one has an English and a Japanese text in the shipped Game.locres, neither of them the French source.
void Test_CEPhrasesAreTranslated(FUnitTest& T)
{
	TArray<FText> Phrases;
	Phrases.Add(HOLCommandExplanation::Separator());
	for (int Category = 0; Category <= 7; Category++)
		Phrases.Add(HOLCommandExplanation::CategoryName(Category));
	Phrases.Add(HOLCommandExplanation::UnitGathers());
	Phrases.Add(HOLCommandExplanation::UnitHeals());
	Phrases.Add(HOLCommandExplanation::UnitCavalry());
	Phrases.Add(HOLCommandExplanation::UnitHeavy());
	Phrases.Add(HOLCommandExplanation::UnitSiegeBuildingsOnly());
	Phrases.Add(HOLCommandExplanation::UnitSiegeArea());
	Phrases.Add(HOLCommandExplanation::UnitSiege());
	Phrases.Add(HOLCommandExplanation::UnitRanged());
	Phrases.Add(HOLCommandExplanation::UnitMelee());
	Phrases.Add(HOLCommandExplanation::UnitBonusPattern());
	Phrases.Add(HOLCommandExplanation::UnitPenetrationPattern());
	Phrases.Add(HOLCommandExplanation::LayBrotherText());
	Phrases.Add(HOLCommandExplanation::BuildingPopulation());
	Phrases.Add(HOLCommandExplanation::BuildingDeposit());
	Phrases.Add(HOLCommandExplanation::BuildingTrains());
	Phrases.Add(HOLCommandExplanation::BuildingResearches());
	Phrases.Add(HOLCommandExplanation::BuildingGarrisonPattern());
	Phrases.Add(HOLCommandExplanation::BuildingShoots());
	Phrases.Add(HOLCommandExplanation::BuildingField());
	Phrases.Add(HOLFactionInfoRules::DawnMonkText());
	Phrases.Add(HOLFactionInfoRules::DawnSanctuaryText());
	Phrases.Add(HOLCommandExplanation::MarketText());
	Phrases.Add(HOLCommandExplanation::PalisadeText());
	Phrases.Add(HOLCommandExplanation::StoneWallText());
	Phrases.Add(HOLCommandExplanation::GateText());
	Phrases.Add(HOLCommandExplanation::DamnedPitPattern());
	Phrases.Add(HOLCommandExplanation::CursedCemeteryPattern());
	Phrases.Add(HOLCommandExplanation::CrusadePreacherPattern());
	Phrases.Add(HOLCommandExplanation::StandardBearerText());
	FString Missing;
	for (int Index = 0; Index < Phrases.Num(); Index++)
	{
		const FString French = Phrases[Index].ToString();
		const FString English = HOLScreenTest::GetLocalizedTextIn("en", Phrases[Index]);
		const FString Japanese = HOLScreenTest::GetLocalizedTextIn("ja", Phrases[Index]);
		// The separator and a few short words may read the same in English; only an empty text or the French source left in Japanese is a miss.
		if (English.Len() == 0 || Japanese.Len() == 0 || (Japanese == French && French.TrimStartAndEnd().Len() > 1))
			Missing += " [" + French + "]";
	}
	T.AssertEquals("", Missing, "every phrase of the explanations has its en and ja text");
	T.AssertEquals("ranged attack", HOLScreenTest::GetLocalizedTextIn("en", HOLCommandExplanation::UnitRanged()), "en: ranged attack");
	T.AssertEquals("遠距離攻撃", HOLScreenTest::GetLocalizedTextIn("ja", HOLCommandExplanation::UnitRanged()), "ja: ranged attack");
}
