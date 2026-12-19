// Follow order, the script side that EMITS the orders (GDD § 7.3, D818 Q2 = B, OrdersPatrolInProgress.md step 4). No world access: the caller hands over the
// positions it reads (unit, followed target, an enemy in range) at each order step, as HOLPlayerOrdersBoard does for its arguments. Tested in HOLFollowOrders_Test.as.
// HOLFollowRules.as decides (pure); Step sends the Move / Attack through HOLPlayerOrders:: on the command queue (the same gate and chain as a click).
// Wired and compiled: UHOLFollowBridge (HOLFollowBridge.as, called from AHOLPlayerController) calls ApplyRightClick on a right click on a unit, StepUnit at each order step (4 to 5 Hz) and EndFollows on a manual order.

// What a right click with units selected means (GDD § 7.3, D818 Q1 C: no grid case for Follow or focus): ground = Move, ally unit = Follow, enemy unit = Attack.
enum EHOLRightClickOrder
{
	Move,
	Attack,
	Follow
}

struct FHOLFollowBook
{
	TArray<int> UnitIds;
	TArray<int> TargetIds;
	TArray<FHOLFollowState> States;
	// The enemy last attacked for each follower (-1 none): an Attack is queued once, not at every step.
	TArray<int> LastAttackIds;
	// 1435a (Auto_Journey_File l.157): the destination of the last Move sent for each follower (bHasLastMove false = none). A Move is queued again only when the target
	// moved more than FollowDistance from it (HOLFollowRules::MoveIsNeeded), not at every step.
	TArray<FVector> LastMoveTargets;
	TArray<bool> bHasLastMove;
	// Steps taken since the last Move sent for each follower (HOLFollowOrders::MoveIsNeeded: a Move is sent again after ResendSteps when the unit is still far).
	TArray<int> StepsSinceMove;
	// The game time (s) from which the next order step of the whole book runs (HOLFollowRules::ConsumeStepSlot: 4 to 5 Hz instead of every Tick).
	float NextStepTime = 0.f;
	// GLORFINDEL-0947 (prio:215): the controller of a PURE CLIENT (no authority), set by the bridge before each Step; null on the server / solo / host (the orders then enter the local queue).
	// A client's local command subsystem is not the server's: its Move / Attack are sent by RPC (HOLControllerCommand::SendFollow*Ids), never queued locally.
	AHOLPlayerController NetController;
}

// The follows of the local player, filled by a right click on an ally (HOLControllerCommandsC10a::RightClickUnitOrder); the step caller (C++, TYPES_A_EXPOSER) reads it.
// A script global cannot be mutable: the book lives in a world subsystem (UHOLFollowBookHolder::Get().Book).
class UHOLFollowBookHolder : UScriptWorldSubsystem
{
	UPROPERTY()
	FHOLFollowBook Book;
}

namespace HOLFollowOrders
{
	int IndexOf(const FHOLFollowBook& Book, int UnitId)
	{
		for (int Index = 0; Index < Book.UnitIds.Num(); Index++)
		{
			if (Book.UnitIds[Index] == UnitId)
				return Index;
		}
		return -1;
	}

	// Does the order step of the book run at game time Now? 4 to 5 Hz (StepInterval 0.22 s = 4.5 Hz) instead of every Tick (Auto_Journey_File l.157).
	// One slot for the whole book: the Move, the enemy read (GetEnemiesNear, GetAttackRange) and the position reads of every follower share it.
	const float StepInterval = 0.22f;
	bool ConsumeStepSlot(FHOLFollowBook& Book, float Now)
	{
		if (Now < Book.NextStepTime)
			return false;
		Book.NextStepTime = Now + StepInterval;
		return true;
	}

	// Is a Move to TargetLocation worth queueing for the follower at Index? Only when the target moved more than FollowDistance from the last destination sent
	// (no Move memory: always). A true answer records the destination, so the caller sends the Move it asked about.
	const int ResendSteps = 14;
	bool MoveIsNeeded(FHOLFollowBook& Book, int Index, const FVector& TargetLocation)
	{
		if (Book.bHasLastMove[Index] && (TargetLocation - Book.LastMoveTargets[Index]).Size() <= HOLFollowRules::FollowDistance)
		{
			// GLORFINDEL-1120 (follow_stuck: 1 Move in 20 s, unit 2000 cm from an immobile ally): this step only runs while the unit is still farther than FollowDistance,
			// so a target that did not move is no reason to stay silent for ever. The same Move is queued again after ResendSteps steps (about 3 s), never at every step.
			Book.StepsSinceMove[Index]++;
			if (Book.StepsSinceMove[Index] < ResendSteps)
				return false;
		}
		Book.LastMoveTargets[Index] = TargetLocation;
		Book.bHasLastMove[Index] = true;
		Book.StepsSinceMove[Index] = 0;
		return true;
	}

	// The right click of the player on a unit: an ally (bodyguard) or an enemy (plain attack). A unit follows one target at a time.
	void Begin(FHOLFollowBook& Book, int UnitId, int TargetId, bool bTargetIsAlly)
	{
		const FHOLFollowState State = HOLFollowRules::Start(bTargetIsAlly);
		// D895: the last order wins. If the target is following this unit, that follow ends (the target stops following, this unit follows the target).
		const int TargetIndex = IndexOf(Book, TargetId);
		if (TargetIndex >= 0 && HOLFollowRules::CancelsFollowOf(Book.States[TargetIndex], Book.TargetIds[TargetIndex], UnitId))
			OnManualOrder(Book, TargetId);
		const int Index = IndexOf(Book, UnitId);
		if (Index < 0)
		{
			Book.UnitIds.Add(UnitId);
			Book.TargetIds.Add(TargetId);
			Book.States.Add(State);
			Book.LastAttackIds.Add(-1);
			Book.LastMoveTargets.Add(FVector(0.f, 0.f, 0.f));
			Book.bHasLastMove.Add(false);
			Book.StepsSinceMove.Add(0);
		}
		else
		{
			Book.TargetIds[Index] = TargetId;
			Book.States[Index] = State;
			Book.LastAttackIds[Index] = -1;
			Book.bHasLastMove[Index] = false;
			Book.StepsSinceMove[Index] = 0;
		}
	}

	// Any manual order of the unit ends its follow.
	void OnManualOrder(FHOLFollowBook& Book, int UnitId)
	{
		const int Index = IndexOf(Book, UnitId);
		if (Index < 0)
			return;
		FHOLFollowState State = Book.States[Index];
		HOLFollowRules::OnManualOrder(State);
		Book.States[Index] = State;
		Book.LastAttackIds[Index] = -1;
		Book.bHasLastMove[Index] = false;
	}

	// A manual order of these units (HOLFollowBridgeScript::ManualOrder): ends their follows, returns how many follows REALLY ended (an unknown or already ended one counts 0).
	// (1122i: the C++ controller calls the bridge twice for one right click, HOLPlayerController.cpp:1449 then the order path; the second call must stay silent.)
	int EndFollows(FHOLFollowBook& Book, const TArray<int>& UnitIds)
	{
		int Ended = 0;
		for (int UnitId : UnitIds)
		{
			const int Index = IndexOf(Book, UnitId);
			if (Index >= 0 && Book.States[Index].bActive)
				Ended++;
			OnManualOrder(Book, UnitId);
		}
		return Ended;
	}

	// The read the caller does before a Step (Auto_Journey_File.md l.118): the position of a unit by id, false when it is gone (dead, garrisoned, unknown).
	// A follower whose target is gone gets no Step (the caller ends the follow). WorldContext: any object of the game world.
	bool ReadUnit(UObject WorldContext, int UnitId, FVector& OutLocation)
	{
		return HOLUnitScript::GetUnitLocation(UnitId, OutLocation);
	}

	// One order step of a follower. TargetLocation is the followed unit's position, bEnemyInRange / EnemyId an enemy in the follower's attack range (read by the
	// caller). Returns true when an order entered the queue.
	bool Step(UHOLCommandSubsystem Commands, int PlayerIndex, FHOLFollowBook& Book, int UnitId, const FVector& UnitLocation, const FVector& TargetLocation, bool bEnemyInRange, int EnemyId)
	{
		const int Index = IndexOf(Book, UnitId);
		if (Index < 0)
			return false;
		const FHOLFollowState State = Book.States[Index];
		const EHOLFollowOrder Order = HOLFollowRules::Decide(State, UnitLocation, TargetLocation, bEnemyInRange);
		TArray<int> Units;
		Units.Add(UnitId);
		if (Order == EHOLFollowOrder::Move)
		{
			Book.LastAttackIds[Index] = -1;
			if (!MoveIsNeeded(Book, Index, TargetLocation))
				return false;
			// GLORFINDEL-1100 (follow_stuck measure): one line per Move queued, a literal text for the scenario count.
			HOLScriptLog::LogDisplay(n"LogHOLMatch", f"FollowMove: unit #{UnitId} Move queued, from ({UnitLocation.X}, {UnitLocation.Y}) to target ({TargetLocation.X}, {TargetLocation.Y}) t={Gameplay::GetTimeSeconds()}");
			if (Book.NetController != nullptr)
			{
				const FVector Destination = HOLFollowRules::Destination(TargetLocation);
				const bool bSent = HOLControllerCommand::SendFollowMoveIds(Book.NetController, Units, Destination.X, Destination.Y);
				HOLScriptLog::LogDisplay(n"LogHOLMatch", f"FollowDiag: RPC sent unit #{UnitId} to ({Destination.X}, {Destination.Y}) accepted={bSent}");
				return bSent;
			}
			return HOLPlayerOrders::Move(Commands, PlayerIndex, Units, HOLFollowRules::Destination(TargetLocation), false, FVector2D(0.0, 0.0), false);
		}
		if (Order == EHOLFollowOrder::Attack)
		{
			const int AttackId = State.bTargetIsAlly ? EnemyId : Book.TargetIds[Index];
			if (Book.LastAttackIds[Index] == AttackId)
				return false;
			Book.LastAttackIds[Index] = AttackId;
				// GLORFINDEL-1352 (prio:222, D1047): the escort's own attack order, counted by Tools\Scenarios\follow_escort_stealth_check.ps1 (an enemy hidden from the escort never appears here).
				HOLScriptLog::LogDisplay(n"LogHOLMatch", f"FollowEscort: unit #{UnitId} attack order on #{AttackId}");
			Book.bHasLastMove[Index] = false;
			if (Book.NetController != nullptr)
				return HOLControllerCommand::SendFollowAttackIds(Book.NetController, Units, AttackId);
			return HOLPlayerOrders::Attack(Commands, PlayerIndex, Units, AttackId, false);
		}
		Book.LastAttackIds[Index] = -1;
		// At contact (no order) the next Move is sent at once, whatever the last destination was.
		Book.bHasLastMove[Index] = false;
		return false;
	}

	// The enemy an order step hands to Step as EnemyId (GDD D818 Q2 = B: a bodyguard attacks the enemies in the range of the unit). Pure: the caller reads the candidates
	// (ids and positions of the living enemies near the unit) and the attack range of the unit's type; the nearest enemy within Range wins, -1 when none.
	// Range is the attack range in cm measured between the two positions (the C++ binding gives the type's range, TYPES_A_EXPOSER).
	int PickEnemyInRange(const FVector& UnitLocation, float Range, const TArray<int>& EnemyIds, const TArray<FVector>& EnemyLocations)
	{
		int Picked = -1;
		float BestDistance = Range;
		const int Count = Math::Min(EnemyIds.Num(), EnemyLocations.Num());
		for (int Index = 0; Index < Count; Index++)
		{
			const float Distance = (EnemyLocations[Index] - UnitLocation).Size();
			if (Distance <= BestDistance)
			{
				BestDistance = Distance;
				Picked = EnemyIds[Index];
			}
		}
		return Picked;
	}

	// The enemy Step gets as EnemyId, read from the game (HOLUnitScript, TYPES_A_EXPOSER of 1121se): the living enemies within the unit's reach, then PickEnemyInRange.
	// The type's attack range is edge to edge, PickEnemyInRange measures centres: BodiesReach (two bodies of about 60 cm) is added to it (approximation, the C++ combat
	// uses the real radii). -1 when the unit is gone or nobody is in reach.
	int PickEnemyForUnit(UObject WorldContext, int UnitId, const FVector& UnitLocation)
	{
		const float BodiesReach = 120.0;
		const float Reach = HOLUnitScript::GetAttackRange(UnitId) + BodiesReach;
		TArray<int> EnemyIds;
		TArray<FVector> EnemyLocations;
		if (!HOLUnitScript::GetEnemiesNear(UnitId, Reach, EnemyIds, EnemyLocations))
			return -1;
		return PickEnemyInRange(UnitLocation, Reach, EnemyIds, EnemyLocations);
	}

	// One order step of a bodyguard (GDD D818 Q2 = B): a bodyguard WITHOUT an order of the player attacks the enemy picked for it (EnemyId, -1 none), then follows again once the
	// enemy is gone (Step: Decide gives Move again and the Attack memory is reset); one that holds a player order is never interrupted (nothing queued).
	// bPlayerOrderActive: the unit executes an order the player gave it (the caller reads it).
	bool StepBodyguard(UHOLCommandSubsystem Commands, int PlayerIndex, FHOLFollowBook& Book, int UnitId, const FVector& UnitLocation, const FVector& TargetLocation, bool bPlayerOrderActive, int EnemyId)
	{
		if (bPlayerOrderActive)
			return false;
		return Step(Commands, PlayerIndex, Book, UnitId, UnitLocation, TargetLocation, EnemyId >= 0, EnemyId);
	}

	// One step of a follower whose unit and target positions are already read. Returns true while the follow LASTS (the book keeps the entry), false once it is over.
	// 1122i: no order this step (at contact, a player order, an enemy already attacked) is NOT the end: the ally may walk again. Only a manual order (State.bActive false) ends it;
	// the position reads (unit or target gone) end it in StepUnit.
	bool StepFollower(UHOLCommandSubsystem Commands, int PlayerIndex, FHOLFollowBook& Book, int UnitId, const FVector& UnitLocation, const FVector& TargetLocation, bool bPlayerOrderActive, int EnemyId)
	{
		StepBodyguard(Commands, PlayerIndex, Book, UnitId, UnitLocation, TargetLocation, bPlayerOrderActive, EnemyId);
		const int Index = IndexOf(Book, UnitId);
		return Index >= 0 && Book.States[Index].bActive;
	}

	// The step the game calls for a follower: reads the unit, the followed unit and the enemy picked for the unit (ReadUnit, PickEnemyForUnit), then StepBodyguard.
	// False when the unit or its target is gone, or the follow was ended by a manual order (the caller removes the entry); true while it lasts, even when no order was queued this step. An enemy is only looked for when the unit holds no player order.
	bool StepUnit(UObject WorldContext, UHOLCommandSubsystem Commands, int PlayerIndex, FHOLFollowBook& Book, int UnitId, bool bPlayerOrderActive)
	{
		const int Index = IndexOf(Book, UnitId);
		if (Index < 0)
			return false;
		// INTEG-1630: a follow ended by a manual order (bActive false) gets no step at all: the entry is removed without queueing (the step must
		// never queue a Move over the order that just ended the follow, even when the unit reads as idle).
		if (!Book.States[Index].bActive)
			return false;
		FVector UnitLocation;
		FVector TargetLocation;
		const bool bUnitRead = ReadUnit(WorldContext, UnitId, UnitLocation);
		const bool bTargetRead = ReadUnit(WorldContext, Book.TargetIds[Index], TargetLocation);
		if (!bUnitRead || !bTargetRead)
			return false;
		const int EnemyId = bPlayerOrderActive ? -1 : PickEnemyForUnit(WorldContext, UnitId, UnitLocation);
		return StepFollower(Commands, PlayerIndex, Book, UnitId, UnitLocation, TargetLocation, bPlayerOrderActive, EnemyId);
	}

	// GLORFINDEL-V4A (prio:219, follow_short / follow_crowd, dead target case). After StepUnit returned false: true when the follow was LOST (the unit or its target is dead, garrisoned
	// or unknown: the entry is still active), false when a manual order ended it (State.bActive false) or the unit follows nobody. Lets the bridge write one line per lost follow.
	bool EndedByLostUnit(const FHOLFollowBook& Book, int UnitId)
	{
		const int Index = IndexOf(Book, UnitId);
		return Index >= 0 && Book.States[Index].bActive;
	}

	// The meaning of a right click with units selected (D818 Q1 C). Ground, or a unit of the selection itself = Move; an enemy unit = Attack (focus);
	// an ally unit outside the selection = Follow. bTargetIsAlly: same camp or allied by Diplomacy, decided by the caller.
	EHOLRightClickOrder ClassifyRightClick(bool bOnUnit, int TargetId, bool bTargetIsAlly, const TArray<int>& SelectedIds)
	{
		if (!bOnUnit)
			return EHOLRightClickOrder::Move;
		if (!bTargetIsAlly)
			return EHOLRightClickOrder::Attack;
		if (SelectedIds.Contains(TargetId))
			return EHOLRightClickOrder::Move;
		return EHOLRightClickOrder::Follow;
	}

	// The right click of the player: classifies it and, for Follow, makes every selected unit (but the target) a bodyguard of the ally (Begin).
	// Move / Attack: the book is untouched, the caller sends the ordinary order. A new order of a follower ends its follow through OnManualOrder (caller).
	EHOLRightClickOrder ApplyRightClick(FHOLFollowBook& Book, const TArray<int>& SelectedIds, bool bOnUnit, int TargetId, bool bTargetIsAlly)
	{
		const EHOLRightClickOrder Order = ClassifyRightClick(bOnUnit, TargetId, bTargetIsAlly, SelectedIds);
		if (Order == EHOLRightClickOrder::Follow)
		{
			for (int UnitId : SelectedIds)
			{
				if (UnitId != TargetId)
					Begin(Book, UnitId, TargetId, true);
			}
		}
		return Order;
	}
}
