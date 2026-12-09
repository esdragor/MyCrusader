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

// D1007 (Blood Altar): a body that lay within 30 m of an Altar of its own seat stays raisable 112.5 s (75 s + 50 %, once), not 75 s; an Altar of another seat, a far Altar or
// a second Altar near change nothing. The numbers come from HOLLegionsValues and HOLCorpseRules, the pick is the real chain (HOLCorpseRules::FindNearest).
void Test_RaiseOrderKeepsABodyUnderItsSeatsAltarFor112Seconds(FUnitTest& T)
{
	const float BornAt = 10.0f;
	const float Life = HOLCorpseRules::DefaultLifetime();
	const float Longer = Life * (1.0f + float(HOLLegionsValues::AltarCorpsePercentMore()) / 100.0f);
	TArray<FHOLUnitDeathRecord> Deaths;
	Deaths.Add(DeathAt(1, 1, 500.0f, BornAt));
	const double Near = double(HOLLegionsValues::AltarRadiusCm()) - 600.0;
	const double Far = double(HOLLegionsValues::AltarRadiusCm()) + 600.0;
	TArray<int> NoSlots;
	TArray<FVector2D> NoPlaces;
	TArray<int> OwnSeat;
	OwnSeat.Add(1);
	TArray<FVector2D> NearPlace;
	NearPlace.Add(FVector2D(Near, 0.0));
	const FVector From(0, 0, 0);
	T.AssertEquals(-1, HOLRaiseOrder::PickSequenceNearAltars(Deaths, From, BornAt + Life + 5.0f, NoSlots, NoPlaces), "no Altar: the body is gone after 75 s");
	T.AssertEquals(1, HOLRaiseOrder::PickSequenceNearAltars(Deaths, From, BornAt + Life + 5.0f, OwnSeat, NearPlace), "an Altar of its seat within 30 m: still raisable at 80 s");
	T.AssertEquals(1, HOLRaiseOrder::PickSequenceNearAltars(Deaths, From, BornAt + Longer - 1.0f, OwnSeat, NearPlace), "still raisable just before 112.5 s");
	T.AssertEquals(-1, HOLRaiseOrder::PickSequenceNearAltars(Deaths, From, BornAt + Longer + 1.0f, OwnSeat, NearPlace), "gone after 112.5 s");
	TArray<int> OtherSeat;
	OtherSeat.Add(0);
	T.AssertEquals(-1, HOLRaiseOrder::PickSequenceNearAltars(Deaths, From, BornAt + Life + 5.0f, OtherSeat, NearPlace), "an Altar of another seat gives nothing");
	TArray<FVector2D> FarPlace;
	FarPlace.Add(FVector2D(500.0 + Far, 0.0));
	T.AssertEquals(-1, HOLRaiseOrder::PickSequenceNearAltars(Deaths, From, BornAt + Life + 5.0f, OwnSeat, FarPlace), "an Altar beyond 30 m gives nothing");
	TArray<int> TwoSlots;
	TwoSlots.Add(1);
	TwoSlots.Add(1);
	TArray<FVector2D> TwoPlaces;
	TwoPlaces.Add(FVector2D(Near, 0.0));
	TwoPlaces.Add(FVector2D(Near, 100.0));
	T.AssertEquals(-1, HOLRaiseOrder::PickSequenceNearAltars(Deaths, From, BornAt + Longer + 1.0f, TwoSlots, TwoPlaces), "two Altars near do not stack");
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