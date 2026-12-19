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

	FHOLVolcanoSiteNet MakeSite(const uint8 Phase, const TArray<FVector2D>& Points, const int32 FrontDistance = 0)
	{
		FHOLVolcanoSiteNet Site;
		Site.Phase = Phase;
		Site.FlowIndex = 1;
		Site.FlowPoints = Points;
		Site.FrontDistance = FrontDistance;
		return Site;
	}

	/** How far along the polyline (cm from its first point) the point P lies: the arc length of its closest projection on the line. */
	double ArcOf(const FVector2D& P, const TArray<FVector2D>& Line)
	{
		double Best = TNumericLimits<double>::Max();
		double Arc = 0.0;
		double Before = 0.0;
		for (int32 Index = 0; Index + 1 < Line.Num(); ++Index)
		{
			const FVector2D AB = Line[Index + 1] - Line[Index];
			const double Length = AB.Size();
			const double T = Length > UE_DOUBLE_SMALL_NUMBER ? FMath::Clamp(FVector2D::DotProduct(P - Line[Index], AB) / (Length * Length), 0.0, 1.0) : 0.0;
			const double Distance = FVector2D::Distance(P, Line[Index] + T * AB);
			if (Distance < Best)
			{
				Best = Distance;
				Arc = Before + T * Length;
			}
			Before += Length;
		}
		return Arc;
	}
}

// V9c (GDD 12.2, Volcan.md): during the eruption the lava advances, so the trace behind the front (FrontDistance, cm along the line, replicated with the
// site's view) is drawn in a hotter colour than the stretch the lava has not reached; at the alert the whole line keeps the alert's colour.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLVolcanoFlowFrontTest, "HeroesOfLiberty.Volcano.FlowFront", UE::HeroesOfLiberty::Tests::VolcanoFlowTrace::Flags)

bool FHOLVolcanoFlowFrontTest::RunTest(const FString& Parameters)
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

	const TArray<FVector2D> Line = { FVector2D(0.0, 0.0), FVector2D(1200.0, 0.0), FVector2D(1200.0, 900.0) };
	constexpr double Front = 1200.0;

	// The strips' green channel (orange 0.35 at the alert, the lava's hotter colour is higher), by where each strip's centre lies on the line.
	struct FStripColors
	{
		float MinBehind = TNumericLimits<float>::Max();
		float MaxBehind = TNumericLimits<float>::Lowest(); float MaxBehindBlue = TNumericLimits<float>::Lowest();
		float MinAhead = TNumericLimits<float>::Max();
		float MaxAhead = TNumericLimits<float>::Lowest();
		int32 Behind = 0;
		int32 Ahead = 0;
	};
	const auto Measure = [&](const int32 FrontDistance, const uint8 Phase)
	{
		GameState->SetVolcanoViews({ MakeSite(Phase, Line, FrontDistance) });
		Markers->UpdateVolcanoFlows();
		FStripColors Colors;
		for (int32 Index = 0; Index < Traces->GetInstanceCount(); ++Index)
		{
			FTransform Piece;
			Traces->GetInstanceTransform(Index, Piece, /*bWorldSpace*/ true);
			const float Green = Traces->PerInstanceSMCustomData[Index * Traces->NumCustomDataFloats + 1];
			if (ArcOf(FVector2D(Piece.GetLocation()), Line) < FrontDistance)
			{
				++Colors.Behind;
				Colors.MinBehind = FMath::Min(Colors.MinBehind, Green);
				Colors.MaxBehind = FMath::Max(Colors.MaxBehind, Green); Colors.MaxBehindBlue = FMath::Max(Colors.MaxBehindBlue, Traces->PerInstanceSMCustomData[Index * Traces->NumCustomDataFloats + 2]);
			}
			else
			{
				++Colors.Ahead;
				Colors.MinAhead = FMath::Min(Colors.MinAhead, Green);
				Colors.MaxAhead = FMath::Max(Colors.MaxAhead, Green);
			}
		}
		return Colors;
	};

	// The eruption with the front a third of the way (at the line's first corner): the stretch behind it is hotter than the stretch ahead.
	const FStripColors Erupting = Measure(static_cast<int32>(Front), 3);
	if (TestTrue(TEXT("Erupting: strips on both sides of the front"), Erupting.Behind > 0 && Erupting.Ahead > 0))
	{
		TestTrue(TEXT("Behind the front every strip is the same hot colour"), FMath::IsNearlyEqual(Erupting.MinBehind, Erupting.MaxBehind, 0.01f));
		TestTrue(TEXT("Ahead of the front every strip keeps the alert's colour"), FMath::IsNearlyEqual(Erupting.MinAhead, Erupting.MaxAhead, 0.01f));
		TestTrue(TEXT("The lava's colour behind the front is hotter than the alert's colour ahead of it (more green)"), Erupting.MinBehind > Erupting.MaxAhead + 0.2f); TestTrue(TEXT("The lava is a saturated gold, not a washed-out cream on the grass (blue at most 0.06; ELROND-V4B saw 0.15 wash out on volcano_flow_mid.png)"), Erupting.MaxBehindBlue <= 0.06f);
	}

	// The lava at the crater (front 0): nothing is behind it yet, the whole line keeps the alert's colour.
	const FStripColors AtCrater = Measure(0, 3);
	TestEqual(TEXT("Front at the crater: no strip behind it"), AtCrater.Behind, 0);

	// Compare the same line at the alert (phase 2, a stale front): every strip is the alert's colour, the same as ahead of the front.
	const FStripColors Alert = Measure(static_cast<int32>(Front), 2);
	if (TestTrue(TEXT("Alert: strips drawn"), Alert.Behind + Alert.Ahead > 0) && TestTrue(TEXT("Erupting: there are strips ahead to compare"), Erupting.Ahead > 0))
	{
		TestTrue(TEXT("At the alert the whole line keeps the alert's colour (a front means nothing before the eruption)"), Alert.MaxBehind <= Erupting.MaxAhead + 0.01f && Alert.MaxAhead <= Erupting.MaxAhead + 0.01f);
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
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

	// The lava has cooled (phase 4) or the site rests (5): the trace stays on the ground as dark basalt (D379: visible to the end of the match), no longer the warm lava colours.
	for (const uint8 CooledPhase : { static_cast<uint8>(4), static_cast<uint8>(5) })
	{
		GameState->SetVolcanoViews({ MakeSite(CooledPhase, Line, static_cast<int32>(LineLength)) });
		Markers->UpdateVolcanoFlows();
		if (TestEqual(FString::Printf(TEXT("Phase %d: the basalt trace stays on the ground, the same strips as the alert's"), CooledPhase), Traces->GetInstanceCount(), AlertCount))
		{
			float Brightest = 0.f;
			for (int32 Index = 0; Index < Traces->GetInstanceCount(); ++Index)
			{
				for (int32 Channel = 0; Channel < 3; ++Channel)
				{
					Brightest = FMath::Max(Brightest, Traces->PerInstanceSMCustomData[Index * Traces->NumCustomDataFloats + Channel]);
				}
			}
			TestTrue(FString::Printf(TEXT("Phase %d: dark basalt, no channel above 0.3 (the lava's gold and the alert's orange are 1.0 red)"), CooledPhase), Brightest <= 0.3f);
		}
		TestTrue(FString::Printf(TEXT("Phase %d: described for the scenario"), CooledPhase), Markers->DescribeVolcanoFlows().StartsWith(TEXT("1 |")));
	}

	// Asleep again (Armed, phase 1): nothing.
	GameState->SetVolcanoViews({ MakeSite(1, Line) });
	Markers->UpdateVolcanoFlows();
	TestEqual(TEXT("Armed again: no trace"), Traces->GetInstanceCount(), 0);
	TestEqual(TEXT("Described as none"), Markers->DescribeVolcanoFlows(), FString(TEXT("none")));

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
