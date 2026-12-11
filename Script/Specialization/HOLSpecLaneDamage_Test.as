// ELROND-1246: the ONE rule the combat asks per blow (HOLSpecEffects::LaneDamage, fed by FHOLSpecDamageInputs from HOLCombatProcessor.cpp:3404-3413)
// routes each Inputs field to the lane rule it belongs to. The blow is in HUNDREDTHS of a health point (10.00 = 1000).

FHOLSpecDamageInputs LaneInputs(FName AttackerType, bool bTargetIsCavalry)
{
	FHOLSpecDamageInputs Inputs;
	Inputs.Base = 1000;
	Inputs.AttackerType = AttackerType;
	Inputs.bTargetIsCavalry = bTargetIsCavalry;
	return Inputs;
}

// EFFECT: a Temple Sergeant's blow on cavalry is +10 % (1000 -> 1100) through the combat's single rule, not on infantry.
void Test_LaneDamageSergeantHitsCavalryHarder(FUnitTest& T)
{
	const int OnCavalry = HOLSpecEffects::LaneDamage(LaneInputs(n"TempleSergeant", true));
	const int OnInfantry = HOLSpecEffects::LaneDamage(LaneInputs(n"TempleSergeant", false));
	T.AssertEquals(1100, OnCavalry, "Temple Sergeant against cavalry: +10 percent of 1000");
	T.AssertEquals(1000, OnInfantry, "Temple Sergeant against infantry: the blow unchanged");
}

// EFFECT: the Sergeant's bonus belongs to the Sergeant: another attacker's blow on cavalry is unchanged.
void Test_LaneDamageOtherAttackersAreUnchanged(FUnitTest& T)
{
	const int Spearman = HOLSpecEffects::LaneDamage(LaneInputs(n"Spearman", true));
	T.AssertEquals(1000, Spearman, "Spearman against cavalry: the blow unchanged");
}
