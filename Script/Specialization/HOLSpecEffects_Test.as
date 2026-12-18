// Combat effects of the lanes Iron / Faith / Stone (D941): each test asserts the EFFECT on a figure the rule computes (damage, heal, morale),
// against the independent arithmetic of the GDD example (+15 % / +20 % of a base figure), never a predicate alone.

// EFFECT: Ouvrir les rangs: the cavalry leaving the Sergeants' line hits its FIRST blow with the charge bonus (+15 % of 200 = 230), not its second.
void Test_IronOpenRanksBoostsTheFirstBlowOnly(FUnitTest& T)
{
	T.AssertEquals(230, HOLSpecEffects::OpenRanksChargeDamage(200, true, true), "first blow out of the Sergeants' line gets +15 percent");
	T.AssertEquals(200, HOLSpecEffects::OpenRanksChargeDamage(200, false, true), "the second blow has no charge bonus");
	T.AssertEquals(200, HOLSpecEffects::OpenRanksChargeDamage(200, true, false), "cavalry that did not leave the line has no bonus");
}

// EFFECT: the Sergeant hits cavalry harder than infantry (light anti-cavalry, +10 % of 200 = 220).
void Test_IronSergeantHitsCavalryHarder(FUnitTest& T)
{
	T.AssertEquals(220, HOLSpecEffects::SergeantAntiCavalryDamage(200, true), "against cavalry +10 percent");
	T.AssertEquals(200, HOLSpecEffects::SergeantAntiCavalryDamage(200, false), "against infantry the base damage");
}

// EFFECT: Seconde vague: +20 % of 200 = 240 against an enemy engaged by a Knight, only inside the window.
void Test_IronSecondWaveHitsTheEngaged(FUnitTest& T)
{
	T.AssertEquals(240, HOLSpecEffects::SecondWaveDamage(200, true, 2), "engaged by a Knight 2 s ago: +20 percent");
	T.AssertEquals(200, HOLSpecEffects::SecondWaveDamage(200, true, HOLSpecEffects::SecondWaveWindowSeconds() + 1), "outside the window the base damage");
	T.AssertEquals(200, HOLSpecEffects::SecondWaveDamage(200, false, 0), "not engaged by a Knight: base damage");
}

// EFFECT: Escadron: a Knight within the radius of the Marshal hits its first blow +20 percent (200 -> 240); out of the radius no bonus.
void Test_IronSquadronChargesTogether(FUnitTest& T)
{
	T.AssertEquals(240, HOLSpecEffects::SquadronChargeDamage(200, true, 500.f), "inside the radius: +20 percent");
	T.AssertEquals(200, HOLSpecEffects::SquadronChargeDamage(200, true, 5000.f), "far from the Marshal: base damage");
	T.AssertEquals(200, HOLSpecEffects::SquadronChargeDamage(200, false, 500.f), "second blow: base damage");
	T.AssertEquals(6, HOLSpecEffects::SquadronVeterans(), "the contingent is a squadron of 6 veteran Knights");
}

// EFFECT: the Infirmary Brother heals a rested unit (3 % of 200 per second over 2 s = 12), and nothing while it fought in the idle delay.
void Test_FaithInfirmaryHealsOnlyTheRested(FUnitTest& T)
{
	T.AssertEquals(12.f, HOLSpecEffects::InfirmaryHeal(200.f, 30, 2.f), "rested unit: 3 percent of 200 per second over 2 s");
	T.AssertEquals(0.f, HOLSpecEffects::InfirmaryHeal(200.f, 1, 2.f), "fought 1 s ago: no heal");
}

// EFFECT: Sermon raises the morale of a unit within the radius (+20 % of 50 = 60), not of a unit far away.
void Test_FaithSermonRaisesMoraleInRadius(FUnitTest& T)
{
	T.AssertEquals(60, HOLSpecEffects::SermonMorale(50, 300.f), "inside the radius: +20 percent");
	T.AssertEquals(50, HOLSpecEffects::SermonMorale(50, 5000.f), "outside the radius: base morale");
}

// EFFECT: the pavise cuts a ranged hit from the front (200 - 30 % = 140), not a melee hit nor a ranged hit from behind.
void Test_StonePaviseCutsFrontRangedDamage(FUnitTest& T)
{
	T.AssertEquals(140, HOLSpecEffects::PaviseDamageTaken(200, true, true), "ranged from the front: -30 percent");
	T.AssertEquals(200, HOLSpecEffects::PaviseDamageTaken(200, true, false), "ranged from behind: full damage");
	T.AssertEquals(200, HOLSpecEffects::PaviseDamageTaken(200, false, true), "melee from the front: full damage");
}

// EFFECT: the Belfry hits walls harder (+50 % of 200 = 300), other targets not.
void Test_StoneBelfryHitsWallsHarder(FUnitTest& T)
{
	T.AssertEquals(300, HOLSpecEffects::BelfryWallDamage(200, true), "wall: +50 percent");
	T.AssertEquals(200, HOLSpecEffects::BelfryWallDamage(200, false), "not a wall: base damage");
}

// EFFECT: the Mason repairs a building (2 % of 1000 per second over 3 s = 60 health).
void Test_StoneMasonRepairsBuildings(FUnitTest& T)
{
	T.AssertEquals(60.f, HOLSpecEffects::MasonRepair(1000.f, 3.f), "2 percent of 1000 per second over 3 s");
}

// EFFECT (FARAMIR-2250): the ONE rule the combat asks (LaneDamage) carries the Stone inputs: a ranged blow from the front on the pavise crossbowman is cut
// by 30 % (200 -> 140); from behind, melee, or on another target it is the plain blow.
void Test_StoneLaneDamageRoutesThePavise(FUnitTest& T)
{
	FHOLSpecDamageInputs Inputs;
	Inputs.Base = 200;
	Inputs.TargetType = n"PaviseCrossbowman";
	Inputs.bRanged = true;
	Inputs.bFromFront = true;
	T.AssertEquals(140, HOLSpecEffects::LaneDamage(Inputs), "ranged from the front on the pavise: -30 percent");
	Inputs.bFromFront = false;
	T.AssertEquals(200, HOLSpecEffects::LaneDamage(Inputs), "ranged from behind: full damage");
	Inputs.bFromFront = true;
	Inputs.bRanged = false;
	T.AssertEquals(200, HOLSpecEffects::LaneDamage(Inputs), "melee from the front: full damage");
	Inputs.bRanged = true;
	Inputs.TargetType = n"ManAtArms";
	T.AssertEquals(200, HOLSpecEffects::LaneDamage(Inputs), "another target: full damage");
}
