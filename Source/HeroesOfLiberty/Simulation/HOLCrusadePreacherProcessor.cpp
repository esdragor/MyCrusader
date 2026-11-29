// Copyright Epic Games, Inc. All Rights Reserved.

#include "Simulation/HOLCrusadePreacherProcessor.h"

#include "MassCommonTypes.h"
#include "MassExecutionContext.h"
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
	// STUB (red commit): the march is not told to the crusade subsystem yet.
}
