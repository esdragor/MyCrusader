// CELEBORN-2230 (File prio:10, D915, D1003, C4 IssuePlaceLine of CELEBORN-1818 / CELEBORN-1110): the PROOF BY THE REAL PLACEMENT that a wall line refunds only what it PAID.
// PENDING: this file is named *.as.pending on purpose, the plugin does not compile it. It calls HOLCommandScript::IssuePlaceLine, which does not exist yet (C++ lot C4):
//   HOLCommandScriptLibrary.h (after IssuePlace):  static void IssuePlaceLine(UHOLCommandSubsystem* Commands, int32 PlayerIndex, FName TypeName, const FVector& Location, const TArray<int32>& UnitIds, bool bQueue, int32 CostPercent, int32 CostCellIndex);
//   HOLCommandScriptLibrary.cpp: the body of IssuePlace with Command.CostPercent = CostPercent; Command.CostCellIndex = CostCellIndex; IssuePlace then calls IssuePlaceLine(..., FHOLPlaceCostScope::Percent, FHOLPlaceCostScope::CellIndex) (one source).
// Why C++: UHOLConstructionSubsystem::Place keeps the paid price (SetPaidCost, HOLConstructionSubsystem.cpp:615-618) only when Order.CostPercent != 100, and the script reaches Place
// only through IssuePlace, which reads CostPercent from the C++ static FHOLPlaceCostScope (100 outside AHOLPlayerController::DoPlaceBuilding); OrderPlaceBuilding needs a controller-owned RPC actor.
// To activate once the lot is built: rename to HOLWallPlacePaid_Test.as, run quick_check -Parts tests.
// RED to SEE (the fix is already in main: 19f6ed84, 46c7a1e8, so no natural red): comment out `Foundation->SetPaidCost(Cost);` (HOLConstructionSubsystem.cpp:617), the cancel then gives back
// the table price of 4 pieces (4 x 5 = 20) instead of the 5 paid, N-1/N; or falsify the expected 2 of the gate test with 8 (D921).
// Unverified hypotheses at the first run: the command subsystem is the world's (GetWorldSubsystem), InitConstructionSubsystem makes Place work, (2000, 2000) is a valid spot,
// the pieces of the line are the only buildings of the world (GetBuildingsByActors), and AdvanceSteps runs the construction subsystem's queue.

// What a piece of rank Rank pays on a line at Percent of PricePerTile: ceil(Price x Percent x (Rank + 1) / 100) - ceil(Price x Percent x Rank / 100) (D915, the C++ rule at HOLConstructionSubsystem.cpp:529-535).
int WPShare(int PricePerTile, int Percent, int Rank)
{
	return Math::IntegerDivisionTrunc(PricePerTile * Percent * (Rank + 1) + 99, 100) - Math::IntegerDivisionTrunc(PricePerTile * Percent * Rank + 99, 100);
}

// Real chain: IssuePlaceLine (25 percent, rank 0..3) -> AdvanceSteps (Place pays each share and stores it, SetPaidCost) -> IssueConstructionCancel -> AdvanceSteps (Cancel refunds the PAID).
// HeroesOfLiberty.WallPlacePaid.PlacedPalisadeLineCancelledGivesBackThePaid
void Test_PlacedPalisadeLineCancelledGivesBackThePaid(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	AHOLGameState State = HOLTestWorld::SpawnGameState(TestWorld, 1, 0);
	HOLTestWorld::SpawnPlayerState(TestWorld, 0, 0, "Alice");
	HOLTestWorld::InitConstructionSubsystem(TestWorld);
	FHOLResources Start;
	Start.Wood = 100;
	T.AssertTrue(HOLTestWorld::SetSlotResources(TestWorld, 0, Start), "the owner holds 100 Wood");
	UHOLCommandSubsystem Commands = Cast<UHOLCommandSubsystem>(HOLTestWorld::GetWorldSubsystem(TestWorld, UHOLCommandSubsystem::StaticClass()));
	T.AssertTrue(Commands != nullptr, "the world's command subsystem");
	TArray<int> NoBuilders;
	int Expected = 0;
	for (int Rank = 0; Rank < 4; Rank++)
	{
		Expected += WPShare(5, 25, Rank);
		HOLCommandScript::IssuePlaceLine(Commands, 0, n"Palisade", FVector(2000.0 + Rank * 100.0, 2000.0, 0.0), NoBuilders, false, 25, Rank);
	}
	HOLTestWorld::AdvanceSteps(TestWorld, 2);
	T.AssertEquals(4, HOLTestWorld::CountBuildings(TestWorld, n"Palisade", 0), "the 4 pieces are placed");
	const int Paid = 100 - HOLTestWorld::GetSlotResources(TestWorld, 0).Wood;
	T.AssertEquals(Expected, Paid, "the line paid ceil(5 x 25 x 4 / 100) = 5 Wood in all (2 + 1 + 1 + 1), not 4 x 5 = 20");
	TArray<AHOLBuilding> Pieces = HOLTestWorld::GetBuildingsByActors(TestWorld);
	for (int Index = 0; Index < Pieces.Num(); Index++)
		HOLCommandScript::IssueConstructionCancel(Commands, 0, Pieces[Index]);
	HOLTestWorld::AdvanceSteps(TestWorld, 2);
	T.AssertEquals(0, HOLTestWorld::CountBuildings(TestWorld, n"Palisade", 0), "the cancelled foundations are gone");
	T.AssertEquals(100, HOLTestWorld::GetSlotResources(TestWorld, 0).Wood, "the cancel gives back what was PAID (5 Wood), not the table price of 4 pieces (20)");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// Gate on the placed line: the 4 pieces finished, a gate site on the first one retires it and credits GateRefundPercent (50) of the PAID TOTAL of the retired pieces, rounded down once.
// HeroesOfLiberty.WallPlacePaid.GateOnAPlacedLineCreditsHalfThePaid
void Test_GateOnAPlacedLineCreditsHalfThePaid(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	AHOLGameState State = HOLTestWorld::SpawnGameState(TestWorld, 1, 0);
	HOLTestWorld::SpawnPlayerState(TestWorld, 0, 0, "Alice");
	HOLTestWorld::InitConstructionSubsystem(TestWorld);
	FHOLResources Start;
	Start.Wood = 100;
	HOLTestWorld::SetSlotResources(TestWorld, 0, Start);
	UHOLCommandSubsystem Commands = Cast<UHOLCommandSubsystem>(HOLTestWorld::GetWorldSubsystem(TestWorld, UHOLCommandSubsystem::StaticClass()));
	TArray<int> NoBuilders;
	for (int Rank = 0; Rank < 4; Rank++)
		HOLCommandScript::IssuePlaceLine(Commands, 0, n"Palisade", FVector(2000.0 + Rank * 100.0, 2000.0, 0.0), NoBuilders, false, 25, Rank);
	HOLTestWorld::AdvanceSteps(TestWorld, 2);
	const int StockAfterPlacing = HOLTestWorld::GetSlotResources(TestWorld, 0).Wood; // 100 - 5 paid = 95
	TArray<AHOLBuilding> Pieces = HOLTestWorld::GetBuildingsByActors(TestWorld);
	for (int Index = 0; Index < Pieces.Num(); Index++)
		HOLTestWorld::SetBuildingConstructionState(Pieces[Index], EHOLConstructionState::Finished);
	AHOLBuilding GateSite = HOLTestWorld::SpawnBuilding(TestWorld, n"PalisadeGate", 0, FVector(2000.0, 2000.0, 0.0), EHOLConstructionState::UnderConstruction);
	const int Retired = UHOLWallLineBridge::RetireWallsUnderGate(GateSite);
	T.AssertTrue(Retired >= 1, "the gate retires at least the piece under it");
	// Hypothesis to check at the first run: the retired pieces are the first Retired ranks (the gate sits on the start of the line). Each paid its own share (rank 0: 2 Wood, then 1, 1, 1);
	// the credit is 50 percent of the TOTAL paid by the retired pieces, rounded down once (D1003): Retired = 1 -> floor(2 x 50 / 100) = 1, whereas 50 percent of the table price (5) would give 2.
	int PaidByRetired = 0;
	for (int Rank = 0; Rank < Retired; Rank++)
		PaidByRetired += WPShare(5, 25, Rank);
	const int Credit = HOLTestWorld::GetSlotResources(TestWorld, 0).Wood - StockAfterPlacing;
	T.AssertEquals(Math::IntegerDivisionTrunc(PaidByRetired * 50, 100), Credit, "the gate credits 50 percent of what the retired pieces PAID (rounded down on the total), not 50 percent of the table price");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}
