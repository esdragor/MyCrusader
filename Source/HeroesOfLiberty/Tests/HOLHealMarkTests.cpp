// Copyright Epic Games, Inc. All Rights Reserved.

#include "Engine/Engine.h"
#include "Engine/World.h"
#include "MassEntitySubsystem.h"
#include "MassExecutor.h"
#include "MassProcessingContext.h"
#include "Match/HOLGameState.h"
#include "Misc/AutomationTest.h"
#include "Presentation/HOLHealEffectSubsystem.h"
#include "Simulation/HOLHealProcessor.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitView.h"

#if WITH_DEV_AUTOMATION_TESTS

// FARAMIR-1127m4 (Q-heal-mark-couche-2 = A, D886): the "+" / "++" of a heal is no longer a DrawDebugString (the debug canvas is above the
// interface, so it was drawn over the Talent window): the subsystem lists the marks of the tick and AHOLGameHUD::DrawHUD draws them.
// Through the real heal processor, the real unit table and the real effect subsystem: a wounded Spearman next to a Monk is healed, the
// effect's tick lists one mark over him; the Monk gone, the next tick lists none.
namespace UE::HeroesOfLiberty::Tests::HealMark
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

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLHealMarkTest, "HeroesOfLiberty.Monk.HealMark", UE::HeroesOfLiberty::Tests::HealMark::Flags)

bool FHOLHealMarkTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::HealMark;
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	AHOLGameState* GameState = World->SpawnActor<AHOLGameState>();
	World->SetGameState(GameState);
	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
	UHOLHealEffectSubsystem* Effect = World->GetSubsystem<UHOLHealEffectSubsystem>();
	if (TestNotNull(TEXT("game state"), GameState) && TestNotNull(TEXT("units"), Units) && TestNotNull(TEXT("simulation"), Simulation)
		&& TestNotNull(TEXT("entities"), EntitySubsystem) && TestNotNull(TEXT("heal effect"), Effect))
	{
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
			State->CurrentHealth = 1.f;
			// The links are a static list: an earlier test leaves its own link there (units #10 / #11, not this world's), and the processor
			// only clears it in Execute. Step once first so the list is this world's, then until it holds the Monk's link to the patient.
			const auto HasPatientLink = [Patient]
			{
				return UHOLHealProcessor::GetLinks().ContainsByPredicate([Patient](const UHOLHealProcessor::FLink& Link) { return Link.TargetId == Patient; });
			};
			RunStep();
			for (int32 Index = 0; Index < 40 && !HasPatientLink(); ++Index)
			{
				RunStep();
			}
			if (TestEqual(TEXT("the Monk heals the Spearman: one link"), UHOLHealProcessor::GetLinks().Num(), 1))
			{
				Effect->Tick(0.f);
				FHOLUnitView Target;
				Units->GetUnitView(Patient, Target);
					// FARAMIR-1127m5 instrumentation (cause not seen yet): which condition of the effect's tick drops the link.
					const UHOLHealProcessor::FLink& Link = UHOLHealProcessor::GetLinks()[0];
					FHOLUnitView LinkHealer;
					FHOLUnitView LinkTarget;
					const bool bHealerView = Units->GetUnitView(Link.HealerId, LinkHealer);
					const bool bTargetView = Units->GetUnitView(Link.TargetId, LinkTarget);
					AddInfo(FString::Printf(TEXT("HealMark probe: net mode %d, links %d, link healer #%u view %d, link target #%u view %d (patient #%u, monk #%u), marks %d, drawn %lld"),
						static_cast<int32>(World->GetNetMode()), UHOLHealProcessor::GetLinks().Num(), Link.HealerId, bHealerView ? 1 : 0, Link.TargetId, bTargetView ? 1 : 0,
						Patient, Monk, Effect->GetMarks().Num(), Effect->GetDrawnCount()));
				if (TestEqual(TEXT("one mark for the heal"), Effect->GetMarks().Num(), 1))
				{
					const UHOLHealEffectSubsystem::FHealMark& Mark = Effect->GetMarks()[0];
					TestEqual(TEXT("the mark is over the healed unit (X)"), Mark.Location.X, Target.Location.X);
					TestEqual(TEXT("the mark is over the healed unit (Y)"), Mark.Location.Y, Target.Location.Y);
					TestTrue(TEXT("the mark is above the unit's feet"), Mark.Location.Z > Target.Location.Z);
					TestFalse(TEXT("a heal without Mains du guerisseur is a plain +"), Mark.bBoosted);
				}
				// The Monk gone: the heal ends, the next tick lists no mark (the mark is not remembered).
				Units->RequestDestroyUnits({ Monk });
				Units->FlushDestructions();
				RunStep();
				RunStep();
				Effect->Tick(0.f);
				TestEqual(TEXT("the heal is over: no mark"), Effect->GetMarks().Num(), 0);
			}
		}
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS