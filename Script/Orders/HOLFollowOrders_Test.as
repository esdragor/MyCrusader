// Follow orders on the REAL chain (HOLFollowOrders::Step -> HOLFollowRules::Decide -> HOLPlayerOrders:: -> the command queue, read back with ConsumeMoves
// on a detached queue). The tests assert what the queue holds and where a follower that obeys it ends: an ally walking away is followed by Move orders,
// an enemy target or an enemy in range is an Attack on it (queued once, not every step), a manual order ends the follow.
// Red against the stub of HOLFollowOrders.as (nothing is emitted): Test_FollowOrders* all fail.

namespace HOLFollowOrdersTest
{
	const int UnitId = 7;
	const int AllyId = 9;

	FVector WalkToward(FVector From, FVector To, float Step)
	{
		const FVector Away = To - From;
		const float Length = Away.Size();
		if (Length <= Step)
			return To;
		return From + Away * (Step / Length);
	}
}

// EFFECT: the follower that obeys the queued Move orders keeps up with an ally walking away.
void Test_FollowOrdersAllyWalkingAwayIsFollowedByMoveOrders(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLFollowBook Book;
	HOLFollowOrders::Begin(Book, HOLFollowOrdersTest::UnitId, HOLFollowOrdersTest::AllyId, true);
	FVector Position = FVector(0.f, 0.f, 0.f);
	// 1435a: a Move is queued once per target jump now, so the simulated unit keeps walking to its last Move destination at every step (it only walked on the step a Move came in).
	FVector MoveGoal = Position;
	FVector Ally = FVector(500.f, 0.f, 0.f);
	int NumMoves = 0;
	for (int Tick = 0; Tick < 40; Tick++)
	{
		Ally.X += 80.f;
		HOLFollowOrders::Step(Commands, 0, Book, HOLFollowOrdersTest::UnitId, Position, Ally, false, 0);
		TArray<FHOLScriptOrderRead> Orders = HOLCommandScript::ConsumeMoves(Commands);
		for (int Index = 0; Index < Orders.Num(); Index++)
		{
			if (Orders[Index].Kind == n"Move" && Orders[Index].UnitIds.Contains(HOLFollowOrdersTest::UnitId))
			{
				NumMoves++;
				MoveGoal = Orders[Index].Target;
			}
		}
		Position = HOLFollowOrdersTest::WalkToward(Position, MoveGoal, 120.f);
	}
	const float Gap = (Ally - Position).Size();
	T.AssertTrue(NumMoves > 0, "the follow queued Move orders for the follower");
	T.AssertTrue(Gap <= HOLFollowRules::FollowDistance + 130.f, f"the follower kept up with the ally (gap {Gap} cm, ally at X {Ally.X}, follower at X {Position.X})");
}

// EFFECT: following an enemy queues ONE Attack on it, and not another one on the next step.
void Test_FollowOrdersEnemyTargetIsOneAttack(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLFollowBook Book;
	HOLFollowOrders::Begin(Book, HOLFollowOrdersTest::UnitId, 55, false);
	HOLFollowOrders::Step(Commands, 0, Book, HOLFollowOrdersTest::UnitId, FVector(0.f, 0.f, 0.f), FVector(3000.f, 0.f, 0.f), false, 0);
	TArray<FHOLScriptOrderRead> First = HOLCommandScript::ConsumeMoves(Commands);
	HOLFollowOrders::Step(Commands, 0, Book, HOLFollowOrdersTest::UnitId, FVector(10.f, 0.f, 0.f), FVector(3000.f, 0.f, 0.f), false, 0);
	TArray<FHOLScriptOrderRead> Second = HOLCommandScript::ConsumeMoves(Commands);
	T.AssertEquals(1, First.Num(), "the first step queued one order");
	if (First.Num() == 1)
	{
		T.AssertTrue(First[0].Kind == n"Attack", "it is an Attack");
		T.AssertEquals(55, First[0].TargetUnitId, "on the followed enemy");
	}
	T.AssertEquals(0, Second.Num(), "the same Attack is not queued again on the next step");
}

// EFFECT: a bodyguard attacks the enemy that comes in range of the unit.
void Test_FollowOrdersAllyBodyguardAttacksEnemyInRange(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLFollowBook Book;
	HOLFollowOrders::Begin(Book, HOLFollowOrdersTest::UnitId, HOLFollowOrdersTest::AllyId, true);
	HOLFollowOrders::Step(Commands, 0, Book, HOLFollowOrdersTest::UnitId, FVector(0.f, 0.f, 0.f), FVector(100.f, 0.f, 0.f), true, 66);
	TArray<FHOLScriptOrderRead> Orders = HOLCommandScript::ConsumeMoves(Commands);
	T.AssertEquals(1, Orders.Num(), "one order queued");
	if (Orders.Num() == 1)
	{
		T.AssertTrue(Orders[0].Kind == n"Attack", "it is an Attack");
		T.AssertEquals(66, Orders[0].TargetUnitId, "on the enemy in range, not on the ally");
	}
}

// EFFECT: the position read by unit id says "gone" for an id the machine does not know (the followed unit died, was garrisoned, or no world): no Step is
// made from a made-up position. Red against the stub of UHOLUnitScriptLibrary (alive at the origin for any id). The living unit's position needs a Mass
// world (a unit is born by Mass): scenario, not this test.
void Test_FollowOrdersReadUnitUnknownIdIsGone(FUnitTest& T)
{
	FVector Location = FVector(123.f, 456.f, 789.f);
	const bool bFound = HOLFollowOrders::ReadUnit(nullptr, 987654, Location);
	T.AssertFalse(bFound, "an unknown unit id is not read as alive");
	T.AssertTrue(Location.Size() < 0.01f, f"and its position is cleared, not left at the caller's value (X {Location.X} Y {Location.Y} Z {Location.Z})");
	T.AssertFalse(HOLUnitScript::IsUnitAlive(987654), "IsUnitAlive is false for it");
}

// EFFECT: after a manual order the follow queues nothing.
void Test_FollowOrdersManualOrderEndsIt(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLFollowBook Book;
	HOLFollowOrders::Begin(Book, HOLFollowOrdersTest::UnitId, HOLFollowOrdersTest::AllyId, true);
	HOLFollowOrders::OnManualOrder(Book, HOLFollowOrdersTest::UnitId);
	const bool bIssued = HOLFollowOrders::Step(Commands, 0, Book, HOLFollowOrdersTest::UnitId, FVector(0.f, 0.f, 0.f), FVector(3000.f, 0.f, 0.f), true, 66);
	TArray<FHOLScriptOrderRead> Orders = HOLCommandScript::ConsumeMoves(Commands);
	T.AssertFalse(bIssued, "Step reports no order");
	T.AssertEquals(0, Orders.Num(), "nothing queued after a manual order");
}

// EFFECT: of the enemies around the unit, the NEAREST one within the attack range is picked; one out of range is never picked. Positions come from the
// calling code (the unit at the origin), the nearest is NOT the first of the list.
void Test_FollowOrdersPickEnemyInRangeTakesTheNearest(FUnitTest& T)
{
	TArray<int> Ids;
	TArray<FVector> Locations;
	Ids.Add(31); Locations.Add(FVector(900.f, 0.f, 0.f));
	Ids.Add(32); Locations.Add(FVector(0.f, 400.f, 0.f));
	Ids.Add(33); Locations.Add(FVector(0.f, 0.f, 250.f));
	Ids.Add(34); Locations.Add(FVector(200.f, 0.f, 0.f));
	const int Picked = HOLFollowOrders::PickEnemyInRange(FVector(0.f, 0.f, 0.f), 500.f, Ids, Locations);
	T.AssertEquals(34, Picked, "the nearest enemy within 500 cm is picked (200 cm), not the first in range of the list (400 cm) nor the one out of range (900 cm)");
}

// EFFECT: no enemy within range = no pick (-1), also for an empty list.
void Test_FollowOrdersPickEnemyInRangeNoneInRange(FUnitTest& T)
{
	TArray<int> Ids;
	TArray<FVector> Locations;
	const int PickedEmpty = HOLFollowOrders::PickEnemyInRange(FVector(0.f, 0.f, 0.f), 500.f, Ids, Locations);
	T.AssertEquals(-1, PickedEmpty, "an empty list picks nothing");
	Ids.Add(31); Locations.Add(FVector(900.f, 0.f, 0.f));
	Ids.Add(32); Locations.Add(FVector(0.f, 0.f, 501.f));
	const int PickedFar = HOLFollowOrders::PickEnemyInRange(FVector(0.f, 0.f, 0.f), 500.f, Ids, Locations);
	T.AssertEquals(-1, PickedFar, "enemies beyond the range pick nothing");
}

// EFFECT (real chain): the enemy PickEnemyInRange finds is the one the bodyguard's Step queues an Attack on, and with none in range the bodyguard queues nothing.
void Test_FollowOrdersBodyguardAttacksThePickedEnemy(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLFollowBook Book;
	HOLFollowOrders::Begin(Book, HOLFollowOrdersTest::UnitId, HOLFollowOrdersTest::AllyId, true);
	TArray<int> Ids;
	TArray<FVector> Locations;
	Ids.Add(41); Locations.Add(FVector(700.f, 0.f, 0.f));
	Ids.Add(42); Locations.Add(FVector(300.f, 0.f, 0.f));
	const FVector UnitLocation = FVector(0.f, 0.f, 0.f);
	const FVector AllyLocation = FVector(100.f, 0.f, 0.f);
	int Enemy = HOLFollowOrders::PickEnemyInRange(UnitLocation, 500.f, Ids, Locations);
	HOLFollowOrders::Step(Commands, 0, Book, HOLFollowOrdersTest::UnitId, UnitLocation, AllyLocation, Enemy >= 0, Enemy);
	TArray<FHOLScriptOrderRead> Orders = HOLCommandScript::ConsumeMoves(Commands);
	T.AssertEquals(1, Orders.Num(), "one order queued for the enemy in range");
	if (Orders.Num() == 1)
	{
		T.AssertTrue(Orders[0].Kind == n"Attack", "it is an Attack");
		T.AssertEquals(42, Orders[0].TargetUnitId, "on the picked enemy (300 cm), not the one out of range (700 cm)");
	}
	Enemy = HOLFollowOrders::PickEnemyInRange(UnitLocation, 200.f, Ids, Locations);
	HOLFollowOrders::Step(Commands, 0, Book, HOLFollowOrdersTest::UnitId, UnitLocation, AllyLocation, Enemy >= 0, Enemy);
	TArray<FHOLScriptOrderRead> After = HOLCommandScript::ConsumeMoves(Commands);
	T.AssertEquals(0, After.Num(), "no enemy within 200 cm: the bodyguard (already near its ally) queues nothing");
}

// The two bindings the bodyguard pick reads (HOLUnitScript::GetEnemiesNear / GetAttackRange). No Mass world in a script test: an unknown unit id reads as "nobody near, no range";
// the positive case (an enemy in range of a born unit) is a simulation test (D838). Red until the bindings exist: the script does not compile without them.
void Test_FollowOrdersUnitScriptBindingsAnswerEmptyForUnknownUnit(FUnitTest& T)
{
	TArray<int> Ids;
	Ids.Add(5);
	TArray<FVector> Locations;
	Locations.Add(FVector(1.f, 2.f, 3.f));
	const bool bFound = HOLUnitScript::GetEnemiesNear(987654, 1500.f, Ids, Locations);
	T.AssertFalse(bFound, "an unknown unit has no enemies near it");
	T.AssertEquals(0, Ids.Num(), "and the id list is cleared, not left as the caller filled it");
	T.AssertEquals(0, Locations.Num(), "and the location list is cleared");
	const float Range = HOLUnitScript::GetAttackRange(987654);
	T.AssertTrue(Range < 0.01f, f"an unknown unit has no attack range (got {Range})");
}

// PickEnemyForUnit reads the game through the bindings: an unknown unit id picks nobody (-1). The positive case needs a Mass world (simulation test).
void Test_FollowOrdersPickEnemyForUnknownUnitPicksNobody(FUnitTest& T)
{
	const int Picked = HOLFollowOrders::PickEnemyForUnit(nullptr, 987654, FVector(0.f, 0.f, 0.f));
	T.AssertEquals(-1, Picked, "a unit the game does not know picks no enemy");
}

// D818 Q2 = B, decision rule on the real chain (StepBodyguard -> Step -> Decide -> HOLPlayerOrders:: -> queue). EFFECT: a bodyguard WITHOUT an order of the player attacks the
// enemy in range, then walks to its ally again once the enemy is gone.
void Test_FollowOrdersBodyguardWithoutPlayerOrderAttacksThenFollowsAgain(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLFollowBook Book;
	HOLFollowOrders::Begin(Book, HOLFollowOrdersTest::UnitId, HOLFollowOrdersTest::AllyId, true);
	const FVector UnitLocation = FVector(0.f, 0.f, 0.f);
	const FVector AllyLocation = FVector(1500.f, 0.f, 0.f);
	const bool bAttackIssued = HOLFollowOrders::StepBodyguard(Commands, 0, Book, HOLFollowOrdersTest::UnitId, UnitLocation, AllyLocation, false, 42);
	TArray<FHOLScriptOrderRead> Attack = HOLCommandScript::ConsumeMoves(Commands);
	T.AssertTrue(bAttackIssued, "the step reports an order");
	T.AssertEquals(1, Attack.Num(), "one order queued while an enemy is in range");
	if (Attack.Num() == 1)
	{
		T.AssertTrue(Attack[0].Kind == n"Attack", "it is an Attack, not a Move toward the far ally");
		T.AssertEquals(42, Attack[0].TargetUnitId, "on the enemy picked for the bodyguard");
	}
	HOLFollowOrders::StepBodyguard(Commands, 0, Book, HOLFollowOrdersTest::UnitId, UnitLocation, AllyLocation, false, -1);
	TArray<FHOLScriptOrderRead> Resume = HOLCommandScript::ConsumeMoves(Commands);
	T.AssertEquals(1, Resume.Num(), "the enemy gone: one order queued");
	if (Resume.Num() == 1)
		T.AssertTrue(Resume[0].Kind == n"Move", "the bodyguard follows its ally again (Move)");
}

// EFFECT: a bodyguard that holds an order of the player is not interrupted: nothing is queued, whatever enemy is in range.
void Test_FollowOrdersBodyguardWithPlayerOrderIsNotInterrupted(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLFollowBook Book;
	HOLFollowOrders::Begin(Book, HOLFollowOrdersTest::UnitId, HOLFollowOrdersTest::AllyId, true);
	const bool bIssued = HOLFollowOrders::StepBodyguard(Commands, 0, Book, HOLFollowOrdersTest::UnitId, FVector(0.f, 0.f, 0.f), FVector(1500.f, 0.f, 0.f), true, 42);
	TArray<FHOLScriptOrderRead> Orders = HOLCommandScript::ConsumeMoves(Commands);
	T.AssertFalse(bIssued, "the step reports no order");
	T.AssertEquals(0, Orders.Num(), "nothing queued: neither the Attack on the enemy nor the Move toward the ally");
}

// StepUnit reads the game: a unit (or target) the game does not know gets no order (false), nothing queued.
void Test_FollowOrdersStepUnitUnknownUnitQueuesNothing(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLFollowBook Book;
	HOLFollowOrders::Begin(Book, 987654, 987655, true);
	const bool bIssued = HOLFollowOrders::StepUnit(nullptr, Commands, 0, Book, 987654, false);
	TArray<FHOLScriptOrderRead> Orders = HOLCommandScript::ConsumeMoves(Commands);
	T.AssertFalse(bIssued, "an unknown unit gets no order");
	T.AssertEquals(0, Orders.Num(), "nothing queued");
}

// Right click classification (D818 Q1 C: right click on an ALLY = Follow, on an ENEMY = Attack, on the ground = Move). The target in the selection is no follow target.
void Test_RightClickOnAllyUnitIsFollow(FUnitTest& T)
{
	TArray<int> Selected;
	Selected.Add(3);
	Selected.Add(4);
	const EHOLRightClickOrder Order = HOLFollowOrders::ClassifyRightClick(true, 9, true, Selected);
	T.AssertTrue(Order == EHOLRightClickOrder::Follow, "right click on an ally outside the selection is Follow");
}

void Test_RightClickOnEnemyUnitIsAttack(FUnitTest& T)
{
	TArray<int> Selected;
	Selected.Add(3);
	const EHOLRightClickOrder Order = HOLFollowOrders::ClassifyRightClick(true, 50, false, Selected);
	T.AssertTrue(Order == EHOLRightClickOrder::Attack, "right click on an enemy stays an attack (focus)");
}

void Test_RightClickOnGroundIsMove(FUnitTest& T)
{
	TArray<int> Selected;
	Selected.Add(3);
	const EHOLRightClickOrder Order = HOLFollowOrders::ClassifyRightClick(false, -1, true, Selected);
	T.AssertTrue(Order == EHOLRightClickOrder::Move, "right click on the ground is Move");
}

void Test_RightClickOnSelectedAllyIsNotFollow(FUnitTest& T)
{
	TArray<int> Selected;
	Selected.Add(3);
	Selected.Add(9);
	const EHOLRightClickOrder Order = HOLFollowOrders::ClassifyRightClick(true, 9, true, Selected);
	T.AssertTrue(Order == EHOLRightClickOrder::Move, "a unit of the selection does not follow itself: ordinary Move");
}

// EFFECT on the real book: every selected unit becomes a bodyguard of the ally (D818 Q1 C: the ally is OUTSIDE the selection); an enemy click starts no follow.
void Test_ApplyRightClickOnAllyStartsFollowForTheOthers(FUnitTest& T)
{
	FHOLFollowBook Book;
	TArray<int> Selected;
	Selected.Add(3);
	Selected.Add(4);
	const EHOLRightClickOrder Order = HOLFollowOrders::ApplyRightClick(Book, Selected, true, 9, true);
	T.AssertTrue(Order == EHOLRightClickOrder::Follow, "an ally click is Follow");
	const int Index3 = HOLFollowOrders::IndexOf(Book, 3);
	const int Index9 = HOLFollowOrders::IndexOf(Book, 9);
	T.AssertEquals(2, Book.UnitIds.Num(), "two followers: the whole selection follows the ally outside it");
	T.AssertTrue(Index3 >= 0, "unit 3 follows");
	T.AssertEquals(-1, Index9, "the followed ally is not in the book");
	if (Index3 >= 0)
	{
		T.AssertEquals(9, Book.TargetIds[Index3], "unit 3 follows the ally 9");
		T.AssertTrue(Book.States[Index3].bActive && Book.States[Index3].bTargetIsAlly, "bodyguard state");
	}
}

void Test_ApplyRightClickOnEnemyStartsNoFollow(FUnitTest& T)
{
	FHOLFollowBook Book;
	TArray<int> Selected;
	Selected.Add(3);
	const EHOLRightClickOrder Order = HOLFollowOrders::ApplyRightClick(Book, Selected, true, 50, false);
	T.AssertTrue(Order == EHOLRightClickOrder::Attack, "an enemy click is an attack");
	T.AssertEquals(0, Book.UnitIds.Num(), "no follower: the attack goes through the normal order path");
}

// ---- 1122i: the follow does not end at contact (defect seen in follow_short, 1122h) ----
// EFFECT on the real chain (StepFollower -> Step -> Decide -> HOLPlayerOrders:: -> queue, the follower obeys the Move orders): the ally walks, stops (the follower arrives, no
// order is needed, the follow LASTS), walks again on another axis: Move orders are queued again and the follower catches up. The step must never report the follow as over.
void Test_FollowOrdersFollowerStaysAtContactThenWalksAgainWithTheAlly(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLFollowBook Book;
	HOLFollowOrders::Begin(Book, HOLFollowOrdersTest::UnitId, HOLFollowOrdersTest::AllyId, true);
	FVector Position = FVector(0.f, 0.f, 0.f);
	// 1435a: a Move is queued once per target jump now, so the simulated unit keeps walking to its last Move destination at every step (it only walked on the step a Move came in).
	FVector MoveGoal = Position;
	FVector Ally = FVector(500.f, 0.f, 0.f);
	bool bEnded = false;
	int MovesAtContact = 0;
	int MovesSecondLeg = 0;
	for (int Tick = 0; Tick < 100; Tick++)
	{
		if (Tick < 30)
			Ally.X += 80.f;
		else if (Tick >= 60)
			Ally.Y += 80.f;
		const bool bLasts = HOLFollowOrders::StepFollower(Commands, 0, Book, HOLFollowOrdersTest::UnitId, Position, Ally, false, -1);
		TArray<FHOLScriptOrderRead> Orders = HOLCommandScript::ConsumeMoves(Commands);
		for (int Index = 0; Index < Orders.Num(); Index++)
		{
			if (Orders[Index].Kind == n"Move" && Orders[Index].UnitIds.Contains(HOLFollowOrdersTest::UnitId))
			{
				if (Tick >= 50 && Tick < 60)
					MovesAtContact++;
				if (Tick >= 60)
					MovesSecondLeg++;
				MoveGoal = Orders[Index].Target;
			}
		}
		Position = HOLFollowOrdersTest::WalkToward(Position, MoveGoal, 120.f);
		if (!bLasts)
		{
			// What the bridge does: the entry leaves the book, the follower is never stepped again.
			bEnded = true;
			break;
		}
	}
	const float Gap = (Ally - Position).Size();
	T.AssertFalse(bEnded, "the step never reports the follow as over while the ally lives and no manual order was given");
	T.AssertEquals(0, MovesAtContact, "at contact (ally standing still, follower arrived) no Move is queued");
	T.AssertTrue(MovesSecondLeg > 0, "the ally walks again: Move orders are queued again");
	T.AssertTrue(Gap <= HOLFollowRules::FollowDistance + 130.f, f"the follower caught up with the second leg (gap {Gap} cm, ally at ({Ally.X}, {Ally.Y}), follower at ({Position.X}, {Position.Y}))");
}

// EFFECT: a manual order always ends the follow for good: the step reports it over and queues nothing, however far the ally walks afterwards.
void Test_FollowOrdersManualOrderEndsTheFollowForGood(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLFollowBook Book;
	HOLFollowOrders::Begin(Book, HOLFollowOrdersTest::UnitId, HOLFollowOrdersTest::AllyId, true);
	TArray<int> Ended;
	Ended.Add(HOLFollowOrdersTest::UnitId);
	HOLFollowOrders::EndFollows(Book, Ended);
	const bool bLasts = HOLFollowOrders::StepFollower(Commands, 0, Book, HOLFollowOrdersTest::UnitId, FVector(0.f, 0.f, 0.f), FVector(5000.f, 0.f, 0.f), false, -1);
	TArray<FHOLScriptOrderRead> Orders = HOLCommandScript::ConsumeMoves(Commands);
	T.AssertFalse(bLasts, "after a manual order the step reports the follow over");
	T.AssertEquals(0, Orders.Num(), "and no Move is queued toward the far ally");
}

// EFFECT: the dead (or unknown) target ends the follow: StepUnit reports it over, nothing queued (the unknown ids stand for a unit the game no longer has).
void Test_FollowOrdersStepUnitTargetGoneEndsTheFollow(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLFollowBook Book;
	HOLFollowOrders::Begin(Book, 987654, 987655, true);
	const bool bLasts = HOLFollowOrders::StepUnit(nullptr, Commands, 0, Book, 987654, false);
	T.AssertFalse(bLasts, "a target the game does not know ends the follow");
	T.AssertEquals(0, HOLCommandScript::ConsumeMoves(Commands).Num(), "nothing queued");
}

// GLORFINDEL-V4A (prio:219, dead target). EFFECT: a follow lost because its target is gone is told apart from one ended by a manual order, so the bridge can write ONE line for it.
// Real chain: StepUnit reads the game (the unknown ids stand for a dead / gone unit), then EndedByLostUnit reads the book.
void Test_FollowOrdersLostTargetIsToldApartFromManualEnd(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLFollowBook Book;
	HOLFollowOrders::Begin(Book, 987654, 987655, true);
	HOLFollowOrders::Begin(Book, 987656, 987655, true);
	TArray<int> Manual;
	Manual.Add(987656);
	HOLFollowOrders::EndFollows(Book, Manual);
	const bool bLostLasts = HOLFollowOrders::StepUnit(nullptr, Commands, 0, Book, 987654, false);
	const bool bManualLasts = HOLFollowOrders::StepUnit(nullptr, Commands, 0, Book, 987656, false);
	const bool bLostFlag = HOLFollowOrders::EndedByLostUnit(Book, 987654);
	const bool bManualFlag = HOLFollowOrders::EndedByLostUnit(Book, 987656);
	const bool bNobodyFlag = HOLFollowOrders::EndedByLostUnit(Book, 111);
	T.AssertFalse(bLostLasts, "the follow of a gone target is over");
	T.AssertFalse(bManualLasts, "the follow ended by a manual order is over");
	T.AssertTrue(bLostFlag, "the gone target is reported as a LOST follow");
	T.AssertFalse(bManualFlag, "a manual end is not a lost follow");
	T.AssertFalse(bNobodyFlag, "a unit that follows nobody is not a lost follow");
	T.AssertEquals(0, HOLCommandScript::ConsumeMoves(Commands).Num(), "nothing queued");
}

// The manual order reaches the bridge twice for one right click (HOLPlayerController.cpp:1449 then the order path, 1122h: "manual order ended" written twice).
// EFFECT: the second call ends nothing, so the bridge stays silent the second time.
void Test_FollowOrdersEndFollowsCountsOnlyFollowsThatReallyEnded(FUnitTest& T)
{
	FHOLFollowBook Book;
	HOLFollowOrders::Begin(Book, HOLFollowOrdersTest::UnitId, HOLFollowOrdersTest::AllyId, true);
	HOLFollowOrders::Begin(Book, HOLFollowOrdersTest::UnitId + 1, HOLFollowOrdersTest::AllyId, true);
	TArray<int> Units;
	Units.Add(HOLFollowOrdersTest::UnitId);
	Units.Add(HOLFollowOrdersTest::UnitId + 1);
	Units.Add(HOLFollowOrdersTest::UnitId + 2);
	const int First = HOLFollowOrders::EndFollows(Book, Units);
	const int Second = HOLFollowOrders::EndFollows(Book, Units);
	T.AssertEquals(2, First, "the first manual order ends the two follows (the third unit follows nobody)");
	T.AssertEquals(0, Second, "the same manual order again ends nothing");
}


// 1435a (Auto_Journey_File l.157). EFFECT: a follower far from a barely moving ally gets ONE Move on the command queue, not one per order step.
void Test_FollowOrdersBarelyMovingAllyQueuesOneMove(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLFollowBook Book;
	HOLFollowOrders::Begin(Book, HOLFollowOrdersTest::UnitId, HOLFollowOrdersTest::AllyId, true);
	FVector Ally = FVector(1000.f, 0.f, 0.f);
	int NumMoves = 0;
	// 13 steps = under the resend delay (HOLFollowOrders::ResendSteps, 14): since 34f0c5a a Move is sent again every 14 steps while the unit is still far, so 30 steps now queue 3.
	for (int Tick = 0; Tick < 13; Tick++)
	{
		Ally.X += 5.f;
		HOLFollowOrders::Step(Commands, 0, Book, HOLFollowOrdersTest::UnitId, FVector(0.f, 0.f, 0.f), Ally, false, 0);
		NumMoves += HOLCommandScript::ConsumeMoves(Commands).Num();
	}
	T.AssertEquals(1, NumMoves, "13 steps with an ally that moved 65 cm in all (under FollowDistance, under the resend delay) queued one Move");
}

// EFFECT: the Move is queued again once the ally moved more than FollowDistance from the last destination (the follower still keeps up).
void Test_FollowOrdersMoveQueuedAgainWhenAllyMovedMoreThanFollowDistance(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLFollowBook Book;
	HOLFollowOrders::Begin(Book, HOLFollowOrdersTest::UnitId, HOLFollowOrdersTest::AllyId, true);
	FVector Ally = FVector(1000.f, 0.f, 0.f);
	int NumMoves = 0;
	FVector LastTarget = FVector(0.f, 0.f, 0.f);
	for (int Tick = 0; Tick < 10; Tick++)
	{
		Ally.X += 100.f;
		HOLFollowOrders::Step(Commands, 0, Book, HOLFollowOrdersTest::UnitId, FVector(0.f, 0.f, 0.f), Ally, false, 0);
		TArray<FHOLScriptOrderRead> Orders = HOLCommandScript::ConsumeMoves(Commands);
		NumMoves += Orders.Num();
		if (Orders.Num() > 0)
			LastTarget = Orders[Orders.Num() - 1].Target;
	}
	T.AssertTrue(NumMoves >= 2 && NumMoves <= 4, f"the ally walked 1000 cm: a Move each time it went past FollowDistance, not every step ({NumMoves} Moves for 10 steps)");
	T.AssertTrue((Ally - LastTarget).Size() <= HOLFollowRules::FollowDistance + 100.f, f"the last Move points near the ally (gap {(Ally - LastTarget).Size()} cm)");
}

// EFFECT: at contact the Move memory is dropped: an ally that comes back to the old spot is followed again (the unit stopped short of it).
void Test_FollowOrdersContactResetsTheMoveMemory(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLFollowBook Book;
	HOLFollowOrders::Begin(Book, HOLFollowOrdersTest::UnitId, HOLFollowOrdersTest::AllyId, true);
	HOLFollowOrders::Step(Commands, 0, Book, HOLFollowOrdersTest::UnitId, FVector(0.f, 0.f, 0.f), FVector(1000.f, 0.f, 0.f), false, 0);
	const int First = HOLCommandScript::ConsumeMoves(Commands).Num();
	HOLFollowOrders::Step(Commands, 0, Book, HOLFollowOrdersTest::UnitId, FVector(900.f, 0.f, 0.f), FVector(1000.f, 0.f, 0.f), false, 0);
	const int AtContact = HOLCommandScript::ConsumeMoves(Commands).Num();
	HOLFollowOrders::Step(Commands, 0, Book, HOLFollowOrdersTest::UnitId, FVector(900.f, 0.f, 0.f), FVector(1400.f, 0.f, 0.f), false, 0);
	const int Again = HOLCommandScript::ConsumeMoves(Commands).Num();
	T.AssertEquals(1, First, "the first step sent a Move");
	T.AssertEquals(0, AtContact, "no Move at contact");
	T.AssertEquals(1, Again, "the ally walked off 400 cm from the unit: a Move at once");
}

// EFFECT: the order step of the book runs 4 to 5 times a second at 60 frames per second (it ran every frame).
void Test_FollowOrdersStepSlotsRunAtAboutFourToFiveHz(FUnitTest& T)
{
	FHOLFollowBook Book;
	int Granted = 0;
	for (int Frame = 0; Frame < 120; Frame++)
	{
		if (HOLFollowOrders::ConsumeStepSlot(Book, float(Frame) / 60.f))
			Granted++;
	}
	T.AssertTrue(Granted >= 8 && Granted <= 10, f"2 s of frames at 60 Hz: {Granted} order steps (4 to 5 Hz is 8 to 10)");
}

// EFFECT (GLORFINDEL-1100 follow_stuck: 1 Move in 20 s, the unit stood 2000 cm from its ally): a follower that does not move (walled in) while its IMMOBILE target is far
// gets a new Move after a delay, but not at every step (a blocked crowd must not be re-ordered 4.5 times a second). 40 steps = about 9 s at the 4.5 Hz order step.
void Test_FollowOrdersStuckFollowerFarFromImmobileTargetGetsMoveAgainAfterADelay(FUnitTest& T)
{
	UHOLCommandSubsystem Commands = HOLCommandScript::MakeDetachedForTest();
	FHOLFollowBook Book;
	HOLFollowOrders::Begin(Book, HOLFollowOrdersTest::UnitId, HOLFollowOrdersTest::AllyId, true);
	const FVector Stuck = FVector(0.f, 0.f, 0.f);
	const FVector Ally = FVector(2000.f, 0.f, 0.f);
	int NumMoves = 0;
	int FirstMoveStep = -1;
	int SecondMoveStep = -1;
	for (int Step = 0; Step < 40; Step++)
	{
		HOLFollowOrders::Step(Commands, 0, Book, HOLFollowOrdersTest::UnitId, Stuck, Ally, false, 0);
		TArray<FHOLScriptOrderRead> Orders = HOLCommandScript::ConsumeMoves(Commands);
		for (int Index = 0; Index < Orders.Num(); Index++)
		{
			if (Orders[Index].Kind != n"Move" || !Orders[Index].UnitIds.Contains(HOLFollowOrdersTest::UnitId))
				continue;
			NumMoves++;
			if (FirstMoveStep < 0)
				FirstMoveStep = Step;
			else if (SecondMoveStep < 0)
				SecondMoveStep = Step;
		}
	}
	T.AssertTrue(NumMoves >= 2, f"the stuck follower 2000 cm from its immobile ally got a new Move (Moves in 40 steps: {NumMoves}, 1 = the 300 cm limit never lets a second one out)");
	T.AssertTrue(NumMoves <= 5, f"but not at every step (Moves in 40 steps: {NumMoves})");
	T.AssertTrue(SecondMoveStep < 0 || SecondMoveStep - FirstMoveStep >= 5, f"the second Move waits a delay after the first (steps {FirstMoveStep} and {SecondMoveStep})");
}
