// Copyright Epic Games, Inc. All Rights Reserved.

#include "Components/InstancedStaticMeshComponent.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "Match/HOLPlayerState.h"
#include "Match/HOLSiteView.h"
#include "Misc/AutomationTest.h"
#include "Player/HOLPlayerController.h"
#include "Player/HOLSelectionMarkers.h"

#if WITH_DEV_AUTOMATION_TESTS

// GLORFINDEL-1115 (prio:230, Sacred sites): the sites the player knows (his player state's SiteViews, S5) have a RING on the ground, as the relays
// (HOLSelectionMarkers drew the relays' only: "AUCUNE marque de site" in sites_gesture and sites_win, 2026-12-19). On the real chain:
// AHOLPlayerState::SetSiteViews -> controller -> AHOLSelectionMarkers::UpdateSiteRings -> its instances, centred on the site, at its radius.
namespace UE::HeroesOfLiberty::Tests::SiteRing
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;

	FHOLSiteView MakeView(const int32 Index, const float X, const float Y, const int32 Fill)
	{
		FHOLSiteView View;
		View.Index = static_cast<uint8>(Index);
		View.X = X;
		View.Y = Y;
		View.Radius = 1200.f;
		View.Owner = 2;
		View.Taker = 1;
		View.FillPercent = static_cast<uint8>(Fill);
		return View;
	}
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLSiteRingTest, "HeroesOfLiberty.Sites.Ring", UE::HeroesOfLiberty::Tests::SiteRing::Flags)

bool FHOLSiteRingTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::SiteRing;

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	AHOLPlayerState* PlayerState = World->SpawnActor<AHOLPlayerState>();
	AHOLPlayerController* Controller = World->SpawnActor<AHOLPlayerController>();
	AHOLSelectionMarkers* Markers = World->SpawnActor<AHOLSelectionMarkers>();
	if (!TestNotNull(TEXT("The player state"), PlayerState) || !TestNotNull(TEXT("The controller"), Controller) || !TestNotNull(TEXT("The markers"), Markers))
	{
		GEngine->DestroyWorldContext(World);
		World->DestroyWorld(false);
		return false;
	}
	PlayerState->SetMatchSlot(0, 0);
	Controller->PlayerState = PlayerState;
	Markers->Init(Controller);
	const UInstancedStaticMeshComponent* Rings = Markers->GetSiteRings();
	if (!TestNotNull(TEXT("The site rings' component"), Rings))
	{
		GEngine->DestroyWorldContext(World);
		World->DestroyWorld(false);
		return false;
	}

	Markers->UpdateSiteRings();
	TestEqual(TEXT("No site known, no ring"), Rings->GetInstanceCount(), 0);
	TestEqual(TEXT("Described as 0"), Markers->DescribeSiteRings(), FString(TEXT("0")));

	// One site at (1500, -2500), radius 12 m, being taken (a quarter): its outline and its arc are drawn.
	PlayerState->SetSiteViews({ MakeView(3, 1500.f, -2500.f, 0) });
	Markers->UpdateSiteRings();
	const int32 OutlineOnly = Rings->GetInstanceCount();
	TestTrue(TEXT("A known site draws its ring (the outline's pieces)"), OutlineOnly > 8);
	TestTrue(TEXT("Described for the scenario"), Markers->DescribeSiteRings().StartsWith(TEXT("1 | #3 (1500, -2500) r1200 owner 2 taker 1 fill 0")));
	bool bOnCircle = OutlineOnly > 0;
	for (int32 Index = 0; Index < OutlineOnly; ++Index)
	{
		FTransform Piece;
		Rings->GetInstanceTransform(Index, Piece, /*bWorldSpace*/ true);
		// A piece's middle lies at the chord's distance from the centre: the radius, less a centimetre at most.
		const double Distance = FVector2D::Distance(FVector2D(Piece.GetLocation()), FVector2D(1500.0, -2500.0));
		bOnCircle &= FMath::Abs(Distance - 1200.0) < 5.0;
	}
	TestTrue(TEXT("Every piece lies on the zone's outline (12 m around the site's centre)"), bOnCircle);

	PlayerState->SetSiteViews({ MakeView(3, 1500.f, -2500.f, 50) });
	Markers->UpdateSiteRings();
	TestTrue(TEXT("The capture's arc adds pieces (50 % held)"), Rings->GetInstanceCount() > OutlineOnly);
	TestTrue(TEXT("Described with its fill"), Markers->DescribeSiteRings().Contains(TEXT("fill 50")));

	// Two sites: two rings.
	PlayerState->SetSiteViews({ MakeView(0, 1500.f, -2500.f, 0), MakeView(1, -4000.f, 900.f, 0) });
	Markers->UpdateSiteRings();
	TestEqual(TEXT("Two sites, two outlines"), Rings->GetInstanceCount(), 2 * OutlineOnly);

	// The server forgets them (match over): no ring left.
	PlayerState->SetSiteViews({});
	Markers->UpdateSiteRings();
	TestEqual(TEXT("No view, no ring again"), Rings->GetInstanceCount(), 0);

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

#endif
