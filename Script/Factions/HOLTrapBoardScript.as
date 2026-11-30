// The server's Shadow Circle trap board (SAURON-1435d, GDD 13.5, D159), the script side of UHOLTrapBoard: UHOLTrapProcessor (C++, per trap and per
// step) measures and keeps; the rules are HOLTrapRules.as (one source). The bridge's structures are converted here to the rules' own; every number
// passed to a rule is the caller's (UHOLTrapProcessor::Values). Server and solo only. Tested by HeroesOfLiberty.Trap.AlertThenHit.
class UHOLTrapBoardScript : UHOLTrapBoard
{
	FHOLTrapValues ToValues(const FHOLTrapBoardValues& In)
	{
		FHOLTrapValues Values;
		Values.AlertMs = In.AlertMs;
		Values.RadiusCm = In.RadiusCm;
		Values.MaxActivePerTrapper = In.MaxActivePerTrapper;
		Values.ImmunityMs = In.ImmunityMs;
		Values.SlowPercent = In.SlowPercent;
		Values.SlowMs = In.SlowMs;
		Values.RevealMs = In.RevealMs;
		Values.PoisonMs = In.PoisonMs;
		Values.PoisonDamage = In.PoisonDamage;
		Values.PoisonTickMs = In.PoisonTickMs;
		return Values;
	}

	TArray<FHOLTrapEffect> ToEffects(const TArray<FHOLTrapBoardEffect>& In)
	{
		TArray<FHOLTrapEffect> Effects;
		for (int i = 0; i < In.Num(); i++)
		{
			FHOLTrapEffect Effect;
			Effect.UnitId = In[i].UnitId;
			Effect.SlowPercent = In[i].SlowPercent;
			Effect.SlowUntilMs = In[i].SlowUntilMs;
			Effect.RevealUntilMs = In[i].RevealUntilMs;
			Effect.PoisonUntilMs = In[i].PoisonUntilMs;
			Effect.NextPoisonMs = In[i].NextPoisonMs;
			Effects.Add(Effect);
		}
		return Effects;
	}

	TArray<FHOLTrapBoardEffect> FromEffects(const TArray<FHOLTrapEffect>& In)
	{
		TArray<FHOLTrapBoardEffect> Effects;
		for (int i = 0; i < In.Num(); i++)
		{
			FHOLTrapBoardEffect Effect;
			Effect.UnitId = In[i].UnitId;
			Effect.SlowPercent = In[i].SlowPercent;
			Effect.SlowUntilMs = In[i].SlowUntilMs;
			Effect.RevealUntilMs = In[i].RevealUntilMs;
			Effect.PoisonUntilMs = In[i].PoisonUntilMs;
			Effect.NextPoisonMs = In[i].NextPoisonMs;
			Effects.Add(Effect);
		}
		return Effects;
	}

	FHOLTrap ToTrap(const FHOLTrapBoardTrap& In)
	{
		FHOLTrap Trap;
		Trap.Team = In.Team;
		Trap.X = In.X;
		Trap.Y = In.Y;
		Trap.AlertEndsMs = In.AlertEndsMs;
		Trap.bSpent = In.bSpent;
		return Trap;
	}

	FHOLTrapBoardTrap FromTrap(const FHOLTrap& In)
	{
		FHOLTrapBoardTrap Trap;
		Trap.Team = In.Team;
		Trap.X = In.X;
		Trap.Y = In.Y;
		Trap.AlertEndsMs = In.AlertEndsMs;
		Trap.bSpent = In.bSpent;
		return Trap;
	}

	TArray<FHOLTrapUnit> ToUnits(const TArray<FHOLTrapBoardUnit>& In)
	{
		TArray<FHOLTrapUnit> Units;
		for (int i = 0; i < In.Num(); i++)
		{
			FHOLTrapUnit Unit;
			Unit.Id = In[i].Id;
			Unit.Team = In[i].Team;
			Unit.bWorker = In[i].bWorker;
			Unit.X = In[i].X;
			Unit.Y = In[i].Y;
			Unit.ImmuneUntilMs = In[i].ImmuneUntilMs;
			Units.Add(Unit);
		}
		return Units;
	}

	UFUNCTION(BlueprintOverride)
	FHOLTrapBoardTrap TrapStep(const FHOLTrapBoardTrap& Trap, const TArray<FHOLTrapBoardUnit>& Units, int NowMs, const FHOLTrapBoardValues& Values)
	{
		return FromTrap(HOLTrap::Step(ToTrap(Trap), ToUnits(Units), NowMs, ToValues(Values)));
	}

	UFUNCTION(BlueprintOverride)
	FHOLTrapBoardResolve TrapResolve(const FHOLTrapBoardTrap& Trap, const TArray<FHOLTrapBoardUnit>& Units, int NowMs, const FHOLTrapBoardValues& Values)
	{
		TArray<FHOLTrapHit> Hits;
		const FHOLTrap After = HOLTrap::Resolve(ToTrap(Trap), ToUnits(Units), NowMs, ToValues(Values), Hits);
		FHOLTrapBoardResolve Answer;
		Answer.Trap = FromTrap(After);
		for (int i = 0; i < Hits.Num(); i++)
		{
			FHOLTrapBoardHit Hit;
			Hit.UnitId = Hits[i].UnitId;
			Hit.SlowPercent = Hits[i].SlowPercent;
			Hit.bRevealed = Hits[i].bRevealed;
			Hit.bPoisoned = Hits[i].bPoisoned;
			Answer.Hits.Add(Hit);
		}
		return Answer;
	}

	UFUNCTION(BlueprintOverride)
	TArray<FHOLTrapBoardUnit> TrapGrantImmunity(const TArray<FHOLTrapBoardUnit>& Units, const TArray<FHOLTrapBoardHit>& Hits, int NowMs, const FHOLTrapBoardValues& Values)
	{
		TArray<FHOLTrapHit> RuleHits;
		for (int i = 0; i < Hits.Num(); i++)
		{
			FHOLTrapHit Hit;
			Hit.UnitId = Hits[i].UnitId;
			RuleHits.Add(Hit);
		}
		const TArray<FHOLTrapUnit> After = HOLTrap::GrantImmunity(ToUnits(Units), RuleHits, NowMs, ToValues(Values));
		TArray<FHOLTrapBoardUnit> Out = Units;
		for (int i = 0; i < Out.Num() && i < After.Num(); i++)
			Out[i].ImmuneUntilMs = After[i].ImmuneUntilMs;
		return Out;
	}

	// SAURON-0953a: the player's pose: the rule is HOLTrap::TryPlace (the cap per Trapper, 0 = off); the processor lays the trap on a yes.
	UFUNCTION(BlueprintOverride)
	bool TrapTryPlace(const TArray<FHOLTrapBoardTrap>& Traps, int Team, float X, float Y, const FHOLTrapBoardValues& Values)
	{
		TArray<FHOLTrap> RuleTraps;
		for (int i = 0; i < Traps.Num(); i++)
			RuleTraps.Add(ToTrap(Traps[i]));
		return HOLTrap::TryPlace(RuleTraps, Team, X, Y, ToValues(Values));
	}

	// SAURON-0953a: the effects of the hits (the rule is HOLTrap::ApplyHits and its readers; the processor only carries the answers to the units).
	UFUNCTION(BlueprintOverride)
	TArray<FHOLTrapBoardEffect> TrapApplyHits(const TArray<FHOLTrapBoardEffect>& Effects, const TArray<FHOLTrapBoardHit>& Hits, int NowMs, const FHOLTrapBoardValues& Values)
	{
		TArray<FHOLTrapHit> RuleHits;
		for (int i = 0; i < Hits.Num(); i++)
		{
			FHOLTrapHit Hit;
			Hit.UnitId = Hits[i].UnitId;
			Hit.SlowPercent = Hits[i].SlowPercent;
			Hit.bRevealed = Hits[i].bRevealed;
			Hit.bPoisoned = Hits[i].bPoisoned;
			RuleHits.Add(Hit);
		}
		return FromEffects(HOLTrap::ApplyHits(ToEffects(Effects), RuleHits, NowMs, ToValues(Values)));
	}

	UFUNCTION(BlueprintOverride)
	int TrapSpeedPercent(const TArray<FHOLTrapBoardEffect>& Effects, int UnitId, int NowMs)
	{
		return HOLTrap::SpeedPercentOf(ToEffects(Effects), UnitId, NowMs);
	}

	UFUNCTION(BlueprintOverride)
	bool TrapIsRevealed(const TArray<FHOLTrapBoardEffect>& Effects, int UnitId, int NowMs)
	{
		return HOLTrap::IsRevealed(ToEffects(Effects), UnitId, NowMs);
	}

	UFUNCTION(BlueprintOverride)
	FHOLTrapBoardPoison TrapPoisonDamage(const TArray<FHOLTrapBoardEffect>& Effects, int UnitId, int NowMs, int Health, const FHOLTrapBoardValues& Values)
	{
		TArray<FHOLTrapEffect> RuleEffects = ToEffects(Effects);
		FHOLTrapBoardPoison Answer;
		Answer.Damage = HOLTrap::PoisonDamageNow(RuleEffects, UnitId, NowMs, Health, ToValues(Values));
		Answer.Effects = FromEffects(RuleEffects);
		return Answer;
	}
}
