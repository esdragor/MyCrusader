// Copyright Epic Games, Inc. All Rights Reserved.

#include "Simulation/HOLCrusadeSubsystem.h"

#include "Engine/World.h"
#include "Simulation/HOLSimulationSubsystem.h"

bool UHOLCrusadeSubsystem::DoesSupportWorldType(const EWorldType::Type WorldType) const
{
	return WorldType == EWorldType::Game || WorldType == EWorldType::PIE;
}

void UHOLCrusadeSubsystem::OnWorldBeginPlay(UWorld& InWorld)
{
	Super::OnWorldBeginPlay(InWorld);
	Slots.Reset();
	CooldownCarry = 0.0;
	// The server (or a solo match) decides alone; a client keeps no crusade state.
	if (InWorld.GetNetMode() == NM_Client)
	{
		return;
	}
	if (UHOLSimulationSubsystem* Simulation = InWorld.GetSubsystem<UHOLSimulationSubsystem>())
	{
		StepEndedHandle = Simulation->GetOnStepEnded().AddUObject(this, &UHOLCrusadeSubsystem::OnStepEnded);
	}
}

void UHOLCrusadeSubsystem::Deinitialize()
{
	if (UWorld* World = GetWorld())
	{
		if (UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>())
		{
			Simulation->GetOnStepEnded().Remove(StepEndedHandle);
		}
	}
	StepEndedHandle.Reset();
	Slots.Reset();
	Super::Deinitialize();
}

void UHOLCrusadeSubsystem::OnStepEnded(const int64 StepIndex)
{
	if (const UWorld* World = GetWorld())
	{
		if (const UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>())
		{
			AdvanceSeconds(Simulation->GetStepSeconds());
		}
	}
}

FHOLCrusadeBoardSize UHOLCrusadeSubsystem::ComposeCall(const int32 Slot, const int32 Commanderies, const int32 Tier, const int32 Citadels)
{
	UHOLCrusadeBoard* Board = UHOLCrusadeBoard::Find(GetWorld());
	if (!Board)
	{
		UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, no crusade size"));
		return FHOLCrusadeBoardSize();
	}
	const FSlotState& State = Slots.FindOrAdd(Slot);
	FHOLCrusadeBoardInputs Inputs;
	Inputs.Commanderies = Commanderies;
	Inputs.Tier = Tier;
	Inputs.Citadels = Citadels;
	Inputs.PreacherMarchSeconds = static_cast<int32>(State.PreacherSeconds);
	Inputs.GloryRanks = State.GloryRanks;
	return Board->CrusadeCompose(Inputs);
}

FHOLCrusadeBoardSize UHOLCrusadeSubsystem::CallMainCrusade(const int32 Slot, const int32 MainCallGold, FHOLCrusadeBoardGain* OutGain)
{
	UHOLCrusadeBoard* Board = UHOLCrusadeBoard::Find(GetWorld());
	if (!Board)
	{
		UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, no call"));
		return FHOLCrusadeBoardSize();
	}
	// The size is composed from the state BEFORE this call's own glory.
	const FHOLCrusadeBoardCounts Counts = Board->CrusadeReadCounts(Slot);
	const FHOLCrusadeBoardSize Size = ComposeCall(Slot, Counts.Commanderies, Counts.Tier, Counts.Citadels);
	const FHOLCrusadeBoardGain Gain = NoteMainCallSuccess(Slot, Counts.Commanderies, MainCallGold);
	if (OutGain)
	{
		*OutGain = Gain;
	}
	return Size;
}

bool UHOLCrusadeSubsystem::CallMainNow(const int32 Slot, const int32 MainCallGold, const int32 CooldownSeconds, FHOLCrusadeBoardSize* OutSize, FHOLCrusadeBoardGain* OutGain)
{
	// RED STUB (SAURON-1329d): the command refuses every call until the fix.
	return false;
}

FHOLCrusadeBoardGain UHOLCrusadeSubsystem::NoteMainCallSuccess(const int32 Slot, const int32 Contingents, const int32 MainCallGold)
{
	UHOLCrusadeBoard* Board = UHOLCrusadeBoard::Find(GetWorld());
	if (!Board)
	{
		UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, no glory and no gold"));
		return FHOLCrusadeBoardGain();
	}
	FSlotState& State = Slots.FindOrAdd(Slot);
	const FHOLCrusadeBoardGain Gain = Board->CrusadeMainSuccess(State.GloryRanks, Contingents, MainCallGold);
	State.Contingents = Contingents;
	State.GloryRanks = Gain.Ranks;
	return Gain;
}

FHOLCrusadeBoardGain UHOLCrusadeSubsystem::NoteDuelVictory(const int32 Slot, const int32 Contingents)
{
	UHOLCrusadeBoard* Board = UHOLCrusadeBoard::Find(GetWorld());
	if (!Board)
	{
		UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, no glory"));
		return FHOLCrusadeBoardGain();
	}
	FSlotState& State = Slots.FindOrAdd(Slot);
	const FHOLCrusadeBoardGain Gain = Board->CrusadeDuelVictory(State.GloryRanks, Contingents);
	State.GloryRanks = Gain.Ranks;
	return Gain;
}

void UHOLCrusadeSubsystem::NoteDuelWon(const int32 Slot)
{
	NoteDuelVictory(Slot, Slots.FindOrAdd(Slot).Contingents);
}

void UHOLCrusadeSubsystem::TickPreacher(const int32 Slot, const bool bPreacherAlive, const float DeltaSeconds)
{
	// A measure, not a rule: the seconds he marched alive. Dead, the count stays where it stopped.
	if (bPreacherAlive && DeltaSeconds > 0.f)
	{
		Slots.FindOrAdd(Slot).PreacherSeconds += DeltaSeconds;
	}
}

FHOLCrusadeBoardMini UHOLCrusadeSubsystem::ResolveMiniCrusade(const int32 Slot, const bool bSucceeded, const int32 MainCallGold)
{
	UHOLCrusadeBoard* Board = UHOLCrusadeBoard::Find(GetWorld());
	if (!Board)
	{
		UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, no mini-crusade outcome"));
		return FHOLCrusadeBoardMini();
	}
	const FHOLCrusadeBoardMini Outcome = Board->CrusadeResolveMini(bSucceeded, MainCallGold);
	FSlotState& State = Slots.FindOrAdd(Slot);
	State.Fronts = Board->CrusadeFrontsStart(State.Fronts, /*bMain*/ false, Outcome.CooldownSeconds);
	return Outcome;
}

bool UHOLCrusadeSubsystem::Launch(const int32 Slot, const bool bMain, const int32 Seconds)
{
	UHOLCrusadeBoard* Board = UHOLCrusadeBoard::Find(GetWorld());
	if (!Board)
	{
		UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, nothing launches"));
		return false;
	}
	FSlotState& State = Slots.FindOrAdd(Slot);
	if (!Board->CrusadeFrontsCanLaunch(State.Fronts, bMain))
	{
		return false;
	}
	State.Fronts = Board->CrusadeFrontsStart(State.Fronts, bMain, Seconds);
	return true;
}

bool UHOLCrusadeSubsystem::LaunchMain(const int32 Slot, const int32 Seconds)
{
	return Launch(Slot, true, Seconds);
}

bool UHOLCrusadeSubsystem::LaunchMini(const int32 Slot, const int32 Seconds)
{
	return Launch(Slot, false, Seconds);
}

void UHOLCrusadeSubsystem::ResetMiniCooldown(const int32 Slot)
{
	UHOLCrusadeBoard* Board = UHOLCrusadeBoard::Find(GetWorld());
	if (!Board)
	{
		UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, the cooldowns keep their state"));
		return;
	}
	FSlotState& State = Slots.FindOrAdd(Slot);
	State.Fronts = Board->CrusadeFrontsResetMini(State.Fronts);
}

void UHOLCrusadeSubsystem::AdvanceSeconds(const float DeltaSeconds)
{
	if (DeltaSeconds <= 0.f || Slots.Num() == 0)
	{
		return;
	}
	CooldownCarry += DeltaSeconds;
	const int32 Whole = static_cast<int32>(CooldownCarry);
	if (Whole <= 0)
	{
		return;
	}
	CooldownCarry -= Whole;
	UHOLCrusadeBoard* Board = UHOLCrusadeBoard::Find(GetWorld());
	if (!Board)
	{
		UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, the cooldowns keep their state"));
		return;
	}
	for (TPair<int32, FSlotState>& Pair : Slots)
	{
		if (Pair.Value.Fronts.MainCooldown > 0 || Pair.Value.Fronts.MiniCooldown > 0)
		{
			Pair.Value.Fronts = Board->CrusadeFrontsTick(Pair.Value.Fronts, Whole);
		}
	}
}

int32 UHOLCrusadeSubsystem::GetGloryRanks(const int32 Slot) const
{
	const FSlotState* State = Slots.Find(Slot);
	return State ? State->GloryRanks : 0;
}

int32 UHOLCrusadeSubsystem::GetPreacherMarchSeconds(const int32 Slot) const
{
	const FSlotState* State = Slots.Find(Slot);
	return State ? static_cast<int32>(State->PreacherSeconds) : 0;
}

FHOLCrusadeBoardFronts UHOLCrusadeSubsystem::GetFronts(const int32 Slot) const
{
	const FSlotState* State = Slots.Find(Slot);
	return State ? State->Fronts : FHOLCrusadeBoardFronts();
}
