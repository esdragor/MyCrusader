// The Paladin's duel kit "Le Juge" (GDD PaladinCommandant.md, D121; D119 parry): each test goes through the real rules
// (HOLDuelKit parry window + HOLDuelJudge) and asserts the EFFECT: damage taken, counter damage dealt, Faults piled, exposure.

// A strong attack of 200 parried in the window: the parry's reduction as the common kit gives it, a counter-attack, one Fault.
void Test_JudgeRiposteCountersAndPutsAFault(FUnitTest& T)
{
	FHOLDuelKitSettings KS = HOLDuelKit::Preset();
	FHOLJudgeSettings S = HOLDuelJudge::Preset();
	FHOLDuelKit Kit = HOLDuelKit::PressParry(KS, FHOLDuelKit());
	FHOLJudgeKit Judge;
	int Counter = -1;
	int Taken = HOLDuelJudge::TakeStrongHit(KS, S, Kit, Judge, 200, 100, Counter);
	T.AssertEquals(60, Taken, "the parry still takes 70% off the strong attack");
	T.AssertEquals(60, Counter, "the Riposte counter-attacks for 60% of the Paladin's blow");
	T.AssertEquals(1, Judge.Faults, "the opponent carries one Fault");
	T.AssertEquals(0, Judge.ExposedLeftMs, "a parried blow leaves the Paladin covered");
}

// No window: the whole attack lands, no counter, no Fault.
void Test_JudgeUnparriedHitGivesNothing(FUnitTest& T)
{
	FHOLDuelKitSettings KS = HOLDuelKit::Preset();
	FHOLJudgeSettings S = HOLDuelJudge::Preset();
	FHOLDuelKit Kit;
	FHOLJudgeKit Judge;
	int Counter = -1;
	int Taken = HOLDuelJudge::TakeStrongHit(KS, S, Kit, Judge, 200, 100, Counter);
	T.AssertEquals(200, Taken, "no window: the whole damage");
	T.AssertEquals(0, Counter, "no counter-attack");
	T.AssertEquals(0, Judge.Faults, "no Fault");
}

// A feint: the window closes with nothing parried. The Paladin is exposed for a short time and takes more; the exposure then ends.
void Test_JudgeFailedRiposteExposesThePaladin(FUnitTest& T)
{
	FHOLDuelKitSettings KS = HOLDuelKit::Preset();
	FHOLJudgeSettings S = HOLDuelJudge::Preset();
	FHOLDuelKit Kit = HOLDuelKit::PressParry(KS, FHOLDuelKit());
	FHOLJudgeKit Judge;
	HOLDuelJudge::Tick(Kit, Judge, S, KS.BalancedParryWindowMs + 10);
	T.AssertEquals(S.RiposteExposedMs, Judge.ExposedLeftMs, "the failed Riposte leaves him exposed");
	int Counter = -1;
	int Taken = HOLDuelJudge::TakeStrongHit(KS, S, Kit, Judge, 200, 100, Counter);
	T.AssertEquals(300, Taken, "exposed: 50% more damage");
	T.AssertEquals(0, Judge.Faults, "a failed Riposte puts no Fault");
	HOLDuelJudge::Tick(Kit, Judge, S, S.RiposteExposedMs);
	T.AssertEquals(0, Judge.ExposedLeftMs, "the exposure is brief");
	int Counter2 = -1;
	int TakenAfter = HOLDuelJudge::TakeStrongHit(KS, S, Kit, Judge, 200, 100, Counter2);
	T.AssertEquals(200, TakenAfter, "covered again: the plain damage");
}

// A parried blow spends the window: it does not later count as a failed Riposte.
void Test_JudgeParriedBlowIsNotAFailure(FUnitTest& T)
{
	FHOLDuelKitSettings KS = HOLDuelKit::Preset();
	FHOLJudgeSettings S = HOLDuelJudge::Preset();
	FHOLDuelKit Kit = HOLDuelKit::PressParry(KS, FHOLDuelKit());
	FHOLJudgeKit Judge;
	int Counter = 0;
	HOLDuelJudge::TakeStrongHit(KS, S, Kit, Judge, 200, 100, Counter);
	HOLDuelJudge::Tick(Kit, Judge, S, KS.BalancedParryWindowMs + 10);
	T.AssertEquals(0, Judge.ExposedLeftMs, "the window was spent by the parry: no exposure");
}

// The Faults pile up to the maximum and no further.
void Test_JudgeFaultsCapAtTheMaximum(FUnitTest& T)
{
	FHOLDuelKitSettings KS = HOLDuelKit::Preset();
	FHOLJudgeSettings S = HOLDuelJudge::Preset();
	FHOLDuelKit Kit;
	FHOLJudgeKit Judge;
	for (int I = 0; I < S.MaxFaults + 3; I++)
	{
		Kit = HOLDuelKit::PressParry(KS, FHOLDuelKit());
		int Counter = 0;
		HOLDuelJudge::TakeStrongHit(KS, S, Kit, Judge, 200, 100, Counter);
	}
	T.AssertEquals(S.MaxFaults, Judge.Faults, "capped at the maximum");
}

// Coup de bouclier on a strong attack in preparation: interrupted, a fast blow, the recovery starts and runs down.
void Test_JudgeShieldBashInterruptsAStrongAttack(FUnitTest& T)
{
	FHOLDuelKitSettings KS = HOLDuelKit::Preset();
	FHOLJudgeSettings S = HOLDuelJudge::Preset();
	FHOLDuelKit Kit;
	FHOLJudgeKit Judge;
	FHOLShieldBashResult R = HOLDuelJudge::ShieldBash(S, Judge, true, true, 100);
	T.AssertTrue(R.bInterrupted, "the strong attack in preparation is interrupted");
	T.AssertEquals(40, R.Damage, "a fast blow: 40% of the Paladin's blow");
	T.AssertEquals(S.ShieldBashCooldownMs, Judge.ShieldBashCooldownLeftMs, "the recovery starts");
	FHOLShieldBashResult Again = HOLDuelJudge::ShieldBash(S, Judge, true, true, 100);
	T.AssertFalse(Again.bInterrupted, "during the recovery: nothing happens");
	T.AssertEquals(0, Again.Damage, "no blow either");
	HOLDuelJudge::Tick(Kit, Judge, S, S.ShieldBashCooldownMs);
	T.AssertEquals(0, Judge.ShieldBashCooldownLeftMs, "the recovery runs down");
	FHOLShieldBashResult Ready = HOLDuelJudge::ShieldBash(S, Judge, true, true, 100);
	T.AssertTrue(Ready.bInterrupted, "ready again");
}

// Wrong moment: nothing in preparation, so no interruption (the blow lands, the recovery is spent). The Grand Master cannot be
// interrupted (D99): the blow lands, the attack goes on.
void Test_JudgeShieldBashNeedsTheRightMoment(FUnitTest& T)
{
	FHOLJudgeSettings S = HOLDuelJudge::Preset();
	FHOLJudgeKit Early;
	FHOLShieldBashResult R = HOLDuelJudge::ShieldBash(S, Early, false, true, 100);
	T.AssertFalse(R.bInterrupted, "nothing in preparation: nothing to interrupt");
	T.AssertEquals(S.ShieldBashCooldownMs, Early.ShieldBashCooldownLeftMs, "a mistimed shield blow costs its recovery");
	FHOLJudgeKit Master;
	FHOLShieldBashResult M = HOLDuelJudge::ShieldBash(S, Master, true, false, 100);
	T.AssertFalse(M.bInterrupted, "the Grand Master cannot be interrupted");
	T.AssertEquals(40, M.Damage, "the blow itself still lands");
}

// Sentence consumes all the Faults; the damage grows with the number consumed; with no Fault it does nothing and costs nothing.
void Test_JudgeSentenceConsumesFaultsForGrowingDamage(FUnitTest& T)
{
	FHOLJudgeSettings S = HOLDuelJudge::Preset();
	FHOLJudgeKit None;
	T.AssertEquals(0, HOLDuelJudge::Sentence(S, None, 100), "no Fault: no Sentence");
	FHOLJudgeKit One;
	One.Faults = 1;
	int DamageOne = HOLDuelJudge::Sentence(S, One, 100);
	T.AssertEquals(100, DamageOne, "one Fault: 50% + 50%");
	T.AssertEquals(0, One.Faults, "all the Faults are consumed");
	FHOLJudgeKit Three;
	Three.Faults = 3;
	int DamageThree = HOLDuelJudge::Sentence(S, Three, 100);
	T.AssertEquals(200, DamageThree, "three Faults: 50% + 3 x 50%");
	T.AssertTrue(DamageThree > DamageOne, "more Faults, more damage");
	T.AssertEquals(0, Three.Faults, "all consumed");
}

// The whole duel exchange through the real chain: two ripostes pile two Faults, the Sentence pays them.
void Test_JudgeRipostesThenSentence(FUnitTest& T)
{
	FHOLDuelKitSettings KS = HOLDuelKit::Preset();
	FHOLJudgeSettings S = HOLDuelJudge::Preset();
	FHOLDuelKit Kit;
	FHOLJudgeKit Judge;
	int TotalCounter = 0;
	for (int I = 0; I < 2; I++)
	{
		Kit = HOLDuelKit::PressParry(KS, FHOLDuelKit());
		int Counter = 0;
		HOLDuelJudge::TakeStrongHit(KS, S, Kit, Judge, 200, 100, Counter);
		TotalCounter += Counter;
	}
	T.AssertEquals(120, TotalCounter, "two counter-attacks");
	T.AssertEquals(2, Judge.Faults, "two Faults on the opponent");
	int Sentence = HOLDuelJudge::Sentence(S, Judge, 100);
	T.AssertEquals(150, Sentence, "50% + 2 x 50%");
	T.AssertEquals(0, Judge.Faults, "the Faults are gone");
}
