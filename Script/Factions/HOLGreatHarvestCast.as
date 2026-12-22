// GALADRIEL-1120 (D1089, prio:55; Docs/GDD/Factions/LegionsNoires/SeigneurDamne.md, "Grande Moisson"): the world-touching part of the Damned Lord's level 10 ultimate (server and solo).
// The rule (who is executed, the heal, the announced zone) is pure script in HOLGreatHarvest.as and tested in HOLGreatHarvest_Test.as; this file only carries it to the units:
// HOLUnitScript::GetEnemiesNear / GetUnitHealth / GetUnitType (reads), ExecuteUnit / HealUnit (the two bindings of this lot, HOLUnitScriptLibrary.cpp, NOT COMPILED yet).
// The Mass bindings need a simulated world: not unit-tested here (same as HOLNecroCurse.as ApplyNow).
// CELEBORN-2150: active (was .as.pending); Begin / Strike below are called by the RPC actor (HOLRpcPlayer StartGreatHarvestNow, TickGreatHarvest). Not carried yet: "the Moisson passes to its maximum" (no script binding to the Moisson stacks exists: TYPES_A_EXPOSER, see the report).
const int GreatHarvestArmourHero = 9; // EHOLArmorCategory::Hero (HOLUnitTypes.h)

namespace HOLGreatHarvestCast
{
	// The zone is announced at the Lord's position (his unit id, now): the state the RPC actor keeps until the impact (HOLGreatHarvest::Tick).
	FHOLGreatHarvestZone Announce(int LordUnitId, double NowSeconds)
	{
		FVector Centre = FVector(0.0, 0.0, 0.0);
		if (!HOLUnitScript::GetUnitLocation(LordUnitId, Centre))
			return FHOLGreatHarvestZone();
		return HOLGreatHarvest::Announce(Centre, NowSeconds, HOLGreatHarvest::DelaySeconds());
	}

	bool IsHeroType(FName TypeName)
	{
		FHOLUnitTypeSummary Unit;
		if (!HOLProductionTables::FindUnitType(TypeName, Unit))
			return false;
		return Unit.ArmorCategories.Contains(GreatHarvestArmourHero);
	}

	// Server: announces the Lord's cast (his place, now) and returns the strike to keep until the impact; an inactive zone (Lord gone) gives an empty strike (LordUnitId -1).
	FHOLGreatHarvestStrike Begin(int LordUnitId, double NowSeconds)
	{
		const FHOLGreatHarvestZone Zone = Announce(LordUnitId, NowSeconds);
		FHOLGreatHarvestStrike Strike;
		if (!Zone.bActive)
			return Strike;
		Strike.LordUnitId = LordUnitId;
		Strike.Zone = Zone;
		return Strike;
	}

	// The impact NOW: the ordinary enemies of the zone under the threshold are executed, the Lord regains the heal of the executions (capped per cast, never above what he lacks).
	// Returns the number of executions; 0 when the Lord is gone or nobody is picked.
	int ApplyNow(int LordUnitId, const FHOLGreatHarvestZone& Zone)
	{
		float32 LordHealth = 0.f;
		float32 LordMax = 0.f;
		if (!HOLUnitScript::GetUnitHealth(LordUnitId, LordHealth, LordMax))
			return 0;
		const double Radius = HOLGreatHarvest::RadiusCm();
		TArray<int> EnemyIds;
		TArray<FVector> EnemyLocations;
		HOLUnitScript::GetEnemiesNear(LordUnitId, float(Radius) * 2.f, EnemyIds, EnemyLocations);
		TArray<float> Health;
		TArray<float> MaxHealth;
		TArray<bool> IsHero;
		for (int I = 0; I < EnemyIds.Num(); I++)
		{
			float32 TargetHealth = 0.f;
			float32 TargetMax = 0.f;
			HOLUnitScript::GetUnitHealth(EnemyIds[I], TargetHealth, TargetMax);
			Health.Add(TargetHealth);
			MaxHealth.Add(TargetMax);
			IsHero.Add(IsHeroType(HOLUnitScript::GetUnitType(EnemyIds[I])));
		}
		const TArray<int> Victims = HOLGreatHarvest::Victims(EnemyIds, EnemyLocations, Health, MaxHealth, IsHero, Zone.Centre, Radius);
		int Executed = 0;
		for (int I = 0; I < Victims.Num(); I++)
		{
			if (HOLUnitScript::ExecuteUnit(Victims[I]) > 0.f)
				Executed++;
		}
		const float Heal = HOLGreatHarvest::HealApplied(LordHealth, LordMax, Executed);
		if (Heal > 0.f)
			HOLUnitScript::HealUnit(LordUnitId, Heal);
		Log(n"LogHOLMatch", f"Great Harvest: {Executed} executed in the zone, the Lord {LordUnitId} healed by {Heal}");
		return Executed;
	}
}

