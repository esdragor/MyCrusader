// Copyright Epic Games, Inc. All Rights Reserved.

#include "AI/HOLAIGarrisonOrders.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "Match/HOLGameState.h"
#include "Match/HOLPlayerState.h"
#include "Match/HOLSpecializationReadLibrary.h"
#include "Match/HOLSpecializationSubsystem.h"
#include "Simulation/HOLHeroSubsystem.h"
#include "Simulation/HOLHeroXPRules.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Tests/HOLTestWorldLibrary.h"
#include "AI/HOLAISummary.h"
#include "Buildings/HOLBuilding.h"
#include "Misc/AutomationTest.h"
#include "Player/HOLCommandGrid.h"
#include "Player/HOLCommandGridReadLibrary.h"
#include "Simulation/HOLUnitScriptLibrary.h"
#include "Simulation/HOLUnitTypes.h"
#include "Simulation/HOLUnitView.h"

#if WITH_DEV_AUTOMATION_TESTS

// ELROND-1123e: the grouped C++ bindings (D839). One test per binding that reads a value: the AI summary's garrison kind (S4-b), the grid's LightSeal
// (the two enums keep the same order), the unit owner and type of a UnitId unknown to the machine, the AI garrison order refused without a world.
namespace UE::HeroesOfLiberty::Tests::BindingsLot
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;

	FHOLUnitView MakeUnit(const uint32 Id, const FName Type, const bool bSiege, const bool bRanged, const bool bHero)
	{
		FHOLUnitView Unit;
		Unit.UnitId = Id;
		Unit.OwnerPlayer = 0;
		Unit.TypeName = Type;
		Unit.bSiege = bSiege;
		Unit.bRanged = bRanged;
		Unit.bHero = bHero;
		Unit.Activity = EHOLUnitActivity::Idle;
		return Unit;
	}

	/** A unit of Type born for slot 0 in the world through the real unit table, its identifier (0 if none). */
	uint32 Place(UHOLUnitSubsystem* Units, const FName Type, const FVector& Location)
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
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBindingsAIGarrisonKindTest, "HeroesOfLiberty.AI.Summary.GarrisonKind", UE::HeroesOfLiberty::Tests::BindingsLot::Flags)
bool FHOLBindingsAIGarrisonKindTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::BindingsLot;
	const TArray<FHOLUnitView> Units = {
		MakeUnit(1, FName(TEXT("Spearman")), false, false, false), MakeUnit(2, FName(TEXT("Archer")), false, true, false) };
	const FHOLAISummary Slot0 = HOLAISummary::Make(0, Units, {}, {}, {});
	TMap<int32, int32> KindById;
	for (const FHOLAIUnit& Unit : Slot0.Army)
	{
		KindById.Add(Unit.Id, Unit.GarrisonKind);
	}
	// HOLGarrison::EKind: 0 melee, 1 ranged. A unit left out of the Army reads as INDEX_NONE and fails.
	TestEqual(TEXT("Spearman: melee infantry"), KindById.FindRef(1), 0);
	TestEqual(TEXT("Archer: ranged infantry"), KindById.FindRef(2), 1);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBindingsLightSealTest, "HeroesOfLiberty.Player.CommandGrid.LightSealEnum", UE::HeroesOfLiberty::Tests::BindingsLot::Flags)
bool FHOLBindingsLightSealTest::RunTest(const FString& Parameters)
{
	TestEqual(TEXT("LightSeal has the same number in the rule's enum and the script's UENUM"), static_cast<uint8>(EHOLGridCommandKind::LightSeal), static_cast<uint8>(EHOLGridCommand::LightSeal));
	TestEqual(TEXT("LightSeal follows UngarrisonAll"), static_cast<int32>(EHOLGridCommand::LightSeal), static_cast<int32>(EHOLGridCommand::UngarrisonAll) + 1);
	TestEqual(TEXT("NecroticCurse has the same number in the rule's enum and the script's UENUM"), static_cast<uint8>(EHOLGridCommandKind::NecroticCurse), static_cast<uint8>(EHOLGridCommand::NecroticCurse));
	TestEqual(TEXT("NecroticCurse follows KnightChallenge"), static_cast<int32>(EHOLGridCommand::NecroticCurse), static_cast<int32>(EHOLGridCommand::KnightChallenge) + 1);
	TestEqual(TEXT("CrusadeCall has the same number in the rule's enum and the script's UENUM"), static_cast<uint8>(EHOLGridCommandKind::CrusadeCall), static_cast<uint8>(EHOLGridCommand::CrusadeCall));
	TestEqual(TEXT("CrusadeCall follows NecroticCurse"), static_cast<int32>(EHOLGridCommand::CrusadeCall), static_cast<int32>(EHOLGridCommand::NecroticCurse) + 1);
	TestEqual(TEXT("RaiseCorpse has the same number in the rule's enum and the script's UENUM"), static_cast<uint8>(EHOLGridCommandKind::RaiseCorpse), static_cast<uint8>(EHOLGridCommand::RaiseCorpse));
	TestEqual(TEXT("RaiseCorpse follows CrusadeCall (GALADRIEL-2230, D1029)"), static_cast<int32>(EHOLGridCommand::RaiseCorpse), static_cast<int32>(EHOLGridCommand::CrusadeCall) + 1);
	TestEqual(TEXT("Patrol has the same number in the rule's enum and the script's UENUM"), static_cast<uint8>(EHOLGridCommandKind::Patrol), static_cast<uint8>(EHOLGridCommand::Patrol));
	TestEqual(TEXT("Patrol follows RaiseCorpse (GLORFINDEL-1044, case F)"), static_cast<int32>(EHOLGridCommand::Patrol), static_cast<int32>(EHOLGridCommand::RaiseCorpse) + 1);
	TestEqual(TEXT("AlarmBell has the same number in the rule's enum and the script's UENUM (GLORFINDEL-1320, D883)"), static_cast<uint8>(EHOLGridCommandKind::AlarmBell), static_cast<uint8>(EHOLGridCommand::AlarmBell));
	TestEqual(TEXT("AlarmBell follows Patrol"), static_cast<int32>(EHOLGridCommand::AlarmBell), static_cast<int32>(EHOLGridCommand::Patrol) + 1);
	TestEqual(TEXT("GreatHarvest has the same number in the rule's enum and the script's UENUM (CELEBORN-0935, D1089)"), static_cast<uint8>(EHOLGridCommandKind::GreatHarvest), static_cast<uint8>(EHOLGridCommand::GreatHarvest));
	TestEqual(TEXT("GreatHarvest follows AlarmBell"), static_cast<int32>(EHOLGridCommand::GreatHarvest), static_cast<int32>(EHOLGridCommand::AlarmBell) + 1);
	FHOLGridContext Context;
	TestFalse(TEXT("bMonkUnit false by default"), Context.bMonkUnit);
	FHOLGridContextView View;
	TestFalse(TEXT("the view's bMonkUnit false by default"), View.bMonkUnit);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBindingsUnitOwnerTypeTest, "HeroesOfLiberty.Simulation.UnitScriptLibrary.OwnerType", UE::HeroesOfLiberty::Tests::BindingsLot::Flags)
bool FHOLBindingsUnitOwnerTypeTest::RunTest(const FString& Parameters)
{
	int32 Owner = 5;
	TestFalse(TEXT("no world: the owner is not found"), UHOLUnitScriptLibrary::GetUnitOwner(nullptr, 7, Owner));
	TestEqual(TEXT("no world: the owner slot is INDEX_NONE"), Owner, static_cast<int32>(INDEX_NONE));
	TestEqual(TEXT("no world: the type is none"), UHOLUnitScriptLibrary::GetUnitType(nullptr, 7), FName());
	TestFalse(TEXT("no world: the AI garrison order is refused"), UHOLAIGarrisonOrderLibrary::IssueAIGarrisonOrder(nullptr, 0, TArray<int32>{ 7 }, nullptr));
	TestFalse(TEXT("no world: the AI ungarrison order is refused"), UHOLAIGarrisonOrderLibrary::IssueAIUngarrisonOrder(nullptr, 0, nullptr));
	return true;
}

// ELROND-1123g B2: the player controller reads each selected unit through HOLCommandGrid::NoteSelectedUnitType; a real Luminous Monk (D1045: the common Monk no longer casts the Seal), Damned Warrior and
// Spearman born in a world (the real unit table, HOLUnitView::Find) must set bMonkUnit / bRageUnit as the Sceau de lumiere and rage cells need.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBindingsSelectionKindsTest, "HeroesOfLiberty.Player.CommandGrid.SelectionKinds", UE::HeroesOfLiberty::Tests::BindingsLot::Flags)
bool FHOLBindingsSelectionKindsTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::BindingsLot;
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& WorldContext = GEngine->CreateNewWorldContext(EWorldType::Game);
	WorldContext.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	World->SetGameState(World->SpawnActor<AHOLGameState>());
	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	if (TestNotNull(TEXT("units"), Units))
	{
		const uint32 Monk = Place(Units, FName(TEXT("LuminousMonk")), FVector::ZeroVector);
		const uint32 Warrior = Place(Units, FName(TEXT("DamnedWarrior")), FVector(300., 0., 0.));
		const uint32 Spearman = Place(Units, FName(TEXT("Spearman")), FVector(600., 0., 0.));
		if (TestTrue(TEXT("a Monk, a Damned Warrior and a Spearman born"), Monk != 0 && Warrior != 0 && Spearman != 0))
		{
			const auto Read = [World](const uint32 Id)
			{
				FHOLGridContext Context;
				FHOLUnitView View;
				if (HOLUnitView::Find(*World, Id, View))
				{
					HOLCommandGrid::NoteSelectedUnitType(Context, View.TypeName);
				}
				return Context;
			};
			const FHOLGridContext MonkOnly = Read(Monk);
			TestTrue(TEXT("a selected Monk: bMonkUnit"), MonkOnly.bMonkUnit);
			TestFalse(TEXT("a selected Monk: not bRageUnit"), MonkOnly.bRageUnit);
			const FHOLGridContext WarriorOnly = Read(Warrior);
			TestTrue(TEXT("a selected Damned Warrior: bRageUnit"), WarriorOnly.bRageUnit);
			TestFalse(TEXT("a selected Damned Warrior: not bMonkUnit"), WarriorOnly.bMonkUnit);
			const FHOLGridContext SpearmanOnly = Read(Spearman);
			TestFalse(TEXT("a selected Spearman: not bMonkUnit"), SpearmanOnly.bMonkUnit);
			TestFalse(TEXT("a selected Spearman: not bRageUnit"), SpearmanOnly.bRageUnit);
			// A mixed selection accumulates (|=), as the controller's loop does.
			FHOLGridContext Mixed;
			for (const uint32 Id : { Spearman, Monk, Warrior })
			{
				FHOLUnitView View;
				if (HOLUnitView::Find(*World, Id, View))
				{
					HOLCommandGrid::NoteSelectedUnitType(Mixed, View.TypeName);
				}
			}
			TestTrue(TEXT("a mixed selection holding a Monk: bMonkUnit"), Mixed.bMonkUnit);
			TestTrue(TEXT("a mixed selection holding a Damned Warrior: bRageUnit"), Mixed.bRageUnit);
		}
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

// ELROND-1123g G1 / G3: the AI summary reports the cavalry (kind 2), the siege (3) and the hero (4); a LightCavalry born in a world carries bCavalry from its type row.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBindingsGarrisonKindCavalryTest, "HeroesOfLiberty.AI.Summary.GarrisonKindCavalry", UE::HeroesOfLiberty::Tests::BindingsLot::Flags)
bool FHOLBindingsGarrisonKindCavalryTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::BindingsLot;
	FHOLUnitView Horse = MakeUnit(1, FName(TEXT("LightCavalry")), false, false, false);
	Horse.bCavalry = true;
	const TArray<FHOLUnitView> Units = {
		Horse, MakeUnit(2, FName(TEXT("Ram")), true, false, false), MakeUnit(3, FName(TEXT("Hero")), false, false, true) };
	const FHOLAISummary Slot0 = HOLAISummary::Make(0, Units, {}, {}, {});
	TMap<int32, int32> KindById;
	for (const FHOLAIUnit& Unit : Slot0.Army)
	{
		KindById.Add(Unit.Id, Unit.GarrisonKind);
	}
	// HOLGarrison::EKind: 2 cavalry, 3 siege. The hero is left out of the army (IA2.1), so he is not checked here.
	TestEqual(TEXT("a cavalryman: kind 2"), KindById.FindRef(1), 2);
	TestEqual(TEXT("a siege unit: kind 3"), KindById.FindRef(2), 3);

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& WorldContext = GEngine->CreateNewWorldContext(EWorldType::Game);
	WorldContext.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	World->SetGameState(World->SpawnActor<AHOLGameState>());
	UHOLUnitSubsystem* Subsystem = World->GetSubsystem<UHOLUnitSubsystem>();
	if (TestNotNull(TEXT("units"), Subsystem))
	{
		const uint32 Cavalry = Place(Subsystem, FName(TEXT("LightCavalry")), FVector::ZeroVector);
		const uint32 Spearman = Place(Subsystem, FName(TEXT("Spearman")), FVector(300., 0., 0.));
		FHOLUnitView CavalryView;
		FHOLUnitView SpearmanView;
		if (TestTrue(TEXT("both born and found"), Cavalry != 0 && Spearman != 0 && HOLUnitView::Find(*World, Cavalry, CavalryView) && HOLUnitView::Find(*World, Spearman, SpearmanView)))
		{
			TestTrue(TEXT("a LightCavalry reads bCavalry from its type"), CavalryView.bCavalry);
			TestFalse(TEXT("a Spearman does not"), SpearmanView.bCavalry);
		}
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

// ELROND-1123g S4-b: the AI summary gives each building the seconds since its last hit (what the script's garrison rule reads): a hit House reads >= 0, an untouched one < 0.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBindingsSecondsSinceHitTest, "HeroesOfLiberty.AI.Summary.SecondsSinceHit", UE::HeroesOfLiberty::Tests::BindingsLot::Flags)
bool FHOLBindingsSecondsSinceHitTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& WorldContext = GEngine->CreateNewWorldContext(EWorldType::Game);
	WorldContext.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	World->SetGameState(World->SpawnActor<AHOLGameState>());
	AHOLBuilding* Hit = World->SpawnActor<AHOLBuilding>(FVector(3000.0, 0.0, 0.0), FRotator::ZeroRotator);
	AHOLBuilding* Spared = World->SpawnActor<AHOLBuilding>(FVector(-3000.0, 0.0, 0.0), FRotator::ZeroRotator);
	if (TestNotNull(TEXT("two buildings"), Hit) && TestNotNull(TEXT("two buildings"), Spared))
	{
		Hit->Setup(HOLBuildingTypeNames::House, 0, 0);
		Spared->Setup(HOLBuildingTypeNames::House, 0, 0);
		Hit->TakeDamagePoints(1);
		TArray<FHOLAIBuilding> Buildings;
		HOLAISummary::GatherBuildings(*World, Buildings);
		float HitSeconds = -99.f;
		float SparedSeconds = -99.f;
		for (const FHOLAIBuilding& Building : Buildings)
		{
			if (Building.Actor == Hit)
			{
				HitSeconds = Building.SecondsSinceHit;
			}
			else if (Building.Actor == Spared)
			{
				SparedSeconds = Building.SecondsSinceHit;
			}
		}
		TestTrue(TEXT("the building that took a hit reads >= 0 s since the hit"), HitSeconds >= 0.f && HitSeconds < 5.f);
		TestTrue(TEXT("the building never hit reads a negative value"), SparedSeconds < 0.f && SparedSeconds > -50.f);
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}
// CELEBORN-2350 S4-b: the AI summary gives each building the seconds since its FIRST hit (what the garrison rule's reaction delay measures): a House hit at t=10 and again at t=25
// reads SecondsSinceFirstHit = 15 while SecondsSinceHit (the last hit) reads 0; an untouched one reads a negative value.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBindingsSecondsSinceFirstHitTest, "HeroesOfLiberty.AI.Summary.SecondsSinceFirstHit", UE::HeroesOfLiberty::Tests::BindingsLot::Flags)
bool FHOLBindingsSecondsSinceFirstHitTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& WorldContext = GEngine->CreateNewWorldContext(EWorldType::Game);
	WorldContext.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	World->SetGameState(World->SpawnActor<AHOLGameState>());
	AHOLBuilding* Hit = World->SpawnActor<AHOLBuilding>(FVector(3000.0, 0.0, 0.0), FRotator::ZeroRotator);
	AHOLBuilding* Spared = World->SpawnActor<AHOLBuilding>(FVector(-3000.0, 0.0, 0.0), FRotator::ZeroRotator);
	if (TestNotNull(TEXT("two buildings"), Hit) && TestNotNull(TEXT("two buildings"), Spared))
	{
		Hit->Setup(HOLBuildingTypeNames::House, 0, 0);
		Spared->Setup(HOLBuildingTypeNames::House, 0, 0);
		World->TimeSeconds = 10.0;
		Hit->TakeDamagePoints(1);
		World->TimeSeconds = 25.0;
		Hit->TakeDamagePoints(1);
		TArray<FHOLAIBuilding> Buildings;
		HOLAISummary::GatherBuildings(*World, Buildings);
		float FirstSeconds = -99.f;
		float LastSeconds = -99.f;
		float SparedFirstSeconds = -99.f;
		for (const FHOLAIBuilding& Building : Buildings)
		{
			if (Building.Actor == Hit)
			{
				FirstSeconds = Building.SecondsSinceFirstHit;
				LastSeconds = Building.SecondsSinceHit;
			}
			else if (Building.Actor == Spared)
			{
				SparedFirstSeconds = Building.SecondsSinceFirstHit;
			}
		}
		TestTrue(TEXT("the first hit was 15 s ago (not the last one, 0 s ago)"), FirstSeconds > 14.5f && FirstSeconds < 15.5f);
		TestTrue(TEXT("the last hit stays 0 s ago"), LastSeconds >= 0.f && LastSeconds < 0.5f);
		TestTrue(TEXT("the building never hit reads a negative first-hit value"), SparedFirstSeconds < 0.f && SparedFirstSeconds > -50.f);
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}
// FARAMIR-1300 (prio:253): the AI summary gives each building its damage and its maximum health (what HOLAIRepair::Plan reads): a House hit for points reads
// DamageTaken = what AHOLBuilding::GetDamageTaken says, and MaxHealth = AHOLBuilding::GetMaxHealth; an untouched one reads DamageTaken 0 and the same maximum.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBindingsBuildingHealthTest, "HeroesOfLiberty.AI.Summary.BuildingHealth", UE::HeroesOfLiberty::Tests::BindingsLot::Flags)
bool FHOLBindingsBuildingHealthTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& WorldContext = GEngine->CreateNewWorldContext(EWorldType::Game);
	WorldContext.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	World->SetGameState(World->SpawnActor<AHOLGameState>());
	AHOLBuilding* Hurt = World->SpawnActor<AHOLBuilding>(FVector(3000.0, 0.0, 0.0), FRotator::ZeroRotator);
	AHOLBuilding* Spared = World->SpawnActor<AHOLBuilding>(FVector(-3000.0, 0.0, 0.0), FRotator::ZeroRotator);
	if (TestNotNull(TEXT("two buildings"), Hurt) && TestNotNull(TEXT("two buildings"), Spared))
	{
		Hurt->Setup(HOLBuildingTypeNames::House, 0, 0);
		Spared->Setup(HOLBuildingTypeNames::House, 0, 0);
		Hurt->TakeDamagePoints(5);
		const int32 ExpectedDamage = Hurt->GetDamageTaken();
		const int32 ExpectedMax = Hurt->GetMaxHealth();
		TestTrue(TEXT("the House took damage and has a maximum"), ExpectedDamage > 0 && ExpectedMax > ExpectedDamage);
		TArray<FHOLAIBuilding> Buildings;
		HOLAISummary::GatherBuildings(*World, Buildings);
		int32 HurtDamage = -1;
		int32 HurtMax = -1;
		int32 SparedDamage = -1;
		int32 SparedMax = -1;
		for (const FHOLAIBuilding& Building : Buildings)
		{
			if (Building.Actor == Hurt)
			{
				HurtDamage = Building.DamageTaken;
				HurtMax = Building.MaxHealth;
			}
			else if (Building.Actor == Spared)
			{
				SparedDamage = Building.DamageTaken;
				SparedMax = Building.MaxHealth;
			}
		}
		TestEqual(TEXT("the hurt building carries its damage"), HurtDamage, ExpectedDamage);
		TestEqual(TEXT("the hurt building carries its maximum health"), HurtMax, ExpectedMax);
		TestEqual(TEXT("the untouched building carries no damage"), SparedDamage, 0);
		TestEqual(TEXT("the untouched building carries its maximum health"), SparedMax, ExpectedMax);
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}
// ELROND-1123pf (lot of bindings 2, D839). (A) The SP3 button reads "Forum complete" through the server's own calculation (a standard seat true, a Nomad
// seat false until its first Forum is complete, no world false). Model: HeroesOfLiberty.Specialization.NomadForum.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBindingsForumCompleteForSlotTest, "HeroesOfLiberty.Specialization.ForumCompleteForSlot", UE::HeroesOfLiberty::Tests::BindingsLot::Flags)
bool FHOLBindingsForumCompleteForSlotTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	AHOLGameState* GameState = World->SpawnActor<AHOLGameState>();
	World->SetGameState(GameState);

	UHOLSpecializationSubsystem* Board = UHOLSpecializationSubsystem::Find(World);
	if (TestNotNull(TEXT("the script board of specializations"), Board))
	{
		Board->SetNomadNow(1, true);
		TestTrue(TEXT("a standard seat has its Forum"), UHOLSpecializationReadLibrary::IsForumCompleteForSlot(World, 0));
		TestFalse(TEXT("a Nomad seat without a Forum has none"), UHOLSpecializationReadLibrary::IsForumCompleteForSlot(World, 1));
		Board->NoteForumCompleteNow(1);
		TestTrue(TEXT("its first Forum complete: it has one"), UHOLSpecializationReadLibrary::IsForumCompleteForSlot(World, 1));
		TestFalse(TEXT("a negative slot has none"), UHOLSpecializationReadLibrary::IsForumCompleteForSlot(World, -1));
	}
	TestFalse(TEXT("no world, no Forum"), UHOLSpecializationReadLibrary::IsForumCompleteForSlot(nullptr, 0));
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

// (B) HOLTestWorld::SpawnTestHero makes the slot's hero BORN ALIVE: the unit table knows it as the slot's hero, and the real PlantBanner of the hero
// subsystem (the one PlantHeroBanner calls) works on it: refused at level 1, accepted at level 4 inside 16 m, refused beyond.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBindingsSpawnTestHeroTest, "HeroesOfLiberty.TestWorld.SpawnTestHero", UE::HeroesOfLiberty::Tests::BindingsLot::Flags)
bool FHOLBindingsSpawnTestHeroTest::RunTest(const FString& Parameters)
{
	UHOLTestWorldHandle* Handle = UHOLTestWorldLibrary::CreateTestWorld();
	if (TestNotNull(TEXT("the test world"), Handle))
	{
		UWorld* World = Handle->GetTestWorld();
		UHOLUnitSubsystem* Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
		UHOLHeroSubsystem* Heroes = World ? World->GetSubsystem<UHOLHeroSubsystem>() : nullptr;
		const int32 HeroUnit = UHOLTestWorldLibrary::SpawnTestHero(Handle, 0, FVector(0.0, 0.0, 0.0));
		TestTrue(TEXT("a hero unit was born"), HeroUnit > 0);
		if (TestNotNull(TEXT("the unit table"), Units) && TestNotNull(TEXT("the hero subsystem"), Heroes))
		{
			TestEqual(TEXT("it is the slot's hero"), static_cast<int32>(Units->FindHeroUnit(0)), HeroUnit);
			TestFalse(TEXT("no banner at level 1"), Heroes->PlantBanner(0, FVector(1600.0, 0.0, 0.0)));
			Heroes->SetXP(0, HOLHeroXP::GetLevelXP(4));
			// The level reaches the hero's sheet (what CanCast reads) at a step's end, as the RunStep after SetXP of HOLHeroAbilityMatchTests.cpp.
			UHOLTestWorldLibrary::AdvanceStepsWithEnd(Handle, 1);
			TestFalse(TEXT("no banner 16.5 m away"), Heroes->PlantBanner(0, FVector(1650.0, 0.0, 0.0)));
			TestTrue(TEXT("a banner 16 m away"), Heroes->PlantBanner(0, FVector(1600.0, 0.0, 0.0)));
		}
		TestEqual(TEXT("an unknown slot gets no hero"), UHOLTestWorldLibrary::SpawnTestHero(Handle, -1, FVector::ZeroVector), 0);
		UHOLTestWorldLibrary::DestroyTestWorld(Handle);
	}
	return true;
}

// (C) HOLTestWorld::SetPlayerSpecialization (AHOLPlayerState::SetSpecialization, for the tests only) puts the view on the player: what GetSpecialization
// (a UFUNCTION, the SP3 ReadView's source) then reads back.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBindingsSetPlayerSpecializationTest, "HeroesOfLiberty.TestWorld.SetPlayerSpecialization", UE::HeroesOfLiberty::Tests::BindingsLot::Flags)
bool FHOLBindingsSetPlayerSpecializationTest::RunTest(const FString& Parameters)
{
	UHOLTestWorldHandle* Handle = UHOLTestWorldLibrary::CreateTestWorld();
	if (TestNotNull(TEXT("the test world"), Handle))
	{
		AHOLPlayerState* Player = UHOLTestWorldLibrary::SpawnPlayerState(Handle, 0, 0, TEXT("Spec"));
		if (TestNotNull(TEXT("a player state"), Player))
		{
			TestEqual(TEXT("nothing runs at first"), Player->GetSpecialization().PendingTier, 0);
			FHOLSpecializationView View;
			View.PendingTier = 1;
			View.PendingOption = 1;
			View.RemainingMs = 5000;
			TestTrue(TEXT("the view changed: the server's answer is true"), UHOLTestWorldLibrary::SetPlayerSpecialization(Player, View));
			TestEqual(TEXT("the pending tier reads back"), Player->GetSpecialization().PendingTier, 1);
			TestEqual(TEXT("the pending option reads back"), Player->GetSpecialization().PendingOption, 1);
			TestEqual(TEXT("the remaining time reads back"), Player->GetSpecialization().RemainingMs, 5000);
		}
		TestFalse(TEXT("no player, nothing set"), UHOLTestWorldLibrary::SetPlayerSpecialization(nullptr, FHOLSpecializationView()));
		UHOLTestWorldLibrary::DestroyTestWorld(Handle);
	}
	return true;
}
// GLORFINDEL-1040 (Auto_Journey_File l.175, follow cost): every follower's step reads GetEnemiesNear, which gathered every unit of the world once PER CALL. The followers of one
// step (same frame) must share ONE gather, and the shared read must still see what changed in the frame (a unit born between two calls) and give each follower its own enemies.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLEnemiesNearSharedGatherTest, "HeroesOfLiberty.Simulation.UnitScriptLibrary.EnemiesNearSharedGather", UE::HeroesOfLiberty::Tests::BindingsLot::Flags)
bool FHOLEnemiesNearSharedGatherTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& WorldContext = GEngine->CreateNewWorldContext(EWorldType::Game);
	WorldContext.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	if (TestNotNull(TEXT("units"), Units))
	{
		// Born through the real unit table; no game state: every unit of another owner is an enemy.
		const auto PlaceFor = [Units](const int32 Owner, const FVector& Location)
		{
			TArray<uint32> Before;
			Units->GetAllUnitIds(Before);
			FHOLUnitSpawnRequest Request;
			Request.TypeName = FName(TEXT("Spearman"));
			Request.Count = 1;
			Request.OwnerPlayer = Owner;
			Request.Center = Location;
			Units->RequestUnits(Request);
			Units->ServeBirthRequests();
			TArray<uint32> After;
			Units->GetAllUnitIds(After);
			After.RemoveAll([&Before](const uint32 Id) { return Before.Contains(Id); });
			return After.Num() == 1 ? After[0] : 0u;
		};
		const uint32 FollowerA = PlaceFor(0, FVector::ZeroVector);
		const uint32 FollowerB = PlaceFor(0, FVector(300., 0., 0.));
		const uint32 FollowerC = PlaceFor(0, FVector(600., 0., 0.));
		const uint32 EnemyOne = PlaceFor(1, FVector(400., 0., 0.));
		if (TestTrue(TEXT("three followers and an enemy born"), FollowerA && FollowerB && FollowerC && EnemyOne))
		{
			const int32 Before = UHOLUnitScriptLibrary::GetEnemyGatherCount();
			for (const uint32 Follower : { FollowerA, FollowerB, FollowerC })
			{
				TArray<int32> Ids;
				TArray<FVector> Places;
				TestTrue(TEXT("a follower is known"), UHOLUnitScriptLibrary::GetEnemiesNear(World, static_cast<int32>(Follower), 1000.f, Ids, Places));
				TestEqual(TEXT("each follower sees the one enemy"), Ids.Num(), 1);
				TestTrue(TEXT("and it is the enemy born"), Ids.Num() == 1 && Ids[0] == static_cast<int32>(EnemyOne));
			}
			TestEqual(TEXT("three followers in one frame share ONE gather of the world"), UHOLUnitScriptLibrary::GetEnemyGatherCount() - Before, 1);
			// A unit born in the same frame is seen by the next call: the shared read is not a stale one.
			const uint32 EnemyTwo = PlaceFor(1, FVector(500., 0., 0.));
			TArray<int32> Ids;
			TArray<FVector> Places;
			UHOLUnitScriptLibrary::GetEnemiesNear(World, static_cast<int32>(FollowerA), 1000.f, Ids, Places);
			TestTrue(TEXT("an enemy born after the first read is seen in the same frame"), EnemyTwo != 0 && Ids.Num() == 2 && Ids.Contains(static_cast<int32>(EnemyTwo)));
		}
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

// GLORFINDEL-1308 (Auto_Journey_File l.171, follow cost): every follower's step reads GetAttackRange, which did a LoadSynchronous + FindRow of the unit type table PER CALL. The followers
// of one type must share ONE table lookup (the range cached per type), and each must still read the range of its own type (the value comes from the table, read here by another path).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLAttackRangeCachedTest, "HeroesOfLiberty.Simulation.UnitScriptLibrary.AttackRangeCached", UE::HeroesOfLiberty::Tests::BindingsLot::Flags)
bool FHOLAttackRangeCachedTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& WorldContext = GEngine->CreateNewWorldContext(EWorldType::Game);
	WorldContext.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	if (TestNotNull(TEXT("units"), Units))
	{
		const auto PlaceOf = [Units](const FName Type, const FVector& Location)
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
			return After.Num() == 1 ? After[0] : 0u;
		};
		const uint32 SpearA = PlaceOf(FName(TEXT("Spearman")), FVector::ZeroVector);
		const uint32 SpearB = PlaceOf(FName(TEXT("Spearman")), FVector(300., 0., 0.));
		const uint32 SpearC = PlaceOf(FName(TEXT("Spearman")), FVector(600., 0., 0.));
		const uint32 Other = PlaceOf(FName(TEXT("Monk")), FVector(900., 0., 0.));
		const FHOLUnitTypeRow* SpearRow = Units->FindTypeRow(FName(TEXT("Spearman")));
		const FHOLUnitTypeRow* OtherRow = Units->FindTypeRow(FName(TEXT("Monk")));
		if (TestTrue(TEXT("units born and their rows found"), SpearA && SpearB && SpearC && Other && SpearRow && OtherRow))
		{
			const int32 Before = UHOLUnitScriptLibrary::GetAttackRangeLookupCount();
			for (const uint32 Spear : { SpearA, SpearB, SpearC })
			{
				TestEqual(TEXT("each spearman reads the range of its type in the table"), UHOLUnitScriptLibrary::GetAttackRange(World, static_cast<int32>(Spear)), SpearRow->AttackRange);
			}
			// The cache lives for the process: an earlier test may already have warmed a type, so "at most one" lookup per type (the uncached read made three).
			TestTrue(TEXT("three followers of one type share at most ONE table lookup"), UHOLUnitScriptLibrary::GetAttackRangeLookupCount() - Before <= 1);
			// Another type is not served the first type's range: the cache is per type.
			for (int32 Read = 0; Read < 2; ++Read)
			{
				TestEqual(TEXT("the monk reads the range of the monk"), UHOLUnitScriptLibrary::GetAttackRange(World, static_cast<int32>(Other)), OtherRow->AttackRange);
			}
			TestTrue(TEXT("the second type adds at most one lookup for its two reads"), UHOLUnitScriptLibrary::GetAttackRangeLookupCount() - Before <= 2);
		}
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

// CELEBORN-1600 (necromancer life drain, D838: the Mass simulation is tested in C++): the binding HOLUnitScriptLibrary::DrainUnitHealth takes health points from a REAL Mass unit and
// gives them to another, and GetUnitHealth reads them back. Every expected value is computed from the health the bindings themselves read before the call (never typed in).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLScriptUnitDrainHealthTest, "HeroesOfLiberty.Script.UnitDrainHealth", UE::HeroesOfLiberty::Tests::BindingsLot::Flags)
bool FHOLScriptUnitDrainHealthTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& WorldContext = GEngine->CreateNewWorldContext(EWorldType::Game);
	WorldContext.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	if (TestNotNull(TEXT("units"), Units))
	{
		const uint32 Drainer = UE::HeroesOfLiberty::Tests::BindingsLot::Place(Units, FName(TEXT("Spearman")), FVector::ZeroVector);
		const uint32 Victim = UE::HeroesOfLiberty::Tests::BindingsLot::Place(Units, FName(TEXT("Spearman")), FVector(300., 0., 0.));
		if (TestTrue(TEXT("a drainer and a victim born through the real unit table"), Drainer && Victim && Drainer != Victim))
		{
			const int32 DrainerId = static_cast<int32>(Drainer);
			const int32 VictimId = static_cast<int32>(Victim);
			float DrainerHealth = 0.f, DrainerMax = 0.f, VictimHealth = 0.f, VictimMax = 0.f;
			const auto Read = [&]()
			{
				const bool bDrainer = UHOLUnitScriptLibrary::GetUnitHealth(World, DrainerId, DrainerHealth, DrainerMax);
				const bool bVictim = UHOLUnitScriptLibrary::GetUnitHealth(World, VictimId, VictimHealth, VictimMax);
				return bDrainer && bVictim;
			};
			if (TestTrue(TEXT("both units are read"), Read()) && TestTrue(TEXT("a real unit has health and a maximum"), DrainerHealth > 0.f && DrainerMax >= DrainerHealth && VictimHealth > 0.f && VictimMax >= VictimHealth))
			{
				// 1. The drainer is wounded first (the victim drains it), so that the heal has room: the victim loses nothing it did not take, and gains up to its maximum.
				const float Wound = DrainerHealth * 0.4f;
				const float VictimBefore = VictimHealth;
				TestTrue(TEXT("the wounding takes exactly what was asked from the drainer"), FMath::IsNearlyEqual(UHOLUnitScriptLibrary::DrainUnitHealth(World, VictimId, DrainerId, Wound), Wound, 0.01f));
				const float DrainerWounded = DrainerHealth - Wound;
				Read();
				TestTrue(TEXT("the drainer now has the health it had minus the wound"), FMath::IsNearlyEqual(DrainerHealth, DrainerWounded, 0.01f));
				TestTrue(TEXT("the one who drained it gains the points but never goes above its maximum"), FMath::IsNearlyEqual(VictimHealth, FMath::Min(VictimMax, VictimBefore + Wound), 0.01f));

				// 2. A drain from the victim: the victim loses the amount, the drainer receives the same sum.
				const float Amount = VictimMax * 0.25f;
				const float VictimPre = VictimHealth;
				const float DrainerPre = DrainerHealth;
				const float Taken = UHOLUnitScriptLibrary::DrainUnitHealth(World, DrainerId, VictimId, Amount);
				TestTrue(TEXT("the amount asked is returned"), FMath::IsNearlyEqual(Taken, Amount, 0.01f));
				Read();
				TestTrue(TEXT("the victim's health falls by what was taken"), FMath::IsNearlyEqual(VictimHealth, VictimPre - Taken, 0.01f));
				TestTrue(TEXT("the drainer's health rises by what was taken"), FMath::IsNearlyEqual(DrainerHealth, FMath::Min(DrainerMax, DrainerPre + Taken), 0.01f) && DrainerHealth > DrainerPre);

				// 3. Refusals: nothing moves for a zero or negative amount, a drain from oneself, an unknown unit, no world.
				const float VictimKept = VictimHealth;
				const float DrainerKept = DrainerHealth;
				TestEqual(TEXT("a zero amount takes nothing"), UHOLUnitScriptLibrary::DrainUnitHealth(World, DrainerId, VictimId, 0.f), 0.f);
				TestEqual(TEXT("a negative amount takes nothing"), UHOLUnitScriptLibrary::DrainUnitHealth(World, DrainerId, VictimId, -5.f), 0.f);
				TestEqual(TEXT("draining oneself takes nothing"), UHOLUnitScriptLibrary::DrainUnitHealth(World, DrainerId, DrainerId, 5.f), 0.f);
				TestEqual(TEXT("an unknown victim takes nothing"), UHOLUnitScriptLibrary::DrainUnitHealth(World, DrainerId, 987654, 5.f), 0.f);
				TestEqual(TEXT("an unknown drainer takes nothing"), UHOLUnitScriptLibrary::DrainUnitHealth(World, 987654, VictimId, 5.f), 0.f);
				TestEqual(TEXT("no world takes nothing"), UHOLUnitScriptLibrary::DrainUnitHealth(nullptr, DrainerId, VictimId, 5.f), 0.f);
				Read();
				TestTrue(TEXT("none of the refusals moved a health point"), FMath::IsNearlyEqual(VictimHealth, VictimKept, 0.01f) && FMath::IsNearlyEqual(DrainerHealth, DrainerKept, 0.01f));

				// 4. More than the victim has: it gives all it has (never below 0), the drainer is healed by that sum only and capped at its maximum; a dead victim gives nothing more.
				const float VictimLeft = VictimHealth;
				const float DrainerBefore = DrainerHealth;
				const float All = UHOLUnitScriptLibrary::DrainUnitHealth(World, DrainerId, VictimId, VictimMax * 10.f);
				TestTrue(TEXT("the victim gives exactly what it had left, not the amount asked"), FMath::IsNearlyEqual(All, VictimLeft, 0.01f));
				Read();
				TestTrue(TEXT("the victim is brought to 0, not below"), FMath::IsNearlyEqual(VictimHealth, 0.f, 0.01f));
				TestTrue(TEXT("the drainer is healed by that sum and never above its maximum"), FMath::IsNearlyEqual(DrainerHealth, FMath::Min(DrainerMax, DrainerBefore + All), 0.01f) && DrainerHealth <= DrainerMax + 0.01f);
				TestEqual(TEXT("a victim at 0 gives nothing more"), UHOLUnitScriptLibrary::DrainUnitHealth(World, DrainerId, VictimId, 5.f), 0.f);
			}
		}
		float NoHealth = 1.f, NoMax = 1.f;
		TestFalse(TEXT("an unknown unit has no health to read"), UHOLUnitScriptLibrary::GetUnitHealth(World, 987654, NoHealth, NoMax));
		TestTrue(TEXT("and both outputs are 0"), NoHealth == 0.f && NoMax == 0.f);
		TestFalse(TEXT("no world: no health to read"), UHOLUnitScriptLibrary::GetUnitHealth(nullptr, 1, NoHealth, NoMax));
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

// CELEBORN-1101 (D1081, D1089): the Damned Lord is not a carrier of the hero abilities (Context.bHero stays false for him), yet his Great Harvest cell opens at a hero level: the level the grid reads (Context.HeroLevel)
// must be filled for him too (scenario great_harvest_cell: the cell stayed greyed at level 6 because the level was only read for a carrier). A Spearman keeps 0.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridHeroLevelOfTheLordTest, "HeroesOfLiberty.Player.CommandGrid.HeroLevelOfTheLord", UE::HeroesOfLiberty::Tests::BindingsLot::Flags)
bool FHOLGridHeroLevelOfTheLordTest::RunTest(const FString& Parameters)
{
	FHOLGridContext Lord;
	HOLCommandGrid::NoteSelectedUnitType(Lord, FName(TEXT("DamnedLord")));
	TestTrue(TEXT("the Damned Lord is flagged"), Lord.bDamnedLord);
	TestFalse(TEXT("the Damned Lord is not a carrier of the hero abilities (D1081)"), Lord.bHero);
	HOLCommandGrid::NoteHeroLevel(Lord, 6);
	TestEqual(TEXT("the grid reads the Lord's level 6"), Lord.HeroLevel, 6);

	FHOLGridContext Spearman;
	HOLCommandGrid::NoteSelectedUnitType(Spearman, FName(TEXT("Spearman")));
	HOLCommandGrid::NoteHeroLevel(Spearman, 6);
	TestEqual(TEXT("a Spearman selection keeps level 0"), Spearman.HeroLevel, 0);

	FHOLGridContext Paladin;
	Paladin.bHero = true;
	HOLCommandGrid::NoteHeroLevel(Paladin, 4);
	TestEqual(TEXT("a carrier keeps reading his level"), Paladin.HeroLevel, 4);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
