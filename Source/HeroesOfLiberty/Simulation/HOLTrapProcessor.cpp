// Copyright Epic Games, Inc. All Rights Reserved.

#include "Simulation/HOLTrapProcessor.h"

#include "MassCommonFragments.h"
#include "MassCommonTypes.h"
#include "MassEntityManager.h"
#include "MassExecutionContext.h"
#include "Engine/World.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLUnitTypes.h"

// The table of numbers (SAURON-0953a): coded defaults behind cvars, none of them a design choice (D345); 0 on the cap or the radius = traps off.
static TAutoConsoleVariable<int32> CVarTrapAlertMs(TEXT("hol.Trap.AlertMs"), 1000, TEXT("Trapper traps: the alert (ms) before the trap closes (GDD 13.5)"));
static TAutoConsoleVariable<int32> CVarTrapRadiusCm(TEXT("hol.Trap.RadiusCm"), 300, TEXT("Trapper traps: radius (cm) of the zone; 0 = traps off"));
static TAutoConsoleVariable<int32> CVarTrapMaxActive(TEXT("hol.Trap.MaxActive"), 3, TEXT("Trapper traps: unspent traps per Trapper; 0 = traps off"));
static TAutoConsoleVariable<int32> CVarTrapImmunityMs(TEXT("hol.Trap.ImmunityMs"), 30000, TEXT("Trapper traps: immunity (ms) of a unit just hit (D37)"));
static TAutoConsoleVariable<int32> CVarTrapSlowPercent(TEXT("hol.Trap.SlowPercent"), 40, TEXT("Trapper traps: slow in percent (never freezes)"));
static TAutoConsoleVariable<int32> CVarTrapSlowMs(TEXT("hol.Trap.SlowMs"), 3000, TEXT("Trapper traps: duration (ms) of the slow; 0 = off"));
static TAutoConsoleVariable<int32> CVarTrapRevealMs(TEXT("hol.Trap.RevealMs"), 5000, TEXT("Trapper traps: duration (ms) of the reveal; 0 = off"));
static TAutoConsoleVariable<int32> CVarTrapPoisonMs(TEXT("hol.Trap.PoisonMs"), 4000, TEXT("Trapper traps: duration (ms) of the poison; 0 = off"));
static TAutoConsoleVariable<int32> CVarTrapPoisonDamage(TEXT("hol.Trap.PoisonDamage"), 2, TEXT("Trapper traps: poison damage per tick"));
static TAutoConsoleVariable<int32> CVarTrapPoisonTickMs(TEXT("hol.Trap.PoisonTickMs"), 1000, TEXT("Trapper traps: ms between two poison ticks"));

namespace
{
	struct FTrapPlaceRequest
	{
		TWeakObjectPtr<const UWorld> World;
		int32 Team = 0;
		FVector Location = FVector::ZeroVector;
	};
	TArray<FTrapPlaceRequest> PendingPlacements;
}

FHOLTrapBoardValues UHOLTrapProcessor::MakeDefaultValues()
{
	FHOLTrapBoardValues Table;
	Table.AlertMs = CVarTrapAlertMs.GetValueOnAnyThread();
	Table.RadiusCm = CVarTrapRadiusCm.GetValueOnAnyThread();
	Table.MaxActivePerTrapper = CVarTrapMaxActive.GetValueOnAnyThread();
	Table.ImmunityMs = CVarTrapImmunityMs.GetValueOnAnyThread();
	Table.SlowPercent = CVarTrapSlowPercent.GetValueOnAnyThread();
	Table.SlowMs = CVarTrapSlowMs.GetValueOnAnyThread();
	Table.RevealMs = CVarTrapRevealMs.GetValueOnAnyThread();
	Table.PoisonMs = CVarTrapPoisonMs.GetValueOnAnyThread();
	Table.PoisonDamage = CVarTrapPoisonDamage.GetValueOnAnyThread();
	Table.PoisonTickMs = CVarTrapPoisonTickMs.GetValueOnAnyThread();
	return Table;
}

void UHOLTrapProcessor::QueuePlace(const UWorld* World, const int32 Team, const float XCm, const float YCm)
{
	FTrapPlaceRequest& Request = PendingPlacements.AddDefaulted_GetRef();
	Request.World = World;
	Request.Team = Team;
	Request.Location = FVector(XCm, YCm, 0.0);
}

bool UHOLTrapLibrary::PlaceTrap(const UObject* WorldContextObject, const int32 Slot, const float XCm, const float YCm)
{
	const UWorld* World = WorldContextObject ? WorldContextObject->GetWorld() : nullptr;
	if (!World || Slot < 0)
	{
		return false;
	}
	UHOLTrapProcessor::QueuePlace(World, Slot, XCm, YCm);
	return true;
}

UHOLTrapProcessor::UHOLTrapProcessor()
	: TrapQuery(*this)
	, UnitQuery(*this)
{
	Values = MakeDefaultValues();
	bAutoRegisterWithProcessingPhases = false; // fixed step only (D219)
	ExecutionFlags = static_cast<int32>(EProcessorExecutionFlags::Server | EProcessorExecutionFlags::Standalone);
	ExecutionOrder.ExecuteInGroup = UE::Mass::ProcessorGroupNames::Tasks;
}

FMassEntityHandle UHOLTrapProcessor::SpawnTrap(FMassEntityManager& EntityManager, const int32 Team, const FVector& Location)
{
	const FMassArchetypeHandle Archetype = EntityManager.CreateArchetype(TArray<const UScriptStruct*>{
		FHOLTrapFragment::StaticStruct(), FTransformFragment::StaticStruct(), FHOLTrapTag::StaticStruct() });
	const FMassEntityHandle Entity = EntityManager.CreateEntity(Archetype);
	EntityManager.GetFragmentDataChecked<FHOLTrapFragment>(Entity).Team = Team;
	EntityManager.GetFragmentDataChecked<FTransformFragment>(Entity).GetMutableTransform().SetLocation(Location);
	return Entity;
}

void UHOLTrapProcessor::ConfigureQueries(const TSharedRef<FMassEntityManager>& EntityManager)
{
	TrapQuery.AddTagRequirement<FHOLTrapTag>(EMassFragmentPresence::All);
	TrapQuery.AddRequirement<FHOLTrapFragment>(EMassFragmentAccess::ReadWrite);
	TrapQuery.AddRequirement<FTransformFragment>(EMassFragmentAccess::ReadOnly);

	UnitQuery.AddRequirement<FHOLUnitStateFragment>(EMassFragmentAccess::ReadWrite); // the poison takes health (SAURON-0953a)
	UnitQuery.AddRequirement<FHOLCombatFragment>(EMassFragmentAccess::ReadWrite, EMassFragmentPresence::Optional); // slow and reveal land here
	UnitQuery.AddRequirement<FTransformFragment>(EMassFragmentAccess::ReadOnly);
	UnitQuery.AddConstSharedRequirement<FHOLUnitTypeConstants>(EMassFragmentPresence::All);
	UnitQuery.AddTagRequirement<FHOLTrapTag>(EMassFragmentPresence::None);
}

void UHOLTrapProcessor::Execute(FMassEntityManager& EntityManager, FMassExecutionContext& Context)
{
	UHOLTrapBoard* Board = UHOLTrapBoard::Find(GetWorld());
	if (!Board)
	{
		return; // no script board, no rule: nothing is decided here
	}
	NowMs += static_cast<double>(Context.GetDeltaTimeSeconds()) * 1000.0;
	const int32 Now = FMath::RoundToInt(NowMs);

	// 1. Measure the living units (the traps themselves are excluded by the tag).
	TArray<FHOLTrapBoardUnit> Measured;
	UnitQuery.ForEachEntityChunk(Context, [&Measured, this](FMassExecutionContext& Chunk)
	{
		const TArrayView<FHOLUnitStateFragment> States = Chunk.GetMutableFragmentView<FHOLUnitStateFragment>();
		const TConstArrayView<FTransformFragment> Transforms = Chunk.GetFragmentView<FTransformFragment>();
		const FHOLUnitTypeConstants& Constants = Chunk.GetConstSharedFragment<FHOLUnitTypeConstants>();
		for (int32 Index = 0; Index < States.Num(); ++Index)
		{
			if (States[Index].CurrentHealth <= 0.f)
			{
				continue;
			}
			const FVector Location = Transforms[Index].GetTransform().GetLocation();
			FHOLTrapBoardUnit& Unit = Measured.AddDefaulted_GetRef();
			Unit.Id = static_cast<int32>(States[Index].UnitId);
			Unit.Team = States[Index].OwnerPlayer;
			Unit.bWorker = Constants.CarryCapacity > 0; // a gatherer carries a load: the Peasant, not a soldier
			Unit.X = static_cast<float>(Location.X);
			Unit.Y = static_cast<float>(Location.Y);
			const int32* Immune = ImmuneUntil.Find(Unit.Id);
			Unit.ImmuneUntilMs = Immune ? *Immune : 0;
		}
	});

	// 1b. The player's poses (ServerPlaceTrap): the rule (HOLTrap::TryPlace through the board) says yes or no, a yes lays a trap. The unspent traps of
	// the Trapper are MEASURED here and handed over; the cap is the rule's.
	for (int32 RequestIndex = PendingPlacements.Num() - 1; RequestIndex >= 0; --RequestIndex)
	{
		if (PendingPlacements[RequestIndex].World.Get() != GetWorld())
		{
			continue;
		}
		const FTrapPlaceRequest Request = PendingPlacements[RequestIndex];
		PendingPlacements.RemoveAt(RequestIndex);
		TArray<FHOLTrapBoardTrap> Own;
		TrapQuery.ForEachEntityChunk(Context, [&Own, &Request](FMassExecutionContext& Chunk)
		{
			const TConstArrayView<FHOLTrapFragment> Traps = Chunk.GetFragmentView<FHOLTrapFragment>();
			const TConstArrayView<FTransformFragment> Transforms = Chunk.GetFragmentView<FTransformFragment>();
			for (int32 Index = 0; Index < Traps.Num(); ++Index)
			{
				if (Traps[Index].Team == Request.Team && !Traps[Index].bSpent)
				{
					FHOLTrapBoardTrap& Trap = Own.AddDefaulted_GetRef();
					Trap.Team = Traps[Index].Team;
					Trap.X = static_cast<float>(Transforms[Index].GetTransform().GetLocation().X);
					Trap.Y = static_cast<float>(Transforms[Index].GetTransform().GetLocation().Y);
				}
			}
		});
		if (Board->TrapTryPlace(Own, Request.Team, static_cast<float>(Request.Location.X), static_cast<float>(Request.Location.Y), Values))
		{
			SpawnTrap(EntityManager, Request.Team, Request.Location);
		}
	}

	// 2. Per unspent trap: the script says whether the alert starts (Step), and, once over, who is hit (Resolve) and who is then immune.
	TArray<FHOLTrapBoardHit> NewHits; // the hits of THIS step, handed to the rule that leaves their effects
	TrapQuery.ForEachEntityChunk(Context, [Board, &Measured, &NewHits, Now, this](FMassExecutionContext& Chunk)
	{
		const TArrayView<FHOLTrapFragment> Traps = Chunk.GetMutableFragmentView<FHOLTrapFragment>();
		const TConstArrayView<FTransformFragment> Transforms = Chunk.GetFragmentView<FTransformFragment>();
		for (int32 Index = 0; Index < Traps.Num(); ++Index)
		{
			if (Traps[Index].bSpent)
			{
				continue;
			}
			const FVector Location = Transforms[Index].GetTransform().GetLocation();
			FHOLTrapBoardTrap Trap;
			Trap.Team = Traps[Index].Team;
			Trap.X = static_cast<float>(Location.X);
			Trap.Y = static_cast<float>(Location.Y);
			Trap.AlertEndsMs = Traps[Index].AlertEndsMs;
			Trap.bSpent = Traps[Index].bSpent;
			Trap = Board->TrapStep(Trap, Measured, Now, Values);
			if (Trap.AlertEndsMs >= 0)
			{
				const FHOLTrapBoardResolve Resolved = Board->TrapResolve(Trap, Measured, Now, Values);
				Trap = Resolved.Trap;
				if (Resolved.Hits.Num() > 0)
				{
					const TArray<FHOLTrapBoardUnit> After = Board->TrapGrantImmunity(Measured, Resolved.Hits, Now, Values);
					for (const FHOLTrapBoardHit& Hit : Resolved.Hits)
					{
						FHOLTrapHitRecord& Record = Hits.AddDefaulted_GetRef();
						Record.UnitId = Hit.UnitId;
						Record.SlowPercent = Hit.SlowPercent;
						Record.bRevealed = Hit.bRevealed;
						Record.bPoisoned = Hit.bPoisoned;
						Record.AtMs = Now;
						NewHits.Add(Hit);
					}
					for (int32 UnitIndex = 0; UnitIndex < After.Num() && UnitIndex < Measured.Num(); ++UnitIndex)
					{
						if (After[UnitIndex].ImmuneUntilMs != Measured[UnitIndex].ImmuneUntilMs)
						{
							ImmuneUntil.Add(After[UnitIndex].Id, After[UnitIndex].ImmuneUntilMs);
							Measured[UnitIndex].ImmuneUntilMs = After[UnitIndex].ImmuneUntilMs; // the next trap of this step sees it
						}
					}
				}
			}
			Traps[Index].AlertEndsMs = Trap.AlertEndsMs;
			Traps[Index].bSpent = Trap.bSpent;
		}
	});

	// 3. The effects (SAURON-0953a): the rule owns them (ApplyHits, SpeedPercentOf, IsRevealed, PoisonDamageNow), this only carries them to
	// the units. Only the units that ever carried an effect are asked (an expired one is written back to 100 / not revealed).
	if (NewHits.Num() > 0)
	{
		Effects = Board->TrapApplyHits(Effects, NewHits, Now, Values);
	}
	if (Effects.Num() == 0)
	{
		return;
	}
	TSet<int32> Affected;
	for (const FHOLTrapBoardEffect& Effect : Effects)
	{
		Affected.Add(Effect.UnitId);
	}
	UnitQuery.ForEachEntityChunk(Context, [Board, &Affected, Now, this](FMassExecutionContext& Chunk)
	{
		const TArrayView<FHOLUnitStateFragment> States = Chunk.GetMutableFragmentView<FHOLUnitStateFragment>();
		const TArrayView<FHOLCombatFragment> Combats = Chunk.GetMutableFragmentView<FHOLCombatFragment>();
		for (int32 Index = 0; Index < States.Num(); ++Index)
		{
			const int32 UnitId = static_cast<int32>(States[Index].UnitId);
			if (!Affected.Contains(UnitId) || States[Index].CurrentHealth <= 0.f)
			{
				continue;
			}
			if (!Combats.IsEmpty())
			{
				Combats[Index].TrapSpeedPercent = static_cast<uint8>(FMath::Clamp(Board->TrapSpeedPercent(Effects, UnitId, Now), 1, 100));
				Combats[Index].bTrapRevealed = Board->TrapIsRevealed(Effects, UnitId, Now);
			}
			const FHOLTrapBoardPoison Poison = Board->TrapPoisonDamage(Effects, UnitId, Now, FMath::FloorToInt(States[Index].CurrentHealth), Values);
			Effects = Poison.Effects;
			if (Poison.Damage > 0)
			{
				States[Index].CurrentHealth = FMath::Max(States[Index].CurrentHealth - static_cast<float>(Poison.Damage), 1.f); // the trap prepares, it does not kill (D159)
			}
		}
	});
}
