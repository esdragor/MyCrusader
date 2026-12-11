// Copyright Epic Games, Inc. All Rights Reserved.

#include "Buildings/HOLGateNav.h"
#include "Buildings/HOLBuilding.h"
#include "NavAreas/NavArea_Null.h"
#include "NavigationData.h"
#include "NavMesh/RecastNavMesh.h"
#include "Player/HOLWallLineBridge.h"

DEFINE_LOG_CATEGORY_STATIC(LogHOLGateNav, Display, All);

namespace
{
	/** The type of the last gate seen (the rule only asks "is a gate of this owner open to this seat"), and the filters made from it. */
	struct FGateFilters
	{
		FName GateType;
		TWeakObjectPtr<const ANavigationData> Nav;
		TMap<int32, FSharedConstNavQueryFilter> BySeat;
	};
	FGateFilters GateFilters;
}

TSubclassOf<UNavArea> HOLGateNav::GetSeatArea(const int32 OwnerSeat)
{
	switch (OwnerSeat)
	{
	case 0: return UNavArea_GateSeat0::StaticClass();
	case 1: return UNavArea_GateSeat1::StaticClass();
	case 2: return UNavArea_GateSeat2::StaticClass();
	case 3: return UNavArea_GateSeat3::StaticClass();
	case 4: return UNavArea_GateSeat4::StaticClass();
	case 5: return UNavArea_GateSeat5::StaticClass();
	case 6: return UNavArea_GateSeat6::StaticClass();
	case 7: return UNavArea_GateSeat7::StaticClass();
	default: return nullptr;
	}
}

TSubclassOf<UNavAreaBase> HOLGateNav::GetObstacleArea(const AHOLBuilding& Building)
{
	TMap<uint64, uint32> Cache;
	const int32 Owner = Building.GetOwnerPlayer();
	if (Building.IsFinished() && Owner >= 0 && Owner < NumSeats && UHOLWallLineBridge::NativeGatePassMask(&Building, Cache) != 0)
	{
		if (GateFilters.GateType != Building.GetTypeName())
		{
			GateFilters.GateType = Building.GetTypeName();
			GateFilters.BySeat.Reset();
		}
		UE_LOG(LogHOLGateNav, Display, TEXT("GATEDIAG area: gate %s owner %d finished, area %s (PassMask != 0)"), *Building.GetTypeName().ToString(), Owner, *GetNameSafe(GetSeatArea(Owner)));
		return GetSeatArea(Owner);
	}
	UE_LOG(LogHOLGateNav, Display, TEXT("GATEDIAG area: building %s owner %d finished %d -> Null area"), *Building.GetTypeName().ToString(), Owner, Building.IsFinished() ? 1 : 0);
	return UNavArea_Null::StaticClass();
}

FSharedConstNavQueryFilter HOLGateNav::GetUnitFilter(const ANavigationData* NavData, const int32 UnitSeat)
{
	if (!NavData || GateFilters.GateType.IsNone())
	{
		return nullptr;
	}
	if (GateFilters.Nav.Get() != NavData)
	{
		GateFilters.Nav = NavData;
		GateFilters.BySeat.Reset();
	}
	// Seats out of 0..7 (neutral, none) share one filter: every gate refuses them.
	const int32 Key = UnitSeat >= 0 && UnitSeat < NumSeats ? UnitSeat : INDEX_NONE;
	if (const FSharedConstNavQueryFilter* Found = GateFilters.BySeat.Find(Key))
	{
		return *Found;
	}
	FSharedNavQueryFilter Filter = NavData->GetDefaultQueryFilter()->GetCopy();
	for (int32 Owner = 0; Owner < NumSeats; ++Owner)
	{
		const int32 AreaId = NavData->GetAreaID(GetSeatArea(Owner));
		if (AreaId != INDEX_NONE && !UHOLWallLineBridge::NativeGatePassesUnit(GateFilters.GateType, Owner, Key))
		{
			Filter->SetExcludedArea(static_cast<uint8>(AreaId));
		}
		UE_LOG(LogHOLGateNav, Display, TEXT("GATEDIAG filter: unit seat %d, gate owner %d area id %d, passes %d"), Key, Owner, AreaId,
			UHOLWallLineBridge::NativeGatePassesUnit(GateFilters.GateType, Owner, Key) ? 1 : 0);
	}
	GateFilters.BySeat.Add(Key, Filter);
	return Filter;
}

void HOLGateNav::LogNavProbe(const ANavigationData* NavData, const float X)
{
	const ARecastNavMesh* Recast = Cast<ARecastNavMesh>(NavData);
	if (!Recast)
	{
		return;
	}
	// One line per x offset (the wall at X, the gate block +-50), a letter per 25 cm in y from -400 to 400: '.' no navmesh within 10 cm, else the area id (hex digit).
	for (const float Dx : { -75.f, -50.f, -25.f, 0.f, 25.f, 50.f, 75.f })
	{
		FString Line;
		for (float Y = -400.f; Y <= 400.f; Y += 25.f)
		{
			FNavLocation Loc;
			if (Recast->ProjectPoint(FVector(X + Dx, Y, 0.f), Loc, FVector(12.f, 12.f, 500.f)))
			{
				Line += FString::Printf(TEXT("%x"), static_cast<uint32>(Recast->GetPolyAreaID(Loc.NodeRef)) & 0xF);
			}
			else
			{
				Line += TEXT(".");
			}
		}
		UE_LOG(LogHOLGateNav, Display, TEXT("GATEDIAG probe x %.0f (y -400..400 step 25): %s"), X + Dx, *Line);
	}
}

bool HOLGateNav::Raycast(const ANavigationData* NavData, const int32 UnitSeat, const FVector& From, const FVector& To, FVector& OutHit)
{
	const FSharedConstNavQueryFilter Filter = GetUnitFilter(NavData, UnitSeat);
	const bool bBlockedDefault = NavData->Raycast(From, To, OutHit, NavData->GetDefaultQueryFilter());
	if (!Filter.IsValid())
	{
		return bBlockedDefault;
	}
	const bool bBlocked = NavData->Raycast(From, To, OutHit, Filter);
	if (bBlocked && !bBlockedDefault)
	{
		UE_LOG(LogHOLGateNav, Display, TEXT("GATEDIAG ray seat %d (%.0f, %.0f) -> (%.0f, %.0f): default filter clear, seat filter BLOCKED (a gate refuses this seat)"), UnitSeat, From.X, From.Y, To.X, To.Y);
	}
	return bBlocked;
}
