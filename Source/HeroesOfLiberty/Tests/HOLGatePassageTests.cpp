// Copyright Epic Games, Inc. All Rights Reserved.

#include "Buildings/HOLBuilding.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Buildings/HOLConstructionRules.h"
#include "Engine/DataTable.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "MassCommonFragments.h"
#include "MassEntitySubsystem.h"
#include "MassExecutor.h"
#include "MassNavigationFragments.h"
#include "MassProcessingContext.h"
#include "Match/HOLGameState.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationProcessors.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitView.h"

// CELEBORN-1544 (Murs {prio:16}, D892, Fortifications.md): a FINISHED palisade gate lets its owner's units through and no one else's. TEST ROUGE,
// committed alone (the fix is the C++ lot planned in Fortifications.md, section "Plan du lot C++ de la porte par camp").
//
// Through the REAL keep-out processor of the step (UHOLFootprintKeepOutProcessor, HOLSimulationProcessors.cpp:2504), run on the world's entities with a
// real AHOLBuilding "PalisadeGate" of BuildingTypes: a unit standing in the gate's body is either put out of it (the gate is solid to it) or left
// there (the gate is open to it). The expected answers are the rule's (HOLWallLine::GatePassesUnit, Script/Buildings/HOLWallLineRules.as:921 + the
// construction state):
//   finished gate, its owner's unit ........ left in the gate           (RED today: the keep-out puts the owner out like everyone else)
//   finished gate, a teammate's unit ........ put out (seat 1: the rule looks at the owner only, never the team)   (control, green today)
//   finished gate, an enemy's unit .......... put out                                                               (control, green today)
//   gate still a site (UnderConstruction) .... closed to all, the owner's unit put out too                          (control, green today)
//   destroyed gate .......................... open to all, the enemy's unit left where it stands                  (control, green today)
// What this test does NOT reach: the path search (the navmesh is cut by the gate's NavObstacle, HOLBuilding.cpp:100/1175) and the avoidance
// (UHOLFullSpeedProcessor::BuildLookAhead, HOLSimulationProcessors.cpp:454): no navmesh in an automation world. Those two are covered by the scenario
// planned in Fortifications.md (wall_gate_camps), run in a real game.
namespace UE::HeroesOfLiberty::Tests::GatePassage
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;
	const FName GateType(TEXT("PalisadeGate"));
	constexpr int32 GateOwner = 0;
	constexpr int32 Steps = 40;

	/** What the gate does to a unit of UnitOwner standing at its centre: whether the unit is still in the gate's body after Steps steps. */
	struct FOutcome
	{
		bool bRan = false;
		bool bStillInGate = false;
		FString Why;
	};

	FOutcome RunGate(const int32 UnitOwner, const EHOLConstructionState State, const bool bDestroyGate)
	{
		FOutcome Outcome;
		UDataTable* Table = const_cast<UDataTable*>(GetDefault<UHOLBuildingSettings>()->BuildingTypesTable.LoadSynchronous());
		const FHOLBuildingTypeRow* GateRow = Table ? Table->FindRow<FHOLBuildingTypeRow>(GateType, TEXT("gate passage test")) : nullptr;
		if (!GateRow)
		{
			Outcome.Why = TEXT("BuildingTypes has no PalisadeGate row (regen_tables.ps1: BuildingTypes.uasset stale)");
			return Outcome;
		}
		UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
		FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
		Context.SetCurrentWorld(World);
		World->InitializeActorsForPlay(FURL());
		AHOLGameState* GameState = World->SpawnActor<AHOLGameState>();
		World->SetGameState(GameState);
		UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
		UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>();
		UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
		const FVector GateCentre(3000.0, 0.0, 0.0);
		AHOLBuilding* Gate = World->SpawnActor<AHOLBuilding>(GateCentre, FRotator::ZeroRotator);
		if (Units && Simulation && EntitySubsystem && Gate)
		{
			Gate->Setup(GateType, static_cast<uint8>(GateOwner), 0, State);
			const TSharedRef<FMassEntityManager> EntityManager = EntitySubsystem->GetMutableEntityManager().AsShared();
			UHOLFootprintKeepOutProcessor* KeepOut = NewObject<UHOLFootprintKeepOutProcessor>(Simulation);
			KeepOut->CallInitialize(Simulation, EntityManager);
			const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
			const auto RunStep = [Simulation, Units, KeepOut, EntityManager, StepSeconds]
			{
				Simulation->GetOnStepStarted().Broadcast(Simulation->GetStepIndex());
				Units->ServeBirthRequests();
				FMassProcessingContext ProcessingContext(EntityManager, StepSeconds);
				UE::Mass::Executor::Run(*KeepOut, ProcessingContext);
				Units->FlushDestructions();
				const int64 Step = Simulation->AdvanceStepIndexForTests();
				Simulation->GetOnStepEnded().Broadcast(Step);
			};
			TArray<uint32> Before;
			Units->GetAllUnitIds(Before);
			FHOLUnitSpawnRequest Request;
			Request.TypeName = FName(TEXT("Spearman"));
			Request.Count = 1;
			Request.OwnerPlayer = static_cast<uint8>(UnitOwner);
			Request.Center = GateCentre;
			Units->RequestUnits(Request);
			Units->ServeBirthRequests();
			TArray<uint32> After;
			Units->GetAllUnitIds(After);
			uint32 Born = 0;
			for (const uint32 Id : After)
			{
				Born = Before.Contains(Id) ? Born : Id;
			}
			const FMassEntityHandle Entity = Born ? Units->FindEntity(Born) : FMassEntityHandle();
			if (Entity.IsSet())
			{
				// The gate's body as the keep-out reads it (D324), the gate unturned. Taken before the gate may be destroyed.
				const FVector2D Half = UHOLBuildingSettings::GetBodySize(GateRow->Footprint) * 0.5;
				if (bDestroyGate)
				{
					Gate->Destroy();
				}
				for (int32 Step = 0; Step < Steps; ++Step)
				{
					RunStep();
				}
				const FTransformFragment* Transform = EntityManager->GetFragmentDataPtr<FTransformFragment>(Entity);
				if (Transform)
				{
					const FVector2D Local = FVector2D(Transform->GetTransform().GetLocation()) - FVector2D(GateCentre);
					Outcome.bRan = true;
					Outcome.bStillInGate = FMath::Abs(Local.X) <= Half.X && FMath::Abs(Local.Y) <= Half.Y;
				}
			}
			if (!Outcome.bRan)
			{
				Outcome.Why = TEXT("the unit was not born or has no transform");
			}
		}
		else
		{
			Outcome.Why = TEXT("world subsystems or gate missing");
		}
		GEngine->DestroyWorldContext(World);
		World->DestroyWorld(false);
		return Outcome;
	}
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGatePassageTest, "HeroesOfLiberty.Walls.GatePassesOnlyItsOwner", UE::HeroesOfLiberty::Tests::GatePassage::Flags)

bool FHOLGatePassageTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::GatePassage;
	const FOutcome Owner = RunGate(GateOwner, EHOLConstructionState::Finished, false);
	const FOutcome Teammate = RunGate(1, EHOLConstructionState::Finished, false);
	const FOutcome Enemy = RunGate(3, EHOLConstructionState::Finished, false);
	const FOutcome Site = RunGate(GateOwner, EHOLConstructionState::UnderConstruction, false);
	const FOutcome Destroyed = RunGate(3, EHOLConstructionState::Finished, true);
	if (!TestTrue(FString::Printf(TEXT("the five runs happened (%s%s%s%s%s)"), *Owner.Why, *Teammate.Why, *Enemy.Why, *Site.Why, *Destroyed.Why),
		Owner.bRan && Teammate.bRan && Enemy.bRan && Site.bRan && Destroyed.bRan))
	{
		return false;
	}
	TestTrue(TEXT("a finished gate lets its owner's unit through: the keep-out leaves it in the gate's body"), Owner.bStillInGate);
	TestFalse(TEXT("a finished gate does not let a teammate's unit through (seat 1: the rule looks at the owner only): put out of its body"), Teammate.bStillInGate);
	TestFalse(TEXT("a finished gate does not let an enemy's unit through: put out of its body"), Enemy.bStillInGate);
	TestFalse(TEXT("a gate still a site is closed to everyone, its owner's unit too: put out of its body"), Site.bStillInGate);
	TestTrue(TEXT("a destroyed gate is open to everyone: the enemy's unit is left where it stands"), Destroyed.bStillInGate);
	return true;
}
