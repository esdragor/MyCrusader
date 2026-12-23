// Copyright Epic Games, Inc. All Rights Reserved.

#include "AI/HOLAISummary.h"
#include "Buildings/HOLBuilding.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Commands/HOLCommandSubsystem.h"
#include "Engine/Engine.h"
#include "EngineUtils.h"
#include "Engine/World.h"
#include "HAL/IConsoleManager.h"
#include "Map/HOLFogRender.h"
#include "Map/HOLStartSlot.h"
#include "Map/HOLVisionSubsystem.h"
#include "Match/HOLGameState.h"
#include "MassCommonFragments.h"
#include "MassEntitySubsystem.h"
#include "MassExecutor.h"
#include "MassProcessingContext.h"
#include "Match/HOLMatchConfig.h"
#include "Match/HOLPlayerState.h"
#include "Simulation/HOLOrderChainRules.h"
#include "Misc/AutomationTest.h"
#include "Resources/HOLSourceSubsystem.h"
#include "Resources/HOLSourceTypes.h"
#include "Simulation/HOLCombatProcessor.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitScriptLibrary.h"
#include "Simulation/HOLUnitView.h"
#include "Tests/HOLStealthNetTestFilter.h"

#if WITH_DEV_AUTOMATION_TESTS

// F3 checks (FogInProgress.md, D381-D383, D521, D522): the fog's subsystem on a match's server, its real units and trees.
namespace UE::HeroesOfLiberty::Tests::VisionMatch
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;

	const FName Peasant(TEXT("Peasant"));

	/** Slots 0 and 1 in team 1, slot 2 in team 2, the others closed. */
	FHOLMatchConfig MakeTeams()
	{
		FHOLMatchConfig Config = FHOLMatchConfig::MakeDefault();
		for (FHOLMatchSlot& Slot : Config.Slots)
		{
			Slot.State = EHOLSlotState::Closed;
			Slot.Team = 0;
		}
		Config.Slots[0].State = EHOLSlotState::Human;
		Config.Slots[0].Team = 1;
		Config.Slots[1].State = EHOLSlotState::AI;
		Config.Slots[1].Team = 1;
		Config.Slots[2].State = EHOLSlotState::AI;
		Config.Slots[2].Team = 2;
		return Config;
	}

	/** A match's server: its unit and source registries and the fog, no movement (the test moves the units). */
	struct FVisionWorld
	{
		UWorld* World = nullptr;
		UHOLUnitSubsystem* Units = nullptr;
		UHOLSourceSubsystem* Sources = nullptr;
		UHOLVisionSubsystem* Vision = nullptr;
		UMassEntitySubsystem* Entities = nullptr;

		FVisionWorld()
		{
			World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
			FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
			Context.SetCurrentWorld(World);
			World->InitializeActorsForPlay(FURL());
			Units = World->GetSubsystem<UHOLUnitSubsystem>();
			Sources = World->GetSubsystem<UHOLSourceSubsystem>();
			Vision = World->GetSubsystem<UHOLVisionSubsystem>();
			Entities = World->GetSubsystem<UMassEntitySubsystem>();
			if (Sources)
			{
				Sources->OnWorldBeginPlay(*World);
			}
		}

		~FVisionWorld()
		{
			GEngine->DestroyWorldContext(World);
			World->DestroyWorld(false);
		}

		bool IsReady() const { return Units && Sources && Vision && Entities && World->GetSubsystem<UHOLSimulationSubsystem>(); }

		/**
		 * A unit of Type born for Owner at Location, its identifier (0 if none). bSearching: born again until its identifier
		 * is a multiple of 4, so it searches for a target each step (the test world's step index stays 0, a unit searches
		 * one step of 4 by its identifier, UHOLCombatProcessor).
		 */
		uint32 Place(const FName Type, const int32 Owner, const FVector& Location, const bool bSearching = false) const
		{
			for (int32 Attempt = 0; Attempt < 8; ++Attempt)
			{
				const uint32 Born = PlaceOnce(Type, Owner, Location);
				if (Born == 0 || !bSearching || Born % 4 == 0)
				{
					return Born;
				}
				Units->RequestDestroyUnits({ Born });
				Units->FlushDestructions();
			}
			return 0;
		}

		uint32 PlaceOnce(const FName Type, const int32 Owner, const FVector& Location) const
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
			After.RemoveAll([&Before](const uint32 Id) { return Before.Contains(Id); });
			return After.Num() == 1 ? After[0] : 0;
		}

		void Move(const uint32 UnitId, const FVector& Location) const
		{
			if (FTransformFragment* Transform = Entities->GetMutableEntityManager().GetFragmentDataPtr<FTransformFragment>(Units->FindEntity(UnitId)))
			{
				Transform->GetMutableTransform().SetLocation(Location);
			}
		}

		FVector Centre(const FIntPoint& Cell) const
		{
			return FVector(Vision->GetMap().GetGrid().GetCenter(Cell), 0.);
		}
	};
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchUnitsTest, "HeroesOfLiberty.Vision.Match.Units", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchUnitsTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady()))
	{
		return false;
	}
	const FHOLMatchConfig Teams = MakeTeams();
	Match.Vision->Start(Teams, EHOLFogMode::Normal);
	TestTrue(TEXT("started"), Match.Vision->IsStarted());
	TestEqual(TEXT("one camp per team"), Match.Vision->GetMap().GetNumCamps(), 2);
	TestEqual(TEXT("allies share a camp"), Match.Vision->GetCampIndex(1), Match.Vision->GetCampIndex(0));
	TestNotEqual(TEXT("the enemy has its own"), Match.Vision->GetCampIndex(2), Match.Vision->GetCampIndex(0));
	TestEqual(TEXT("a closed slot has none"), Match.Vision->GetCampIndex(5), INDEX_NONE);

	const uint32 Scout = Match.Place(Peasant, 0, FVector::ZeroVector);
	if (!TestNotEqual(TEXT("a Peasant born"), Scout, 0u))
	{
		return false;
	}
	const FVector Near(2000., 0., 0.);
	TestEqual(TEXT("before the step: black"), Match.Vision->GetVision(0, Near), EHOLCellVision::Unexplored);
	Match.Vision->Update();
	TestEqual(TEXT("its observer"), Match.Vision->GetMap().GetNumObservers(), 1);
	TestTrue(TEXT("it sees around it"), Match.Vision->IsVisible(0, Near));
	TestTrue(TEXT("its ally sees it too"), Match.Vision->IsVisible(1, Near));
	TestEqual(TEXT("the enemy: black"), Match.Vision->GetVision(2, Near), EHOLCellVision::Unexplored);
	TestFalse(TEXT("beyond its sight: black"), Match.Vision->IsVisible(0, FVector(5000., 0., 0.)));

	// A wood across its way: 3 trees a cell on a column three cells ahead of where it goes, before it gets there.
	const FIntPoint Goal = Match.Vision->GetMap().GetGrid().ToCell(FVector2D(20000., 0.));
	for (int32 Row = -9; Row <= 9; ++Row)
	{
		for (const double Offset : { -100., 0., 100. })
		{
			Match.Sources->AddSource(HOLSourceTypeNames::Tree, Match.Centre(FIntPoint(Goal.X + 3, Goal.Y + Row)) + FVector(Offset, Offset, 0.));
		}
	}
	Match.Move(Scout, Match.Centre(Goal));
	Match.Vision->Update();
	TestEqual(TEXT("left behind: explored"), Match.Vision->GetVision(0, Near), EHOLCellVision::Explored);
	TestTrue(TEXT("where it stands: in sight"), Match.Vision->IsVisible(0, Match.Centre(Goal)));
	TestTrue(TEXT("the wood's edge: in sight"), Match.Vision->IsVisible(0, Match.Centre(FIntPoint(Goal.X + 3, Goal.Y))));
	TestEqual(TEXT("behind the wood: black"), Match.Vision->GetVision(0, Match.Centre(FIntPoint(Goal.X + 5, Goal.Y))), EHOLCellVision::Unexplored);
	TestFalse(TEXT("an enemy behind the wood: not seen"), Match.Vision->IsVisible(0, Match.Centre(FIntPoint(Goal.X + 4, Goal.Y))));

	Match.Units->RequestDestroyUnits({ Scout });
	Match.Units->FlushDestructions();
	Match.Vision->Update();
	TestEqual(TEXT("gone: no observer"), Match.Vision->GetMap().GetNumObservers(), 0);
	TestEqual(TEXT("gone: what it saw stays explored"), Match.Vision->GetVision(0, Match.Centre(Goal)), EHOLCellVision::Explored);

	// D522: no fog, everything in sight for everyone.
	Match.Vision->Start(Teams, EHOLFogMode::Disabled);
	TestTrue(TEXT("no fog: the enemy sees everything"), Match.Vision->IsVisible(2, FVector(30000., -30000., 0.)));
	// D389: the map explored, nothing in sight without an observer.
	Match.Vision->Start(Teams, EHOLFogMode::Explored);
	TestEqual(TEXT("explored map: grey from the start"), Match.Vision->GetVision(2, FVector(30000., -30000., 0.)), EHOLCellVision::Explored);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchBuildingsTest, "HeroesOfLiberty.Vision.Match.Buildings", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchBuildingsTest::RunTest(const FString& Parameters)
{
	// F3.2: the buildings see too, a site half as far (their sight from the real table).
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady()))
	{
		return false;
	}
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Normal);
	const UDataTable* Types = GetDefault<UHOLBuildingSettings>()->BuildingTypesTable.LoadSynchronous();
	const FHOLBuildingTypeRow* HouseRow = Types ? Types->FindRow<FHOLBuildingTypeRow>(HOLBuildingTypeNames::House, TEXT("Vision test")) : nullptr;
	const FHOLBuildingTypeRow* BarracksRow = Types ? Types->FindRow<FHOLBuildingTypeRow>(HOLBuildingTypeNames::Barracks, TEXT("Vision test")) : nullptr;
	if (!TestNotNull(TEXT("the house's row"), HouseRow) || !TestNotNull(TEXT("the barracks' row"), BarracksRow))
	{
		return false;
	}
	AHOLBuilding* House = Match.World->SpawnActor<AHOLBuilding>(FVector::ZeroVector, FRotator::ZeroRotator);
	AHOLBuilding* Site = Match.World->SpawnActor<AHOLBuilding>(FVector(30000., 0., 0.), FRotator::ZeroRotator);
	if (!TestNotNull(TEXT("the house"), House) || !TestNotNull(TEXT("the site"), Site))
	{
		return false;
	}
	House->Setup(HOLBuildingTypeNames::House, 0, 0);
	Site->Setup(HOLBuildingTypeNames::Barracks, 2, 2, EHOLConstructionState::Foundation);
	Match.Vision->Update();
	const double Tile = UHOLBuildingSettings::GetTileSize();
	TestTrue(TEXT("the house sees around it"), Match.Vision->IsVisible(0, FVector(HouseRow->SightRadius - Tile, 0., 0.)));
	TestTrue(TEXT("its owner's ally too"), Match.Vision->IsVisible(1, FVector(HouseRow->SightRadius - Tile, 0., 0.)));
	TestFalse(TEXT("the enemy does not"), Match.Vision->IsVisible(2, FVector::ZeroVector));
	TestFalse(TEXT("not beyond its sight"), Match.Vision->IsVisible(0, FVector(HouseRow->SightRadius + Tile, 0., 0.)));
	const double Half = 0.5 * BarracksRow->SightRadius;
	TestTrue(TEXT("a site sees half as far"), Match.Vision->IsVisible(2, FVector(30000. + Half - Tile, 0., 0.)));
	TestFalse(TEXT("a site: not beyond the half"), Match.Vision->IsVisible(2, FVector(30000. + Half + Tile, 0., 0.)));

	House->Destroy();
	Match.Vision->Update();
	TestFalse(TEXT("destroyed: no more sight"), Match.Vision->IsVisible(0, FVector::ZeroVector));
	TestEqual(TEXT("destroyed: what it saw stays explored"), Match.Vision->GetVision(0, FVector::ZeroVector), EHOLCellVision::Explored);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchGhostsTest, "HeroesOfLiberty.Vision.Match.Ghosts", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchGhostsTest::RunTest(const FString& Parameters)
{
	// F4 (D382, D520): the server remembers per camp the enemy's buildings seen, never its units.
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady()))
	{
		return false;
	}
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Normal);
	const FVector Far(-30000., 0., 0.);
	const FVector HousePlace(30000., 0., 0.);
	AHOLBuilding* House = Match.World->SpawnActor<AHOLBuilding>(HousePlace, FRotator::ZeroRotator);
	if (!TestNotNull(TEXT("the enemy's house"), House))
	{
		return false;
	}
	House->Setup(HOLBuildingTypeNames::House, 2, 2);
	const uint64 HouseKey = HOLVisionRules::MakeGhostKey(false, House->GetUniqueID());
	const uint32 Enemy = Match.Place(Peasant, 2, HousePlace + FVector(0., 1200., 0.));
	const uint32 Scout = Match.Place(Peasant, 0, HousePlace + FVector(-1600., 0., 0.));
	if (!TestNotEqual(TEXT("the scout"), Scout, 0u) || !TestNotEqual(TEXT("the enemy's Peasant"), Enemy, 0u))
	{
		return false;
	}
	Match.Vision->Update();
	const TMap<uint64, FHOLGhost>* Seen = Match.Vision->GetGhosts(0);
	if (!TestNotNull(TEXT("its camp's memory"), Seen))
	{
		return false;
	}
	TestTrue(TEXT("the house seen: remembered"), Seen->Contains(HouseKey));
	TestEqual(TEXT("only the house (no unit, no source here)"), Seen->Num(), 1);
	TestTrue(TEXT("its ally remembers it too"), Match.Vision->GetGhosts(1) && Match.Vision->GetGhosts(1)->Contains(HouseKey));

	Match.Move(Scout, Far);
	Match.Vision->Update();
	House->Destroy();
	Match.Vision->Update();
	TestTrue(TEXT("destroyed out of sight: still remembered"), Match.Vision->GetGhosts(0)->Contains(HouseKey));

	Match.Move(Scout, HousePlace + FVector(-1600., 0., 0.));
	Match.Vision->Update();
	TestFalse(TEXT("back there: forgotten"), Match.Vision->GetGhosts(0)->Contains(HouseKey));

	Match.Vision->Start(MakeTeams(), EHOLFogMode::Disabled);
	TestNull(TEXT("no fog: no memory"), Match.Vision->GetGhosts(0));
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchBuildingMemoryTest, "HeroesOfLiberty.Vision.Match.BuildingMemory", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchBuildingMemoryTest::RunTest(const FString& Parameters)
{
	// F7.3 (b): on the real chain (real buildings, real sight, real memory), how the viewer's machine draws each building.
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady()))
	{
		return false;
	}
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Normal);
	const FVector SeenPlace(30000., 0., 0.);
	const FVector UnseenPlace(-30000., 0., 0.);
	const FVector OwnPlace(0., 30000., 0.);
	AHOLBuilding* Seen = Match.World->SpawnActor<AHOLBuilding>(SeenPlace, FRotator::ZeroRotator);
	AHOLBuilding* Unseen = Match.World->SpawnActor<AHOLBuilding>(UnseenPlace, FRotator::ZeroRotator);
	AHOLBuilding* Own = Match.World->SpawnActor<AHOLBuilding>(OwnPlace, FRotator::ZeroRotator);
	if (!TestTrue(TEXT("three buildings"), Seen && Unseen && Own))
	{
		return false;
	}
	Seen->Setup(HOLBuildingTypeNames::House, 2, 2);
	Unseen->Setup(HOLBuildingTypeNames::House, 2, 2);
	Own->Setup(HOLBuildingTypeNames::House, 1, 1);
	Seen->SetConstructionState(EHOLConstructionState::UnderConstruction);
	const uint32 Scout = Match.Place(Peasant, 0, SeenPlace + FVector(-1600., 0., 0.));
	if (!TestNotEqual(TEXT("the scout"), Scout, 0u))
	{
		return false;
	}
	Match.Vision->Update();
	Match.Vision->RefreshBuildingMemory(0);
	TestEqual(TEXT("in sight: live"), Seen->GetFogDraw(), EHOLBuildingDraw::Live);
	TestEqual(TEXT("never seen, far: hidden"), Unseen->GetFogDraw(), EHOLBuildingDraw::Hidden);
	TestEqual(TEXT("the ally's own, far: live"), Own->GetFogDraw(), EHOLBuildingDraw::Live);

	Match.Move(Scout, OwnPlace);
	Match.Vision->Update();
	Seen->SetConstructionState(EHOLConstructionState::Finished);
	Match.Vision->Update();
	Match.Vision->RefreshBuildingMemory(0);
	TestEqual(TEXT("seen then left: from the memory"), Seen->GetFogDraw(), EHOLBuildingDraw::Memory);
	TestEqual(TEXT("as it was when seen (a site), not as it is now"), Seen->GetRememberedState(), EHOLBuildingSight::Site);
	TestEqual(TEXT("never seen: still hidden"), Unseen->GetFogDraw(), EHOLBuildingDraw::Hidden);

	Match.Move(Scout, SeenPlace + FVector(-1600., 0., 0.));
	Match.Vision->Update();
	Match.Vision->RefreshBuildingMemory(0);
	TestEqual(TEXT("back in sight: live again"), Seen->GetFogDraw(), EHOLBuildingDraw::Live);

	Match.Vision->RefreshBuildingMemory(2);
	TestEqual(TEXT("the enemy's viewer: his own camp's is live"), Seen->GetFogDraw(), EHOLBuildingDraw::Live);

	Match.Vision->Start(MakeTeams(), EHOLFogMode::Disabled);
	Match.Vision->RefreshBuildingMemory(0);
	TestEqual(TEXT("no fog: everything live"), Unseen->GetFogDraw(), EHOLBuildingDraw::Live);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchSourceMemoryTest, "HeroesOfLiberty.Vision.Match.SourceMemory", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchSourceMemoryTest::RunTest(const FString& Parameters)
{
	// F7.3 (c): on the real chain (real trees, real sight, real memory), a tree cut out of sight stays drawn until its place is seen again.
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady()))
	{
		return false;
	}
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Normal);
	const FVector SeenPlace(30000., 0., 0.);
	const FVector UnseenPlace(-30000., 0., 0.);
	const FVector AwayPlace(0., 30000., 0.);
	const int32 Seen = Match.Sources->AddSource(HOLSourceTypeNames::Tree, SeenPlace);
	const int32 SeenNear = Match.Sources->AddSource(HOLSourceTypeNames::Tree, SeenPlace + FVector(500., 500., 0.));
	const int32 Unseen = Match.Sources->AddSource(HOLSourceTypeNames::Tree, UnseenPlace);
	const uint32 Scout = Match.Place(Peasant, 0, SeenPlace + FVector(-1600., 0., 0.));
	if (!TestTrue(TEXT("trees and a scout"), Seen != INDEX_NONE && SeenNear != INDEX_NONE && Unseen != INDEX_NONE && Scout != 0))
	{
		return false;
	}
	Match.Vision->Update();
	Match.Vision->RefreshSourceMemory(0);
	TestTrue(TEXT("seen: remembered"), Match.Vision->GetGhosts(0)->Contains(HOLVisionRules::MakeGhostKey(true, Seen)));

	Match.Sources->Take(SeenNear, 1000000);
	TestFalse(TEXT("cut in sight: gone at once"), Match.Sources->IsDrawn(SeenNear));

	Match.Move(Scout, AwayPlace);
	Match.Vision->Update();
	Match.Vision->RefreshSourceMemory(0);
	Match.Sources->Take(Seen, 1000000);
	Match.Sources->Take(Unseen, 1000000);
	TestTrue(TEXT("cut out of sight, seen before: still drawn"), Match.Sources->IsDrawn(Seen));
	TestFalse(TEXT("cut out of sight, never seen: not drawn"), Match.Sources->IsDrawn(Unseen));
	TestFalse(TEXT("but not standing: the sim has it cut"), Match.Sources->GetSources()[Seen].IsStanding());

	Match.Vision->Update();
	Match.Vision->RefreshSourceMemory(0);
	TestTrue(TEXT("still away: still drawn"), Match.Sources->IsDrawn(Seen));

	Match.Move(Scout, SeenPlace + FVector(-1600., 0., 0.));
	Match.Vision->Update();
	Match.Vision->RefreshSourceMemory(0);
	TestFalse(TEXT("back in sight: the cut is learned, gone"), Match.Sources->IsDrawn(Seen));
	TestEqual(TEXT("nothing kept"), Match.Sources->GetKeptDrawn().Num(), 0);

	Match.Vision->Start(MakeTeams(), EHOLFogMode::Disabled);
	const int32 NoFog = Match.Sources->AddSource(HOLSourceTypeNames::Tree, UnseenPlace + FVector(0., 5000., 0.));
	Match.Sources->Take(NoFog, 1000000);
	TestFalse(TEXT("no fog: a cut tree is gone at once"), Match.Sources->IsDrawn(NoFog));
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchGhostActorsTest, "HeroesOfLiberty.Vision.Match.GhostActors", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchGhostActorsTest::RunTest(const FString& Parameters)
{
	// F7.3 (b), a client: the real building goes (the server stops sending it out of sight), the camp's memory draws it with an actor of its own.
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady()))
	{
		return false;
	}
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Normal);
	const FVector HousePlace(30000., 0., 0.);
	const FVector AwayPlace(0., 30000., 0.);
	AHOLBuilding* House = Match.World->SpawnActor<AHOLBuilding>(HousePlace, FRotator::ZeroRotator);
	if (!TestNotNull(TEXT("the enemy's house"), House))
	{
		return false;
	}
	House->Setup(HOLBuildingTypeNames::House, 2, 2);
	const uint32 Scout = Match.Place(Peasant, 0, HousePlace + FVector(-1600., 0., 0.));
	if (!TestNotEqual(TEXT("the scout"), Scout, 0u))
	{
		return false;
	}
	Match.Vision->Update();
	TestEqual(TEXT("in sight: no actor of the memory"), Match.Vision->SyncGhostActors(0), 0);

	Match.Move(Scout, AwayPlace);
	Match.Vision->Update();
	TestEqual(TEXT("out of sight, the real one still here: no double"), Match.Vision->SyncGhostActors(0), 0);

	House->Destroy();
	Match.Vision->Update();
	TestEqual(TEXT("out of sight, the real one gone: one actor from the memory"), Match.Vision->SyncGhostActors(0), 1);
	int32 NumGhostActors = 0;
	for (TActorIterator<AHOLBuilding> It(Match.World); It; ++It)
	{
		if (It->IsFogGhostActor())
		{
			++NumGhostActors;
			TestEqual(TEXT("drawn from the memory"), It->GetFogDraw(), EHOLBuildingDraw::Memory);
			TestEqual(TEXT("a house"), It->GetTypeName(), HOLBuildingTypeNames::House);
			TestEqual(TEXT("the enemy's"), static_cast<int32>(It->GetOwnerPlayer()), 2);
		}
	}
	TestEqual(TEXT("one such actor in the world"), NumGhostActors, 1);
	Match.Vision->Update();
	TestEqual(TEXT("it is no one's memory: the next step keeps one"), Match.Vision->SyncGhostActors(0), 1);
	TestEqual(TEXT("and still one in the memory of buildings of others"), Match.Vision->GetGhosts(0)->Num(), 1);

	Match.Move(Scout, HousePlace + FVector(-1600., 0., 0.));
	Match.Vision->Update();
	TestEqual(TEXT("back in sight, nothing there: forgotten, no actor"), Match.Vision->SyncGhostActors(0), 0);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchMinimapReaderTest, "HeroesOfLiberty.Vision.Match.MinimapReader", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchMinimapReaderTest::RunTest(const FString& Parameters)
{
	// The contract with the minimap (Galadriel, InterfaceInProgress.md): what it reads of the fog's picture, as it will read it (texture,
	// cell reader, version and delegate), on the real chain (real unit, real sight).
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	// Not the world's own: the tests run without rendering, where it is not created; this one is only asked for its picture.
	UHOLFogRenderSubsystem* Picture = NewObject<UHOLFogRenderSubsystem>(Match.World);
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady() && Picture))
	{
		return false;
	}
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Normal);
	TestFalse(TEXT("before the first picture: no fog to draw, the minimap draws everything"), Picture->IsFogActive());
	TestEqual(TEXT("... every point in sight"), Picture->GetCellVision(FVector2D(1000., 1000.)), EHOLCellVision::Visible);
	TestNull(TEXT("... and no texture"), Picture->GetTexture());

	const FVector Start(2000., -3000., 0.);
	const uint32 Scout = Match.Place(Peasant, 0, Start);
	if (!TestNotEqual(TEXT("the scout"), Scout, 0u))
	{
		return false;
	}
	int32 NumChanges = 0;
	const FDelegateHandle Handle = Picture->OnPictureChanged.AddLambda([&NumChanges]() { ++NumChanges; });
	Match.Vision->Update();
	Picture->RefreshTexture(0);
	const uint32 First = Picture->GetVersion();
	TestTrue(TEXT("the fog is active"), Picture->IsFogActive());
	TestEqual(TEXT("the delegate fired once"), NumChanges, 1);
	const FHOLVisionGrid& Grid = Picture->GetGrid();
	if (!TestNotNull(TEXT("the texture"), Picture->GetTexture()) || !TestEqual(TEXT("one byte a cell"), Picture->GetBytes().Num(), Grid.Side * Grid.Side))
	{
		return false;
	}
	TestEqual(TEXT("the texture is the grid"), Picture->GetTexture()->GetSizeX(), Grid.Side);
	TestEqual(TEXT("under the scout: in sight"), Picture->GetCellVision(FVector2D(Start)), EHOLCellVision::Visible);
	TestEqual(TEXT("far away: black"), Picture->GetCellVision(FVector2D(-40000., 40000.)), EHOLCellVision::Unexplored);

	// The texel the minimap samples at ToPictureUV is the cell's byte (U along +X, V along +Y, lower corner first).
	const FVector2D UV = Picture->ToPictureUV(FVector2D(Start));
	const FIntPoint Texel(FMath::FloorToInt32(UV.X * Grid.Side), FMath::FloorToInt32(UV.Y * Grid.Side));
	TestEqual(TEXT("the texel of the UV is the scout's cell"), Texel, Grid.ToCell(FVector2D(Start)));
	TestEqual(TEXT("its byte is the in-sight byte"), Picture->GetBytes()[Texel.Y * Grid.Side + Texel.X], HOLFogPicture::ToByte(EHOLCellVision::Visible));

	Picture->RefreshTexture(0);
	TestEqual(TEXT("nothing changed: same version"), Picture->GetVersion(), First);
	TestEqual(TEXT("... no delegate"), NumChanges, 1);

	Match.Move(Scout, FVector(30000., 30000., 0.));
	Match.Vision->Update();
	Picture->RefreshTexture(0);
	TestTrue(TEXT("it moved: the version went on"), Picture->GetVersion() > First);
	TestEqual(TEXT("... the delegate fired again"), NumChanges, 2);
	TestEqual(TEXT("where it was: explored, grey"), Picture->GetCellVision(FVector2D(Start)), EHOLCellVision::Explored);
	TestEqual(TEXT("... the byte of the grey"), Picture->GetBytes()[Texel.Y * Grid.Side + Texel.X], HOLFogPicture::ToByte(EHOLCellVision::Explored));
	Picture->OnPictureChanged.Remove(Handle);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchCampsSeeingTest, "HeroesOfLiberty.Vision.Match.CampsSeeing", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchCampsSeeingTest::RunTest(const FString& Parameters)
{
	// F6c (D518): the camps that see a building, the set the server sends it to (an Iris group, UHOLFogNetSubsystem).
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady()))
	{
		return false;
	}
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Normal);
	const FVector HousePlace(30000., 0., 0.);
	AHOLBuilding* House = Match.World->SpawnActor<AHOLBuilding>(HousePlace, FRotator::ZeroRotator);
	if (!TestNotNull(TEXT("the enemy's house"), House))
	{
		return false;
	}
	House->Setup(HOLBuildingTypeNames::House, 2, 2);
	const FHOLBuildingTypeRow* Row = House->GetType();
	if (!TestNotNull(TEXT("its row"), Row))
	{
		return false;
	}
	const FVector2D Half = 0.5 * Row->Footprint;
	const uint32 Owner = 1u << Match.Vision->GetCampIndex(2);
	const uint32 Team = 1u << Match.Vision->GetCampIndex(0);
	Match.Vision->Update();
	TestEqual(TEXT("seen by its owner's camp only"), Match.Vision->GetCampsSeeing(HousePlace, Half), Owner);
	const uint32 Scout = Match.Place(Peasant, 0, HousePlace + FVector(-1600., 0., 0.));
	if (!TestNotEqual(TEXT("the scout"), Scout, 0u))
	{
		return false;
	}
	Match.Vision->Update();
	TestEqual(TEXT("a scout beside it: seen by both"), Match.Vision->GetCampsSeeing(HousePlace, Half), Owner | Team);
	Match.Move(Scout, FVector(-30000., 0., 0.));
	Match.Vision->Update();
	TestEqual(TEXT("the scout gone: its owner's again"), Match.Vision->GetCampsSeeing(HousePlace, Half), Owner);
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Disabled);
	TestEqual(TEXT("no fog: every camp"), Match.Vision->GetCampsSeeing(HousePlace, Half), HOLVisionRules::AllCamps);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchStealthNetworkTest, "HeroesOfLiberty.Vision.Match.StealthNetwork", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchStealthNetworkTest::RunTest(const FString& Parameters)
{
	// ARWEN-1304 (D824 Q1 A): the camps a unit is SENT to (the set UHOLUnitReplicationSubsystem builds, GetCampsSeeingUnit) lose the enemy camps the
	// stealth filter hides it from; its owner's camp keeps its bit, and a match without fog hides nothing. Real units and real fog; the filter is
	// a stand-in for the script rule (it only answers and records the question, the rule is tested in script).
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady()))
	{
		return false;
	}
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Normal);
	const FVector Spot(30000., 0., 0.);
	const uint32 Enemy = Match.Place(Peasant, 2, Spot);
	const uint32 Scout = Match.Place(Peasant, 0, Spot + FVector(-1600., 0., 0.));
	if (!TestTrue(TEXT("the enemy unit and the scout beside it"), Enemy != 0u && Scout != 0u))
	{
		return false;
	}
	Match.Vision->Update();
	const int32 OwnerCamp = Match.Vision->GetCampIndex(2);
	const int32 ViewerCamp = Match.Vision->GetCampIndex(0);
	const uint32 Owner = 1u << OwnerCamp;
	const uint32 Viewer = 1u << ViewerCamp;
	TestEqual(TEXT("no filter set: the scout's camp and the owner's both receive the unit"), Match.Vision->GetCampsSeeingUnit(Spot, OwnerCamp), Owner | Viewer);

	UHOLStealthNetTestFilter* Filter = NewObject<UHOLStealthNetTestFilter>(GetTransientPackage());
	Match.Vision->SetStealthFilter(Filter);
	Filter->bVisible = false;
	const uint32 Hidden = Match.Vision->GetCampsSeeingUnit(Spot, OwnerCamp);
	TestEqual(TEXT("hidden: the enemy camp that would see it does not receive it"), Hidden & Viewer, 0u);
	TestEqual(TEXT("hidden: its owner's camp keeps it"), Hidden & Owner, Owner);
	TestEqual(TEXT("the filter was asked once, for the one enemy camp that sees it"), Filter->NumAsked, 1);
	TestEqual(TEXT("... about the viewing camp"), Filter->LastViewerCamp, ViewerCamp);
	TestEqual(TEXT("... about the unit's camp"), Filter->LastUnitCamp, OwnerCamp);
	TestEqual(TEXT("... at the unit's position (X, Y)"), Filter->LastPosition, FVector2D(Spot));

	Filter->bVisible = true;
	TestEqual(TEXT("revealed (a viewer in range, the filter says visible): both camps receive it"), Match.Vision->GetCampsSeeingUnit(Spot, OwnerCamp), Owner | Viewer);

	Filter->bVisible = false;
	Filter->NumAsked = 0;
	Match.Move(Scout, FVector(-30000., 0., 0.));
	Match.Vision->Update();
	TestEqual(TEXT("no enemy camp sees the cell: it is sent to its owner's camp only"), Match.Vision->GetCampsSeeingUnit(Spot, OwnerCamp), Owner);
	TestEqual(TEXT("... and the filter is not asked about a camp that does not see it"), Filter->NumAsked, 0);

	Match.Vision->Start(MakeTeams(), EHOLFogMode::Disabled);
	TestEqual(TEXT("no fog: every camp, the stealth filter does not apply"), Match.Vision->GetCampsSeeingUnit(Spot, OwnerCamp), HOLVisionRules::AllCamps);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchTrapRevealedTest, "HeroesOfLiberty.Vision.Match.TrapRevealedReachesEnemies", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchTrapRevealedTest::RunTest(const FString& Parameters)
{
	// CELEBORN-0200 (prio:305, follows CELEBORN-0130): a unit a trap reveals (FHOLCombatFragment::bTrapRevealed, written by UHOLTrapProcessor) is shown to the enemy
	// camp that sees its cell, by the network (the camps it is SENT to) and by the script reading (GetEnemiesNear), even where the stealth rule hides it. The filter
	// stands in for the rule: it hides the unit unless a trap reveals it (the rule itself is tested in script). Real units, real fog, the real fragment.
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady()))
	{
		return false;
	}
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Normal);
	const FVector Spot(30000., 0., 0.);
	const uint32 Enemy = Match.Place(Peasant, 2, Spot);
	const uint32 Scout = Match.Place(Peasant, 0, Spot + FVector(-1600., 0., 0.));
	if (!TestTrue(TEXT("the enemy unit and the scout beside it"), Enemy != 0u && Scout != 0u))
	{
		return false;
	}
	Match.Vision->Update();
	FHOLCombatFragment* Combat = Match.Entities->GetMutableEntityManager().GetFragmentDataPtr<FHOLCombatFragment>(Match.Units->FindEntity(Enemy));
	if (!TestNotNull(TEXT("the enemy unit's combat fragment"), Combat))
	{
		return false;
	}
	const uint32 Owner = 1u << Match.Vision->GetCampIndex(2);
	const uint32 Viewer = 1u << Match.Vision->GetCampIndex(0);
	UHOLStealthNetTestFilter* Filter = NewObject<UHOLStealthNetTestFilter>(GetTransientPackage());
	Filter->bVisible = false;
	Filter->bRevealedShows = true;
	Match.Vision->SetStealthFilter(Filter);

	// The network: the camps the unit is sent to, from its own fragment.
	Combat->bTrapRevealed = false;
	const uint32 Hidden = Match.Vision->GetCampsReceivingUnit(Spot, 2, *Combat);
	TestEqual(TEXT("hidden (no trap reveal): the enemy camp that would see it does not receive it"), Hidden & Viewer, 0u);
	TestEqual(TEXT("... its owner's camp keeps it"), Hidden & Owner, Owner);
	Combat->bTrapRevealed = true;
	const uint32 Revealed = Match.Vision->GetCampsReceivingUnit(Spot, 2, *Combat);
	TestEqual(TEXT("revealed by a trap: the enemy camp that sees its cell receives it"), Revealed & Viewer, Viewer);
	TestEqual(TEXT("... its owner's camp keeps it"), Revealed & Owner, Owner);
	TestTrue(TEXT("... the flag of the fragment reached the stealth rule"), Filter->bLastTrapRevealed);

	// The script reading: the scout's enemies near it.
	TArray<int32> Ids;
	TArray<FVector> Places;
	Combat->bTrapRevealed = false;
	TestTrue(TEXT("the scout is known"), UHOLUnitScriptLibrary::GetEnemiesNear(Match.World, static_cast<int32>(Scout), 3000.f, Ids, Places));
	TestFalse(TEXT("hidden (no trap reveal): the scout does not read the enemy unit"), Ids.Contains(static_cast<int32>(Enemy)));
	Match.Place(Peasant, 2, FVector(-30000., 0., 0.)); // one more unit: the shared gather of GetEnemiesNear is made again (it keeps one per frame)
	Combat->bTrapRevealed = true;
	TestTrue(TEXT("the scout is known (2)"), UHOLUnitScriptLibrary::GetEnemiesNear(Match.World, static_cast<int32>(Scout), 3000.f, Ids, Places));
	TestTrue(TEXT("revealed by a trap: the scout reads the enemy unit"), Ids.Contains(static_cast<int32>(Enemy)));
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchOrdersTest, "HeroesOfLiberty.Vision.Match.Orders", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchOrdersTest::RunTest(const FString& Parameters)
{
	// F5 (FogInProgress.md point 3): a player's attack on what its camp does not see is refused (a modified client, a ghost).
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	UHOLCommandSubsystem* Commands = Match.World->GetSubsystem<UHOLCommandSubsystem>();
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady() && Commands != nullptr))
	{
		return false;
	}
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Normal);
	const FVector Far(30000., 0., 0.);
	const uint32 Mine = Match.Place(Peasant, 0, FVector::ZeroVector);
	const uint32 Enemy = Match.Place(Peasant, 2, Far);
	AHOLBuilding* House = Match.World->SpawnActor<AHOLBuilding>(Far + FVector(0., 2000., 0.), FRotator::ZeroRotator);
	if (!TestTrue(TEXT("the units and the house"), Mine != 0 && Enemy != 0 && House != nullptr))
	{
		return false;
	}
	House->Setup(HOLBuildingTypeNames::House, 2, 2);
	Match.Vision->Update();
	const uint32 Attackers[] = { Mine };

	const int32 Before = Commands->GetNumPendingOrders();
	Commands->IssueCombatOrder(Attackers, EHOLOrderKind::Attack, Enemy, 0);
	TestEqual(TEXT("a hidden unit: the attack refused"), Commands->GetNumPendingOrders(), Before);
	Commands->IssueAttackBuildingOrder(Attackers, House, 0);
	TestEqual(TEXT("a hidden building: the attack refused"), Commands->GetNumPendingOrders(), Before);
	Commands->IssueCombatOrder(Attackers, EHOLOrderKind::Attack, Enemy, INDEX_NONE);
	TestEqual(TEXT("the game's own order (no slot): taken"), Commands->GetNumPendingOrders(), Before + 1);

	Match.Move(Mine, Far - FVector(1600., 0., 0.));
	Match.Vision->Update();
	Commands->IssueCombatOrder(Attackers, EHOLOrderKind::Attack, Enemy, 0);
	TestEqual(TEXT("in sight: the attack taken"), Commands->GetNumPendingOrders(), Before + 2);
	Commands->IssueAttackBuildingOrder(Attackers, House, 0);
	TestEqual(TEXT("the building in sight: taken"), Commands->GetNumPendingOrders(), Before + 3);
	return true;
}

namespace UE::HeroesOfLiberty::Tests::VisionMatch
{
	/**
	 * Two enemy Archers 18 m apart (in each other's reach), a wall of trees between them, through the combat processor for
	 * up to 10 s with the fog of Mode: whether both end up shooting.
	 */
	bool ArchersShoot(FAutomationTestBase& Test, const EHOLFogMode Mode)
	{
		FVisionWorld Match;
		UHOLSimulationSubsystem* Simulation = Match.World->GetSubsystem<UHOLSimulationSubsystem>();
		if (!Test.TestTrue(TEXT("the match's subsystems"), Match.IsReady() && Simulation != nullptr))
		{
			return false;
		}
		Match.Vision->Start(MakeTeams(), Mode);
		const FIntPoint Wall = Match.Vision->GetMap().GetGrid().ToCell(FVector2D(900., 0.));
		for (int32 Row = -12; Row <= 12; ++Row)
		{
			for (const double Offset : { -100., 0., 100. })
			{
				Match.Sources->AddSource(HOLSourceTypeNames::Tree, Match.Centre(FIntPoint(Wall.X, Wall.Y + Row)) + FVector(Offset, Offset, 0.));
			}
		}
		const uint32 Mine = Match.Place(TEXT("Archer"), 0, FVector::ZeroVector, true);
		const uint32 Theirs = Match.Place(TEXT("Archer"), 2, FVector(1800., 0., 0.), true);
		if (!Test.TestTrue(TEXT("two Archers searching each step"), Mine != 0 && Theirs != 0))
		{
			return false;
		}
		TSharedPtr<FMassEntityManager> EntityManager = Match.Entities->GetMutableEntityManager().AsShared();
		UHOLCombatProcessor* Combat = NewObject<UHOLCombatProcessor>(Simulation);
		Combat->CallInitialize(Simulation, EntityManager.ToSharedRef());
		const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
		Match.Vision->Update();
		for (int64 Step = 1; Step <= FMath::CeilToInt(10.f / StepSeconds); ++Step)
		{
			Simulation->GetOnStepStarted().Broadcast(Step);
			FMassProcessingContext ProcessingContext(EntityManager, StepSeconds);
			UE::Mass::Executor::Run(*Combat, ProcessingContext);
			Match.Units->FlushDestructions();
			Match.Vision->Update();
			FHOLUnitView Mine1;
			FHOLUnitView Theirs1;
			if (Match.Units->GetUnitView(Mine, Mine1) && Match.Units->GetUnitView(Theirs, Theirs1)
				&& Mine1.Activity == EHOLUnitActivity::Attacking && Theirs1.Activity == EHOLUnitActivity::Attacking)
			{
				return true;
			}
		}
		return false;
	}
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchAutoTargetTest, "HeroesOfLiberty.Vision.Match.AutoTarget", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchAutoTargetTest::RunTest(const FString& Parameters)
{
	// F5: a unit takes on by itself only what its camp sees (two Archers in reach, a wood between them).
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	IConsoleVariable* CombatEnabled = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Combat.Enabled"));
	if (!TestNotNull(TEXT("hol.Combat.Enabled"), CombatEnabled))
	{
		return false;
	}
	const int32 FormerEnabled = CombatEnabled->GetInt();
	CombatEnabled->Set(1, ECVF_SetByCode);
	TestTrue(TEXT("no fog: they shoot each other"), ArchersShoot(*this, EHOLFogMode::Disabled));
	TestFalse(TEXT("the fog: the wood hides them, nobody shoots"), ArchersShoot(*this, EHOLFogMode::Normal));
	CombatEnabled->Set(FormerEnabled, ECVF_SetByCode);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchAISourcesTest, "HeroesOfLiberty.Vision.Match.AISources", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchAISourcesTest::RunTest(const FString& Parameters)
{
	// F-Q11 = B: the AI's economy knows only the sources of the cells its camp explored, as a player (D519).
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady()))
	{
		return false;
	}
	AHOLBuilding* Centre = Match.World->SpawnActor<AHOLBuilding>(FVector::ZeroVector, FRotator::ZeroRotator);
	if (!TestNotNull(TEXT("the AI's centre"), Centre))
	{
		return false;
	}
	Centre->Setup(HOLBuildingTypeNames::MainCentre, 2, 2);
	const int32 Near = Match.Sources->AddSource(HOLSourceTypeNames::Tree, FVector(3000., 0., 0.));
	const int32 Far = Match.Sources->AddSource(HOLSourceTypeNames::Tree, FVector(30000., 0., 0.));
	const auto Knows = [&Match](const int32 SourceIndex)
	{
		const FHOLAISummary Summary = HOLAISummary::Read(*Match.World, 2);
		return Summary.Wood.Sources.ContainsByPredicate([SourceIndex](const FHOLAISourceNear& Source) { return Source.SourceIndex == SourceIndex; });
	};

	Match.Vision->Start(MakeTeams(), EHOLFogMode::Disabled);
	TestTrue(TEXT("no fog: the near tree known"), Knows(Near));
	TestTrue(TEXT("no fog: the far tree known"), Knows(Far));

	Match.Vision->Start(MakeTeams(), EHOLFogMode::Normal);
	Match.Vision->Update();
	TestTrue(TEXT("the fog: the tree its centre sees known"), Knows(Near));
	TestFalse(TEXT("the fog: the tree never seen unknown"), Knows(Far));

	Match.Vision->Start(MakeTeams(), EHOLFogMode::Explored);
	Match.Vision->Update();
	TestTrue(TEXT("explored map: the far tree known"), Knows(Far));
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchForumSightTest, "HeroesOfLiberty.Vision.Match.ForumSight", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchForumSightTest::RunTest(const FString& Parameters)
{
	// F6e.4 (D353): who has the vision of a slot's main forum, as the forum's alert asks it (AHOLGameState::DoesViewerSeeForum).
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady()))
	{
		return false;
	}
	AHOLStartSlot* Start = Match.World->SpawnActor<AHOLStartSlot>(FVector(30000., 0., 0.), FRotator::ZeroRotator);
	AHOLGameState* State = Match.World->SpawnActor<AHOLGameState>();
	if (!TestNotNull(TEXT("the start of slot 0"), Start) || !TestNotNull(TEXT("the game state"), State))
	{
		return false;
	}
	Start->SetSlotIndex(0);
	const FVector Forum = Start->GetMainCentreLocation();
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Normal);
	Match.Vision->Update();
	TestFalse(TEXT("nobody near: the adversary does not see it"), State->DoesViewerSeeForum(2, 0));
	TestFalse(TEXT("a spectator never does"), State->DoesViewerSeeForum(INDEX_NONE, 0));

	const uint32 Scout = Match.Place(Peasant, 2, Forum + FVector(-1600., 0., 0.));
	if (!TestNotEqual(TEXT("the adversary's scout"), Scout, 0u))
	{
		return false;
	}
	Match.Vision->Update();
	TestTrue(TEXT("a scout beside it: its camp sees it"), State->DoesViewerSeeForum(2, 0));
	TestFalse(TEXT("the other camp still does not"), State->DoesViewerSeeForum(0, 0));
	Match.Move(Scout, FVector(-30000., 0., 0.));
	Match.Vision->Update();
	TestFalse(TEXT("the scout gone: no more (the cells stay explored, not in sight)"), State->DoesViewerSeeForum(2, 0));

	// Without a fog the alerts stay those of the camps.
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Disabled);
	TestFalse(TEXT("no fog: no vision to count"), State->DoesViewerSeeForum(2, 0));
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchShownTest, "HeroesOfLiberty.Vision.Match.UnitShown", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchShownTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady()))
	{
		return false;
	}
	// F7 (D381): a unit of another camp is drawn, picked and hovered only in sight of the viewer's camp; his own camp's, always.
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Normal);
	const uint32 Scout = Match.Place(Peasant, 0, FVector::ZeroVector);
	if (!TestNotEqual(TEXT("a Peasant born"), Scout, 0u))
	{
		return false;
	}
	Match.Vision->Update();
	const FVector Near(1000., 0., 0.);
	const FVector Far(5000., 0., 0.);
	TestTrue(TEXT("an enemy in sight is shown"), Match.Vision->IsUnitShown(0, 2, Near));
	TestFalse(TEXT("an enemy out of sight is not"), Match.Vision->IsUnitShown(0, 2, Far));
	TestTrue(TEXT("his ally's unit, in sight or not"), Match.Vision->IsUnitShown(0, 1, Far));
	TestTrue(TEXT("his own unit, in sight or not"), Match.Vision->IsUnitShown(0, 0, Far));
	TestTrue(TEXT("what his ally sees, he is shown"), Match.Vision->IsUnitShown(1, 2, Near));
	TestFalse(TEXT("the enemy, who sees nothing there, is not shown the first camp's unit"), Match.Vision->IsUnitShown(2, 0, Near));
	TestTrue(TEXT("a spectator has no camp: everything (D376)"), Match.Vision->IsUnitShown(INDEX_NONE, 2, Far));

	Match.Move(Scout, FVector(-30000., 0., 0.));
	Match.Vision->Update();
	TestFalse(TEXT("the scout gone: the enemy leaves the view (the cell stays explored, not in sight)"), Match.Vision->IsUnitShown(0, 2, Near));

	Match.Vision->Start(MakeTeams(), EHOLFogMode::Disabled);
	TestTrue(TEXT("no fog: everything is shown"), Match.Vision->IsUnitShown(0, 2, Far));
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchViewerLineTest, "HeroesOfLiberty.Vision.Match.ViewerLine", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchViewerLineTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady()))
	{
		return false;
	}
	// F7.3: the "Fog" line of hol.HUD.Report, for the viewer's slot.
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Normal);
	const uint32 Scout = Match.Place(Peasant, 0, FVector::ZeroVector);
	const uint32 NearEnemy = Match.Place(Peasant, 2, FVector(1000., 0., 0.));
	const uint32 FarEnemy = Match.Place(Peasant, 2, FVector(5000., 0., 0.));
	if (!TestTrue(TEXT("units born"), Scout != 0 && NearEnemy != 0 && FarEnemy != 0))
	{
		return false;
	}
	Match.Vision->Update();
	const FString Line = Match.Vision->MakeViewerLine(0);
	const FHOLVisionMap& Map = Match.Vision->GetMap();
	const int32 Camp = Match.Vision->GetCampIndex(0);
	TestTrue(TEXT("the mode and the camp: ") + Line, Line.StartsWith(FString::Printf(TEXT("mode Normal, camp %d, "), Camp)));
	TestTrue(TEXT("the cells in sight: ") + Line, Line.Contains(FString::Printf(TEXT("in sight %d, "), Map.CountVisible(Camp))));
	TestTrue(TEXT("the cells explored of the grid: ") + Line, Line.Contains(FString::Printf(TEXT("explored %d of %d cells"), Map.CountExplored(Camp), Map.GetGrid().Num())));
	TestTrue(TEXT("the enemy in sight shown, the one out of sight hidden: ") + Line, Line.EndsWith(TEXT("units of others 2 shown 1 hidden 1")));
	const FString EnemyLine = Match.Vision->MakeViewerLine(2);
	TestTrue(TEXT("the enemy's unit 10 m away sees the scout (units of others: his one): ") + EnemyLine, EnemyLine.EndsWith(TEXT("units of others 1 shown 1 hidden 0")));
	const FString SpectatorLine = Match.Vision->MakeViewerLine(INDEX_NONE);
	TestTrue(TEXT("a spectator has no camp: ") + SpectatorLine, SpectatorLine.Contains(TEXT("no camp, everything in sight")));

	Match.Vision->Start(MakeTeams(), EHOLFogMode::Disabled);
	TestEqual(TEXT("no fog"), Match.Vision->MakeViewerLine(0), FString(TEXT("mode Disabled, everything in sight")));
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchOrderLineTest, "HeroesOfLiberty.Vision.Match.OrderLine", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchOrderLineTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady()))
	{
		return false;
	}
	// F7.3 (the user's trial): the order lines of his own units stay (a queue's attack on an enemy out of sight too), but the line to
	// an enemy does not follow it out of his sight: it ends where he saw it when he gave the order. The real chain: an order step
	// built as the processor's, located by AHOLPlayerState::LocateChainStep (the target's place in the simulation).
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Normal);
	const uint32 Scout = Match.Place(Peasant, 0, FVector::ZeroVector);
	const uint32 NearEnemy = Match.Place(Peasant, 2, FVector(1000., 0., 0.));
	const uint32 FarEnemy = Match.Place(Peasant, 2, FVector(5000., 0., 0.));
	if (!TestTrue(TEXT("units born"), Scout != 0 && NearEnemy != 0 && FarEnemy != 0))
	{
		return false;
	}
	Match.Vision->Update();
	const auto EndOf = [&Match](const uint32 Target, const FVector& Recorded, FVector& OutReal)
	{
		FHOLNetChainStep Step;
		Step.Kind = static_cast<uint8>(HOLOrderChain::EStepKind::Attack);
		Step.TargetId = Target;
		Step.Location = Recorded;
		AHOLPlayerState::LocateChainStep(*Match.World, Step, OutReal);
		return Match.Vision->GetOrderLineEnd(0, Recorded, OutReal);
	};
	FVector Real = FVector::ZeroVector;
	const FVector RecordedNear(900., 0., 0.);
	const FVector RecordedFar(4000., 0., 0.);
	const FVector NearEnd = EndOf(NearEnemy, RecordedNear, Real);
	TestEqual(TEXT("the enemy in sight: the line follows it"), NearEnd, Real);
	TestTrue(TEXT("(the step located the enemy in the simulation)"), Real.Equals(FVector(1000., 0., 0.), 100.));
	const FVector HiddenEnd = EndOf(FarEnemy, RecordedFar, Real);
	TestTrue(TEXT("(the step located the hidden enemy too)"), Real.Equals(FVector(5000., 0., 0.), 100.));
	TestEqual(TEXT("the enemy out of sight: the line ends where he saw it"), HiddenEnd, RecordedFar);
	TestEqual(TEXT("a spectator has no camp: the line follows"), Match.Vision->GetOrderLineEnd(INDEX_NONE, RecordedFar, Real), Real);

	Match.Vision->Start(MakeTeams(), EHOLFogMode::Disabled);
	TestEqual(TEXT("no fog: the line follows"), Match.Vision->GetOrderLineEnd(0, RecordedFar, Real), Real);
	return true;
}

// GLORFINDEL-0947 (prio:220, D1047): the escort reads its enemies through GetEnemiesNear; an enemy out of the fog's sight of the follower's camp is NOT returned
// (a bodyguard attacking a hidden enemy would reveal it by its behaviour). Real chain: the vision subsystem's own answer (IsUnitShown) decides; the enemy in sight stays listed.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchEnemiesNearFogTest, "HeroesOfLiberty.Vision.Match.GetEnemiesNearSkipsFoggedEnemy", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchEnemiesNearFogTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady()))
	{
		return false;
	}
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Normal);
	const uint32 Follower = Match.Place(Peasant, 0, FVector::ZeroVector);
	const uint32 Seen = Match.Place(Peasant, 2, FVector(1000., 0., 0.));
	const uint32 Hidden = Match.Place(Peasant, 2, FVector(5000., 0., 0.));
	if (!TestTrue(TEXT("a follower and two enemies born"), Follower != 0 && Seen != 0 && Hidden != 0))
	{
		return false;
	}
	Match.Vision->Update();
	TestTrue(TEXT("the vision rule: the near enemy is in sight, the far one is not"), Match.Vision->IsUnitShown(0, 2, FVector(1000., 0., 0.)) && !Match.Vision->IsUnitShown(0, 2, FVector(5000., 0., 0.)));
	TArray<int32> Ids;
	TArray<FVector> Places;
	TestTrue(TEXT("the follower is known"), UHOLUnitScriptLibrary::GetEnemiesNear(Match.World, static_cast<int32>(Follower), 10000.f, Ids, Places));
	TestTrue(TEXT("the enemy in sight is listed"), Ids.Contains(static_cast<int32>(Seen)));
	TestFalse(TEXT("the enemy under the fog is NOT listed"), Ids.Contains(static_cast<int32>(Hidden)));
	return true;
}

// GLORFINDEL-1522 (prio:222, D1047): the escort must not read an enemy that a stealth zone hides from the follower's camp, even when the fog cell is lit (the camouflage case).
// Real chain: the fog shows the enemy (IsUnitShown), the stealth filter (the stand-in for the script rule) then hides it: GetEnemiesNear drops it; revealed again, it is listed.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVisionMatchEnemiesNearStealthTest, "HeroesOfLiberty.Vision.Match.GetEnemiesNearSkipsStealthHiddenEnemy", UE::HeroesOfLiberty::Tests::VisionMatch::Flags)
bool FHOLVisionMatchEnemiesNearStealthTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::VisionMatch;
	FVisionWorld Match;
	if (!TestTrue(TEXT("the match's subsystems"), Match.IsReady()))
	{
		return false;
	}
	Match.Vision->Start(MakeTeams(), EHOLFogMode::Normal);
	const FVector Spot(1000., 0., 0.);
	const uint32 Follower = Match.Place(Peasant, 0, FVector::ZeroVector);
	const uint32 Enemy = Match.Place(Peasant, 2, Spot);
	if (!TestTrue(TEXT("a follower and an enemy born"), Follower != 0 && Enemy != 0))
	{
		return false;
	}
	Match.Vision->Update();
	TestTrue(TEXT("the fog shows the enemy to the follower's camp (the cell is lit)"), Match.Vision->IsUnitShown(0, 2, Spot));
	UHOLStealthNetTestFilter* Filter = NewObject<UHOLStealthNetTestFilter>(GetTransientPackage());
	Match.Vision->SetStealthFilter(Filter);
	TArray<int32> Ids;
	TArray<FVector> Places;
	Filter->bVisible = true;
	TestTrue(TEXT("the follower is known"), UHOLUnitScriptLibrary::GetEnemiesNear(Match.World, static_cast<int32>(Follower), 10000.f, Ids, Places));
	TestTrue(TEXT("no camouflage: the enemy is listed"), Ids.Contains(static_cast<int32>(Enemy)));
	Filter->bVisible = false;
	TestTrue(TEXT("the follower is still known"), UHOLUnitScriptLibrary::GetEnemiesNear(Match.World, static_cast<int32>(Follower), 10000.f, Ids, Places));
	TestFalse(TEXT("hidden by a stealth zone: the enemy is NOT listed (the escort does not aim at it)"), Ids.Contains(static_cast<int32>(Enemy)));
	return true;
}

#endif
