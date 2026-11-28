// The Legions' game corpses (HOLCorpseRules.as). The numbers are fixture values (lifetime 75 s, cap 3), the game's values
// (LQ-13) are checked through the Default* functions only.

// A corpse is stored with its owner, and counts only for that owner.
void Test_CorpseAddCountsPerOwner(FUnitTest& T)
{
	FHOLCorpseStore Store = HOLCorpseRules::MakeStore(75.0f, 3);
	const int EvictedA = HOLCorpseRules::Add(Store, 0, n"Spearman", FVector(0, 0, 0), 1.0f);
	const int EvictedB = HOLCorpseRules::Add(Store, 1, n"Spearman", FVector(100, 0, 0), 2.0f);
	const int EvictedC = HOLCorpseRules::Add(Store, 0, n"Peasant", FVector(200, 0, 0), 3.0f);
	T.AssertEquals(0, EvictedA + EvictedB + EvictedC, "nothing evicted below the cap");
	T.AssertEquals(2, HOLCorpseRules::CountOf(Store, 0), "owner 0 has two corpses");
	T.AssertEquals(1, HOLCorpseRules::CountOf(Store, 1), "owner 1 has one corpse");
	T.AssertEquals(0, HOLCorpseRules::CountOf(Store, 2), "owner 2 has none");
}

// A corpse lives exactly its lifetime: still there just before, gone at the end.
void Test_CorpseExpiresAfterLifetime(FUnitTest& T)
{
	FHOLCorpseStore Store = HOLCorpseRules::MakeStore(75.0f, 60);
	HOLCorpseRules::Add(Store, 0, n"Spearman", FVector(0, 0, 0), 10.0f);
	HOLCorpseRules::Add(Store, 0, n"Spearman", FVector(0, 0, 0), 30.0f);
	const int RemovedEarly = HOLCorpseRules::Expire(Store, 84.0f);
	T.AssertEquals(0, RemovedEarly, "at 84 s nothing is over (born 10 + 75 = 85)");
	T.AssertEquals(2, HOLCorpseRules::CountOf(Store, 0), "both still there");
	const int RemovedFirst = HOLCorpseRules::Expire(Store, 85.0f);
	T.AssertEquals(1, RemovedFirst, "the first one ends at 85 s");
	T.AssertEquals(1, HOLCorpseRules::CountOf(Store, 0), "one left");
	const int RemovedSecond = HOLCorpseRules::Expire(Store, 105.0f);
	T.AssertEquals(1, RemovedSecond, "the second one ends at 105 s");
	T.AssertEquals(0, HOLCorpseRules::CountOf(Store, 0), "none left");
}

// At the cap the OLDEST corpse of that owner goes; another owner's corpses are untouched (the cap is per player).
void Test_CorpseCapEvictsOldestOfSameOwner(FUnitTest& T)
{
	FHOLCorpseStore Store = HOLCorpseRules::MakeStore(75.0f, 3);
	HOLCorpseRules::Add(Store, 1, n"Peasant", FVector(0, 0, 0), 0.5f);
	HOLCorpseRules::Add(Store, 0, n"Spearman", FVector(0, 0, 0), 1.0f);
	HOLCorpseRules::Add(Store, 0, n"Spearman", FVector(0, 0, 0), 2.0f);
	HOLCorpseRules::Add(Store, 0, n"Spearman", FVector(0, 0, 0), 3.0f);
	T.AssertEquals(1, int(HOLCorpseRules::OldestBorn(Store, 0)), "the oldest of owner 0 is the first one before the fourth");
	const int Evicted = HOLCorpseRules::Add(Store, 0, n"Spearman", FVector(0, 0, 0), 4.0f);
	T.AssertEquals(1, Evicted, "one corpse evicted at the cap");
	T.AssertEquals(3, HOLCorpseRules::CountOf(Store, 0), "owner 0 stays at the cap of 3");
	T.AssertEquals(2, int(HOLCorpseRules::OldestBorn(Store, 0)), "the one born at 1 s is gone, 2 s is the oldest");
	T.AssertEquals(1, HOLCorpseRules::CountOf(Store, 1), "owner 1 untouched");
}

// Who leaves a corpse: units do; buildings, siege engines and temporary summons do not.
void Test_CorpseLeavesCorpseTable(FUnitTest& T)
{
	T.AssertTrue(HOLCorpseRules::LeavesCorpse(false, false, false), "an ordinary unit leaves one");
	T.AssertFalse(HOLCorpseRules::LeavesCorpse(true, false, false), "a building leaves none");
	T.AssertFalse(HOLCorpseRules::LeavesCorpse(false, true, false), "a siege engine leaves none");
	T.AssertFalse(HOLCorpseRules::LeavesCorpse(false, false, true), "a temporary summon leaves none");
}

// Raising consumes the nearest live corpse within the range, one at a time, whatever its owner.
void Test_CorpseConsumeNearestWithinRange(FUnitTest& T)
{
	FHOLCorpseStore Store = HOLCorpseRules::MakeStore(75.0f, 60);
	HOLCorpseRules::Add(Store, 0, n"Spearman", FVector(0, 0, 0), 1.0f);
	HOLCorpseRules::Add(Store, 1, n"Peasant", FVector(500, 0, 0), 2.0f);
	HOLCorpseRules::Add(Store, 0, n"Peasant", FVector(2000, 0, 0), 3.0f);
	const bool bFirst = HOLCorpseRules::ConsumeNearest(Store, FVector(400, 0, 0), 1200.0f, 10.0f);
	T.AssertTrue(bFirst, "a corpse is raised");
	T.AssertEquals(0, HOLCorpseRules::CountOf(Store, 1), "the nearest one (500) was consumed, whatever its owner");
	T.AssertEquals(2, HOLCorpseRules::CountOf(Store, 0), "the others are still there");
	const bool bSecond = HOLCorpseRules::ConsumeNearest(Store, FVector(400, 0, 0), 1200.0f, 10.0f);
	T.AssertTrue(bSecond, "the second raise takes the one at 0");
	T.AssertEquals(1, HOLCorpseRules::CountOf(Store, 0), "only the far one is left");
	const bool bThird = HOLCorpseRules::ConsumeNearest(Store, FVector(400, 0, 0), 1200.0f, 10.0f);
	T.AssertFalse(bThird, "the corpse at 2000 is 1600 away, out of the 1200 range");
	T.AssertEquals(1, HOLCorpseRules::CountOf(Store, 0), "nothing consumed out of range");
}

// An expired corpse cannot be raised; a tie in distance goes to the oldest.
void Test_CorpseConsumeIgnoresExpiredAndBreaksTiesByAge(FUnitTest& T)
{
	FHOLCorpseStore Store = HOLCorpseRules::MakeStore(75.0f, 60);
	HOLCorpseRules::Add(Store, 0, n"Spearman", FVector(100, 0, 0), 0.0f);
	const bool bExpired = HOLCorpseRules::ConsumeNearest(Store, FVector(0, 0, 0), 1200.0f, 80.0f);
	T.AssertFalse(bExpired, "born at 0 with a 75 s life: over at 80 s");
	T.AssertEquals(1, HOLCorpseRules::CountOf(Store, 0), "the expired corpse is not consumed by a raise");
	FHOLCorpseStore Tied = HOLCorpseRules::MakeStore(75.0f, 60);
	HOLCorpseRules::Add(Tied, 1, n"Spearman", FVector(300, 0, 0), 5.0f);
	HOLCorpseRules::Add(Tied, 0, n"Spearman", FVector(-300, 0, 0), 2.0f);
	const bool bTie = HOLCorpseRules::ConsumeNearest(Tied, FVector(0, 0, 0), 1200.0f, 10.0f);
	T.AssertTrue(bTie, "one of the two is raised");
	T.AssertEquals(1, HOLCorpseRules::CountOf(Tied, 1), "owner 1 (born at 5 s) is kept");
	T.AssertEquals(0, HOLCorpseRules::CountOf(Tied, 0), "the oldest of the tie (born at 2 s) was consumed");
}

// The game's values (LQ-13, LQ-10) are the decided ones.
void Test_CorpseDefaultsAreTheDecidedValues(FUnitTest& T)
{
	FHOLCorpseStore Store = HOLCorpseRules::MakeStore(HOLCorpseRules::DefaultLifetime(), HOLCorpseRules::DefaultCapPerOwner());
	for (int i = 0; i < 61; i++)
		HOLCorpseRules::Add(Store, 0, n"Peasant", FVector(0, 0, 0), float(i) * 0.5f);
	T.AssertEquals(60, HOLCorpseRules::CountOf(Store, 0), "61 deaths leave 60 corpses (cap per player)");
	const int RemovedAt75 = HOLCorpseRules::Expire(Store, 75.0f);
	T.AssertEquals(0, RemovedAt75, "the 0 s corpse was evicted; the oldest left (0.5 s) ends at 75.5 s");
	const int RemovedAt755 = HOLCorpseRules::Expire(Store, 75.5f);
	T.AssertEquals(1, RemovedAt755, "the 0.5 s corpse ends at 75.5 s");
	T.AssertEquals(59, HOLCorpseRules::CountOf(Store, 0), "59 left");
}
