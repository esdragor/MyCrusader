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
