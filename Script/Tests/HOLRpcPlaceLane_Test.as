// ELROND-0953a: the choice of lane at tier 1 unlocks the Dawn's Field Chapel (GDD 13.2 table: option B = Chapelle de campagne, option A = Bastion de l'Aube,
// D123, D683). The REAL click of a building cell reaches the server by ServerPlaceBuilding (script, HOLRpcPlayer.as), which asks
// HOLRpc::PlaceBuildingLaneRefusal (the seat's own read, the specialization board) before HOLRpcBridge::OrderPlaceBuilding (first .cpp of the chain).
// 0 = the order goes on, 5 = a lane building the seat has not unlocked (nothing placed). The effect values of the lanes stay at 0 (Q-voies-effets-valeurs-1329c).

UHOLSpecializationBoardScript PLBoard()
{
	UHOLSpecializationBoardScript Board = NewObject(GetTransientPackage(), UHOLSpecializationBoardScript);
	Board.SetSeatFaction(0, int(EHOLFaction::Templars));
	Board.SetSeatFaction(1, int(EHOLFaction::DawnOrder));
	return Board;
}

void PLChoose(UHOLSpecializationBoardScript Board, int Slot, int Option)
{
	FHOLSpecializationState& State = Board.StateOf(Slot);
	HOLSpecialization::Start(State, 1, Option, 1);
	HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(1), true);
}

void Test_RpcPlaceFieldChapelClosedBeforeTheLaneIsChosen(FUnitTest& T)
{
	UHOLSpecializationBoardScript Board = PLBoard();
	T.AssertEquals(5, HOLRpc::PlaceBuildingLaneRefusal(Board, 1, n"FieldChapel"), "a Dawn seat with no lane chosen cannot place the Field Chapel");
}

void Test_RpcPlaceFieldChapelOpensWithTheChapelLane(FUnitTest& T)
{
	UHOLSpecializationBoardScript Board = PLBoard();
	PLChoose(Board, 1, 1);
	T.AssertEquals(0, HOLRpc::PlaceBuildingLaneRefusal(Board, 1, n"FieldChapel"), "Dawn option B (Chapelle de campagne) chosen: the Field Chapel goes on to the construction");
}

void Test_RpcPlaceFieldChapelStaysClosedWithTheBastionLane(FUnitTest& T)
{
	UHOLSpecializationBoardScript Board = PLBoard();
	PLChoose(Board, 1, 0);
	T.AssertEquals(5, HOLRpc::PlaceBuildingLaneRefusal(Board, 1, n"FieldChapel"), "Dawn option A (Bastion de l'Aube) chosen: the Field Chapel stays closed (A9)");
}

void Test_RpcPlaceFieldChapelOtherSeatAndOrdinaryBuildingsAreUntouched(FUnitTest& T)
{
	UHOLSpecializationBoardScript Board = PLBoard();
	PLChoose(Board, 1, 1);
	T.AssertEquals(5, HOLRpc::PlaceBuildingLaneRefusal(Board, 0, n"FieldChapel"), "a Templars seat never places the Dawn's Field Chapel");
	T.AssertEquals(0, HOLRpc::PlaceBuildingLaneRefusal(Board, 0, n"House"), "an ordinary building goes on whatever the lane");
	T.AssertEquals(0, HOLRpc::PlaceBuildingLaneRefusal(Board, 1, n"Chapel"), "the common Chapel is not the Field Chapel: it goes on");
	T.AssertEquals(0, HOLRpc::PlaceBuildingLaneRefusal(nullptr, 1, n"FieldChapel"), "no board (a test world): the order goes on, as the production gate");
}

// GALADRIEL-1726 (D127, D682, D957; GDD 13.3 table): the Legions' Blood Altar and Damned Pit follow the choice of specialization, through the SAME gate as the
// Field Chapel (the real chain PlaceBuildingLaneRefusal, the server's refusal of ServerPlaceBuilding). Tier 1: option 0 = Fosses de labeur, option 1 = Autel de
// sang (opens the Blood Altar). Tier 2: option 0 = Fosse des damnes (opens the Damned Pit), option 1 = Tour des necromanciens. 0 = goes on, 5 = refused.
UHOLSpecializationBoardScript PLLegionsBoard()
{
	UHOLSpecializationBoardScript Board = NewObject(GetTransientPackage(), UHOLSpecializationBoardScript);
	Board.SetSeatFaction(0, int(EHOLFaction::Templars));
	Board.SetSeatFaction(1, int(EHOLFaction::BlackLegions));
	return Board;
}

void PLChooseTier(UHOLSpecializationBoardScript Board, int Slot, int Tier, int Option)
{
	FHOLSpecializationState& State = Board.StateOf(Slot);
	HOLSpecialization::Start(State, Tier, Option, Tier);
	HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(Tier), true);
}

void Test_RpcPlaceLegionsBuildingsClosedBeforeAnyChoice(FUnitTest& T)
{
	UHOLSpecializationBoardScript Board = PLLegionsBoard();
	T.AssertEquals(5, HOLRpc::PlaceBuildingLaneRefusal(Board, 1, n"BloodAltar"), "a Legions seat with no choice cannot place the Blood Altar");
	T.AssertEquals(5, HOLRpc::PlaceBuildingLaneRefusal(Board, 1, n"DamnedPit"), "a Legions seat with no choice cannot place the Damned Pit");
	T.AssertEquals(0, HOLRpc::PlaceBuildingLaneRefusal(Board, 1, n"Barracks"), "an ordinary building still goes on for a Legions seat");
}

void Test_RpcPlaceBloodAltarOpensOnlyWithTheAltarOptionOfTier1(FUnitTest& T)
{
	UHOLSpecializationBoardScript Altar = PLLegionsBoard();
	PLChooseTier(Altar, 1, 1, 1);
	T.AssertEquals(0, HOLRpc::PlaceBuildingLaneRefusal(Altar, 1, n"BloodAltar"), "tier 1 option 1 (Autel de sang) applied: the Blood Altar goes on");
	T.AssertEquals(5, HOLRpc::PlaceBuildingLaneRefusal(Altar, 1, n"DamnedPit"), "the tier 1 choice does not open the Damned Pit (tier 2)");

	UHOLSpecializationBoardScript Labour = PLLegionsBoard();
	PLChooseTier(Labour, 1, 1, 0);
	T.AssertEquals(5, HOLRpc::PlaceBuildingLaneRefusal(Labour, 1, n"BloodAltar"), "tier 1 option 0 (Fosses de labeur) applied: the Blood Altar stays closed");

	T.AssertEquals(5, HOLRpc::PlaceBuildingLaneRefusal(Altar, 0, n"BloodAltar"), "a Templars seat never places the Legions' Blood Altar");
}

void Test_RpcPlaceDamnedPitOpensOnlyWithThePitOptionOfTier2(FUnitTest& T)
{
	UHOLSpecializationBoardScript Pit = PLLegionsBoard();
	PLChooseTier(Pit, 1, 1, 0);
	PLChooseTier(Pit, 1, 2, 0);
	T.AssertEquals(0, HOLRpc::PlaceBuildingLaneRefusal(Pit, 1, n"DamnedPit"), "tier 2 option 0 (Fosse des damnes) applied: the Damned Pit goes on");

	UHOLSpecializationBoardScript Tower = PLLegionsBoard();
	PLChooseTier(Tower, 1, 1, 0);
	PLChooseTier(Tower, 1, 2, 1);
	T.AssertEquals(5, HOLRpc::PlaceBuildingLaneRefusal(Tower, 1, n"DamnedPit"), "tier 2 option 1 (Tour des necromanciens) applied: the Damned Pit stays closed");

	UHOLSpecializationBoardScript Tier1Only = PLLegionsBoard();
	PLChooseTier(Tier1Only, 1, 1, 0);
	T.AssertEquals(5, HOLRpc::PlaceBuildingLaneRefusal(Tier1Only, 1, n"DamnedPit"), "tier 1 applied, tier 2 not chosen: the Damned Pit stays closed");
}

void Test_DamnedPitIsAnAgeTwoBuilding(FUnitTest& T)
{
	FHOLBuildingTypeRow Row;
	const bool bFound = HOLConstructionRead::FindBuildingType(n"DamnedPit", Row);
	T.AssertTrue(bFound, "DamnedPit: a row of the building table");
	if (bFound)
	{
		T.AssertEquals(2, Row.Age, "DamnedPit: Age 2 (tier 2 of the specialization, D127)");
	}
}

// GALADRIEL-1254 (D1008): the server's refusal of the Necromancers' Tower (a paid research at the Necropolis), through the real chain ServerQueueProduction ->
// HOLRpc::QueueProductionResearchRefusal -> HOLSpecBuildingUnlock::CanResearch. 0 = goes on, 6 = a lane technology the seat has not unlocked (tier 2 option 1).
void Test_RpcQueueNecroTowerOpensOnlyWithTheTowerOptionOfTier2(FUnitTest& T)
{
	UHOLSpecializationBoardScript None = PLLegionsBoard();
	T.AssertEquals(6, HOLRpc::QueueProductionResearchRefusal(None, 1, n"NecroTower"), "no tier 2 choice: the Tower is refused");

	UHOLSpecializationBoardScript Pit = PLLegionsBoard();
	PLChooseTier(Pit, 1, 1, 0);
	PLChooseTier(Pit, 1, 2, 0);
	T.AssertEquals(6, HOLRpc::QueueProductionResearchRefusal(Pit, 1, n"NecroTower"), "tier 2 option 0 (Fosse des damnes): the Tower stays refused");

	UHOLSpecializationBoardScript Tower = PLLegionsBoard();
	PLChooseTier(Tower, 1, 1, 0);
	PLChooseTier(Tower, 1, 2, 1);
	T.AssertEquals(0, HOLRpc::QueueProductionResearchRefusal(Tower, 1, n"NecroTower"), "tier 2 option 1 (Tour des necromanciers): the Tower goes on");
	T.AssertEquals(6, HOLRpc::QueueProductionResearchRefusal(Tower, 0, n"NecroTower"), "a Templars seat never researches the Tower");
	T.AssertEquals(0, HOLRpc::QueueProductionResearchRefusal(None, 1, n"PloughI"), "a technology that is not a lane technology goes on");
	T.AssertEquals(0, HOLRpc::QueueProductionResearchRefusal(nullptr, 1, n"NecroTower"), "no board (a test world): the order goes on");
}