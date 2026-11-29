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
		return Values;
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
}
