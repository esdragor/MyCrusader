// Copyright Epic Games, Inc. All Rights Reserved.

#include "Match/HOLSpecializationSubsystem.h"

#include "Buildings/HOLBuilding.h"
#include "Engine/World.h"
#include "EngineUtils.h"
#include "HeroesOfLibertyLog.h"
#include "Match/HOLGameState.h"
#include "Match/HOLPlayerState.h"
#include "Presentation/HOLCorpse.h"
#include "Simulation/HOLUnitScriptLibrary.h"
#include "Simulation/HOLUnitSubsystem.h"

int32 UHOLSpecializationSubsystem::TrainTimeMsOf(const UWorld* World, const int32 Slot, const FName UnitType, const int32 BaseMs, const int32 LicesOption, const int32 PercentFaster)
{
	UHOLSpecializationSubsystem* Board = Find(World);
	return Board && Slot >= 0 ? Board->ScriptTrainTimeMs(Slot, UnitType, BaseMs, LicesOption, PercentFaster) : BaseMs;
}

float UHOLSpecializationSubsystem::GatherRateOf(const UWorld* World, const int32 Slot, const FName UnitType, const float BaseRate)
{
	UHOLSpecializationSubsystem* Board = Find(World);
	return Board && Slot >= 0 ? Board->ScriptGatherRate(Slot, UnitType, BaseRate) : BaseRate;
}

void UHOLSpecializationSubsystem::FeedStandingPits(const UWorld* World)
{
	// The Pits that stand now (finished, alive), handed to the script's registry; the script decides the rule.
	ResetPits();
	for (TActorIterator<AHOLBuilding> It(const_cast<UWorld*>(World)); It; ++It)
	{
		if (It->GetTypeName() == FName(TEXT("DamnedPit")) && It->IsFinished() && It->GetHealth() > 0)
		{
			PitStanding(It->GetOwnerPlayer(), static_cast<int32>(It->GetUniqueID()));
		}
	}
}

int32 UHOLSpecializationSubsystem::UnitCostOf(const UWorld* World, const int32 Slot, const FName UnitType, const int32 BaseCost)
{
	UHOLSpecializationSubsystem* Board = Find(World);
	if (!Board || Slot < 0 || BaseCost <= 0 || UnitType != FName(TEXT("DamnedWarrior")))
	{
		return BaseCost;
	}
	Board->FeedStandingPits(World);
	return Board->ScriptUnitCost(Slot, UnitType, BaseCost);
}

int32 UHOLSpecializationSubsystem::RageDurationOf(const UWorld* World, const int32 Slot, const int32 BaseMs)
{
	UHOLSpecializationSubsystem* Board = Find(World);
	if (!Board || Slot < 0 || BaseMs <= 0)
	{
		return BaseMs;
	}
	Board->FeedStandingPits(World);
	return Board->ScriptRageDurationMs(Slot, BaseMs);
}

float UHOLSpecializationSubsystem::CorpseHoldExtraOf(const UWorld* World, const int32 Slot, const FVector2D Position)
{
	UHOLSpecializationSubsystem* Board = Find(World);
	if (!Board || Slot < 0)
	{
		return 0.f;
	}
	// The Altars that stand now (finished, alive), handed to the script's list; the script decides the rule.
	Board->ResetAltars();
	for (TActorIterator<AHOLBuilding> It(const_cast<UWorld*>(World)); It; ++It)
	{
		if (It->GetTypeName() == FName(TEXT("BloodAltar")) && It->IsFinished() && It->GetHealth() > 0)
		{
			const FVector Place = It->GetActorLocation();
			Board->AltarStanding(It->GetOwnerPlayer(), FVector2D(Place.X, Place.Y));
		}
	}
	const int32 BaseMs = FMath::RoundToInt(HOLCorpse::HoldSeconds * 1000.f);
	return static_cast<float>(Board->ScriptCorpseLifetimeMs(Slot, Position, BaseMs) - BaseMs) / 1000.f;
}

int32 UHOLSpecializationSubsystem::AbominationCorpsesOf(const UWorld* World, const int32 Burst, const int32 CorpsesOnMap)
{
	UHOLSpecializationSubsystem* Board = Find(World);
	return Board ? Board->ScriptAbominationCorpses(Burst, CorpsesOnMap) : 0;
}

void UHOLSpecializationSubsystem::RiseCemeteriesOf(UWorld* World, UHOLUnitSubsystem& Units)
{
	UHOLSpecializationSubsystem* Board = Find(World);
	if (!Board || !World)
	{
		return;
	}
	// Nothing newer than the last asked death: no script call (FlushDestructions runs at every step that destroys a unit).
	TArray<FHOLUnitDeathRecord> Deaths;
	Units.GetDeathLog(Deaths);
	if (Deaths.Num() == 0 || Deaths.Last().Sequence <= Board->CemeteryLastSequence)
	{
		return;
	}
	Board->CemeteryLastSequence = Deaths.Last().Sequence;
	// The Cemeteries that stand now (finished, alive), handed to the script's list; the script decides who rises, where and for how long.
	Board->ResetCemeteries();
	for (TActorIterator<AHOLBuilding> It(World); It; ++It)
	{
		if (It->GetTypeName() == FName(TEXT("CursedCemetery")) && It->IsFinished() && It->GetHealth() > 0)
		{
			const FVector Place = It->GetActorLocation();
			Board->CemeteryStanding(It->GetOwnerPlayer(), FVector2D(Place.X, Place.Y));
		}
	}
	Board->ScriptRiseCemeteries();
}

int32 UHOLSpecializationSubsystem::CurseStrengthOf(const UWorld* World, const int32 Slot, const int32 BaseStrength, const bool bTowerResearched)
{
	UHOLSpecializationSubsystem* Board = Find(World);
	if (!Board || Slot < 0 || BaseStrength <= 0)
	{
		return BaseStrength;
	}
	return Board->ScriptCurseStrength(Slot, BaseStrength, bTowerResearched);
}

int32 UHOLSpecializationSubsystem::BastionMaxHealthOf(const UWorld* World, const int32 Slot, const FName BuildingType, const int32 Base)
{
	UHOLSpecializationSubsystem* Board = Find(World);
	if (!Board || Slot < 0 || Base <= 0)
	{
		return Base;
	}
	return Board->ScriptBastionMaxHealth(Slot, BuildingType, Base);
}

float UHOLSpecializationSubsystem::BastionTowerHealOf(const UWorld* World, const int32 Slot, const FName BuildingType, const float DistanceCm, const float DeltaSeconds)
{
	UHOLSpecializationSubsystem* Board = Find(World);
	if (!Board || Slot < 0 || DeltaSeconds <= 0.f)
	{
		return 0.f;
	}
	return Board->ScriptBastionTowerHeal(Slot, BuildingType, DistanceCm, DeltaSeconds);
}

int32 UHOLSpecializationSubsystem::HealHpPerHonorOf(const UWorld* World, const int32 Slot, const int32 BaseHpPerHonor, const int32 MonasteryOption, const int32 MonasteryHpPerHonor)
{
	UHOLSpecializationSubsystem* Board = Find(World);
	return Board && Slot >= 0 ? Board->ScriptHealHpPerHonor(Slot, BaseHpPerHonor, MonasteryOption, MonasteryHpPerHonor) : BaseHpPerHonor;
}

UHOLSpecializationSubsystem* UHOLSpecializationSubsystem::Find(const UWorld* World)
{
	if (!World)
	{
		return nullptr;
	}
	const TArray<UHOLSpecializationSubsystem*> Boards = World->GetSubsystemArrayCopy<UHOLSpecializationSubsystem>();
	return Boards.Num() > 0 ? Boards[0] : nullptr;
}

TArray<int32> UHOLSpecializationSubsystem::NomadGroups(const UWorld* World, const int32 Peasants)
{
	TArray<int32> Sizes;
	UHOLSpecializationSubsystem* Board = Find(World);
	if (!Board)
	{
		if (Peasants > 0)
		{
			Sizes.Add(Peasants);
		}
		return Sizes;
	}
	// At most one group per Peasant: the script's split ends with a 0.
	for (int32 Group = 0; Group < FMath::Max(Peasants, 0); ++Group)
	{
		const int32 Size = Board->NomadGroupSizeAt(Peasants, Group);
		if (Size <= 0)
		{
			break;
		}
		Sizes.Add(Size);
	}
	return Sizes;
}

bool UHOLSpecializationSubsystem::NomadFarEnough(const UWorld* World, const int32 DistanceToClosestEnemyCm)
{
	UHOLSpecializationSubsystem* Board = Find(World);
	return !Board || Board->NomadGroupFarEnough(DistanceToClosestEnemyCm);
}

int32 UHOLSpecializationSubsystem::NomadSiteDistance(const UWorld* World, const int32 RadiusCm)
{
	UHOLSpecializationSubsystem* Board = Find(World);
	return Board ? Board->NomadSiteMinDistanceCm(RadiusCm) : FMath::Max(RadiusCm, 0);
}

bool UHOLSpecializationSubsystem::ShouldCreateSubsystem(UObject* Outer) const
{
	// Never the abstract C++ class, nor a script class replaced by a reload (as UHOLSignalSubsystem).
	if (IsUnreachable() || GetClass()->HasAnyClassFlags(CLASS_Abstract | CLASS_NewerVersionExists))
	{
		return false;
	}
	return Super::ShouldCreateSubsystem(Outer);
}

bool UHOLSpecializationSubsystem::DoesSupportWorldType(const EWorldType::Type WorldType) const
{
	return WorldType == EWorldType::Game || WorldType == EWorldType::PIE;
}

TStatId UHOLSpecializationSubsystem::GetStatId() const
{
	RETURN_QUICK_DECLARE_CYCLE_STAT(UHOLSpecializationSubsystem, STATGROUP_Tickables);
}

bool UHOLSpecializationSubsystem::IsForumComplete(const UWorld* World, const int32 Slot)
{
	// Answer B of Q-nomad-forum Q2: HOLNomad::HasCompleteForum of the seat (the script board's state); a standard seat is always true.
	if (!World || Slot < 0)
	{
		return false;
	}
	UHOLSpecializationSubsystem* Board = Find(World);
	return !Board || Board->HasCompleteForumNow(Slot);
}

void UHOLSpecializationSubsystem::SetNomadNow(const int32 Slot, const bool bNomad)
{
	SetSeatNomad(Slot, bNomad);
}

void UHOLSpecializationSubsystem::NoteForumCompleteNow(const int32 Slot)
{
	NoteSeatForumComplete(Slot);
}

bool UHOLSpecializationSubsystem::HasCompleteForumNow(const int32 Slot)
{
	return SeatHasCompleteForum(Slot);
}

bool UHOLSpecializationSubsystem::IsNomadDefeated(const UWorld* World, const int32 Slot, const int32 PeasantCount)
{
	// D354: only the script board knows a Nomad seat; a standard seat (or no board) is never defeated by its Peasants.
	if (!World || Slot < 0)
	{
		return false;
	}
	UHOLSpecializationSubsystem* Board = Find(World);
	return Board && Board->SeatIsNomadDefeated(Slot, PeasantCount);
}

FHOLResources UHOLSpecializationSubsystem::StartingStock(const UWorld* World, const bool bNomad, const FHOLResources& Standard)
{
	// Without the Nomad option the standard stock itself (D283): nothing else is read.
	if (!bNomad)
	{
		return Standard;
	}
	UHOLSpecializationSubsystem* Board = Find(World);
	if (!Board)
	{
		return Standard;
	}
	return FHOLResources(Board->NomadStartingAmount(0, Standard.Food), Board->NomadStartingAmount(1, Standard.Wood),
		Board->NomadStartingAmount(2, Standard.Stone), Board->NomadStartingAmount(3, Standard.Gold));
}

FHOLResources UHOLSpecializationSubsystem::FirstForumCost(const UWorld* World)
{
	// BUG nomad_start point 1: the secondary centre's price (D783, HOLSecondaryCentre::Cost), read from the script board.
	UHOLSpecializationSubsystem* Board = Find(World);
	if (!Board)
	{
		return FHOLResources();
	}
	return FHOLResources(Board->NomadForumCost(0), Board->NomadForumCost(1), Board->NomadForumCost(2), Board->NomadForumCost(3));
}

bool UHOLSpecializationSubsystem::IsForumStanding(const UWorld* World, const int32 Slot)
{
	const AHOLGameState* GameState = World ? World->GetGameState<AHOLGameState>() : nullptr;
	return !GameState || !GameState->IsForumDown(Slot);
}

int32 UHOLSpecializationSubsystem::StartNow(const int32 Slot, const int32 Tier, const int32 Option, const int32 PlayerTier, const bool bForumComplete)
{
	return StartSpecialization(Slot, Tier, Option, PlayerTier, bForumComplete);
}

int32 UHOLSpecializationSubsystem::CancelNow(const int32 Slot)
{
	return CancelSpecialization(Slot);
}

bool UHOLSpecializationSubsystem::IsOpenNow(const int32 Slot, const int32 Tier, const int32 PlayerTier, const bool bForumComplete)
{
	return IsSpecializationOpen(Slot, Tier, PlayerTier, bForumComplete);
}

int32 UHOLSpecializationSubsystem::AdvanceNow(const int32 Slot, const int32 ElapsedMs, const bool bForumStanding)
{
	const int32 Applied = AdvanceSpecialization(Slot, ElapsedMs, bForumStanding);
	if (Applied > 0)
	{
		const int32 Option = ViewNow(Slot).GetChosen(Applied);
		UE_LOG(LogHOLMatch, Display, TEXT("Specialization: slot %d tier %d option %d applied"), Slot, Applied, Option);
		OnApplied.Broadcast(Slot, Applied, Option);
	}
	return Applied;
}

FHOLSpecializationView UHOLSpecializationSubsystem::ViewNow(const int32 Slot)
{
	return ViewSpecialization(Slot);
}

void UHOLSpecializationSubsystem::RefreshView(AHOLPlayerState& PlayerState)
{
	const int32 Slot = PlayerState.GetPlayerIndex();
	if (Slot >= 0)
	{
		PlayerState.SetSpecialization(ViewNow(Slot));
	}
}

void UHOLSpecializationSubsystem::AdvanceAllNow(const int32 ElapsedMs)
{
	UWorld* World = GetWorld();
	const AHOLGameState* GameState = World ? World->GetGameState<AHOLGameState>() : nullptr;
	if (!GameState || ElapsedMs <= 0)
	{
		return;
	}
	for (APlayerState* Each : GameState->PlayerArray)
	{
		AHOLPlayerState* PlayerState = Cast<AHOLPlayerState>(Each);
		const int32 Slot = PlayerState ? PlayerState->GetPlayerIndex() : INDEX_NONE;
		if (Slot < 0)
		{
			continue;
		}
		AdvanceNow(Slot, ElapsedMs, IsForumStanding(World, Slot));
		RefreshView(*PlayerState);
	}
}

void UHOLSpecializationSubsystem::Tick(const float DeltaTime)
{
	UWorld* World = GetWorld();
	if (!World || World->GetNetMode() == NM_Client)
	{
		return;
	}
	// The world's time (stopped while the game is paused), in whole milliseconds so no fraction is lost from frame to frame.
	const int64 NowMs = static_cast<int64>(World->GetTimeSeconds() * 1000.0);
	if (LastTickMs >= 0 && NowMs > LastTickMs)
	{
		AdvanceAllNow(static_cast<int32>(FMath::Min<int64>(NowMs - LastTickMs, MAX_int32)));
	}
	LastTickMs = NowMs;
}
