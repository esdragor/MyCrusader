// Copyright Epic Games, Inc. All Rights Reserved.

#include "Buildings/HOLBuilding.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "MassEntitySubsystem.h"
#include "MassExecutor.h"
#include "MassProcessingContext.h"
#include "Match/HOLGameState.h"
#include "Match/HOLSpecializationSubsystem.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLHealProcessor.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"

#if WITH_DEV_AUTOMATION_TESTS

// GLORFINDEL-2205 (D944 Q2 = B, prio:39): the Dawn's Bastion (tier 1 option 0 applied). Through the real board (the script's HOLDawnBastion rules, ONE source),
// the real building (AHOLBuilding::GetMaxHealth) and the real heal processor: the figures are CALCULATED by the code under test and compared with the
// GDD's arithmetic (+25 % of the stone wall's base health, 2 hit points per second within 15 m), never copied from a constant of the code.
namespace UE::HeroesOfLiberty::Tests::DawnBastion
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;
	constexpr int32 BastionOption = 0;

	uint32 Place(UHOLUnitSubsystem* Units, const FName Type, const int32 Owner, const FVector& Location)
	{
		TArray<uint32> Before;
		Units->GetAllUnitIds(Before);
		FHOLUnitSpawnRequest Request;
		Request.TypeName = Type;
		Request.Count = 1;
		Request.OwnerPlayer = static_cast<uint8>(Owner);
		Request.Center = Location;
		Units->RequestUnits(Request);
		Units->ServeBirthRequests();
		TArray<uint32> After;
		Units->GetAllUnitIds(After);
		After.RemoveAll([&Before](const uint32 Id) { return Before.Contains(Id); });
		return After.Num() == 1 ? After[0] : 0;
	}

	/** Applies the Bastion (tier 1 option 0) to seat 0 on the world's board: the start, then its 30 s countdown. */
	void ApplyBastion(FAutomationTestBase& Test, UHOLSpecializationSubsystem* Board)
	{
		Test.TestEqual(TEXT("tier 1 starts with the Bastion (option 0)"), Board->StartNow(0, 1, BastionOption, 2, true), 0);
		Board->AdvanceNow(0, 30000, true);
	}
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLDawnBastionWallTest, "HeroesOfLiberty.Dawn.BastionWallHealth", UE::HeroesOfLiberty::Tests::DawnBastion::Flags)

bool FHOLDawnBastionWallTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::DawnBastion;
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	AHOLGameState* GameState = World->SpawnActor<AHOLGameState>();
	World->SetGameState(GameState);
	UHOLSpecializationSubsystem* Board = UHOLSpecializationSubsystem::Find(World);
	if (TestNotNull(TEXT("game state"), GameState) && TestNotNull(TEXT("the script board"), Board))
	{
		AHOLBuilding* Wall = World->SpawnActor<AHOLBuilding>(FVector(0., 0., 0.), FRotator::ZeroRotator);
		AHOLBuilding* OtherSeatWall = World->SpawnActor<AHOLBuilding>(FVector(5000., 0., 0.), FRotator::ZeroRotator);
		AHOLBuilding* House = World->SpawnActor<AHOLBuilding>(FVector(10000., 0., 0.), FRotator::ZeroRotator);
		if (TestTrue(TEXT("a wall, another seat's wall and a house"), Wall && OtherSeatWall && House))
		{
			Wall->Setup(FName(TEXT("StoneWall")), 0, 0);
			OtherSeatWall->Setup(FName(TEXT("StoneWall")), 1, 0);
			House->Setup(FName(TEXT("House")), 0, 0);
			const int32 WallBase = Wall->GetMaxHealth();
			const int32 HouseBase = House->GetMaxHealth();
			if (TestTrue(TEXT("the stone wall has a base health"), WallBase > 0))
			{
				TestEqual(TEXT("before the Bastion: a wall has its base health"), Wall->GetMaxHealth(), WallBase);
				ApplyBastion(*this, Board);
				TestEqual(TEXT("after the Bastion: the seat's wall has 25 % more health (base x 1.25)"), Wall->GetMaxHealth(), WallBase * 125 / 100);
				TestEqual(TEXT("another seat's wall keeps its base health"), OtherSeatWall->GetMaxHealth(), WallBase);
				TestEqual(TEXT("a house of the seat is neither a wall nor a tower: base health"), House->GetMaxHealth(), HouseBase);
			}
		}
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLDawnBastionTowerHealTest, "HeroesOfLiberty.Dawn.BastionTowerHeal", UE::HeroesOfLiberty::Tests::DawnBastion::Flags)

bool FHOLDawnBastionTowerHealTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::DawnBastion;
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	AHOLGameState* GameState = World->SpawnActor<AHOLGameState>();
	World->SetGameState(GameState);
	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
	UHOLSpecializationSubsystem* Board = UHOLSpecializationSubsystem::Find(World);
	if (TestNotNull(TEXT("game state"), GameState) && TestNotNull(TEXT("units"), Units) && TestNotNull(TEXT("simulation"), Simulation)
		&& TestNotNull(TEXT("entities"), EntitySubsystem) && TestNotNull(TEXT("the script board"), Board))
	{
		AHOLBuilding* Tower = World->SpawnActor<AHOLBuilding>(FVector(0., 0., 0.), FRotator::ZeroRotator);
		if (TestNotNull(TEXT("a tower"), Tower))
		{
			Tower->Setup(FName(TEXT("StoneTower")), 0, 0);
			TSharedPtr<FMassEntityManager> EntityManager = EntitySubsystem->GetMutableEntityManager().AsShared();
			UHOLHealProcessor* Heal = NewObject<UHOLHealProcessor>(Simulation);
			Heal->CallInitialize(Simulation, EntityManager.ToSharedRef());
			const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
			int64 Step = 0;
			const auto RunStep = [Simulation, Heal, &EntityManager, StepSeconds, &Step]
			{
				++Step;
				Simulation->GetOnStepStarted().Broadcast(Step);
				FMassProcessingContext ProcessingContext(EntityManager, StepSeconds);
				UE::Mass::Executor::Run(*Heal, ProcessingContext);
				Simulation->GetOnStepEnded().Broadcast(Step);
			};
			const uint32 Near = Place(Units, FName(TEXT("Spearman")), 0, FVector(1000., 0., 0.));
			const uint32 Far = Place(Units, FName(TEXT("Spearman")), 0, FVector(2000., 0., 0.));
			const FMassEntityHandle NearEntity = Near != 0 ? Units->FindEntity(Near) : FMassEntityHandle();
			const FMassEntityHandle FarEntity = Far != 0 ? Units->FindEntity(Far) : FMassEntityHandle();
			FHOLUnitStateFragment* NearState = NearEntity.IsSet() ? EntityManager->GetFragmentDataPtr<FHOLUnitStateFragment>(NearEntity) : nullptr;
			FHOLUnitStateFragment* FarState = FarEntity.IsSet() ? EntityManager->GetFragmentDataPtr<FHOLUnitStateFragment>(FarEntity) : nullptr;
			if (TestTrue(TEXT("a Spearman 10 m and another 20 m from the tower"), NearState != nullptr && FarState != nullptr))
			{
				constexpr float Wounded = 1.f;
				constexpr int32 MeasuredSteps = 20;
				const auto GainOver = [&](FHOLUnitStateFragment* State)
				{
					State->CurrentHealth = Wounded;
					for (int32 Index = 0; Index < MeasuredSteps; ++Index)
					{
						RunStep();
					}
					const float Gained = State->CurrentHealth - Wounded;
					State->CurrentHealth = Wounded;
					return Gained;
				};
				NearState->CurrentHealth = Wounded;
				FarState->CurrentHealth = Wounded;
				TestEqual(TEXT("before the Bastion the tower heals nobody"), GainOver(NearState), 0.f, 0.0001f);
				ApplyBastion(*this, Board);
				NearState->CurrentHealth = Wounded;
				FarState->CurrentHealth = Wounded;
				for (int32 Index = 0; Index < MeasuredSteps; ++Index)
				{
					RunStep();
				}
				const float NearGain = NearState->CurrentHealth - Wounded;
				const float FarGain = FarState->CurrentHealth - Wounded;
				// 2 hit points per second over MeasuredSteps steps of StepSeconds (GDD, D944 Q2 = B); the ally 20 m away is outside the 15 m radius.
				TestEqual(TEXT("an ally 10 m from a blessed tower gains 2 hit points per second"), NearGain, 2.f * MeasuredSteps * StepSeconds, 0.01f);
				TestEqual(TEXT("an ally 20 m away is out of the 15 m radius: no heal"), FarGain, 0.f, 0.0001f);
			}
		}
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
