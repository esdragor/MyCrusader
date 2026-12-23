// Copyright Epic Games, Inc. All Rights Reserved.

#include "Engine/Engine.h"
#include "Engine/World.h"
#include "HAL/IConsoleManager.h"
#include "MassEntitySubsystem.h"
#include "MassExecutor.h"
#include "MassProcessingContext.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLCombatProcessor.h"
#include "Simulation/HOLHeroAbilityRules.h"
#include "Simulation/HOLMoraleProcessor.h"
#include "Simulation/HOLMoraleRules.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"

#if WITH_DEV_AUTOMATION_TESTS

// CELEBORN-1046 (D36, D371): the "Dernier Rempart" floor of the Paladin-Commander's ultimate, in the REAL damage chain: a Spearman of slot 1 strikes a Man-at-arms of slot 0 through
// UHOLCombatProcessor; the Man-at-arms has a few HP only, so the first blow would kill it. Protected (the effect of HOLMorale::LastBulwarkEffectId posed with HOLMorale::Apply, as the kit will),
// it stays alive at the floor; unprotected, it dies. The expected health is CALCULATED by the rule (HOLMorale::FloorCappedDamage), never typed.
namespace UE::HeroesOfLiberty::Tests::LastBulwark
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;
	constexpr float VictimHealth = 3.f;

	struct FRun
	{
		bool bValid = false;
		bool bPosed = false;
		bool bAlive = false;
		float Health = 0.f;
	};

	// One fight of ten seconds; the victim carries the Dernier Rempart effect when bProtected.
	FRun Fight(FAutomationTestBase& Test, const bool bProtected)
	{
		FRun Result;
		IConsoleVariable* CombatEnabled = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Combat.Enabled"));
		if (!Test.TestNotNull(TEXT("hol.Combat.Enabled"), CombatEnabled))
		{
			return Result;
		}
		const int32 FormerEnabled = CombatEnabled->GetInt();
		CombatEnabled->Set(1, ECVF_SetByCode);

		UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
		FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
		Context.SetCurrentWorld(World);
		World->InitializeActorsForPlay(FURL());

		UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
		UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>();
		UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
		if (Test.TestNotNull(TEXT("units"), Units) && Test.TestNotNull(TEXT("simulation"), Simulation) && Test.TestNotNull(TEXT("entities"), EntitySubsystem))
		{
			TSharedPtr<FMassEntityManager> EntityManager = EntitySubsystem->GetMutableEntityManager().AsShared();
			UHOLCombatProcessor* Combat = NewObject<UHOLCombatProcessor>(Simulation);
			Combat->CallInitialize(Simulation, EntityManager.ToSharedRef());
			const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
			int64 Step = 0;
			const auto RunStep = [Simulation, Units, Combat, &EntityManager, StepSeconds, &Step]
			{
				++Step;
				Simulation->GetOnStepStarted().Broadcast(Step);
				Units->ServeBirthRequests();
				FMassProcessingContext ProcessingContext(EntityManager, StepSeconds);
				UE::Mass::Executor::Run(*Combat, ProcessingContext);
				Units->FlushDestructions();
				Simulation->GetOnStepEnded().Broadcast(Step);
			};
			// Born again until its identifier is a multiple of 4 (one search step of 4), as HeroesOfLiberty.Morale.MoraleDealtPercentRaisesDamage.
			const auto Place = [Units](const FName Type, const int32 Owner, const FVector& Location)
			{
				for (int32 Attempt = 0; Attempt < 8; ++Attempt)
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
					uint32 Born = 0;
					for (const uint32 Id : After)
					{
						Born = Before.Contains(Id) ? Born : Id;
					}
					if (Born == 0 || Born % 4 == 0)
					{
						return Born;
					}
					const uint32 Again[] = { Born };
					Units->RequestDestroyUnits(Again);
					Units->FlushDestructions();
				}
				return 0u;
			};
			const auto StateOf = [Units, &EntityManager](const uint32 Id)
			{
				const FMassEntityHandle Entity = Id != 0 ? Units->FindEntity(Id) : FMassEntityHandle();
				return Entity.IsSet() ? EntityManager->GetFragmentDataPtr<FHOLUnitStateFragment>(Entity) : nullptr;
			};

			const uint32 Victim = Place(FName(TEXT("ManAtArms")), 0, FVector(300.0, 0.0, 0.0));
			const uint32 Striker = Place(FName(TEXT("Spearman")), 1, FVector(400.0, 0.0, 0.0));
			FHOLUnitStateFragment* VictimState = StateOf(Victim);
			FHOLUnitStateFragment* StrikerState = StateOf(Striker);
			const FMassEntityHandle VictimEntity = Victim != 0 ? Units->FindEntity(Victim) : FMassEntityHandle();
			FHOLMoraleFragment* VictimMorale = VictimEntity.IsSet() ? EntityManager->GetFragmentDataPtr<FHOLMoraleFragment>(VictimEntity) : nullptr;
			if (Test.TestTrue(TEXT("a Man-at-arms of slot 0 with its morale fragment, a Spearman of slot 1"), VictimState && StrikerState && VictimMorale))
			{
				VictimState->CurrentHealth = VictimHealth;
				StrikerState->CurrentHealth = 100000.f;
				if (bProtected)
				{
					// The effect lasts longer than the fight (the morale processor is not run here: only the combat reads the fragment).
					HOLMorale::Apply(VictimMorale->State, HOLMorale::MakeEffect(HOLMorale::LastBulwarkEffectId, 0, 0, 0, 100000, false));
					Result.bPosed = HOLMorale::Has(VictimMorale->State, HOLMorale::LastBulwarkEffectId);
				}
				for (int32 Steps = 0; Steps < FMath::CeilToInt(10.f / StepSeconds); ++Steps)
				{
					RunStep();
				}
				const FHOLUnitStateFragment* After = StateOf(Victim);
				Result.bAlive = After && After->CurrentHealth > 0.f;
				Result.Health = After ? After->CurrentHealth : 0.f;
				Result.bValid = true;
			}
		}

		CombatEnabled->Set(FormerEnabled, ECVF_SetByCode);
		GEngine->DestroyWorldContext(World);
		World->DestroyWorld(false);
		return Result;
	}
}

// RED while the combat ignores the effect: a Man-at-arms under Dernier Rempart, struck by a Spearman for ten seconds, dies like any other.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLLastBulwarkFloorChainTest, "HeroesOfLiberty.LastBulwark.FloorChain", UE::HeroesOfLiberty::Tests::LastBulwark::Flags)

bool FHOLLastBulwarkFloorChainTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::LastBulwark;
	// The rule says what is left: the whole health but the floor.
	HOLMorale::FHOLMoraleState Protected;
	HOLMorale::Apply(Protected, HOLMorale::MakeEffect(HOLMorale::LastBulwarkEffectId, 0, 0, 0, 100000, false));
	TestTrue(TEXT("the effect without any lever is posed (Dernier Rempart names a protection, not a percent)"), HOLMorale::Has(Protected, HOLMorale::LastBulwarkEffectId));
	const float ExpectedHealth = VictimHealth - HOLMorale::FloorCappedDamage(Protected, VictimHealth, 1000000.f);

	const FRun Plain = Fight(*this, false);
	const FRun Rampart = Fight(*this, true);
	if (TestTrue(TEXT("both fights ran"), Plain.bValid && Rampart.bValid))
	{
		TestFalse(TEXT("without the effect the Man-at-arms dies (the blow is the control)"), Plain.bAlive);
		TestTrue(TEXT("the effect was posed on the victim"), Rampart.bPosed);
		TestTrue(TEXT("under Dernier Rempart the Man-at-arms is still alive after ten seconds of blows"), Rampart.bAlive);
		TestEqual(TEXT("its health is the rule's floor"), Rampart.Health, ExpectedHealth, 0.001f);
	}
	return true;
}

// The pure rule: the blow is cut to what leaves the unit at the floor; nothing for a unit at the floor; the whole blow for a dead or an unprotected unit.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLLastBulwarkFloorRuleTest, "HeroesOfLiberty.LastBulwark.FloorRule", UE::HeroesOfLiberty::Tests::LastBulwark::Flags)

bool FHOLLastBulwarkFloorRuleTest::RunTest(const FString& Parameters)
{
	HOLMorale::FHOLMoraleState Protected;
	HOLMorale::Apply(Protected, HOLMorale::MakeEffect(HOLMorale::LastBulwarkEffectId, 0, 0, 0, 100000, false));
	const HOLMorale::FHOLMoraleState Bare;
	const float Floor = HOLMorale::LastBulwarkFloorHealth;

	TestEqual(TEXT("a blow that leaves the unit above the floor is whole"), HOLMorale::FloorCappedDamage(Protected, 10.f, 4.f), 4.f);
	TestEqual(TEXT("a lethal blow is cut to what leaves the floor"), HOLMorale::FloorCappedDamage(Protected, 10.f, 50.f), 10.f - Floor);
	TestEqual(TEXT("a blow that exactly reaches the floor is whole"), HOLMorale::FloorCappedDamage(Protected, 10.f, 10.f - Floor), 10.f - Floor);
	TestEqual(TEXT("a unit at the floor takes nothing"), HOLMorale::FloorCappedDamage(Protected, Floor, 5.f), 0.f);
	TestEqual(TEXT("a unit under the floor (already hurt below it) takes nothing more"), HOLMorale::FloorCappedDamage(Protected, 0.5f, 5.f), 0.f);
	TestEqual(TEXT("a dead unit takes the whole blow (it is not saved)"), HOLMorale::FloorCappedDamage(Protected, 0.f, 5.f), 5.f);
	TestEqual(TEXT("a unit without the effect takes the whole blow"), HOLMorale::FloorCappedDamage(Bare, 10.f, 50.f), 50.f);
	TestEqual(TEXT("no blow, no damage"), HOLMorale::FloorCappedDamage(Protected, 10.f, 0.f), 0.f);
	return true;
}

// CELEBORN-0900 (D1090): the END HEAL. The pure rule on the real morale effect (HOLMorale::Apply, HOLMorale::Tick): the unit takes 40 under the effect, the step the effect is gone it recovers
// the rule's share of it; the expected heal is CALCULATED from the damage and the share (GetLastBulwarkHealPercent), never typed.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLLastBulwarkEndHealRuleTest, "HeroesOfLiberty.LastBulwark.EndHealRule", UE::HeroesOfLiberty::Tests::LastBulwark::Flags)

bool FHOLLastBulwarkEndHealRuleTest::RunTest(const FString& Parameters)
{
	const int32 Percent = HOLHeroAbility::GetLastBulwarkHealPercent();
	TestTrue(TEXT("the end heal is a real share"), Percent > 0 && Percent <= 100);
	HOLMorale::FHOLMoraleState State;
	HOLMorale::FHOLLastBulwarkLedger Ledger;
	HOLMorale::Apply(State, HOLMorale::MakeEffect(HOLMorale::LastBulwarkEffectId, 0, 0, 0, 3000, false));
	TestEqual(TEXT("the effect is posed: nothing to give back yet"), HOLMorale::StepLastBulwarkLedger(Ledger, State, 100.f, Percent), 0.f);
	TestEqual(TEXT("a unit that took 40 is not healed while the effect runs"), HOLMorale::StepLastBulwarkLedger(Ledger, State, 60.f, Percent), 0.f);
	HOLMorale::Tick(State, 3000);
	TestFalse(TEXT("the effect is gone after its duration"), HOLMorale::Has(State, HOLMorale::LastBulwarkEffectId));
	const float Heal = HOLMorale::StepLastBulwarkLedger(Ledger, State, 60.f, Percent);
	TestEqual(TEXT("the step the effect ends the unit recovers the share of the 40 it took"), Heal, 40.f * static_cast<float>(Percent) / 100.f, 0.001f);
	TestEqual(TEXT("the heal is given once"), HOLMorale::StepLastBulwarkLedger(Ledger, State, 60.f + Heal, Percent), 0.f);

	// A unit that took nothing, a unit that died, a unit that never carried the effect: nothing.
	HOLMorale::FHOLMoraleState Fresh;
	HOLMorale::FHOLLastBulwarkLedger FreshLedger;
	HOLMorale::Apply(Fresh, HOLMorale::MakeEffect(HOLMorale::LastBulwarkEffectId, 0, 0, 0, 1000, false));
	HOLMorale::StepLastBulwarkLedger(FreshLedger, Fresh, 100.f, Percent);
	HOLMorale::Tick(Fresh, 1000);
	TestEqual(TEXT("a unit that took no damage recovers nothing"), HOLMorale::StepLastBulwarkLedger(FreshLedger, Fresh, 100.f, Percent), 0.f);
	HOLMorale::FHOLMoraleState Dying;
	HOLMorale::FHOLLastBulwarkLedger DyingLedger;
	HOLMorale::Apply(Dying, HOLMorale::MakeEffect(HOLMorale::LastBulwarkEffectId, 0, 0, 0, 1000, false));
	HOLMorale::StepLastBulwarkLedger(DyingLedger, Dying, 100.f, Percent);
	HOLMorale::StepLastBulwarkLedger(DyingLedger, Dying, 1.f, Percent);
	HOLMorale::Tick(Dying, 1000);
	TestEqual(TEXT("a dead unit recovers nothing"), HOLMorale::StepLastBulwarkLedger(DyingLedger, Dying, 0.f, Percent), 0.f);
	HOLMorale::FHOLMoraleState Bare;
	HOLMorale::FHOLLastBulwarkLedger BareLedger;
	TestEqual(TEXT("a unit that never carried the effect recovers nothing"), HOLMorale::StepLastBulwarkLedger(BareLedger, Bare, 50.f, Percent), 0.f);
	return true;
}

// CELEBORN-0900: the SAME heal through the REAL morale processor (the caller the rule never had): a Man-at-arms carries the effect, loses 20 health between two steps, and once the effect ends the
// processor gives back the rule's share into its CurrentHealth. Expected value computed from the loss and the share.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLLastBulwarkEndHealChainTest, "HeroesOfLiberty.LastBulwark.EndHealChain", UE::HeroesOfLiberty::Tests::LastBulwark::Flags)

bool FHOLLastBulwarkEndHealChainTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
	if (TestNotNull(TEXT("units"), Units) && TestNotNull(TEXT("simulation"), Simulation) && TestNotNull(TEXT("entities"), EntitySubsystem))
	{
		TSharedPtr<FMassEntityManager> EntityManager = EntitySubsystem->GetMutableEntityManager().AsShared();
		UHOLMoraleProcessor* Morale = NewObject<UHOLMoraleProcessor>(Simulation);
		Morale->CallInitialize(Simulation, EntityManager.ToSharedRef());
		const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
		const auto RunStep = [Units, Morale, &EntityManager, StepSeconds]
		{
			Units->ServeBirthRequests();
			FMassProcessingContext ProcessingContext(EntityManager, StepSeconds);
			UE::Mass::Executor::Run(*Morale, ProcessingContext);
		};
		TArray<uint32> Before;
		Units->GetAllUnitIds(Before);
		FHOLUnitSpawnRequest Request;
		Request.TypeName = FName(TEXT("ManAtArms"));
		Request.Count = 1;
		Request.OwnerPlayer = 0;
		Request.Center = FVector(300.0, 0.0, 0.0);
		Units->RequestUnits(Request);
		Units->ServeBirthRequests();
		TArray<uint32> After;
		Units->GetAllUnitIds(After);
		uint32 Born = 0;
		for (const uint32 Id : After)
		{
			Born = Before.Contains(Id) ? Born : Id;
		}
		const FMassEntityHandle Entity = Born != 0 ? Units->FindEntity(Born) : FMassEntityHandle();
		FHOLUnitStateFragment* State = Entity.IsSet() ? EntityManager->GetFragmentDataPtr<FHOLUnitStateFragment>(Entity) : nullptr;
		FHOLMoraleFragment* Fragment = Entity.IsSet() ? EntityManager->GetFragmentDataPtr<FHOLMoraleFragment>(Entity) : nullptr;
		if (TestTrue(TEXT("a Man-at-arms of slot 0 with its morale fragment"), State && Fragment))
		{
			constexpr float StartHealth = 60.f;
			constexpr float Loss = 20.f;
			const int32 Percent = HOLHeroAbility::GetLastBulwarkHealPercent();
			State->CurrentHealth = StartHealth;
			HOLMorale::Apply(Fragment->State, HOLMorale::MakeEffect(HOLMorale::LastBulwarkEffectId, 0, 0, 0, FMath::CeilToInt(StepSeconds * 3000.f), false)); // three steps
			RunStep(); // the processor sees the unit under the effect at its full health
			State->CurrentHealth = StartHealth - Loss; // the blow
			for (int32 Steps = 0; Steps < 6; ++Steps)
			{
				RunStep();
			}
			TestFalse(TEXT("the effect has ended"), HOLMorale::Has(Fragment->State, HOLMorale::LastBulwarkEffectId));
			TestEqual(TEXT("the processor gave back the rule's share of the 20 the unit lost"), State->CurrentHealth, StartHealth - Loss + Loss * static_cast<float>(Percent) / 100.f, 0.001f);
		}
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
