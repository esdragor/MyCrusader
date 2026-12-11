// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "UObject/Object.h"
#include "HOLWallLineBridge.generated.h"

class AHOLBuilding;

/**
 * F4 (HALDIR-1120j, D839): the controller's read of the wall-line rule for the drag gesture, ENVELOPES ONLY (no rule here). The rule's single
 * source is Script/Buildings/HOLWallLineRules.as (HOLWallLine::IsWallType, DragCellsFromPoints, MaxLineCells); the script class deriving
 * from this one (Script/Buildings/HOLWallLineBridge.as) forwards to it. Without the script class every call answers its neutral value
 * (no wall type, no cell, a cap of 0): the gesture never arms.
 */
UCLASS(Abstract)
class HEROESOFLIBERTY_API UHOLWallLineBridge : public UObject
{
	GENERATED_BODY()

public:
	/** The script's instance (its class's default object), nullptr without a script class. Hot reload keeps older classes: the newest is looked up again. */
	UFUNCTION(BlueprintCallable, Category = "HOL|Walls")
	static UHOLWallLineBridge* Get();

	/** True for a type of HOLWallLine::WallTypes() (empty until F5). */
	static bool NativeIsWallType(FName TypeName);
	/** The cells the drag from Start to End shows (the cells Validate lays when it accepts), one per Tile of the grid. */
	static TArray<FIntPoint> NativeDragCells(const FVector& Start, const FVector& End, double Tile);

	/** HOLWallLine::IsGateType(GateType) && GateReplaces(ExistingType, ExistingOwner, GateOwner): false without the script class. */
	static bool NativeGateReplaces(FName GateType, FName ExistingType, int32 ExistingOwner, int32 GateOwner);
	/** HOLWallLine::GatePassesUnit (CELEBORN-1030, D892): whether a gate of GateType owned by GateOwner lets the units of UnitOwner through; false without the script class. The ONE rule: never copied in C++. */
	static bool NativeGatePassesUnit(FName GateType, int32 GateOwner, int32 UnitOwner);
	/** Bit i set when the FINISHED gate Building lets the units of seat i through (NativeGatePassesUnit for each seat); 0 for a site, a destroyed or no gate. Cache (type, owner) -> mask: one script call a kind and an owner, not a building. */
	static uint32 NativeGatePassMask(const AHOLBuilding* Building, TMap<uint64, uint32>& Cache);
	/** HOLWallLine::GateFootprint (ELROND-1128b): the box of the sub-cells a gate laid at Point covers, along X or Y; false without the script class or for a type that is not a gate. */
	static bool NativeGateFootprint(FName GateType, const FVector& Point, double Pitch, int32 SubDivision, bool bAlongX, FBox2D& OutBox);
	/** HOLWallLine::GatePoseAlongX (ELROND-1128b): the axis a gate laid alone lies along (the finished palisade of its seat under it; a tie, or no script class, lies along X). */
	static bool NativeGateAlongX(FName GateType, const FVector& Point, double Pitch, int32 SubDivision, int32 GateOwner, const TArray<FIntPoint>& Cells, const TArray<FName>& Types, const TArray<int32>& Owners, const TArray<bool>& Finished);
	/** HOLWallLine::GateSnapPoint (CELEBORN-1636): a gate aimed near a wall of its seat is recentred on it (hol.Wall.GateSnapRadius); Point unchanged without the script class. */
	static FVector NativeGateSnapPoint(FName GateType, const FVector& Point, double Pitch, int32 SubDivision, int32 GateOwner, const TArray<FIntPoint>& Cells, const TArray<FName>& Types, const TArray<int32>& Owners, const TArray<bool>& Finished);
	/** HOLWallLine::ObliqueGateOfBuildings (D1043 / D1044, CELEBORN-1746): 0 = not a wall of the seat that is not straight (the sub-cell rules), 1 = laid at OutPoint turned by OutYaw over
	 * SubDivision consecutive pieces, 2 = refused (fewer consecutive pieces under the aim). 0 without the script class. */
	static int32 NativeObliqueGate(FName GateType, const FVector& Point, double Pitch, int32 SubDivision, int32 GateOwner, const TArray<AHOLBuilding*>& Buildings, const TArray<FName>& Types, const TArray<int32>& Owners, FVector& OutPoint, double& OutYaw);
	/** D932 (ELROND-1128c): the first work of a gate site: the script retires the finished wall pieces of its seat under it (no rubble, D921 credit). Returns how many; 0 without the script class or for a site that is not a gate. */
	UFUNCTION(BlueprintCallable, Category = "HOL|Walls")
	static int32 RetireWallsUnderGate(AHOLBuilding* Gate);

	// The script overrides (Angelscript drops the BP_ prefix).
	UFUNCTION(BlueprintImplementableEvent, Category = "HOL|Walls")
	bool BP_IsWallType(FName TypeName);

	UFUNCTION(BlueprintImplementableEvent, Category = "HOL|Walls")
	TArray<FIntPoint> BP_DragCells(FVector Start, FVector End, double Tile);

	UFUNCTION(BlueprintImplementableEvent, Category = "HOL|Walls")
	bool BP_GateReplaces(FName GateType, FName ExistingType, int32 ExistingOwner, int32 GateOwner);

	UFUNCTION(BlueprintImplementableEvent, Category = "HOL|Walls")
	bool BP_GatePassesUnit(FName GateType, int32 GateOwner, int32 UnitOwner);

	/** MinX, MinY, MaxX, MaxY (world units) of HOLWallLine::GateFootprint; empty for a type that is not a gate. */
	UFUNCTION(BlueprintImplementableEvent, Category = "HOL|Walls")
	TArray<double> BP_GateFootprint(FName GateType, FVector Point, double Pitch, int32 SubDivision, bool bAlongX);

	/** State (0 / 1 / 2), X, Y, Z, Yaw of HOLWallLine::ObliqueGateOfBuildings. */
	UFUNCTION(BlueprintImplementableEvent, Category = "HOL|Walls")
	TArray<double> BP_ObliqueGate(FName GateType, FVector Point, double Pitch, int32 SubDivision, int32 GateOwner, const TArray<AHOLBuilding*>& Buildings, const TArray<FName>& Types, const TArray<int32>& Owners);

	UFUNCTION(BlueprintImplementableEvent, Category = "HOL|Walls")
	bool BP_GateAlongX(FName GateType, FVector Point, double Pitch, int32 SubDivision, int32 GateOwner, const TArray<FIntPoint>& Cells, const TArray<FName>& Types, const TArray<int32>& Owners, const TArray<bool>& Finished);

	UFUNCTION(BlueprintImplementableEvent, Category = "HOL|Walls")
	FVector BP_GateSnapPoint(FName GateType, FVector Point, double Pitch, int32 SubDivision, int32 GateOwner, const TArray<FIntPoint>& Cells, const TArray<FName>& Types, const TArray<int32>& Owners, const TArray<bool>& Finished);

	UFUNCTION(BlueprintImplementableEvent, Category = "HOL|Walls")
	int32 BP_GateConstructionStarted(AHOLBuilding* Gate, int32 SubDivision, double Pitch, const TArray<FIntPoint>& Cells, const TArray<FName>& Types, const TArray<int32>& Owners, const TArray<AHOLBuilding*>& Buildings, const TArray<bool>& Finished);
};