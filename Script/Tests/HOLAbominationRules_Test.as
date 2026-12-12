// Legions L11 Suture Pit / Abomination (HOLAbominationRules.as): offer, corpse burst on death, siege damage.
// Fixture numbers; the game's values (burst count, corpse cap, bonus) are still to be proposed.

// The Abomination is offered to the Legions only, and only after the Suture Pit is researched.
void Test_AbominationOfferedToLegionsAfterSuturePit(FUnitTest& T)
{
	const bool bReady = HOLAbomination::CanTrain(true, true);
	T.AssertTrue(bReady, "Legions with the Suture Pit can train the Abomination");
	const bool bNoPit = HOLAbomination::CanTrain(true, false);
	T.AssertFalse(bNoPit, "Legions without the Suture Pit cannot");
	const bool bOther = HOLAbomination::CanTrain(false, true);
	T.AssertFalse(bOther, "another faction never gets it, whatever it researched");
}

// The burst: 4 corpses on an empty map; with 98 of 100 corpses on the map only 2 fit; a full map or a negative burst leaves none.
void Test_AbominationBurstsIntoCorpsesUnderTheMapCap(FUnitTest& T)
{
	const int Free = HOLAbomination::CorpsesOnDeath(4, 0, 100);
	T.AssertEquals(4, Free, "an empty map takes the whole burst");
	const int Tight = HOLAbomination::CorpsesOnDeath(4, 98, 100);
	T.AssertEquals(2, Tight, "only the room under the cap is filled");
	const int Full = HOLAbomination::CorpsesOnDeath(4, 100, 100);
	T.AssertEquals(0, Full, "a full map takes none");
	const int Over = HOLAbomination::CorpsesOnDeath(4, 120, 100);
	T.AssertEquals(0, Over, "over the cap never goes negative");
	const int Negative = HOLAbomination::CorpsesOnDeath(-3, 0, 100);
	T.AssertEquals(0, Negative, "a negative burst leaves none");
}

// Siege: +100 % against a building or a wall (60 -> 120), the base against a unit; the bonus rounds down and a negative one never weakens.
void Test_AbominationHitsStructuresHarder(FUnitTest& T)
{
	const int Wall = HOLAbomination::DamageAgainst(60, true, 100);
	T.AssertEquals(120, Wall, "+100 % against a building or wall: 60 -> 120");
	const int Unit = HOLAbomination::DamageAgainst(60, false, 100);
	T.AssertEquals(60, Unit, "no bonus against a unit");
	const int Odd = HOLAbomination::DamageAgainst(55, true, 50);
	T.AssertEquals(82, Odd, "55 +50 % is 82.5, rounded down");
	const int Never = HOLAbomination::DamageAgainst(60, true, -40);
	T.AssertEquals(60, Never, "a negative bonus never weakens the Abomination");
}

// GALADRIEL-1447 (D184, L11): the client grid greys the Abomination cell until the owner has finished the Suture Pit (the server refuses it too, code 7).
// Real chain: HOLCommandGridRules::GetCommand over a finished Legions building that produces the Abomination; the greyed flag is what the grid face and action read.
void Test_GridGreysTheAbominationUntilTheSuturePitIsDone(FUnitTest& T)
{
	FHOLGridContextView Grid;
	Grid.bOwnBuilding = true;
	Grid.bBuildingFinished = true;
	Grid.Produces.Add(n"Necromancer");
	Grid.Produces.Add(n"Abomination");
	FHOLGridCommandView Before = HOLCommandGridRules::GetCommand(Grid, 1);
	T.AssertTrue(Before.Command == EHOLGridCommandKind::Produce && Before.TypeName == n"Abomination", "the second cell of the building produces the Abomination");
	T.AssertTrue(Before.bGreyed, "without the Suture Pit the Abomination cell is greyed");
	FHOLGridCommandView Other = HOLCommandGridRules::GetCommand(Grid, 0);
	T.AssertFalse(Other.bGreyed, "another unit of the same building is never greyed by the Suture Pit rule");
	Grid.Researched.Add(n"SuturePit");
	FHOLGridCommandView After = HOLCommandGridRules::GetCommand(Grid, 1);
	T.AssertFalse(After.bGreyed, "with the Suture Pit done the Abomination cell is open");
}
// GALADRIEL-1543 (D184, L11, Q-abomination-batiment default A): the Abomination is in the Produces of the Legions' Necropolis, so its cell appears in the grid.
// Real chain: the table's Produces of the Necropolis (HOLCommandGridRead::GetProducesOf) -> HOLCommandGridRules::GetCommand; the cell is greyed until the Suture Pit is done.
void Test_NecropolisGridHasTheAbominationCell(FUnitTest& T)
{
	FHOLGridContextView Grid;
	Grid.bOwnBuilding = true;
	Grid.bBuildingFinished = true;
	Grid.Produces = HOLCommandGridRead::GetProducesOf(n"Necropolis");
	int AbominationCell = -1;
	for (int Cell = 0; Cell < Grid.Produces.Num(); Cell++)
	{
		if (Grid.Produces[Cell] == n"Abomination")
		{
			AbominationCell = Cell;
		}
	}
	T.AssertTrue(AbominationCell >= 0, "the Necropolis table row produces the Abomination, so its cell appears in the grid");
	if (AbominationCell < 0)
	{
		return;
	}
	FHOLGridCommandView Before = HOLCommandGridRules::GetCommand(Grid, AbominationCell);
	T.AssertTrue(Before.Command == EHOLGridCommandKind::Produce && Before.TypeName == n"Abomination", "the Abomination cell of the Necropolis is a produce command");
	T.AssertTrue(Before.bGreyed, "the Abomination cell of the Necropolis is greyed without the Suture Pit");
	Grid.Researched.Add(n"SuturePit");
	FHOLGridCommandView After = HOLCommandGridRules::GetCommand(Grid, AbominationCell);
	T.AssertFalse(After.bGreyed, "with the Suture Pit done the Abomination cell of the Necropolis is open");
	T.AssertTrue(Grid.Produces.Contains(n"Necromancer"), "the Necropolis still trains the Necromancer");
}