// Copyright Epic Games, Inc. All Rights Reserved.

#include "Engine/Engine.h"
#include "Engine/World.h"
#include "MassEntityManager.h"
#include "MassEntitySubsystem.h"
#include "MassEntityView.h"
#include "MassExecutor.h"
#include "MassProcessingContext.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLCrusadePreacherProcessor.h"
#include "Simulation/HOLCrusadeSubsystem.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"

#if WITH_DEV_AUTOMATION_TESTS

// SAURON-0932c (D838: tests of the Mass side stay in C++): the target of the Templar call (D88) with its rally point (D96), and the Preacher's
// march (D135) told to the crusade subsystem by a Mass processor. The expected values are CALCULATED in the test by an independent loop or read
// back from the subsystem's own count, never typed from the answer.
namespace UE::HeroesOfLiberty::Tests::CrusadePreacher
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

// D96: the call gathers at the standing citadel NEAREST to its target (in the plane), else at the main centre.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeRallyNearestCitadelTest, "HeroesOfLiberty.Crusade.RallyNearestCitadel", UE::HeroesOfLiberty::Tests::CrusadePreacher::Flags)

bool FHOLCrusadeRallyNearestCitadelTest::RunTest(const FString& Parameters)
{
	const FVector MainCentre(-5000.0, -5000.0, 0.0);
	const FVector Target(4000.0, 3000.0, 0.0);
	// The third citadel is the nearest in the plane; the second is the nearest in 3D only if the height counted (it must not).
	const TArray<FVector> Citadels = { FVector(0.0, 0.0, 0.0), FVector(4000.0, 2000.0, 90000.0), FVector(3500.0, 3200.0, 0.0), FVector(-2000.0, 100.0, 0.0) };
	int32 Expected = INDEX_NONE;
	double Best = TNumericLimits<double>::Max();
	for (int32 Index = 0; Index < Citadels.Num(); ++Index)
	{
		const double Distance = FVector::DistSquared2D(Citadels[Index], Target);
		if (Distance < Best)
		{
			Best = Distance;
			Expected = Index;
		}
	}
	const UHOLCrusadeSubsystem::FRally Rally = UHOLCrusadeSubsystem::ChooseRally(Target, Citadels, MainCentre);
	TestTrue(TEXT("the rally is a citadel"), Rally.bCitadel);
	TestEqual(TEXT("the nearest citadel in the plane is chosen"), Rally.Citadel, Expected);
	TestTrue(TEXT("the rally point is that citadel's place"), Rally.Point.Equals(Citadels[FMath::Max(Expected, 0)]));

	const UHOLCrusadeSubsystem::FRally None = UHOLCrusadeSubsystem::ChooseRally(Target, TConstArrayView<FVector>(), MainCentre);
	TestFalse(TEXT("without a citadel the rally is not a citadel"), None.bCitadel);
	TestTrue(TEXT("without a citadel the rally is the main centre"), None.Point.Equals(MainCentre));
	return true;
}

// D88: the announced target of a slot is kept per slot.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeCallTargetKeptTest, "HeroesOfLiberty.Crusade.CallTargetKept", UE::HeroesOfLiberty::Tests::CrusadePreacher::Flags)

bool FHOLCrusadeCallTargetKeptTest::RunTest(const FString& Parameters)
{
	UE::HeroesOfLiberty::Tests::CrusadePreacher::FWorld Fixture;
	UHOLCrusadeSubsystem* Crusade = Fixture.World->GetSubsystem<UHOLCrusadeSubsystem>();
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade))
	{
		return false;
	}
	FVector Read = FVector::ZeroVector;
	TestFalse(TEXT("no target before the call is announced"), Crusade->GetCallTarget(0, Read));
	const FVector Target(1234.0, -567.0, 0.0);
	Crusade->SetCallTarget(0, Target);
	TestTrue(TEXT("the slot has a target after the announcement"), Crusade->GetCallTarget(0, Read));
	TestTrue(TEXT("the target read is the one announced"), Read.Equals(Target));
	TestFalse(TEXT("another slot has none"), Crusade->GetCallTarget(1, Read));
	return true;
}

// D135: the processor is in the simulation's configured list (Config\DefaultGame.ini), or it never runs.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadePreacherProcessorListedTest, "HeroesOfLiberty.Crusade.PreacherProcessorListed", UE::HeroesOfLiberty::Tests::CrusadePreacher::Flags)

bool FHOLCrusadePreacherProcessorListedTest::RunTest(const FString& Parameters)
{
	const UHOLSimulationSettings* Settings = GetDefault<UHOLSimulationSettings>();
	if (!TestNotNull(TEXT("the simulation settings"), Settings))
	{
		return true;
	}
	bool bListed = false;
	for (const TSubclassOf<UMassProcessor>& Entry : Settings->SimulationProcessors)
	{
		bListed = bListed || Entry.Get() == UHOLCrusadePreacherProcessor::StaticClass();
	}
	TestTrue(TEXT("UHOLCrusadePreacherProcessor is in SimulationProcessors"), bListed);
	return true;
}

// D135: the REAL chain. A tagged unit of slot 0 marches 4+ seconds alive: the subsystem counts them; an untagged unit of slot 1 adds nothing;
// once the Preacher is dead (no health) the count stays where it stopped.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadePreacherMarchTest, "HeroesOfLiberty.Crusade.PreacherMarch", UE::HeroesOfLiberty::Tests::CrusadePreacher::Flags)

bool FHOLCrusadePreacherMarchTest::RunTest(const FString& Parameters)
{
	UE::HeroesOfLiberty::Tests::CrusadePreacher::FWorld Fixture;
	UWorld* World = Fixture.World;
	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
	UHOLCrusadeSubsystem* Crusade = World->GetSubsystem<UHOLCrusadeSubsystem>();
	if (!TestNotNull(TEXT("units"), Units) || !TestNotNull(TEXT("simulation"), Simulation) || !TestNotNull(TEXT("entities"), EntitySubsystem) || !TestNotNull(TEXT("crusade"), Crusade))
	{
		return false;
	}
	TSharedPtr<FMassEntityManager> EntityManager = EntitySubsystem->GetMutableEntityManager().AsShared();
	UHOLCrusadePreacherProcessor* Processor = NewObject<UHOLCrusadePreacherProcessor>(Simulation);
	Processor->CallInitialize(Simulation, EntityManager.ToSharedRef());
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
	const auto Place = [Units](const int32 Owner, const FVector& Location)
	{
		TArray<uint32> Before;
		Units->GetAllUnitIds(Before);
		FHOLUnitSpawnRequest Request;
		Request.TypeName = FName(TEXT("Spearman"));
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

	const uint32 Preacher = Place(0, FVector(100.0, 0.0, 0.0));
	const uint32 Pilgrim = Place(1, FVector(300.0, 0.0, 0.0));
	const FMassEntityHandle PreacherEntity = Preacher != 0 ? Units->FindEntity(Preacher) : FMassEntityHandle();
	FHOLUnitStateFragment* PreacherState = PreacherEntity.IsSet() ? EntityManager->GetFragmentDataPtr<FHOLUnitStateFragment>(PreacherEntity) : nullptr;
	if (!TestTrue(TEXT("two units born"), PreacherState && Pilgrim != 0))
	{
		return false;
	}
	PreacherState->CurrentHealth = 1000.f;
	EntityManager->AddTagToEntity(PreacherEntity, FHOLCrusadePreacherTag::StaticStruct());

	const int32 AliveSteps = FMath::CeilToInt(4.f / StepSeconds) + 1;
	RunSteps(AliveSteps);
	const int32 Marched = Crusade->GetPreacherMarchSeconds(0);
	TestTrue(*FString::Printf(TEXT("the tagged Preacher marched at least 4 s alive (counted %d)"), Marched), Marched >= 4);
	TestEqual(TEXT("an untagged unit of slot 1 adds nothing"), Crusade->GetPreacherMarchSeconds(1), 0);

	// Adding the tag moved the entity to another archetype: the fragment pointer taken before is stale, read it again.
	PreacherState = EntityManager->GetFragmentDataPtr<FHOLUnitStateFragment>(PreacherEntity);
	if (!TestNotNull(TEXT("the Preacher's state after the tag"), PreacherState))
	{
		return false;
	}
	PreacherState->CurrentHealth = 0.f;
	RunSteps(AliveSteps);
	TestEqual(TEXT("dead, the Preacher's count stays where it stopped"), Crusade->GetPreacherMarchSeconds(0), Marched);
	return true;
}

// SAURON-0932e, D88/D96: the SCRIPT door of the rally. The slot's announced target + the citadels the caller counted give the nearest citadel in
// the plane (expected CALCULATED by an independent loop); no announced target, no rally.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeRallyForSlotTest, "HeroesOfLiberty.Crusade.RallyForSlot", UE::HeroesOfLiberty::Tests::CrusadePreacher::Flags)

bool FHOLCrusadeRallyForSlotTest::RunTest(const FString& Parameters)
{
	UE::HeroesOfLiberty::Tests::CrusadePreacher::FWorld Fixture;
	UHOLCrusadeSubsystem* Crusade = Fixture.World->GetSubsystem<UHOLCrusadeSubsystem>();
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade))
	{
		return false;
	}
	const FVector MainCentre(-5000.0, -5000.0, 0.0);
	const FVector Target(4000.0, 3000.0, 0.0);
	const TArray<FVector> Citadels = { FVector(0.0, 0.0, 0.0), FVector(4000.0, 2000.0, 90000.0), FVector(3500.0, 3200.0, 0.0), FVector(-2000.0, 100.0, 0.0) };
	FVector Point = FVector(7.0, 7.0, 7.0);
	bool bCitadel = false;
	TestFalse(TEXT("no announced target, no rally"), Crusade->ChooseRallyForSlot(0, Citadels, MainCentre, Point, bCitadel));
	TestTrue(TEXT("the point is untouched when refused"), Point.Equals(FVector(7.0, 7.0, 7.0)));

	Crusade->SetCallTarget(0, Target);
	int32 Expected = INDEX_NONE;
	double Best = TNumericLimits<double>::Max();
	for (int32 Index = 0; Index < Citadels.Num(); ++Index)
	{
		const double Distance = FVector::DistSquared2D(Citadels[Index], Target);
		if (Distance < Best)
		{
			Best = Distance;
			Expected = Index;
		}
	}
	TestTrue(TEXT("the announced target gives a rally"), Crusade->ChooseRallyForSlot(0, Citadels, MainCentre, Point, bCitadel));
	TestTrue(TEXT("the rally is a citadel"), bCitadel);
	TestTrue(TEXT("the rally point is the nearest citadel in the plane"), Point.Equals(Citadels[FMath::Max(Expected, 0)]));
	TestTrue(TEXT("without a citadel the rally is the main centre"), Crusade->ChooseRallyForSlot(0, TArray<FVector>(), MainCentre, Point, bCitadel) && !bCitadel && Point.Equals(MainCentre));
	TestFalse(TEXT("another slot has no target"), Crusade->ChooseRallyForSlot(1, Citadels, MainCentre, Point, bCitadel));
	return true;
}

// SAURON-0932e, D135: a Preacher is born carrying FHOLCrusadePreacherTag (the processor counts the tagged units' march); any other unit is not.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadePreacherTaggedAtBirthTest, "HeroesOfLiberty.Crusade.PreacherTaggedAtBirth", UE::HeroesOfLiberty::Tests::CrusadePreacher::Flags)

bool FHOLCrusadePreacherTaggedAtBirthTest::RunTest(const FString& Parameters)
{
	UE::HeroesOfLiberty::Tests::CrusadePreacher::FWorld Fixture;
	UHOLUnitSubsystem* Units = Fixture.World->GetSubsystem<UHOLUnitSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = Fixture.World->GetSubsystem<UMassEntitySubsystem>();
	if (!TestNotNull(TEXT("units"), Units) || !TestNotNull(TEXT("entities"), EntitySubsystem))
	{
		return false;
	}
	FMassEntityManager& EntityManager = EntitySubsystem->GetMutableEntityManager();
	const auto Place = [Units](const FName Type, const FVector& Location)
	{
		TArray<uint32> Before;
		Units->GetAllUnitIds(Before);
		FHOLUnitSpawnRequest Request;
		Request.TypeName = Type;
		Request.Count = 1;
		Request.OwnerPlayer = 0;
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
	const uint32 Preacher = Place(FName(TEXT("CrusadePreacher")), FVector(100.0, 0.0, 0.0));
	const uint32 Spearman = Place(FName(TEXT("Spearman")), FVector(300.0, 0.0, 0.0));
	if (!TestTrue(TEXT("a Preacher and a Spearman born"), Preacher != 0 && Spearman != 0))
	{
		return false;
	}
	TestTrue(TEXT("the Preacher is born with the Preacher tag"), FMassEntityView(EntityManager, Units->FindEntity(Preacher)).HasTag<FHOLCrusadePreacherTag>());
	TestFalse(TEXT("a Spearman is not"), FMassEntityView(EntityManager, Units->FindEntity(Spearman)).HasTag<FHOLCrusadePreacherTag>());
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS