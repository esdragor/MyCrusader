// D932 (ELROND-1128c): a gate placed on a wall does not destroy the wall; at the FIRST WORK of the gate site the finished wall pieces of its seat under it
// disappear (UHOLWallLineBridge::RetireWallsUnderGate = the real GateRetireIndices rule on the real standing buildings of the world, then HOLRpcBridge::RetireBuildingForGate).
// The effect asserted is the count of buildings left in the world, not a rule value. The "no rubble" part is C++ (UHOLConstructionSubsystem::DestroyBuilding(.., false)), seen in play.

// A finished palisade of seat 0 under a gate site: retired. A finished palisade of seat 1, an unfinished palisade of seat 0 (same cell) and a finished palisade far away stay.
void Test_GateConstructionStartRetiresThePalisadeBelow(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	const FVector Spot = FVector(2000.0, 2000.0, 0.0);
	AHOLBuilding OwnPiece = HOLTestWorld::SpawnBuilding(TestWorld, n"Palisade", 0, Spot, EHOLConstructionState::Finished);
	AHOLBuilding OtherSeatPiece = HOLTestWorld::SpawnBuilding(TestWorld, n"Palisade", 1, Spot, EHOLConstructionState::Finished);
	AHOLBuilding UnfinishedPiece = HOLTestWorld::SpawnBuilding(TestWorld, n"Palisade", 0, Spot, EHOLConstructionState::Foundation);
	AHOLBuilding FarPiece = HOLTestWorld::SpawnBuilding(TestWorld, n"Palisade", 0, FVector(9000.0, 9000.0, 0.0), EHOLConstructionState::Finished);
	AHOLBuilding GateSite = HOLTestWorld::SpawnBuilding(TestWorld, n"PalisadeGate", 0, Spot, EHOLConstructionState::UnderConstruction);
	T.AssertTrue(OwnPiece != nullptr && OtherSeatPiece != nullptr && UnfinishedPiece != nullptr && FarPiece != nullptr && GateSite != nullptr, "the five buildings are spawned");
	const int Before = HOLTestWorld::CountBuildings(TestWorld, n"Palisade", 0);
	T.AssertEquals(3, Before, "seat 0 holds 3 palisade pieces before the gate starts");
	const int Retired = UHOLWallLineBridge::RetireWallsUnderGate(GateSite);
	const int AfterOwn = HOLTestWorld::CountBuildings(TestWorld, n"Palisade", 0);
	const int AfterOther = HOLTestWorld::CountBuildings(TestWorld, n"Palisade", 1);
	const int Gates = HOLTestWorld::CountBuildings(TestWorld, n"PalisadeGate", 0);
	T.AssertEquals(1, Retired, "exactly the finished own piece under the gate is retired");
	T.AssertEquals(2, AfterOwn, "seat 0 loses that one piece (the unfinished one and the far one stay)");
	T.AssertEquals(1, AfterOther, "the palisade of the other seat stays");
	T.AssertEquals(1, Gates, "the gate site itself stays");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// D1003 (replaces D921 / Q-porte-remplacement-remboursement = B, 25 % per piece rounded up) on the REAL chain: the owner of the finished palisade piece a gate site retires is credited
// hol.Wall.GateRefundPercent % (default 50, rounded DOWN once on the total) of the price that piece PAID (a piece spawned by the test has no recorded paid price: the table price, Palisade = 5 Wood):
// the effect asserted is the owner's stock read back from the test world, the expected value is what the rule computes (GateRefundOf, 1 piece x 5 Wood x 50 % -> 2), never copied from the retire count.
void Test_GateConstructionStartCreditsTheRetiredPalisadeToItsOwner(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	AHOLGameState State = HOLTestWorld::SpawnGameState(TestWorld, 1, 0);
	AHOLPlayerState Owner = HOLTestWorld::SpawnPlayerState(TestWorld, 0, 0, "Alice");
	T.AssertTrue(State != nullptr && Owner != nullptr, "the game state and the owner's player state exist");
	const FVector Spot = FVector(2000.0, 2000.0, 0.0);
	AHOLBuilding OwnPiece = HOLTestWorld::SpawnBuilding(TestWorld, n"Palisade", 0, Spot, EHOLConstructionState::Finished);
	AHOLBuilding GateSite = HOLTestWorld::SpawnBuilding(TestWorld, n"PalisadeGate", 0, Spot, EHOLConstructionState::UnderConstruction);
	T.AssertTrue(OwnPiece != nullptr && GateSite != nullptr, "the finished piece and the gate site are spawned");
	FHOLResources Nothing;
	T.AssertTrue(HOLTestWorld::SetSlotResources(TestWorld, 0, Nothing), "the owner's stock is emptied");
	const FHOLResources Before = HOLTestWorld::GetSlotResources(TestWorld, 0);
	const int Retired = UHOLWallLineBridge::RetireWallsUnderGate(GateSite);
	const FHOLResources After = HOLTestWorld::GetSlotResources(TestWorld, 0);
	const int Percent = HOLWallLine::GateRetireRefundPercent(n"PalisadeGate");
	// D1003: the piece has no recorded paid price (spawned by the test), so the table price (5 Wood) is what it paid: 50 % rounded down = 2.
	const int ExpectedWood = HOLWallLine::GateRefundOf(5 * Retired, Percent);
	T.AssertEquals(1, Retired, "the finished own piece under the gate is retired");
	T.AssertTrue(ExpectedWood > 0, "the setting refunds something at its default");
	T.AssertEquals(Before.Wood + ExpectedWood, After.Wood, "the owner is credited the share of the retired piece's price in Wood");
	T.AssertEquals(Before.Food, After.Food, "no Food is credited (the palisade costs none)");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}