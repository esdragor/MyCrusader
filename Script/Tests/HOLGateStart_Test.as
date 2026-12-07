// D932 (ELROND-1128c): a gate placed on a wall does not destroy the wall; at the FIRST WORK of the gate site the finished wall pieces of its seat under it
// disappear (UHOLWallLineBridge::RetireWallsUnderGate = the real GateRetireIndices rule on the real standing buildings of the world, then HOLRpcBridge::RetireBuildingForGate).
// The effect asserted is the count of buildings left in the world, not a rule value. The "no rubble" part is C++ (UHOLConstructionSubsystem::DestroyBuilding(.., false)): ELROND-1308 asserts it too
// (Test_GateConstructionStartLeavesNoRubble, the AHOLRubble actors of the test world are counted through the world context, a normal destroy being the positive control), no longer "seen in play" only.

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

namespace GateStartTest
{
	// The AHOLRubble actors of the test world (AHOLRubble is not exposed to the script: they are told by their class name).
	int CountRubble(UHOLTestWorldHandle TestWorld)
	{
		FAngelscriptGameThreadScopeWorldContext Scope(HOLTestWorld::GetWorldObject(TestWorld));
		TArray<AActor> All;
		GetAllActorsOfClass(All);
		int Rubble = 0;
		for (AActor Actor : All)
		{
			if (Actor != nullptr && Actor.GetClass().GetName().ToString().Contains("Rubble"))
				Rubble++;
		}
		return Rubble;
	}
}

// ELROND-1308 (prio:148 (a)): the wall pieces a gate retires leave NO rubble where the gate rises (D932, DestroyBuilding(.., false)). Effect asserted = the AHOLRubble actors left in the world.
// Positive control first: a finished palisade of seat 0 destroyed the normal way (UHOLConstructionSubsystem::DestroyBuilding, rubble left) shows ONE rubble, so the counter can see one; then the gate
// retires the piece under it and the count must stay at that one (a retire that left rubble would give two).
void Test_GateConstructionStartLeavesNoRubble(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	const FVector Spot = FVector(2000.0, 2000.0, 0.0);
	AHOLBuilding Control = HOLTestWorld::SpawnBuilding(TestWorld, n"Palisade", 0, FVector(9000.0, 9000.0, 0.0), EHOLConstructionState::Finished);
	AHOLBuilding UnderGate = HOLTestWorld::SpawnBuilding(TestWorld, n"Palisade", 0, Spot, EHOLConstructionState::Finished);
	AHOLBuilding GateSite = HOLTestWorld::SpawnBuilding(TestWorld, n"PalisadeGate", 0, Spot, EHOLConstructionState::UnderConstruction);
	T.AssertTrue(Control != nullptr && UnderGate != nullptr && GateSite != nullptr, "the control piece, the piece under the gate and the gate site are spawned");
	T.AssertEquals(0, GateStartTest::CountRubble(TestWorld), "no rubble yet");
	HOLTestWorld::DestroyBuildingWithRefund(Control);
	T.AssertEquals(1, GateStartTest::CountRubble(TestWorld), "positive control: a normal destroy of a finished palisade leaves one rubble");
	const int Retired = UHOLWallLineBridge::RetireWallsUnderGate(GateSite);
	T.AssertEquals(1, Retired, "the finished piece under the gate is retired");
	T.AssertEquals(0, HOLTestWorld::CountBuildings(TestWorld, n"Palisade", 0), "both pieces are gone from the world (the control destroyed, the one under the gate retired)");
	T.AssertEquals(1, GateStartTest::CountRubble(TestWorld), "the retire left no rubble: still the control's one");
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