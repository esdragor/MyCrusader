// Copyright Epic Games, Inc. All Rights Reserved.

#include "Buildings/HOLBuilding.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "Match/HOLGameState.h"
#include "Misc/AutomationTest.h"

// FARAMIR-1213 (prio:81, D694 (4)): the partial heal behind the Peasants' repair. Only a FINISHED building that took damage needs repair; RepairPoints gives
// back at most the damage taken and reports what it restored (the rule of how many points per second and at what cost is script: HOLRepairRules.as).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLRepairPartialHealTest, "HeroesOfLiberty.Buildings.RepairPartialHeal", EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLRepairPartialHealTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& WorldContext = GEngine->CreateNewWorldContext(EWorldType::Game);
	WorldContext.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	World->SetGameState(World->SpawnActor<AHOLGameState>());
	AHOLBuilding* Building = World->SpawnActor<AHOLBuilding>(FVector(3000.0, 0.0, 0.0), FRotator::ZeroRotator);
	if (TestNotNull(TEXT("a building"), Building))
	{
		Building->Setup(HOLBuildingTypeNames::House, 0, 0);
		Building->SetConstructionState(EHOLConstructionState::Finished);
		TestFalse(TEXT("an undamaged building needs no repair"), Building->NeedsRepair());
		TestEqual(TEXT("nothing to restore on an undamaged building"), Building->RepairPoints(10), 0);
		Building->TakeDamagePoints(30);
		TestTrue(TEXT("a finished damaged building needs repair"), Building->NeedsRepair());
		TestEqual(TEXT("a partial heal restores what it is given"), Building->RepairPoints(20), 20);
		TestEqual(TEXT("the damage left"), Building->GetDamageTaken(), 10);
		TestEqual(TEXT("a heal never restores more than the damage"), Building->RepairPoints(50), 10);
		TestEqual(TEXT("no damage left"), Building->GetDamageTaken(), 0);
		TestFalse(TEXT("fully healed needs no repair"), Building->NeedsRepair());
		TestEqual(TEXT("a non positive heal restores nothing"), Building->RepairPoints(-5), 0);
		Building->SetConstructionState(EHOLConstructionState::UnderConstruction);
		Building->TakeDamagePoints(1);
		TestFalse(TEXT("a site under construction is built, not repaired"), Building->NeedsRepair());
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}
