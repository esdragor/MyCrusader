// The Necromancer's raise order (HOLRaiseOrder.as): which logged body a raise takes. The deaths are built like the C++ log's (FHOLUnitDeathRecord), the rule is the real chain
// (HOLCorpseRules store, FindNearest, 12 m, 75 s), the picked sequence is CALCULATED.

FHOLUnitDeathRecord DeathAt(int Sequence, int Owner, float X, float Seconds)
{
	FHOLUnitDeathRecord Death;
	Death.Sequence = Sequence;
	Death.OwnerSlot = Owner;
	Death.TypeName = n"Spearman";
	Death.Location = FVector(X, 0, 0);
	Death.TimeSeconds = Seconds;
	return Death;
}

// The nearest fresh body within 12 m is the one raised, whatever its owner; the far one and the stale one are not.
void Test_RaiseOrderPicksTheNearestFreshBody(FUnitTest& T)
{
	TArray<FHOLUnitDeathRecord> Deaths;
	Deaths.Add(DeathAt(1, 1, 500.0f, 10.0f));
	Deaths.Add(DeathAt(2, 0, 300.0f, 12.0f));
	Deaths.Add(DeathAt(3, 1, 5000.0f, 12.0f));
	const int Picked = HOLRaiseOrder::PickSequence(Deaths, FVector(0, 0, 0), 20.0f);
	T.AssertEquals(2, Picked, "the nearest body (3 m, an enemy's) is raised");
	const FVector Where = HOLRaiseOrder::WhereOf(Deaths, Picked);
	T.AssertEquals(300.0f, Where.X, "the Skeleton rises where the body lay");
}

// Nothing to raise: far bodies, bodies older than 75 s, an empty log.
void Test_RaiseOrderRefusesFarOrStaleBodies(FUnitTest& T)
{
	TArray<FHOLUnitDeathRecord> Deaths;
	Deaths.Add(DeathAt(1, 1, 5000.0f, 10.0f));
	T.AssertEquals(-1, HOLRaiseOrder::PickSequence(Deaths, FVector(0, 0, 0), 20.0f), "13 m and more is out of range");
	Deaths.Add(DeathAt(2, 1, 200.0f, 10.0f));
	T.AssertEquals(-1, HOLRaiseOrder::PickSequence(Deaths, FVector(0, 0, 0), 86.0f), "a body of 76 s is gone");
	TArray<FHOLUnitDeathRecord> None;
	T.AssertEquals(-1, HOLRaiseOrder::PickSequence(None, FVector(0, 0, 0), 20.0f), "an empty log gives nothing");
}

// A taken body leaves the log: the next raise takes the next one.
void Test_RaiseOrderNextRaiseTakesTheNextBody(FUnitTest& T)
{
	TArray<FHOLUnitDeathRecord> Deaths;
	Deaths.Add(DeathAt(1, 1, 400.0f, 10.0f));
	Deaths.Add(DeathAt(2, 1, 800.0f, 11.0f));
	const int First = HOLRaiseOrder::PickSequence(Deaths, FVector(0, 0, 0), 20.0f);
	T.AssertEquals(1, First, "the 4 m body first");
	Deaths.RemoveAt(0);
	T.AssertEquals(2, HOLRaiseOrder::PickSequence(Deaths, FVector(0, 0, 0), 20.0f), "then the 8 m body");
}

// The channel is cancelled by a walk of more than 1 m.
void Test_RaiseOrderChannelBreaksWhenTheNecromancerWalks(FUnitTest& T)
{
	T.AssertFalse(HOLRaiseOrder::MovedAway(FVector(0, 0, 0), FVector(50, 0, 0)), "50 cm is the same place");
	T.AssertTrue(HOLRaiseOrder::MovedAway(FVector(0, 0, 0), FVector(150, 0, 0)), "150 cm is a walk");
}