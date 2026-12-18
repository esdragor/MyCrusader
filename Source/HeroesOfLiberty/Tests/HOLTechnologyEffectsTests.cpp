// Copyright Epic Games, Inc. All Rights Reserved.

#include "Buildings/HOLBuilding.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "HeroesOfLibertyGameModeBase.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchConfig.h"
#include "Match/HOLMatchSettings.h"
#include "Match/HOLPlayerState.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitView.h"
#include "Technologies/HOLTechnologyRules.h"

#if WITH_DEV_AUTOMATION_TESTS

// prio:130 (D695, ARWEN-1940), the health technologies on the real chain of a match's server (D838: the Mass simulation's tests stay C++). Two seats; seat 1
// researches the Veterans (CoreUnitHealth) and the Masonry (WallTowerHealth) through AHOLPlayerState::AddTechnology, as the research queue does. What is asserted is
// the EFFECT, computed by the code under test (UHOLUnitSubsystem views, AHOLBuilding::GetMaxHealth): the units of the base of seat 1 (a man-at-arms alive, one born
// after) have the percent more health and are at full health of it, its walls and towers have the percent more, and nothing else moves (the other seat, a Ram, a
// Peasant, a house). The percents are the ones the technology table gives, read through GetTechnologyBonusPercent.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLTechnologyHealthEffectsTest, "HeroesOfLiberty.Technologies.HealthEffects", EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLTechnologyHealthEffectsTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	AHOLGameState* State = World->SpawnActor<AHOLGameState>();
	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	bool bReady = State && Units;
	AHOLPlayerState* Plain = nullptr;
	AHOLPlayerState* Learned = nullptr;
	if (bReady)
	{
		FHOLMatchConfig Config = FHOLMatchConfig::MakeDefault();
		for (int32 Index = 0; Index < Config.Slots.Num(); ++Index)
		{
			Config.Slots[Index].State = Index < 2 ? EHOLSlotState::AI : EHOLSlotState::Closed;
		}
		State->InitVictory(Config);
		AHeroesOfLibertyGameModeBase::SpawnAIPlayerStates(*World, Config, GetDefault<UHOLMatchSettings>()->StartingResources);
		for (APlayerState* Each : State->PlayerArray)
		{
			AHOLPlayerState* HOLEach = Cast<AHOLPlayerState>(Each);
			if (HOLEach && HOLEach->GetPlayerIndex() == 0)
			{
				Plain = HOLEach;
			}
			else if (HOLEach && HOLEach->GetPlayerIndex() == 1)
			{
				Learned = HOLEach;
			}
		}
		bReady = Plain && Learned;
	}
	if (TestTrue(TEXT("test world ready"), bReady))
	{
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
			const bool bFound = UnitId != 0 && Units->GetUnitView(UnitId, View);
			if (!bFound)
			{
				View.MaxHealth = -1;
				View.Health = -1;
			}
			return View;
		};
		const FName Footman(TEXT("ManAtArms"));
		const uint32 PlainFoot = Born(Footman, 0, 0.0);
		const uint32 LearnedFoot = Born(Footman, 1, 0.0);
		const uint32 LearnedRam = Born(FName(TEXT("Ram")), 1, 600.0);
		const uint32 LearnedPeasant = Born(FName(TEXT("Peasant")), 1, 1200.0);
		AHOLBuilding* Walls[2] = { nullptr, nullptr };
		AHOLBuilding* Houses[2] = { nullptr, nullptr };
		for (int32 Slot = 0; Slot < 2; ++Slot)
		{
			Walls[Slot] = World->SpawnActor<AHOLBuilding>(FVector(Slot * 10000.0, 20000.0, 0.0), FRotator::ZeroRotator);
			Houses[Slot] = World->SpawnActor<AHOLBuilding>(FVector(Slot * 10000.0, 30000.0, 0.0), FRotator::ZeroRotator);
			if (Walls[Slot] && Houses[Slot])
			{
				Walls[Slot]->Setup(FName(TEXT("StoneWall")), static_cast<uint8>(Slot), 0);
				Houses[Slot]->Setup(HOLBuildingTypeNames::House, static_cast<uint8>(Slot), 0);
			}
		}
		if (TestTrue(TEXT("units and buildings are there"), PlainFoot && LearnedFoot && LearnedRam && LearnedPeasant && Walls[0] && Walls[1] && Houses[0] && Houses[1]))
		{
			const int32 FootBase = ViewOf(LearnedFoot).MaxHealth;
			const int32 RamBase = ViewOf(LearnedRam).MaxHealth;
			const int32 PeasantBase = ViewOf(LearnedPeasant).MaxHealth;
			const int32 WallBase = Walls[1]->GetMaxHealth();
			const int32 HouseBase = Houses[1]->GetMaxHealth();
			TestTrue(TEXT("the base figures are real"), FootBase > 0 && RamBase > 0 && PeasantBase > 0 && WallBase > 0 && HouseBase > 0);
			TestEqual(TEXT("before any technology, the wall of seat 1 is the table's"), Walls[1]->GetMaxHealth(), Walls[0]->GetMaxHealth());

			Learned->AddTechnology(FName(TEXT("Veterans")), FVector2D::ZeroVector);
			Learned->AddTechnology(FName(TEXT("Masonry")), FVector2D::ZeroVector);
			const int32 CorePercent = Learned->GetTechnologyBonusPercent(FName(TEXT("CoreUnitHealth")));
			const int32 WallPercent = Learned->GetTechnologyBonusPercent(FName(TEXT("WallTowerHealth")));
			TestTrue(TEXT("the table gives the Veterans and the Masonry a percent"), CorePercent > 0 && WallPercent > 0);

			// The living man-at-arms of seat 1: the percent more health, and it is whole at it (the raise counts as health, the damage taken staying).
			const FHOLUnitView RaisedFoot = ViewOf(LearnedFoot);
			TestEqual(TEXT("Veterans: the man-at-arms alive has the percent more health"), RaisedFoot.MaxHealth, FMath::RoundToInt(static_cast<float>(FootBase) * (1.f + 0.01f * CorePercent)));
			TestEqual(TEXT("Veterans: and is at full health of it"), RaisedFoot.Health, RaisedFoot.MaxHealth);
			// One born after has it from its birth.
			const uint32 LateFoot = Born(Footman, 1, 300.0);
			const FHOLUnitView LateView = ViewOf(LateFoot);
			TestEqual(TEXT("Veterans: a man-at-arms born after has the percent more"), LateView.MaxHealth, RaisedFoot.MaxHealth);
			TestEqual(TEXT("Veterans: and is born at full health of it"), LateView.Health, LateView.MaxHealth);
			// Nothing else moves.
			TestEqual(TEXT("Veterans: the other seat's man-at-arms is unchanged"), ViewOf(PlainFoot).MaxHealth, FootBase);
			TestEqual(TEXT("Veterans: a Ram is not a unit of the base"), ViewOf(LearnedRam).MaxHealth, RamBase);
			TestEqual(TEXT("Veterans: a Peasant is not a unit of the base"), ViewOf(LearnedPeasant).MaxHealth, PeasantBase);
			// Masonry: the walls and towers of the owner, not the other seat's, not a house.
			TestEqual(TEXT("Masonry: the wall of seat 1 has the percent more health"), Walls[1]->GetMaxHealth(), FMath::RoundToInt(static_cast<float>(WallBase) * (1.f + 0.01f * WallPercent)));
			TestEqual(TEXT("Masonry: the wall of the other seat is unchanged"), Walls[0]->GetMaxHealth(), WallBase);
			TestEqual(TEXT("Masonry: a house is not a wall"), Houses[1]->GetMaxHealth(), HouseBase);
			// A hit stays a hit: the wall's health is its (higher) maximum less the damage taken.
			Walls[1]->TakeDamagePoints(100);
			TestEqual(TEXT("Masonry: the damage taken comes off the raised maximum"), Walls[1]->GetHealth(), Walls[1]->GetMaxHealth() - 100);
			// Logistics: the percent is the table's (the walk itself is the order processor's, HOLUnitOrderProcessor.cpp GetTypeSpeed).
			Learned->AddTechnology(FName(TEXT("Logistics")), FVector2D::ZeroVector);
			TestTrue(TEXT("Logistics: ArmyMarchSpeed has its percent"), Learned->GetTechnologyBonusPercent(HOLTechnology::ArmyMarchSpeedStat) > 0);
			TestEqual(TEXT("Logistics: the other seat has none"), Plain->GetTechnologyBonusPercent(HOLTechnology::ArmyMarchSpeedStat), 0);
		}
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

#endif
