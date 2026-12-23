// Copyright Epic Games, Inc. All Rights Reserved.

#include "Buildings/HOLBuilding.h"

#include "AI/NavigationSystemBase.h"
#include "Art/HOLArtVisual.h"
#include "Match/HOLFactionRules.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Buildings/HOLConstructionRules.h"
#include "Buildings/HOLRubble.h"
#include "Commands/HOLCommandSubsystem.h"
#include "Components/BoxComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
#include "EngineUtils.h"
#include "GameFramework/PlayerController.h"
#include "HAL/IConsoleManager.h"
#include "HOLCollision.h"
#include "HeroesOfLibertyLog.h"
#include "Match/HOLGameState.h"
#include "Match/HOLPlayerColors.h"
#include "Match/HOLPlayerState.h"
#include "Match/HOLSpecializationSubsystem.h"
#include "Siege/HOLSiegeRules.h"
#include "GameFramework/GameStateBase.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "Buildings/HOLGateNav.h"
#include "NavAreas/NavArea_Null.h"
#include "Net/UnrealNetwork.h"
#include "Presentation/HOLArrowSubsystem.h"
#include "Resources/HOLSourceSubsystem.h"
#include "Simulation/HOLSimulationSettings.h"
#include "UObject/ConstructorHelpers.h"
#if UE_WITH_IRIS
#include "Iris/ReplicationSystem/Filtering/NetObjectFilter.h"
#include "Iris/ReplicationSystem/ReplicationSystem.h"
#include "Net/Iris/ReplicationSystem/EngineReplicationBridge.h"
#include "Net/Iris/ReplicationSystem/ReplicationSystemUtil.h"
#include "Presentation/HOLCombatSoundSubsystem.h"
#endif

namespace
{
	// F7.3 (b): a building remembered, out of sight, is drawn toward this blue-grey by hol.Fog.GhostTint (0: its own colours, the fog
	// darkens it alone; 1: all grey). The default is provisional, the user's to choose (Auto_Journey_Retours.md).
	const FLinearColor MemoryGrey(0.40f, 0.43f, 0.50f);
	/** The material slot of a final model that wears the owner's colour (V3b; the Forum's banners, VI-Q3 = B). */
	const FName OwnerSlotName(TEXT("owner"));

	TAutoConsoleVariable<float> CVarFogGhostTint(TEXT("hol.Fog.GhostTint"), 0.6f,
		TEXT("How far toward grey a building remembered out of sight is painted, 0 (its colours) to 1 (grey). Applies to the next rebuilt building."));

	float GetMemoryTint()
	{
		return FMath::Clamp(CVarFogGhostTint.GetValueOnGameThread(), 0.f, 1.f);
	}
}

namespace UE::HeroesOfLiberty::Buildings
{
	// The engine's basic cube (1 m, centred), painted by the matte material's "Color" parameter (D265: no
	// specular highlight; Tools/Editor/make_matte_materials.py).
	const TCHAR* CubePath = TEXT("/Engine/BasicShapes/Cube.Cube");
	// Its basic cylinder (1 m across, 1 m high, its axis upright): the range's targets (AR-Q2b).
	const TCHAR* CylinderPath = TEXT("/Engine/BasicShapes/Cylinder.Cylinder");
	const TCHAR* ShapeMaterialPath = TEXT("/Game/Rendering/M_MatteColor.M_MatteColor");
	// The owner's colour is unlit: the same colour on every face, with no darker side (D261).
	const TCHAR* OwnerMaterialPath = TEXT("/Game/Rendering/M_FlatColor.M_FlatColor");
	const FName ColorParameter(TEXT("Color"));

	const FLinearColor StoneColor(0.42f, 0.40f, 0.37f);
	const FLinearColor DarkStoneColor(0.30f, 0.29f, 0.27f);
	/** A foundation's slab (packed earth) and its corner stakes (wood). */
	const FLinearColor FoundationSlabColor(0.40f, 0.33f, 0.24f);
	const FLinearColor StakeColor(0.20f, 0.13f, 0.07f);
	/** A field (IA1.2 F8): its tilled soil, its rows of crops (green, then ripe wheat, by turns). */
	const FLinearColor FieldSoilColor(0.30f, 0.20f, 0.11f);
	const FLinearColor FieldCropColor(0.30f, 0.48f, 0.14f);
	const FLinearColor FieldWheatColor(0.72f, 0.60f, 0.26f);
	/** The range's yard (light sand, lighter than a foundation's slab) and its targets (light straw), AR-Q2b. */
	const FLinearColor RangeGroundColor(0.55f, 0.49f, 0.38f);
	const FLinearColor StrawColor(0.86f, 0.76f, 0.50f);
}

AHOLBuilding::AHOLBuilding()
{
	// The tick applies the look outside the simulation step (D325): on only while the look is to be redone, then off.
	PrimaryActorTick.bCanEverTick = true;
	PrimaryActorTick.bStartWithTickEnabled = false;
	RootComponent = CreateDefaultSubobject<USceneComponent>(TEXT("Root"));
	// The building's pieces: squashed to a site's progress, it rises from the ground (J6a.4).
	RiseRoot = CreateDefaultSubobject<USceneComponent>(TEXT("Rise"));
	RiseRoot->SetupAttachment(RootComponent);

	// The footprint is a forbidden area of the navmesh (D286). A dynamic obstacle is a modifier, the only change a
	// DynamicModifiersOnly navmesh takes at run time; the navmesh widens it by the agent's radius, FitNavObstacle by the
	// bodies' clearance (D310).
	NavObstacle = CreateDefaultSubobject<UBoxComponent>(TEXT("NavObstacle"));
	NavObstacle->SetupAttachment(RootComponent);
	NavObstacle->SetCollisionEnabled(ECollisionEnabled::NoCollision);
	// Counted by the navmesh only once sized and only while the building blocks it (FitNavObstacle; D312: a foundation
	// blocks nothing).
	NavObstacle->SetCanEverAffectNavigation(false);
	NavObstacle->bDynamicObstacle = true;
	NavObstacle->SetAreaClassOverride(UNavArea_Null::StaticClass());

	// Made by the server, seen by everyone: no movement to send, and nothing changes after the setup (until M5).
	bReplicates = true;
	SetReplicatingMovement(false);
	bAlwaysRelevant = true;	// until the fog of war (M7)
	SetNetUpdateFrequency(1.f);

	// Hard references, so that the shapes are cooked with the game.
	static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(UE::HeroesOfLiberty::Buildings::CubePath);
	static ConstructorHelpers::FObjectFinder<UStaticMesh> Cylinder(UE::HeroesOfLiberty::Buildings::CylinderPath);
	static ConstructorHelpers::FObjectFinder<UMaterialInterface> ShapeMaterial(UE::HeroesOfLiberty::Buildings::ShapeMaterialPath);
	static ConstructorHelpers::FObjectFinder<UMaterialInterface> OwnerMaterial(UE::HeroesOfLiberty::Buildings::OwnerMaterialPath);
	CubeMesh = Cube.Object;
	CylinderMesh = Cylinder.Object;
	PieceMaterial = ShapeMaterial.Object;
	OwnerPieceMaterial = OwnerMaterial.Object;
}

void AHOLBuilding::GetLifetimeReplicatedProps(TArray<FLifetimeProperty>& OutLifetimeProps) const
{
	Super::GetLifetimeReplicatedProps(OutLifetimeProps);

	DOREPLIFETIME(AHOLBuilding, TypeName);
	DOREPLIFETIME(AHOLBuilding, OwnerPlayer);
	DOREPLIFETIME(AHOLBuilding, ColorIndex);
	DOREPLIFETIME(AHOLBuilding, ConstructionState);
	DOREPLIFETIME(AHOLBuilding, ConstructionWork);
	DOREPLIFETIME(AHOLBuilding, DamageTaken);
	DOREPLIFETIME(AHOLBuilding, ArrowShotCount);
	DOREPLIFETIME(AHOLBuilding, ArrowShotTo);
	DOREPLIFETIME(AHOLBuilding, ArrowShotFlightMs);
	DOREPLIFETIME(AHOLBuilding, bPrimaryForum);
	DOREPLIFETIME_CONDITION(AHOLBuilding, ProductionQueue, COND_OwnerOnly);
	DOREPLIFETIME_CONDITION(AHOLBuilding, RallyPoint, COND_OwnerOnly);
	DOREPLIFETIME_CONDITION(AHOLBuilding, bHasRallyPoint, COND_OwnerOnly);
	DOREPLIFETIME_CONDITION(AHOLBuilding, RallySource, COND_OwnerOnly);
	DOREPLIFETIME_CONDITION(AHOLBuilding, RallyWaypoints, COND_OwnerOnly);
	DOREPLIFETIME_CONDITION(AHOLBuilding, BuildersAtWork, COND_OwnerOnly);
	DOREPLIFETIME_CONDITION(AHOLBuilding, GarrisonOccupants, COND_OwnerOnly);
	DOREPLIFETIME_CONDITION(AHOLBuilding, RampartOccupants, COND_OwnerOnly);
}

const FHOLBuildingTypeRow* AHOLBuilding::GetType() const
{
	return TypeName.IsNone() ? nullptr : UHOLBuildingSettings::FindType(TypeName);
}

bool AHOLBuilding::IsFinished() const
{
	return HOLConstruction::IsServing(ConstructionState);
}

bool AHOLBuilding::IsCamp() const
{
	const FHOLBuildingTypeRow* Type = GetType();
	return Type && HOLConstruction::SendsBuildersToGather(TypeName, Type->Accepts);
}

bool AHOLBuilding::BlocksNavigation() const
{
	// A type walked over (the farm, IA1.2-Q3) never does, finished or not: no navmesh obstacle, no keep-out of the bodies,
	// no body in the way of the paths (every one of them reads this).
	const FHOLBuildingTypeRow* Type = GetType();
	return HOLConstruction::BlocksNavigation(ConstructionState, Type && Type->Walkable);
}

bool AHOLBuilding::HasWorkStarted() const
{
	return HOLConstruction::HasWorkStarted(ConstructionState, ConstructionWork);
}

int64 AHOLBuilding::GetTotalWork() const
{
	const FHOLBuildingTypeRow* Type = GetType();
	return Type ? HOLConstruction::GetTotalWork(HOLConstruction::GetBuildSteps(Type->BuildTime, GetDefault<UHOLSimulationSettings>()->GetStepSeconds())) : 0;
}

float AHOLBuilding::GetProgress() const
{
	return IsFinished() ? 1.f : HOLConstruction::GetProgress(ConstructionWork, GetTotalWork());
}

bool AHOLBuilding::IsSeenHere() const
{
	if (!IsFoundation())
	{
		return true;
	}
	// A client receives only its own foundations (ApplyRelevancy); elsewhere, only the owner's own machine draws one.
	if (GetNetMode() == NM_Client)
	{
		return true;
	}
	const APlayerController* Controller = Cast<APlayerController>(GetOwner());
	return Controller && Controller->IsLocalController();
}

void AHOLBuilding::SetFogDraw(const EHOLBuildingDraw Draw, const EHOLBuildingSight InRememberedState)
{
	if (FogDraw == Draw && (Draw != EHOLBuildingDraw::Memory || RememberedState == InRememberedState))
	{
		return;
	}
	FogDraw = Draw;
	RememberedState = InRememberedState;
	MarkAppearanceDirty();
}

void AHOLBuilding::ApplyRelevancy()
{
	if (!HasAuthority())
	{
		return;
	}
	// A bare foundation reaches its owner alone (J6a.4); from its first work, everyone (until the fog of war, M7).
	const bool bOwnerOnly = IsFoundation();
	if (bAlwaysRelevant == !bOwnerOnly && bOnlyRelevantToOwner == bOwnerOnly)
	{
		return;
	}
	bAlwaysRelevant = !bOwnerOnly;
	bOnlyRelevantToOwner = bOwnerOnly;
#if UE_WITH_IRIS
	// Iris reads the flags once, when the actor starts replicating (the owner filter of a foundation spawned so): its
	// filter is cleared here. The class is always relevant, so no spatial filter comes in its place.
	if (!bOwnerOnly)
	{
		UReplicationSystem* ReplicationSystem = UE::Net::FReplicationSystemUtil::GetReplicationSystem(this);
		const UEngineReplicationBridge* Bridge = UE::Net::FReplicationSystemUtil::GetActorReplicationBridge(this);
		const UE::Net::FNetRefHandle Handle = Bridge ? Bridge->GetReplicatedRefHandle(this) : UE::Net::FNetRefHandle::GetInvalid();
		if (ReplicationSystem && Handle.IsValid())
		{
			ReplicationSystem->SetFilter(Handle, UE::Net::InvalidNetObjectFilterHandle);
		}
	}
#endif
	ForceNetUpdate();
}

void AHOLBuilding::SetConstructionState(const EHOLConstructionState InState)
{
	if (ConstructionState == InState)
	{
		return;
	}
	ConstructionState = InState;
	ApplyRelevancy();
	ForceNetUpdate();
	// The navmesh's forbidden area counts for the simulation, at once; the look waits for the frame (D325).
	RefreshNavObstacle();
	// IA1.2 F6a: finished (HOLBuildProcessor, the one place a site ends), a farm's field is born at its centre.
	UpdateLinkedSource();
	MarkAppearanceDirty();
	OnConstructionChanged.Broadcast();
}

void AHOLBuilding::SetConstructionWork(const int64 InWork)
{
	if (ConstructionWork == InWork)
	{
		return;
	}
	ConstructionWork = InWork;
	ForceNetUpdate();
	// The site rises at the frame, outside the simulation step (D325).
	MarkAppearanceDirty();
	OnConstructionChanged.Broadcast();
}

void AHOLBuilding::OnRep_Construction()
{
	// The state rebuilds the look, the work raises the site (RefreshVisuals does both, at the frame, D325).
	RefreshNavObstacle();
	MarkAppearanceDirty();
	OnConstructionChanged.Broadcast();
}

void AHOLBuilding::AddGarrisonOccupant(const int32 UnitId)
{
	if (!GarrisonOccupants.Contains(UnitId))
	{
		GarrisonOccupants.Add(UnitId);
		GarrisonOccupants.Sort();
		ForceNetUpdate();
	}
}

void AHOLBuilding::RemoveGarrisonOccupant(const int32 UnitId)
{
	if (GarrisonOccupants.Remove(UnitId) > 0)
	{
		ForceNetUpdate();
	}
}

void AHOLBuilding::GetGarrisonOccupants(TArray<int32>& OutUnitIds) const
{
	OutUnitIds = GarrisonOccupants;
}

void AHOLBuilding::AddRampartOccupant(const int32 UnitId)
{
	if (!RampartOccupants.Contains(UnitId))
	{
		RampartOccupants.Add(UnitId);
		RampartOccupants.Sort();
		ForceNetUpdate();
	}
}

void AHOLBuilding::RemoveRampartOccupant(const int32 UnitId)
{
	if (RampartOccupants.Remove(UnitId) > 0)
	{
		ForceNetUpdate();
	}
}

void AHOLBuilding::GetRampartOccupants(TArray<int32>& OutUnitIds) const
{
	OutUnitIds = RampartOccupants;
}

void AHOLBuilding::SetBuildersAtWork(const int32 InBuilders)
{
	const uint8 Builders = static_cast<uint8>(FMath::Clamp(InBuilders, 0, 255));
	if (BuildersAtWork == Builders)
	{
		return;
	}
	BuildersAtWork = Builders;
	ForceNetUpdate();
	OnConstructionChanged.Broadcast();
}

void AHOLBuilding::OnRep_BuildersAtWork()
{
	OnConstructionChanged.Broadcast();
}

int32 AHOLBuilding::GetMaxHealth() const
{
	const FHOLBuildingTypeRow* Type = GetType();
	if (!Type)
	{
		return 0;
	}
	// D715 (Masonry, Fortifications): a wall, gate or tower (HOLSiege::GetHealthStat = WallTowerHealth) has its owner's percent more health; the
	// damage taken stays in points, so a finished technology raises what is left by the same amount.
	static const FName WallTowerHealthStat(TEXT("WallTowerHealth"));
	const UWorld* World = GetWorld();
	if (OwnerPlayer < FHOLMatchConfig::MaxSlots && World && World->GetGameState() && HOLSiege::GetHealthStat(GetTypeName()) == WallTowerHealthStat)
	{
		for (const APlayerState* PlayerState : World->GetGameState()->PlayerArray)
		{
			const AHOLPlayerState* HOLPlayerState = Cast<AHOLPlayerState>(PlayerState);
			if (HOLPlayerState && HOLPlayerState->GetPlayerIndex() == static_cast<int32>(OwnerPlayer))
			{
				return UHOLSpecializationSubsystem::BastionMaxHealthOf(World, OwnerPlayer, GetTypeName(),
					HOLSiege::GetBuildingMaxHealth(Type->MaxHealth, HOLPlayerState->GetTechnologyBonusPercent(WallTowerHealthStat)));
			}
		}
	}
	// Aube Bastion (GLORFINDEL-2205): the script rule raises a wall or tower of a seat that applied it; any other building keeps its base.
	return UHOLSpecializationSubsystem::BastionMaxHealthOf(World, OwnerPlayer < FHOLMatchConfig::MaxSlots ? static_cast<int32>(OwnerPlayer) : -1, GetTypeName(), Type->MaxHealth);
}

int32 AHOLBuilding::GetHealth() const
{
	// Finished: the whole of it; a site: its work's share (D312); both less the damage taken.
	const bool bFinished = IsFinished();
	return HOLConstruction::GetHealthWithDamage(GetMaxHealth(), bFinished ? 1 : ConstructionWork, bFinished ? 1 : GetTotalWork(), DamageTaken);
}

int32 AHOLBuilding::TakeDamagePoints(const int32 Points)
{
	const int32 Health = GetHealth();
	const int32 Taken = FMath::Clamp(Points, 0, Health);
	if (Taken > 0)
	{
		DamageTaken = static_cast<uint16>(FMath::Min(static_cast<int32>(DamageTaken) + Taken, static_cast<int32>(MAX_uint16)));
		LastHitTime = GetWorld() ? GetWorld()->GetTimeSeconds() : 0.0;
		if (FirstHitTime < 0.0)
		{
			FirstHitTime = LastHitTime;
		}
		ForceNetUpdate();
		OnConstructionChanged.Broadcast();
	}
	return Health - Taken;
}

void AHOLBuilding::RestoreHealth()
{
	if (DamageTaken > 0)
	{
		DamageTaken = 0;
		ForceNetUpdate();
		OnConstructionChanged.Broadcast();
	}
}

bool AHOLBuilding::NeedsRepair() const
{
	return DamageTaken > 0 && IsFinished() && !IsForumDown();
}

int32 AHOLBuilding::RepairPoints(const int32 Points)
{
	if (Points <= 0 || !NeedsRepair())
	{
		return 0;
	}
	const int32 Restored = FMath::Min(Points, static_cast<int32>(DamageTaken));
	DamageTaken = static_cast<uint16>(DamageTaken - Restored);
	ForceNetUpdate();
	OnConstructionChanged.Broadcast();
	return Restored;
}

bool AHOLBuilding::IsForumDown() const
{
	const UWorld* World = GetWorld();
	const AHOLGameState* GameState = bPrimaryForum && World ? World->GetGameState<AHOLGameState>() : nullptr;
	return GameState && GameState->IsForumDown(OwnerPlayer);
}

FHOLForumBlock AHOLBuilding::GetForumBlock(const bool bOwn) const
{
	const UWorld* World = GetWorld();
	const AHOLGameState* GameState = bPrimaryForum && World ? World->GetGameState<AHOLGameState>() : nullptr;
	return HOLForumRules::GetSelectionBlock(GameState ? &GameState->GetForumState(OwnerPlayer) : nullptr,
		GameState ? GameState->GetForumTuning(OwnerPlayer) : FHOLForumTuning::FromSettings(), bOwn,
		BuildersAtWork);
}

bool AHOLBuilding::TakesDeliveries() const
{
	return IsFinished() && !IsForumDown();
}

bool AHOLBuilding::NeedsBuilders() const
{
	return !IsFinished() || IsForumDown();
}

void AHOLBuilding::OnRep_DamageTaken(const uint16 OldDamageTaken)
{
	if (DamageTaken > OldDamageTaken)
	{
		LastHitTime = GetWorld() ? GetWorld()->GetTimeSeconds() : 0.0;
		if (FirstHitTime < 0.0)
		{
			FirstHitTime = LastHitTime;
		}
	}
	OnConstructionChanged.Broadcast();
}

// F8 T7b (D884): the server counts the arrows a tower released and keeps the last target and flight; replication brings them to every client, where OnRep draws them.
void AHOLBuilding::RecordArrowShot(const FVector& To, int32 FlightMs, int32 ArrowCount)
{
	if (ArrowCount <= 0)
	{
		return;
	}
	ArrowShotCount = static_cast<uint16>(ArrowShotCount + ArrowCount);
	ArrowShotTo = To;
	ArrowShotFlightMs = static_cast<uint16>(FMath::Clamp(FlightMs, 0, 65535));
	ForceNetUpdate();
}

void AHOLBuilding::ShowArrowShot(uint16 OldCount)
{
	// A burst is drawn in full up to a handful of arrows (a count that jumped further was missed, a late join is not a volley).
	constexpr int32 MaxArrowsShown = 8;
	const FHOLBuildingTypeRow* Row = GetType();
	UWorld* World = GetWorld();
	UHOLArrowSubsystem* ArrowDisplay = World ? World->GetSubsystem<UHOLArrowSubsystem>() : nullptr;
	if (!Row || !ArrowDisplay)
	{
		return;
	}
	const int32 Released = FMath::Clamp(static_cast<int32>(static_cast<uint16>(ArrowShotCount - OldCount)), 1, MaxArrowsShown);
	FHOLArrowLaunch Launch;
	Launch.From = FVector(GetFootprintBounds().GetCenter(), Row->Height);
	Launch.To = ArrowShotTo;
	Launch.FlightMs = ArrowShotFlightMs;
	HOLArrowLaunches::SetBuildingShooter(Launch, GetTypeName(), GetOwnerPlayer());
	for (int32 Shot = 0; Shot < Released; ++Shot)
	{
		ArrowDisplay->Launch(Launch);
	}
	// AR6-d: the volley's sound on a client, once per replicated release (the server's processor rings its own).
	UHOLCombatSoundSubsystem::RaiseForSlot(World, GetTypeName(), GetOwnerPlayer(), UHOLCombatSoundSubsystem::AttackSlot, Launch.From);
}

void AHOLBuilding::OnRep_ArrowShot(uint16 OldCount)
{
	// The first replication of a building brings its count before it has begun play: not a shot, nothing is drawn.
	if (HasActorBegunPlay())
	{
		ShowArrowShot(OldCount);
	}
}

void AHOLBuilding::ReleaseFootprint()
{
	if (!NavObstacle || !NavObstacle->CanEverAffectNavigation())
	{
		return;
	}
	const FBox Area = NavObstacle->Bounds.GetBox();
	NavObstacle->SetCanEverAffectNavigation(false);
	if (UHOLCommandSubsystem* Commands = GetWorld() ? GetWorld()->GetSubsystem<UHOLCommandSubsystem>() : nullptr)
	{
		Commands->NotifyNavigationChanged(Area);
	}
}

FBox2D AHOLBuilding::GetFootprintBounds() const
{
	const FHOLBuildingTypeRow* Type = GetType();
	// D898 G6: a wall piece is 1/hol.Wall.SubDivision of the row's footprint (same rule as UHOLConstructionSubsystem::SnapFootprint), so the placement check and the occupied cells see the 1 m piece, not a 4 m box.
	const FVector2D Footprint = Type ? GetPieceBox(*Type) : FVector2D::ZeroVector;
	return HOLConstruction::GetFootprintBounds(FVector2D(GetActorLocation()), Footprint, static_cast<float>(GetActorRotation().Yaw));
}

FVector2D AHOLBuilding::GetVisualPieceSize(const FHOLBuildingTypeRow& Type) const
{
	// ELROND-1125mf: the visible shapes (foundation, ghost, rubble, provisional) of a wall piece cover its 1/SubDivision footprint, as its placement bounds do (GetFootprintBounds); they drew the 4 m row footprint, so the pieces of a fine line overlapped in a lattice.
	// D938 lot C++: a fine wall piece is drawn as its box (1.41 m long when turned: no slot between the pieces of a diagonal line).
	if (HOLConstruction::IsWallPieceType(GetTypeName()) && HOLConstruction::GetWallSubDivision() > 1)
	{
		return GetPieceBox(Type);
	}
	// D1044 (CELEBORN-1746): GetPieceBox, so a gate turned like a wall that is not straight is drawn over its 4 turned pieces (the same box for every other building).
	return UHOLBuildingSettings::GetVisualSize(GetPieceBox(Type));
}

FVector2D AHOLBuilding::GetPieceBox(const FHOLBuildingTypeRow& Type) const
{
	return HOLConstruction::GetTurnedPieceFootprint(GetTypeName(), Type.Footprint, HOLConstruction::GetWallSubDivision(), static_cast<float>(GetActorRotation().Yaw));
}

FVector2D AHOLBuilding::GetBodySizeOf(const FHOLBuildingTypeRow& Type) const
{
	// D938 lot C++: the body of a FINISHED fine wall piece is its piece (it read the 4 m row footprint, inset: ~1.7 m for a 1 m piece), so collision and navmesh see the piece the player sees.
	if (HOLConstruction::IsWallPieceType(GetTypeName()) && HOLConstruction::GetWallSubDivision() > 1)
	{
		return GetPieceBox(Type);
	}
	// D1044 (CELEBORN-1746): a gate turned like a wall that is not straight: the body of its 4 turned pieces (GetPieceBox), no slot at its ends; the same box for every other building.
	return UHOLBuildingSettings::GetBodySize(GetPieceBox(Type));
}

FVector2D AHOLBuilding::GetBodySize() const
{
	const FHOLBuildingTypeRow* Type = GetType();
	return Type ? GetBodySizeOf(*Type) : FVector2D::ZeroVector;
}

bool AHOLBuilding::FindNearestBodyPoint(const UWorld& World, const FVector2D& From, const double MaxDistance, const int32 OwnerToSkip, FVector2D& OutPoint)
{
	double Best = FMath::Square(MaxDistance);
	bool bFound = false;
	for (FHOLBuildingIterator It(&World); It; ++It)
	{
		const AHOLBuilding* Building = *It;
		if (!IsValid(Building) || Building->IsFoundation() || !Building->IsSeenHere() || static_cast<int32>(Building->GetOwnerPlayer()) == OwnerToSkip)
		{
			continue;
		}
		const FBox2D Box = Building->GetBodyBounds();
		FVector2D Point(FMath::Clamp(From.X, Box.Min.X, Box.Max.X), FMath::Clamp(From.Y, Box.Min.Y, Box.Max.Y));
		if (HOLConstruction::IsTurnedOffGrid(static_cast<float>(Building->GetActorRotation().Yaw)))
		{
			// D938: the nearest point of the turned box itself, not of its bounds.
			const HOLConstruction::FOrientedFootprint Body = Building->GetOrientedBody();
			const FVector2D Offset = From - Body.Centre;
			const double LocalX = FMath::Clamp(Offset.X * Body.Cos + Offset.Y * Body.Sin, -Body.HalfExtent.X, Body.HalfExtent.X);
			const double LocalY = FMath::Clamp(-Offset.X * Body.Sin + Offset.Y * Body.Cos, -Body.HalfExtent.Y, Body.HalfExtent.Y);
			Point = Body.Centre + FVector2D(LocalX * Body.Cos - LocalY * Body.Sin, LocalX * Body.Sin + LocalY * Body.Cos);
		}
		const double Distance = FVector2D::DistSquared(Point, From);
		if (Distance <= Best)
		{
			Best = Distance;
			OutPoint = Point;
			bFound = true;
		}
	}
	return bFound;
}

FBox2D AHOLBuilding::GetBodyBounds() const
{
	return HOLConstruction::GetFootprintBounds(FVector2D(GetActorLocation()), GetBodySize(), static_cast<float>(GetActorRotation().Yaw));
}

HOLConstruction::FOrientedFootprint AHOLBuilding::GetOrientedFootprint() const
{
	const FHOLBuildingTypeRow* Type = GetType();
	const FVector2D Footprint = Type ? GetPieceBox(*Type) : FVector2D::ZeroVector;
	return HOLConstruction::GetOrientedFootprint(FVector2D(GetActorLocation()), Footprint, static_cast<float>(GetActorRotation().Yaw));
}

HOLConstruction::FOrientedFootprint AHOLBuilding::GetOrientedBody() const
{
	return HOLConstruction::GetOrientedFootprint(FVector2D(GetActorLocation()), GetBodySize(), static_cast<float>(GetActorRotation().Yaw));
}

FBox2D AHOLBuilding::GetVisibleBodyBounds() const
{
	const double VisualGap = FMath::Max(0., static_cast<double>(UHOLBuildingSettings::GetBodyInset() - UHOLBuildingSettings::GetVisualInset()));
	return GetBodyBounds().ExpandBy(VisualGap);
}

void AHOLBuilding::NotifyProductionChanged()
{
	// The queue changes a few times a minute: sent at the next update rather than within the second of NetUpdateFrequency.
	ForceNetUpdate();
	OnProductionChanged.Broadcast();
}

void AHOLBuilding::OnRep_ProductionQueue()
{
	OnProductionChanged.Broadcast();
}

void AHOLBuilding::SetRallyPoint(const FVector& Point, const int32 SourceIndex, AHOLBuilding* Site)
{
	RallyPoint = Point;
	RallySource = SourceIndex;
	RallySite = Site;
	bHasRallyPoint = true;
	RallyWaypoints.Reset();
	RallyWaypointSites.Reset();
	ForceNetUpdate();
	OnRallyChanged.Broadcast();
}

bool AHOLBuilding::AddRallyStep(const FVector& Point, const int32 SourceIndex, AHOLBuilding* Site)
{
	if (!bHasRallyPoint)
	{
		SetRallyPoint(Point, SourceIndex, Site);
		return true;
	}
	if (GetNumRallySteps() >= MaxRallySteps)
	{
		return false;
	}
	// The last step so far becomes a waypoint; the new one is the rally point, where the flag stands.
	FHOLRallyWaypoint& Waypoint = RallyWaypoints.AddDefaulted_GetRef();
	Waypoint.Point = RallyPoint;
	Waypoint.Source = RallySource;
	RallyWaypointSites.Add(RallySite);
	RallyPoint = Point;
	RallySource = SourceIndex;
	RallySite = Site;
	ForceNetUpdate();
	OnRallyChanged.Broadcast();
	return true;
}

FVector AHOLBuilding::GetRallyFirstPoint() const
{
	return !bHasRallyPoint ? GetActorLocation() : RallyWaypoints.IsEmpty() ? FVector(RallyPoint) : FVector(RallyWaypoints[0].Point);
}

void AHOLBuilding::ClearRallyPoint()
{
	bHasRallyPoint = false;
	RallySource = INDEX_NONE;
	RallySite.Reset();
	RallyWaypoints.Reset();
	RallyWaypointSites.Reset();
	ForceNetUpdate();
	OnRallyChanged.Broadcast();
}

void AHOLBuilding::OnRep_Rally()
{
	OnRallyChanged.Broadcast();
}

bool AHOLBuilding::IsOnBody(const FVector& Point) const
{
	if (!GetType())
	{
		return false;
	}
	const FVector2D Half = GetBodySize() * 0.5;
	const FVector Local = GetActorTransform().InverseTransformPosition(Point);
	return FMath::Abs(Local.X) <= Half.X && FMath::Abs(Local.Y) <= Half.Y;
}

void AHOLBuilding::Setup(const FName InTypeName, const uint8 InOwnerPlayer, const uint8 InColorIndex, const EHOLConstructionState InState)
{
	TypeName = InTypeName;
	OwnerPlayer = InOwnerPlayer;
	ColorIndex = InColorIndex;
	ConstructionState = InState;
	// Before the spawn is finished: a foundation starts replicating to its owner alone (J6a.4).
	ApplyRelevancy();
	// A deferred spawn builds its look in BeginPlay; an actor already spawned fits its forbidden area now, its look at the
	// frame (D325).
	if (IsActorInitialized())
	{
		RefreshNavObstacle();
		// IA1.2 F6a: set up finished after its spawn, a farm has its field (a deferred spawn: PostInitializeComponents).
		UpdateLinkedSource();
		MarkAppearanceDirty();
	}
}

void AHOLBuilding::PostInitializeComponents()
{
	Super::PostInitializeComponents();
	// IA1.2 F6a: the end of a deferred spawn set up finished (the main centres, hol.Cheat.SpawnBuilding of the scenarios, the
	// stress test): its linked source now, the actor at its place. Nothing for a building not set up yet (SpawnActor, Setup).
	UpdateLinkedSource();
}

TArray<AHOLBuilding::FRegistered> AHOLBuilding::Registry;
FThreadSafeCounter AHOLBuilding::RegistryWalkers;

void AHOLBuilding::PostRegisterAllComponents()
{
	Super::PostRegisterAllComponents();
	const UWorld* World = GetWorld();
	if (!World || IsTemplate())
	{
		return;
	}
	// Components are registered again at times (a reregister): in the registry once.
	for (const FRegistered& Known : Registry)
	{
		if (Known.Building.Get() == this)
		{
			return;
		}
	}
	// The ones left behind by a world destroyed before they were (no EndPlay without a BeginPlay), when no walk is under way.
	if (RegistryWalkers.GetValue() == 0)
	{
		Registry.RemoveAll([](const FRegistered& Known) { return !Known.Building.IsValid(); });
	}
	Registry.Add({ this, World });
}

void AHOLBuilding::UnregisterBuilding()
{
	for (int32 Index = 0; Index < Registry.Num(); ++Index)
	{
		if (Registry[Index].Building.Get() == this)
		{
			// A walk under way keeps its places: the slot is emptied, taken out later.
			if (RegistryWalkers.GetValue() > 0)
			{
				Registry[Index] = FRegistered();
			}
			else
			{
				Registry.RemoveAt(Index);
			}
			return;
		}
	}
}

void AHOLBuilding::Destroyed()
{
	UnregisterBuilding();
	Super::Destroyed();
}

void AHOLBuilding::EndPlay(const EEndPlayReason::Type EndPlayReason)
{
	// IA1.2 F6a: destroyed by any other way than DestroyBuilding (which releases it first), its source leaves the map too.
	if (EndPlayReason == EEndPlayReason::Destroyed)
	{
		ReleaseLinkedSource();
	}
	UnregisterBuilding();
	Super::EndPlay(EndPlayReason);
}

FHOLBuildingIterator::FHOLBuildingIterator(const UWorld* InWorld)
	: World(InWorld)
{
	AHOLBuilding::RegistryWalkers.Increment();
	Advance();
}

FHOLBuildingIterator::~FHOLBuildingIterator()
{
	AHOLBuilding::RegistryWalkers.Decrement();
}

void FHOLBuildingIterator::Advance()
{
	// As TActorIterator: a building about to be collected is not walked.
	Current = nullptr;
	while (++Index < AHOLBuilding::Registry.Num())
	{
		const AHOLBuilding::FRegistered& Known = AHOLBuilding::Registry[Index];
		AHOLBuilding* Building = Known.Building.Get();
		if (Building && Known.World == World && IsValid(Building))
		{
			Current = Building;
			return;
		}
	}
}

void AHOLBuilding::UpdateLinkedSource()
{
	// The server's alone (a client sees the field by the registry's chunks), once the registry takes sources.
	UWorld* World = GetWorld();
	UHOLSourceSubsystem* Sources = World && HasAuthority() ? World->GetSubsystem<UHOLSourceSubsystem>() : nullptr;
	if (!Sources || !Sources->HasAuthority())
	{
		return;
	}
	const FHOLBuildingTypeRow* Type = GetType();
	const bool bWanted = Type && !Type->Source.IsNone() && IsFinished();
	if (bWanted && LinkedSource == INDEX_NONE)
	{
		// At its centre, on the ground (its actor's place), its owner's (IA1.2: the farm of another is never gathered).
		const FVector Centre = GetActorLocation();
		LinkedSource = Sources->AddSource(Type->Source, Centre, INDEX_NONE, OwnerPlayer);
		UE_LOG(LogHOLMatch, Log, TEXT("Building %s of slot %d finished: its %s is source %d at (%.0f, %.0f)"), *TypeName.ToString(), OwnerPlayer,
			*Type->Source.ToString(), LinkedSource, Centre.X, Centre.Y);
	}
	else if (!bWanted && LinkedSource != INDEX_NONE)
	{
		ReleaseLinkedSource();
	}
}

int32 AHOLBuilding::FindLinkedSourceHere() const
{
	// IA1.2 F7: finished, of a type with a field: the linked source at its centre, where UpdateLinkedSource put it.
	const FHOLBuildingTypeRow* Type = GetType();
	const UWorld* World = GetWorld();
	const UHOLSourceSubsystem* Sources = World && Type && !Type->Source.IsNone() && IsFinished() ? World->GetSubsystem<UHOLSourceSubsystem>() : nullptr;
	return Sources ? Sources->FindLinkedSourceAt(GetActorLocation()) : INDEX_NONE;
}

void AHOLBuilding::ReleaseLinkedSource()
{
	if (LinkedSource == INDEX_NONE)
	{
		return;
	}
	// Forgotten first: whatever happens, it is taken off the map once.
	const int32 SourceIndex = LinkedSource;
	LinkedSource = INDEX_NONE;
	UWorld* World = GetWorld();
	UHOLSourceSubsystem* Sources = World && HasAuthority() ? World->GetSubsystem<UHOLSourceSubsystem>() : nullptr;
	const bool bRemoved = Sources && Sources->RemoveSource(SourceIndex);
	UE_LOG(LogHOLMatch, Log, TEXT("Building %s of slot %d gone: its source %d %s"), *TypeName.ToString(), OwnerPlayer, SourceIndex,
		bRemoved ? TEXT("left the map") : TEXT("was already gone"));
}

void AHOLBuilding::BeginPlay()
{
	Super::BeginPlay();
	// At once: a building that appears is seen at the frame it appears.
	RefreshAppearance();
	// IA1.2 F6a: spawned finished before the source registry started (it refuses sources before the match): its field now.
	UpdateLinkedSource();
	// For the scripted checks (J6a.4): what a client receives, and when (a foundation reaches its owner alone).
	if (GetNetMode() == NM_Client && !TypeName.IsNone())
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Building arrived: %s of slot %d, %s"), *TypeName.ToString(), OwnerPlayer,
			IsFoundation() ? TEXT("foundation") : IsFinished() ? TEXT("finished") : TEXT("under construction"));
	}
}

void AHOLBuilding::OnRep_Setup()
{
	RefreshNavObstacle();
	MarkAppearanceDirty();
}

void AHOLBuilding::Tick(const float DeltaSeconds)
{
	Super::Tick(DeltaSeconds);
	ApplyPendingAppearance();
}

void AHOLBuilding::MarkAppearanceDirty()
{
	// Nobody looks at a dedicated server: no piece is made there (D325; selection is the client's, D262).
	if (GetNetMode() == NM_DedicatedServer)
	{
		return;
	}
	bAppearanceDirty = true;
	SetActorTickEnabled(true);
}

void AHOLBuilding::ApplyPendingAppearance()
{
	if (bAppearanceDirty)
	{
		RefreshVisuals();
	}
	SetActorTickEnabled(false);
}

EHOLForumLook AHOLBuilding::GetShownLook() const
{
	return BuiltLook == ELook::Rubble ? EHOLForumLook::Rubble : BuiltLook == ELook::Site ? EHOLForumLook::Site : EHOLForumLook::Standing;
}

void AHOLBuilding::NotifyForumChanged()
{
	if (bPrimaryForum)
	{
		MarkAppearanceDirty();
	}
}

void AHOLBuilding::OnRep_PrimaryForum()
{
	MarkAppearanceDirty();
}

FHOLForumLookChoice AHOLBuilding::GetForumLook() const
{
	const UWorld* World = GetWorld();
	const AHOLGameState* GameState = bPrimaryForum && World ? World->GetGameState<AHOLGameState>() : nullptr;
	return GameState && GameState->IsForumDown(OwnerPlayer)
		? HOLForumRules::GetLook(GameState->GetForumState(OwnerPlayer), GameState->GetForumTuning(OwnerPlayer)) : FHOLForumLookChoice();
}

float AHOLBuilding::GetTargetRise() const
{
	FHOLForumLookChoice Forum = GetForumLook();
	if (FogDraw == EHOLBuildingDraw::Memory)
	{
		// F7.3 (b): as remembered, nothing rising: whole, or a site just begun (its progress was not learned).
		if (RememberedState != EHOLBuildingSight::Rubble)
		{
			return RememberedState == EHOLBuildingSight::Site ? MinRiseRatio : 1.f;
		}
		Forum.Look = EHOLForumLook::Rubble;
	}
	if (Forum.Look == EHOLForumLook::Rubble)
	{
		// Its heap's height (the health bar over it).
		const FHOLBuildingTypeRow* Type = GetType();
		const float Height = Type ? static_cast<float>(Type->Height) : 0.f;
		return Height > 0.f ? FMath::Clamp((AHOLRubble::HeapHeight + AHOLRubble::PieceMaxHeight) / Height, MinRiseRatio, 1.f) : MinRiseRatio;
	}
	// A forum rising again rises as any site, at the rebuilding's progress (V2.3a), not its own work.
	if (Forum.Look == EHOLForumLook::Site)
	{
		return FMath::Max(MinRiseRatio, Forum.Progress);
	}
	return IsFinished() ? 1.f : FMath::Max(MinRiseRatio, GetProgress());
}

void AHOLBuilding::BuildRubbleShape(const FHOLBuildingTypeRow& Type)
{
	TArray<AHOLRubble::FLookPiece> Heap;
	AHOLRubble::GetLookPieces(GetVisualPieceSize(Type), ColorIndex, Heap);
	for (const AHOLRubble::FLookPiece& Piece : Heap)
	{
		if (UStaticMeshComponent* Component = AddPiece(CubeMesh, Piece.Size, 0.f, Piece.Color, /*bOwnerColor*/ false))
		{
			Component->SetRelativeLocationAndRotation(Component->GetRelativeLocation() + FVector(Piece.Offset, 0.0), FRotator(0.f, Piece.Yaw, 0.f));
		}
	}
}

float AHOLBuilding::GetShownRise() const
{
	return RiseRoot ? static_cast<float>(RiseRoot->GetRelativeScale3D().Z) : 1.f;
}

void AHOLBuilding::RefreshAppearance()
{
	RefreshNavObstacle();
	RefreshVisuals();
}

void AHOLBuilding::RefreshNavObstacle()
{
	if (const FHOLBuildingTypeRow* Type = GetType())
	{
		FitNavObstacle(*Type);
	}
}

void AHOLBuilding::RefreshVisuals()
{
	bAppearanceDirty = false;
	if (TypeName.IsNone() || GetNetMode() == NM_DedicatedServer)
	{
		return;
	}
	// A bare foundation is a ghost its owner alone sees (J6a.4); a site, the foundation's slab under the building rising
	// with its work; then the building.
	// A main forum down (V2.3a, V2-Q1): rubble through the ruin, then any site's look while it rises again.
	// F7.3 (b): another camp's, out of sight, as its viewer's camp last saw it (RememberedState), or nothing if never seen.
	const FHOLForumLookChoice Forum = GetForumLook();
	const bool bMemory = FogDraw == EHOLBuildingDraw::Memory;
	const ELook Look = FogDraw == EHOLBuildingDraw::Hidden ? ELook::Hidden
		: bMemory ? (RememberedState == EHOLBuildingSight::Rubble ? ELook::Rubble : RememberedState == EHOLBuildingSight::Site ? ELook::Site : ELook::Finished)
		: Forum.Look == EHOLForumLook::Rubble ? ELook::Rubble : Forum.Look == EHOLForumLook::Site ? ELook::Site
		: IsFinished() ? ELook::Finished : !IsFoundation() ? ELook::Site : IsSeenHere() ? ELook::Ghost : ELook::Hidden;
	const FHOLBuildingTypeRow* Type = UHOLBuildingSettings::FindType(TypeName);
	if (BuiltTypeName != TypeName || BuiltLook != Look || bBuiltFromMemory != bMemory)
	{
		for (UStaticMeshComponent* Piece : Pieces)
		{
			Piece->DestroyComponent();
		}
		Pieces.Reset();
		OwnerMaterials.Reset();
		OwnerTones.Reset();
		OwnerWhitens.Reset();
		BuiltTypeName = TypeName;
		BuiltLook = Look;
		bBuiltFromMemory = bMemory;

		if (!Type)
		{
			return;
		}
		if (Look == ELook::Rubble)
		{
			BuildRubbleShape(*Type);
		}
		else if (Look == ELook::Ghost)
		{
			BuildGhostShape(*Type);
		}
		else if (Look == ELook::Site || Look == ELook::Finished)
		{
			if (Look == ELook::Site)
			{
				BuildFoundationShape(*Type);
			}
			PieceParent = RiseRoot;
			// D924 (AR0-a2): the art asset's mesh first (owner's faction, then common), the CSV row's last.
			const bool bNoMesh = GetVisualMesh(*Type).IsNull();
			if (bNoMesh && Type->Walkable)
			{
				// Walked over (IA1.2 F8, the farm): a flat field.
				BuildFieldShape(*Type);
			}
			else if (bNoMesh)
			{
				BuildProvisionalShape(*Type);
			}
			else
			{
				BuildFinalMesh(*Type);
			}
			PieceParent = nullptr;
		}
		if (bMemory)
		{
			// A memory is looked at, not touched: no piece answers a click (the real building's health would show through it).
			for (UStaticMeshComponent* Piece : Pieces)
			{
				Piece->SetCollisionEnabled(ECollisionEnabled::NoCollision);
			}
		}
	}
	UpdateRise();
	ApplyColors();
}

void AHOLBuilding::UpdateRise()
{
	// Squashed from the ground up: the building grows out of its slab (J6a.4); whole once finished.
	const float Rise = GetTargetRise();
	if (!RiseRoot)
	{
		return;
	}
	// Grown by a visible step only, or whole, or lower than shown (a site begun again, its pieces built whole).
	const float Shown = static_cast<float>(RiseRoot->GetRelativeScale3D().Z);
	if (!FMath::IsNearlyEqual(Shown, Rise) && (Rise >= 1.f || Rise < Shown || Rise - Shown >= RiseStepRatio))
	{
		RiseRoot->SetRelativeScale3D(FVector(1.0, 1.0, Rise));
	}
}

void AHOLBuilding::ApplyColors()
{
	const FLinearColor OwnerColor(HOLPlayerColors::GetLinearColor(ColorIndex));
	for (int32 Index = 0; Index < OwnerMaterials.Num(); ++Index)
	{
		FLinearColor Shown = FMath::Lerp(OwnerColor * OwnerTones[Index], FLinearColor::White, OwnerWhitens[Index]);
		if (FogDraw == EHOLBuildingDraw::Memory)
		{
			Shown = FMath::Lerp(Shown, MemoryGrey, GetMemoryTint());
		}
		Shown.A = 1.f;
		OwnerMaterials[Index]->SetVectorParameterValue(UE::HeroesOfLiberty::Buildings::ColorParameter, Shown);
	}
}

void AHOLBuilding::BuildProvisionalShape(const FHOLBuildingTypeRow& Type)
{
	using namespace UE::HeroesOfLiberty::Buildings;

	if (Type.Shape == EHOLBuildingShape::Range)
	{
		BuildRangeShape(Type);
		return;
	}

	// D261: a block and a central tower; the top of the block (a darker tone) and the tower's flat roof, a little wider
	// than the tower, wear the owner's colour, as they are what the RTS camera sees from above; unlit, so that the colour
	// is the same everywhere (a lit cone showed a dark side, an unlit one read as a flat disc). Its visible size, a little
	// inset in its tiles and wider than its body (D324 refined).
	const FVector2D Footprint = GetVisualPieceSize(Type);
	const float Height = Type.Height;
	const float BaseHeight = Height * BaseHeightRatio;
	const float CapThickness = Height * CapThicknessRatio;
	const float TowerHeight = Height - CapThickness;

	AddPiece(CubeMesh, FVector(Footprint, BaseHeight), 0.f, StoneColor, false);
	AddPiece(CubeMesh, FVector(Footprint, CapThickness), BaseHeight, FLinearColor::White, true, BaseTopTone);
	AddPiece(CubeMesh, FVector(Footprint * TowerSizeRatio, TowerHeight), 0.f, DarkStoneColor, false);
	AddPiece(CubeMesh, FVector(Footprint * RoofSizeRatio, CapThickness), TowerHeight, FLinearColor::White, true);
}

void AHOLBuilding::BuildFieldShape(const FHOLBuildingTypeRow& Type)
{
	using namespace UE::HeroesOfLiberty::Buildings;

	// IA1.2 F8: flat, walked over (under FieldMaxHeight): tilled soil over its visible size, a border at the owner's colour
	// (unlit, what the RTS camera sees, as the other shapes), rows of crops across it. Every piece answers a click (D262).
	const FVector2D Footprint = UHOLBuildingSettings::GetVisualSize(Type.Footprint);
	const FVector2D Half = Footprint * 0.5;
	const auto Move = [](UStaticMeshComponent* Piece, const FVector2D& Offset)
	{
		if (Piece)
		{
			Piece->AddRelativeLocation(FVector(Offset, 0.0));
		}
	};
	AddPiece(CubeMesh, FVector(Footprint, FieldSoilHeight), 0.f, FieldSoilColor, false);
	const double Border = FMath::Min(static_cast<double>(FieldBorderWidth), Footprint.GetMin() * 0.25);
	const FVector AlongX(Footprint.X, Border, FieldBorderHeight);
	const FVector AlongY(Border, Footprint.Y - 2.0 * Border, FieldBorderHeight);
	Move(AddPiece(CubeMesh, AlongX, 0.f, FLinearColor::White, true), FVector2D(0.0, Half.Y - Border * 0.5));
	Move(AddPiece(CubeMesh, AlongX, 0.f, FLinearColor::White, true), FVector2D(0.0, -Half.Y + Border * 0.5));
	Move(AddPiece(CubeMesh, AlongY, 0.f, FLinearColor::White, true), FVector2D(Half.X - Border * 0.5, 0.0));
	Move(AddPiece(CubeMesh, AlongY, 0.f, FLinearColor::White, true), FVector2D(-Half.X + Border * 0.5, 0.0));
	// The rows along X inside the border, each half its lane wide (the soil seen between them as furrows); the middle one
	// over the centre (a click there finds the farm, not only its soil).
	const FVector2D Inner = Footprint - FVector2D(4.0 * Border);
	const double Lane = Inner.Y / FieldRowCount;
	for (int32 Row = 0; Row < FieldRowCount; ++Row)
	{
		const FLinearColor& Color = Row % 2 == 0 ? FieldCropColor : FieldWheatColor;
		Move(AddPiece(CubeMesh, FVector(Inner.X, Lane * 0.5, FieldRowHeight), 0.f, Color, false),
			FVector2D(0.0, -Inner.Y * 0.5 + Lane * (Row + 0.5)));
	}
}

void AHOLBuilding::BuildRangeShape(const FHOLBuildingTypeRow& Type)
{
	using namespace UE::HeroesOfLiberty::Buildings;

	// AR-Q2b: a low shelter along the -X side, the side nearest the RTS camera (it looks along +X): it hides little of the
	// yard, and the targets at the far side lean back toward it, so their marks at the owner's colour (unlit, D261) face the
	// camera. The yard's ground under everything is what a click there hits (D262). Its visible size (D324 refined).
	const FVector2D Footprint = UHOLBuildingSettings::GetVisualSize(Type.Footprint);
	const FVector2D Half = Footprint * 0.5;
	const float BaseHeight = Type.Height * BaseHeightRatio;
	const float CapThickness = Type.Height * CapThicknessRatio;
	const double ShelterDepth = Footprint.X * RangeShelterDepthRatio;
	const auto Move = [](UStaticMeshComponent* Piece, const FVector2D& Offset)
	{
		if (Piece)
		{
			Piece->AddRelativeLocation(FVector(Offset, 0.0));
		}
	};
	// A piece of Size centred on Centre, turned by Rotation about its middle.
	const auto AddTurned = [this](UStaticMesh* Mesh, const FVector& Size, const FVector& Centre, const FRotator& Rotation,
		const FLinearColor& Color, const bool bOwnerColor)
	{
		UStaticMeshComponent* Piece = AddPiece(Mesh, Size, 0.f, Color, bOwnerColor);
		if (Piece)
		{
			const FBoxSphereBounds Bounds = Mesh->GetBounds();
			const FVector Origin = Bounds.Origin * (Size / (2.0 * Bounds.BoxExtent));
			Piece->SetRelativeRotation(Rotation);
			Piece->SetRelativeLocation(Centre - Rotation.RotateVector(Origin));
		}
	};

	AddPiece(CubeMesh, FVector(Footprint, RangeGroundHeight), 0.f, RangeGroundColor, false);
	const FVector2D ShelterOffset(-Half.X + ShelterDepth * 0.5, 0.0);
	Move(AddPiece(CubeMesh, FVector(ShelterDepth, Footprint.Y, BaseHeight), 0.f, StoneColor, false), ShelterOffset);
	Move(AddPiece(CubeMesh, FVector(ShelterDepth, Footprint.Y, CapThickness), BaseHeight, FLinearColor::White, true, BaseTopTone),
		ShelterOffset);

	// Three straw discs across the yard near its far side, leaning back, a mark at the owner's colour on their face, a post
	// behind each holding it.
	if (!CylinderMesh)
	{
		return;
	}
	const double Diameter = Footprint.Y * RangeTargetSizeRatio;
	const double MarkDiameter = Diameter * RangeMarkSizeRatio;
	const FRotator Tilt(RangeTargetTilt, 0.f, 0.f);
	const FVector Face = Tilt.RotateVector(FVector::UpVector);
	const double TiltRadians = FMath::DegreesToRadians(static_cast<double>(RangeTargetTilt));
	const double PostBehind = Diameter * 0.2;
	for (const int32 Column : { -1, 0, 1 })
	{
		const FVector Centre(Half.X - Footprint.X * RangeTargetBackRatio, Column * Footprint.Y * RangeTargetSpacingRatio,
			Diameter * RangeTargetMiddleRatio);
		AddTurned(CylinderMesh, FVector(Diameter, Diameter, RangeTargetThickness), Centre, Tilt, StrawColor, false);
		AddTurned(CylinderMesh, FVector(MarkDiameter, MarkDiameter, RangeMarkThickness),
			Centre + Face * ((RangeTargetThickness + RangeMarkThickness) * 0.5), Tilt, FLinearColor::White, true);
		// Up to the disc's back face, PostBehind behind its middle.
		const FVector Back = Centre - Face * (RangeTargetThickness * 0.5);
		const double PostTop = Back.Z + (Centre.X + PostBehind - Back.X) * FMath::Tan(TiltRadians);
		Move(AddPiece(CubeMesh, FVector(RangePostWidth, RangePostWidth, PostTop), 0.f, StakeColor, false),
			FVector2D(Centre.X + PostBehind, Centre.Y));
	}
}

void AHOLBuilding::FitNavObstacle(const FHOLBuildingTypeRow& Type)
{
	// The building's body (D324), inset in its tiles, widened by the bodies' clearance (D310): the navmesh widens a forbidden
	// area by the agent's radius (measured at J6a.1: its edge 63 to 77 cm from the sides, 82 to 95 cm from the corners), so a
	// walker's body brushed the wall.
	const FVector2D Body = GetBodySizeOf(Type);
	const FVector Extent(Body * 0.5 + FVector2D(UHOLBuildingSettings::GetBodyClearance()), Type.Height * 0.5);
	const bool bBlocks = BlocksNavigation();
	const bool bWasBlocking = NavObstacle->CanEverAffectNavigation();
	// CELEBORN-1213 (D892): a FINISHED gate is the area of its owner's seat (walkable to the seats its rule lets through, each query
	// filter excludes the others); any other building (a gate site included) stays UNavArea_Null, closed to all.
	const TSubclassOf<UNavAreaBase> Area = HOLGateNav::GetObstacleArea(*this);
	const bool bSameArea = NavObstacle->GetDesiredAreaClass() == Area;
	if (bBlocks == bWasBlocking && bSameArea && NavObstacle->GetUnscaledBoxExtent().Equals(Extent, 0.01))
	{
		return;
	}
	NavObstacle->SetAreaClassOverride(Area);
	NavObstacle->SetBoxExtent(Extent);
	NavObstacle->SetRelativeLocation(FVector(0., 0., Type.Height * 0.5));
	// Counted by the navmesh from now on with its size, or no more; a bare foundation never is (D312). Registered with
	// the default size when the actor spawned: the navigation takes the new size.
	NavObstacle->SetCanEverAffectNavigation(bBlocks);
	if (bBlocks)
	{
		FNavigationSystem::UpdateComponentData(*NavObstacle);
	}
	// The paths kept for the gathering's walks across its footprint are forgotten (D305), when the navmesh changed there;
	// a footprint that starts blocking it also gives a new path to the walkers whose way it cuts, once its tiles are
	// rebuilt (J6b.2, D314).
	UHOLCommandSubsystem* Commands = (bBlocks || bWasBlocking) && GetWorld() ? GetWorld()->GetSubsystem<UHOLCommandSubsystem>() : nullptr;
	if (Commands && bBlocks && !bWasBlocking)
	{
		FHOLBlockedFootprint Blocked;
		Blocked.TypeName = TypeName;
		Blocked.Centre = FVector2D(GetActorLocation());
		Blocked.Size = Body;
		Blocked.Yaw = static_cast<float>(GetActorRotation().Yaw);
		Blocked.Area = NavObstacle->Bounds.GetBox();
		Commands->NotifyFootprintBlocked(Blocked);
	}
	else if (Commands)
	{
		Commands->NotifyNavigationChanged(NavObstacle->Bounds.GetBox());
	}
}

void AHOLBuilding::BuildFoundationShape(const FHOLBuildingTypeRow& Type)
{
	using namespace UE::HeroesOfLiberty::Buildings;

	// Flat and clearly unfinished (J6a.3): packed earth over the footprint, its edges at the owner's colour (unlit, the
	// colour seen from the RTS camera), a wooden stake at each corner. Units walk over it until its first work (D312). Under
	// the building's visible shape (D324 refined). A wall piece is 1/SubDivision of its row (ELROND-1125mf).
	const FVector2D Footprint = GetVisualPieceSize(Type);
	AddPiece(CubeMesh, FVector(Footprint, FoundationSlabHeight), 0.f, FoundationSlabColor, false);
	const double Border = FMath::Min(static_cast<double>(FoundationBorderWidth), Footprint.GetMin() * 0.25);
	const FVector AlongX(Footprint.X, Border, FoundationBorderHeight);
	const FVector AlongY(Border, Footprint.Y - 2.0 * Border, FoundationBorderHeight);
	const FVector2D Half = Footprint * 0.5;
	const auto Move = [](UStaticMeshComponent* Piece, const FVector2D& Offset)
	{
		if (Piece)
		{
			Piece->AddRelativeLocation(FVector(Offset, 0.0));
		}
	};
	Move(AddPiece(CubeMesh, AlongX, 0.f, FLinearColor::White, true), FVector2D(0.0, Half.Y - Border * 0.5));
	Move(AddPiece(CubeMesh, AlongX, 0.f, FLinearColor::White, true), FVector2D(0.0, -Half.Y + Border * 0.5));
	Move(AddPiece(CubeMesh, AlongY, 0.f, FLinearColor::White, true), FVector2D(Half.X - Border * 0.5, 0.0));
	Move(AddPiece(CubeMesh, AlongY, 0.f, FLinearColor::White, true), FVector2D(-Half.X + Border * 0.5, 0.0));
	// A walked-over building's stakes as low as its field (IA1.2 F8).
	const FVector Stake(FoundationStakeSize, FoundationStakeSize, Type.Walkable ? FieldStakeHeight : FoundationStakeHeight);
	const FVector2D Corner = Half - FVector2D(FoundationStakeSize * 0.5);
	for (const FVector2D Sign : { FVector2D(1.0, 1.0), FVector2D(1.0, -1.0), FVector2D(-1.0, 1.0), FVector2D(-1.0, -1.0) })
	{
		Move(AddPiece(CubeMesh, Stake, 0.f, StakeColor, false), Corner * Sign);
	}
}

void AHOLBuilding::BuildGhostShape(const FHOLBuildingTypeRow& Type)
{
	// Planned, not started (J6a.4, the user's choice): drawn as the placement ghost is, a frame on the ground and the edges
	// of the volume, light at the owner's colour; no slab before the first work. The building's visible shape (D324 refined).
	const FVector2D Footprint = GetVisualPieceSize(Type);
	const FVector2D Half = Footprint * 0.5;
	const float Height = Type.Height;
	const auto Move = [](UStaticMeshComponent* Piece, const FVector& Offset)
	{
		if (Piece)
		{
			Piece->AddRelativeLocation(Offset);
		}
	};
	const auto AddEdge = [this](const FVector& Size, const float BottomZ)
	{
		UStaticMeshComponent* Piece = AddPiece(CubeMesh, Size, BottomZ, FLinearColor::White, true);
		if (Piece)
		{
			OwnerWhitens.Last() = GhostWhiten;
		}
		return Piece;
	};
	const double Frame = FMath::Min(static_cast<double>(GhostFrameWidth), Footprint.GetMin() * 0.25);
	for (const double Sign : { 1.0, -1.0 })
	{
		// The frame on the ground, then the edges of the top, along each axis.
		Move(AddEdge(FVector(Footprint.X, Frame, GhostFrameHeight), 0.f), FVector(0.0, Sign * (Half.Y - Frame * 0.5), 0.0));
		Move(AddEdge(FVector(Frame, Footprint.Y - 2.0 * Frame, GhostFrameHeight), 0.f), FVector(Sign * (Half.X - Frame * 0.5), 0.0, 0.0));
		Move(AddEdge(FVector(Footprint.X, GhostEdgeWidth, GhostEdgeWidth), Height - GhostEdgeWidth), FVector(0.0, Sign * (Half.Y - GhostEdgeWidth * 0.5), 0.0));
		Move(AddEdge(FVector(GhostEdgeWidth, Footprint.Y, GhostEdgeWidth), Height - GhostEdgeWidth), FVector(Sign * (Half.X - GhostEdgeWidth * 0.5), 0.0, 0.0));
	}
	const FVector2D Corner = Half - FVector2D(GhostEdgeWidth * 0.5);
	for (const FVector2D Sign : { FVector2D(1.0, 1.0), FVector2D(1.0, -1.0), FVector2D(-1.0, 1.0), FVector2D(-1.0, -1.0) })
	{
		Move(AddEdge(FVector(GhostEdgeWidth, GhostEdgeWidth, Height), 0.f), FVector(Corner * Sign, 0.0));
	}
	// The whole volume answers a click (D262), unseen: the ghost is selected (and cancelled) as a foundation is.
	if (UStaticMeshComponent* Box = AddPiece(CubeMesh, FVector(Footprint, Height), 0.f, FLinearColor::White, false))
	{
		Box->SetVisibility(false);
	}
}

TSoftObjectPtr<UStaticMesh> AHOLBuilding::GetVisualMesh(const FHOLBuildingTypeRow& Type) const
{
	return TSoftObjectPtr<UStaticMesh>(HOLArtVisual::ResolveMesh(GetWorld(), TypeName,
		HOLFactionRules::GetSlotFactionKey(GetWorld(), OwnerPlayer), FSoftObjectPath()));
}

void AHOLBuilding::BuildFinalMesh(const FHOLBuildingTypeRow& Type)
{
	const TSoftObjectPtr<UStaticMesh> VisualMesh = GetVisualMesh(Type);
	UStaticMesh* Mesh = VisualMesh.LoadSynchronous();
	if (!Mesh)
	{
		UE_LOG(LogHOLMatch, Error, TEXT("Building type %s: mesh %s not found"), *TypeName.ToString(), *VisualMesh.ToString());
		return;
	}
	UStaticMeshComponent* Piece = NewObject<UStaticMeshComponent>(this);
	Piece->SetStaticMesh(Mesh);
	Piece->SetCollisionResponseToChannel(HOLCollision::Selection, ECR_Block);	// D262
	Piece->SetCanEverAffectNavigation(false);	// the footprint is NavObstacle (D286)
	// Traced (the selection), never simulated, and nobody listens to its overlaps: no overlap test when it is made or
	// rises (a site's rise moved its pieces' bodies at each visible step, J6b.3).
	Piece->SetCollisionEnabled(ECollisionEnabled::QueryOnly);
	Piece->SetGenerateOverlapEvents(false);

	// V3b: the slot named "owner" wears the player's colour (unlit, as the block's roof, D261; written by ApplyColors). A model
	// remembered out of sight (F7.3 b) has no texture to grey: its other slots become the matte stone of the provisional shape,
	// drawn toward the memory's grey.
	const bool bMemory = FogDraw == EHOLBuildingDraw::Memory;
	const TArray<FStaticMaterial>& Slots = Mesh->GetStaticMaterials();
	for (int32 Index = 0; Index < Slots.Num(); ++Index)
	{
		const bool bOwner = Slots[Index].MaterialSlotName == OwnerSlotName;
		UMaterialInterface* BaseMaterial = bOwner ? OwnerPieceMaterial.Get() : PieceMaterial.Get();
		if ((!bOwner && !bMemory) || !BaseMaterial)
		{
			continue;
		}
		UMaterialInstanceDynamic* Material = UMaterialInstanceDynamic::Create(BaseMaterial, Piece);
		if (bOwner)
		{
			OwnerMaterials.Add(Material);
			OwnerTones.Add(1.f);
			OwnerWhitens.Add(0.f);
		}
		else
		{
			Material->SetVectorParameterValue(UE::HeroesOfLiberty::Buildings::ColorParameter,
				FMath::Lerp(UE::HeroesOfLiberty::Buildings::StoneColor, MemoryGrey, GetMemoryTint()));
		}
		Piece->SetMaterial(Index, Material);
	}

	Piece->SetupAttachment(PieceParent ? PieceParent : RootComponent.Get());
	Piece->RegisterComponent();
	Pieces.Add(Piece);
}

UStaticMeshComponent* AHOLBuilding::AddPiece(UStaticMesh* Mesh, const FVector& Size, const float BottomZ, const FLinearColor& Color,
	const bool bOwnerColor, const float OwnerTone)
{
	UMaterialInterface* BaseMaterial = bOwnerColor ? OwnerPieceMaterial : PieceMaterial;
	if (!Mesh || !BaseMaterial)
	{
		return nullptr;
	}
	// Scaled to Size and laid with its bounding box's bottom at BottomZ, centred on the actor.
	const FBoxSphereBounds Bounds = Mesh->GetBounds();
	const FVector Scale = Size / (2.0 * Bounds.BoxExtent);
	const FVector Origin = Bounds.Origin * Scale;
	const double MeshBottom = (Bounds.Origin.Z - Bounds.BoxExtent.Z) * Scale.Z;

	UStaticMeshComponent* Piece = NewObject<UStaticMeshComponent>(this);
	Piece->SetStaticMesh(Mesh);
	Piece->SetRelativeScale3D(Scale);
	Piece->SetRelativeLocation(FVector(-Origin.X, -Origin.Y, BottomZ - MeshBottom));
	Piece->SetCastShadow(false);	// D258
	Piece->SetCanEverAffectNavigation(false);	// the footprint is NavObstacle (D286)
	Piece->SetCollisionResponseToChannel(HOLCollision::Selection, ECR_Block);	// D262
	// As BuildFinalMesh: traced only, no overlap test (J6b.3).
	Piece->SetCollisionEnabled(ECollisionEnabled::QueryOnly);
	Piece->SetGenerateOverlapEvents(false);
	UMaterialInstanceDynamic* Material = UMaterialInstanceDynamic::Create(BaseMaterial, Piece);
	// F7.3 (b): a building remembered, not seen, is greyed (the owner's colours in ApplyColors).
	const FLinearColor Painted = FogDraw == EHOLBuildingDraw::Memory && !bOwnerColor ? FMath::Lerp(Color, MemoryGrey, GetMemoryTint()) : Color;
	Material->SetVectorParameterValue(UE::HeroesOfLiberty::Buildings::ColorParameter, Painted);
	Piece->SetMaterial(0, Material);
	Piece->SetupAttachment(PieceParent ? PieceParent : RootComponent.Get());
	Piece->RegisterComponent();

	Pieces.Add(Piece);
	if (bOwnerColor)
	{
		OwnerMaterials.Add(Material);
		OwnerTones.Add(OwnerTone);
		OwnerWhitens.Add(0.f);
	}
	return Piece;
}
