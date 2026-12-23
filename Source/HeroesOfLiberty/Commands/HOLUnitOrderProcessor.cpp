// Copyright Epic Games, Inc. All Rights Reserved.

#include "Commands/HOLUnitOrderProcessor.h"

#include "Algo/Sort.h"
#include "Buildings/HOLBuilding.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Buildings/HOLConstructionRules.h"
#include "Buildings/HOLGateNav.h"
#include "Commands/HOLCommandSubsystem.h"
#include "Engine/Engine.h"
#include "GameFramework/GameStateBase.h"
#include "Match/HOLVictoryRules.h"
#include "GameFramework/PlayerController.h"
#include "Match/HOLPlayerState.h"
#include "Engine/World.h"
#include "EngineUtils.h"
#include "HAL/IConsoleManager.h"
#include "HeroesOfLibertyLog.h"
#include "Map/HOLTerrainSubsystem.h"
#include "MassCommonFragments.h"
#include "MassCommonTypes.h"
#include "MassEntitySubsystem.h"
#include "MassExecutionContext.h"
#include "MassMovementFragments.h"
#include "MassNavMeshNavigationFragments.h"
#include "MassNavigationFragments.h"
#include "MassNavigationSubsystem.h"
#include "NavCorridor.h"
#include "NavMesh/NavMeshPath.h"
#include "NavMesh/RecastNavMesh.h"
#include "NavMesh/RecastNavMeshGenerator.h"
#include "NavigationData.h"
#include "NavigationSystem.h"
#include "Resources/HOLSourceSubsystem.h"
#include "Siege/HOLDeployRules.h"
#include "Simulation/HOLAvoidanceHoldFragments.h"
#include "Simulation/HOLDeployProcessor.h"
#include "Simulation/HOLAvoidRules.h"
#include "Simulation/HOLBuildFragments.h"
#include "Simulation/HOLBuildProcessor.h"
#include "Simulation/HOLCombatRules.h"
#include "Simulation/HOLGatherProcessor.h"
#include "UObject/UObjectIterator.h"
#include "Simulation/HOLFormationRules.h"
#include "Simulation/HOLGroupMoveRules.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"
#include "Technologies/HOLTechnologyRules.h"
#include "Match/HOLMatchConfig.h"

namespace UE::HeroesOfLiberty::Orders
{
	int32 PathBudgetOverride = -1;
	FAutoConsoleVariableRef CVarPathBudget(TEXT("hol.Units.PathBudget"), PathBudgetOverride,
		TEXT("Navmesh path requests per fixed step at most (D286); 0 = no budget, negative = the project setting."));

	int32 DirectPaths = 0;
	FAutoConsoleVariableRef CVarDirectPaths(TEXT("hol.Units.DirectPaths"), DirectPaths,
		TEXT("1: no navmesh path, every unit walks straight to its slot (the M1 move of D228), to measure what the paths cost (D289)."));

	int32 BlockMarch = 1;
	FAutoConsoleVariableRef CVarBlockMarch(TEXT("hol.Units.BlockMarch"), BlockMarch,
		TEXT("1: a group's move in formation forms up, then marches as a block along one path at its slowest's pace (J7a.4, as in AoE4); 0: each unit its own way to its place"));

	int32 OrderTiming = 0;
	FAutoConsoleVariableRef CVarOrderTiming(TEXT("hol.Units.OrderTiming"), OrderTiming,
		TEXT("1: the average cost of the order processor's parts (orders applied, paths served, units advanced) logged every 200 steps (D302)"));

	int32 ReusePaths = 1;
	FAutoConsoleVariableRef CVarReusePaths(TEXT("hol.Units.ReusePaths"), ReusePaths,
		TEXT("1: a task's walk (J5: to the source, to the deposit) takes the path kept from a walk between the same points (D305); 0: a new request each time."));

	int32 CheckReusedStraight = 1;
	FAutoConsoleVariableRef CVarCheckReusedStraight(TEXT("hol.Units.ReuseCheckStraight"), CheckReusedStraight,
		TEXT("1: a kept straight walk is reused only if a navmesh ray from the unit to its target is clear (D305)."));

	int32 CheckReusedDetour = 1;
	FAutoConsoleVariableRef CVarCheckReusedDetour(TEXT("hol.Units.ReuseCheckDetour"), CheckReusedDetour,
		TEXT("1: a kept detour is reused only where this walk needs one and it fits it (D308): a clear navmesh ray walks straight; ")
		TEXT("the walk must see the detour's first corner and its last corner its target, for no longer a walk than the kept one's."));

	int32 LogDetours = 0;
	FAutoConsoleVariableRef CVarLogDetours(TEXT("hol.Units.LogDetours"), LogDetours,
		TEXT("1: every task walk much longer than the straight line is logged (D308: kept or new path, lengths)."));

	int32 LogSlots = 0;
	FAutoConsoleVariableRef CVarLogSlots(TEXT("hol.Orders.LogSlots"), LogSlots,
		TEXT("1: each unit given a move order logs its slot (Order.Slot: the unit, the player's slot, the slot place, the order's target), ")
		TEXT("to find which unit of a group stops short (wall_fine_block, a worker that never reaches its place)."));

	int32 ThroughWays = 1;
	FAutoConsoleVariableRef CVarThroughWays(TEXT("hol.Units.ThroughWays"), ThroughWays,
		TEXT("1: a path that goes around buildings is compared with the path through the way between two neighbours near its line ")
		TEXT("(D324: the navmesh's search often misses that strip one body wide); 0: the navmesh's path as it is, for A / B measures."));

	int32 CutPaths = 1;
	FAutoConsoleVariableRef CVarCutPaths(TEXT("hol.Units.CutPaths"), CutPaths,
		TEXT("1: a new footprint (a site's first work, J6b.2, D314) drops the kept paths across it at once, and once its tiles are rebuilt every walker ")
		TEXT("whose way crosses it gets a new path; 0: as before (the kept paths near it forgotten, a walker repathed only once the building puts it back, D310), for A / B measures."));

	/** Steps (5 s) the tiles of a new footprint are waited for at most: its walkers are then checked anyway, and it is logged. */
	constexpr uint32 FootprintRebuildSteps = 100;
	/** Corners of a new footprint probed this far inside it (cm, HOLConstruction::GetNavProbes), as for a placement. */
	constexpr double FootprintProbeInset = 100.;
	/**
	 * Half size (cm) of the box a probe looks for the navmesh in: once the tiles are rebuilt, the navmesh ends 85 cm at least
	 * outside the footprint (agent 60, clearance 25, D310), a metre at least from a probe.
	 */
	constexpr double FootprintProbeExtent = 50.;
	/** A path ending farther than this (cm) from its slot leaves it short: the slot cannot be reached (J6b.2). */
	constexpr double ShortOfSlotDistance = 100.;
	/** Gap (cm) between a body and the clearance of a new footprint at a destination moved out of it (as a builder's spot, D312). */
	constexpr double MovedSlotGap = 20.;

	float SpeedScale = 1.f;
	FAutoConsoleVariableRef CVarSpeedScale(TEXT("hol.Units.SpeedScale"), SpeedScale,
		TEXT("Every unit walks this many times as fast, on this server (development: hol.Cheat.UnitSpeed and the cheats' panel set it; D291); ")
		TEXT("a walker takes a new value at the next step. 1: the table's speeds"));
	/** What hol.Units.SpeedScale is held to. */
	constexpr float MinSpeedScale = 0.1f;
	constexpr float MaxSpeedScale = 10.f;

	/** T5 (WorkerSpeed, the Wheelbarrow): the percent each slot's technologies add to its workers' walk, read once a step from the players' states. */
	int32 WorkerSpeedPercent[FHOLMatchConfig::MaxSlots] = {};

	/** D695 (ArmyMarchSpeed, Logistics): the percent each slot's technologies add to its army's march (every unit that does not carry), read with WorkerSpeedPercent. */
	int32 ArmyMarchSpeedPercent[FHOLMatchConfig::MaxSlots] = {};

	/** The speed of a unit of this type owned by this slot, before hol.Units.SpeedScale: its type's, a worker's (CarryCapacity > 0) plus its owner's WorkerSpeed percent, any other unit's plus its owner's ArmyMarchSpeed percent. */
	float GetTypeSpeed(const FHOLUnitTypeConstants& Constants, const int32 Owner)
	{
		const bool bSlot = Owner >= 0 && Owner < FHOLMatchConfig::MaxSlots;
		const int32 Percent = !bSlot ? 0 : (Constants.CarryCapacity > 0 ? WorkerSpeedPercent[Owner] : ArmyMarchSpeedPercent[Owner]);
		return Constants.Speed * (1.f + 0.01f * static_cast<float>(Percent));
	}

	/** A unit's walking speed (cm/s): its type's (its owner's technologies included), times hol.Units.SpeedScale. */
	float GetWalkSpeed(const FHOLUnitTypeConstants& Constants, const int32 Owner)
	{
		return GetTypeSpeed(Constants, Owner) * FMath::Clamp(SpeedScale, MinSpeedScale, MaxSpeedScale);
	}

	/** Its speed in its order (cm/s): in a group's formation, no faster than the slowest of the group's walkers (J7a.4). */
	float GetOrderWalkSpeed(const FHOLUnitTypeConstants& Constants, const int32 Owner, const FHOLMoveOrderFragment& Order)
	{
		float March = Order.bFormation ? Order.MarchSpeed : 0.f;
		if (Order.bFormation && Order.PaceCap > 0.f)
		{
			March = March > 0.f ? FMath::Min(March, Order.PaceCap) : Order.PaceCap;
		}
		return HOLFormation::GetMarchSpeed(GetTypeSpeed(Constants, Owner), March) * FMath::Clamp(SpeedScale, MinSpeedScale, MaxSpeedScale);
	}

	/**
	 * C3 (El Dorado): the share of its speed a walker standing at Location walks at, from the terrain zones of the map (a marsh slows
	 * everybody, MapsInProgress.md, M-Q2 = A): 1 outside every zone and on a map without zones.
	 */
	float GetTerrainShare(const UHOLTerrainSubsystem* Terrain, const FVector& Location)
	{
		return Terrain ? static_cast<float>(Terrain->GetSpeedPercentAt(Location)) / 100.f : 1.f;
	}

	/** D810 (F4): the walker category the forest tells apart (cavalry 80 %, siege 70 %, the others on foot: never slowed). */
	int32 GetWalkerCategory(const FHOLUnitTypeConstants& Constants)
	{
		return Constants.HasArmorCategory(EHOLArmorCategory::Siege) ? HOLTerrainWalker::Siege
			: (Constants.HasArmorCategory(EHOLArmorCategory::Cavalry) ? HOLTerrainWalker::Cavalry : HOLTerrainWalker::OnFoot);
	}

	/** GetTerrainShare for a walker of these constants: the same, and a painted forest slows cavalry and siege. */
	float GetTerrainShare(const UHOLTerrainSubsystem* Terrain, const FVector& Location, const FHOLUnitTypeConstants& Constants)
	{
		return Terrain ? static_cast<float>(Terrain->GetWalkerSpeedPercentAt(Location, GetWalkerCategory(Constants))) / 100.f : 1.f;
	}

	/** A walk is a detour for hol.Units.LogDetours when longer than this share of the straight line, plus DetourSlack. */
	constexpr double DetourRatio = 1.3;
	constexpr double DetourSlack = 300.;
	/** A kept detour fits a walk if its own length is at most this share of the kept walk's (over the straight line), plus the slack. */
	constexpr double ReusedDetourRatioMargin = 1.1;

	/** A partial path ending closer than this (cm) to its start: the unit is shut in a pocket of the navmesh (D308). */
	constexpr double PocketEscapeDistance = 200.;

	/** Length (cm) of a walk from Start along Points (from the second one) to Target, as a unit takes a kept path. */
	double GetSplicedLength(const TArray<FNavPathPoint>& Points, const FVector& Start, const FVector& Target)
	{
		double Length = FVector::Dist2D(Start, Points[1].Location);
		for (int32 Index = 1; Index + 2 < Points.Num(); ++Index)
		{
			Length += FVector::Dist2D(Points[Index].Location, Points[Index + 1].Location);
		}
		return Length + FVector::Dist2D(Points[Points.Num() - 2].Location, Target);
	}

	double GetPathLength(const TArray<FNavPathPoint>& Points)
	{
		double Length = 0.;
		for (int32 Index = 0; Index + 1 < Points.Num(); ++Index)
		{
			Length += FVector::Dist2D(Points[Index].Location, Points[Index + 1].Location);
		}
		return Length;
	}

	float ReuseCellSize = 600.f;
	FAutoConsoleVariableRef CVarReuseCellSize(TEXT("hol.Units.ReuseCellSize"), ReuseCellSize,
		TEXT("Size (cm) of the cells of a kept path's start and end (D305): a walk takes it when it starts and ends in the same cells."));

	/** A kept path no walk took for this many steps (60 s) is forgotten; the register is swept every SweepSteps. */
	constexpr uint32 ReuseForgetSteps = 1200;
	constexpr uint32 ReuseSweepSteps = 200;
	/** Steps (5 s) during which a path found across a changed area is not kept: the tiles there are being rebuilt. */
	constexpr uint32 NavChangeSettleSteps = 100;
	/**
	 * Determinism (aiduel): the navmesh's tiles are rebuilt on worker threads, so the step that sees them rebuilt (and the walkers
	 * given a new path then) depended on the wall clock. 1: every order step first waits for the rebuilds under way, so a tile
	 * submitted by one step's navigation tick is always seen rebuilt by the next order step. For tests on a fixed time step; a
	 * real game keeps it at 0 (the wait is a hitch).
	 */
	int32 SyncNavBuild = 0;
	FAutoConsoleVariableRef CVarSyncNavBuild(TEXT("hol.Simulation.SyncNavBuild"), SyncNavBuild,
		TEXT("1: each order step waits for the navmesh tiles under rebuild (reproducible runs, for tests); 0: asynchronous (the game)"));
	/** Margin (cm) around a kept path within which a change of the navmesh forgets it: half the corridor and more. */
	constexpr double ReuseBoundsMargin = 400.;

	/** Time spent in each part and steps run since the last log (hol.Units.OrderTiming 1). */
	double TimingSeconds[3] = {};
	int32 TimingRuns = 0;

	/** A short path is done this close (cm) to its last point; the final leg brings the unit to its slot. */
	constexpr float EndReachedDistance = 50.f;
	/** Distance (cm) to its slot within which a unit that no longer gets closer counts as stuck (D287, D292). */
	constexpr float StuckCountDistance = 500.f;
	/**
	 * Width (cm) of a portal of the corridor (where the units' centres may pass) below which two units cannot walk abreast:
	 * a Peasant's diameter (D324). Through two such portals in a row (a passage) every unit walks the path itself, whatever its
	 * place across the march.
	 */
	constexpr double NarrowPortalWidth = 120.0;
	/** Distance (cm) to the end of its path within which a unit leaves it for its slot when the navmesh lets it walk straight there (D294). */
	constexpr double LeavePathDistance = 300.0;
	/** Steps in a row a building puts a walker back (D310) before it gets a new path: half a second. */
	constexpr uint8 RepathBuildingPushes = 10;
	/** A block member put back out of a rock this many steps in a row leaves its block for a path of its own (ridge_army). */
	constexpr uint8 BlockObstaclePushes = 4;
	/** The re-forming block crawls below this share of its pace (ridge_army: see FBlockMarch::CrawlSteps). */
	constexpr double BlockCrawlShare = 0.25;
	/** While its rear rows round the path's last corner, the re-forming block slows down for them to this share at most (ridge_army). */
	constexpr double BlockCornerShare = 0.5;
	/**
	 * D617 (a group walks at its slowest member's speed): a member of a marching block keeps its place in DEPTH too, relatively to
	 * the others, so that two files side by side are never closer than the bodies (the Peasants round the hero: the files of a
	 * honeycomb are 75-90 cm apart across and 180 cm deep, the members left at their own, equal, depths pushed each other
	 * every step, hol.Test.Sanity "shakes"). A faster member catches up with the spare of its speed, any member drops back by
	 * BlockDepthDropShare of the pace at most (above BlockSlowedShare: never a slowed step); within BlockDepthDeadband it is in place.
	 */
	constexpr double BlockDepthGain = 2.;
	constexpr double BlockSlideSteps = 4.;
	constexpr double BlockDepthDropShare = 0.;
	/** The catch-up adds this share of the pace at most (the march's rule: nobody walks 10 % faster than the slowest, the file slide takes the rest). */
	constexpr double BlockDepthCatchUpShare = 0.03;
	/** A member farther than this from its depth (a straggler that joined, a unit round an obstacle) is not asked to catch up or drop back. */
	constexpr double BlockDepthMaxGap = 300.;
	constexpr double BlockDepthDeadband = 20.;
	/** Steps (3 s) a unit following its path may stay within PathStuckDistance of one spot before it gets a new path (J6b.3). */
	constexpr uint16 PathStuckSteps = 60;
	/** Distance (cm) a unit following its path must move away from its anchor to count as moving on (J6b.3). */
	constexpr float PathStuckDistance = 50.f;

	/** A path at most this much longer than the straight line is not compared with the ways between buildings (D324). */
	constexpr double ThroughWayMinRatio = 1.01;
	/** A way between buildings farther than this (cm) from the straight line of a path is not tried (D324). */
	constexpr double ThroughWayReach = 400.;
	/** Ways between buildings tried for one path, at most (two searches each), the most promising first (D324). */
	constexpr int32 MaxThroughWayTries = 2;

	/**
	 * The way between two neighbouring buildings (D324: their tiles touching, their bodies 2 x BodyInset apart) is a strip of
	 * the navmesh one body wide; the navmesh's search, its costs measured between the middles of its polygons' edges, often
	 * finds the way around the pair shorter (a third of the walks across such a way went around, 6 to 12 % longer). A path
	 * longer than its straight line is compared with the path through the middle of each way near that line (a search to the
	 * way's middle, another on to the target, spliced: points and polygons); the shorter is kept.
	 */
	FNavPathSharedPtr FindPathThroughWaysImpl(UWorld& World, UNavigationSystemV1& NavSystem, const ANavigationData& NavData, const FVector& Start,
		const FVector& Target, const FNavPathSharedPtr& Found, const FSharedConstNavQueryFilter& Filter)
	{
		double Best = GetPathLength(Found->GetPathPoints());
		if (ThroughWays == 0 || Best <= FVector::Dist2D(Start, Target) * ThroughWayMinRatio)
		{
			return Found;
		}
		const FVector2D Line[] = { FVector2D(Start), FVector2D(Target) };
		TArray<FBox2D, TInlineAllocator<32>> Bodies;
		for (FHOLBuildingIterator It(&World); It; ++It)
		{
			if (It->BlocksNavigation())
			{
				Bodies.Add(It->GetBodyBounds());
			}
		}
		if (Bodies.Num() < 2)
		{
			return Found;
		}
		// The ways near the straight line (it may run down the way itself, clear of both buildings), shorter by their middle.
		TArray<FBox2D> Ways;
		HOLConstruction::FindWays(Bodies, 2. * UHOLBuildingSettings::GetBodyInset() + HOLConstruction::TouchTolerance, Ways);
		TArray<TPair<double, FVector2D>, TInlineAllocator<8>> Candidates;
		for (const FBox2D& Way : Ways)
		{
			const FVector2D Middle = Way.GetCenter();
			const double Estimate = FVector2D::Distance(Line[0], Middle) + FVector2D::Distance(Middle, Line[1]);
			if (Estimate < Best - 1. && HOLConstruction::GetSegmentDistance(Way, Line[0], Line[1]) <= ThroughWayReach)
			{
				Candidates.Emplace(Estimate, Middle);
			}
		}
		Candidates.Sort([](const TPair<double, FVector2D>& A, const TPair<double, FVector2D>& B) { return A.Key < B.Key; });
		FNavPathSharedPtr Chosen = Found;
		for (int32 Index = 0; Index < FMath::Min(Candidates.Num(), MaxThroughWayTries); ++Index)
		{
			FNavLocation Middle;
			if (!NavSystem.ProjectPointToNavigation(FVector(Candidates[Index].Value, Start.Z), Middle, FVector(50., 50., 500.), &NavData))
			{
				continue;
			}
			// CELEBORN-1421: the same filter as the path Found (the gates its seat is let through only), else the splice crosses a gate refused to the seat.
			const FPathFindingResult In = NavSystem.FindPathSync(FPathFindingQuery(&World, NavData, Start, Middle.Location, Filter));
			const FPathFindingResult Out = In.IsSuccessful() && In.Path.IsValid() && !In.Path->IsPartial()
				? NavSystem.FindPathSync(FPathFindingQuery(&World, NavData, Middle.Location, Target, Filter)) : FPathFindingResult();
			FNavMeshPath* InMesh = In.Path.IsValid() ? In.Path->CastPath<FNavMeshPath>() : nullptr;
			const FNavMeshPath* OutMesh = Out.IsSuccessful() && Out.Path.IsValid() && !Out.Path->IsPartial() ? Out.Path->CastPath<FNavMeshPath>() : nullptr;
			if (!InMesh || !OutMesh)
			{
				continue;
			}
			const double Length = GetPathLength(In.Path->GetPathPoints()) + GetPathLength(Out.Path->GetPathPoints());
			if (Length >= Best - 1.)
			{
				continue;
			}
			// Spliced at the way's middle: the second path's points after its first (the middle again), its polygons after the
			// first path's last one (the polygon of the middle, in both), with their costs.
			TArray<FNavPathPoint>& Points = In.Path->GetPathPoints();
			const TArray<FNavPathPoint>& More = Out.Path->GetPathPoints();
			for (int32 Point = 1; Point < More.Num(); ++Point)
			{
				Points.Add(More[Point]);
			}
			for (int32 Poly = 0; Poly < OutMesh->PathCorridor.Num(); ++Poly)
			{
				if (Poly == 0 && InMesh->PathCorridor.Num() > 0 && InMesh->PathCorridor.Last() == OutMesh->PathCorridor[0])
				{
					continue;
				}
				InMesh->PathCorridor.Add(OutMesh->PathCorridor[Poly]);
				if (OutMesh->PathCorridorCost.IsValidIndex(Poly))
				{
					InMesh->PathCorridorCost.Add(OutMesh->PathCorridorCost[Poly]);
				}
			}
			In.Path->EnableRecalculationOnInvalidation(false);
			In.Path->RemoveOverlappingPoints(FNavCorridor::OverlappingPointTolerance);
			Best = Length;
			Chosen = In.Path;
		}
		UE_CLOG(LogDetours != 0 && Chosen != Found, LogHOLCommands, Display, TEXT("Detour: through the way between two buildings, %.0f cm instead of %.0f cm, from (%.0f, %.0f) to (%.0f, %.0f)"),
			Best, GetPathLength(Found->GetPathPoints()), Start.X, Start.Y, Target.X, Target.Y);
		return Chosen;
	}

	/** Corridor of a path, the same settings as Mass' own navmesh path follow, at the project's width. */
	TSharedPtr<FNavCorridor> MakeCorridor(const FNavigationPath& Path, const ANavigationData& NavData, const float Width)
	{
		TSharedPtr<FNavCorridor> Corridor = MakeShared<FNavCorridor>();
		FNavCorridorParams Params;
		Params.SetFromWidth(Width);
		Params.PathOffsetFromBoundaries = 10.f;
		Corridor->BuildFromPath(Path, NavData.GetDefaultQueryFilter(), Params);
		return Corridor;
	}

	/** Distances and tangents of the short path's points, as Mass computes them, after their positions moved. */
	void RecomputeShortPath(FMassNavMeshShortPathFragment& ShortPath, const uint8 NumLeadingPoints)
	{
		float PathDistance = 0.f;
		ShortPath.Points[0].Distance.Set(PathDistance);
		ShortPath.Points[0].Tangent = FMassSnorm8Vector2D((ShortPath.Points[1].Position - ShortPath.Points[0].Position).GetSafeNormal());
		for (uint8 Index = 1; Index < ShortPath.NumPoints; ++Index)
		{
			FMassNavMeshPathPoint& Previous = ShortPath.Points[Index - 1];
			FMassNavMeshPathPoint& Point = ShortPath.Points[Index];
			PathDistance += static_cast<float>(FVector::Dist(Previous.Position, Point.Position));
			Point.Distance.Set(PathDistance);
			Point.Tangent = Index + 1 < ShortPath.NumPoints
				? FMassSnorm8Vector2D(0.5 * ((Point.Position - Previous.Position).GetSafeNormal() + (ShortPath.Points[Index + 1].Position - Point.Position).GetSafeNormal()))
				: FMassSnorm8Vector2D((Point.Position - Previous.Position).GetSafeNormal());
		}
		ShortPath.MoveTargetProgressDistance = ShortPath.Points[NumLeadingPoints].Distance.Get();
	}

	/**
	 * The next part of the corridor as the unit's short path, each point moved Lateral cm to the right of the march,
	 * within its portal (the corridor's width there), so that the units of a cluster walk side by side instead of in a
	 * file. Measured along the path's own right, whatever side the corridor calls left.
	 */
	void RequestShortPath(FMassNavMeshShortPathFragment& ShortPath, FMassNavMeshCachedPathFragment& CachedPath, const int32 StartIndex,
		const uint8 NumLeadingPoints, const float Lateral)
	{
		ShortPath.RequestShortPath(CachedPath.Corridor, StartIndex, NumLeadingPoints, EndReachedDistance);
		CachedPath.NavPathNextStartIndex = static_cast<uint16>(StartIndex + FMath::Max(ShortPath.NumPoints - FMassNavMeshShortPathFragment::NumPointsBeyondUpdate
			- FMassNavMeshCachedPathFragment::NumLeadingPoints, 0));
		if (FMath::IsNearlyZero(Lateral) || ShortPath.NumPoints < 2)
		{
			return;
		}
		TStaticArray<FVector, FMassNavMeshShortPathFragment::MaxPoints> Moved;
		// A passage with no room for two abreast (D324: the way between two buildings): two portals in a row narrower than a
		// body. A lone narrow portal is a corner of the path (its fan), where the group keeps its places.
		TStaticArray<bool, FMassNavMeshShortPathFragment::MaxPoints> Narrow;
		for (uint8 Index = 0; Index < ShortPath.NumPoints; ++Index)
		{
			Narrow[Index] = FVector::Dist2D(ShortPath.Points[Index].Left, ShortPath.Points[Index].Right) < NarrowPortalWidth;
		}
		for (uint8 Index = 0; Index < ShortPath.NumPoints; ++Index)
		{
			const bool bInPassage = Narrow[Index] && ((Index > 0 && Narrow[Index - 1]) || (Index + 1 < ShortPath.NumPoints && Narrow[Index + 1]));
			const FMassNavMeshPathPoint& Point = ShortPath.Points[Index];
			const FVector Before = ShortPath.Points[FMath::Max(Index - 1, 0)].Position;
			const FVector After = ShortPath.Points[FMath::Min<int32>(Index + 1, ShortPath.NumPoints - 1)].Position;
			const FVector Along = FVector(After - Before).GetSafeNormal2D();
			const FVector Right(-Along.Y, Along.X, 0.);
			const double ToLeft = FVector::DotProduct(Point.Left - Point.Position, Right);
			const double ToRight = FVector::DotProduct(Point.Right - Point.Position, Right);
			// In a passage every unit walks the path itself, one after another; side by side, the pair was pushed apart into the
			// walls and put back at every step.
			const double Offset = bInPassage ? 0. : FMath::Clamp<double>(Lateral, FMath::Min(ToLeft, ToRight), FMath::Max(ToLeft, ToRight));
			Moved[Index] = Point.Position + Right * Offset;
		}
		for (uint8 Index = 0; Index < ShortPath.NumPoints; ++Index)
		{
			ShortPath.Points[Index].Position = Moved[Index];
		}
		RecomputeShortPath(ShortPath, NumLeadingPoints);
	}

	/** Distance along the short path of the point nearest Location: a unit ahead of its cluster's start does not walk back. */
	float GetProgressAt(const FMassNavMeshShortPathFragment& ShortPath, const FVector& Location)
	{
		float Best = 0.f;
		double BestDistanceSquared = TNumericLimits<double>::Max();
		for (uint8 Index = 0; Index + 1 < ShortPath.NumPoints; ++Index)
		{
			const FVector& A = ShortPath.Points[Index].Position;
			const FVector& B = ShortPath.Points[Index + 1].Position;
			const FVector Closest = FMath::ClosestPointOnSegment(Location, A, B);
			const double DistanceSquared = FVector::DistSquared2D(Location, Closest);
			if (DistanceSquared < BestDistanceSquared)
			{
				BestDistanceSquared = DistanceSquared;
				Best = ShortPath.Points[Index].Distance.Get() + static_cast<float>(FVector::Dist(A, Closest));
			}
		}
		return Best;
	}

	/** D641 (the neutrals trace of 2026-11-05): who sends a soldier of an attack-move to a new place; read with hol.Sanity.DumpUnit. */
	/**
	 * Celeborn-12 (diplomacy_qground_watch): a final leg whose place is inside a still enemy's body (the look-ahead sets FHOLDetourFragment::bSlotBlocked,
	 * hol.Units.SlotBlockedRadius) is never completed; the walker froze FinalLegStuckSteps (2 s) at 1 m 20 and was struck without answering, no seeking
	 * during a walk. Within this distance of the place it stands at once (and fights). 0: off (as before).
	 */
	float SlotBlockedStopDistance = 250.f;
	FAutoConsoleVariableRef CVarSlotBlockedStopDistance(TEXT("hol.Orders.SlotBlockedStopDistance"), SlotBlockedStopDistance,
		TEXT("cm: a final leg to a place inside a still enemy's body ends at once within this distance of it; 0: off (the 2 s wait of FinalLegStuckSteps)"));

	int32 LogFinalLegs = 0;
	FAutoConsoleVariableRef CVarLogFinalLegs(TEXT("hol.Orders.LogFinalLegs"), LogFinalLegs,
		TEXT("1: log each final leg (a straight walk to a place) given to a unit on an attack-move, with the call site that gave it (D641 trace); 0 (default): off"));

	int32 BlockGateSeatRaycasts = 1;
	FAutoConsoleVariableRef CVarBlockGateSeatRaycasts(TEXT("hol.Units.BlockGateSeatRaycasts"), BlockGateSeatRaycasts,
		TEXT("CELEBORN-1447: 1 (default): the straight-line checks of a block march (slot pulled back, corridor width, straggler's line, re-forming hold) refuse the gates of another camp as the paths do (the seat's filter); 0: the default filter (an enemy group walked through the gate to its place)"));

	/** Whether the straight line From -> To is cut for a unit of seat Seat: a wall, an obstacle, or a gate that seat may not cross (CELEBORN-1447; hol.Units.BlockGateSeatRaycasts 0: the default filter, as before). */
	bool IsLineCutForSeat(const ANavigationData* NavData, const int32 Seat, const FVector& From, const FVector& To, FVector& OutHit)
	{
		return BlockGateSeatRaycasts != 0 ? HOLGateNav::Raycast(NavData, Seat, From, To, OutHit)
			: NavData->Raycast(From, To, OutHit, NavData->GetDefaultQueryFilter());
	}

	/** One line for hol.Orders.LogFinalLegs: Caller = the call site of StartFinalLeg, Place = where the leg ends. */
	void LogFinalLegCaller(const FMassEntityManager& EntityManager, const FMassEntityHandle Entity, const TCHAR* Caller, const FVector& Place)
	{
		if (LogFinalLegs == 0)
		{
			return;
		}
		const FHOLCombatFragment* Combat = EntityManager.GetFragmentDataPtr<FHOLCombatFragment>(Entity);
		const FHOLUnitStateFragment* State = EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(Entity);
		const FTransformFragment* Transform = EntityManager.GetFragmentDataPtr<FTransformFragment>(Entity);
		if (!Combat || !State || !Transform || Combat->Mode != EHOLCombatMode::AttackMove)
		{
			return;
		}
		const FVector Here = Transform->GetTransform().GetLocation();
		UE_LOG(LogHOLCommands, Display, TEXT("FinalLeg #%u by %s: from (%.0f, %.0f) to (%.0f, %.0f), %.0f cm; combat: approaching %d attacking %d target %d claimed place %d"),
			State->UnitId, Caller, Here.X, Here.Y, Place.X, Place.Y, FVector::Dist2D(Here, Place), Combat->bApproaching ? 1 : 0, Combat->bAttacking ? 1 : 0,
			Combat->Target.IsSet() ? 1 : 0, Combat->bHasPlace ? 1 : 0);
	}

	/** From where it is straight to its slot, standing there (the M1 move of D228, now the end of every order). */
	void StartFinalLeg(const UWorld& World, const FTransformFragment& Transform, const FHOLUnitTypeConstants& Constants, const uint8 Owner, FHOLMoveOrderFragment& Order,
		FMassMoveTargetFragment& MoveTarget, FMassNavMeshShortPathFragment& ShortPath, FMassNavMeshCachedPathFragment& CachedPath)
	{
		ShortPath.Reset();
		CachedPath.NavPath.Reset();
		CachedPath.Corridor.Reset();
		CachedPath.PathSource = EMassNavigationPathSource::Unset;

		const FVector Location = Transform.GetTransform().GetLocation();
		const FVector ToSlot(Order.Slot.X - Location.X, Order.Slot.Y - Location.Y, 0.);
		MoveTarget.Center = Order.Slot;
		// A zero forward would leave the steering without a reference: keep the facing when the slot is here.
		MoveTarget.Forward = ToSlot.IsNearlyZero() ? Transform.GetTransform().GetRotation().GetForwardVector() : ToSlot.GetSafeNormal();
		MoveTarget.DistanceToGoal = static_cast<float>(ToSlot.Size());
		MoveTarget.EntityDistanceToGoal = FMassMoveTargetFragment::UnsetDistance;
		MoveTarget.SlackRadius = 0.f;
		MoveTarget.IntentAtGoal = EMassMovementAction::Stand; // Slow down on approach, stand at the slot.
		MoveTarget.DesiredSpeed.Set(GetOrderWalkSpeed(Constants, Owner, Order) * GetTerrainShare(World.GetSubsystem<UHOLTerrainSubsystem>(), Location, Constants));
		MoveTarget.CreateNewAction(EMassMovementAction::Move, World);

		Order.Phase = EHOLMovePhase::FinalLeg;
		Order.LastSlotDistance = MoveTarget.DistanceToGoal;
		Order.StuckSteps = 0;
	}

	/**
	 * A unit of a block march (J7a.4) steered straight at its slot (Order.Slot: its form-up place, or its slot in the
	 * marching block) at Speed, without slowing down there (UHOLFullSpeedProcessor lands it on the slot). DistanceToGoal:
	 * what is left of the block's path, so Mass keeps its avoidance at full strength.
	 */
	void SteerInBlock(const UWorld& World, const FTransformFragment& Transform, const FHOLMoveOrderFragment& Order, FMassMoveTargetFragment& MoveTarget,
		const float Speed, const float DistanceToGoal, const FVector2D& Direction)
	{
		const FVector Location = Transform.GetTransform().GetLocation();
		const FVector ToSlot(Order.Slot.X - Location.X, Order.Slot.Y - Location.Y, 0.);
		MoveTarget.Center = Order.Slot;
		MoveTarget.Forward = ToSlot.SizeSquared() > 100. ? ToSlot.GetSafeNormal() : FVector(Direction.X, Direction.Y, 0.);
		MoveTarget.DistanceToGoal = FMath::Max(DistanceToGoal, static_cast<float>(ToSlot.Size()));
		MoveTarget.EntityDistanceToGoal = FMassMoveTargetFragment::UnsetDistance;
		MoveTarget.SlackRadius = 0.f;
		MoveTarget.IntentAtGoal = EMassMovementAction::Move;
		MoveTarget.DesiredSpeed.Set(Speed);
		if (MoveTarget.GetCurrentAction() != EMassMovementAction::Move)
		{
			MoveTarget.CreateNewAction(EMassMovementAction::Move, World);
		}
	}

	/**
	 * Slots of an order around Target (D287), on the navmesh: a honeycomb oriented along the march, the target itself
	 * first; a slot is kept only if the navmesh has it where it is (not in an obstacle), reaches it straight from the
	 * target, and no standing unit outside the order is on it (units sent one by one to a rally point stand side by side).
	 */
	void MakeOrderSlots(const FVector& Target, const FVector2D& Forward, const int32 NumUnits, const float Radius, const UNavigationSystemV1* NavSystem,
		const ANavigationData* NavData, TConstArrayView<FVector2D> Occupied, TArray<FVector>& OutSlots)
	{
		OutSlots.Reset();
		const double Spacing = 2. * Radius * HOLGroupMove::SlotSpacingInDiameters;
		TArray<FVector2D> Offsets;
		// Room for many more than the units: when standing units hold the nearest places, the next rings serve (a unit
		// left without a slot went to the target itself, several on one point, D292). Tried in order until enough.
		HOLGroupMove::MakeSlots(NumUnits * 3 + 20, Spacing, Offsets);
		const FVector Extent(Spacing * 0.5, Spacing * 0.5, 500.);
		for (const FVector2D& Offset : Offsets)
		{
			const FVector2D World2D = FVector2D(Target) + HOLGroupMove::ToWorld(Offset, Forward);
			const FVector Wanted(World2D.X, World2D.Y, Target.Z);
			const double TakenDistance = Radius * 1.8;
			if (Occupied.ContainsByPredicate([&World2D, TakenDistance](const FVector2D& Taken) { return FVector2D::DistSquared(Taken, World2D) < TakenDistance * TakenDistance; }))
			{
				continue;
			}
			if (NavSystem && NavData)
			{
				FNavLocation OnNav;
				FVector Hit;
				if (!NavSystem->ProjectPointToNavigation(Wanted, OnNav, Extent, NavData)
					|| FVector::Dist2D(OnNav.Location, Wanted) > Spacing * 0.4
					|| NavData->Raycast(Target, OnNav.Location, Hit, NavData->GetDefaultQueryFilter()))
				{
					continue;
				}
				OutSlots.Add(OnNav.Location);
			}
			else
			{
				OutSlots.Add(Wanted);
			}
			if (OutSlots.Num() == NumUnits)
			{
				break;
			}
		}
	}
}

namespace UE::HeroesOfLiberty::Orders
{
	/** Row priority of a unit's kind in a group's formation (J7-Q3, its class of 2026-10-22): HOLFormation::GetRowPriority. */
	int32 GetFormationPriority(const FHOLUnitTypeConstants& Constants)
	{
		return HOLFormation::GetRowPriority(Constants.TypeName, Constants.CarryCapacity, HOLCombat::IsRangedAttack(Constants.AttackRange),
			Constants.HasArmorCategory(EHOLArmorCategory::Siege));
	}

	/**
	 * A point where a formation place may stand (J7a.4, MV.5): the navmesh has it within 0.4 spacing (not in an
	 * obstacle: resources and buildings are off the navmesh, D297) and reaches it straight from the target, as the
	 * slots of D287. OutOnNav: the navmesh's point. Without a navmesh, every point is free.
	 */
	bool FindFreeFormationPoint(const FVector& Target, const FVector2D& Point, const double Spacing, const UNavigationSystemV1* NavSystem,
		const ANavigationData* NavData, FVector& OutOnNav)
	{
		const FVector Wanted(Point.X, Point.Y, Target.Z);
		if (NavSystem == nullptr || NavData == nullptr)
		{
			OutOnNav = Wanted;
			return true;
		}
		const FVector Extent(Spacing * 0.5, Spacing * 0.5, 500.);
		FNavLocation OnNav;
		FVector Hit;
		if (NavSystem->ProjectPointToNavigation(Wanted, OnNav, Extent, NavData)
			&& FVector::Dist2D(OnNav.Location, Wanted) <= Spacing * 0.4
			&& !NavData->Raycast(Target, OnNav.Location, Hit, NavData->GetDefaultQueryFilter()))
		{
			OutOnNav = OnNav.Location;
			return true;
		}
		return false;
	}

	/**
	 * A place the navmesh brings no farther than this (cm) counts as free for HOLFormation::SettleBlockedPlaces: the gap
	 * it keeps between places then holds after ProjectFormationPlace (with 0.4 spacing, two places pulled towards each
	 * other ended 103 cm apart at a forest edge, MV.5).
	 */
	constexpr double FreePlaceMaxPull = 5.;

	/** Whether a formation place is free (FindFreeFormationPoint, the navmesh's point on it): the test of HOLFormation::SettleBlockedPlaces. */
	bool IsFormationPlaceFree(const FVector& Target, const FVector2D& Place, const double Spacing, const UNavigationSystemV1* NavSystem,
		const ANavigationData* NavData)
	{
		FVector OnNav;
		return FindFreeFormationPoint(Target, Place, Spacing, NavSystem, NavData, OnNav)
			&& FVector2D::Distance(FVector2D(OnNav), Place) <= FreePlaceMaxPull;
	}

	/**
	 * A formation place brought where a unit can stand (J7a.4): the navmesh's point under it if free
	 * (FindFreeFormationPoint); otherwise the first free point on the way back to the target (3/4, 1/2, 1/4 of the way),
	 * else the target itself. Units sent to one point then share it and stand side by side (D292). Blocked places are
	 * settled around the obstacle first (HOLFormation::SettleBlockedPlaces, MV.5): this pull is their last resort.
	 */
	FVector ProjectFormationPlace(const FVector& Target, const FVector2D& Place, const double Spacing, const UNavigationSystemV1* NavSystem,
		const ANavigationData* NavData)
	{
		static constexpr double Fractions[] = { 1., 0.75, 0.5, 0.25 };
		for (const double Fraction : Fractions)
		{
			FVector OnNav;
			if (FindFreeFormationPoint(Target, FMath::Lerp(FVector2D(Target), Place, Fraction), Spacing, NavSystem, NavData, OnNav))
			{
				return OnNav;
			}
		}
		return Target;
	}
}

int64 UHOLUnitOrderProcessor::TotalPathsServed = 0;
int64 UHOLUnitOrderProcessor::TotalPathsReused = 0;
int64 UHOLUnitOrderProcessor::TotalBuildingRepaths = 0;
int64 UHOLUnitOrderProcessor::TotalPlaceReturns = 0;
UHOLUnitOrderProcessor::FBlockReport UHOLUnitOrderProcessor::LastBlockReport;
uint32 UHOLUnitOrderProcessor::LastBlockSerial = 0;
int64 UHOLUnitOrderProcessor::TotalStuckRepaths = 0;
int64 UHOLUnitOrderProcessor::TotalFootprintRepaths = 0;
int64 UHOLUnitOrderProcessor::TotalFootprintDroppedPaths = 0;
int64 UHOLUnitOrderProcessor::TotalStaleCombatWalks = 0;

UHOLUnitOrderProcessor::UHOLUnitOrderProcessor()
	: EntityQuery(*this)
{
	bAutoRegisterWithProcessingPhases = false; // fixed step only (D219)
	ExecutionFlags = static_cast<int32>(EProcessorExecutionFlags::Server | EProcessorExecutionFlags::Standalone); // orders apply on the server's step (D231)
	ExecutionOrder.ExecuteInGroup = UE::Mass::ProcessorGroupNames::Tasks;
	ExecutionOrder.ExecuteBefore.Add(TEXT("MassNavMeshPathFollowProcessor"));
	bRequiresGameThreadExecution = true; // the order queue and the navigation belong to the game thread
}

void UHOLUnitOrderProcessor::ConfigureQueries(const TSharedRef<FMassEntityManager>& EntityManager)
{
	EntityQuery.AddRequirement<FHOLUnitStateFragment>(EMassFragmentAccess::ReadWrite);
	EntityQuery.AddRequirement<FHOLMoveOrderFragment>(EMassFragmentAccess::ReadWrite);
	EntityQuery.AddRequirement<FHOLDetourFragment>(EMassFragmentAccess::ReadOnly, EMassFragmentPresence::Optional); // Celeborn-12: bSlotBlocked
	EntityQuery.AddRequirement<FTransformFragment>(EMassFragmentAccess::ReadOnly);
	EntityQuery.AddRequirement<FMassMoveTargetFragment>(EMassFragmentAccess::ReadWrite);
	EntityQuery.AddRequirement<FMassDesiredMovementFragment>(EMassFragmentAccess::ReadWrite);
	EntityQuery.AddRequirement<FMassNavMeshShortPathFragment>(EMassFragmentAccess::ReadWrite);
	EntityQuery.AddRequirement<FMassNavMeshCachedPathFragment>(EMassFragmentAccess::ReadWrite);
	EntityQuery.AddConstSharedRequirement<FHOLUnitTypeConstants>(EMassFragmentPresence::All);
	EntityQuery.AddTagRequirement<FHOLLightUnitTag>(EMassFragmentPresence::All);
}

void UHOLUnitOrderProcessor::Execute(FMassEntityManager& EntityManager, FMassExecutionContext& Context)
{
	using namespace UE::HeroesOfLiberty::Orders;
	UWorld* World = EntityManager.GetWorld();
	LastWorld = World;
	UNavigationSystemV1* NavSystem = World ? FNavigationSystem::GetCurrent<UNavigationSystemV1>(World) : nullptr;
	const ANavigationData* NavData = NavSystem ? NavSystem->GetDefaultNavDataInstance() : nullptr;
	const double StartSeconds = FPlatformTime::Seconds();
	++StepCount;
	// T5 (WorkerSpeed): each slot's percent from the player states this machine has (the server's, the walks being the server's).
	for (int32& Percent : WorkerSpeedPercent)
	{
		Percent = 0;
	}
	for (int32& Percent : ArmyMarchSpeedPercent)
	{
		Percent = 0;
	}
	if (const AGameStateBase* GameState = World ? World->GetGameState() : nullptr)
	{
		for (const APlayerState* PlayerState : GameState->PlayerArray)
		{
			const AHOLPlayerState* HOLPlayerState = Cast<AHOLPlayerState>(PlayerState);
			const int32 Slot = HOLPlayerState ? HOLPlayerState->GetPlayerIndex() : INDEX_NONE;
			if (Slot >= 0 && Slot < FHOLMatchConfig::MaxSlots)
			{
				WorkerSpeedPercent[Slot] = HOLPlayerState->GetTechnologyBonusPercent(HOLTechnology::WorkerSpeedStat);
				ArmyMarchSpeedPercent[Slot] = HOLPlayerState->GetTechnologyBonusPercent(HOLTechnology::ArmyMarchSpeedStat);
			}
		}
	}
	if (SyncNavBuild != 0 && NavData)
	{
		const_cast<ANavigationData*>(NavData)->EnsureBuildCompletion();
	}
	if (UHOLCommandSubsystem* Commands = World ? World->GetSubsystem<UHOLCommandSubsystem>() : nullptr)
	{
		ForgetChangedPaths(*Commands);
		UpdateNewFootprints(*Commands, NavSystem, NavData);
	}
	ApplyQueuedOrders(EntityManager, NavSystem, NavData);
	const double OrdersSeconds = FPlatformTime::Seconds();
	ServePathRequests(EntityManager, NavSystem, NavData);
	const double PathsSeconds = FPlatformTime::Seconds();
	AdvanceUnits(EntityManager, Context, NavData);
	AdvanceBlocks(EntityManager, Context.GetDeltaTimeSeconds(), NavData);
	WatchArrivals(EntityManager);
	StartQueuedMoves(EntityManager);
	if (World)
	{
		PublishChains(*World, Context.GetDeltaTimeSeconds());
	}
	if (!ReadyFootprints.IsEmpty())
	{
		RequestCutPaths(EntityManager, NavSystem, NavData);
		// One line per footprint, for the scripted checks (J6b.2).
		for (const FNewFootprint& Ready : ReadyFootprints)
		{
			TotalFootprintRepaths += Ready.Walkers;
			UE_LOG(LogHOLSimulation, Display, TEXT("Buildings (D310): footprint %s at (%.0f, %.0f): %d walkers given a new path, %d reused gather paths dropped%s (%s)"),
				*Ready.Building.TypeName.ToString(), Ready.Building.Centre.X, Ready.Building.Centre.Y, Ready.Walkers, Ready.DroppedPaths,
				Ready.MovedSlots > 0 ? *FString::Printf(TEXT(", %d destinations moved out of it"), Ready.MovedSlots) : TEXT(""),
				Ready.bRebuilt ? *FString::Printf(TEXT("tiles rebuilt after %u steps"), StepCount - Ready.SinceStep)
					: *FString::Printf(TEXT("tiles not seen rebuilt after %u steps"), StepCount - Ready.SinceStep));
		}
		ReadyFootprints.Reset();
	}
	if (OrderTiming != 0)
	{
		TimingSeconds[0] += OrdersSeconds - StartSeconds;
		TimingSeconds[1] += PathsSeconds - OrdersSeconds;
		TimingSeconds[2] += FPlatformTime::Seconds() - PathsSeconds;
		if (++TimingRuns == 200)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Orders: %.3f ms per step on average (orders applied %.3f, paths %.3f, units advanced %.3f)"),
				(TimingSeconds[0] + TimingSeconds[1] + TimingSeconds[2]) * 1000. / TimingRuns, TimingSeconds[0] * 1000. / TimingRuns,
				TimingSeconds[1] * 1000. / TimingRuns, TimingSeconds[2] * 1000. / TimingRuns);
			TimingSeconds[0] = TimingSeconds[1] = TimingSeconds[2] = 0.;
			TimingRuns = 0;
		}
	}
}

FIntVector4 UHOLUnitOrderProcessor::GetReuseKey(const FVector& Start, const FVector& Target)
{
	using namespace UE::HeroesOfLiberty::Orders;
	const double Cell = FMath::Max(ReuseCellSize, 1.f);
	return FIntVector4(FMath::FloorToInt32(Start.X / Cell), FMath::FloorToInt32(Start.Y / Cell), FMath::FloorToInt32(Target.X / Cell),
		FMath::FloorToInt32(Target.Y / Cell));
}

void UHOLUnitOrderProcessor::ForgetChangedPaths(UHOLCommandSubsystem& Commands)
{
	using namespace UE::HeroesOfLiberty::Orders;
	TArray<FBox> Changed;
	Commands.ConsumeNavigationChanges(Changed);
	RecentNavChanges.RemoveAll([this](const FRecentNavChange& Change) { return Change.UntilStep < StepCount; });
	const int32 FirstNew = RecentNavChanges.Num();
	for (const FBox& Area : Changed)
	{
		RecentNavChanges.Add({ FBox2D(FVector2D(Area.Min), FVector2D(Area.Max)), StepCount + NavChangeSettleSteps });
	}
	// The kept paths across a new change are forgotten once; until its tiles are rebuilt, a path found across it is
	// not kept (ServePathRequests), since it may cross what the navmesh does not show yet (a building placed).
	const TConstArrayView<FRecentNavChange> NewChanges = TConstArrayView<FRecentNavChange>(RecentNavChanges).RightChop(FirstNew);
	const bool bSweep = StepCount % ReuseSweepSteps == 0;
	if (NewChanges.IsEmpty() && !bSweep)
	{
		return;
	}
	for (auto It = ReusedPaths.CreateIterator(); It; ++It)
	{
		const FReusedPath& Kept = It.Value();
		if ((bSweep && StepCount - Kept.LastUsedStep > ReuseForgetSteps)
			|| NewChanges.ContainsByPredicate([&Kept](const FRecentNavChange& Change) { return Change.Area.Intersect(Kept.Bounds); }))
		{
			It.RemoveCurrent();
		}
	}
}

void UHOLUnitOrderProcessor::UpdateNewFootprints(UHOLCommandSubsystem& Commands, const UNavigationSystemV1* NavSystem, const ANavigationData* NavData)
{
	using namespace UE::HeroesOfLiberty::Orders;
	ReadyFootprints.Reset();
	TArray<FHOLBlockedFootprint> Blocked;
	Commands.ConsumeBlockedFootprints(Blocked);
	// The margin of a kept path: the navmesh's agent (60 cm, the walker of a task) and the clearance of D310.
	const double KeptMargin = UHOLBuildingSettings::GetBodyClearance() + (NavData ? NavData->GetConfig().AgentRadius : 0.f);
	TArray<FVector2D, TInlineAllocator<16>> Points;
	for (const FHOLBlockedFootprint& Building : Blocked)
	{
		// As any change of the navmesh: no path found across it in the next seconds is kept (D305).
		const FBox2D Area(FVector2D(Building.Area.Min), FVector2D(Building.Area.Max));
		RecentNavChanges.Add({ Area, StepCount + NavChangeSettleSteps });
		if (CutPaths == 0)
		{
			// As before J6b.2: the kept paths whose bounds meet it forgotten, nothing else.
			for (auto It = ReusedPaths.CreateIterator(); It; ++It)
			{
				if (Area.Intersect(It.Value().Bounds))
				{
					It.RemoveCurrent();
				}
			}
			continue;
		}
		FNewFootprint& New = NewFootprints.AddDefaulted_GetRef();
		New.Building = Building;
		New.Bounds = HOLConstruction::GetFootprintBounds(Building.Centre, Building.Size, Building.Yaw);
		New.SinceStep = StepCount;
		// Probed as a placement is (D311), in the footprint's own frame, turned with it.
		HOLConstruction::GetNavProbes(HOLConstruction::MakeFootprint(FVector2D::ZeroVector, Building.Size), UHOLBuildingSettings::GetTileSize(), FootprintProbeInset,
			New.Probes);
		for (FVector2D& Probe : New.Probes)
		{
			Probe = Building.Centre + Probe.GetRotated(Building.Yaw);
		}
		// The kept paths across it, at once (D305): its tiles change, a walk taking one now would cross it.
		const FBox2D Reach = New.Bounds.ExpandBy(KeptMargin);
		for (auto It = ReusedPaths.CreateIterator(); It; ++It)
		{
			const FReusedPath& Kept = It.Value();
			if (!Reach.Intersect(Kept.Bounds))
			{
				continue;
			}
			Points.Reset();
			if (Kept.Path.IsValid())
			{
				for (const FNavPathPoint& Point : Kept.Path->GetPathPoints())
				{
					Points.Add(FVector2D(Point.Location));
				}
			}
			else
			{
				Points.Add(Kept.From);
				Points.Add(Kept.To);
			}
			if (HOLConstruction::DoesWalkCross(New.Bounds, KeptMargin, Points))
			{
				It.RemoveCurrent();
				++New.DroppedPaths;
			}
		}
		TotalFootprintDroppedPaths += New.DroppedPaths;
	}
	if (NewFootprints.IsEmpty())
	{
		return;
	}
	// Its tiles rebuilt: the navmesh's generator has none left to rebuild there, and every probe is off the navmesh (the
	// change reached the generator and its tiles were rebuilt, asynchronously).
	const ARecastNavMesh* Recast = Cast<const ARecastNavMesh>(NavData);
	const FRecastNavMeshGenerator* Generator = Recast ? static_cast<const FRecastNavMeshGenerator*>(Recast->GetGenerator()) : nullptr;
	const FVector Extent(FootprintProbeExtent, FootprintProbeExtent, 500.);
	for (int32 Index = 0; Index < NewFootprints.Num();)
	{
		FNewFootprint& New = NewFootprints[Index];
		bool bRebuilt = NavSystem && NavData && !(Generator && Generator->HasDirtyTiles(New.Building.Area));
		for (int32 Probe = 0; bRebuilt && Probe < New.Probes.Num(); ++Probe)
		{
			FNavLocation OnNav;
			bRebuilt = !NavSystem->ProjectPointToNavigation(FVector(New.Probes[Probe], New.Building.Area.Min.Z), OnNav, Extent, NavData);
		}
		if (bRebuilt || StepCount - New.SinceStep >= FootprintRebuildSteps)
		{
			New.bRebuilt = bRebuilt;
			ReadyFootprints.Add(MoveTemp(New));
			NewFootprints.RemoveAt(Index);
		}
		else
		{
			++Index;
		}
	}
}

bool UHOLUnitOrderProcessor::IsWayCut(const FHOLMoveOrderFragment& Order, const FVector& Location, const FMassNavMeshCachedPathFragment& CachedPath, const float Radius,
	const FMassEntityHandle Entity)
{
	const FVector2D Here(Location);
	// Its way: from where it is, along what is left of its corridor from the part nearest it (at its place across it), then
	// to its slot; on the final leg, straight to its slot.
	CutWay.Reset();
	CutWay.Add(Here);
	double Across = 0.;
	if (Order.Phase == EHOLMovePhase::Path && CachedPath.Corridor.IsValid() && CachedPath.Corridor->Portals.Num() >= 2)
	{
		const TArray<FNavCorridorPortal>& Portals = CachedPath.Corridor->Portals;
		int32 Next = 1;
		double Nearest = TNumericLimits<double>::Max();
		for (int32 Index = 0; Index + 1 < Portals.Num(); ++Index)
		{
			const double DistanceSquared = FVector2D::DistSquared(Here, FMath::ClosestPointOnSegment2D(Here, FVector2D(Portals[Index].Location), FVector2D(Portals[Index + 1].Location)));
			if (DistanceSquared < Nearest)
			{
				Nearest = DistanceSquared;
				Next = Index + 1;
			}
		}
		for (int32 Index = Next; Index < Portals.Num(); ++Index)
		{
			CutWay.Add(FVector2D(Portals[Index].Location));
		}
		Across = FMath::Abs(Order.Lateral);
	}
	CutWay.Add(FVector2D(Order.Slot));
	const double Clearance = UHOLBuildingSettings::GetBodyClearance();
	for (int32 Index = 0; Index < ReadyFootprints.Num(); ++Index)
	{
		FNewFootprint& Ready = ReadyFootprints[Index];
		// Standing in it (its centre inside): the footprints' guard puts it out by the nearest side (D310), not this check;
		// only the rest of its way counts, from its next point on.
		const bool bInside = HOLConstruction::GetDistance(Ready.Bounds, Here) <= 0.;
		const TConstArrayView<FVector2D> Way = bInside ? TConstArrayView<FVector2D>(CutWay).RightChop(1) : TConstArrayView<FVector2D>(CutWay);
		if (HOLConstruction::DoesWalkCross(Ready.Bounds, Clearance + Radius + Across, Way))
		{
			++Ready.Walkers;
			CutWalkers.Add({ Entity, Order.OrderSerial, Location, Order.Slot, Index, Radius });
			return true;
		}
	}
	return false;
}

void UHOLUnitOrderProcessor::RequestCutPaths(FMassEntityManager& EntityManager, const UNavigationSystemV1* NavSystem, const ANavigationData* NavData)
{
	using namespace UE::HeroesOfLiberty::Orders;
	if (CutWalkers.IsEmpty())
	{
		return;
	}
	const UHOLSimulationSettings* Settings = GetDefault<UHOLSimulationSettings>();
	const double Clearance = UHOLBuildingSettings::GetBodyClearance();
	// A destination in the footprint (a slot of an order given before, a spot by a source or a deposit now under it): moved
	// out along the ray from its middle, a little beyond the navmesh's edge (the slots of a group keep their spread around
	// it), onto the navmesh; failing that, its nearest point. The task of a unit sent there finds another place on arrival
	// (gathering, D309; building).
	for (FCutWalker& Walker : CutWalkers)
	{
		FNewFootprint& Ready = ReadyFootprints[Walker.Footprint];
		if (!NavSystem || !NavData || HOLConstruction::GetDistance(Ready.Bounds, FVector2D(Walker.Slot)) >= Clearance + Walker.Radius)
		{
			continue;
		}
		const FVector2D Out = HOLConstruction::PushOutOfFootprint(Ready.Bounds, Clearance + Walker.Radius + MovedSlotGap, FVector2D(Walker.Slot));
		FNavLocation OnNav;
		if (NavSystem->ProjectPointToNavigation(FVector(Out, Walker.Slot.Z), OnNav, FVector(MovedSlotGap * 2., MovedSlotGap * 2., 500.), NavData)
			|| NavSystem->ProjectPointToNavigation(Walker.Slot, OnNav, FVector(Settings->OrderTargetProjectionExtent), NavData))
		{
			Walker.Slot = OnNav.Location;
			EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Walker.Entity).Slot = OnNav.Location;
			++Ready.MovedSlots;
		}
	}
	// One request per cluster of each order (D286): a group cut by the footprint goes round it together, each one to its
	// own slot after the path.
	// J7c.4, determinism: within an order, by entity (the same handles at every run), not in the chunks' order, which
	// differs between runs for the same state (the clusters, their sums and their units' order follow this one).
	CutWalkers.Sort([](const FCutWalker& A, const FCutWalker& B)
	{
		return A.OrderSerial != B.OrderSerial ? A.OrderSerial < B.OrderSerial : A.Entity.Index < B.Entity.Index;
	});
	TArray<FVector2D> Positions;
	TArray<int32> ClusterOfUnit;
	for (int32 First = 0; First < CutWalkers.Num();)
	{
		int32 End = First + 1;
		while (End < CutWalkers.Num() && CutWalkers[End].OrderSerial == CutWalkers[First].OrderSerial)
		{
			++End;
		}
		Positions.Reset();
		for (int32 Index = First; Index < End; ++Index)
		{
			Positions.Add(FVector2D(CutWalkers[Index].Location));
		}
		const int32 NumClusters = HOLGroupMove::MakeClusters(Positions, HOLGroupMove::ClusterLinkDistance, ClusterOfUnit);
		for (int32 Cluster = 0; Cluster < NumClusters; ++Cluster)
		{
			FPathRequest& Request = PendingPaths.AddDefaulted_GetRef();
			Request.OrderSerial = CutWalkers[First].OrderSerial;
			Request.bForBuilding = true;
			FVector Start = FVector::ZeroVector;
			FVector SlotsCentre = FVector::ZeroVector;
			for (int32 Index = First; Index < End; ++Index)
			{
				if (ClusterOfUnit[Index - First] == Cluster)
				{
					Request.Entities.Add(CutWalkers[Index].Entity);
					Start += CutWalkers[Index].Location;
					SlotsCentre += CutWalkers[Index].Slot;
				}
			}
			Request.Start = Start / Request.Entities.Num();
			SlotsCentre /= Request.Entities.Num();
			// The path to the slot nearest the middle of theirs: a point on the navmesh, as an order's target.
			double Nearest = TNumericLimits<double>::Max();
			for (int32 Index = First; Index < End; ++Index)
			{
				const double Distance = FVector::DistSquared2D(CutWalkers[Index].Slot, SlotsCentre);
				if (ClusterOfUnit[Index - First] == Cluster && Distance < Nearest)
				{
					Nearest = Distance;
					Request.Target = CutWalkers[Index].Slot;
				}
			}
			// Each one's place across the new corridor, to the right of the new march, as for an order (its old place was
			// across a way that no longer goes there).
			const FVector2D Forward = (FVector2D(Request.Target) - FVector2D(Request.Start)).GetSafeNormal();
			const FVector2D Right(-Forward.Y, Forward.X);
			for (int32 Index = First; Index < End; ++Index)
			{
				if (ClusterOfUnit[Index - First] == Cluster)
				{
					const FCutWalker& Walker = CutWalkers[Index];
					const double Lateral = Forward.IsNearlyZero() ? 0. : FVector2D::DotProduct(FVector2D(Walker.Location) - FVector2D(Request.Start), Right);
					const double MaxLateral = FMath::Max(0., Settings->PathCorridorWidth * 0.5 - Walker.Radius);
					EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Walker.Entity).Lateral = static_cast<float>(FMath::Clamp(Lateral, -MaxLateral, MaxLateral));
				}
			}
		}
		First = End;
	}
	CutWalkers.Reset();
}

FNavPathSharedPtr UHOLUnitOrderProcessor::FindPathThroughWays(UWorld& World, UNavigationSystemV1& NavSystem, const ANavigationData& NavData, const FVector& Start,
	const FVector& Target, const FNavPathSharedPtr& Found, const FSharedConstNavQueryFilter& Filter)
{
	return Found.IsValid() && !Found->IsPartial() && Found->GetPathPoints().Num() > 2
		? UE::HeroesOfLiberty::Orders::FindPathThroughWaysImpl(World, NavSystem, NavData, Start, Target, Found, Filter) : Found;
}

bool UHOLUnitOrderProcessor::DoesCrossBuilding(const UWorld& World, const FVector& Start, const FVector& Target, const ANavigationData* NavData,
	const double ExtraMargin)
{
	// Rare (a partial path out of a pocket of the navmesh, a group's straight path): the buildings read from the world.
	const double Margin = UHOLBuildingSettings::GetBodyClearance() + (NavData ? NavData->GetConfig().AgentRadius : 0.f) + ExtraMargin;
	const FVector2D Way[] = { FVector2D(Start), FVector2D(Target) };
	for (FHOLBuildingIterator It(&World); It; ++It)
	{
		if (It->BlocksNavigation() && HOLConstruction::DoesWalkCross(It->GetBodyBounds(), Margin, Way))
		{
			return true;
		}
	}
	return false;
}

bool UHOLUnitOrderProcessor::IsClaimLive(const FMassEntityManager& EntityManager, const FMassEntityHandle Entity, const FIntPoint& Cell)
{
	const FHOLMoveOrderFragment* Order = EntityManager.IsEntityValid(Entity) ? EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Entity) : nullptr;
	return Order && Order->Phase != EHOLMovePhase::None && GetClaimCell(FVector2D(Order->Slot)) == Cell;
}

void UHOLUnitOrderProcessor::ApplyQueuedOrders(FMassEntityManager& EntityManager, UNavigationSystemV1* NavSystem, const ANavigationData* NavData)
{
	using namespace UE::HeroesOfLiberty::Orders;
	// This step's drop-offs and work (D485, L.5b, L.6): the gathering and the builders apply them after this processor.
	DroppingNow.Reset();
	WorkStartedNow.Reset();
	UWorld* World = EntityManager.GetWorld();
	UHOLUnitSubsystem* Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	UHOLCommandSubsystem* Commands = World ? World->GetSubsystem<UHOLCommandSubsystem>() : nullptr;
	if (Units == nullptr || Commands == nullptr)
	{
		return;
	}

	// Shift's moves started at the last step first (J7a.4): this step's new orders come after them, and win.
	TArray<FHOLMoveOrder> Orders;
	Commands->ConsumeMoveOrders(Orders);
	const int32 NumStartedQueued = StartedQueuedMoves.Num();
	if (NumStartedQueued > 0)
	{
		Orders.Insert(MoveTemp(StartedQueuedMoves), 0);
		StartedQueuedMoves.Reset();
	}

	// Claims of units that stood or got another order since: swept every 10 s or so.
	if (++StepsSinceClaimSweep >= 200)
	{
		StepsSinceClaimSweep = 0;
		for (auto It = SlotClaims.CreateIterator(); It; ++It)
		{
			const FIntPoint Cell = It.Key();
			It.Value().RemoveAll([&EntityManager, &Cell](const FMassEntityHandle Entity) { return !IsClaimLive(EntityManager, Entity, Cell); });
			if (It.Value().Num() == 0)
			{
				It.RemoveCurrent();
			}
		}
	}
	const UHOLSimulationSettings* Settings = GetDefault<UHOLSimulationSettings>();
	const float CorridorHalfWidth = Settings->PathCorridorWidth * 0.5f;

	TArray<FMassEntityHandle> Entities;
	TArray<FVector2D> Positions;
	TArray<FVector> Slots;
	TArray<FVector2D> Slots2D;
	TArray<int32> SlotOfUnit;
	TArray<int32> KindOfUnit;
	TArray<int32> ClusterOfUnit;
	TArray<FVector2D> Occupied;
	TArray<FMassNavigationObstacleItem> Nearby;
	TArray<FVector2D> NewPlacesByX;
	const UMassNavigationSubsystem* Navigation = World->GetSubsystem<UMassNavigationSubsystem>();
	const FNavigationObstacleHashGrid2D* ObstacleGrid = Navigation ? &Navigation->GetObstacleGrid() : nullptr;
	TArray<uint32> EntityIds;
	for (int32 OrderIndex = 0; OrderIndex < Orders.Num(); ++OrderIndex)
	{
		const FHOLMoveOrder& Order = Orders[OrderIndex];
		// A unit can be ordered before it is born or after it is gone: it is left out (M4 will keep the orders a
		// player gave to a group that is still being created).
		Entities.Reset();
		EntityIds.Reset();
		Positions.Reset();
		float Radius = 0.f;
		int32 NumRefused = 0; // not its own (D288)
		int32 NumNoBuildingAttack = 0; // on a building, with no building attack (the King, V5.1)
		int32 NumOwnCampTarget = 0; // a target of its own camp (a server's order)
		// An attack (J7b.3, D288): the target must be a unit alive, an enemy of the player who gave it (a client could send
		// any identifier); a server's own order, an enemy of each unit.
		FMassEntityHandle AttackTarget;
		int32 TargetOwner = INDEX_NONE;
		// An ally's unit or building (one camp, FHOLCampTable) is refused as one's own (no attack).
		const FHOLCampTable CampTable = Order.Kind == EHOLOrderKind::Attack || Order.Kind == EHOLOrderKind::AttackBuilding
			? FHOLCampTable::FromWorld(EntityManager.GetWorld()) : FHOLCampTable();
		if (Order.Kind == EHOLOrderKind::Attack)
		{
			AttackTarget = Units->FindEntity(Order.TargetUnitId);
			const FHOLUnitStateFragment* TargetState = EntityManager.IsEntityValid(AttackTarget) ? EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(AttackTarget) : nullptr;
			if (!TargetState || TargetState->CurrentHealth <= 0 || !EntityManager.GetFragmentDataPtr<FHOLCombatFragment>(AttackTarget)
				|| (Order.PlayerIndex != INDEX_NONE && !CampTable.AreHostile(TargetState->OwnerPlayer, Order.PlayerIndex)))
			{
				UE_LOG(LogHOLSimulation, Display, TEXT("Attack order of slot %d on #%u refused: not an enemy unit alive"), Order.PlayerIndex, Order.TargetUnitId);
				continue;
			}
			TargetOwner = TargetState->OwnerPlayer;
		}
		// D345.2b: a building standing (finished or a site with work: a bare foundation is unseen by the enemy), an enemy's.
		else if (Order.Kind == EHOLOrderKind::AttackBuilding)
		{
			const AHOLBuilding* Building = Order.TargetBuilding.Get();
			if (!IsValid(Building) || Building->IsActorBeingDestroyed() || Building->IsFoundation() || Building->GetHealth() <= 0
				|| (Order.PlayerIndex != INDEX_NONE && !CampTable.AreHostile(Building->GetOwnerPlayer(), Order.PlayerIndex)))
			{
				UE_LOG(LogHOLSimulation, Display, TEXT("Attack order of slot %d on a building refused: not an enemy building standing"), Order.PlayerIndex);
				continue;
			}
			TargetOwner = Building->GetOwnerPlayer();
		}
		int32 NumStale = 0;
		for (const uint32 UnitId : Order.UnitIds)
		{
			const FMassEntityHandle Entity = Units->FindEntity(UnitId);
			// A unit Dying (J7b.4) obeys no order.
			if (!EntityManager.IsEntityValid(Entity) || Entities.Contains(Entity)
				|| EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity).CurrentHealth <= 0)
			{
				continue;
			}
			// Only a player's own units obey it (D288): a client could send any identifier.
			if (Order.PlayerIndex != INDEX_NONE && EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity).OwnerPlayer != Order.PlayerIndex)
			{
				++NumRefused;
				continue;
			}
			// A combat walk given before a newer player order (J7b.3): dropped, the newer order kept.
			if (Order.CombatStamp != 0)
			{
				const FHOLCombatFragment* Combat = EntityManager.GetFragmentDataPtr<FHOLCombatFragment>(Entity);
				if (!Combat || Combat->EngageSerial != Order.CombatStamp)
				{
					++NumStale;
					continue;
				}
			}
			// V5.1 (D345): a unit with no building attack (the King) obeys no order on a building; the others of the group do.
			if (Order.Kind == EHOLOrderKind::AttackBuilding && EntityManager.GetConstSharedFragmentDataChecked<FHOLUnitTypeConstants>(Entity).BuildingAttack <= 0)
			{
				++NumNoBuildingAttack;
				continue;
			}
			if (TargetOwner != INDEX_NONE && !CampTable.AreHostile(EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity).OwnerPlayer, TargetOwner))
			{
				++NumOwnCampTarget;
				continue;
			}
			Entities.Add(Entity);
			EntityIds.Add(UnitId);
			Positions.Add(FVector2D(EntityManager.GetFragmentDataChecked<FTransformFragment>(Entity).GetTransform().GetLocation()));
			Radius = FMath::Max(Radius, EntityManager.GetConstSharedFragmentDataChecked<FHOLUnitTypeConstants>(Entity).Radius);
		}
		// Each refusal by its reason (EtapeDefini I): the King refused on a building no longer says "not its own".
		if (NumRefused > 0)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Move order of slot %d: %d units ignored, not its own"), Order.PlayerIndex, NumRefused);
		}
		if (NumNoBuildingAttack > 0)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Attack order of slot %d on a building: %d units ignored, no building attack"), Order.PlayerIndex, NumNoBuildingAttack);
		}
		if (NumOwnCampTarget > 0)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Attack order of slot %d on %s: %d units ignored, a target of their own camp"), Order.PlayerIndex,
				Order.Kind == EHOLOrderKind::AttackBuilding ? TEXT("a building") : *FString::Printf(TEXT("#%u"), Order.TargetUnitId), NumOwnCampTarget);
		}
		if (NumStale > 0)
		{
			++TotalStaleCombatWalks;
			UE_LOG(LogHOLSimulation, Verbose, TEXT("Combat walk dropped: a newer order was given"));
		}
		// ELROND-2205: hypothesis "the order is applied to no unit" (a rally order: units asked vs units found alive).
		if (Order.bRally)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("CrusadeMarch[apply]: rally move order of slot %d, kind %d, %d units asked, %d found, to (%.0f, %.0f)"),
				Order.PlayerIndex, static_cast<int32>(Order.Kind), Order.UnitIds.Num(), Entities.Num(), Order.Target.X, Order.Target.Y);
		}
		if (Entities.Num() == 0)
		{
			continue;
		}
		// A drop-off (D485, EtapeDefini L.5b): at one of the player's deposits (finished, taking deliveries); not one any more
		// (gone, lost, ruined): a move to the point clicked.
		AHOLBuilding* DropOffBuilding = nullptr;
		const FHOLBuildingTypeRow* DropOffType = nullptr;
		if (Order.Kind == EHOLOrderKind::DropOff)
		{
			AHOLBuilding* Building = Order.TargetBuilding.Get();
			DropOffType = IsValid(Building) && !Building->IsActorBeingDestroyed() ? Building->GetType() : nullptr;
			if (DropOffType && !DropOffType->Accepts.IsEmpty() && !Building->NeedsBuilders() && Building->TakesDeliveries()
				&& (Order.PlayerIndex == INDEX_NONE || Building->GetOwnerPlayer() == Order.PlayerIndex))
			{
				DropOffBuilding = Building;
			}
			else
			{
				UE_LOG(LogHOLSimulation, Display, TEXT("Drop-off order of slot %d: the building takes no deliveries of this slot, %d units walk to (%.0f, %.0f)"),
					Order.PlayerIndex, Entities.Num(), Order.Target.X, Order.Target.Y);
				Orders[OrderIndex].Kind = EHOLOrderKind::Move;
				Orders[OrderIndex].TargetBuilding.Reset();
			}
		}
		// A source or a site with Shift (EtapeDefini L.6): the workers' Shift order to the gathering or the builders, through
		// this queue so that it waits for their walks (the user's 2nd trial: Shift + Pa then Shift + a tree went to the tree at
		// once, Pa dropped).
		const bool bWorkOrder = Order.Kind == EHOLOrderKind::Gather || Order.Kind == EHOLOrderKind::Build;
		// With Shift, a builder with a queue of work gets the unload (or the source, the site) at the end of that queue (L.3,
		// the user's trial of build:dropoffshift), as does a unit given work earlier in this pass (Shift + a site then Shift +
		// a tree at once); the other units get it in their queue of moves, below.
		if ((DropOffBuilding || bWorkOrder) && Order.bQueue && !Order.bFromTask)
		{
			TArray<uint32> Builders;
			for (int32 Unit = Entities.Num() - 1; Unit >= 0; --Unit)
			{
				const FHOLBuildFragment* Build = EntityManager.GetFragmentDataPtr<FHOLBuildFragment>(Entities[Unit]);
				// Not one with moves queued after its work (EtapeDefini M.1): this one comes after them, in its queue of moves.
				if (((Build && Build->IsBuilding()) || WorkStartedNow.Contains(EntityIds[Unit])) && !MoveQueueOfUnit.Contains(EntityIds[Unit]))
				{
					Builders.Insert(EntityIds[Unit], 0);
					Entities.RemoveAt(Unit);
					EntityIds.RemoveAt(Unit);
					Positions.RemoveAt(Unit);
				}
			}
			if (!Builders.IsEmpty())
			{
				if (DropOffBuilding)
				{
					UE_LOG(LogHOLSimulation, Display, TEXT("Drop-off order of slot %d: %d builders queue an unload at %s (%.0f, %.0f)"), Order.PlayerIndex,
						Builders.Num(), *DropOffBuilding->GetTypeName().ToString(), DropOffBuilding->GetActorLocation().X, DropOffBuilding->GetActorLocation().Y);
				}
				else
				{
					UE_LOG(LogHOLSimulation, Display, TEXT("%s order of slot %d: %d builders queue it in their queue of work (%.0f, %.0f)"),
						Order.Kind == EHOLOrderKind::Gather ? TEXT("Gather") : TEXT("Build"), Order.PlayerIndex, Builders.Num(), Order.Target.X, Order.Target.Y);
				}
				// Their chain drawn as a player's order's (D328).
				IssueToWorkQueue(*Commands, Order, Builders);
			}
			if (Entities.Num() == 0)
			{
				continue;
			}
		}
		// Shift (J7a.4): while one of its units still walks a player's move (or waits for queued ones), the whole move
		// waits in their queues; its places are made when it starts. None walking: it goes at once.
		if (Order.bQueue && !Order.bFromTask)
		{
			bool bAnyWalking = false;
			for (int32 Unit = 0; Unit < Entities.Num() && !bAnyWalking; ++Unit)
			{
				const FHOLMoveOrderFragment& Move = EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Entities[Unit]);
				const FHOLUnitStateFragment& State = EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entities[Unit]);
				const FHOLGatherFragment* Gather = EntityManager.GetFragmentDataPtr<FHOLGatherFragment>(Entities[Unit]);
				const FHOLBuildFragment* Build = EntityManager.GetFragmentDataPtr<FHOLBuildFragment>(Entities[Unit]);
				const bool bOnTask = (Gather && Gather->IsGathering()) || (Build && Build->IsBuilding());
				const FHOLCombatFragment* Combat = EntityManager.GetFragmentDataPtr<FHOLCombatFragment>(Entities[Unit]);
				// A unit on its way to unload by its player's order (D485, L.5b) counts as walking: the move waits for the unload
				// (not a builder's unload from its queue of work: its queue of moves would be forgotten, StartQueuedMoves).
				// A unit with a queue of work counts as walking too (EtapeDefini M.1, the user's 3rd trial of L: Shift + a site then
				// Shift + the ground walked away from the site, or forgot the move): the move waits for its work.
				bAnyWalking = MoveQueueOfUnit.Contains(EntityIds[Unit]) || (Combat && (Combat->bOrderedTarget || Combat->OrderedBuilding.IsValid()))
					|| (!bOnTask && State.Activity == EHOLUnitActivity::Moving && Move.Phase != EHOLMovePhase::None && !Move.PlaceHold.bReturning)
					|| (Gather && Gather->IsDroppingOff() && !(Build && Build->IsBuilding())) || DroppingNow.Contains(EntityIds[Unit])
					|| WorkStartedNow.Contains(EntityIds[Unit]) || (Build && Build->IsBuilding());
			}
			if (bAnyWalking)
			{
				// Its queue of work first (M.1): the builders' step leaves it idle once that is done, and StartQueuedMoves keeps
				// its queue of moves until then.
				for (int32 Unit = 0; Unit < Entities.Num(); ++Unit)
				{
					FHOLBuildFragment* Build = EntityManager.GetFragmentDataPtr<FHOLBuildFragment>(Entities[Unit]);
					if (Build && (Build->IsBuilding() || WorkStartedNow.Contains(EntityIds[Unit])))
					{
						Build->bMovesAfter = true;
					}
				}
				// Chains (D328): a unit's first queued move keeps its current action as the head of its chain.
				for (int32 Unit = 0; Unit < Entities.Num(); ++Unit)
				{
					const uint32 UnitId = EntityIds[Unit];
					if (MoveQueueOfUnit.Contains(UnitId) || ChainHeadOfUnit.Contains(UnitId))
					{
						continue;
					}
					const FHOLMoveOrderFragment& Move = EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Entities[Unit]);
					const FHOLCombatFragment* Combat = EntityManager.GetFragmentDataPtr<FHOLCombatFragment>(Entities[Unit]);
					const FHOLUnitStateFragment* TargetState = Combat && Combat->bOrderedTarget && EntityManager.IsEntityValid(Combat->Target)
						? EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(Combat->Target) : nullptr;
					const HOLOrderChain::FStep* OrderStep = Move.Phase != EHOLMovePhase::None && !Move.PlaceHold.bReturning ? OrderSteps.Find(Move.OrderSerial) : nullptr;
					const FHOLGatherFragment* Gather = EntityManager.GetFragmentDataPtr<FHOLGatherFragment>(Entities[Unit]);
					if (Gather && Gather->IsDroppingOff())
					{
						// D485: its unload first (blue, to the deposit).
						const AHOLBuilding* Deposit = Gather->DepositTarget.Get();
						ChainHeadOfUnit.Add(UnitId, {HOLOrderChain::FStep::MakeDeposit(Deposit ? Deposit->GetUniqueID() : 0u), StepCount});
					}
					else if (TargetState)
					{
						ChainHeadOfUnit.Add(UnitId, {HOLOrderChain::FStep::MakeAttack(TargetState->UnitId), StepCount});
					}
					else if (const AHOLBuilding* Ordered = Combat ? Combat->OrderedBuilding.Get() : nullptr)
					{
						ChainHeadOfUnit.Add(UnitId, {HOLOrderChain::FStep::MakeAttackBuilding(Ordered->GetUniqueID()), StepCount});
					}
					else if (OrderStep)
					{
						ChainHeadOfUnit.Add(UnitId, {*OrderStep, StepCount});
					}
				}
				const uint32 QueuedId = NextQueuedMoveId++;
				FQueuedMove& Queued = QueuedMoves.Add(QueuedId);
				Queued.Order = Order;
				Queued.Order.bQueue = false;
				Queued.Members = EntityIds;
				for (const uint32 UnitId : EntityIds)
				{
					MoveQueueOfUnit.FindOrAdd(UnitId).Add(QueuedId);
				}
				if (Order.Kind == EHOLOrderKind::AttackBuilding)
				{
					const AHOLBuilding* Building = Order.TargetBuilding.Get();
					UE_LOG(LogHOLSimulation, Display, TEXT("Attack order of slot %d queued (Shift) for %d units on building %s of slot %d"), Order.PlayerIndex,
						EntityIds.Num(), Building ? *Building->GetTypeName().ToString() : TEXT("?"), Building ? Building->GetOwnerPlayer() : -1);
				}
				else if (Order.Kind == EHOLOrderKind::DropOff)
				{
					UE_LOG(LogHOLSimulation, Display, TEXT("Drop-off order of slot %d queued (Shift) for %d units at %s (%.0f, %.0f)"), Order.PlayerIndex,
						EntityIds.Num(), *DropOffBuilding->GetTypeName().ToString(), DropOffBuilding->GetActorLocation().X, DropOffBuilding->GetActorLocation().Y);
				}
				else if (Order.Kind == EHOLOrderKind::Gather)
				{
					UE_LOG(LogHOLSimulation, Display, TEXT("Gather order of slot %d queued (Shift) for %d units on source %d (%.0f, %.0f)"), Order.PlayerIndex,
						EntityIds.Num(), Order.SourceIndex, Order.Target.X, Order.Target.Y);
				}
				else if (Order.Kind == EHOLOrderKind::Build)
				{
					const AHOLBuilding* Site = Order.TargetBuilding.Get();
					UE_LOG(LogHOLSimulation, Display, TEXT("Build order of slot %d queued (Shift) for %d units on %s (%.0f, %.0f)"), Order.PlayerIndex,
						EntityIds.Num(), Site ? *Site->GetTypeName().ToString() : TEXT("(gone)"), Order.Target.X, Order.Target.Y);
				}
				else
				{
					UE_LOG(LogHOLSimulation, Display, TEXT("Move order of slot %d queued (Shift) for %d units to (%.0f, %.0f)"), Order.PlayerIndex,
						EntityIds.Num(), Order.Target.X, Order.Target.Y);
				}
				continue;
			}
		}
		// Any other order forgets the units' queued moves (J7a.4); a queued move that starts keeps those after it.
		if (OrderIndex >= NumStartedQueued && !Order.bFromTask && (!MoveQueueOfUnit.IsEmpty() || !ChainHeadOfUnit.IsEmpty()))
		{
			for (const uint32 UnitId : EntityIds)
			{
				ForgetMoveQueue(UnitId);
			}
		}
		// A source or a site applied (L.6: at once, nothing before it, or its turn come in the queue): no walk of its own, the
		// gathering or the builders take the units after this processor.
		if (bWorkOrder)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("%s order of slot %d applied for %d units (%.0f, %.0f)%s"), Order.Kind == EHOLOrderKind::Gather ? TEXT("Gather") : TEXT("Build"),
				Order.PlayerIndex, EntityIds.Num(), Order.Target.X, Order.Target.Y, OrderIndex < NumStartedQueued ? TEXT(", its turn come") : TEXT(""));
			ApplyWorkOrder(EntityManager, *Units, *Commands, Order, EntityIds);
			continue;
		}
		// A drop-off applied (D485, L.5b: at once, or its turn come in the queue): the units carrying a resource the deposit
		// takes unload there (the gathering, after this processor in the same step), then stand idle or go on with their
		// queue; the others walk to the point clicked, as a move.
		if (DropOffBuilding && Order.Kind == EHOLOrderKind::DropOff)
		{
			TArray<uint32> Carriers;
			for (int32 Unit = Entities.Num() - 1; Unit >= 0; --Unit)
			{
				const FHOLGatherFragment* Gather = EntityManager.GetFragmentDataPtr<FHOLGatherFragment>(Entities[Unit]);
				if (Gather && Gather->Load.Amount > 0 && DropOffType->Accepts.Contains(Gather->Load.Resource))
				{
					// A player's order prevails over the fight (as a move's, J7b.2).
					if (FHOLCombatFragment* Combat = EntityManager.GetFragmentDataPtr<FHOLCombatFragment>(Entities[Unit]))
					{
						Combat->Disengage();
						Combat->Mode = EHOLCombatMode::Normal;
					}
					Carriers.Insert(EntityIds[Unit], 0);
					Entities.RemoveAt(Unit);
					EntityIds.RemoveAt(Unit);
					Positions.RemoveAt(Unit);
				}
			}
			UE_LOG(LogHOLSimulation, Display, TEXT("Drop-off order of slot %d: %d units unload at %s (%.0f, %.0f), %d walk to (%.0f, %.0f)"), Order.PlayerIndex,
				Carriers.Num(), *DropOffBuilding->GetTypeName().ToString(), DropOffBuilding->GetActorLocation().X, DropOffBuilding->GetActorLocation().Y,
				Entities.Num(), Order.Target.X, Order.Target.Y);
			if (!Carriers.IsEmpty())
			{
				// Chains (D328): blue to the deposit until unloaded (StartQueuedMoves keeps it while they drop off).
				if (Order.bChain)
				{
					for (const uint32 UnitId : Carriers)
					{
						ChainHeadOfUnit.Add(UnitId, {HOLOrderChain::FStep::MakeDeposit(DropOffBuilding->GetUniqueID()), StepCount});
					}
				}
				Commands->IssueDropOffOrder(Carriers, DropOffBuilding, Order.PlayerIndex, /*bQueue*/ false);
				DroppingNow.Append(Carriers);
			}
			Orders[OrderIndex].Kind = EHOLOrderKind::Move;
			Orders[OrderIndex].TargetBuilding.Reset();
			if (Entities.Num() == 0)
			{
				continue;
			}
			// The walkers of a queued one started: their step is now a move (a new one's is made below).
			if (Order.bChain && OrderIndex < NumStartedQueued)
			{
				for (const uint32 UnitId : EntityIds)
				{
					ChainHeadOfUnit.Add(UnitId, {MakeChainStep(Order), StepCount});
				}
			}
		}
		// Chains (D328, the user's trial of J7b.5b): a player's order without Shift (or with Shift, nothing before it) has its
		// chain too, its one step, until it is over (StartQueuedMoves). Only a player's orders: the server's own (tasks,
		// rally points, stress tests) cost nothing here.
		if (Order.bChain && OrderIndex >= NumStartedQueued && !Order.bFromTask
			&& (Order.Kind == EHOLOrderKind::Move || Order.Kind == EHOLOrderKind::AttackMove || Order.Kind == EHOLOrderKind::Attack
				|| Order.Kind == EHOLOrderKind::AttackBuilding))
		{
			const HOLOrderChain::FStep Step = MakeChainStep(Order);
			for (const uint32 UnitId : EntityIds)
			{
				ChainHeadOfUnit.Add(UnitId, {Step, StepCount});
			}
		}
		// Palier3InProgress.md G6 d: the Mount / Dismount button leaves its note on the deploy fragment of the units that carry one (the others
		// ignore it); UHOLDeployProcessor decides it (HOLDeploy::Toggle) in this step. Pressed on an engine that is deploying or deployed, it
		// also drops the engine's ordered target, so that the target does not deploy it again as soon as it is packed.
		if (Order.Kind == EHOLOrderKind::ToggleDeploy)
		{
			for (const FMassEntityHandle Entity : Entities)
			{
				FHOLDeployFragment* Deploy = EntityManager.GetFragmentDataPtr<FHOLDeployFragment>(Entity);
				if (!Deploy)
				{
					continue;
				}
				Deploy->PendingOrder = 3;
				const uint8 Phase = Deploy->Phase;
				// Retours/E-deploy.md: pressed on a packed engine that still walks (a march not over, a stalled walk), it stands where it is
				// to deploy; otherwise UHOLDeployProcessor reads the walk left over as a new march order and cancels the deploying at once.
				// D939: the press erases the order in progress in EVERY phase, like a Stop (D882): a walk held by the packing (a march given to a deployed
				// engine, D861 b) must not carry the engine to the old target once it is packed; the engine stays where it is.
				Deploy->bWalkHeld = 0;
				Deploy->bMarching = 0;
				if (World)
				{
					if (FHOLMoveOrderFragment* MoveOrder = EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Entity);
						MoveOrder && MoveOrder->Phase != EHOLMovePhase::None)
					{
						if (FMassMoveTargetFragment* MoveTarget = EntityManager.GetFragmentDataPtr<FMassMoveTargetFragment>(Entity))
						{
							if (const FTransformFragment* Transform = EntityManager.GetFragmentDataPtr<FTransformFragment>(Entity))
							{
								MoveTarget->Center = Transform->GetTransform().GetLocation();
							}
							MoveTarget->DistanceToGoal = 0.f;
							MoveTarget->CreateNewAction(EMassMovementAction::Stand, *World);
						}
						if (FMassDesiredMovementFragment* Movement = EntityManager.GetFragmentDataPtr<FMassDesiredMovementFragment>(Entity))
						{
							Movement->DesiredVelocity = FVector::ZeroVector;
						}
						MoveOrder->Phase = EHOLMovePhase::None;
						MoveOrder->OrderSerial = 0;
						MoveOrder->bFormation = false;
						MoveOrder->MarchSpeed = 0.f;
						MoveOrder->PlaceHold.Clear();
						MoveOrder->bFacesFront = false;
						MoveOrder->bReforming = false;
						MoveOrder->bStraggler = false;
						MoveOrder->MarchDirection = FVector2f::ZeroVector;
						if (FHOLUnitStateFragment* UnitState = EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(Entity))
						{
							UnitState->Activity = EHOLUnitActivity::Idle;
						}
					}
				}
				if (FHOLCombatFragment* Combat = EntityManager.GetFragmentDataPtr<FHOLCombatFragment>(Entity);
					Combat && Phase != static_cast<uint8>(HOLDeploy::EPhase::Packed))
				{
					Combat->Disengage();
				}
			}
			continue;
		}
		// The combat orders without a walk of their own (J7b.3): the units stand where they are, their task and fight
		// forgotten; an attack's walk to its target is the combat's approach (UHOLCombatProcessor, the same step).
		if (Order.Kind == EHOLOrderKind::Attack || Order.Kind == EHOLOrderKind::Stop || Order.Kind == EHOLOrderKind::Hold
			|| Order.Kind == EHOLOrderKind::AttackBuilding)
		{
			ApplyCombatOrder(EntityManager, *World, Order, Entities, AttackTarget);
			continue;
		}
		const uint32 OrderSerial = NextOrderSerial++;
		// Chains (D328): the step of each player order, by its serial (one entry per order), the recent ones only.
		if (!Order.bFromTask)
		{
			OrderSteps.Add(OrderSerial, MakeChainStep(Order));
			if (OrderSteps.Num() > 256)
			{
				for (auto It = OrderSteps.CreateIterator(); It; ++It)
				{
					if (OrderSerial - It.Key() > 128)
					{
						It.RemoveCurrent();
					}
				}
			}
		}

		// Slots (D287): one unit goes to the target itself; a group to a honeycomb oriented along the march.
		FVector2D Centre = FVector2D::ZeroVector;
		for (const FVector2D& Position : Positions)
		{
			Centre += Position;
		}
		Centre /= Positions.Num();
		// A task's walk of one unit (J5: a gatherer's spot, chosen free and on the navmesh by its gathering): the target
		// is its slot, no slot to look for (S7: the slot search was most of the orders' cost).
		const bool bTaskSpot = Order.bFromTask && Entities.Num() == 1;
		// Standing units outside the order around the target: their places are taken.
		Occupied.Reset();
		if (ObstacleGrid && !bTaskSpot)
		{
			const double Reach = 2. * Radius * HOLGroupMove::SlotSpacingInDiameters * (FMath::Sqrt(Entities.Num() * 1.4 + 6.) + 1.);
			Nearby.Reset();
			ObstacleGrid->Query(FBox(Order.Target - FVector(Reach, Reach, 1000.), Order.Target + FVector(Reach, Reach, 1000.)), Nearby);
			for (const FMassNavigationObstacleItem& Item : Nearby)
			{
				const FHOLUnitStateFragment* State = EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(Item.Entity);
				if (State && State->Activity == EHOLUnitActivity::Idle && !Entities.Contains(Item.Entity))
				{
					Occupied.Add(FVector2D(EntityManager.GetFragmentDataChecked<FTransformFragment>(Item.Entity).GetTransform().GetLocation()));
				}
			}
			// And the slots already given to units on their way there.
			const FIntPoint MinCell = GetClaimCell(FVector2D(Order.Target) - FVector2D(Reach));
			const FIntPoint MaxCell = GetClaimCell(FVector2D(Order.Target) + FVector2D(Reach));
			for (int32 X = MinCell.X; X <= MaxCell.X; ++X)
			{
				for (int32 Y = MinCell.Y; Y <= MaxCell.Y; ++Y)
				{
					const FIntPoint Cell(X, Y);
					TArray<FMassEntityHandle>* Claims = SlotClaims.Find(Cell);
					if (!Claims)
					{
						continue;
					}
					Claims->RemoveAll([&EntityManager, &Cell](const FMassEntityHandle Entity) { return !IsClaimLive(EntityManager, Entity, Cell); });
					for (const FMassEntityHandle Entity : *Claims)
					{
						if (!Entities.Contains(Entity))
						{
							Occupied.Add(FVector2D(EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Entity).Slot));
						}
					}
				}
			}
		}
		Slots.Reset();
		// A group's order on the ground: in rows across the march (J7a.4, J7-Q3), the target in the middle of the front
		// row, for every group, Peasants included (the tasks' walks are one unit each: their spots stay theirs, D309,
		// D312). One unit: the nearest free slot of D287.
		const bool bFormation = !bTaskSpot && !Order.bFromTask && Entities.Num() > 1;
		float FrontYaw = 0.f;
		// What the block march (J7a.4) needs of the formation: its facing, gaps, width and kinds.
		FVector2D Forward(1., 0.);
		double ColumnSpacing = 0.;
		double RowSpacing = 0.;
		int32 FrontWidth = 0;
		bool bPeasantsOnly = true;
		if (bFormation)
		{
			// A right-button drag (J7a.4, the user's 2nd trial): an arrow from the target, facing along it; else towards the target.
			const bool bFront = !Order.FrontLine.IsNearlyZero();
			Forward = FVector2D(Order.Target) - Centre;
			Forward = bFront ? HOLFormation::GetFrontFacing(Order.FrontLine)
				: Forward.IsNearlyZero() ? FVector2D(1., 0.) : Forward.GetSafeNormal();
			FrontYaw = static_cast<float>(FMath::RadiansToDegrees(FMath::Atan2(Forward.Y, Forward.X)));
			KindOfUnit.Reset();
			for (const FMassEntityHandle Entity : Entities)
			{
				const int32 Priority = GetFormationPriority(EntityManager.GetConstSharedFragmentDataChecked<FHOLUnitTypeConstants>(Entity));
				KindOfUnit.Add(Priority);
				bPeasantsOnly &= Priority == HOLFormation::PeasantRowPriority;
			}
			ColumnSpacing = 2. * Radius * HOLFormation::ColumnSpacingInDiameters;
			RowSpacing = 2. * Radius * HOLFormation::RowSpacingInDiameters;
			// Ctrl + drag (the user's 1st trial): its width too; a plain drag keeps the default rows, turned to face across it.
			FrontWidth = bFront && Order.bFrontWidth ? HOLFormation::GetFrontWidth(Order.FrontLine.Size(), ColumnSpacing, Entities.Num()) : 0;
			HOLFormation::PlaceGroup(Positions, KindOfUnit, bPeasantsOnly, FVector2D(Order.Target), Forward, ColumnSpacing, RowSpacing,
				[&](const FVector2D& Place) { return IsFormationPlaceFree(Order.Target, Place, ColumnSpacing, NavSystem, NavData); },
				[&](const FVector2D& Place)
				{
					const FVector OnNav = ProjectFormationPlace(Order.Target, Place, ColumnSpacing, NavSystem, NavData);
					Slots.Add(OnNav);
					return FVector2D(OnNav);
				}, Slots2D, SlotOfUnit, FrontWidth);
		}
		else
		{
			if (!bTaskSpot)
			{
				MakeOrderSlots(Order.Target, FVector2D(Order.Target) - Centre, Entities.Num(), Radius, NavSystem, NavData, Occupied, Slots);
			}
			if (Slots.Num() == 0)
			{
				Slots.Add(Order.Target);
			}
			Slots2D.Reset();
			for (const FVector& Slot : Slots)
			{
				Slots2D.Add(FVector2D(Slot));
			}
			HOLGroupMove::AssignSlots(Positions, Slots2D, SlotOfUnit);
		}

		// A group in formation marches at its slowest unit's speed (J7a.4, J7-Q3).
		float Slowest = 0.f;
		if (bFormation)
		{
			Slowest = TNumericLimits<float>::Max();
			for (const FMassEntityHandle Entity : Entities)
			{
				Slowest = FMath::Min(Slowest, EntityManager.GetConstSharedFragmentDataChecked<FHOLUnitTypeConstants>(Entity).Speed);
			}
		}

		// Clusters (D286): one path each, from their centre.
		const int32 NumClusters = HOLGroupMove::MakeClusters(Positions, HOLGroupMove::ClusterLinkDistance, ClusterOfUnit);
		const int32 FirstRequest = PendingPaths.Num();
		for (int32 Cluster = 0; Cluster < NumClusters; ++Cluster)
		{
			FPathRequest& Request = PendingPaths.AddDefaulted_GetRef();
			Request.OrderSerial = OrderSerial;
			Request.Target = Order.Target;
			Request.bReusable = bTaskSpot;
		}
		TArray<FVector> ClusterSums;
		ClusterSums.Init(FVector::ZeroVector, NumClusters);
		for (int32 Unit = 0; Unit < Entities.Num(); ++Unit)
		{
			PendingPaths[FirstRequest + ClusterOfUnit[Unit]].Entities.Add(Entities[Unit]);
			ClusterSums[ClusterOfUnit[Unit]] += EntityManager.GetFragmentDataChecked<FTransformFragment>(Entities[Unit]).GetTransform().GetLocation();
		}
		for (int32 Cluster = 0; Cluster < NumClusters; ++Cluster)
		{
			FPathRequest& Request = PendingPaths[FirstRequest + Cluster];
			Request.Start = ClusterSums[Cluster] / Request.Entities.Num();
		}

		for (int32 Unit = 0; Unit < Entities.Num(); ++Unit)
		{
			const FMassEntityHandle Entity = Entities[Unit];
			const FPathRequest& Request = PendingPaths[FirstRequest + ClusterOfUnit[Unit]];
			// Its sideways place in its cluster, to the right of the cluster's march, within the corridor.
			const FVector2D ClusterForward = (FVector2D(Request.Target) - FVector2D(Request.Start)).GetSafeNormal();
			const FVector2D Right(-ClusterForward.Y, ClusterForward.X);
			const double Lateral = ClusterForward.IsNearlyZero() ? 0. : FVector2D::DotProduct(Positions[Unit] - FVector2D(Request.Start), Right);

			FHOLMoveOrderFragment& MoveOrder = EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Entity);
			MoveOrder.OrderSerial = OrderSerial;
			// A player's order ends the unit's gathering, its load kept (D296); a walk its gathering gave it does not.
			FHOLGatherFragment* Gather = Order.bFromTask ? nullptr : EntityManager.GetFragmentDataPtr<FHOLGatherFragment>(Entity);
			if (Gather && Gather->IsGathering())
			{
				Gather->Phase = EHOLGatherPhase::None;
				Gather->SourceIndex = INDEX_NONE;
				Gather->bWalkIssued = false;
			}
			// And its building, its queue of sites forgotten (J6a.4, D312).
			if (FHOLBuildFragment* Build = Order.bFromTask ? nullptr : EntityManager.GetFragmentDataPtr<FHOLBuildFragment>(Entity))
			{
				Build->Clear();
			}
			// And its fight (J7b.2): a player's order, a queued one when it starts included, prevails over the melee; the
			// combat processor, after this one in the step, sees it walking an order and takes on nobody until it is done.
			FHOLCombatFragment* Combat = Order.bFromTask ? nullptr : EntityManager.GetFragmentDataPtr<FHOLCombatFragment>(Entity);
			MoveOrder.Slot = SlotOfUnit[Unit] != INDEX_NONE ? Slots[SlotOfUnit[Unit]] : Order.Target;
			if (LogSlots != 0)
			{
				UE_LOG(LogHOLSimulation, Display, TEXT("Order.Slot: unit #%u of slot %d, group index %d, slot place (%.0f, %.0f) %s, order target (%.0f, %.0f)"),
					Units ? Units->FindUnitId(Entity) : 0u, Order.PlayerIndex, SlotOfUnit[Unit], MoveOrder.Slot.X, MoveOrder.Slot.Y,
					SlotOfUnit[Unit] != INDEX_NONE ? TEXT("from the formation") : TEXT("= the target (no slot)"), Order.Target.X, Order.Target.Y);
			}
			if (Combat)
			{
				// Any move lets a hold go (J7b.3); an attack-move's units remember their slot, walked on to after a fight.
				Combat->Disengage();
				// V5.3: the King (riposte only) is given a plain move by an attack-move: it seeks nobody on its way.
				const bool bRiposteOnly = EntityManager.GetConstSharedFragmentDataChecked<FHOLUnitTypeConstants>(Entity).bRipostes
					&& EntityManager.GetConstSharedFragmentDataChecked<FHOLUnitTypeConstants>(Entity).AggressionRadius <= 0.f;
				Combat->Mode = Order.Kind == EHOLOrderKind::AttackMove && !bRiposteOnly ? EHOLCombatMode::AttackMove : EHOLCombatMode::Normal;
				Combat->AttackMoveGoal = MoveOrder.Slot;
			}
			MoveOrder.Lateral = static_cast<float>(FMath::Clamp(Lateral, -(double)CorridorHalfWidth + Radius, (double)CorridorHalfWidth - Radius));
			MoveOrder.Phase = EHOLMovePhase::WaitingPath;
			// D877 (ELROND-1121sb risk): a player's walk (not the server's tasks, not the combat's approach) is noted on the engine's deploy fragment at the order's EMISSION, so that a very short march, closed in the same step, still ends in the auto-mount (UHOLDeployProcessor reads bMarching).
			if (Combat && Order.Kind == EHOLOrderKind::Move)
			{
				if (FHOLDeployFragment* MarchDeploy = EntityManager.GetFragmentDataPtr<FHOLDeployFragment>(Entity))
				{
					MarchDeploy->bMarching = 1;
				}
			}
			MoveOrder.bShortOfSlot = false;
			// A new order lets its formation place go; a group's formation move gives it a new one (J7a.4).
			MoveOrder.bFormation = bFormation;
			MoveOrder.MarchSpeed = Slowest;
			MoveOrder.PaceCap = 0.f;
			MoveOrder.PlaceHold.Clear();
			MoveOrder.FrontYaw = FrontYaw;
			MoveOrder.bFacesFront = false;
			MoveOrder.bReforming = false;
			MoveOrder.bStraggler = false;
			MoveOrder.RowKind = 0;
			MoveOrder.BlockIndex = 0;
			MoveOrder.MarchDirection = FVector2f::ZeroVector;
			SlotClaims.FindOrAdd(GetClaimCell(FVector2D(MoveOrder.Slot))).AddUnique(Entity);
			// Moving from now on: the unit keeps its current walk until its path comes (S2 orders only idle units).
			EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity).Activity = EHOLUnitActivity::Moving;
		}

		// The newest order wins (MV.4, formation in place, the user's choice A): a friend left out of this formation order
		// whose held place lies within two bodies of a new place lets it go; pushed aside by the newcomer, it stays there
		// instead of walking back in turn with it (each decision reads only the new places: the same in any order).
		if (bFormation && ObstacleGrid && Slots.Num() > 0)
		{
			NewPlacesByX.Reset();
			FBox Bounds(ForceInit);
			for (const FVector& Slot : Slots)
			{
				NewPlacesByX.Add(FVector2D(Slot));
				Bounds += Slot;
			}
			NewPlacesByX.Sort([](const FVector2D& A, const FVector2D& B) { return A.X < B.X; });
			const uint8 Owner = EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entities[0]).OwnerPlayer;
			// A friend pushed off its place stands a few bodies from it at most (it walks back, or lets it go).
			const double Margin = 6. * Radius + 300.;
			Nearby.Reset();
			ObstacleGrid->Query(Bounds.ExpandBy(FVector(Margin, Margin, 1000.)), Nearby);
			for (const FMassNavigationObstacleItem& Item : Nearby)
			{
				FHOLMoveOrderFragment* Friend = EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Item.Entity);
				const FHOLUnitStateFragment* FriendState = EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(Item.Entity);
				if (!Friend || !FriendState || !Friend->PlaceHold.bHeld || FriendState->OwnerPlayer != Owner || Entities.Contains(Item.Entity))
				{
					continue;
				}
				const double RadiusSum = Radius + EntityManager.GetConstSharedFragmentDataChecked<FHOLUnitTypeConstants>(Item.Entity).Radius;
				if (HOLFormation::ShouldYieldHeldPlace(FVector2D(Friend->Slot), NewPlacesByX, RadiusSum))
				{
					Friend->PlaceHold.Clear();
				}
			}
		}

		// A group's move in formation far enough: a block march (J7a.4, the user's 1st trial, as in AoE4) instead of the
		// clusters' paths. Peasants alone walk straight to their places (no form-up: workers, not a troop).
		if (bFormation && BlockMarch != 0 && !bPeasantsOnly)
		{
			StartBlockMarch(EntityManager, *World, NavSystem, NavData, OrderSerial, Entities, Positions, KindOfUnit, bPeasantsOnly, FVector2D(Order.Target),
				Forward, ColumnSpacing, RowSpacing, FrontWidth, Slots, Slowest, FirstRequest, NumClusters);
		}
	}
}

void UHOLUnitOrderProcessor::StartBlockMarch(FMassEntityManager& EntityManager, UWorld& World, UNavigationSystemV1* NavSystem, const ANavigationData* NavData,
	const uint32 OrderSerial, TConstArrayView<FMassEntityHandle> Entities, TConstArrayView<FVector2D> Positions, TConstArrayView<int32> KindOfUnit,
	const bool bPeasantsOnly, const FVector2D& Target, const FVector2D& Forward, const double ColumnSpacing, const double RowSpacing, const int32 FrontWidth,
	TConstArrayView<FVector> Places, const float Pace, const int32 FirstRequest, const int32 NumClusters)
{
	using namespace UE::HeroesOfLiberty::Orders;
	const int32 Num = Entities.Num();
	if (Num < 2 || Places.Num() == 0)
	{
		return;
	}
	// Where the block ends: the middle of its arrival places; how big it is: its larger side there, plus a row.
	FVector EndCentre = FVector::ZeroVector;
	for (const FVector& Place : Places)
	{
		EndCentre += Place;
	}
	EndCentre /= Places.Num();
	FVector2D Min(TNumericLimits<double>::Max()), Max(-TNumericLimits<double>::Max());
	for (const FVector& Place : Places)
	{
		const FVector2D Local = HOLFormation::WorldToBlockOffset(FVector2D(Place) - FVector2D(EndCentre), Forward);
		Min = FVector2D::Min(Min, Local);
		Max = FVector2D::Max(Max, Local);
	}
	// The group's body and its stragglers (playtest note 1 of J7b: five soldiers waited for a sixth 10 m away): the block
	// starts from the body alone (its centre, its path, its rows), the stragglers walk their own paths to their places.
	// Small blocks (the user's 2nd trial: two packets of three marched as one block gathered first): each packet of two
	// units or more is a block of its own (BlockOfUnit; 0 the body, the largest), a unit alone in its packet a straggler
	// (INDEX_NONE); everyone apart (no packet of two), the whole group one block.
	TArray<int32> PacketOfUnit;
	TArray<int32> PacketSizes;
	const int32 NumPackets = HOLFormation::FindPackets(Positions, HOLFormation::BlockJoinDistance, PacketOfUnit, PacketSizes);
	const bool bOneBlock = NumPackets < 2 || PacketSizes[0] < 2;
	TArray<int32> BlockOfPacket;
	int32 NumBlocks = bOneBlock ? 1 : 0;
	for (int32 Packet = 0; Packet < NumPackets; ++Packet)
	{
		BlockOfPacket.Add(bOneBlock ? 0 : PacketSizes[Packet] >= 2 ? NumBlocks++ : INDEX_NONE);
	}
	TArray<int32> BlockOfUnit;
	TArray<bool> IsStraggler;
	TArray<int32> BlockSizes;
	BlockSizes.SetNumZeroed(NumBlocks);
	int32 NumStragglers = 0;
	for (int32 Unit = 0; Unit < Num; ++Unit)
	{
		BlockOfUnit.Add(BlockOfPacket[PacketOfUnit[Unit]]);
		IsStraggler.Add(BlockOfUnit[Unit] == INDEX_NONE);
		NumStragglers += IsStraggler[Unit] ? 1 : 0;
		BlockSizes[FMath::Max(BlockOfUnit[Unit], 0)] += IsStraggler[Unit] ? 0 : 1;
	}
	double Height = 0.;
	FVector2D Centre = FVector2D::ZeroVector;
	for (int32 Unit = 0; Unit < Num; ++Unit)
	{
		if (BlockOfUnit[Unit] == 0)
		{
			Height += EntityManager.GetFragmentDataChecked<FTransformFragment>(Entities[Unit]).GetTransform().GetLocation().Z;
			Centre += Positions[Unit];
		}
	}
	Height /= BlockSizes[0];
	Centre /= BlockSizes[0];
	const double Size = FMath::Max(Max.X - Min.X, Max.Y - Min.Y) + RowSpacing;
	// A short move (within the block's size): straight to the places, no form-up; unless an obstacle stands between
	// (ridge_army: 50 units sent across the ridge each went round its end alone and crowded there, 17 s).
	// Each unit's own straight way (its position moved as the group's centre moves) is tried too: the centre's line passed
	// beside the rock's end while the units on the other side walked into it.
	const auto IsWayCut = [&](const FVector2D& From)
	{
		FVector ShortHit;
		return NavData && HOLGateNav::Raycast(NavData, static_cast<int32>(EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entities[0]).OwnerPlayer), FVector(From, Height), FVector(From + FVector2D(EndCentre) - Centre, EndCentre.Z), ShortHit);
	};
	bool bWayCut = IsWayCut(Centre);
	for (int32 Unit = 0; Unit < Num && !bWayCut && FVector2D::Distance(Centre, FVector2D(EndCentre)) <= Size * HOLFormation::BlockMarchMinDistanceInDepths; ++Unit)
	{
		bWayCut = IsWayCut(Positions[Unit]);
	}
	if (FVector2D::Distance(Centre, FVector2D(EndCentre)) <= Size * HOLFormation::BlockMarchMinDistanceInDepths && !bWayCut)
	{
		return;
	}

	// A block's one path, from its point (on the navmesh; else Fallback's) to the middle of its arrival places; none: straight.
	const auto FindBlockPath = [&](FVector& Start, const FVector& Fallback)
	{
		TArray<FVector2D> Path;
		if (NavSystem && NavData && DirectPaths == 0)
		{
			FNavLocation StartOnNav;
			if (NavSystem->ProjectPointToNavigation(Start, StartOnNav, FVector(500.f, 500.f, 500.f), NavData)
				|| NavSystem->ProjectPointToNavigation(Fallback, StartOnNav, FVector(500.f, 500.f, 500.f), NavData))
			{
				Start = StartOnNav.Location;
				// CELEBORN-1213 (D892): the block's seat decides which gates its path may cross (the gate's area excluded for the seats its rule refuses).
				const FPathFindingQuery Query(&World, *NavData, Start, EndCentre, HOLGateNav::GetUnitFilter(NavData, EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entities[0]).OwnerPlayer));
				const FPathFindingResult Result = NavSystem->FindPathSync(Query);
				if (Result.IsSuccessful() && Result.Path.IsValid())
				{
					Result.Path->RemoveOverlappingPoints(FNavCorridor::OverlappingPointTolerance);
					for (const FNavPathPoint& Point : Result.Path->GetPathPoints())
					{
						Path.Add(FVector2D(Point.Location));
					}
				}
			}
			++NumPathsServed;
			++TotalPathsServed;
		}
		if (Path.Num() < 2)
		{
			Path = { FVector2D(Start), FVector2D(EndCentre) };
		}
		return Path;
	};
	// The body's path, from its centre.
	FBlockMarch Block;
	FVector Start(Centre.X, Centre.Y, Height);
	Block.Path = FindBlockPath(Start, FVector(Start));
	Block.Length = HOLFormation::GetLineLength(Block.Path);
	if (Block.Length <= Size * HOLFormation::BlockMarchMinDistanceInDepths && !bWayCut)
	{
		return;
	}
	const FVector2D StartForward = HOLFormation::GetDirectionOnLine(Block.Path, 0., HOLFormation::BlockTurnWindow, Forward);

	// The block's rows facing the path's start, their middle on the path's first point; each unit's offset in the block.
	TArray<FVector2D> UpPlaces;
	TArray<int32> UpOfUnit;
	HOLFormation::PlaceGroup(Positions, KindOfUnit, bPeasantsOnly, FVector2D::ZeroVector, StartForward, ColumnSpacing, RowSpacing,
		[](const FVector2D& Place) { return Place; }, UpPlaces, UpOfUnit, FrontWidth);
	FVector2D Middle = FVector2D::ZeroVector;
	for (int32 Unit = 0; Unit < Num; ++Unit)
	{
		Middle += UpOfUnit[Unit] != INDEX_NONE ? UpPlaces[UpOfUnit[Unit]] : FVector2D::ZeroVector;
	}
	Middle /= Num;
	// The block's own places (its offsets keep the rows' grid), before any is settled around an obstacle (MV.5).
	TArray<FVector2D> RawUp;
	for (const FVector2D& Place : UpPlaces)
	{
		RawUp.Add(Place + Block.Path[0] - Middle);
	}
	HOLFormation::PlaceGroup(Positions, KindOfUnit, bPeasantsOnly, Block.Path[0] - Middle, StartForward, ColumnSpacing, RowSpacing,
		[&](const FVector2D& Place) { return IsFormationPlaceFree(Start, Place, ColumnSpacing, NavSystem, NavData); },
		[&](const FVector2D& Place) { return FVector2D(ProjectFormationPlace(Start, Place, ColumnSpacing, NavSystem, NavData)); },
		UpPlaces, UpOfUnit, FrontWidth);
	// Each unit's offset in the block; its arrival place the one of its slot (the same rows, same row and column: the
	// form-up's place index is the arrival's, the user's 2nd trial), so the block turned at the end stands on them.
	TArray<FVector2D> Offsets;
	for (int32 Unit = 0; Unit < Num; ++Unit)
	{
		Offsets.Add(UpOfUnit[Unit] != INDEX_NONE ? HOLFormation::WorldToBlockOffset(RawUp[UpOfUnit[Unit]] - Block.Path[0], StartForward) : FVector2D::ZeroVector);
	}
	// Where each unit stands in the block's frame at the path's first point.
	TArray<FVector2D> Local;
	for (int32 Unit = 0; Unit < Num; ++Unit)
	{
		Local.Add(HOLFormation::WorldToBlockOffset(Positions[Unit] - Block.Path[0], StartForward));
	}
	// A slot kept for each straggler in the block's last row, on its side (the user's trial of playtest note 1 of J7b: one
	// that came in by the middle or the side shoved the others, who held the block and left it); the body takes the other
	// slots. A straggler whose kind has no slot in the last row (a mixed group) is queued: it follows behind the block.
	TArray<bool> IsQueued;
	IsQueued.Init(false, Num);
	int32 NumQueued = 0;
	if (NumStragglers > 0)
	{
		TArray<int32> Kinds;
		for (int32 Unit = 0; Unit < Num; ++Unit)
		{
			Kinds.Add(KindOfUnit.IsValidIndex(Unit) ? KindOfUnit[Unit] : 0);
		}
		TArray<int32> SlotOfUnit;
		NumQueued = HOLFormation::ReserveRearSlots(Offsets, Local, Kinds, IsStraggler, SlotOfUnit, IsQueued);
		const TArray<int32> FirstUp = UpOfUnit;
		const TArray<FVector2D> FirstOffsets = Offsets;
		double RearX = 0.;
		for (int32 Unit = 0; Unit < Num; ++Unit)
		{
			if (SlotOfUnit.IsValidIndex(Unit) && FirstUp.IsValidIndex(SlotOfUnit[Unit]))
			{
				UpOfUnit[Unit] = FirstUp[SlotOfUnit[Unit]];
				Offsets[Unit] = FirstOffsets[SlotOfUnit[Unit]];
			}
			RearX = FMath::Min(RearX, Offsets[Unit].X);
		}
		Block.QueueOffset = RearX - RowSpacing;
	}
	// The clusters' paths are not needed: the blocks walk their own.
	PendingPaths.RemoveAt(FirstRequest, NumClusters, EAllowShrinking::No);

	// The blocks (playtest note 1 of J7b, the user's 2nd trial: small blocks). One formation for the whole order: the
	// offsets above and the arrival places, given to all the units at once (PlaceGroup by depth, left to right: a packet
	// on the left gets places on the left, one ahead the front rows, so no two packets cross), the stragglers' slots kept
	// in the last row (ReserveRearSlots). Each block takes the offsets of its own units; with small blocks, each block's
	// point starts where its slots stand closest to its units (its units' middle less its offsets' middle, along the line
	// to the destination), on its own path to the same end point, at its own pace (its slowest unit's), its files formed
	// on the move. A compact group (one packet): the body's block as before.
	TArray<FBlockMarch> NewBlocks;
	NewBlocks.SetNum(NumBlocks);
	NewBlocks[0] = MoveTemp(Block);
	for (int32 Index = 0; Index < NumBlocks; ++Index)
	{
		FBlockMarch& Each = NewBlocks[Index];
		Each.Serial = OrderSerial;
		Each.Index = Index;
		Each.NumBlocks = NumBlocks;
		Each.FinalForward = Forward.GetSafeNormal();
		FVector2D Forward0 = StartForward;
		if (NumBlocks > 1)
		{
			FVector2D UnitsMiddle = FVector2D::ZeroVector;
			FVector2D OffsetsMiddle = FVector2D::ZeroVector;
			double EachHeight = 0.;
			for (int32 Unit = 0; Unit < Num; ++Unit)
			{
				if (BlockOfUnit[Unit] == Index)
				{
					UnitsMiddle += Positions[Unit];
					OffsetsMiddle += Offsets[Unit];
					EachHeight += EntityManager.GetFragmentDataChecked<FTransformFragment>(Entities[Unit]).GetTransform().GetLocation().Z;
				}
			}
			UnitsMiddle /= BlockSizes[Index];
			OffsetsMiddle /= BlockSizes[Index];
			EachHeight /= BlockSizes[Index];
			const FVector2D Towards = (FVector2D(EndCentre) - UnitsMiddle).GetSafeNormal();
			const FVector2D Line = Towards.IsNearlyZero() ? StartForward : Towards;
			FVector EachStart(UnitsMiddle - HOLFormation::BlockOffsetToWorld(OffsetsMiddle, Line), EachHeight);
			Each.Path = FindBlockPath(EachStart, FVector(UnitsMiddle, EachHeight));
			Each.Length = HOLFormation::GetLineLength(Each.Path);
			Forward0 = HOLFormation::GetDirectionOnLine(Each.Path, 0., HOLFormation::BlockTurnWindow, Line);
		}
		Each.BlendDistance = HOLFormation::GetBlockBlendDistance(Size, Each.Length);
		// Files on the move, rows at the arrival (playtest note 1 of J7b, the user's 5th trial: nobody slows down on the
		// march, not even to take its slot): the block starts at once at full pace, its point where its units stand as
		// deep on average as its offsets (their mean depth less its offsets' mean depth, on the line of its path's start),
		// so its units follow it at their own depths; each slides to its file on the move (AdvanceBlocks).
		double UnitsDepth = 0.;
		double OffsetsDepth = 0.;
		for (int32 Unit = 0; Unit < Num; ++Unit)
		{
			if (BlockOfUnit[Unit] == Index)
			{
				UnitsDepth += NumBlocks > 1 ? HOLFormation::WorldToBlockOffset(Positions[Unit] - Each.Path[0], Forward0).X : Local[Unit].X;
				OffsetsDepth += Offsets[Unit].X;
			}
		}
		const double StartProgress = BlockSizes[Index] > 0 ? (UnitsDepth - OffsetsDepth) / BlockSizes[Index] : 0.;
		Each.Progress = StartProgress;
		Each.Report.FormUpSteps = 0;
		Each.Report.SetBack = static_cast<float>(-StartProgress);
		// Its pace: its slowest unit's, stragglers left out (the user's trial of playtest note 1 of J7b); one slower than
		// it slows it down once it is one of the block. Small blocks: the order's one pace (J7a.4), the slowest of all its
		// blocks' units, so a block of Peasants does not run ahead of the Men-at-arms' one.
		float EachPace = TNumericLimits<float>::Max();
		for (int32 Unit = 0; Unit < Num; ++Unit)
		{
			if (NumBlocks > 1 ? BlockOfUnit[Unit] != INDEX_NONE : BlockOfUnit[Unit] == Index)
			{
				EachPace = FMath::Min(EachPace, EntityManager.GetConstSharedFragmentDataChecked<FHOLUnitTypeConstants>(Entities[Unit]).Speed);
			}
		}
		Each.Pace = (NumStragglers > 0 || NumBlocks > 1) && EachPace < TNumericLimits<float>::Max() ? EachPace : Pace;
		Each.Report.Pace = Each.Pace;
		Each.Report.Units = BlockSizes[Index] + (Index == 0 ? NumStragglers : 0);
	}
	NewBlocks[0].Report.Stragglers = NumStragglers;
	NewBlocks[0].Report.QueuedStragglers = NumQueued;

	for (int32 Unit = 0; Unit < Num; ++Unit)
	{
		const FMassEntityHandle Entity = Entities[Unit];
		FHOLMoveOrderFragment& MoveOrder = EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Entity);
		const FVector Place = UpOfUnit[Unit] != INDEX_NONE && Places.IsValidIndex(UpOfUnit[Unit]) ? Places[UpOfUnit[Unit]] : MoveOrder.Slot;
		if (LogSlots != 0)
		{
			// Diagnostic (3g, L29-3): the place the block march gives this unit (UpOfUnit, after ReserveRearSlots) against the place
			// Order.Slot logged for it (MoveOrder.Slot, not yet overwritten here).
			const UHOLUnitSubsystem* LogUnits = World.GetSubsystem<UHOLUnitSubsystem>();
			UE_LOG(LogHOLSimulation, Display, TEXT("Order.Slot reassigned: unit #%u Order.Slot place (%.0f, %.0f), block march place (%.0f, %.0f), up index %d, straggler %d"),
				LogUnits ? LogUnits->FindUnitId(Entity) : 0u, MoveOrder.Slot.X, MoveOrder.Slot.Y, Place.X, Place.Y, UpOfUnit[Unit], IsStraggler[Unit] ? 1 : 0);
		}
		if (IsStraggler[Unit])
		{
			// A straggler (of the body's block): its slot kept, out of the block from the start, on its own path to its
			// arrival place (as a unit that left the block), at its own speed (not the group's slowest: bStraggler).
			FBlockMarch& Body = NewBlocks[0];
			FBlockMarch::FStraggler& Straggler = Body.Stragglers.AddDefaulted_GetRef();
			Straggler.Entity = Entity;
			Straggler.Offset = Offsets[Unit];
			Straggler.Place = Place;
			Straggler.Kind = KindOfUnit.IsValidIndex(Unit) ? KindOfUnit[Unit] : 0;
			Straggler.Speed = EntityManager.GetConstSharedFragmentDataChecked<FHOLUnitTypeConstants>(Entity).Speed;
			Straggler.bQueued = IsQueued[Unit];
			UE_LOG(LogHOLSimulation, Display, TEXT("Block march: a straggler %.0f cm from the block, %s"), FVector2D::Distance(Positions[Unit], Centre),
				Straggler.bQueued ? TEXT("queued behind it") : *FString::Printf(TEXT("its slot kept in the last row (%.0f cm across)"), Straggler.Offset.Y));
			MoveOrder.bStraggler = true;
			MoveOrder.BlockIndex = 0;
			MoveOrder.MarchSpeed = 0.f;
			MoveOrder.Slot = Place;
			MoveOrder.Phase = EHOLMovePhase::WaitingPath;
			FPathRequest& Request = PendingPaths.AddDefaulted_GetRef();
			Request.OrderSerial = OrderSerial;
			Request.Start = EntityManager.GetFragmentDataChecked<FTransformFragment>(Entity).GetTransform().GetLocation();
			Request.Target = Place;
			Request.Entities.Add(Entity);
			SlotClaims.FindOrAdd(GetClaimCell(FVector2D(Place))).AddUnique(Entity);
			continue;
		}
		FBlockMarch& Each = NewBlocks[BlockOfUnit[Unit]];
		Each.Entities.Add(Entity);
		Each.Offsets.Add(Offsets[Unit]);
		Each.Kinds.Add(KindOfUnit.IsValidIndex(Unit) ? KindOfUnit[Unit] : 0);
		Each.Places.Add(Place);
		// Its kind of row, for the crossings while it takes its slot (GetPassThroughKind): two kinds go through each other,
		// two of one kind keep clear of each other (their places are given without crossings within a kind).
		MoveOrder.RowKind = static_cast<uint8>(FMath::Clamp(Each.Kinds.Last() + 1, 1, 255));
		MoveOrder.BlockIndex = static_cast<uint8>(FMath::Clamp(BlockOfUnit[Unit], 0, 255));
		Each.HeldSteps.Add(0);
		Each.Depths.Add(Offsets[Unit].X);
		MoveOrder.MarchSpeed = Each.Pace;
		// Sliding to its file on the move, steered from this step on by AdvanceBlocks (after the orders).
		MoveOrder.Slot = EntityManager.GetFragmentDataChecked<FTransformFragment>(Entity).GetTransform().GetLocation();
		MoveOrder.Phase = EHOLMovePhase::FormUp;
		FMassNavMeshShortPathFragment& ShortPath = EntityManager.GetFragmentDataChecked<FMassNavMeshShortPathFragment>(Entity);
		FMassNavMeshCachedPathFragment& CachedPath = EntityManager.GetFragmentDataChecked<FMassNavMeshCachedPathFragment>(Entity);
		ShortPath.Reset();
		CachedPath.NavPath.Reset();
		CachedPath.Corridor.Reset();
		CachedPath.PathSource = EMassNavigationPathSource::Unset;
	}
	// Files without crossings within a kind (playtest note 1, loop 25): on the march each unit keeps its depth and only
	// slides across, so two of one kind level with each other whose files cross block each other for good (two of one kind
	// keep clear of each other; seen: a Man-at-arms pushed 3 m off its file to the end). Within each block and kind, the
	// files (and their places, given again at the arrival) go to the units from left to right as they stand across the
	// path's start.
	for (FBlockMarch& Each : NewBlocks)
	{
		if (Each.Path.IsEmpty())
		{
			continue;
		}
		const FVector2D FileStart = HOLFormation::GetDirectionOnLine(Each.Path, 0., HOLFormation::BlockTurnWindow, StartForward);
		TArray<int32> KindsSeen;
		for (const int32 Kind : Each.Kinds)
		{
			KindsSeen.AddUnique(Kind);
		}
		for (const int32 Kind : KindsSeen)
		{
			TArray<int32> Members;
			TArray<double> Across;
			for (int32 Unit = 0; Unit < Each.Entities.Num(); ++Unit)
			{
				if (Each.Kinds[Unit] == Kind)
				{
					Members.Add(Unit);
				}
				const FVector2D Location(EntityManager.GetFragmentDataChecked<FTransformFragment>(Each.Entities[Unit]).GetTransform().GetLocation());
				Across.Add(HOLFormation::WorldToBlockOffset(Location - Each.Path[0], FileStart).Y);
			}
			if (Members.Num() < 2)
			{
				continue;
			}
			TArray<int32> ByUnit = Members;
			ByUnit.StableSort([&Across](const int32 A, const int32 B) { return Across[A] < Across[B]; });
			TArray<int32> ByFile = Members;
			ByFile.StableSort([&Each](const int32 A, const int32 B) { return Each.Offsets[A].Y < Each.Offsets[B].Y; });
			TArray<FVector2D> Offsets0;
			TArray<FVector> Places0;
			for (const int32 Unit : ByFile)
			{
				Offsets0.Add(Each.Offsets[Unit]);
				Places0.Add(Each.Places[Unit]);
			}
			for (int32 Rank = 0; Rank < ByUnit.Num(); ++Rank)
			{
				Each.Offsets[ByUnit[Rank]] = Offsets0[Rank];
				Each.Places[ByUnit[Rank]] = Places0[Rank];
				Each.Depths[ByUnit[Rank]] = Offsets0[Rank].X;
			}
		}
	}
	if (LogSlots != 0)
	{
		// Diagnostic (3g, L29-3): the FINAL place of each unit of a block, after the per-file reordering above.
		const UHOLUnitSubsystem* LogUnits = World.GetSubsystem<UHOLUnitSubsystem>();
		for (const FBlockMarch& Each : NewBlocks)
		{
			for (int32 Unit = 0; Unit < Each.Entities.Num(); ++Unit)
			{
				UE_LOG(LogHOLSimulation, Display, TEXT("Order.Slot final: unit #%u block %d final place (%.0f, %.0f), offset (%.0f, %.0f)"),
					LogUnits ? LogUnits->FindUnitId(Each.Entities[Unit]) : 0u, Each.Index, Each.Places[Unit].X, Each.Places[Unit].Y, Each.Offsets[Unit].X, Each.Offsets[Unit].Y);
			}
		}
	}
	TArray<FString> SizeTexts;
	for (const int32 BlockSize : BlockSizes)
	{
		SizeTexts.Add(FString::FromInt(BlockSize));
	}
	UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %d blocks (sizes %s), %d stragglers"), NumBlocks, *FString::Join(SizeTexts, TEXT(", ")), NumStragglers);
	for (FBlockMarch& Each : NewBlocks)
	{
		// The body's lines as before (the scripted checks read them), the small blocks' tagged.
		if (Each.Index == 0)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Block march: files on the move, start %.0f cm behind the path's"), Each.Report.SetBack);
			UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %d stragglers left behind, %d queued"), NumStragglers, NumQueued);
			UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %d units, path of %d points, %.0f cm, pace %.0f cm/s"), Num, Each.Path.Num(), Each.Length, Each.Pace);
			LastBlockReport = Each.Report;
			LastBlockSerial = OrderSerial;
		}
		else
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %sfiles on the move, start %.0f cm behind the path's, %d units, path of %d points, %.0f cm, pace %.0f cm/s"),
				*Each.GetTag(), Each.Report.SetBack, Each.Entities.Num(), Each.Path.Num(), Each.Length, Each.Pace);
		}
		const uint64 Key = MakeBlockKey(OrderSerial, Each.Index);
		Blocks.Add(Key, MoveTemp(Each));
	}
}

void UHOLUnitOrderProcessor::AdvanceBlocks(FMassEntityManager& EntityManager, const float DeltaTime, const ANavigationData* NavData)
{
	using namespace UE::HeroesOfLiberty::Orders;
	UWorld* World = EntityManager.GetWorld();
	if (World == nullptr || Blocks.IsEmpty())
	{
		return;
	}
	const float Scale = FMath::Clamp(SpeedScale, MinSpeedScale, MaxSpeedScale);
	const UHOLTerrainSubsystem* Terrain = World->GetSubsystem<UHOLTerrainSubsystem>();
	// The melee (MV.4.4, reinforcements): the units alive, by their ids (D231: a stable order), with whether they fight.
	struct FMeleePoint
	{
		FVector2D Location;
		uint8 Owner = 0;
		bool bFighting = false;
		uint32 OrderSerial = 0;
	};
	TArray<FMeleePoint> MeleePoints;
	// One camp (FHOLCampTable): an ally's unit is a friend, like one's own (enemy or fighting friend by camp).
	const FHOLCampTable Camps = FHOLCampTable::FromWorld(World);
	// Built on the first block that asks (a plain move's: an attack-move's block never breaks up, so a step with attack-moves only skips
	// this pass over every unit; S3 / S4, perf isolation of 2026-10-31).
	bool bMeleePointsBuilt = false;
	const auto BuildMeleePoints = [&]()
	{
		bMeleePointsBuilt = true;
		if (const UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>())
		{
			TArray<uint32> UnitIds;
			Units->GetAllUnitIds(UnitIds);
			UnitIds.Sort();
			for (const uint32 UnitId : UnitIds)
			{
				const FMassEntityHandle Entity = Units->FindEntity(UnitId);
				const FHOLUnitStateFragment* State = EntityManager.IsEntityValid(Entity) ? EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(Entity) : nullptr;
				const FTransformFragment* Transform = State ? EntityManager.GetFragmentDataPtr<FTransformFragment>(Entity) : nullptr;
				if (!Transform || State->CurrentHealth <= 0)
				{
					continue;
				}
				const FHOLCombatFragment* Combat = EntityManager.GetFragmentDataPtr<FHOLCombatFragment>(Entity);
				const FHOLMoveOrderFragment* Order = EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Entity);
				MeleePoints.Add({FVector2D(Transform->GetTransform().GetLocation()), State->OwnerPlayer, Combat && HOLFormation::IsFightingFriend(Combat->bAttacking, Combat->bApproaching, Combat->Target.IsSet()),
					Order ? Order->OrderSerial : 0u});
			}
		}
	};
	// A member leaving its block to end alone (MV.4.4): its final leg to its place, a path there if the line is cut.
	const auto ToFinalLeg = [this, World, &EntityManager, NavData](const uint32 Serial, const FMassEntityHandle Entity, const FVector& Place)
	{
		FHOLMoveOrderFragment& Order = EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Entity);
		const FTransformFragment& Transform = EntityManager.GetFragmentDataChecked<FTransformFragment>(Entity);
		Order.Slot = Place;
		Order.bReforming = true;
		FVector Hit;
		if (NavData && HOLGateNav::Raycast(NavData, static_cast<int32>(EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity).OwnerPlayer), Transform.GetTransform().GetLocation(), Order.Slot, Hit))
		{
			Order.Phase = EHOLMovePhase::WaitingPath;
			FPathRequest& Request = PendingPaths.AddDefaulted_GetRef();
			Request.OrderSerial = Serial;
			Request.Start = Transform.GetTransform().GetLocation();
			Request.Target = Order.Slot;
			Request.Entities.Add(Entity);
			return;
		}
		LogFinalLegCaller(EntityManager, Entity, TEXT("ToFinalLeg"), Order.Slot);
		StartFinalLeg(*World, Transform, EntityManager.GetConstSharedFragmentDataChecked<FHOLUnitTypeConstants>(Entity),
			EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity).OwnerPlayer, Order,
			EntityManager.GetFragmentDataChecked<FMassMoveTargetFragment>(Entity), EntityManager.GetFragmentDataChecked<FMassNavMeshShortPathFragment>(Entity),
			EntityManager.GetFragmentDataChecked<FMassNavMeshCachedPathFragment>(Entity));
	};
	// The last order's body (block 0) is the one reported (the small blocks have their own lines).
	const auto Publish = [](const FBlockMarch& Block)
	{
		if (Block.Serial == LastBlockSerial && Block.Index == 0)
		{
			LastBlockReport = Block.Report;
		}
	};
	// A straggler back on its own path to its place (the user's trial of playtest note 1 of J7b): far from its slot again,
	// the line there cut, the block re-forming at its end, or gone.
	const auto ToOwnPath = [this, &EntityManager](const uint32 Serial, FBlockMarch::FStraggler& Straggler)
	{
		FHOLMoveOrderFragment& Order = EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Straggler.Entity);
		Straggler.bSteering = false;
		Order.Slot = Straggler.Place;
		Order.Phase = EHOLMovePhase::WaitingPath;
		FPathRequest& Request = PendingPaths.AddDefaulted_GetRef();
		Request.OrderSerial = Serial;
		Request.Start = EntityManager.GetFragmentDataChecked<FTransformFragment>(Straggler.Entity).GetTransform().GetLocation();
		Request.Target = Straggler.Place;
		Request.Entities.Add(Straggler.Entity);
	};
	const auto ReleaseStragglers = [&EntityManager, &ToOwnPath](const uint32 Serial, FBlockMarch& Block)
	{
		for (FBlockMarch::FStraggler& Straggler : Block.Stragglers)
		{
			const FHOLMoveOrderFragment* Order = EntityManager.IsEntityValid(Straggler.Entity) ? EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Straggler.Entity) : nullptr;
			if (Straggler.bSteering && Order && Order->OrderSerial == Serial)
			{
				ToOwnPath(Serial, Straggler);
			}
		}
	};
	// A member on the march sliding to its file (playtest note 1 of J7b, the user's 5th trial: files on the move, rows at
	// the arrival, nobody slowed down): along the march at the block's pace (its own speed at most), its depth its own,
	// across to its file (Across: from it to its file, cm) at most FileSlideMaxAngle off the march (a slide to the eye, not
	// a hook) and no more than it is off; the slowest kind loses only what the slide takes of its speed. Never against
	// the march (the user's 4th trial), never stopping.
	const auto SteerInFile = [&EntityManager, World, DeltaTime](const FMassEntityHandle Entity, FHOLMoveOrderFragment& Order, const double Across,
		const float Speed, const double Pace, const FVector2D& Direction, const float DistanceToGoal, const double DepthGap)
	{
		const FTransformFragment& Transform = EntityManager.GetFragmentDataChecked<FTransformFragment>(Entity);
		FMassMoveTargetFragment& MoveTarget = EntityManager.GetFragmentDataChecked<FMassMoveTargetFragment>(Entity);
		const FVector Location = Transform.GetTransform().GetLocation();
		const double Step = FMath::Clamp(static_cast<double>(DeltaTime), 0.001, 0.1);
		const double Angle = FMath::DegreesToRadians(HOLFormation::FileSlideMaxAngle);
		const double MaxSide = FMath::Min(Pace * FMath::Tan(Angle), Speed * FMath::Sin(Angle));
		// Across closed in BlockSlideSteps steps, not in one: at one step a member in its file (a few cm off it) went out and back
		// every step, one step behind its own velocity (the "shakes" of hol.Test.Sanity, the Peasants round the hero).
		const double Side = FMath::Min(FMath::Abs(Across) / (Step * BlockSlideSteps), MaxSide);
		const double Room = FMath::Sqrt(FMath::Max(FMath::Square(static_cast<double>(Speed)) - FMath::Square(Side), 0.));
		// D617: at the block's pace (the slowest member's), a little more to catch up with its place in depth (the spare of its
		// own speed), a little less to drop back to it (BlockDepthDropShare of the pace at most).
		const double Gap = FMath::Abs(DepthGap) > BlockDepthMaxGap ? 0. : FMath::Max(FMath::Abs(DepthGap) - BlockDepthDeadband, 0.) * (DepthGap < 0. ? -1. : 1.);
		const double Adjust = FMath::Clamp(Gap * BlockDepthGain, -Pace * BlockDepthDropShare, Pace * BlockDepthCatchUpShare);
		const double Along = FMath::Min(Pace + Adjust, Room);
		// Where it would be in a second.
		const FVector2D Ahead(Along, Across < 0. ? -Side : Side);
		Order.MarchDirection = FVector2f(Direction);
		Order.Slot = FVector(FVector2D(Location) + HOLFormation::BlockOffsetToWorld(Ahead, Direction), Location.Z);
		SteerInBlock(*World, Transform, Order, MoveTarget, static_cast<float>(Ahead.Size()), DistanceToGoal, Direction);
	};
	// A straggler steered to its slot (or its queue's point) to Target at Speed, never against the march (the user's 4th
	// trial of playtest note 1 of J7b): its velocity along the march (straight there, as UHOLFullSpeedProcessor gives it:
	// the step that lands on it, else at Speed) never below the block's pace (its own speed at most); short of that (ahead
	// of Target, or level with it off to the side), it walks on at that pace, across to Target's file at the rest of its
	// speed (no more than it is off), facing the march. The arrival's re-forming steers straight.
	const auto SteerOnMarch = [&EntityManager, World, DeltaTime](const FMassEntityHandle Entity, FHOLMoveOrderFragment& Order, const FVector& Target,
		const float Speed, const double Pace, const FVector2D& Direction, const float DistanceToGoal)
	{
		const FTransformFragment& Transform = EntityManager.GetFragmentDataChecked<FTransformFragment>(Entity);
		FMassMoveTargetFragment& MoveTarget = EntityManager.GetFragmentDataChecked<FMassMoveTargetFragment>(Entity);
		const FVector Location = Transform.GetTransform().GetLocation();
		const FVector2D FromTarget =HOLFormation::WorldToBlockOffset(FVector2D(Location) - FVector2D(Target), Direction);
		const double Distance = FromTarget.Size();
		const double Step = FMath::Clamp(static_cast<double>(DeltaTime), 0.001, 0.1);
		const double StraightAlong = Distance <= Speed * Step ? -FromTarget.X / Step : Distance > 0. ? -FromTarget.X / Distance * Speed : 0.;
		const double MinAlong = FMath::Min(Pace, static_cast<double>(Speed));
		Order.MarchDirection = FVector2f(Direction);
		if (StraightAlong >= MinAlong)
		{
			Order.Slot = Target;
			SteerInBlock(*World, Transform, Order, MoveTarget, Speed, DistanceToGoal, Direction);
			return;
		}
		// Across at the rest of its speed until it is in its file (no more than what is left this step): not |Y| per
		// second, which slows it down near its file and lets its slot pass it to the side (playtest note 1, loop 16).
		const double Across = FMath::Min(FMath::Abs(FromTarget.Y) / Step, FMath::Sqrt(FMath::Max(FMath::Square(static_cast<double>(Speed)) - FMath::Square(MinAlong), 0.)));
		// Where it would be in a second: on along the march, to Target's file across.
		const FVector2D Ahead(MinAlong, FromTarget.Y > 0. ? -Across : Across);
		Order.Slot = FVector(FVector2D(Location) + HOLFormation::BlockOffsetToWorld(Ahead, Direction), Target.Z);
		SteerInBlock(*World, Transform, Order, MoveTarget, static_cast<float>(Ahead.Size()), DistanceToGoal, Direction);
	};
	// Small blocks meeting (the user's rule for playtest note 1 of J7b: each separate packet marches in its own formation,
	// the blocks merge when they meet, else at the arrival). All the blocks of an order share one formation (the same
	// offsets frame): a block's point (where its path has brought it, or behind its path's start while set back) within
	// BlockMergeDistance of a larger one's of its order, both on the march (not re-forming at the arrival), the smaller
	// merges into the larger: its units, offsets, places and kinds pass to it, each taking its slot at the larger block's
	// point on the move (FormUp: never a half turn, SteerOnMarch), its stragglers become the larger one's; the larger keeps
	// its own path and the order's pace; the smaller's key is dropped. Equal sizes: into the lower number (the body first).
	{
		const auto GetBlockPoint = [](const FBlockMarch& Each)
		{
			const FVector2D Start = HOLFormation::GetDirectionOnLine(Each.Path, 0., HOLFormation::BlockTurnWindow, FVector2D(1., 0.));
			return Each.Progress < 0. ? Each.Path[0] + Start * Each.Progress : HOLFormation::GetPointOnLine(Each.Path, Each.Progress);
		};
		TArray<uint64> Keys;
		Blocks.GetKeys(Keys);
		Keys.Sort();
		for (int32 SmallIndex = Keys.Num() - 1; SmallIndex >= 0; --SmallIndex)
		{
			const uint64 SmallKey = Keys[SmallIndex];
			FBlockMarch* Small = Blocks.Find(SmallKey);
			if (Small == nullptr || Small->bBlending || Small->Entities.IsEmpty() || Small->Path.IsEmpty())
			{
				continue;
			}
			const FVector2D SmallPoint = GetBlockPoint(*Small);
			FBlockMarch* Large = nullptr;
			double LargeDistance = HOLFormation::BlockMergeDistance;
			for (const uint64 OtherKey : Keys)
			{
				FBlockMarch* Other = OtherKey != SmallKey ? Blocks.Find(OtherKey) : nullptr;
				if (Other == nullptr || Other->Serial != Small->Serial || Other->bBlending || Other->Entities.IsEmpty() || Other->Path.IsEmpty())
				{
					continue;
				}
				const bool bLarger = Other->Entities.Num() > Small->Entities.Num() || (Other->Entities.Num() == Small->Entities.Num() && Other->Index < Small->Index);
				const double Distance = FVector2D::Distance(SmallPoint, GetBlockPoint(*Other));
				if (bLarger && Distance <= LargeDistance)
				{
					Large = Other;
					LargeDistance = Distance;
				}
			}
			if (Large == nullptr)
			{
				continue;
			}
			const int32 Merged = Small->Entities.Num();
			for (int32 Unit = 0; Unit < Merged; ++Unit)
			{
				const FMassEntityHandle Entity = Small->Entities[Unit];
				Large->Entities.Add(Entity);
				Large->Offsets.Add(Small->Offsets[Unit]);
				Large->Places.Add(Small->Places[Unit]);
				Large->Kinds.Add(Small->Kinds[Unit]);
				Large->HeldSteps.Add(0);
				// Its depth its own, read from where it stands at the larger block's point (AdvanceBlocks, below).
				Large->Depths.Add(Small->Depths[Unit]);
				if (FHOLMoveOrderFragment* Order = EntityManager.IsEntityValid(Entity) ? EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Entity) : nullptr)
				{
					if (Order->OrderSerial == Small->Serial && (Order->Phase == EHOLMovePhase::FormUp || Order->Phase == EHOLMovePhase::Block))
					{
						// Its file now at the larger block's point: slid to on the move (AdvanceBlocks' FormUp, below).
						Order->Phase = EHOLMovePhase::FormUp;
						Order->BlockIndex = static_cast<uint8>(FMath::Clamp(Large->Index, 0, 255));
						Order->MarchSpeed = Large->Pace;
					}
				}
			}
			for (const FBlockMarch::FStraggler& Straggler : Small->Stragglers)
			{
				if (FHOLMoveOrderFragment* Order = EntityManager.IsEntityValid(Straggler.Entity) ? EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Straggler.Entity) : nullptr)
				{
					Order->BlockIndex = static_cast<uint8>(FMath::Clamp(Large->Index, 0, 255));
				}
				Large->Stragglers.Add(Straggler);
			}
			// A queued straggler follows a row behind the rearmost row of the two.
			Large->QueueOffset = FMath::Min(Large->QueueOffset, Small->QueueOffset);
			Large->Report.MergedUnits += Merged;
			Large->Report.Units += Small->Report.Units;
			Large->Report.Stragglers += Small->Report.Stragglers;
			Large->Report.JoinedStragglers += Small->Report.JoinedStragglers;
			Large->Report.LeftUnits += Small->Report.LeftUnits;
			Large->Report.BackSteps += Small->Report.BackSteps;
			if (Small->Report.MinSpacing >= 0.f)
			{
				Large->Report.MinSpacing = Large->Report.MinSpacing < 0.f ? Small->Report.MinSpacing : FMath::Min(Large->Report.MinSpacing, Small->Report.MinSpacing);
			}
			UE_LOG(LogHOLSimulation, Display, TEXT("Block march: block %d of %d merged into %s after %d steps (%.0f cm apart), %d units, %d backsteps before"),
				Small->Index + 1, Small->NumBlocks, Large->Index == 0 ? TEXT("the main block") : *FString::Printf(TEXT("block %d of %d"), Large->Index + 1, Large->NumBlocks),
				Small->Steps, LargeDistance, Merged, Small->Report.BackSteps);
			Blocks.Remove(SmallKey);
		}
	}
	for (auto It = Blocks.CreateIterator(); It; ++It)
	{
		FBlockMarch& Block = It.Value();
		const uint32 Serial = Block.Serial;
		// Its units still in it (a new order, gone: out).
		for (int32 Unit = Block.Entities.Num() - 1; Unit >= 0; --Unit)
		{
			const FMassEntityHandle Entity = Block.Entities[Unit];
			const FHOLMoveOrderFragment* Order = EntityManager.IsEntityValid(Entity) ? EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Entity) : nullptr;
			if (!Order || Order->OrderSerial != Serial || (Order->Phase != EHOLMovePhase::FormUp && Order->Phase != EHOLMovePhase::Block))
			{
				Block.Entities.RemoveAt(Unit);
				Block.Offsets.RemoveAt(Unit);
				Block.Places.RemoveAt(Unit);
				Block.Kinds.RemoveAt(Unit);
				Block.HeldSteps.RemoveAt(Unit);
				Block.Depths.RemoveAt(Unit);
			}
		}
		if (Block.Entities.IsEmpty())
		{
			ReleaseStragglers(Serial, Block);
			Publish(Block);
			It.RemoveCurrent();
			continue;
		}
		// At the melee (MV.4.4, the user's rule A): one of its members within BlockBreakDistance of an enemy or of a friend
		// fighting, the whole block breaks up, each member on its final leg to its place (no attack: a plain move).
		{
			// A plain move (MV.4.4): no member on an attack-move.
			bool bPlainMove = true;
			for (const FMassEntityHandle Entity : Block.Entities)
			{
				const FHOLCombatFragment* Combat = EntityManager.GetFragmentDataPtr<FHOLCombatFragment>(Entity);
				bPlainMove &= !(Combat && Combat->Mode == EHOLCombatMode::AttackMove);
			}
			// An attack-move's block never breaks up (ShouldBreakBlock): no distance to the melee is worth measuring for it, nor the
			// melee list worth building for it.
			double ClosestEnemy = -1.;
			double ClosestFighting = -1.;
			if (bPlainMove && !bMeleePointsBuilt)
			{
				BuildMeleePoints();
			}
			for (const FMassEntityHandle Entity : Block.Entities)
			{
				if (!bPlainMove)
				{
					break;
				}
				const FVector2D Location(EntityManager.GetFragmentDataChecked<FTransformFragment>(Entity).GetTransform().GetLocation());
				const uint8 Owner = EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity).OwnerPlayer;
				for (const FMeleePoint& Point : MeleePoints)
				{
					// A friend of its camp (own or ally's) not fighting never breaks it, nor its own order's units (an attack-move's
					// members seeking their enemies: one player's order).
					const bool bHostile = Camps.AreHostile(Point.Owner, Owner);
					if (!bHostile && (!Point.bFighting || (Point.Owner == Owner && Point.OrderSerial == Serial)))
					{
						continue;
					}
					const double Distance = FVector2D::Distance(Location, Point.Location);
					double& Closest = bHostile ? ClosestEnemy : ClosestFighting;
					Closest = Closest < 0. ? Distance : FMath::Min(Closest, Distance);
				}
			}
			if (HOLFormation::ShouldBreakBlock(bPlainMove, ClosestEnemy, ClosestFighting))
			{
				for (int32 Unit = 0; Unit < Block.Entities.Num(); ++Unit)
				{
					ToFinalLeg(Serial, Block.Entities[Unit], Block.Places[Unit]);
				}
				ReleaseStragglers(Serial, Block);
				UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %sbroke up at the melee after %d steps, %d units (enemy %.0f cm, fighting friend %.0f cm)"),
					*Block.GetTag(), Block.Steps, Block.Entities.Num(), ClosestEnemy, ClosestFighting);
				Publish(Block);
				It.RemoveCurrent();
				continue;
			}
		}
		// The closest two of its units (the user's trial of playtest note 1 of J7b: a scattered group's units overlapped while
		// it gathered), from its first half second (units made overlapping are pulled apart by then) until the arrival's
		// blend (re-forming, they go through each other).
		if (!Block.bBlending && Block.Steps >= HOLFormation::BlockSpacingFromStep)
		{
			for (int32 First = 0; First < Block.Entities.Num(); ++First)
			{
				const FVector A = EntityManager.GetFragmentDataChecked<FTransformFragment>(Block.Entities[First]).GetTransform().GetLocation();
				for (int32 Second = First + 1; Second < Block.Entities.Num(); ++Second)
				{
					const float Spacing = static_cast<float>(FVector::Dist2D(A, EntityManager.GetFragmentDataChecked<FTransformFragment>(Block.Entities[Second]).GetTransform().GetLocation()));
					Block.Report.MinSpacing = Block.Report.MinSpacing < 0.f ? Spacing : FMath::Min(Block.Report.MinSpacing, Spacing);
				}
			}
		}
		++Block.Steps;
		const FVector2D Fallback = HOLFormation::GetDirectionOnLine(Block.Path, 0., HOLFormation::BlockTurnWindow, FVector2D(1., 0.));
		// C3: the ground under the block's point (a marsh) takes its share of the pace; the members follow their slots.
		// The members' own walk speed takes the same share (the road's 130 % spent in the pace only was cut back to their own
		// 100 % by SteerInFile: a group on a road went no faster, map_forest trial of 2026-11-01, road_group.ps1).
		const float TerrainShare = GetTerrainShare(Terrain, FVector(Block.Progress < 0. ? Block.Path[0] : HOLFormation::GetPointOnLine(Block.Path, Block.Progress), 0.));
		const double Pace = Block.Pace * Scale * TerrainShare;

		// The march: the block's point never waits (playtest note 1 of J7b, the user's 3rd trial: no waiting, no slowing
		// down), nor does any member (the user's 5th trial: each at the block's pace, its depth its own, sliding to its
		// file). Only the arrival's re-forming (blending) slows the block down with the worst gap, held by a unit far behind.
		bool bHeld = false;
		float MaxGap = 0.f;
		// The march's direction of the step before (the block's point not moved on yet): a unit walking against it, a
		// backstep (the user's 4th trial of playtest note 1: never on the march, SteerInFile); one walking along it below
		// BlockSlowedShare of the pace from its first half second, a slowed step (the user's 5th trial: none).
		const FVector2D LastDirection = Block.Progress < 0. ? Fallback : HOLFormation::GetDirectionOnLine(Block.Path, Block.Progress, HOLFormation::BlockTurnWindow, Fallback);
		bool bBackStep = false;
		bool bSlowed = false;
		bool bArrivalBackStep = false;
		// Its rear rows still rounding the path's last corner (ridge_army: the re-forming began at the rock's corner, the rows
		// on the outside of the turn, far from their slots, held the block 1.5 s): nobody holds it until they are round.
		double LastCorner = 0.;
		for (int32 Index = 1; Index + 1 < Block.Path.Num(); ++Index)
		{
			LastCorner += FVector2D::Distance(Block.Path[Index - 1], Block.Path[Index]);
		}
		double Rear = 0.;
		for (const double Depth : Block.Depths)
		{
			Rear = FMath::Min(Rear, Depth);
		}
		const bool bRoundingCorner = Block.Path.Num() > 2 && Block.Progress + Rear < LastCorner;
		// Re-forming members whose slot is behind an obstacle (ridge_army: a rock between it and its slot, the keep-out holding
		// it against the rock): they hold nobody and leave the block at once, by a path to their place.
		TArray<bool, TInlineAllocator<64>> CutOff;
		CutOff.Init(false, Block.Entities.Num());
		TArray<float, TInlineAllocator<64>> Gaps;
		Gaps.Init(0.f, Block.Entities.Num());
		for (int32 Unit = 0; Unit < Block.Entities.Num(); ++Unit)
		{
			const FMassEntityHandle Entity = Block.Entities[Unit];
			const FHOLMoveOrderFragment& Order = EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Entity);
			const FVector Location = EntityManager.GetFragmentDataChecked<FTransformFragment>(Entity).GetTransform().GetLocation();
			const FMassVelocityFragment* Velocity = Block.Steps > 1 ? EntityManager.GetFragmentDataPtr<FMassVelocityFragment>(Entity) : nullptr;
			if (Velocity)
			{
				Block.Report.MaxSpeed = FMath::Max(Block.Report.MaxSpeed, static_cast<float>(Velocity->Value.Size2D()) / Scale);
			}
			if (Block.bBlending)
			{
				// Re-forming: a unit far behind its slot holds the block.
				const float Gap = static_cast<float>(FVector2D::Distance(FVector2D(Location), FVector2D(Order.MarchSlot)));
				FVector Hit;
				if (Order.ObstaclePushes >= UE::HeroesOfLiberty::Orders::BlockObstaclePushes || (Gap > HOLFormation::BlockSoftHoldDistance && NavData
					&& UE::HeroesOfLiberty::Orders::IsLineCutForSeat(NavData, static_cast<int32>(EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity).OwnerPlayer), Location, FVector(FVector2D(Order.MarchSlot), Location.Z), Hit)))
				{
					CutOff[Unit] = true;
					continue;
				}
				// It slows it down meanwhile, never below BlockCornerShare (the soft pace stopped it at the corner: its rear
				// never got round, 20 s).
				MaxGap = FMath::Max(MaxGap, Gap);
				Gaps[Unit] = bRoundingCorner ? 0.f : Gap;
				// Its steps holding it counted over the whole re-forming (MV.4.4: 2 s in all and it leaves the block).
				Block.HeldSteps[Unit] += Gap > HOLFormation::BlockSoftHoldDistance && !bRoundingCorner ? 1 : 0;
				bHeld |= Gap > HOLFormation::BlockSoftHoldDistance && !bRoundingCorner;
				// Walking back while the rows close up (measured, playtest note 1, loop 25).
				const double BackAlong = Velocity ? FVector2D::DotProduct(FVector2D(Velocity->Value), LastDirection) : 0.;
				if (BackAlong < -1.)
				{
					bArrivalBackStep = true;
					Block.Report.ArrivalBackDistance += static_cast<float>(-BackAlong * DeltaTime / Scale);
				}
				continue;
			}
			Block.HeldSteps[Unit] = 0;
			// On the march, pressed against a rock step after step (ridge_army: its file's straight way runs into it, the
			// keep-out holding it there until the block's end): it leaves the block, a path of its own to its place.
			if (Order.ObstaclePushes >= UE::HeroesOfLiberty::Orders::BlockObstaclePushes)
			{
				CutOff[Unit] = true;
				continue;
			}
			if (Velocity == nullptr)
			{
				continue;
			}
			const double Along = FVector2D::DotProduct(FVector2D(Velocity->Value), LastDirection);
			bSlowed |= Block.Steps >= HOLFormation::BlockSpacingFromStep && Along < Pace * HOLFormation::BlockSlowedShare;
			if (Along < -1.)
			{
				bBackStep = true;
				// Why (playtest note 1, loop 20): where it stands from its file at its depth, what it was steered to and
				// the velocity asked for against the one it took.
				const FMassMoveTargetFragment& MoveTarget = EntityManager.GetFragmentDataChecked<FMassMoveTargetFragment>(Entity);
				const FVector2D FromSlot = HOLFormation::WorldToBlockOffset(FVector2D(Location) - FVector2D(Order.MarchSlot), LastDirection);
				const FVector2D Wanted = HOLFormation::WorldToBlockOffset(FVector2D(MoveTarget.Forward) * MoveTarget.DesiredSpeed.Get(), LastDirection);
				const FVector2D Taken = HOLFormation::WorldToBlockOffset(FVector2D(Velocity->Value), LastDirection);
				UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %sbackstep step %d unit %d %s phase %s from slot (%.0f, %.0f) wanted (%.0f, %.0f) took (%.0f, %.0f)"),
					*Block.GetTag(), Block.Steps, Unit, *EntityManager.GetConstSharedFragmentDataChecked<FHOLUnitTypeConstants>(Entity).TypeName.ToString(),
					Order.Phase == EHOLMovePhase::FormUp ? TEXT("FormUp") : TEXT("Block"), FromSlot.X, FromSlot.Y, Wanted.X, Wanted.Y, Taken.X, Taken.Y);
			}
		}
		// The re-forming block crawling 2 s (ridge_army: a member just short of the hold, unable to close in, kept its pace
		// near nothing for 17 s): its members slowing it (off their slots by more than BlockLagDistance) leave it, alone.
		const bool bCrawling = Block.bBlending && !bHeld && !bRoundingCorner && HOLFormation::GetBlockSoftPace(MaxGap) < UE::HeroesOfLiberty::Orders::BlockCrawlShare;
		Block.CrawlSteps = bCrawling ? Block.CrawlSteps + 1 : 0;
		if (Block.CrawlSteps >= HOLFormation::BlockMemberStuckSteps)
		{
			Block.CrawlSteps = 0;
			for (int32 Unit = 0; Unit < Block.Entities.Num(); ++Unit)
			{
				if (Gaps[Unit] > HOLFormation::BlockLagDistance)
				{
					UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %sunit %d slowed the re-forming block %d steps (%.0f cm off its slot), left it after %d steps"),
						*Block.GetTag(), Unit, HOLFormation::BlockMemberStuckSteps, Gaps[Unit], Block.Steps);
					CutOff[Unit] = true;
				}
			}
		}
		// A member holding the re-forming block 2 s (MV.4.4, far off its slot: HeldSteps) no longer holds the others: it
		// leaves the block and ends alone.
		for (int32 Unit = Block.Entities.Num() - 1; Unit >= 0; --Unit)
		{
			const FMassEntityHandle Entity = Block.Entities[Unit];
			if (CutOff[Unit] || HOLFormation::IsMemberStuck(Block.HeldSteps[Unit]))
			{
				if (CutOff[Unit])
				{
					UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %sunit %d cut off from its slot by an obstacle, left it after %d steps"), *Block.GetTag(), Unit, Block.Steps);
					EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Entity).ObstaclePushes = 0;
				}
				else
				{
					UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %sunit %d held the block %d steps, left it after %d steps"), *Block.GetTag(), Unit, HOLFormation::BlockMemberStuckSteps, Block.Steps);
				}
				EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Entity).PaceCap = Block.Pace;
				ToFinalLeg(Serial, Entity, Block.Places[Unit]);
				Block.Entities.RemoveAt(Unit);
				Block.Offsets.RemoveAt(Unit);
				Block.Places.RemoveAt(Unit);
				Block.Kinds.RemoveAt(Unit);
				Block.HeldSteps.RemoveAt(Unit);
				Block.Depths.RemoveAt(Unit);
			}
		}
		if (Block.Entities.IsEmpty())
		{
			ReleaseStragglers(Serial, Block);
			Publish(Block);
			It.RemoveCurrent();
			continue;
		}
		Block.Report.BackSteps += bBackStep ? 1 : 0;
		Block.Report.SlowedSteps += bSlowed ? 1 : 0;
		Block.Report.ArrivalBackSteps += bArrivalBackStep ? 1 : 0;
		Block.Report.HeldSteps += bHeld ? 1 : 0;
		Block.Report.MarchSteps = Block.Steps;
		if (!bHeld)
		{
			const double Share = !Block.bBlending ? 1. : bRoundingCorner ? FMath::Max(HOLFormation::GetBlockSoftPace(MaxGap), UE::HeroesOfLiberty::Orders::BlockCornerShare)
				: HOLFormation::GetBlockSoftPace(MaxGap);
			Block.Progress = FMath::Min(Block.Progress + Pace * Share * DeltaTime, Block.Length);
		}

		// The arrival blended into the march (the user's 4th trial): over the last BlendDistance, each unit's target slides
		// from its slot (its file at its depth, kept from now on: its rows close up there) to a final place of its own kind, given once here from the slots where the block would stand at the
		// end (no two ways of one kind crossing), through the others of its order meanwhile.
		if (!Block.bBlending && Block.Length - Block.Progress <= Block.BlendDistance)
		{
			const FVector2D EndPoint = HOLFormation::GetPointOnLine(Block.Path, Block.Length);
			const FVector2D EndDirection = HOLFormation::GetDirectionOnLine(Block.Path, Block.Length, HOLFormation::BlockTurnWindow, Fallback);
			TArray<FVector2D> Starts, Targets;
			for (int32 Unit = 0; Unit < Block.Entities.Num(); ++Unit)
			{
				// Where its file would bring it at its own depth (files on the move, the user's 5th trial).
				Starts.Add(EndPoint + HOLFormation::BlockOffsetToWorld(FVector2D(Block.Depths[Unit], Block.Offsets[Unit].Y), EndDirection));
				Targets.Add(FVector2D(Block.Places[Unit]));
			}
			for (const FMassEntityHandle Entity : Block.Entities)
			{
				Block.Report.FormingAtEnd += EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Entity).Phase == EHOLMovePhase::FormUp ? 1 : 0;
			}
			TArray<int32> PlaceOfUnit;
			HOLFormation::AssignPlacesByKind(Starts, Block.Kinds, Targets, Block.FinalForward, PlaceOfUnit);
			const TArray<FVector> Held = Block.Places;
			for (int32 Unit = 0; Unit < Block.Entities.Num(); ++Unit)
			{
				Block.Places[Unit] = Held.IsValidIndex(PlaceOfUnit[Unit]) ? Held[PlaceOfUnit[Unit]] : Held[Unit];
				FHOLMoveOrderFragment& Order = EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Block.Entities[Unit]);
				Order.bReforming = true;
				SlotClaims.FindOrAdd(GetClaimCell(FVector2D(Block.Places[Unit]))).AddUnique(Block.Entities[Unit]);
			}
			Block.bBlending = true;
		}

		// Near the path's end (the user's 3rd trial, as in AoE4: no rigid turn of the block): each unit straight to a final
		// place of its own kind, given again from where it stands (no two ways of one kind crossing), through the others
		// of its order meanwhile; then the order's final leg (arrival, facing the front, holding it).
		// The path's end: each unit, about on its final place by now, ends its walk there (final leg: arrival, facing the
		// front, holding it).
		if (Block.bBlending && Block.Length - Block.Progress <= 1.)
		{
			for (int32 Unit = 0; Unit < Block.Entities.Num(); ++Unit)
			{
				const FMassEntityHandle Entity = Block.Entities[Unit];
				FHOLMoveOrderFragment& Order = EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Entity);
				const FTransformFragment& Transform = EntityManager.GetFragmentDataChecked<FTransformFragment>(Entity);
				Order.Slot = Block.Places[Unit];
				Order.bReforming = true;
				FVector Hit;
				if (NavData && HOLGateNav::Raycast(NavData, static_cast<int32>(EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity).OwnerPlayer), Transform.GetTransform().GetLocation(), Order.Slot, Hit))
				{
					// Its place is not straight ahead (behind a tree): a path there.
					Order.Phase = EHOLMovePhase::WaitingPath;
					FPathRequest& Request = PendingPaths.AddDefaulted_GetRef();
					Request.OrderSerial = Serial;
					Request.Start = Transform.GetTransform().GetLocation();
					Request.Target = Order.Slot;
					Request.Entities.Add(Entity);
					continue;
				}
				LogFinalLegCaller(EntityManager, Entity, TEXT("BlockEnd"), Order.Slot);
				StartFinalLeg(*World, Transform, EntityManager.GetConstSharedFragmentDataChecked<FHOLUnitTypeConstants>(Entity),
					EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity).OwnerPlayer, Order,
					EntityManager.GetFragmentDataChecked<FMassMoveTargetFragment>(Entity), EntityManager.GetFragmentDataChecked<FMassNavMeshShortPathFragment>(Entity),
					EntityManager.GetFragmentDataChecked<FMassNavMeshCachedPathFragment>(Entity));
			}
			ReleaseStragglers(Serial, Block);
			Block.Report.bArrived = true;
			{
				// The arrival watched (the user's 2nd trial): the straight ways to the places that cross, then the settling.
				FArrivalWatch Watch;
				Watch.Entities = Block.Entities;
				Watch.Places = Block.Places;
				TArray<FVector2D> From;
				for (int32 Unit = 0; Unit < Block.Entities.Num(); ++Unit)
				{
					const FVector Location = EntityManager.GetFragmentDataChecked<FTransformFragment>(Block.Entities[Unit]).GetTransform().GetLocation();
					From.Add(FVector2D(Location));
					Watch.LastOff.Add(FVector::Dist2D(Location, Block.Places[Unit]));
					Block.Report.ArrivalOff = FMath::Max(Block.Report.ArrivalOff, static_cast<float>(Watch.LastOff.Last()));
				}
				const auto Cross = [](const FVector2D& A, const FVector2D& B, const FVector2D& C, const FVector2D& D)
				{
					const auto Side = [](const FVector2D& P, const FVector2D& Q, const FVector2D& R) { return FVector2D::CrossProduct(Q - P, R - P); };
					return Side(A, B, C) * Side(A, B, D) < 0. && Side(C, D, A) * Side(C, D, B) < 0.;
				};
				// Two of one kind whose ways cross would shove each other; two kinds go through each other (a half turn
				// sends the front row through the others to the new front).
				int32 KindCrossings = 0;
				for (int32 First = 0; First < From.Num(); ++First)
				{
					for (int32 Second = First + 1; Second < From.Num(); ++Second)
					{
						if (Cross(From[First], FVector2D(Block.Places[First]), From[Second], FVector2D(Block.Places[Second])))
						{
							Block.Report.Crossings += Block.Kinds[First] == Block.Kinds[Second] ? 1 : 0;
							++KindCrossings;
						}
					}
				}
				UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %sre-forming, %d crossings of one kind, %d in all"), *Block.GetTag(), Block.Report.Crossings, KindCrossings);
				// The stragglers still on their own paths (playtest note 1 of J7b): the block settles when they stand on
				// their places too.
				for (const FBlockMarch::FStraggler& Straggler : Block.Stragglers)
				{
					const FHOLMoveOrderFragment* Order = EntityManager.IsEntityValid(Straggler.Entity) ? EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Straggler.Entity) : nullptr;
					if (Order && Order->OrderSerial == Serial)
					{
						Watch.Entities.Add(Straggler.Entity);
						Watch.Places.Add(Straggler.Place);
						Watch.LastOff.Add(FVector::Dist2D(EntityManager.GetFragmentDataChecked<FTransformFragment>(Straggler.Entity).GetTransform().GetLocation(), Straggler.Place));
					}
				}
				Watch.Report = Block.Report;
				Watch.Serial = Block.Serial;
				Watch.Index = Block.Index;
				Watch.Tag = Block.GetTag();
				Arrivals.Add(It.Key(), MoveTemp(Watch));
			}
			// The files formed by the body (the units still in the block): those that left it as stragglers named after.
			const FString LeftAsStragglers = Block.Report.LeftUnits > 0 ? FString::Printf(TEXT(", %d left it as stragglers"), Block.Report.LeftUnits) : FString();
			UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %sarrived after %d steps of form-up and %d of march (%d held), file gap %.0f cm at most, speed %.0f cm/s at most, %d units left it, files formed after %d steps (%.0f cm marched, -1 never)%s, %d still forming at the re-forming"),
				*Block.GetTag(), Block.Report.FormUpSteps, Block.Steps, Block.Report.HeldSteps, Block.Report.MaxSlotGap, Block.Report.MaxSpeed, Block.Report.LeftUnits,
				Block.Report.JoinSteps, Block.Report.JoinDistance, *LeftAsStragglers, Block.Report.FormingAtEnd);
			UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %s%d stragglers, %d joined it on the way, %d queued behind it, %d units of other blocks merged into it"), *Block.GetTag(), Block.Report.Stragglers, Block.Report.JoinedStragglers, Block.Report.QueuedStragglers, Block.Report.MergedUnits);
			UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %s%d backsteps on the march"), *Block.GetTag(), Block.Report.BackSteps);
			UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %s%d slowed steps on the march"), *Block.GetTag(), Block.Report.SlowedSteps);
			UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %s%d arrival backsteps, %.0f cm walked back"), *Block.GetTag(), Block.Report.ArrivalBackSteps, Block.Report.ArrivalBackDistance);
			// The closest two of its units on the way (the small blocks have no Block report of their own).
			UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %sclosest two units %.0f cm apart on the way"), *Block.GetTag(), Block.Report.MinSpacing);
			Publish(Block);
			It.RemoveCurrent();
			continue;
		}

		// Each unit's slot: its file at its own depth from the block's point (behind the path's start while it starts behind
		// it: on the line of the path's first direction), turned with the path (the user's 5th trial of playtest note 1:
		// files on the move, rows at the arrival); off the navmesh (a tree, an edge), pulled in towards the path, the unit
		// squeezed in. On the march its depth is read from where it stands; from the arrival's blend on it is kept, and
		// its slot slides from there to its place.
		const FVector2D Point = Block.Progress < 0. ? Block.Path[0] + Fallback * Block.Progress : HOLFormation::GetPointOnLine(Block.Path, Block.Progress);
		const FVector2D Direction = Block.Progress < 0. ? Fallback : HOLFormation::GetDirectionOnLine(Block.Path, Block.Progress, HOLFormation::BlockTurnWindow, Fallback);
		// Its corridor (MV.5, the user's rule: B if the detour is not too long, otherwise A): built once for its files' span
		// across, again when units joining it widen it; each file then reads it at its own depth along the path.
		double MinY = 0.;
		double MaxY = 0.;
		for (const FVector2D& Offset : Block.Offsets)
		{
			MinY = FMath::Min(MinY, Offset.Y);
			MaxY = FMath::Max(MaxY, Offset.Y);
		}
		if (!Block.bCorridor || MinY < Block.CorridorMinY - 1. || MaxY > Block.CorridorMaxY + 1.)
		{
			BuildCorridor(Block, MinY, MaxY, EntityManager.GetFragmentDataChecked<FTransformFragment>(Block.Entities[0]).GetTransform().GetLocation().Z, NavData, static_cast<int32>(EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Block.Entities[0]).OwnerPlayer));
		}
		const float ToGo = static_cast<float>(Block.Length - Block.Progress);
		bool bAllInFiles = true;
		double RearDepth = TNumericLimits<double>::Max();
		// D617: the block's members keep their formation's depths relatively to each other (the mean depth they stand at less the
		// mean of their offsets' depths is the block's own shift, none of them is asked to hold the block back or push it on).
		double DepthShift = 0.;
		for (int32 Unit = 0; Unit < Block.Entities.Num(); ++Unit)
		{
			DepthShift += Block.Depths[Unit] - Block.Offsets[Unit].X;
		}
		DepthShift /= FMath::Max(Block.Entities.Num(), 1);
		for (int32 Unit = 0; Unit < Block.Entities.Num(); ++Unit)
		{
			const FMassEntityHandle Entity = Block.Entities[Unit];
			FHOLMoveOrderFragment& Order = EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Entity);
			const FTransformFragment& Transform = EntityManager.GetFragmentDataChecked<FTransformFragment>(Entity);
			const FHOLUnitTypeConstants& Constants = EntityManager.GetConstSharedFragmentDataChecked<FHOLUnitTypeConstants>(Entity);
			const FVector2D Location(Transform.GetTransform().GetLocation());
			const double Z = Transform.GetTransform().GetLocation().Z;
			if (!Block.bBlending)
			{
				Block.Depths[Unit] = HOLFormation::WorldToBlockOffset(Location - Point, Direction).X;
			}
			RearDepth = FMath::Min(RearDepth, Block.Depths[Unit]);
			double Shift = 0.;
			double Squeeze = 1.;
			HOLFormation::GetCorridorAt(Block.CorridorShift, Block.CorridorSqueeze, HOLFormation::CorridorSampleStep,
				FMath::Clamp(Block.Progress + Block.Depths[Unit], 0., Block.Length), Shift, Squeeze);
			FVector Slot(Point + HOLFormation::BlockOffsetToWorld(FVector2D(Block.Depths[Unit], Shift + Squeeze * Block.Offsets[Unit].Y), Direction), Z);
			// Kept as a safety net: an obstacle the corridor missed (a unit, a corner between samples).
			FVector Hit;
			const FVector OnPath(Point, Z);
			if (NavData && UE::HeroesOfLiberty::Orders::IsLineCutForSeat(NavData, static_cast<int32>(EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity).OwnerPlayer), OnPath, Slot, Hit))
			{
				const FVector2D Back = FVector2D(Hit) - Point;
				const double Room = FMath::Max(Back.Size() - Constants.Radius, 0.);
				Slot = FVector(Point + Back.GetSafeNormal() * Room, Z);
			}
			const float WalkSpeed = GetWalkSpeed(Constants, EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity).OwnerPlayer) * TerrainShare;
			if (Block.bBlending)
			{
				// Re-forming: straight to its slot sliding to its place (a member at most BlockCatchUpShare of the pace).
				Slot = FVector(FMath::Lerp(FVector2D(Slot), FVector2D(Block.Places[Unit]), HOLFormation::GetBlockBlend(Block.Length - Block.Progress, Block.BlendDistance)), Z);
				Order.MarchSlot = FVector2f(FVector2D(Slot));
				Order.Slot = Slot;
				const float Speed = Order.Phase == EHOLMovePhase::FormUp ? WalkSpeed : FMath::Min(WalkSpeed, static_cast<float>(Pace * HOLFormation::BlockCatchUpShare));
				SteerInBlock(*World, Transform, Order, EntityManager.GetFragmentDataChecked<FMassMoveTargetFragment>(Entity), Speed, ToGo, Direction);
				continue;
			}
			// On the march: in its file within BlockLagDistance across (a member from then on), else sliding to it.
			Order.MarchSlot = FVector2f(FVector2D(Slot));
			const double Across = HOLFormation::WorldToBlockOffset(FVector2D(Slot) - Location, Direction).Y;
			if (Order.Phase == EHOLMovePhase::FormUp && FMath::Abs(Across) <= HOLFormation::BlockLagDistance)
			{
				Order.Phase = EHOLMovePhase::Block;
			}
			if (Order.Phase == EHOLMovePhase::Block)
			{
				Block.Report.MaxSlotGap = FMath::Max(Block.Report.MaxSlotGap, static_cast<float>(FMath::Abs(Across)));
			}
			else
			{
				bAllInFiles = false;
			}
			// Just pushed out of a fixed obstacle: along the march, not across into it again (ObstacleHold).
				const bool bHolding = Order.ObstacleHold > 0;
				Order.ObstacleHold = bHolding ? Order.ObstacleHold - 1 : 0;
				SteerInFile(Entity, Order, bHolding ? 0. : Across, WalkSpeed, Pace, Direction, ToGo, Block.Offsets[Unit].X + DepthShift - Block.Depths[Unit]);
		}
		// Every unit of the body in its file: its files formed on the move.
		if (bAllInFiles && Block.Report.JoinSteps < 0)
		{
			Block.Report.JoinSteps = Block.Steps;
			Block.Report.JoinDistance = static_cast<float>(Block.Progress + Block.Report.SetBack);
		}

		// The stragglers (the user's trial of playtest note 1 of J7b): never holding the block, each at its own speed. Far
		// from its slot (its queue's point for a queued one, a row behind the block on its path), its own path to its
		// place; within BlockStragglerSteerDistance, the line there clear, straight to it through the units of its order
		// (the Block phase while bStraggler: GetPassThroughSerial), back to a path beyond BlockStragglerPathDistance or
		// with the line cut. Within BlockLagDistance of its slot it is one of the block (no longer going through the
		// others, at the block's pace, a slower one slowing it down). A queued one follows until the arrival's blend; then
		// every straggler still out walks its own path to its place. One given another order, or gone, is dropped.
		for (int32 Index = Block.Stragglers.Num() - 1; Index >= 0; --Index)
		{
			FBlockMarch::FStraggler& Straggler = Block.Stragglers[Index];
			FHOLMoveOrderFragment* Order = EntityManager.IsEntityValid(Straggler.Entity) ? EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Straggler.Entity) : nullptr;
			if (!Order || Order->OrderSerial != Serial)
			{
				Block.Stragglers.RemoveAt(Index);
				continue;
			}
			if (Block.bBlending)
			{
				if (Straggler.bSteering)
				{
					ToOwnPath(Serial, Straggler);
				}
				continue;
			}
			if (Order->Phase == EHOLMovePhase::WaitingPath)
			{
				continue;
			}
			const FTransformFragment& Transform = EntityManager.GetFragmentDataChecked<FTransformFragment>(Straggler.Entity);
			const FVector Location = Transform.GetTransform().GetLocation();
			const double Z = Location.Z;
			// Its slot: its file at the depth of the block's rearmost member (files on the move, the user's 5th trial).
			const FVector Target = Straggler.bQueued
				? FVector(HOLFormation::GetPointOnLine(Block.Path, FMath::Max(Block.Progress + Block.QueueOffset, 0.)), Z)
				: FVector(Point + HOLFormation::BlockOffsetToWorld(FVector2D(RearDepth, Straggler.Offset.Y), Direction), Z);
			const FVector2D FromTarget = HOLFormation::WorldToBlockOffset(FVector2D(Location) - FVector2D(Target), Direction);
			const double Distance = FVector::Dist2D(Location, Target);
			const double Reach = Straggler.bSteering ? HOLFormation::BlockStragglerPathDistance : HOLFormation::BlockStragglerSteerDistance;
			FVector Hit;
			const bool bClear = Distance <= Reach && !(NavData && UE::HeroesOfLiberty::Orders::IsLineCutForSeat(NavData, static_cast<int32>(EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Straggler.Entity).OwnerPlayer), Location, Target, Hit));
			if (!bClear)
			{
				if (Straggler.bSteering)
				{
					ToOwnPath(Serial, Straggler);
				}
				continue;
			}
			const FHOLUnitTypeConstants& Constants = EntityManager.GetConstSharedFragmentDataChecked<FHOLUnitTypeConstants>(Straggler.Entity);
			if (!Straggler.bSteering)
			{
				Straggler.bSteering = true;
				FMassNavMeshShortPathFragment& ShortPath = EntityManager.GetFragmentDataChecked<FMassNavMeshShortPathFragment>(Straggler.Entity);
				FMassNavMeshCachedPathFragment& CachedPath = EntityManager.GetFragmentDataChecked<FMassNavMeshCachedPathFragment>(Straggler.Entity);
				ShortPath.Reset();
				CachedPath.NavPath.Reset();
				CachedPath.Corridor.Reset();
				CachedPath.PathSource = EMassNavigationPathSource::Unset;
			}
			Order->Slot = Target;
			if (!Straggler.bQueued && FromTarget.X >= -HOLFormation::BlockLagDistance && FMath::Abs(FromTarget.Y) <= HOLFormation::BlockLagDistance)
			{
				// One of the block once it caught up with its last row's depth in its file: going through the units of its
				// order of other kinds of rows only (its RowKind, as the others of the block: GetPassThroughKind), at its
				// pace (the slower of the two).
				Block.Entities.Add(Straggler.Entity);
				Block.Offsets.Add(Straggler.Offset);
				Block.Places.Add(Straggler.Place);
				Block.Kinds.Add(Straggler.Kind);
				Block.HeldSteps.Add(0);
				Block.Depths.Add(RearDepth);
				Order->bStraggler = false;
				Order->RowKind = static_cast<uint8>(FMath::Clamp(Straggler.Kind + 1, 1, 255));
				Order->Phase = EHOLMovePhase::Block;
				if (Straggler.Speed > 0.f && Straggler.Speed < Block.Pace)
				{
					Block.Pace = Straggler.Speed;
					Block.Report.Pace = Block.Pace;
				}
				Order->MarchSpeed = Block.Pace;
				Order->MarchSlot = FVector2f(FVector2D(Target));
				const float Speed = FMath::Min(GetWalkSpeed(Constants, EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Straggler.Entity).OwnerPlayer) * TerrainShare, static_cast<float>(Block.Pace * Scale * HOLFormation::BlockCatchUpShare));
				SteerOnMarch(Straggler.Entity, *Order, Target, Speed, Block.Pace * Scale, Direction, static_cast<float>(Block.Length - Block.Progress));
				++Block.Report.JoinedStragglers;
				UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %sa straggler joined the block after %d steps of march, %.0f cm from its slot, %s, pace %.0f cm/s"),
					*Block.GetTag(), Block.Steps, Distance, Straggler.bQueued ? TEXT("queued") : TEXT("its slot in the last row"), Block.Pace);
				Block.Stragglers.RemoveAt(Index);
				continue;
			}
			// Straight to its slot through the units of its order (Block phase while bStraggler), at its own speed; a queued
			// one at its queue's point keeps the block's pace.
			// Ahead of it (a straggler that started ahead of the block), never turning back either (SteerOnMarch).
			Order->Phase = EHOLMovePhase::Block;
			Order->MarchSlot = FVector2f(FVector2D(Target));
			const float OwnSpeed = GetWalkSpeed(Constants, EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Straggler.Entity).OwnerPlayer) * TerrainShare;
			const float Speed = Straggler.bQueued && Distance <= HOLFormation::BlockSoftHoldDistance
				? FMath::Min(OwnSpeed, static_cast<float>(Pace * HOLFormation::BlockCatchUpShare)) : OwnSpeed;
			SteerOnMarch(Straggler.Entity, *Order, Target, Speed, Pace, Direction, static_cast<float>(Block.Length - Block.Progress));
		}
		Publish(Block);
	}
}

void UHOLUnitOrderProcessor::BuildCorridor(FBlockMarch& Block, const double MinY, const double MaxY, const double Z, const ANavigationData* NavData, const int32 UnitSeat)
{
	// A sample every CorridorSampleStep along the path, two raycasts across (left, right) on the navmesh, eroded by the
	// units' radius: the free distance is a unit centre's, less CorridorMargin.
	Block.bCorridor = true;
	Block.CorridorMinY = MinY;
	Block.CorridorMaxY = MaxY;
	Block.CorridorShift.Reset();
	Block.CorridorSqueeze.Reset();
	if (NavData == nullptr || Block.Path.Num() < 2)
	{
		return;
	}
	const double MaxShift = FMath::Max(0.5 * (MaxY - MinY), HOLFormation::CorridorMinShift);
	const double Reach = FMath::Min(FMath::Max(-MinY, MaxY) + MaxShift + HOLFormation::CorridorMargin, HOLFormation::CorridorMaxReach);
	const int32 Count = FMath::FloorToInt32(Block.Length / HOLFormation::CorridorSampleStep) + 1;
	TArray<double> FreeLeft;
	TArray<double> FreeRight;
	FreeLeft.Reserve(Count);
	FreeRight.Reserve(Count);
	const FVector2D Fallback = HOLFormation::GetDirectionOnLine(Block.Path, 0., HOLFormation::BlockTurnWindow, FVector2D(1., 0.));
	for (int32 Sample = 0; Sample < Count; ++Sample)
	{
		const double Distance = FMath::Min(Sample * HOLFormation::CorridorSampleStep, Block.Length);
		const FVector2D Point = HOLFormation::GetPointOnLine(Block.Path, Distance);
		const FVector2D Direction = HOLFormation::GetDirectionOnLine(Block.Path, Distance, HOLFormation::BlockTurnWindow, Fallback);
		const FVector2D Right(-Direction.Y, Direction.X);
		const FVector Start(Point, Z);
		const auto FreeTowards = [&](const FVector2D& Side)
		{
			FVector Hit;
			return UE::HeroesOfLiberty::Orders::IsLineCutForSeat(NavData, UnitSeat, Start, FVector(Point + Side * Reach, Z), Hit)
				? FMath::Max(FVector2D::Distance(FVector2D(Hit), Point) - HOLFormation::CorridorMargin, 0.) : Reach;
		};
		double Left = FreeTowards(-Right);
		double RightFree = FreeTowards(Right);
		if (Left <= 0. && RightFree <= 0.)
		{
			// Both sides shut: the point is off the navmesh (a height the query missed), nothing known there.
			Left = Reach;
			RightFree = Reach;
		}
		FreeLeft.Add(Left);
		FreeRight.Add(RightFree);
	}
	HOLFormation::MakeCorridor(FreeLeft, FreeRight, HOLFormation::CorridorSampleStep, MinY, MaxY, MaxShift,
		FMath::Tan(FMath::DegreesToRadians(HOLFormation::FileSlideMaxAngle)), Block.CorridorShift, Block.CorridorSqueeze);
	double MostShift = 0.;
	double LeastSqueeze = 1.;
	for (int32 Sample = 0; Sample < Block.CorridorShift.Num(); ++Sample)
	{
		MostShift = FMath::Abs(Block.CorridorShift[Sample]) > FMath::Abs(MostShift) ? Block.CorridorShift[Sample] : MostShift;
		LeastSqueeze = FMath::Min(LeastSqueeze, Block.CorridorSqueeze[Sample]);
	}
	UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %scorridor of %d samples (files %.0f to %.0f cm across), shift %.0f cm at most, squeeze %.2f at least"),
		*Block.GetTag(), Count, MinY, MaxY, MostShift, LeastSqueeze);
}

void UHOLUnitOrderProcessor::WatchArrivals(FMassEntityManager& EntityManager)
{
	for (auto It = Arrivals.CreateIterator(); It; ++It)
	{
		FArrivalWatch& Watch = It.Value();
		++Watch.Steps;
		bool bAllThere = true;
		for (int32 Unit = 0; Unit < Watch.Entities.Num(); ++Unit)
		{
			const FMassEntityHandle Entity = Watch.Entities[Unit];
			const FHOLMoveOrderFragment* Order = EntityManager.IsEntityValid(Entity) ? EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Entity) : nullptr;
			if (!Order || Order->OrderSerial != Watch.Serial)
			{
				continue;
			}
			const FVector Location = EntityManager.GetFragmentDataChecked<FTransformFragment>(Entity).GetTransform().GetLocation();
			const double Off = FVector::Dist2D(Location, Watch.Places[Unit]);
			Watch.Report.Pushes += Off > Watch.LastOff[Unit] + 2. ? 1 : 0;
			Watch.LastOff[Unit] = Off;
			const FMassVelocityFragment* Velocity = EntityManager.GetFragmentDataPtr<FMassVelocityFragment>(Entity);
			bAllThere &= Off <= HOLFormation::FormUpTolerance && (!Velocity || Velocity->Value.Size2D() < 20.);
		}
		if (bAllThere || Watch.Steps >= 400)
		{
			// Settled: they keep clear of each other again.
			for (const FMassEntityHandle Entity : Watch.Entities)
			{
				FHOLMoveOrderFragment* Order = EntityManager.IsEntityValid(Entity) ? EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Entity) : nullptr;
				if (Order && Order->OrderSerial == Watch.Serial)
				{
					Order->bReforming = false;
				}
			}
			Watch.Report.SettleSteps = bAllThere ? Watch.Steps : -1;
			UE_LOG(LogHOLSimulation, Display, TEXT("Block march: %ssettled after %d steps, %d crossings, %d pushes, %.0f cm from its place at most at the end"),
				*Watch.Tag, Watch.Report.SettleSteps, Watch.Report.Crossings, Watch.Report.Pushes, Watch.Report.ArrivalOff);
			if (Watch.Serial == LastBlockSerial && Watch.Index == 0)
			{
				LastBlockReport = Watch.Report;
			}
			It.RemoveCurrent();
		}
	}
}

void UHOLUnitOrderProcessor::ApplyCombatOrder(FMassEntityManager& EntityManager, const UWorld& World, const FHOLMoveOrder& Order,
	const TConstArrayView<FMassEntityHandle> Entities, const FMassEntityHandle AttackTarget)
{
	for (const FMassEntityHandle Entity : Entities)
	{
		if (FHOLGatherFragment* Gather = EntityManager.GetFragmentDataPtr<FHOLGatherFragment>(Entity); Gather && Gather->IsGathering())
		{
			Gather->Phase = EHOLGatherPhase::None;
			Gather->SourceIndex = INDEX_NONE;
			Gather->bWalkIssued = false;
		}
		if (FHOLBuildFragment* Build = EntityManager.GetFragmentDataPtr<FHOLBuildFragment>(Entity))
		{
			Build->Clear();
		}
		// Stands dead where it is (as an arrival, D290): its order serial cleared, a path still to come is not applied.
		FMassMoveTargetFragment& MoveTarget = EntityManager.GetFragmentDataChecked<FMassMoveTargetFragment>(Entity);
		MoveTarget.Center = EntityManager.GetFragmentDataChecked<FTransformFragment>(Entity).GetTransform().GetLocation();
		MoveTarget.DistanceToGoal = 0.f;
		MoveTarget.CreateNewAction(EMassMovementAction::Stand, World);
		EntityManager.GetFragmentDataChecked<FMassDesiredMovementFragment>(Entity).DesiredVelocity = FVector::ZeroVector;
		FHOLMoveOrderFragment& MoveOrder = EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Entity);
		MoveOrder.Phase = EHOLMovePhase::None;
		// ELROND-1121se: a combat order CUTS the player's march without finishing it; the engine's march note goes with it, or UHOLDeployProcessor reads "march ended" and mounts it on the spot (Toggle) while the target is out of reach.
		if (FHOLDeployFragment* CutDeploy = EntityManager.GetFragmentDataPtr<FHOLDeployFragment>(Entity))
		{
			CutDeploy->bMarching = 0;
		}
		MoveOrder.OrderSerial = 0;
		MoveOrder.bFormation = false;
		MoveOrder.MarchSpeed = 0.f;
		MoveOrder.PlaceHold.Clear();
		MoveOrder.bFacesFront = false;
		MoveOrder.bReforming = false;
		MoveOrder.bStraggler = false;
		MoveOrder.MarchDirection = FVector2f::ZeroVector;
		EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity).Activity = EHOLUnitActivity::Idle;
		if (FHOLCombatFragment* Combat = EntityManager.GetFragmentDataPtr<FHOLCombatFragment>(Entity))
		{
			Combat->Disengage();
			Combat->Mode = Order.Kind == EHOLOrderKind::Hold ? EHOLCombatMode::Hold : EHOLCombatMode::Normal;
			if (Order.Kind == EHOLOrderKind::Attack)
			{
				Combat->Target = AttackTarget;
				Combat->bOrderedTarget = true;
			}
			// D345: struck until it falls, whatever enemy unit comes (only an attack-move puts the enemy units first).
			if (Order.Kind == EHOLOrderKind::AttackBuilding)
			{
				Combat->TargetBuilding = Order.TargetBuilding;
				Combat->OrderedBuilding = Order.TargetBuilding; // its order until it falls, its queue (Shift) behind it
			}
		}
	}
	if (Order.Kind == EHOLOrderKind::AttackBuilding)
	{
		// EtapeDefini O.7 (a crowd, AoE4): no place per unit (J's and O.5's places dropped); each walks straight to the wall
		// and strikes once in reach (UHOLCombatProcessor).
		const AHOLBuilding* Building = Order.TargetBuilding.Get();
		UE_LOG(LogHOLSimulation, Display, TEXT("Attack order of slot %d for %d units on building %s of slot %d"), Order.PlayerIndex, Entities.Num(),
			Building ? *Building->GetTypeName().ToString() : TEXT("?"), Building ? Building->GetOwnerPlayer() : -1);
		return;
	}
	UE_LOG(LogHOLSimulation, Display, TEXT("%s order of slot %d for %d units%s"), Order.Kind == EHOLOrderKind::Attack ? TEXT("Attack")
		: Order.Kind == EHOLOrderKind::Hold ? TEXT("Hold") : TEXT("Stop"), Order.PlayerIndex, Entities.Num(),
		Order.Kind == EHOLOrderKind::Attack ? *FString::Printf(TEXT(" on #%u"), Order.TargetUnitId) : TEXT(""));
}

HOLOrderChain::FStep UHOLUnitOrderProcessor::MakeChainStep(const FHOLMoveOrder& Order)
{
	return Order.bRally ? HOLOrderChain::FStep::MakeRally(Order.Target)
		: Order.Kind == EHOLOrderKind::Attack ? HOLOrderChain::FStep::MakeAttack(Order.TargetUnitId)
		: Order.Kind == EHOLOrderKind::AttackBuilding ? HOLOrderChain::FStep::MakeAttackBuilding(Order.TargetBuilding.IsValid() ? Order.TargetBuilding->GetUniqueID() : 0u)
		: Order.Kind == EHOLOrderKind::DropOff ? HOLOrderChain::FStep::MakeDeposit(Order.TargetBuilding.IsValid() ? Order.TargetBuilding->GetUniqueID() : 0u)
		: Order.Kind == EHOLOrderKind::Gather ? HOLOrderChain::FStep::MakeGather(Order.SourceIndex)
		: Order.Kind == EHOLOrderKind::Build ? HOLOrderChain::FStep::MakeBuild(Order.TargetBuilding.IsValid() ? Order.TargetBuilding->GetUniqueID() : 0u)
		: HOLOrderChain::FStep::MakeMove(Order.Target, Order.Kind == EHOLOrderKind::AttackMove);
}

void UHOLUnitOrderProcessor::GetChainUnitIds(TArray<uint32>& OutUnitIds) const
{
	MoveQueueOfUnit.GetKeys(OutUnitIds);
	for (const TPair<uint32, FChainHead>& Pair : ChainHeadOfUnit)
	{
		OutUnitIds.AddUnique(Pair.Key);
	}
}

void UHOLUnitOrderProcessor::GetChainSteps(const uint32 UnitId, TArray<HOLOrderChain::FStep>& OutSteps) const
{
	OutSteps.Reset();
	if (const FChainHead* Head = ChainHeadOfUnit.Find(UnitId))
	{
		OutSteps.Add(Head->Step);
	}
	AppendQueuedSteps(UnitId, OutSteps);
}

void UHOLUnitOrderProcessor::AppendQueuedSteps(const uint32 UnitId, TArray<HOLOrderChain::FStep>& OutSteps) const
{
	if (const TArray<uint32>* Queue = MoveQueueOfUnit.Find(UnitId))
	{
		for (const uint32 QueuedId : *Queue)
		{
			if (const FQueuedMove* Queued = QueuedMoves.Find(QueuedId))
			{
				OutSteps.Add(MakeChainStep(Queued->Order));
			}
		}
	}
}

void UHOLUnitOrderProcessor::ForgetMoveQueue(const uint32 UnitId)
{
	ChainHeadOfUnit.Remove(UnitId);
	TArray<uint32> Queue;
	if (!MoveQueueOfUnit.RemoveAndCopyValue(UnitId, Queue))
	{
		return;
	}
	for (const uint32 QueuedId : Queue)
	{
		if (FQueuedMove* Queued = QueuedMoves.Find(QueuedId))
		{
			Queued->Members.Remove(UnitId);
		}
	}
}

void UHOLUnitOrderProcessor::IssueToWorkQueue(UHOLCommandSubsystem& Commands, const FHOLMoveOrder& Order, const TConstArrayView<uint32> UnitIds)
{
	if (UnitIds.IsEmpty())
	{
		return;
	}
	// Their chain drawn as a player's order's (D328).
	TOptional<UHOLCommandSubsystem::FPlayerOrderScope> PlayerOrder;
	if (Order.bChain)
	{
		PlayerOrder.Emplace(Commands);
	}
	switch (Order.Kind)
	{
	case EHOLOrderKind::Gather:
		Commands.IssueGatherOrder(UnitIds, Order.SourceIndex, Order.PlayerIndex, /*bQueue*/ true);
		break;
	case EHOLOrderKind::Build:
		if (AHOLBuilding* Site = Order.TargetBuilding.Get())
		{
			FHOLBuildOrder BuildOrder;
			BuildOrder.UnitIds.Append(UnitIds.GetData(), UnitIds.Num());
			BuildOrder.Building = Site;
			BuildOrder.PlayerIndex = Order.PlayerIndex;
			BuildOrder.bQueue = true;
			Commands.IssueBuildOrder(BuildOrder);
		}
		break;
	case EHOLOrderKind::DropOff:
		Commands.IssueDropOffOrder(UnitIds, Order.TargetBuilding.Get(), Order.PlayerIndex, /*bQueue*/ true);
		break;
	default:
		break;
	}
}

void UHOLUnitOrderProcessor::ApplyWorkOrder(FMassEntityManager& EntityManager, const UHOLUnitSubsystem& Units, UHOLCommandSubsystem& Commands,
	const FHOLMoveOrder& Order, const TConstArrayView<uint32> UnitIds)
{
	// Shift's order of the gathering or the builders (EtapeDefini L.6): a unit with no queue of work starts it at once (as
	// Shift + a tree or a site did before L.6 for a unit that walked nothing), one with a queue of work gets it after.
	IssueToWorkQueue(Commands, Order, UnitIds);
	WorkStartedNow.Append(UnitIds);
	// The work orders right after it in a unit's queue of moves (Shift + P, Shift + a tree, Shift + a site): to its queue of
	// work after it, or they would be forgotten with its queue of moves once it works. Each unit's in the order given: the
	// identifiers of the queued moves grow.
	TMap<uint32, TArray<uint32>> UnitsOfQueued;
	for (const uint32 UnitId : UnitIds)
	{
		TArray<uint32>* Queue = MoveQueueOfUnit.Find(UnitId);
		while (Queue && !Queue->IsEmpty())
		{
			FQueuedMove* Queued = QueuedMoves.Find((*Queue)[0]);
			if (!Queued || (Queued->Order.Kind != EHOLOrderKind::Gather && Queued->Order.Kind != EHOLOrderKind::Build
				&& Queued->Order.Kind != EHOLOrderKind::DropOff))
			{
				break;
			}
			UnitsOfQueued.FindOrAdd((*Queue)[0]).Add(UnitId);
			Queued->Members.Remove(UnitId);
			Queue->RemoveAt(0);
		}
		if (Queue && Queue->IsEmpty())
		{
			MoveQueueOfUnit.Remove(UnitId);
		}
		// Moves left after that work (Shift + P, Shift + a placement, Shift + Q; EtapeDefini M.1): kept until its queue of
		// work is done (StartQueuedMoves), and it stands idle then, not on to its camp's source or a nearby site.
		else if (Queue)
		{
			const FMassEntityHandle Entity = Units.FindEntity(UnitId);
			if (FHOLBuildFragment* Build = EntityManager.IsEntityValid(Entity) ? EntityManager.GetFragmentDataPtr<FHOLBuildFragment>(Entity) : nullptr)
			{
				Build->bMovesAfter = true;
			}
		}
	}
	UnitsOfQueued.KeySort(TLess<uint32>());
	for (const TPair<uint32, TArray<uint32>>& Pair : UnitsOfQueued)
	{
		if (const FQueuedMove* Queued = QueuedMoves.Find(Pair.Key))
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Queued work handed to the queue of work of %d units (%.0f, %.0f)"), Pair.Value.Num(),
				Queued->Order.Target.X, Queued->Order.Target.Y);
			IssueToWorkQueue(Commands, Queued->Order, Pair.Value);
		}
	}
}

namespace
{
	/** An attack-move not over yet (the user's trial of J7b): its unit fights all it finds, then walks on to its slot; only
	 * there, with nobody left in reach of its search, does the combat processor end it. With the melee off, it never would. */
	bool IsAttackMoveOn(const FHOLCombatFragment* Combat)
	{
		static const IConsoleVariable* CombatEnabled = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Combat.Enabled"));
		return Combat && Combat->Mode == EHOLCombatMode::AttackMove && (!CombatEnabled || CombatEnabled->GetInt() != 0);
	}
}

void UHOLUnitOrderProcessor::StartQueuedMoves(FMassEntityManager& EntityManager)
{
	if (QueuedMoves.IsEmpty() && ChainHeadOfUnit.IsEmpty())
	{
		return;
	}
	const UWorld* World = EntityManager.GetWorld();
	const UHOLUnitSubsystem* Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	if (Units == nullptr)
	{
		return;
	}
	// A unit gone, or put to work (gathering, building), leaves its moves; not one on its way to unload by its player's order
	// (D485, L.5b): its queue goes on after the unload. Nor one given its unload in this step (L.6): still gathering until
	// the gathering applies it, after this processor (Shift + D then Shift + B at once: B was forgotten).
	TArray<uint32> Gone;
	for (const TPair<uint32, TArray<uint32>>& Pair : MoveQueueOfUnit)
	{
		const FMassEntityHandle Entity = Units->FindEntity(Pair.Key);
		const bool bValid = EntityManager.IsEntityValid(Entity);
		const FHOLGatherFragment* Gather = bValid ? EntityManager.GetFragmentDataPtr<FHOLGatherFragment>(Entity) : nullptr;
		const FHOLBuildFragment* Build = bValid ? EntityManager.GetFragmentDataPtr<FHOLBuildFragment>(Entity) : nullptr;
		// Nor one whose moves were queued after its queue of work (Shift, EtapeDefini M.1): they wait for it.
		const bool bWorkFirst = Build && Build->IsBuilding() && Build->bMovesAfter;
		if (!bValid || (!DroppingNow.Contains(Pair.Key) && !bWorkFirst
			&& ((Gather && Gather->IsGathering() && !Gather->IsDroppingOff()) || (Build && Build->IsBuilding()))))
		{
			Gone.Add(Pair.Key);
		}
	}
	for (const uint32 UnitId : Gone)
	{
		ForgetMoveQueue(UnitId);
	}
	// Chains (D328): a unit with no queue left keeps its line until its last step is over (a short grace for its start).
	for (auto It = ChainHeadOfUnit.CreateIterator(); It; ++It)
	{
		if (MoveQueueOfUnit.Contains(It.Key()) || StepCount - It.Value().SinceStep < 10)
		{
			continue;
		}
		const FMassEntityHandle Entity = Units->FindEntity(It.Key());
		const FHOLMoveOrderFragment* Move = EntityManager.IsEntityValid(Entity) ? EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Entity) : nullptr;
		const FHOLCombatFragment* Combat = Move ? EntityManager.GetFragmentDataPtr<FHOLCombatFragment>(Entity) : nullptr;
		const bool bWalking = Move && Move->Phase != EHOLMovePhase::None && !Move->PlaceHold.bReturning;
		const bool bFighting = (Combat && (Combat->bOrderedTarget || Combat->OrderedBuilding.IsValid() || Combat->bAttackMoveDetour)) || IsAttackMoveOn(Combat);
		// A task's walks (gathering, building: their own chains, or none) and a death end the player's move too.
		const FHOLGatherFragment* Gather = Move ? EntityManager.GetFragmentDataPtr<FHOLGatherFragment>(Entity) : nullptr;
		const FHOLBuildFragment* Build = Move ? EntityManager.GetFragmentDataPtr<FHOLBuildFragment>(Entity) : nullptr;
		const FHOLUnitStateFragment* State = Move ? EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(Entity) : nullptr;
		// A drop-off its player gave (D485, L.5b) keeps its line until unloaded (given in this step: from the next one).
		const bool bDroppingOff = (Gather && Gather->IsDroppingOff() && !(Build && Build->IsBuilding())) || DroppingNow.Contains(It.Key());
		const bool bOnTask = (Gather && Gather->IsGathering() && !bDroppingOff) || (Build && Build->IsBuilding()) || !State || State->CurrentHealth <= 0;
		if ((!bWalking && !bFighting && !bDroppingOff) || bOnTask)
		{
			It.RemoveCurrent();
		}
	}
	// A unit whose queued move starts in this pass stands still until the next step applies it: the move after it in its
	// queue must not start in the same pass, or both are applied together and the later one overrides it (P1, P2, P3:
	// P2 skipped, the user's trial of J7b).
	TSet<uint32> StartedNow;
	for (auto It = QueuedMoves.CreateIterator(); It; ++It)
	{
		FQueuedMove& Queued = It.Value();
		if (Queued.Members.IsEmpty())
		{
			It.RemoveCurrent();
			continue;
		}
		// Every unit still in it has it at the head of its queue, has ended its walk and its attack-move (a unit that stands to
		// strike has ended its walk, not its attack-move: the next step waited for neither the fight nor the slot).
		bool bReady = true;
		for (const uint32 UnitId : Queued.Members)
		{
			// Nor one given a drop-off or work in this step (D485, L.6): the gathering and the builders apply it after this
			// processor; seen standing here, the next move started at once and the gathering's walk then replaced it (the
			// user's 2nd trial: P, D, B: it went to D and stood there, B never walked).
			if (StartedNow.Contains(UnitId) || DroppingNow.Contains(UnitId) || WorkStartedNow.Contains(UnitId))
			{
				bReady = false;
				break;
			}
			const TArray<uint32>* Queue = MoveQueueOfUnit.Find(UnitId);
			const FMassEntityHandle Entity = Units->FindEntity(UnitId);
			const FHOLMoveOrderFragment* Move = EntityManager.IsEntityValid(Entity) ? EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Entity) : nullptr;
			const FHOLCombatFragment* Combat = Move ? EntityManager.GetFragmentDataPtr<FHOLCombatFragment>(Entity) : nullptr;
			const FHOLGatherFragment* Gather = Move ? EntityManager.GetFragmentDataPtr<FHOLGatherFragment>(Entity) : nullptr;
			// Its queue of work first (M.1): the builders' step leaves it idle once it is done.
			const FHOLBuildFragment* Build = Move ? EntityManager.GetFragmentDataPtr<FHOLBuildFragment>(Entity) : nullptr;
			if (!Queue || Queue->IsEmpty() || (*Queue)[0] != It.Key() || !Move || (Build && Build->IsBuilding())
				|| !HOLOrderChain::IsCurrentOrderOver(Move->Phase != EHOLMovePhase::None && !Move->PlaceHold.bReturning, Combat && Combat->bOrderedTarget,
					Combat && Combat->OrderedBuilding.IsValid(), IsAttackMoveOn(Combat), Gather && Gather->IsDroppingOff()))
			{
				bReady = false;
				break;
			}
		}
		if (!bReady)
		{
			continue;
		}
		FHOLMoveOrder& Started = StartedQueuedMoves.Add_GetRef(Queued.Order);
		Started.UnitIds = Queued.Members;
		for (const uint32 UnitId : Queued.Members)
		{
			StartedNow.Add(UnitId);
			ChainHeadOfUnit.Add(UnitId, {MakeChainStep(Queued.Order), StepCount});
			TArray<uint32>& Queue = MoveQueueOfUnit.FindChecked(UnitId);
			Queue.RemoveAt(0);
			if (Queue.IsEmpty())
			{
				MoveQueueOfUnit.Remove(UnitId);
			}
		}
		if (Started.Kind == EHOLOrderKind::AttackBuilding)
		{
			const AHOLBuilding* Building = Started.TargetBuilding.Get();
			UE_LOG(LogHOLSimulation, Display, TEXT("Queued attack started for %d units on building %s of slot %d"), Started.UnitIds.Num(),
				Building ? *Building->GetTypeName().ToString() : TEXT("(gone)"), Building ? Building->GetOwnerPlayer() : -1);
		}
		else if (Started.Kind == EHOLOrderKind::DropOff)
		{
			const AHOLBuilding* Building = Started.TargetBuilding.Get();
			UE_LOG(LogHOLSimulation, Display, TEXT("Queued drop-off started for %d units at %s"), Started.UnitIds.Num(),
				Building ? *Building->GetTypeName().ToString() : TEXT("(gone)"));
		}
		else if (Started.Kind == EHOLOrderKind::Gather)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Queued gather started for %d units on source %d"), Started.UnitIds.Num(), Started.SourceIndex);
		}
		else if (Started.Kind == EHOLOrderKind::Build)
		{
			const AHOLBuilding* Site = Started.TargetBuilding.Get();
			UE_LOG(LogHOLSimulation, Display, TEXT("Queued build started for %d units on %s"), Started.UnitIds.Num(),
				Site ? *Site->GetTypeName().ToString() : TEXT("(gone)"));
		}
		else
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Queued move started for %d units to (%.0f, %.0f)"), Started.UnitIds.Num(), Started.Target.X, Started.Target.Y);
		}
		It.RemoveCurrent();
	}
}

void UHOLUnitOrderProcessor::ServePathRequests(FMassEntityManager& EntityManager, UNavigationSystemV1* NavSystem, const ANavigationData* NavData)
{
	using namespace UE::HeroesOfLiberty::Orders;
	UWorld* World = EntityManager.GetWorld();
	if (World == nullptr || PendingPaths.Num() == 0)
	{
		return;
	}
	const UHOLSimulationSettings* Settings = GetDefault<UHOLSimulationSettings>();
	const int32 Budget = PathBudgetOverride >= 0 ? PathBudgetOverride : Settings->PathRequestsPerStep;
	const UHOLTerrainSubsystem* Terrain = World->GetSubsystem<UHOLTerrainSubsystem>();

	int32 Served = 0;
	int32 Next = 0;
	for (; Next < PendingPaths.Num(); ++Next)
	{
		FPathRequest& Request = PendingPaths[Next];
		// Its units that still follow this order (a newer order replaces a path not yet computed).
		Request.Entities.RemoveAll([&EntityManager, &Request](const FMassEntityHandle Entity)
		{
			return !EntityManager.IsEntityValid(Entity)
				|| EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Entity).OrderSerial != Request.OrderSerial;
		});
		if (Request.Entities.Num() == 0)
		{
			continue;
		}

		// A task's walk between the same cells as a kept one takes its path (D305): no request, nothing off the budget.
		const bool bReuse = Request.bReusable && ReusePaths != 0 && DirectPaths == 0 && NavData;
		const FIntVector4 ReuseKey = bReuse ? GetReuseKey(Request.Start, Request.Target) : FIntVector4();
		FReusedPath* Kept = bReuse ? ReusedPaths.Find(ReuseKey) : nullptr;
		// A kept straight walk is straight between its own points: this one, between others of the same cells, only if
		// the navmesh lets it walk straight (one ray, much cheaper than a path; a tree may stand between).
		FVector Hit;
		const bool bCheckKept = Kept && (Kept->Corridor.IsValid() ? CheckReusedDetour != 0 : CheckReusedStraight != 0);
		const bool bStraightBlocked = bCheckKept && HOLGateNav::Raycast(NavData, static_cast<int32>(EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Request.Entities[0]).OwnerPlayer), Request.Start, Request.Target, Hit);
		bool bWalkStraight = false;
		if (Kept && !Kept->Corridor.IsValid() && bStraightBlocked)
		{
			Kept = nullptr;
		}
		else if (Kept && Kept->Corridor.IsValid() && bCheckKept)
		{
			// A kept detour is another walk's (D308): this one goes straight when it can; else it takes the detour only if
			// it sees its first corner, its last corner sees its target, and it walks no farther than the kept walk did
			// (the user's trial of J5b.2: gatherers went around the wood for a tree beside them).
			const TArray<FNavPathPoint>& Points = Kept->Path->GetPathPoints();
			if (!bStraightBlocked)
			{
				bWalkStraight = true;
			}
			else
			{
				const double KeptRatio = GetPathLength(Points) / FMath::Max(FVector::Dist2D(Points[0].Location, Points.Last().Location), 1.);
				const double Allowed = FVector::Dist2D(Request.Start, Request.Target) * FMath::Max(KeptRatio, 1.) * ReusedDetourRatioMargin + DetourSlack;
				if (GetSplicedLength(Points, Request.Start, Request.Target) > Allowed
					|| HOLGateNav::Raycast(NavData, static_cast<int32>(EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Request.Entities[0]).OwnerPlayer), Request.Start, Points[1].Location, Hit)
					|| HOLGateNav::Raycast(NavData, static_cast<int32>(EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Request.Entities[0]).OwnerPlayer), Points[Points.Num() - 2].Location, Request.Target, Hit))
				{
					Kept = nullptr;
				}
			}
		}
		FNavPathSharedPtr Path;
		TSharedPtr<FNavCorridor> Corridor;
		// A partial path of a single point: the unit already stands as near its target as it can get (J6b.2: shut in by
		// buildings); where that point is.
		bool bNoWay = false;
		FVector NoWayEnd = FVector::ZeroVector;
		if (Kept)
		{
			Kept->LastUsedStep = StepCount;
			Path = bWalkStraight ? FNavPathSharedPtr() : Kept->Path;
			Corridor = bWalkStraight ? TSharedPtr<FNavCorridor>() : Kept->Corridor;
			++TotalPathsReused;
		}
		else
		{
			if (Budget > 0 && Served >= Budget)
			{
				break;
			}
			++Served;
			if (NavSystem && NavData && DirectPaths == 0)
			{
				// Failing that, as far as an order's target is looked for (1000 cm): a unit born in a building (S7) is up to
				// ~8 m from the navmesh; at 500 cm it found no start and walked straight to its slot, into the building (D310).
				FNavLocation Start;
				const FVector StartExtent(500.f, 500.f, 500.f);
				if (NavSystem->ProjectPointToNavigation(Request.Start, Start, StartExtent, NavData)
					|| NavSystem->ProjectPointToNavigation(Request.Start, Start, FVector(Settings->OrderTargetProjectionExtent), NavData))
				{
					// CELEBORN-1213 (D892): the path of the request's units (one order, one seat) crosses the gates their seat is let through only.
					const FPathFindingQuery Query(World, *NavData, Start.Location, Request.Target, HOLGateNav::GetUnitFilter(NavData, EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Request.Entities[0]).OwnerPlayer));
					const FPathFindingResult Result = NavSystem->FindPathSync(Query);
					if (Result.IsSuccessful() && Result.Path.IsValid())
					{
						// Its corridor is made once from its points: the engine must not find it again in place when tiles change
						// under it (from the walk's first start, the corridor left as it was); a new footprint across it gives
						// its walkers a new path instead (J6b.2).
						Result.Path->EnableRecalculationOnInvalidation(false);
						Result.Path->RemoveOverlappingPoints(FNavCorridor::OverlappingPointTolerance);
						if (Result.Path->GetPathPoints().Num() >= 2)
						{
							Path = Result.Path;
							// Around two neighbouring buildings: perhaps shorter between them (D324).
							if (!Path->IsPartial() && Path->GetPathPoints().Num() > 2)
							{
								Path = FindPathThroughWaysImpl(*World, *NavSystem, *NavData, Start.Location, Request.Target, Path, Query.QueryFilter);
							}
						}
						else if (Result.Path->IsPartial() && Result.Path->GetPathPoints().Num() == 1)
						{
							bNoWay = true;
							NoWayEnd = Result.Path->GetPathPoints()[0].Location;
						}
					}
				}
			}
			// ELROND-2205: hypothesis "a unit has no path": the first 30 requests that end with none, with why.
			static int32 NumNoPathLogs = 0;
			if (!Path.IsValid() && NumNoPathLogs < 30)
			{
				++NumNoPathLogs;
				UE_LOG(LogHOLSimulation, Display, TEXT("CrusadeMarch[path]: no path for %d units from (%.0f, %.0f) to (%.0f, %.0f): navigation %d, directPaths %d, noWay %d, walkStraight %d"),
					Request.Entities.Num(), Request.Start.X, Request.Start.Y, Request.Target.X, Request.Target.Y, (NavSystem && NavData) ? 1 : 0, DirectPaths,
					bNoWay ? 1 : 0, bWalkStraight ? 1 : 0);
			}
			// A straight path (nothing in the way, the usual case in the open) needs no corridor: the units walk straight
			// to their slots, which costs no path follow (S2: +0.3 ms of path follow and avoidance for nothing otherwise).
			const bool bDetour = Path.IsValid() && Path->GetPathPoints().Num() > 2;
			Corridor = bDetour ? MakeCorridor(*Path, *NavData, Settings->PathCorridorWidth) : nullptr;
			// Kept for the next walk between the same cells: a whole path (not a partial one, not none), and not across
			// an area whose tiles are being rebuilt. A straight one is kept without its points (the walk goes straight).
			if (bReuse && Path.IsValid() && !Path->IsPartial())
			{
				FBox2D Bounds(ForceInit);
				for (const FNavPathPoint& Point : Path->GetPathPoints())
				{
					Bounds += FVector2D(Point.Location);
				}
				Bounds = Bounds.ExpandBy(ReuseBoundsMargin);
				if (!RecentNavChanges.ContainsByPredicate([&Bounds](const FRecentNavChange& Change) { return Change.Area.Intersect(Bounds); })
					&& !NewFootprints.ContainsByPredicate([&Bounds](const FNewFootprint& New) { return New.Bounds.Intersect(Bounds); }))
				{
					ReusedPaths.Add(ReuseKey, { bDetour ? Path : FNavPathSharedPtr(), Corridor, Bounds, FVector2D(Request.Start), FVector2D(Request.Target), StepCount });
				}
			}
		}
		// A partial path ending where the walk starts: the unit stands in a pocket of the navmesh (pushed between the trees
		// of a wood, D308), cut off from the rest. It walks out straight to its slot, the way it came in (light units only
		// keep off obstacles through their paths); before, each walk ended at once and the gatherer gave up with its load.
		// Not for a new path around a building (D310, J6b.2), nor straight through one: a unit shut in by buildings goes where
		// its path ends, its slot out of reach (J6b.2); it walked into the wall and was put back, step after step.
		if (Path.IsValid() && Path->IsPartial() && FVector::Dist2D(Path->GetPathPoints().Last().Location, Request.Start) < PocketEscapeDistance
			&& !Request.bForBuilding && !DoesCrossBuilding(*World, Request.Start, Request.Target, NavData))
		{
			UE_CLOG(LogDetours != 0, LogHOLCommands, Display, TEXT("Detour: out of a navmesh pocket at (%.0f, %.0f), straight to (%.0f, %.0f)"),
				Request.Start.X, Request.Start.Y, Request.Target.X, Request.Target.Y);
			Path.Reset();
			Corridor.Reset();
		}
		// No way at all and a building in the way: it stays where it is (before, it walked straight into the wall, was put
		// back step after step and given the same path again, without end); out of a pocket of trees, it still walks out
		// straight (D308).
		const bool bStayHere = bNoWay && (Request.bForBuilding || DoesCrossBuilding(*World, Request.Start, Request.Target, NavData));
		const bool bFollowPath = Corridor.IsValid() && Corridor->Portals.Num() >= 2 && DirectPaths == 0;
		// A straight path past buildings (D324: the way between two neighbours, room for one unit at a time): straight for the
		// cluster, not for each of its units, walking side by side to their slots; a unit whose own straight way meets the
		// navmesh's edge follows the path through its corridor instead, its place across the march held within the corridor's
		// width (one after another through the way, instead of walking into a wall and being put back at every step, D310).
		const bool bCheckOwnWays = !bFollowPath && !bStayHere && DirectPaths == 0 && NavData && Path.IsValid() && !Path->IsPartial()
			&& Path->GetPathPoints().Num() == 2 && Request.Entities.Num() > 1
			&& DoesCrossBuilding(*World, Request.Start, Request.Target, NavData, Settings->PathCorridorWidth * 0.5);
		TSharedPtr<FNavCorridor> StraightCorridor;
		// GLORFINDEL-0932d instrumentation (hol.Units.LogDetours): the path a task's walk really follows against the one a fresh
		// query gives for the same start and target (FindSourceSpot prices the way back with a fresh query: return cost 311, walked
		// 2486), and whether it is a kept one (D305) taken from another walk of the same 600 cm cells.
		if (LogDetours != 0 && Request.bReusable && NavSystem && NavData)
		{
			const FPathFindingResult Fresh = NavSystem->FindPathSync(FPathFindingQuery(NavData, *NavData, Request.Start, Request.Target, HOLGateNav::GetUnitFilter(NavData, EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Request.Entities[0]).OwnerPlayer)));
			const double FreshLength = Fresh.IsSuccessful() && Fresh.Path.IsValid() ? Fresh.Path->GetLength() : -1.;
			const double FollowedLength = Path.IsValid() ? GetSplicedLength(Path->GetPathPoints(), Request.Start, Request.Target) : FVector::Dist2D(Request.Start, Request.Target);
			if (FollowedLength > FVector::Dist2D(Request.Start, Request.Target) * DetourRatio + DetourSlack || FreshLength > FVector::Dist2D(Request.Start, Request.Target) * DetourRatio + DetourSlack)
			{
				UE_LOG(LogHOLCommands, Display, TEXT("Path walk: %s, followed %.0f cm (%d points, corridor %d, follow %d), fresh query %.0f cm (%d points), %.0f straight, from (%.0f, %.0f) to (%.0f, %.0f), %d units"),
					Kept ? TEXT("kept") : TEXT("new"), FollowedLength, Path.IsValid() ? Path->GetPathPoints().Num() : 0, Corridor.IsValid() ? 1 : 0, bFollowPath ? 1 : 0,
					FreshLength, Fresh.Path.IsValid() ? Fresh.Path->GetPathPoints().Num() : 0, FVector::Dist2D(Request.Start, Request.Target),
					Request.Start.X, Request.Start.Y, Request.Target.X, Request.Target.Y, Request.Entities.Num());
			}
		}
		if (LogDetours != 0 && Request.bReusable && bFollowPath && Path.IsValid())
		{
			const double Straight = FVector::Dist2D(Request.Start, Request.Target);
			const double Walked = GetSplicedLength(Path->GetPathPoints(), Request.Start, Request.Target);
			if (Walked > Straight * DetourRatio + DetourSlack)
			{
				UE_LOG(LogHOLCommands, Display, TEXT("Detour: %s path, %.0f cm walked for %.0f cm straight, from (%.0f, %.0f) to (%.0f, %.0f)"),
					Kept ? TEXT("kept") : TEXT("new"), Walked, Straight, Request.Start.X, Request.Start.Y, Request.Target.X, Request.Target.Y);
			}
		}

		for (const FMassEntityHandle Entity : Request.Entities)
		{
			FHOLMoveOrderFragment& Order = EntityManager.GetFragmentDataChecked<FHOLMoveOrderFragment>(Entity);
			const FTransformFragment& Transform = EntityManager.GetFragmentDataChecked<FTransformFragment>(Entity);
			const FHOLUnitTypeConstants& Constants = EntityManager.GetConstSharedFragmentDataChecked<FHOLUnitTypeConstants>(Entity);
			FMassMoveTargetFragment& MoveTarget = EntityManager.GetFragmentDataChecked<FMassMoveTargetFragment>(Entity);
			FMassNavMeshShortPathFragment& ShortPath = EntityManager.GetFragmentDataChecked<FMassNavMeshShortPathFragment>(Entity);
			FMassNavMeshCachedPathFragment& CachedPath = EntityManager.GetFragmentDataChecked<FMassNavMeshCachedPathFragment>(Entity);
			Order.bShortOfSlot = false;
			if (bStayHere)
			{
				Order.bShortOfSlot = FVector::Dist2D(NoWayEnd, Order.Slot) > ShortOfSlotDistance;
				Order.Slot = NoWayEnd;
			}
			if (Path.IsValid() && Path->IsPartial())
			{
				// The target cannot be reached: the units gather where the path ends; the task of a unit sent there knows
				// that its walk's end is no arrival (J6b.2).
				Order.bShortOfSlot = FVector::Dist2D(Path->GetPathPoints().Last().Location, Order.Slot) > ShortOfSlotDistance;
				Order.Slot = Path->GetPathPoints().Last().Location;
			}
			bool bOwnWayBlocked = false;
			if (bCheckOwnWays)
			{
				FVector OwnHit;
				bOwnWayBlocked = HOLGateNav::Raycast(NavData, static_cast<int32>(EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity).OwnerPlayer), Transform.GetTransform().GetLocation(), Order.Slot, OwnHit);
				if (bOwnWayBlocked && !StraightCorridor.IsValid())
				{
					StraightCorridor = MakeCorridor(*Path, *NavData, Settings->PathCorridorWidth);
				}
				bOwnWayBlocked = bOwnWayBlocked && StraightCorridor.IsValid() && StraightCorridor->Portals.Num() >= 2;
			}
			if (!bFollowPath && !bOwnWayBlocked)
			{
				// A straight path, or none (start off the navmesh, already there): straight to the slot.
				LogFinalLegCaller(EntityManager, Entity, TEXT("PathService"), Order.Slot);
				StartFinalLeg(*World, Transform, Constants, EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity).OwnerPlayer, Order, MoveTarget, ShortPath, CachedPath);
				continue;
			}
			CachedPath.NavPath = Path;
			CachedPath.Corridor = bFollowPath ? Corridor : StraightCorridor;
			CachedPath.PathSource = EMassNavigationPathSource::NavMesh;
			RequestShortPath(ShortPath, CachedPath, /*StartIndex*/0, /*NumLeadingPoints*/0, Order.Lateral);
			// A unit ahead of the cluster's start goes on from where it is (short of the last point, so it still ends).
			const float LastDistance = ShortPath.Points[ShortPath.NumPoints - 1].Distance.Get();
			ShortPath.MoveTargetProgressDistance = FMath::Clamp(GetProgressAt(ShortPath, Transform.GetTransform().GetLocation()), 0.f,
				FMath::Max(LastDistance - EndReachedDistance * 2.f, 0.f));

			MoveTarget.DesiredSpeed.Set(GetOrderWalkSpeed(Constants, EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity).OwnerPlayer, Order) * GetTerrainShare(Terrain, Transform.GetTransform().GetLocation(), Constants));
			// The slot comes after the path: no slowing down at its end.
			MoveTarget.IntentAtGoal = EMassMovementAction::Move;
			MoveTarget.SlackRadius = 0.f;
			MoveTarget.CreateNewAction(EMassMovementAction::Move, *World);
			Order.Phase = EHOLMovePhase::Path;
			Order.PathAnchor = FVector2f(FVector2D(Transform.GetTransform().GetLocation()));
			Order.StuckSteps = 0;
		}
	}
	PendingPaths.RemoveAt(0, Next, EAllowShrinking::No);
	NumPathsServed += Served;
	TotalPathsServed += Served;
}

void UHOLUnitOrderProcessor::AdvanceUnits(FMassEntityManager& EntityManager, FMassExecutionContext& Context, const ANavigationData* NavData)
{
	using namespace UE::HeroesOfLiberty::Orders;
	UWorld* World = EntityManager.GetWorld();
	if (World == nullptr)
	{
		return;
	}
	const UHOLSimulationSettings* Settings = GetDefault<UHOLSimulationSettings>();
	const float Tolerance = Settings->OrderArrivalTolerance;
	const int32 StuckLimit = Settings->FinalLegStuckSteps;
	const int32 FirstNewPath = PendingPaths.Num();
	const UHOLTerrainSubsystem* Terrain = World->GetSubsystem<UHOLTerrainSubsystem>();

	EntityQuery.ForEachEntityChunk(Context, [this, World, Terrain, Tolerance, StuckLimit, NavData, &EntityManager](FMassExecutionContext& Context)
	{
		const TArrayView<FHOLUnitStateFragment> States = Context.GetMutableFragmentView<FHOLUnitStateFragment>();
		const TArrayView<FHOLMoveOrderFragment> Orders = Context.GetMutableFragmentView<FHOLMoveOrderFragment>();
		const TConstArrayView<FTransformFragment> Transforms = Context.GetFragmentView<FTransformFragment>();
		const TArrayView<FMassMoveTargetFragment> MoveTargets = Context.GetMutableFragmentView<FMassMoveTargetFragment>();
		const TArrayView<FMassDesiredMovementFragment> Movements = Context.GetMutableFragmentView<FMassDesiredMovementFragment>();
		const TArrayView<FMassNavMeshShortPathFragment> ShortPaths = Context.GetMutableFragmentView<FMassNavMeshShortPathFragment>();
		const TArrayView<FMassNavMeshCachedPathFragment> CachedPaths = Context.GetMutableFragmentView<FMassNavMeshCachedPathFragment>();
		const FHOLUnitTypeConstants& Constants = Context.GetConstSharedFragment<FHOLUnitTypeConstants>();

		for (FMassExecutionContext::FEntityIterator EntityIt = Context.CreateEntityIterator(); EntityIt; ++EntityIt)
		{
			FHOLMoveOrderFragment& Order = Orders[EntityIt];
			FMassMoveTargetFragment& MoveTarget = MoveTargets[EntityIt];
			FMassNavMeshShortPathFragment& ShortPath = ShortPaths[EntityIt];
			FMassNavMeshCachedPathFragment& CachedPath = CachedPaths[EntityIt];
			const FTransformFragment& Transform = Transforms[EntityIt];
			// In a block march (J7a.4): steered by its block (AdvanceBlocks).
			if (Order.Phase == EHOLMovePhase::FormUp || Order.Phase == EHOLMovePhase::Block)
			{
				continue;
			}

			// A walker takes the units' speed of the cheats at once (hol.Units.SpeedScale): Mass moves its path's point on at
			// that speed too.
			// A group in formation (J7a.4): no faster than the slowest of its order's walkers at the step before (its own
			// speed once the slowest are there or gone to another order); this step's slowest for the next one. A block's
			// straggler walks at its own speed and slows no one (the user's trial of playtest note 1 of J7b).
			if (Order.bFormation && Order.Phase != EHOLMovePhase::None && !Order.bStraggler)
			{
				if (const float* Slowest = SlowestOfOrder.Find(Order.OrderSerial))
				{
					Order.MarchSpeed = *Slowest;
				}
				float& NextSlowest = NextSlowestOfOrder.FindOrAdd(Order.OrderSerial, Constants.Speed);
				NextSlowest = FMath::Min(NextSlowest, Constants.Speed);
			}
			// D861 (b): a walk held by the deployment (UHOLDeployProcessor zeroed its speed while the engine was not packed) takes its speed
			// back once the engine is Packed again; without it the 0 outlives the Packing and the engine never leaves. Looked up only for
			// a walk at speed 0, which is rare.
			bool bResumeHeldWalk = false;
			if (MoveTarget.GetCurrentAction() == EMassMovementAction::Move && MoveTarget.DesiredSpeed.Get() <= 0.f)
			{
				FHOLDeployFragment* HeldDeploy = EntityManager.GetFragmentDataPtr<FHOLDeployFragment>(Context.GetEntity(EntityIt));
				if (HeldDeploy && HeldDeploy->bWalkHeld != 0 && HeldDeploy->Phase == static_cast<uint8>(HOLDeploy::EPhase::Packed))
				{
					HeldDeploy->bWalkHeld = 0;
					bResumeHeldWalk = true;
				}
			}
			if (MoveTarget.GetCurrentAction() == EMassMovementAction::Move && (MoveTarget.DesiredSpeed.Get() > 0.f || bResumeHeldWalk))
			{
				// C3: and the ground under it (a marsh) takes its share of that speed, step after step as it walks in and out.
				MoveTarget.DesiredSpeed.Set(GetOrderWalkSpeed(Constants, States[EntityIt].OwnerPlayer, Order) * GetTerrainShare(Terrain, Transform.GetTransform().GetLocation(), Constants));
			}

			// Its way crosses a building the navmesh did not show yet when its path was found (S7's first paths, a building
			// placed): put back at the wall step after step (D310), it gets a new path from where it stands.
			// The same against a rock or a trunk (ridge_army): its straight way runs into it.
			if ((Order.Phase == EHOLMovePhase::Path || Order.Phase == EHOLMovePhase::FinalLeg)
				&& (Order.BuildingPushes >= RepathBuildingPushes || Order.ObstaclePushes >= RepathBuildingPushes))
			{
				Order.BuildingPushes = 0;
				Order.ObstaclePushes = 0;
				FPathRequest& Request = PendingPaths.AddDefaulted_GetRef();
				Request.OrderSerial = Order.OrderSerial;
				Request.Start = Transform.GetTransform().GetLocation();
				Request.Target = Order.Slot;
				Request.Entities.Add(Context.GetEntity(EntityIt));
				Request.bForBuilding = true;
				Order.Phase = EHOLMovePhase::WaitingPath;
				++TotalBuildingRepaths;
				continue;
			}
			// The tiles under a new footprint are rebuilt (J6b.2, D314): a walker whose way crosses it gets a new path around it
			// (RequestCutPaths, after this pass).
			if (!ReadyFootprints.IsEmpty() && (Order.Phase == EHOLMovePhase::Path || Order.Phase == EHOLMovePhase::FinalLeg)
				&& IsWayCut(Order, Transform.GetTransform().GetLocation(), CachedPath, Constants.Radius, Context.GetEntity(EntityIt)))
			{
				Order.Phase = EHOLMovePhase::WaitingPath;
				continue;
			}
			// Held on its path (J6b.3): Mass moves its target on along the path while it keeps up; a unit pushed behind at a
			// corner of the navmesh (a group going round a building, a neighbour pressing it against the wall) steers at a
			// target already round the corner, straight into the wall, and stood there without end, far from its slot (the
			// final leg's check counts only near it). Not moved on for a while: a new path from where it stands.
			if (Order.Phase == EHOLMovePhase::Path)
			{
				const FVector2f Here(FVector2D(Transform.GetTransform().GetLocation()));
				if (FVector2f::DistSquared(Here, Order.PathAnchor) > FMath::Square(PathStuckDistance))
				{
					Order.PathAnchor = Here;
					Order.StuckSteps = 0;
				}
				else if (++Order.StuckSteps >= PathStuckSteps)
				{
					Order.StuckSteps = 0;
					// Near its slot (ridge_army: a place squeezed between a rock and the rows standing already, walked round
					// for 15 s, a new path each 3 s): it stands where it is, as the final leg does near a slot it cannot reach.
					if (FVector2f::Distance(Here, FVector2f(FVector2D(Order.Slot))) <= StuckCountDistance)
					{
						LogFinalLegCaller(EntityManager, Context.GetEntity(EntityIt), TEXT("PathStuckNearSlot"), Order.Slot);
						StartFinalLeg(*World, Transform, Constants, States[EntityIt].OwnerPlayer, Order, MoveTarget, ShortPath, CachedPath);
						Order.StuckSteps = static_cast<uint16>(FMath::Max(StuckLimit, 1));
						Order.LastSlotDistance = 0.f;
						Order.ObstaclePushes = 0;
						Order.BuildingPushes = 0;
						continue;
					}
					FPathRequest& Request = PendingPaths.AddDefaulted_GetRef();
					Request.OrderSerial = Order.OrderSerial;
					Request.Start = Transform.GetTransform().GetLocation();
					Request.Target = Order.Slot;
					Request.Entities.Add(Context.GetEntity(EntityIt));
					Request.bForBuilding = true;
					Order.Phase = EHOLMovePhase::WaitingPath;
					++TotalStuckRepaths;
					UE_CLOG(LogDetours != 0, LogHOLCommands, Display, TEXT("Detour: held on its path at (%.0f, %.0f), new path to (%.0f, %.0f)"),
						Here.X, Here.Y, Order.Slot.X, Order.Slot.Y);
					continue;
				}
			}
			if (Order.Phase == EHOLMovePhase::Path && ShortPath.IsDone())
			{
				if (ShortPath.bPartialResult && CachedPath.Corridor.IsValid())
				{
					// The short path covers part of the corridor: on to the next part (one point kept behind).
					RequestShortPath(ShortPath, CachedPath, CachedPath.NavPathNextStartIndex, FMassNavMeshCachedPathFragment::NumLeadingPoints, Order.Lateral);
				}
				else
				{
					LogFinalLegCaller(EntityManager, Context.GetEntity(EntityIt), TEXT("PathDone"), Order.Slot);
					StartFinalLeg(*World, Transform, Constants, States[EntityIt].OwnerPlayer, Order, MoveTarget, ShortPath, CachedPath);
				}
				continue;
			}
			if (Order.Phase == EHOLMovePhase::Path && NavData && CachedPath.NavPath.IsValid() && CachedPath.NavPath->GetPathPoints().Num() > 0)
			{
				// The path ends at the order's point, often taken: a unit already at a rally point, a group standing
				// there. Once as close to that end as its slot is, a unit leaves the path for its slot if it can walk
				// straight there (D294): looking ahead (D293), it went round the taken end and never reached it.
				const FVector Location = Transform.GetTransform().GetLocation();
				const FVector PathEnd = CachedPath.NavPath->GetPathPoints().Last().Location;
				const double LeaveDistance = FMath::Max(LeavePathDistance, FVector::Dist2D(Order.Slot, PathEnd) + 100.);
				FVector Hit;
				if (FVector::DistSquared2D(Location, PathEnd) <= FMath::Square(LeaveDistance)
					&& !HOLGateNav::Raycast(NavData, static_cast<int32>(States[EntityIt].OwnerPlayer), Location, Order.Slot, Hit))
				{
					LogFinalLegCaller(EntityManager, Context.GetEntity(EntityIt), TEXT("LeavePath"), Order.Slot);
					StartFinalLeg(*World, Transform, Constants, States[EntityIt].OwnerPlayer, Order, MoveTarget, ShortPath, CachedPath);
				}
				continue;
			}
			if (Order.Phase == EHOLMovePhase::None)
			{
				// Standing on its formation place (J7a.4): pushed off it, it walks back straight once the push is over; a
				// unit given work (gathering, building) lets its place go.
				if (States[EntityIt].Activity != EHOLUnitActivity::Idle)
				{
					Order.bFacesFront = false;
				}
				if (Order.PlaceHold.bHeld)
				{
					const FVector Location = Transform.GetTransform().GetLocation();
					FVector Hit;
					if (States[EntityIt].Activity != EHOLUnitActivity::Idle)
					{
						Order.PlaceHold.Clear();
					}
					else if (HOLFormation::WatchPlace(Order.PlaceHold, FVector2D(Location), FVector2D(Order.Slot), Constants.Radius))
					{
						if (NavData && HOLGateNav::Raycast(NavData, static_cast<int32>(States[EntityIt].OwnerPlayer), Location, Order.Slot, Hit))
						{
							Order.PlaceHold.Clear();
						}
						else
						{
							Order.bShortOfSlot = false;
							LogFinalLegCaller(EntityManager, Context.GetEntity(EntityIt), TEXT("PlaceReturn"), Order.Slot);
							StartFinalLeg(*World, Transform, Constants, States[EntityIt].OwnerPlayer, Order, MoveTarget, ShortPath, CachedPath);
							States[EntityIt].Activity = EHOLUnitActivity::Moving;
							++TotalPlaceReturns;
						}
					}
				}
				continue;
			}
			if (Order.Phase != EHOLMovePhase::FinalLeg)
			{
				continue;
			}

			const FVector ToSlot = Order.Slot - Transform.GetTransform().GetLocation();
			const float Distance = static_cast<float>(FVector(ToSlot.X, ToSlot.Y, 0.).Size());
			// Mass only maintains the distance to the goal while a navmesh path is followed. Without one it believes
			// the unit has arrived and scales the avoidance force down to EndOfPathAvoidanceScale (10 %): the walkers
			// would cross each other. Kept up to date here, and the goal's direction with it (D228).
			MoveTarget.DistanceToGoal = Distance;
			if (!FVector(ToSlot.X, ToSlot.Y, 0.).IsNearlyZero())
			{
				MoveTarget.Forward = FVector(ToSlot.X, ToSlot.Y, 0.).GetSafeNormal();
			}
			// A unit that no longer gets closer near its slot (taken, or its neighbours in the way) stands where it is. Far
			// from it, a unit pushed back by a crowd keeps going (D292): it stopped 110 m short of its slot.
			const bool bGettingCloser = Distance < Order.LastSlotDistance - 2.f;
			// D861 (b): the steps an engine spends packing or deploying are held, not stalled: they do not close its march order.
			bool bWalkHeldByDeploy = false;
			if (!bGettingCloser && Distance <= StuckCountDistance)
			{
				const FHOLDeployFragment* HeldDeploy = EntityManager.GetFragmentDataPtr<FHOLDeployFragment>(Context.GetEntity(EntityIt));
				bWalkHeldByDeploy = HeldDeploy && HeldDeploy->bWalkHeld != 0;
			}
			Order.StuckSteps = bGettingCloser || Distance > StuckCountDistance || bWalkHeldByDeploy ? 0 : static_cast<uint16>(FMath::Min<int32>(Order.StuckSteps + 1, MAX_uint16));
			Order.LastSlotDistance = FMath::Min(Order.LastSlotDistance, Distance);
			// Celeborn-12: its place inside a still enemy's body (seen by the look-ahead): no use waiting StuckLimit steps for it.
			if (SlotBlockedStopDistance > 0.f && Distance <= SlotBlockedStopDistance)
			{
				const TConstArrayView<FHOLDetourFragment> Detours = Context.GetFragmentView<FHOLDetourFragment>();
				if (!Detours.IsEmpty() && HOLAvoid::IsSlotBlockedSeen(Detours[EntityIt].bSlotBlocked, Detours[EntityIt].OrderSerial, Detours[EntityIt].Phase, Order.OrderSerial, static_cast<uint8>(Order.Phase))) // Celeborn-31: a flag written on THIS order and leg only
				{
					Order.StuckSteps = static_cast<uint16>(FMath::Max(StuckLimit, 1));
				}
			}
			if (Distance > Tolerance && Order.StuckSteps < StuckLimit)
			{
				continue;
			}
			// It stops dead where it is (D290): Mass' standing steering would otherwise carry it on with the walk's
			// velocity, then walk it slowly back to the order's centre (its slot, which a unit stopped short of it never
			// reached).
			MoveTarget.Center = Transform.GetTransform().GetLocation();
			MoveTarget.CreateNewAction(EMassMovementAction::Stand, *World);
			Movements[EntityIt].DesiredVelocity = FVector::ZeroVector;
			Order.Phase = EHOLMovePhase::None;
			States[EntityIt].Activity = EHOLUnitActivity::Idle;
			// At its formation place (J7a.4), or back on it: it holds it if it stands there; the march is over.
			if (Order.bFormation || Order.PlaceHold.bReturning)
			{
				HOLFormation::EndWalkToPlace(Order.PlaceHold, FVector2D(Transform.GetTransform().GetLocation()), FVector2D(Order.Slot), Constants.Radius);
				// Standing there, it turns towards the front of its rows (held by UHOLInstantOrientationProcessor).
				Order.bFacesFront = true;
			}
			Order.bFormation = false;
			Order.MarchSpeed = 0.f;
		}
	});
	// J7c.4, determinism: the new paths of this pass (one unit each) by entity, not in the chunks' order, which differs
	// between runs for the same state: the step's path budget serves the first ones.
	if (PendingPaths.Num() - FirstNewPath > 1)
	{
		Algo::Sort(MakeArrayView(PendingPaths).RightChop(FirstNewPath), [](const FPathRequest& A, const FPathRequest& B)
		{
			return A.Entities[0].Index < B.Entities[0].Index;
		});
	}
	Swap(SlowestOfOrder, NextSlowestOfOrder);
	NextSlowestOfOrder.Reset();
}

void UHOLUnitOrderProcessor::CollectChains(const UWorld& World, const UHOLUnitOrderProcessor* Orders, const UHOLBuildProcessor* Builds,
	const UHOLGatherProcessor* Gathers, const int32 Slot, TArray<HOLOrderChain::FChain>& OutChains)
{
	OutChains.Reset();
	const UHOLUnitSubsystem* Units = World.GetSubsystem<UHOLUnitSubsystem>();
	const UMassEntitySubsystem* EntitySubsystem = World.GetSubsystem<UMassEntitySubsystem>();
	if (!Units || !EntitySubsystem)
	{
		return;
	}
	const FMassEntityManager& EntityManager = EntitySubsystem->GetEntityManager();
	auto StateOfSlot = [&EntityManager, Slot](const FMassEntityHandle Entity) -> const FHOLUnitStateFragment*
	{
		const FHOLUnitStateFragment* State = EntityManager.IsEntityValid(Entity) ? EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(Entity) : nullptr;
		return State && (Slot == INDEX_NONE || State->OwnerPlayer == Slot) ? State : nullptr;
	};
	TArray<HOLOrderChain::FUnitSteps> UnitSteps;
	TSet<uint32> Builders;
	if (Builds)
	{
		TArray<UHOLBuildProcessor::FChainOfBuilder> BuilderChains;
		Builds->GetChains(BuilderChains);
		for (UHOLBuildProcessor::FChainOfBuilder& Chain : BuilderChains)
		{
			if (const FHOLUnitStateFragment* State = StateOfSlot(Chain.Entity))
			{
				Builders.Add(State->UnitId);
				HOLOrderChain::FUnitSteps& Steps = UnitSteps.Add_GetRef({State->UnitId, MoveTemp(Chain.Steps)});
				// The moves its player queued after its work (Shift, EtapeDefini M.1), after it.
				if (Orders)
				{
					Orders->AppendQueuedSteps(State->UnitId, Steps.Steps);
				}
			}
		}
	}
	// A player's gather order without Shift (D328): its one step until the unit first reaches the source.
	if (Gathers)
	{
		const UHOLSourceSubsystem* Sources = World.GetSubsystem<UHOLSourceSubsystem>();
		for (const TPair<uint32, UHOLGatherProcessor::FChainSource>& Pair : Gathers->GetChainSources())
		{
			if (!Builders.Contains(Pair.Key) && StateOfSlot(Units->FindEntity(Pair.Key)))
			{
				Builders.Add(Pair.Key);
				HOLOrderChain::FUnitSteps& Steps = UnitSteps.AddDefaulted_GetRef();
				Steps.UnitId = Pair.Key;
				// Born for a rally point on the source (D328): a white step to it.
				const int32 SourceIndex = Pair.Value.SourceIndex;
				Steps.Steps.Add(Pair.Value.bRally && Sources && Sources->GetSources().IsValidIndex(SourceIndex)
					? HOLOrderChain::FStep::MakeRally(Sources->GetSources()[SourceIndex].Location) : HOLOrderChain::FStep::MakeGather(SourceIndex));
			}
		}
	}
	if (Orders)
	{
		TArray<uint32> UnitIds;
		Orders->GetChainUnitIds(UnitIds);
		for (const uint32 UnitId : UnitIds)
		{
			if (!Builders.Contains(UnitId) && StateOfSlot(Units->FindEntity(UnitId)))
			{
				HOLOrderChain::FUnitSteps& Steps = UnitSteps.AddDefaulted_GetRef();
				Steps.UnitId = UnitId;
				Orders->GetChainSteps(UnitId, Steps.Steps);
			}
		}
	}
	UnitSteps.Sort([](const HOLOrderChain::FUnitSteps& A, const HOLOrderChain::FUnitSteps& B) { return A.UnitId < B.UnitId; });
	HOLOrderChain::MakeChains(UnitSteps, OutChains);
}

bool UHOLUnitOrderProcessor::LocateChainStep(const UWorld& World, const HOLOrderChain::FStep& Step, TMap<uint32, const AHOLBuilding*>& Sites,
	FVector& OutLocation, FString* OutTarget)
{
	OutLocation = Step.Point;
	switch (Step.Kind)
	{
	case HOLOrderChain::EStepKind::Attack:
	{
		if (OutTarget)
		{
			*OutTarget = FString::Printf(TEXT(" #%u"), Step.TargetId);
		}
		const UHOLUnitSubsystem* Units = World.GetSubsystem<UHOLUnitSubsystem>();
		const UMassEntitySubsystem* EntitySubsystem = World.GetSubsystem<UMassEntitySubsystem>();
		const FMassEntityManager* EntityManager = EntitySubsystem ? &EntitySubsystem->GetEntityManager() : nullptr;
		const FMassEntityHandle Entity = Units ? Units->FindEntity(Step.TargetId) : FMassEntityHandle();
		const FTransformFragment* Transform = EntityManager && EntityManager->IsEntityValid(Entity) ? EntityManager->GetFragmentDataPtr<FTransformFragment>(Entity) : nullptr;
		OutLocation = Transform ? Transform->GetTransform().GetLocation() : FVector::ZeroVector;
		return Transform != nullptr;
	}
	case HOLOrderChain::EStepKind::Build:
	case HOLOrderChain::EStepKind::AttackBuilding: // D345, Shift: to its centre, as an attack to its target's
	case HOLOrderChain::EStepKind::Deposit: // D485, Shift: to its centre
	{
		if (Sites.IsEmpty())
		{
			for (FHOLBuildingIterator It(const_cast<UWorld*>(&World)); It; ++It)
			{
				Sites.Add(It->GetUniqueID(), *It);
			}
		}
		const AHOLBuilding* const* Site = Sites.Find(Step.TargetId);
		if (OutTarget)
		{
			*OutTarget = FString::Printf(TEXT(" %s"), Site ? *(*Site)->GetTypeName().ToString() : TEXT("(gone)"));
		}
		OutLocation = Site ? (*Site)->GetActorLocation() : FVector::ZeroVector;
		return Site != nullptr;
	}
	case HOLOrderChain::EStepKind::Gather:
	{
		if (OutTarget)
		{
			*OutTarget = FString::Printf(TEXT(" source %d"), Step.SourceIndex);
		}
		const UHOLSourceSubsystem* Sources = World.GetSubsystem<UHOLSourceSubsystem>();
		const bool bFound = Sources && Sources->GetSources().IsValidIndex(Step.SourceIndex);
		OutLocation = bFound ? Sources->GetSources()[Step.SourceIndex].Location : FVector::ZeroVector;
		return bFound;
	}
	default:
		return true;
	}
}

void UHOLUnitOrderProcessor::PublishChains(const UWorld& World, const float DeltaSeconds)
{
	// D328, J7b.5b-1b: at most every 0.25 s, and only while some player has chains or just lost them (nothing otherwise).
	ChainPublishWait -= DeltaSeconds;
	if (ChainPublishWait > 0.)
	{
		return;
	}
	ChainPublishWait = 0.25;
	const UHOLBuildProcessor* Builds = ChainBuilds.Get();
	if (!Builds)
	{
		for (TObjectIterator<UHOLBuildProcessor> It; It; ++It)
		{
			if (It->GetLastWorld() == &World)
			{
				Builds = *It;
				ChainBuilds = *It;
			}
		}
	}
	const UHOLGatherProcessor* Gathers = ChainGathers.Get();
	if (!Gathers)
	{
		for (TObjectIterator<UHOLGatherProcessor> It; It; ++It)
		{
			if (It->GetLastWorld() == &World)
			{
				Gathers = *It;
				ChainGathers = *It;
			}
		}
	}
	const bool bAnyQueue = !MoveQueueOfUnit.IsEmpty() || !ChainHeadOfUnit.IsEmpty() || (Builds && Builds->HasChains())
		|| (Gathers && !Gathers->GetChainSources().IsEmpty());
	if (!bAnyQueue && !bChainsPublished)
	{
		return;
	}
	const AGameStateBase* GameState = World.GetGameState();
	if (!GameState)
	{
		return;
	}
	bool bAnyPublished = false;
	TMap<uint32, const AHOLBuilding*> Sites;
	for (APlayerState* PlayerState : GameState->PlayerArray)
	{
		AHOLPlayerState* HOLPlayerState = Cast<AHOLPlayerState>(PlayerState);
		const int32 Slot = HOLPlayerState ? HOLPlayerState->GetPlayerIndex() : INDEX_NONE;
		if (Slot == INDEX_NONE)
		{
			continue;
		}
		TArray<HOLOrderChain::FChain> Chains;
		if (bAnyQueue)
		{
			CollectChains(World, this, Builds, Gathers, Slot, Chains);
		}
		TArray<FHOLNetOrderChain> NetChains;
		NetChains.Reserve(Chains.Num());
		for (const HOLOrderChain::FChain& Chain : Chains)
		{
			FHOLNetOrderChain& NetChain = NetChains.AddDefaulted_GetRef();
			NetChain.UnitIds = Chain.UnitIds;
			for (const HOLOrderChain::FStep& Step : Chain.Steps)
			{
				FHOLNetChainStep& NetStep = NetChain.Steps.AddDefaulted_GetRef();
				NetStep.Kind = static_cast<uint8>(Step.Kind);
				FVector Location;
				LocateChainStep(World, Step, Sites, Location);
				NetStep.Location = Location;
				NetStep.TargetId = Step.Kind == HOLOrderChain::EStepKind::Attack ? Step.TargetId : 0;
			}
		}
		bAnyPublished |= !NetChains.IsEmpty();
		HOLPlayerState->SetOrderChains(MoveTemp(NetChains));
	}
	bChainsPublished = bAnyPublished;
}

namespace UE::HeroesOfLiberty::Orders
{
	/** Scripted tries of J4 (D289): every unit, or those of one slot, ordered to a ground point as one group. */
	FAutoConsoleCommandWithWorldAndArgs MoveCommand(TEXT("hol.Units.Move"),
		TEXT("hol.Units.Move X Y [Slot] [q|a|qa]: orders the units (of one slot, or all: -1) to the ground point X Y (cm), as one group; q: queued (Shift), a: attack-move (server or solo)"),
		FConsoleCommandWithWorldAndArgsDelegate::CreateLambda([](const TArray<FString>& Args, UWorld* InWorld)
		{
			if (Args.Num() < 2)
			{
				UE_LOG(LogHOLSimulation, Warning, TEXT("hol.Units.Move X Y [Slot]"));
				return;
			}
			const FVector Target(FCString::Atod(*Args[0]), FCString::Atod(*Args[1]), 0.);
			const int32 Slot = Args.Num() >= 3 ? FCString::Atoi(*Args[2]) : INDEX_NONE;
			const bool bQueue = Args.Num() >= 4 && Args[3].Contains(TEXT("q"));
			const bool bAttackMove = Args.Num() >= 4 && Args[3].Contains(TEXT("a"));
			for (const FWorldContext& WorldContext : GEngine->GetWorldContexts())
			{
				UWorld* World = WorldContext.World();
				UHOLUnitSubsystem* Units = World && World->IsGameWorld() && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
				UHOLCommandSubsystem* Commands = World ? World->GetSubsystem<UHOLCommandSubsystem>() : nullptr;
				UMassEntitySubsystem* EntitySubsystem = World ? World->GetSubsystem<UMassEntitySubsystem>() : nullptr;
				if (!Units || !Commands || !EntitySubsystem)
				{
					continue;
				}
				const FMassEntityManager& EntityManager = EntitySubsystem->GetEntityManager();
				TArray<uint32> UnitIds;
				Units->GetAllUnitIds(UnitIds);
				UnitIds.RemoveAll([&](const uint32 UnitId)
				{
					const FHOLUnitStateFragment* State = EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(Units->FindEntity(UnitId));
					return State == nullptr || (Slot != INDEX_NONE && State->OwnerPlayer != Slot);
				});
				// One slot's units: as that player's order (D328, its chain drawn); all: the server's own (no chain).
				TOptional<UHOLCommandSubsystem::FPlayerOrderScope> PlayerOrder;
				if (Slot != INDEX_NONE)
				{
					PlayerOrder.Emplace(*Commands);
				}
				if (bAttackMove)
				{
					Commands->IssueAttackMoveOrder(UnitIds, Target, INDEX_NONE, bQueue);
				}
				else
				{
					Commands->IssueMoveOrder(UnitIds, Target, INDEX_NONE, false, FVector2D::ZeroVector, false, bQueue);
				}
				UE_LOG(LogHOLSimulation, Display, TEXT("Move order: %d units to (%.0f, %.0f)"), UnitIds.Num(), Target.X, Target.Y);
			}
		}));

	/** Diagnosis of the orders (server or solo): where each unit is in its order. */
	FAutoConsoleCommandWithWorldAndArgs OrdersCommand(TEXT("hol.Units.Orders"),
		TEXT("hol.Units.Orders [Slot]: logs each unit's order phase, slot, distance to it and steps without getting closer (server or solo)"),
		FConsoleCommandWithWorldAndArgsDelegate::CreateLambda([](const TArray<FString>& Args, UWorld* InWorld)
		{
			const int32 Slot = Args.IsEmpty() ? INDEX_NONE : FCString::Atoi(*Args[0]);
			for (const FWorldContext& WorldContext : GEngine->GetWorldContexts())
			{
				UWorld* World = WorldContext.World();
				const UHOLUnitSubsystem* Units = World && World->IsGameWorld() && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
				const UMassEntitySubsystem* EntitySubsystem = World ? World->GetSubsystem<UMassEntitySubsystem>() : nullptr;
				if (!Units || !EntitySubsystem)
				{
					continue;
				}
				const FMassEntityManager& EntityManager = EntitySubsystem->GetEntityManager();
				TArray<uint32> UnitIds;
				Units->GetAllUnitIds(UnitIds);
				UnitIds.Sort();
				TArray<FString> Lines;
				for (const uint32 UnitId : UnitIds)
				{
					const FMassEntityHandle Entity = Units->FindEntity(UnitId);
					const FHOLUnitStateFragment* State = EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(Entity);
					const FHOLMoveOrderFragment* Order = EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Entity);
					const FTransformFragment* Transform = EntityManager.GetFragmentDataPtr<FTransformFragment>(Entity);
					if (!State || !Order || !Transform || (Slot != INDEX_NONE && State->OwnerPlayer != Slot))
					{
						continue;
					}
					Lines.Add(FString::Printf(TEXT("#%u %s slot (%.0f, %.0f) at %.0f cm, stuck %d"), UnitId, *UEnum::GetValueAsString(Order->Phase),
						Order->Slot.X, Order->Slot.Y, FVector::Dist2D(Order->Slot, Transform->GetTransform().GetLocation()), Order->StuckSteps));
				}
				UE_LOG(LogHOLSimulation, Display, TEXT("Unit orders: %s"), *FString::Join(Lines, TEXT("; ")));
			}
		}));

	/**
	 * The chains of queued orders of a player (D328, J7b.5b-1a; server or solo): one per common queue, its units, its steps
	 * (kind, target) and where each step is now (the point; the unit taken on; the site; the source).
	 */
	FAutoConsoleCommandWithWorldAndArgs ChainsCommand(TEXT("hol.Orders.Chains"),
		TEXT("hol.Orders.Chains [Slot]: logs the chains of queued orders (Shift) of a player, one per common queue: units, steps and their locations now (server or solo); on a client, the chains it received (J7b.5b-1b)"),
		FConsoleCommandWithWorldAndArgsDelegate::CreateLambda([](const TArray<FString>& Args, UWorld* InWorld)
		{
			const int32 Slot = Args.IsEmpty() ? INDEX_NONE : FCString::Atoi(*Args[0]);
			for (const FWorldContext& WorldContext : GEngine->GetWorldContexts())
			{
				UWorld* World = WorldContext.World();
				if (!World || !World->IsGameWorld())
				{
					continue;
				}
				// What this machine's player received (D328, J7b.5b-1b), its attack targets where it shows them.
				const APlayerController* LocalController = World->GetFirstPlayerController();
				const AHOLPlayerState* LocalState = LocalController && LocalController->IsLocalController() ? LocalController->GetPlayerState<AHOLPlayerState>() : nullptr;
				if (LocalState)
				{
					const TArray<FHOLNetOrderChain>& Received = LocalState->GetOrderChains();
					UE_LOG(LogHOLSimulation, Display, TEXT("Order chains (received) of slot %d: %d"), LocalState->GetPlayerIndex(), Received.Num());
					for (int32 ChainIndex = 0; ChainIndex < Received.Num(); ++ChainIndex)
					{
						const FHOLNetOrderChain& Chain = Received[ChainIndex];
						TArray<FString> UnitTexts;
						for (const uint32 UnitId : Chain.UnitIds)
						{
							UnitTexts.Add(FString::Printf(TEXT("#%u"), UnitId));
						}
						TArray<FString> StepTexts;
						for (const FHOLNetChainStep& Step : Chain.Steps)
						{
							FVector Location;
							const bool bFound = AHOLPlayerState::LocateChainStep(*World, Step, Location);
							const FString Target = Step.TargetId != 0 ? FString::Printf(TEXT(" #%u"), Step.TargetId) : FString();
							StepTexts.Add(FString::Printf(TEXT("%s%s at (%.0f, %.0f)%s"), HOLOrderChain::KindName(static_cast<HOLOrderChain::EStepKind>(Step.Kind)),
								*Target, Location.X, Location.Y, bFound ? TEXT("") : TEXT(" (fallback)")));
						}
						UE_LOG(LogHOLSimulation, Display, TEXT("Order chain (received) %d: units %s; steps %s"), ChainIndex + 1, *FString::Join(UnitTexts, TEXT(" ")),
							*FString::Join(StepTexts, TEXT(" -> ")));
					}
				}
				if (World->GetNetMode() == NM_Client)
				{
					continue;
				}
				const UHOLUnitOrderProcessor* Orders = nullptr;
				for (TObjectIterator<UHOLUnitOrderProcessor> It; It; ++It)
				{
					Orders = It->GetLastWorld() == World ? *It : Orders;
				}
				const UHOLBuildProcessor* Builds = nullptr;
				for (TObjectIterator<UHOLBuildProcessor> It; It; ++It)
				{
					Builds = It->GetLastWorld() == World ? *It : Builds;
				}
				const UHOLGatherProcessor* Gathers = nullptr;
				for (TObjectIterator<UHOLGatherProcessor> It; It; ++It)
				{
					Gathers = It->GetLastWorld() == World ? *It : Gathers;
				}
				TArray<HOLOrderChain::FChain> Chains;
				UHOLUnitOrderProcessor::CollectChains(*World, Orders, Builds, Gathers, Slot, Chains);
				TMap<uint32, const AHOLBuilding*> Sites;
				UE_LOG(LogHOLSimulation, Display, TEXT("Order chains of slot %d: %d"), Slot, Chains.Num());
				for (int32 ChainIndex = 0; ChainIndex < Chains.Num(); ++ChainIndex)
				{
					const HOLOrderChain::FChain& Chain = Chains[ChainIndex];
					TArray<FString> UnitTexts;
					for (const uint32 UnitId : Chain.UnitIds)
					{
						UnitTexts.Add(FString::Printf(TEXT("#%u"), UnitId));
					}
					TArray<FString> StepTexts;
					for (const HOLOrderChain::FStep& Step : Chain.Steps)
					{
						FString Target;
						FVector Location;
						const bool bFound = UHOLUnitOrderProcessor::LocateChainStep(*World, Step, Sites, Location, &Target);
						StepTexts.Add(bFound ? FString::Printf(TEXT("%s%s at (%.0f, %.0f)"), HOLOrderChain::KindName(Step.Kind), *Target, Location.X, Location.Y)
							: FString::Printf(TEXT("%s%s (gone)"), HOLOrderChain::KindName(Step.Kind), *Target));
					}
					UE_LOG(LogHOLSimulation, Display, TEXT("Order chain %d: units %s; steps %s"), ChainIndex + 1, *FString::Join(UnitTexts, TEXT(" ")),
						*FString::Join(StepTexts, TEXT(" -> ")));
				}
			}
		}));

	/**
	 * Scripted checks of the formation (J7a.4, quick_check "formation"; server or solo): each unit's type, place, yaw,
	 * speed (its velocity, its own walking speed, the march speed of its order), front yaw and hold on its place.
	 */
	FAutoConsoleCommandWithWorldAndArgs FormationCommand(TEXT("hol.Units.Formation"),
		TEXT("hol.Units.Formation [Slot]: logs each unit's type, location, yaw, speed, march speed, front yaw and hold on its formation place, and the place returns so far (server or solo)"),
		FConsoleCommandWithWorldAndArgsDelegate::CreateLambda([](const TArray<FString>& Args, UWorld* InWorld)
		{
			const int32 Slot = Args.IsEmpty() ? INDEX_NONE : FCString::Atoi(*Args[0]);
			for (const FWorldContext& WorldContext : GEngine->GetWorldContexts())
			{
				UWorld* World = WorldContext.World();
				const UHOLUnitSubsystem* Units = World && World->IsGameWorld() && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
				const UMassEntitySubsystem* EntitySubsystem = World ? World->GetSubsystem<UMassEntitySubsystem>() : nullptr;
				if (!Units || !EntitySubsystem)
				{
					continue;
				}
				const FMassEntityManager& EntityManager = EntitySubsystem->GetEntityManager();
				TArray<uint32> UnitIds;
				Units->GetAllUnitIds(UnitIds);
				UnitIds.Sort();
				TArray<FString> Lines;
				for (const uint32 UnitId : UnitIds)
				{
					const FMassEntityHandle Entity = Units->FindEntity(UnitId);
					const FHOLUnitStateFragment* State = EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(Entity);
					const FHOLMoveOrderFragment* Order = EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Entity);
					const FTransformFragment* Transform = EntityManager.GetFragmentDataPtr<FTransformFragment>(Entity);
					const FMassVelocityFragment* Velocity = EntityManager.GetFragmentDataPtr<FMassVelocityFragment>(Entity);
					const FHOLUnitTypeConstants* Constants = EntityManager.GetConstSharedFragmentDataPtr<FHOLUnitTypeConstants>(Entity);
					if (!State || !Order || !Transform || !Constants || (Slot != INDEX_NONE && State->OwnerPlayer != Slot))
					{
						continue;
					}
					const FVector Location = Transform->GetTransform().GetLocation();
					// On a block's march, its slot there (MarchSlot), not the point ahead it may be steered to.
					const bool bMarching = (Order->Phase == EHOLMovePhase::FormUp || Order->Phase == EHOLMovePhase::Block) && !Order->bReforming;
					const FVector2D Shown = bMarching ? FVector2D(Order->MarchSlot) : FVector2D(Order->Slot);
					Lines.Add(FString::Printf(TEXT("#%u %s at (%.0f, %.0f) yaw %.1f speed %.0f own %.0f march %.0f front %.1f faces %d held %d returning %d place (%.0f, %.0f) off %.0f"),
						UnitId, *Constants->TypeName.ToString(), Location.X, Location.Y, Transform->GetTransform().Rotator().Yaw,
						Velocity ? Velocity->Value.Size2D() : -1., GetWalkSpeed(*Constants, State->OwnerPlayer), Order->bFormation ? GetOrderWalkSpeed(*Constants, State->OwnerPlayer, *Order) : 0.f,
						Order->FrontYaw, Order->bFacesFront ? 1 : 0, Order->PlaceHold.bHeld ? 1 : 0, Order->PlaceHold.bReturning ? 1 : 0,
						Shown.X, Shown.Y, FVector2D::Distance(Shown, FVector2D(Location))) + FString::Printf(TEXT(" phase %s"),
						Order->Phase == EHOLMovePhase::Block && Order->bReforming ? TEXT("Reform") : *StaticEnum<EHOLMovePhase>()->GetNameStringByValue(static_cast<int64>(Order->Phase))));
				}
				UE_LOG(LogHOLSimulation, Display, TEXT("Formation report: returns %lld; %s"), UHOLUnitOrderProcessor::GetTotalPlaceReturns(), *FString::Join(Lines, TEXT("; ")));
				const UHOLUnitOrderProcessor::FBlockReport& Block = UHOLUnitOrderProcessor::GetLastBlockReport();
				UE_LOG(LogHOLSimulation, Display, TEXT("Block report: units %d formup %d march %d held %d left %d pace %.0f gap %.0f speed %.0f arrived %d settle %d crossings %d pushes %d arrivaloff %.0f stragglers %d joined %d queued %d spacing %.0f joinsteps %d joincm %.0f formingatend %d backsteps %d slowed %d arrivalback %d %.0f"),
					Block.Units, Block.FormUpSteps, Block.MarchSteps, Block.HeldSteps, Block.LeftUnits, Block.Pace, Block.MaxSlotGap, Block.MaxSpeed, Block.bArrived ? 1 : 0,
					Block.SettleSteps, Block.Crossings, Block.Pushes, Block.ArrivalOff, Block.Stragglers, Block.JoinedStragglers, Block.QueuedStragglers, Block.MinSpacing, Block.JoinSteps, Block.JoinDistance, Block.FormingAtEnd, Block.BackSteps, Block.SlowedSteps, Block.ArrivalBackSteps, Block.ArrivalBackDistance);
			}
		}));
}
