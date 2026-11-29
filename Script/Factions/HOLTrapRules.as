// Shadow Circle Trapper traps, pure rule (GDD § 13.5, D159 "the announced ambush"). No world access, tested in HOLTrapRules_Test.as.
// A trap is hidden, but its trigger always leaves a reaction: an enemy fighting unit steps on it, a visible and audible alert
// (about 1 s, AlertMs) starts, and only the units STILL in the zone when the alert ends are hit (slowed, revealed, poisoned). The trap
// prepares, it does not kill: the poison does a little damage and always leaves 1 health, and the slow is never a total immobilisation. Guard rails of D159: workers never trigger
// a trap and are never hit, the number of active traps is capped per Trapper, and a unit just hit is immune for a while (D37).
// Every number except the alert (about 1 s in the GDD) comes from the caller: 0 = off, nothing is chosen here (D345).

struct FHOLTrapValues
{
	int AlertMs = 1000;
	int RadiusCm = 0;
	int MaxActivePerTrapper = 0;
	int ImmunityMs = 0;
	int SlowPercent = 0;
	// SAURON-1435e: how long each effect of a hit lasts (0 = that effect is off, D345: nothing chosen here) and the poison pace.
	int SlowMs = 0;
	int RevealMs = 0;
	int PoisonMs = 0;
	int PoisonDamage = 0;
	int PoisonTickMs = 1000;
}

// What a hit leaves on one unit, until it expires (the Mass processor reads it each step: speed, visibility, poison damage).
struct FHOLTrapEffect
{
	int UnitId = 0;
	int SlowPercent = 0;
	int SlowUntilMs = 0;
	int RevealUntilMs = 0;
	int PoisonUntilMs = 0;
	int NextPoisonMs = 0;
}

struct FHOLTrap
{
	int Team = 0;
	float X = 0.0;
	float Y = 0.0;
	int AlertEndsMs = -1;
	bool bSpent = false;
}

struct FHOLTrapUnit
{
	int Id = 0;
	int Team = 0;
	bool bWorker = false;
	float X = 0.0;
	float Y = 0.0;
	int ImmuneUntilMs = 0;
}

struct FHOLTrapHit
{
	int UnitId = 0;
	int SlowPercent = 0;
	bool bRevealed = false;
	bool bPoisoned = false;
}

namespace HOLTrap
{
	// D159 guard rail: a cap of 0 means the traps are off; otherwise one more trap only below the cap, per Trapper.
	bool CanPlace(int ActiveTraps, const FHOLTrapValues& Values)
	{
		return Values.MaxActivePerTrapper > 0 && ActiveTraps < Values.MaxActivePerTrapper;
	}

	// SAURON-1435b (line 16): the caller of CanPlace. Traps = the traps of ONE Trapper; a spent trap (closed) is no longer active.
	int ActiveCount(const TArray<FHOLTrap>& Traps)
	{
		int Count = 0;
		for (int i = 0; i < Traps.Num(); i++)
		{
			if (!Traps[i].bSpent)
				Count++;
		}
		return Count;
	}

	// Lays one armed trap at (X, Y) for the Trapper's team when CanPlace allows it (D159 cap); false and nothing added otherwise.
	bool TryPlace(TArray<FHOLTrap>& Traps, int Team, float X, float Y, const FHOLTrapValues& Values)
	{
		if (!CanPlace(ActiveCount(Traps), Values))
			return false;
		FHOLTrap Trap;
		Trap.Team = Team;
		Trap.X = X;
		Trap.Y = Y;
		Traps.Add(Trap);
		return true;
	}

	// D159: the traps slow, they never freeze (no total immobilisation): from 0 to 99 percent.
	int ClampSlow(int Percent)
	{
		return Math::Clamp(Percent, 0, 99);
	}

	bool IsInZone(const FHOLTrap& Trap, const FHOLTrapUnit& Unit, const FHOLTrapValues& Values)
	{
		const float Dx = Unit.X - Trap.X;
		const float Dy = Unit.Y - Trap.Y;
		const float Radius = Values.RadiusCm;
		return Dx * Dx + Dy * Dy <= Radius * Radius;
	}

	// An enemy of the trap's team, never a worker (D159), that is not an ally.
	bool IsTarget(const FHOLTrap& Trap, const FHOLTrapUnit& Unit)
	{
		return Unit.Team != Trap.Team && !Unit.bWorker;
	}

	// The alert starts when a target steps in, once; the trap then waits AlertMs before it closes.
	FHOLTrap Step(const FHOLTrap& In, const TArray<FHOLTrapUnit>& Units, int NowMs, const FHOLTrapValues& Values)
	{
		FHOLTrap Trap = In;
		if (Trap.bSpent || Trap.AlertEndsMs >= 0)
			return Trap;
		for (int i = 0; i < Units.Num(); i++)
		{
			if (IsTarget(Trap, Units[i]) && IsInZone(Trap, Units[i], Values))
			{
				Trap.AlertEndsMs = NowMs + Math::Max(Values.AlertMs, 0);
				return Trap;
			}
		}
		return Trap;
	}

	// When the alert is over, the targets STILL in the zone and not immune are hit (slowed, revealed, poisoned); the trap is then spent.
	FHOLTrap Resolve(const FHOLTrap& In, const TArray<FHOLTrapUnit>& Units, int NowMs, const FHOLTrapValues& Values, TArray<FHOLTrapHit>& Hits)
	{
		FHOLTrap Trap = In;
		Hits.Empty();
		if (Trap.bSpent || Trap.AlertEndsMs < 0 || NowMs < Trap.AlertEndsMs)
			return Trap;
		for (int i = 0; i < Units.Num(); i++)
		{
			if (!IsTarget(Trap, Units[i]) || !IsInZone(Trap, Units[i], Values) || Units[i].ImmuneUntilMs > NowMs)
				continue;
			FHOLTrapHit Hit;
			Hit.UnitId = Units[i].Id;
			Hit.SlowPercent = ClampSlow(Values.SlowPercent);
			Hit.bRevealed = true;
			Hit.bPoisoned = true;
			Hits.Add(Hit);
		}
		Trap.bSpent = true;
		return Trap;
	}

	// SAURON-1435e: what the hits leave on the units. A hit on a unit that already carries an effect refreshes it (the longer end wins).
	// Each effect is applied only when its duration in Values is above 0 (D345: 0 = off) and the hit carries it.
	TArray<FHOLTrapEffect> ApplyHits(const TArray<FHOLTrapEffect>& Effects, const TArray<FHOLTrapHit>& Hits, int NowMs, const FHOLTrapValues& Values)
	{
		TArray<FHOLTrapEffect> Out = Effects;
		for (int h = 0; h < Hits.Num(); h++)
		{
			int Index = -1;
			for (int e = 0; e < Out.Num(); e++)
			{
				if (Out[e].UnitId == Hits[h].UnitId)
					Index = e;
			}
			if (Index < 0)
			{
				FHOLTrapEffect Fresh;
				Fresh.UnitId = Hits[h].UnitId;
				Out.Add(Fresh);
				Index = Out.Num() - 1;
			}
			if (Values.SlowMs > 0 && Hits[h].SlowPercent > 0)
			{
				Out[Index].SlowPercent = ClampSlow(Hits[h].SlowPercent);
				Out[Index].SlowUntilMs = Math::Max(Out[Index].SlowUntilMs, NowMs + Values.SlowMs);
			}
			if (Values.RevealMs > 0 && Hits[h].bRevealed)
				Out[Index].RevealUntilMs = Math::Max(Out[Index].RevealUntilMs, NowMs + Values.RevealMs);
			if (Values.PoisonMs > 0 && Hits[h].bPoisoned)
			{
				if (Out[Index].PoisonUntilMs <= NowMs)
					Out[Index].NextPoisonMs = NowMs + Math::Max(Values.PoisonTickMs, 1);
				Out[Index].PoisonUntilMs = Math::Max(Out[Index].PoisonUntilMs, NowMs + Values.PoisonMs);
			}
		}
		return Out;
	}

	// D159: the slow never freezes, so the speed stays above 0 (100 - 99 at worst).
	int SpeedPercentOf(const TArray<FHOLTrapEffect>& Effects, int UnitId, int NowMs)
	{
		for (int i = 0; i < Effects.Num(); i++)
		{
			if (Effects[i].UnitId == UnitId && NowMs < Effects[i].SlowUntilMs)
				return 100 - ClampSlow(Effects[i].SlowPercent);
		}
		return 100;
	}

	bool IsRevealed(const TArray<FHOLTrapEffect>& Effects, int UnitId, int NowMs)
	{
		for (int i = 0; i < Effects.Num(); i++)
		{
			if (Effects[i].UnitId == UnitId && NowMs < Effects[i].RevealUntilMs)
				return true;
		}
		return false;
	}

	// The poison damage due at NowMs (every tick up to NowMs, each paid once, the last tick at the end of the poison included),
	// capped so the unit keeps at least 1 health: the trap prepares, it does not kill (D159).
	int PoisonDamageNow(TArray<FHOLTrapEffect>& Effects, int UnitId, int NowMs, int Health, const FHOLTrapValues& Values)
	{
		for (int i = 0; i < Effects.Num(); i++)
		{
			if (Effects[i].UnitId != UnitId || Effects[i].PoisonUntilMs <= 0)
				continue;
			const int Tick = Math::Max(Values.PoisonTickMs, 1);
			int Ticks = 0;
			while (Effects[i].NextPoisonMs <= NowMs && Effects[i].NextPoisonMs <= Effects[i].PoisonUntilMs)
			{
				Ticks++;
				Effects[i].NextPoisonMs += Tick;
			}
			return Math::Min(Ticks * Math::Max(Values.PoisonDamage, 0), Math::Max(Health - 1, 0));
		}
		return 0;
	}

	// D37: a unit just hit is immune for ImmunityMs.
	TArray<FHOLTrapUnit> GrantImmunity(const TArray<FHOLTrapUnit>& Units, const TArray<FHOLTrapHit>& Hits, int NowMs, const FHOLTrapValues& Values)
	{
		TArray<FHOLTrapUnit> Out = Units;
		for (int i = 0; i < Out.Num(); i++)
		{
			for (int j = 0; j < Hits.Num(); j++)
			{
				if (Hits[j].UnitId == Out[i].Id)
					Out[i].ImmuneUntilMs = NowMs + Math::Max(Values.ImmunityMs, 0);
			}
		}
		return Out;
	}
}
