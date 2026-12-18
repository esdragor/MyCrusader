// Patrol order, the wiring between the controller and HOLPatrolOrders.as (GLORFINDEL-1007, p219, D818 Q-patrol-follow, D839).
// No second C++ bridge class: the controller already calls UHOLFollowBridge at every manual order (NativeManualOrder, ~25 sites) and at every Tick (NativeStep);
// HOLFollowBridge.as forwards those two calls here as well (one source for the call sites, no new C++ call). This file holds the patrol book of the local player,
// the begin of patrols from the armed ground click (mode 104, HOLGridGroundClick::Execute) and the order step.
// Still to do in C++ (the lot): the grid case F that ARMS mode 104 (EHOLGridCommandKind / EHOLGridCommand Patrol, HOLCommandGridAction::Decide, cell label).
// The step runs on the authority (single player, host) through the command queue, and on a pure client through the routed attack-move RPC (CollectLegs, GLORFINDEL-1345, no C++).

class UHOLPatrolBookHolder : UScriptWorldSubsystem
{
	UPROPERTY()
	FHOLPatrolBook Book;
	// The next time the step may run (4 Hz, not every Tick).
	UPROPERTY()
	float NextStepSeconds = 0.f;
}

namespace HOLPatrolBridge
{
	const float StepPeriodSeconds = 0.25f;

	// Begins a patrol for each unit (Positions is parallel to UnitIds: the unit's point A) toward Target. Returns how many patrols began.
	int BeginMany(UHOLCommandSubsystem Commands, int PlayerIndex, FHOLPatrolBook& Book, const TArray<int>& UnitIds, const TArray<FVector>& Positions, const FVector& Target)
	{
		int Begun = 0;
		for (int Index = 0; Index < UnitIds.Num() && Index < Positions.Num(); Index++)
		{
			if (HOLPatrolOrders::Begin(Commands, PlayerIndex, Book, UnitIds[Index], Positions[Index], Target))
				Begun++;
		}
		return Begun;
	}

	// One order step on facts handed over (Positions and bAlive are parallel to Book.UnitIds). A unit that is gone, or whose patrol ended, leaves the book.
	// Returns how many orders entered the queue.
	int StepWith(UHOLCommandSubsystem Commands, int PlayerIndex, FHOLPatrolBook& Book, const TArray<FVector>& Positions, const TArray<bool>& bAlive)
	{
		TArray<bool> NoIdleFact;
		return StepWith(Commands, PlayerIndex, Book, Positions, bAlive, NoIdleFact);
	}

	// The armed click of mode 104: the first leg goes by the ordinary routed attack-move (the RPC of a client, the end of a Follow by NativeManualOrder), then each unit
	// that has a place is registered (point A = where it stands now). False when nothing was sent.
	bool BeginFromClick(AHOLPlayerController Controller, const TArray<int>& UnitIds, const FVector& Target)
	{
		UHOLPatrolBookHolder Holder = UHOLPatrolBookHolder::Get();
		if (Holder == nullptr || UnitIds.Num() == 0)
			return false;
		TArray<FVector> Places;
		for (int Index = 0; Index < UnitIds.Num(); Index++)
		{
			FVector Place;
			if (!HOLUnitScript::GetUnitLocation(UnitIds[Index], Place))
				Place = Target;
			Places.Add(Place);
		}
		if (!HOLControllerCommand::RequestAttackMoveUnits(Controller, UnitIds, Target.X, Target.Y, false))
			return false;
		for (int Index = 0; Index < UnitIds.Num(); Index++)
		{
			const FHOLPatrolState State = HOLPatrolRules::Start(Places[Index], Target);
			const int At = HOLPatrolOrders::IndexOf(Holder.Book, UnitIds[Index]);
			if (At < 0)
			{
				Holder.Book.UnitIds.Add(UnitIds[Index]);
				Holder.Book.States.Add(State);
			}
			else
				Holder.Book.States[At] = State;
		}
		HOLScriptLog::LogDisplay(n"LogHOLMatch", f"PatrolBridge: patrol started, {UnitIds.Num()} units toward ({Target.X}, {Target.Y})");
		return true;
	}

	// The step for a PURE CLIENT (GLORFINDEL-1345, prio:231): no command subsystem here, so the turned-round legs are handed back (OutUnitIds[i] goes to OutTargets[i])
		// and the caller sends them by the routed attack-move (RPC). Same facts as StepWith. Returns how many legs were collected.
		int CollectLegs(FHOLPatrolBook& Book, const TArray<FVector>& Positions, const TArray<bool>& bAlive, const TArray<bool>& bIdle, TArray<int>& OutUnitIds, TArray<FVector>& OutTargets)
		{
			int Collected = 0;
			for (int Index = Book.UnitIds.Num() - 1; Index >= 0; Index--)
			{
				const bool bGone = Index >= Positions.Num() || Index >= bAlive.Num() || !bAlive[Index];
				if (bGone || !Book.States[Index].bActive)
				{
					Book.UnitIds.RemoveAt(Index);
					Book.States.RemoveAt(Index);
					continue;
				}
				const bool bUnitIdle = Index < bIdle.Num() && bIdle[Index];
				FVector Leg;
				if (HOLPatrolOrders::StepLeg(Book, Book.UnitIds[Index], Positions[Index], bUnitIdle, Leg))
				{
					OutUnitIds.Add(Book.UnitIds[Index]);
					OutTargets.Add(Leg);
					Collected++;
				}
			}
			return Collected;
		}

		// The step with the idle fact of each unit (GLORFINDEL-1330 ; bIdle is parallel to Positions, a missing entry reads as not idle).
	int StepWith(UHOLCommandSubsystem Commands, int PlayerIndex, FHOLPatrolBook& Book, const TArray<FVector>& Positions, const TArray<bool>& bAlive, const TArray<bool>& bIdle)
	{
		int Issued = 0;
		for (int Index = Book.UnitIds.Num() - 1; Index >= 0; Index--)
		{
			const bool bGone = Index >= Positions.Num() || Index >= bAlive.Num() || !bAlive[Index];
			if (bGone || !Book.States[Index].bActive)
			{
				Book.UnitIds.RemoveAt(Index);
				Book.States.RemoveAt(Index);
				continue;
			}
			const bool bUnitIdle = Index < bIdle.Num() && bIdle[Index];
			if (HOLPatrolOrders::Step(Commands, PlayerIndex, Book, Book.UnitIds[Index], Positions[Index], bUnitIdle))
				Issued++;
		}
		return Issued;
	}

	// The controller's Tick (through HOLFollowBridge.as Step): the order step of every patrolling unit of the local player.
	void StepAll(AHOLPlayerController Controller, int PlayerIndex)
	{
		UHOLPatrolBookHolder Holder = UHOLPatrolBookHolder::Get();
		if (Holder == nullptr || Holder.Book.UnitIds.Num() == 0)
			return;
		const float Now = Gameplay::GetTimeSeconds();
		if (Now < Holder.NextStepSeconds)
			return;
		Holder.NextStepSeconds = Now + StepPeriodSeconds;
		UHOLCommandSubsystem Commands = HOLCommandScript::GetCommands();
		const bool bAuthority = Controller.HasAuthority();
		if (bAuthority && Commands == nullptr)
			return;
		TArray<FVector> Positions;
		TArray<bool> bAlive;
		TArray<bool> bIdle;
		for (int Index = 0; Index < Holder.Book.UnitIds.Num(); Index++)
		{
			FVector Place;
			const bool bFound = HOLUnitScript::GetUnitLocation(Holder.Book.UnitIds[Index], Place);
			Positions.Add(Place);
			bAlive.Add(bFound);
			bIdle.Add(bFound && HOLUnitScript::IsUnitIdle(Holder.Book.UnitIds[Index]));
		}
		if (bAuthority)
		{
			StepWith(Commands, PlayerIndex, Holder.Book, Positions, bAlive, bIdle);
			return;
		}
		// A pure client (GLORFINDEL-1345): the legs go to the server by the routed attack-move (RPC). That call is a manual order, which ends the patrol of the unit
		// (RequestAttackMove -> NativeManualOrder -> OnManualOrder): the state of each unit is put back after its leg is sent.
		TArray<int> LegUnits;
		TArray<FVector> LegTargets;
		CollectLegs(Holder.Book, Positions, bAlive, bIdle, LegUnits, LegTargets);
		for (int Leg = 0; Leg < LegUnits.Num(); Leg++)
		{
			const int At = HOLPatrolOrders::IndexOf(Holder.Book, LegUnits[Leg]);
			if (At < 0)
				continue;
			const FHOLPatrolState Saved = Holder.Book.States[At];
			TArray<int> One;
			One.Add(LegUnits[Leg]);
			HOLControllerCommand::RequestAttackMoveUnits(Controller, One, LegTargets[Leg].X, LegTargets[Leg].Y, false);
			HOLScriptLog::LogDisplay(n"LogHOLMatch", f"PatrolBridge: leg sent by RPC, unit #{LegUnits[Leg]} toward ({LegTargets[Leg].X}, {LegTargets[Leg].Y})");
			const int After = HOLPatrolOrders::IndexOf(Holder.Book, LegUnits[Leg]);
			if (After >= 0)
				Holder.Book.States[After] = Saved;
		}
	}

	// Any manual order of these units ends their patrol (the same call sites as the end of a Follow).
	void OnManualOrder(const TArray<int>& UnitIds)
	{
		UHOLPatrolBookHolder Holder = UHOLPatrolBookHolder::Get();
		if (Holder == nullptr || Holder.Book.UnitIds.Num() == 0)
			return;
		const int Ended = HOLPatrolOrders::EndPatrols(Holder.Book, UnitIds);
		if (Ended > 0)
			HOLScriptLog::LogDisplay(n"LogHOLMatch", f"PatrolBridge: manual order ended the patrol of {Ended} units");
	}
}
