// Copyright Epic Games, Inc. All Rights Reserved.

#include "Buildings/HOLBuilding.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Buildings/HOLConstructionSubsystem.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLUnitTypes.h"

#if WITH_DEV_AUTOMATION_TESTS

// ELROND-1030, Fortifications D692 (3) (prio:61): the area of the Mangonel's shot (250 cm) reaches the BUILDINGS around the point it lands,
// not only the units. A shot at the foot of a palisade and of a stone wall takes health off both (the siege hurts stone and wood alike);
// a building of the shooter's own camp (IsFoe false) and one out of the area are left alone. Through the real DamageBuilding.
namespace UE::HeroesOfLiberty::Tests::MangonelBuildingSplash
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLMangonelBuildingSplashTest, "HeroesOfLiberty.Combat.MangonelSplashBuildings", UE::HeroesOfLiberty::Tests::MangonelBuildingSplash::Flags)

bool FHOLMangonelBuildingSplashTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::MangonelBuildingSplash;
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	// The foe's (slot 1) palisade and stone wall. A wall piece is 1/hol.Wall.SubDivision of its 4 m footprint (D898 G6: 1 m at the default 4), not 4 m:
	// the shot lands at x = 0, the palisade's near edge is 100 cm away (centre 150), the wall's 150 cm (centre -200), both inside the 250 cm radius.
	AHOLBuilding* Palisade = World->SpawnActor<AHOLBuilding>(FVector(150.0, 0.0, 0.0), FRotator::ZeroRotator);
	AHOLBuilding* StoneWall = World->SpawnActor<AHOLBuilding>(FVector(-200.0, 0.0, 0.0), FRotator::ZeroRotator);
	AHOLBuilding* FarWall = World->SpawnActor<AHOLBuilding>(FVector(5000.0, 0.0, 0.0), FRotator::ZeroRotator);
	AHOLBuilding* OwnWall = World->SpawnActor<AHOLBuilding>(FVector(0.0, 400.0, 0.0), FRotator::ZeroRotator);
	if (TestNotNull(TEXT("palisade"), Palisade) && TestNotNull(TEXT("stone wall"), StoneWall) && TestNotNull(TEXT("far wall"), FarWall) && TestNotNull(TEXT("own wall"), OwnWall))
	{
		Palisade->Setup(TEXT("Palisade"), 1, 1);
		StoneWall->Setup(TEXT("StoneWall"), 1, 1);
		FarWall->Setup(TEXT("StoneWall"), 1, 1);
		OwnWall->Setup(TEXT("StoneWall"), 0, 0);
		const int32 PalisadeBefore = Palisade->GetHealth();
		const int32 StoneBefore = StoneWall->GetHealth();
		const int32 FarBefore = FarWall->GetHealth();
		const int32 OwnBefore = OwnWall->GetHealth();

		TArray<int32> Dealt;
		const TArray<AHOLBuilding*> Hit = UHOLConstructionSubsystem::DamageBuildingsInArea(*World, FVector2D(0.0, 0.0), 250.f, 100, EHOLAttackType::Siege,
			[](const AHOLBuilding& Building) { return Building.GetOwnerPlayer() == 1; }, Dealt);

		TestEqual(TEXT("two buildings hit: the palisade and the stone wall at the foot of the shot"), Hit.Num(), 2);
		TestTrue(TEXT("the palisade lost health"), Palisade->GetHealth() < PalisadeBefore);
		TestTrue(TEXT("the stone wall lost health (siege hurts stone)"), StoneWall->GetHealth() < StoneBefore);
		TestEqual(TEXT("the wall out of the area is untouched"), FarWall->GetHealth(), FarBefore);
		TestEqual(TEXT("the shooter's own wall is untouched (no friendly fire)"), OwnWall->GetHealth(), OwnBefore);
		TestEqual(TEXT("the health lost is reported"), Dealt.Num(), Hit.Num());
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
