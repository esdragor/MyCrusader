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

// The Judge's state: the Faults he put on his opponent, his exposure after a failed Riposte, the recovery of the shield blow.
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

	// An announced strong attack of BaseDamage lands on the Paladin. STUB (red): nothing of the Judge yet.
	int TakeStrongHit(const FHOLDuelKitSettings& KS, const FHOLJudgeSettings& S, FHOLDuelKit& Kit, FHOLJudgeKit& Judge, int BaseDamage, int OwnBlowDamage, int& OutCounterDamage)
	{
		OutCounterDamage = 0;
		return HOLDuelKit::TakeStrongHit(KS, Kit, BaseDamage);
	}

	// Time goes by. STUB (red).
	void Tick(FHOLDuelKit& Kit, FHOLJudgeKit& Judge, const FHOLJudgeSettings& S, int DeltaMs)
	{
		Kit = HOLDuelKit::Tick(Kit, DeltaMs);
	}

	// Coup de bouclier. STUB (red).
	FHOLShieldBashResult ShieldBash(const FHOLJudgeSettings& S, FHOLJudgeKit& Judge, bool bStrongInPreparation, bool bTargetCanBeInterrupted, int OwnBlowDamage)
	{
		FHOLShieldBashResult R;
		return R;
	}

	// Sentence. STUB (red).
	int Sentence(const FHOLJudgeSettings& S, FHOLJudgeKit& Judge, int OwnBlowDamage)
	{
		return 0;
	}
}
