// The Paladin's own duel kit, "Le Juge" (GDD PaladinCommandant.md, D121; DuelInProgress.md): Riposte, Coup de bouclier, Sentence and
// the Faults piled on the opponent. Pure rules on top of the common kit (HOLDuelKit.as: the Riposte IS the parry, improved), whole
// numbers (percent, milliseconds). The match tells it the time and the blows; it answers the damage. The ultimate (Verdict) is not
// part of this prototype. Values are a starting point "to be tuned in tests", in one place (Preset).

struct FHOLJudgeSettings
{
	// Most Faults the opponent can carry (the piles are shown above him).
	int MaxFaults = 0;

	// The counter-attack of a successful Riposte, percent of the Paladin's blow.
	int RipostePercent = 0;
	// How long a failed Riposte (window closed with nothing parried, e.g. a feint) leaves the Paladin exposed, and what he then takes more.
	int RiposteExposedMs = 0;
	int ExposedExtraDamagePercent = 0;

	// Coup de bouclier: a fast blow (percent of the Paladin's blow) with a recovery; it interrupts a strong attack in preparation.
	int ShieldBashPercent = 0;
	int ShieldBashCooldownMs = 0;

	// Sentence: damage percent of the Paladin's blow = base + per Fault consumed.
	int SentenceBasePercent = 0;
	int SentencePerFaultPercent = 0;
}

// The Judge's state: the Faults he put on his opponent (read by the piles shown above the opponent), his exposure after a failed
// Riposte, the recovery of the shield blow.
struct FHOLJudgeKit
{
	int Faults = 0;
	int ExposedLeftMs = 0;
	int ShieldBashCooldownLeftMs = 0;
}

struct FHOLShieldBashResult
{
	bool bInterrupted = false;
	int Damage = 0;
}

namespace HOLDuelJudge
{
	FHOLJudgeSettings Preset()
	{
		FHOLJudgeSettings S;
		S.MaxFaults = 5;
		S.RipostePercent = 60;
		S.RiposteExposedMs = 800;
		S.ExposedExtraDamagePercent = 50;
		S.ShieldBashPercent = 40;
		S.ShieldBashCooldownMs = 6000;
		S.SentenceBasePercent = 50;
		S.SentencePerFaultPercent = 50;
		return S;
	}

	// An announced strong attack of BaseDamage lands on the Paladin; OwnBlowDamage is the Paladin's blow the counter-attack is taken
	// from. In the parry window (the Riposte): the common parry's reduction, a counter-attack in OutCounterDamage and one more Fault on
	// the opponent. Otherwise the whole attack lands, and more while the Paladin is exposed (a failed Riposte).
	int TakeStrongHit(const FHOLDuelKitSettings& KS, const FHOLJudgeSettings& S, FHOLDuelKit& Kit, FHOLJudgeKit& Judge, int BaseDamage, int OwnBlowDamage, int& OutCounterDamage)
	{
		bool bParried = Kit.ParryWindowLeftMs > 0;
		int Taken = HOLDuelKit::TakeStrongHit(KS, Kit, BaseDamage);
		OutCounterDamage = 0;
		if (bParried)
		{
			Judge.Faults = Math::Min(S.MaxFaults, Judge.Faults + 1);
			OutCounterDamage = Math::IntegerDivisionTrunc(OwnBlowDamage * S.RipostePercent, 100);
			return Taken;
		}
		if (Judge.ExposedLeftMs > 0)
			Taken += Math::IntegerDivisionTrunc(Taken * S.ExposedExtraDamagePercent, 100);
		return Taken;
	}

	// Time goes by: the common kit runs down, the exposure and the shield blow's recovery too. A parry window that runs out unspent
	// is a failed Riposte (a feint): the Paladin is exposed from that moment.
	void Tick(FHOLDuelKit& Kit, FHOLJudgeKit& Judge, const FHOLJudgeSettings& S, int DeltaMs)
	{
		int WindowBefore = Kit.ParryWindowLeftMs;
		Kit = HOLDuelKit::Tick(Kit, DeltaMs);
		Judge.ExposedLeftMs = Math::Max(0, Judge.ExposedLeftMs - DeltaMs);
		Judge.ShieldBashCooldownLeftMs = Math::Max(0, Judge.ShieldBashCooldownLeftMs - DeltaMs);
		if (WindowBefore > 0 && Kit.ParryWindowLeftMs <= 0)
			Judge.ExposedLeftMs = S.RiposteExposedMs;
	}

	// Coup de bouclier: a fast blow that interrupts a strong attack IN PREPARATION, if the target can be interrupted (not the Grand
	// Master, D99). Pressed at the wrong moment it still costs its recovery; during the recovery nothing happens.
	FHOLShieldBashResult ShieldBash(const FHOLJudgeSettings& S, FHOLJudgeKit& Judge, bool bStrongInPreparation, bool bTargetCanBeInterrupted, int OwnBlowDamage)
	{
		FHOLShieldBashResult R;
		if (Judge.ShieldBashCooldownLeftMs > 0)
			return R;
		Judge.ShieldBashCooldownLeftMs = S.ShieldBashCooldownMs;
		R.Damage = Math::IntegerDivisionTrunc(OwnBlowDamage * S.ShieldBashPercent, 100);
		R.bInterrupted = bStrongInPreparation && bTargetCanBeInterrupted;
		return R;
	}

	// Sentence: all the Faults are consumed into damage that grows with their number. No Fault: nothing happens, nothing is spent.
	int Sentence(const FHOLJudgeSettings& S, FHOLJudgeKit& Judge, int OwnBlowDamage)
	{
		if (Judge.Faults <= 0)
			return 0;
		int Percent = S.SentenceBasePercent + S.SentencePerFaultPercent * Judge.Faults;
		Judge.Faults = 0;
		return Math::IntegerDivisionTrunc(OwnBlowDamage * Percent, 100);
	}
}
