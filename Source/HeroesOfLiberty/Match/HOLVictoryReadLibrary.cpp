// Copyright Epic Games, Inc. All Rights Reserved.

#include "Match/HOLVictoryReadLibrary.h"

#include "Match/HOLMatchConfig.h"
#include "Match/HOLVictoryRules.h"

namespace
{
	EHOLSlotState VictoryReadSlotState(const int32 State)
	{
		return State == 1 ? EHOLSlotState::Human : State == 2 ? EHOLSlotState::AI : EHOLSlotState::Closed;
	}

	/** The default configuration whose slots are States and Teams (completed to eight, closed, team 0): the C++ test's MakeVictoryReadConfig. */
	FHOLMatchConfig MakeVictoryReadConfig(const TArray<int32>& States, const TArray<int32>& Teams)
	{
		FHOLMatchConfig Config = FHOLMatchConfig::MakeDefault();
		for (int32 Index = 0; Index < Config.Slots.Num(); ++Index)
		{
			Config.Slots[Index].State = VictoryReadSlotState(States.IsValidIndex(Index) ? States[Index] : 0);
			Config.Slots[Index].Team = Teams.IsValidIndex(Index) ? Teams[Index] : 0;
		}
		return Config;
	}
}

bool UHOLVictoryReadLibrary::Evaluate(const TArray<int32>& States, const TArray<int32>& Teams, const int32 DefeatedMask, int32& OutWinnerMask, TArray<int32>& OutWinners)
{
	const FHOLVictoryResult Result = HOLVictoryRules::Evaluate(MakeVictoryReadConfig(States, Teams), static_cast<uint8>(DefeatedMask));
	OutWinnerMask = Result.WinnerMask;
	OutWinners = Result.GetWinners();
	return Result.bOver;
}

int32 UHOLVictoryReadLibrary::GetCamp(const TArray<int32>& States, const TArray<int32>& Teams, const int32 Slot)
{
	return HOLVictoryRules::GetCamp(MakeVictoryReadConfig(States, Teams), Slot);
}

bool UHOLVictoryReadLibrary::AreHostile(const TArray<int32>& States, const TArray<int32>& Teams, const int32 SlotA, const int32 SlotB)
{
	return HOLVictoryRules::AreHostile(MakeVictoryReadConfig(States, Teams), SlotA, SlotB);
}

int32 UHOLVictoryReadLibrary::GetDefeatedMaskIn(const UObject* WorldObject)
{
	return 0; // RED stub (FARAMIR-1400): the read of the game state comes in the fix commit
}

bool UHOLVictoryReadLibrary::IsSlotDefeatedIn(const UObject* WorldObject, const int32 Slot)
{
	return Slot >= 0 && Slot < 8 && (GetDefeatedMaskIn(WorldObject) & (1 << Slot)) != 0;
}
