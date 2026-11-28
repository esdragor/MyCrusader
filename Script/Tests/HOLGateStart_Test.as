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
