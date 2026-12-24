// GALADRIEL-1650s (D1104, user's decision 2026-12-23 "Vrais noms + icônes"): the single table of the tier specializations (HOLSpecializationNames.as) names every option
// of the three factions in the game with its GDD 13 name (13.2 Dawn, 13.3 Legions, 13.7 Templars' commanderies), gives its effect, its kind (D683) and its icon key, and the
// grid cell's face shows the name (no icon yet), the effect and the unlock line; a running unlock keeps "N s / Annuler". The option indexes are the code's lane tables'.

struct FHOLSpecNameCase
{
	int Faction = 0;
	int Tier = 0;
	int Option = 0;
	FName Id;
	FString Name;
}

namespace SpecializationNamesTest
{
	const int Dawn = 0;     // EHOLFaction::DawnOrder
	const int Legions = 1;  // EHOLFaction::BlackLegions
	const int Dragon = 2;   // EHOLFaction::DragonChildren (not in the game)
	const int Templars = 5; // EHOLFaction::Templars

	void Add(TArray<FHOLSpecNameCase>& Rows, int Faction, int Tier, int Option, FName Id, FString Name)
	{
		FHOLSpecNameCase Row;
		Row.Faction = Faction;
		Row.Tier = Tier;
		Row.Option = Option;
		Row.Id = Id;
		Row.Name = Name;
		Rows.Add(Row);
	}

	// Every option of the game (faction, tier, option, id, GDD name), in the GDD tables' order.
	TArray<FHOLSpecNameCase> Expected()
	{
		TArray<FHOLSpecNameCase> Rows;
		Add(Rows, 0, 1, 0, n"DawnBastion", "Bastion de l'Aube");
		Add(Rows, 0, 1, 1, n"FieldChapel", "Chapelle de campagne");
		Add(Rows, 0, 2, 0, n"DawnLists", "Lices de l'Aube");
		Add(Rows, 0, 2, 1, n"Monastery", "Monastère");
		Add(Rows, 0, 3, 0, n"JudgmentAltar", "Autel du Jugement");
		Add(Rows, 0, 3, 1, n"SaintsCrypt", "Crypte des saints");
		Add(Rows, 1, 1, 0, n"LaborPits", "Fosses de labeur");
		Add(Rows, 1, 1, 1, n"BloodAltar", "Autel de sang");
		Add(Rows, 1, 2, 0, n"DamnedPit", "Fosse des damnés");
		Add(Rows, 1, 2, 1, n"NecroTower", "Tour des nécromanciens");
		Add(Rows, 1, 3, 0, n"SuturePit", "Fosse de suture");
		Add(Rows, 1, 3, 1, n"CursedCemetery", "Cimetière maudit");
		Add(Rows, 5, 1, 0, n"TempleSergeant", "Sergent du Temple");
		Add(Rows, 5, 1, 1, n"InfirmaryBrother", "Frère infirmier");
		Add(Rows, 5, 1, 2, n"PaviseCrossbowman", "Arbalétrier à pavois");
		Add(Rows, 5, 2, 0, n"MountedSergeant", "Sergent à cheval");
		Add(Rows, 5, 2, 1, n"CrusadePreacher", "Prêcheur de croisade");
		Add(Rows, 5, 2, 2, n"MasonBrother", "Frère maçon");
		Add(Rows, 5, 3, 0, n"TempleMarshal", "Maréchal du Temple");
		Add(Rows, 5, 3, 1, n"Seneschal", "Sénéchal");
		Add(Rows, 5, 3, 2, n"Belfry", "Beffroi");
		return Rows;
	}

	FString Where(const FHOLSpecNameCase& Row)
	{
		return f"faction {Row.Faction} tier {Row.Tier} option {Row.Option}";
	}
}

void Test_SpecNamesEveryOptionOfTheGameHasItsGddName(FUnitTest& T)
{
	const TArray<FHOLSpecNameCase> Rows = SpecializationNamesTest::Expected();
	T.AssertEquals(21, Rows.Num(), "21 options: 6 Dawn, 6 Legions, 9 Templars' commanderies");
	for (const FHOLSpecNameCase& Row : Rows)
	{
		const FString Where = SpecializationNamesTest::Where(Row);
		T.AssertEquals(Row.Name, HOLSpecializationNames::NameOf(Row.Faction, Row.Tier, Row.Option).ToString(), Where + ": its GDD name");
		T.AssertEquals(Row.Id, HOLSpecializationNames::IdOf(Row.Faction, Row.Tier, Row.Option), Where + ": its id (icon T_Spec_<Id>)");
		T.AssertFalse(HOLSpecializationNames::EffectOf(Row.Faction, Row.Tier, Row.Option).IsEmpty(), Where + ": says what it does");
	}
}

void Test_SpecNamesKindIsTheGddOne(FUnitTest& T)
{
	// D683: buildings are the Field Chapel, the Blood Altar, the Damned Pit and the Cursed Cemetery; every other option is a technology (the 9 commanderies too).
	int Buildings = 0;
	const TArray<FHOLSpecNameCase> Rows = SpecializationNamesTest::Expected();
	for (const FHOLSpecNameCase& Row : Rows)
	{
		if (HOLSpecializationNames::IsBuilding(Row.Faction, Row.Tier, Row.Option))
			Buildings++;
	}
	T.AssertEquals(4, Buildings, "four buildings (D683)");
	T.AssertTrue(HOLSpecializationNames::IsBuilding(SpecializationNamesTest::Dawn, 1, 1), "the Field Chapel is a building");
	T.AssertTrue(HOLSpecializationNames::IsBuilding(SpecializationNamesTest::Legions, 3, 1), "the Cursed Cemetery is a building");
	T.AssertFalse(HOLSpecializationNames::IsBuilding(SpecializationNamesTest::Dawn, 1, 0), "the Bastion is a technology");
}

void Test_SpecNamesFollowTheCodeLaneTables(FUnitTest& T)
{
	// The option indexes are the ones the rules unlock with (one source of the order).
	for (int Lane = 0; Lane < 3; Lane++)
		T.AssertEquals(HOLSpecUnlock::UnitOfTier1Lane(Lane), HOLSpecializationNames::IdOf(SpecializationNamesTest::Templars, 1, Lane), "the Templars' tier 1 lane names its unit");
	T.AssertEquals(n"FieldChapel", HOLSpecializationNames::IdOf(SpecializationNamesTest::Dawn, 1, HOLSpecBuildingUnlock::FieldChapelOption), "the Field Chapel's option");
	T.AssertEquals(n"DawnBastion", HOLSpecializationNames::IdOf(SpecializationNamesTest::Dawn, 1, HOLDawnBastion::BastionOption), "the Bastion's option");
	T.AssertEquals(n"BloodAltar", HOLSpecializationNames::IdOf(SpecializationNamesTest::Legions, 1, HOLSpecBuildingUnlock::BloodAltarOption), "the Blood Altar's option");
	T.AssertEquals(n"DamnedPit", HOLSpecializationNames::IdOf(SpecializationNamesTest::Legions, HOLSpecBuildingUnlock::DamnedPitTier, HOLSpecBuildingUnlock::DamnedPitOption), "the Damned Pit's option");
	T.AssertEquals(n"NecroTower", HOLSpecializationNames::IdOf(SpecializationNamesTest::Legions, 2, HOLSpecBuildingUnlock::NecroTowerOption), "the Tower's option");
	T.AssertEquals(n"CrusadePreacher", HOLSpecializationNames::IdOf(SpecializationNamesTest::Templars, HOLSpecUnlock::TierOfLaneUnit(n"CrusadePreacher"), HOLSpecUnlock::LaneOfUnit(n"CrusadePreacher")), "the Preacher's commandery");
}

void Test_SpecFaceShowsNameEffectAndUnlock(FUnitTest& T)
{
	const FHOLSpecializationFace Face = HOLSpecializationNames::Face(SpecializationNamesTest::Dawn, 1, 0, false, 0);
	T.AssertEquals("Bastion de l'Aube", Face.Label.ToString(), "the cell names the option (D1104: drawn while it has no icon)");
	T.AssertEquals("Bastion de l'Aube", Face.TooltipName.ToString(), "the tooltip's title: the Bastion is coded (GLORFINDEL-0025a), no more \"(bientôt)\"");
	T.AssertFalse(Face.bGreyed, "the Bastion's cell is not greyed");
	T.AssertTrue(Face.Status.IsEmpty(), "and has no Bientôt status line");
	T.AssertEquals(n"DawnBastion", Face.IconKey, "its icon key");
	const FString Effect = Face.TooltipEffect.ToString();
	T.AssertTrue(Effect.StartsWith(HOLSpecializationNames::EffectOf(SpecializationNamesTest::Dawn, 1, 0).ToString() + "\n"), "the tooltip says what it does first: " + Effect);
	T.AssertTrue(Effect.EndsWith(HOLSpecializationNames::UnlockText(false).ToString()), "then how it unlocks (free, 30 / 45 / 60 s, final)");
}

void Test_SpecFaceRunningKeepsItsCancelText(FUnitTest& T)
{
	const FHOLSpecializationFace Face = HOLSpecializationNames::Face(SpecializationNamesTest::Legions, 2, 1, true, 44001);
	T.AssertEquals("45 s\nAnnuler", Face.Label.ToString(), "running: the seconds left, then Annuler");
	T.AssertEquals("Tour des nécromanciens", Face.TooltipName.ToString(), "the name in the tooltip only");
	T.AssertTrue(Face.IconKey.IsNone(), "no icon over the countdown");
	T.AssertTrue(Face.TooltipEffect.ToString().EndsWith(HOLSpecializationNames::UnlockText(true).ToString()), "the tooltip says the unlock runs");
	T.AssertTrue(Face.TooltipEffect.ToString().StartsWith(HOLSpecializationNames::EffectOf(SpecializationNamesTest::Legions, 2, 1).ToString()), "and still what it does");
}

void Test_SpecFaceFactionWithoutNamesKeepsTheGenericName(FUnitTest& T)
{
	const FHOLSpecializationFace Face = HOLSpecializationNames::Face(SpecializationNamesTest::Dragon, 2, 1, false, 0);
	T.AssertEquals("Voie B du palier 2", Face.Label.ToString(), "a faction not in the game keeps the generic name");
	T.AssertTrue(Face.IconKey.IsNone(), "and no icon");
	T.AssertEquals(HOLSpecializationNames::UnlockText(false).ToString(), Face.TooltipEffect.ToString(), "its tooltip: the unlock line alone");
	const FHOLSpecializationFace Unknown = HOLSpecializationNames::Face(-1, 1, 0, false, 0);
	T.AssertEquals("Voie A du palier 1", Unknown.Label.ToString(), "no faction read yet: the generic name");
}

// GALADRIEL-1650s (the user's choices "Ajouter (bientôt)" and "Réutiliser tout"): the 8 options whose effect is not coded yet (Dawn: Bastion, Judgment Altar,
// Saints' Crypt; the Templars' 5 commanderies of tiers 2 and 3) are flagged in the table's row (one source): the cell is greyed with the Forum's "Bientôt"
// status line (the research cells' key), the tooltip's title says "(bientôt)". The 4 building options borrow the building's grid icon (Build), the 9
// commanderies their unit's (Produce, the Produce cell's own resolution), the others keep their own T_Spec_<Id> (IconCommand -1).
void Test_SpecNamesSoonOptionsAreGreyedAndSaySo(FUnitTest& T)
{
	TArray<FName> Soon;
	Soon.Add(n"JudgmentAltar");
	Soon.Add(n"SaintsCrypt");
	Soon.Add(n"MountedSergeant");
	Soon.Add(n"MasonBrother");
	Soon.Add(n"TempleMarshal");
	Soon.Add(n"Seneschal");
	Soon.Add(n"Belfry");
	int Count = 0;
	const FString SoonStatus = NSLOCTEXT("HOLGameScreen", "ResearchSoon", "Bientôt").ToString();
	for (const FHOLSpecNameCase& Row : SpecializationNamesTest::Expected())
	{
		const FString Where = SpecializationNamesTest::Where(Row);
		const bool bSoon = Soon.Contains(Row.Id);
		T.AssertEquals(bSoon, HOLSpecializationNames::IsSoon(Row.Faction, Row.Tier, Row.Option), Where + ": the soon flag of its row");
		if (HOLSpecializationNames::IsSoon(Row.Faction, Row.Tier, Row.Option))
			Count++;
		const FHOLSpecializationFace Face = HOLSpecializationNames::Face(Row.Faction, Row.Tier, Row.Option, false, 0);
		T.AssertEquals(bSoon, Face.bGreyed, Where + ": greyed when soon");
		T.AssertEquals(bSoon ? SoonStatus : "", Face.Status.ToString(), Where + ": the Forum's Bientôt status line when soon");
		T.AssertEquals(bSoon ? Row.Name + " (bientôt)" : Row.Name, Face.TooltipName.ToString(), Where + ": the tooltip's title");
		T.AssertEquals(bSoon ? Row.Name + " (bientôt)" : Row.Name, HOLSpecializationNames::ChoiceNameOf(Row.Faction, Row.Tier, Row.Option).ToString(), Where + ": the panel's line");
		T.AssertEquals(Row.Name, Face.Label.ToString(), Where + ": the cell keeps the bare name (the status line says Bientôt)");
		const FHOLSpecializationFace Running = HOLSpecializationNames::Face(Row.Faction, Row.Tier, Row.Option, true, 10000);
		T.AssertFalse(Running.bGreyed, Where + ": running, the cancel cell is never greyed");
		T.AssertTrue(Running.Status.IsEmpty(), Where + ": running, no status line over the countdown");
	}
	T.AssertEquals(7, Count, "7 options not coded yet (the Dawn's Bastion is coded, GLORFINDEL-0025a)");
}

void Test_SpecNamesIconsAreReused(FUnitTest& T)
{
	TArray<FName> Buildings;
	Buildings.Add(n"FieldChapel");
	Buildings.Add(n"BloodAltar");
	Buildings.Add(n"DamnedPit");
	Buildings.Add(n"CursedCemetery");
	int Own = 0;
	for (const FHOLSpecNameCase& Row : SpecializationNamesTest::Expected())
	{
		const FString Where = SpecializationNamesTest::Where(Row);
		const FHOLSpecializationFace Face = HOLSpecializationNames::Face(Row.Faction, Row.Tier, Row.Option, false, 0);
		int Expected = -1;
		if (Buildings.Contains(Row.Id))
			Expected = int(EHOLGridCommandKind::Build);
		else if (Row.Id == n"NecroTower" || Row.Id == n"SuturePit")
			Expected = int(EHOLGridCommandKind::Research);
		else if (Row.Faction == SpecializationNamesTest::Templars)
			Expected = int(EHOLGridCommandKind::Produce);
		else
			Own++;
		T.AssertEquals(Expected, Face.IconCommand, Where + ": the grid command whose icon it borrows (-1: its own T_Spec)");
		T.AssertEquals(Row.Id, Face.IconKey, Where + ": the key is the building / unit type (or its own id)");
		const FHOLSpecializationFace Running = HOLSpecializationNames::Face(Row.Faction, Row.Tier, Row.Option, true, 10000);
		T.AssertTrue(Running.IconKey.IsNone(), Where + ": no icon over the countdown");
	}
	T.AssertEquals(6, Own, "6 options keep their own T_Spec_<Id> (5 Dawn, the Labor Pits; GALADRIEL-1800: the Tower and the Suture Pit show their research's T_Tech)");
}

// GALADRIEL-1800 (user's answer 2026-12-23 "Bloquer partout"): the server's rule does not start an option whose effect is not coded yet (its choice is final: the
// player would lose it): HOLSpecialization::StartFor answers NotAvailableYet and changes nothing, for every soon row of the table (grid cell, hotkey, panel and AI
// all reach the board's StartSpecialization, which calls it); the coded options still start.
void Test_SpecSoonOptionIsNotStartedByTheServerRule(FUnitTest& T)
{
	for (const FHOLSpecNameCase& Row : SpecializationNamesTest::Expected())
	{
		const FString Where = SpecializationNamesTest::Where(Row);
		FHOLSpecializationState State = HOLSpecialization::NewStateFor(EHOLFaction(Row.Faction));
		// The tiers before are applied with a coded option, so that only the soon flag can stop the start.
		for (int Tier = HOLSpecialization::FirstTier; Tier < Row.Tier; Tier++)
			State.Chosen[Tier] = Row.Faction == SpecializationNamesTest::Dawn && Tier == 1 ? HOLSpecBuildingUnlock::FieldChapelOption : 0;
		const int Answer = HOLSpecialization::StartFor(State, Row.Faction, Row.Tier, Row.Option, 3, true);
		if (HOLSpecializationNames::IsSoon(Row.Faction, Row.Tier, Row.Option))
		{
			T.AssertEquals(HOLSpecialization::NotAvailableYet, Answer, Where + ": a soon option is not started");
			T.AssertFalse(HOLSpecialization::IsRunning(State, Row.Tier), Where + ": nothing runs");
		}
		else
		{
			T.AssertEquals(HOLSpecialization::Ok, Answer, Where + ": a coded option starts");
		}
	}
}
