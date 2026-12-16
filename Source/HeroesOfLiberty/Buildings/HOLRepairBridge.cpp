// Copyright Epic Games, Inc. All Rights Reserved.

#include "Buildings/HOLRepairBridge.h"

#include "UObject/UObjectIterator.h"

UHOLRepairBridge* UHOLRepairBridge::Get()
{
	static TWeakObjectPtr<UClass> Cached;
	if (!Cached.IsValid() || Cached->HasAnyClassFlags(CLASS_NewerVersionExists))
	{
		Cached = nullptr;
		// Angelscript's hot reload keeps the older classes, flagged CLASS_NewerVersionExists.
		for (TObjectIterator<UClass> It; It; ++It)
		{
			if (It->IsChildOf(StaticClass()) && !It->HasAnyClassFlags(CLASS_Abstract | CLASS_NewerVersionExists | CLASS_Deprecated))
			{
				Cached = *It;
				break;
			}
		}
	}
	return Cached.IsValid() ? Cast<UHOLRepairBridge>(Cached->GetDefaultObject()) : nullptr;
}

bool UHOLRepairBridge::NativeCanRepair(const bool bOwnBuilding, const bool bFinished, const int32 DamageTaken, const int32 Workers)
{
	UHOLRepairBridge* Bridge = Get();
	return Bridge && Bridge->BP_CanRepair(bOwnBuilding, bFinished, DamageTaken, Workers);
}

float UHOLRepairBridge::NativePointsRepaired(const int32 MaxHealth, const int32 DamageTaken, const int32 Workers, const float DeltaSeconds, const bool bMasonry)
{
	UHOLRepairBridge* Bridge = Get();
	return Bridge ? Bridge->BP_PointsRepaired(MaxHealth, DamageTaken, Workers, DeltaSeconds, bMasonry) : 0.f;
}

int32 UHOLRepairBridge::NativeResourceCost(const int32 BuildingCost, const int32 MaxHealth, const int32 Points, const bool bMasonry)
{
	UHOLRepairBridge* Bridge = Get();
	return Bridge ? Bridge->BP_ResourceCost(BuildingCost, MaxHealth, Points, bMasonry) : 0;
}
