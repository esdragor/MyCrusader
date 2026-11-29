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
	// SAURON-1435d: stub of the red commit (compiles, does nothing); the body comes with the fix.
}
