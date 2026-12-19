// Copyright Epic Games, Inc. All Rights Reserved.

#include "Commands/HOLCommandSubsystem.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "MassEntitySubsystem.h"
#include "MassExecutor.h"
#include "MassProcessingContext.h"
#include "Match/HOLDiplomacyRules.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchConfig.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLHeroSubsystem.h"
#include "Simulation/HOLHeroXPRules.h"
#include "Simulation/HOLMoraleProcessor.h"
#include "Simulation/HOLMoraleRules.h"
#include "Simulation/HOLMoraleTableRows.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"

#if WITH_DEV_AUTOMATION_TESTS

namespace UE::HeroesOfLiberty::Tests::AlliedAura
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;
}

// CELEBORN-1915 (prio 53, Diplomacy D371): the aura effects of a hero (the Banner here, the same source list as the Dawn aura, the cry and the duel orders)
// reach the units of the owner's allies as the heal does (HOLHeal::IsAllyOf: the camp, or a mutual Ally stance in the Diplomacy mode), not the owner's units
// alone. Real chain: a Diplomacy launch, the stances ordered through the command subsystem, the banner planted by the real hero subsystem, the morale processor
// run; the expected effect is CALCULATED (MakeEffectFromRow(Banner) posed on an empty state). RED while the processor compares the owner alone.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLAlliedBannerReachesAlliesTest, "HeroesOfLiberty.Morale.BannerReachesAllies", UE::HeroesOfLiberty::Tests::AlliedAura::Flags)

bool FHOLAlliedBannerReachesAlliesTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::AlliedAura;
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	AHOLGameState* GameState = World->SpawnActor<AHOLGameState>();
	World->SetGameState(GameState);

	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>();
	UHOLHeroSubsystem* Heroes = World->GetSubsystem<UHOLHeroSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
	UHOLCommandSubsystem* Commands = World->GetSubsystem<UHOLCommandSubsystem>();
	if (TestNotNull(TEXT("game state"), GameState) && TestNotNull(TEXT("units"), Units) && TestNotNull(TEXT("simulation"), Simulation) && TestNotNull(TEXT("heroes"), Heroes)
		&& TestNotNull(TEXT("entities"), EntitySubsystem) && TestNotNull(TEXT("commands"), Commands))
	{
		Heroes->BindSteps();
		TSharedPtr<FMassEntityManager> EntityManager = EntitySubsystem->GetMutableEntityManager().AsShared();
		UHOLMoraleProcessor* Morale = NewObject<UHOLMoraleProcessor>(Simulation);
		Morale->CallInitialize(Simulation, EntityManager.ToSharedRef());
		const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
		int64 Step = 0;
		const auto RunStep = [Simulation, Units, Morale, &EntityManager, StepSeconds, &Step]
		{
			++Step;
			Simulation->GetOnStepStarted().Broadcast(Step);
			Units->ServeBirthRequests();
			FMassProcessingContext ProcessingContext(*EntityManager, StepSeconds);
			UE::Mass::Executor::Run(*Morale, ProcessingContext);
			Simulation->GetOnStepEnded().Broadcast(Step);
		};
		const auto Say = [Commands, &RunStep](const int32 From, const int32 To, const int32 Stance)
		{
			Commands->IssueDiplomacyOrder(From, EHOLDiplomacyOrderKind::Stance, To, Stance);
			RunStep();
		};
		const auto Spawn = [this, Units](const TCHAR* TypeName, const uint8 Owner, const double X, const double Y) -> FMassEntityHandle
		{
			TArray<uint32> Before;
			Units->GetAllUnitIds(Before);
			FHOLUnitSpawnRequest Request;
			Request.TypeName = FName(TypeName);
			Request.Count = 1;
			Request.OwnerPlayer = Owner;
			Request.Center = FVector(X, Y, 0.0);
			Units->RequestUnits(Request);
			Units->ServeBirthRequests();
			TArray<uint32> After;
			Units->GetAllUnitIds(After);
			uint32 Born = 0;
			for (const uint32 Id : After)
			{
				Born = Before.Contains(Id) ? Born : Id;
			}
			return TestTrue(TEXT("a unit was born"), Born != 0) ? Units->FindEntity(Born) : FMassEntityHandle();
		};
		const auto Read = [&EntityManager](const FMassEntityHandle Entity) -> const FHOLMoraleFragment*
		{
			return Entity.IsSet() ? EntityManager->GetFragmentDataPtr<FHOLMoraleFragment>(Entity) : nullptr;
		};

		// A Diplomacy launch: slots 0, 1 and 2 human, every lobby team set to 1 (the Diplomacy mode ignores the teams: only the stances make allies).
		FHOLMatchConfig Config = FHOLMatchConfig::MakeDefault();
		Config.Mode = EHOLMatchMode::Diplomacy;
		Config.Slots.SetNum(FHOLMatchConfig::MaxSlots);
		for (int32 Slot = 0; Slot < FHOLMatchConfig::MaxSlots; ++Slot)
		{
			Config.Slots[Slot].State = Slot < 3 ? EHOLSlotState::Human : EHOLSlotState::Closed;
			Config.Slots[Slot].Team = 1;
		}
		GameState->InitVictory(Config);
		RunStep();

		// The hero of slot 0 at the origin, his banner planted 16 m away at (1600, 0); the soldiers of slot 1 (to be an ally) and of slot 2 (never one) stand 10 m
		// from the banner, the own soldier of slot 0 too (the control: the owner is covered as ever).
		Spawn(TEXT("Hero"), 0, 0.0, 0.0);
		const FMassEntityHandle Own = Spawn(TEXT("ManAtArms"), 0, 2600.0, 0.0);
		const FMassEntityHandle Ally = Spawn(TEXT("ManAtArms"), 1, 2600.0, 0.0);
		const FMassEntityHandle Other = Spawn(TEXT("ManAtArms"), 2, 2600.0, 0.0);
		HOLMorale::FHOLMoraleState Expected;
		HOLMorale::Apply(Expected, HOLMorale::MakeEffectFromRow(HOLMoraleTableRows::HOLMoraleBanner));
		const int32 ExpectedTaken = HOLMorale::Total(Expected, HOLMorale::LeverTaken);
		TestTrue(TEXT("the Banner row gives a real lever"), ExpectedTaken > 0);

		Heroes->SetXP(0, HOLHeroXP::GetLevelXP(4));
		RunStep();
		if (TestTrue(TEXT("the banner planted 16 m from the hero"), Heroes->PlantBanner(0, FVector(1600.0, 0.0, 0.0)))
			&& TestTrue(TEXT("every unit carries the fragment"), Read(Own) && Read(Ally) && Read(Other)))
		{
			for (int32 Index = 0; Index < 2; ++Index)
			{
				RunStep();
			}
			TestEqual(TEXT("the owner's own soldier is covered (control)"), HOLMorale::Total(Read(Own)->State, HOLMorale::LeverTaken), ExpectedTaken);
			TestTrue(TEXT("at war: the soldier of slot 1 is not covered"), HOLMorale::IsEmpty(Read(Ally)->State));

			Say(0, 1, HOLDiplomacy::Ally);
			RunStep();
			TestTrue(TEXT("one side only says Ally: still not covered"), HOLMorale::IsEmpty(Read(Ally)->State));

			Say(1, 0, HOLDiplomacy::Ally);
			RunStep();
			TestEqual(TEXT("mutual allies: the soldier of slot 1 reads the Banner row's damage taken lever"), HOLMorale::Total(Read(Ally)->State, HOLMorale::LeverTaken), ExpectedTaken);
			TestEqual(TEXT("... laid once, never doubled"), Read(Ally)->State.Num, Expected.Num);
			TestTrue(TEXT("the soldier of slot 2 (no stance) is still not covered"), HOLMorale::IsEmpty(Read(Other)->State));

			Say(1, 0, HOLDiplomacy::Enemy);
			RunStep();
			TestTrue(TEXT("the break: the aura leaves the former ally at that step"), HOLMorale::IsEmpty(Read(Ally)->State));
		}
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
