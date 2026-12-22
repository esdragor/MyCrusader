// Copyright Epic Games, Inc. All Rights Reserved.

#include "Simulation/HOLRampartBoard.h"

#include "Engine/World.h"

UHOLRampartBoard* UHOLRampartBoard::Find(const UWorld* World)
{
	if (!World)
	{
		return nullptr;
	}
	const TArray<UHOLRampartBoard*> Boards = World->GetSubsystemArrayCopy<UHOLRampartBoard>();
	return Boards.Num() > 0 ? Boards[0] : nullptr;
}

int32 UHOLRampartBoard::HeightDamagePercentNow(const UWorld* World)
{
	UHOLRampartBoard* Board = Find(World);
	return Board ? FMath::Max(Board->RampartHeightDamagePercent(), 0) : 0;
}

int32 UHOLRampartBoard::HeightRangePercentNow(const UWorld* World)
{
	UHOLRampartBoard* Board = Find(World);
	return Board ? FMath::Max(Board->RampartHeightRangePercent(), 0) : 0;
}

int32 UHOLRampartBoard::TowerHeightDamagePercentNow(const UWorld* World)
{
	UHOLRampartBoard* Board = Find(World);
	return Board ? FMath::Max(Board->TowerHeightDamagePercent(), 0) : 0;
}

int32 UHOLRampartBoard::TowerHeightRangePercentNow(const UWorld* World)
{
	UHOLRampartBoard* Board = Find(World);
	return Board ? FMath::Max(Board->TowerHeightRangePercent(), 0) : 0;
}

bool UHOLRampartBoard::ShouldCreateSubsystem(UObject* Outer) const
{
	// Never the abstract C++ class, nor a script class replaced by a reload (as UHOLGarrisonBoard).
	if (IsUnreachable() || GetClass()->HasAnyClassFlags(CLASS_Abstract | CLASS_NewerVersionExists))
	{
		return false;
	}
	return Super::ShouldCreateSubsystem(Outer);
}

bool UHOLRampartBoard::DoesSupportWorldType(const EWorldType::Type WorldType) const
{
	return WorldType == EWorldType::Game || WorldType == EWorldType::PIE;
}

int32 UHOLRampartBoard::RampartHeightDamagePercent_Implementation()
{
	// No script board subclass: no bonus. The rule is the script's alone (HOLRampartBoardScript.as overrides this).
	return 0;
}

int32 UHOLRampartBoard::RampartHeightRangePercent_Implementation()
{
	// No script board subclass: no bonus. The rule is the script's alone (HOLRampartBoardScript.as overrides this).
	return 0;
}

int32 UHOLRampartBoard::TowerHeightDamagePercent_Implementation()
{
	// No script board subclass: no bonus. The rule is the script's alone (HOLRampartBoardScript.as overrides this).
	return 0;
}

int32 UHOLRampartBoard::TowerHeightRangePercent_Implementation()
{
	// No script board subclass: no bonus. The rule is the script's alone (HOLRampartBoardScript.as overrides this).
	return 0;
}
