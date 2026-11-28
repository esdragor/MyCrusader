// Copyright Epic Games, Inc. All Rights Reserved.

#include "Buildings/HOLBuilding.h"
#include "Buildings/HOLProductionSubsystem.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "GameFramework/GameStateBase.h"
#include "HeroesOfLibertyGameModeBase.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchConfig.h"
#include "Match/HOLMatchSettings.h"
#include "Match/HOLSpecializationSubsystem.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLUnitSubsystem.h"

#if WITH_DEV_AUTOMATION_TESTS

// D937 (GALADRIEL-1329b): the Legions' Damned Warrior costs 20 % less while one Damned Pit of the payer stands (HOLLegionsValues::PitWarriorCostPercentOff,
// HOLPitEffectRules::ScaledCost, script), through the real chain: UHOLProductionSubsystem::GetCost (which the queue reads) -> UHOLSpecializationSubsystem::UnitCostOf
// -> the script board's ScriptUnitCost. Seat 1 is the Legions, seat 0 the Dawn; the Pit is a real finished AHOLBuilding; destroyed, the discount is gone.
namespace UE::HeroesOfLiberty::Tests::PitCost
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;

	struct FWorld
	{
		UWorld* World = nullptr;
		AHOLGameState* State = nullptr;
		bool bReady = false;

		FWorld()
		{
			World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
			FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
			Context.SetCurrentWorld(World);
			World->InitializeActorsForPlay(FURL());
			State = World->SpawnActor<AHOLGameState>();
			UHOLProductionSubsystem* Production = World->GetSubsystem<UHOLProductionSubsystem>();
			if (!State || !Production || !World->GetSubsystem<UHOLUnitSubsystem>())
			{
				return;
			}
			FHOLMatchConfig Config = FHOLMatchConfig::MakeDefault();
			for (int32 Index = 0; Index < Config.Slots.Num(); ++Index)
			{
				Config.Slots[Index].State = Index < 2 ? EHOLSlotState::AI : EHOLSlotState::Closed;
				Config.Slots[Index].ColorIndex = Index;
				Config.Slots[Index].Faction = Index == 1 ? EHOLFaction::BlackLegions : EHOLFaction::DawnOrder;
			}
			State->InitVictory(Config);
			AHeroesOfLibertyGameModeBase::SpawnAIPlayerStates(*World, Config, GetDefault<UHOLMatchSettings>()->StartingResources);
			Production->OnWorldBeginPlay(*World);
			bReady = true;
		}

		~FWorld()
		{
			GEngine->DestroyWorldContext(World);
			World->DestroyWorld(false);
		}
	};
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLPitWarriorCostTest, "HeroesOfLiberty.Production.PitWarriorCost", UE::HeroesOfLiberty::Tests::PitCost::Flags)
bool FHOLPitWarriorCostTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::PitCost;
	FWorld Test;
	UHOLProductionSubsystem* Production = Test.World ? Test.World->GetSubsystem<UHOLProductionSubsystem>() : nullptr;
	if (!TestTrue(TEXT("test world ready"), Test.bReady) || !TestNotNull(TEXT("production subsystem"), Production)
		|| !TestNotNull(TEXT("the script board"), UHOLSpecializationSubsystem::Find(Test.World)))
	{
		return false;
	}
	const FName Warrior(TEXT("DamnedWarrior"));
	const FName Spearman(TEXT("Spearman"));
	const FHOLResources Base = Production->GetCost(Warrior, 1).Resources;
	const FHOLResources SpearmanBase = Production->GetCost(Spearman, 1).Resources;
	TestTrue(TEXT("the Damned Warrior has a cost in the table"), Base.Food > 0 && Base.Gold > 0);

	// A Damned Pit of seat 0 (the Dawn) does not discount seat 1's Warrior; none stands for seat 1 yet.
	AHOLBuilding* DawnPit = Test.World->SpawnActor<AHOLBuilding>(FVector(4000.0, 0.0, 0.0), FRotator::ZeroRotator);
	if (!TestNotNull(TEXT("a Pit"), DawnPit))
	{
		return false;
	}
	DawnPit->Setup(FName(TEXT("DamnedPit")), 0, 0);
	TestEqual(TEXT("another seat's Pit: no discount (food)"), Production->GetCost(Warrior, 1).Resources.Food, Base.Food);

	// Seat 1's own Pit stands: 20 % less, on food and gold alike, rounded down; another unit type keeps its cost.
	AHOLBuilding* Pit = Test.World->SpawnActor<AHOLBuilding>(FVector(-4000.0, 0.0, 0.0), FRotator::ZeroRotator);
	if (!TestNotNull(TEXT("seat 1's Pit"), Pit))
	{
		return false;
	}
	Pit->Setup(FName(TEXT("DamnedPit")), 1, 1);
	const FHOLResources Cheaper = Production->GetCost(Warrior, 1).Resources;
	TestEqual(TEXT("a standing Pit: the Warrior's food is 20 % less"), Cheaper.Food, Base.Food * 80 / 100);
	TestEqual(TEXT("a standing Pit: the Warrior's gold is 20 % less"), Cheaper.Gold, Base.Gold * 80 / 100);
	TestEqual(TEXT("a standing Pit: wood and stone stay at 0"), Cheaper.Wood + Cheaper.Stone, Base.Wood + Base.Stone);
	TestEqual(TEXT("a standing Pit: the Spearman's cost is the table's"), Production->GetCost(Spearman, 1).Resources.Food, SpearmanBase.Food);
	TestEqual(TEXT("seat 0 owns a Pit too (spawned above): its own discount, each seat reads its own Pits"), Production->GetCost(Warrior, 0).Resources.Food, Base.Food * 80 / 100);

	// A second Pit does not stack.
	AHOLBuilding* SecondPit = Test.World->SpawnActor<AHOLBuilding>(FVector(-8000.0, 0.0, 0.0), FRotator::ZeroRotator);
	if (!TestNotNull(TEXT("seat 1's second Pit"), SecondPit))
	{
		return false;
	}
	SecondPit->Setup(FName(TEXT("DamnedPit")), 1, 1);
	TestEqual(TEXT("two standing Pits: the same 20 % (no stacking)"), Production->GetCost(Warrior, 1).Resources.Food, Cheaper.Food);

	// Both destroyed: the discount is gone.
	Pit->Destroy();
	SecondPit->Destroy();
	TestEqual(TEXT("no Pit stands: the table's cost again"), Production->GetCost(Warrior, 1).Resources.Food, Base.Food);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
