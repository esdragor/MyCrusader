// Copyright Epic Games, Inc. All Rights Reserved.

#include "Simulation/HOLCrusadeSubsystem.h"

#include "Engine/Engine.h"
#include "Engine/World.h"
#include "HAL/IConsoleManager.h"
#include "Match/HOLGameState.h"
#include "Match/HOLResources.h"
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
	// The cooldown gate FIRST (Launch asks the board's CanLaunchMain): a refused call changes nothing, not even the glory.
	if (!LaunchMain(Slot, CooldownSeconds))
	{
		return false;
	}
	FHOLCrusadeBoardGain Gain;
	const FHOLCrusadeBoardSize Size = CallMainCrusade(Slot, MainCallGold, &Gain);
	if (OutSize)
	{
		*OutSize = Size;
	}
	if (OutGain)
	{
		*OutGain = Gain;
	}
	return true;
}

bool UHOLCrusadeSubsystem::CallMainForSlot(const int32 Slot, const int32 MainCallGold, const int32 CooldownSeconds, int32& OutTroops, int32& OutGold)
{
	OutTroops = 0;
	OutGold = 0;
	UWorld* World = GetWorld();
	if (!World || World->GetNetMode() == NM_Client)
	{
		return false;
	}
	FHOLCrusadeBoardSize Size;
	FHOLCrusadeBoardGain Gain;
	if (!CallMainNow(Slot, MainCallGold, CooldownSeconds, &Size, &Gain))
	{
		UE_LOG(LogTemp, Warning, TEXT("Crusade: slot %d call refused (cooldown running or no board)"), Slot);
		return false;
	}
	FHOLResources Paid;
	Paid.Gold = Gain.Gold;
	FHOLResources Stock;
	const bool bPaid = AHOLGameState::AddSlotStock(*World, Slot, Paid, Stock);
	UE_LOG(LogTemp, Display, TEXT("Crusade: slot %d called its crusade: %d troops (%d commanderies), glory rank %d, gold %d %s"),
		Slot, Size.Troops, Size.Commanderies, Gain.Ranks, Gain.Gold, bPaid ? TEXT("paid") : TEXT("NOT paid (no stock)"));
	OutTroops = Size.Troops;
	OutGold = Gain.Gold;
	return true;
}

namespace UE::HeroesOfLiberty::Crusade
{
	// INDICATIVE values (GDD D88-D96: gold, cooldown "a regler en test"); the rules stay in the script, these are only the command's defaults.
	constexpr int32 IndicativeMainCallGold = 500;
	constexpr int32 IndicativeMainCooldownSeconds = 300;

	/** The player's call command (SAURON-1329d, server or solo): the slot's main call, its gold paid to the slot's stock. */
	FAutoConsoleCommandWithWorldAndArgs CallCommand(TEXT("hol.Crusade.Call"),
		TEXT("hol.Crusade.Call [Slot] [Gold] [CooldownSeconds]: the Templar slot calls its main crusade (refused while its cooldown runs); the call's gold is paid to the slot (server or solo)"),
		FConsoleCommandWithWorldAndArgsDelegate::CreateLambda([](const TArray<FString>& Args, UWorld* InWorld)
		{
			const int32 Slot = Args.Num() >= 1 ? FCString::Atoi(*Args[0]) : 0;
			const int32 Gold = Args.Num() >= 2 ? FCString::Atoi(*Args[1]) : IndicativeMainCallGold;
			const int32 Cooldown = Args.Num() >= 3 ? FCString::Atoi(*Args[2]) : IndicativeMainCooldownSeconds;
			for (const FWorldContext& WorldContext : GEngine->GetWorldContexts())
			{
				UWorld* World = WorldContext.World();
				UHOLCrusadeSubsystem* Crusade = World && World->IsGameWorld() && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLCrusadeSubsystem>() : nullptr;
				if (!Crusade)
				{
					continue;
				}
				// The same door as the script RPC (one source: the call, its gold paid, the journal line).
				int32 Troops = 0;
				int32 PaidGold = 0;
				Crusade->CallMainForSlot(Slot, Gold, Cooldown, Troops, PaidGold);
			}
		}));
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

UHOLCrusadeSubsystem::FRally UHOLCrusadeSubsystem::ChooseRally(const FVector& Target, TConstArrayView<FVector> Citadels, const FVector& MainCentre)
{
	// The main centre unless a citadel stands (D88); else the nearest one to the target in the plane (D96). Strict < : the first of two equal wins.
	FRally Rally;
	Rally.Point = MainCentre;
	double Best = TNumericLimits<double>::Max();
	for (int32 Index = 0; Index < Citadels.Num(); ++Index)
	{
		const double Distance = FVector::DistSquared2D(Citadels[Index], Target);
		if (Distance < Best)
		{
			Best = Distance;
			Rally.Point = Citadels[Index];
			Rally.bCitadel = true;
			Rally.Citadel = Index;
		}
	}
	return Rally;
}

void UHOLCrusadeSubsystem::SetCallTarget(const int32 Slot, const FVector& Target)
{
	FSlotState& State = Slots.FindOrAdd(Slot);
	State.CallTarget = Target;
	State.bHasCallTarget = true;
}

bool UHOLCrusadeSubsystem::GetCallTarget(const int32 Slot, FVector& OutTarget) const
{
	const FSlotState* State = Slots.Find(Slot);
	if (!State || !State->bHasCallTarget)
	{
		return false;
	}
	OutTarget = State->CallTarget;
	return true;
}

bool UHOLCrusadeSubsystem::ChooseRallyForSlot(const int32 Slot, const TArray<FVector>& Citadels, const FVector& MainCentre, FVector& OutPoint, bool& bOutCitadel) const
{
	FVector Target;
	if (!GetCallTarget(Slot, Target))
	{
		return false;
	}
	const FRally Rally = ChooseRally(Target, Citadels, MainCentre);
	OutPoint = Rally.Point;
	bOutCitadel = Rally.bCitadel;
	return true;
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
