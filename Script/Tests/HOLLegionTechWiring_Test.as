// GALADRIEL-0943: Legions L10 wiring check (GDD 13.3, Docs/GDD/Factions/LegionsNoires.md "En tete de file"). The pure rule
// (HOLLegionTechRules.as) has no caller in the game and Tools/Data/Technologies.csv has no row for the four faction technologies
// (Carved Bones, Putrid Flesh, Funeral Rites, Poisoned Blades): a Necropolis cannot research them. The tier comes from the rule
// (HOLLegionTech::TierOf, computed), the rows from the real table (HOLAITechnology::ReadAITechnologyTable) and the CSV text; no
// research building is decided here (D583: the row's Building only has to be set), no balance number is asserted.
// RED until the four rows exist in Technologies.csv (Faction Legions, Category 4 = Faction, MinTier = TierOf) and the table is regenerated.

// The row of a technology in a CSV text: the line that starts with "<Name>,". Empty when absent.
FString LegionTechRowText(const FString& Text, const FString& TechName)
{
	TArray<FString> Lines;
	Text.ParseIntoArray(Lines, "\n");
	for (int Line = 0; Line < Lines.Num(); Line++)
	{
		if (Lines[Line].StartsWith(TechName + ","))
		{
			return Lines[Line];
		}
	}
	return "";
}

void LegionTechAssertWired(FUnitTest& T, const TArray<FHOLAITechnology>& Table, const FString& CsvText, EHOLLegionTech Tech, const FString& TechName)
{
	bool bFound = false;
	for (int Row = 0; Row < Table.Num(); Row++)
	{
		if (Table[Row].Name == FName(TechName))
		{
			bFound = true;
			T.AssertEquals(HOLLegionTech::TierOf(Tech), Table[Row].MinTier, TechName + ": the row opens at the tier of the rule");
			T.AssertEquals(4, Table[Row].Category, TechName + ": a faction technology (category 4)");
			T.AssertTrue(!Table[Row].Building.IsNone(), TechName + ": a research building is set (D583)");
		}
	}
	T.AssertTrue(bFound, TechName + ": a row of the real technology table");
	const FString RowText = LegionTechRowText(CsvText, TechName);
	T.AssertTrue(RowText.Contains(",Faction,Legions,"), TechName + ": a Legions faction row in Technologies.csv");
}

void Test_LegionTechRowsAreInTheTable(FUnitTest& T)
{
	TArray<FHOLAITechnology> Table;
	T.AssertTrue(HOLAITechnology::ReadAITechnologyTable(Table), "the technology table is loaded");
	FString CsvText;
	T.AssertTrue(HOLMatchConfigRead::LoadProjectFileText("Tools/Data/Technologies.csv", CsvText), "Technologies.csv is there");
	LegionTechAssertWired(T, Table, CsvText, EHOLLegionTech::CarvedBones, "CarvedBones");
	LegionTechAssertWired(T, Table, CsvText, EHOLLegionTech::PutridFlesh, "PutridFlesh");
	LegionTechAssertWired(T, Table, CsvText, EHOLLegionTech::FuneralRites, "FuneralRites");
	LegionTechAssertWired(T, Table, CsvText, EHOLLegionTech::PoisonedBlades, "PoisonedBlades");
}
