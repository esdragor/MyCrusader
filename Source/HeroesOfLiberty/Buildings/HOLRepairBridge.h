// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "UObject/Object.h"
#include "HOLRepairBridge.generated.h"

/**
 * Peasant repair (FARAMIR-1213, prio:81, D694 (4), D839): the C++ hooks' read of the repair rule, ENVELOPES ONLY (no rule here). The rule's single source is
 * Script/Buildings/HOLRepairRules.as (HOLRepairRules::CanRepair, PointsRepaired, ResourceCost; hol.Repair.* cvars); the script class deriving from this one
 * (Script/Buildings/HOLRepairBridge.as) forwards to it. Without the script class every call answers its neutral value: nobody may repair.
 */
UCLASS(Abstract)
class HEROESOFLIBERTY_API UHOLRepairBridge : public UObject
{
	GENERATED_BODY()

public:
	/** The script's instance (its class's default object), nullptr without a script class. Hot reload keeps older classes: the newest is looked up again. */
	static UHOLRepairBridge* Get();

	/** HOLRepairRules::CanRepair: false without the script class. */
	static bool NativeCanRepair(bool bOwnBuilding, bool bFinished, int32 DamageTaken, int32 Workers);
	/** HOLRepairRules::PointsRepaired (health points, fractional) in DeltaSeconds: 0 without the script class. */
	static float NativePointsRepaired(int32 MaxHealth, int32 DamageTaken, int32 Workers, float DeltaSeconds, bool bMasonry);
	/** HOLRepairRules::ResourceCost of one resource of the building's cost for Points health points: 0 without the script class. */
	static int32 NativeResourceCost(int32 BuildingCost, int32 MaxHealth, int32 Points, bool bMasonry);

	// The script overrides (Angelscript drops the BP_ prefix).
	UFUNCTION(BlueprintImplementableEvent, Category = "HOL|Repair")
	bool BP_CanRepair(bool bOwnBuilding, bool bFinished, int32 DamageTaken, int32 Workers);

	UFUNCTION(BlueprintImplementableEvent, Category = "HOL|Repair")
	float BP_PointsRepaired(int32 MaxHealth, int32 DamageTaken, int32 Workers, float DeltaSeconds, bool bMasonry);

	UFUNCTION(BlueprintImplementableEvent, Category = "HOL|Repair")
	int32 BP_ResourceCost(int32 BuildingCost, int32 MaxHealth, int32 Points, bool bMasonry);
};
