// Copyright Epic Games, Inc. All Rights Reserved.

#include "Simulation/HOLGatherProcessor.h"
#include "Simulation/HOLUnitView.h"

#include "Buildings/HOLBuilding.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Buildings/HOLConstructionRules.h"
#include "Buildings/HOLProductionSubsystem.h"
#include "Commands/HOLCommandSubsystem.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "EngineUtils.h"
#include "GameFramework/GameStateBase.h"
#include "HAL/IConsoleManager.h"
#include "HeroesOfLibertyLog.h"
#include "Match/HOLGameState.h"
#include "Match/HOLPlayerState.h"
#include "Match/HOLSpecializationSubsystem.h"
#include "MassCommonFragments.h"
#include "MassCommonTypes.h"
#include "MassEntitySubsystem.h"
#include "MassExecutionContext.h"
#include "NavigationSystem.h"
#include "Resources/HOLSourceSubsystem.h"
#include "Resources/HOLSourceTypes.h"
#include "Simulation/HOLBuildFragments.h"
#include "Simulation/HOLCrusadeSubsystem.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"
#include "Technologies/HOLTechnologyRules.h"

namespace UE::HeroesOfLiberty::Gather
{
	int32 LogWalks = 0;
	FAutoConsoleVariableRef CVarLogWalks(TEXT("hol.Gather.LogWalks"), LogWalks,
		TEXT("1: every gathering walk much longer than the straight line is logged at its end (D308: what was walked, from where to where)"));

	int32 LogDeposits = 0;
	FAutoConsoleVariableRef CVarLogDeposits(TEXT("hol.Gather.LogDeposits"), LogDeposits,
		TEXT("1: every unload at a deposit is logged (scripted checks of J5: the stock rises at the deposit only)"));

	int32 SwitchSource = 1;
	FAutoConsoleVariableRef CVarSwitchSource(TEXT("hol.Gather.SwitchSource"), SwitchSource,
		TEXT("D936 (Q-gather-detour-1128 = B for the AI's orders only): 1: an AI Peasant whose best free spot at the source it was sent to costs more than hol.Gather.SwitchRatio times its straight distance to it takes the neighbouring source of the same massif whose free spot costs least; 0: the source it was sent to, for everyone (A); a human's Peasant always keeps its source"));

	float SwitchRatio = 1.5f;
	FAutoConsoleVariableRef CVarSwitchRatio(TEXT("hol.Gather.SwitchRatio"), SwitchRatio,
		TEXT("D936: the walk (navmesh path, else straight line) to the best free spot of a source over the straight distance to the source's centre, above which an AI Peasant looks for a cheaper source of the massif (hol.Gather.SwitchSource)"));

	/** Whether Slot is an AI seat: a bot's player state, or a slot of the launch configuration set to AI. */
	bool IsAISlot(const UWorld* World, const uint8 Slot)
	{
		const AHOLGameState* State = World ? World->GetGameState<AHOLGameState>() : nullptr;
		if (!State)
		{
			return false;
		}
		const FHOLMatchConfig& Config = State->GetLaunchConfig();
		if (Config.Slots.IsValidIndex(Slot) && Config.Slots[Slot].State == EHOLSlotState::AI)
		{
			return true;
		}
		for (const APlayerState* Each : State->PlayerArray)
		{
			const AHOLPlayerState* HOLEach = Cast<AHOLPlayerState>(Each);
			if (HOLEach && HOLEach->IsABot() && HOLEach->GetPlayerIndex() == Slot)
			{
				return true;
			}
		}
		return false;
	}

	int32 ShortestSpot = 1;
	FAutoConsoleVariableRef CVarShortestSpot(TEXT("hol.Gather.ShortestSpot"), ShortestSpot,
		TEXT("1: a gatherer takes, of the free spots of its source, the one with the shortest walk (GLORFINDEL-1128b); 0: the first free one of the ring (the side facing the deposit first)"));

	int32 RoundTripSpot = 1;
	FAutoConsoleVariableRef CVarRoundTripSpot(TEXT("hol.Gather.RoundTripSpot"), RoundTripSpot,
		TEXT("GLORFINDEL-0932b: 1: the free spots of a source are priced out AND back to the deposit (a spot at the back of a grove cheap to reach from the flank cost 1994 cm back for 798 out): the price is the walk out plus what the way back costs over the straight line to the deposit, also what hol.Gather.SwitchRatio is measured on; 0: the walk out alone (the old rule)"));

	/**
	 * The walk from From to a spot: the navmesh path's length when there is a navmesh and a path, else the straight line; a
	 * spot no path reaches comes after every reachable one (still chosen when it is the only one: the least bad).
	 */
	TFunction<double(const FVector&, const FVector&)> PathCostOverride;

	double GetSpotWalkCost(UNavigationSystemV1* NavSystem, const ANavigationData* NavData, const FVector& From, const FVector& Spot)
	{
		if (PathCostOverride)
		{
			return PathCostOverride(From, Spot);
		}
		const double Straight = FVector::Dist2D(From, Spot);
		if (!NavSystem || !NavData)
		{
			return Straight;
		}
		const FPathFindingResult Result = NavSystem->FindPathSync(FPathFindingQuery(NavData, *NavData, From, Spot));
		return Result.IsSuccessful() && Result.Path.IsValid() ? FMath::Max(Straight, static_cast<double>(Result.Path->GetLength())) : Straight + 1.0e7;
	}

	/** The resources an income is counted for (EHOLResource: Food, Wood, Stone, Gold). */
	constexpr int32 ResourceCount = 4;

	float SpeedScale = 1.f;
	FAutoConsoleVariableRef CVarSpeedScale(TEXT("hol.Gather.SpeedScale"), SpeedScale,
		TEXT("Every gatherer gathers this many times as fast, on this server (development: hol.Cheat.GatherSpeed and the cheats' panel set it; D291); ")
		TEXT("1: the table's rates"));

	float SpotSpacing = 100.f;
	FAutoConsoleVariableRef CVarSpotSpacing(TEXT("hol.Gather.SpotSpacing"), SpotSpacing,
		TEXT("Distance (cm) between two gatherers' spots, at one source or two side by side (D309): two Peasants' bodies (60 cm radius) overlapping a little, ")
		TEXT("pressed against a wood's edge as in AoE IV (the user's trial of D309: 70 overlapped by half, too tight); 140: two bodies and a gap, as before"));

	float NearbyMassifRange = static_cast<float>(HOLGather::NearbyMassifDistance);
	FAutoConsoleVariableRef CVarNearbyMassifRange(TEXT("hol.Gather.NearbyMassifRange"), NearbyMassifRange,
		TEXT("Distance (cm) at most between a source of a full massif and a source of a nearby grove of the same resource, where its gatherers ")
		TEXT("look for a free spot next (D309 point 6, the user's choice: ~20 m); 0: none, idle in front of the source at once"));

	/**
	 * Gap (cm) between the bodies of a gatherer standing at its spot and its source: the navmesh ends one agent radius
	 * from a source, a spot a little inside it is reached exactly (on its edge, the unit stopped 12 cm short).
	 */
	constexpr double SpotGap = 15.;
	/** Steps a gatherer stopped idle keeps settling after the first (J7a.6): a few looks undo what one leaves. */
	constexpr uint8 StopSettleSteps = 10;
	/**
	 * Steps at most a gatherer stopped idle keeps settling while it still overlaps a body at rest (3 s at 20 Hz): two or
	 * three stopped at one deposit point in the same step, pressed against its wall, needed more than StopSettleSteps
	 * (quick_check: 69 cm apart). Never forever: one pinned between a wall and others stops looking.
	 */
	constexpr uint8 StopSettleMaxSteps = 60;
	/** Two bodies closer than their radii less this (cm) still overlap: the stopped gatherer keeps settling. */
	constexpr double SettledTolerance = 10.;
	/**
	 * Gap (cm) between two idle gatherers' bodies at their points in front of a full source, and between those points and
	 * the gatherers' spots (D309): they never overlap, nor stand on a spot.
	 */
	constexpr double StandSpacingGap = 20.;
	/**
	 * A gatherer pushed farther than this (cm, body to body) from its source walks back to its spot (S7: at 60 cm, the
	 * passers-by made the gatherers walk back and forth).
	 */
	constexpr double KeepGatheringGap = 120.;
	/** A walk to the source ends in contact within this gap (cm, body to body): one stopped short by a neighbour still gathers. */
	constexpr double ArrivalGap = 60.;
	/** Distance (cm) the navmesh must be open outward from a spot, away from its source. */
	constexpr double OpenOutwardDistance = 300.;
	/** Arrivals that missed their spot in a row before a gatherer tries a neighbour of its source. */
	constexpr int32 MaxSourceMisses = 3;
	/** Arrivals that missed the deposit in a row before a carrier gives up and stands, its load kept. */
	constexpr int32 MaxDepositMisses = 6;
	/**
	 * Walks to its source in a row whose path ended short of the spot (shut in by buildings, J6b.2) before a gatherer gives
	 * up and stands, its load kept, as a carrier that cannot reach a deposit; it would otherwise try spot after spot forever.
	 */
	constexpr int32 MaxUnreachableWalks = 6;
	/**
	 * Gap (cm) between the body of a gatherer with no room and its source, where it stands idle when no point of the rows
	 * in front is free (D309): the place of an order, among the units standing there.
	 */
	constexpr double StandBeforeGap = 150.;
	/** IA2.6b: how long (s) a source a gatherer stood idle in front of for want of a spot is shown full to the AI's summary. */
	constexpr double FullShownSeconds = 20.;
	/**
	 * Rows of points in front of a source where its idle gatherers stand, one per unit (D309, 3rd trial of J5b.2), looked
	 * through so many at a time, farther out while none is free (D309 point 6: rows without limit).
	 */
	constexpr int32 StandRows = 6;
	/**
	 * Rows at most (some 6,500 points, 90 m out): a bound against a source the navmesh never reaches around, not a limit
	 * met by a match (175 Peasants on one wood stand in the first 10 or so).
	 */
	constexpr int32 MaxStandRows = 64;
	/**
	 * Gap (cm) between a carrier's body and the deposit at its unloading spot, beyond the clearance every body keeps from a
	 * footprint (D310): the spot is on the navmesh, which ends that far from the footprint (and up to ~17 cm more).
	 */
	constexpr double DepositSpotGap = 20.;
	/**
	 * Unloads of one player sent as « +10 » per step at most (J5c.3): 8 at 20 steps a second is more than its HUD shows at
	 * once (AHOLPlayerController::MaxDepositPopups); the rest of a wave of unloads is not shown.
	 */
	constexpr int32 MaxDepositPopupsPerStep = 8;

	const TCHAR* GetResourceName(const EHOLResource Resource)
	{
		switch (Resource)
		{
		case EHOLResource::Food: return TEXT("Food");
		case EHOLResource::Wood: return TEXT("Wood");
		case EHOLResource::Stone: return TEXT("Stone");
		case EHOLResource::Gold: return TEXT("Gold");
		}
		return TEXT("?");
	}
}

UHOLGatherProcessor::FCounters UHOLGatherProcessor::Counters;

double UHOLGatherProcessor::GetSpotSpacing()
{
	return FMath::Max(1., static_cast<double>(UE::HeroesOfLiberty::Gather::SpotSpacing));
}

UHOLGatherProcessor::UHOLGatherProcessor()
	: EntityQuery(*this)
{
	bAutoRegisterWithProcessingPhases = false; // fixed step only (D219)
	ExecutionFlags = static_cast<int32>(EProcessorExecutionFlags::Server | EProcessorExecutionFlags::Standalone);
	ExecutionOrder.ExecuteInGroup = UE::Mass::ProcessorGroupNames::Tasks;
	// After the orders of the step: it sees the arrivals, and a player's order already ended a gathering.
	ExecutionOrder.ExecuteAfter.Add(TEXT("HOLUnitOrderProcessor"));
	ExecutionOrder.ExecuteBefore.Add(TEXT("MassNavMeshPathFollowProcessor"));
	bRequiresGameThreadExecution = true; // the order queue, the sources, the navigation and the players' stocks
}

void UHOLGatherProcessor::ConfigureQueries(const TSharedRef<FMassEntityManager>& EntityManager)
{
	EntityQuery.AddRequirement<FHOLGatherFragment>(EMassFragmentAccess::ReadWrite);
	EntityQuery.AddRequirement<FHOLMoveOrderFragment>(EMassFragmentAccess::ReadOnly);
	EntityQuery.AddRequirement<FHOLUnitStateFragment>(EMassFragmentAccess::ReadWrite);
	EntityQuery.AddRequirement<FTransformFragment>(EMassFragmentAccess::ReadWrite); // a stopped gatherer leaves a deposit's wall
	EntityQuery.AddConstSharedRequirement<FHOLUnitTypeConstants>(EMassFragmentPresence::All);
	EntityQuery.AddTagRequirement<FHOLLightUnitTag>(EMassFragmentPresence::All);
}

void UHOLGatherProcessor::Execute(FMassEntityManager& EntityManager, FMassExecutionContext& Context)
{
	UWorld* World = EntityManager.GetWorld();
	FStepContext Step;
	Step.EntityManager = &EntityManager;
	Step.Sources = World ? World->GetSubsystem<UHOLSourceSubsystem>() : nullptr;
	Step.Commands = World ? World->GetSubsystem<UHOLCommandSubsystem>() : nullptr;
	Step.Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	Step.Production = World ? World->GetSubsystem<UHOLProductionSubsystem>() : nullptr;
	if (!Step.Sources || !Step.Commands || !Step.Units)
	{
		return;
	}
	Step.NavSystem = FNavigationSystem::GetCurrent<UNavigationSystemV1>(World);
	Step.NavData = Step.NavSystem ? Step.NavSystem->GetDefaultNavDataInstance() : nullptr;
	Step.StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
	// Spots taken since the last step, and spots left: every source may have room again (D309).
	FullSources.Reset();
	GameSeconds += Step.StepSeconds;

	RefreshDeposits(*World);
	LastWorld = World;
	PruneChainSources(Step);
	ApplyGatherOrders(Step);

	// Each player's gatherers by resource, counted again at every step (J5b, D307).
	GathererCounts.Reset();
	GatherIncomeSums.Reset();
	CollectRestingBodies(Context);
	EntityQuery.ForEachEntityChunk(Context, [this, &Step](FMassExecutionContext& Context)
	{
		const TArrayView<FHOLGatherFragment> Gathers = Context.GetMutableFragmentView<FHOLGatherFragment>();
		const TConstArrayView<FHOLMoveOrderFragment> Moves = Context.GetFragmentView<FHOLMoveOrderFragment>();
		const TArrayView<FHOLUnitStateFragment> States = Context.GetMutableFragmentView<FHOLUnitStateFragment>();
		const TArrayView<FTransformFragment> Transforms = Context.GetMutableFragmentView<FTransformFragment>();
		const FHOLUnitTypeConstants& Constants = Context.GetConstSharedFragment<FHOLUnitTypeConstants>();
		for (FMassExecutionContext::FEntityIterator EntityIt = Context.CreateEntityIterator(); EntityIt; ++EntityIt)
		{
			// Settled at the last step's separation (D309), or a few steps more once stopped (J7a.6), and on until it no
			// longer overlaps a body at rest (StopSettleMaxSteps at most).
			FHOLGatherFragment& Settler = Gathers[EntityIt];
			using namespace UE::HeroesOfLiberty::Gather;
			if (Settler.SettleSteps > 0 && !Settler.IsGathering() && Moves[EntityIt].Phase == EHOLMovePhase::None)
			{
				// Out of a deposit's visible wall at once: pushed into it by the others stopped there with it, it was eased
				// out 10 cm a step once it stopped looking (EtapeDefini C.3), back onto them (quick_check: 69 cm apart).
				// Out of it, the settling parts them along the wall.
				const FVector Location = Transforms[EntityIt].GetTransform().GetLocation();
				FVector2D Position(Location);
				if (EaseOutOfDeposits(Constants.Radius, Position))
				{
					Transforms[EntityIt].GetMutableTransform().SetLocation(FVector(Position.X, Position.Y, Location.Z));
				}
			}
			if (Settler.SettleSteps > 0 && Settler.SettleSteps <= StopSettleMaxSteps - StopSettleSteps
				&& (Settler.IsGathering() || (Moves[EntityIt].Phase == EHOLMovePhase::None
					&& !OverlapsRestingBody(Context.GetEntity(EntityIt), FVector2D(Transforms[EntityIt].GetTransform().GetLocation()), Constants.Radius))))
			{
				Settler.SettleSteps = 0;
			}
			Settler.bSettling = Settler.SettleSteps > 0;
			Settler.SettleSteps -= Settler.SettleSteps > 0 ? 1 : 0;
			if (!Gathers[EntityIt].IsGathering() || States[EntityIt].CurrentHealth <= 0)
			{
				// Dying (J7b.4): its task is over.
				continue;
			}
			FGatherer Gatherer{ Context.GetEntity(EntityIt), Gathers[EntityIt], Moves[EntityIt], States[EntityIt],
				Transforms[EntityIt].GetTransform().GetLocation(), States[EntityIt].OwnerPlayer, Constants };
			Advance(Step, Gatherer);
			if (Gatherer.Gather.IsGathering())
			{
				SyncActivity(Step, Gatherer);
				CountGatherer(Step, Gatherer);
			}
		}
	});
	PublishGathererCounts(Step);
	PublishOccupants(Step);
	SendDepositPopups(Step);
}

void UHOLGatherProcessor::CollectRestingBodies(FMassExecutionContext& Context)
{
	RestingBodies.Reset();
	bool bAnySettler = false;
	EntityQuery.ForEachEntityChunk(Context, [this, &bAnySettler](FMassExecutionContext& Context)
	{
		const TConstArrayView<FHOLGatherFragment> Gathers = Context.GetFragmentView<FHOLGatherFragment>();
		for (FMassExecutionContext::FEntityIterator EntityIt = Context.CreateEntityIterator(); EntityIt; ++EntityIt)
		{
			bAnySettler |= Gathers[EntityIt].SettleSteps > 0 && !Gathers[EntityIt].IsGathering();
		}
	});
	if (!bAnySettler)
	{
		return;
	}
	EntityQuery.ForEachEntityChunk(Context, [this](FMassExecutionContext& Context)
	{
		const TConstArrayView<FHOLUnitStateFragment> States = Context.GetFragmentView<FHOLUnitStateFragment>();
		const TConstArrayView<FTransformFragment> Transforms = Context.GetFragmentView<FTransformFragment>();
		const FHOLUnitTypeConstants& Constants = Context.GetConstSharedFragment<FHOLUnitTypeConstants>();
		for (FMassExecutionContext::FEntityIterator EntityIt = Context.CreateEntityIterator(); EntityIt; ++EntityIt)
		{
			// On a round trip it walks through every unit (D309); at its source it stands at the spots' spacing.
			const EHOLUnitActivity Activity = States[EntityIt].Activity;
			if (States[EntityIt].CurrentHealth <= 0 || Activity == EHOLUnitActivity::GatherTrip || Activity == EHOLUnitActivity::Gathering)
			{
				continue;
			}
			RestingBodies.Add({ Context.GetEntity(EntityIt), FVector2D(Transforms[EntityIt].GetTransform().GetLocation()), Constants.Radius });
		}
	});
}

bool UHOLGatherProcessor::EaseOutOfDeposits(const float Radius, FVector2D& Position) const
{
	TArray<HOLConstruction::FWallBody, TInlineAllocator<8>> Near;
	for (const FDeposit& Deposit : Deposits)
	{
		const double Yaw = FMath::DegreesToRadians(static_cast<double>(Deposit.Footprint.Yaw));
		Near.Add({ Deposit.Footprint.Centre, Deposit.Footprint.HalfExtent, FMath::Cos(Yaw), FMath::Sin(Yaw) });
	}
	const double VisualGap = FMath::Max(0., static_cast<double>(UHOLBuildingSettings::GetBodyInset() - UHOLBuildingSettings::GetVisualInset()));
	// The whole way out in one step (the keep-out's ease goes 10 cm a step).
	return !Near.IsEmpty() && HOLConstruction::EaseOutOfVisibleWalls(Near, Radius, VisualGap, 1000., Position);
}

bool UHOLGatherProcessor::OverlapsRestingBody(const FMassEntityHandle Entity, const FVector2D& Location, const float Radius) const
{
	using namespace UE::HeroesOfLiberty::Gather;
	for (const FRestingBody& Body : RestingBodies)
	{
		if (Body.Entity != Entity && FVector2D::DistSquared(Body.Location, Location) < FMath::Square(Radius + Body.Radius - SettledTolerance))
		{
			return true;
		}
	}
	return false;
}

void UHOLGatherProcessor::RefreshDeposits(UWorld& World)
{
	// A few buildings per player: read again at each step, a new one or a lost one counts at once.
	Deposits.Reset();
	Sanctuaries.Reset();
	for (FHOLBuildingIterator It(&World); It; ++It)
	{
		const FHOLBuildingTypeRow* Type = It->GetType();
		// D602, D690: a finished Sanctuary or field chapel of the Dawn raises the food of its owner's farm fields around it (the same
		// +15 % within 30 m, never stacked: GetSanctuaryFarmPercent takes the zone, not a count).
		if (Type && (It->GetTypeName() == HOLBuildingTypeNames::Sanctuary || It->GetTypeName() == HOLBuildingTypeNames::FieldChapel) && It->IsFinished())
		{
			Sanctuaries.Emplace(It->GetOwnerPlayer(), FVector2D(It->GetActorLocation()));
		}
		// Only a finished building takes deliveries (D312): a camp's foundation is no deposit yet, nor a forum down (D351).
		if (!Type || Type->Accepts.IsEmpty() || !It->TakesDeliveries())
		{
			continue;
		}
		FDeposit& Deposit = Deposits.AddDefaulted_GetRef();
		Deposit.Footprint.Centre = FVector2D(It->GetActorLocation());
		// Its body, inset in its tiles (D324): the gatherers unload at its wall.
		Deposit.Footprint.HalfExtent = UHOLBuildingSettings::GetBodySize(Type->Footprint) * 0.5;
		Deposit.Footprint.Yaw = static_cast<float>(It->GetActorRotation().Yaw);
		Deposit.GroundZ = static_cast<float>(It->GetActorLocation().Z);
		Deposit.OwnerPlayer = It->GetOwnerPlayer();
		Deposit.Accepts = Type->Accepts;
		Deposit.TypeName = It->GetTypeName();
		Deposit.Building = *It;
	}
}

void UHOLGatherProcessor::PruneChainSources(const FStepContext& Step)
{
	// D328: only the units sent by their player look here; one is dropped once at its source, on another, or gone.
	for (auto It = ChainSources.CreateIterator(); It; ++It)
	{
		const FMassEntityHandle Entity = Step.Units->FindEntity(It.Key());
		const FHOLGatherFragment* Gather = Step.EntityManager->IsEntityValid(Entity) ? Step.EntityManager->GetFragmentDataPtr<FHOLGatherFragment>(Entity) : nullptr;
		const FHOLUnitStateFragment* State = Gather ? Step.EntityManager->GetFragmentDataPtr<FHOLUnitStateFragment>(Entity) : nullptr;
		if (!Gather || !State || State->CurrentHealth <= 0 || !Gather->IsGathering() || Gather->SourceIndex != It.Value().SourceIndex
			|| Gather->Phase == EHOLGatherPhase::Gathering)
		{
			It.RemoveCurrent();
		}
	}
}

void UHOLGatherProcessor::ApplyGatherOrders(const FStepContext& Step)
{
	using namespace UE::HeroesOfLiberty::Gather;
	TArray<FHOLGatherOrder> Orders;
	Step.Commands->ConsumeGatherOrders(Orders);
	FMassEntityManager& EntityManager = *Step.EntityManager;
	for (const FHOLGatherOrder& Order : Orders)
	{
		if (Order.SourceIndex == INDEX_NONE && !Order.Deposit.IsExplicitlyNull())
		{
			ApplyDropOffOrder(Step, Order);
			continue;
		}
		const TArray<FHOLSource>& Sources = Step.Sources->GetSources();
		if (!Sources.IsValidIndex(Order.SourceIndex) || !Sources[Order.SourceIndex].IsStanding())
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Gather order: source %d is not standing, ignored"), Order.SourceIndex);
			continue;
		}
		const EHOLResource Resource = Sources[Order.SourceIndex].Resource;
		int32 NumGatherers = 0;
		int32 NumRefused = 0;
		for (const uint32 UnitId : Order.UnitIds)
		{
			const FMassEntityHandle Entity = Step.Units->FindEntity(UnitId);
			if (!EntityManager.IsEntityValid(Entity))
			{
				continue;
			}
			const FHOLUnitStateFragment& State = EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity);
			const FHOLUnitTypeConstants& Constants = EntityManager.GetConstSharedFragmentDataChecked<FHOLUnitTypeConstants>(Entity);
			// Only a player's own units obey it (D288), only those that gather this resource, and never at another player's
			// farm field (IA1.2).
			if ((Order.PlayerIndex != INDEX_NONE && State.OwnerPlayer != Order.PlayerIndex)
				|| Constants.CarryCapacity <= 0 || Constants.GatherRates[Resource] <= 0.f
				|| !Sources[Order.SourceIndex].IsGatherableBy(State.OwnerPlayer))
			{
				++NumRefused;
				continue;
			}
			FHOLGatherFragment& Gather = EntityManager.GetFragmentDataChecked<FHOLGatherFragment>(Entity);
			// It stops building, its queue of sites forgotten (J6a.4, D312).
			if (FHOLBuildFragment* Build = EntityManager.GetFragmentDataPtr<FHOLBuildFragment>(Entity))
			{
				Build->Clear();
			}
			// Another resource: what it carries is kept until its first unit of this one (D306).
			Gather.StartTask(Order.SourceIndex, Resource);
			// Chains (D328): a player's order is drawn until the unit first reaches its source; the server's own are not.
			if (Order.bChain)
			{
				ChainSources.Add(UnitId, {Order.SourceIndex, Order.bRally});
			}
			else if (!ChainSources.IsEmpty())
			{
				ChainSources.Remove(UnitId);
			}
			++NumGatherers;
		}
		UE_LOG(LogHOLSimulation, Display, TEXT("Gather order of slot %d: %d units to source %d (%s)%s"), Order.PlayerIndex, NumGatherers,
			Order.SourceIndex, GetResourceName(Resource), NumRefused > 0 ? *FString::Printf(TEXT(", %d refused"), NumRefused) : TEXT(""));
	}
}

void UHOLGatherProcessor::ApplyDropOffOrder(const FStepContext& Step, const FHOLGatherOrder& Order)
{
	using namespace UE::HeroesOfLiberty::Gather;
	AHOLBuilding* Building = Order.Deposit.Get();
	// Checked again here (D485): still one of the player's deposits (finished, its own, taking deliveries).
	const FDeposit* Deposit = Deposits.FindByPredicate([Building](const FDeposit& Each) { return Building && Each.Building.Get() == Building; });
	if (!Deposit || (Order.PlayerIndex != INDEX_NONE && Deposit->OwnerPlayer != Order.PlayerIndex))
	{
		UE_LOG(LogHOLSimulation, Display, TEXT("Drop-off order of slot %d: the building takes no deliveries of this slot, ignored"), Order.PlayerIndex);
		return;
	}
	FMassEntityManager& EntityManager = *Step.EntityManager;
	int32 NumCarriers = 0;
	int32 NumRefused = 0;
	for (const uint32 UnitId : Order.UnitIds)
	{
		const FMassEntityHandle Entity = Step.Units->FindEntity(UnitId);
		if (!EntityManager.IsEntityValid(Entity))
		{
			continue;
		}
		const FHOLUnitStateFragment& State = EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Entity);
		FHOLGatherFragment* Gather = EntityManager.GetFragmentDataPtr<FHOLGatherFragment>(Entity);
		// Only the owner's units carrying a resource it takes (the load may have changed since the order was sorted).
		if (!Gather || State.OwnerPlayer != Deposit->OwnerPlayer || State.CurrentHealth <= 0 || Gather->Load.Amount <= 0
			|| !Deposit->Accepts.Contains(Gather->Load.Resource))
		{
			++NumRefused;
			continue;
		}
		// It stops building, its queue of sites forgotten (as for a gather order, D312).
		if (FHOLBuildFragment* Build = EntityManager.GetFragmentDataPtr<FHOLBuildFragment>(Entity))
		{
			Build->Clear();
		}
		// To this deposit, then idle (no source: the unload stops it, D485).
		Gather->StartDropOff(Order.Deposit);
		ChainSources.Remove(UnitId);
		++NumCarriers;
	}
	UE_LOG(LogHOLSimulation, Display, TEXT("Drop-off order of slot %d: %d units unload at %s (%.0f, %.0f)%s"), Order.PlayerIndex, NumCarriers,
		*Deposit->TypeName.ToString(), Deposit->Footprint.Centre.X, Deposit->Footprint.Centre.Y,
		NumRefused > 0 ? *FString::Printf(TEXT(", %d refused"), NumRefused) : TEXT(""));
}

void UHOLGatherProcessor::Advance(const FStepContext& Step, FGatherer& Gatherer)
{
	using namespace UE::HeroesOfLiberty::Gather;
	FHOLGatherFragment& Gather = Gatherer.Gather;
	// T5: the owner's technologies (the Wheelbarrow) raise what a worker carries before it goes to the deposit.
	const AHOLPlayerState* Owner = Step.Production ? Step.Production->FindPlayerState(Gatherer.OwnerPlayer) : nullptr;
	const int32 CarryCapacity = HOLTechnology::ScaleByPercent(Gatherer.Constants.CarryCapacity, Owner ? Owner->GetTechnologyBonusPercent(HOLTechnology::WorkerCarryStat) : 0);
	const TArray<FHOLSource>& Sources = Step.Sources->GetSources();
	const bool bHasSource = Sources.IsValidIndex(Gather.SourceIndex);
	const FHOLSource* Source = bHasSource ? &Sources[Gather.SourceIndex] : nullptr;
	// Its walk is over: the order it gave itself was applied (a new serial), then ended (no phase).
	const bool bArrived = Gather.bWalkIssued && Gatherer.Move.OrderSerial != Gather.OrderSerialBefore && Gatherer.Move.Phase == EHOLMovePhase::None;
	if (Gather.bWalkIssued)
	{
		Gather.Walked += static_cast<float>(FVector::Dist2D(Gatherer.Location, Gather.LastLocation));
		Gather.LastLocation = Gatherer.Location;
		Gather.WalkSteps = static_cast<uint16>(FMath::Min<int32>(Gather.WalkSteps + 1, MAX_uint16));
		const FVector2D Line = FVector2D(Gather.Spot - Gather.WalkStart).GetSafeNormal();
		const FVector2D FromStart(Gatherer.Location - Gather.WalkStart);
		Gather.MaxLateral = FMath::Max(Gather.MaxLateral, static_cast<float>(FMath::Abs(FVector2D::CrossProduct(Line, FromStart))));
		const double Straight = FVector::Dist2D(Gather.WalkStart, Gatherer.Location);
		// GLORFINDEL-1127m6 instrumentation (BUG-ai_peasant-spin, zigzag): every 5th step of a walk that is already off the line, who and where, to name the cause (spot taken? pushed? route refused?).
		if (LogWalks != 0 && Gather.Phase != EHOLGatherPhase::Gathering && Gather.Walked > Straight * 1.3 + 300. && (Gather.WalkSteps % 5) == 0)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Gather zig: unit %u phase %d move %d serial %u/%u step %d at (%.0f, %.0f), %.0f cm walked, %.0f straight, %.0f off the line, spot (%.0f, %.0f) %.0f cm away, source %d, pushed %d"),
				static_cast<uint32>(Gatherer.Entity.Index), static_cast<int32>(Gather.Phase), static_cast<int32>(Gatherer.Move.Phase), static_cast<uint32>(Gatherer.Move.OrderSerial),
				static_cast<uint32>(Gather.OrderSerialBefore), static_cast<int32>(Gather.WalkSteps), Gatherer.Location.X, Gatherer.Location.Y, Gather.Walked, Straight, Gather.MaxLateral,
				Gather.Spot.X, Gather.Spot.Y, FVector::Dist2D(Gather.Spot, Gatherer.Location), static_cast<int32>(Gather.SourceIndex), static_cast<int32>(Gather.PushedBacks));
		}
		// Once, at the end of a walk (gathering at its source, it still counts as arrived).
		if (bArrived && Gather.Phase != EHOLGatherPhase::Gathering && LogWalks != 0 && Gather.Walked > Straight * 1.3 + 300.)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Gather walk: %s, %.0f cm walked for %.0f cm straight in %.1f s, %.0f cm off the line at most, from (%.0f, %.0f) to (%.0f, %.0f), spot (%.0f, %.0f)"),
				Gather.Phase == EHOLGatherPhase::ToDeposit ? TEXT("to deposit") : TEXT("to source"), Gather.Walked, Straight,
				Gather.WalkSteps * Step.StepSeconds, Gather.MaxLateral, Gather.WalkStart.X,
				Gather.WalkStart.Y, Gatherer.Location.X, Gatherer.Location.Y, Gather.Spot.X, Gather.Spot.Y);
		}
	}

	switch (Gather.Phase)
	{
	case EHOLGatherPhase::ToSource:
	{
		if (!Source || !Source->IsStanding())
		{
			if (Source)
			{
				OnSourceGone(Step, Gatherer);
			}
			else
			{
				Stop(Gatherer);
			}
			return;
		}
		if (!Source->IsGatherableBy(Gatherer.OwnerPlayer))
		{
			// Another player's farm field (IA1.2), given by a builder's queue or a camp (an order is refused before): as
			// a source gone, the next of its massif it may gather.
			OnSourceGone(Step, Gatherer);
			return;
		}
		if (HOLGather::IsFullOf(Gather.Load, Source->Resource, CarryCapacity))
		{
			WalkToDeposit(Step, Gatherer);
			return;
		}
		if (!Gather.bWalkIssued)
		{
			WalkToSource(Step, Gatherer);
			return;
		}
		if (!bArrived)
		{
			return;
		}
		const FHOLGatherSite Site{ FVector2D(Source->Location), Source->Radius };
		if (HOLGather::GetEdgeDistance(FVector2D(Gatherer.Location), Site) - Gatherer.Constants.Radius <= ArrivalGap)
		{
			StartGathering(Gatherer);
			return;
		}
		// Short of its spot (taken by another body, or pushed): another spot, then the nearest source of its massif with a
		// free spot, claimed until its walk there (D309); its massif full, its own source again.
		Gather.bWalkIssued = false;
		++Counters.MissedSpots;
		// GLORFINDEL-1127m6 instrumentation (BUG-ai_peasant-spin, zigzag): hypothesis H1 = the spot of a walk is blocked (trees), the arrival misses, the next spot is on the other side of the grove.
		if (LogWalks != 0)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Gather miss: unit %u at (%.0f, %.0f), spot (%.0f, %.0f) %.0f cm away, edge gap %.0f, short of slot %d, unreachable %d, misses %d, source %d"),
				static_cast<uint32>(Gatherer.Entity.Index), Gatherer.Location.X, Gatherer.Location.Y, Gather.Spot.X, Gather.Spot.Y, FVector::Dist2D(Gather.Spot, Gatherer.Location),
				HOLGather::GetEdgeDistance(FVector2D(Gatherer.Location), Site) - Gatherer.Constants.Radius, Gatherer.Move.bShortOfSlot ? 1 : 0,
				static_cast<int32>(Gather.UnreachableWalks), static_cast<int32>(Gather.Misses), static_cast<int32>(Gather.SourceIndex));
		}
		if (!Gatherer.Move.bShortOfSlot)
		{
			Gather.UnreachableWalks = 0;
		}
		else if (++Gather.UnreachableWalks >= MaxUnreachableWalks)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Gather: a unit of slot %d could not reach its source, it stands with its load"), Gatherer.OwnerPlayer);
			Stop(Gatherer);
			return;
		}
		if (++Gather.Misses >= MaxSourceMisses)
		{
			FVector Spot;
			const int32 Other = FindMassifSpot(Step, Gatherer, Gather.SourceIndex, Spot);
			if (Other != INDEX_NONE)
			{
				Gather.SourceIndex = Other;
				Gather.Spot = Spot;
				Gather.Misses = 0;
				return;
			}
			// Its massif is full (BUG-ai_peasant-spin): no other source to go to, and a new spot of the same ring only sends
			// it round the source again (the walk ends, the spot is taken, 190 cm to and fro, never given up). It stands before
			// the source as an idle worker, its load kept; the AI's brain sends it to a free source.
			Gather.Misses = 0;
			++Counters.NoSpotStops;
			StandBeforeSource(Step, Gatherer, *Source);
			return;
		}
		return;
	}
	case EHOLGatherPhase::Gathering:
	{
		if (!Source || !Source->IsStanding())
		{
			if (Source)
			{
				OnSourceGone(Step, Gatherer);
			}
			else
			{
				Stop(Gatherer);
			}
			return;
		}
		const double Gap = HOLGather::GetEdgeDistance(FVector2D(Gatherer.Location), FHOLGatherSite{ FVector2D(Source->Location), Source->Radius })
			- Gatherer.Constants.Radius;
		if (Gap > KeepGatheringGap)
		{
			// Pushed away by a passer-by (D292): back to its spot.
			Gather.Phase = EHOLGatherPhase::ToSource;
			Gather.bWalkIssued = false;
			// Pushed back again and again without a single unit gathered (BUG-ai_peasant-spin): the arrivals that succeed
			// reset Misses, so count the pushes themselves; as for the missed arrivals, another spot of its massif, else it
			// stands before the source as an idle worker.
			if (++Gather.PushedBacks >= MaxSourceMisses)
			{
				Gather.PushedBacks = 0;
				FVector Spot;
				const int32 Other = FindMassifSpot(Step, Gatherer, Gather.SourceIndex, Spot);
				if (Other != INDEX_NONE)
				{
					Gather.SourceIndex = Other;
					Gather.Spot = Spot;
					Gather.Misses = 0;
					return;
				}
				Gather.Misses = 0;
				++Counters.NoSpotStops;
				StandBeforeSource(Step, Gatherer, *Source);
			}
			return;
		}
		// Its type's rate (IA1.2: a farm field's RateScale; 1 for the map's sources), and an endless one never runs out.
		const FHOLSourceTypeRow* Type = Step.Sources->GetType(Source->TypeIndex);
		int32 Remaining = Type && Type->Endless ? MAX_int32 : Source->Remaining;
		const EHOLResource Resource = Source->Resource;
		const EHOLResource Carried = Gather.Load.Resource;
		int32 Lost = 0;
		const float Rate = GetSourceRate(Step, Gatherer, *Source);
		const int32 Taken = HOLGather::Gather(Gather.Load, Resource, Rate, Step.StepSeconds,
			CarryCapacity, Remaining, &Lost);
		if (Taken > 0)
		{
			// The registry's own count (it leaves the map at 0); Source is changed in place.
			Step.Sources->Take(Gather.SourceIndex, Taken);
			Gather.PushedBacks = 0;
		}
		if (Lost > 0 && LogDeposits != 0)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Gather: slot %d gathered its first %s, %d %s carried lost"), Gatherer.OwnerPlayer,
				GetResourceName(Resource), Lost, GetResourceName(Carried));
		}
		if (HOLGather::IsFullOf(Gather.Load, Resource, CarryCapacity))
		{
			WalkToDeposit(Step, Gatherer);
		}
		else if (Remaining <= 0)
		{
			OnSourceGone(Step, Gatherer);
		}
		return;
	}
	case EHOLGatherPhase::ToDeposit:
	{
		if (!Gather.bWalkIssued)
		{
			WalkToDeposit(Step, Gatherer);
			return;
		}
		if (!bArrived)
		{
			return;
		}
		const int32 DepositIndex = FindDeposit(Gatherer.OwnerPlayer, Gather.Load.Resource, Gatherer.Location, Gather.DepositTarget.Get());
		if (DepositIndex != INDEX_NONE && HOLGather::IsAtDeposit(FVector2D(Gatherer.Location), Gatherer.Constants.Radius, Deposits[DepositIndex].Footprint))
		{
			Unload(Step, Gatherer, Deposits[DepositIndex]);
			++Counters.Unloads;
			Gather.Misses = 0;
			Gather.DepositTarget.Reset();
			// A drop-off order is over once unloaded (D485, L.5b): it stops below (no source), the next item of its queue goes.
			Gather.bDropOrder = false;
			if (Source && Source->IsStanding())
			{
				Gather.Phase = EHOLGatherPhase::ToSource;
				Gather.bWalkIssued = false;
			}
			else if (Source)
			{
				OnSourceGone(Step, Gatherer);
			}
			else
			{
				Stop(Gatherer);
			}
			return;
		}
		Gather.bWalkIssued = false;
		++Counters.MissedDeposits;
		if (LogDeposits != 0)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Gather: slot %d missed the deposit at (%.0f, %.0f), %.0f cm from its spot, %.0f cm from the footprint"),
				Gatherer.OwnerPlayer, Gatherer.Location.X, Gatherer.Location.Y, FVector::Dist2D(Gatherer.Location, Gather.Spot),
				DepositIndex != INDEX_NONE ? HOLGather::GetDepositDistance(FVector2D(Gatherer.Location), Deposits[DepositIndex].Footprint) : -1.);
		}
		if (++Gather.Misses >= MaxDepositMisses)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Gather: a unit of slot %d could not reach a deposit, it stands with its load"), Gatherer.OwnerPlayer);
			Stop(Gatherer);
		}
		return;
	}
	default:
		return;
	}
}

void UHOLGatherProcessor::WalkToSource(const FStepContext& Step, FGatherer& Gatherer)
{
	using namespace UE::HeroesOfLiberty::Gather;
	FHOLGatherFragment& Gather = Gatherer.Gather;
	const TArray<FHOLSource>& Sources = Step.Sources->GetSources();
	const FHOLSource& Source = Sources[Gather.SourceIndex];
	const float BodyRadius = Gatherer.Constants.Radius;

	// Already touching it (a player ordered it to the tree beside it): no walk.
	// A source of few places (a farm field, IA1.2) with none free: not here either.
	if (HOLGather::IsInContact(FVector2D(Gatherer.Location), BodyRadius, FHOLGatherSite{ FVector2D(Source.Location), Source.Radius })
		&& !IsSpotTaken(Step, FVector2D(Gatherer.Location), GetSpotSpacing(), Gatherer.Entity) && HasFreePlace(Step, Gather.SourceIndex, Gatherer.Entity))
	{
		Gather.Spot = Gatherer.Location;
		SpotClaims.Add(Gatherer.Entity.AsNumber(), Gather.SourceIndex, FVector2D(Gatherer.Location));
		ClaimPlace(Step, Gather.SourceIndex, Gatherer.Entity);
		StartGathering(Gatherer);
		return;
	}

	// D936: an AI Peasant whose best free spot here costs too much takes the cheaper neighbouring source of its massif.
	FVector Spot;
	if (SwitchSource != 0 && IsAISlot(Step.Production ? Step.Production->GetWorld() : nullptr, Gatherer.OwnerPlayer))
	{
		const int32 Cheaper = FindCheaperSource(Step, Gatherer, Gather.SourceIndex);
		if (Cheaper != INDEX_NONE && FindSourceSpot(Step, Cheaper, Gatherer.Location, BodyRadius, Gatherer.Entity, Spot, FindSourceDeposit(Gatherer.OwnerPlayer, Sources[Cheaper])))
		{
			if (LogWalks != 0)
			{
				UE_LOG(LogHOLSimulation, Display, TEXT("Gather switch: unit %u source %d -> %d (the best free spot of %d cost too much)"),
					static_cast<uint32>(Gatherer.Entity.Index), Gather.SourceIndex, Cheaper, Gather.SourceIndex);
			}
			Gather.SourceIndex = Cheaper;
			IssueWalk(Step, Gatherer, Spot);
			return;
		}
	}
	// Its spot on the side facing the deposit it will unload at (the user's trial of D309, after AoE IV).
	if (FindSourceSpot(Step, Gather.SourceIndex, Gatherer.Location, BodyRadius, Gatherer.Entity, Spot, FindSourceDeposit(Gatherer.OwnerPlayer, Source)))
	{
		IssueWalk(Step, Gatherer, Spot);
		return;
	}
	// Full for it, full for the others too (its own claim was no obstacle).
	if (Sources.IsValidIndex(Gather.SourceIndex))
	{
		FullSources.Add(Gather.SourceIndex);
	}
	// Its source is surrounded: the nearest source of its massif with a free spot, from it outward (the user's rule at
	// the 3rd trial of J5b.2: the gatherers fill the wood from the tree clicked and surround it, round the patch of
	// berries; a vein alone has no other, D309); the whole massif full, a nearby grove of the same resource (point 6).
	const int32 Other = FindMassifSpot(Step, Gatherer, Gather.SourceIndex, Spot);
	if (Other != INDEX_NONE)
	{
		Gather.SourceIndex = Other;
		IssueWalk(Step, Gatherer, Spot);
		return;
	}
	// The whole massif full, its nearby groves too: idle in front of the source it was sent to, on a point of its own.
	++Counters.NoSpotStops;
	StandBeforeSource(Step, Gatherer, Source);
}

void UHOLGatherProcessor::StandBeforeSource(const FStepContext& Step, FGatherer& Gatherer, const FHOLSource& Source)
{
	using namespace UE::HeroesOfLiberty::Gather;
	// The head of its queue with more after it (Shift, the user's trial of J6a.4): no standing idle here, its massif is
	// used up for it; the builders' step sends it to the next item of its queue, its load kept.
	if (const FHOLBuildFragment* Build = Step.EntityManager->GetFragmentDataPtr<FHOLBuildFragment>(Gatherer.Entity); Build && Build->HasQueuedNext())
	{
		Stop(Gatherer);
		if (LogDeposits != 0)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Gather: slot %d found no room in its massif, the next item of its queue"), Gatherer.OwnerPlayer);
		}
		return;
	}
	// IA2.6b: the AI's summary shows the source full for a few seconds.
	const int32 StoodSource = static_cast<int32>(&Source - Step.Sources->GetSources().GetData());
	if (Step.Sources->GetSources().IsValidIndex(StoodSource))
	{
		LastNoRoom.Add(StoodSource, GameSeconds);
	}
	// In front of it as seen from the gatherer, its load kept: an idle worker (the HUD's counter, the "." key) the player
	// sends elsewhere; it no longer waits there for a spot, unseen (D309).
	FVector2D Away = FVector2D(Gatherer.Location) - FVector2D(Source.Location);
	if (!Away.Normalize())
	{
		Away = FVector2D(1., 0.);
	}
	const float BodyRadius = Gatherer.Constants.Radius;
	FVector Front = Source.Location + FVector(Away * (Source.Radius + BodyRadius + StandBeforeGap), 0.);
	// Its own point, claimed as the gatherers' spots are: two idle gatherers never stand on one point, nor on a
	// gatherer's spot, of this source or of one beside it (the user's 3rd trial of J5b.2: gatherers walking through
	// every unit landed on the idle ones standing there, and two units at rest never part).
	const bool bClaimed = FindStandPoint(Step, Source, Gatherer.Location, BodyRadius, Gatherer.Entity, Front);
	const uint32 UnitId = Step.Units->FindUnitId(Gatherer.Entity);
	Stop(Gatherer);
	if (bClaimed)
	{
		// The claim lasts while it walks there or stands there (IsSpotTaken).
		Gatherer.Gather.Spot = Front;
		Gatherer.Gather.OrderSerialBefore = Gatherer.Move.OrderSerial;
	}
	if (UnitId != 0)
	{
		const uint32 UnitIds[] = { UnitId };
		// To its point exactly; with none free, among the units standing in front as for a player's order.
		Step.Commands->IssueMoveOrder(UnitIds, Front, INDEX_NONE, /*bFromTask*/ bClaimed);
	}
	if (LogDeposits != 0)
	{
		UE_LOG(LogHOLSimulation, Display, TEXT("Gather: slot %d found no room in its massif, it stands idle in front of it at (%.0f, %.0f)%s"),
			Gatherer.OwnerPlayer, Front.X, Front.Y, bClaimed ? TEXT("") : TEXT(", no point of its own free"));
	}
}

bool UHOLGatherProcessor::FindStandPoint(const FStepContext& Step, const FHOLSource& Source, const FVector& From, const float BodyRadius,
	const FMassEntityHandle Self, FVector& OutPoint)
{
	using namespace UE::HeroesOfLiberty::Gather;
	const FVector2D Centre(Source.Location);
	const double SpotOffset = BodyRadius + SpotGap;
	// Clear of the circle of spots, however close they stand on it (hol.Gather.SpotSpacing): that rule is the idle ones'.
	const double Spacing = 2. * BodyRadius + StandSpacingGap;
	const double SpotDistance = Source.Radius + SpotOffset;

	// The sources whose spots a row may meet: none of their spots is stood on, used or not. Gathered as the rows go farther
	// out, those beyond the last reach added to the ones already met.
	TArray<FHOLGatherSite, TInlineAllocator<32>> Sites;
	double SitesReach = -1.;
	TArray<FVector2D> Points;
	const FVector Extent(25., 25., 300.);
	for (int32 FirstRow = 0; FirstRow < MaxStandRows; FirstRow += StandRows)
	{
		const double Reach = SpotDistance + (FirstRow + StandRows + 1) * Spacing;
		// Through the grid of the sources (2026-11-05: a walk over the 142 935 sources of a Forest Medium, at each call).
		HOLGather::FindStandSites(Step.Sources->GetGrid(), Step.Sources->GetSources(), Source.Location, Reach, SitesReach, SpotOffset, Spacing,
			[&Sites](const FHOLGatherSite& Site) { Sites.Add(Site); });
		SitesReach = Reach;
		HOLGather::GetStandPoints(Centre, SpotDistance, Spacing, FVector2D(From) - Centre, StandRows, Points, FirstRow);
		for (const FVector2D& Point : Points)
		{
			if (!HOLGather::IsClearOfSpots(Point, Sites, SpotOffset, Spacing) || IsSpotTaken(Step, Point, Spacing, Self))
			{
				continue;
			}
			FVector Found(Point, Source.Location.Z);
			if (Step.NavSystem && Step.NavData)
			{
				FNavLocation OnNav;
				if (!Step.NavSystem->ProjectPointToNavigation(Found, OnNav, Extent, Step.NavData) || FVector::Dist2D(OnNav.Location, Found) > 20.)
				{
					continue;
				}
				// Not on one of the wood's islands no path reaches (as the spots, FindSourceSpot).
				const FVector2D Out = (Point - Centre).GetSafeNormal() * OpenOutwardDistance;
				FVector Hit;
				if (Step.NavData->Raycast(OnNav.Location, OnNav.Location + FVector(Out, 0.), Hit, Step.NavData->GetDefaultQueryFilter()))
				{
					continue;
				}
				Found = OnNav.Location;
				if (!HOLGather::IsClearOfSpots(FVector2D(Found), Sites, SpotOffset, Spacing) || IsSpotTaken(Step, FVector2D(Found), Spacing, Self))
				{
					continue;
				}
			}
			SpotClaims.Add(Self.AsNumber(), INDEX_NONE, FVector2D(Found));
			OutPoint = Found;
			return true;
		}
	}
	return false;
}

void UHOLGatherProcessor::WalkToDeposit(const FStepContext& Step, FGatherer& Gatherer)
{
	using namespace UE::HeroesOfLiberty::Gather;
	FHOLGatherFragment& Gather = Gatherer.Gather;
	Gather.Phase = EHOLGatherPhase::ToDeposit;
	// The deposit its player named (D485), while it still is one; else (lost on the way) the nearest.
	const int32 DepositIndex = FindDeposit(Gatherer.OwnerPlayer, Gather.Load.Resource, Gatherer.Location, Gather.DepositTarget.Get());
	if (DepositIndex == INDEX_NONE)
	{
		UE_LOG(LogHOLSimulation, Display, TEXT("Gather: slot %d has no deposit for %s, its gatherer stands with its load"), Gatherer.OwnerPlayer,
			GetResourceName(Gather.Load.Resource));
		Stop(Gatherer);
		return;
	}
	const FDeposit& Deposit = Deposits[DepositIndex];
	// A first try in front of it; a missed one slides along the wall, one side then the other.
	// (GLORFINDEL-0932e: the point is HOLGather::GetReturnPoint's, also what FindSourceSpot prices the way back to.)
	const FVector2D Spot = HOLGather::GetReturnPoint(FVector2D(Gatherer.Location), Deposit.Footprint, Gatherer.Constants.Radius + UHOLBuildingSettings::GetBodyClearance() + DepositSpotGap,
		GetTypeHash(Gatherer.Entity), Gather.Misses);
	IssueWalk(Step, Gatherer, FVector(Spot, Deposit.GroundZ));
}

void UHOLGatherProcessor::OnSourceGone(const FStepContext& Step, FGatherer& Gatherer)
{
	FHOLGatherFragment& Gather = Gatherer.Gather;
	Gather.bWalkIssued = false;
	Gather.Misses = 0;
	Gather.PushedBacks = 0;
	// The nearest source of its massif with a free spot, from the used-up one outward (a tree felled: the nearest free tree
	// of the wood), else of a nearby grove (D309 point 6), claimed until its walk there, its spot found again then (D309).
	// The source's resource: it may still carry another one (D306).
	FVector Spot;
	int32 NearestStanding = INDEX_NONE;
	const int32 Other = FindMassifSpot(Step, Gatherer, Gather.SourceIndex, Spot, &NearestStanding);
	if (Other != INDEX_NONE)
	{
		Gather.SourceIndex = Other;
		Gather.Spot = Spot;
		Gather.Phase = EHOLGatherPhase::ToSource;
		return;
	}
	if (NearestStanding != INDEX_NONE)
	{
		// The whole massif full: idle in front of the nearest source still standing, its load kept.
		++Counters.NoSpotStops;
		StandBeforeSource(Step, Gatherer, Step.Sources->GetSources()[NearestStanding]);
		return;
	}
	Gather.SourceIndex = INDEX_NONE;
	if (Gather.Load.Amount > 0)
	{
		// Nothing left to gather in its massif: it unloads what it carries, then stands (D296).
		WalkToDeposit(Step, Gatherer);
		return;
	}
	Stop(Gatherer);
}

int32 UHOLGatherProcessor::DepositLoad(UWorld& World, const int32 OwnerPlayer, FHOLGatherLoad& Load, FHOLResources& OutStock)
{
	// Its owner's stock, or the one kept for him while he is away (M6-Q16).
	const bool bHasStock = AHOLGameState::GetSlotStock(World, OwnerPlayer, OutStock);
	const int32 Amount = HOLGather::Deposit(Load, OutStock);
	if (bHasStock && Amount > 0)
	{
		AHOLGameState::SetSlotStock(World, OwnerPlayer, OutStock);
	}
	return Amount;
}

void UHOLGatherProcessor::Unload(const FStepContext& Step, FGatherer& Gatherer, const FDeposit& Deposit)
{
	using namespace UE::HeroesOfLiberty::Gather;
	FHOLGatherFragment& Gather = Gatherer.Gather;
	const EHOLResource Resource = Gather.Load.Resource;
	FHOLResources Stock;
	UWorld* World = Step.Production ? Step.Production->GetWorld() : nullptr;
	const int32 Amount = World ? DepositLoad(*World, Gatherer.OwnerPlayer, Gather.Load, Stock) : 0;
	Step.Sources->RecordDeposit(Gatherer.OwnerPlayer, Resource, Amount);
	if (Amount > 0)
	{
		// Its « +10 », for its owner alone, sent at the end of the step with the owner's other unloads (J5c.3).
		if (!DepositPopups.IsValidIndex(Gatherer.OwnerPlayer))
		{
			DepositPopups.SetNum(Gatherer.OwnerPlayer + 1);
		}
		TArray<FHOLDepositPopup>& Popups = DepositPopups[Gatherer.OwnerPlayer];
		if (Popups.Num() < MaxDepositPopupsPerStep)
		{
			FHOLDepositPopup& Popup = Popups.AddDefaulted_GetRef();
			Popup.Location = Gatherer.Location;
			Popup.Resource = Resource;
			Popup.Amount = static_cast<uint8>(FMath::Min(Amount, 255));
		}
	}
	if (LogDeposits != 0)
	{
		// Where, and who (J6b.1: a camp's builders unload at the camp, not at the centre).
		UE_LOG(LogHOLSimulation, Display, TEXT("Gather: slot %d unloaded %d %s (stock %s) at %s (%.0f, %.0f), unit #%u"), Gatherer.OwnerPlayer, Amount,
			GetResourceName(Resource), *Stock.ToString(), *Deposit.TypeName.ToString(), Deposit.Footprint.Centre.X,
			Deposit.Footprint.Centre.Y, Step.Units->FindUnitId(Gatherer.Entity));
	}
}

void UHOLGatherProcessor::StartGathering(FGatherer& Gatherer)
{
	Gatherer.Gather.Phase = EHOLGatherPhase::Gathering;
	Gatherer.Gather.Misses = 0;
	Gatherer.Gather.UnreachableWalks = 0;
	Gatherer.Gather.bSettling = true;
	Gatherer.State.Activity = EHOLUnitActivity::Gathering;
}

void UHOLGatherProcessor::SyncActivity(const FStepContext& Step, FGatherer& Gatherer)
{
	// Its round trip shows as one activity from the order to the end (D307): the walks it gives itself start at the next
	// step and end idle (UHOLUnitOrderProcessor), the waits for a spot stand; none of that is idleness.
	Gatherer.State.Activity = Gatherer.Gather.Phase == EHOLGatherPhase::Gathering ? EHOLUnitActivity::Gathering : EHOLUnitActivity::GatherTrip;
	if (Gatherer.State.Activity == EHOLUnitActivity::Gathering)
	{
		// What its gesture shows (J5c.1): its source's resource, the one it takes now (its load may still be another, D306).
		const TArray<FHOLSource>& Sources = Step.Sources->GetSources();
		Gatherer.State.GatherResource = Sources.IsValidIndex(Gatherer.Gather.SourceIndex) ? Sources[Gatherer.Gather.SourceIndex].Resource
			: Gatherer.Gather.Load.ProgressResource;
	}
}

void UHOLGatherProcessor::CountGatherer(const FStepContext& Step, const FGatherer& Gatherer)
{
	// Its source's resource; on its last way to a deposit (its source gone), what it carries.
	const TArray<FHOLSource>& Sources = Step.Sources->GetSources();
	const EHOLResource Resource = Sources.IsValidIndex(Gatherer.Gather.SourceIndex) ? Sources[Gatherer.Gather.SourceIndex].Resource
		: Gatherer.Gather.Load.Resource;
	if (!GathererCounts.IsValidIndex(Gatherer.OwnerPlayer))
	{
		GathererCounts.SetNum(Gatherer.OwnerPlayer + 1);
	}
	++GathererCounts[Gatherer.OwnerPlayer][Resource];
	// D788: its income a second, at its source corrected by its trips (one on its last way home, its source gone, counts nothing).
	if (Sources.IsValidIndex(Gatherer.Gather.SourceIndex))
	{
		using UE::HeroesOfLiberty::Gather::ResourceCount;
		const int32 Index = Gatherer.OwnerPlayer * ResourceCount + static_cast<int32>(Resource);
		if (!GatherIncomeSums.IsValidIndex(Index))
		{
			GatherIncomeSums.SetNumZeroed((Gatherer.OwnerPlayer + 1) * ResourceCount);
		}
		GatherIncomeSums[Index] += GetNetGatherRate(Step, Gatherer, Sources[Gatherer.Gather.SourceIndex]);
	}
}

float UHOLGatherProcessor::GetSourceRate(const FStepContext& Step, const FGatherer& Gatherer, const FHOLSource& Source) const
{
	const AHOLPlayerState* Owner = Step.Production ? Step.Production->FindPlayerState(Gatherer.OwnerPlayer) : nullptr;
	const FHOLSourceTypeRow* Type = Step.Sources->GetType(Source.TypeIndex);
	const EHOLResource Resource = Source.Resource;
	// D1006: the owner's board may raise the rate of this unit type (the Legions' Fosses de labeur: the Zombie +25 %); the table's rate without a rule.
	const UWorld* RateWorld = Step.Production ? Step.Production->GetWorld() : nullptr;
	const float UnitRate = UHOLSpecializationSubsystem::GatherRateOf(RateWorld, Gatherer.OwnerPlayer, Gatherer.Constants.TypeName, Gatherer.Constants.GatherRates[Resource]);
	// T5: the owner's technologies (the Plough, the Double axes, the Miner picks) raise the rate of their resource.
	// D602: a farm field in the zone of its owner's Sanctuary adds its percent to the technologies' (additive: to confirm).
	int32 SanctuaryPercent = 0;
	const TArray<FName>& SourceTypeNames = Step.Sources->GetTypeNames();
	if (SourceTypeNames.IsValidIndex(Source.TypeIndex) && SourceTypeNames[Source.TypeIndex] == HOLSourceTypeNames::FarmField)
	{
		TArray<FVector2D, TInlineAllocator<4>> Own;
		for (const TPair<uint8, FVector2D>& Sanctuary : Sanctuaries)
		{
			if (Sanctuary.Key == Gatherer.OwnerPlayer)
			{
				Own.Add(Sanctuary.Value);
			}
		}
		SanctuaryPercent = HOLGather::GetSanctuaryFarmPercent(Own, FVector2D(Source.Location));
	}
	// D91 / D1028: the Templars' Lay Brother gathers 15 % faster while its seat's crusade is on (the call to its end).
	int32 CrusadePercent = 0;
	const UWorld* StepWorld = Step.Production ? Step.Production->GetWorld() : nullptr;
	if (const UHOLCrusadeSubsystem* Crusade = StepWorld ? StepWorld->GetSubsystem<UHOLCrusadeSubsystem>() : nullptr)
	{
		CrusadePercent = HOLGather::GetCrusadeGatherPercent(Gatherer.Constants.TypeName, Crusade->IsCrusading(Gatherer.OwnerPlayer));
	}
	const float TechnologyScale = 1.f + 0.01f * (SanctuaryPercent + CrusadePercent + (Owner ? Owner->GetTechnologyBonusPercent(HOLTechnology::GetGatherStat(Resource)) : 0));
	return (Type ? Type->GatherRate(UnitRate) : UnitRate) * FMath::Clamp(UE::HeroesOfLiberty::Gather::SpeedScale, 0.1f, 10.f) * TechnologyScale;
}

float UHOLGatherProcessor::GetNetGatherRate(const FStepContext& Step, const FGatherer& Gatherer, const FHOLSource& Source) const
{
	const float Rate = GetSourceRate(Step, Gatherer, Source);
	if (Rate <= 0.f)
	{
		return 0.f;
	}
	const AHOLPlayerState* Owner = Step.Production ? Step.Production->FindPlayerState(Gatherer.OwnerPlayer) : nullptr;
	const float Load = static_cast<float>(FMath::Max(1, HOLTechnology::ScaleByPercent(Gatherer.Constants.CarryCapacity,
		Owner ? Owner->GetTechnologyBonusPercent(HOLTechnology::WorkerCarryStat) : 0)));
	// The walk there and back from the source to the nearest deposit taking its resource, at the gatherer's table speed
	// (an estimate: the Wheelbarrow and hol.Units.SpeedScale left out). No deposit: its rate at the source.
	float Trip = 0.f;
	const FHOLGatherDeposit* Deposit = FindSourceDeposit(Gatherer.OwnerPlayer, Source);
	if (Deposit && Gatherer.Constants.Speed > 0.f)
	{
		const double Distance = FMath::Max(0., HOLGather::GetDepositDistance(FVector2D(Source.Location), *Deposit) - Source.Radius);
		Trip = static_cast<float>(2. * Distance / Gatherer.Constants.Speed);
	}
	return Load / (Load / Rate + Trip);
}

void UHOLGatherProcessor::PublishGathererCounts(const FStepContext& Step) const
{
	const AGameStateBase* GameState = Step.Production ? Step.Production->GetWorld()->GetGameState() : nullptr;
	if (!GameState)
	{
		return;
	}
	// Every player, those with no gatherer left too (each state sends only when its counts changed).
	for (APlayerState* PlayerState : GameState->PlayerArray)
	{
		AHOLPlayerState* HOLPlayerState = Cast<AHOLPlayerState>(PlayerState);
		const int32 Slot = HOLPlayerState ? HOLPlayerState->GetPlayerIndex() : INDEX_NONE;
		if (Slot != INDEX_NONE)
		{
			HOLPlayerState->SetGatherers(GathererCounts.IsValidIndex(Slot) ? GathererCounts[Slot] : FHOLResources());
			// D788: its gatherers' income a minute, each one at its source corrected by its trips.
			FHOLResources Income;
			for (int32 Resource = 0; Resource < UE::HeroesOfLiberty::Gather::ResourceCount; ++Resource)
			{
				const int32 Index = Slot * UE::HeroesOfLiberty::Gather::ResourceCount + Resource;
				Income[static_cast<EHOLResource>(Resource)] = GatherIncomeSums.IsValidIndex(Index) ? FMath::RoundToInt(60.f * GatherIncomeSums[Index]) : 0;
			}
			HOLPlayerState->SetGatherIncome(Income);
		}
	}
}

void UHOLGatherProcessor::SendDepositPopups(const FStepContext& Step)
{
	for (int32 Slot = 0; Slot < DepositPopups.Num(); ++Slot)
	{
		TArray<FHOLDepositPopup>& Popups = DepositPopups[Slot];
		if (Popups.IsEmpty())
		{
			continue;
		}
		// Its own controller only: a client call goes to the owning connection (in solo, it runs here). An AI has none.
		const AHOLPlayerState* PlayerState = Step.Production ? Step.Production->FindPlayerState(Slot) : nullptr;
		if (AHOLPlayerController* Controller = PlayerState ? Cast<AHOLPlayerController>(PlayerState->GetPlayerController()) : nullptr)
		{
			Controller->ClientShowDepositPopups(Popups);
		}
		Popups.Reset();
	}
}

void UHOLGatherProcessor::Stop(FGatherer& Gatherer)
{
	if (Gatherer.State.Activity == EHOLUnitActivity::Gathering || Gatherer.State.Activity == EHOLUnitActivity::GatherTrip)
	{
		// Stopped on a walk it gave itself, it ends that walk first.
		Gatherer.State.Activity = Gatherer.Move.Phase != EHOLMovePhase::None ? EHOLUnitActivity::Moving : EHOLUnitActivity::Idle;
	}
	// Stopped where its round trip left it, having walked through every unit (D309; its walk's end already made it idle,
	// UHOLUnitOrderProcessor): it looks once, as a walker, and parts from a unit it stands on (J5b.3: Peasants idle at the
	// centre 29 cm apart once their berries were used up).
	Gatherer.Gather.bSettling = true;
	Gatherer.Gather.SettleSteps = UE::HeroesOfLiberty::Gather::StopSettleMaxSteps;
	Gatherer.Gather.Phase = EHOLGatherPhase::None;
	Gatherer.Gather.SourceIndex = INDEX_NONE;
	Gatherer.Gather.DepositTarget.Reset();
	Gatherer.Gather.bDropOrder = false;
	Gatherer.Gather.bWalkIssued = false;
	Gatherer.Gather.Misses = 0;
	Gatherer.Gather.UnreachableWalks = 0;
	Gatherer.Gather.PushedBacks = 0;
}

void UHOLGatherProcessor::IssueWalk(const FStepContext& Step, FGatherer& Gatherer, const FVector& Spot)
{
	const uint32 UnitId = Step.Units->FindUnitId(Gatherer.Entity);
	if (UnitId == 0)
	{
		Stop(Gatherer);
		return;
	}
	FHOLGatherFragment& Gather = Gatherer.Gather;
	++(Gather.Phase == EHOLGatherPhase::ToDeposit ? Counters.WalksToDeposit : Counters.WalksToSource);
	Gather.Spot = Spot;
	Gather.WalkStart = Gatherer.Location;
	Gather.LastLocation = Gatherer.Location;
	Gather.Walked = 0.f;
	Gather.MaxLateral = 0.f;
	Gather.WalkSteps = 0;
	Gather.OrderSerialBefore = Gatherer.Move.OrderSerial;
	Gather.bWalkIssued = true;
	const uint32 UnitIds[] = { UnitId };
	Step.Commands->IssueMoveOrder(UnitIds, Spot, INDEX_NONE, /*bFromTask*/ true);
}

bool UHOLGatherProcessor::FindSourceSpot(const FStepContext& Step, const int32 SourceIndex, const FVector& From, const float BodyRadius,
	const FMassEntityHandle Self, FVector& OutSpot, const FHOLGatherDeposit* Deposit, double* OutCost, const bool bClaim)
{
	using namespace UE::HeroesOfLiberty::Gather;
	// Its few places all held (a farm field's one, IA1.2): no spot, whatever room is left around it.
	if (!HasFreePlace(Step, SourceIndex, Self))
	{
		return false;
	}
	const FHOLSource& Source = Step.Sources->GetSources()[SourceIndex];
	const FVector2D Centre(Source.Location);
	const double Distance = Source.Radius + BodyRadius + SpotGap;
	// 100 cm (hol.Gather.SpotSpacing): two gatherers side by side overlap a little, never on one point.
	const double MinSpacing = GetSpotSpacing();

	// The side facing the deposit first (the point of its footprint nearest the source); with none, the gatherer's side.
	FVector2D Towards = Deposit ? HOLGather::GetDepositSpot(Centre, *Deposit, 0.) - Centre : FVector2D(From) - Centre;
	if (!Towards.Normalize())
	{
		Towards = FVector2D(1., 0.);
	}
	TArray<FVector2D> Spots;
	HOLGather::GetSourceSpots(Centre, Distance, MinSpacing, Towards, Spots);
	const FVector Extent(25., 25., 300.);
	double BestCost = TNumericLimits<double>::Max();
	double BestReturnCost = 0.;
	FVector BestSpot = FVector::ZeroVector;
	int32 BestRank = INDEX_NONE;
	for (const FVector2D& Spot : Spots)
	{
		// Spots of this source and of its neighbours alike (two trees side by side, D309).
		if (IsSpotTaken(Step, Spot, MinSpacing, Self))
		{
			continue;
		}
		FVector Found(Spot, Source.Location.Z);
		if (Step.NavSystem && Step.NavData)
		{
			// Between the trees of a wood, the navmesh is closed: only the spots on its edge are open (as in AoE).
			FNavLocation OnNav;
			if (!Step.NavSystem->ProjectPointToNavigation(Found, OnNav, Extent, Step.NavData) || FVector::Dist2D(OnNav.Location, Found) > 20.)
			{
				continue;
			}
			// Inside a wood, between four trees, the navmesh keeps small islands no path reaches: a spot is taken only
			// if the navmesh is open outward from the source (a unit pushed into an island could not leave it).
			const FVector2D Out = (Spot - Centre).GetSafeNormal() * OpenOutwardDistance;
			FVector Hit;
			if (Step.NavData->Raycast(OnNav.Location, OnNav.Location + FVector(Out, 0.), Hit, Step.NavData->GetDefaultQueryFilter()))
			{
				continue;
			}
			Found = OnNav.Location;
			// Where it will stand, up to 20 cm off: the spacing holds there too.
			if (IsSpotTaken(Step, FVector2D(Found), MinSpacing, Self))
			{
				continue;
			}
		}
		// GLORFINDEL-1128b: of the free spots, the one with the shortest walk (the first of the ring faced the deposit, so a
		// gatherer on the far side of the source walked round the grove to it: 2254 cm for 1295 cm straight). With
		// hol.Gather.ShortestSpot 0, the first free one (the old rule).
		const double WalkOut = ShortestSpot != 0 ? GetSpotWalkCost(Step.NavSystem, Step.NavData, From, Found) : 0.;
		// GLORFINDEL-0932b: and the way back to the deposit (where StartToDeposit sends it), not the walk out alone.
		double ReturnCost = 0.;
		double ReturnDetour = 0.;
		if (ShortestSpot != 0 && RoundTripSpot != 0 && Deposit)
		{
			// GLORFINDEL-0932e: priced at the point WalkToDeposit sends this unit to (its own spread along the wall), not at
			// the point in front of the spot: 311 cm priced, 2967 walked (ai_tower unit 7).
			const FVector2D ReturnSpot = HOLGather::GetReturnPoint(FVector2D(Found), *Deposit, BodyRadius + UHOLBuildingSettings::GetBodyClearance() + DepositSpotGap, GetTypeHash(Self), 0);
			ReturnCost = GetSpotWalkCost(Step.NavSystem, Step.NavData, Found, FVector(ReturnSpot, Found.Z));
			// Only what the way back costs OVER the straight line to the deposit (the detour round the grove: 1994 cm for 673
			// straight): the straight part is the geometry of the ring (a mill-facing spot is nearer the mill by definition),
			// counting it would send every Peasant to the mill-facing side, round the source (NearestSpotNoZigzag, AISwitchSource).
			ReturnDetour = FMath::Max(0., ReturnCost - FVector2D::Distance(FVector2D(Found), ReturnSpot));
		}
		const double Cost = WalkOut + ReturnDetour;
		if (Cost < BestCost)
		{
			BestCost = Cost;
			BestReturnCost = ReturnCost;
			BestSpot = Found;
			BestRank = Spots.IndexOfByKey(Spot);
		}
		if (ShortestSpot == 0)
		{
			break;
		}
	}
	if (BestRank == INDEX_NONE)
	{
		return false;
	}
	// The point it walks to and stands on (Gather.Spot): the claim lasts as long as that one (D309; the point off
	// the navmesh was claimed before, its claim lost once the gatherer's spot differed by more than 1 cm).
	if (OutCost)
	{
		*OutCost = BestCost;
	}
	if (!bClaim)
	{
		OutSpot = BestSpot;
		return true;
	}
	if (LogWalks != 0)
	{
		// GLORFINDEL-1127m6 instrumentation, hypothesis H2: the spot is on the far side of its source (a low rank = the side facing the deposit), so the route goes round the grove.
		UE_LOG(LogHOLSimulation, Display, TEXT("Gather spot: unit %u source %d rank %d of %d, spot (%.0f, %.0f) from (%.0f, %.0f), %.0f cm straight, source (%.0f, %.0f) radius %.0f, deposit %d, cost %.0f, return cost %.0f"),
			static_cast<uint32>(Self.Index), SourceIndex, BestRank, Spots.Num(), BestSpot.X, BestSpot.Y, From.X, From.Y, FVector::Dist2D(BestSpot, From),
			Centre.X, Centre.Y, Source.Radius, Deposit ? 1 : 0, BestCost, BestReturnCost);
		if (Deposit)
		{
			// GLORFINDEL-0932d instrumentation: the return point the price used (Along 0) against the one WalkToDeposit sends the unit
			// to (the entity's own spread along the wall): where each is, what the navmesh walk to each costs, from the spot chosen.
			const double ReturnGap = BodyRadius + UHOLBuildingSettings::GetBodyClearance() + DepositSpotGap;
			const FVector2D PricedPoint = HOLGather::GetDepositSpot(FVector2D(BestSpot), *Deposit, ReturnGap, 0.);
			const FVector2D SentPoint = HOLGather::GetReturnPoint(FVector2D(BestSpot), *Deposit, ReturnGap, GetTypeHash(Self), 0);
			UE_LOG(LogHOLSimulation, Display, TEXT("Gather return: unit %u spot (%.0f, %.0f): priced point (%.0f, %.0f) %.0f cm straight, walk %.0f; sent point (%.0f, %.0f) %.0f cm straight, walk %.0f"),
				static_cast<uint32>(Self.Index), BestSpot.X, BestSpot.Y, PricedPoint.X, PricedPoint.Y, FVector2D::Distance(FVector2D(BestSpot), PricedPoint),
				GetSpotWalkCost(Step.NavSystem, Step.NavData, BestSpot, FVector(PricedPoint, BestSpot.Z)), SentPoint.X, SentPoint.Y, FVector2D::Distance(FVector2D(BestSpot), SentPoint),
				GetSpotWalkCost(Step.NavSystem, Step.NavData, BestSpot, FVector(SentPoint, BestSpot.Z)));
		}
	}
	SpotClaims.Add(Self.AsNumber(), SourceIndex, FVector2D(BestSpot));
	ClaimPlace(Step, SourceIndex, Self);
	OutSpot = BestSpot;
	return true;
}

int32 UHOLGatherProcessor::FindCheaperSource(const FStepContext& Step, const FGatherer& Gatherer, const int32 FromSource)
{
	using namespace UE::HeroesOfLiberty::Gather;
	const TArray<FHOLSource>& Sources = Step.Sources->GetSources();
	if (!Sources.IsValidIndex(FromSource))
	{
		return INDEX_NONE;
	}
	// The cost of its best free spot where it was sent (none free: the massif's walk takes over, as before).
	FVector Spot;
	double OwnCost = 0.;
	if (!FindSourceSpot(Step, FromSource, Gatherer.Location, Gatherer.Constants.Radius, Gatherer.Entity, Spot, FindSourceDeposit(Gatherer.OwnerPlayer, Sources[FromSource]), &OwnCost, /*bClaim*/ false))
	{
		return INDEX_NONE;
	}
	// (OwnCost = the walk out + the detour of the way back over the straight line, hol.Gather.RoundTripSpot.)
	if (OwnCost <= static_cast<double>(SwitchRatio) * FVector::Dist2D(Gatherer.Location, Sources[FromSource].Location))
	{
		return INDEX_NONE;
	}
	const FHOLSourceMassifs& SourceMassifs = GetMassifs(Step);
	const int32 OwnMassif = SourceMassifs.GetMassif(FromSource);
	double BestCost = OwnCost;
	int32 BestSource = INDEX_NONE;
	// Every standing source of its own massif, each one's best free spot priced (nothing claimed).
	SourceMassifs.Search(FromSource, [this, &Step, &Gatherer, &Sources, &SourceMassifs, OwnMassif, FromSource, &BestCost, &BestSource](const int32 Index)
	{
		if (Index == FromSource || !Sources[Index].IsStanding() || !Sources[Index].IsGatherableBy(Gatherer.OwnerPlayer)
			|| SourceMassifs.GetMassif(Index) != OwnMassif || FullSources.Contains(Index))
		{
			return false;
		}
		FVector OtherSpot;
		double Cost = 0.;
		if (FindSourceSpot(Step, Index, Gatherer.Location, Gatherer.Constants.Radius, Gatherer.Entity, OtherSpot, FindSourceDeposit(Gatherer.OwnerPlayer, Sources[Index]), &Cost, /*bClaim*/ false) && Cost < BestCost)
		{
			BestCost = Cost;
			BestSource = Index;
		}
		return false;
	}, FindSourceDeposit(Gatherer.OwnerPlayer, Sources[FromSource]));
	return BestSource;
}

bool UHOLGatherProcessor::IsSpotTaken(const FStepContext& Step, const FVector2D& Spot, const double MinSpacing, const FMassEntityHandle Self)
{
	// A claim holds while its gatherer walks to that spot or gathers there, at the same source; an idle gatherer's point
	// in front of a full source, while it walks there or stands there, sent nowhere else (D309).
	const FMassEntityManager& EntityManager = *Step.EntityManager;
	return SpotClaims.IsTaken(Spot, MinSpacing, Self.AsNumber(), [&EntityManager](const FHOLSpotClaims::FClaim& Claim)
	{
		const FMassEntityHandle Entity = FMassEntityHandle::FromNumber(Claim.Owner);
		if (!EntityManager.IsEntityValid(Entity))
		{
			return true;
		}
		const FHOLGatherFragment* Gather = EntityManager.GetFragmentDataPtr<FHOLGatherFragment>(Entity);
		if (Gather && Claim.SourceIndex == INDEX_NONE)
		{
			// Its walk there not applied yet (the same order serial), or applied: its slot is that point.
			const FHOLMoveOrderFragment* Move = EntityManager.GetFragmentDataPtr<FHOLMoveOrderFragment>(Entity);
			return !Move || Gather->Phase != EHOLGatherPhase::None || FVector2D::DistSquared(FVector2D(Gather->Spot), Claim.Spot) > 1.
				|| (Move->OrderSerial != Gather->OrderSerialBefore && FVector2D::DistSquared(FVector2D(Move->Slot), Claim.Spot) > 1.);
		}
		return !Gather || Gather->SourceIndex != Claim.SourceIndex
			|| (Gather->Phase != EHOLGatherPhase::ToSource && Gather->Phase != EHOLGatherPhase::Gathering)
			|| FVector2D::DistSquared(FVector2D(Gather->Spot), Claim.Spot) > 1.;
	});
}

bool UHOLGatherProcessor::HasFreePlace(const FStepContext& Step, const int32 SourceIndex, const FMassEntityHandle Self)
{
	const TArray<FHOLSource>& Sources = Step.Sources->GetSources();
	const FHOLSourceTypeRow* Type = Sources.IsValidIndex(SourceIndex) ? Step.Sources->GetType(Sources[SourceIndex].TypeIndex) : nullptr;
	if (!Type || Type->Places <= 0)
	{
		return true;
	}
	TArray<uint64>* Holders = PlaceHolders.Find(SourceIndex);
	if (!Holders)
	{
		return true;
	}
	// Self's own is let go: it looks again.
	PruneHolders(Step, SourceIndex, *Holders, Self.AsNumber());
	return Holders->Num() < Type->Places;
}

void UHOLGatherProcessor::PruneHolders(const FStepContext& Step, const int32 SourceIndex, TArray<uint64>& Holders, const uint64 SelfNumber)
{
	// A holder keeps its place while its task is this source, on its way to the deposit too (it comes back to it, as a
	// farmer in AoE IV); gone, dying, stopped or sent elsewhere, it lets it go.
	const FMassEntityManager& EntityManager = *Step.EntityManager;
	Holders.RemoveAll([&EntityManager, SourceIndex, SelfNumber](const uint64 Owner)
	{
		if (Owner == SelfNumber)
		{
			return true;
		}
		const FMassEntityHandle Entity = FMassEntityHandle::FromNumber(Owner);
		if (!EntityManager.IsEntityValid(Entity))
		{
			return true;
		}
		const FHOLGatherFragment* Gather = EntityManager.GetFragmentDataPtr<FHOLGatherFragment>(Entity);
		const FHOLUnitStateFragment* State = EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(Entity);
		return !Gather || !State || State->CurrentHealth <= 0 || Gather->Phase == EHOLGatherPhase::None || Gather->SourceIndex != SourceIndex;
	});
}

void UHOLGatherProcessor::PublishOccupants(const FStepContext& Step)
{
	// IA1.7b: what the AI's summary shows of a farm field: the places held (a player sees a worker on it).
	// Only the sources that have some or are full: a map of 143 000 trees published 143 000 zeros at every step.
	const TArray<FHOLSource>& Sources = Step.Sources->GetSources();
	TMap<int32, uint8> Occupants;
	for (TPair<int32, TArray<uint64>>& Pair : PlaceHolders)
	{
		PruneHolders(Step, Pair.Key, Pair.Value, 0);
		if (Sources.IsValidIndex(Pair.Key) && !Pair.Value.IsEmpty())
		{
			Occupants.Add(Pair.Key, static_cast<uint8>(FMath::Min(Pair.Value.Num(), 255)));
		}
	}
	Step.Sources->SetOccupants(MoveTemp(Occupants));
	// IA2.6b: the sources a gatherer stood idle in front of in the last FullShownSeconds.
	TSet<int32> Full;
	for (const TPair<int32, double>& Pair : LastNoRoom)
	{
		if (Sources.IsValidIndex(Pair.Key) && GameSeconds - Pair.Value <= UE::HeroesOfLiberty::Gather::FullShownSeconds)
		{
			Full.Add(Pair.Key);
		}
	}
	Step.Sources->SetFullSources(MoveTemp(Full));
}

void UHOLGatherProcessor::ClaimPlace(const FStepContext& Step, const int32 SourceIndex, const FMassEntityHandle Self)
{
	const TArray<FHOLSource>& Sources = Step.Sources->GetSources();
	const FHOLSourceTypeRow* Type = Sources.IsValidIndex(SourceIndex) ? Step.Sources->GetType(Sources[SourceIndex].TypeIndex) : nullptr;
	if (Type && Type->Places > 0)
	{
		PlaceHolders.FindOrAdd(SourceIndex).AddUnique(Self.AsNumber());
	}
}

int32 UHOLGatherProcessor::FindMassifSpot(const FStepContext& Step, const FGatherer& Gatherer, const int32 FromSource, FVector& OutSpot,
	int32* OutNearestStanding)
{
	const TArray<FHOLSource>& Sources = Step.Sources->GetSources();
	if (OutNearestStanding)
	{
		*OutNearestStanding = INDEX_NONE;
	}
	if (!Sources.IsValidIndex(FromSource))
	{
		return INDEX_NONE;
	}
	// The edge facing the deposit it will unload at first, from FromSource along it (the user's trial of D309, after AoE
	// IV: the wood's other side only once that edge is full), and each source's spots facing that deposit.
	// Its whole massif full, its nearby groves next (D309 point 6), in the same order.
	const FHOLGatherDeposit* Deposit = FindSourceDeposit(Gatherer.OwnerPlayer, Sources[FromSource]);
	const FHOLSourceMassifs& SourceMassifs = GetMassifs(Step);
	const int32 OwnMassif = SourceMassifs.GetMassif(FromSource);
	const int32 Found = SourceMassifs.Search(FromSource, [this, &Step, &Gatherer, &Sources, &OutSpot, OutNearestStanding, Deposit, &SourceMassifs, OwnMassif](const int32 Index)
	{
		// A used-up source leads on to the ones beyond it: the massif is not cut.
		const FHOLSource& Source = Sources[Index];
		if (!Source.IsStanding())
		{
			return false;
		}
		// Another player's farm field (IA1.2): never gathered, nor stood in front of.
		if (!Source.IsGatherableBy(Gatherer.OwnerPlayer))
		{
			return false;
		}
		// The one to stand in front of is of its own massif: a massif used up still sends its gatherers home, its loads
		// unloaded, not to stand at a full grove.
		if (OutNearestStanding && *OutNearestStanding == INDEX_NONE && SourceMassifs.GetMassif(Index) == OwnMassif)
		{
			*OutNearestStanding = Index;
		}
		if (FullSources.Contains(Index))
		{
			return false;
		}
		if (FindSourceSpot(Step, Index, Gatherer.Location, Gatherer.Constants.Radius, Gatherer.Entity, OutSpot, Deposit))
		{
			return true;
		}
		FullSources.Add(Index);
		return false;
	}, Deposit);
	if (Found != INDEX_NONE && SourceMassifs.GetMassif(Found) != OwnMassif)
	{
		++Counters.NearbyGroves;
		if (UE::HeroesOfLiberty::Gather::LogDeposits != 0)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Gather: slot %d found no room in the massif of source %d, sent to source %d of a nearby grove, %.0f cm away"),
				Gatherer.OwnerPlayer, FromSource, Found, FVector::Dist2D(Sources[FromSource].Location, Sources[Found].Location));
		}
	}
	return Found;
}

const FHOLGatherDeposit* UHOLGatherProcessor::FindSourceDeposit(const uint8 OwnerPlayer, const FHOLSource& Source) const
{
	const int32 DepositIndex = FindDeposit(OwnerPlayer, Source.Resource, Source.Location);
	return DepositIndex == INDEX_NONE ? nullptr : &Deposits[DepositIndex].Footprint;
}

const FHOLSourceMassifs& UHOLGatherProcessor::GetMassifs(const FStepContext& Step)
{
	// Sources are only added, never moved, a used-up one kept in the list: the same count, the same links (the nearby
	// groves linked again when hol.Gather.NearbyMassifRange changes).
	const TArray<FHOLSource>& Sources = Step.Sources->GetSources();
	const double NearbyRange = FMath::Max(0., static_cast<double>(UE::HeroesOfLiberty::Gather::NearbyMassifRange));
	if (Massifs.Num() != Sources.Num() || MassifsNearbyRange != NearbyRange)
	{
		MassifsNearbyRange = NearbyRange;
		TArray<FHOLGatherSource> Sites;
		Sites.Reserve(Sources.Num());
		for (const FHOLSource& Source : Sources)
		{
			FHOLGatherSource& Site = Sites.AddDefaulted_GetRef();
			Site.Site = FHOLGatherSite{ FVector2D(Source.Location), Source.Radius };
			Site.Resource = Source.Resource;
			Site.Remaining = Source.Remaining;
		}
		Massifs.Build(Sites, HOLGather::NoRoomSourceDistance, NearbyRange);
	}
	return Massifs;
}

int32 UHOLGatherProcessor::FindDeposit(const uint8 OwnerPlayer, const EHOLResource Resource, const FVector& From, const AHOLBuilding* Target) const
{
	if (Target)
	{
		// D485: the building its player named, while it is still one of the owner's deposits taking Resource.
		for (int32 Index = 0; Index < Deposits.Num(); ++Index)
		{
			if (Deposits[Index].Building.Get() == Target && Deposits[Index].OwnerPlayer == OwnerPlayer && Deposits[Index].Accepts.Contains(Resource))
			{
				return Index;
			}
		}
	}
	TArray<FHOLGatherDeposit> Candidates;
	TArray<int32> Indices;
	for (int32 Index = 0; Index < Deposits.Num(); ++Index)
	{
		if (Deposits[Index].OwnerPlayer == OwnerPlayer && Deposits[Index].Accepts.Contains(Resource))
		{
			Candidates.Add(Deposits[Index].Footprint);
			Indices.Add(Index);
		}
	}
	const int32 Nearest = HOLGather::FindNearestDeposit(FVector2D(From), Candidates);
	return Nearest == INDEX_NONE ? INDEX_NONE : Indices[Nearest];
}

namespace UE::HeroesOfLiberty::Gather
{
	/** Scripted tries of J5 (D299): units sent to gather the source nearest a ground point, as one order. */
	FAutoConsoleCommand GatherCommand(TEXT("hol.Units.Gather"),
		TEXT("hol.Units.Gather X Y [Slot]: the units (of one slot, or all) gather the standing source nearest the ground point X Y (cm) (server or solo)"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			if (Args.Num() < 2)
			{
				UE_LOG(LogHOLSimulation, Warning, TEXT("hol.Units.Gather X Y [Slot]"));
				return;
			}
			const FVector Point(FCString::Atod(*Args[0]), FCString::Atod(*Args[1]), 0.);
			const int32 Slot = Args.Num() >= 3 ? FCString::Atoi(*Args[2]) : INDEX_NONE;
			for (const FWorldContext& WorldContext : GEngine->GetWorldContexts())
			{
				UWorld* World = WorldContext.World();
				UHOLUnitSubsystem* Units = World && World->IsGameWorld() && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
				UHOLCommandSubsystem* Commands = World ? World->GetSubsystem<UHOLCommandSubsystem>() : nullptr;
				UHOLSourceSubsystem* Sources = World ? World->GetSubsystem<UHOLSourceSubsystem>() : nullptr;
				UMassEntitySubsystem* EntitySubsystem = World ? World->GetSubsystem<UMassEntitySubsystem>() : nullptr;
				if (!Units || !Commands || !Sources || !EntitySubsystem)
				{
					continue;
				}
				const int32 SourceIndex = Sources->FindNearestStanding(Point);
				if (SourceIndex == INDEX_NONE)
				{
					UE_LOG(LogHOLSimulation, Display, TEXT("Gather order: no standing source"));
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
				Commands->IssueGatherOrder(UnitIds, SourceIndex);
			}
		}));

	/** Where every gatherer is in its round trip, per slot (server or solo). */
	FAutoConsoleCommand ReportCommand(TEXT("hol.Gather.Report"),
		TEXT("hol.Gather.Report [Slot]: per slot, the gatherers to their source, gathering, to the deposit, what they carry and what they unloaded (server or solo)"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			const int32 OnlySlot = Args.IsEmpty() ? INDEX_NONE : FCString::Atoi(*Args[0]);
			for (const FWorldContext& WorldContext : GEngine->GetWorldContexts())
			{
				UWorld* World = WorldContext.World();
				const UHOLUnitSubsystem* Units = World && World->IsGameWorld() && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
				const UHOLSourceSubsystem* Sources = World ? World->GetSubsystem<UHOLSourceSubsystem>() : nullptr;
				const UMassEntitySubsystem* EntitySubsystem = World ? World->GetSubsystem<UMassEntitySubsystem>() : nullptr;
				if (!Units || !Sources || !EntitySubsystem)
				{
					continue;
				}
				struct FSlotCounts
				{
					int32 Phases[4] = {};
					int32 IdleCarrying = 0;
					int32 Carried = 0;
					// IA1.5: workers on a building site (not idle although not gathering).
					int32 Building = 0;
				};
				TMap<int32, FSlotCounts> Counts;
				const FMassEntityManager& EntityManager = EntitySubsystem->GetEntityManager();
				TArray<uint32> UnitIds;
				Units->GetAllUnitIds(UnitIds);
				for (const uint32 UnitId : UnitIds)
				{
					const FMassEntityHandle Entity = Units->FindEntity(UnitId);
					const FHOLUnitStateFragment* State = EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(Entity);
					const FHOLGatherFragment* Gather = EntityManager.GetFragmentDataPtr<FHOLGatherFragment>(Entity);
					if (!State || !Gather || (OnlySlot != INDEX_NONE && State->OwnerPlayer != OnlySlot))
					{
						continue;
					}
					FSlotCounts& Slot = Counts.FindOrAdd(State->OwnerPlayer);
					++Slot.Phases[static_cast<int32>(Gather->Phase)];
					Slot.Carried += Gather->Load.Amount;
					Slot.IdleCarrying += !Gather->IsGathering() && Gather->Load.Amount > 0 ? 1 : 0;
					FHOLUnitView View;
					Slot.Building += HOLUnitView::Find(*World, UnitId, View) && View.CarryCapacity > 0 && View.Activity == EHOLUnitActivity::Building ? 1 : 0;
				}
				Counts.KeySort(TLess<int32>());
				for (const TPair<int32, FSlotCounts>& Pair : Counts)
				{
					const FSlotCounts& Slot = Pair.Value;
					UE_LOG(LogHOLSimulation, Display, TEXT("Gather: slot %d to source %d, gathering %d, to deposit %d, not gathering %d (%d with a load), carrying %d, unloaded %s, building %d"),
						Pair.Key, Slot.Phases[static_cast<int32>(EHOLGatherPhase::ToSource)], Slot.Phases[static_cast<int32>(EHOLGatherPhase::Gathering)],
						Slot.Phases[static_cast<int32>(EHOLGatherPhase::ToDeposit)], Slot.Phases[static_cast<int32>(EHOLGatherPhase::None)], Slot.IdleCarrying,
						Slot.Carried, *Sources->GetDeposited(static_cast<uint8>(Pair.Key)).ToString(), Slot.Building);
				}
				// Since the program started, every slot (D309): sent to a nearby grove, stopped idle in front of a full source.
				const UHOLGatherProcessor::FCounters& Counters = UHOLGatherProcessor::GetCounters();
				UE_LOG(LogHOLSimulation, Display, TEXT("Gather: since the start, %lld sent to a nearby grove, %lld stopped idle with no room"),
					Counters.NearbyGroves, Counters.NoSpotStops);
			}
		}));
}
