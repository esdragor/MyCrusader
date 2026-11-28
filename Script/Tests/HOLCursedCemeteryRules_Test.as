// Legions L11 Cursed Cemetery (HOLCursedCemeteryRules.as): enemies dying in the zone rise as temporary Skeletons, capped.
// Fixture numbers; the game's values (radius, cap, lifetime) are still to be proposed.

// The zone is a disc around each standing Cemetery: inside and on the edge count, outside does not; several Cemeteries add zones.
void Test_CemeteryZoneIsADiscAroundEachCemetery(FUnitTest& T)
{
	TArray<FVector2D> Cemeteries;
	Cemeteries.Add(FVector2D(0.0, 0.0));
	const bool bInside = HOLCursedCemetery::InZone(Cemeteries, FVector2D(1000.0, 1000.0), 2000.0);
	T.AssertTrue(bInside, "a death 1.4 km from the Cemetery is inside a 2 km zone");
	const bool bEdge = HOLCursedCemetery::InZone(Cemeteries, FVector2D(2000.0, 0.0), 2000.0);
	T.AssertTrue(bEdge, "exactly on the radius counts as inside");
	const bool bOutside = HOLCursedCemetery::InZone(Cemeteries, FVector2D(2001.0, 0.0), 2000.0);
	T.AssertFalse(bOutside, "just beyond the radius is outside");
	Cemeteries.Add(FVector2D(5000.0, 0.0));
	const bool bSecond = HOLCursedCemetery::InZone(Cemeteries, FVector2D(5500.0, 0.0), 2000.0);
	T.AssertTrue(bSecond, "a second Cemetery adds its own zone");
	TArray<FVector2D> None;
	const bool bNone = HOLCursedCemetery::InZone(None, FVector2D(0.0, 0.0), 2000.0);
	T.AssertFalse(bNone, "no Cemetery standing: no zone");
}

// Only an enemy of the owner rises; an ally dying in the zone does not, and a death outside the zone does not.
void Test_CemeteryRaisesOnlyEnemiesInTheZone(FUnitTest& T)
{
	TArray<FVector2D> Cemeteries;
	Cemeteries.Add(FVector2D(0.0, 0.0));
	const bool bEnemy = HOLCursedCemetery::RisesAsSkeleton(Cemeteries, FVector2D(500.0, 0.0), 2000.0, true, 0, 5);
	T.AssertTrue(bEnemy, "an enemy dying in the zone rises");
	const bool bAlly = HOLCursedCemetery::RisesAsSkeleton(Cemeteries, FVector2D(500.0, 0.0), 2000.0, false, 0, 5);
	T.AssertFalse(bAlly, "an ally or own unit dying in the zone does not rise");
	const bool bFar = HOLCursedCemetery::RisesAsSkeleton(Cemeteries, FVector2D(9000.0, 0.0), 2000.0, true, 0, 5);
	T.AssertFalse(bFar, "an enemy dying outside the zone does not rise");
}

// The cap: a series of 8 enemy deaths in the zone with a cap of 5 raises exactly 5 (the count is computed by the rule, death by death);
// once a risen Skeleton expires (live 4) the next death raises again.
void Test_CemeteryCapsTheLiveRisenSkeletons(FUnitTest& T)
{
	TArray<FVector2D> Cemeteries;
	Cemeteries.Add(FVector2D(0.0, 0.0));
	int Live = 0;
	for (int Death = 0; Death < 8; Death++)
	{
		if (HOLCursedCemetery::RisesAsSkeleton(Cemeteries, FVector2D(100.0 * Death, 0.0), 2000.0, true, Live, 5))
		{
			Live++;
		}
	}
	T.AssertEquals(5, Live, "8 enemy deaths with a cap of 5 leave 5 risen Skeletons");
	const bool bExpired = HOLCursedCemetery::RisesAsSkeleton(Cemeteries, FVector2D(0.0, 0.0), 2000.0, true, 4, 5);
	T.AssertTrue(bExpired, "one below the cap, the next death raises");
	const bool bZeroCap = HOLCursedCemetery::RisesAsSkeleton(Cemeteries, FVector2D(0.0, 0.0), 2000.0, true, 0, 0);
	T.AssertFalse(bZeroCap, "a cap of 0 never raises");
}
