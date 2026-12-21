// CELEBORN-0955 (D36, D371; Docs/GDD/Factions/OrdreDeLAube/PaladinCommandant.md:31): the rule of the Paladin-Commander's level 10 ultimate "Dernier Rempart", pure script (like HOLGreatHarvest).
// For ~10 s the allies in a large zone around the hero cannot drop under 1 HP; at the end they recover part of the damage taken. ALLIES-FIRST from the start: the hero's own units, his teammates'
// and his mutual allies' (D371, Diplomatie); the caller (the later kit of the Paladin-Commander) passes the relations, distances and health and applies the answers. Nothing here reads the world.
// Tested in Script/Tests/HOLPaladinLastBulwark_Test.as. Not decided (Retours/Q-dernier-rempart-valeurs.md): the zone radius, the heal share and its base (damage taken or prevented).
const FConsoleVariable CVar_LastBulwarkRadiusCm("hol.Paladin.LastBulwarkRadiusCm", 2000);
const FConsoleVariable CVar_LastBulwarkDurationSeconds("hol.Paladin.LastBulwarkDurationSeconds", 10);
const FConsoleVariable CVar_LastBulwarkHealPercent("hol.Paladin.LastBulwarkHealPercent", 50);
const FConsoleVariable CVar_LastBulwarkCooldownSeconds("hol.Paladin.LastBulwarkCooldownSeconds", 120);

namespace HOLLastBulwark
{
	// The zone around the hero, in cm ("large zone" of the fiche; the value is not decided, one line to change).
	float RadiusCm()
	{
		return float(Math::Max(0, CVar_LastBulwarkRadiusCm.GetInt()));
	}

	// How long the effect lasts, in seconds ("~10 s" of the fiche).
	float DurationSeconds()
	{
		return float(Math::Max(0, CVar_LastBulwarkDurationSeconds.GetInt()));
	}

	// The share (percent) of the damage taken during the effect that a protected unit recovers at the end ("une partie des dégâts subis": not decided).
	int HealPercent()
	{
		return Math::Min(100, Math::Max(0, CVar_LastBulwarkHealPercent.GetInt()));
	}

	// The health a protected unit cannot drop under.
	float FloorHealth()
	{
		return 1.f;
	}

	// One unit: protected when it is the hero's own, a teammate's or a MUTUAL ally's (allies-first rule, like the auras of 67bb8c8f3; an enemy, a neutral or a one-way ally is not) and it stands
	// inside the zone (the edge is inside).
	bool IsProtected(bool bOwn, bool bTeammate, bool bMutualAlly, float DistanceCm)
	{
		if (!(bOwn || bTeammate || bMutualAlly))
			return false;
		return DistanceCm >= 0.f && DistanceCm <= RadiusCm();
	}

	// The whole zone: one answer per unit (relations and distances are parallel lists); a unit without its data is left alone.
	TArray<bool> Plan(const TArray<bool>& Own, const TArray<bool>& Teammate, const TArray<bool>& MutualAlly, const TArray<float>& DistanceCm)
	{
		TArray<bool> Protected;
		for (int I = 0; I < Own.Num(); I++)
		{
			const bool bKnown = I < Teammate.Num() && I < MutualAlly.Num() && I < DistanceCm.Num();
			Protected.Add(bKnown && IsProtected(Own[I], Teammate[I], MutualAlly[I], DistanceCm[I]));
		}
		return Protected;
	}

	int CountOf(const TArray<bool>& Protected)
	{
		int Count = 0;
		for (int I = 0; I < Protected.Num(); I++)
		{
			if (Protected[I])
				Count++;
		}
		return Count;
	}

	// (CELEBORN-1156: the script twin DamageApplied is gone; the floor lives once, in the combat chain: HOLMorale::FloorCappedDamage, CELEBORN-1046.)

	// What a protected unit recovers at the end: the rule's share of the damage it took during the effect, never above what it lacks; a dead unit, or one without a maximum, gains nothing.
	float HealAtEnd(float DamageTaken, float Health, float MaxHealth)
	{
		if (DamageTaken <= 0.f || Health <= 0.f || MaxHealth <= 0.f)
			return 0.f;
		const float Share = DamageTaken * float(HealPercent()) / 100.f;
		return Math::Min(Share, Math::Max(0.f, MaxHealth - Health));
	}

	// CELEBORN-1156 (prio:53): the LAUNCH of the ultimate (rule only; the world binding is a C++ lot, see the report). STUB of the red commit: it accepts everything and poses nothing.
	int EffectId()
	{
		return 901; // HOLMorale::LastBulwarkEffectId (HOLMoraleRules.h:105; not exposed to script yet, TYPES_A_EXPOSER)
	}

	int RefusalNone() { return 0; }
	int RefusalLevel() { return 1; }
	int RefusalDead() { return 2; }
	int RefusalCooldown() { return 3; }

	struct FHOLLastBulwarkLaunch
	{
		bool bAccepted = false;
		int Refusal = 0;
		int NewCooldownEndMs = 0;
		int ProtectedCount = 0;
	}

	int UnlockLevel() { return 10; }

	// The cool-down of the ultimate, in ms. NOT in the fiche (Retours/Q-dernier-rempart-valeurs.md, report of CELEBORN-1156): one line to change.
	int CooldownMs()
	{
		return Math::Max(0, CVar_LastBulwarkCooldownSeconds.GetInt()) * 1000;
	}

	// The cast decision (the order of the refusals: the hero first, then the level, then the cool-down; a cool-down ends AT CooldownEndMs). An accepted cast writes the new end of the cool-down.
	FHOLLastBulwarkLaunch Decide(int HeroLevel, bool bHeroAlive, int CooldownEndMs, int NowMs)
	{
		FHOLLastBulwarkLaunch Result;
		Result.NewCooldownEndMs = CooldownEndMs;
		if (!bHeroAlive)
		{
			Result.Refusal = RefusalDead();
			return Result;
		}
		if (HeroLevel < UnlockLevel())
		{
			Result.Refusal = RefusalLevel();
			return Result;
		}
		if (NowMs < CooldownEndMs)
		{
			Result.Refusal = RefusalCooldown();
			return Result;
		}
		Result.bAccepted = true;
		Result.NewCooldownEndMs = NowMs + CooldownMs();
		return Result;
	}

	// The launch: the decision, then (accepted only) the effect on the morale state of each unit of Plan; the morale rule (C++, HOLMorale::Apply) keeps it for the rule's duration. States is parallel to
	// the relation lists. The world binding (reading the units of the zone and laying this effect on the real Mass units) is the C++ lot named in the report.
	FHOLLastBulwarkLaunch Launch(int HeroLevel, bool bHeroAlive, int CooldownEndMs, int NowMs, const TArray<bool>& Own, const TArray<bool>& Teammate, const TArray<bool>& MutualAlly, const TArray<float>& DistanceCm, TArray<FHOLMoraleStateData>& States)
	{
		FHOLLastBulwarkLaunch Result = Decide(HeroLevel, bHeroAlive, CooldownEndMs, NowMs);
		if (!Result.bAccepted)
			return Result;
		const TArray<bool> Protected = Plan(Own, Teammate, MutualAlly, DistanceCm);
		const FHOLMoraleEffectData Effect = HOLMorale::NativeMakeEffect(EffectId(), 0, 0, 0, int(DurationSeconds() * 1000.f), false);
		for (int I = 0; I < Protected.Num() && I < States.Num(); I++)
		{
			if (Protected[I])
			{
				HOLMorale::NativeApply(States[I], Effect, 0);
				Result.ProtectedCount++;
			}
		}
		return Result;
	}
}
