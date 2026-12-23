// Copyright Epic Games, Inc. All Rights Reserved.

#include "Simulation/HOLUnitScriptLibrary.h"

#include "Engine/Engine.h"
#include "Engine/World.h"
#include "Engine/DataTable.h"
#include "Map/HOLVisionSubsystem.h"
#include "Match/HOLGameState.h"
#include "Match/HOLDiplomacyRules.h"
#include "Simulation/HOLCombatRules.h"
#include "Simulation/HOLSimulationSettings.h"
#include "MassEntitySubsystem.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"
#include "Simulation/HOLUnitView.h"
#include "Simulation/HOLMoraleRules.h"

int32 UHOLUnitScriptLibrary::EnemyGatherCount = 0;
int32 UHOLUnitScriptLibrary::AttackRangeLookupCount = 0;

namespace
{
	/**
	 * GLORFINDEL-1040: the living units of the world, gathered once per frame for every GetEnemiesNear of that frame (the followers of one order step each read it: one gather
	 * per follower and per step before). The key is the world, the frame and, where the simulation runs here, its unit count: a unit born between two reads of the same frame
	 * is seen; one that dies in the frame stays listed until the next frame (the step is 4.5 Hz, a frame is far shorter).
	 */
	struct FSharedUnitGather
	{
		TWeakObjectPtr<const UWorld> World;
		uint64 Frame = 0;
		int32 NumUnits = INDEX_NONE;
		TArray<FHOLUnitView> Units;
	};
	FSharedUnitGather SharedGather;

	/**
	 * GLORFINDEL-0947 (prio:220, D1047): an enemy the viewer's camp does not see (under the fog, or hidden by a stealth zone: UHOLVisionSubsystem::GetCampsSeeingUnit, the same answer
	 * as the network filter) is not read by a bodyguard. No vision (not started, no camp: a spectator) or a unit of the viewer's own camp: nothing hidden.
	 */
	bool IsHiddenFromViewer(const UWorld& World, const int32 ViewerSlot, const int32 OwnerSlot, const FVector& Location, const bool bTrapRevealed)
	{
		const UHOLVisionSubsystem* Vision = World.GetSubsystem<UHOLVisionSubsystem>();
		if (!Vision || !Vision->IsStarted())
		{
			return false;
		}
		const int32 ViewerCamp = Vision->GetViewerCamp(ViewerSlot);
		const int32 OwnerCamp = Vision->GetCampIndex(OwnerSlot);
		if (ViewerCamp == INDEX_NONE || ViewerCamp >= 31 || ViewerCamp == OwnerCamp)
		{
			return false;
		}
		return (Vision->GetCampsSeeingUnit(Location, OwnerCamp, bTrapRevealed) & (1u << ViewerCamp)) == 0u; // CELEBORN-0200: a unit a trap reveals is not hidden
	}

	const TArray<FHOLUnitView>& GetSharedUnits(const UWorld& World, int32& InOutGatherCounter)
	{
		const UHOLUnitSubsystem* Subsystem = World.GetNetMode() == NM_Client ? nullptr : World.GetSubsystem<UHOLUnitSubsystem>();
		const int32 NumUnits = Subsystem ? Subsystem->GetNumUnits() : INDEX_NONE;
		if (SharedGather.World.Get() != &World || SharedGather.Frame != GFrameCounter || SharedGather.NumUnits != NumUnits)
		{
			HOLUnitView::Gather(World, SharedGather.Units, false);
			SharedGather.World = &World;
			SharedGather.Frame = GFrameCounter;
			SharedGather.NumUnits = NumUnits;
			++InOutGatherCounter;
		}
		return SharedGather.Units;
	}
}

bool UHOLUnitScriptLibrary::GetUnitLocation(const UObject* WorldContextObject, const int32 UnitId, FVector& OutLocation)
{
	OutLocation = FVector::ZeroVector;
	const UWorld* World = GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::ReturnNull) : nullptr;
	FHOLUnitView View;
	// HOLUnitView::Find: the simulation in solo and on the server, the displayed units on a client; a Dying unit is left out (bIncludeDying false).
	if (!World || UnitId <= 0 || !HOLUnitView::Find(*World, static_cast<uint32>(UnitId), View, false))
	{
		return false;
	}
	OutLocation = View.Location;
	return true;
}

bool UHOLUnitScriptLibrary::IsUnitAlive(const UObject* WorldContextObject, const int32 UnitId)
{
	FVector Unused;
	return GetUnitLocation(WorldContextObject, UnitId, Unused);
}

bool UHOLUnitScriptLibrary::GetEnemiesNear(const UObject* WorldContextObject, const int32 UnitId, const float Radius, TArray<int32>& OutIds, TArray<FVector>& OutLocations)
{
	OutIds.Reset();
	OutLocations.Reset();
	const UWorld* World = GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::ReturnNull) : nullptr;
	FHOLUnitView Self;
	if (!World || UnitId <= 0 || !HOLUnitView::Find(*World, static_cast<uint32>(UnitId), Self, false))
	{
		return false;
	}
	// The diplomacy book of this machine (the game state): an enemy is a unit of a player the owner is at war with. No game state: any other owner is an enemy.
	const AHOLGameState* State = World->GetGameState<AHOLGameState>();
	const TArray<FHOLUnitView>& Units = GetSharedUnits(*World, EnemyGatherCount);
	const double RadiusSquared = FMath::Square(static_cast<double>(FMath::Max(Radius, 0.f)));
	for (const FHOLUnitView& Other : Units)
	{
		if (Other.UnitId == Self.UnitId || Other.OwnerPlayer == Self.OwnerPlayer)
		{
			continue;
		}
		const bool bEnemy = State ? State->GetDiplomacyRelation(Self.OwnerPlayer, Other.OwnerPlayer) == HOLDiplomacy::Enemy : true;
		if (bEnemy && FVector::DistSquared(Self.Location, Other.Location) <= RadiusSquared && !IsHiddenFromViewer(*World, Self.OwnerPlayer, Other.OwnerPlayer, Other.Location, Other.bTrapRevealed))
		{
			OutIds.Add(static_cast<int32>(Other.UnitId));
			OutLocations.Add(Other.Location);
		}
	}
	return true;
}

float UHOLUnitScriptLibrary::GetAttackRange(const UObject* WorldContextObject, const int32 UnitId)
{
	const UWorld* World = GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::ReturnNull) : nullptr;
	FHOLUnitView View;
	if (!World || UnitId <= 0 || !HOLUnitView::Find(*World, static_cast<uint32>(UnitId), View, false))
	{
		return 0.f;
	}
	// GLORFINDEL-1308: the range of a type, read from the table once (LoadSynchronous + FindRow per follower and per step before). The cache is dropped when the table object or its
	// row count changes (another table loaded, rows added or removed); a type whose row is missing is not cached.
	static TWeakObjectPtr<const UDataTable> CachedTable;
	static int32 CachedRowCount = INDEX_NONE;
	static TMap<FName, float> RangeByType;
	if (View.TypeName.IsNone())
	{
		return 0.f;
	}
	if (const UDataTable* Table = CachedTable.Get())
	{
		if (Table->GetRowMap().Num() == CachedRowCount)
		{
			if (const float* Cached = RangeByType.Find(View.TypeName))
			{
				return *Cached;
			}
		}
	}
	++AttackRangeLookupCount;
	const UDataTable* UnitTypes = GetDefault<UHOLSimulationSettings>()->UnitTypesTable.LoadSynchronous();
	const FHOLUnitTypeRow* Row = UnitTypes ? UnitTypes->FindRow<FHOLUnitTypeRow>(View.TypeName, TEXT("HOLUnitScriptLibrary"), false) : nullptr;
	if (!Row)
	{
		return 0.f;
	}
	if (CachedTable.Get() != UnitTypes || CachedRowCount != UnitTypes->GetRowMap().Num())
	{
		RangeByType.Reset();
		CachedTable = UnitTypes;
		CachedRowCount = UnitTypes->GetRowMap().Num();
	}
	RangeByType.Add(View.TypeName, Row->AttackRange);
	return Row->AttackRange;
}

bool UHOLUnitScriptLibrary::GetUnitOwner(const UObject* WorldContextObject, const int32 UnitId, int32& OutOwnerSlot)
{
	OutOwnerSlot = INDEX_NONE;
	const UWorld* World = GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::ReturnNull) : nullptr;
	FHOLUnitView View;
	if (!World || UnitId <= 0 || !HOLUnitView::Find(*World, static_cast<uint32>(UnitId), View, false))
	{
		return false;
	}
	OutOwnerSlot = static_cast<int32>(View.OwnerPlayer);
	return true;
}

FName UHOLUnitScriptLibrary::GetUnitType(const UObject* WorldContextObject, const int32 UnitId)
{
	const UWorld* World = GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::ReturnNull) : nullptr;
	FHOLUnitView View;
	if (!World || UnitId <= 0 || !HOLUnitView::Find(*World, static_cast<uint32>(UnitId), View, false))
	{
		return NAME_None;
	}
	return View.TypeName;
}

void UHOLUnitScriptLibrary::GetRecentDeaths(const UObject* WorldContextObject, TArray<FHOLUnitDeathRecord>& OutDeaths)
{
	OutDeaths.Reset();
	UWorld* World = GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::ReturnNull) : nullptr;
	if (const UHOLUnitSubsystem* Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr)
	{
		Units->GetDeathLog(OutDeaths);
	}
}

bool UHOLUnitScriptLibrary::TakeDeath(const UObject* WorldContextObject, const int32 Sequence)
{
	UWorld* World = GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::ReturnNull) : nullptr;
	UHOLUnitSubsystem* Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	return Units && Units->TakeDeath(Sequence);
}

bool UHOLUnitScriptLibrary::SpawnUnitFor(const UObject* WorldContextObject, const int32 OwnerSlot, const FName TypeName, const FVector Location)
{
	UWorld* World = GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::ReturnNull) : nullptr;
	UHOLUnitSubsystem* Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	if (!Units || OwnerSlot < 0 || OwnerSlot > 255 || TypeName.IsNone() || !Units->FindTypeRow(TypeName))
	{
		return false;
	}
	FHOLUnitSpawnRequest Request;
	Request.TypeName = TypeName;
	Request.Count = 1;
	Request.Center = Location;
	Request.Radius = 150.f;
	Request.OwnerPlayer = static_cast<uint8>(OwnerSlot);
	Units->RequestUnits(Request);
	return true;
}

bool UHOLUnitScriptLibrary::SpawnTemporaryUnitFor(const UObject* WorldContextObject, const int32 OwnerSlot, const FName TypeName, const FVector Location, const float LifetimeSeconds)
{
	UWorld* World = GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::ReturnNull) : nullptr;
	UHOLUnitSubsystem* Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	if (!Units || LifetimeSeconds <= 0.f || OwnerSlot < 0 || OwnerSlot > 255 || TypeName.IsNone() || !Units->FindTypeRow(TypeName))
	{
		return false;
	}
	FHOLUnitSpawnRequest Request;
	Request.TypeName = TypeName;
	Request.Count = 1;
	Request.Center = Location;
	Request.Radius = 150.f;
	Request.OwnerPlayer = static_cast<uint8>(OwnerSlot);
	Request.bOutsidePopulation = true;
	Request.LifetimeSeconds = LifetimeSeconds;
	Units->RequestUnits(Request);
	return true;
}

void UHOLUnitScriptLibrary::GetTemporaryUnitOwners(const UObject* WorldContextObject, TArray<int32>& OutOwners)
{
	OutOwners.Reset();
	UWorld* World = GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::ReturnNull) : nullptr;
	if (const UHOLUnitSubsystem* Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr)
	{
		Units->GetTemporaryOwners(OutOwners);
	}
}

bool UHOLUnitScriptLibrary::IsUnitIdle(const UObject* WorldContextObject, const int32 UnitId)
{
	const UWorld* World = GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::ReturnNull) : nullptr;
	if (!World || UnitId <= 0)
	{
		return false;
	}
	// The same liveness as GetUnitLocation (HOLUnitView::Find: garrisoned and Dying are left out), so the answer agrees with ReadUnit.
	FHOLUnitView View;
	if (!HOLUnitView::Find(*World, static_cast<uint32>(UnitId), View, false) || View.Activity != EHOLUnitActivity::Idle)
	{
		return false;
	}
	// GLORFINDEL-1146: a pure client has no Mass entity (its unit is a replicated displayed view), so the entity lookup below always failed and IsUnitIdle was false for every unit:
	// the Follow step of a client read "player order active" at every step and never sent a Move. The displayed Activity (Idle, checked above) is all a client can know.
	if (World->GetNetMode() == NM_Client)
	{
		return true;
	}
	// The move queue (file vide): no move order, or the one it had is over (EHOLMovePhase::None).
	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UMassEntitySubsystem* Entities = World->GetSubsystem<UMassEntitySubsystem>();
	if (!Units || !Entities)
	{
		return false;
	}
	const FMassEntityHandle Entity = Units->FindEntity(static_cast<uint32>(UnitId));
	FMassEntityManager& EntityManager = Entities->GetMutableEntityManager();
	if (!EntityManager.IsEntityValid(Entity))
	{
		return false;
	}
	const FHOLMoveOrderFragment* Move = EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Entity);
	return Move == nullptr || Move->Phase == EHOLMovePhase::None;
}

namespace
{
	/** CELEBORN-1530: the state of a living unit this machine simulates (server, solo) and its maximum health, as UHOLUnitSubsystem::WoundUnits reads them. Null for an unknown, dying or garrisoned unit or a client. */
	FHOLUnitStateFragment* FindHealthState(const UWorld* World, const int32 UnitId, float& OutMax)
	{
		OutMax = 0.f;
		FHOLUnitView View;
		if (!World || UnitId <= 0 || World->GetNetMode() == NM_Client || !HOLUnitView::Find(*World, static_cast<uint32>(UnitId), View, false))
		{
			return nullptr;
		}
		UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
		UMassEntitySubsystem* Entities = World->GetSubsystem<UMassEntitySubsystem>();
		if (!Units || !Entities)
		{
			return nullptr;
		}
		FMassEntityManager& EntityManager = Entities->GetMutableEntityManager();
		const FMassEntityHandle Entity = Units->FindEntity(static_cast<uint32>(UnitId));
		if (!EntityManager.IsEntityValid(Entity))
		{
			return nullptr;
		}
		FHOLUnitStateFragment* State = EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(Entity);
		const FHOLCombatFragment* Combat = EntityManager.GetFragmentDataPtr<FHOLCombatFragment>(Entity);
		const FHOLUnitTypeConstants* Constants = EntityManager.GetConstSharedFragmentDataPtr<FHOLUnitTypeConstants>(Entity);
		if (!State || !Combat || !Constants)
		{
			return nullptr;
		}
		OutMax = static_cast<float>(HOLCombat::GetMaxHealth(*Constants, Combat->Level, Units->GetTechnologyHealthPercent(*Constants, State->OwnerPlayer)));
		return State;
	}
}

bool UHOLUnitScriptLibrary::GetUnitHealth(const UObject* WorldContextObject, const int32 UnitId, float& OutHealth, float& OutMaxHealth)
{
	OutHealth = 0.f;
	OutMaxHealth = 0.f;
	const UWorld* World = GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::ReturnNull) : nullptr;
	float Max = 0.f;
	const FHOLUnitStateFragment* State = FindHealthState(World, UnitId, Max);
	if (!State)
	{
		return false;
	}
	OutHealth = State->CurrentHealth;
	OutMaxHealth = Max;
	return true;
}

float UHOLUnitScriptLibrary::DrainUnitHealth(const UObject* WorldContextObject, const int32 FromUnitId, const int32 ToUnitId, const float Amount)
{
	const UWorld* World = GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::ReturnNull) : nullptr;
	float VictimMax = 0.f;
	float DrainerMax = 0.f;
	FHOLUnitStateFragment* Victim = Amount > 0.f && FromUnitId != ToUnitId ? FindHealthState(World, ToUnitId, VictimMax) : nullptr;
	FHOLUnitStateFragment* Drainer = Victim ? FindHealthState(World, FromUnitId, DrainerMax) : nullptr;
	if (!Victim || !Drainer || Victim->CurrentHealth <= 0.f || Drainer->CurrentHealth <= 0.f)
	{
		return 0.f;
	}
	// Taken from the victim without going below 0 (FinishDying then runs the normal death: corpse, death log), given up to the drainer's maximum.
	const float Taken = FMath::Min(Amount, Victim->CurrentHealth);
	Victim->CurrentHealth -= Taken;
	Drainer->CurrentHealth = FMath::Min(DrainerMax, Drainer->CurrentHealth + Taken);
	return Taken;
}
float UHOLUnitScriptLibrary::ExecuteUnit(const UObject* WorldContextObject, const int32 UnitId)
{
	const UWorld* World = GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::ReturnNull) : nullptr;
	float Max = 0.f;
	FHOLUnitStateFragment* State = FindHealthState(World, UnitId, Max);
	if (!State || State->CurrentHealth <= 0.f)
	{
		return 0.f;
	}
	// Health to 0, nothing given to anyone: FinishDying then runs the normal death (corpse, death log).
	const float Removed = State->CurrentHealth;
	State->CurrentHealth = 0.f;
	return Removed;
}

void UHOLUnitScriptLibrary::GetUnitsOfType(const UObject* WorldContextObject, const FName TypeName, TArray<int32>& OutIds)
{
	OutIds.Reset();
	const UWorld* World = GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::ReturnNull) : nullptr;
	if (!World || World->GetNetMode() == NM_Client)
	{
		return;
	}
	for (const FHOLUnitView& Unit : GetSharedUnits(*World, EnemyGatherCount))
	{
		if (Unit.TypeName == TypeName)
		{
			OutIds.Add(static_cast<int32>(Unit.UnitId));
		}
	}
}

bool UHOLUnitScriptLibrary::SetUnitStatBonus(const UObject* WorldContextObject, const int32 UnitId, const int32 DamagePercent, const int32 AttackSpeedPercent, const int32 DurationMs)
{
	const UWorld* World = GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::ReturnNull) : nullptr;
	FHOLUnitView View;
	if (!World || UnitId <= 0 || DurationMs <= 0 || World->GetNetMode() == NM_Client || !HOLUnitView::Find(*World, static_cast<uint32>(UnitId), View, false))
	{
		return false;
	}
	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UMassEntitySubsystem* Entities = World->GetSubsystem<UMassEntitySubsystem>();
	if (!Units || !Entities)
	{
		return false;
	}
	FMassEntityManager& EntityManager = Entities->GetMutableEntityManager();
	const FMassEntityHandle Entity = Units->FindEntity(static_cast<uint32>(UnitId));
	FHOLMoraleFragment* Morale = EntityManager.IsEntityValid(Entity) ? EntityManager.GetFragmentDataPtr<FHOLMoraleFragment>(Entity) : nullptr;
	if (!Morale)
	{
		return false;
	}
	// The stacks that fell are a new, lower effect: Apply would keep the stronger one, so the old one comes off first.
	HOLMorale::RemoveById(Morale->State, HOLMorale::HarvestEffectId);
	if (DamagePercent <= 0 && AttackSpeedPercent <= 0)
	{
		return true;
	}
	const HOLMorale::FHOLMoraleEffect Effect = HOLMorale::MakeEffect(HOLMorale::HarvestEffectId, FMath::Max(0, DamagePercent), 0, FMath::Max(0, AttackSpeedPercent), DurationMs, false);
	return HOLMorale::Apply(Morale->State, Effect) != HOLMorale::ApplyNoRoom;
}

float UHOLUnitScriptLibrary::HealUnit(const UObject* WorldContextObject, const int32 UnitId, const float Amount)
{
	const UWorld* World = GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::ReturnNull) : nullptr;
	float Max = 0.f;
	FHOLUnitStateFragment* State = Amount > 0.f ? FindHealthState(World, UnitId, Max) : nullptr;
	if (!State || State->CurrentHealth <= 0.f)
	{
		return 0.f;
	}
	const float Given = FMath::Max(0.f, FMath::Min(Amount, Max - State->CurrentHealth));
	State->CurrentHealth += Given;
	return Given;
}