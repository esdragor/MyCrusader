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
