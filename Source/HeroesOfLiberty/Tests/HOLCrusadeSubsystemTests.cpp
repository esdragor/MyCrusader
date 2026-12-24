// Copyright Epic Games, Inc. All Rights Reserved.

#include "Commands/HOLCommandSubsystem.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "HAL/IConsoleManager.h"
#include "Match/HOLForumMessages.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchConfig.h"
#include "Misc/AutomationTest.h"
#include "Player/HOLPlayerController.h"
#include "Simulation/HOLCrusadeBoard.h"
#include "Simulation/HOLCrusadeSubsystem.h"
#include "Simulation/HOLUnitScriptLibrary.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitView.h"

#if WITH_DEV_AUTOMATION_TESTS

// SAURON-1128c: the Templar crusade wired into the server (D838: tests of the Mass-side stay in C++). UHOLCrusadeSubsystem counts, measures
// and keeps the state per slot; every number comes from the script rule through UHOLCrusadeBoard (Script/Factions/HOLCrusadeBoardScript.as ->
// HOLCrusadeBonuses / HOLCrusadeRules / HOLCrusadeCooldowns). The values asserted are the ones the chain computes: the sizes of two calls
// are compared with each other, the cooldown with the outcome the rule returned.

namespace
{
	struct FCrusadeWorld
	{
		UWorld* World = nullptr;

		FCrusadeWorld()
		{
			World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
			FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
			Context.SetCurrentWorld(World);
			World->InitializeActorsForPlay(FURL());
		}

		~FCrusadeWorld()
		{
			GEngine->DestroyWorldContext(World);
			World->DestroyWorld(false);
		}

		UHOLCrusadeSubsystem* Crusade() const { return World->GetSubsystem<UHOLCrusadeSubsystem>(); }
	};

	constexpr int32 CrusadeTestSlot = 0;
	constexpr int32 CrusadeTestCommanderies = 4;
}

// ComposeCall: the citadels, the Preacher marching alive and the glory ranks each make the next call bigger, and the state is kept by the subsystem.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeComposeChainTest, "HeroesOfLiberty.Crusade.ComposeChain",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeComposeChainTest::RunTest(const FString& Parameters)
{
	FCrusadeWorld Fixture;
	UHOLCrusadeSubsystem* Crusade = Fixture.Crusade();
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade) || !TestNotNull(TEXT("the script crusade board"), UHOLCrusadeBoard::Find(Fixture.World)))
	{
		return false;
	}

	const FHOLCrusadeBoardSize Base = Crusade->ComposeCall(CrusadeTestSlot, CrusadeTestCommanderies, /*Tier*/ 0, /*Citadels*/ 0);
	TestTrue(TEXT("A call has troops and an envelope"), Base.Troops > 0 && Base.Envelope >= Base.Troops);
	const FHOLCrusadeBoardSize WithCitadels = Crusade->ComposeCall(CrusadeTestSlot, CrusadeTestCommanderies, 0, /*Citadels*/ 2);
	TestTrue(TEXT("Two standing citadels make the call bigger"), WithCitadels.Troops > Base.Troops);

	// The Preacher: pilgrims join while he marches alive; killed, the count freezes (the pilgrims already there stay).
	Crusade->TickPreacher(CrusadeTestSlot, /*bPreacherAlive*/ true, 60.f);
	const int32 MarchedAlive = Crusade->GetPreacherMarchSeconds(CrusadeTestSlot);
	TestEqual(TEXT("60 s alive are measured"), MarchedAlive, 60);
	const FHOLCrusadeBoardSize WithPreacher = Crusade->ComposeCall(CrusadeTestSlot, CrusadeTestCommanderies, 0, 0);
	TestTrue(TEXT("The Preacher marching alive makes the call bigger"), WithPreacher.Troops > Base.Troops);
	Crusade->TickPreacher(CrusadeTestSlot, /*bPreacherAlive*/ false, 600.f);
	TestEqual(TEXT("Dead, the march seconds stay frozen"), Crusade->GetPreacherMarchSeconds(CrusadeTestSlot), MarchedAlive);
	const FHOLCrusadeBoardSize AfterDeath = Crusade->ComposeCall(CrusadeTestSlot, CrusadeTestCommanderies, 0, 0);
	TestEqual(TEXT("Killing him early stops the growth: same call as before his death"), AfterDeath.Troops, WithPreacher.Troops);

	// The glory: a successful main call raises the rank and pays its gold; the next call is bigger.
	const FHOLCrusadeBoardGain Gain = Crusade->NoteMainCallSuccess(CrusadeTestSlot, CrusadeTestCommanderies, /*MainCallGold*/ 500);
	TestEqual(TEXT("The main call pays its gold"), Gain.Gold, 500);
	TestEqual(TEXT("and the slot holds the rank the rule gave"), Crusade->GetGloryRanks(CrusadeTestSlot), Gain.Ranks);
	TestTrue(TEXT("one rank gained"), Gain.Ranks == 1);
	const FHOLCrusadeBoardSize AfterGlory = Crusade->ComposeCall(CrusadeTestSlot, CrusadeTestCommanderies, 0, 0);
	TestTrue(TEXT("A successful call makes the next one bigger"), AfterGlory.Troops > AfterDeath.Troops);
	TestEqual(TEXT("Another slot keeps its own state"), Crusade->GetGloryRanks(CrusadeTestSlot + 1), 0);
	return true;
}

// Glory: at most a capped number of ranks per contingent (D90); a won duel gives a rank without gold (D100).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeGloryTest, "HeroesOfLiberty.Crusade.Glory",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeGloryTest::RunTest(const FString& Parameters)
{
	FCrusadeWorld Fixture;
	UHOLCrusadeSubsystem* Crusade = Fixture.Crusade();
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade) || !TestNotNull(TEXT("the script crusade board"), UHOLCrusadeBoard::Find(Fixture.World)))
	{
		return false;
	}

	const FHOLCrusadeBoardGain Duel = Crusade->NoteDuelVictory(CrusadeTestSlot, /*Contingents*/ 1);
	TestEqual(TEXT("A won duel gives no gold"), Duel.Gold, 0);
	TestEqual(TEXT("but a glory rank"), Crusade->GetGloryRanks(CrusadeTestSlot), 1);
	Crusade->NoteMainCallSuccess(CrusadeTestSlot, 1, 500);
	TestEqual(TEXT("A call after the duel: the second rank (D90: 2 per contingent)"), Crusade->GetGloryRanks(CrusadeTestSlot), 2);
	const FHOLCrusadeBoardGain Capped = Crusade->NoteDuelVictory(CrusadeTestSlot, 1);
	TestTrue(TEXT("Beyond the cap per contingent the rank is not kept and the gain is flagged"), Capped.bCapped);
	TestEqual(TEXT("the ranks stay at the cap"), Crusade->GetGloryRanks(CrusadeTestSlot), 2);
	return true;
}

// The mini-crusade outcome and the two independent cooldowns (D136), the Counter-crusade reset (D185), the simulation seconds that tick them.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeCooldownsTest, "HeroesOfLiberty.Crusade.Cooldowns",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeCooldownsTest::RunTest(const FString& Parameters)
{
	FCrusadeWorld Fixture;
	UHOLCrusadeSubsystem* Crusade = Fixture.Crusade();
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade) || !TestNotNull(TEXT("the script crusade board"), UHOLCrusadeBoard::Find(Fixture.World)))
	{
		return false;
	}

	const FHOLCrusadeBoardMini Success = Crusade->ResolveMiniCrusade(CrusadeTestSlot, /*bSucceeded*/ true, /*MainCallGold*/ 1000);
	TestTrue(TEXT("A successful mini-crusade pays a share of the call's gold, not all of it"), Success.Gold > 0 && Success.Gold < 1000);
	TestEqual(TEXT("and gives no glory rank (reserved to the main call)"), Success.GloryRanks, 0);
	TestFalse(TEXT("no Disillusion"), Success.bDisillusion);
	TestTrue(TEXT("a cooldown is due"), Success.CooldownSeconds > 0);
	TestEqual(TEXT("its mini cooldown started with the rule's seconds"), Crusade->GetFronts(CrusadeTestSlot).MiniCooldown, Success.CooldownSeconds);
	TestEqual(TEXT("the main cooldown is independent: untouched"), Crusade->GetFronts(CrusadeTestSlot).MainCooldown, 0);
	TestFalse(TEXT("another mini-crusade cannot leave during its cooldown"), Crusade->LaunchMini(CrusadeTestSlot, 100));

	Crusade->AdvanceSeconds(10.f);
	TestEqual(TEXT("10 s of simulation tick the mini cooldown"), Crusade->GetFronts(CrusadeTestSlot).MiniCooldown, Success.CooldownSeconds - 10);
	Crusade->AdvanceSeconds(0.4f);
	Crusade->AdvanceSeconds(0.4f);
	TestEqual(TEXT("fractions of a second are kept, not lost (0.8 s: nothing yet)"), Crusade->GetFronts(CrusadeTestSlot).MiniCooldown, Success.CooldownSeconds - 10);
	Crusade->AdvanceSeconds(0.4f);
	TestEqual(TEXT("1.2 s in all: one more second ticked"), Crusade->GetFronts(CrusadeTestSlot).MiniCooldown, Success.CooldownSeconds - 11);

	TestTrue(TEXT("The main call leaves while its own cooldown is idle, though the mini one runs"), Crusade->LaunchMain(CrusadeTestSlot, 300));
	TestEqual(TEXT("its cooldown runs"), Crusade->GetFronts(CrusadeTestSlot).MainCooldown, 300);
	TestFalse(TEXT("and it cannot leave twice"), Crusade->LaunchMain(CrusadeTestSlot, 300));
	Crusade->ResetMiniCooldown(CrusadeTestSlot);
	TestEqual(TEXT("The Counter-crusade resets the mini cooldown"), Crusade->GetFronts(CrusadeTestSlot).MiniCooldown, 0);
	TestEqual(TEXT("and only that one"), Crusade->GetFronts(CrusadeTestSlot).MainCooldown, 300);
	TestTrue(TEXT("the mini-crusade may leave again"), Crusade->LaunchMini(CrusadeTestSlot, 50));

	const FHOLCrusadeBoardMini Failure = Crusade->ResolveMiniCrusade(CrusadeTestSlot + 1, /*bSucceeded*/ false, 1000);
	TestEqual(TEXT("A failed mini-crusade pays nothing"), Failure.Gold, 0);
	TestTrue(TEXT("hands the troops back with Disillusion"), Failure.bTroopsControllable && Failure.bDisillusion && Failure.DisillusionSeconds > 0);
	TestTrue(TEXT("and a longer cooldown than a success"), Failure.CooldownSeconds > Success.CooldownSeconds);
	return true;
}

// SAURON-1329c: the native caller of the call command. The slot's commanderies, tier and citadels are READ BY THE SCRIPT (CrusadeReadCounts ->
// HOLCrusadeCounts.as), never passed by the caller; the call is composed from them and noted with the counted contingents.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeCallReadsCountsTest, "HeroesOfLiberty.Crusade.CallReadsCounts",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeCallReadsCountsTest::RunTest(const FString& Parameters)
{
	FCrusadeWorld Fixture;
	UHOLCrusadeSubsystem* Crusade = Fixture.Crusade();
	UHOLCrusadeBoard* Board = UHOLCrusadeBoard::Find(Fixture.World);
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade) || !TestNotNull(TEXT("the script crusade board"), Board))
	{
		return false;
	}

	// An empty world: no citadel, no tier chosen, but the pilgrim base is always one contingent (D139).
	const FHOLCrusadeBoardCounts Counts = Board->CrusadeReadCounts(CrusadeTestSlot);
	TestEqual(TEXT("The script counts the pilgrim base as the one commandery"), Counts.Commanderies, 1);
	TestEqual(TEXT("and no standing citadel"), Counts.Citadels, 0);

	// The call is the size the chain composes from those counts (another slot has no glory, so the same inputs give the same size).
	const FHOLCrusadeBoardSize Expected = Crusade->ComposeCall(CrusadeTestSlot + 1, Counts.Commanderies, Counts.Tier, Counts.Citadels);
	const FHOLCrusadeBoardSize Size = Crusade->CallMainCrusade(CrusadeTestSlot);
	TestTrue(TEXT("The call has troops"), Size.Troops > 0);
	TestEqual(TEXT("The call is composed from the counted commanderies"), Size.Commanderies, Expected.Commanderies);
	TestEqual(TEXT("and has the size the counts give"), Size.Total, Expected.Total);
	TestEqual(TEXT("and gives no glory rank (D963: a success only)"), Crusade->GetGloryRanks(CrusadeTestSlot), 0);

	// The counted contingents are kept: the duel won afterwards raises the rank (a slot kept at 0 contingents would be capped at once).
	Crusade->NoteDuelWon(CrusadeTestSlot);
	TestEqual(TEXT("A won duel after the call gives the first rank (contingent kept)"), Crusade->GetGloryRanks(CrusadeTestSlot), 1);
	return true;
}

// SAURON-1329d: the call command. The first call goes through (size, cooldown running, no gold and no glory: D963), a second one while the cooldown runs is
// refused with NOTHING changed, and once the cooldown has run down (the simulation seconds, AdvanceSeconds) the call goes through again.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeCallCommandTest, "HeroesOfLiberty.Crusade.CallCommand",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeCallCommandTest::RunTest(const FString& Parameters)
{
	FCrusadeWorld Fixture;
	UHOLCrusadeSubsystem* Crusade = Fixture.Crusade();
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade) || !TestNotNull(TEXT("the script crusade board"), UHOLCrusadeBoard::Find(Fixture.World)))
	{
		return false;
	}

	constexpr int32 Cooldown = 300;
	FHOLCrusadeBoardSize Size;
	TestTrue(TEXT("The first call goes through"), Crusade->CallMainNow(CrusadeTestSlot, Cooldown, &Size));
	TestTrue(TEXT("The call has troops"), Size.Troops > 0);
	TestEqual(TEXT("The call gives no glory rank (D963)"), Crusade->GetGloryRanks(CrusadeTestSlot), 0);
	TestEqual(TEXT("The main cooldown runs"), Crusade->GetFronts(CrusadeTestSlot).MainCooldown, Cooldown);

	TestFalse(TEXT("A second call while the cooldown runs is refused"), Crusade->CallMainNow(CrusadeTestSlot, Cooldown));
	TestEqual(TEXT("and changes no glory"), Crusade->GetGloryRanks(CrusadeTestSlot), 0);
	TestEqual(TEXT("and does not restart the cooldown"), Crusade->GetFronts(CrusadeTestSlot).MainCooldown, Cooldown);

	Crusade->AdvanceSeconds(static_cast<float>(Cooldown));
	TestEqual(TEXT("The simulation seconds run the main cooldown down"), Crusade->GetFronts(CrusadeTestSlot).MainCooldown, 0);
	TestTrue(TEXT("The call goes through again once it is down"), Crusade->CallMainNow(CrusadeTestSlot, Cooldown));
	TestEqual(TEXT("and still gives no rank (D963)"), Crusade->GetGloryRanks(CrusadeTestSlot), 0);
	return true;
}

// SAURON-0932a: the binding the script calls (UFUNCTION CallMainForSlot, the door of the script RPC ServerCrusadeCall). Called by name through the
// reflection, as the script binding does: the first call goes through (troops, cooldown, no glory: D963), the second is refused with
// nothing changed.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeScriptBindingTest, "HeroesOfLiberty.Crusade.ScriptBinding",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeScriptBindingTest::RunTest(const FString& Parameters)
{
	FCrusadeWorld Fixture;
	UHOLCrusadeSubsystem* Crusade = Fixture.Crusade();
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade) || !TestNotNull(TEXT("the script crusade board"), UHOLCrusadeBoard::Find(Fixture.World)))
	{
		return false;
	}
	if (!TestNotNull(TEXT("CallMainForSlot is a UFUNCTION (the script sees it)"), Crusade->FindFunction(TEXT("CallMainForSlot"))))
	{
		return false;
	}

	constexpr int32 Cooldown = 300;
	int32 Troops = 0;
	TestTrue(TEXT("The first call goes through"), Crusade->CallMainForSlot(CrusadeTestSlot, Cooldown, Troops));
	TestTrue(TEXT("The call has troops"), Troops > 0);
	TestEqual(TEXT("The call gives no glory rank (D963)"), Crusade->GetGloryRanks(CrusadeTestSlot), 0);
	TestEqual(TEXT("The main cooldown runs"), Crusade->GetFronts(CrusadeTestSlot).MainCooldown, Cooldown);

	int32 SecondTroops = -1;
	TestFalse(TEXT("A second call while the cooldown runs is refused"), Crusade->CallMainForSlot(CrusadeTestSlot, Cooldown, SecondTroops));
	TestEqual(TEXT("and sends no troops"), SecondTroops, 0);
	TestEqual(TEXT("and changes no glory"), Crusade->GetGloryRanks(CrusadeTestSlot), 0);
	return true;
}

// ELROND-1106 (D96, D88/D89, D963): the call BIRTHS the crusaders. Through the real chain (CallMainForSlot gives the size, BirthCrusaders asks the
// births, UHOLUnitSubsystem serves them): that many soldiers of the slot stand at the citadel nearest to the announced target (the expected
// citadel is found here by an independent loop), they use no population place, and without a target they stand at the main centre.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeBirthAtRallyTest, "HeroesOfLiberty.Crusade.BirthAtRally",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeBirthAtRallyTest::RunTest(const FString& Parameters)
{
	FCrusadeWorld Fixture;
	UHOLCrusadeSubsystem* Crusade = Fixture.Crusade();
	UHOLUnitSubsystem* Units = Fixture.World->GetSubsystem<UHOLUnitSubsystem>();
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade) || !TestNotNull(TEXT("the unit subsystem"), Units) || !TestNotNull(TEXT("the script crusade board"), UHOLCrusadeBoard::Find(Fixture.World)))
	{
		return false;
	}
	const FName CrusaderType = UHOLCrusadeSubsystem::GetCrusaderTypeName();
	const FVector MainCentre(-5000.0, -5000.0, 0.0);
	const FVector Target(4000.0, 3000.0, 0.0);
	const TArray<FVector> Citadels = { FVector(0.0, 0.0, 0.0), FVector(3500.0, 3200.0, 0.0), FVector(-2000.0, 100.0, 0.0) };
	FVector ExpectedRally = MainCentre;
	double Best = TNumericLimits<double>::Max();
	for (const FVector& Citadel : Citadels)
	{
		const double Distance = FVector::DistSquared2D(Citadel, Target);
		if (Distance < Best)
		{
			Best = Distance;
			ExpectedRally = Citadel;
		}
	}

	const auto Population = [Units](const int32 Slot)
	{
		TArray<int32> ByOwner;
		Units->GetPopulationByOwner(ByOwner);
		return ByOwner.IsValidIndex(Slot) ? ByOwner[Slot] : 0;
	};
	// Serves the queue until it is empty (the per-step budget may be smaller than the column).
	const auto ServeAll = [Units]()
	{
		for (int32 Guard = 0; Guard < 1000 && Units->ServeBirthRequests() > 0; ++Guard)
		{
		}
	};
	// The slot's crusaders: their count and the farthest distance (plane) from a point.
	const auto Measure = [Units, CrusaderType](const int32 Slot, const FVector& Point, double& OutFarthest)
	{
		TArray<uint32> Ids;
		Units->GetAllUnitIds(Ids);
		int32 Count = 0;
		OutFarthest = 0.0;
		for (const uint32 Id : Ids)
		{
			FHOLUnitView View;
			if (Units->GetUnitView(Id, View) && View.OwnerPlayer == Slot && View.TypeName == CrusaderType)
			{
				++Count;
				OutFarthest = FMath::Max(OutFarthest, FVector::Dist2D(View.Location, Point));
			}
		}
		return Count;
	};
	constexpr double RallySpread = 301.0;

	// Slot 0: a target is announced; the column gathers at the nearest citadel.
	Crusade->SetCallTarget(0, Target);
	int32 Troops = 0;
	TestTrue(TEXT("the call goes through"), Crusade->CallMainForSlot(0, 300, Troops));
	TestTrue(TEXT("the call has troops"), Troops > 0);
	const int32 PopulationBefore = Population(0);
	TestEqual(TEXT("BirthCrusaders asks for the size of the call"), Crusade->BirthCrusaders(0, Troops, Citadels, MainCentre), Troops);
	ServeAll();
	double Farthest = 0.0;
	TestEqual(TEXT("as many crusaders are born as the call has troops"), Measure(0, ExpectedRally, Farthest), Troops);
	TestTrue(*FString::Printf(TEXT("they stand at the citadel nearest to the target (farthest %.0f cm)"), Farthest), Farthest <= RallySpread);
	TestEqual(TEXT("they use no population place"), Population(0), PopulationBefore);

	// Slot 1: no target announced; the column stands at the main centre.
	int32 OtherTroops = 0;
	TestTrue(TEXT("a call without a target goes through"), Crusade->CallMainForSlot(1, 300, OtherTroops));
	TestEqual(TEXT("and its births are asked"), Crusade->BirthCrusaders(1, OtherTroops, Citadels, MainCentre), OtherTroops);
	ServeAll();
	TestEqual(TEXT("without a target the crusaders are born at the main centre"), Measure(1, MainCentre, Farthest), OtherTroops);
	TestTrue(*FString::Printf(TEXT("all at the main centre (farthest %.0f cm)"), Farthest), Farthest <= RallySpread);
	return true;
}

// ELROND-1351 (D96, D330, D893, Q-croisade-contingents-1304): the call is born by CONTINGENT, the list the script rule HOLCrusadeContingents::Compose gives.
// Each type of the list stands at the rally in its own count, in the slot's colours, outside the population; the ArmedPilgrim has its row in the unit table.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeBirthContingentsTest, "HeroesOfLiberty.Crusade.BirthContingents",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeBirthContingentsTest::RunTest(const FString& Parameters)
{
	FCrusadeWorld Fixture;
	UHOLCrusadeSubsystem* Crusade = Fixture.Crusade();
	UHOLUnitSubsystem* Units = Fixture.World->GetSubsystem<UHOLUnitSubsystem>();
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade) || !TestNotNull(TEXT("the unit subsystem"), Units))
	{
		return false;
	}
	const FName Pilgrim(TEXT("ArmedPilgrim"));
	const FName Sergeant = UHOLCrusadeSubsystem::GetCrusaderTypeName();
	const FVector MainCentre(-5000.0, -5000.0, 0.0);
	const TArray<FVector> Citadels = { FVector(0.0, 0.0, 0.0) };
	const TArray<FName> Types = { Pilgrim, Sergeant };
	const TArray<int32> Counts = { 7, 3 };

	TArray<int32> ByOwner;
	Units->GetPopulationByOwner(ByOwner);
	const int32 PopulationBefore = ByOwner.IsValidIndex(0) ? ByOwner[0] : 0;
	TestEqual(TEXT("the births asked are the sum of the list"), Crusade->BirthContingents(0, Types, Counts, Citadels, MainCentre), 10);
	for (int32 Guard = 0; Guard < 1000 && Units->ServeBirthRequests() > 0; ++Guard)
	{
	}
	int32 Born[2] = { 0, 0 };
	TArray<uint32> Ids;
	Units->GetAllUnitIds(Ids);
	for (const uint32 Id : Ids)
	{
		FHOLUnitView View;
		if (Units->GetUnitView(Id, View) && View.OwnerPlayer == 0)
		{
			Born[0] += View.TypeName == Pilgrim ? 1 : 0;
			Born[1] += View.TypeName == Sergeant ? 1 : 0;
		}
	}
	TestEqual(TEXT("the armed pilgrims of the list are born"), Born[0], 7);
	TestEqual(TEXT("the lane unit of the list is born"), Born[1], 3);
	Units->GetPopulationByOwner(ByOwner);
	TestEqual(TEXT("no contingent uses a population place"), ByOwner.IsValidIndex(0) ? ByOwner[0] : 0, PopulationBefore);
	return true;
}

// GALADRIEL-0235a (D140): the crusaders born at a veteran level (the surplus above the envelope) have more health than plain troops, through the real chain
// BirthContingentsAtLevel -> the unit subsystem; at level 1 (the old call) nothing changes.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeBirthVeteransTest, "HeroesOfLiberty.Crusade.BirthVeterans",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeBirthVeteransTest::RunTest(const FString& Parameters)
{
	FCrusadeWorld Fixture;
	UHOLCrusadeSubsystem* Crusade = Fixture.Crusade();
	UHOLUnitSubsystem* Units = Fixture.World->GetSubsystem<UHOLUnitSubsystem>();
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade) || !TestNotNull(TEXT("the unit subsystem"), Units))
	{
		return false;
	}
	const FName Pilgrim(TEXT("ArmedPilgrim"));
	const FVector MainCentre(-5000.0, -5000.0, 0.0);
	const TArray<FVector> Citadels = { FVector(0.0, 0.0, 0.0) };
	auto BornMaxHealth = [&](const int32 Slot, const int32 Level) -> float
	{
		TArray<uint32> Before;
		Units->GetAllUnitIds(Before);
		Crusade->BirthContingentsAtLevel(Slot, TArray<FName>{ Pilgrim }, TArray<int32>{ 1 }, Citadels, MainCentre, Level);
		for (int32 Guard = 0; Guard < 1000 && Units->ServeBirthRequests() > 0; ++Guard)
		{
		}
		TArray<uint32> After;
		Units->GetAllUnitIds(After);
		for (const uint32 Id : After)
		{
			float Health = 0.f;
			float Max = 0.f;
			if (!Before.Contains(Id) && UHOLUnitScriptLibrary::GetUnitHealth(Fixture.World, static_cast<int32>(Id), Health, Max))
			{
				TestEqual(TEXT("a veteran is born at full health"), Health, Max);
				return Max;
			}
		}
		return 0.f;
	};
	const float Plain = BornMaxHealth(0, 1);
	const float Veteran = BornMaxHealth(0, 4);
	TestTrue(TEXT("a plain troop is born with health"), Plain > 0.f);
	TestTrue(TEXT("a level 4 veteran has more maximum health than a plain troop"), Veteran > Plain);
	TestEqual(TEXT("+8 % a level: level 4 is +24 %"), FMath::RoundToInt(Veteran), FMath::RoundToInt(Plain * 1.24f));
	return true;
}

// ELROND-0955 (AppelDeCroisade.md prio:25, D89): the crusaders born by BirthContingents (outside the population) take no order of the PLAYER (a walk, an attack,
// a stop), while the crusade's own AI keeps driving them (an order outside a player's scope) and the units of the population still obey the player. The
// orders are counted in the queue the command subsystem hands to the simulation (ConsumeMoveOrders), the real chain the controller's orders go through.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeRefusesPlayerOrdersTest, "HeroesOfLiberty.Crusade.RefusesPlayerOrders",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeRefusesPlayerOrdersTest::RunTest(const FString& Parameters)
{
	FCrusadeWorld Fixture;
	UHOLCrusadeSubsystem* Crusade = Fixture.Crusade();
	UHOLUnitSubsystem* Units = Fixture.World->GetSubsystem<UHOLUnitSubsystem>();
	UHOLCommandSubsystem* Commands = Fixture.World->GetSubsystem<UHOLCommandSubsystem>();
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade) || !TestNotNull(TEXT("the unit subsystem"), Units) || !TestNotNull(TEXT("the command subsystem"), Commands))
	{
		return false;
	}
	const FName Pilgrim(TEXT("ArmedPilgrim"));
	const TArray<FVector> Citadels = { FVector(0.0, 0.0, 0.0) };
	const TArray<FName> Types = { Pilgrim };
	const TArray<int32> Counts = { 3 };
	TestEqual(TEXT("the crusaders are born"), Crusade->BirthContingents(0, Types, Counts, Citadels, FVector(-5000.0, -5000.0, 0.0)), 3);
	for (int32 Guard = 0; Guard < 1000 && Units->ServeBirthRequests() > 0; ++Guard)
	{
	}
	TArray<uint32> Crusaders;
	Units->GetAllUnitIds(Crusaders);
	if (!TestEqual(TEXT("three crusaders stand"), Crusaders.Num(), 3))
	{
		return false;
	}

	// A unit of the population, born the usual way, for the control.
	FHOLUnitSpawnRequest Request;
	Request.TypeName = Pilgrim;
	Request.Count = 1;
	Request.OwnerPlayer = 0;
	Request.Center = FVector(0.0, 0.0, 0.0);
	Request.Radius = 300.f;
	Units->RequestUnits(Request);
	for (int32 Guard = 0; Guard < 1000 && Units->ServeBirthRequests() > 0; ++Guard)
	{
	}
	TArray<uint32> All;
	Units->GetAllUnitIds(All);
	TArray<uint32> Citizens;
	for (const uint32 Id : All)
	{
		if (!Crusaders.Contains(Id))
		{
			Citizens.Add(Id);
		}
	}
	if (!TestEqual(TEXT("one unit of the population stands"), Citizens.Num(), 1))
	{
		return false;
	}

	const auto Queued = [Commands]()
	{
		TArray<FHOLMoveOrder> Orders;
		Commands->ConsumeMoveOrders(Orders);
		int32 Total = 0;
		for (const FHOLMoveOrder& Order : Orders)
		{
			Total += Order.UnitIds.Num();
		}
		return Total;
	};
	const FVector Target(1000.0, 1000.0, 0.0);
	{
		const UHOLCommandSubsystem::FPlayerOrderScope PlayerOrder(*Commands);
		Commands->IssueMoveOrder(Crusaders, Target, 0);
		TestEqual(TEXT("the player's walk of the crusaders is refused"), Queued(), 0);
		Commands->IssueCombatOrder(Crusaders, EHOLOrderKind::Hold, 0, 0);
		TestEqual(TEXT("the player's hold of the crusaders is refused"), Queued(), 0);
		Commands->IssueMoveOrder(Citizens, Target, 0);
		TestEqual(TEXT("the player's walk of a unit of the population is kept"), Queued(), 1);
		// A selection mixing both: the population obeys, the crusaders stay out of the order.
		TArray<uint32> Mixed = Crusaders;
		Mixed.Append(Citizens);
		Commands->IssueMoveOrder(Mixed, Target, 0);
		TestEqual(TEXT("a mixed selection walks with the population only"), Queued(), 1);
	}
	// The crusade's own AI (no player scope) still pilots them.
	Commands->IssueMoveOrder(Crusaders, Target, INDEX_NONE, /*bFromTask*/ true);
	TestEqual(TEXT("the crusade AI keeps ordering its crusaders"), Queued(), 3);
	return true;
}

// ELROND-1045 (prio:25, D89): the crusaders are not selectable by the player. Every selection route (click, box, same type, control group, army,
// script hol.Select.*, purge) ends in AHOLPlayerController::SetUnitSelection, which drops the units born outside the population. Real chain: the units are
// born by BirthContingents (crusaders) and RequestUnits (population), the selection is read back through GetSelectedUnits.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeRefusesPlayerSelectionTest, "HeroesOfLiberty.Crusade.RefusesPlayerSelection",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeRefusesPlayerSelectionTest::RunTest(const FString& Parameters)
{
	FCrusadeWorld Fixture;
	Fixture.World->SetGameState(Fixture.World->SpawnActor<AHOLGameState>());
	UHOLCrusadeSubsystem* Crusade = Fixture.Crusade();
	UHOLUnitSubsystem* Units = Fixture.World->GetSubsystem<UHOLUnitSubsystem>();
	AHOLPlayerController* Controller = Fixture.World->SpawnActor<AHOLPlayerController>();
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade) || !TestNotNull(TEXT("the unit subsystem"), Units) || !TestNotNull(TEXT("the controller"), Controller))
	{
		return false;
	}
	const FName Pilgrim(TEXT("ArmedPilgrim"));
	const TArray<FVector> Citadels = { FVector(0.0, 0.0, 0.0) };
	const TArray<FName> Types = { Pilgrim };
	const TArray<int32> Counts = { 3 };
	TestEqual(TEXT("the crusaders are born"), Crusade->BirthContingents(0, Types, Counts, Citadels, FVector(-5000.0, -5000.0, 0.0)), 3);
	for (int32 Guard = 0; Guard < 1000 && Units->ServeBirthRequests() > 0; ++Guard)
	{
	}
	TArray<uint32> Crusaders;
	Units->GetAllUnitIds(Crusaders);
	if (!TestEqual(TEXT("three crusaders stand"), Crusaders.Num(), 3))
	{
		return false;
	}
	FHOLUnitSpawnRequest Request;
	Request.TypeName = Pilgrim;
	Request.Count = 1;
	Request.OwnerPlayer = 0;
	Request.Center = FVector(0.0, 0.0, 0.0);
	Request.Radius = 300.f;
	Units->RequestUnits(Request);
	for (int32 Guard = 0; Guard < 1000 && Units->ServeBirthRequests() > 0; ++Guard)
	{
	}
	TArray<uint32> All;
	Units->GetAllUnitIds(All);
	TArray<uint32> Citizens;
	for (const uint32 Id : All)
	{
		if (!Crusaders.Contains(Id))
		{
			Citizens.Add(Id);
		}
	}
	if (!TestEqual(TEXT("one unit of the population stands"), Citizens.Num(), 1))
	{
		return false;
	}

	Controller->SetUnitSelection(Crusaders);
	TestEqual(TEXT("the crusaders alone cannot be selected"), Controller->GetSelectedUnits().Num(), 0);
	TArray<uint32> Mixed = Crusaders;
	Mixed.Append(Citizens);
	Controller->SetUnitSelection(Mixed);
	TestEqual(TEXT("a mixed selection keeps the population only"), Controller->GetSelectedUnits().Num(), 1);
	TestTrue(TEXT("the unit kept is the one of the population"), Controller->GetSelectedUnits().Contains(Citizens[0]));
	Controller->SetUnitSelection(Citizens);
	TestEqual(TEXT("a unit of the population is still selectable"), Controller->GetSelectedUnits().Num(), 1);
	return true;
}

// ELROND-2205 (L35, D88): the crusaders born with a call target must get their MARCH order. The birth issues it under FRallyOrderScope (which opens the
// player's scope for the chain drawn, D328): the player-order filter of ELROND-0955 (DropCrusaders) must not eat the crusade's own order. The effect asserted is
// the queue the command subsystem hands to the simulation (ConsumeMoveOrders): the three crusaders are in it, with the target of the call.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeMarchOrderIsIssuedTest, "HeroesOfLiberty.Crusade.MarchOrderIsIssued",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeMarchOrderIsIssuedTest::RunTest(const FString& Parameters)
{
	FCrusadeWorld Fixture;
	UHOLCrusadeSubsystem* Crusade = Fixture.Crusade();
	UHOLUnitSubsystem* Units = Fixture.World->GetSubsystem<UHOLUnitSubsystem>();
	UHOLCommandSubsystem* Commands = Fixture.World->GetSubsystem<UHOLCommandSubsystem>();
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade) || !TestNotNull(TEXT("the unit subsystem"), Units) || !TestNotNull(TEXT("the command subsystem"), Commands))
	{
		return false;
	}
	const FVector CallTarget(4000.0, 4000.0, 0.0);
	Crusade->SetCallTarget(0, CallTarget);
	const TArray<FVector> Citadels = { FVector(0.0, 0.0, 0.0) };
	TestEqual(TEXT("the crusaders are born"), Crusade->BirthContingents(0, TArray<FName>{ FName(TEXT("ArmedPilgrim")) }, TArray<int32>{ 3 }, Citadels, FVector(-5000.0, -5000.0, 0.0)), 3);
	for (int32 Guard = 0; Guard < 1000 && Units->ServeBirthRequests() > 0; ++Guard)
	{
	}
	TArray<uint32> Crusaders;
	Units->GetAllUnitIds(Crusaders);
	if (!TestEqual(TEXT("three crusaders stand"), Crusaders.Num(), 3))
	{
		return false;
	}
	TArray<FHOLMoveOrder> Orders;
	Commands->ConsumeMoveOrders(Orders);
	int32 Marching = 0;
	for (const FHOLMoveOrder& Order : Orders)
	{
		for (const uint32 Id : Order.UnitIds)
		{
			Marching += Crusaders.Contains(Id) ? 1 : 0;
		}
	}
	TestEqual(TEXT("the three crusaders are given their march order"), Marching, 3);
	return true;
}

// FARAMIR-1915 (AppelDeCroisade.md prio:20 point 3, D358): a defeated slot has nothing born any more, and BirthContingents answers what the unit subsystem
// ACCEPTED, not what was asked: the call of a defeated slot gives 0 and no unit, a living slot still gets its whole list (asked = born). The count is
// compared with the units really standing after the births are served (the real chain: RequestUnits refuses, ServeBirthRequests creates).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeBirthContingentsDefeatedTest, "HeroesOfLiberty.Crusade.BirthContingentsDefeated",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeBirthContingentsDefeatedTest::RunTest(const FString& Parameters)
{
	FCrusadeWorld Fixture;
	AHOLGameState* State = Fixture.World->SpawnActor<AHOLGameState>();
	Fixture.World->SetGameState(State);
	UHOLCrusadeSubsystem* Crusade = Fixture.Crusade();
	UHOLUnitSubsystem* Units = Fixture.World->GetSubsystem<UHOLUnitSubsystem>();
	if (!TestNotNull(TEXT("the game state"), State) || !TestNotNull(TEXT("the crusade subsystem"), Crusade) || !TestNotNull(TEXT("the unit subsystem"), Units))
	{
		return false;
	}
	const FName Pilgrim(TEXT("ArmedPilgrim"));
	const FName Sergeant = UHOLCrusadeSubsystem::GetCrusaderTypeName();
	const FVector MainCentre(-5000.0, -5000.0, 0.0);
	const TArray<FVector> Citadels = { FVector(0.0, 0.0, 0.0) };
	const TArray<FName> Types = { Pilgrim, Sergeant };
	const TArray<int32> Counts = { 7, 3 };
	TestTrue(TEXT("slot 0 is defeated"), State->DefeatSlot(0, EHOLDefeatReason::Surrender));

	const int32 Answer = Crusade->BirthContingents(0, Types, Counts, Citadels, MainCentre);
	for (int32 Guard = 0; Guard < 1000 && Units->ServeBirthRequests() > 0; ++Guard)
	{
	}
	int32 Standing = 0;
	TArray<uint32> Ids;
	Units->GetAllUnitIds(Ids);
	for (const uint32 Id : Ids)
	{
		FHOLUnitView View;
		Standing += Units->GetUnitView(Id, View) && View.OwnerPlayer == 0 ? 1 : 0;
	}
	TestEqual(TEXT("a defeated slot has no crusader born"), Standing, 0);
	TestEqual(TEXT("BirthContingents answers what was born, not what was asked"), Answer, Standing);

	const int32 LivingAnswer = Crusade->BirthContingents(1, Types, Counts, Citadels, MainCentre);
	for (int32 Guard = 0; Guard < 1000 && Units->ServeBirthRequests() > 0; ++Guard)
	{
	}
	int32 LivingStanding = 0;
	Units->GetAllUnitIds(Ids);
	for (const uint32 Id : Ids)
	{
		FHOLUnitView View;
		LivingStanding += Units->GetUnitView(Id, View) && View.OwnerPlayer == 1 ? 1 : 0;
	}
	TestEqual(TEXT("a living slot gets its whole list"), LivingStanding, 10);
	TestEqual(TEXT("and the answer is what was born"), LivingAnswer, LivingStanding);
	return true;
}

// D963 / Q-crusade-delai (ELROND-1151): the crusade ends by itself when its delay is over (the failure), and the script's doors NoteMainCallSuccessForSlot /
// EndCrusadeForSlot / IsCrusadingSlot end it on a success / a failure. The delay is read from the cvar (default 300 s), the moment is measured by AdvanceSeconds.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeDelayTest, "HeroesOfLiberty.Crusade.Delay",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeDelayTest::RunTest(const FString& Parameters)
{
	FCrusadeWorld Fixture;
	UHOLCrusadeSubsystem* Crusade = Fixture.Crusade();
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade) || !TestNotNull(TEXT("the script crusade board"), UHOLCrusadeBoard::Find(Fixture.World)))
	{
		return false;
	}
	const int32 Delay = UHOLCrusadeSubsystem::GetCrusadeDelaySeconds();
	TestEqual(TEXT("the default delay is 300 s (Q-crusade-delai, option A)"), Delay, 300);

	Crusade->BeginCrusade(CrusadeTestSlot);
	TestTrue(TEXT("the seat is on a crusade"), Crusade->IsCrusadingSlot(CrusadeTestSlot));
	Crusade->AdvanceSeconds(static_cast<float>(Delay - 1));
	TestTrue(TEXT("one second before the delay: still crusading"), Crusade->IsCrusading(CrusadeTestSlot));
	Crusade->BeginCrusade(CrusadeTestSlot + 1);
	Crusade->AdvanceSeconds(1.f);
	TestFalse(TEXT("the delay is over: the crusade failed by itself"), Crusade->IsCrusading(CrusadeTestSlot));
	TestFalse(TEXT("and the script reads it over"), Crusade->IsCrusadingSlot(CrusadeTestSlot));
	TestTrue(TEXT("the other seat, begun one second later, has its own clock: still crusading"), Crusade->IsCrusading(CrusadeTestSlot + 1));
	TestEqual(TEXT("a failure by delay gives no glory"), Crusade->GetGloryRanks(CrusadeTestSlot), 0);
	return true;
}

// CELEBORN-2245 (AppelDeCroisade.md prio:20 point 2, D89): the crusaders are EPHEMERAL: they disappear when the crusade ends, by its three ends (the script's
// success door, the script's failure door, the delay), only those of the slot whose crusade ended; the units of the population stay. The units are counted
// after the removal is applied (FlushDestructions), through the real chain: BirthContingents -> unit subsystem -> the end -> the unit subsystem.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeEndRemovesCrusadersTest, "HeroesOfLiberty.Crusade.EndRemovesCrusaders",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeEndRemovesCrusadersTest::RunTest(const FString& Parameters)
{
	FCrusadeWorld Fixture;
	Fixture.World->SetGameState(Fixture.World->SpawnActor<AHOLGameState>());
	UHOLCrusadeSubsystem* Crusade = Fixture.Crusade();
	UHOLUnitSubsystem* Units = Fixture.World->GetSubsystem<UHOLUnitSubsystem>();
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade) || !TestNotNull(TEXT("the unit subsystem"), Units) || !TestNotNull(TEXT("the script crusade board"), UHOLCrusadeBoard::Find(Fixture.World)))
	{
		return false;
	}
	const FName Pilgrim(TEXT("ArmedPilgrim"));
	const TArray<FVector> Citadels = { FVector(0.0, 0.0, 0.0) };
	const FVector MainCentre(-5000.0, -5000.0, 0.0);
	const auto Serve = [Units]()
	{
		for (int32 Guard = 0; Guard < 1000 && Units->ServeBirthRequests() > 0; ++Guard)
		{
		}
	};
	const auto Living = [Units](const int32 Owner)
	{
		TArray<uint32> Ids;
		Units->GetAllUnitIds(Ids);
		int32 Count = 0;
		for (const uint32 Id : Ids)
		{
			FHOLUnitView View;
			Count += Units->GetUnitView(Id, View) && View.OwnerPlayer == Owner ? 1 : 0;
		}
		return Count;
	};
	const auto BirthCrusade = [&](const int32 Slot, const int32 Troops)
	{
		const TArray<FName> Types = { Pilgrim };
		const TArray<int32> Counts = { Troops };
		Crusade->BeginCrusade(Slot);
		const int32 Born = Crusade->BirthContingents(Slot, Types, Counts, Citadels, MainCentre);
		Serve();
		return Born;
	};

	// One unit of the population of slot 0 (it must survive every end), two crusaders of slot 1 and three of slot 0.
	FHOLUnitSpawnRequest Citizen;
	Citizen.TypeName = Pilgrim;
	Citizen.Count = 1;
	Citizen.OwnerPlayer = 0;
	Citizen.Center = FVector(0.0, 0.0, 0.0);
	Citizen.Radius = 300.f;
	Units->RequestUnits(Citizen);
	Serve();
	TestEqual(TEXT("slot 1 crusade is born"), BirthCrusade(1, 2), 2);
	TestEqual(TEXT("slot 0 crusade is born"), BirthCrusade(0, 3), 3);
	if (!TestEqual(TEXT("slot 0 stands as citizen and three crusaders"), Living(0), 4) || !TestEqual(TEXT("slot 1 stands as two crusaders"), Living(1), 2))
	{
		return false;
	}

	// The success door: slot 0's three crusaders go, its citizen and slot 1's crusaders stay.
	int32 Ranks = 0;
	int32 Gold = 0;
	TestTrue(TEXT("the success is taken"), Crusade->NoteMainCallSuccessForSlot(0, 500, Ranks, Gold));
	Units->FlushDestructions();
	TestEqual(TEXT("success: only the citizen of slot 0 is left"), Living(0), 1);
	TestEqual(TEXT("success: the other slot's crusaders are not touched"), Living(1), 2);

	// The failure door: slot 1's crusaders go.
	Crusade->EndCrusadeForSlot(1);
	Units->FlushDestructions();
	TestEqual(TEXT("failure: slot 1 has nothing left"), Living(1), 0);
	TestEqual(TEXT("failure: the citizen of slot 0 is still there"), Living(0), 1);

	// The delay: a new crusade of slot 0 is born, the delay goes by, the crusaders go.
	TestEqual(TEXT("a new crusade is born"), BirthCrusade(0, 3), 3);
	TestEqual(TEXT("citizen and three new crusaders"), Living(0), 4);
	Crusade->AdvanceSeconds(static_cast<float>(UHOLCrusadeSubsystem::GetCrusadeDelaySeconds()));
	TestFalse(TEXT("the delay is over"), Crusade->IsCrusading(0));
	Units->FlushDestructions();
	TestEqual(TEXT("delay: only the citizen is left"), Living(0), 1);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeScriptDoorsTest, "HeroesOfLiberty.Crusade.ScriptDoors",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeScriptDoorsTest::RunTest(const FString& Parameters)
{
	FCrusadeWorld Fixture;
	UHOLCrusadeSubsystem* Crusade = Fixture.Crusade();
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade) || !TestNotNull(TEXT("the script crusade board"), UHOLCrusadeBoard::Find(Fixture.World)))
	{
		return false;
	}
	int32 Ranks = -1;
	int32 Gold = -1;
	TestFalse(TEXT("no crusade on: no success is paid"), Crusade->NoteMainCallSuccessForSlot(CrusadeTestSlot, 500, Ranks, Gold));
	TestEqual(TEXT("nothing paid"), Gold, 0);
	TestEqual(TEXT("no rank"), Crusade->GetGloryRanks(CrusadeTestSlot), 0);

	// Success: the crusade ends, the rank and the gold are the ones the rule gave (same as NoteMainCallSuccess), once only.
	Crusade->BeginCrusade(CrusadeTestSlot);
	TestTrue(TEXT("a crusade on: the success is taken"), Crusade->NoteMainCallSuccessForSlot(CrusadeTestSlot, 500, Ranks, Gold));
	TestEqual(TEXT("the gold of the call is paid"), Gold, 500);
	TestEqual(TEXT("the rank returned is the slot's rank"), Ranks, Crusade->GetGloryRanks(CrusadeTestSlot));
	TestEqual(TEXT("one rank gained"), Ranks, 1);
	TestFalse(TEXT("the crusade is over"), Crusade->IsCrusadingSlot(CrusadeTestSlot));
	TestFalse(TEXT("a second success of the same call pays nothing"), Crusade->NoteMainCallSuccessForSlot(CrusadeTestSlot, 500, Ranks, Gold));
	TestEqual(TEXT("and the rank stays"), Crusade->GetGloryRanks(CrusadeTestSlot), 1);

	// Failure: the crusade ends, no gain.
	Crusade->BeginCrusade(CrusadeTestSlot + 1);
	TestTrue(TEXT("the other seat is crusading"), Crusade->IsCrusadingSlot(CrusadeTestSlot + 1));
	Crusade->EndCrusadeForSlot(CrusadeTestSlot + 1);
	TestFalse(TEXT("the failure ends it"), Crusade->IsCrusadingSlot(CrusadeTestSlot + 1));
	TestEqual(TEXT("with no glory"), Crusade->GetGloryRanks(CrusadeTestSlot + 1), 0);
	return true;
}

// CELEBORN-2245b (D88): the crusade is ANNOUNCED to the adversary. Setting the call's target (SetCallTarget, the door the call RPC uses) sends one
// CrusadeCalled forum event to every machine; its message is a major alert for the adversaries of the caller, none for the caller or its ally,
// and the cvar hol.Crusade.Announce 0 gives the old silent behaviour back (Retours/Q-croisade-annonce.md).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCrusadeAnnouncesToTheEnemyTest, "HeroesOfLiberty.Crusade.AnnouncesToTheEnemy",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)

bool FHOLCrusadeAnnouncesToTheEnemyTest::RunTest(const FString& Parameters)
{
	FCrusadeWorld Fixture;
	AHOLGameState* State = Fixture.World->SpawnActor<AHOLGameState>();
	Fixture.World->SetGameState(State);
	UHOLCrusadeSubsystem* Crusade = Fixture.Crusade();
	if (!TestNotNull(TEXT("the game state"), State) || !TestNotNull(TEXT("the crusade subsystem"), Crusade))
	{
		return false;
	}
	FHOLMatchConfig Config = FHOLMatchConfig::MakeDefault();
	for (int32 Index = 0; Index < Config.Slots.Num(); ++Index)
	{
		Config.Slots[Index].State = Index < 4 ? (Index == 0 ? EHOLSlotState::Human : EHOLSlotState::AI) : EHOLSlotState::Closed;
		Config.Slots[Index].Team = Index < 2 ? 1 : 2;
	}
	TArray<FHOLForumEvent> Events;
	State->OnForumEvent.AddLambda([&Events](const FHOLForumEvent& Event) { Events.Add(Event); });

	// Slot 0 (team 1) calls its crusade: one event, from slot 0.
	Crusade->SetCallTarget(0, FVector(20000.0, 0.0, 0.0));
	if (!TestEqual(TEXT("one CrusadeCalled event is sent"), Events.Num(), 1) || !TestTrue(TEXT("its kind"), Events[0].Kind == EHOLForumEventKind::CrusadeCalled))
	{
		return false;
	}
	TestEqual(TEXT("it names the caller"), static_cast<int32>(Events[0].Slot), 0);

	// What each machine reads: the adversaries (slots 2, 3) get the major alert naming slot 0; the caller and its ally do not.
	const FHOLForumMessage ForEnemy = HOLForumMessages::GetMessage(Events[0], Config, 2);
	TestTrue(TEXT("an adversary has the major alert"), ForEnemy.bAlert);
	TestTrue(TEXT("the adversary's line names the caller"), ForEnemy.NamedSlots.Contains(0));
	TestTrue(TEXT("the adversary's line is a crusade, not a defeat"), ForEnemy.Shown.Contains(TEXT("croisade")));
	TestFalse(TEXT("the caller has no alert of its own call"), HOLForumMessages::GetMessage(Events[0], Config, 0).bAlert);
	TestFalse(TEXT("the caller's ally has no alert"), HOLForumMessages::GetMessage(Events[0], Config, 1).bAlert);
	TestFalse(TEXT("a spectator is never alerted"), HOLForumMessages::GetMessage(Events[0], Config, INDEX_NONE).bAlert);

	// The old behaviour behind the cvar: 0 = nothing sent.
	IConsoleVariable* Announce = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Crusade.Announce"));
	if (TestNotNull(TEXT("the cvar hol.Crusade.Announce exists"), Announce))
	{
		const int32 Old = Announce->GetInt();
		Announce->Set(0);
		Crusade->SetCallTarget(0, FVector(21000.0, 0.0, 0.0));
		Announce->Set(Old);
		TestEqual(TEXT("with the cvar at 0 nothing more is sent"), Events.Num(), 1);
	}
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
