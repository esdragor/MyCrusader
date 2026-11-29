// Copyright Epic Games, Inc. All Rights Reserved.

#include "Simulation/HOLCrusadePreacherProcessor.h"

#include "MassCommonTypes.h"
#include "MassExecutionContext.h"
#include "Engine/World.h"
#include "Simulation/HOLCrusadeSubsystem.h"
#include "Simulation/HOLSimulationFragments.h"

UHOLCrusadePreacherProcessor::UHOLCrusadePreacherProcessor()
	: EntityQuery(*this)
{
	bAutoRegisterWithProcessingPhases = false; // fixed step only (D219)
	ExecutionFlags = static_cast<int32>(EProcessorExecutionFlags::Server | EProcessorExecutionFlags::Standalone);
	ExecutionOrder.ExecuteInGroup = UE::Mass::ProcessorGroupNames::Tasks;
}

void UHOLCrusadePreacherProcessor::ConfigureQueries(const TSharedRef<FMassEntityManager>& EntityManager)
{
	EntityQuery.AddTagRequirement<FHOLCrusadePreacherTag>(EMassFragmentPresence::All);
	EntityQuery.AddRequirement<FHOLUnitStateFragment>(EMassFragmentAccess::ReadOnly);
}

void UHOLCrusadePreacherProcessor::Execute(FMassEntityManager& EntityManager, FMassExecutionContext& Context)
{
	UHOLCrusadeSubsystem* Crusade = GetWorld() ? GetWorld()->GetSubsystem<UHOLCrusadeSubsystem>() : nullptr;
	if (!Crusade)
	{
		return;
	}
	const float DeltaSeconds = Context.GetDeltaTimeSeconds();
	EntityQuery.ForEachEntityChunk(Context, [Crusade, DeltaSeconds](FMassExecutionContext& Chunk)
	{
		const TConstArrayView<FHOLUnitStateFragment> States = Chunk.GetFragmentView<FHOLUnitStateFragment>();
		for (int32 Index = 0; Index < States.Num(); ++Index)
		{
			// Alive = still has health; TickPreacher counts only the living (a measure, the rule stays in the script).
			Crusade->TickPreacher(States[Index].OwnerPlayer, States[Index].CurrentHealth > 0.f, DeltaSeconds);
		}
	});
}
