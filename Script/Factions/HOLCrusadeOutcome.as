// Templar crusade outcome (GDD 13.7, D963, D90 / D91): the SCRIPT side of "a successful crusade" — the server detects that the announced
// target was taken or destroyed and pays the slot its glory rank and gold through the one C++ door
// (UHOLCrusadeSubsystem::NoteMainCallSuccessForSlot, which also ends the crusade). The failure by the delay is the C++ AdvanceSeconds's
// (Q-crusade-delai, default 300 s): it ends the crusade with no gain and no script call. The Lay Brother's +15 % (D1028) reads IsCrusading in
// C++ (HOLGatherProcessor.cpp:1130) and falls the moment the success (or the delay) ends the crusade.
// TargetTaken is a pure rule, tested in HOLCrusadeOutcome_Test.as. TickOutcomes is the server tick, called once per second from the RPC
// actor's authority Tick (Script/Net/HOLRpcPlayer.as); the holder keeps the last second checked so the eight actors do not rescan the world.

class UHOLCrusadeOutcomeHolder : UScriptWorldSubsystem
{
	UPROPERTY()
	int LastCheckSecond = -1;
	// prio:21: the slots (bit per slot) that were on a crusade at the last check: a crusade that ended unpaid is a failure.
	UPROPERTY()
	int CrusadingMask = 0;
}

// How a crusade of the main call ENDS (GDD 13.7, D88 / D138, prio:21): the rule's answer, one source (ResolveEnd). Success: moderate XP to the
// hero (a feat of arms, D05, even if he did not follow) and the NORMAL cooldown. Failure (the delay is over): Disillusion (a morale malus)
// and the LONG cooldown, no XP.
struct FHOLCrusadeEnd
{
	bool bDisillusion = false;
	int DisillusionSeconds = 0;
	int CooldownSeconds = 0;
	int HeroXP = 0;
}

namespace HOLCrusadeOutcome
{
	const int MaxSlots = 8; // FHOLMatchConfig::MaxSlots (HOLRpcPlayer.as's HOLRpcSlots, a file constant not visible here)

	const int EndNone = 0;
	const int EndSuccess = 1;
	const int EndFailure = 2;

	// The values are absent from the GDD (Retours\Q-croisade-fin-1445.md): code defaults behind cvars, one line each to change.
	const FConsoleVariable CVar_FailCooldownSeconds("hol.Crusade.FailCooldownSeconds", 600); // the LONG cooldown after a failure (normal: HOLRpc::CrusadeMainCooldownSeconds)
	const FConsoleVariable CVar_DisillusionSeconds("hol.Crusade.DisillusionSeconds", 120); // the morale malus after a failure
	const FConsoleVariable CVar_DisillusionRadiusCm("hol.Crusade.DisillusionRadiusCm", 6000); // around the slot's main centre
	const FConsoleVariable CVar_SuccessHeroXP("hol.Crusade.SuccessHeroXP", 225); // the XP of a success (D1070, 2026-12-18: 225; one duel won = 150)

	// How the crusade of a slot ended, from what the server tick saw: it was on at the last tick (WasCrusading), it is on now (IsCrusading),
	// and the success door paid it this tick (bPaidThisTick). Ended and paid = success; ended unpaid = failure (the delay of 300 s, or the
	// column dead); anything else = no end.
	int ClassifyEnd(bool WasCrusading, bool IsCrusading, bool bPaidThisTick)
	{
		if (bPaidThisTick)
			return EndSuccess;
		if (WasCrusading && !IsCrusading)
			return EndFailure;
		return EndNone;
	}

	FHOLCrusadeEnd ResolveEnd(bool Succeeded, int NormalCooldownSeconds)
	{
		FHOLCrusadeEnd End;
		if (Succeeded)
		{
			End.CooldownSeconds = NormalCooldownSeconds;
			End.HeroXP = Math::Max(CVar_SuccessHeroXP.GetInt(), 0);
		}
		else
		{
			End.bDisillusion = true;
			End.DisillusionSeconds = Math::Max(CVar_DisillusionSeconds.GetInt(), 1);
			End.CooldownSeconds = Math::Max(CVar_FailCooldownSeconds.GetInt(), NormalCooldownSeconds + 1);
		}
		return End;
	}

	// The server side of the end (authority): the Disillusion lands on the slot's units around its main centre (the one morale door, the
	// processor lays it), and the long cooldown is written where the client reads it (the replicated PowerCooldownEndMs, index 7).
	// NOT DONE, doors missing in C++ (TYPES_A_EXPOSER): the hero XP of a success (UHOLHeroSubsystem::AddXP is not a UFUNCTION) and the
	// C++ main cooldown of the failure (UHOLCrusadeSubsystem::LaunchMain is not a UFUNCTION: the gate of CallMainForSlot stays at the normal 300 s).
	// The two C++ doors of the end (FARAMIR-1530): the hero XP of a success (UHOLHeroSubsystem::AwardCrusadeXP) and the failure's LONG cooldown written into
	// the C++ gate of the main call (UHOLCrusadeSubsystem::StartMainCooldownForSlot), so a direct hol.Crusade.Call cannot pass after 300 s.
	void ApplyDoors(int Slot, const FHOLCrusadeEnd& End)
	{
		if (End.HeroXP > 0)
		{
			UHOLHeroSubsystem Heroes = UHOLHeroSubsystem::Get();
			if (Heroes != nullptr)
				Heroes.AwardCrusadeXP(Slot, End.HeroXP);
		}
		if (End.bDisillusion)
		{
			UHOLCrusadeSubsystem Crusade = UHOLCrusadeSubsystem::Get();
			if (Crusade != nullptr)
				Crusade.StartMainCooldownForSlot(Slot, End.CooldownSeconds);
		}
	}

	// ARWEN-2350b: where the Disillusion falls: around the slot's main centre (CVar_DisillusionRadiusCm). A slot that has NO main centre (its forum is gone, bHasCentre false)
	// has no place: the malus is not laid at the map origin (0, 0).
	// STUB (red first): always a place; the correction returns Summary.bHasCentre.
	bool DisillusionPlace(const FHOLAISummary& Summary, FVector& Place)
	{
		Place = Summary.CentreLocation;
		return true;
	}

	void ApplyEnd(UObject Context, int Slot, bool Succeeded)
	{
		const FHOLCrusadeEnd End = ResolveEnd(Succeeded, HOLRpc::CrusadeMainCooldownSeconds());
		ApplyDoors(Slot, End);
		if (End.bDisillusion)
		{
			const FHOLAISummary Summary = HOLAISummary::ReadAISummary(Slot);
			FVector Place;
			if (DisillusionPlace(Summary, Place))
				HOLMorale::ApplyEffectAround(Context, HOLMoraleTable::Demoralised, int(Place.X), int(Place.Y), Slot,
					End.DisillusionSeconds * 1000, CVar_DisillusionRadiusCm.GetInt());
			AHOLGameState State = Cast<AHOLGameState>(Gameplay::GetGameState());
			HOLRpc::NoteCrusadeCall(State, Slot, int(Gameplay::GetTimeSeconds() * 1000.0), End.CooldownSeconds);
		}
		const FString Kind = Succeeded ? "success" : "failure";
		Log(n"LogHOLMatch", f"Crusade: slot {Slot} crusade ended: {Kind}, disillusion {End.bDisillusion} {End.DisillusionSeconds} s, cooldown {End.CooldownSeconds} s, hero XP {End.HeroXP}");
	}

	// True when the point Target lies inside the footprint of Building (the BuildingTypes row's, 1200 x 1200 when the row is missing):
	// the same geometry as HOLRpc::CrusadeTargetBuilding (the target is a point inside an enemy building, D1033).
	bool HoldsPoint(const FHOLAIBuilding& Building, const FVector& Target)
	{
		FVector2D Footprint = FVector2D(1200.0, 1200.0);
		FHOLBuildingTypeRow Row;
		if (HOLBuildingType::FindRow(Building.TypeName, Row))
			Footprint = Row.Footprint;
		const double DeltaX = Target.X - Building.Location.X;
		const double DeltaY = Target.Y - Building.Location.Y;
		return Math::Abs(DeltaX) <= Footprint.X * 0.5 && Math::Abs(DeltaY) <= Footprint.Y * 0.5;
	}

	// The buildings that still STAND: a fallen main forum (in ruin or rising again, D351: inert and unbreakable) stays in the world as an
	// actor owned by its slot, "Finished", but it holds nothing any more — the crusade that brought it down has taken its target (BUG-CROISADE-1520).
	// Without this the target stays "held" for the whole ruin and rebuilding, and TickOutcomes never pays the crusade.
	// A building is the fallen forum's when its owner's forum is down and the building stands at that forum's centre (within 100 cm, as
	// HOLAIOrders.cpp names a building by its ground point).
	TArray<FHOLAIBuilding> StandingBuildings(const TArray<FHOLAIBuilding>& Buildings, const TArray<FHOLAIForum>& Forums)
	{
		TArray<FHOLAIBuilding> Standing;
		for (int Index = 0; Index < Buildings.Num(); Index++)
		{
			const FHOLAIBuilding& Building = Buildings[Index];
			bool bFallen = false;
			for (int ForumIndex = 0; ForumIndex < Forums.Num() && !bFallen; ForumIndex++)
			{
				const FHOLAIForum& Forum = Forums[ForumIndex];
				bFallen = Forum.bDown && Forum.bHasLocation && Forum.Slot == Building.OwnerPlayer
					&& Math::Abs(Forum.Location.X - Building.Location.X) <= 100.0 && Math::Abs(Forum.Location.Y - Building.Location.Y) <= 100.0;
			}
			if (!bFallen)
				Standing.Add(Building);
		}
		return Standing;
	}

	// True when the crusade target of Slot is taken or destroyed: no building of another slot stands at the target any longer (destroyed),
	// or a building of Slot itself now stands there (taken). False while another slot's building still holds the target point.
	bool TargetTaken(int Slot, const FVector& Target, const TArray<FHOLAIBuilding>& Buildings)
	{
		for (int Index = 0; Index < Buildings.Num(); Index++)
		{
			const FHOLAIBuilding& Building = Buildings[Index];
			if (!HoldsPoint(Building, Target))
				continue;
			return Building.OwnerPlayer == Slot;
		}
		return true;
	}

	// The server tick (one per second): for each crusading slot whose announced target is taken or destroyed, the success door pays the
	// slot and ends the crusade (the +15 % falls, D1028). A slot without an announced target is never judged.
	void TickOutcomes()
	{
		UHOLCrusadeSubsystem Crusade = UHOLCrusadeSubsystem::Get();
		if (Crusade == nullptr)
			return;
		UHOLCrusadeOutcomeHolder Holder = UHOLCrusadeOutcomeHolder::Get();
		if (Holder == nullptr)
			return;
		const int Whole = int(Gameplay::GetTimeSeconds());
		if (Whole <= Holder.LastCheckSecond)
			return;
		Holder.LastCheckSecond = Whole;

		TArray<FHOLAIBuilding> Buildings;
		TArray<FHOLAIForum> Forums;
		for (int Slot = 0; Slot < MaxSlots; Slot++)
		{
			const FHOLAISummary Summary = HOLAISummary::ReadAISummary(Slot);
			for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
				Buildings.Add(Summary.Buildings[Index]);
			if (Summary.bHasOwnForum)
				Forums.Add(Summary.OwnForum);
		}
		Buildings = StandingBuildings(Buildings, Forums);
		for (int Slot = 0; Slot < MaxSlots; Slot++)
		{
			const int Bit = 1 << Slot;
			const bool bWas = (Holder.CrusadingMask & Bit) != 0;
			bool bPaid = false;
			FVector Target = FVector(0.0, 0.0, 0.0);
			if (Crusade.IsCrusadingSlot(Slot) && Crusade.GetCallTarget(Slot, Target) && TargetTaken(Slot, Target, Buildings))
			{
				int Ranks = 0;
				int Gold = 0;
				bPaid = Crusade.NoteMainCallSuccessForSlot(Slot, HOLRpc::CrusadeMainCallGold(), Ranks, Gold);
				if (bPaid)
					Log(n"LogHOLMatch", f"Crusade: slot {Slot} crusade succeeded: target taken at ({int(Target.X)}, {int(Target.Y)}), glory rank {Ranks}, gold {Gold}");
			}
			const bool bIs = Crusade.IsCrusadingSlot(Slot);
			Holder.CrusadingMask = bIs ? (Holder.CrusadingMask | Bit) : (Holder.CrusadingMask & ~Bit);
			// prio:21: the end of the crusade (success paid above, or failure: the delay of 300 s is over / the column is dead).
			const int End = ClassifyEnd(bWas, bIs, bPaid);
			if (End != EndNone)
				ApplyEnd(Holder, Slot, End == EndSuccess);
		}
	}
}
