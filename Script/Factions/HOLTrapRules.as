// Shadow Circle Trapper traps, pure rule (GDD § 13.5, D159 "the announced ambush"). No world access, tested in HOLTrapRules_Test.as.
// A trap is hidden, but its trigger always leaves a reaction: an enemy fighting unit steps on it, a visible and audible alert
// (about 1 s, AlertMs) starts, and only the units STILL in the zone when the alert ends are hit (slowed, revealed, poisoned). The trap
// prepares, it does not kill: no damage here, and the slow is never a total immobilisation. Guard rails of D159: workers never trigger
// a trap and are never hit, the number of active traps is capped per Trapper, and a unit just hit is immune for a while (D37).
// Every number except the alert (about 1 s in the GDD) comes from the caller: 0 = off, nothing is chosen here (D345).

struct FHOLTrapValues
{
	int AlertMs = 1000;
	int RadiusCm = 0;
	int MaxActivePerTrapper = 0;
	int ImmunityMs = 0;
	int SlowPercent = 0;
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
	// Stub (RED): compiles, answers wrongly so that the tests of HOLTrapRules_Test.as fail.
	bool CanPlace(int ActiveTraps, const FHOLTrapValues& Values)
	{
		return true;
	}

	int ClampSlow(int Percent)
	{
		return Percent;
	}

	FHOLTrap Step(const FHOLTrap& In, const TArray<FHOLTrapUnit>& Units, int NowMs, const FHOLTrapValues& Values)
	{
		return In;
	}

	FHOLTrap Resolve(const FHOLTrap& In, const TArray<FHOLTrapUnit>& Units, int NowMs, const FHOLTrapValues& Values, TArray<FHOLTrapHit>& Hits)
	{
		Hits.Empty();
		return In;
	}

	TArray<FHOLTrapUnit> GrantImmunity(const TArray<FHOLTrapUnit>& Units, const TArray<FHOLTrapHit>& Hits, int NowMs, const FHOLTrapValues& Values)
	{
		return Units;
	}
}
