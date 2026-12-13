// The Paladin's Judge kit (HOLDuelJudge.as) wired to the match's book of duels (HOLDuelLedger.as, prio:66): each test goes through the
// ledger the match calls (the duel begun, the parry pressed, time advanced by AdvanceDuelsScript) and asserts the EFFECT: damage taken,
// counter-attack, Faults piled, exposure, shield blow. The expected numbers are computed from the presets, never typed in.

UHOLDuelLedger JudgeLedgerBegun()
{
	UHOLDuelLedger Ledger = Cast<UHOLDuelLedger>(NewObject(GetTransientPackage(), UHOLDuelLedger::StaticClass()));
	Ledger.BeginDuelScript(0, 1, 1000, 2000, 1400, 2400);
	Ledger.SetJudge(0, true);
	return Ledger;
}

TArray<int> JudgeLedgerHealth()
{
	TArray<int> Health;
	Health.Add(100);
	Health.Add(100);
	return Health;
}

// One parried strong attack (200) on slot 0 through the ledger, then the parry's recovery runs out so the next one can be pressed.
int JudgeLedgerParriedHit(UHOLDuelLedger Ledger, int& OutCounter)
{
	Ledger.PressParry(0);
	int Taken = Ledger.StrongHitOn(0, 200, 100, OutCounter);
	Ledger.AdvanceDuelsScript(Ledger.KitSettings.ParryCooldownMs, JudgeLedgerHealth());
	return Taken;
}

// The Riposte: the Judge's parry in a duel takes the common reduction off, counter-attacks and puts one Fault on the opponent.
void Test_LedgerJudgeRiposteCountersAndPilesAFault(FUnitTest& T)
{
	UHOLDuelLedger Ledger = JudgeLedgerBegun();
	T.AssertTrue(Ledger.IsJudge(0), "slot 0 is a Judge");
	T.AssertTrue(Ledger.PressParry(0), "the parry opens in the duel");
	int Counter = -1;
	int Taken = Ledger.StrongHitOn(0, 200, 100, Counter);
	int ExpectedTaken = 200 - Math::IntegerDivisionTrunc(200 * Ledger.KitSettings.ParryReducePercent, 100);
	int ExpectedCounter = Math::IntegerDivisionTrunc(100 * Ledger.JudgeSettings.RipostePercent, 100);
	T.AssertEquals(ExpectedTaken, Taken, "the parry takes its reduction off the strong attack");
	T.AssertEquals(ExpectedCounter, Counter, "the Riposte counter-attacks");
	T.AssertTrue(Counter > 0, "the counter-attack hurts");
	T.AssertEquals(1, Ledger.FaultsOf(0), "one Fault on the opponent");
}

// A hero that is not a Judge parries as before: the reduction, no counter-attack, no Fault.
void Test_LedgerParryOfANonJudgeHasNoRiposte(FUnitTest& T)
{
	UHOLDuelLedger Ledger = JudgeLedgerBegun();
	T.AssertTrue(!Ledger.IsJudge(1), "slot 1 is not a Judge");
	T.AssertTrue(Ledger.PressParry(1), "the common parry opens");
	int Counter = -1;
	int Taken = Ledger.StrongHitOn(1, 200, 100, Counter);
	T.AssertTrue(Taken < 200, "the common parry still reduces the attack");
	T.AssertEquals(0, Counter, "no counter-attack");
	T.AssertEquals(0, Ledger.FaultsOf(1), "no Fault");
}

// A parry window that runs out unspent (a feint) exposes the Judge: the next strong attack hurts more, until the exposure ends.
void Test_LedgerJudgeFailedRiposteExposesThePaladin(FUnitTest& T)
{
	UHOLDuelLedger Ledger = JudgeLedgerBegun();
	T.AssertTrue(Ledger.PressParry(0), "the parry opens");
	T.AssertTrue(!Ledger.IsExposed(0), "covered while the window is open");
	Ledger.AdvanceDuelsScript(Ledger.KitSettings.BalancedParryWindowMs + 100, JudgeLedgerHealth());
	T.AssertTrue(Ledger.IsExposed(0), "the window ran out unspent: exposed");
	int Counter = -1;
	int Exposed = Ledger.StrongHitOn(0, 200, 100, Counter);
	T.AssertTrue(Exposed > 200, "an exposed Judge takes more than the whole attack");
	T.AssertEquals(0, Counter, "no counter-attack without a parry");
	Ledger.AdvanceDuelsScript(Ledger.JudgeSettings.RiposteExposedMs, JudgeLedgerHealth());
	T.AssertTrue(!Ledger.IsExposed(0), "the exposure ends");
	int Covered = Ledger.StrongHitOn(0, 200, 100, Counter);
	T.AssertEquals(200, Covered, "covered again: the whole attack, no more");
}

// The kit exists only in a duel that is on: outside one nothing works, and the Faults vanish when the duel ends.
void Test_LedgerJudgeKitLivesOnlyInTheDuel(FUnitTest& T)
{
	UHOLDuelLedger Alone = Cast<UHOLDuelLedger>(NewObject(GetTransientPackage(), UHOLDuelLedger::StaticClass()));
	Alone.SetJudge(0, true);
	int Counter = -1;
	T.AssertTrue(!Alone.PressParry(0), "no parry outside a duel");
	T.AssertEquals(200, Alone.StrongHitOn(0, 200, 100, Counter), "no duel: the whole attack");
	T.AssertEquals(0, Counter, "no counter outside a duel");
	T.AssertEquals(0, Alone.SentenceBy(0, 100), "no Sentence outside a duel");

	UHOLDuelLedger Ledger = JudgeLedgerBegun();
	JudgeLedgerParriedHit(Ledger, Counter);
	T.AssertEquals(1, Ledger.FaultsOf(0), "a Fault piled in the duel");
	TArray<int> Health;
	Health.Add(100);
	Health.Add(0);
	Ledger.AdvanceDuelsScript(3000, Health);
	T.AssertEquals(0, Ledger.FaultsOf(0), "the duel ended: the Faults are gone");
}

// Sentence: the Faults piled by three Ripostes are consumed into damage that grows with their number; a hero that is not a Judge has none.
void Test_LedgerJudgeSentenceConsumesTheFaults(FUnitTest& T)
{
	UHOLDuelLedger Ledger = JudgeLedgerBegun();
	int Counter = 0;
	for (int Round = 0; Round < 3; Round++)
		JudgeLedgerParriedHit(Ledger, Counter);
	T.AssertEquals(3, Ledger.FaultsOf(0), "three Ripostes, three Faults");
	int Expected = Math::IntegerDivisionTrunc(100 * (Ledger.JudgeSettings.SentenceBasePercent + Ledger.JudgeSettings.SentencePerFaultPercent * 3), 100);
	T.AssertEquals(Expected, Ledger.SentenceBy(0, 100), "Sentence grows with the Faults");
	T.AssertEquals(0, Ledger.FaultsOf(0), "the Faults are spent");
	T.AssertEquals(0, Ledger.SentenceBy(0, 100), "nothing left to spend");
	T.AssertEquals(0, Ledger.SentenceBy(1, 100), "a hero that is not a Judge has no Sentence");
}

// Coup de bouclier through the ledger: it interrupts a strong attack in preparation, then recovers; the recovery runs with the duel's time.
void Test_LedgerJudgeShieldBashInterruptsThenRecovers(FUnitTest& T)
{
	UHOLDuelLedger Ledger = JudgeLedgerBegun();
	bool bInterrupted = false;
	int Hit = Ledger.ShieldBashBy(0, true, true, 100, bInterrupted);
	T.AssertEquals(Math::IntegerDivisionTrunc(100 * Ledger.JudgeSettings.ShieldBashPercent, 100), Hit, "the shield blow hurts");
	T.AssertTrue(bInterrupted, "it interrupts the strong attack in preparation");
	int Again = Ledger.ShieldBashBy(0, true, true, 100, bInterrupted);
	T.AssertEquals(0, Again, "during the recovery nothing happens");
	T.AssertTrue(!bInterrupted, "and nothing is interrupted");
	Ledger.AdvanceDuelsScript(Ledger.JudgeSettings.ShieldBashCooldownMs, JudgeLedgerHealth());
	int Later = Ledger.ShieldBashBy(0, false, true, 100, bInterrupted);
	T.AssertEquals(Hit, Later, "the recovery over, it hurts again");
	T.AssertTrue(!bInterrupted, "pressed at the wrong moment it interrupts nothing");
	int NotJudge = Ledger.ShieldBashBy(1, true, true, 100, bInterrupted);
	T.AssertEquals(0, NotJudge, "a hero that is not a Judge has no shield blow");
}
