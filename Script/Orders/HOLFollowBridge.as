// The C++ controller's call into the Follow rule (GLORFINDEL-1121sk, D839). UHOLFollowBridge (Source/HeroesOfLiberty/Player/HOLFollowBridge.h) finds this class
// from AHOLPlayerController (OrderAt: right click on an ally; Tick: the order step). Envelopes only: each override is a call of HOLFollowOrders.as, the single source.
// bPlayerOrderActive is read from HOLUnitScript::IsUnitIdle (GLORFINDEL-1600: empty move queue + Activity Idle). Compiled and wired.
class UHOLFollowBridgeScript : UHOLFollowBridge
{
	// GLORFINDEL-0937 (diagnostic, prio 215): one line per client session, never per Step.
	bool bStepNetLogged = false;
	// FARAMIR-1950 (prio:47): the wall-clock cost of the follower loop, one line per 5 s window (HOLFollowCost.as).
	FHOLFollowCostMeter CostMeter;

	UFUNCTION(BlueprintOverride)
	bool RightClickOnUnit(AHOLPlayerController Controller, TArray<int> Selected, int TargetId, bool bTargetIsAlly)
	{
		UHOLFollowBookHolder Holder = UHOLFollowBookHolder::Get();
		if (Holder == nullptr)
			return false;
		const bool bFollow = HOLFollowOrders::ApplyRightClick(Holder.Book, Selected, true, TargetId, bTargetIsAlly) == EHOLRightClickOrder::Follow;
		// One line per EVENT (never per Step): a literal text for waitlog.
		if (bFollow)
			HOLScriptLog::LogDisplay(n"LogHOLMatch", f"FollowBridge: follow started, {Selected.Num()} units follow #{TargetId}");
		return bFollow;
	}

	UFUNCTION(BlueprintOverride)
	void ManualOrder(TArray<int> UnitIds)
	{
		// GLORFINDEL-1007 (p219): the same manual orders end a patrol (HOLPatrolBridge.as).
		HOLPatrolBridge::OnManualOrder(UnitIds);
		UHOLFollowBookHolder Holder = UHOLFollowBookHolder::Get();
		if (Holder == nullptr)
			return;
		const int Ended = HOLFollowOrders::EndFollows(Holder.Book, UnitIds);
		// Only when a follow really ended (the manual order of a unit that follows nobody stays silent).
		if (Ended > 0)
			HOLScriptLog::LogDisplay(n"LogHOLMatch", f"FollowBridge: manual order ended the follow of {Ended} units");
	}

	UFUNCTION(BlueprintOverride)
	void Step(AHOLPlayerController Controller, int PlayerIndex)
	{
		// GLORFINDEL-1007 (p219): the patrols of the local player step from the same Tick call (HOLPatrolBridge.as).
		HOLPatrolBridge::StepAll(Controller, PlayerIndex);
		UHOLFollowBookHolder Holder = UHOLFollowBookHolder::Get();
		if (Holder == nullptr || Holder.Book.UnitIds.Num() == 0)
			return;
		// 4 to 5 Hz, not every Tick (Auto_Journey_File l.157): the slot is taken only when there is a follower to step.
		if (!HOLFollowOrders::ConsumeStepSlot(Holder.Book, Gameplay::GetTimeSeconds()))
			return;
		UHOLCommandSubsystem Commands = HOLCommandScript::GetCommands();
		// GLORFINDEL-0947 (prio:215): a pure client has no authority: its orders go to the server by RPC (Book.NetController), whatever its local subsystem is.
		Holder.Book.NetController = Controller.HasAuthority() ? nullptr : Controller;
		if (Commands == nullptr && Holder.Book.NetController == nullptr)
			return;
		// GLORFINDEL-0937: the hypothesis (REVUE-1122 gênant 4) is that on a network client this Step queues Move / Attack in the LOCAL subsystem (HOLPlayerOrders::Move -> IssueMovePlayer, no RPC).
		// One line when the first follower is stepped: authority false + local true = a pure client whose orders never reach the server.
		if (!bStepNetLogged)
		{
			bStepNetLogged = true;
			const FString OrdersRoute = Holder.Book.NetController != nullptr ? FString("RPC to the server") : FString("local queue");
			HOLScriptLog::LogDisplay(n"LogHOLMatch", f"FollowBridge: Step first run, authority={Controller.HasAuthority()} local={Controller.IsLocalController()} followers={Holder.Book.UnitIds.Num()} orders={OrdersRoute}");
		}
		// FARAMIR-1950 (prio:47): the wall seconds of the whole follower loop below, read from the C++ clock (HOLScriptLog::WallSeconds); one "FollowCost: wall window" line per 5 s window.
		const double CostStart = HOLScriptLog::WallSeconds();
		const int FollowersThisStep = Holder.Book.UnitIds.Num();
		// Backwards: a finished follow (unit or target gone, or ended by a manual order; StepUnit true = it lasts, even with no order this step) is removed from the book while iterating.
		for (int Index = Holder.Book.UnitIds.Num() - 1; Index >= 0; Index--)
		{
			const int UnitId = Holder.Book.UnitIds[Index];
			const bool bPlayerOrderActive = !HOLUnitScript::IsUnitIdle(UnitId);
			if (HOLFollowOrders::StepUnit(Controller, Commands, PlayerIndex, Holder.Book, UnitId, bPlayerOrderActive))
				continue;
			// GLORFINDEL-V4A (prio:219, dead target): one line per LOST follow (the unit or its target is dead, garrisoned or gone), never for a manual end (that one has its own line); a literal text for waitlog.
			if (HOLFollowOrders::EndedByLostUnit(Holder.Book, UnitId))
				HOLScriptLog::LogDisplay(n"LogHOLMatch", f"FollowBridge: follow lost, unit #{UnitId} or its target #{Holder.Book.TargetIds[Index]} is gone");
			Holder.Book.UnitIds.RemoveAt(Index);
			Holder.Book.TargetIds.RemoveAt(Index);
			Holder.Book.States.RemoveAt(Index);
			Holder.Book.LastAttackIds.RemoveAt(Index);
			Holder.Book.LastMoveTargets.RemoveAt(Index);
			Holder.Book.bHasLastMove.RemoveAt(Index);
			Holder.Book.StepsSinceMove.RemoveAt(Index);
		}
		const double CostEnd = HOLScriptLog::WallSeconds();
		HOLFollowCost::Record(CostMeter, CostEnd, CostEnd - CostStart, FollowersThisStep);
		if (HOLFollowCost::WindowDue(CostMeter, CostEnd))
			HOLScriptLog::LogDisplay(n"LogHOLMatch", HOLFollowCost::TakeLine(CostMeter, CostEnd));
	}
}
