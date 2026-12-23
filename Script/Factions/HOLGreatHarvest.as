// GALADRIEL-V4A (D681 (2), D36, D55; Docs/GDD/Factions/LegionsNoires/SeigneurDamne.md, "Grande Moisson"): the SELECTION rule of the Damned Lord's level 10 ultimate, pure script.
// In the announced zone the ORDINARY enemy units under ~25 % of their health are EXECUTED (heroes never: D37, D57); the caller (the later kit of the Damned Lord, D681 (2))
// passes the health of the enemies of the zone and applies the executions. Nothing here reads the world. Tested in Script/Tests/HOLGreatHarvest_Test.as.
// Not written here, still to decide (Retours/Q-grande-moisson-valeurs-V4A.md): the health the Lord regains per execution, the Moisson stacks set to the maximum, the elite units.
const FConsoleVariable CVar_GreatHarvestPercent("hol.DamnedLord.GreatHarvestPercent", 25);
const FConsoleVariable CVar_GreatHarvestHealPercent("hol.DamnedLord.GreatHarvestHealPercent", 10);
const FConsoleVariable CVar_GreatHarvestHealCapPercent("hol.DamnedLord.GreatHarvestHealCapPercent", 50);

namespace HOLGreatHarvest
{
	// The share of health (in percent of the maximum) under which an ordinary enemy is executed; "~25 %" of the fiche, one line to change (hol.DamnedLord.GreatHarvestPercent).
	int ThresholdPercent()
	{
		return Math::Min(100, Math::Max(0, CVar_GreatHarvestPercent.GetInt()));
	}

	// One target: executed when it is alive, is not a hero, and its health is STRICTLY under the threshold share of its maximum.
	bool IsExecuted(float Health, float MaxHealth, bool bIsHero)
	{
		if (bIsHero || MaxHealth <= 0.f || Health <= 0.f)
			return false;
		return Health * 100.f < MaxHealth * float(ThresholdPercent());
	}

	// The whole zone: one answer per target (health, maximum and hero flag are parallel lists); a target without a maximum or a flag is left alone.
	TArray<bool> Plan(const TArray<float>& Health, const TArray<float>& MaxHealth, const TArray<bool>& IsHero)
	{
		TArray<bool> Executed;
		for (int I = 0; I < Health.Num(); I++)
		{
			const bool bKnown = I < MaxHealth.Num() && I < IsHero.Num();
			Executed.Add(bKnown && IsExecuted(Health[I], MaxHealth[I], IsHero[I]));
		}
		return Executed;
	}

	// How many the plan executes (the Lord's heal and the Moisson count follow it).
	int CountOf(const TArray<bool>& Executed)
	{
		int Count = 0;
		for (int I = 0; I < Executed.Num(); I++)
		{
			if (Executed[I])
				Count++;
		}
		return Count;
	}

	// GALADRIEL-V4B (Retours/Q-grande-moisson-valeurs-V4A.md Q1, default A): the share of the Lord's maximum health he regains per execution, and the cap per cast.
	int HealPercent()
	{
		return Math::Min(100, Math::Max(0, CVar_GreatHarvestHealPercent.GetInt()));
	}

	int HealCapPercent()
	{
		return Math::Min(100, Math::Max(0, CVar_GreatHarvestHealCapPercent.GetInt()));
	}

	// The health the Lord regains for a number of executions: per-execution share of his maximum, never above the per-cast cap share.
	float HealOf(int Executions, float LordMaxHealth)
	{
		if (Executions <= 0 || LordMaxHealth <= 0.f)
			return 0.f;
		const float PerExecution = LordMaxHealth * float(HealPercent()) / 100.f;
		const float Cap = LordMaxHealth * float(HealCapPercent()) / 100.f;
		return Math::Min(PerExecution * float(Executions), Cap);
	}

	// What the Lord actually gains: the heal, but never above what he lacks; a dead Lord gains nothing.
	float HealApplied(float LordHealth, float LordMaxHealth, int Executions)
	{
		if (LordHealth <= 0.f || LordMaxHealth <= 0.f)
			return 0.f;
		return Math::Min(HealOf(Executions, LordMaxHealth), Math::Max(0.f, LordMaxHealth - LordHealth));
	}
}

// GALADRIEL-1120 (D1089, prio:55): the CALLER's pure part. STUBS on the first commit (the test is red); the world-touching part is Script/Factions/HOLGreatHarvestCast.as.
const FConsoleVariable CVar_GreatHarvestRadiusCm("hol.DamnedLord.GreatHarvestRadiusCm", 1000);
const FConsoleVariable CVar_GreatHarvestDelayMs("hol.DamnedLord.GreatHarvestDelayMs", 3000);

struct FHOLGreatHarvestZone
{
	FVector Centre = FVector(0.0, 0.0, 0.0);
	double ImpactSeconds = 0.0;
	bool bActive = false;
}

namespace HOLGreatHarvest
{
	double RadiusCm()
	{
		return double(Math::Max(0, CVar_GreatHarvestRadiusCm.GetInt()));
	}

	double DelaySeconds()
	{
		return double(Math::Max(0, CVar_GreatHarvestDelayMs.GetInt())) / 1000.0;
	}

	FHOLGreatHarvestZone Announce(const FVector& Centre, double NowSeconds, double DelaySeconds)
	{
		FHOLGreatHarvestZone Zone;
		Zone.Centre = Centre;
		Zone.ImpactSeconds = NowSeconds + Math::Max(0.0, DelaySeconds);
		Zone.bActive = true;
		return Zone;
	}

	// True ONCE, at the first tick at or after the impact; the zone is then spent (bActive false).
	bool Tick(FHOLGreatHarvestZone& Zone, double NowSeconds)
	{
		if (!Zone.bActive || NowSeconds < Zone.ImpactSeconds)
			return false;
		Zone.bActive = false;
		return true;
	}

	TArray<int> Victims(const TArray<int>& Ids, const TArray<FVector>& Locations, const TArray<float>& Health, const TArray<float>& MaxHealth, const TArray<bool>& IsHero, const FVector& Centre, double Radius)
	{
		// Zone first (distance to the centre <= radius), then the rule (Plan); ids come back in the caller's order. A target without a location or an id is left alone.
		TArray<int> Chosen;
		const TArray<bool> Executed = Plan(Health, MaxHealth, IsHero);
		const double RadiusSquared = Radius * Radius;
		for (int I = 0; I < Executed.Num(); I++)
		{
			if (!Executed[I] || I >= Ids.Num() || I >= Locations.Num())
				continue;
			const double Dx = Locations[I].X - Centre.X;
			const double Dy = Locations[I].Y - Centre.Y;
			const double Dz = Locations[I].Z - Centre.Z;
			if (Dx * Dx + Dy * Dy + Dz * Dz <= RadiusSquared)
				Chosen.Add(Ids[I]);
		}
		return Chosen;
	}
}

// CELEBORN-2150 (D1089, prio:55): the casts waiting for their impact. The server (HOLRpcPlayer) keeps one strike per announced Great Harvest and ticks the list.
// Pure; the world-touching part is Script/Factions/HOLGreatHarvestCast.as.
struct FHOLGreatHarvestStrike
{
	int LordUnitId = -1;
	FHOLGreatHarvestZone Zone;
}

namespace HOLGreatHarvest
{
	FHOLGreatHarvestStrike Begin(int LordUnitId, const FVector& Centre, double NowSeconds, double DelaySeconds)
	{
		FHOLGreatHarvestStrike Strike;
		Strike.LordUnitId = LordUnitId;
		Strike.Zone = Announce(Centre, NowSeconds, DelaySeconds);
		return Strike;
	}

	// The Lords whose impact is due at NowSeconds, in the list's order; a due strike is spent and leaves the list, the others wait.
	TArray<int> TickStrikes(TArray<FHOLGreatHarvestStrike>& Strikes, double NowSeconds)
	{
		TArray<int> Due;
		for (int I = 0; I < Strikes.Num(); I++)
		{
			if (Tick(Strikes[I].Zone, NowSeconds))
				Due.Add(Strikes[I].LordUnitId);
		}
		for (int I = Strikes.Num() - 1; I >= 0; I--)
		{
			if (!Strikes[I].Zone.bActive)
				Strikes.RemoveAt(I);
		}
		return Due;
	}
}

// CELEBORN-2150b (D1089, D681 (2), prio:55): the DECISION of the kit's level 10 cell (the Damned Lord's Great Harvest): who may cast it and when. Same shape as HOLLastBulwark::Decide.
// The cool-down is NOT in the fiche (Retours/Q-grande-moisson-cellule-2210.md): one cvar, default 120 s.
const FConsoleVariable CVar_GreatHarvestCooldownSeconds("hol.DamnedLord.GreatHarvestCooldownSeconds", 120);
const FConsoleVariable CVar_GreatHarvestUnlockLevel("hol.DamnedLord.GreatHarvestUnlockLevel", 10);

struct FHOLGreatHarvestLaunch
{
	bool bAccepted = false;
	int Refusal = 0;
	int NewCooldownEndMs = 0;
}

namespace HOLGreatHarvest
{
	int RefusalNone() { return 0; }
	int RefusalLevel() { return 1; }
	int RefusalDead() { return 2; }
	int RefusalCooldown() { return 3; }

	// CELEBORN-1027 (same answer as Q-dernier-rempart-niveau, default C): the level the cell opens at, 10 = the sheet. The hero's max level is 10 (HOLHeroXP::MaxLevel, CELEBORN-1925), so the default is
	// reachable; the cvar stays a shortcut to try the cell early (hol.DamnedLord.GreatHarvestUnlockLevel 6, scenario great_harvest_cell).
	int UnlockLevel() { return Math::Max(1, CVar_GreatHarvestUnlockLevel.GetInt()); }

	// CELEBORN-0957 (D1089): the index of the slot's PowerCooldownEndMs that mirrors the recharge to the clients (read by HOLGameScreen.cpp, constant HarvestMirrorIndex). Index 8: the table holds
	// 12 powers (AHOLGameState::MaxFactionPowers); 0 is the Seal, 7 the Curse, 8-10 the Dawn Reinforcements column, which a Legions seat never holds.
	int MirrorCooldownIndex() { return 8; }

	int CooldownMs()
	{
		return Math::Max(0, CVar_GreatHarvestCooldownSeconds.GetInt()) * 1000;
	}

	FHOLGreatHarvestLaunch Decide(int HeroLevel, bool bHeroAlive, int CooldownEndMs, int NowMs)
	{
		// The order of the refusals: the Lord first, then the level, then the cool-down (a cool-down ends AT CooldownEndMs). An accepted cast writes the new end of the cool-down.
		FHOLGreatHarvestLaunch Result;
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
}
