// GALADRIEL-1128f: the Legions' data rows the L9 effects hang on (GDD 13.3, D127, D933): the Damned Pit and the Blood Altar in
// Tools/Data/BuildingTypes.csv, the Necromancer in Tools/Data/UnitTypes.csv. PROVISIONAL figures (D345): the test only asserts the SHAPE the
// rules need (a row that exists in the real tables, Legions alone, a cost, a health, the GDD display name, the Altar more fragile than the
// Barracks, the three names in Game.po fr / en / ja), never the exact balance numbers. The Necromancers' Tower is a TECHNOLOGY, not a
// building (GDD 13.3, HOLNecroTowerRules.as): it has no building row and is not asserted here.
// The figures come from the real readers (HOLConstructionRead::FindBuildingType, HOLAIOrder::ReadAIUnitFigures: the rows of the generated
// .uasset tables), the faction and display name from the CSV text, the names from the .po text.
// RED until the rows are in the CSVs, Content/Units/UnitTypes.uasset and Content/Buildings/BuildingTypes.uasset are regenerated
// (regen_tables.ps1) and the keys are in Content/Localization/Game/<fr,en,ja>/Game.po.

// The row of a type in a CSV text: the line that starts with "<Name>,". Empty when absent.
FString LegionsRowText(const FString& Text, const FString& TypeName)
{
	TArray<FString> Lines;
	Text.ParseIntoArray(Lines, "\n");
	for (int Line = 0; Line < Lines.Num(); Line++)
	{
		if (Lines[Line].StartsWith(TypeName + ","))
		{
			return Lines[Line];
		}
	}
	return "";
}

// A Legions building in the building table: Legions alone, built by Peasants, a cost, a health, a build time, a footprint, the GDD name.
// Returns the row (false when the row is absent) so the caller asserts what is specific to the building.
bool LegionsReadBuilding(FUnitTest& T, const FString& TypeName, const FString& DisplayName, FHOLBuildingTypeRow&out Row)
{
	FString BuildingText;
	const bool bRead = HOLMatchConfigRead::LoadProjectFileText("Tools/Data/BuildingTypes.csv", BuildingText);
	T.AssertTrue(bRead, "Tools/Data/BuildingTypes.csv is there");
	if (!bRead)
	{
		return false;
	}
	const FString RowText = LegionsRowText(BuildingText, TypeName);
	T.AssertTrue(RowText.Len() > 0, TypeName + ": the line is in BuildingTypes.csv");
	T.AssertTrue(RowText.Contains("," + DisplayName + ","), TypeName + ": the GDD display name " + DisplayName);
	T.AssertTrue(RowText.Contains(",Legions,"), TypeName + ": the faction column is the Legions alone");

	const bool bFound = HOLConstructionRead::FindBuildingType(FName(TypeName), Row);
	T.AssertTrue(bFound, TypeName + ": a row of the building type table");
	if (!bFound)
	{
		return false;
	}
	T.AssertTrue(HOLConstructionRead::IsBuildingTypeBuildable(Row), TypeName + ": built by Peasants");
	T.AssertTrue(Row.MaxHealth > 0, TypeName + ": health above zero");
	T.AssertTrue(Row.Cost.Food + Row.Cost.Wood + Row.Cost.Stone + Row.Cost.Gold > 0, TypeName + ": a cost above zero");
	T.AssertTrue(Row.BuildTime > 0.0, TypeName + ": a build time above zero");
	T.AssertTrue(Row.Footprint.X > 0.0 && Row.Footprint.Y > 0.0, TypeName + ": a footprint");
	T.AssertEquals(0, Row.PopulationProvided, TypeName + ": no population");
	T.AssertFalse(Row.Walkable, TypeName + ": not walkable");
	return true;
}

// The Damned Pit (D127 power choice, tier 2): a military building, several copies allowed (D682), as solid as the Barracks.
void Test_LegionsDamnedPitRow(FUnitTest& T)
{
	FHOLBuildingTypeRow Pit;
	if (!LegionsReadBuilding(T, "DamnedPit", "Fosse des damnés", Pit))
	{
		return;
	}
	T.AssertEquals(1, HOLConstructionRead::GetBuildingTypeCategory(Pit), "DamnedPit: military");
}

// The Blood Altar (D127 assault choice, tier 2): an ADVANCED building, FRAGILE (GDD 13.3: "Autel de sang fragile"), so less health than
// the Barracks' 1 500; it trains the Damned Warriors near the front.
void Test_LegionsBloodAltarRow(FUnitTest& T)
{
	FHOLBuildingTypeRow Altar;
	if (!LegionsReadBuilding(T, "BloodAltar", "Autel de sang", Altar))
	{
		return;
	}
	T.AssertEquals(1, HOLConstructionRead::GetBuildingTypeCategory(Altar), "BloodAltar: military");
	FHOLBuildingTypeRow Barracks;
	const bool bBarracks = HOLConstructionRead::FindBuildingType(n"Barracks", Barracks);
	T.AssertTrue(bBarracks, "BloodAltar: the Barracks row is there to compare with");
	if (bBarracks)
	{
		T.AssertTrue(Altar.MaxHealth < Barracks.MaxHealth, "BloodAltar: more fragile than the Barracks (GDD 13.3)");
	}
}

// The Necromancer is in the unit table: Legions alone, health, a cost, a population place (D86: the Skeletons it raises count too).
void Test_LegionsNecromancerRow(FUnitTest& T)
{
	FString UnitText;
	const bool bRead = HOLMatchConfigRead::LoadProjectFileText("Tools/Data/UnitTypes.csv", UnitText);
	T.AssertTrue(bRead, "Tools/Data/UnitTypes.csv is there");
	if (!bRead)
	{
		return;
	}
	const FString RowText = LegionsRowText(UnitText, "Necromancer");
	T.AssertTrue(RowText.Len() > 0, "Necromancer: the line is in UnitTypes.csv");
	T.AssertTrue(RowText.Contains(",Nécromancien,"), "Necromancer: the GDD display name");
	T.AssertTrue(RowText.Contains(",Legions,"), "Necromancer: the faction column is the Legions alone");

	FHOLAITypeFigures Unit;
	const bool bKnown = HOLAIOrder::ReadAIUnitFigures(n"Necromancer", Unit);
	T.AssertTrue(bKnown, "Necromancer: a row of the unit type table");
	if (bKnown)
	{
		T.AssertTrue(Unit.Health > 0, "Necromancer: health above zero");
		T.AssertTrue(Unit.CostFood + Unit.CostWood + Unit.CostStone + Unit.CostGold > 0, "Necromancer: a cost above zero");
		T.AssertTrue(Unit.Population > 0, "Necromancer: takes a population place");
	}
}

// The three names in the three languages (the .po files are the reference a translator works in): a key with a non-empty msgstr in each.
void Test_LegionsNamesInThePoFiles(FUnitTest& T)
{
	TArray<FString> Cultures;
	Cultures.Add("fr");
	Cultures.Add("en");
	Cultures.Add("ja");
	TArray<FString> Keys;
	Keys.Add("HOLGameNames,DamnedPit");
	Keys.Add("HOLGameNames,BloodAltar");
	Keys.Add("HOLGameNames,Necromancer");
	Keys.Add("HOLGameNames,Necropolis");
	Keys.Add("HOLGameNames,TechNecroTower");
	for (int Culture = 0; Culture < Cultures.Num(); Culture++)
	{
		FString PoText;
		const bool bRead = HOLMatchConfigRead::LoadProjectFileText("Content/Localization/Game/" + Cultures[Culture] + "/Game.po", PoText);
		T.AssertTrue(bRead, Cultures[Culture] + ": Game.po is there");
		if (!bRead)
		{
			continue;
		}
		for (int Key = 0; Key < Keys.Num(); Key++)
		{
			const FString Label = Cultures[Culture] + ", " + Keys[Key];
			const FString Marker = "msgctxt \"" + Keys[Key] + "\"";
			const int At = PoText.Find(Marker);
			T.AssertTrue(At >= 0, Label + ": the key is in Game.po");
			if (At < 0)
			{
				continue;
			}
			// The msgstr of the entry: the text after msgstr " must not start with the closing quote.
			const FString After = PoText.Mid(At);
			const int StrAt = After.Find("msgstr \"");
			T.AssertTrue(StrAt >= 0, Label + ": the entry has a msgstr");
			if (StrAt >= 0)
			{
				const FString Rest = After.Mid(StrAt + 8);
				T.AssertTrue(Rest.Len() > 0 && !Rest.StartsWith("\""), Label + ": the msgstr is not empty");
			}
		}
	}
}

// D949 / D957 (GALADRIEL-1106, LegionsInProgress.md): the Legions' Necropolis read through the game's OWN readers (the generated Content/Buildings/BuildingTypes.uasset,
// not the CSV text that Tools/Tests/necropolis_table_test.py checks): 1200 x 1200, 1500 HP, 150 wood + 100 gold, 30 s, age I (Age 0), the builders' cell 11, military,
// it produces the Necromancer alone. A stale .uasset (the CSV changed, regen_tables.ps1 not run) shows here and nowhere in the Python test.
void Test_LegionsNecropolisRow(FUnitTest& T)
{
	FHOLBuildingTypeRow Row;
	if (!LegionsReadBuilding(T, "Necropolis", "Nécropole", Row))
	{
		return;
	}
	T.AssertTrue(Row.Footprint.X == 1200.0 && Row.Footprint.Y == 1200.0, "Necropolis: a footprint of 1200 x 1200");
	T.AssertEquals(1500, Row.MaxHealth, "Necropolis: 1500 health");
	T.AssertEquals(150, Row.Cost.Wood, "Necropolis: 150 wood");
	T.AssertEquals(100, Row.Cost.Gold, "Necropolis: 100 gold");
	T.AssertEquals(0, Row.Cost.Food, "Necropolis: no food");
	T.AssertEquals(0, Row.Cost.Stone, "Necropolis: no stone");
	T.AssertTrue(Row.BuildTime == 30.0, "Necropolis: built in 30 s");
	T.AssertEquals(0, Row.Age, "Necropolis: age I (Age 0)");
	T.AssertEquals(1, HOLConstructionRead::GetBuildingTypeCategory(Row), "Necropolis: military");
	T.AssertEquals(11, HOLCommandGridRead::GetBuildGridSlotOfType(n"Necropolis"), "Necropolis: the builders' cell 11");
	TArray<FName> Produces = HOLCommandGridRead::GetProducesOf(n"Necropolis");
	T.AssertEquals(2, Produces.Num(), "Necropolis: produces two unit types (the Necromancer and, from L11, the Abomination)");
	T.AssertTrue(Produces.Contains(n"Necromancer"), "Necropolis: produces the Necromancer");
	T.AssertTrue(Produces.Contains(n"Abomination"), "Necropolis: produces the Abomination (GALADRIEL-1543, Q-abomination-batiment default A)");
}

// D957 Q2 A through the real command grid: a finished Necropolis shows the Necromancer on A and the Necromancers' Tower on the research row (W), the Barracks do not
// research it any more, the Tower costs 200 food, a hero of tier 1 may research it (a tier 0 hero may not), and a second copy of the building gives the same row.
void Test_LegionsNecropolisGrid(FUnitTest& T)
{
	TArray<FName> Researches = HOLCommandGridRead::GetBuildingResearches(n"Necropolis");
	T.AssertEquals(4, Researches.Num(), "Necropolis: researches four technologies (the Tower, Carved Bones, Putrid Flesh, the Suture Pit)");
	T.AssertTrue(Researches.Contains(n"CarvedBones") && Researches.Contains(n"PutridFlesh") && Researches.Contains(n"SuturePit"), "Necropolis: the L10 and L11 Legions technologies are in its row");
	T.AssertTrue(Researches.Contains(n"NecroTower"), "Necropolis: researches the Necromancers' Tower");
	T.AssertFalse(HOLCommandGridRead::GetBuildingResearches(n"Barracks").Contains(n"NecroTower"), "the Barracks no longer research the Tower (D957)");
	T.AssertEquals(200, HOLCommandGridRead::GetTechnologyFoodCost(n"NecroTower"), "NecroTower: 200 food");

	for (int Copy = 0; Copy < 2; Copy++)
	{
		FHOLGridContextView Necropolis;
		Necropolis.bOwnBuilding = true;
		Necropolis.bBuildingFinished = true;
		Necropolis.Produces = HOLCommandGridRead::GetProducesOf(n"Necropolis");
		Necropolis.Researches = Researches;
		FHOLGridCommandView Train = HOLCommandGridRules::GetCommand(Necropolis, 0);
		T.AssertTrue(Train.Command == EHOLGridCommandKind::Produce && Train.TypeName == n"Necromancer", "Necropolis: A trains the Necromancer");
		FHOLGridCommandView Tower = HOLCommandGridRules::GetCommand(Necropolis, HOLCommandGridRules::GetResearchFirstCell());
		T.AssertTrue(Tower.Command == EHOLGridCommandKind::Research && Tower.TypeName == n"NecroTower", "Necropolis: the research row offers the Tower");
	}

	FHOLResources Rich;
	Rich.Food = 5000;
	Rich.Wood = 5000;
	Rich.Stone = 5000;
	Rich.Gold = 5000;
	FHOLTechFactsView Facts;
	Facts.bBuildingFinished = true;
	// D1026 (Q-necro-tour-test-1726 = A): the Tower is from tier 2 (D957) and is implemented now that its effect is wired
	// (raise channel HOLRaiseRules::ChannelMs and curse strength HOLNecroTower::CurseStrength, both fed by the seat's done technologies in HOLRpcPlayer.as).
	T.AssertTrue(HOLCommandGridRead::IsTechnologyImplemented(n"NecroTower"), "NecroTower: implemented in the table (its effect is wired)");
	Facts.HeroTier = 2;
	T.AssertTrue(HOLCommandGridRead::CheckResearch(n"NecroTower", Facts, Rich, 0, 5).Kind == EHOLCommandFeedbackKind::None, "tier 2, rich, a finished Necropolis: the Tower goes through");
	Facts.HeroTier = 1;
	FHOLFeedbackView Tier1 = HOLCommandGridRead::CheckResearch(n"NecroTower", Facts, Rich, 0, 5);
	T.AssertTrue(Tier1.Kind == EHOLCommandFeedbackKind::ResearchRefused && Tier1.Block == HOLCommandGridRead::GetBlockTierTooLow(), "tier 1: the Tower is refused (from tier 2)");
	Facts.HeroTier = 0;
	FHOLFeedbackView Tier0 = HOLCommandGridRead::CheckResearch(n"NecroTower", Facts, Rich, 0, 5);
	T.AssertTrue(Tier0.Kind == EHOLCommandFeedbackKind::ResearchRefused && Tier0.Block == HOLCommandGridRead::GetBlockTierTooLow(), "tier 0: the Tower is refused (from tier 2)");
}
