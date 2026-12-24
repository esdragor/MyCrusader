// Copyright Epic Games, Inc. All Rights Reserved.

#include "Simulation/HOLCrusadeSubsystem.h"

#include "Buildings/HOLBuilding.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "HAL/IConsoleManager.h"
#include "Match/HOLGameState.h"
#include "Match/HOLResources.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"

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

FHOLCrusadeBoardSize UHOLCrusadeSubsystem::CallMainCrusade(const int32 Slot)
{
	UHOLCrusadeBoard* Board = UHOLCrusadeBoard::Find(GetWorld());
	if (!Board)
	{
		UE_LOG(LogTemp, Error, TEXT("Crusade: no script board, no call"));
		return FHOLCrusadeBoardSize();
	}
	const FHOLCrusadeBoardCounts Counts = Board->CrusadeReadCounts(Slot);
	const FHOLCrusadeBoardSize Size = ComposeCall(Slot, Counts.Commanderies, Counts.Tier, Counts.Citadels);
	// D963: no gold and no glory at the call (a success gives them, D90 / D91); the contingents are kept for the glory cap of a won duel.
	Slots.FindOrAdd(Slot).Contingents = Counts.Commanderies;
	// D1028: the crusade is on from its call; NoteMainCallSuccess (or EndCrusade, D963's failure and delay) ends it.
	BeginCrusade(Slot);
	return Size;
}

void UHOLCrusadeSubsystem::BeginCrusade(const int32 Slot)
{
	FSlotState& State = Slots.FindOrAdd(Slot);
	State.bCrusading = true;
	State.CrusadeElapsedSeconds = 0;
	State.CrusadeDelaySeconds = GetCrusadeDelaySeconds();
}

void UHOLCrusadeSubsystem::EndCrusade(const int32 Slot)
{
	FSlotState* State = Slots.Find(Slot);
	if (State && State->bCrusading)
	{
		State->bCrusading = false;
		DisbandCrusaders(Slot);
	}
}

void UHOLCrusadeSubsystem::DisbandCrusaders(const int32 Slot)
{
	// CELEBORN-2245 (D89): the crusaders are ephemeral, they vanish with the crusade (success, failure, delay), alive and without a body.
	UWorld* World = GetWorld();
	UHOLUnitSubsystem* Units = World && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	if (Units)
	{
		const int32 Removed = Units->RemoveOutsidePopulationUnitsOf(static_cast<uint8>(Slot));
		UE_LOG(LogTemp, Display, TEXT("Crusade: slot %d crusade over, %d crusaders vanish (D89)"), Slot, Removed);
	}
}

bool UHOLCrusadeSubsystem::IsCrusading(const int32 Slot) const
{
	const FSlotState* State = Slots.Find(Slot);
	return State && State->bCrusading;
}

namespace UE::HeroesOfLiberty::Crusade
{
	// Q-crusade-delai (to answer): default A = 300 s, the one value the crusade's end by delay reads; a cvar so it changes without a build.
	static TAutoConsoleVariable<int32> CVarCrusadeDelaySeconds(TEXT("hol.Crusade.DelaySeconds"), 300,
		TEXT("Seconds a crusade lasts before it fails by itself (D963, Q-crusade-delai: default 300 = option A, to be answered)"), ECVF_Default);
}

int32 UHOLCrusadeSubsystem::GetCrusadeDelaySeconds()
{
	return FMath::Max(1, UE::HeroesOfLiberty::Crusade::CVarCrusadeDelaySeconds.GetValueOnGameThread());
}

bool UHOLCrusadeSubsystem::NoteMainCallSuccessForSlot(const int32 Slot, const int32 MainCallGold, int32& OutRanks, int32& OutGold)
{
	OutRanks = GetGloryRanks(Slot);
	OutGold = 0;
	UWorld* World = GetWorld();
	if (!World || World->GetNetMode() == NM_Client || !IsCrusading(Slot))
	{
		return false;
	}
	// The Contingents of the slot's last call (set by CallMainCrusade); NoteMainCallSuccess raises the ranks and ends the crusade.
	const int32 Contingents = Slots.FindChecked(Slot).Contingents;
	const FHOLCrusadeBoardGain Gain = NoteMainCallSuccess(Slot, Contingents, MainCallGold);
	FHOLResources Paid;
	Paid.Gold = Gain.Gold;
	FHOLResources Stock;
	const bool bPaid = AHOLGameState::AddSlotStock(*World, Slot, Paid, Stock);
	UE_LOG(LogTemp, Display, TEXT("Crusade: slot %d crusade succeeded: glory rank %d, gold %d %s"),
		Slot, Gain.Ranks, Gain.Gold, bPaid ? TEXT("paid") : TEXT("NOT paid (no stock)"));
	OutRanks = Gain.Ranks;
	OutGold = Gain.Gold;
	return true;
}

void UHOLCrusadeSubsystem::EndCrusadeForSlot(const int32 Slot)
{
	UWorld* World = GetWorld();
	if (World && World->GetNetMode() != NM_Client)
	{
		EndCrusade(Slot);
	}
}

bool UHOLCrusadeSubsystem::IsCrusadingSlot(const int32 Slot) const
{
	return IsCrusading(Slot);
}

bool UHOLCrusadeSubsystem::CallMainNow(const int32 Slot, const int32 CooldownSeconds, FHOLCrusadeBoardSize* OutSize)
{
	// The cooldown gate FIRST (Launch asks the board's CanLaunchMain): a refused call changes nothing.
	if (!LaunchMain(Slot, CooldownSeconds))
	{
		return false;
	}
	const FHOLCrusadeBoardSize Size = CallMainCrusade(Slot);
	Slots.FindOrAdd(Slot).Veterans = Size.Veterans;
	if (OutSize)
	{
		*OutSize = Size;
	}
	return true;
}

bool UHOLCrusadeSubsystem::CallMainForSlot(const int32 Slot, const int32 CooldownSeconds, int32& OutTroops)
{
	OutTroops = 0;
	UWorld* World = GetWorld();
	if (!World || World->GetNetMode() == NM_Client)
	{
		return false;
	}
	FHOLCrusadeBoardSize Size;
	if (!CallMainNow(Slot, CooldownSeconds, &Size))
	{
		UE_LOG(LogTemp, Warning, TEXT("Crusade: slot %d call refused (cooldown running or no board)"), Slot);
		return false;
	}
	UE_LOG(LogTemp, Display, TEXT("Crusade: slot %d called its crusade: %d troops (%d commanderies), glory rank %d, no gold and no glory at the call (D963)"),
		Slot, Size.Troops, Size.Commanderies, GetGloryRanks(Slot));
	OutTroops = Size.Troops;
	return true;
}

namespace UE::HeroesOfLiberty::Crusade
{
	// INDICATIVE value (GDD D88-D96: cooldown "a regler en test"); the rules stay in the script, this is only the command's default.
	constexpr int32 IndicativeMainCooldownSeconds = 300;

	/** The player's call command (SAURON-1329d, server or solo): the slot's main call. */
	FAutoConsoleCommandWithWorldAndArgs CallCommand(TEXT("hol.Crusade.Call"),
		TEXT("hol.Crusade.Call [Slot] [CooldownSeconds]: the Templar slot calls its main crusade (refused while its cooldown runs); no gold and no glory at the call, D963 (server or solo)"),
		FConsoleCommandWithWorldAndArgsDelegate::CreateLambda([](const TArray<FString>& Args, UWorld* InWorld)
		{
			const int32 Slot = Args.Num() >= 1 ? FCString::Atoi(*Args[0]) : 0;
			const int32 Cooldown = Args.Num() >= 2 ? FCString::Atoi(*Args[1]) : IndicativeMainCooldownSeconds;
			for (const FWorldContext& WorldContext : GEngine->GetWorldContexts())
			{
				UWorld* World = WorldContext.World();
				UHOLCrusadeSubsystem* Crusade = World && World->IsGameWorld() && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLCrusadeSubsystem>() : nullptr;
				if (!Crusade)
				{
					continue;
				}
				// The same door as the script RPC (one source: the call, the journal line).
				int32 Troops = 0;
				Crusade->CallMainForSlot(Slot, Cooldown, Troops);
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
	// D1028: a successful crusade is over; its crusaders vanish (D89).
	if (State.bCrusading)
	{
		State.bCrusading = false;
		DisbandCrusaders(Slot);
	}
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
	FSlotState& State = Slots.FindOrAdd(Slot);
	++State.DuelsWon;
	NoteDuelVictory(Slot, State.Contingents);
}

int32 UHOLCrusadeSubsystem::GetDuelsWonForSlot(const int32 Slot) const
{
	const FSlotState* State = Slots.Find(Slot);
	return State ? State->DuelsWon : 0;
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

namespace UE::HeroesOfLiberty::Crusade
{
	// CELEBORN-2245b (Retours/Q-croisade-annonce.md, default A): 1 = the call is announced to the adversaries (a banner), 0 = silent as before.
	static TAutoConsoleVariable<int32> CVarCrusadeAnnounce(TEXT("hol.Crusade.Announce"), 1,
		TEXT("1 = a crusade call is announced to the adversaries of the caller (major alert naming the caller and the target's owner), 0 = no notice"), ECVF_Default);
	/** The target is inside this planar distance of a building's origin to name that building's owner (cm). */
	constexpr double TargetOwnerRadius = 3000.0;
}

void UHOLCrusadeSubsystem::SetCallTarget(const int32 Slot, const FVector& Target)
{
	FSlotState& State = Slots.FindOrAdd(Slot);
	State.CallTarget = Target;
	State.bHasCallTarget = true;
	// D88: the call and its target are announced to the adversary (server or solo; a client never sends).
	UWorld* World = GetWorld();
	AHOLGameState* GameState = World && World->GetNetMode() != NM_Client ? World->GetGameState<AHOLGameState>() : nullptr;
	if (!GameState || UE::HeroesOfLiberty::Crusade::CVarCrusadeAnnounce.GetValueOnGameThread() == 0)
	{
		return;
	}
	// The owner of the targeted building: the nearest building of another slot, within TargetOwnerRadius of the target (INDEX_NONE when none).
	int32 TargetOwner = INDEX_NONE;
	double Best = UE::HeroesOfLiberty::Crusade::TargetOwnerRadius;
	for (FHOLBuildingIterator It(World); It; ++It)
	{
		const int32 Owner = It->GetOwnerPlayer();
		const double Distance = FVector::Dist2D(It->GetActorLocation(), Target);
		if (Owner != Slot && Owner >= 0 && Distance <= Best)
		{
			Best = Distance;
			TargetOwner = Owner;
		}
	}
	GameState->NoteCrusadeCalled(Slot, TargetOwner);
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

FName UHOLCrusadeSubsystem::GetCrusaderTypeName()
{
	return FName(TEXT("TempleSergeant"));
}

int32 UHOLCrusadeSubsystem::BirthCrusaders(const int32 Slot, const int32 Troops, const TArray<FVector>& Citadels, const FVector& MainCentre)
{
	return BirthContingents(Slot, TArray<FName>{ GetCrusaderTypeName() }, TArray<int32>{ Troops }, Citadels, MainCentre);
}

// ELROND-1351 (Q-croisade-contingents-1304, default A): 1 = the call is born by contingent (the list HOLCrusadeContingents::Compose gives); 0 = the whole call as Temple Sergeants.
static TAutoConsoleVariable<int32> CVarCrusadeContingents(TEXT("hol.Crusade.Contingents"), 1,
	TEXT("1 (default): the crusaders are born by contingent (armed pilgrims plus the tier 1 lane unit, HOLCrusadeContingents.as). 0: the whole call is Temple Sergeants (old behaviour)."), ECVF_Default);

int32 UHOLCrusadeSubsystem::GetVeteransForSlot(const int32 Slot) const
{
	const FSlotState* State = Slots.Find(Slot);
	return State ? State->Veterans : 0;
}

int32 UHOLCrusadeSubsystem::BirthContingents(const int32 Slot, const TArray<FName>& Types, const TArray<int32>& Counts, const TArray<FVector>& Citadels, const FVector& MainCentre)
{
	return BirthContingentsAtLevel(Slot, Types, Counts, Citadels, MainCentre, 1);
}

int32 UHOLCrusadeSubsystem::BirthContingentsAtLevel(const int32 Slot, const TArray<FName>& Types, const TArray<int32>& Counts, const TArray<FVector>& Citadels, const FVector& MainCentre, const int32 VeteranLevel)
{
	UWorld* World = GetWorld();
	UHOLUnitSubsystem* Units = World && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	// The list: the contingents as given, or (cvar 0) the whole call as one contingent of the old type. A type without a row in the unit table is born as
	// the armed pilgrims (the lane units of tiers 2 and 3 do not exist yet), so the call never loses a soldier.
	TArray<FName> Born;
	TArray<int32> BornCounts;
	int32 Troops = 0;
	for (int32 Index = 0; Index < Types.Num() && Index < Counts.Num(); ++Index)
	{
		Troops += FMath::Max(Counts[Index], 0);
	}
	const bool bByContingent = CVarCrusadeContingents.GetValueOnGameThread() != 0;
	for (int32 Index = 0; Units && Troops > 0 && Index < Types.Num() && Index < Counts.Num(); ++Index)
	{
		if (Counts[Index] <= 0)
		{
			continue;
		}
		FName Type = bByContingent ? Types[Index] : GetCrusaderTypeName();
		if (!Units->FindTypeRow(Type))
		{
			UE_LOG(LogTemp, Warning, TEXT("Crusade: contingent type %s has no row in the unit table, born as ArmedPilgrim"), *Type.ToString());
			Type = FName(TEXT("ArmedPilgrim"));
		}
		const int32 At = Born.Find(Type);
		if (At == INDEX_NONE)
		{
			Born.Add(Type);
			BornCounts.Add(Counts[Index]);
		}
		else
		{
			BornCounts[At] += Counts[Index];
		}
	}
	if (!Units || Troops <= 0)
	{
		return 0;
	}
	// D96: the standing citadel nearest to the announced target, else the main centre; with a target they march to it by themselves (D88).
	FVector Rally = MainCentre;
	FVector Target = FVector::ZeroVector;
	const bool bHasTarget = GetCallTarget(Slot, Target);
	if (bHasTarget)
	{
		bool bCitadel = false;
		ChooseRallyForSlot(Slot, Citadels, MainCentre, Rally, bCitadel);
	}
	// D358: the answer is what the unit subsystem ACCEPTED (a defeated slot refuses every request), not what was asked.
	int32 Accepted = 0;
	for (int32 Index = 0; Index < Born.Num(); ++Index)
	{
		FHOLUnitSpawnRequest Request;
		Request.TypeName = Born[Index];
		Request.Count = BornCounts[Index];
		Request.OwnerPlayer = static_cast<uint8>(Slot);
		Request.Center = FVector(Rally.X, Rally.Y, 0.);
		Request.Radius = 300.f;
		Request.bOutsidePopulation = true;
		Request.BornLevel = static_cast<uint8>(FMath::Clamp(VeteranLevel, 1, 255));
		if (bHasTarget)
		{
			Request.bHasMoveTarget = true;
			Request.MoveTarget = FVector(Target.X, Target.Y, 0.);
		}
		if (!Units->RequestUnits(Request))
		{
			UE_LOG(LogTemp, Display, TEXT("Crusade: slot %d, contingent %s x %d refused by the unit subsystem"), Slot, *Born[Index].ToString(), BornCounts[Index]);
			continue;
		}
		Accepted += BornCounts[Index];
		UE_LOG(LogTemp, Display, TEXT("Crusade: slot %d, contingent %s x %d"), Slot, *Born[Index].ToString(), BornCounts[Index]);
	}
	UE_LOG(LogTemp, Display, TEXT("Crusade: slot %d, %d crusaders born at (%.0f, %.0f), %s, outside the population (D96)"), Slot, Accepted, Rally.X, Rally.Y,
		bHasTarget ? TEXT("marching to the announced target") : TEXT("no target announced, they stand there"));
	return Accepted;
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

bool UHOLCrusadeSubsystem::StartMainCooldownForSlot(const int32 Slot, const int32 Seconds)
{
	UWorld* World = GetWorld();
	UHOLCrusadeBoard* Board = UHOLCrusadeBoard::Find(World);
	if (!World || World->GetNetMode() == NM_Client || !Board)
	{
		return false;
	}
	FSlotState& State = Slots.FindOrAdd(Slot);
	State.Fronts = Board->CrusadeFrontsStart(State.Fronts, /*bMain*/ true, Seconds);
	return true;
}

int32 UHOLCrusadeSubsystem::GetMainCooldownSecondsForSlot(const int32 Slot) const
{
	return GetFronts(Slot).MainCooldown;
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
	// Q-crusade-delai: the crusade's own clock (no script needed): the delay over, it fails by itself (no gain), the +15 % falls.
	for (TPair<int32, FSlotState>& Pair : Slots)
	{
		FSlotState& Crusader = Pair.Value;
		if (Crusader.bCrusading)
		{
			Crusader.CrusadeElapsedSeconds += Whole;
			if (Crusader.CrusadeElapsedSeconds >= Crusader.CrusadeDelaySeconds)
			{
				Crusader.bCrusading = false;
				UE_LOG(LogTemp, Display, TEXT("Crusade: slot %d crusade failed: the delay of %d s is over"), Pair.Key, Crusader.CrusadeDelaySeconds);
				DisbandCrusaders(Pair.Key);
			}
		}
	}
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
