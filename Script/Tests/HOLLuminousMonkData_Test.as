// FARAMIR-2210 (D1011, option A of Q-ecarts-docs-1201 question 21; GDD 13.2, D687 (3), D134): the Dawn gets its own Luminous Monk (row
// `LuminousMonk`), the common Monk (row `Monk`, no Honor and no Seal bonus) goes to the Templars next to the Infirmary Brother.
// SHAPE only, read from the CSV text the generated tables come from (Tools/Data/UnitTypes.csv, BuildingTypes.csv), like HOLTemplarsData_Test.as:
// the faction column of each row and what the Chapel and the Field Chapel produce. No balance number is asserted.
// RED until UnitTypes.csv has the LuminousMonk row (Dawn alone) and the Monk row says Templars, and BuildingTypes.csv lists LuminousMonk in the
// Chapel (Dawn;Templars) and in the Field Chapel (Dawn alone, so it no longer produces the common Monk).
// NOT in this file (needs the C++ lot, described in Docs/Rapports/FARAMIR-2210.md): the Seal caster filter HOLPlayerController.cpp:2649, the grid
// flag HOLCommandGrid.cpp:120, the Vow of Poverty discount HOLTechnologyRules.cpp:131, the name HOLGameNames.cpp:29, HOLFactionRules.cpp:26.

// The row of a type in a CSV text: the line that starts with "<Name>,". Empty when absent.
FString LMRowText(const FString& Text, const FString& TypeName)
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

// The Luminous Monk is a Dawn unit alone; the common Monk is no longer a Dawn unit (the Templars' healer).
void Test_LuminousMonkIsDawnAndMonkIsTemplars(FUnitTest& T)
{
	FString UnitText;
	const bool bRead = HOLMatchConfigRead::LoadProjectFileText("Tools/Data/UnitTypes.csv", UnitText);
	T.AssertTrue(bRead, "Tools/Data/UnitTypes.csv is there");
	if (!bRead)
	{
		return;
	}
	const FString Luminous = LMRowText(UnitText, "LuminousMonk");
	T.AssertTrue(Luminous.Len() > 0, "LuminousMonk: the line is in UnitTypes.csv");
	T.AssertTrue(Luminous.Contains(",Moine Lumineux,"), "LuminousMonk: the GDD display name Moine Lumineux");
	T.AssertTrue(Luminous.Contains(",Dawn,"), "LuminousMonk: the faction column is the Dawn");
	T.AssertFalse(Luminous.Contains(",Templars,"), "LuminousMonk: not a Templars unit");

	const FString Monk = LMRowText(UnitText, "Monk");
	T.AssertTrue(Monk.Len() > 0, "Monk: the common Monk line stays in UnitTypes.csv");
	T.AssertTrue(Monk.Contains(",Templars,"), "Monk: the faction column is the Templars (D1011)");
	T.AssertFalse(Monk.Contains(",Dawn,"), "Monk: no longer a Dawn unit (D687 (3): the Dawn has the Luminous Monk)");
}

// The Chapel forms both Monks (the faction column of each unit decides who may queue which); the Field Chapel (Dawn alone) forms the Luminous Monk.
void Test_ChapelsFormTheLuminousMonk(FUnitTest& T)
{
	FString BuildingText;
	const bool bRead = HOLMatchConfigRead::LoadProjectFileText("Tools/Data/BuildingTypes.csv", BuildingText);
	T.AssertTrue(bRead, "Tools/Data/BuildingTypes.csv is there");
	if (!bRead)
	{
		return;
	}
	const FString Chapel = LMRowText(BuildingText, "Chapel");
	T.AssertTrue(Chapel.Contains("\"\"LuminousMonk\"\""), "Chapel: produces the Luminous Monk (Dawn)");
	T.AssertTrue(Chapel.Contains("\"\"Monk\"\""), "Chapel: still produces the common Monk (Templars)");
	T.AssertTrue(Chapel.Contains("\"\"InfirmaryBrother\"\""), "Chapel: still produces the Infirmary Brother (Templars)");

	const FString Field = LMRowText(BuildingText, "FieldChapel");
	T.AssertTrue(Field.Contains("\"\"LuminousMonk\"\""), "FieldChapel (Dawn alone): produces the Luminous Monk");
	T.AssertFalse(Field.Contains("\"\"Monk\"\""), "FieldChapel (Dawn alone): no longer lists the common Monk");
}
