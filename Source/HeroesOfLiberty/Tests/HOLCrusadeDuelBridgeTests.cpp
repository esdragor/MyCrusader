// Copyright Epic Games, Inc. All Rights Reserved.

#include "Engine/Engine.h"
#include "Engine/World.h"
#include "Match/HOLStartRules.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLCrusadeBoard.h"
#include "Simulation/HOLCrusadeSubsystem.h"
#include "Simulation/HOLDuelSubsystem.h"
#include "Simulation/HOLHeroSubsystem.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"

#if WITH_DEV_AUTOMATION_TESTS

// SAURON-1329a (GDD 13.7, D100): the won duel reaches the crusade. The chain is the real one: two heroes born by the unit subsystem, the duel
// begun by the script book (Script/Duel/HOLDuelLedger.as), the hero subsystem's step end telling the book (UHOLDuelSubsystem::TickNow), the
// book noting the winner (TakePendingVictories), then UHOLCrusadeSubsystem::NoteDuelVictory raising the winner's glory. No rank is typed in:
// it is the one the script rule (HOLCrusadeBonuses) answered for the slot that won.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeDuelBridgeTest, "HeroesOfLiberty.Crusade.DuelBridge",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeDuelBridgeTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>();
	UHOLHeroSubsystem* Heroes = World->GetSubsystem<UHOLHeroSubsystem>();
	UHOLCrusadeSubsystem* Crusade = World->GetSubsystem<UHOLCrusadeSubsystem>();
	UHOLDuelSubsystem* Duels = UHOLDuelSubsystem::Find(World);
	if (TestNotNull(TEXT("units"), Units) && TestNotNull(TEXT("simulation"), Simulation) && TestNotNull(TEXT("heroes"), Heroes)
		&& TestNotNull(TEXT("the crusade subsystem"), Crusade) && TestNotNull(TEXT("the script book of duels"), Duels)
		&& TestNotNull(TEXT("the script crusade board"), UHOLCrusadeBoard::Find(World)))
	{
		Heroes->BindSteps();
		int64 Step = 0;
		const auto RunStep = [Simulation, Units, &Step]
		{
			++Step;
			Simulation->GetOnStepStarted().Broadcast(Step);
			Units->ServeBirthRequests();
			Units->FlushDestructions();
			Simulation->GetOnStepEnded().Broadcast(Step);
		};
		// As HeroesOfLiberty.Duel.ProtectedInMatch: born again until its identifier is a multiple of 4 (one search step of 4).
		const auto PlaceHero = [Units](const int32 Owner, const FVector& Location)
		{
			for (int32 Attempt = 0; Attempt < 8; ++Attempt)
			{
				TArray<uint32> Before;
				Units->GetAllUnitIds(Before);
				FHOLUnitSpawnRequest Request;
				Request.TypeName = FHOLStartRules::HeroTypeName;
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

		constexpr int32 Winner = 0;
		constexpr int32 Loser = 2;
		const uint32 HeroWinner = PlaceHero(Winner, FVector(0.0, 0.0, 0.0));
		const uint32 HeroLoser = PlaceHero(Loser, FVector(-150.0, 0.0, 0.0));
		if (TestTrue(TEXT("the two heroes are born"), HeroWinner != 0 && HeroLoser != 0))
		{
			RunStep();
			TestEqual(TEXT("before the duel the winner holds no glory"), Crusade->GetGloryRanks(Winner), 0);
			if (TestTrue(TEXT("the duel begins"), Duels->BeginDuelNow(Winner, Loser)))
			{
				const int32 EndedBefore = Duels->GetNumEnded();
				Units->KillUnitsOfOwner(Loser, FHOLStartRules::HeroTypeName);
				for (int32 Index = 0; Index < 4; ++Index)
				{
					RunStep();
				}
				TestEqual(TEXT("the duel ended once the hero fell"), Duels->GetNumEnded(), EndedBefore + 1);
				TestEqual(TEXT("the winner of the duel gained one glory rank (D100)"), Crusade->GetGloryRanks(Winner), 1);
				TestEqual(TEXT("the loser gained none"), Crusade->GetGloryRanks(Loser), 0);
			}
		}
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
