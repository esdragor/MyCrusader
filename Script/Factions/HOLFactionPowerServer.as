// S4-a: the SERVER part of a faction power cast, ONE source called by the RPC ServerCastFactionPower (the player's order, after its sender check) and by
// the AI brain (HOLAIBrain::ThinkPowers): the same rule (HOLFactionPowerCast::Decide), the same effect (HOLZoneEffect::StartSacredLight), the same
// writes (gauge, cool-down). The AI gets no other path and no discount (D688).
// FARAMIR-1124a (D900, answer C of Q-lumiere-sacree-visee): an aimed cast beyond the range is no longer refused, the hero walks up to the range, then casts.
struct FHOLFactionApproach
{
	bool bNeedsWalk = false;
	FVector StopPoint = FVector(0.0, 0.0, 0.0);
}

// GLORFINDEL-1124e (D900, F3): a cast waiting for its hero to arrive (one per slot). bPaid: the Honor and cool-down were written at the order (hol.Faction.ApproachPays 1).
struct FHOLPendingCast
{
	int Slot = 0;
	int PowerIndex = 0;
	FVector Point = FVector(0.0, 0.0, 0.0);
	bool bPaid = false;
	int ExpireMs = 0;
}

// GLORFINDEL-1124sb (D911): a refusal to tell to the player of Slot (the arrival found the Honor short).
struct FHOLPendingNotice
{
	int Slot = 0;
	int Refusal = 0;
}

// GLORFINDEL-1124f: the casts waiting for their hero (one per slot), read each server tick by TickPendingCasts. A script global cannot be mutable (D900 pass integ-68:
// "Global variable 'PendingCasts' must be const"): the list lives in a world subsystem (UHOLFactionPendingHolder::Get().Pending), as UHOLFollowBookHolder does.
class UHOLFactionPendingHolder : UScriptWorldSubsystem
{
	UPROPERTY()
	TArray<FHOLPendingCast> Pending;

	// GLORFINDEL-1124sb (D911): the refusals found ON ARRIVAL, waiting to be told to their player.
	UPROPERTY()
	TArray<FHOLPendingNotice> Notices;
}

// GLORFINDEL-1124e: the cvar hol.Faction.ApproachPays, default 0 = the Honor is paid on ARRIVAL (nothing before); 1 = paid at the order (Retours/Q-lumiere-sacree-approche.md).
const FConsoleVariable CVar_FactionApproachPays("hol.Faction.ApproachPays", 0);

// FARAMIR-1124b (S2-c, D404): the order Sacred Light hands to the morale bridge (HOLMorale::ClearMalusAround) when the zone is put down.
struct FHOLSacredLightClearOrder
{
	int CenterXCm = 0;
	int CenterYCm = 0;
	int RadiusCm = 0;
	int Slot = 0;
}

namespace HOLFactionPowerServer
{
	// FARAMIR-1124b: the clearing order of a Sacred Light put down at Pose by Slot (centre = the pose, radius = the zone's radius, camp = the caster).
	FHOLSacredLightClearOrder ClearMalusOrderOf(int Slot, const FVector& Pose)
	{
		FHOLSacredLightClearOrder Order;
		Order.CenterXCm = int(Pose.X);
		Order.CenterYCm = int(Pose.Y);
		Order.RadiusCm = HOLZoneEffect::GetSacredLightRadiusCm();
		Order.Slot = Slot;
		return Order;
	}

	// FARAMIR-1124a: the pure rule of the approach. Origin = the hero's place, Point = the aimed point, RangeCm = the cast range. Beyond the range the hero
	// walks and stops (RangeCm - 50) cm from the point on the line to it (in range on arrival, the 50 cm absorb the stop's slack); inside, no walk.
	FHOLFactionApproach ApproachPointOf(const FVector& Origin, const FVector& Point, double RangeCm)
	{
		FHOLFactionApproach Result;
		Result.StopPoint = Origin;
		const double Dx = Point.X - Origin.X;
		const double Dy = Point.Y - Origin.Y;
		const double Distance = Math::Sqrt(Dx * Dx + Dy * Dy);
		if (Distance <= RangeCm || Distance < 1.0)
		{
			return Result;
		}
		const double StopFromPoint = Math::Max(0.0, RangeCm - 50.0);
		const double Walk = Distance - StopFromPoint;
		Result.bNeedsWalk = true;
		Result.StopPoint = FVector(Origin.X + Dx / Distance * Walk, Origin.Y + Dy / Distance * Walk, Origin.Z);
		return Result;
	}

	// GLORFINDEL-1124e: the step of the slot's pending cast. 0 = none pending, 1 = the hero still walks, 2 = arrived (within RangeCm of the aimed point): cast now.
	int PendingStepOf(const TArray<FHOLPendingCast>& Pending, int Slot, const FVector& HeroPlace, double RangeCm)
	{
		for (int Each = 0; Each < Pending.Num(); Each++)
		{
			if (Pending[Each].Slot == Slot)
			{
				const double Dx = Pending[Each].Point.X - HeroPlace.X;
				const double Dy = Pending[Each].Point.Y - HeroPlace.Y;
				return Math::Sqrt(Dx * Dx + Dy * Dy) <= RangeCm ? 2 : 1;
			}
		}
		return 0;
	}

	// GLORFINDEL-1124e: a second aimed cast of the slot replaces its pending one (one per slot).
	void SetPending(TArray<FHOLPendingCast>& Pending, const FHOLPendingCast& Order)
	{
		CancelPending(Pending, Order.Slot);
		Pending.Add(Order);
	}

	// GLORFINDEL-1124e: any new order of the slot's hero cancels its pending cast (the C++ hook that calls this on a hero order is TYPES_A_EXPOSER, see the report).
	void CancelPending(TArray<FHOLPendingCast>& Pending, int Slot)
	{
		for (int Each = Pending.Num() - 1; Each >= 0; Each--)
		{
			if (Pending[Each].Slot == Slot)
			{
				Pending.RemoveAt(Each);
			}
		}
	}

	// GLORFINDEL-1124sc (D909): the rule of the hook. An order of Slot that NAMES the slot's hero (HeroId in OrderedUnitIds) cancels the slot's pending cast; an order that
	// names other units, or no hero (HeroId < 0), leaves it. True when a pending cast was cancelled.
	bool CancelPendingOnOrder(TArray<FHOLPendingCast>& Pending, int Slot, const TArray<int>& OrderedUnitIds, int HeroId)
	{
		if (HeroId < 0 || !OrderedUnitIds.Contains(HeroId))
		{
			return false;
		}
		bool bCancelled = false;
		for (int Each = Pending.Num() - 1; Each >= 0; Each--)
		{
			if (Pending[Each].Slot == Slot)
			{
				Pending.RemoveAt(Each);
				bCancelled = true;
			}
		}
		return bCancelled;
	}

	// GLORFINDEL-1124sc (D909): the hook itself, called by every hero-capable player order of HOLPlayerOrders AFTER it issued its command (BeginApproach's own Move comes
	// BEFORE its SetPending, so it never cancels the cast it starts). No world subsystem (a detached test) = nothing pending = nothing to do.
	void NoteHeroOrder(int Slot, const TArray<int>& OrderedUnitIds)
	{
		UHOLFactionPendingHolder Holder = UHOLFactionPendingHolder::Get();
		if (Holder == nullptr || Holder.Pending.Num() == 0)
		{
			return;
		}
		CancelPendingOnOrder(Holder.Pending, Slot, OrderedUnitIds, HOLHero::GetHeroUnitId(Slot));
	}

	// GLORFINDEL-1124sc (D911): the refusal found AT THE ORDER (BeginApproach) or on arrival is queued as a notice for Slot when it has a text (RefusalNoticeKeyOf). STUB (red).
	bool RaiseRefusalNotice(TArray<FHOLPendingNotice>& Notices, int Slot, int Refusal)
	{
		if (RefusalNoticeKeyOf(Refusal) == "")
		{
			return false;
		}
		FHOLPendingNotice Notice;
		Notice.Slot = Slot;
		Notice.Refusal = Refusal;
		Notices.Add(Notice);
		return true;
	}

	// SAURON-1940 (D1079): a refused Knight's Defi (bCast false) is queued as a notice for its player, through the same list as the power refusals; a cast Defi raises none.
	bool RaiseChallengeRefusal(TArray<FHOLPendingNotice>& Notices, int Slot, bool bCast)
	{
		if (bCast)
		{
			return false;
		}
		return RaiseRefusalNotice(Notices, Slot, HOLFactionPowerCast::RefusalChallenge());
	}

	// SAURON-1940 (D1079): the server's own notice list (the holder TakeNotice reads), for the Defi's refusal in HOLRpcPlayer. No holder (a detached test) = nothing queued.
	void NoteChallengeRefused(int Slot)
	{
		UHOLFactionPendingHolder Holder = UHOLFactionPendingHolder::Get();
		if (Holder != nullptr)
		{
			RaiseChallengeRefusal(Holder.Notices, Slot, false);
		}
	}

	// SAURON-1940 (D1079): a refusal of the PLAYER's direct (in range) cast says why too, as the approached cast and the Reinforcements do. Only the player's path calls it
	// (the AI's casts raise nothing: nobody takes an AI slot's notices).
	void NoteRefusedCast(int Slot, int Refusal)
	{
		UHOLFactionPendingHolder Holder = UHOLFactionPendingHolder::Get();
		if (Holder != nullptr)
		{
			RaiseRefusalNotice(Holder.Notices, Slot, Refusal);
		}
	}

	// GLORFINDEL-1124sc (D911): the refusal of the first notice waiting for Slot in Notices, removed from it (0 = none waiting). TakeNotice reads the holder's list through it.
	int TakeNoticeFrom(TArray<FHOLPendingNotice>& Notices, int Slot)
	{
		for (int Each = 0; Each < Notices.Num(); Each++)
		{
			if (Notices[Each].Slot == Slot)
			{
				const int Refusal = Notices[Each].Refusal;
				Notices.RemoveAt(Each);
				return Refusal;
			}
		}
		return 0;
	}

	// GLORFINDEL-1124sa (D908): the Honor control AT THE ORDER of an approached cast, a pure rule (no write): the decision measured from the aimed point itself (range 0),
	// so the row's Honor, level and cool-down rules apply. Writes nothing: the caller pays (at the order with hol.Faction.ApproachPays 1, else on arrival, D900).
	FHOLFactionPowerDecision ApproachDecisionOf(int Faction, int PowerIndex, int GaugeValue, int CooldownEndMs, int NowMs, const FVector& Point)
	{
		FHOLFactionResource Gauge = HOLFactionResource::Make(GaugeValue, 0, HOLDawnValues::HonorCap());
		return HOLFactionPowerCast::Decide(Faction, PowerIndex, Gauge, CooldownEndMs, NowMs, int(Point.X), int(Point.Y), int(Point.X), int(Point.Y));
	}

	// FARAMIR-1435d: the Reinforcements are found by their row key (never by an index copied from the book).
	bool IsReinforcementsPower(const TArray<FHOLPowerRow>& Rows, int PowerIndex)
	{
		return PowerIndex >= 0 && PowerIndex < Rows.Num() && Rows[PowerIndex].Key == "DawnReinforcements";
	}

	// FARAMIR-1435d: the Reinforcements order, pure (no write). The book's refusals first, then the population (HOLDawnReinforcements::CanCall, ONE rule): the whole squad or
	// nothing, a refusal costs nothing (gauge and cool-down come back as they were). Accepted: the Honor after the spend and the cool-down end, for the caller to write.
	FHOLFactionPowerDecision ReinforcementDecisionOf(const FHOLPowerRow& Row, int GaugeValue, int CooldownEndMs, int NowMs, int Tier, int PopulationUsed, int PopulationCap, int SquadPopulation)
	{
		FHOLFactionPowerDecision Result;
		Result.NewGaugeValue = GaugeValue;
		Result.NewCooldownEndMs = CooldownEndMs;
		const EHOLReinforceResult Check = HOLDawnReinforcements::CanCall(Row, GaugeValue, Math::Max(CooldownEndMs - NowMs, 0), Tier, PopulationUsed, PopulationCap, SquadPopulation);
		if (Check == EHOLReinforceResult::Soon)
		{
			Result.Refusal = HOLFactionPowerCast::RefusalNotCoded();
			return Result;
		}
		if (Check == EHOLReinforceResult::TierLocked)
		{
			Result.Refusal = HOLFactionPowerCast::RefusalTier();
			return Result;
		}
		if (Check == EHOLReinforceResult::Cooling)
		{
			Result.Refusal = HOLFactionPowerCast::RefusalCooldown();
			return Result;
		}
		if (Check == EHOLReinforceResult::ShortOfHonor)
		{
			Result.Refusal = HOLFactionPowerCast::RefusalGaugeShort();
			return Result;
		}
		if (Check == EHOLReinforceResult::PopulationFull)
		{
			Result.Refusal = HOLFactionPowerCast::RefusalPopulation();
			return Result;
		}
		FHOLFactionResource Spent = HOLFactionResource::Make(GaugeValue, 0, HOLDawnValues::HonorCap());
		if (!HOLFactionResource::TrySpend(Spent, Row.Cost))
		{
			Result.Refusal = HOLFactionPowerCast::RefusalGaugeShort();
			return Result;
		}
		Result.bAccepted = true;
		Result.NewGaugeValue = Spent.Value;
		Result.NewCooldownEndMs = HOLGroundAbility::CooldownEndMs(NowMs, Row.CooldownMs);
		return Result;
	}

	// FARAMIR-1435d: the player's Reinforcements order (after the RPC's sender check), at the slot's main centre: reads the REAL tier, population and centre, decides
	// (ReinforcementDecisionOf), then PutDown starts the effect and writes the Honor and the cool-down. False without a state, a main centre or an accepted order.
	bool TryCallReinforcements(int Slot, int PowerIndex)
	{
		AHOLGameState State = Cast<AHOLGameState>(Gameplay::GetGameState());
		if (State == nullptr)
			return false;
		const TArray<FHOLPowerRow> Rows = HOLDawnPowers::Rows();
		if (!IsReinforcementsPower(Rows, PowerIndex) || State.GetSlotFaction(Slot) != int(EHOLFaction::DawnOrder))
			return false;
		FHOLAISummary Summary = HOLAISummary::ReadAISummary(Slot);
		if (!Summary.bHasCentre || !Summary.bHasPopulation)
		{
			Log(n"LogHOLMatch", f"RpcPower: Reinforcements refused for slot {Slot} (no main centre or no population)");
			return false;
		}
		const int NowMs = int(Gameplay::GetTimeSeconds() * 1000.0);
		const int Squad = HOLDawnReinforcements::SquadPopulation(ReinforcementSquadSizeOf(Slot), HOLDawnReinforcements::KnightPopulation());
		const FHOLFactionPowerDecision Decision = ReinforcementDecisionOf(Rows[PowerIndex], State.GetFactionResource(Slot), State.GetPowerCooldownEndMs(Slot, PowerIndex),
			NowMs, State.GetTier(Slot), Summary.PopulationUsed, Summary.PopulationCap, Squad);
		if (!Decision.bAccepted)
		{
			// FARAMIR-1435f: a refused order tells its player why (population, tier, short Honor), as the approached cast does.
			Log(n"LogHOLMatch", f"RpcPower: Reinforcements refused ({Decision.Refusal}) for slot {Slot}");
			UHOLFactionPendingHolder NoticeHolder = UHOLFactionPendingHolder::Get();
			if (NoticeHolder != nullptr)
			{
				RaiseRefusalNotice(NoticeHolder.Notices, Slot, Decision.Refusal);
			}
			return false;
		}
		return PutDown(State, Slot, PowerIndex, Decision, Summary.CentreLocation);
	}

	// FARAMIR-1435f: the squad size of the slot's order, the ONE reader of the hero's picks ("Renforts aguerris" = +1 Knight, HOLDawnReinforcements::SquadSizeForPicks).
	int ReinforcementSquadSizeOf(int Slot)
	{
		TArray<int> Picks;
		const int Count = HOLHero::GetHeroTalentCount(Slot);
		for (int Index = 0; Index < Count; Index++)
		{
			Picks.Add(HOLHero::GetHeroTalentFamily(Slot, Index));
		}
		return HOLDawnReinforcements::SquadSizeForPicks(Picks);
	}

	// FARAMIR-1435d: the writing of an accepted Reinforcements order: the effect FIRST (a failed start costs nothing), then the Honor and the cool-down.
	bool PutDownReinforcements(AHOLGameState State, int Slot, int PowerIndex, const FHOLFactionPowerDecision& Decision, FVector Centre)
	{
		const int SquadSize = ReinforcementSquadSizeOf(Slot);
		const int Squad = HOLDawnReinforcements::SquadPopulation(SquadSize, HOLDawnReinforcements::KnightPopulation());
		const int AnnounceMs = int(HOLDawnReinforcements::AnnounceSeconds() * 1000.0f);
		FHOLAISummary Summary = HOLAISummary::ReadAISummary(Slot);
		if (!HOLZoneEffect::StartReinforcements(Slot, Centre, SquadSize, Squad, Summary.PopulationCap, AnnounceMs))
		{
			Log(n"LogHOLMatch", f"RpcPower: Reinforcements not started for slot {Slot} (no world, subsystem or slot)");
			return false;
		}
		State.SetFactionResource(Slot, Decision.NewGaugeValue);
		State.SetPowerCooldownEndMs(Slot, PowerIndex, Decision.NewCooldownEndMs);
		// FARAMIR-1036: the client read of the light column (arrival in match ms + centre in cm), the slot's replicated mirror.
		HOLDawnReinforcements::NoteCall(State, Slot, int(Centre.X), int(Centre.Y), int(Gameplay::GetTimeSeconds() * 1000.0) + AnnounceMs);
		Log(n"LogHOLMatch", f"RpcPower: Reinforcements called by slot {Slot} at ({int(Centre.X)}, {int(Centre.Y)}), Honor now {Decision.NewGaugeValue}");
		return true;
	}

	// GLORFINDEL-1124sb (D911): the text key of the notice a refusal raises ("" = none). Only the short Honor gauge speaks for now.
	FString RefusalNoticeKeyOf(int Refusal)
	{
		if (Refusal == HOLFactionPowerCast::RefusalGaugeShort())
		{
			return "PowerRefusedHonor";
		}
		// FARAMIR-1435f: the Reinforcements' own refusals speak too (the whole squad or nothing, the tier of the power).
		if (Refusal == HOLFactionPowerCast::RefusalPopulation())
		{
			return "PowerRefusedPopulation";
		}
		if (Refusal == HOLFactionPowerCast::RefusalTier())
		{
			return "PowerRefusedTier";
		}
		// SAURON-1940 (D1079): a power cast while its cool-down runs, and a refused Knight's Defi, speak too.
		if (Refusal == HOLFactionPowerCast::RefusalCooldown())
		{
			return "PowerRefusedCooldown";
		}
		if (Refusal == HOLFactionPowerCast::RefusalChallenge())
		{
			return "PowerRefusedChallenge";
		}
		return "";
	}

	// GLORFINDEL-1124sb (D911): the notice text of a refusal, in the current language (table HOLFactionSlot, EN / JA in Game.po); empty when the refusal raises none.
	FText RefusalNoticeTextOf(int Refusal)
	{
		if (RefusalNoticeKeyOf(Refusal) == "PowerRefusedHonor")
		{
			return NSLOCTEXT("HOLFactionSlot", "PowerRefusedHonor", "Honneur insuffisant");
		}
		if (RefusalNoticeKeyOf(Refusal) == "PowerRefusedPopulation")
		{
			return NSLOCTEXT("HOLFactionSlot", "PowerRefusedPopulation", "Pas assez de place pour toute l'escouade");
		}
		if (RefusalNoticeKeyOf(Refusal) == "PowerRefusedTier")
		{
			return NSLOCTEXT("HOLFactionSlot", "PowerRefusedTier", "Palier insuffisant");
		}
		if (RefusalNoticeKeyOf(Refusal) == "PowerRefusedCooldown")
		{
			return NSLOCTEXT("HOLFactionSlot", "PowerRefusedCooldown", "Pouvoir en recharge");
		}
		if (RefusalNoticeKeyOf(Refusal) == "PowerRefusedChallenge")
		{
			return NSLOCTEXT("HOLFactionSlot", "PowerRefusedChallenge", "Défi du Chevalier impossible");
		}
		return FText::FromString("");
	}

	// GLORFINDEL-1124sb (D911): the refusal of the first notice waiting for Slot, removed from the list (0 = none waiting). The owner's RPC actor sends it to its client.
	int TakeNotice(int Slot)
	{
		UHOLFactionPendingHolder Holder = UHOLFactionPendingHolder::Get();
		if (Holder == nullptr)
		{
			return 0;
		}
		return TakeNoticeFrom(Holder.Notices, Slot);
	}

	// GLORFINDEL-1124e (D900): the aimed point is out of range: the hero walks to the stop point of ApproachPointOf, the cast waits for him. Default: the Honor is
	// written on ARRIVAL (nothing before); hol.Faction.ApproachPays 1 writes it at the order. False when no walk is needed or the order is refused.
	bool BeginApproach(AHOLGameState State, int Slot, int PowerIndex, const FVector& Point, const FVector& HeroPlace, int HeroId, int NowMs)
	{
		const FHOLFactionApproach Walk = ApproachPointOf(HeroPlace, Point, double(HOLDawnPowers::SacredLightRangeCm()));
		if (!Walk.bNeedsWalk)
		{
			return false;
		}
		FHOLPendingCast Order;
		Order.Slot = Slot;
		Order.PowerIndex = PowerIndex;
		Order.Point = Point;
		Order.ExpireMs = NowMs + 60000;
		// D908: the Honor (and level, cool-down) is CONTROLLED at the order, whoever pays: a short gauge refuses at once, no walk, nothing pending. Nothing is written here.
		const FHOLFactionPowerDecision Paid = ApproachDecisionOf(State.GetSlotFaction(Slot), PowerIndex, State.GetFactionResource(Slot),
			State.GetPowerCooldownEndMs(Slot, PowerIndex), NowMs, Point);
		if (!Paid.bAccepted)
		{
			Log(n"LogHOLMatch", f"RpcPower: approach refused ({Paid.Refusal}) for slot {Slot} power {PowerIndex}");
			// D911 (GLORFINDEL-1124sc): the refusal AT THE ORDER tells its player too (the RPC actor delivers the notice through TakeNotice).
			UHOLFactionPendingHolder NoticeHolder = UHOLFactionPendingHolder::Get();
			if (NoticeHolder != nullptr)
			{
				RaiseRefusalNotice(NoticeHolder.Notices, Slot, Paid.Refusal);
			}
			return false;
		}
		// The write stays on ARRIVAL by default (D900); hol.Faction.ApproachPays 1 writes it at the order.
		const bool bPayAtOrder = CVar_FactionApproachPays.GetInt() != 0;
		TArray<int> HeroIds;
		HeroIds.Add(HeroId);
		if (!HOLPlayerOrders::Move(HOLCommandScript::GetCommands(), Slot, HeroIds, Walk.StopPoint, false, FVector2D(0.0, 0.0), false))
		{
			return false;
		}
		if (bPayAtOrder)
		{
			State.SetFactionResource(Slot, Paid.NewGaugeValue);
			State.SetPowerCooldownEndMs(Slot, PowerIndex, Paid.NewCooldownEndMs);
			Order.bPaid = true;
		}
		SetPending(UHOLFactionPendingHolder::Get().Pending, Order);
		Log(n"LogHOLMatch", f"RpcPower: slot {Slot} hero {HeroId} walks to ({int(Walk.StopPoint.X)}, {int(Walk.StopPoint.Y)}) to cast power {PowerIndex} at ({int(Point.X)}, {int(Point.Y)}), paid at order: {bPayAtOrder}");
		return true;
	}

	// GLORFINDEL-1124e: called each server tick (HOLRpcPlayer Tick, authority): a pending cast whose hero is in range puts the zone down AT THE CLICKED POINT (the Honor
	// is written ONCE: now, or already at the order when bPaid); a dead hero or an expired cast (60 s) is dropped.
	void TickPendingCasts()
	{
		UHOLFactionPendingHolder Holder = UHOLFactionPendingHolder::Get();
		if (Holder == nullptr || Holder.Pending.Num() == 0)
		{
			return;
		}
		AHOLGameState State = Cast<AHOLGameState>(Gameplay::GetGameState());
		if (State == nullptr)
		{
			return;
		}
		const int NowMs = int(Gameplay::GetTimeSeconds() * 1000.0);
		for (int Each = Holder.Pending.Num() - 1; Each >= 0; Each--)
		{
			const FHOLPendingCast Order = Holder.Pending[Each];
			FVector HeroPlace = FVector(0.0, 0.0, 0.0);
			if (NowMs > Order.ExpireMs || !HeroPlaceOf(Order.Slot, HeroPlace))
			{
				Holder.Pending.RemoveAt(Each);
				continue;
			}
			if (PendingStepOf(Holder.Pending, Order.Slot, HeroPlace, double(HOLDawnPowers::SacredLightRangeCm())) != 2)
			{
				continue;
			}
			Holder.Pending.RemoveAt(Each);
			FHOLFactionPowerDecision Decision;
			if (Order.bPaid)
			{
				Decision.bAccepted = true;
				Decision.NewGaugeValue = State.GetFactionResource(Order.Slot);
				Decision.NewCooldownEndMs = State.GetPowerCooldownEndMs(Order.Slot, Order.PowerIndex);
			}
			else
			{
				FHOLFactionResource Gauge = HOLFactionResource::Make(State.GetFactionResource(Order.Slot), 0, HOLDawnValues::HonorCap());
				const FHOLAimedCastDecision Aimed = HOLFactionPowerCast::DecideAimed(State.GetSlotFaction(Order.Slot), Order.PowerIndex, Gauge,
					State.GetPowerCooldownEndMs(Order.Slot, Order.PowerIndex), NowMs, int(HeroPlace.X), int(HeroPlace.Y), int(Order.Point.X), int(Order.Point.Y));
				Decision.bAccepted = Aimed.bAccepted;
				Decision.Refusal = Aimed.Refusal;
				Decision.NewGaugeValue = Aimed.NewGaugeValue;
				Decision.NewCooldownEndMs = Aimed.NewCooldownEndMs;
			}
			if (!PutDown(State, Order.Slot, Order.PowerIndex, Decision, Order.Point))
			{
				RaiseRefusalNotice(Holder.Notices, Order.Slot, Decision.Refusal);
			}
		}
	}

	// True when the power was put down (the effect started FIRST: a failed start costs nothing, then the gauge and the cool-down are written).
	// GLORFINDEL-1123n: the ONE cast origin of a faction power, for the player AND the AI (it replaces HOLAIPowerCall::OriginOf). A planted banner is the
	// origin; with none planted (it reads (0, 0): the AI never plants one, the player may not have) the origin is the centre of Own, the caller's points:
	// the AI passes its army, the player the points of its units (an empty army: the hero's place, HeroPlaceOf, GLORFINDEL-1123pd;
	// the choice is Retours/Q-sacred-light-values.md). No points: the banner as is.
	FVector CastOriginOf(const FIntPoint& Banner, const TArray<FVector>& Own)
	{
		return CastOriginOf(Banner, Own, false, FVector(0.0, 0.0, 0.0));
	}

	// GLORFINDEL-1123pd: the cast origin with the hero as the LAST resort (banner, else the centre of Own, else the hero when bHeroKnown, else the banner as is).
	FVector CastOriginOf(const FIntPoint& Banner, const TArray<FVector>& Own, bool bHeroKnown, const FVector& HeroPlace)
	{
		if ((Banner.X != 0 || Banner.Y != 0) || (Own.Num() == 0 && !bHeroKnown))
		{
			return FVector(double(Banner.X), double(Banner.Y), 0.0);
		}
		if (Own.Num() == 0)
		{
			return FVector(HeroPlace.X, HeroPlace.Y, 0.0);
		}
		FVector Sum = FVector(0.0, 0.0, 0.0);
		for (int Index = 0; Index < Own.Num(); Index++)
		{
			Sum += Own[Index];
		}
		return FVector(Sum.X / double(Own.Num()), Sum.Y / double(Own.Num()), 0.0);
	}

	// GLORFINDEL-1123pd: where the slot's hero stands (the ONE reader, for the player's cast origin and the AI's banner place); false without a living hero.
	bool HeroPlaceOf(int Slot, FVector&out OutPlace)
	{
		return HOLHero::GetHeroLocation(Slot, OutPlace);
	}

	// FARAMIR-1726 (D1012): the PLAYER's origin is ALWAYS the hero (the 12 m are counted from him, as in the preview: no longer the banner nor the army's centre);
	// without a living hero found, the old origin (CastOriginOf). The AI keeps CastOriginOf (D891). The walk of D900 (hero beyond 1200 cm) is unchanged: it starts from the hero.
	FVector PlayerCastOriginOf(const FIntPoint& Banner, const TArray<FVector>& Own, bool bHeroKnown, const FVector& HeroPlace)
	{
		if (bHeroKnown)
		{
			return FVector(HeroPlace.X, HeroPlace.Y, 0.0);
		}
		return CastOriginOf(Banner, Own, bHeroKnown, HeroPlace);
	}

	// The player's cast (after the RPC's sender check) and the AI's share the ONE origin: CastOriginOf(planted banner, else the centre of the slot's living units).
	bool TryCastPower(int Slot, int PowerIndex, FVector Point)
	{
		// FARAMIR-1435d: the Reinforcements are not aimed (the column stands at the main centre) and have no range: their own order, the click's point is ignored.
		if (IsReinforcementsPower(HOLDawnPowers::Rows(), PowerIndex))
		{
			return TryCallReinforcements(Slot, PowerIndex);
		}
		FHOLAISummary Summary = HOLAISummary::ReadAISummary(Slot);
		TArray<FVector> Own;
		for (int Each = 0; Each < Summary.Army.Num(); Each++)
		{
			if (Summary.Army[Each].Health > 0)
			{
				Own.Add(Summary.Army[Each].Location);
			}
		}
		FVector HeroPlace = FVector(0.0, 0.0, 0.0);
		const bool bHeroKnown = HeroPlaceOf(Slot, HeroPlace);
		const FVector Origin = PlayerCastOriginOf(HOLHero::GetHeroBannerLocation(Slot), Own, bHeroKnown, HeroPlace);
		// D897: the zone is put down AT THE AIMED POINT; the origin only measures the range (HOLFactionPowerCast::DecideAimed, measured here on the server).
		AHOLGameState State = Cast<AHOLGameState>(Gameplay::GetGameState());
		if (State == nullptr)
			return false;
		const int NowMs = int(Gameplay::GetTimeSeconds() * 1000.0);
		FHOLFactionResource Gauge = HOLFactionResource::Make(State.GetFactionResource(Slot), 0, HOLDawnValues::HonorCap());
		const FHOLAimedCastDecision Aimed = HOLFactionPowerCast::DecideAimed(State.GetSlotFaction(Slot), PowerIndex, Gauge,
			State.GetPowerCooldownEndMs(Slot, PowerIndex), NowMs, int(Origin.X), int(Origin.Y), int(Point.X), int(Point.Y));
		// GLORFINDEL-1124e (D900): out of range is no longer a mute refusal: the hero walks up to the range, then casts (TickPendingCasts).
		if (!Aimed.bAccepted && Aimed.Refusal == HOLFactionPowerCast::RefusalOutOfRange() && bHeroKnown)
		{
			const int HeroId = HOLHero::GetHeroUnitId(Slot);
			if (HeroId >= 0 && BeginApproach(State, Slot, PowerIndex, Point, HeroPlace, HeroId, NowMs))
			{
				return true;
			}
		}
		if (!Aimed.bAccepted)
		{
			// SAURON-1940 (D1079): the player is told why (cool-down, short Honor...); RefusalNoticeKeyOf decides which refusals have a text.
			NoteRefusedCast(Slot, Aimed.Refusal);
		}
		FHOLFactionPowerDecision Decision;
		Decision.bAccepted = Aimed.bAccepted;
		Decision.Refusal = Aimed.Refusal;
		Decision.NewGaugeValue = Aimed.NewGaugeValue;
		Decision.NewCooldownEndMs = Aimed.NewCooldownEndMs;
		return PutDown(State, Slot, PowerIndex, Decision, FVector(double(Aimed.PoseXCm), double(Aimed.PoseYCm), Point.Z));
	}

	// GLORFINDEL-1123j: PLACEHOLDER look of the Sacred Light zone (the zone had no drawing at all): a golden debug circle on the ground, the zone's radius, for
	// the zone's duration (both read from the zone constants, HOLZoneEffect::GetSacredLight*). Solo and host only (the debug line lives in the world that casts;
	// a dedicated server draws nothing, a client sees nothing: same limit as the Monk's heal lines). Listed in Placeholders.txt until real art exists.
	void DrawSacredLightPlaceholder(FVector Point)
	{
		const float Radius = float(HOLZoneEffect::GetSacredLightRadiusCm());
		const float Seconds = float(HOLZoneEffect::GetSacredLightDurationMs()) / 1000.f;
		DrawZoneCircles(Point, Radius, Seconds, FLinearColor(1.0, 0.8, 0.1, 1.0));
		Log(n"LogHOLMatch", f"Sacred Light placeholder: golden ring of {int(Radius)} cm for {Seconds} s at ({int(Point.X)}, {int(Point.Y)})");
	}

	// FARAMIR-1329: PLACEHOLDER look of the Blessed Rampart (the effect had no drawing): a golden ring on top of each protected wall segment (the stretch the cast covers,
	// HOLBlessedRampart::HaloCentres) for the protection's duration (HaloSeconds). Same debug-draw model and limits as the Sacred Light ring: solo and host only, nothing
	// on a client or a dedicated server. Listed in Placeholders.txt until real art exists.
	void DrawBlessedRampartPlaceholder(int Slot, FVector Point)
	{
		const TArray<FVector> Centres = HOLBlessedRampart::HaloCentres(HOLBlessedRampart::WallCentresOf(Slot), Point);
		const float Seconds = HOLBlessedRampart::HaloSeconds();
		for (int Each = 0; Each < Centres.Num(); Each++)
		{
			const FVector Top = FVector(Centres[Each].X, Centres[Each].Y, Centres[Each].Z + 250.0);
			System::DrawDebugCircle(Top, 110.f, 32, FLinearColor(1.0, 0.8, 0.1, 1.0), Seconds, 20.f, FVector(1.0, 0.0, 0.0), FVector(0.0, 1.0, 0.0), false);
		}
		Log(n"LogHOLMatch", f"Blessed Rampart placeholder: {Centres.Num()} golden rings for {Seconds} s");
	}
	// GLORFINDEL-1123k: PLACEHOLDER look of the Seal of Light zone (the slowing zone the Monk puts down): pale blue, so it reads apart from the golden Sacred
	// Light; radius and duration read from the zone constants (HOLZoneEffect::GetLightSeal*), never copied. Same limits and Placeholders.txt line as above.
	void DrawLightSealPlaceholder(FVector Point)
	{
		const float Radius = float(HOLZoneEffect::GetLightSealRadiusCm());
		const float Seconds = float(HOLZoneEffect::GetLightSealDurationMs()) / 1000.f;
		DrawZoneCircles(Point, Radius, Seconds, FLinearColor(0.35, 0.65, 1.0, 1.0));
		Log(n"LogHOLMatch", f"Seal of Light placeholder: pale blue ring of {int(Radius)} cm for {Seconds} s at ({int(Point.X)}, {int(Point.Y)})");
	}

	// The ONE drawing of a placeholder zone: an outer circle of the zone's radius and an inner one at half of it, 30 cm above the ground, for Seconds.
	void DrawZoneCircles(FVector Point, float Radius, float Seconds, FLinearColor Colour)
	{
		const FVector Centre = FVector(Point.X, Point.Y, Point.Z + 30.0);
		System::DrawDebugCircle(Centre, Radius, 64, Colour, Seconds, 25.f, FVector(1.0, 0.0, 0.0), FVector(0.0, 1.0, 0.0), false);
		System::DrawDebugCircle(Centre, Radius * 0.5f, 48, Colour, Seconds, 15.f, FVector(1.0, 0.0, 0.0), FVector(0.0, 1.0, 0.0), false);
	}

	bool TryCastPowerFrom(int Slot, int PowerIndex, FVector Point, FIntPoint Origin)
	{
		AHOLGameState State = Cast<AHOLGameState>(Gameplay::GetGameState());
		if (State == nullptr)
			return false;
		// The origin is the caller's: the player's banner, or the AI's army centre (it plants no banner).
		const int NowMs = int(Gameplay::GetTimeSeconds() * 1000.0);
		FHOLFactionResource Gauge = HOLFactionResource::Make(State.GetFactionResource(Slot), 0, HOLDawnValues::HonorCap());
		FHOLFactionPowerDecision Decision = HOLFactionPowerCast::Decide(State.GetSlotFaction(Slot), PowerIndex, Gauge,
			State.GetPowerCooldownEndMs(Slot, PowerIndex), NowMs, Origin.X, Origin.Y, int(Point.X), int(Point.Y));
		return PutDown(State, Slot, PowerIndex, Decision, Point);
	}

	// The ONE writing of an accepted cast (the AI's TryCastPowerFrom and the player's aimed TryCastPower): refusal log, effect FIRST at Pose, then gauge and cool-down.
	bool PutDown(AHOLGameState State, int Slot, int PowerIndex, const FHOLFactionPowerDecision& Decision, FVector Pose)
	{
		if (!Decision.bAccepted)
		{
			Log(n"LogHOLMatch", f"RpcPower: cast refused ({Decision.Refusal}) for slot {Slot} power {PowerIndex}");
			return false;
		}
		// FARAMIR-1435d: the Reinforcements row has its own effect (the light column at the main centre, then the squad); the Sacred Light below is row 0 only.
		if (IsReinforcementsPower(HOLDawnPowers::Rows(), PowerIndex))
		{
			return PutDownReinforcements(State, Slot, PowerIndex, Decision, Pose);
		}
		// FARAMIR-0943: the Blessed Rampart row (found by its key, never by an index): the player's walls around the click become invulnerable (HOLBlessedRampart::CastAt);
		// no wall within reach = refused, nothing charged (like a failed start below).
		if (PowerIndex >= 0 && PowerIndex < HOLDawnPowers::Rows().Num() && HOLDawnPowers::Rows()[PowerIndex].Key == "BlessedRampart")
		{
			const int RampartNowMs = int(Gameplay::GetTimeSeconds() * 1000.0);
			if (HOLBlessedRampart::CastAt(Slot, Pose, RampartNowMs) <= 0)
			{
				Log(n"LogHOLMatch", f"RpcPower: Blessed Rampart refused for slot {Slot} (no wall of its own within reach of the click)");
				return false;
			}
			State.SetFactionResource(Slot, Decision.NewGaugeValue);
			State.SetPowerCooldownEndMs(Slot, PowerIndex, Decision.NewCooldownEndMs);
			DrawBlessedRampartPlaceholder(Slot, Pose);
			Log(n"LogHOLMatch", f"RpcPower: Blessed Rampart put down by slot {Slot}, Honor now {Decision.NewGaugeValue}");
			// FARAMIR-1700: the effect as the world's board holds it (a scenario waits on this line, then deals damage to the stretch and beside it).
			UHOLConstructionBoardScript RampartBoard = UHOLConstructionBoardScript::Get();
			const int64 RampartNowMs64 = int64(RampartNowMs);
			const int RampartProtected = HOLBlessedRampart::ProtectedCount(RampartBoard, RampartNowMs64);
			Log(n"LogHOLMatch", f"RpcPower: Blessed Rampart protects {RampartProtected} wall segments for {int(HOLBlessedRampart::DurationMs() / 1000)} s");
			return true;
		}
		// S1-b: the faction power is the book's Sacred Light (started FIRST: a failed start costs nothing), then the Honor and the row's cool-down are written.
		if (!HOLZoneEffect::StartSacredLight(Slot, Pose))
		{
			Log(n"LogHOLMatch", f"RpcPower: Sacred Light not started for slot {Slot} (no world, subsystem or slot)");
			return false;
		}
		// S2-c (D404): the light takes the malus off the caster's camp where it lands (queued; the morale processor lays it at its next step), after the start succeeded.
		const FHOLSacredLightClearOrder Clear = ClearMalusOrderOf(Slot, Pose);
		HOLMorale::ClearMalusAround(State, Clear.CenterXCm, Clear.CenterYCm, Clear.RadiusCm, Clear.Slot);
		DrawSacredLightPlaceholder(Pose);
		State.SetFactionResource(Slot, Decision.NewGaugeValue);
		State.SetPowerCooldownEndMs(Slot, PowerIndex, Decision.NewCooldownEndMs);
		Log(n"LogHOLMatch", f"RpcPower: Sacred Light put down by slot {Slot}, Honor now {Decision.NewGaugeValue}");
		return true;
	}
}