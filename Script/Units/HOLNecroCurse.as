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

namespace HOLNecroCurse
{
	// STUB (red commit): the cool-down of the table row is not read yet.
	int CooldownMs()
	{
		return 0;
	}

	// STUB (red commit): refuses everything.
	FHOLNecroCurseDecision Decide(bool bAlive, int CooldownEndMs, int NowMs)
	{
		FHOLNecroCurseDecision Result;
		Result.NewCooldownEndMs = CooldownEndMs;
		return Result;
	}

	// The Necromancer may curse: alive and its cool-down over. STUB (red commit).
	bool CanCast(bool bAlive, int CooldownLeftMs)
	{
		return false;
	}

	// The cast the curse button will make: the liaison refuses another type, a dead caster or another owner; it returns how many enemies were cursed.
	int CastCurse(UHOLUnitSubsystem Units, int UnitId, int RequiredOwner, bool bTowerResearched)
	{
		return HOLUnitAbilityRead::CastNecroCurse(Units, UnitId, RequiredOwner, bTowerResearched);
	}
}
