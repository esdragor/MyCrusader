// Patrol orders on the REAL chain (HOLPatrolOrders -> HOLPatrolRules -> HOLPlayerOrders::AttackMove -> the command queue, read back with ConsumeMoves
// on a detached queue). The tests assert what the queue holds and where a unit that obeys it ends: it walks A -> B -> A -> B by attack-move legs,
// and a manual order stops the legs.
// Red against the stub of HOLPatrolOrders.as (nothing is emitted): Test_PatrolOrders* all fail.

namespace HOLPatrolOrdersTest
{
	const int UnitId = 7;

	// The queued attack-moves for the unit, in order of arrival (the unit then stands at the destination of the last one).
	void ReadLegs(UHOLCommandSubsystem Commands, TArray<FVector>& OutTargets)
	{
		TArray<FHOLScriptOrderRead> Orders = HOLCommandScript::ConsumeMoves(Commands);
		for (int Index = 0; Index < Orders.Num(); Index++)
		{
			if (Orders[Index].Kind == n"AttackMove" && Orders[Index].UnitIds.Contains(UnitId))
				OutTargets.Add(Orders[Index].Target);
		}
	}
}

// EFFECT: the unit that obeys each queued attack-move walks to B, back to A, then to B again (three legs, not a single one).
void Test_PatrolOrdersUnitWalksBackAndForthByAttackMoveLegs(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLPatrolBook Book;
	const FVector A = FVector(0.f, 0.f, 0.f);
	const FVector B = FVector(2000.f, 0.f, 0.f);
	FVector Position = A;
	HOLPatrolOrders::Begin(Commands, 0, Book, HOLPatrolOrdersTest::UnitId, A, B);
	TArray<FVector> Legs;
	HOLPatrolOrdersTest::ReadLegs(Commands, Legs);
	int ArrivedAtB = 0;
	int ArrivedAtA = 0;
	for (int Tick = 0; Tick < 200 && Legs.Num() > 0; Tick++)
	{
		const FVector Goal = Legs[Legs.Num() - 1];
		const FVector Away = Goal - Position;
		Position = (Away.Size() <= 120.f) ? Goal : Position + Away * (120.f / Away.Size());
		if (HOLPatrolOrders::Step(Commands, 0, Book, HOLPatrolOrdersTest::UnitId, Position))
		{
			if ((Position - B).Size() <= HOLPatrolRules::ArriveRadius)
				ArrivedAtB++;
			if ((Position - A).Size() <= HOLPatrolRules::ArriveRadius)
				ArrivedAtA++;
			HOLPatrolOrdersTest::ReadLegs(Commands, Legs);
		}
	}
	T.AssertTrue(Legs.Num() >= 3, f"the patrol queued at least three legs (got {Legs.Num()})");
	T.AssertTrue(ArrivedAtB >= 1 && ArrivedAtA >= 1, f"the unit reached B ({ArrivedAtB}) and came back to A ({ArrivedAtA})");
	if (Legs.Num() >= 2)
	{
		T.AssertTrue((Legs[0] - B).Size() < 1.f, "the first leg goes to B");
		T.AssertTrue((Legs[1] - A).Size() < 1.f, "the second leg goes back to A");
	}
}

// EFFECT: once a manual order ended the patrol, the unit at the end of its leg gets no new attack-move.
void Test_PatrolOrdersManualOrderStopsTheLegs(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLPatrolBook Book;
	const FVector B = FVector(2000.f, 0.f, 0.f);
	const bool bBegun = HOLPatrolOrders::Begin(Commands, 0, Book, HOLPatrolOrdersTest::UnitId, FVector(0.f, 0.f, 0.f), B);
	TArray<FVector> First;
	HOLPatrolOrdersTest::ReadLegs(Commands, First);
	TArray<int> Ids;
	Ids.Add(HOLPatrolOrdersTest::UnitId);
	const int Ended = HOLPatrolOrders::EndPatrols(Book, Ids);
	const bool bIssued = HOLPatrolOrders::Step(Commands, 0, Book, HOLPatrolOrdersTest::UnitId, B);
	TArray<FVector> After;
	HOLPatrolOrdersTest::ReadLegs(Commands, After);
	T.AssertTrue(bBegun && First.Num() == 1, f"the patrol began with one attack-move leg (got {First.Num()})");
	T.AssertEquals(1, Ended, "one patrol really ended");
	T.AssertFalse(bIssued, "no order after the manual order");
	T.AssertEquals(0, After.Num(), "no attack-move queued after the manual order");
}

// EFFECT: a second EndPatrols for the same unit counts 0 (the C++ controller calls the bridge twice for one order).
void Test_PatrolOrdersEndTwiceCountsOnce(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLPatrolBook Book;
	HOLPatrolOrders::Begin(Commands, 0, Book, HOLPatrolOrdersTest::UnitId, FVector(0.f, 0.f, 0.f), FVector(2000.f, 0.f, 0.f));
	TArray<int> Ids;
	Ids.Add(HOLPatrolOrdersTest::UnitId);
	const int First = HOLPatrolOrders::EndPatrols(Book, Ids);
	const int Second = HOLPatrolOrders::EndPatrols(Book, Ids);
	T.AssertEquals(1, First, "the first call ends the patrol");
	T.AssertEquals(0, Second, "the second call ends nothing");
}
