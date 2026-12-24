// Copyright Epic Games, Inc. All Rights Reserved.

#include "Buildings/HOLBuilding.h"
#include "Commands/HOLCommandScriptLibrary.h"
#include "Commands/HOLCommandSubsystem.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "Match/HOLGameState.h"
#include "Match/HOLPlayerState.h"
#include "Misc/AutomationTest.h"
#include "Player/HOLFollowBridge.h"
#include "Player/HOLPlayerController.h"
#include "Simulation/HOLUnitScriptLibrary.h"
#include "Simulation/HOLUnitSubsystem.h"

#if WITH_DEV_AUTOMATION_TESTS

// GLORFINDEL-1122a (L22-5): the Follow bridge is an INSTANCE owned by the controller, never the class's default object (a script call on the CDO
// answered 19 727 errors "requires WorldContext"). On the real chain: GetFor(Controller) -> the script class's NewObject, kept by the controller.
namespace UE::HeroesOfLiberty::Tests::FollowBridge
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;

	/** A game world with a controller, the game state and the unit subsystem: enough for the bridge's real chain (right click, step, manual order). */
	struct FWorld
	{
		UWorld* World = nullptr;
		AHOLPlayerController* Controller = nullptr;
		UHOLUnitSubsystem* Units = nullptr;
		UHOLCommandSubsystem* Commands = nullptr;

		bool Create()
		{
			World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
			FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
			Context.SetCurrentWorld(World);
			World->InitializeActorsForPlay(FURL());
			World->SetGameState(World->SpawnActor<AHOLGameState>());
			Controller = World->SpawnActor<AHOLPlayerController>();
			Units = World->GetSubsystem<UHOLUnitSubsystem>();
			Commands = World->GetSubsystem<UHOLCommandSubsystem>();
			return World && Controller && Units && Commands;
		}

		void Destroy()
		{
			if (World)
			{
				GEngine->DestroyWorldContext(World);
				World->DestroyWorld(false);
				World = nullptr;
			}
		}

		uint32 Place(const FName Type, const FVector& Location)
		{
			TArray<uint32> Before;
			Units->GetAllUnitIds(Before);
			FHOLUnitSpawnRequest Request;
			Request.TypeName = Type;
			Request.Count = 1;
			Request.OwnerPlayer = 0;
			Request.Center = Location;
			Units->RequestUnits(Request);
			Units->ServeBirthRequests();
			TArray<uint32> After;
			Units->GetAllUnitIds(After);
			After.RemoveAll([&Before](const uint32 Id) { return Before.Contains(Id); });
			return After.Num() == 1 ? After[0] : 0;
		}

		bool QueuesMoveFor(const uint32 UnitId)
		{
			const TArray<FHOLScriptOrderRead> Orders = UHOLCommandScriptLibrary::ConsumeMoves(Commands);
			for (const FHOLScriptOrderRead& Order : Orders)
			{
				if (Order.Kind == FName(TEXT("Move")) && Order.UnitIds.Contains(static_cast<int32>(UnitId)))
				{
					return true;
				}
			}
			return false;
		}
	};
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLFollowBridgeIsAnInstanceTest, "HeroesOfLiberty.Follow.BridgeIsAnInstanceOfTheController", UE::HeroesOfLiberty::Tests::FollowBridge::Flags)

bool FHOLFollowBridgeIsAnInstanceTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	AHOLPlayerController* First = World->SpawnActor<AHOLPlayerController>();
	AHOLPlayerController* Second = World->SpawnActor<AHOLPlayerController>();
	if (!TestNotNull(TEXT("The first controller"), First) || !TestNotNull(TEXT("The second controller"), Second))
	{
		GEngine->DestroyWorldContext(World);
		World->DestroyWorld(false);
		return false;
	}

	UHOLFollowBridge* Bridge = UHOLFollowBridge::GetFor(First);
	if (TestNotNull(TEXT("The script class (Script/Orders/HOLFollowBridge.as) gives a bridge"), Bridge))
	{
		TestFalse(TEXT("The bridge is not the class's default object (RF_ClassDefaultObject)"), Bridge->HasAnyFlags(RF_ClassDefaultObject));
		TestEqual(TEXT("The bridge belongs to its controller (GetOuter)"), Bridge->GetOuter(), static_cast<UObject*>(First));
		TestTrue(TEXT("It is an instance of the script class, not of the abstract base"), Bridge->GetClass() != UHOLFollowBridge::StaticClass());

		// The effect: one bridge per controller (the state of a Follow is the controller's), stable from one call to the next.
		TestTrue(TEXT("The same controller gets the same bridge again"), UHOLFollowBridge::GetFor(First) == Bridge);
		UHOLFollowBridge* OtherBridge = UHOLFollowBridge::GetFor(Second);
		TestNotNull(TEXT("The second controller has its bridge"), OtherBridge);
		TestTrue(TEXT("Another controller gets another bridge"), OtherBridge != Bridge);
		if (OtherBridge)
		{
			TestEqual(TEXT("The second bridge belongs to the second controller"), OtherBridge->GetOuter(), static_cast<UObject*>(Second));
		}
	}
	TestTrue(TEXT("No controller, no bridge"), UHOLFollowBridge::GetFor(nullptr) == nullptr);

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

// GLORFINDEL-1600 (prio:233): the binding of "no order" (empty move queue + Activity Idle), read by the Follow step so it never queues over a
// player's order (HOLFollowBridge.as passes !IsUnitIdle as bPlayerOrderActive). A unit born with no order is Idle; no world or an unknown id is not.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLFollowUnitIsIdleTest, "HeroesOfLiberty.Follow.UnitIsIdle", UE::HeroesOfLiberty::Tests::FollowBridge::Flags)

bool FHOLFollowUnitIsIdleTest::RunTest(const FString& Parameters)
{
	TestFalse(TEXT("No world: not idle"), UHOLUnitScriptLibrary::IsUnitIdle(nullptr, 7));

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	World->SetGameState(World->SpawnActor<AHOLGameState>());
	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	if (TestNotNull(TEXT("The unit subsystem"), Units))
	{
		TestFalse(TEXT("An unknown unit id is not idle"), UHOLUnitScriptLibrary::IsUnitIdle(World, 987654));
		TArray<uint32> Before;
		Units->GetAllUnitIds(Before);
		FHOLUnitSpawnRequest Request;
		Request.TypeName = FName(TEXT("Spearman"));
		Request.Count = 1;
		Request.OwnerPlayer = 0;
		Request.Center = FVector::ZeroVector;
		Units->RequestUnits(Request);
		Units->ServeBirthRequests();
		TArray<uint32> After;
		Units->GetAllUnitIds(After);
		After.RemoveAll([&Before](const uint32 Id) { return Before.Contains(Id); });
		if (TestEqual(TEXT("One Spearman born"), After.Num(), 1))
		{
			TestTrue(TEXT("A born unit with no order is idle"), UHOLUnitScriptLibrary::IsUnitIdle(World, static_cast<int32>(After[0])));
		}
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

// GLORFINDEL-1600 (prio:236): the Suivre bridge on the real chain, model HOLSignalGroundMarkTests.cpp. A right click on an ally starts a Follow (Begin) and the
// step queues a Move for the follower; a manual order through the player's Request* path ends it (nothing queued afterwards).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLFollowRightClickOnAllyTest, "HeroesOfLiberty.Follow.RightClickOnAllyStartsFollow", UE::HeroesOfLiberty::Tests::FollowBridge::Flags)

bool FHOLFollowRightClickOnAllyTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::FollowBridge;
	FWorld Test;
	if (!Test.Create())
	{
		return false;
	}
	const uint32 Follower = Test.Place(FName(TEXT("Spearman")), FVector::ZeroVector);
	const uint32 Ally = Test.Place(FName(TEXT("Spearman")), FVector(3000.0, 0.0, 0.0));
	if (TestEqual(TEXT("A follower and an ally born"), Follower != 0 && Ally != 0, true))
	{
		const TArray<int32> Selected{ static_cast<int32>(Follower) };
		TestTrue(TEXT("A right click on an ally starts a Follow"), UHOLFollowBridge::NativeRightClickOnUnit(Test.Controller, Selected, static_cast<int32>(Ally), true));
		Test.World->TimeSeconds = 0.0;
		UHOLFollowBridge::NativeStep(Test.Controller, 0);
		TestTrue(TEXT("The Follow step queues a Move for the follower"), Test.QueuesMoveFor(Follower));
	}
	Test.Destroy();
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLFollowManualOrderEndsTest, "HeroesOfLiberty.Follow.ManualOrderEndsFollow", UE::HeroesOfLiberty::Tests::FollowBridge::Flags)

bool FHOLFollowManualOrderEndsTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::FollowBridge;
	FWorld Test;
	if (!Test.Create())
	{
		return false;
	}
	const uint32 Follower = Test.Place(FName(TEXT("Spearman")), FVector::ZeroVector);
	const uint32 Ally = Test.Place(FName(TEXT("Spearman")), FVector(3000.0, 0.0, 0.0));
	const TArray<int32> Selected{ static_cast<int32>(Follower) };

	// A manual order of the player ends the Follow through NativeManualOrder, the common gate every Request* path hits (RequestMoveUnits,
	// RequestGatherUnits, RequestBuildUnits... proved by code reading, prio:237). The test world has no script RPC actor, so calling a Request*
	// here would log "RpcRoute not sent" as an Error and fail the automation; the bridge's own entry point is called directly instead.
	if (TestTrue(TEXT("A right click on an ally starts a Follow"), UHOLFollowBridge::NativeRightClickOnUnit(Test.Controller, Selected, static_cast<int32>(Ally), true)))
	{
		const TArray<uint32> Manual{ Follower };
		UHOLFollowBridge::NativeManualOrder(Test.Controller, Manual);
		Test.World->TimeSeconds = 1.0;
		UHOLFollowBridge::NativeStep(Test.Controller, 0);
		TestFalse(TEXT("The manual order ended the Follow: no follow Move queued after it"), Test.QueuesMoveFor(Follower));
	}

	Test.Destroy();
	return true;
}

// GLORFINDEL-1342 (prio:214): a unit ability cast (RequestCastUnitAbility, the Monk's Seal of Light...) is a manual order of the caster: it ends the
// caster's Follow like every other Request* path. Called through the REAL Request* (not NativeManualOrder directly); the test world has no script RPC
// actor, so the route logs "RpcRoute: CastUnitAbility not sent" (an Error): declared expected here.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLFollowCastUnitAbilityEndsTest, "HeroesOfLiberty.Follow.CastUnitAbilityEndsFollow", UE::HeroesOfLiberty::Tests::FollowBridge::Flags)

bool FHOLFollowCastUnitAbilityEndsTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::FollowBridge;
	FWorld Test;
	if (!Test.Create())
	{
		return false;
	}
	const uint32 Follower = Test.Place(FName(TEXT("Spearman")), FVector::ZeroVector);
	const uint32 Ally = Test.Place(FName(TEXT("Spearman")), FVector(3000.0, 0.0, 0.0));
	const TArray<int32> Selected{ static_cast<int32>(Follower) };
	if (TestTrue(TEXT("A right click on an ally starts a Follow"), UHOLFollowBridge::NativeRightClickOnUnit(Test.Controller, Selected, static_cast<int32>(Ally), true)))
	{
		AddExpectedError(TEXT("CastUnitAbility not sent"), EAutomationExpectedErrorFlags::Contains, 0);
		Test.Controller->RequestCastUnitAbility(1, Follower, FVector::ZeroVector);
		Test.World->TimeSeconds = 1.0;
		UHOLFollowBridge::NativeStep(Test.Controller, 0);
		TestFalse(TEXT("The ability cast ended the caster's Follow: no follow Move queued after it"), Test.QueuesMoveFor(Follower));
	}

	Test.Destroy();
	return true;
}

// GLORFINDEL-1432 (prio:214): the same for the hero ability (RequestHeroAbility: the cry, the banner: a manual order of the slot's hero) and the Rage
// (RequestCastRage: a manual order of the units given). Through the REAL Request*; the test world has no script RPC actor, so each route logs
// "RpcRoute: <Name> not sent" (an Error): declared expected.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLFollowHeroAbilityEndsTest, "HeroesOfLiberty.Follow.HeroAbilityEndsFollow", UE::HeroesOfLiberty::Tests::FollowBridge::Flags)

bool FHOLFollowHeroAbilityEndsTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::FollowBridge;
	FWorld Test;
	if (!Test.Create())
	{
		return false;
	}
	AHOLPlayerState* PlayerState = Test.World->SpawnActor<AHOLPlayerState>();
	if (!TestNotNull(TEXT("player state spawned"), PlayerState))
	{
		Test.Destroy();
		return false;
	}
	PlayerState->SetMatchSlot(0, 0);
	Test.Controller->PlayerState = PlayerState;
	const uint32 Hero = Test.Place(FName(TEXT("Hero")), FVector::ZeroVector);
	const uint32 Ally = Test.Place(FName(TEXT("Spearman")), FVector(3000.0, 0.0, 0.0));
	const TArray<int32> Selected{ static_cast<int32>(Hero) };
	if (TestTrue(TEXT("A right click on an ally starts the hero's Follow"), UHOLFollowBridge::NativeRightClickOnUnit(Test.Controller, Selected, static_cast<int32>(Ally), true)))
	{
		AddExpectedError(TEXT("HeroAbility not sent"), EAutomationExpectedErrorFlags::Contains, 0);
		Test.Controller->RequestHeroAbility(EHOLHeroAbility::CloseRanks, FVector::ZeroVector);
		Test.World->TimeSeconds = 1.0;
		UHOLFollowBridge::NativeStep(Test.Controller, 0);
		TestFalse(TEXT("The hero ability ended the hero's Follow: no follow Move queued after it"), Test.QueuesMoveFor(Hero));
	}

	Test.Destroy();
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLFollowCastRageEndsTest, "HeroesOfLiberty.Follow.CastRageEndsFollow", UE::HeroesOfLiberty::Tests::FollowBridge::Flags)

bool FHOLFollowCastRageEndsTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::FollowBridge;
	FWorld Test;
	if (!Test.Create())
	{
		return false;
	}
	const uint32 Follower = Test.Place(FName(TEXT("Spearman")), FVector::ZeroVector);
	const uint32 Ally = Test.Place(FName(TEXT("Spearman")), FVector(3000.0, 0.0, 0.0));
	const TArray<int32> Selected{ static_cast<int32>(Follower) };
	if (TestTrue(TEXT("A right click on an ally starts a Follow"), UHOLFollowBridge::NativeRightClickOnUnit(Test.Controller, Selected, static_cast<int32>(Ally), true)))
	{
		AddExpectedError(TEXT("CastRage not sent"), EAutomationExpectedErrorFlags::Contains, 0);
		const TArray<uint32> Raging{ Follower };
		Test.Controller->RequestCastRage(Raging);
		Test.World->TimeSeconds = 1.0;
		UHOLFollowBridge::NativeStep(Test.Controller, 0);
		TestFalse(TEXT("The Rage cast ended the unit's Follow: no follow Move queued after it"), Test.QueuesMoveFor(Follower));
	}

	Test.Destroy();
	return true;
}

// GLORFINDEL-1137 (prio:214, REVUE-1122 gênant 3): the unit orders of the buttons and clicks (RequestMoveUnits, AttackMove, Stop, ToggleDeploy, MoveUnitsInLine,
// GatherUnits, AttackUnit) are manual orders: each ends the Follow of its units. ManualOrderEndsFollow calls NativeManualOrder directly; here each REAL Request* is
// called, so a Request* that loses its hook turns this test red. Each case starts a fresh Follow (right click on the ally), runs the Request*, then the order step
// at a later time: a follow Move queued after it is the bug (the order of the player overwritten by the Follow). The test world has no script RPC actor: every route
// logs "RpcRoute: <Order> not sent" (an Error), declared expected.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLFollowUnitRequestsEndTest, "HeroesOfLiberty.Follow.UnitRequestsEndFollow", UE::HeroesOfLiberty::Tests::FollowBridge::Flags)

bool FHOLFollowUnitRequestsEndTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::FollowBridge;
	FWorld Test;
	if (!Test.Create())
	{
		return false;
	}
	const uint32 Follower = Test.Place(FName(TEXT("Spearman")), FVector::ZeroVector);
	const uint32 Ally = Test.Place(FName(TEXT("Spearman")), FVector(3000.0, 0.0, 0.0));
	const TArray<int32> Selected{ static_cast<int32>(Follower) };
	const TArray<uint32> Units{ Follower };
	AddExpectedError(TEXT("not sent"), EAutomationExpectedErrorFlags::Contains, 0);

	const TCHAR* Names[] = { TEXT("RequestMoveUnits"), TEXT("RequestAttackMove"), TEXT("RequestStopUnits"), TEXT("RequestToggleDeploy"), TEXT("RequestMoveUnitsInLine"), TEXT("RequestGatherUnits"), TEXT("RequestAttackUnit") };
	for (int32 Case = 0; Case < UE_ARRAY_COUNT(Names); ++Case)
	{
		if (!TestTrue(FString::Printf(TEXT("%s: a right click on an ally starts a Follow"), Names[Case]), UHOLFollowBridge::NativeRightClickOnUnit(Test.Controller, Selected, static_cast<int32>(Ally), true)))
		{
			continue;
		}
		switch (Case)
		{
		case 0: Test.Controller->RequestMoveUnits(Units, FVector(500.0, 0.0, 0.0), false); break;
		case 1: Test.Controller->RequestAttackMove(Units, FVector(500.0, 0.0, 0.0), false); break;
		case 2: Test.Controller->RequestStopUnits(Units, false); break;
		case 3: Test.Controller->RequestToggleDeploy(Units); break;
		case 4: Test.Controller->RequestMoveUnitsInLine(Units, FVector::ZeroVector, FVector(500.0, 0.0, 0.0), false, false); break;
		case 5: Test.Controller->RequestGatherUnits(Units, 0, false); break;
		default: Test.Controller->RequestAttackUnit(Units, Ally, false); break;
		}
		Test.World->TimeSeconds += 1.0;
		UHOLFollowBridge::NativeStep(Test.Controller, 0);
		TestFalse(FString::Printf(TEXT("%s ended the Follow: no follow Move queued after it"), Names[Case]), Test.QueuesMoveFor(Follower));
	}

	Test.Destroy();
	return true;
}

// GLORFINDEL-1155 (prio:214, RECETTE-1122e): the orders that do NOT go through OrderAt (the construction by button RequestBuildUnits, the drop-off, the attack on a
// building) end the Follow of their units too. Through the REAL Request* with a building in the world; a Request* that loses its hook turns this test red (the
// follow Move queued after the order overwrites the player's order). The test world has no script RPC actor: each route logs "<Order> not sent", declared expected.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLFollowBuildingRequestsEndTest, "HeroesOfLiberty.Follow.BuildingRequestsEndFollow", UE::HeroesOfLiberty::Tests::FollowBridge::Flags)

bool FHOLFollowBuildingRequestsEndTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::FollowBridge;
	FWorld Test;
	if (!Test.Create())
	{
		return false;
	}
	const uint32 Follower = Test.Place(FName(TEXT("Spearman")), FVector::ZeroVector);
	const uint32 Ally = Test.Place(FName(TEXT("Spearman")), FVector(3000.0, 0.0, 0.0));
	AHOLBuilding* Building = Test.World->SpawnActor<AHOLBuilding>(FVector(1500.0, 0.0, 0.0), FRotator::ZeroRotator);
	const TArray<int32> Selected{ static_cast<int32>(Follower) };
	const TArray<uint32> Units{ Follower };
	if (!TestNotNull(TEXT("A building stands in the test world"), Building))
	{
		Test.Destroy();
		return false;
	}
	// GLORFINDEL-1202: RequestPlaceBuilding builds with the SELECTED units (GetCommandUnits: own units of the player), so the controller gets a player state
	// of slot 0 and the follower is selected; RequestGarrisonUnits needs a controller that is not a spectator (no player state or a playing one).
	AHOLPlayerState* PlayerState = Test.World->SpawnActor<AHOLPlayerState>();
	if (!TestNotNull(TEXT("player state spawned"), PlayerState))
	{
		Test.Destroy();
		return false;
	}
	PlayerState->SetMatchSlot(0, 0);
	Test.Controller->PlayerState = PlayerState;
	AddExpectedError(TEXT("not sent"), EAutomationExpectedErrorFlags::Contains, 0);

	const TCHAR* Names[] = { TEXT("RequestBuildUnits"), TEXT("RequestDropOffUnits"), TEXT("RequestAttackBuilding"), TEXT("RequestPlaceBuilding"), TEXT("RequestGarrisonUnits"), TEXT("RequestPlaceWallLine"), TEXT("RequestGateOnWall") };
	for (int32 Case = 0; Case < UE_ARRAY_COUNT(Names); ++Case)
	{
		if (!TestTrue(FString::Printf(TEXT("%s: a right click on an ally starts a Follow"), Names[Case]), UHOLFollowBridge::NativeRightClickOnUnit(Test.Controller, Selected, static_cast<int32>(Ally), true)))
		{
			continue;
		}
		switch (Case)
		{
		case 0: Test.Controller->RequestBuildUnits(Units, Building, false); break;
		case 1: Test.Controller->RequestDropOffUnits(Units, Building, FVector(1500.0, 0.0, 0.0), false); break;
		case 2: Test.Controller->RequestAttackBuilding(Units, Building, false); break;
		case 3:
			Test.Controller->SetUnitSelection(Units);
			Test.Controller->RequestPlaceBuilding(FName(TEXT("House")), FVector(800.0, 0.0, 0.0), false);
			break;
		case 4: Test.Controller->RequestGarrisonUnits(Units, Building); break;
		case 5: // GLORFINDEL-1440: the wall line is built by the selected Peasants (GetCommandUnits), a manual order of theirs
			Test.Controller->SetUnitSelection(Units);
			Test.Controller->RequestPlaceWallLine(FName(TEXT("Palisade")), FVector(800.0, 0.0, 0.0), FVector(800.0, 600.0, 0.0), false);
			break;
		default:
			Test.Controller->SetUnitSelection(Units);
			Test.Controller->RequestGateOnWall(FVector(800.0, 0.0, 0.0), false);
			break;
		}
		Test.World->TimeSeconds += 1.0;
		UHOLFollowBridge::NativeStep(Test.Controller, 0);
		TestFalse(FString::Printf(TEXT("%s ended the Follow: no follow Move queued after it"), Names[Case]), Test.QueuesMoveFor(Follower));
	}

	Test.Destroy();
	return true;
}

// GLORFINDEL-1241 (item 6, REVUE-1122): without a script class FindScriptClass iterated every UClass at EACH call (the controller's Tick calls NativeStep every frame).
// The effect: 100 calls with no script class make at most one UObject iteration.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLFollowNoScriptClassSearchesOnceTest, "HeroesOfLiberty.Follow.NoScriptClassSearchesOnce", UE::HeroesOfLiberty::Tests::FollowBridge::Flags)

bool FHOLFollowNoScriptClassSearchesOnceTest::RunTest(const FString& Parameters)
{
	UE::HeroesOfLiberty::Tests::FollowBridge::FWorld Test;
	if (!TestTrue(TEXT("A world with a controller"), Test.Create()))
	{
		Test.Destroy();
		return false;
	}
	UHOLFollowBridge::SetScriptClassHiddenForTest(true);
	UHOLFollowBridge::ScriptClassSearchCount = 0;
	int32 NumBridges = 0;
	for (int32 Call = 0; Call < 50; ++Call)
	{
		NumBridges += UHOLFollowBridge::GetFor(Test.Controller) ? 1 : 0;
		UHOLFollowBridge::NativeStep(Test.Controller, 0);
	}
	const int32 Searches = UHOLFollowBridge::ScriptClassSearchCount;
	UHOLFollowBridge::SetScriptClassHiddenForTest(false);
	TestEqual(TEXT("No script class: no bridge"), NumBridges, 0);
	TestTrue(FString::Printf(TEXT("100 calls without a script class: at most 1 UObject iteration (saw %d)"), Searches), Searches <= 1);
	TestNotNull(TEXT("The script class is found again once given back"), UHOLFollowBridge::GetFor(Test.Controller));
	Test.Destroy();
	return true;
}

// GLORFINDEL-V4B (hol.Cheat.KillSelected, scenario follow_dead): the cheat kills exactly the ids it is given. On the real chain (Place -> KillUnitIds -> the script's
// IsUnitAlive read, the one the Follow bridge's Step uses to see a lost target): the two named units are gone, the third lives, a second call kills nothing.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCheatKillUnitIdsTest, "HeroesOfLiberty.Cheat.KillUnitIds", UE::HeroesOfLiberty::Tests::FollowBridge::Flags)

bool FHOLCheatKillUnitIdsTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::FollowBridge;
	FWorld Test;
	if (!Test.Create())
	{
		return false;
	}
	const uint32 A = Test.Place(FName(TEXT("Spearman")), FVector::ZeroVector);
	const uint32 B = Test.Place(FName(TEXT("Spearman")), FVector(1000.0, 0.0, 0.0));
	const uint32 C = Test.Place(FName(TEXT("Spearman")), FVector(2000.0, 0.0, 0.0));
	if (TestTrue(TEXT("Three units born"), A != 0 && B != 0 && C != 0))
	{
		TestTrue(TEXT("They are alive before the cheat"), UHOLUnitScriptLibrary::IsUnitAlive(Test.World, static_cast<int32>(A)) && UHOLUnitScriptLibrary::IsUnitAlive(Test.World, static_cast<int32>(B)));
		const TArray<uint32> Doomed{ A, B, 0xFFFFFFu };
		TestEqual(TEXT("Two living units named (one id unknown): two killed"), Test.Units->KillUnitIds(Doomed), 2);
		TestFalse(TEXT("The first named unit is gone"), UHOLUnitScriptLibrary::IsUnitAlive(Test.World, static_cast<int32>(A)));
		TestFalse(TEXT("The second named unit is gone"), UHOLUnitScriptLibrary::IsUnitAlive(Test.World, static_cast<int32>(B)));
		TestTrue(TEXT("The unit not named lives"), UHOLUnitScriptLibrary::IsUnitAlive(Test.World, static_cast<int32>(C)));
		TestEqual(TEXT("A second call on the same ids kills nothing"), Test.Units->KillUnitIds(Doomed), 0);
	}
	Test.Destroy();
	return true;
}

// CELEBORN-0025b (BUG-moisson-killselected): a kill by hol.Cheat.KillSelected (KillUnitIds -> KillUnitsWhere) must reach the log of deaths that the Dark Lord's Harvest
// reads (UHOLUnitSubsystem::GetDeathLog = HOLUnitScript::GetRecentDeaths), as a kill in combat does (HOLCombatProcessor.cpp:694). Effect asserted: the log gains one entry
// per unit killed (type, rising sequence), none for the unit not named, none again on a second call.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCheatKillFeedsDeathLogTest, "HeroesOfLiberty.Cheat.KillFeedsDeathLog", UE::HeroesOfLiberty::Tests::FollowBridge::Flags)

bool FHOLCheatKillFeedsDeathLogTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::FollowBridge;
	FWorld Test;
	if (!Test.Create())
	{
		return false;
	}
	const uint32 A = Test.Place(FName(TEXT("Spearman")), FVector::ZeroVector);
	const uint32 B = Test.Place(FName(TEXT("Spearman")), FVector(1000.0, 0.0, 0.0));
	const uint32 C = Test.Place(FName(TEXT("Spearman")), FVector(2000.0, 0.0, 0.0));
	if (TestTrue(TEXT("Three units born"), A != 0 && B != 0 && C != 0))
	{
		TArray<FHOLUnitDeathRecord> Before;
		Test.Units->GetDeathLog(Before);
		TestEqual(TEXT("The log of deaths is empty before the cheat"), Before.Num(), 0);
		const TArray<uint32> Doomed{ A, B };
		TestEqual(TEXT("Two units killed by the cheat"), Test.Units->KillUnitIds(Doomed), 2);
		TArray<FHOLUnitDeathRecord> After;
		Test.Units->GetDeathLog(After);
		if (TestEqual(TEXT("The two kills are in the log of deaths (the Harvest counts them)"), After.Num(), 2))
		{
			TestEqual(TEXT("The first death names the type"), After[0].TypeName, FName(TEXT("Spearman")));
			TestEqual(TEXT("The second death names the type"), After[1].TypeName, FName(TEXT("Spearman")));
			TestTrue(TEXT("The sequence rises"), After[1].Sequence > After[0].Sequence);
		}
		TestEqual(TEXT("A second call on the same ids kills nothing"), Test.Units->KillUnitIds(Doomed), 0);
		TArray<FHOLUnitDeathRecord> Again;
		Test.Units->GetDeathLog(Again);
		TestEqual(TEXT("And logs nothing more"), Again.Num(), After.Num());
		TestTrue(TEXT("The unit not named lives"), UHOLUnitScriptLibrary::IsUnitAlive(Test.World, static_cast<int32>(C)));
	}
	Test.Destroy();
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
