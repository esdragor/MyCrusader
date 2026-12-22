// Copyright Epic Games, Inc. All Rights Reserved.

#include "Engine/Engine.h"
#include "Engine/World.h"
#include "HeroesOfLibertyGameModeBase.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchConfig.h"
#include "Match/HOLMatchSettings.h"
#include "Match/HOLPlayerState.h"
#include "HAL/IConsoleManager.h"
#include "MassEntitySubsystem.h"
#include "MassExecutor.h"
#include "MassProcessingContext.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLCombatProcessor.h"
#include "Simulation/HOLCombatRules.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"
#include "Simulation/HOLUnitView.h"
#include "Technologies/HOLTechnologyRules.h"

#if WITH_DEV_AUTOMATION_TESTS

// CELEBORN-2015 (prio:336, D838: the Mass simulation's tests stay C++), the Legions' tier 1 technologies on the real chain of a match's server. Two seats; seat 1
// researches the technology through AHOLPlayerState::AddTechnology, as the research queue does, and the EFFECT is read from code under test: the percent the
// player state gives (the technology table's), the percent a Skeleton's hit loses (HOLTechnology::GetArmorPercentFor, read by HOLCombatProcessor once a step), the
// health of a Zombie alive and born after (UHOLUnitSubsystem views). Nothing else moves: the other seat, the types the technology does not name.
namespace HOLLegionTechEffectsTestDetail
{
	struct FSeats
	{
		UWorld* World = nullptr;
		AHOLPlayerState* Plain = nullptr;
		AHOLPlayerState* Learned = nullptr;
		UHOLUnitSubsystem* Units = nullptr;
	};

	static FSeats MakeSeats()
	{
		FSeats Seats;
		Seats.World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
		FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
		Context.SetCurrentWorld(Seats.World);
		Seats.World->InitializeActorsForPlay(FURL());
		AHOLGameState* State = Seats.World->SpawnActor<AHOLGameState>();
		Seats.Units = Seats.World->GetSubsystem<UHOLUnitSubsystem>();
		if (State && Seats.Units)
		{
			FHOLMatchConfig Config = FHOLMatchConfig::MakeDefault();
			for (int32 Index = 0; Index < Config.Slots.Num(); ++Index)
			{
				Config.Slots[Index].State = Index < 2 ? EHOLSlotState::AI : EHOLSlotState::Closed;
			}
			State->InitVictory(Config);
			AHeroesOfLibertyGameModeBase::SpawnAIPlayerStates(*Seats.World, Config, GetDefault<UHOLMatchSettings>()->StartingResources);
			for (APlayerState* Each : State->PlayerArray)
			{
				AHOLPlayerState* HOLEach = Cast<AHOLPlayerState>(Each);
				if (HOLEach && HOLEach->GetPlayerIndex() == 0)
				{
					Seats.Plain = HOLEach;
				}
				else if (HOLEach && HOLEach->GetPlayerIndex() == 1)
				{
					Seats.Learned = HOLEach;
				}
			}
		}
		return Seats;
	}

	static void DestroySeats(FSeats& Seats)
	{
		GEngine->DestroyWorldContext(Seats.World);
		Seats.World->DestroyWorld(false);
	}
}

// Carved Bones (SkeletonArmor): the seat that learned it takes the percent off the hits its Skeletons take, added to the Forge armour they already have; the
// Zombie and the Damned Warrior (not Skeletons), the other seat and a seat without the technology take nothing off.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLLegionCarvedBonesTest, "HeroesOfLiberty.Technologies.LegionCarvedBones", EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLLegionCarvedBonesTest::RunTest(const FString& Parameters)
{
	HOLLegionTechEffectsTestDetail::FSeats Seats = HOLLegionTechEffectsTestDetail::MakeSeats();
	if (TestTrue(TEXT("test world ready"), Seats.Plain && Seats.Learned && Seats.Units))
	{
		TestEqual(TEXT("before the technology, seat 1 has no Skeleton armour"), Seats.Learned->GetTechnologyBonusPercent(HOLTechnology::SkeletonArmorStat), 0);
		Seats.Learned->AddTechnology(FName(TEXT("CarvedBones")), FVector2D::ZeroVector);
		const int32 Percent = Seats.Learned->GetTechnologyBonusPercent(HOLTechnology::SkeletonArmorStat);
		TestTrue(TEXT("the table gives the Carved Bones a percent"), Percent > 0);
		TestEqual(TEXT("the other seat has none"), Seats.Plain->GetTechnologyBonusPercent(HOLTechnology::SkeletonArmorStat), 0);

		const int32 LightInfantry = HOLArmorCategoryBit(EHOLArmorCategory::LightInfantry);
		const int32 Shooter = HOLArmorCategoryBit(EHOLArmorCategory::Ranged);
		const int32 Cavalry = HOLArmorCategoryBit(EHOLArmorCategory::Cavalry);
		const int32 Heavy = HOLArmorCategoryBit(EHOLArmorCategory::HeavyInfantry) | HOLArmorCategoryBit(EHOLArmorCategory::Heavy);
		const int32 Worker = HOLArmorCategoryBit(EHOLArmorCategory::Peasant);
		const int32 Forge = 10;
		for (const TCHAR* Skeleton : { TEXT("Spearman"), TEXT("Archer"), TEXT("Crossbowman"), TEXT("LightCavalry") })
		{
			TestTrue(FString::Printf(TEXT("%s is a Skeleton"), Skeleton), HOLTechnology::IsSkeletonType(FName(Skeleton)));
		}
		// The effect: the Skeleton's hits lose the Carved Bones' percent, with or without a Forge armour under it (added).
		TestEqual(TEXT("Spearman without Forge armour: the Carved Bones' percent"), HOLTechnology::GetArmorPercentFor(FName(TEXT("Spearman")), LightInfantry, 0, 0, Percent), Percent);
		TestEqual(TEXT("Spearman with Maille: Maille plus the Carved Bones"), HOLTechnology::GetArmorPercentFor(FName(TEXT("Spearman")), LightInfantry, Forge, 0, Percent), Forge + Percent);
		TestEqual(TEXT("Archer: the Carved Bones' percent"), HOLTechnology::GetArmorPercentFor(FName(TEXT("Archer")), Shooter, 0, 0, Percent), Percent);
		TestEqual(TEXT("LightCavalry with Barde: Barde plus the Carved Bones"), HOLTechnology::GetArmorPercentFor(FName(TEXT("LightCavalry")), Cavalry, 0, Forge, Percent), Forge + Percent);
		// Nothing else moves.
		TestEqual(TEXT("Zombie is not a Skeleton"), HOLTechnology::GetArmorPercentFor(FName(TEXT("Zombie")), Worker, 0, 0, Percent), 0);
		TestEqual(TEXT("DamnedWarrior is not a Skeleton"), HOLTechnology::GetArmorPercentFor(FName(TEXT("DamnedWarrior")), Heavy, 0, 0, Percent), 0);
		TestEqual(TEXT("a Spearman of a seat without the technology keeps its Forge armour only"), HOLTechnology::GetArmorPercentFor(FName(TEXT("Spearman")), LightInfantry, Forge, 0, Seats.Plain->GetTechnologyBonusPercent(HOLTechnology::SkeletonArmorStat)), Forge);
	}
	HOLLegionTechEffectsTestDetail::DestroySeats(Seats);
	return true;
}

// Putrid Flesh (ZombieHealth): the Zombies of the seat that learned it (alive: at full health of the new maximum; born after: born with it) have the percent more
// health; the other seat's Zombie, and the seat's own Spearman, do not.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLLegionPutridFleshTest, "HeroesOfLiberty.Technologies.LegionPutridFlesh", EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLLegionPutridFleshTest::RunTest(const FString& Parameters)
{
	HOLLegionTechEffectsTestDetail::FSeats Seats = HOLLegionTechEffectsTestDetail::MakeSeats();
	if (TestTrue(TEXT("test world ready"), Seats.Plain && Seats.Learned && Seats.Units))
	{
		UHOLUnitSubsystem* Units = Seats.Units;
		const auto Born = [&](const FName TypeName, const int32 Slot, const double X) -> uint32
		{
			FHOLUnitSpawnRequest Request;
			Request.TypeName = TypeName;
			Request.Count = 1;
			Request.OwnerPlayer = Slot;
			Request.Center = FVector(X, Slot * 3000.0, 0.0);
			TArray<uint32> Before;
			Units->GetAllUnitIds(Before);
			Units->RequestUnits(Request);
			Units->ServeBirthRequests();
			TArray<uint32> After;
			Units->GetAllUnitIds(After);
			After.RemoveAll([&Before](const uint32 Id) { return Before.Contains(Id); });
			return After.Num() == 1 ? After[0] : 0;
		};
		const auto ViewOf = [&](const uint32 UnitId)
		{
			FHOLUnitView View;
			if (UnitId == 0 || !Units->GetUnitView(UnitId, View))
			{
				View.MaxHealth = -1;
				View.Health = -1;
			}
			return View;
		};
		const FName Zombie(TEXT("Zombie"));
		const uint32 PlainZombie = Born(Zombie, 0, 0.0);
		const uint32 LearnedZombie = Born(Zombie, 1, 0.0);
		const uint32 LearnedSpearman = Born(FName(TEXT("Spearman")), 1, 600.0);
		if (TestTrue(TEXT("units are there"), PlainZombie && LearnedZombie && LearnedSpearman))
		{
			const int32 ZombieBase = ViewOf(LearnedZombie).MaxHealth;
			const int32 SpearmanBase = ViewOf(LearnedSpearman).MaxHealth;
			TestTrue(TEXT("the base figures are real"), ZombieBase > 0 && SpearmanBase > 0);
			Seats.Learned->AddTechnology(FName(TEXT("PutridFlesh")), FVector2D::ZeroVector);
			const int32 Percent = Seats.Learned->GetTechnologyBonusPercent(HOLTechnology::ZombieHealthStat);
			TestTrue(TEXT("the table gives the Putrid Flesh a percent"), Percent > 0);
			const FHOLUnitView Raised = ViewOf(LearnedZombie);
			TestEqual(TEXT("the Zombie alive has the percent more health"), Raised.MaxHealth, FMath::RoundToInt(static_cast<float>(ZombieBase) * (1.f + 0.01f * Percent)));
			TestEqual(TEXT("and is at full health of it"), Raised.Health, Raised.MaxHealth);
			const FHOLUnitView Late = ViewOf(Born(Zombie, 1, 300.0));
			TestEqual(TEXT("a Zombie born after has the percent more"), Late.MaxHealth, Raised.MaxHealth);
			TestEqual(TEXT("and is born at full health of it"), Late.Health, Late.MaxHealth);
			TestEqual(TEXT("the other seat's Zombie is unchanged"), ViewOf(PlainZombie).MaxHealth, ZombieBase);
			TestEqual(TEXT("a Spearman of the seat is not a Zombie"), ViewOf(LearnedSpearman).MaxHealth, SpearmanBase);
		}
	}
	HOLLegionTechEffectsTestDetail::DestroySeats(Seats);
	return true;
}

// Poisoned Blades (PoisonDamage, CELEBORN-2015b, Q-celeborn-2015-poison option A = the default of hol.Legions.PoisonMode): on the REAL chain of the combat
// processor, one blow of a Damned Warrior of the seat that learned it lays a poison on its victim: once the Warrior is gone (so no second blow), the victim goes
// on losing health, in all PoisonDamage % of that blow (the blow is MEASURED on the victim's health, the percent is the table's). Nothing else poisons: a Damned
// Warrior of the seat without the technology, a Spearman of the learned seat, the mode 0 (off).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLLegionPoisonedBladesTest, "HeroesOfLiberty.Technologies.LegionPoisonedBlades", EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLLegionPoisonedBladesTest::RunTest(const FString& Parameters)
{
	IConsoleVariable* CombatEnabled = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Combat.Enabled"));
	IConsoleVariable* PoisonMode = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Legions.PoisonMode"));
	if (!TestNotNull(TEXT("hol.Combat.Enabled"), CombatEnabled) || !TestNotNull(TEXT("hol.Legions.PoisonMode"), PoisonMode))
	{
		return false;
	}
	const int32 FormerEnabled = CombatEnabled->GetInt();
	const int32 FormerMode = PoisonMode->GetInt();
	CombatEnabled->Set(1, ECVF_SetByCode);
	HOLLegionTechEffectsTestDetail::FSeats Seats = HOLLegionTechEffectsTestDetail::MakeSeats();
	UHOLUnitSubsystem* Units = Seats.Units;
	UHOLSimulationSubsystem* Simulation = Seats.World ? Seats.World->GetSubsystem<UHOLSimulationSubsystem>() : nullptr;
	UMassEntitySubsystem* EntitySubsystem = Seats.World ? Seats.World->GetSubsystem<UMassEntitySubsystem>() : nullptr;
	if (TestTrue(TEXT("test world ready"), Seats.Plain && Seats.Learned && Units && Simulation && EntitySubsystem))
	{
		TSharedPtr<FMassEntityManager> EntityManager = EntitySubsystem->GetMutableEntityManager().AsShared();
		UHOLCombatProcessor* Combat = NewObject<UHOLCombatProcessor>(Simulation);
		Combat->CallInitialize(Simulation, EntityManager.ToSharedRef());
		const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
		int64 Step = 0;
		const auto RunSteps = [&](const float Seconds)
		{
			for (int32 Count = 0; Count < FMath::CeilToInt(Seconds / StepSeconds); ++Count)
			{
				++Step;
				Simulation->GetOnStepStarted().Broadcast(Step);
				Units->ServeBirthRequests();
				FMassProcessingContext ProcessingContext(EntityManager, StepSeconds);
				UE::Mass::Executor::Run(*Combat, ProcessingContext);
				Units->FlushDestructions();
				Simulation->GetOnStepEnded().Broadcast(Step);
			}
		};
		// As HeroesOfLiberty.Combat.DamnedWarrior.Rage: born again until its identifier is a multiple of 4 (one search step of 4).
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
		struct FOutcome
		{
			bool bStruck = false;
			float Blow = 0.f;
			float PoisonLoss = 0.f;
		};
		// One striker of AttackerSlot against a Peasant of the other seat (it does not fight back, 100000 health), at its own place: the first blow is measured on the
		// victim's health, then the striker is destroyed (no second blow) and 7 s go by: what the victim loses meanwhile is the poison.
		double Place_Y = 0.0;
		const auto Duel = [&](const FName Attacker, const int32 AttackerSlot, const int32 Mode) -> FOutcome
		{
			FOutcome Outcome;
			PoisonMode->Set(Mode, ECVF_SetByCode);
			Place_Y += 8000.0;
			const uint32 Striker = Place(Attacker, AttackerSlot, FVector(0.0, Place_Y, 0.0));
			const uint32 Dummy = Place(FName(TEXT("Peasant")), 1 - AttackerSlot, FVector(150.0, Place_Y, 0.0));
			if (StateOf(Striker) && StateOf(Dummy))
			{
				RunSteps(StepSeconds);
				StateOf(Dummy)->CurrentHealth = 100000.f;
				float Health = 100000.f;
				for (int32 Count = 0; Count < FMath::CeilToInt(6.f / StepSeconds) && !Outcome.bStruck; ++Count)
				{
					RunSteps(StepSeconds);
					const float Now = StateOf(Dummy)->CurrentHealth;
					Outcome.bStruck = Now < Health;
					Outcome.Blow = Health - Now;
					Health = Now;
				}
				const uint32 Gone[] = { Striker };
				Units->RequestDestroyUnits(Gone);
				Units->FlushDestructions();
				RunSteps(7.f);
				Outcome.PoisonLoss = StateOf(Dummy) ? Health - StateOf(Dummy)->CurrentHealth : -1.f;
			}
			return Outcome;
		};

		Seats.Learned->AddTechnology(FName(TEXT("PoisonedBlades")), FVector2D::ZeroVector);
		const int32 Percent = Seats.Learned->GetTechnologyBonusPercent(HOLTechnology::PoisonDamageStat);
		TestTrue(TEXT("the table gives the Poisoned Blades a percent"), Percent > 0);
		TestEqual(TEXT("the other seat has none"), Seats.Plain->GetTechnologyBonusPercent(HOLTechnology::PoisonDamageStat), 0);

		const FName Warrior(TEXT("DamnedWarrior"));
		const FOutcome Poisoned = Duel(Warrior, 1, 1);
		if (TestTrue(TEXT("the learned seat's Damned Warrior strikes"), Poisoned.bStruck && Poisoned.Blow > 0.f))
		{
			TestEqual(TEXT("the victim goes on losing PoisonDamage % of the blow after it, once the Warrior is gone"), Poisoned.PoisonLoss, Poisoned.Blow * static_cast<float>(Percent) / 100.f, 0.1f);
		}
		const FOutcome Plain = Duel(Warrior, 0, 1);
		TestTrue(TEXT("the seat without the technology strikes"), Plain.bStruck);
		TestEqual(TEXT("... and poisons nothing"), Plain.PoisonLoss, 0.f, 0.001f);
		const FOutcome Off = Duel(Warrior, 1, 0);
		TestTrue(TEXT("mode 0: the learned Warrior strikes"), Off.bStruck);
		TestEqual(TEXT("... and poisons nothing"), Off.PoisonLoss, 0.f, 0.001f);
		const FOutcome Spearman = Duel(FName(TEXT("Spearman")), 1, 1);
		TestTrue(TEXT("a Spearman of the learned seat strikes"), Spearman.bStruck);
		TestEqual(TEXT("... and poisons nothing (only the Damned Warrior has Blades)"), Spearman.PoisonLoss, 0.f, 0.001f);
	}
	HOLLegionTechEffectsTestDetail::DestroySeats(Seats);
	PoisonMode->Set(FormerMode, ECVF_SetByCode);
	CombatEnabled->Set(FormerEnabled, ECVF_SetByCode);
	return true;
}

#endif
