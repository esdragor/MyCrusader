// Copyright Epic Games, Inc. All Rights Reserved.

#include "Engine/Engine.h"
#include "Engine/World.h"
#include "MassCommonFragments.h"
#include "MassEntityManager.h"
#include "MassEntitySubsystem.h"
#include "MassExecutor.h"
#include "MassProcessingContext.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLTrapBoard.h"
#include "Simulation/HOLTrapProcessor.h"
#include "Simulation/HOLUnitSubsystem.h"

#if WITH_DEV_AUTOMATION_TESTS

// SAURON-1435d (D838: tests of the Mass side stay in C++): the REAL chain of the Shadow Circle trap (D159). The trap entity, the units, the
// Mass processor and the SCRIPT board (HOLTrapRules.as through UHOLTrapBoard) all run; the expected values are read back from the entities and
// the processor's own records, never typed from the answer.
namespace UE::HeroesOfLiberty::Tests::TrapProcessor
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;

	struct FWorld
	{
		UWorld* World = nullptr;

		FWorld()
		{
			World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
			FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
			Context.SetCurrentWorld(World);
			World->InitializeActorsForPlay(FURL());
		}

		~FWorld()
		{
			GEngine->DestroyWorldContext(World);
			World->DestroyWorld(false);
		}
	};
}

// D159: a worker never triggers a trap; an enemy fighting unit does, the alert lasts AlertMs, then ONLY the units still in the zone are hit
// (never the worker), the trap is spent, and a unit just hit is immune to the next trap (D37).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLTrapProcessorAlertThenHitTest, "HeroesOfLiberty.Trap.AlertThenHit", UE::HeroesOfLiberty::Tests::TrapProcessor::Flags)

bool FHOLTrapProcessorAlertThenHitTest::RunTest(const FString& Parameters)
{
	UE::HeroesOfLiberty::Tests::TrapProcessor::FWorld Fixture;
	UWorld* World = Fixture.World;
	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
	if (!TestNotNull(TEXT("units"), Units) || !TestNotNull(TEXT("simulation"), Simulation) || !TestNotNull(TEXT("entities"), EntitySubsystem)
		|| !TestNotNull(TEXT("the script trap board"), UHOLTrapBoard::Find(World)))
	{
		return false;
	}
	TSharedPtr<FMassEntityManager> EntityManager = EntitySubsystem->GetMutableEntityManager().AsShared();
	UHOLTrapProcessor* Processor = NewObject<UHOLTrapProcessor>(Simulation);
	Processor->CallInitialize(Simulation, EntityManager.ToSharedRef());
	Processor->Values.AlertMs = 1000;
	Processor->Values.RadiusCm = 800;
	Processor->Values.MaxActivePerTrapper = 3;
	Processor->Values.ImmunityMs = 60000;
	Processor->Values.SlowPercent = 40;
	const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
	int64 Step = 0;
	const auto RunSteps = [&](const int32 Count)
	{
		for (int32 Index = 0; Index < Count; ++Index)
		{
			++Step;
			Simulation->GetOnStepStarted().Broadcast(Step);
			Units->ServeBirthRequests();
			FMassProcessingContext ProcessingContext(EntityManager, StepSeconds);
			UE::Mass::Executor::Run(*Processor, ProcessingContext);
			Units->FlushDestructions();
			Simulation->GetOnStepEnded().Broadcast(Step);
		}
	};
	const auto Place = [Units](const FName Type, const int32 Owner, const FVector& Location)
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
		return Born;
	};
	const auto AlertEnds = [&](const FMassEntityHandle Trap)
	{
		const FHOLTrapFragment* Fragment = EntityManager->GetFragmentDataPtr<FHOLTrapFragment>(Trap);
		return Fragment ? Fragment->AlertEndsMs : -2;
	};
	const auto IsSpent = [&](const FMassEntityHandle Trap)
	{
		const FHOLTrapFragment* Fragment = EntityManager->GetFragmentDataPtr<FHOLTrapFragment>(Trap);
		return Fragment && Fragment->bSpent;
	};

	// Trap of slot 0 at the origin; an enemy Peasant (worker, slot 1) alone beside it.
	const FMassEntityHandle TrapA = UHOLTrapProcessor::SpawnTrap(*EntityManager, 0, FVector(0.0, 0.0, 0.0));
	const uint32 Worker = Place(FName(TEXT("Peasant")), 1, FVector(100.0, 0.0, 0.0));
	if (!TestTrue(TEXT("the trap and the worker exist"), EntityManager->IsEntityValid(TrapA) && Worker != 0))
	{
		return false;
	}
	RunSteps(5);
	TestEqual(TEXT("a worker alone does not start the alert"), AlertEnds(TrapA), -1);
	TestEqual(TEXT("no hit yet"), Processor->Hits.Num(), 0);

	// An enemy Spearman steps in: the alert starts at once, the hit comes only when it is over.
	const uint32 Fighter = Place(FName(TEXT("Spearman")), 1, FVector(150.0, 0.0, 0.0));
	if (!TestTrue(TEXT("the fighter is born"), Fighter != 0))
	{
		return false;
	}
	const int64 StartStep = Step + 1;
	RunSteps(1);
	TestTrue(TEXT("the alert started when the fighter stepped in"), AlertEnds(TrapA) >= 0);
	TestEqual(TEXT("the alert is not a hit"), Processor->Hits.Num(), 0);
	int64 HitStep = INDEX_NONE;
	for (int32 Guard = 0; Guard < 400 && HitStep == INDEX_NONE; ++Guard)
	{
		RunSteps(1);
		HitStep = Processor->Hits.Num() > 0 ? Step : INDEX_NONE;
	}
	if (!TestTrue(TEXT("the trap hit after its alert"), HitStep != INDEX_NONE))
	{
		return false;
	}
	const double ElapsedMs = static_cast<double>(HitStep - StartStep) * StepSeconds * 1000.0;
	TestTrue(*FString::Printf(TEXT("the hit came no sooner than the alert (%.0f ms)"), ElapsedMs), ElapsedMs >= Processor->Values.AlertMs);
	TestTrue(TEXT("the trap is spent after its hit"), IsSpent(TrapA));
	int32 FighterHits = 0;
	int32 WorkerHits = 0;
	for (const FHOLTrapHitRecord& Hit : Processor->Hits)
	{
		FighterHits += Hit.UnitId == static_cast<int32>(Fighter) ? 1 : 0;
		WorkerHits += Hit.UnitId == static_cast<int32>(Worker) ? 1 : 0;
	}
	TestEqual(TEXT("the fighter is hit once"), FighterHits, 1);
	TestEqual(TEXT("the worker is never hit"), WorkerHits, 0);
	TestEqual(TEXT("the hit carries the table's slow"), Processor->Hits.Num() > 0 ? Processor->Hits[0].SlowPercent : -1, Processor->Values.SlowPercent);

	// D37: a second trap on the same spot, the fighter still there and now immune: its alert starts, nobody is hit.
	const int32 HitsBefore = Processor->Hits.Num();
	const FMassEntityHandle TrapB = UHOLTrapProcessor::SpawnTrap(*EntityManager, 0, FVector(0.0, 0.0, 0.0));
	const int32 AlertSteps = FMath::CeilToInt(static_cast<float>(Processor->Values.AlertMs) / (StepSeconds * 1000.f)) + 3;
	RunSteps(AlertSteps);
	TestTrue(TEXT("the second trap's alert started"), AlertEnds(TrapB) >= 0);
	TestTrue(TEXT("the second trap closed"), IsSpent(TrapB));
	TestEqual(TEXT("the immune fighter is not hit again"), Processor->Hits.Num(), HitsBefore);
	return true;
}

// SAURON-0953a (RESTE 1 of SAURON-1435e): the hits of a trap are APPLIED in the game. The fighter hit by the trap walks at the table's
// share (the trap's own multiplier, kept apart from ZoneSpeedPercent), is revealed, and loses health to the poison without dying; each effect
// ends with its duration. Every expected value is read back from the entities and the processor's records.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLTrapProcessorHitsAppliedTest, "HeroesOfLiberty.Trap.HitsApplied", UE::HeroesOfLiberty::Tests::TrapProcessor::Flags)

bool FHOLTrapProcessorHitsAppliedTest::RunTest(const FString& Parameters)
{
	UE::HeroesOfLiberty::Tests::TrapProcessor::FWorld Fixture;
	UWorld* World = Fixture.World;
	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
	if (!TestNotNull(TEXT("units"), Units) || !TestNotNull(TEXT("simulation"), Simulation) || !TestNotNull(TEXT("entities"), EntitySubsystem)
		|| !TestNotNull(TEXT("the script trap board"), UHOLTrapBoard::Find(World)))
	{
		return false;
	}
	TSharedPtr<FMassEntityManager> EntityManager = EntitySubsystem->GetMutableEntityManager().AsShared();
	UHOLTrapProcessor* Processor = NewObject<UHOLTrapProcessor>(Simulation);
	Processor->CallInitialize(Simulation, EntityManager.ToSharedRef());
	Processor->Values.AlertMs = 1000;
	Processor->Values.RadiusCm = 800;
	Processor->Values.MaxActivePerTrapper = 3;
	Processor->Values.ImmunityMs = 60000;
	Processor->Values.SlowPercent = 40;
	Processor->Values.SlowMs = 3000;
	Processor->Values.RevealMs = 3000;
	Processor->Values.PoisonMs = 3000;
	Processor->Values.PoisonDamage = 5;
	Processor->Values.PoisonTickMs = 500;
	const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
	const auto RunSteps = [&](const int32 Count)
	{
		static int64 Step = 0;
		for (int32 Index = 0; Index < Count; ++Index)
		{
			++Step;
			Simulation->GetOnStepStarted().Broadcast(Step);
			Units->ServeBirthRequests();
			FMassProcessingContext ProcessingContext(EntityManager, StepSeconds);
			UE::Mass::Executor::Run(*Processor, ProcessingContext);
			Units->FlushDestructions();
			Simulation->GetOnStepEnded().Broadcast(Step);
		}
	};
	const auto StepsFor = [StepSeconds](const int32 Ms)
	{
		return FMath::CeilToInt(static_cast<float>(Ms) / (StepSeconds * 1000.f)) + 2;
	};
	const FMassEntityHandle Trap = UHOLTrapProcessor::SpawnTrap(*EntityManager, 0, FVector(0.0, 0.0, 0.0));
	TArray<uint32> Before;
	Units->GetAllUnitIds(Before);
	FHOLUnitSpawnRequest Request;
	Request.TypeName = FName(TEXT("Spearman"));
	Request.Count = 1;
	Request.OwnerPlayer = 1;
	Request.Center = FVector(150.0, 0.0, 0.0);
	Units->RequestUnits(Request);
	Units->ServeBirthRequests();
	TArray<uint32> After;
	Units->GetAllUnitIds(After);
	uint32 Fighter = 0;
	for (const uint32 Id : After)
	{
		Fighter = Before.Contains(Id) ? Fighter : Id;
	}
	const FMassEntityHandle Entity = Fighter != 0 ? Units->FindEntity(Fighter) : FMassEntityHandle();
	if (!TestTrue(TEXT("the trap and the fighter exist"), EntityManager->IsEntityValid(Trap) && Entity.IsSet()))
	{
		return false;
	}
	const auto Combat = [&]() { return EntityManager->GetFragmentDataPtr<FHOLCombatFragment>(Entity); };
	const auto Health = [&]()
	{
		const FHOLUnitStateFragment* State = EntityManager->GetFragmentDataPtr<FHOLUnitStateFragment>(Entity);
		return State ? State->CurrentHealth : -1.f;
	};
	if (!TestNotNull(TEXT("the fighter has a combat fragment"), Combat()))
	{
		return false;
	}
	RunSteps(1);
	TestEqual(TEXT("before the hit the fighter walks at full speed"), static_cast<int32>(Combat()->TrapSpeedPercent), 100);
	for (int32 Guard = 0; Guard < 400 && Processor->Hits.Num() == 0; ++Guard)
	{
		RunSteps(1);
	}
	if (!TestTrue(TEXT("the trap hit the fighter"), Processor->Hits.Num() > 0))
	{
		return false;
	}
	const int32 SlowPercent = Processor->Hits[0].SlowPercent;
	const float HealthAtHit = Health();
	RunSteps(2);
	TestTrue(TEXT("the slow is applied: the trap's multiplier is below 100"), Combat()->TrapSpeedPercent < 100);
	TestEqual(TEXT("the slow is the hit's, as the rule gives it"), static_cast<int32>(Combat()->TrapSpeedPercent), 100 - SlowPercent);
	TestTrue(TEXT("the reveal is applied"), Combat()->bTrapRevealed);
	RunSteps(StepsFor(1200));
	const float HealthLater = Health();
	TestTrue(TEXT("the poison took health"), HealthLater < HealthAtHit);
	TestTrue(TEXT("the poison never kills (1 health kept)"), HealthLater >= 1.f);
	RunSteps(StepsFor(Processor->Values.SlowMs + Processor->Values.PoisonMs));
	TestEqual(TEXT("the slow ended with its duration"), static_cast<int32>(Combat()->TrapSpeedPercent), 100);
	TestFalse(TEXT("the reveal ended with its duration"), Combat()->bTrapRevealed);
	const float HealthEnd = Health();
	RunSteps(StepsFor(1500));
	TestEqual(TEXT("the poison ended: no more health lost"), Health(), HealthEnd);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
