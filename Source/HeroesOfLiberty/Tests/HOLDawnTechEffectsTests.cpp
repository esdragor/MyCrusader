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
#include "Technologies/HOLTechnologyRules.h"

#if WITH_DEV_AUTOMATION_TESTS

// HALDIR-2350 (prio:131, D316, D393, D838: the Mass simulation's tests stay C++), the Dawn's two technologies that hit harder against a category, on the real chain of a
// match's server: two seats, seat 1 researches the technology through AHOLPlayerState::AddTechnology (as the research queue does), a striker of each seat hits a victim
// of the other, and the FIRST BLOW is read on the victim's health after HOLCombatProcessor ran (never a value typed by hand: the expected blow is HOLCombat::GetDamage
// of the table's rows with the percent the player state gives). The pairs the technology does not name are the controls.
namespace HOLDawnTechEffectsTestDetail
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

	static bool GetType(FAutomationTestBase& Test, const FName Name, FHOLUnitTypeConstants& OutConstants)
	{
		const UDataTable* UnitTypes = GetDefault<UHOLSimulationSettings>()->UnitTypesTable.LoadSynchronous();
		const FHOLUnitTypeRow* Row = UnitTypes ? UnitTypes->FindRow<FHOLUnitTypeRow>(Name, TEXT("Dawn tech test")) : nullptr;
		if (!Test.TestNotNull(*FString::Printf(TEXT("%s in the unit type table"), *Name.ToString()), Row))
		{
			return false;
		}
		OutConstants = Row->ToConstants(Name);
		return true;
	}
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLDawnVersusTechnologiesTest, "HeroesOfLiberty.Technologies.DawnVersusCategory", EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLDawnVersusTechnologiesTest::RunTest(const FString& Parameters)
{
	IConsoleVariable* CombatEnabled = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Combat.Enabled"));
	if (!TestNotNull(TEXT("hol.Combat.Enabled"), CombatEnabled))
	{
		return false;
	}
	const int32 FormerEnabled = CombatEnabled->GetInt();
	CombatEnabled->Set(1, ECVF_SetByCode);
	HOLDawnTechEffectsTestDetail::FSeats Seats = HOLDawnTechEffectsTestDetail::MakeSeats();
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
		// As HeroesOfLiberty.Technologies.LegionPoisonedBlades: born again until its identifier is a multiple of 4 (one search step of 4).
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
		// One striker of AttackerSlot against a victim of the other seat (100000 health each, so nobody dies and the victim's own blows change nothing): the first blow
		// is the first drop of the victim's health. Each pair at its own place.
		double Place_Y = 0.0;
		const auto FirstBlow = [&](const FName Attacker, const int32 AttackerSlot, const FName Victim, float& OutBlow) -> bool
		{
			Place_Y += 8000.0;
			const uint32 Striker = Place(Attacker, AttackerSlot, FVector(0.0, Place_Y, 0.0));
			const uint32 Target = Place(Victim, 1 - AttackerSlot, FVector(150.0, Place_Y, 0.0));
			bool bStruck = false;
			if (StateOf(Striker) && StateOf(Target))
			{
				RunSteps(StepSeconds);
				StateOf(Striker)->CurrentHealth = 100000.f;
				StateOf(Target)->CurrentHealth = 100000.f;
				for (int32 Count = 0; Count < FMath::CeilToInt(6.f / StepSeconds) && !bStruck; ++Count)
				{
					RunSteps(StepSeconds);
					const float Now = StateOf(Target) ? StateOf(Target)->CurrentHealth : 100000.f;
					bStruck = Now < 100000.f;
					OutBlow = 100000.f - Now;
				}
			}
			const uint32 Gone[] = { Striker, Target };
			Units->RequestDestroyUnits(Gone);
			Units->FlushDestructions();
			return bStruck;
		};

		FHOLUnitTypeConstants Halberdier, Knight, ManAtArms, Zombie, Spearman;
		const bool bTable = HOLDawnTechEffectsTestDetail::GetType(*this, FName(TEXT("Halberdier")), Halberdier)
			&& HOLDawnTechEffectsTestDetail::GetType(*this, FName(TEXT("VirtuousKnight")), Knight)
			&& HOLDawnTechEffectsTestDetail::GetType(*this, FName(TEXT("ManAtArms")), ManAtArms)
			&& HOLDawnTechEffectsTestDetail::GetType(*this, FName(TEXT("Zombie")), Zombie)
			&& HOLDawnTechEffectsTestDetail::GetType(*this, FName(TEXT("Spearman")), Spearman);
		if (TestTrue(TEXT("the unit table has the five types"), bTable))
		{
			Seats.Learned->AddTechnology(FName(TEXT("TemperedHalberds")), FVector2D::ZeroVector);
			Seats.Learned->AddTechnology(FName(TEXT("BlessingOfArms")), FVector2D::ZeroVector);
			const int32 HalberdsPercent = Seats.Learned->GetTechnologyBonusPercent(HOLTechnology::HalberdierVsHeavyInfantryStat);
			const int32 BlessingPercent = Seats.Learned->GetTechnologyBonusPercent(HOLTechnology::KnightAndHalberdierVsProfaneStat);
			TestTrue(TEXT("the table gives the Tempered Halberds a percent"), HalberdsPercent > 0);
			TestTrue(TEXT("the table gives the Blessing of Arms a percent"), BlessingPercent > 0);
			TestEqual(TEXT("the other seat has no Halberds"), Seats.Plain->GetTechnologyBonusPercent(HOLTechnology::HalberdierVsHeavyInfantryStat), 0);
			TestEqual(TEXT("the other seat has no Blessing"), Seats.Plain->GetTechnologyBonusPercent(HOLTechnology::KnightAndHalberdierVsProfaneStat), 0);

			// What the table gives: the blow of the striker's row on the victim's row with the percent the technology adds (the Forge's percents are 0 here).
			const auto Expected = [](const FHOLUnitTypeConstants& From, const FHOLUnitTypeConstants& To, const int32 Percent)
			{
				return HOLCombat::GetDamage(From, To, 1, 0, Percent, 0, 0);
			};
			const auto CheckBlow = [&](const TCHAR* What, const FName Attacker, const int32 Slot, const FName Victim, const FHOLUnitTypeConstants& From, const FHOLUnitTypeConstants& To, const int32 Percent)
			{
				float Blow = 0.f;
				if (TestTrue(*FString::Printf(TEXT("%s: the striker hits"), What), FirstBlow(Attacker, Slot, Victim, Blow)))
				{
					TestEqual(*FString::Printf(TEXT("%s: the first blow is the table's with %d %%"), What, Percent), Blow, Expected(From, To, Percent), 0.05f);
				}
			};

			// Tempered Halberds: the Halberdier of the learned seat hits HeavyInfantry harder; the other seat's does not.
			CheckBlow(TEXT("learned Halberdier on a Man-at-arms"), FName(TEXT("Halberdier")), 1, FName(TEXT("ManAtArms")), Halberdier, ManAtArms, HalberdsPercent);
			CheckBlow(TEXT("plain Halberdier on a Man-at-arms"), FName(TEXT("Halberdier")), 0, FName(TEXT("ManAtArms")), Halberdier, ManAtArms, 0);
			// ... not on a target outside the category (the Zombie is not HeavyInfantry), and not the Knight (not the halberds')
			CheckBlow(TEXT("learned Halberdier on a Spearman (not heavy)"), FName(TEXT("Halberdier")), 1, FName(TEXT("Spearman")), Halberdier, Spearman, 0);
			CheckBlow(TEXT("learned Knight on a Man-at-arms (halberds are not his)"), FName(TEXT("VirtuousKnight")), 1, FName(TEXT("ManAtArms")), Knight, ManAtArms, 0);

			// Blessing of Arms: the Knight and the Halberdier of the learned seat hit Profane harder; the other seat's do not; a Spearman of the learned seat does not.
			CheckBlow(TEXT("learned Knight on a Zombie (profane)"), FName(TEXT("VirtuousKnight")), 1, FName(TEXT("Zombie")), Knight, Zombie, BlessingPercent);
			CheckBlow(TEXT("learned Halberdier on a Zombie (profane)"), FName(TEXT("Halberdier")), 1, FName(TEXT("Zombie")), Halberdier, Zombie, BlessingPercent);
			CheckBlow(TEXT("plain Knight on a Zombie"), FName(TEXT("VirtuousKnight")), 0, FName(TEXT("Zombie")), Knight, Zombie, 0);
			CheckBlow(TEXT("learned Spearman on a Zombie (not named)"), FName(TEXT("Spearman")), 1, FName(TEXT("Zombie")), Spearman, Zombie, 0);
			CheckBlow(TEXT("learned Knight on a Man-at-arms (not profane)"), FName(TEXT("VirtuousKnight")), 1, FName(TEXT("ManAtArms")), Knight, ManAtArms, 0);
		}
	}
	HOLDawnTechEffectsTestDetail::DestroySeats(Seats);
	CombatEnabled->Set(FormerEnabled, ECVF_SetByCode);
	return true;
}

// The pure rule itself, on the categories of the table (its single source for the processor): the pairs it names and those it does not.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLDawnVersusRuleTest, "HeroesOfLiberty.Technologies.DawnVersusRule", EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLDawnVersusRuleTest::RunTest(const FString& Parameters)
{
	const int32 Heavy = HOLArmorCategoryBit(EHOLArmorCategory::HeavyInfantry);
	const int32 Profane = HOLArmorCategoryBit(EHOLArmorCategory::Profane);
	const int32 Light = HOLArmorCategoryBit(EHOLArmorCategory::LightInfantry);
	TestEqual(TEXT("Halberdier on HeavyInfantry: the halberds' percent"), HOLTechnology::GetVersusAttackPercent(FName(TEXT("Halberdier")), Heavy, 10, 20), 10);
	TestEqual(TEXT("Halberdier on Profane: the blessing's percent"), HOLTechnology::GetVersusAttackPercent(FName(TEXT("Halberdier")), Profane, 10, 20), 20);
	TestEqual(TEXT("Knight on Profane: the blessing's percent"), HOLTechnology::GetVersusAttackPercent(FName(TEXT("VirtuousKnight")), Profane, 10, 20), 20);
	TestEqual(TEXT("Halberdier on a heavy Profane (Damned Warrior): both add"), HOLTechnology::GetVersusAttackPercent(FName(TEXT("Halberdier")), Heavy | Profane, 10, 20), 30);
	TestEqual(TEXT("Knight on HeavyInfantry: nothing (not the halberds')"), HOLTechnology::GetVersusAttackPercent(FName(TEXT("VirtuousKnight")), Heavy, 10, 20), 0);
	TestEqual(TEXT("Halberdier on LightInfantry: nothing"), HOLTechnology::GetVersusAttackPercent(FName(TEXT("Halberdier")), Light, 10, 20), 0);
	TestEqual(TEXT("Spearman on Profane: nothing"), HOLTechnology::GetVersusAttackPercent(FName(TEXT("Spearman")), Profane, 10, 20), 0);
	TestEqual(TEXT("no technology: nothing"), HOLTechnology::GetVersusAttackPercent(FName(TEXT("Halberdier")), Heavy | Profane, 0, 0), 0);
	return true;
}

#endif
