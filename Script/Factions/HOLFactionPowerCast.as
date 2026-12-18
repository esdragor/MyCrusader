// FARAMIR-1120c (lot du socle des factions, morceau 3, serveur script): the PURE rule of a faction power cast, "power PowerIndex of
// the slot, on the point P". The RPC ServerCastFactionPower (Script/Net/HOLRpcPlayer.as) reads the world, asks Decide, and only on
// an accepted decision puts the Seal of Light down (HOLZoneEffect::StartLightSeal) and sets the cool-down.
// D862: the Seal is the Monk's unit ability (no Honor cost, the gauge is never touched); ONE source (D839): its range and cool-down are
// the HOLUnitAbilityTable LightSeal row, the cool-down / range test is HOLGroundAbility::TargetRefusal and CooldownEndMs.
// Distances in centimetres, times in whole milliseconds. Tested in Script/Tests/HOLFactionPowerCast_Test.as.
struct FHOLFactionPowerDecision
{
	bool bAccepted = false;
	// 0 accepted; see HOLFactionPowerCast::Refusal* (the order they are checked in).
	int Refusal = 0;
	// What the caller writes back when accepted (the gauge after the spend, the cool-down end); the inputs unchanged otherwise.
	int NewGaugeValue = 0;
	int NewCooldownEndMs = 0;
}

namespace HOLFactionPowerCast
{
	// D862: the Seal is the Monk's unit ability (UnitAbilities.csv row LightSeal), so its cast range from the caster's origin and its
	// cool-down are that row's (one source, no copy here): range 800 cm, cool-down 40 s.
	int64 SealRangeCm()
	{
		return int64(HOLUnitAbilityTable::Row(HOLUnitAbilityTable::LightSeal).RangeCm);
	}

	int SealCooldownMs()
	{
		return HOLUnitAbilityTable::Row(HOLUnitAbilityTable::LightSeal).CooldownMs;
	}

	// The refusal reasons, in the order they are checked.
	int RefusalNone()
	{
		return 0;
	}

	int RefusalNotDawn()
	{
		return 1;
	}

	int RefusalNoSuchPower()
	{
		return 2;
	}

	int RefusalCooldown()
	{
		return 3;
	}

	int RefusalOutOfRange()
	{
		return 4;
	}

	// S1-b: the gauge cannot pay the book row's Honor cost (checked last).
	int RefusalGaugeShort()
	{
		return 5;
	}

	// FARAMIR-1435d: the Reinforcements order's own refusals (HOLFactionPowerServer::ReinforcementDecisionOf): the faction tier is too low, the population does
	// not leave room for the whole squad (D391), the row has no coded effect.
	int RefusalTier()
	{
		return 6;
	}

	int RefusalPopulation()
	{
		return 7;
	}

	int RefusalNotCoded()
	{
		return 8;
	}

	// SAURON-1940 (D1079): the Knight's Defi was refused (another type, a dead Knight, another owner, a running cool-down): not a book row, so it has its own reason.
	int RefusalChallenge()
	{
		return 9;
	}

	// Faction: the EHOLFaction index of the slot (AHOLGameState::GetSlotFaction). Gauge: the slot's gauge. CooldownEndMs: the slot's
	// PowerCooldownEndMs for this power (0 = ready). NowMs: the clock the cool-down end is written in.
	FHOLFactionPowerDecision Decide(int Faction, int PowerIndex, const FHOLFactionResource& Gauge, int CooldownEndMs, int NowMs,
		int OriginXCm, int OriginYCm, int PointXCm, int PointYCm)
	{
		return DecideInRange(Faction, PowerIndex, Gauge, CooldownEndMs, NowMs, OriginXCm, OriginYCm, PointXCm, PointYCm, int64(HOLDawnPowers::SacredLightRangeCm()));
	}

	// GLORFINDEL-1123pf: the ONE chain (faction, row, cool-down, range, gauge) with the range as a parameter: Decide (the AI's cast, D891) and DecideAimed (the player's aimed cast, D897)
	// both read the Sacred Light's own range, HOLDawnPowers::SacredLightRangeCm (D890, the ONE source).
	FHOLFactionPowerDecision DecideInRange(int Faction, int PowerIndex, const FHOLFactionResource& Gauge, int CooldownEndMs, int NowMs,
		int OriginXCm, int OriginYCm, int PointXCm, int PointYCm, int64 RangeCm)
	{
		return DecideInRangeOver(HOLDawnPowers::Rows(), Faction, PowerIndex, Gauge, CooldownEndMs, NowMs, OriginXCm, OriginYCm, PointXCm, PointYCm, RangeCm);
	}

	// FARAMIR-1304: DecideInRange over a given book (the game passes HOLDawnPowers::Rows(); a test passes a book with the Blessed Rampart row, which the cvar keeps out by default).
	FHOLFactionPowerDecision DecideInRangeOver(const TArray<FHOLPowerRow>& Rows, int Faction, int PowerIndex, const FHOLFactionResource& Gauge, int CooldownEndMs, int NowMs,
		int OriginXCm, int OriginYCm, int PointXCm, int PointYCm, int64 RangeCm)
	{
		FHOLFactionPowerDecision Result;
		Result.NewGaugeValue = Gauge.Value;
		Result.NewCooldownEndMs = CooldownEndMs;
		if (Faction != int(EHOLFaction::DawnOrder))
		{
			Result.Refusal = RefusalNotDawn();
			return Result;
		}
		if (PowerIndex < 0 || PowerIndex >= Rows.Num())
		{
			Result.Refusal = RefusalNoSuchPower();
			return Result;
		}
		// FARAMIR-1304: a row whose effect is not coded is refused (the book shows it Soon, D601): the server's PutDown starts the Sacred Light for any power
		// but the Reinforcements, so an accepted uncoded row would spend its Honor and light the wrong zone.
		if (!Rows[PowerIndex].bEffectCoded)
		{
			Result.Refusal = RefusalNotCoded();
			return Result;
		}
		// Cool-down then range, by the shared ground-ability rule (1 dead caster and 2 cool-down, 3 range): the caster is alive here.
		const int64 DeltaX = int64(PointXCm) - int64(OriginXCm);
		const int64 DeltaY = int64(PointYCm) - int64(OriginYCm);
		// Squares in double (a delta up to 2^32 - 1 squares to 1.8e19, past an int64, and wrapped negative before: NaN distance, cast
		// accepted from anywhere), then capped under the int range so the ceiling cannot overflow either.
		const double ExactCm = Math::Sqrt(double(DeltaX) * double(DeltaX) + double(DeltaY) * double(DeltaY));
		const int64 DistanceCm = int64(Math::CeilToInt(Math::Min(ExactCm, 2000000000.0)));
		const int Reason = HOLGroundAbility::TargetRefusal(true, DistanceCm, RangeCm, Math::Max(CooldownEndMs - NowMs, 0));
		if (Reason == 2)
		{
			Result.Refusal = RefusalCooldown();
			return Result;
		}
		if (Reason == 3)
		{
			Result.Refusal = RefusalOutOfRange();
			return Result;
		}
		// S1-b: the faction power is the book's Sacred Light line (NOT the Seal, which is the Monk's unit ability, D862): it pays the
		// ROW's Honor cost and recharges after the ROW's cool-down. A gauge short of the cost is refused LAST. D890: the range
		// checked above is the Sacred Light's OWN 1200 cm (HOLDawnPowers::SacredLightRangeCm), not the Seal's 800 cm (SealRangeCm).
		FHOLFactionResource Spent = Gauge;
		if (!HOLFactionResource::TrySpend(Spent, Rows[PowerIndex].Cost))
		{
			Result.Refusal = RefusalGaugeShort();
			return Result;
		}
		Result.bAccepted = true;
		Result.NewGaugeValue = Spent.Value;
		Result.NewCooldownEndMs = HOLGroundAbility::CooldownEndMs(NowMs, Rows[PowerIndex].CooldownMs);
		return Result;
	}
}

// GLORFINDEL-1123pf (D897): the player's Sacred Light is put down AT THE POINT AIMED (the ground click), the cast origin only measures the range (D890). ONE pure
// function {accepted, pose point}: the choice "out of range = refusal" is Retours/Q-lumiere-sacree-visee.md (default coded here, easy to change in DecideAimed).
struct FHOLAimedCastDecision
{
	bool bAccepted = false;
	int Refusal = 0;
	// Where the zone is put down (centimetres); meaningful only when bAccepted.
	int PoseXCm = 0;
	int PoseYCm = 0;
	int NewGaugeValue = 0;
	int NewCooldownEndMs = 0;
}

namespace HOLFactionPowerCast
{
	// D897: the player's Sacred Light. Pose = the AIMED point (the ground click), the origin (banner, else army centre, else hero) only measures the range, the Sacred Light's
	// own 1200 cm (D890). Out of range = REFUSAL (default of Retours/Q-lumiere-sacree-visee.md; to clamp the point onto the range circle instead, change ONLY this function).
	// The caller passes the SERVER's origin and the client's aimed point: the range is measured here, never believed from the client.
	FHOLAimedCastDecision DecideAimed(int Faction, int PowerIndex, const FHOLFactionResource& Gauge, int CooldownEndMs, int NowMs,
		int OriginXCm, int OriginYCm, int AimXCm, int AimYCm)
	{
		FHOLAimedCastDecision Result;
		const FHOLFactionPowerDecision Base = DecideInRange(Faction, PowerIndex, Gauge, CooldownEndMs, NowMs, OriginXCm, OriginYCm, AimXCm, AimYCm, HOLDawnPowers::SacredLightRangeCm());
		Result.bAccepted = Base.bAccepted;
		Result.Refusal = Base.Refusal;
		Result.NewGaugeValue = Base.NewGaugeValue;
		Result.NewCooldownEndMs = Base.NewCooldownEndMs;
		Result.PoseXCm = AimXCm;
		Result.PoseYCm = AimYCm;
		return Result;
	}
}
