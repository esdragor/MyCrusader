// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Kismet/BlueprintFunctionLibrary.h"
#include "HOLZoneEffectLibrary.generated.h"

/**
 * The zone rules (HOLZoneEffect, Simulation/HOLZoneEffectRules.h, C++, applied by the server) for Angelscript (namespace HOLZoneEffect there):
 * the script reads the ONE source (D839: its former copy HOLGroundAbility::IsInZone / ZoneActive is retired) and puts the Seal of Light
 * down through StartLightSeal (the hero subsystem keeps the zone). Wrappers only: no rule here.
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLZoneEffectLibrary : public UBlueprintFunctionLibrary
{
	GENERATED_BODY()

public:
	/** HOLZoneEffect::IsInZone (centimetres, the edge counts as inside). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Zone")
	static bool IsInZone(int32 CenterXCm, int32 CenterYCm, int32 RadiusCm, int32 PointXCm, int32 PointYCm);

	/** HOLZoneEffect::ZoneActive (milliseconds, from StartMs, over at StartMs + DurationMs). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Zone")
	static bool ZoneActive(int32 StartMs, int32 DurationMs, int32 NowMs);

	/** HOLZoneEffect::GetSpeedPercent. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Zone")
	static int32 GetSpeedPercent(bool bEnemyOfOwner, bool bInZone, bool bActive, int32 SlowPercent);

	/** HOLZoneEffect::LightSealRadiusCm (D859). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Zone")
	static int32 GetLightSealRadiusCm();

	/** HOLZoneEffect::LightSealDurationMs (D859). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Zone")
	static int32 GetLightSealDurationMs();

	/** HOLZoneEffect::LightSealSlowPercent (D859). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Zone")
	static int32 GetLightSealSlowPercent();

	/**
	 * UHOLHeroSubsystem::StartLightSeal: the slot puts a Seal of Light at Center (server or solo only). The range (800 cm) and the cool-down
	 * (40 s) are checked by the caller from the UnitAbilities line. False: no world, no subsystem, on a client or out of range of the slots.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Zone", meta = (WorldContext = "WorldContextObject"))
	static bool StartLightSeal(const UObject* WorldContextObject, int32 Slot, FVector Center);

	/** UHOLHeroSubsystem::StartReinforcements (D689, D391): the slot calls SquadSize Virtuous Knights at Center; the light column stands AnnounceMs, then the whole squad arrives or nothing. The order's rules are the script's (HOLDawnReinforcements::CanCall). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Zone", meta = (WorldContext = "WorldContextObject"))
	static bool StartReinforcements(const UObject* WorldContextObject, int32 Slot, FVector Center, int32 SquadSize, int32 SquadPopulation, int32 PopulationCap, int32 AnnounceMs);

	/** The light columns standing (the calls waiting to arrive), all slots: the enemy sees them too. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Zone", meta = (WorldContext = "WorldContextObject"))
	static int32 GetReinforcementColumnCount(const UObject* WorldContextObject);

	/** UHOLHeroSubsystem::StartNecroCurseSlow (D964): the slot lays the Necromancer curse's walk slow (RadiusCm, DurationMs, SlowPercent) at Center; the script rule HOLNecroCurse reads the numbers from the constants below. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Zone", meta = (WorldContext = "WorldContextObject"))
	static bool StartNecroCurseSlow(const UObject* WorldContextObject, int32 Slot, FVector Center, int32 RadiusCm, int32 DurationMs, int32 SlowPercent);

	/** HOLZoneEffect::NecroCurseSlowPercent / DurationMs / RadiusCm (D964). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Zone")
	static int32 GetNecroCurseSlowPercent();
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Zone")
	static int32 GetNecroCurseSlowDurationMs();
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Zone")
	static int32 GetNecroCurseSlowRadiusCm();

	/** UHOLHeroSubsystem::StartSacredLight (D689): the slot puts a healing zone (about 5 s) at Center. The cost (25 Honour) and the cool-down (20 s) are the caller's. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Zone", meta = (WorldContext = "WorldContextObject"))
	static bool StartSacredLight(const UObject* WorldContextObject, int32 Slot, FVector Center);

	/** UHOLHealProcessor::ConfigureHonor (S1-e): one Honor per HpPerPoint hit points healed, up to Cap (the script's HonorHealPerPoint / HonorCap); 0 = off. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Zone")
	static void ConfigureHealHonor(int32 HpPerPoint, int32 Cap, int32 KillGain, int32 KillRadiusCm);

	/** HOLZoneEffect::SacredLightRadiusCm / DurationMs / HealPerSecond (D689). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Zone")
	static int32 GetSacredLightRadiusCm();
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Zone")
	static int32 GetSacredLightDurationMs();
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Zone")
	static int32 GetSacredLightHealPerSecond();

	/** How many zones of the hero subsystem are active now (UHOLHeroSubsystem::GetZones, ZoneActive at GetZoneNowMs); 0 without a world. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Zone", meta = (WorldContext = "WorldContextObject"))
	static int32 GetActiveZoneCount(const UObject* WorldContextObject);
};
