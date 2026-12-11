// Copyright Epic Games, Inc. All Rights Reserved.

#include "Player/HOLWallLineBridge.h"

#include "Buildings/HOLBuilding.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Buildings/HOLConstructionReadLibrary.h"
#include "Buildings/HOLConstructionRules.h"

#include "UObject/UObjectIterator.h"

UHOLWallLineBridge* UHOLWallLineBridge::Get()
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
	return Cached.IsValid() ? Cast<UHOLWallLineBridge>(Cached->GetDefaultObject()) : nullptr;
}

bool UHOLWallLineBridge::NativeIsWallType(const FName TypeName)
{
	UHOLWallLineBridge* Bridge = Get();
	return Bridge && !TypeName.IsNone() && Bridge->BP_IsWallType(TypeName);
}

bool UHOLWallLineBridge::NativeGateReplaces(const FName GateType, const FName ExistingType, const int32 ExistingOwner, const int32 GateOwner)
{
	UHOLWallLineBridge* Bridge = Get();
	return Bridge && !GateType.IsNone() && Bridge->BP_GateReplaces(GateType, ExistingType, ExistingOwner, GateOwner);
}

bool UHOLWallLineBridge::NativeGatePassesUnit(const FName GateType, const int32 GateOwner, const int32 UnitOwner)
{
	UHOLWallLineBridge* Bridge = Get();
	return Bridge && !GateType.IsNone() && Bridge->BP_GatePassesUnit(GateType, GateOwner, UnitOwner);
}

uint32 UHOLWallLineBridge::NativeGatePassMask(const AHOLBuilding* Building, TMap<uint64, uint32>& Cache)
{
	// A gate lets its owner through only when FINISHED: a site or a foundation is closed to all (D892).
	if (!Building || !Building->IsFinished())
	{
		return 0;
	}
	const uint64 Key = (static_cast<uint64>(Building->GetTypeName().GetComparisonIndex().ToUnstableInt()) << 8) | Building->GetOwnerPlayer();
	if (const uint32* Found = Cache.Find(Key))
	{
		return *Found;
	}
	uint32 Mask = 0;
	for (int32 Seat = 0; Seat < 32; ++Seat)
	{
		Mask |= NativeGatePassesUnit(Building->GetTypeName(), Building->GetOwnerPlayer(), Seat) ? (1u << Seat) : 0u;
	}
	Cache.Add(Key, Mask);
	return Mask;
}

bool UHOLWallLineBridge::NativeGateFootprint(const FName GateType, const FVector& Point, const double Pitch, const int32 SubDivision, const bool bAlongX, FBox2D& OutBox)
{
	UHOLWallLineBridge* Bridge = Get();
	if (!Bridge || GateType.IsNone())
	{
		return false;
	}
	const TArray<double> Box = Bridge->BP_GateFootprint(GateType, Point, Pitch, SubDivision, bAlongX);
	if (Box.Num() < 4 || Box[2] <= Box[0] || Box[3] <= Box[1])
	{
		return false;
	}
	OutBox = FBox2D(FVector2D(Box[0], Box[1]), FVector2D(Box[2], Box[3]));
	return true;
}

bool UHOLWallLineBridge::NativeGateAlongX(const FName GateType, const FVector& Point, const double Pitch, const int32 SubDivision, const int32 GateOwner, const TArray<FIntPoint>& Cells, const TArray<FName>& Types, const TArray<int32>& Owners, const TArray<bool>& Finished)
{
	UHOLWallLineBridge* Bridge = Get();
	return !Bridge || GateType.IsNone() || Bridge->BP_GateAlongX(GateType, Point, Pitch, SubDivision, GateOwner, Cells, Types, Owners, Finished);
}

FVector UHOLWallLineBridge::NativeGateSnapPoint(const FName GateType, const FVector& Point, const double Pitch, const int32 SubDivision, const int32 GateOwner, const TArray<FIntPoint>& Cells, const TArray<FName>& Types, const TArray<int32>& Owners, const TArray<bool>& Finished)
{
	UHOLWallLineBridge* Bridge = Get();
	return (!Bridge || GateType.IsNone()) ? Point : Bridge->BP_GateSnapPoint(GateType, Point, Pitch, SubDivision, GateOwner, Cells, Types, Owners, Finished);
}

int32 UHOLWallLineBridge::NativeObliqueGate(const FName GateType, const FVector& Point, const double Pitch, const int32 SubDivision, const int32 GateOwner, const TArray<AHOLBuilding*>& Buildings, const TArray<FName>& Types, const TArray<int32>& Owners, FVector& OutPoint, double& OutYaw)
{
	OutPoint = Point;
	OutYaw = 0.0;
	UHOLWallLineBridge* Bridge = Get();
	if (!Bridge || GateType.IsNone())
	{
		return 0;
	}
	const TArray<double> Answer = Bridge->BP_ObliqueGate(GateType, Point, Pitch, SubDivision, GateOwner, Buildings, Types, Owners);
	if (Answer.Num() < 5)
	{
		return 0;
	}
	OutPoint = FVector(Answer[1], Answer[2], Answer[3]);
	OutYaw = Answer[4];
	return FMath::RoundToInt32(Answer[0]);
}

int32 UHOLWallLineBridge::RetireWallsUnderGate(AHOLBuilding* Gate)
{
	UHOLWallLineBridge* Bridge = Get();
	if (!Bridge || !Gate || Gate->GetTypeName() != FName(TEXT("PalisadeGate")))
	{
		return 0;
	}
	// The world is read here (the script cannot give itself a world context from a namespace function), the rule and the retire are the script's.
	const int32 SubDivision = FMath::Max(1, HOLConstruction::GetWallSubDivision());
	TArray<FIntPoint> Cells;
	TArray<FName> Types;
	TArray<int32> Owners;
	TArray<AHOLBuilding*> Buildings;
	TArray<bool> Finished;
	UHOLConstructionReadLibrary::GetStandingBuildingCells(Gate, SubDivision, Cells, Types, Owners, Buildings, Finished);
	return Bridge->BP_GateConstructionStarted(Gate, SubDivision, UHOLBuildingSettings::GetTileSize() / SubDivision, Cells, Types, Owners, Buildings, Finished);
}

TArray<FIntPoint> UHOLWallLineBridge::NativeDragCells(const FVector& Start, const FVector& End, const double Tile)
{
	UHOLWallLineBridge* Bridge = Get();
	return Bridge ? Bridge->BP_DragCells(Start, End, Tile) : TArray<FIntPoint>();
}