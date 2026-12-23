// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Kismet/BlueprintFunctionLibrary.h"
#include "HOLUnitScriptLibrary.generated.h"

/** GALADRIEL-2230 (D1029): one logged death (UHOLUnitSubsystem::RecordUnitDeath): the Necromancer's raise reads them, the rule is script (HOLRaiseOrder). */
USTRUCT(BlueprintType)
struct FHOLUnitDeathRecord
{
	GENERATED_BODY()
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Units")
	int32 Sequence = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Units")
	int32 OwnerSlot = INDEX_NONE;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Units")
	FName TypeName;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Units")
	FVector Location = FVector::ZeroVector;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Units")
	float TimeSeconds = 0.f;
};

/**
 * Where a unit is and whether it lives, for Angelscript (a binding to expose, D839): what HOLFollowOrders.as needs to read the followed unit and the
 * follower at each order step (Auto_Journey_File.md l.118). It reads HOLUnitView::Find, so it answers the same on the server, in solo and on a client
 * (the units this machine knows). Unit ids are int32 here (script). A unit Dying or garrisoned is not found: reported as not alive.
 * A rule has no copy: this only carries.
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLUnitScriptLibrary : public UBlueprintFunctionLibrary
{
	GENERATED_BODY()

public:
	/** True when the unit is known to this machine and alive; its position (cm) in OutLocation. False: unknown id, dying, garrisoned or no world (OutLocation set to zero). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static bool GetUnitLocation(const UObject* WorldContextObject, int32 UnitId, FVector& OutLocation);

	/** True when the unit is known to this machine and alive (not dying, not garrisoned). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static bool IsUnitAlive(const UObject* WorldContextObject, int32 UnitId);

	/** The living enemies of the unit within Radius (cm) of it: ids in OutIds, positions in OutLocations (same order). True when the unit itself is known (alive); false and both arrays empty otherwise. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static bool GetEnemiesNear(const UObject* WorldContextObject, int32 UnitId, float Radius, TArray<int32>& OutIds, TArray<FVector>& OutLocations);

	/** GLORFINDEL-1040 (measure, not exposed to script): how many times GetEnemiesNear has gathered every unit of the world (HOLUnitView::Gather) since the process started. */
	static int32 GetEnemyGatherCount() { return EnemyGatherCount; }

	/** GLORFINDEL-1308 (measure, not exposed to script): how many times GetAttackRange has gone to the unit type table (LoadSynchronous + FindRow) since the process started. */
	static int32 GetAttackRangeLookupCount() { return AttackRangeLookupCount; }

	/** The attack range (cm, between the two bodies' edges) of the unit's type; 0 when the unit is unknown, dying or the type table is not there. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static float GetAttackRange(const UObject* WorldContextObject, int32 UnitId);

	/** Sceau (D839): true when the unit is known to this machine (alive, not dying); its owner's slot in OutOwnerSlot (INDEX_NONE otherwise). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static bool GetUnitOwner(const UObject* WorldContextObject, int32 UnitId, int32& OutOwnerSlot);

	/** Sceau (D839): the unit's type row name (Monk, Spearman...); NAME_None when the unit is unknown, dying or garrisoned. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static FName GetUnitType(const UObject* WorldContextObject, int32 UnitId);

	/** Suivre « pas d'ordre » (D839): true when the unit is known to this machine (alive, not dying, not garrisoned) and holds no
	 *  order: its move queue is empty (EHOLMovePhase::None) and its activity is Idle. The Follow step queues over it only then
	 *  (HOLFollowBridge.as passes !IsUnitIdle as bPlayerOrderActive). False otherwise: an order in progress, or an unknown,
	 *  dying or garrisoned unit, or no world. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static bool IsUnitIdle(const UObject* WorldContextObject, int32 UnitId);

	/** GALADRIEL-2230: the bounded log of deaths (oldest first); empty without the unit subsystem. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static void GetRecentDeaths(const UObject* WorldContextObject, TArray<FHOLUnitDeathRecord>& OutDeaths);

	/** GALADRIEL-2230: removes a raised body from the log; false when it is gone. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static bool TakeDeath(const UObject* WorldContextObject, int32 Sequence);

	/** GALADRIEL-2230: queues the birth of one unit of TypeName for OwnerSlot around Location (server; the population cap is the birth's); false for an unknown type or slot. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static bool SpawnUnitFor(const UObject* WorldContextObject, int32 OwnerSlot, FName TypeName, FVector Location);

	/** GALADRIEL-1300 (D184, Cursed Cemetery): SpawnUnitFor for a TEMPORARY unit: outside the population, removed alive (no body) LifetimeSeconds after its birth (UHOLUnitSubsystem::ExpireTemporaryUnits); false for an unknown type or slot, or a lifetime of 0 or less. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static bool SpawnTemporaryUnitFor(const UObject* WorldContextObject, int32 OwnerSlot, FName TypeName, FVector Location, float LifetimeSeconds);

	/** GALADRIEL-1300: one entry (the owner's slot) per living temporary unit, to count them against a cap; empty without the unit subsystem. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static void GetTemporaryUnitOwners(const UObject* WorldContextObject, TArray<int32>& OutOwners);

	/** CELEBORN-1530 (necromancer life drain): a living unit's health points on the server and in solo (the simulation's FHOLUnitStateFragment::CurrentHealth)
	 *  and its maximum (HOLCombat::GetMaxHealth at its level and technology). False, both outputs 0, for an unknown, dying or garrisoned unit, on a pure client (no entity) or without a world. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static bool GetUnitHealth(const UObject* WorldContextObject, int32 UnitId, float& OutHealth, float& OutMaxHealth);

	/** CELEBORN-1530 (necromancer life drain; server and solo): takes at most Amount health points from ToUnitId (never more than it has) and gives them to FromUnitId
	 *  (never above its maximum); returns the points actually taken from the victim (0 when either unit is unknown, dying or garrisoned, Amount <= 0, or on a client).
	 *  A victim brought to 0 dies by the normal dying path (HOLCombatProcessor::FinishDying: corpse, death log). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static float DrainUnitHealth(const UObject* WorldContextObject, int32 FromUnitId, int32 ToUnitId, float Amount);

	/** GALADRIEL-1120 (D1089, Grande Moisson; server and solo): removes the unit by the normal dying path: its health is brought to 0 (HOLCombatProcessor::FinishDying then runs: corpse, death log,
	 *  Relève impie). Returns the health points removed; 0 for an unknown, dying or garrisoned unit, on a client or without a world. The rule (who is executed) is script (HOLGreatHarvest). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static float ExecuteUnit(const UObject* WorldContextObject, int32 UnitId);

	/** GALADRIEL-1120 (D1089): gives a living unit up to Amount health points, never above its maximum; returns the points actually given (0 for an unknown, dying or garrisoned unit, Amount <= 0, a client). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static float HealUnit(const UObject* WorldContextObject, int32 UnitId, float Amount);

	/** CELEBORN-2047 (Moisson of the Damned Lord): the ids of the living units of TypeName this machine simulates (server, solo; none on a client). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static void GetUnitsOfType(const UObject* WorldContextObject, FName TypeName, TArray<int32>& OutIds);

	/** CELEBORN-2047 (Moisson; server and solo): lays on a living unit the morale effect HOLMorale::HarvestEffectId: DamagePercent more damage dealt and AttackSpeedPercent more attack rate (the caps of the morale rule
	 *  apply) for DurationMs. It REPLACES the effect of this id the unit already carries (stacks that fell); a percent of 0 or less on both levers only takes it off. False for an unknown, dying or garrisoned unit,
	 *  a unit without morale, a duration of 0 or less, a unit already full of effects, a client. The rule (the stacks) is script (HOLHarvestStacks.as). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Units", meta = (WorldContext = "WorldContextObject"))
	static bool SetUnitStatBonus(const UObject* WorldContextObject, int32 UnitId, int32 DamagePercent, int32 AttackSpeedPercent, int32 DurationMs);

private:
	static int32 EnemyGatherCount;
	static int32 AttackRangeLookupCount;
};
