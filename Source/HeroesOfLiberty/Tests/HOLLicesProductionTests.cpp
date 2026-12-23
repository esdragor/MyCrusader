// Copyright Epic Games, Inc. All Rights Reserved.

#include "Buildings/HOLProductionSubsystem.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "GameFramework/GameStateBase.h"
#include "HeroesOfLibertyGameModeBase.h"
#include "HAL/IConsoleManager.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchConfig.h"
#include "Match/HOLMatchSettings.h"
#include "Match/HOLSpecializationSubsystem.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLUnitSubsystem.h"

#if WITH_DEV_AUTOMATION_TESTS

// Aube A10 Lices (GLORFINDEL-1128g): the Virtuous Knight's production time is the PAYER's: once the seat applied the Lices (tier 2 option) the production
// subsystem's cost (UHOLProductionSubsystem::GetCost, which the queue and the progress bar read) gives fewer steps, through the real board
// (UHOLSpecializationSubsystem, script HOLLices::KnightTrainTimeMs); another seat, another unit, a running countdown keep the table's time.
// The option and the percentage are the cvars hol.Lices.Option and hol.Lices.KnightFasterPercent (fixture values here: no game value, D345).
namespace UE::HeroesOfLiberty::Tests::LicesProduction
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
				Config.Slots[Index].Faction = EHOLFaction::DawnOrder;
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

	/** Restores the two cvars at the end of a test, pass or fail. */
	struct FCvarGuard
	{
		IConsoleVariable* Option = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Lices.Option"));
		IConsoleVariable* Percent = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Lices.KnightFasterPercent"));
		int32 OptionBefore = Option ? Option->GetInt() : -1;
		int32 PercentBefore = Percent ? Percent->GetInt() : 0;
		~FCvarGuard()
		{
			if (Option)
			{
				Option->Set(OptionBefore, ECVF_SetByCode);
			}
			if (Percent)
			{
				Percent->Set(PercentBefore, ECVF_SetByCode);
			}
		}
	};
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLLicesKnightProductionTest, "HeroesOfLiberty.Production.LicesKnightTrainTime", UE::HeroesOfLiberty::Tests::LicesProduction::Flags)
bool FHOLLicesKnightProductionTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::LicesProduction;
	FCvarGuard Guard;
	FWorld Test;
	UHOLProductionSubsystem* Production = Test.World ? Test.World->GetSubsystem<UHOLProductionSubsystem>() : nullptr;
	UHOLSpecializationSubsystem* Board = UHOLSpecializationSubsystem::Find(Test.World);
	if (!TestTrue(TEXT("test world ready"), Test.bReady) || !TestNotNull(TEXT("production subsystem"), Production)
		|| !TestNotNull(TEXT("the script board"), Board) || !TestNotNull(TEXT("hol.Lices.Option"), Guard.Option)
		|| !TestNotNull(TEXT("hol.Lices.KnightFasterPercent"), Guard.Percent))
	{
		return false;
	}
	const FName Knight(TEXT("VirtuousKnight"));
	const FName Peasant(TEXT("Peasant"));
	const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
	const int32 KnightBase = Production->GetCost(Knight, 0).BuildSteps;
	const int32 PeasantBase = Production->GetCost(Peasant, 0).BuildSteps;
	TestTrue(TEXT("the Knight has a production time in the table"), KnightBase > 1);

	// The cvars name the Lices option (0) and 25 % (fixture): nothing applied yet, the time is the table's.
	Guard.Option->Set(0, ECVF_SetByCode);
	Guard.Percent->Set(25, ECVF_SetByCode);
	TestEqual(TEXT("Lices not applied: the table's time"), Production->GetCost(Knight, 0).BuildSteps, KnightBase);

	// Seat 0 chooses tier 1 (option 0), then the Lices at tier 2 (the countdown running first: still the table's time), then both countdowns end.
	// GALADRIEL-1800: tier 1 through the Field Chapel (option 1); the Bastion (option 0) has no effect yet and is not started.
	TestEqual(TEXT("tier 1 starts"), Board->StartNow(0, 1, 1, 2, true), 0);
	Board->AdvanceNow(0, 30000, true);
	TestEqual(TEXT("tier 2 starts"), Board->StartNow(0, 2, 0, 2, true), 0);
	TestEqual(TEXT("countdown running: the table's time"), Production->GetCost(Knight, 0).BuildSteps, KnightBase);
	Board->AdvanceNow(0, 45000, true);

	const int32 Expected = FMath::Max(1, FMath::RoundToInt(KnightBase * StepSeconds * 1000.f * 75.f / 100.f / 1000.f / StepSeconds));
	TestEqual(TEXT("Lices applied: the Knight is trained 25 % faster (steps)"), Production->GetCost(Knight, 0).BuildSteps, Expected);
	TestTrue(TEXT("and strictly faster than the table's time"), Production->GetCost(Knight, 0).BuildSteps < KnightBase);
	TestEqual(TEXT("another seat (no Lices): the table's time"), Production->GetCost(Knight, 1).BuildSteps, KnightBase);
	TestEqual(TEXT("another unit (Peasant): the table's time"), Production->GetCost(Peasant, 0).BuildSteps, PeasantBase);

	// The cvar at 0 % (the game's state until D345): no change even with the Lices applied.
	Guard.Percent->Set(0, ECVF_SetByCode);
	TestEqual(TEXT("0 %: the table's time"), Production->GetCost(Knight, 0).BuildSteps, KnightBase);
	return true;
}

#endif
