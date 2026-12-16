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

// EFFECT (GLORFINDEL-1330, seen in patrol_gesture: 4 units sent to one point spread round it, one stood idle 180 cm from B for 12 s, outside the 150 cm radius, and never came back):
// a unit that walked the leg and then STOPPED short of its end (idle, beyond the arrive radius) gets the attack-move back to its own point A ; the same unit idle BEFORE it was seen moving
// (its order not started yet) gets nothing.
void Test_PatrolBridgeStepWithSendsAnIdleUnitBackWhenItStoppedShortOfB(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLPatrolBook Book;
	TArray<int> Ids;
	TArray<FVector> Places;
	Ids.Add(31);
	Places.Add(FVector(0.f, 0.f, 0.f));
	const FVector B = FVector(3000.f, 0.f, 0.f);
	HOLPatrolBridge::BeginMany(Commands, 0, Book, Ids, Places, B);
	HOLCommandScript::ConsumeMoves(Commands);
	TArray<bool> Alive;
	Alive.Add(true);
	// Idle at A before it ever moved: the order has not started, no turn round.
	TArray<FVector> AtA;
	AtA.Add(FVector(0.f, 0.f, 0.f));
	TArray<bool> IdleYes;
	IdleYes.Add(true);
	TArray<bool> IdleNo;
	IdleNo.Add(false);
	const int Early = HOLPatrolBridge::StepWith(Commands, 0, Book, AtA, Alive, IdleYes);
	T.AssertEquals(0, Early, "an idle unit not yet seen moving gets no order");
	// Seen moving, then idle 200 cm short of B (> ArriveRadius 150).
	TArray<FVector> Walking;
	Walking.Add(FVector(1500.f, 0.f, 0.f));
	HOLPatrolBridge::StepWith(Commands, 0, Book, Walking, Alive, IdleNo);
	TArray<FVector> Stopped;
	Stopped.Add(FVector(2800.f, 0.f, 0.f));
	const int Issued = HOLPatrolBridge::StepWith(Commands, 0, Book, Stopped, Alive, IdleYes);
	TArray<FVector> Back;
	HOLPatrolBridgeTest::ReadFor(Commands, 31, Back);
	T.AssertEquals(1, Issued, "the unit that stopped short of B was sent back");
	T.AssertEquals(1, Back.Num(), "one attack-move was queued");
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

// EFFECT (GLORFINDEL-1345, prio:231 pure client): with NO command subsystem, the step hands back the legs to send by RPC: the unit that reached B gets a leg to ITS OWN point A,
// a unit still on its way gets none, a dead unit leaves the book.
void Test_PatrolBridgeCollectLegsGivesTheTurnedRoundLegsForAPureClient(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLPatrolBook Book;
	TArray<int> Ids;
	TArray<FVector> Places;
	Ids.Add(51);
	Places.Add(FVector(0.f, 0.f, 0.f));
	Ids.Add(52);
	Places.Add(FVector(0.f, 400.f, 0.f));
	Ids.Add(53);
	Places.Add(FVector(0.f, 800.f, 0.f));
	const FVector B = FVector(3000.f, 0.f, 0.f);
	HOLPatrolBridge::BeginMany(Commands, 0, Book, Ids, Places, B);
	TArray<FVector> Now;
	Now.Add(B);
	Now.Add(FVector(1000.f, 400.f, 0.f));
	Now.Add(B);
	TArray<bool> Alive;
	Alive.Add(true);
	Alive.Add(true);
	Alive.Add(false);
	TArray<bool> Idle;
	TArray<int> LegUnits;
	TArray<FVector> LegTargets;
	const int Collected = HOLPatrolBridge::CollectLegs(Book, Now, Alive, Idle, LegUnits, LegTargets);
	T.AssertEquals(1, Collected, "one leg: only the unit that reached B");
	T.AssertEquals(1, LegUnits.Num(), "one unit to send");
	if (LegUnits.Num() == 1 && LegTargets.Num() == 1)
	{
		T.AssertEquals(51, LegUnits[0], "the arrived unit");
		T.AssertTrue((LegTargets[0] - Places[0]).Size() < 1.f, "it goes back to its own point A");
	}
	T.AssertEquals(2, Book.UnitIds.Num(), "the dead unit left the book");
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
