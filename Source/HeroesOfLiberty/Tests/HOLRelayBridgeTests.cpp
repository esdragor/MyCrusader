// Copyright Epic Games, Inc. All Rights Reserved.

#include "Engine/Engine.h"
#include "Engine/World.h"
#include "Misc/AutomationTest.h"
#include "Match/HOLGameState.h"
#include "Simulation/HOLHeroLibrary.h"
#include "Simulation/HOLRelayBoard.h"

#if WITH_DEV_AUTOMATION_TESTS

namespace
{
	// AHOLGameState::GetFactionResource is private in C++ (the script reads it by reflection): read the gauge the same way (as HOLZoneEffectTests.cpp).
	int32 ReadFactionGauge(AHOLGameState* State, const int32 Slot)
	{
		UFunction* Getter = State ? State->FindFunction(TEXT("GetFactionResource")) : nullptr;
		if (!Getter)
		{
			return -1;
		}
		struct { int32 Slot; int32 ReturnValue; } Params{ Slot, 0 };
		State->ProcessEvent(Getter, &Params);
		return Params.ReturnValue;
	}
}

// Bascule Relay (D830/D836 point 3, AngelscriptInProgress.md): the server asks the script's rule through UHOLRelayBoard
// (Script/Relays/HOLRelayBoardScript.as -> HOLRelay::StepWith / TerritoryXPAt of HOLRelayRules.as). The C++ copy of the rules is removed (the script is the
// only source), so the test checks the script's answers by hand-computed values, through the server's own entry points (StepForRelay, TerritoryXPFor).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLRelayServerBoardTest, "HeroesOfLiberty.Relay.ServerBoard",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLRelayServerBoardTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	UHOLRelayBoard* Board = UHOLRelayBoard::Find(World);
	if (TestNotNull(TEXT("the script board of the relays"), Board))
	{
		const TArray<int32> Teams = {0, 1};

		// Slot 0 alone in a neutral relay: the count goes up, and at HoldSteps (3) the relay is its own.
		FHOLRelayBoardState State;
		State = Board->StepNow(State, {5, 0}, Teams, 3, 2);
		TestEqual(TEXT("First step: slot 0 fills the count"), State.Taker, 0);
		TestEqual(TEXT("First step: one step held"), State.Held, 1);
		State = Board->StepNow(State, {5, 0}, Teams, 3, 2);
		State = Board->StepNow(State, {5, 0}, Teams, 3, 2);
		TestEqual(TEXT("Third step: the relay goes to slot 0"), State.Owner, 0);
		TestEqual(TEXT("Third step: the count starts again"), State.Held, 0);

		// A unit of the owner freezes the count; nobody adverse makes it recede by DecaySteps, to 0.
		FHOLRelayBoardState Held;
		Held.Owner = 0;
		Held.Taker = 1;
		Held.Held = 2;
		TestEqual(TEXT("A defender freezes the count"), Board->StepNow(Held, {1, 3}, Teams, 10, 2).Held, 2);
		TestEqual(TEXT("Nobody adverse: the count recedes by two"), Board->StepNow(Held, {0, 0}, Teams, 10, 2).Held, 0);

		// The server's entry point goes through the board: slot 0 alone in a neutral relay fills one step.
		const FHOLRelayState Neutral;
		const FHOLRelayState First = UHOLRelayBoard::StepForRelay(World, Neutral, {5, 0}, Teams, 3, 2);
		TestEqual(TEXT("StepForRelay goes through the board: the taker"), First.Taker, 0);
		TestEqual(TEXT("StepForRelay goes through the board: one step held"), First.Held, 1);

		// Territory XP: one relay and one secondary centre at 10 steps a second give 20 x steps per 600: one XP in 30 steps, nothing carried left.
		int32 Carry = 0;
		int32 Total = 0;
		for (int32 Step = 0; Step < 30; ++Step)
		{
			const int32 Award = UHOLRelayBoard::TerritoryXPFor(World, Carry, 1, 1, 10);
			Total += Award;
		}
		TestEqual(TEXT("Thirty steps of one relay and one centre at 10 Hz give 1 XP"), Total, 1);
		TestEqual(TEXT("and nothing is carried"), Carry, 0);
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

// A5e (AubeInProgress.md, D345): the relay's index reaches the script board (FHOLRelayBoardState::Index), which keeps the Dawn's pressure count per
// relay and pays Honor into the gauge of the owner's slot. Hand-computed from the values HOLDawnValues.as holds (HonorHoldPressureSeconds 10,
// HonorHoldGain 1): ten seconds of enemy pressure on a relay the Dawn (slot 0, the faction of a state without a launch configuration) owns give 1 Honor.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLRelayHonorHoldTest, "HeroesOfLiberty.Relay.HonorHold",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLRelayHonorHoldTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	AHOLGameState* State = World->SpawnActor<AHOLGameState>();
	if (TestNotNull(TEXT("game state"), State) && TestNotNull(TEXT("the script board of the relays"), UHOLRelayBoard::Find(World)))
	{
		const TArray<int32> Teams = {0, 1};
		const TArray<int32> EnemyInside = {0, 3};
		const int32 StepsOfPressure = 10 * FMath::Max(1, UHOLHeroLibrary::GetSimulationRateHz());
		const int32 NeverCaptured = 1000000;

		FHOLRelayState Owned;
		Owned.Owner = 0;

		// A caller that does not say which relay (index -1) pays nothing: the memory is per relay.
		FHOLRelayState Anonymous = Owned;
		for (int32 Step = 0; Step < StepsOfPressure; ++Step)
		{
			Anonymous = UHOLRelayBoard::StepForRelay(World, Anonymous, EnemyInside, Teams, NeverCaptured, 2);
		}
		TestEqual(TEXT("Without a relay index the Dawn earns nothing"), ReadFactionGauge(State, 0), 0);

		// Relay 4, one step short of ten seconds of pressure: still nothing; the next step pays 1 Honor.
		FHOLRelayState Relay = Owned;
		for (int32 Step = 0; Step < StepsOfPressure - 1; ++Step)
		{
			Relay = UHOLRelayBoard::StepForRelay(World, Relay, EnemyInside, Teams, NeverCaptured, 2, 4);
		}
		TestEqual(TEXT("One step short of ten seconds of pressure: no Honor yet"), ReadFactionGauge(State, 0), 0);
		Relay = UHOLRelayBoard::StepForRelay(World, Relay, EnemyInside, Teams, NeverCaptured, 2, 4);
		TestEqual(TEXT("Ten seconds of pressure on a relay the Dawn owns pay 1 Honor"), ReadFactionGauge(State, 0), 1);
		TestEqual(TEXT("and the relay is still the Dawn's"), Relay.Owner, 0);

		// The count is the relay's own: a step on relay 5 does not finish relay 4's count.
		FHOLRelayState Other = Owned;
		Other = UHOLRelayBoard::StepForRelay(World, Other, EnemyInside, Teams, NeverCaptured, 2, 5);
		TestEqual(TEXT("One step on another relay pays nothing"), ReadFactionGauge(State, 0), 1);
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

#endif
