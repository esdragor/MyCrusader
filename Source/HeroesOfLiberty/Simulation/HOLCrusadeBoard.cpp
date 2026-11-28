// Copyright Epic Games, Inc. All Rights Reserved.

#include "Simulation/HOLCrusadeBoard.h"

#include "Engine/World.h"

UHOLCrusadeBoard* UHOLCrusadeBoard::Find(const UWorld* World)
{
	if (!World)
	{
		return nullptr;
	}
	const TArray<UHOLCrusadeBoard*> Boards = World->GetSubsystemArrayCopy<UHOLCrusadeBoard>();
	return Boards.Num() > 0 ? Boards[0] : nullptr;
}

bool UHOLCrusadeBoard::ShouldCreateSubsystem(UObject* Outer) const
{
	// Never the abstract C++ class, nor a script class replaced by a reload (as UHOLCampBoard).
	if (IsUnreachable() || GetClass()->HasAnyClassFlags(CLASS_Abstract | CLASS_NewerVersionExists))
	{
		return false;
	}
	return Super::ShouldCreateSubsystem(Outer);
}

bool UHOLCrusadeBoard::DoesSupportWorldType(const EWorldType::Type WorldType) const
{
	return WorldType == EWorldType::Game || WorldType == EWorldType::PIE;
}

// The defaults below are inert: there is no C++ rule to fall back on (the script is the only source).

FHOLCrusadeBoardCounts UHOLCrusadeBoard::CrusadeReadCounts_Implementation(int32 Slot)
{
	UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, no counts"));
	return FHOLCrusadeBoardCounts();
}

FHOLCrusadeBoardSize UHOLCrusadeBoard::CrusadeCompose_Implementation(const FHOLCrusadeBoardInputs& Inputs)
{
	UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, no crusade size"));
	return FHOLCrusadeBoardSize();
}

FHOLCrusadeBoardGain UHOLCrusadeBoard::CrusadeMainSuccess_Implementation(int32 Ranks, int32 Contingents, int32 MainCallGold)
{
	UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, no glory and no gold"));
	return FHOLCrusadeBoardGain();
}

FHOLCrusadeBoardGain UHOLCrusadeBoard::CrusadeDuelVictory_Implementation(int32 Ranks, int32 Contingents)
{
	UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, no glory"));
	return FHOLCrusadeBoardGain();
}

FHOLCrusadeBoardMini UHOLCrusadeBoard::CrusadeResolveMini_Implementation(bool bSucceeded, int32 MainCallGold)
{
	UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, no mini-crusade outcome"));
	return FHOLCrusadeBoardMini();
}

FHOLCrusadeBoardFronts UHOLCrusadeBoard::CrusadeFrontsStart_Implementation(const FHOLCrusadeBoardFronts& Fronts, bool bMain, int32 Seconds)
{
	UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, the cooldowns keep their state"));
	return Fronts;
}

FHOLCrusadeBoardFronts UHOLCrusadeBoard::CrusadeFrontsTick_Implementation(const FHOLCrusadeBoardFronts& Fronts, int32 DeltaSeconds)
{
	UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, the cooldowns keep their state"));
	return Fronts;
}

FHOLCrusadeBoardFronts UHOLCrusadeBoard::CrusadeFrontsResetMini_Implementation(const FHOLCrusadeBoardFronts& Fronts)
{
	UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, the cooldowns keep their state"));
	return Fronts;
}

bool UHOLCrusadeBoard::CrusadeFrontsCanLaunch_Implementation(const FHOLCrusadeBoardFronts& Fronts, bool bMain)
{
	UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, nothing launches"));
	return false;
}
