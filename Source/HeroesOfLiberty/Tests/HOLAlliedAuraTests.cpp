// Copyright Epic Games, Inc. All Rights Reserved.

#include "Commands/HOLCommandSubsystem.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "HAL/IConsoleManager.h"
#include "MassEntitySubsystem.h"
#include "MassExecutor.h"
#include "MassProcessingContext.h"
#include "Match/HOLDiplomacyRules.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchConfig.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLCombatProcessor.h"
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

// CELEBORN-1950 (prio 53 follow-up, Diplomacy D371): the armour of the Captain's talent Boucliers levees (+1 armour in the Dawn aura, HeroTalent.ShieldsUp)
// counts for the units of the allies of the hero's owner too (the camp, or a mutual Ally stance in the Diplomacy mode, as the aura's morale effect since
// CELEBORN-1915), not for the owner's units alone. Real chain: Diplomacy launch, stances through the command subsystem, the talent taken through the hero
// subsystem, a Man-at-arms (12) striking a Spearman (armour 0) of slot 1 11 m from the hero of slot 0, the morale and combat processors run as in a match;
// the damage taken is read off the Spearman's health. RED while IsInAura compares the owner alone: the ally takes 10.2 (aura only), not 9.35.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLAlliedShieldsUpArmorTest, "HeroesOfLiberty.HeroTalent.ShieldsUpReachesAllies", UE::HeroesOfLiberty::Tests::AlliedAura::Flags)

bool FHOLAlliedShieldsUpArmorTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::AlliedAura;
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
		UHOLCombatProcessor* Combat = NewObject<UHOLCombatProcessor>(Simulation);
		Combat->CallInitialize(Simulation, EntityManager.ToSharedRef());
		// The morale processor runs before the combat as in a match: it lays the Dawn aura on the fragment.
		UHOLMoraleProcessor* Morale = NewObject<UHOLMoraleProcessor>(Simulation);
		Morale->CallInitialize(Simulation, EntityManager.ToSharedRef());
		const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
		int64 Step = 0;
		const auto RunStep = [Simulation, Units, Morale, Combat, &EntityManager, StepSeconds, &Step]
		{
			++Step;
			Simulation->GetOnStepStarted().Broadcast(Step);
			Units->ServeBirthRequests();
			FMassProcessingContext ProcessingContext(*EntityManager, StepSeconds);
			UE::Mass::Executor::Run(*Morale, ProcessingContext);
			UE::Mass::Executor::Run(*Combat, ProcessingContext);
			Units->FlushDestructions();
			Simulation->GetOnStepEnded().Broadcast(Step);
		};
		const auto Say = [Commands, &RunStep](const int32 From, const int32 To, const int32 Stance)
		{
			Commands->IssueDiplomacyOrder(From, EHOLDiplomacyOrderKind::Stance, To, Stance);
			RunStep();
		};
		// As HeroesOfLiberty.HeroTalent.ShieldsUp: born again until its identifier is a multiple of 4 (one search step of 4).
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
		// A Spearman of slot VictimOwner at Location and a Man-at-arms of slot 2 1.5 m from it; the first hit the Spearman takes (5 s at most; -1: none).
		const auto FirstHit = [&](const int32 VictimOwner, const FVector& Location)
		{
			const uint32 Victim = Place(FName(TEXT("Spearman")), VictimOwner, Location);
			const uint32 Attacker = Place(FName(TEXT("ManAtArms")), 2, Location + FVector(150.0, 0.0, 0.0));
			FHOLUnitStateFragment* State = StateOf(Victim);
			float Taken = -1.f;
			if (State && Attacker != 0)
			{
				const float Before = State->CurrentHealth;
				for (int32 Steps = 0; Steps < FMath::CeilToInt(5.f / StepSeconds); ++Steps)
				{
					RunStep();
					State = StateOf(Victim);
					if (State && State->CurrentHealth < Before)
					{
						Taken = Before - State->CurrentHealth;
						break;
					}
				}
			}
			const uint32 Gone[] = { Victim, Attacker };
			Units->RequestDestroyUnits(Gone);
			Units->FlushDestructions();
			return Taken;
		};

		// A Diplomacy launch: slots 0, 1 and 2 human (the stances alone make allies).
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
		// Slot 2 (the striker) is at war with slots 0 and 1, whatever the default stance.
		Say(2, 0, HOLDiplomacy::Enemy);
		Say(0, 2, HOLDiplomacy::Enemy);
		Say(2, 1, HOLDiplomacy::Enemy);
		Say(1, 2, HOLDiplomacy::Enemy);

		const uint32 HeroId = Place(FName(TEXT("Hero")), 0, FVector(0.0, 0.0, 0.0));
		if (TestTrue(TEXT("slot 0's hero born"), HeroId != 0))
		{
			Heroes->SetXP(0, HOLHeroXP::GetLevelXP(2));
			RunStep();
			TestTrue(TEXT("the Captain's talent Boucliers levees taken"), Heroes->PickTalent(0, 1));
			// 11 m from the hero: the Dawn aura (-15 %) and the talent (-1 armour): (12 - 1) x 0.85 = 9.35; the aura alone: 12 x 0.85 = 10.2; none: 12.
			constexpr float WithTalent = 9.35f;
			constexpr float AuraOnly = 10.2f;
			constexpr float Tolerance = 1.e-3f;
			TestEqual(TEXT("control: the owner's own Spearman in the aura takes 9.35"), FirstHit(0, FVector(0.0, 1100.0, 0.0)), WithTalent, Tolerance);
			TestEqual(TEXT("at war with slot 0: the Spearman of slot 1 takes the whole 12"), FirstHit(1, FVector(0.0, 1100.0, 0.0)), 12.f, Tolerance);

			Say(0, 1, HOLDiplomacy::Ally);
			Say(1, 0, HOLDiplomacy::Ally);
			const float AllyHit = FirstHit(1, FVector(0.0, 1100.0, 0.0));
			TestEqual(TEXT("mutual allies: the Spearman of slot 1 in slot 0's aura takes 9.35 (the talent's armour reaches it)"), AllyHit, WithTalent, Tolerance);
			TestTrue(TEXT("... not the 10.2 of the aura alone"), !FMath::IsNearlyEqual(AllyHit, AuraOnly, Tolerance));
			TestEqual(TEXT("... 13 m from the hero, out of the aura: the whole 12"), FirstHit(1, FVector(0.0, 1300.0, 0.0)), 12.f, Tolerance);
		}
	}
	CombatEnabled->Set(FormerEnabled, ECVF_SetByCode);
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
