// Copyright Epic Games, Inc. All Rights Reserved.

#include "Simulation/HOLTrapBoard.h"

#include "Engine/World.h"

UHOLTrapBoard* UHOLTrapBoard::Find(const UWorld* World)
{
	if (!World)
	{
		return nullptr;
	}
	const TArray<UHOLTrapBoard*> Boards = World->GetSubsystemArrayCopy<UHOLTrapBoard>();
	return Boards.Num() > 0 ? Boards[0] : nullptr;
}

bool UHOLTrapBoard::ShouldCreateSubsystem(UObject* Outer) const
{
	// Never the abstract C++ class, nor a script class replaced by a reload (as UHOLCrusadeBoard).
	if (IsUnreachable() || GetClass()->HasAnyClassFlags(CLASS_Abstract | CLASS_NewerVersionExists))
	{
		return false;
	}
	return Super::ShouldCreateSubsystem(Outer);
}

bool UHOLTrapBoard::DoesSupportWorldType(const EWorldType::Type WorldType) const
{
	return WorldType == EWorldType::Game || WorldType == EWorldType::PIE;
}

// The defaults below are inert: there is no C++ rule to fall back on (the script is the only source).

FHOLTrapBoardTrap UHOLTrapBoard::TrapStep_Implementation(const FHOLTrapBoardTrap& Trap, const TArray<FHOLTrapBoardUnit>& Units, int32 NowMs, const FHOLTrapBoardValues& Values)
{
	UE_LOG(LogTemp, Error, TEXT("Trap: no script board, the alert never starts"));
	return Trap;
}

FHOLTrapBoardResolve UHOLTrapBoard::TrapResolve_Implementation(const FHOLTrapBoardTrap& Trap, const TArray<FHOLTrapBoardUnit>& Units, int32 NowMs, const FHOLTrapBoardValues& Values)
{
	UE_LOG(LogTemp, Error, TEXT("Trap: no script board, nobody is hit"));
	FHOLTrapBoardResolve Answer;
	Answer.Trap = Trap;
	return Answer;
}

TArray<FHOLTrapBoardUnit> UHOLTrapBoard::TrapGrantImmunity_Implementation(const TArray<FHOLTrapBoardUnit>& Units, const TArray<FHOLTrapBoardHit>& Hits, int32 NowMs, const FHOLTrapBoardValues& Values)
{
	UE_LOG(LogTemp, Error, TEXT("Trap: no script board, no immunity"));
	return Units;
}
