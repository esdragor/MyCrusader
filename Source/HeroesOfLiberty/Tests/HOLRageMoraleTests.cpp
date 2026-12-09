// Copyright Epic Games, Inc. All Rights Reserved.

#include "Buildings/HOLBuilding.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "HAL/IConsoleManager.h"
#include "MassEntitySubsystem.h"
#include "MassExecutor.h"
#include "Match/HOLSpecializationSubsystem.h"
#include "MassProcessingContext.h"
#include "Misc/AutomationTest.h"
#include "Presentation/HOLCorpse.h"
#include "Simulation/HOLCombatProcessor.h"
#include "Simulation/HOLMoraleRules.h"
#include "Simulation/HOLRageVisual.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitAbilityRules.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"

#if WITH_DEV_AUTOMATION_TESTS

// PLAN-MORAL-1120 (Q4 = A, GALADRIEL-1124b step 1): the necrotic rage's damage bonus lives in the morale engine. The REAL chain: a Damned Warrior
// of slot 0 and a Peasant of slot 1 (100000 health, no answer) in the combat processor; UHOLUnitSubsystem::CastRage is the call the button makes.
// (a) the cast lays the rage as an effect of the warrior's morale fragment (the Dealt lever = the rage's damage percent, read by the rule
// HOLMorale::Total / Multiplier, never typed); (b) the rage ends at StopHp (the blow that takes the warrior to StopHp) AND takes its effect off.
// The measured 40 % per blow stays in HeroesOfLiberty.Combat.DamnedWarrior.Rage (the combat reads the lever alone: no pose, no bonus).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLRageMoraleDealtTest, "HeroesOfLiberty.Morale.NecroticRageIsAMoraleEffect", EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLRageMoraleDealtTest::RunTest(const FString& Parameters)
{
	IConsoleVariable* CombatEnabled = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Combat.Enabled"));
	if (!TestNotNull(TEXT("hol.Combat.Enabled"), CombatEnabled))
	{
		return false;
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
	if (TestNotNull(TEXT("units"), Units) && TestNotNull(TEXT("simulation"), Simulation) && TestNotNull(TEXT("entities"), EntitySubsystem))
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
		// As HOLDamnedWarriorTests: born again until its identifier is a multiple of 4 (one search step of 4).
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

		const uint32 Warrior = Place(FName(TEXT("DamnedWarrior")), 0, FVector(0.0, 0.0, 0.0));
		const uint32 Dummy = Place(FName(TEXT("Peasant")), 1, FVector(150.0, 0.0, 0.0));
		const FMassEntityHandle WarriorEntity = Warrior != 0 ? Units->FindEntity(Warrior) : FMassEntityHandle();
		const FMassEntityHandle DummyEntity = Dummy != 0 ? Units->FindEntity(Dummy) : FMassEntityHandle();
		FHOLUnitStateFragment* WarriorState = WarriorEntity.IsSet() ? EntityManager->GetFragmentDataPtr<FHOLUnitStateFragment>(WarriorEntity) : nullptr;
		FHOLUnitStateFragment* DummyState = DummyEntity.IsSet() ? EntityManager->GetFragmentDataPtr<FHOLUnitStateFragment>(DummyEntity) : nullptr;
		FHOLCombatFragment* WarriorCombat = WarriorEntity.IsSet() ? EntityManager->GetFragmentDataPtr<FHOLCombatFragment>(WarriorEntity) : nullptr;
		FHOLMoraleFragment* WarriorMorale = WarriorEntity.IsSet() ? EntityManager->GetFragmentDataPtr<FHOLMoraleFragment>(WarriorEntity) : nullptr;
		if (TestTrue(TEXT("a Damned Warrior of slot 0 and a Peasant of slot 1, the warrior with a morale fragment"), WarriorState && DummyState && WarriorCombat && WarriorMorale))
		{
			DummyState->CurrentHealth = 100000.f;
			RunStep();
			TestEqual(TEXT("before the cast the warrior's damage lever is neutral"), HOLMorale::Total(WarriorMorale->State, HOLMorale::LeverDealt), 0);

			const int32 EffectsBefore = WarriorMorale->State.Num;
			TestTrue(TEXT("the cast is accepted"), Units->CastRage(Warrior));
			TestEqual(TEXT("the cast lays the rage as a morale effect on the Dealt lever (the rule reads the rage's damage percent)"),
				HOLMorale::Total(WarriorMorale->State, HOLMorale::LeverDealt), HOLUnitAbility::RageDamagePercent);
			TestTrue(TEXT("... and the combat's multiplier of that lever is above 100"), HOLMorale::Multiplier(WarriorMorale->State, HOLMorale::LeverDealt) > 100);
			// Step 2 (GALADRIEL-1124c): the +25 % cadence is the same effect's Rate lever (row NecroticRage), read by the combat through
			// HOLMorale::Multiplier(LeverRate); the combat no longer reads RageMs for the interval, so no Rate lever = no faster blows.
			TestEqual(TEXT("the cast lays the rage's cadence on the Rate lever (the rule reads the rage's rate percent)"),
				HOLMorale::Total(WarriorMorale->State, HOLMorale::LeverRate), HOLUnitAbility::RageRatePercent);
			TestEqual(TEXT("... and the combat's multiplier of the Rate lever is 100 + the rate percent"),
				HOLMorale::Multiplier(WarriorMorale->State, HOLMorale::LeverRate), 100 + HOLUnitAbility::RageRatePercent);
			TestEqual(TEXT("the rage is ONE effect (damage and rate together), not two"), WarriorMorale->State.Num, EffectsBefore + 1);

			// Step 3 (GALADRIEL-1124e): the rage's countdown is the effect's (Temporary, DurationMs of the NecroticRage row; the morale clock takes it
			// off). The combat no longer counts RageMs down: once the effect is off the unit, the rage is over on the next combat step.
			HOLMorale::RemoveById(WarriorMorale->State, HOLMoraleTableRows::HOLMoraleNecroticRage);
			RunStep();
			TestEqual(TEXT("the effect ended by the morale clock: the rage runs no more (the rage is the effect)"), HOLRageVisual::GetRageMs(WarriorMorale), 0);
			TestFalse(TEXT("... and the combat does not lay the effect back"), HOLMorale::Has(WarriorMorale->State, HOLMoraleTableRows::HOLMoraleNecroticRage));
			WarriorCombat->RageCooldownMs = 0; // cast it again for the stop-floor part below
			TestTrue(TEXT("the second cast is accepted"), Units->CastRage(Warrior));

			// The rage ends at StopHp: one health above it, the next blow costs 1 and ends it. The effect leaves with it.
			WarriorState->CurrentHealth = static_cast<float>(HOLUnitAbility::RageStopHp) + 1.f;
			for (int32 Steps = 0; Steps < FMath::CeilToInt(6.f / StepSeconds) && HOLRageVisual::GetRageMs(WarriorMorale) > 0; ++Steps)
			{
				RunStep();
			}
			TestEqual(TEXT("the rage ends at the stop floor"), HOLRageVisual::GetRageMs(WarriorMorale), 0);
			TestEqual(TEXT("... and the rage's effect is off the morale fragment (nothing left on the Dealt lever)"), HOLMorale::Total(WarriorMorale->State, HOLMorale::LeverDealt), 0);
			TestEqual(TEXT("... nor on the Rate lever"), HOLMorale::Total(WarriorMorale->State, HOLMorale::LeverRate), 0);
		}
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	CombatEnabled->Set(FormerEnabled, ECVF_SetByCode);
	return true;
}

// D937 / GALADRIEL-0932d: the rage of the Legions' Damned Warrior lasts 50 % longer while one Damned Pit of its seat stands (HOLLegionsValues::PitRagePercentMore,
// HOLPitEffectRules::ScaledDurationMs, script), never stacked. The REAL chain: UHOLUnitSubsystem::CastRage -> UHOLSpecializationSubsystem::RageDurationOf -> the script
// board's ScriptRageDurationMs -> the NecroticRage effect's duration, read back as the rage's time left (HOLRageVisual::GetRageMs). Another seat's Pit gives nothing.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLPitRageDurationTest, "HeroesOfLiberty.Morale.PitLengthensTheRage", EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLPitRageDurationTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
	if (TestNotNull(TEXT("units"), Units) && TestNotNull(TEXT("entities"), EntitySubsystem) && TestNotNull(TEXT("the script board"), UHOLSpecializationSubsystem::Find(World)))
	{
		FMassEntityManager& EntityManager = EntitySubsystem->GetMutableEntityManager();
		FHOLUnitSpawnRequest Request;
		Request.TypeName = FName(TEXT("DamnedWarrior"));
		Request.Count = 1;
		Request.OwnerPlayer = 0;
		Request.Center = FVector::ZeroVector;
		Units->RequestUnits(Request);
		Units->ServeBirthRequests();
		TArray<uint32> Ids;
		Units->GetAllUnitIds(Ids);
		const uint32 Warrior = Ids.Num() > 0 ? Ids[0] : 0u;
		const FMassEntityHandle Entity = Warrior != 0 ? Units->FindEntity(Warrior) : FMassEntityHandle();
		FHOLMoraleFragment* Morale = Entity.IsSet() ? EntityManager.GetFragmentDataPtr<FHOLMoraleFragment>(Entity) : nullptr;
		FHOLCombatFragment* Combat = Entity.IsSet() ? EntityManager.GetFragmentDataPtr<FHOLCombatFragment>(Entity) : nullptr;
		if (TestTrue(TEXT("a Damned Warrior of slot 0 with a morale and a combat fragment"), Morale && Combat))
		{
			// One cast, read the rage's time left, end it (as the morale clock does) and clear the cool-down for the next cast.
			const auto CastAndRead = [&]() -> int32
			{
				Combat->RageCooldownMs = 0;
				HOLMorale::RemoveById(Morale->State, HOLMoraleTableRows::HOLMoraleNecroticRage);
				const bool bCast = Units->CastRage(Warrior);
				const int32 Ms = HOLRageVisual::GetRageMs(Morale);
				TestTrue(TEXT("the cast is accepted"), bCast);
				return Ms;
			};
			const int32 BaseMs = CastAndRead();
			TestTrue(TEXT("no Pit: the rage runs the table's duration"), BaseMs > 0);

			// A Pit of seat 1 (not the warrior's seat): no change.
			AHOLBuilding* OtherPit = World->SpawnActor<AHOLBuilding>(FVector(4000.0, 0.0, 0.0), FRotator::ZeroRotator);
			if (TestNotNull(TEXT("a Pit of seat 1"), OtherPit))
			{
				OtherPit->Setup(FName(TEXT("DamnedPit")), 1, 1);
				TestEqual(TEXT("another seat's Pit: the rage keeps the table's duration"), CastAndRead(), BaseMs);
			}

			// The warrior's own Pit stands: 50 % longer (PitRagePercentMore), once whatever the number of Pits.
			AHOLBuilding* Pit = World->SpawnActor<AHOLBuilding>(FVector(-4000.0, 0.0, 0.0), FRotator::ZeroRotator);
			AHOLBuilding* SecondPit = World->SpawnActor<AHOLBuilding>(FVector(-8000.0, 0.0, 0.0), FRotator::ZeroRotator);
			if (TestNotNull(TEXT("seat 0's Pit"), Pit) && TestNotNull(TEXT("seat 0's second Pit"), SecondPit))
			{
				Pit->Setup(FName(TEXT("DamnedPit")), 0, 0);
				TestEqual(TEXT("a standing Pit: the rage lasts 50 % longer"), CastAndRead(), BaseMs * 150 / 100);
				SecondPit->Setup(FName(TEXT("DamnedPit")), 0, 0);
				TestEqual(TEXT("two standing Pits: the same 50 % (no stacking)"), CastAndRead(), BaseMs * 150 / 100);
				Pit->Destroy();
				SecondPit->Destroy();
				TestEqual(TEXT("no Pit of the seat stands: the table's duration again"), CastAndRead(), BaseMs);
			}
			if (OtherPit)
			{
				OtherPit->Destroy();
			}
		}
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

// D937 / GALADRIEL-0932e: a body lies longer inside the radius of a standing Blood Altar of its seat (HOLLegionsValues::AltarCorpsePercentMore / AltarRadiusCm,
// HOLBloodAltar::CorpseLifetimeMs, script), never stacked. The REAL chain: HOLCorpse::Lay -> UHOLSpecializationSubsystem::CorpseHoldExtraOf -> the script board's
// ScriptCorpseLifetimeMs -> the body's FHOLCorpseFragment::HoldExtraSeconds -> HOLCorpse::IsExpired (what the expiry processor reads). An Altar of another seat, or too far, gives nothing.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLAltarCorpseLifetimeTest, "HeroesOfLiberty.Morale.AltarLengthensTheBodies", EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLAltarCorpseLifetimeTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
	if (TestNotNull(TEXT("units"), Units) && TestNotNull(TEXT("entities"), EntitySubsystem) && TestNotNull(TEXT("the script board"), UHOLSpecializationSubsystem::Find(World)))
	{
		FMassEntityManager& EntityManager = EntitySubsystem->GetMutableEntityManager();
		// One body of seat 0 laid at (1000, 0); its hold's extra seconds read off the fragment the expiry processor reads.
		const auto LayAndRead = [&]() -> float
		{
			FHOLCorpseSeed Seed;
			Seed.TypeName = FName(TEXT("ManAtArms"));
			Seed.Corpse.TypeName = Seed.TypeName;
			Seed.Corpse.OwnerPlayer = 0;
			Seed.Corpse.Base = FTransform(FVector(1000.0, 0.0, 0.0));
			TArray<FMassEntityHandle> Bodies;
			HOLCorpse::Lay(EntityManager, *Units, MakeArrayView(&Seed, 1), &Bodies);
			const FHOLCorpseFragment* Body = Bodies.Num() > 0 ? EntityManager.GetFragmentDataPtr<FHOLCorpseFragment>(Bodies[0]) : nullptr;
			TestNotNull(TEXT("a body laid"), Body);
			return Body ? Body->HoldExtraSeconds : -1.f;
		};
		const float PlainSeconds = HOLCorpse::HoldSeconds + HOLCorpse::SinkSeconds;
		TestEqual(TEXT("no Altar: the body holds its 75 s alone"), LayAndRead(), 0.f);
		TestTrue(TEXT("no Altar: a plain body is gone at 76 s"), HOLCorpse::IsExpired(PlainSeconds, LayAndRead()));

		// An Altar of seat 1, and an Altar of seat 0 beyond its radius: no change.
		AHOLBuilding* OtherAltar = World->SpawnActor<AHOLBuilding>(FVector(2000.0, 0.0, 0.0), FRotator::ZeroRotator);
		AHOLBuilding* FarAltar = World->SpawnActor<AHOLBuilding>(FVector(9000.0, 0.0, 0.0), FRotator::ZeroRotator);
		if (TestNotNull(TEXT("an Altar of seat 1"), OtherAltar) && TestNotNull(TEXT("a far Altar of seat 0"), FarAltar))
		{
			OtherAltar->Setup(FName(TEXT("BloodAltar")), 1, 1);
			FarAltar->Setup(FName(TEXT("BloodAltar")), 0, 0);
			TestEqual(TEXT("another seat's Altar, and a far one: nothing added"), LayAndRead(), 0.f);
		}

		// An Altar of seat 0 within its radius: the hold lasts 50 % longer, the body is still there where a plain one has gone.
		AHOLBuilding* Altar = World->SpawnActor<AHOLBuilding>(FVector(3000.0, 0.0, 0.0), FRotator::ZeroRotator);
		AHOLBuilding* SecondAltar = World->SpawnActor<AHOLBuilding>(FVector(-1000.0, 0.0, 0.0), FRotator::ZeroRotator);
		if (TestNotNull(TEXT("seat 0's Altar"), Altar) && TestNotNull(TEXT("seat 0's second Altar"), SecondAltar))
		{
			Altar->Setup(FName(TEXT("BloodAltar")), 0, 0);
			const float Extra = LayAndRead();
			TestTrue(TEXT("a standing Altar near: the body is still there at 76 s"), !HOLCorpse::IsExpired(PlainSeconds, Extra));
			TestTrue(TEXT("... lying 50 % longer (37.5 s more)"), FMath::IsNearlyEqual(Extra, HOLCorpse::HoldSeconds * 0.5f, 0.01f));
			// D1007: about 112 s (75 s + 50 %) in all, the same time the script keeps it raisable (HOLBloodAltar::CorpseLifetimeMs), still drawn at 112 s.
			TestTrue(TEXT("... still drawn at 112 s, as long as it is usable"), !HOLCorpse::IsExpired(112., Extra));
			TestTrue(TEXT("... and gone once that time has passed"), HOLCorpse::IsExpired(PlainSeconds + Extra, Extra));
			SecondAltar->Setup(FName(TEXT("BloodAltar")), 0, 0);
			TestEqual(TEXT("two Altars near: the same 50 % (no stacking)"), LayAndRead(), Extra);
			Altar->Destroy();
			SecondAltar->Destroy();
			TestEqual(TEXT("the Altars gone: the plain hold again"), LayAndRead(), 0.f);
		}
		if (OtherAltar)
		{
			OtherAltar->Destroy();
		}
		if (FarAltar)
		{
			FarAltar->Destroy();
		}
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

// D937 / GALADRIEL-0932f: the Legions' curses are 25 % stronger once the seat researched the Necromancers' Tower (HOLLegionsValues::TowerCursePercentMore,
// HOLNecroTower::CurseStrength, script), once, never stacked. The REAL chain: UHOLSpecializationSubsystem::CurseStrengthOf -> the script board's ScriptCurseStrength
// -> the strength a curse (attack weakening, slow) will apply. No curse is cast in the game yet (the Necromancer has no ability): this is the hook the cast will call.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLTowerCurseStrengthTest, "HeroesOfLiberty.Morale.TowerStrengthensTheCurses", EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLTowerCurseStrengthTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	if (TestNotNull(TEXT("the script board"), UHOLSpecializationSubsystem::Find(World)))
	{
		// A curse of strength 40 (a 40 % slow, say): without the Tower it stays 40, with it 50 (+25 %), the same whatever it is asked twice.
		TestEqual(TEXT("no Tower: the curse keeps its strength"), UHOLSpecializationSubsystem::CurseStrengthOf(World, 0, 40, false), 40);
		const int32 Strengthened = UHOLSpecializationSubsystem::CurseStrengthOf(World, 0, 40, true);
		TestEqual(TEXT("the Tower researched: the curse is 25 % stronger"), Strengthened, 50);
		TestEqual(TEXT("asked again: still 25 % (no stacking)"), UHOLSpecializationSubsystem::CurseStrengthOf(World, 0, 40, true), Strengthened);
		TestEqual(TEXT("a negative slot: the strength is untouched"), UHOLSpecializationSubsystem::CurseStrengthOf(World, -1, 40, true), 40);
		TestEqual(TEXT("a null strength stays null"), UHOLSpecializationSubsystem::CurseStrengthOf(World, 0, 0, true), 0);
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
