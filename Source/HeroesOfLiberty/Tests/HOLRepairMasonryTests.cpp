// Copyright Epic Games, Inc. All Rights Reserved.

#include "Buildings/HOLBuilding.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Commands/HOLCommandSubsystem.h"
#include "Commands/HOLConstructionCommand.h"
#include "Commands/HOLUnitOrderProcessor.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "HeroesOfLibertyGameModeBase.h"
#include "MassEntitySubsystem.h"
#include "MassExecutor.h"
#include "MassProcessingContext.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchConfig.h"
#include "Match/HOLMatchSettings.h"
#include "Match/HOLPlayerState.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLBuildProcessor.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Technologies/HOLTechnologyRules.h"

#if WITH_DEV_AUTOMATION_TESTS

// prio:83 (D1057, SAURON-1600), Masonry on the real repair chain of a match's server (D838: the Mass simulation's tests stay C++). Two seats, both with
// Peasants touching a damaged finished house of the same size; only seat 1 has researched the Masonry. The build order on a damaged finished building sends
// the Peasants to repair it (UHOLBuildProcessor::ApplyRepair, which reads the rule HOLRepairRules.as through UHOLRepairBridge). What is asserted is the
// EFFECT, computed by the code under test: the Masonry's house is whole again first, and the whole repair takes less of the owner's stock.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLRepairMasonryTest, "HeroesOfLiberty.Buildings.RepairMasonry", EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLRepairMasonryTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	AHOLGameState* State = World->SpawnActor<AHOLGameState>();
	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UHOLCommandSubsystem* Commands = World->GetSubsystem<UHOLCommandSubsystem>();
	UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
	bool bReady = State && Units && Commands && Simulation && EntitySubsystem;
	AHOLPlayerState* Plain = nullptr;
	AHOLPlayerState* Mason = nullptr;
	UHOLUnitOrderProcessor* Orders = nullptr;
	UHOLBuildProcessor* Builders = nullptr;
	TSharedPtr<FMassEntityManager> EntityManager;
	if (bReady)
	{
		FHOLMatchConfig Config = FHOLMatchConfig::MakeDefault();
		for (int32 Index = 0; Index < Config.Slots.Num(); ++Index)
		{
			Config.Slots[Index].State = Index < 2 ? EHOLSlotState::AI : EHOLSlotState::Closed;
		}
		State->InitVictory(Config);
		AHeroesOfLibertyGameModeBase::SpawnAIPlayerStates(*World, Config, GetDefault<UHOLMatchSettings>()->StartingResources);
		for (APlayerState* Each : State->PlayerArray)
		{
			AHOLPlayerState* HOLEach = Cast<AHOLPlayerState>(Each);
			if (HOLEach && HOLEach->GetPlayerIndex() == 0)
			{
				Plain = HOLEach;
			}
			else if (HOLEach && HOLEach->GetPlayerIndex() == 1)
			{
				Mason = HOLEach;
			}
		}
		EntityManager = EntitySubsystem->GetMutableEntityManager().AsShared();
		Orders = NewObject<UHOLUnitOrderProcessor>(Simulation);
		Orders->CallInitialize(Simulation, EntityManager.ToSharedRef());
		Builders = NewObject<UHOLBuildProcessor>(Simulation);
		Builders->CallInitialize(Simulation, EntityManager.ToSharedRef());
		bReady = Plain && Mason && Orders && Builders;
	}
	if (TestTrue(TEXT("test world ready"), bReady))
	{
		const FHOLResources Stock(100000, 100000, 100000, 100000);
		Plain->SetResources(Stock);
		Mason->SetResources(Stock);
		FHOLTechnologyState Researched;
		Researched.Done.Add(FName(TEXT("Masonry")));
		Mason->RestoreTechnologies(Researched);

		// A house per seat, 100 m apart, both hurt by 60 % of their health, two Peasants touching each, ordered to it.
		AHOLBuilding* Houses[2] = { nullptr, nullptr };
		TArray<uint32> Crews[2];
		for (int32 Slot = 0; Slot < 2; ++Slot)
		{
			Houses[Slot] = World->SpawnActor<AHOLBuilding>(FVector(Slot * 10000.0, 0.0, 0.0), FRotator::ZeroRotator);
			if (!TestNotNull(TEXT("a house"), Houses[Slot]))
			{
				break;
			}
			Houses[Slot]->Setup(HOLBuildingTypeNames::House, static_cast<uint8>(Slot), 0);
			Houses[Slot]->TakeDamagePoints(Houses[Slot]->GetMaxHealth() * 60 / 100);
			const FBox2D Body = Houses[Slot]->GetBodyBounds();
			for (int32 Peasant = 0; Peasant < 2; ++Peasant)
			{
				FHOLUnitSpawnRequest Request;
				Request.TypeName = FName(TEXT("Peasant"));
				Request.Count = 1;
				Request.OwnerPlayer = Slot;
				Request.Center = FVector(Body.Min.X - 70.0, Body.GetCenter().Y + Peasant * 60.0, 0.0);
				TArray<uint32> Before;
				Units->GetAllUnitIds(Before);
				Units->RequestUnits(Request);
				Units->ServeBirthRequests();
				TArray<uint32> After;
				Units->GetAllUnitIds(After);
				After.RemoveAll([&Before](const uint32 Id) { return Before.Contains(Id); });
				if (After.Num() == 1)
				{
					Crews[Slot].Add(After[0]);
				}
			}
			FHOLBuildOrder Order;
			Order.UnitIds = Crews[Slot];
			Order.Building = Houses[Slot];
			Order.PlayerIndex = Slot;
			Commands->IssueBuildOrder(Order);
		}
		if (Houses[0] && Houses[1] && TestEqual(TEXT("two Peasants for each house"), Crews[0].Num() + Crews[1].Num(), 4)
			&& TestTrue(TEXT("both houses hurt, both researched as meant"), Houses[0]->NeedsRepair() && Houses[1]->NeedsRepair() && Mason->GetTechnologies().Has(FName(TEXT("Masonry"))) && !Plain->GetTechnologies().Has(FName(TEXT("Masonry")))))
		{
			const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
			const auto RunStep = [&]()
			{
				{
					FMassProcessingContext ProcessingContext(EntityManager, StepSeconds);
					UE::Mass::Executor::Run(*Orders, ProcessingContext);
				}
				{
					FMassProcessingContext ProcessingContext(EntityManager, StepSeconds);
					UE::Mass::Executor::Run(*Builders, ProcessingContext);
				}
			};
			const auto Spent = [&Stock](const AHOLPlayerState& Player)
			{
				const FHOLResources Now = Player.GetResources();
				return (Stock.Food - Now.Food) + (Stock.Wood - Now.Wood) + (Stock.Stone - Now.Stone) + (Stock.Gold - Now.Gold);
			};
			// Until the Masonry's house is whole (capped), the plain one must still be hurt: the Masonry rebuilds faster.
			int32 Steps = 0;
			int32 MostAtWork = 0;
			while (Houses[1]->NeedsRepair() && Steps++ < 4000)
			{
				RunStep();
				MostAtWork = FMath::Max(MostAtWork, static_cast<int32>(Houses[1]->GetBuildersAtWork()));
			}
			// ELROND-2006 (prio:81, item 5 of the C++ lot): the house's block shows its Peasants at work while they repair it (SetBuildersAtWork in ApplyRepair), then none.
			TestEqual(TEXT("the two Peasants repairing are shown at work on the house"), MostAtWork, 2);
			RunStep();
			TestEqual(TEXT("the repaired house shows no builder at work"), static_cast<int32>(Houses[1]->GetBuildersAtWork()), 0);
			TestFalse(TEXT("the Masonry's house is whole again"), Houses[1]->NeedsRepair());
			TestTrue(TEXT("the plain house is still hurt when the Masonry's is whole (the Masonry repairs faster)"), Houses[0]->NeedsRepair());
			// Then the plain one too: the same repair took less of the Masonry owner's stock.
			while (Houses[0]->NeedsRepair() && Steps++ < 8000)
			{
				RunStep();
			}
			TestFalse(TEXT("the plain house is whole again"), Houses[0]->NeedsRepair());
			TestTrue(TEXT("the plain repair was paid"), Spent(*Plain) > 0);
			TestTrue(TEXT("the same repair costs the Masonry's owner less than the other"), Spent(*Mason) < Spent(*Plain));
		}
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

#endif
