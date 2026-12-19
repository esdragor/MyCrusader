// Copyright Epic Games, Inc. All Rights Reserved.

#include "Components/InstancedStaticMeshComponent.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "Match/HOLGameState.h"
#include "Match/HOLVolcanoView.h"
#include "Misc/AutomationTest.h"
#include "Player/HOLPlayerController.h"
#include "Player/HOLSelectionMarkers.h"

#if WITH_DEV_AUTOMATION_TESTS

// V9b (GDD 12.2, Volcan.md): from the alert on, the flow's trace is drawn on the ground for everyone, through the fog. On the real chain:
// AHOLGameState::SetVolcanoViews (what the server publishes, replicated to every client) -> GetVolcanoViews -> AHOLSelectionMarkers::UpdateVolcanoFlows -> its instances.
namespace UE::HeroesOfLiberty::Tests::VolcanoFlowTrace
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;

	/** The distance from P to the segment AB. */
	double DistanceToSegment(const FVector2D& P, const FVector2D& A, const FVector2D& B)
	{
		const FVector2D AB = B - A;
		const double Length2 = AB.SizeSquared();
		const double T = Length2 > UE_DOUBLE_SMALL_NUMBER ? FMath::Clamp(FVector2D::DotProduct(P - A, AB) / Length2, 0.0, 1.0) : 0.0;
		return FVector2D::Distance(P, A + T * AB);
	}

	FHOLVolcanoSiteNet MakeSite(const uint8 Phase, const TArray<FVector2D>& Points)
	{
		FHOLVolcanoSiteNet Site;
		Site.Phase = Phase;
		Site.FlowIndex = 1;
		Site.FlowPoints = Points;
		return Site;
	}
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVolcanoFlowTraceTest, "HeroesOfLiberty.Volcano.FlowTrace", UE::HeroesOfLiberty::Tests::VolcanoFlowTrace::Flags)

bool FHOLVolcanoFlowTraceTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::VolcanoFlowTrace;

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	AHOLGameState* GameState = World->SpawnActor<AHOLGameState>();
	World->SetGameState(GameState);
	AHOLPlayerController* Controller = World->SpawnActor<AHOLPlayerController>();
	AHOLSelectionMarkers* Markers = World->SpawnActor<AHOLSelectionMarkers>();
	if (!TestNotNull(TEXT("The game state"), GameState) || !TestNotNull(TEXT("The controller"), Controller) || !TestNotNull(TEXT("The markers"), Markers))
	{
		GEngine->DestroyWorldContext(World);
		World->DestroyWorld(false);
		return false;
	}
	Markers->Init(Controller);
	const UInstancedStaticMeshComponent* Traces = Markers->GetVolcanoFlows();
	if (!TestNotNull(TEXT("The traces' component"), Traces))
	{
		GEngine->DestroyWorldContext(World);
		World->DestroyWorld(false);
		return false;
	}

	Markers->UpdateVolcanoFlows();
	TestEqual(TEXT("No site, no trace"), Traces->GetInstanceCount(), 0);

	// A site asleep (Armed, phase 1) with its line known to the map: nothing yet, the alert has not begun.
	const TArray<FVector2D> Line = { FVector2D(0.0, 0.0), FVector2D(1200.0, 0.0), FVector2D(1200.0, 900.0) };
	constexpr double LineLength = 1200.0 + 900.0;
	GameState->SetVolcanoViews({ MakeSite(1, Line) });
	Markers->UpdateVolcanoFlows();
	TestEqual(TEXT("Armed (no alert yet): no trace"), Traces->GetInstanceCount(), 0);

	// The alert (phase 2): the trace of the drawn flow is on the ground.
	GameState->SetVolcanoViews({ MakeSite(2, Line) });
	Markers->UpdateVolcanoFlows();
	const int32 AlertCount = Traces->GetInstanceCount();
	if (TestTrue(TEXT("Alert: the flow's trace is on the ground (strips)"), AlertCount > 0))
	{
		double Covered = 0.0;
		double Farthest = 0.0;
		for (int32 Index = 0; Index < AlertCount; ++Index)
		{
			FTransform Piece;
			Traces->GetInstanceTransform(Index, Piece, /*bWorldSpace*/ true);
			Covered += Piece.GetScale3D().X * 100.0;
			const FVector2D Centre(Piece.GetLocation());
			Farthest = FMath::Max(Farthest, FMath::Min(DistanceToSegment(Centre, Line[0], Line[1]), DistanceToSegment(Centre, Line[1], Line[2])));
		}
		TestTrue(TEXT("The strips cover the whole line (at least 95 % of its length, at most 110 %)"), Covered >= 0.95 * LineLength && Covered <= 1.10 * LineLength);
		TestTrue(TEXT("Every strip lies on the line (its centre within 1 m of it)"), Farthest <= 100.0);
		const FLinearColor Drawn(Traces->PerInstanceSMCustomData[0], Traces->PerInstanceSMCustomData[1], Traces->PerInstanceSMCustomData[2]);
		TestTrue(TEXT("In the lava's warm colour (red above blue), not the neutral white"), Drawn.R > Drawn.B + 0.3f && !Drawn.Equals(FLinearColor::White, 0.01f));
	}
	TestTrue(TEXT("Seen through the fog (the custom stencil the fog's post process leaves unfogged)"), Traces->bRenderCustomDepth && Traces->CustomDepthStencilValue == 1);
	TestTrue(TEXT("Described for the scenario"), Markers->DescribeVolcanoFlows().StartsWith(TEXT("1 |")));

	// The eruption (phase 3): still drawn; two sites: both.
	GameState->SetVolcanoViews({ MakeSite(3, Line), MakeSite(2, Line) });
	Markers->UpdateVolcanoFlows();
	TestEqual(TEXT("Two sites in alert or eruption: both traces"), Traces->GetInstanceCount(), 2 * AlertCount);

	// The lava has cooled (phase 4) or the site rests (5): the alert's trace is gone (the basalt is V9c's).
	GameState->SetVolcanoViews({ MakeSite(4, Line) });
	Markers->UpdateVolcanoFlows();
	TestEqual(TEXT("Cooling: the alert's trace is gone"), Traces->GetInstanceCount(), 0);
	TestEqual(TEXT("Described as none"), Markers->DescribeVolcanoFlows(), FString(TEXT("none")));

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
