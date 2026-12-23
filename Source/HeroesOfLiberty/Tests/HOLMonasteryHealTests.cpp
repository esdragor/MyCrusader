// Copyright Epic Games, Inc. All Rights Reserved.

#include "Engine/Engine.h"
#include "Engine/World.h"
#include "HAL/IConsoleManager.h"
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

// SAURON-1345 (D1058 Q2 = A, prio:43): the Monastere (tier 2 option hol.Honor.MonasteryOption of the Dawn) makes the Luminous Monks heal
// hol.Honor.MonasteryHealPercent (25) % more hit points. Through the real heal processor, the real unit table and the real specialization board:
// the same Monk heals the same wounded Spearman for the same steps, first while the seat has NOT applied the Monastere (the option cvar at -1),
// then once it has (the option cvar at the option the seat applied). The ratio of the two heals is calculated from the health the fragment really
// gained, never a constant: 1.25 at the default percent, 1.00 at percent 0 (as before).
namespace UE::HeroesOfLiberty::Tests::MonasteryHeal
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;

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
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLMonasteryHealTest, "HeroesOfLiberty.Monk.MonasteryHeal", UE::HeroesOfLiberty::Tests::MonasteryHeal::Flags)

bool FHOLMonasteryHealTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::MonasteryHeal;
	IConsoleVariable* MonasteryOption = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Honor.MonasteryOption"));
	IConsoleVariable* MonasteryPercent = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Honor.MonasteryHealPercent"));
	if (!TestNotNull(TEXT("hol.Honor.MonasteryOption"), MonasteryOption) || !TestNotNull(TEXT("hol.Honor.MonasteryHealPercent"), MonasteryPercent))
	{
		return false;
	}
	const int32 FormerOption = MonasteryOption->GetInt();
	const int32 FormerPercent = MonasteryPercent->GetInt();
	constexpr int32 AppliedOption = 0;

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
		// Seat 0: tier 1 (option 0), then the Monastere at tier 2 (the option it applied), both countdowns ended.
		MonasteryOption->Set(AppliedOption, ECVF_SetByCode);
		// GALADRIEL-1800: tier 1 through the Field Chapel (option 1); the Bastion (option 0) has no effect yet and is not started.
		TestEqual(TEXT("tier 1 starts"), Board->StartNow(0, 1, 1, 2, true), 0);
		Board->AdvanceNow(0, 30000, true);
		TestEqual(TEXT("the Monastere starts at tier 2"), Board->StartNow(0, 2, AppliedOption, 2, true), 0);
		Board->AdvanceNow(0, 45000, true);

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
		const uint32 Patient = Place(Units, FName(TEXT("Spearman")), 0, FVector(150., 0., 0.));
		const uint32 Monk = Place(Units, FName(TEXT("Monk")), 0, FVector(75., 0., 0.));
		const FMassEntityHandle PatientEntity = Patient != 0 ? Units->FindEntity(Patient) : FMassEntityHandle();
		FHOLUnitStateFragment* State = PatientEntity.IsSet() ? EntityManager->GetFragmentDataPtr<FHOLUnitStateFragment>(PatientEntity) : nullptr;
		if (TestTrue(TEXT("a Spearman and a Monk born"), Monk != 0 && State != nullptr))
		{
			constexpr float Wounded = 1.f;
			constexpr int32 MeasuredSteps = 10;
			// Warm up (the Monk picks its target, keeps it), then measure the health gained over MeasuredSteps steps at the given option / percent.
			const auto HealedOver = [&](const int32 Option, const int32 Percent)
			{
				MonasteryOption->Set(Option, ECVF_SetByCode);
				MonasteryPercent->Set(Percent, ECVF_SetByCode);
				State->CurrentHealth = Wounded;
				for (int32 Index = 0; Index < MeasuredSteps; ++Index)
				{
					RunStep();
				}
				const float Gained = State->CurrentHealth - Wounded;
				State->CurrentHealth = Wounded;
				return Gained;
			};
			HealedOver(-1, 0);
			const float Base = HealedOver(-1, 25);
			const float WithMonastery = HealedOver(AppliedOption, 25);
			const float WithoutPercent = HealedOver(AppliedOption, 0);
			if (TestTrue(*FString::Printf(TEXT("the Monk heals the wounded Spearman without the Monastere (%.3f hit points)"), Base), Base > 0.f))
			{
				TestEqual(TEXT("a seat that did NOT apply the Monastere heals at the base rate, whatever the percent"), Base,
					HealedOver(-1, 0), 0.0001f);
				TestEqual(TEXT("the Monastere: +25 % of hit points healed by the Monk (ratio of the two heals)"), WithMonastery / Base, 1.25f, 0.01f);
				TestEqual(TEXT("the Monastere with hol.Honor.MonasteryHealPercent 0 heals as before (ratio of the two heals)"), WithoutPercent / Base, 1.0f, 0.01f);
			}
		}
	}
	MonasteryOption->Set(FormerOption, ECVF_SetByCode);
	MonasteryPercent->Set(FormerPercent, ECVF_SetByCode);
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
