// ARWEN-1044 (prio:65, D974 edge_walk_4): the rally point and the hero's banner are brought back into the playable area (AHOLMapBounds::GetPlayableArea),
// as a walk by the player is (UHOLCommandSubsystem::IssueMoveOrder). The expected values come from the game's own playable area
// (HOLTestWorld::GetMapPlayableArea), never from a number typed here. The test world has no AHOLMapBounds: HOLTestWorld::SpawnMapBounds poses one.
//   rally: the AI's rally order -> command queue -> UHOLProductionSubsystem::ApplyOrders (one step) -> AHOLBuilding::SetRallyPoint.
//   banner: HOLHero::PlantHeroBanner -> UHOLHeroSubsystem::PlantBanner; the sheet's public banner place is what every machine reads.

namespace MapBoundsClampTest
{
	// The map: 40 km a side centred on the origin (the actor's default), so the playable area is +-19300 (PlayInset 700).
	bool PoseBounds(UHOLTestWorldHandle TestWorld, FVector&out OutMin, FVector&out OutMax)
	{
		if (!HOLTestWorld::SpawnMapBounds(TestWorld, FVector(-20000.0, -20000.0, 0.0), FVector(20000.0, 20000.0, 0.0)))
			return false;
		return HOLTestWorld::GetMapPlayableArea(TestWorld, OutMin, OutMax);
	}
}

// A rally point asked 9000 cm past the bounds is stored inside the playable area; one asked inside is stored as given.
void Test_MapBoundsRallyPointIsBroughtBack(FUnitTest& T)
{
	AHOLBuilding Centre;
	AHOLBuilding EnemyCentre;
	UHOLTestWorldHandle TestWorld = AIBuildTest::MakeWorld(Centre, EnemyCentre);
	T.AssertTrue(TestWorld != nullptr, "test world ready");
	if (TestWorld == nullptr)
		return;
	FVector Min;
	FVector Max;
	T.AssertTrue(MapBoundsClampTest::PoseBounds(TestWorld, Min, Max), "the map's bounds are in the test world");

	// Inside the playable area: kept as asked.
	T.AssertTrue(HOLTestWorld::IssueAISetRallyOrder(TestWorld, 1, FVector::ZeroVector, FVector(3000.0, 1000.0, 0.0)), "a rally inside: the order enters the queue");
	HOLTestWorld::AdvanceSteps(TestWorld, 1);
	T.AssertTrue(AIBuildTest::Dist2D(HOLTestWorld::GetBuildingRallyPoint(Centre), FVector(3000.0, 1000.0, 0.0)) < 1.0, "inside the area: where it was asked");

	// 9000 cm past the bounds on X (the bounds' edge is 20000, the asked point 29000), Y inside.
	FVector Asked(Max.X + 700.0 + 9000.0, 1000.0, 0.0);
	T.AssertTrue(HOLTestWorld::IssueAISetRallyOrder(TestWorld, 1, FVector::ZeroVector, Asked), "a rally far past the bounds: the order enters the queue");
	HOLTestWorld::AdvanceSteps(TestWorld, 1);
	FVector Stored = HOLTestWorld::GetBuildingRallyPoint(Centre);
	T.AssertTrue(HOLTestWorld::HasBuildingRallyPoint(Centre), "the rally point is set");
	T.AssertTrue(Stored.X <= Max.X + 1.0, "the stored point is inside the playable area on X (it was 9000 cm past the bounds)");
	T.AssertTrue(Stored.X >= Max.X - 1.0, "it is brought back to the edge, not elsewhere");
	T.AssertTrue(Math::Abs(Stored.Y - 1000.0) < 1.0, "Y, inside, is kept");

	// And past the far corner on both axes.
	FVector AskedCorner(Min.X - 9000.0, Min.Y - 9000.0, 0.0);
	T.AssertTrue(HOLTestWorld::IssueAISetRallyOrder(TestWorld, 1, FVector::ZeroVector, AskedCorner), "a rally past the corner: the order enters the queue");
	HOLTestWorld::AdvanceSteps(TestWorld, 1);
	FVector StoredCorner = HOLTestWorld::GetBuildingRallyPoint(Centre);
	T.AssertTrue(Math::Abs(StoredCorner.X - Min.X) < 1.0 && Math::Abs(StoredCorner.Y - Min.Y) < 1.0, "past the corner: brought back to the corner of the playable area");
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// A banner asked within the hero's reach (1600 cm) but past the playable area is planted at the area's edge (the default: bounded as a walk is).
void Test_MapBoundsBannerIsBroughtBack(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "the test world");
	if (TestWorld == nullptr)
		return;
	{
		FAngelscriptGameThreadScopeWorldContext Scope(HOLTestWorld::GetWorldObject(TestWorld));
		FVector Min;
		FVector Max;
		T.AssertTrue(MapBoundsClampTest::PoseBounds(TestWorld, Min, Max), "the map's bounds are in the test world");
		AHOLGameState State = HOLTestWorld::SpawnGameState(TestWorld, 0, 0);
		// The hero stands 300 cm inside the playable area's edge on X.
		const int HeroUnit = HOLTestWorld::SpawnTestHero(TestWorld, 0, FVector(Max.X - 300.0, 0.0, 0.0));
		T.AssertTrue(State != nullptr && HeroUnit > 0, "the game state and the living hero");
		if (State != nullptr && HeroUnit > 0)
		{
			T.AssertTrue(HOLTestWorld::SetHeroXP(TestWorld, 0, HOLHero::GetLevelXP(4)), "the hero reaches level 4");
			HOLTestWorld::AdvanceStepsWithEnd(TestWorld, 1);
			// 1000 cm from the hero (in reach), 700 cm past the playable area's edge.
			T.AssertTrue(HOLHero::PlantHeroBanner(0, FVector(Max.X + 700.0, 0.0, 0.0)), "the banner is planted: in reach of the hero");
			FIntPoint Planted = HOLHero::GetHeroBannerLocation(0);
			T.AssertTrue(Planted.X <= Max.X + 1.0, "the banner stands inside the playable area on X (it was asked 700 cm past it)");
			T.AssertTrue(Planted.X >= Max.X - 1.0, "it is brought back to the edge, not elsewhere");
			T.AssertEquals(0, Planted.Y, "Y, inside, is kept");
		}
	}
	HOLTestWorld::DestroyTestWorld(TestWorld);
}
