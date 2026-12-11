// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "AI/Navigation/NavQueryFilter.h"
#include "NavAreas/NavArea.h"
#include "HOLGateNav.generated.h"

class AHOLBuilding;
class ANavigationData;

// CELEBORN-1213 (D892): the navmesh side of the gate's passage by camp. A FINISHED gate's NavObstacle carries the area of its OWNER's
// seat (instead of UNavArea_Null, closed to all): walkable for the navmesh, and every unit's path query excludes the areas of the
// seats whose gate refuses it (HOLWallLine::GatePassesUnit, the ONE rule, asked through UHOLWallLineBridge: never copied here).
// One class per seat (seats 0..7): the area is an id of the navmesh, the filter an exclusion per id.
UCLASS()
class HEROESOFLIBERTY_API UNavArea_GateSeat0 : public UNavArea { GENERATED_BODY() };
UCLASS()
class HEROESOFLIBERTY_API UNavArea_GateSeat1 : public UNavArea { GENERATED_BODY() };
UCLASS()
class HEROESOFLIBERTY_API UNavArea_GateSeat2 : public UNavArea { GENERATED_BODY() };
UCLASS()
class HEROESOFLIBERTY_API UNavArea_GateSeat3 : public UNavArea { GENERATED_BODY() };
UCLASS()
class HEROESOFLIBERTY_API UNavArea_GateSeat4 : public UNavArea { GENERATED_BODY() };
UCLASS()
class HEROESOFLIBERTY_API UNavArea_GateSeat5 : public UNavArea { GENERATED_BODY() };
UCLASS()
class HEROESOFLIBERTY_API UNavArea_GateSeat6 : public UNavArea { GENERATED_BODY() };
UCLASS()
class HEROESOFLIBERTY_API UNavArea_GateSeat7 : public UNavArea { GENERATED_BODY() };

namespace HOLGateNav
{
	constexpr int32 NumSeats = 8;

	/** The area class of a gate owned by OwnerSeat (0..7); nullptr outside. */
	HEROESOFLIBERTY_API TSubclassOf<UNavArea> GetSeatArea(int32 OwnerSeat);

	/**
	 * The area a gate Building's NavObstacle takes: its owner's seat area when the building is a FINISHED gate that lets at least one
	 * seat through (UHOLWallLineBridge::NativeGatePassMask, the script's rule), else UNavArea_Null (a site, a foundation, any other building:
	 * closed to all). Also notes the gate's type for the filters.
	 */
	HEROESOFLIBERTY_API TSubclassOf<UNavAreaBase> GetObstacleArea(const AHOLBuilding& Building);

	/**
	 * The path query filter of the units of UnitSeat on NavData: the default filter with every seat area of a gate that refuses
	 * UnitSeat excluded (GatePassesUnit asked per seat). nullptr (= the default filter) until a gate has been seen.
	 */
	HEROESOFLIBERTY_API FSharedConstNavQueryFilter GetUnitFilter(const ANavigationData* NavData, int32 UnitSeat);

	/**
	 * NavData->Raycast for a unit of UnitSeat: the ray with the seat's filter (the default one plus the seat areas of the gates that refuse it),
	 * so a straight walk or a look-ahead cannot cross a gate the path query refused. Logs (GATEDIAG) when the default filter would have let it through.
	 */
	HEROESOFLIBERTY_API bool Raycast(const ANavigationData* NavData, int32 UnitSeat, const FVector& From, const FVector& To, FVector& OutHit);

	/** GATEDIAG (CELEBORN-1315, to remove): logs the navmesh area id of points along the line x = X (every 25 cm for y -400..400), once per walk. */
	HEROESOFLIBERTY_API void LogNavProbe(const ANavigationData* NavData, float X);
}
