// CELEBORN-1726: walls refund only what was PAID (Fortifications.md, D915, D311, D345; Auto_Journey_File prio:10). The placement of a wall line makes each 1 m piece pay
// its share of the line's total (HOLConstructionSubsystem.cpp: CostPercent / CostCellIndex, rounded UP on the total, so the share depends on the rank in the line).
// A cancel and a destroyed site used to start from the whole price of the type (GetBuildCost): 20 palisade pieces paid 25 Wood gave back 100.
// The effect asserted is the owner's stock read back from the test world after the real UHOLConstructionSubsystem::DestroyBuilding (the combat's path, which
// shares AskCancelRefund with Cancel). The paid price of a piece is set with HOLTestWorld::SetBuildingPaidCost (the value Place stores on the foundation);
// the shares themselves are computed here by the rule of D915 (ceil on the running total). Place and Cancel are private (the command queue): seen in play.

// The price a piece of rank Rank pays on a line at Percent of PricePerTile: ceil(Price x Percent x (Rank + 1) / 100) - ceil(Price x Percent x Rank / 100).
int WRShare(int PricePerTile, int Percent, int Rank)
{
	return (PricePerTile * Percent * (Rank + 1) + 99) / 100 - (PricePerTile * Percent * Rank + 99) / 100;
}

AHOLGameState WRState(UHOLTestWorldHandle TestWorld)
{
	AHOLGameState State = HOLTestWorld::SpawnGameState(TestWorld, 1, 0);
	HOLTestWorld::SpawnPlayerState(TestWorld, 0, 0, "Alice");
	FHOLResources Nothing;
	HOLTestWorld::SetSlotResources(TestWorld, 0, Nothing);
	return State;
}

// A line of Pieces foundations of TypeName (seat 0, 1 m apart), each holding the price it paid; all destroyed with the refund. Returns the stock afterwards.
FHOLResources WRLineThenDestroy(UHOLTestWorldHandle TestWorld, FName TypeName, int Pieces, int PriceWood, int PriceStone, int Percent)
{
	TArray<AHOLBuilding> Line;
	for (int Rank = 0; Rank < Pieces; Rank++)
	{
		AHOLBuilding Piece = HOLTestWorld::SpawnBuilding(TestWorld, TypeName, 0, FVector(2000.0 + Rank * 100.0, 2000.0, 0.0), EHOLConstructionState::Foundation);
		FHOLResources Paid;
		Paid.Wood = WRShare(PriceWood, Percent, Rank);
		Paid.Stone = WRShare(PriceStone, Percent, Rank);
		HOLTestWorld::SetBuildingPaidCost(Piece, Paid);
		Line.Add(Piece);
	}
	for (int Rank = 0; Rank < Line.Num(); Rank++)
		HOLTestWorld::DestroyBuildingWithRefund(Line[Rank]);
	return HOLTestWorld::GetSlotResources(TestWorld, 0);
}

void Test_WallRefundPalisadeLineGivesBackThePaidTotal(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	AHOLGameState State = WRState(TestWorld);
	// Palisade = 5 Wood the 4 m tile, 25 percent per 1 m piece: the 20 pieces pay ceil(5 x 25 x 20 / 100) = 25 Wood in all.
	const FHOLResources After = WRLineThenDestroy(TestWorld, n"Palisade", 20, 5, 0, 25);
	T.AssertEquals(25, After.Wood, "20 palisade pieces cancelled before any work give back the 25 Wood paid, not 20 x 5 = 100");
	T.AssertEquals(0, After.Stone, "no Stone for a palisade");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

void Test_WallRefundStoneWallLineGivesBackThePaidTotal(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	AHOLGameState State = WRState(TestWorld);
	// StoneWall = 10 Stone the tile: 20 pieces pay ceil(10 x 25 x 20 / 100) = 50 Stone (the 200 of the old refund is the whole tile price x 20).
	const FHOLResources After = WRLineThenDestroy(TestWorld, n"StoneWall", 20, 0, 10, 25);
	T.AssertEquals(50, After.Stone, "20 stone wall pieces give back the 50 Stone paid, not 200");
	T.AssertEquals(0, After.Wood, "no Wood for a stone wall");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

void Test_WallRefundDiagonalLineGivesBackThePaidTotal(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	AHOLGameState State = WRState(TestWorld);
	// D917: a diagonal line of 7 pieces pays the same rule (ceil on the running total): ceil(5 x 25 x 7 / 100) = 9 Wood (a piece alone would pay 2, 7 x 5 = 35 is the old refund).
	const FHOLResources After = WRLineThenDestroy(TestWorld, n"Palisade", 7, 5, 0, 25);
	T.AssertEquals(9, After.Wood, "7 pieces of a diagonal line give back the 9 Wood paid, not 35");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

void Test_WallRefundDestroyedSiteGivesBackTheUnbuiltShareOfThePaidPrice(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	AHOLGameState State = WRState(TestWorld);
	AHOLBuilding Site = HOLTestWorld::SpawnBuilding(TestWorld, n"Palisade", 0, FVector(2000.0, 2000.0, 0.0), EHOLConstructionState::UnderConstruction);
	T.AssertTrue(Site != nullptr, "the palisade site is spawned");
	FHOLResources Paid;
	Paid.Wood = 2;
	HOLTestWorld::SetBuildingPaidCost(Site, Paid);
	const int64 Total = HOLTestWorld::GetBuildingTotalWork(Site);
	T.AssertTrue(Total > 1, "the site has work to do");
	HOLTestWorld::SetBuildingConstructionWork(Site, Total / 2);
	HOLTestWorld::DestroyBuildingWithRefund(Site);
	const FHOLResources After = HOLTestWorld::GetSlotResources(TestWorld, 0);
	// The share not built of what was PAID: 2 Wood paid, half built = 1 (the type's price, 5 Wood, would give 2).
	T.AssertEquals(1, After.Wood, "a half-built site gives back the unbuilt half of the 2 Wood paid, not of the 5 Wood of the type");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

void Test_WallRefundOtherBuildingsKeepTheFullPrice(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	AHOLGameState State = WRState(TestWorld);
	AHOLBuilding House = HOLTestWorld::SpawnBuilding(TestWorld, n"House", 0, FVector(2000.0, 2000.0, 0.0), EHOLConstructionState::Foundation);
	T.AssertTrue(House != nullptr, "the house foundation is spawned");
	const FHOLResources Expected = HOLTestWorld::GetBuildingCancelRefund(House);
	T.AssertTrue(Expected.Wood > 0, "a house costs Wood, a foundation gives it all back");
	HOLTestWorld::DestroyBuildingWithRefund(House);
	const FHOLResources After = HOLTestWorld::GetSlotResources(TestWorld, 0);
	T.AssertEquals(Expected.Wood, After.Wood, "a building that did not pay a line share keeps the refund of the whole price of its type (Wood)");
	T.AssertEquals(Expected.Stone, After.Stone, "same for Stone");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// D1003 (CELEBORN-2210, plan CELEBORN-1818.md): the gate that replaces wall pieces refunds 50 % of the price actually PAID, rounded DOWN on the TOTAL of the retired pieces
// (never per piece). The chain is the real one: UHOLWallLineBridge::RetireWallsUnderGate runs the real GateRetireIndices rule on real standing pieces of the test world,
// then the C++ credit; the effect asserted is the owner's stock read back. The gate sits at (2000, 2000) = sub-cells 20..23 of its row (pitch 100, gate = 4 sub-cells aligned on 4).

// Spawns Count finished own palisade pieces, one per sub-cell from FirstRank (x = 2000 + 100 x Rank), each holding its D915 share of the line (WRShare) as paid price when bPaid.
void WRPieces(UHOLTestWorldHandle TestWorld, int FirstRank, int Count, bool bPaid)
{
	for (int Rank = FirstRank; Rank < FirstRank + Count; Rank++)
	{
		AHOLBuilding Piece = HOLTestWorld::SpawnBuilding(TestWorld, n"Palisade", 0, FVector(2000.0 + Rank * 100.0, 2000.0, 0.0), EHOLConstructionState::Finished);
		if (bPaid)
		{
			FHOLResources Paid;
			Paid.Wood = WRShare(5, 25, Rank);
			HOLTestWorld::SetBuildingPaidCost(Piece, Paid);
		}
	}
}

// 4 palisade pieces paid 2 + 1 + 1 + 1 = 5 Wood: the gate gives back floor(5 x 50 / 100) = 2 Wood (the D921 rule, per piece on the table price rounded up, gave 4 x 2 = 8: more than paid).
void Test_GateRefundsHalfOfThePaidTotalRoundedDown(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	AHOLGameState State = WRState(TestWorld);
	WRPieces(TestWorld, 0, 4, true);
	AHOLBuilding GateSite = HOLTestWorld::SpawnBuilding(TestWorld, n"PalisadeGate", 0, FVector(2000.0, 2000.0, 0.0), EHOLConstructionState::UnderConstruction);
	T.AssertTrue(GateSite != nullptr, "the gate site is spawned");
	T.AssertEquals(4, HOLTestWorld::CountBuildings(TestWorld, n"Palisade", 0), "seat 0 holds the 4 paid pieces before the gate starts");
	const int Retired = UHOLWallLineBridge::RetireWallsUnderGate(GateSite);
	T.AssertEquals(4, Retired, "the gate retires its 4 sub-cell pieces (the placement is right)");
	const FHOLResources After = HOLTestWorld::GetSlotResources(TestWorld, 0);
	T.AssertEquals(2, After.Wood, "50 % of the 5 Wood paid, rounded down: 2 Wood back (not 8)");
	T.AssertEquals(0, After.Food, "no Food credited");
	T.AssertEquals(0, After.Stone, "no Stone credited");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// 3 pieces of ranks 1..3 paid 1 + 1 + 1 = 3 Wood: floor(3 x 50 / 100) = 1 on the total (per piece rounded down would give 0, rounded up 3, the D921 rule 6).
void Test_GateRefundRoundsOnTheTotalNotPerPiece(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	AHOLGameState State = WRState(TestWorld);
	WRPieces(TestWorld, 1, 3, true);
	AHOLBuilding GateSite = HOLTestWorld::SpawnBuilding(TestWorld, n"PalisadeGate", 0, FVector(2000.0, 2000.0, 0.0), EHOLConstructionState::UnderConstruction);
	T.AssertTrue(GateSite != nullptr, "the gate site is spawned");
	const int Retired = UHOLWallLineBridge::RetireWallsUnderGate(GateSite);
	T.AssertEquals(3, Retired, "the gate retires the 3 pieces under it");
	const FHOLResources After = HOLTestWorld::GetSlotResources(TestWorld, 0);
	T.AssertEquals(1, After.Wood, "50 % of the 3 Wood paid in all, rounded down on the total: 1 Wood back");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// A piece with no recorded paid price (not born of a line at a share) falls back to the table price: floor(5 x 50 / 100) = 2. Green before and after (guard of the fallback).
void Test_GateRefundUnpaidPieceUsesTheTablePrice(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	AHOLGameState State = WRState(TestWorld);
	WRPieces(TestWorld, 0, 1, false);
	AHOLBuilding GateSite = HOLTestWorld::SpawnBuilding(TestWorld, n"PalisadeGate", 0, FVector(2000.0, 2000.0, 0.0), EHOLConstructionState::UnderConstruction);
	T.AssertTrue(GateSite != nullptr, "the gate site is spawned");
	const int Retired = UHOLWallLineBridge::RetireWallsUnderGate(GateSite);
	T.AssertEquals(1, Retired, "the gate retires the piece under it");
	const FHOLResources After = HOLTestWorld::GetSlotResources(TestWorld, 0);
	T.AssertEquals(2, After.Wood, "no paid price recorded: 50 % of the table price (5 Wood) rounded down = 2");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// A palisade of another seat and a piece still in foundation are not retired: seat 0 gets nothing. Green before and after (regression guard).
void Test_GateRefundOtherSeatAndUnfinishedPiecesGiveNothing(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	AHOLGameState State = WRState(TestWorld);
	AHOLBuilding OtherSeat = HOLTestWorld::SpawnBuilding(TestWorld, n"Palisade", 1, FVector(2000.0, 2000.0, 0.0), EHOLConstructionState::Finished);
	AHOLBuilding Unfinished = HOLTestWorld::SpawnBuilding(TestWorld, n"Palisade", 0, FVector(2100.0, 2000.0, 0.0), EHOLConstructionState::Foundation);
	FHOLResources Paid;
	Paid.Wood = 2;
	HOLTestWorld::SetBuildingPaidCost(OtherSeat, Paid);
	HOLTestWorld::SetBuildingPaidCost(Unfinished, Paid);
	AHOLBuilding GateSite = HOLTestWorld::SpawnBuilding(TestWorld, n"PalisadeGate", 0, FVector(2000.0, 2000.0, 0.0), EHOLConstructionState::UnderConstruction);
	T.AssertTrue(OtherSeat != nullptr && Unfinished != nullptr && GateSite != nullptr, "the three buildings are spawned");
	const int Retired = UHOLWallLineBridge::RetireWallsUnderGate(GateSite);
	T.AssertEquals(0, Retired, "nothing of seat 0 is finished under the gate");
	const FHOLResources After = HOLTestWorld::GetSlotResources(TestWorld, 0);
	T.AssertEquals(0, After.Wood, "seat 0's stock does not change");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// The gate's default share is 50 % of the paid price (D1003; it was 25 % of the table price per piece, D921). RED before the fix (25).
void Test_GateRefundPercentDefaultIs50(FUnitTest& T)
{
	T.AssertEquals(50, HOLWallLine::GateRefundPercent(), "hol.Wall.GateRefundPercent defaults to 50 (the share of the PAID price)");
}
