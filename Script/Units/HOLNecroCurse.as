// GALADRIEL-1435a (Q-curses-0932f = A, D937): the RULE of the Necromancer's curse, in script (D839: one source). The numbers (the Dealt malus, its duration, its
// radius) are the NecroticCurse row of Tools/Data/Effects.csv; the strength goes through the board's hook (UHOLSpecializationSubsystem::CurseStrengthOf ->
// HOLNecroTower::CurseStrength, +25 % once the Tower is researched). The simulation (C++, UHOLUnitSubsystem::CastNecroCurse) lays the effect on the enemies.
// GALADRIEL-1435b: the cast DECISION (alive, cool-down) over the UnitAbilities.csv row NecroticCurse; the RPC ServerCastUnitAbility reads the world and asks it.
struct FHOLNecroCurseDecision
{
	bool bAccepted = false;
	// What the caller writes back when accepted; the input unchanged otherwise.
	int NewCooldownEndMs = 0;
}

// GALADRIEL-1108 (D1036): the marks over the cursed enemies FOLLOW them for the zone's 8 s. One state per cast, kept by the RPC actor (HOLRpcPlayer.as) and ticked there.
struct FHOLCurseVisual
{
	int UnitId = 0;
	FVector Centre = FVector(0.0, 0.0, 0.0);
	double EndSeconds = 0.0;
	double NextSeconds = 0.0;
	bool bActive = false;
}

namespace HOLNecroCurse
{
	float MarkRefreshSeconds()
	{
		return 0.25f;
	}

	// A cast at NowSeconds: the marks are redrawn every MarkRefreshSeconds until NowSeconds + DurationSeconds.
	FHOLCurseVisual StartVisual(int UnitId, const FVector& Centre, double NowSeconds, double DurationSeconds)
	{
		FHOLCurseVisual Visual;
		Visual.UnitId = UnitId;
		Visual.Centre = Centre;
		Visual.EndSeconds = NowSeconds + DurationSeconds;
		Visual.NextSeconds = NowSeconds + double(MarkRefreshSeconds());
		Visual.bActive = true;
		return Visual;
	}

	// Server tick: true when the marks are due at NowSeconds (the caller draws them), false while waiting; past the end the state turns inactive.
	bool TickVisual(FHOLCurseVisual& Visual, double NowSeconds)
	{
		if (!Visual.bActive)
			return false;
		if (NowSeconds > Visual.EndSeconds)
		{
			Visual.bActive = false;
			return false;
		}
		if (NowSeconds < Visual.NextSeconds)
			return false;
		Visual.NextSeconds = NowSeconds + double(MarkRefreshSeconds());
		return true;
	}

	// Draws the marks over the enemies in the zone NOW (flat violet double circle above each head), living a little longer than one refresh step so they never blink;
	// returns how many were drawn. The next refresh puts them on the enemies' new places.
	int DrawMarksNow(int UnitId, const FVector& Centre)
	{
		const float Radius = float(HOLZoneEffect::GetNecroCurseSlowRadiusCm());
		const float Life = MarkRefreshSeconds() * 1.5f;
		const FLinearColor Violet = FLinearColor(0.6, 0.2, 0.85, 1.0);
		TArray<int> EnemyIds;
		TArray<FVector> EnemyLocations;
		HOLUnitScript::GetEnemiesNear(UnitId, float(AimRangeCm()) + Radius, EnemyIds, EnemyLocations);
		const TArray<FVector> Marks = CursedMarks(Centre, Radius, EnemyLocations);
		for (const FVector& Mark : Marks)
		{
			System::DrawDebugCircle(Mark, 45.0, 24, Violet, Life, 12.f, FVector(1.0, 0.0, 0.0), FVector(0.0, 1.0, 0.0), false);
			System::DrawDebugCircle(Mark, 20.0, 16, Violet, Life, 8.f, FVector(1.0, 0.0, 0.0), FVector(0.0, 1.0, 0.0), false);
		}
		return Marks.Num();
	}

	// The cool-down of the curse: the NecroticCurse row of Tools/Data/UnitAbilities.csv (one source, D839).
	int CooldownMs()
	{
		return HOLUnitAbilityTable::Row(HOLUnitAbilityTable::NecroticCurse).CooldownMs;
	}

	// The Necromancer may curse: alive and its cool-down over.
	bool CanCast(bool bAlive, int CooldownLeftMs)
	{
		return bAlive && CooldownLeftMs <= 0;
	}

	// CooldownEndMs: the caster's cool-down end (0 = ready). NowMs: the clock it is written in. Accepted: the cool-down is counted from the cast (HOLGroundAbility).
	FHOLNecroCurseDecision Decide(bool bAlive, int CooldownEndMs, int NowMs)
	{
		FHOLNecroCurseDecision Result;
		Result.NewCooldownEndMs = CooldownEndMs;
		if (!CanCast(bAlive, Math::Max(CooldownEndMs - NowMs, 0)))
			return Result;
		Result.bAccepted = true;
		Result.NewCooldownEndMs = HOLGroundAbility::CooldownEndMs(NowMs, CooldownMs());
		return Result;
	}

	// GALADRIEL-1435d: the CLIENT read of the cool-down. The server keeps the per-unit end in HOLRpcPlayer.as (server only); each accepted cast also mirrors its end into the
	// slot's replicated PowerCooldownEndMs at MirrorPowerIndex (the Seal of Light uses index 0, the HUD reads both through AHOLGameState::GetPowerCooldownEndMs).
	// Limit: one mirror per slot, the LAST cast of any of its Necromancers (a second, ready Necromancer shows the first one's cool-down).
	int MirrorPowerIndex()
	{
		return 7;
	}

	// Whole seconds left, rounded up, 0 once EndMs is reached (or never cast: 0).
	int SecondsLeft(int EndMs, int NowMs)
	{
		const int LeftMs = EndMs - NowMs;
		return LeftMs > 0 ? Math::IntegerDivisionTrunc(LeftMs + 999, 1000) : 0;
	}

	// The server writes the end of an accepted cast into the slot's replicated mirror (authority only; no effect on a client).
	void NoteCast(AHOLGameState State, int Slot, int EndMs)
	{
		if (State == nullptr)
			return;
		State.SetPowerCooldownEndMs(Slot, MirrorPowerIndex(), EndMs);
	}

	// The cast the curse button will make: the liaison refuses another type, a dead caster or another owner; it returns how many enemies were cursed.
	int CastCurse(UHOLUnitSubsystem Units, int UnitId, int RequiredOwner, bool bTowerResearched)
	{
		return HOLUnitAbilityRead::CastNecroCurse(Units, UnitId, RequiredOwner, bTowerResearched);
	}

	// GALADRIEL-1415 (D950 / D958): the aimed curse. AimRangeCm: how far from the Necromancer the point may be (8 m, D950).
	int AimRangeCm()
	{
		return 800;
	}

	// True when Point (ground, 2D) is within the aim range of Caster.
	bool InAimRange(const FVector& Caster, const FVector& Point)
	{
		const double Dx = Point.X - Caster.X;
		const double Dy = Point.Y - Caster.Y;
		const double Range = double(AimRangeCm());
		return Dx * Dx + Dy * Dy <= Range * Range;
	}

	// Where the Necromancer walks to when the point is out of range (D958): the point of the segment Point -> Caster that is AimRangeCm - margin from Point; Caster itself when already in range.
	FVector StandOffPoint(const FVector& Caster, const FVector& Point)
	{
		if (InAimRange(Caster, Point))
		{
			return Caster;
		}
		const double Dx = Caster.X - Point.X;
		const double Dy = Caster.Y - Point.Y;
		const double Length = Math::Sqrt(Dx * Dx + Dy * Dy);
		const double Stop = double(AimRangeCm() - 100); // 1 m inside the range so that he really is in range when he stops
		return FVector(Point.X + Dx / Length * Stop, Point.Y + Dy / Length * Stop, Caster.Z);
	}

	// GLORFINDEL-1110 (D964, Q1 = A): the curse also slows the WALK of the enemies in its zone: -30 % for 8 s over the 8 m radius (the numbers are HOLZoneEffect::NecroCurseSlow*,
	// one line of data in HOLZoneEffectRules.h). LaySlow puts the slow zone of slot Slot at Center; false when refused (client, no world).
	bool LaySlow(int Slot, const FVector& Center)
	{
		return HOLZoneEffect::StartNecroCurseSlow(Slot, Center, HOLZoneEffect::GetNecroCurseSlowRadiusCm(), HOLZoneEffect::GetNecroCurseSlowDurationMs(), HOLZoneEffect::GetNecroCurseSlowPercent());
	}

	// GLORFINDEL-1805 (D964): what a cast does AFTER the weakening: when it reached at least one enemy (Cursed > 0) the walk slow zone is laid, centred on the aimed
	// point, else on the Necromancer (UnitId); true when a zone was laid. CastNecroCurseNow (HOLRpcPlayer.as) calls it, so the call is testable without the RPC actor.
	bool LaySlowAfterCast(int Slot, int Cursed, int UnitId, bool bAimed, const FVector& Point)
	{
		if (Cursed <= 0)
			return false;
		FVector SlowCentre = Point;
		if (!bAimed && !HOLUnitScript::GetUnitLocation(UnitId, SlowCentre))
			return false;
		return LaySlow(Slot, SlowCentre);
	}

	// GLORFINDEL-1010 (D1036, Q-necro_curse_retour_visuel = A): the visual feedback of the curse, same look as the Seal of Light's placeholder (D862): a ground ring of the
	// zone (8 m, 8 s: the walk slow zone's constants, one source) round the cast point + a mark above every cursed enemy for the same 8 s. Debug draws: solo and host only,
	// a placeholder (Placeholders.txt) until real art exists. Script only: no C++ (the Seal's ring is a script draw too, HOLFactionPowerServer::DrawZoneCircles).
	float MarkHeightCm()
	{
		return 220.f;
	}

	// The points where the marks go: the enemies of EnemyLocations within RadiusCm (2D) of Centre, each raised by MarkHeightCm above its feet.
	TArray<FVector> CursedMarks(const FVector& Centre, float RadiusCm, const TArray<FVector>& EnemyLocations)
	{
		TArray<FVector> Marks;
		const double RadiusSquared = double(RadiusCm) * double(RadiusCm);
		for (const FVector& Enemy : EnemyLocations)
		{
			const double Dx = Enemy.X - Centre.X;
			const double Dy = Enemy.Y - Centre.Y;
			if (Dx * Dx + Dy * Dy <= RadiusSquared)
			{
				Marks.Add(FVector(Enemy.X, Enemy.Y, Enemy.Z + double(MarkHeightCm())));
			}
		}
		return Marks;
	}

	// What the caster's cast puts on screen: the ring on the ground (centre = Point when aimed, else the Necromancer) and a mark (two violet circles, flat above the head)
	// over each enemy of the zone, both for the zone's duration. Returns the number of marks drawn (-1: no centre, nothing drawn; the log line carries it).
	int DrawCurseVisuals(int UnitId, bool bAimed, const FVector& Point)
	{
		FVector Centre = Point;
		if (!bAimed && !HOLUnitScript::GetUnitLocation(UnitId, Centre))
			return -1;
		const float Radius = float(HOLZoneEffect::GetNecroCurseSlowRadiusCm());
		const float Seconds = float(HOLZoneEffect::GetNecroCurseSlowDurationMs()) / 1000.f;
		const FLinearColor Violet = FLinearColor(0.6, 0.2, 0.85, 1.0);
		HOLFactionPowerServer::DrawZoneCircles(Centre, Radius, Seconds, Violet);
		// The enemies are read around the Necromancier (the read is by unit): the aim range plus the radius covers every zone he can put down. The marks are drawn once here
		// and then redrawn on the enemies' new places every MarkRefreshSeconds by the RPC actor's tick (TickVisual / DrawMarksNow): they follow the enemies for the 8 s.
		const int Marks = DrawMarksNow(UnitId, Centre);
		Log(n"LogHOLMatch", f"Necro curse placeholder: violet ring of {int(Radius)} cm for {Seconds} s at ({int(Centre.X)}, {int(Centre.Y)}), {Marks} enemy marks (followed)");
		return Marks;
	}

	// GALADRIEL-1415 (D950): the cast aimed at Point (the liaison refuses a point beyond AimRangeCm of the Necromancer); returns how many enemies were cursed.
	int CastCurseAt(UHOLUnitSubsystem Units, int UnitId, int RequiredOwner, bool bTowerResearched, const FVector& Point)
	{
		return HOLUnitAbilityRead::CastNecroCurseAt(Units, UnitId, RequiredOwner, bTowerResearched, Point, AimRangeCm());
	}
}

// CELEBORN-1530 (Q-necro-drain-1445 default = B): the life drain is the THIRD effect of the curse cast. For the zone's 8 s, every second, the Necromancer takes DrainHpPerSec
// health points from each cursed enemy (the DrainMaxTargets nearest at most) and heals himself by the sum, up to his maximum. The bindings are HOLUnitScript::GetUnitHealth /
// DrainUnitHealth (server and solo). One state per cast, kept by the RPC actor (HOLRpcPlayer.as) next to the marks.
const FConsoleVariable CVar_NecroDrainMode("hol.Necro.DrainMode", 1);
const FConsoleVariable CVar_NecroDrainHpPerSec("hol.Necro.DrainHpPerSec", 2);
const FConsoleVariable CVar_NecroDrainMaxTargets("hol.Necro.DrainMaxTargets", 5);

struct FHOLNecroDrain
{
	int UnitId = 0;
	FVector Centre = FVector(0.0, 0.0, 0.0);
	double EndSeconds = 0.0;
	double NextSeconds = 0.0;
	bool bActive = false;
}

namespace HOLNecroDrain
{
	// 1 = the drain is the third effect of the curse (default, B); 0 = off (A and C are other designs, not coded here).
	bool IsOn()
	{
		return CVar_NecroDrainMode.GetInt() == 1;
	}

	float HpPerSecond()
	{
		return float(Math::Max(0, CVar_NecroDrainHpPerSec.GetInt()));
	}

	int MaxTargets()
	{
		return Math::Max(0, CVar_NecroDrainMaxTargets.GetInt());
	}

	float IntervalSeconds()
	{
		return 1.f;
	}

	// One second of the drain over the targets' current health (nearest first): what each loses. Only the first MaxTargets are touched; no one loses more than he has.
	TArray<float> Plan(float HpPerTarget, int MaxTargetCount, const TArray<float>& TargetHealth)
	{
		TArray<float> Taken;
		for (int I = 0; I < TargetHealth.Num(); I++)
		{
			const bool bReached = I < MaxTargetCount && HpPerTarget > 0.f;
			Taken.Add(bReached ? Math::Min(HpPerTarget, Math::Max(TargetHealth[I], 0.f)) : 0.f);
		}
		return Taken;
	}

	// What the Necromancer gains from a second that took Taken in all: the sum, never above the room he has left to his maximum.
	float Healed(float TakenTotal, float DrainerHealth, float DrainerMax)
	{
		return Math::Max(0.f, Math::Min(TakenTotal, DrainerMax - DrainerHealth));
	}

	// A cast at NowSeconds starts a drain that is due every IntervalSeconds until NowSeconds + DurationSeconds.
	FHOLNecroDrain Start(int UnitId, const FVector& Centre, double NowSeconds, double DurationSeconds)
	{
		FHOLNecroDrain Drain;
		Drain.UnitId = UnitId;
		Drain.Centre = Centre;
		Drain.EndSeconds = NowSeconds + DurationSeconds;
		Drain.NextSeconds = NowSeconds + double(IntervalSeconds());
		Drain.bActive = true;
		return Drain;
	}

	// Server tick: true when one second of the drain is due at NowSeconds (the caller applies it), false while waiting; past the end the state turns inactive.
	bool Tick(FHOLNecroDrain& Drain, double NowSeconds)
	{
		if (!Drain.bActive)
			return false;
		if (NowSeconds > Drain.EndSeconds)
		{
			Drain.bActive = false;
			return false;
		}
		if (NowSeconds < Drain.NextSeconds)
			return false;
		Drain.NextSeconds = NowSeconds + double(IntervalSeconds());
		return true;
	}

	// One second of the drain NOW (server, solo): the cursed enemies of the zone (8 m round Centre, the nearest to it first, MaxTargets at most) lose their health and the
	// Necromancer UnitId gains it (the binding caps both). Returns the health taken in all; 0 when off, the Necromancer is gone or nobody is in the zone.
	float ApplyNow(const FHOLNecroDrain& Drain)
	{
		float32 DrainerHealth = 0.f;
		float32 DrainerMax = 0.f;
		if (!IsOn() || !HOLUnitScript::GetUnitHealth(Drain.UnitId, DrainerHealth, DrainerMax))
			return 0.f;
		const double Radius = double(HOLZoneEffect::GetNecroCurseSlowRadiusCm());
		TArray<int> EnemyIds;
		TArray<FVector> EnemyLocations;
		HOLUnitScript::GetEnemiesNear(Drain.UnitId, float(HOLNecroCurse::AimRangeCm()) + float(Radius), EnemyIds, EnemyLocations);
		// The enemies of the zone, nearest to its centre first (selection by distance, the lists are short).
		TArray<int> Ids;
		TArray<double> Distances;
		for (int I = 0; I < EnemyIds.Num(); I++)
		{
			const double Dx = EnemyLocations[I].X - Drain.Centre.X;
			const double Dy = EnemyLocations[I].Y - Drain.Centre.Y;
			const double Squared = Dx * Dx + Dy * Dy;
			if (Squared > Radius * Radius)
				continue;
			int At = Ids.Num();
			while (At > 0 && Distances[At - 1] > Squared)
				At--;
			Ids.Insert(EnemyIds[I], At);
			Distances.Insert(Squared, At);
		}
		TArray<float> Health;
		for (int I = 0; I < Ids.Num(); I++)
		{
			float32 TargetHealth = 0.f;
			float32 TargetMax = 0.f;
			HOLUnitScript::GetUnitHealth(Ids[I], TargetHealth, TargetMax);
			Health.Add(TargetHealth);
		}
		const TArray<float> Taken = Plan(HpPerSecond(), MaxTargets(), Health);
		float Total = 0.f;
		for (int I = 0; I < Ids.Num(); I++)
		{
			if (Taken[I] > 0.f)
				Total += HOLUnitScript::DrainUnitHealth(Drain.UnitId, Ids[I], Taken[I]);
		}
		Log(n"LogHOLMatch", f"Necro drain: {Total} health taken from {Ids.Num()} enemies in the zone, the Necromancer {Drain.UnitId} healed by up to {Healed(Total, DrainerHealth, DrainerMax)}");
		return Total;
	}
}
