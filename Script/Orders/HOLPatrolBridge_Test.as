// The patrol wiring on the REAL chain (HOLPatrolBridge -> HOLPatrolOrders -> HOLPlayerOrders::AttackMove -> a detached command queue read back with ConsumeMoves,
// and the armed ground click HOLGridGroundClick). Each test asserts what the queue holds or what the click gives, never a predicate alone.
// Red against the stub of HOLPatrolBridge.as (nothing begun, nothing stepped) and the missing Patrol branch of HOLGridGroundClick::OnGroundClick.

namespace HOLPatrolBridgeTest
{
	// The targets of the queued attack-moves that carry this unit.
	void ReadFor(UHOLCommandSubsystem Commands, int UnitId, TArray<FVector>& OutTargets)
	{
		TArray<FHOLScriptOrderRead> Orders = HOLCommandScript::ConsumeMoves(Commands);
		for (int Index = 0; Index < Orders.Num(); Index++)
		{
			if (Orders[Index].Kind == n"AttackMove" && Orders[Index].UnitIds.Contains(UnitId))
				OutTargets.Add(Orders[Index].Target);
		}
	}
}

// EFFECT: three selected units each get an attack-move to B and each patrol is in the book.
void Test_PatrolBridgeBeginManyQueuesALegForEachUnit(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLPatrolBook Book;
	TArray<int> Ids;
	TArray<FVector> Places;
	for (int Index = 0; Index < 3; Index++)
	{
		Ids.Add(10 + Index);
		Places.Add(FVector(float(Index) * 100.f, 0.f, 0.f));
	}
	const FVector B = FVector(3000.f, 500.f, 0.f);
	const int Begun = HOLPatrolBridge::BeginMany(Commands, 0, Book, Ids, Places, B);
	TArray<FHOLScriptOrderRead> Orders = HOLCommandScript::ConsumeMoves(Commands);
	int ToB = 0;
	for (int Index = 0; Index < Orders.Num(); Index++)
	{
		if (Orders[Index].Kind == n"AttackMove" && (Orders[Index].Target - B).Size() < 1.f)
			ToB += Orders[Index].UnitIds.Num();
	}
	T.AssertEquals(3, Begun, "three patrols began");
	T.AssertEquals(3, ToB, "three units were sent to B by attack-move");
	T.AssertEquals(3, Book.UnitIds.Num(), "the three patrols are in the book");
}

// EFFECT: a unit that reached B gets a new attack-move back to ITS OWN point A; a unit still on its way gets none.
void Test_PatrolBridgeStepWithSendsTheArrivedUnitBack(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLPatrolBook Book;
	TArray<int> Ids;
	TArray<FVector> Places;
	Ids.Add(21);
	Places.Add(FVector(0.f, 0.f, 0.f));
	Ids.Add(22);
	Places.Add(FVector(0.f, 400.f, 0.f));
	const FVector B = FVector(3000.f, 0.f, 0.f);
	HOLPatrolBridge::BeginMany(Commands, 0, Book, Ids, Places, B);
	HOLCommandScript::ConsumeMoves(Commands);
	TArray<FVector> Now;
	Now.Add(B);
	Now.Add(FVector(1000.f, 400.f, 0.f));
	TArray<bool> Alive;
	Alive.Add(true);
	Alive.Add(true);
	const int Issued = HOLPatrolBridge::StepWith(Commands, 0, Book, Now, Alive);
	TArray<FVector> Back;
	HOLPatrolBridgeTest::ReadFor(Commands, 21, Back);
	T.AssertEquals(1, Issued, "one order: only the arrived unit");
	T.AssertEquals(1, Back.Num(), "the arrived unit got one attack-move");
	if (Back.Num() == 1)
		T.AssertTrue((Back[0] - Places[0]).Size() < 1.f, "it goes back to its own point A");
}

// EFFECT: a unit that died leaves the book and gets no order; the others keep patrolling.
void Test_PatrolBridgeStepWithDropsAGoneUnit(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLPatrolBook Book;
	TArray<int> Ids;
	TArray<FVector> Places;
	Ids.Add(31);
	Places.Add(FVector(0.f, 0.f, 0.f));
	Ids.Add(32);
	Places.Add(FVector(0.f, 400.f, 0.f));
	const FVector B = FVector(3000.f, 0.f, 0.f);
	HOLPatrolBridge::BeginMany(Commands, 0, Book, Ids, Places, B);
	HOLCommandScript::ConsumeMoves(Commands);
	TArray<FVector> Now;
	Now.Add(B);
	Now.Add(B);
	TArray<bool> Alive;
	Alive.Add(false);
	Alive.Add(true);
	const int Issued = HOLPatrolBridge::StepWith(Commands, 0, Book, Now, Alive);
	T.AssertEquals(1, Issued, "only the living unit gets an order");
	T.AssertEquals(1, Book.UnitIds.Num(), "the dead unit left the book");
	if (Book.UnitIds.Num() == 1)
		T.AssertEquals(32, Book.UnitIds[0], "the living unit stays");
}

// EFFECT: the ground click of the armed patrol mode (104) gives a Patrol order with the selected units and the clicked point; with no selection, nothing.
void Test_PatrolBridgeGroundClickGivesAPatrolOrder(FUnitTest& T)
{
	TArray<int> Selected;
	Selected.Add(41);
	Selected.Add(42);
	const FVector Click = FVector(1200.f, -300.f, 0.f);
	FHOLGridGroundOrder Order = HOLGridGroundClick::OnGroundClick(HOLCommandGridAction::GetAimPatrol(), 0, Click, Selected);
	T.AssertTrue(Order.Kind == EHOLGridGroundKind::Patrol, "the click of the patrol mode gives a Patrol order");
	T.AssertEquals(2, Order.UnitIds.Num(), "the order carries the selected units");
	T.AssertTrue((Order.Point - Click).Size() < 1.f, "the order carries the clicked point");
	TArray<int> None;
	FHOLGridGroundOrder Empty = HOLGridGroundClick::OnGroundClick(HOLCommandGridAction::GetAimPatrol(), 0, Click, None);
	T.AssertTrue(Empty.Kind == EHOLGridGroundKind::None, "no selection, no order");
}
