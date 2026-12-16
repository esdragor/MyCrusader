// Patrol order, the script side that EMITS the orders (GDD 7.3, D818 Q-patrol-follow, OrdersPatrolInProgress.md, Auto_Journey_File prio:231 B5).
// No world access: the caller hands over the position it reads at each order step. HOLPatrolRules.as decides (pure); Step sends the attack-move of a leg
// through HOLPlayerOrders:: on the command queue (the same gate and chain as a click). No new EHOLOrderKind: a patrol is a chain of AttackMove legs.
// Not wired yet: the grid case F, the key and the bridge call (AHOLPlayerController) stay to do. Tested in HOLPatrolOrders_Test.as.

struct FHOLPatrolBook
{
	TArray<int> UnitIds;
	TArray<FHOLPatrolState> States;
}

namespace HOLPatrolOrders
{
	int IndexOf(const FHOLPatrolBook& Book, int UnitId)
	{
		for (int Index = 0; Index < Book.UnitIds.Num(); Index++)
		{
			if (Book.UnitIds[Index] == UnitId)
				return Index;
		}
		return -1;
	}

	// The order of the player: patrol from UnitLocation (point A) to Target (point B). Returns false when nothing was queued.
	bool Begin(UHOLCommandSubsystem Commands, int PlayerIndex, FHOLPatrolBook& Book, int UnitId, const FVector& UnitLocation, const FVector& Target)
	{
		const FHOLPatrolState State = HOLPatrolRules::Start(UnitLocation, Target);
		TArray<int> Units;
		Units.Add(UnitId);
		// The first leg goes to B at once (the patrol is queued only when the order was accepted).
		if (!HOLPlayerOrders::AttackMove(Commands, PlayerIndex, Units, HOLPatrolRules::LegTarget(State), false))
			return false;
		const int Index = IndexOf(Book, UnitId);
		if (Index < 0)
		{
			Book.UnitIds.Add(UnitId);
			Book.States.Add(State);
		}
		else
			Book.States[Index] = State;
		return true;
	}

	// One order step: at the end of a leg the unit gets a new attack-move toward the other point. Returns true when an order entered the queue.
	bool Step(UHOLCommandSubsystem Commands, int PlayerIndex, FHOLPatrolBook& Book, int UnitId, const FVector& UnitLocation)
	{
		const int Index = IndexOf(Book, UnitId);
		if (Index < 0)
			return false;
		return Step(Commands, PlayerIndex, Book, UnitId, UnitLocation, false);
	}

	// The step that also knows whether the unit is idle (GLORFINDEL-1330): an idle unit that walked the leg and stopped short of its end turns round too.
	bool Step(UHOLCommandSubsystem Commands, int PlayerIndex, FHOLPatrolBook& Book, int UnitId, const FVector& UnitLocation, bool bIdle)
	{
		FVector LegTarget;
		if (!StepLeg(Book, UnitId, UnitLocation, bIdle, LegTarget))
			return false;
		TArray<int> Units;
		Units.Add(UnitId);
		return HOLPlayerOrders::AttackMove(Commands, PlayerIndex, Units, LegTarget, false);
	}

	// The decision of one order step with no command queue (GLORFINDEL-1345: the same code serves the queue above and a pure client's RPC): true when the unit turned round,
	// OutTarget is then the point of the new leg (the book already holds the new state).
	bool StepLeg(FHOLPatrolBook& Book, int UnitId, const FVector& UnitLocation, bool bIdle, FVector& OutTarget)
	{
		const int Index = IndexOf(Book, UnitId);
		if (Index < 0)
			return false;
		FHOLPatrolState State = Book.States[Index];
		if (!HOLPatrolRules::Advance(State, UnitLocation, HOLPatrolRules::ArriveRadius, bIdle))
		{
			Book.States[Index] = State;
			return false;
		}
		Book.States[Index] = State;
		if (HOLPatrolRules::LegOrder(State) != EHOLPatrolOrder::AttackMove)
			return false;
		OutTarget = HOLPatrolRules::LegTarget(State);
		return true;
	}

	// A manual order of these units ends their patrols. Returns how many patrols REALLY ended (an unknown or already ended one counts 0).
	int EndPatrols(FHOLPatrolBook& Book, const TArray<int>& UnitIds)
	{
		int Ended = 0;
		for (int UnitId : UnitIds)
		{
			const int Index = IndexOf(Book, UnitId);
			if (Index < 0)
				continue;
			FHOLPatrolState State = Book.States[Index];
			if (State.bActive)
				Ended++;
			HOLPatrolRules::OnManualOrder(State);
			Book.States[Index] = State;
		}
		return Ended;
	}
}
