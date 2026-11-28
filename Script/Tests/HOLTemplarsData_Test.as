// SAURON-1128e: the Templars' two data rows the crusade needs (GDD 13.7): the Citadel (D95, D96: a strong building, built freely, it feeds
// every call of the crusade; D365 the King garrisons in it) in Tools/Data/BuildingTypes.csv, and the Crusade Preacher (D135: a support unit
// of the chapel, tier 2 of the commandery grid of D133) in Tools/Data/UnitTypes.csv. PROVISIONAL figures (D345): the test only asserts the
// SHAPE the rules need (a row that exists in the real tables, Templars alone, a cost and a health, the GDD display name, a garrison for the
// Citadel, the EN / JA names in Game.po), never the exact balance numbers.
// The figures come from the real readers (HOLConstructionRead::FindBuildingType, HOLAIOrder::ReadAIUnitFigures: the rows of the generated
// .uasset tables), the faction and display name from the CSV text, the names from the .po text.
// RED until the rows are in the CSVs, Content/Units/UnitTypes.uasset and Content/Buildings/BuildingTypes.uasset are regenerated
// (regen_tables.ps1) and the keys are in Content/Localization/Game/<fr,en,ja>/Game.po.

// The row of a type in a CSV text: the line that starts with "<Name>,". Empty when absent.
FString TemplarsRowText(const FString& Text, const FString& TypeName)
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

// The Citadel is in the building table: Templars alone, military, built by Peasants, solid (more health than the Chapel's 1 500), a cost,
// a footprint bigger than the Chapel's, a garrison (D365: the King garrisons in it), no population.
void Test_TemplarsCitadelRow(FUnitTest& T)
{
	FString BuildingText;
	const bool bRead = HOLMatchConfigRead::LoadProjectFileText("Tools/Data/BuildingTypes.csv", BuildingText);
	T.AssertTrue(bRead, "Tools/Data/BuildingTypes.csv is there");
	if (!bRead)
	{
		return;
	}
	const FString RowText = TemplarsRowText(BuildingText, "Citadel");
	T.AssertTrue(RowText.Len() > 0, "Citadel: the line is in BuildingTypes.csv");
	T.AssertTrue(RowText.Contains(",Citadelle,"), "Citadel: the GDD display name Citadelle");
	T.AssertTrue(RowText.Contains(",Templars,"), "Citadel: the faction column is the Templars alone");

	FHOLBuildingTypeRow Citadel;
	const bool bCitadel = HOLConstructionRead::FindBuildingType(n"Citadel", Citadel);
	T.AssertTrue(bCitadel, "Citadel: a row of the building type table");
	if (!bCitadel)
	{
		return;
	}
	T.AssertTrue(HOLConstructionRead::IsBuildingTypeBuildable(Citadel), "Citadel: built by Peasants, freely (D95)");
	T.AssertEquals(1, HOLConstructionRead::GetBuildingTypeCategory(Citadel), "Citadel: military (a stronghold)");
	T.AssertTrue(Citadel.MaxHealth > 1500, "Citadel: more health than the Chapel (a stronghold)");
	T.AssertTrue(Citadel.Cost.Food + Citadel.Cost.Wood + Citadel.Cost.Stone + Citadel.Cost.Gold > 0, "Citadel: a cost above zero");
	T.AssertTrue(Citadel.BuildTime > 0.0, "Citadel: a build time above zero");
	T.AssertTrue(Citadel.Footprint.X > 1200.0 && Citadel.Footprint.Y > 1200.0, "Citadel: bigger than the Chapel's 3 x 3 tiles");
	T.AssertTrue(Citadel.GarrisonSlots > 0, "Citadel: a garrison (D95, D365: the King garrisons in it)");
	T.AssertEquals(0, Citadel.PopulationProvided, "Citadel: no population");
	T.AssertFalse(Citadel.Walkable, "Citadel: not walkable");
}

// The Crusade Preacher is in the unit table: Templars alone, health, a cost, a population place; the Chapel's lane (support, like the Monk).
void Test_TemplarsPreacherRow(FUnitTest& T)
{
	FString UnitText;
	const bool bRead = HOLMatchConfigRead::LoadProjectFileText("Tools/Data/UnitTypes.csv", UnitText);
	T.AssertTrue(bRead, "Tools/Data/UnitTypes.csv is there");
	if (!bRead)
	{
		return;
	}
	const FString RowText = TemplarsRowText(UnitText, "CrusadePreacher");
	T.AssertTrue(RowText.Len() > 0, "CrusadePreacher: the line is in UnitTypes.csv");
	T.AssertTrue(RowText.Contains(",Prêcheur de croisade,"), "CrusadePreacher: the GDD display name (D135)");
	T.AssertTrue(RowText.Contains(",Templars,"), "CrusadePreacher: the faction column is the Templars alone");

	FHOLAITypeFigures Unit;
	const bool bKnown = HOLAIOrder::ReadAIUnitFigures(n"CrusadePreacher", Unit);
	T.AssertTrue(bKnown, "CrusadePreacher: a row of the unit type table");
	if (bKnown)
	{
		T.AssertTrue(Unit.Health > 0, "CrusadePreacher: health above zero");
		T.AssertTrue(Unit.CostFood + Unit.CostWood + Unit.CostStone + Unit.CostGold > 0, "CrusadePreacher: a cost above zero");
		T.AssertTrue(Unit.Population > 0, "CrusadePreacher: takes a population place");
	}
}

// SAURON-1128f (D683): the Chapel's grid lists the Crusade Preacher (the commandery trains it) next to the Monk.
// The Preacher is Templars-only in its own row, so the Dawn's Chapel grid still hides it (HeroesOfLiberty.Match.Factions.RealChain, C++).
void Test_TemplarsChapelProducesThePreacher(FUnitTest& T)
{
	FString BuildingText;
	const bool bRead = HOLMatchConfigRead::LoadProjectFileText("Tools/Data/BuildingTypes.csv", BuildingText);
	T.AssertTrue(bRead, "Tools/Data/BuildingTypes.csv is there");
	if (!bRead)
	{
		return;
	}
	const FString RowText = TemplarsRowText(BuildingText, "Chapel");
	T.AssertTrue(RowText.Len() > 0, "Chapel: the line is in BuildingTypes.csv");
	T.AssertTrue(RowText.Contains("\"\"CrusadePreacher\"\""), "Chapel.Produces lists the CrusadePreacher (D683)");
	T.AssertTrue(RowText.Contains("\"\"Monk\"\""), "Chapel.Produces keeps the Monk");
}

// The two names in the three languages (the .po files are the reference a translator works in): a key with a non-empty msgstr in each.
void Test_TemplarsNamesInThePoFiles(FUnitTest& T)
{
	TArray<FString> Cultures;
	Cultures.Add("fr");
	Cultures.Add("en");
	Cultures.Add("ja");
	TArray<FString> Keys;
	Keys.Add("HOLGameNames,Citadel");
	Keys.Add("HOLGameNames,CrusadePreacher");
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
			// The msgstr of the entry: the text between msgstr " and the closing quote of its line, must not be empty.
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
