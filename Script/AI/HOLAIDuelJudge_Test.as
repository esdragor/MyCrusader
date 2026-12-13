// The AI plays the Judge's kit (HOLAIDuel::JudgeMove, prio:66): the view is built by the REAL ledger (Faults piled by real Ripostes, the
// shield blow's recovery) and the move the AI picks is played back on the ledger, whose effect is asserted (damage dealt, Faults spent).

UHOLDuelLedger AIJudgeLedger(int Faults)
{
	UHOLDuelLedger Ledger = Cast<UHOLDuelLedger>(NewObject(GetTransientPackage(), UHOLDuelLedger::StaticClass()));
	Ledger.BeginDuelScript(0, 1, 1000, 2000, 1400, 2400);
	Ledger.SetJudge(0, true);
	TArray<int> Health;
	Health.Add(100);
	Health.Add(100);
	for (int Round = 0; Round < Faults; Round++)
	{
		Ledger.PressParry(0);
		int Counter = 0;
		Ledger.StrongHitOn(0, 200, 100, Counter);
		Ledger.AdvanceDuelsScript(Ledger.KitSettings.ParryCooldownMs, Health);
	}
	return Ledger;
}

// Faults piled: at the bar it sentences and the Faults are spent; one short of the bar it waits.
void Test_AIJudgeSentencesWhenTheFaultsArePiled(FUnitTest& T)
{
	FHOLAIDuelSettings S = HOLAIDuel::Preset(EHOLAIDifficulty::Easy);
	UHOLDuelLedger Short = AIJudgeLedger(S.SentenceMinFaults - 1);
	T.AssertTrue(HOLAIDuel::JudgeMove(S, Short.JudgeViewOf(0, false, false, 100)) == EHOLAIJudgeMove::Nothing, "one Fault short of the bar: it waits");
	UHOLDuelLedger Ledger = AIJudgeLedger(S.SentenceMinFaults);
	FHOLAIJudgeView View = Ledger.JudgeViewOf(0, false, false, 100);
	T.AssertEquals(S.SentenceMinFaults, View.Faults, "the view reads the ledger's Faults");
	T.AssertTrue(HOLAIDuel::JudgeMove(S, View) == EHOLAIJudgeMove::Sentence, "at the bar it sentences");
	T.AssertTrue(Ledger.SentenceBy(0, 100) > 0, "the Sentence it plays hurts");
	T.AssertEquals(0, Ledger.FaultsOf(0), "the Faults are spent");
	T.AssertTrue(HOLAIDuel::JudgeMove(S, Ledger.JudgeViewOf(0, false, false, 100)) == EHOLAIJudgeMove::Nothing, "then it waits again");
}

// A single Fault is enough to finish an opponent who is nearly down.
void Test_AIJudgeFinishesAnOpponentWithOneFault(FUnitTest& T)
{
	FHOLAIDuelSettings S = HOLAIDuel::Preset(EHOLAIDifficulty::Easy);
	UHOLDuelLedger Ledger = AIJudgeLedger(1);
	T.AssertTrue(HOLAIDuel::JudgeMove(S, Ledger.JudgeViewOf(0, false, false, 100)) == EHOLAIJudgeMove::Nothing, "a healthy opponent: one Fault waits");
	T.AssertTrue(HOLAIDuel::JudgeMove(S, Ledger.JudgeViewOf(0, false, false, S.FinisherHealthPercent)) == EHOLAIJudgeMove::Sentence, "a nearly down opponent: it finishes him");
	UHOLDuelLedger None = AIJudgeLedger(0);
	T.AssertTrue(HOLAIDuel::JudgeMove(S, None.JudgeViewOf(0, false, false, 1)) == EHOLAIJudgeMove::Nothing, "no Fault, no Sentence");
}

// Shield blow: the AI uses it on a strong attack in preparation that can be interrupted, once per recovery, and it comes before Sentence.
void Test_AIJudgeShieldBashesAStrongAttackInPreparation(FUnitTest& T)
{
	FHOLAIDuelSettings S = HOLAIDuel::Preset(EHOLAIDifficulty::Easy);
	UHOLDuelLedger Ledger = AIJudgeLedger(S.SentenceMinFaults);
	FHOLAIJudgeView Calm = Ledger.JudgeViewOf(0, false, true, 100);
	T.AssertTrue(HOLAIDuel::JudgeMove(S, Calm) == EHOLAIJudgeMove::Sentence, "no attack in preparation: Sentence");
	FHOLAIJudgeView Strong = Ledger.JudgeViewOf(0, true, true, 100);
	T.AssertTrue(Strong.bShieldBashReady, "the ledger says the shield blow is ready");
	T.AssertTrue(HOLAIDuel::JudgeMove(S, Strong) == EHOLAIJudgeMove::ShieldBash, "a strong attack in preparation: the shield blow comes first");
	FHOLAIJudgeView Grand = Ledger.JudgeViewOf(0, true, false, 100);
	T.AssertTrue(HOLAIDuel::JudgeMove(S, Grand) == EHOLAIJudgeMove::Sentence, "an opponent that cannot be interrupted: no shield blow");
	bool bInterrupted = false;
	T.AssertTrue(Ledger.ShieldBashBy(0, true, true, 100, bInterrupted) > 0, "the AI plays the shield blow");
	T.AssertTrue(bInterrupted, "the strong attack is interrupted");
	FHOLAIJudgeView Spent = Ledger.JudgeViewOf(0, true, true, 100);
	T.AssertTrue(!Spent.bShieldBashReady, "the ledger says it is recovering");
	T.AssertTrue(HOLAIDuel::JudgeMove(S, Spent) == EHOLAIJudgeMove::Sentence, "during the recovery it does not press it again");
}
