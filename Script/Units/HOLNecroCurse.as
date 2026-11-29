// GALADRIEL-1435a (Q-curses-0932f = A, D937): the RULE of the Necromancer's curse, in script (D839: one source). The numbers (the Dealt malus, its duration, its
// radius) are the NecroticCurse row of Tools/Data/Effects.csv; the strength goes through the board's hook (UHOLSpecializationSubsystem::CurseStrengthOf ->
// HOLNecroTower::CurseStrength, +25 % once the Tower is researched). The simulation (C++, UHOLUnitSubsystem::CastNecroCurse) lays the effect on the enemies.
namespace HOLNecroCurse
{
	// The Necromancer may curse: alive. (No cool-down yet: the UnitAbilities.csv row and the grid button come with the next lot.)
	bool CanCast(bool bAlive)
	{
		return bAlive;
	}

	// The cast the curse button will make: the liaison refuses another type, a dead caster or another owner; it returns how many enemies were cursed.
	int CastCurse(UHOLUnitSubsystem Units, int UnitId, int RequiredOwner, bool bTowerResearched)
	{
		return HOLUnitAbilityRead::CastNecroCurse(Units, UnitId, RequiredOwner, bTowerResearched);
	}
}