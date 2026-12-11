// Copyright Epic Games, Inc. All Rights Reserved.

#include "Engine/DataTable.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "HAL/IConsoleManager.h"
#include "MassEntitySubsystem.h"
#include "MassExecutor.h"
#include "MassProcessingContext.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLCombatProcessor.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"

#if WITH_DEV_AUTOMATION_TESTS

// CELEBORN-1218 (melee_stuck residue #2, cause seen by TargetSwitch1115 in CELEBORN-1145): a retarget (HOLCombatProcessor.cpp TryRetarget) lets go of an enemy A
// for a target B outside the zone of control; at the next step the zone (the touch/zone site) takes A back, the nearest enemy in the zone, and the soldier swings
// between the two (np back to 0 at each retarget: Sanity.Stall 10 reversals). On the REAL combat processor: a melee soldier S walking to fight (attack-move,
// move order in progress) whose target is B, 7 m away, with an enemy A 1 m from it (in the zone, out of reach). Case 1 (control, nothing recorded): the zone takes A
// within 8 steps (the mechanism is live in this scene). Case 2: A is the enemy S just left (RetargetedFrom, RetargetedFromSeconds): S keeps B for all 8 steps.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLRetargetZoneTest, "HeroesOfLiberty.Combat.RetargetZoneNoBounce", EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLRetargetZoneTest::RunTest(const FString& Parameters)
{
	const UDataTable* UnitTypes = GetDefault<UHOLSimulationSettings>()->UnitTypesTable.LoadSynchronous();
	const FHOLUnitTypeRow* Row = UnitTypes ? UnitTypes->FindRow<FHOLUnitTypeRow>(TEXT("ManAtArms"), TEXT("Retarget zone test"), false) : nullptr;
	IConsoleVariable* CombatEnabled = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Combat.Enabled"));
	if (!TestNotNull(TEXT("ManAtArms in the unit type table"), Row) || !TestNotNull(TEXT("hol.Combat.Enabled"), CombatEnabled))
	{
		return false;
	}
	const double Radius = Row->ToConstants(TEXT("ManAtArms")).Radius;
	const int32 FormerEnabled = CombatEnabled->GetInt();
	CombatEnabled->Set(1, ECVF_SetByCode);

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
		UHOLCombatProcessor* Combat = NewObject<UHOLCombatProcessor>(Simulation);
		Combat->CallInitialize(Simulation, EntityManager.ToSharedRef());
		const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
		int64 Step = 0;
		const auto RunStep = [&]
		{
			Step = Simulation->AdvanceStepIndexForTests(); // CELEBORN-1135: the processor reads Simulation->GetStepIndex(); left at 0, an idle soldier searches only when (UnitId + 0) % SearchSteps == 0, so the aid scene's soldiers (#7, #10) never looked.
			Simulation->GetOnStepStarted().Broadcast(Step);
			Units->ServeBirthRequests();
			FMassProcessingContext ProcessingContext(EntityManager, StepSeconds);
			UE::Mass::Executor::Run(*Combat, ProcessingContext);
			Units->FlushDestructions();
			Simulation->GetOnStepEnded().Broadcast(Step);
		};
		const auto Place = [Units](const int32 Owner, const FVector& Location)
		{
			TArray<uint32> Before;
			Units->GetAllUnitIds(Before);
			FHOLUnitSpawnRequest Request;
			Request.TypeName = FName(TEXT("ManAtArms"));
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
		struct FScene
		{
			uint32 Soldier = 0, Near = 0, Far = 0;
		};
		// S at the origin of its case, A (Near) 100 cm edge to edge on its x side, B (Far) 700 cm on its y side; S walks to fight with B as target.
		const auto Build = [&](const FVector& Origin, const bool bLeftNear)
		{
			FScene Scene;
			Scene.Soldier = Place(0, Origin);
			Scene.Near = Place(1, Origin + FVector(2.0 * Radius + 100.0, 0.0, 0.0));
			Scene.Far = Place(1, Origin + FVector(0.0, 700.0, 0.0));
			const FMassEntityHandle Soldier = Units->FindEntity(Scene.Soldier);
			FHOLCombatFragment* Fight = Soldier.IsSet() ? EntityManager->GetFragmentDataPtr<FHOLCombatFragment>(Soldier) : nullptr;
			FHOLMoveOrderFragment* Order = Soldier.IsSet() ? EntityManager->GetFragmentDataPtr<FHOLMoveOrderFragment>(Soldier) : nullptr;
			if (Fight && Order)
			{
				Fight->Mode = EHOLCombatMode::AttackMove;
				Fight->Target = Units->FindEntity(Scene.Far);
				Fight->bApproaching = false;
				Order->Phase = EHOLMovePhase::Path;
				if (bLeftNear)
				{
					Fight->RetargetedFrom = Units->FindEntity(Scene.Near);
					Fight->RetargetedFromSeconds = 3.f;
				}
			}
			return Scene;
		};
		const FScene Control = Build(FVector(0.0, 30000.0, 0.0), false);
		const FScene Left = Build(FVector(30000.0, 30000.0, 0.0), true);
			// CELEBORN-1448 (the third way back, seen by TargetSwitch1115 in melee_stuck_8: "site search unit #10 -> #1 (before aid #-1) ... from #1 left 2.85"):
			// the search finds nobody (the guard of CELEBORN-1317 leaves A out), then the AID (MV.4: a friend fights A) hands A back. Scene: an idle S (Auto, no
			// target, no order), a friend F 6 m away fighting A. Control: nothing recorded, S comes to the aid (takes A). Aid scene: A is RetargetedFrom: S must not.
			struct FAidScene
			{
				uint32 Soldier = 0, Friend = 0, Foe = 0;
			};
			const auto BuildAid = [&](const FVector& Origin, const bool bLeftFoe)
			{
				FAidScene Scene;
				Scene.Soldier = Place(0, Origin);
				Scene.Friend = Place(0, Origin + FVector(600.0, 0.0, 0.0));
				Scene.Foe = Place(1, Origin + FVector(600.0 + 2.0 * Radius + 20.0, 0.0, 0.0));
				const FMassEntityHandle Soldier = Units->FindEntity(Scene.Soldier);
				FHOLCombatFragment* Fight = Soldier.IsSet() ? EntityManager->GetFragmentDataPtr<FHOLCombatFragment>(Soldier) : nullptr;
				if (Fight && bLeftFoe)
				{
					Fight->RetargetedFrom = Units->FindEntity(Scene.Foe);
					Fight->RetargetedFromSeconds = 3.f;
				}
				return Scene;
			};
			const FAidScene AidControl = BuildAid(FVector(0.0, 60000.0, 0.0), false);
			const FAidScene AidLeft = BuildAid(FVector(30000.0, 60000.0, 0.0), true);
			bool bAidControlTookFoe = false;
			bool bAidLeftTookFoe = false;
			TestTrue(TEXT("the six aid units born"), AidControl.Soldier && AidControl.Friend && AidControl.Foe && AidLeft.Soldier && AidLeft.Friend && AidLeft.Foe);
		if (TestTrue(TEXT("the six units born"), Control.Soldier && Control.Near && Control.Far && Left.Soldier && Left.Near && Left.Far))
		{
			bool bControlTookNear = false;
			bool bLeftTookNear = false;
			for (int32 Steps = 0; Steps < 20; ++Steps)
			{
				RunStep();
				const FHOLCombatFragment* ControlFight = EntityManager->GetFragmentDataPtr<FHOLCombatFragment>(Units->FindEntity(Control.Soldier));
				const FHOLCombatFragment* LeftFight = EntityManager->GetFragmentDataPtr<FHOLCombatFragment>(Units->FindEntity(Left.Soldier));
				bControlTookNear |= ControlFight && ControlFight->Target == Units->FindEntity(Control.Near);
				bLeftTookNear |= LeftFight && LeftFight->Target == Units->FindEntity(Left.Near);
					const FHOLCombatFragment* AidControlFight = EntityManager->GetFragmentDataPtr<FHOLCombatFragment>(Units->FindEntity(AidControl.Soldier));
					const FHOLCombatFragment* AidLeftFight = EntityManager->GetFragmentDataPtr<FHOLCombatFragment>(Units->FindEntity(AidLeft.Soldier));
					bAidControlTookFoe |= AidControlFight && AidControlFight->Target == Units->FindEntity(AidControl.Foe);
					bAidLeftTookFoe |= AidLeftFight && AidLeftFight->Target == Units->FindEntity(AidLeft.Foe);
			}
			TestTrue(TEXT("control (nothing recorded): the zone of control takes the enemy 1 m away within 8 steps"), bControlTookNear);
			TestFalse(TEXT("the enemy a retarget just left is not taken back by the zone of control"), bLeftTookNear);
				TestTrue(TEXT("aid control (nothing recorded): the idle soldier takes the enemy its friend fights within 20 steps"), bAidControlTookFoe);
				TestFalse(TEXT("the enemy a retarget just left is not handed back by the aid"), bAidLeftTookFoe);
		}
	}
	CombatEnabled->Set(FormerEnabled, ECVF_SetByCode);
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
