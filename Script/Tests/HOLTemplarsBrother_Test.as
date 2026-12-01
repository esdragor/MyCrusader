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
