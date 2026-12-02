// A Templars seat can queue the Infirmary Brother at the Chapel (ARWEN-1125e, FAIL of the acceptance GLORFINDEL-1125a point 2; D839).
// The chain is the real one: the `Faction` column of the real UnitTypes.csv row (`Templars` for InfirmaryBrother), read by the server's own
// HOLFactionRules::GetTable().Allows through HOLAIOrder::IsAIUnitOpenToFaction (the same Allows as HOLFactionRules::IsUnitOpenTo, HOLProductionSubsystem.cpp:473),
// then the verdict of the queue (HOLProductionBoard::QueueVerdict, the gate order of ApplyOrders). Red while Factions.csv / BuiltInRoles has
// no `Templars` row: HasFaction(Templars) is false, ResolveKey reads it as Dawn and Allows("Templars", Dawn) is false, the order is refused (UnitFaction).

FHOLResources TBStock()
{
	FHOLResources Stock;
	Stock.Food = 1000;
	Stock.Wood = 1000;
	Stock.Stone = 1000;
	Stock.Gold = 1000;
	return Stock;
}

int TBVerdictForSeat(FName UnitType, FName Seat)
{
	const bool bOpen = HOLAIOrder::IsAIUnitOpenToFaction(UnitType, Seat);
	FHOLResources Cost;
	Cost.Food = 100;
	Cost.Gold = 100;
	return int(HOLProductionBoard::QueueVerdict(true, false, true, false, false, false, bOpen, 0, 5, TBStock(), Cost));
}

void Test_TemplarsSeatQueuesTheInfirmaryBrother(FUnitTest& T)
{
	// 0 = Enqueue (accepted), 8 = UnitFaction (refused: the faction does not field the unit).
	const int Templars = TBVerdictForSeat(n"InfirmaryBrother", n"Templars");
	T.AssertEquals(0, Templars, "a Templars seat: the order for an Infirmary Brother is accepted (queued)");
	const int Sergeant = TBVerdictForSeat(n"TempleSergeant", n"Templars");
	T.AssertEquals(0, Sergeant, "a Templars seat: the Temple Sergeant (same column) is accepted too");
}

// D920 (Q-chapel-faction = A, ARWEN-1126m): the Chapel is built by the Dawn (it forms the Monk) AND by the Templars (they form the Infirmary Brother).
// Read from the compiled BuildingTypes table (the `Faction` column that FTable::Allows splits on ';'): red while the row says `Dawn` only, so a
// Templars seat's builders never get the Chapel cell and the Infirmary Brother stays unreachable.
bool TBChapelColumnHas(FName Key)
{
	FHOLBuildingTypeRow Chapel;
	const bool bFound = HOLConstructionRead::FindBuildingType(n"Chapel", Chapel);
	if (!bFound)
	{
		return false;
	}
	const FString Column = ";" + Chapel.Faction.ToString() + ";";
	return Column.Contains(";" + Key.ToString() + ";");
}

// ELROND-1726 (D966, D91, Q-frere-convers-1250 defaults A; Auto_Journey_File prio:11): the Templars' own worker, the Lay Brother (`LayBrother`).
// Real chains: the Forum's Produces from the compiled building table (HOLCommandGridRead::GetProducesOf, the list the command grid shows), the
// verdict of the queue per seat (TBVerdictForSeat: the Faction column of the unit row through HOLFactionRules::Allows, then
// HOLProductionBoard::QueueVerdict), and the start-of-match unit of a Templars seat = the Worker role of the real Factions.csv text
// (what HeroesOfLibertyGameModeBase.cpp:1001 asks through HOLFactionRules::GetRoleTypeName). Red while no `LayBrother` row/role exists.
void Test_TemplarsForumTrainsTheLayBrotherAndTheMatchStartsWithIt(FUnitTest& T)
{
	const TArray<FName> ForumProduces = HOLCommandGridRead::GetProducesOf(n"MainCentre");
	T.AssertTrue(ForumProduces.Contains(n"LayBrother"), "the Forum's Produces holds LayBrother (the Templars' worker is trained at the Forum)");
	// 0 = Enqueue (accepted), 8 = UnitFaction (refused: the faction does not field the unit).
	T.AssertEquals(0, TBVerdictForSeat(n"LayBrother", n"Templars"), "a Templars seat: the order for a Lay Brother is accepted (queued)");
	T.AssertEquals(8, TBVerdictForSeat(n"LayBrother", n"Dawn"), "a Dawn seat: the Lay Brother (column Templars) is refused by faction");
	T.AssertEquals(8, TBVerdictForSeat(n"LayBrother", n"Legions"), "a Legions seat: the Lay Brother (column Templars) is refused by faction");
	FString RolesText;
	const bool bRoles = HOLMatchConfigRead::LoadProjectFileText("Tools/Data/Factions.csv", RolesText);
	T.AssertTrue(bRoles, "Tools/Data/Factions.csv is readable");
	T.AssertEquals("LayBrother", HOLFactionRulesRead::FindRoleType(RolesText, "Templars", "Worker"), "a Templars match starts with a Lay Brother (the Worker role)");
	T.AssertEquals("Peasant", HOLFactionRulesRead::FindRoleType(RolesText, "Dawn", "Worker"), "a Dawn match keeps the Peasant (the Worker role)");
}

void Test_ChapelIsBuiltByDawnAndTemplarsOnly(FUnitTest& T)
{
	T.AssertTrue(TBChapelColumnHas(n"Templars"), "Chapel Faction column holds Templars (D920): a Templars seat builds the Chapel");
	T.AssertTrue(TBChapelColumnHas(n"Dawn"), "Chapel Faction column keeps Dawn (it forms the Monk)");
	T.AssertFalse(TBChapelColumnHas(n"Legions"), "Chapel Faction column does not hold Legions");
}

void Test_TemplarsBrotherStaysClosedToOtherSeats(FUnitTest& T)
{
	// Guard of the fix: giving the Templars rows must not open their units to the others (column `Templars` only).
	const int Dawn = TBVerdictForSeat(n"InfirmaryBrother", n"Dawn");
	T.AssertEquals(8, Dawn, "a Dawn seat: the Infirmary Brother (column Templars) is refused by faction");
	const int Legions = TBVerdictForSeat(n"InfirmaryBrother", n"Legions");
	T.AssertEquals(8, Legions, "a Legions seat: the Infirmary Brother (column Templars) is refused by faction");
}

// ELROND-2210 (prio:12, D1028 values fixed in Tools/Data/UnitTypes.csv; no figure is typed here: every number is read from the real rows through
// HOLAIOrder::ReadAIUnitFigures, the row the combat and gather code read). The Lay Brother must work like the Peasant it replaces for the Templars.
// Not reachable from script (a unit in a world needs the Mass simulation, D838): the walk to a tree, the carry back to the Forum and the house built
// on the ground stay a C++ test (TYPES_A_EXPOSER: a unit spawn + step for the test world). What is checked here: the rows those chains read.
bool TBFigures(FName Type, FHOLAITypeFigures& Out)
{
	return HOLAIOrder::ReadAIUnitFigures(Type, Out);
}

void Test_LayBrotherCountsAsAWorkerLikeThePeasant(FUnitTest& T)
{
	FHOLAITypeFigures Brother;
	FHOLAITypeFigures Peasant;
	T.AssertTrue(TBFigures(n"LayBrother", Brother), "the Lay Brother is a row of the unit table");
	T.AssertTrue(TBFigures(n"Peasant", Peasant), "the Peasant is a row of the unit table");
	// One place of population (the worker's), and the Peasant's load: what the deposit at the Forum reads.
	T.AssertTrue(Brother.Population == Peasant.Population && Brother.Population > 0, "the Lay Brother takes the population of a worker (the Peasant's)");
	T.AssertTrue(Brother.CarryCapacity == Peasant.CarryCapacity && Brother.CarryCapacity > 0, "the Lay Brother carries the Peasant's load (CarryCapacity)");
	// D1028: "harvest of the Peasant": the four gather rates are the Peasant's, wood in particular (cuts wood, then deposit at the Forum).
	T.AssertTrue(Brother.GatherWood > 0.f && Brother.GatherWood == Peasant.GatherWood, "the Lay Brother cuts wood at the Peasant's rate");
	T.AssertTrue(Brother.GatherFood == Peasant.GatherFood && Brother.GatherStone == Peasant.GatherStone && Brother.GatherGold == Peasant.GatherGold, "the other three gather rates are the Peasant's");
	// The armour categories decide who is a worker for the bonuses of the others (Peasant = category 5): the Lay Brother keeps it.
	FHOLUnitTypeSummary BrotherRow;
	T.AssertTrue(HOLProductionTables::FindUnitType(n"LayBrother", BrotherRow), "the Lay Brother row is read by the production tables");
	T.AssertTrue(BrotherRow.ArmorCategories.Contains(5), "the Lay Brother has the Peasant armour category (a worker for the bonuses)");
}

int TBHitsToKill(FHOLAITypeFigures& Attacker, FHOLAITypeFigures& Defender)
{
	const float Hit = HOLAIArmy::HitDamage(Attacker, Defender);
	return Math::CeilToInt(float(Defender.Health) / Hit);
}

void Test_LayBrotherTakesMoreBlowsThanAPeasantFromATempleSergeant(FUnitTest& T)
{
	FHOLAITypeFigures Brother;
	FHOLAITypeFigures Peasant;
	FHOLAITypeFigures Sergeant;
	T.AssertTrue(TBFigures(n"LayBrother", Brother) && TBFigures(n"Peasant", Peasant) && TBFigures(n"TempleSergeant", Sergeant), "the three rows are in the unit table");
	// HOLAIArmy::HitDamage is the script copy of HOLCombat::GetDamage (the armour of the hit's kind is taken off, never under 1): the real combat rule
	// with armour is not exposed to the script (TYPES_A_EXPOSER: HOLCombat::GetDamage with the defender's armour), so this is the rule's copy on the real rows.
	const int BrotherBlows = TBHitsToKill(Sergeant, Brother);
	const int PeasantBlows = TBHitsToKill(Sergeant, Peasant);
	T.AssertTrue(BrotherBlows > PeasantBlows, "a Temple Sergeant needs more blows to kill a Lay Brother than a Peasant");
}

// ELROND-1720 (prio:12 (1b), D1028): a Lay Brother cuts wood and unloads it at the Forum, on the real gather chain as far as the script reaches it.
// Real chains, no value typed here: the unit row (GatherWood, CarryCapacity: ReadAIUnitFigures), the gather rule HOLGather::Gather called by the step
// (HOLGatherRead::GatherSteps, 0.05 s a step: the load the rule makes from that rate and that capacity), the Forum's Accepts of the compiled
// building table (HOLBuildingType::FindRow), and HOLGather::Deposit (the stock rises at the Forum only). The walk between the tree and the Forum, and the
// Mass step that calls the rule per unit, are not reachable from script (D838: the unit spawn + step of a test world is TYPES_A_EXPOSER).
bool TBForumAccepts(int Resource)
{
	FHOLBuildingTypeRow Forum;
	if (!HOLBuildingType::FindRow(n"MainCentre", Forum))
	{
		return false;
	}
	for (int Index = 0; Index < Forum.Accepts.Num(); ++Index)
	{
		if (int(Forum.Accepts[Index]) == Resource)
		{
			return true;
		}
	}
	return false;
}

void Test_LayBrotherCutsWoodAndUnloadsItAtTheForum(FUnitTest& T)
{
	const int Wood = 1;
	FHOLAITypeFigures Brother;
	T.AssertTrue(TBFigures(n"LayBrother", Brother), "the Lay Brother is a row of the unit table");
	T.AssertTrue(Brother.GatherWood > 0.f && Brother.CarryCapacity > 0, "the Lay Brother has a wood rate and a load capacity");
	T.AssertTrue(TBForumAccepts(Wood), "the Forum accepts wood (the Lay Brother has a place to unload)");

	// Cuts: enough steps of 0.05 s to fill the load at the row's rate, from a tree that holds more than one load.
	const double Rate = double(Brother.GatherWood);
	const int Steps = Math::CeilToInt(float(Brother.CarryCapacity) / (float(Rate) * 0.05f)) + 20;
	const int TreeStart = Brother.CarryCapacity * 5;
	FHOLGatherLoadScript Load;
	Load = HOLGatherRead::StartGathering(Load, Wood);
	int Taken = 0;
	int Lost = 0;
	int TreeAfter = 0;
	Load = HOLGatherRead::GatherSteps(Load, Wood, Rate, 0.05, Steps, Brother.CarryCapacity, TreeStart, Taken, Lost, TreeAfter);
	T.AssertEquals(Brother.CarryCapacity, Load.Amount, "he carries a full load of wood (his CarryCapacity) after cutting");
	T.AssertTrue(HOLGatherRead::IsFullOf(Load, Wood, Brother.CarryCapacity), "the load is full of wood");
	T.AssertEquals(TreeStart - Brother.CarryCapacity, TreeAfter, "the load was taken from the tree");

	// Unloads: the stock rises by the load at the deposit, the other resources stay, the load is emptied.
	TArray<int> Stock;
	Stock.Add(100);
	Stock.Add(100);
	Stock.Add(100);
	Stock.Add(100);
	int Deposited = 0;
	TArray<int> After;
	const FHOLGatherLoadScript Emptied = HOLGatherRead::Deposit(Load, Stock, Deposited, After);
	T.AssertEquals(Brother.CarryCapacity, Deposited, "the whole load is deposited at the Forum");
	T.AssertTrue(After.Num() == 4 && After[1] == 100 + Brother.CarryCapacity, "the wood stock rises by the load");
	T.AssertTrue(After[0] == 100 && After[2] == 100 && After[3] == 100, "the other stocks stay");
	T.AssertEquals(0, Emptied.Amount, "his load is emptied");
}

// The Lay Brother's seat can raise a House: the House's Faction column (read from the compiled building table, as FTable::Allows splits it) is open to
// a Templars seat. The build itself (a foundation worked by a unit on the ground) needs the Mass world: not reachable from script (TYPES_A_EXPOSER, above).
void Test_LayBrotherTemplarsSeatCanRaiseAHouse(FUnitTest& T)
{
	FHOLBuildingTypeRow House;
	T.AssertTrue(HOLBuildingType::FindRow(n"House", House), "the House is a row of the building table");
	const FString Column = ";" + House.Faction.ToString() + ";";
	T.AssertTrue(Column.Contains(";Common;") || Column.Contains(";Templars;"), "the House is open to a Templars seat (column Common or Templars)");
	T.AssertTrue(House.PopulationProvided > 0, "the House gives the population the worker's place is counted against");
}
