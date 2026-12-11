// GALADRIEL-1329 (D184, L11): the Suture Pit unlocks the Abomination. The REAL order of a seat reaches the server by ServerQueueProduction (script, HOLRpcPlayer.as), which asks
// HOLRpc::QueueProductionAbominationRefusal (the seat's faction from the specialization board + the technologies it finished) before HOLRpcBridge::QueueProduction (first .cpp of the chain).
// 0 = the order goes on, 7 = the Abomination of a seat that is not Legions or has not researched the Suture Pit (nothing queued). The rule is HOLAbomination::CanTrain.

UHOLSpecializationBoardScript ABBoard()
{
	UHOLSpecializationBoardScript Board = NewObject(GetTransientPackage(), UHOLSpecializationBoardScript);
	Board.SetSeatFaction(0, int(EHOLFaction::Templars));
	Board.SetSeatFaction(1, int(EHOLFaction::BlackLegions));
	return Board;
}

void Test_RpcQueueAbominationRefusedBeforeTheSuturePit(FUnitTest& T)
{
	UHOLSpecializationBoardScript Board = ABBoard();
	TArray<FName> Done;
	Done.Add(n"NecroTower");
	T.AssertEquals(7, HOLRpc::QueueProductionAbominationRefusal(Board, Done, 1, n"Abomination"), "a Legions seat without the Suture Pit cannot queue the Abomination");
}

void Test_RpcQueueAbominationGoesOnAfterTheSuturePit(FUnitTest& T)
{
	UHOLSpecializationBoardScript Board = ABBoard();
	TArray<FName> Done;
	Done.Add(n"SuturePit");
	T.AssertEquals(0, HOLRpc::QueueProductionAbominationRefusal(Board, Done, 1, n"Abomination"), "a Legions seat with the Suture Pit queues the Abomination");
}

void Test_RpcQueueAbominationNeverForAnotherFaction(FUnitTest& T)
{
	UHOLSpecializationBoardScript Board = ABBoard();
	TArray<FName> Done;
	Done.Add(n"SuturePit");
	T.AssertEquals(7, HOLRpc::QueueProductionAbominationRefusal(Board, Done, 0, n"Abomination"), "a Templars seat never queues the Abomination, whatever it finished");
}

void Test_RpcQueueAbominationGateLeavesOtherUnitsAlone(FUnitTest& T)
{
	UHOLSpecializationBoardScript Board = ABBoard();
	TArray<FName> None;
	T.AssertEquals(0, HOLRpc::QueueProductionAbominationRefusal(Board, None, 1, n"Necromancer"), "another unit goes on without the Suture Pit");
	T.AssertEquals(0, HOLRpc::QueueProductionAbominationRefusal(nullptr, None, 1, n"Abomination"), "no board (a test world): the order goes on");
}
