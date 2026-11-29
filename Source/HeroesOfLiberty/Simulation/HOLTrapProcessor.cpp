// Copyright Epic Games, Inc. All Rights Reserved.

#include "Simulation/HOLTrapProcessor.h"

#include "MassCommonFragments.h"
#include "MassCommonTypes.h"
#include "MassEntityManager.h"
#include "MassExecutionContext.h"
#include "Engine/World.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLUnitTypes.h"

UHOLTrapProcessor::UHOLTrapProcessor()
	: TrapQuery(*this)
	, UnitQuery(*this)
{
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

	UnitQuery.AddRequirement<FHOLUnitStateFragment>(EMassFragmentAccess::ReadOnly);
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
		const TConstArrayView<FHOLUnitStateFragment> States = Chunk.GetFragmentView<FHOLUnitStateFragment>();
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

	// 2. Per unspent trap: the script says whether the alert starts (Step), and, once over, who is hit (Resolve) and who is then immune.
	TrapQuery.ForEachEntityChunk(Context, [Board, &Measured, Now, this](FMassExecutionContext& Chunk)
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
}
