// Copyright Epic Games, Inc. All Rights Reserved.

#include "Buildings/HOLProductionSubsystem.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "GameFramework/GameStateBase.h"
#include "HeroesOfLibertyGameModeBase.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchConfig.h"
#include "Match/HOLMatchSettings.h"
#include "Match/HOLSpecializationSubsystem.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLUnitSubsystem.h"

#if WITH_DEV_AUTOMATION_TESTS

// Legions tier 1 Fosses de labeur (D1006, ARWEN-1240): the rule is script (HOLLaborPitsRules.as, tested alone in HOLLaborPitsRules_Test.as); here the
// REAL C++ chain reads it. The production subsystem's cost (UHOLProductionSubsystem::GetCost, read by the queue) must give the Zombie's 15 s once the seat
// applied the Fosses, WITHOUT the Lices cvars (hol.Lices.* stay at their defaults), and the gather hook (UHOLSpecializationSubsystem::GatherRateOf, read by
// UHOLGatherProcessor::GetSourceRate) must give +25 % to the Zombie of that seat only.
namespace UE::HeroesOfLiberty::Tests::LaborPitsProduction
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;

	struct FWorld
	{
		UWorld* World = nullptr;
		AHOLGameState* State = nullptr;
		bool bReady = false;

		FWorld()
		{
			World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
			FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
			Context.SetCurrentWorld(World);
			World->InitializeActorsForPlay(FURL());
			State = World->SpawnActor<AHOLGameState>();
			UHOLProductionSubsystem* Production = World->GetSubsystem<UHOLProductionSubsystem>();
			if (!State || !Production || !World->GetSubsystem<UHOLUnitSubsystem>())
			{
				return;
			}
			FHOLMatchConfig Config = FHOLMatchConfig::MakeDefault();
			for (int32 Index = 0; Index < Config.Slots.Num(); ++Index)
			{
				Config.Slots[Index].State = Index < 2 ? EHOLSlotState::AI : EHOLSlotState::Closed;
				Config.Slots[Index].ColorIndex = Index;
				Config.Slots[Index].Faction = Index == 1 ? EHOLFaction::BlackLegions : EHOLFaction::DawnOrder;
			}
			State->InitVictory(Config);
			AHeroesOfLibertyGameModeBase::SpawnAIPlayerStates(*World, Config, GetDefault<UHOLMatchSettings>()->StartingResources);
			Production->OnWorldBeginPlay(*World);
			bReady = true;
		}

		~FWorld()
		{
			GEngine->DestroyWorldContext(World);
			World->DestroyWorld(false);
		}
	};
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLLaborPitsZombieTrainTimeTest, "HeroesOfLiberty.Production.LaborPitsZombieTrainTime", UE::HeroesOfLiberty::Tests::LaborPitsProduction::Flags)
bool FHOLLaborPitsZombieTrainTimeTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::LaborPitsProduction;
	FWorld Test;
	UHOLProductionSubsystem* Production = Test.World ? Test.World->GetSubsystem<UHOLProductionSubsystem>() : nullptr;
	UHOLSpecializationSubsystem* Board = UHOLSpecializationSubsystem::Find(Test.World);
	if (!TestTrue(TEXT("test world ready"), Test.bReady) || !TestNotNull(TEXT("production subsystem"), Production) || !TestNotNull(TEXT("the script board"), Board))
	{
		return false;
	}
	const FName Zombie(TEXT("Zombie"));
	const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
	const int32 Base = Production->GetCost(Zombie, 1).BuildSteps;
	const int32 Fast = FMath::Max(1, FMath::RoundToInt(15.f / FMath::Max(StepSeconds, UE_KINDA_SMALL_NUMBER)));
	TestTrue(TEXT("the Zombie's table time (20 s) is longer than the Fosses' 15 s"), Base > Fast);

	// Seat 1 (Legions) chooses tier 1 option 0 (Fosses de labeur): countdown running first, the table's time; then applied, the Fosses' 15 s.
	TestEqual(TEXT("tier 1 starts"), Board->StartNow(1, 1, 0, 2, true), 0);
	TestEqual(TEXT("countdown running: the table's time"), Production->GetCost(Zombie, 1).BuildSteps, Base);
	Board->AdvanceNow(1, 30000, true);
	TestEqual(TEXT("Fosses applied: the Zombie forms in 15 s (steps), with no Lices cvar"), Production->GetCost(Zombie, 1).BuildSteps, Fast);
	TestEqual(TEXT("another seat (Dawn): the table's time"), Production->GetCost(Zombie, 0).BuildSteps, Base);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLLaborPitsZombieGatherRateTest, "HeroesOfLiberty.Production.LaborPitsZombieGatherRate", UE::HeroesOfLiberty::Tests::LaborPitsProduction::Flags)
bool FHOLLaborPitsZombieGatherRateTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::LaborPitsProduction;
	FWorld Test;
	UHOLSpecializationSubsystem* Board = UHOLSpecializationSubsystem::Find(Test.World);
	if (!TestTrue(TEXT("test world ready"), Test.bReady) || !TestNotNull(TEXT("the script board"), Board))
	{
		return false;
	}
	const FName Zombie(TEXT("Zombie"));
	const float BaseRate = 0.49f;
	TestEqual(TEXT("no choice: the table's rate"), UHOLSpecializationSubsystem::GatherRateOf(Test.World, 1, Zombie, BaseRate), BaseRate);
	TestEqual(TEXT("tier 1 starts"), Board->StartNow(1, 1, 0, 2, true), 0);
	Board->AdvanceNow(1, 30000, true);
	TestTrue(TEXT("Fosses applied: the Zombie gathers 25 % faster"), FMath::IsNearlyEqual(UHOLSpecializationSubsystem::GatherRateOf(Test.World, 1, Zombie, BaseRate), BaseRate * 1.25f, 0.001f));
	TestEqual(TEXT("another unit type of the seat keeps its rate"), UHOLSpecializationSubsystem::GatherRateOf(Test.World, 1, FName(TEXT("Skeleton")), BaseRate), BaseRate);
	TestEqual(TEXT("another seat (Dawn) keeps its rate"), UHOLSpecializationSubsystem::GatherRateOf(Test.World, 0, Zombie, BaseRate), BaseRate);
	return true;
}

#endif
