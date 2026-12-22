// CELEBORN-1120: the Legions' faction technologies whose effect is real in game. The Implemented column of Tools/Data/Technologies.csv is the switch
// (T-Q11 = B, D601): a row at False is refused before every other reason (HOLTechnologyRules::NotImplemented), so its effect can never be reached.
// SuturePit (AbominationUnlock) has its reader in script already: the server refuses the Abomination without it (HOLRpcPlayer.as QueueProductionAbominationRefusal,
// code 7), the grid greys its cell (HOLCommandGridRules.as, HOLAbomination::IsGridCellGreyed) and the Necropolis produces it (BuildingTypes.csv).
// CarvedBones and PutridFlesh have their reader since CELEBORN-2015 (HOLTechnology::GetArmorPercentFor, HOLSiege::GetHealthStat; tests in HOLLegionTechEffectsTests.cpp): True.
// FuneralRites and PoisonedBlades have NO reader in game (see Docs/Rapports/CELEBORN-1120.md and CELEBORN-2015.md): they stay False.

FHOLAITechnology LegionTechEffectsRow(const TArray<FHOLAITechnology>& Table, FName Name)
{
	FHOLAITechnology Found;
	for (int Row = 0; Row < Table.Num(); Row++)
	{
		if (Table[Row].Name == Name)
		{
			Found = Table[Row];
		}
	}
	return Found;
}

// Real chain: the real technology table -> the availability rule the grid and the server both ask. At tier 3 with a finished Necropolis and the purse paid,
// the Suture Pit is researchable; below tier 3 it is closed; and what it unlocks is behind the same name the table row carries.
void Test_SuturePitIsResearchableAndUnlocksTheAbomination(FUnitTest& T)
{
	TArray<FHOLAITechnology> Table;
	T.AssertTrue(HOLAITechnology::ReadAITechnologyTable(Table), "the real table is there");
	const FHOLAITechnology Pit = LegionTechEffectsRow(Table, n"SuturePit");
	T.AssertTrue(Pit.Name == n"SuturePit", "SuturePit is a row of the table");
	T.AssertTrue(Pit.Building == n"Necropolis", "the Suture Pit is researched by the Necropolis");
	T.AssertTrue(Pit.bImplemented, "SuturePit has a coded effect: the Abomination is refused without it (server) and greyed (grid)");
	T.AssertEquals(HOLTechnologyRules::Available, HOLTechnologyCheck::Check(Pit.bImplemented, 3, 0, Pit.MinTier, Pit.MinHeroLevel, true, true, true, false, false), "tier 3, Necropolis, paid: researchable");
	T.AssertEquals(HOLTechnologyRules::TierTooLow, HOLTechnologyCheck::Check(Pit.bImplemented, 2, 0, Pit.MinTier, Pit.MinHeroLevel, true, true, true, false, false), "tier 2: closed");
	T.AssertEquals(HOLTechnologyRules::NoBuilding, HOLTechnologyCheck::Check(Pit.bImplemented, 3, 0, Pit.MinTier, Pit.MinHeroLevel, true, false, true, false, false), "no finished Necropolis");

	// The effect, from the real rule and the real grid: done in the seat's list, the Abomination is trained and its Necropolis cell opens.
	TArray<FName> SeatDone;
	T.AssertFalse(HOLAbomination::CanTrain(true, SeatDone.Contains(n"SuturePit")), "not researched: the Abomination is refused");
	SeatDone.Add(Pit.Name);
	T.AssertTrue(HOLAbomination::CanTrain(true, SeatDone.Contains(n"SuturePit")), "researched: the Abomination is trained");
	FHOLGridContextView Grid;
	Grid.bOwnBuilding = true;
	Grid.bBuildingFinished = true;
	Grid.Produces = HOLCommandGridRead::GetProducesOf(n"Necropolis");
	Grid.Researched = SeatDone;
	int AbominationCell = -1;
	for (int Cell = 0; Cell < Grid.Produces.Num(); Cell++)
	{
		if (Grid.Produces[Cell] == n"Abomination")
		{
			AbominationCell = Cell;
		}
	}
	T.AssertTrue(AbominationCell >= 0, "the Necropolis produces the Abomination");
	if (AbominationCell >= 0)
	{
		T.AssertFalse(HOLCommandGridRules::GetCommand(Grid, AbominationCell).bGreyed, "the Abomination cell is open once the Suture Pit is done");
	}
}
