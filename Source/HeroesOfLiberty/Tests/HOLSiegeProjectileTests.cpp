// Copyright Epic Games, Inc. All Rights Reserved.

#include "Buildings/HOLBuilding.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "HAL/IConsoleManager.h"
#include "MassEntitySubsystem.h"
#include "MassExecutor.h"
#include "MassProcessingContext.h"
#include "Match/HOLGameState.h"
#include "Misc/AutomationTest.h"
#include "Presentation/HOLArrowSubsystem.h"
#include "Siege/HOLDeployRules.h"
#include "Simulation/HOLCombatProcessor.h"
#include "Simulation/HOLDeployProcessor.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"

#if WITH_DEV_AUTOMATION_TESTS

// ELROND-1330, D1060 = A (VisuelEtAnimations.md prio:97): an engine of siege that fires from afar shows a projectile in flight from the engine to its
// impact (presentation only: the damage rule does not change). The Mangonel's shot at a UNIT already launches its arrow on the display
// (HOLCombatProcessor, the unit branch); its shot at a BUILDING (BuildingAttackType Siege, not Ranged) hit the wall at once and drew nothing.
// Through the REAL combat and deploy processors, as HeroesOfLiberty.Siege.Deploy.DeployedAutoFire: a deployed Mangonel at rest in reach of an
// enemy House; the effect asserted is the display's launch count, at the very step the House loses health.
namespace UE::HeroesOfLiberty::Tests::SiegeProjectile
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLSiegeProjectileTest, "HeroesOfLiberty.Siege.Projectile.MangonelShowsProjectile", UE::HeroesOfLiberty::Tests::SiegeProjectile::Flags)

bool FHOLSiegeProjectileTest::RunTest(const FString& Parameters)
{
	IConsoleVariable* CombatEnabled = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Combat.Enabled"));
	IConsoleVariable* Deployable = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Siege.Deployable"));
	if (!TestNotNull(TEXT("hol.Combat.Enabled"), CombatEnabled) || !TestNotNull(TEXT("hol.Siege.Deployable"), Deployable))
	{
		return false;
	}
	const int32 FormerEnabled = CombatEnabled->GetInt();
	const int32 FormerDeployable = Deployable->GetInt();
	CombatEnabled->Set(1, ECVF_SetByCode);
	Deployable->Set(1, ECVF_SetByCode);

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	AHOLGameState* GameState = World->SpawnActor<AHOLGameState>();
	World->SetGameState(GameState);
	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
	UHOLArrowSubsystem* Display = World->GetSubsystem<UHOLArrowSubsystem>();
	// The enemy House of slot 3, its centre 2200 cm off: within the engine's building reach (3000).
	AHOLBuilding* House = World->SpawnActor<AHOLBuilding>(FVector(2200.0, 0.0, 0.0), FRotator::ZeroRotator);
	if (TestNotNull(TEXT("units"), Units) && TestNotNull(TEXT("simulation"), Simulation) && TestNotNull(TEXT("entities"), EntitySubsystem)
		&& TestNotNull(TEXT("arrow display"), Display) && TestNotNull(TEXT("house"), House))
	{
		House->Setup(HOLBuildingTypeNames::House, 3, 3);
		TSharedPtr<FMassEntityManager> EntityManager = EntitySubsystem->GetMutableEntityManager().AsShared();
		UHOLCombatProcessor* Combat = NewObject<UHOLCombatProcessor>(Simulation);
		Combat->CallInitialize(Simulation, EntityManager.ToSharedRef());
		UHOLDeployProcessor* Deploy = NewObject<UHOLDeployProcessor>(Simulation);
		Deploy->CallInitialize(Simulation, EntityManager.ToSharedRef());
		const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
		const auto RunStep = [Simulation, Units, Combat, Deploy, &EntityManager, StepSeconds]
		{
			const int64 Step = Simulation->AdvanceStepIndexForTests();
			Simulation->GetOnStepStarted().Broadcast(Step);
			Units->ServeBirthRequests();
			FMassProcessingContext ProcessingContext(EntityManager, StepSeconds);
			UE::Mass::Executor::Run(*Deploy, ProcessingContext);
			UE::Mass::Executor::Run(*Combat, ProcessingContext);
			Units->FlushDestructions();
			Simulation->GetOnStepEnded().Broadcast(Step);
		};
		// A Mangonel of slot 0 at the origin, deployed at once, no order (it takes the House on by itself: DeployedAutoFire, default B).
		uint32 Engine = 0;
		for (int32 Attempt = 0; Attempt < 8 && Engine == 0; ++Attempt)
		{
			TArray<uint32> Before;
			Units->GetAllUnitIds(Before);
			FHOLUnitSpawnRequest Request;
			Request.TypeName = FName(TEXT("Mangonel"));
			Request.Count = 1;
			Request.OwnerPlayer = 0;
			Request.Center = FVector::ZeroVector;
			Units->RequestUnits(Request);
			Units->ServeBirthRequests();
			TArray<uint32> After;
			Units->GetAllUnitIds(After);
			uint32 Born = 0;
			for (const uint32 Id : After)
			{
				Born = Before.Contains(Id) ? Born : Id;
			}
			if (Born == 0 || Born % 4 == 0)
			{
				FHOLDeployFragment* Fragment = Born != 0 ? EntityManager->GetFragmentDataPtr<FHOLDeployFragment>(Units->FindEntity(Born)) : nullptr;
				if (Fragment)
				{
					Fragment->Phase = static_cast<uint8>(HOLDeploy::EPhase::Deployed);
					Engine = Born;
				}
				break;
			}
			const uint32 Again[] = { Born };
			Units->RequestDestroyUnits(Again);
			Units->FlushDestructions();
		}
		if (TestTrue(TEXT("the deployed Mangonel born"), Engine != 0))
		{
			const int32 TenSeconds = FMath::CeilToInt(10.f / StepSeconds);
			const float Start = House->GetHealth();
			const int64 LaunchedBefore = Display->GetLaunchedCount();
			bool bHit = false;
			for (int32 Index = 0; Index < TenSeconds && !bHit; ++Index)
			{
				RunStep();
				bHit = House->GetHealth() < Start;
			}
			if (TestTrue(TEXT("the Mangonel hit the House (its damage rule is unchanged)"), bHit))
			{
				TestTrue(TEXT("the shot at a building is drawn: the display was asked for a projectile by the step the House lost health"),
					Display->GetLaunchedCount() > LaunchedBefore);
			}
			const TArray<uint32> Gone = { Engine };
			Units->RequestDestroyUnits(Gone);
			Units->FlushDestructions();
		}
	}
	CombatEnabled->Set(FormerEnabled, ECVF_SetByCode);
	Deployable->Set(FormerDeployable, ECVF_SetByCode);
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
