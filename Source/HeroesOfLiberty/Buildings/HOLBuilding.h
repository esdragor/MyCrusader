// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Buildings/HOLConstructionRules.h"
#include "Buildings/HOLProductionRules.h"
#include "GameFramework/Actor.h"
#include "HAL/ThreadSafeCounter.h"
#include "Map/HOLVisionRules.h"
#include "HOLBuilding.generated.h"

enum class EHOLForumLook : uint8;
struct FHOLForumLookChoice;
struct FHOLForumBlock;

class UBoxComponent;
class UMaterialInstanceDynamic;
class UMaterialInterface;
class UStaticMesh;
class UStaticMeshComponent;

/**
 * A step of a rally point before its last one (EtapeDefini N.1, AoE4: Shift + right click adds one): its ground point and
 * the source there (INDEX_NONE: the ground). Replicated to the owner with the rally point; its site is the server's alone.
 */
USTRUCT()
struct FHOLRallyWaypoint
{
	GENERATED_BODY()

	UPROPERTY()
	FVector_NetQuantize Point = FVector::ZeroVector;

	UPROPERTY()
	int32 Source = INDEX_NONE;

	bool operator==(const FHOLRallyWaypoint& Other) const { return Point == Other.Point && Source == Other.Source; }
};

/**
 * A building (D260): a classic replicated actor (§ 16.4, buildings are few), made by the server. It carries its type
 * (a row of the building type table), its owner (the player's slot, a byte like the units' OwnerPlayer, D233) and its
 * owner's colour; every machine builds its look from the type, so only these three values travel. GAS comes with
 * the first ability or damage (M5). Selection is the local player's own (D262): its pieces block the selection trace
 * channel; nothing on the building shows it (no ring, no hover: the user's test of J2). Its footprint is a forbidden
 * area of the navmesh (D286): a dynamic obstacle, applied on the server when the building appears. It occupies whole tiles
 * (D311) but the building itself, its body, stands inset in them (D324): its shape, the forbidden area and every rule of the
 * units around it (D310) take the body, the placement rules the tiles.
 * Construction (J6a.3, J6a.4, D311, D312): a building placed by a player is born a foundation, which blocks nothing and
 * gives nothing: only a ghost (a frame on the ground and the edges of its volume, at its owner's colour) that its owner
 * alone sees and receives (the user's choice of 2026-10-16, as in AoE IV: the other players do not learn the plans). At
 * the first work it becomes a site seen by everyone, its footprint blocks the navmesh (D312), and it rises from the
 * ground with its work, over the foundation's slab; its state and work replicated to everyone. It serves (population,
 * deposit, production) once finished. The main centres are born finished.
 */
UCLASS()
class HEROESOFLIBERTY_API AHOLBuilding : public AActor
{
	GENERATED_BODY()

public:
	AHOLBuilding();

	virtual void GetLifetimeReplicatedProps(TArray<FLifetimeProperty>& OutLifetimeProps) const override;

	/**
	 * Server only, between a deferred spawn and its FinishSpawning (or right after a spawn). InState: Finished for the
	 * main centres and the buildings placed by code, Foundation for a player's placement (D311).
	 */
	void Setup(FName InTypeName, uint8 InOwnerPlayer, uint8 InColorIndex, EHOLConstructionState InState = EHOLConstructionState::Finished);

	FName GetTypeName() const { return TypeName; }
	uint8 GetOwnerPlayer() const { return OwnerPlayer; }

	/** D924 (AR0-a2): the mesh drawn for the type: the owner's faction art asset, then the common one, none = the provisional shape (AR0-d2 point 3: no CSV Mesh). */
	TSoftObjectPtr<UStaticMesh> GetVisualMesh(const struct FHOLBuildingTypeRow& Type) const;
	uint8 GetColorIndex() const { return ColorIndex; }

	/** The row of its type, or null (logged) if missing. */
	const FHOLBuildingTypeRow* GetType() const;

	/** Where it stands in its construction (J6, replicated to everyone). */
	EHOLConstructionState GetConstructionState() const { return ConstructionState; }
	/** Finished: it serves its owner (population, deposit, production; D312). */
	bool IsFinished() const;
	/**
	 * A camp (HOLConstruction::SendsBuildersToGather: a deposit other than a main centre): finished, its builders with nothing
	 * left in their queue gather the nearest source it accepts, and a rally point on it sends the units born to it (D312, J6b.1).
	 */
	bool IsCamp() const;
	/** A bare foundation: placed and paid, no work yet (D311). */
	bool IsFoundation() const { return ConstructionState == EHOLConstructionState::Foundation; }
	/** Its footprint is a forbidden area of the navmesh (D312: not as a bare foundation; never for a Walkable type, IA1.2). */
	bool BlocksNavigation() const;
	/** Work done on it (HOLConstruction::WorkPerBuilder per builder and step, J6a.4); 0 for a foundation. */
	int64 GetConstructionWork() const { return ConstructionWork; }
	/**
	 * CELEBORN-1726 (server only): the price its placement made the owner PAY (a wall piece pays its share of the line, D915). A cancel and a destroyed site refund from it,
	 * not from the whole price of the type. Unset (a building that paid the table price, or spawned by a test): HasPaidCost false, the type's price applies.
	 */
	void SetPaidCost(const FHOLResources& Paid) { PaidCost = Paid; bPaidCostKnown = true; }
	bool HasPaidCost() const { return bPaidCostKnown; }
	const FHOLResources& GetPaidCost() const { return PaidCost; }
	/** Some work has been done (D345: a cancel refunds the share not built). */
	bool HasWorkStarted() const;
	/** Work it needs from nothing to finished (its type's BuildTime for one builder, J6a.2); 0 without a type. */
	int64 GetTotalWork() const;
	/** Share of its construction done, 0 to 1; 1 once finished (it rises from the ground with it, D312). */
	float GetProgress() const;
	/**
	 * This machine shows it: always, but a bare foundation only on its owner's machine (a client receives only its own,
	 * J6a.4); on another (a solo match's computer players, a listen server), it is not drawn and cannot be clicked.
	 */
	bool IsSeenHere() const;
	/**
	 * F7.3 (b), the fog: how this machine draws it (UHOLVisionSubsystem::RefreshBuildingMemory). Live: as it is. Memory: as its
	 * viewer's camp last saw it (RememberedState), tinted, no piece clickable, nothing rising. Hidden: never seen, no piece.
	 */
	void SetFogDraw(EHOLBuildingDraw Draw, EHOLBuildingSight RememberedState);
	EHOLBuildingDraw GetFogDraw() const { return FogDraw; }
	/**
	 * F7.3 (b), a client: this actor was made here to draw a building its camp remembers (UHOLVisionSubsystem::SyncGhostActors), not
	 * sent by the server: it is no observer, nobody's memory, nobody's leak.
	 */
	void MarkFogGhostActor() { bFogGhostActor = true; }
	bool IsFogGhostActor() const { return bFogGhostActor; }
	EHOLBuildingSight GetRememberedState() const { return RememberedState; }
	/**
	 * Server only (J6a.4): its state, its work. The look and the navmesh follow on every machine (the footprint blocks
	 * from UnderConstruction on).
	 */
	void SetConstructionState(EHOLConstructionState InState);
	void SetConstructionWork(int64 InWork);
	/**
	 * Its builders at work this step (J6a.5, D313: the site's block shows them), replicated to its owner alone; 0 once
	 * finished or when nobody works on it. Server only to set.
	 */
	int32 GetBuildersAtWork() const { return BuildersAtWork; }
	void SetBuildersAtWork(int32 InBuilders);
	/** Server: UnitId goes in / out of the garrison list read by clients (UHOLUnitSubsystem::SetGarrison). Kept sorted, no duplicate. */
	void AddGarrisonOccupant(int32 UnitId);
	void RemoveGarrisonOccupant(int32 UnitId);
	/** The units garrisoned here, for the owner's client as for the server (replicated to the owner only): their ids, in order. Empty for a building that is not the viewer's. */
	UFUNCTION(BlueprintCallable, Category = "Garrison")
	void GetGarrisonOccupants(TArray<int32>& OutUnitIds) const;
	/** Server: UnitId goes on / off the wall walk of this wall segment (UHOLUnitSubsystem::SetOnRampart). Kept sorted, no duplicate. */
	void AddRampartOccupant(int32 UnitId);
	void RemoveRampartOccupant(int32 UnitId);
	/** The units standing on this segment's wall walk (replicated to the owner only), their ids in order. */
	UFUNCTION(BlueprintCallable, Category = "Rampart")
	void GetRampartOccupants(TArray<int32>& OutUnitIds) const;

	/** The construction state, work or damage taken changed: on the server when set, on every machine when it arrives. For the HUD. */
	DECLARE_MULTICAST_DELEGATE(FOnConstructionChanged);
	FOnConstructionChanged OnConstructionChanged;

	/**
	 * Health (D312, D345.2a): the type's MaxHealth once finished, a site's grows with its work (HOLConstruction::GetHealth,
	 * 1 for a bare foundation), less the damage it took (kept through the construction). Every machine reckons it from the
	 * type, the work and the damage taken, the only value added to the replication (two bytes, to everyone).
	 */
	int32 GetMaxHealth() const;
	int32 GetHealth() const;
	int32 GetDamageTaken() const { return DamageTaken; }

	/**
	 * F8 T7b (D884), server: a tower released ArrowCount arrows at To (cm) with this flight (ms): the replicated count goes up, the last target and flight are kept, so a client
	 * draws them (ShowArrowShot, from OnRep_ArrowShot). The server's own display is fed by the combat processor, not by this.
	 */
	void RecordArrowShot(const FVector& To, int32 FlightMs, int32 ArrowCount);
	/** F8 T7b, client: draws the arrows released since OldCount (at least one, at most a handful) on UHOLArrowSubsystem, from the roof's height at the body's centre. */
	void ShowArrowShot(uint16 OldCount);
	uint16 GetArrowShotCount() const { return ArrowShotCount; }
	/** It took damage (its health bar shows, D345.2a). */
	bool IsHurt() const { return DamageTaken > 0; }
	/** This machine's world time (s) of its last hit (DamageTaken grew, server or client), negative if never hit here. */
	double GetLastHitTime() const { return LastHitTime; }
	/** This machine's world time (s) of its FIRST hit (the first growth of DamageTaken, server or client), negative if never hit here (the AI reads the seconds since it, FHOLAIBuilding::SecondsSinceFirstHit). */
	double GetFirstHitTime() const { return FirstHitTime; }
	/**
	 * Server only, through UHOLConstructionSubsystem::DamageBuilding (armour already taken off): Points taken off its health,
	 * no further than 0. Returns the health left; the caller destroys it at 0.
	 */
	int32 TakeDamagePoints(int32 Points);
	/** Server only (V2): all its health back, the damage taken forgotten (a main forum rebuilt, D352). */
	void RestoreHealth();
	/**
	 * Peasant repair (D694 (4), prio:81): a finished building (not a main forum down) that took damage. Server and clients (replicated DamageTaken).
	 */
	bool NeedsRepair() const;
	/** Server only: Points health points given back, never more than the damage taken; returns how many were restored (0 for a site or an undamaged building). */
	int32 RepairPoints(int32 Points);
	/**
	 * V2 (D350): the main forum of its owner, the centre the match gave it at the start (J2), the only building with lives:
	 * at 0 health it falls into ruin instead of being destroyed (AHOLGameState::HandleForumFall). Replicated to everyone.
	 * A secondary centre is destroyed as any building. Server only to set, before FinishSpawning.
	 */
	bool IsPrimaryForum() const { return bPrimaryForum; }
	void SetPrimaryForum(bool bInPrimaryForum) { bPrimaryForum = bInPrimaryForum; }
	/** V2.3a: its owner's forum state changed (AHOLGameState): a main forum redoes its look at the frame (D325). */
	void NotifyForumChanged();
	/** The main forum, in ruin or rebuilding (AHOLGameState's forum of its owner): unbreakable and inert (D351). */
	bool IsForumDown() const;
	/** V2.3b: its selection block as its owner (bOwn) or another player sees it (HOLForumRules::GetSelectionBlock). */
	FHOLForumBlock GetForumBlock(bool bOwn) const;
	/** It takes the gatherers' deliveries of what its type accepts: finished, not a forum down (D312, D351). */
	bool TakesDeliveries() const;
	/**
	 * Its owner's Peasants can build it (D312): not finished (a bare foundation included), or the main forum down, rebuilt
	 * as a site (V2.2, V2-Q2: the same order, the same places around it).
	 */
	bool NeedsBuilders() const;
	/**
	 * Server only, as it leaves the world (D345.2a): its footprint no longer counts for the navmesh, at once, and the
	 * walkers' paths kept across it are forgotten.
	 */
	void ReleaseFootprint();

	/**
	 * IA1.2 F6a: the index in UHOLSourceSubsystem of the source born of it (its type's Source: a farm's FarmField), INDEX_NONE
	 * if none. Server only, not replicated (the registry's chunks bring the source to the clients): added at its centre when
	 * it is finished (SetConstructionState, or born finished: Setup on a spawned building, the end of a deferred spawn),
	 * taken off the map once when it dies (ReleaseLinkedSource). A farm under construction has none.
	 */
	int32 GetLinkedSource() const { return LinkedSource; }
	/**
	 * IA1.2 F7: its linked source as every machine sees it (a client has no LinkedSource): finished, of a type with a Source,
	 * the standing linked source at its centre (UHOLSourceSubsystem::FindLinkedSourceAt); INDEX_NONE otherwise. On the
	 * server, the same index as GetLinkedSource.
	 */
	int32 FindLinkedSourceHere() const;
	/**
	 * Server only (IA1.2 F6a, IA1.2-Q2): its linked source leaves the map, once (UHOLConstructionSubsystem::DestroyBuilding, or
	 * its EndPlay when destroyed otherwise); its gatherers then see it gone, as a used-up source. Nothing without one.
	 */
	void ReleaseLinkedSource();

	/** Its footprint on the ground (cm), turned by its yaw: its tiles, the box placements are checked against (D311). */
	FBox2D GetFootprintBounds() const;
	/**
	 * Its body (D324): the building itself, inset in its tiles by UHOLBuildingSettings::BodyInset on every side; its size,
	 * and its box on the ground turned by its yaw. What units walk around, stand by and are kept out of (D310).
	 */
	FVector2D GetBodySize() const;

	/** The visible size of this building's shapes (UHOLBuildingSettings::GetVisualSize of GetPieceFootprint): a wall piece is 1/hol.Wall.SubDivision of its row (ELROND-1125mf). */
	FVector2D GetVisualPieceSize(const FHOLBuildingTypeRow& Type) const;
	/** D938 lot C++ (CELEBORN-1435b): the box this building's piece covers (HOLConstruction::GetTurnedPieceFootprint at its yaw): a fine wall piece is 1 m, 1.41 m long when turned 45 degrees; any other building keeps its row footprint. */
	FVector2D GetPieceBox(const FHOLBuildingTypeRow& Type) const;
	/** D938 lot C++ (CELEBORN-1435b): GetBodySize for this row: a fine wall piece (SubDivision > 1) is its piece box, any other building the inset body of its row footprint. */
	FVector2D GetBodySizeOf(const FHOLBuildingTypeRow& Type) const;
	FBox2D GetBodyBounds() const;
	/** D938: GetFootprintBounds as the box it is (turned by any yaw): what a piece turned 45 degrees covers, without the empty corners of its bounds. */
	HOLConstruction::FOrientedFootprint GetOrientedFootprint() const;
	/** D938: GetBodyBounds as the box it is. */
	HOLConstruction::FOrientedFootprint GetOrientedBody() const;
	/**
	 * EtapeDefini J loop 8: its visible wall's box on the ground (D324): GetBodyBounds widened by BodyInset - VisualInset on
	 * every side, as the visible-wall guard (HOLConstruction::KeepOutOfVisibleWall) reckons it.
	 */
	FBox2D GetVisibleBodyBounds() const;

	/**
	 * Production queue (J3, D282): the head is in production (or waits for population), the others wait their turn.
	 * Written by the server alone (UHOLProductionSubsystem), replicated to the owner only: the building's network
	 * owner is its player's controller (set by the game mode).
	 */
	const TArray<FHOLProductionItem>& GetProductionQueue() const { return ProductionQueue; }
	/** Server only, for UHOLProductionSubsystem; call NotifyProductionChanged after a change. */
	TArray<FHOLProductionItem>& GetMutableProductionQueue() { return ProductionQueue; }
	void NotifyProductionChanged();

	/** The queue changed: on the server when it is written, on the owner's machine when it arrives. For the HUD. */
	DECLARE_MULTICAST_DELEGATE(FOnProductionChanged);
	FOnProductionChanged OnProductionChanged;

	/**
	 * Rally point (J4, D288): where the units it produces walk once born. Written by the server alone (a rally order
	 * of the command queue), replicated to the owner only, like the queue.
	 */
	bool HasRallyPoint() const { return bHasRallyPoint; }
	FVector GetRallyPoint() const { return RallyPoint; }
	/** The resource source at the rally point (J5, D298): the units born here gather it. INDEX_NONE: the ground. */
	int32 GetRallySource() const { return RallySource; }
	/**
	 * The owner's site at the rally point (the user's trial of J6a.4): the units born here build it while it is not finished;
	 * null: the ground or a source. Server only (the flag stands on its middle, as on a source).
	 */
	AHOLBuilding* GetRallySite() const { return RallySite.Get(); }
	/** Server only: the rally point in one step, its earlier steps forgotten (a right click without Shift). */
	void SetRallyPoint(const FVector& Point, int32 SourceIndex = INDEX_NONE, AHOLBuilding* Site = nullptr);
	void ClearRallyPoint();

	/**
	 * A rally point in several steps (EtapeDefini N.1, AoE4): Shift + right click adds a step at its end, MaxRallySteps at most.
	 * The rally point above (GetRallyPoint, GetRallySource, GetRallySite) is always its last step, where the flag stands; the
	 * steps before it are its waypoints, in order. The units born here pass each step, then do the last one.
	 */
	static constexpr int32 MaxRallySteps = 8;
	int32 GetNumRallySteps() const { return bHasRallyPoint ? RallyWaypoints.Num() + 1 : 0; }
	/** The steps before the last one (replicated to the owner): for the flag's line. */
	const TArray<FHOLRallyWaypoint>& GetRallyWaypoints() const { return RallyWaypoints; }
	/** Where the units born here walk first: the first step (none: the building's own location). */
	FVector GetRallyFirstPoint() const;
	/** Server only: the site of a waypoint (null: the ground or a source), as GetRallySite for the last step. */
	AHOLBuilding* GetRallyWaypointSite(const int32 Index) const { return RallyWaypointSites.IsValidIndex(Index) ? RallyWaypointSites[Index].Get() : nullptr; }
	/** Server only: one more step at the end (the first one if there was none); false when it has MaxRallySteps already. */
	bool AddRallyStep(const FVector& Point, int32 SourceIndex = INDEX_NONE, AHOLBuilding* Site = nullptr);
	/** True when a ground point is on the building's body (D324; a rally order there clears the rally point). */
	bool IsOnBody(const FVector& Point) const;

	/**
	 * D345.2b, the drawing of a unit striking a building: the nearest point of the body (D324) of the nearest building this
	 * machine shows, not a bare foundation, nor OwnerToSkip's (-1: none), within MaxDistance (cm) of From. False if none.
	 */
	static bool FindNearestBodyPoint(const UWorld& World, const FVector2D& From, double MaxDistance, int32 OwnerToSkip, FVector2D& OutPoint);

	/** The rally point changed: on the server, on the owner's machine when it arrives. For the flag (J4.6). */
	DECLARE_MULTICAST_DELEGATE(FOnRallyChanged);
	FOnRallyChanged OnRallyChanged;

	/** Values of the provisional shape (D261), as fractions of the footprint and the height. */
	static constexpr float BaseHeightRatio = 0.45f;
	static constexpr float TowerSizeRatio = 0.4f;
	static constexpr float RoofSizeRatio = 0.5f;
	static constexpr float CapThicknessRatio = 0.04f;
	/** The top of the block is a darker tone of the owner's colour, so that the tower's roof stands out on it. */
	static constexpr float BaseTopTone = 0.55f;

	/** A site's height at its first work (share of the full height, J6a.4): it shows at once, then rises with its work. */
	static constexpr float MinRiseRatio = 0.04f;
	/**
	 * A rising site is rescaled once its height grew by this share at least (a few times a second, S7): rescaling moves every
	 * piece of the building, its render state, which cost ~0.7 ms a step for 24 sites rescaled at every step.
	 */
	static constexpr float RiseStepRatio = 0.02f;
	/** The ghost of a bare foundation (J6a.4, cm): its frame on the ground, the edges of its volume. */
	static constexpr float GhostFrameWidth = 30.f;
	static constexpr float GhostFrameHeight = 4.f;
	static constexpr float GhostEdgeWidth = 10.f;
	/** The ghost's colour: the owner's colour this much toward white (a light outline, as the placement ghost). */
	static constexpr float GhostWhiten = 0.35f;

	/** The foundation's look (J6a.3, cm): a low slab, its edges at the owner's colour, a stake at each corner. */
	static constexpr float FoundationSlabHeight = 12.f;
	static constexpr float FoundationBorderWidth = 35.f;
	static constexpr float FoundationBorderHeight = 20.f;
	static constexpr float FoundationStakeSize = 20.f;
	static constexpr float FoundationStakeHeight = 90.f;

	/**
	 * A walked-over building's look (IA1.2 F8, the farm; cm): a flat field under a unit's knee, its soil, a border at the
	 * owner's colour, rows of crops; a site's stakes as low.
	 */
	static constexpr float FieldSoilHeight = 8.f;
	static constexpr float FieldBorderWidth = 25.f;
	static constexpr float FieldBorderHeight = 12.f;
	static constexpr float FieldRowHeight = 16.f;
	static constexpr int32 FieldRowCount = 5;
	static constexpr float FieldStakeHeight = 25.f;
	/** Under this (cm), whatever its state: a unit walks over it (IA1.2 F8). */
	static constexpr float FieldMaxHeight = 30.f;

	/**
	 * The range's provisional shape (AR-Q2b), as fractions of its visible size: the shelter's depth (the block of D261,
	 * BaseHeightRatio high, no tower), the targets' diameter, their spacing across the yard, their distance from the far side,
	 * the height of their middle (share of their diameter), their mark's diameter (share of theirs).
	 */
	static constexpr float RangeShelterDepthRatio = 0.3f;
	static constexpr float RangeTargetSizeRatio = 0.17f;
	static constexpr float RangeTargetSpacingRatio = 0.3f;
	static constexpr float RangeTargetBackRatio = 0.2f;
	static constexpr float RangeTargetMiddleRatio = 0.6f;
	static constexpr float RangeMarkSizeRatio = 0.45f;
	/** Leaning back (degrees from upright) toward the shelter and the RTS camera, so that the mark reads from above. */
	static constexpr float RangeTargetTilt = 45.f;
	/** The range's pieces (cm): the yard's ground, a target's straw and its mark, the post holding it. */
	static constexpr float RangeGroundHeight = 6.f;
	static constexpr float RangeTargetThickness = 20.f;
	static constexpr float RangeMarkThickness = 6.f;
	static constexpr float RangePostWidth = 15.f;

	/**
	 * Applies a look marked to be redone (D325), then stops the tick. Called by the tick at the frame; the tests call it to
	 * see the look without a frame.
	 */
	void ApplyPendingAppearance();

	/** V2.3a, what the pieces show now (the tests): Rubble, Site (any site, a forum rising again included) or Standing. */
	EHOLForumLook GetShownLook() const;
	/** The share of its height its building is shown at (a site's rise, J6a.4; 1 finished). */
	float GetShownRise() const;

	virtual void Tick(float DeltaSeconds) override;
	/** IA1.2 F6a: a building spawned deferred and finished (main centres, hol.Cheat.SpawnBuilding) gets its linked source. */
	virtual void PostInitializeComponents() override;
	/** The registry of FHOLBuildingIterator: a building is in it from the registration of its components to its end. */
	virtual void PostRegisterAllComponents() override;
	virtual void Destroyed() override;

protected:
	virtual void BeginPlay() override;
	virtual void EndPlay(const EEndPlayReason::Type EndPlayReason) override;

private:
	friend class FHOLBuildingIterator;

	/** A building of a world, as the registry keeps it (the world kept apart: no look at the actor to know whose it is). */
	struct FRegistered
	{
		TWeakObjectPtr<AHOLBuilding> Building;
		const UWorld* World = nullptr;
	};
	/** Every building of every world of this process, in the order they appeared; the game thread alone changes it. */
	static TArray<FRegistered> Registry;
	/** Iterators alive: while any, a leaving building empties its slot instead of removing it (an iterator keeps its place). */
	static FThreadSafeCounter RegistryWalkers;
	void UnregisterBuilding();
	/**
	 * IA1.2 F6a, server only: a finished building of a type with a Source has it standing at its centre (added once, its
	 * index kept in LinkedSource); otherwise it has none (released). Safe to call again.
	 */
	void UpdateLinkedSource();
	/** See GetLinkedSource. Server only; not a UPROPERTY: nothing to replicate. */
	int32 LinkedSource = INDEX_NONE;

	UFUNCTION()
	void OnRep_Setup();

	UFUNCTION()
	void OnRep_ProductionQueue();

	UFUNCTION()
	void OnRep_Rally();

	UFUNCTION()
	void OnRep_Construction();

	UFUNCTION()
	void OnRep_BuildersAtWork();

	UFUNCTION()
	void OnRep_DamageTaken(uint16 OldDamageTaken);

	UFUNCTION()
	void OnRep_ArrowShot(uint16 OldCount);

	UFUNCTION()
	void OnRep_PrimaryForum();

	/** V2.3a: what its owner's forum state shows (AHOLGameState); Standing for any other building. */
	FHOLForumLookChoice GetForumLook() const;
	/** The share of its height the look's pieces are raised to: a site's work, a forum's rebuilding, its rubble's height. */
	float GetTargetRise() const;
	/** V2.3a: a main forum in ruin, the heap of AHOLRubble at its size (selectable, D262), its body hidden. */
	void BuildRubbleShape(const FHOLBuildingTypeRow& Type);

	/** The forbidden area of the navmesh, then the look, both at once (BeginPlay: a building is seen the frame it appears). */
	void RefreshAppearance();
	/** What the simulation needs of the look (D325): the navmesh's forbidden area, fitted to the type and the state. */
	void RefreshNavObstacle();
	/**
	 * Builds the look from the type and the construction state, raises a site, then paints the owner's colour. Safe to call
	 * again. Never on a dedicated server (D325).
	 */
	void RefreshVisuals();
	/** The look is to be redone at the next frame, by the tick, outside the simulation step (D325); not on a dedicated server. */
	void MarkAppearanceDirty();
	/** Set by MarkAppearanceDirty, cleared by RefreshVisuals. */
	bool bAppearanceDirty = false;
	/** A site's height follows its work (J6a.4): the pieces under RiseRoot squashed to it, at least MinRiseRatio. */
	void UpdateRise();
	/**
	 * The relevancy of a bare foundation, its owner alone (J6a.4), or of anything else, everyone: the actor's flags (the
	 * legacy replication) and the owner filter of Iris, cleared at the first work.
	 */
	void ApplyRelevancy();
	/** Writes the owner's colour on the pieces that wear it. */
	void ApplyColors();
	void BuildProvisionalShape(const FHOLBuildingTypeRow& Type);
	/** A walked-over building without a mesh (IA1.2 F8, the farm): a flat field, its soil, an owner's border, rows of crops. */
	void BuildFieldShape(const FHOLBuildingTypeRow& Type);
	/**
	 * The Archery range's provisional shape (AR-Q2b): the yard's ground, a low shelter along one side (the block of D261, its
	 * top at a darker tone of the owner's colour, no tower), three straw targets leaning back in the yard, their mark at the
	 * owner's colour.
	 */
	void BuildRangeShape(const FHOLBuildingTypeRow& Type);
	void BuildFinalMesh(const FHOLBuildingTypeRow& Type);
	/** A foundation (J6a.3): a low slab over the footprint, a border at the owner's colour, four corner stakes. */
	void BuildFoundationShape(const FHOLBuildingTypeRow& Type);
	/**
	 * A bare foundation seen by its owner (J6a.4): a ghost, its frame on the ground and the edges of its volume (no slab),
	 * and an unseen box over its footprint that a click selects.
	 */
	void BuildGhostShape(const FHOLBuildingTypeRow& Type);
	/**
	 * Sizes the navmesh's forbidden area to the building's body (D324: inset in its tiles), widened by the bodies' clearance
	 * (D310), and height,
	 * and makes it count for the navmesh while the building blocks it (D312: not as a bare foundation).
	 */
	void FitNavObstacle(const FHOLBuildingTypeRow& Type);
	/** A piece of Size (cm) laid on BottomZ, painted Color, or the owner's colour times OwnerTone when bOwnerColor. */
	UStaticMeshComponent* AddPiece(UStaticMesh* Mesh, const FVector& Size, float BottomZ, const FLinearColor& Color, bool bOwnerColor,
		float OwnerTone = 1.f);
	/** The pieces AddPiece makes from now on go under Parent (RiseRoot for the rising building of a site), else the root. */
	USceneComponent* PieceParent = nullptr;

	UPROPERTY(ReplicatedUsing = OnRep_Setup)
	FName TypeName;

	UPROPERTY(ReplicatedUsing = OnRep_Setup)
	uint8 OwnerPlayer = 0;

	UPROPERTY(ReplicatedUsing = OnRep_Setup)
	uint8 ColorIndex = 0;

	UPROPERTY(ReplicatedUsing = OnRep_ProductionQueue)
	TArray<FHOLProductionItem> ProductionQueue;

	UPROPERTY(ReplicatedUsing = OnRep_Rally)
	FVector_NetQuantize RallyPoint = FVector::ZeroVector;

	UPROPERTY(ReplicatedUsing = OnRep_Rally)
	bool bHasRallyPoint = false;

	UPROPERTY(ReplicatedUsing = OnRep_Rally)
	int32 RallySource = INDEX_NONE;

	/** The server's alone: the owner sees the flag at RallyPoint. */
	TWeakObjectPtr<AHOLBuilding> RallySite;

	/** The rally point's steps before RallyPoint (EtapeDefini N.1), in order. */
	UPROPERTY(ReplicatedUsing = OnRep_Rally)
	TArray<FHOLRallyWaypoint> RallyWaypoints;

	/** The server's alone: the site of each waypoint (null: the ground or a source), as RallySite. */
	TArray<TWeakObjectPtr<AHOLBuilding>> RallyWaypointSites;

	/** CELEBORN-1726, the server's alone (never replicated): what the placement made the owner pay, see SetPaidCost. */
	FHOLResources PaidCost;
	bool bPaidCostKnown = false;

	UPROPERTY(ReplicatedUsing = OnRep_Construction)
	EHOLConstructionState ConstructionState = EHOLConstructionState::Finished;

	UPROPERTY(ReplicatedUsing = OnRep_Construction)
	int64 ConstructionWork = 0;

	/** Changes only when a builder arrives or leaves (one byte, to the owner alone). */
	UPROPERTY(ReplicatedUsing = OnRep_BuildersAtWork)
	uint8 BuildersAtWork = 0;

	/** Health taken off it (D345.2a), at most its health: two bytes, to everyone, only when it is hit. */
	UPROPERTY(ReplicatedUsing = OnRep_DamageTaken)
	uint16 DamageTaken = 0;

	/** F8 T7b: arrows a tower released, counted (wraps); a change is a shot, drawn by a client in OnRep_ArrowShot. Replicated to everyone (the fog filter of the actor applies). */
	UPROPERTY(ReplicatedUsing = OnRep_ArrowShot)
	uint16 ArrowShotCount = 0;
	/** F8 T7b: where the last arrow went (cm) and its flight (ms), applied with the count. */
	UPROPERTY(Replicated)
	FVector_NetQuantize ArrowShotTo = FVector::ZeroVector;
	UPROPERTY(Replicated)
	uint16 ArrowShotFlightMs = 0;

	/** Ids of the units garrisoned here, sorted, to the owner only (one int each, changes on enter or exit). */
	UPROPERTY(Replicated)
	TArray<int32> GarrisonOccupants;

	/** FORTIFICATIONS prio:251: ids of the units on this wall segment's wall walk, sorted, to the owner only. */
	UPROPERTY(Replicated)
	TArray<int32> RampartOccupants;

	/** V2: the main forum of its owner (IsPrimaryForum). */
	UPROPERTY(ReplicatedUsing = OnRep_PrimaryForum)
	bool bPrimaryForum = false;

	/** Local, not replicated: the world time of the last growth of DamageTaken on this machine (its bar shows a while, D345.2b). */
	double LastHitTime = -1.0;

	/** Local, not replicated: the world time of the FIRST growth of DamageTaken on this machine (set once, negative until then). */
	double FirstHitTime = -1.0;

	/** What the pieces show (J6a.4): nothing, a ghost, a site, the finished building. */
	enum class ELook : uint8
	{
		None,
		Hidden,
		Ghost,
		Site,
		Finished,
		/** V2.3a: a main forum in ruin. */
		Rubble,
	};
	/** The type the pieces were built for, and their look: the look is rebuilt only when either changes. */
	FName BuiltTypeName;
	ELook BuiltLook = ELook::None;
	/** F7.3 (b): the fog's say on how it is drawn here, and the state the viewer's camp remembers; BuiltFromMemory: what the pieces were built as. */
	EHOLBuildingDraw FogDraw = EHOLBuildingDraw::Live;
	EHOLBuildingSight RememberedState = EHOLBuildingSight::Standing;
	bool bBuiltFromMemory = false;
	bool bFogGhostActor = false;

	/** The building above its foundation, squashed to a site's progress (J6a.4); scale 1 once finished. */
	UPROPERTY(VisibleAnywhere)
	TObjectPtr<USceneComponent> RiseRoot;

	UPROPERTY(Transient)
	TArray<TObjectPtr<UStaticMeshComponent>> Pieces;

	/** The body as a forbidden area of the navmesh (D286, D324), sized from the type; no collision. */
	UPROPERTY(VisibleAnywhere)
	TObjectPtr<UBoxComponent> NavObstacle;

	UPROPERTY()
	TObjectPtr<UStaticMesh> CubeMesh;

	/** Matte, lit (D265). */
	UPROPERTY()
	TObjectPtr<UMaterialInterface> PieceMaterial;

	/** Unlit, for the owner's colour (D261). */
	UPROPERTY()
	TObjectPtr<UMaterialInterface> OwnerPieceMaterial;

	/** The engine's basic cylinder: the range's targets (AR-Q2b). */
	UPROPERTY()
	TObjectPtr<UStaticMesh> CylinderMesh;

	/** Materials painted with the owner's colour, and the tone of each. */
	UPROPERTY(Transient)
	TArray<TObjectPtr<UMaterialInstanceDynamic>> OwnerMaterials;

	TArray<float> OwnerTones;
	/** How far toward white each one is (the ghost's lighter edges, J6a.4). */
	TArray<float> OwnerWhitens;
};

/**
 * The buildings of a world, as `for (FHOLBuildingIterator It(World); It; ++It)` gave them, without visiting every
 * actor of the world (the cost of TActorIterator follows the number of actors, trees and chunks included; this one follows
 * the number of buildings). Same use: `for (FHOLBuildingIterator It(World); It; ++It) { It->...; }`. Game thread (or a
 * task it waits for, with nothing changing the buildings meanwhile). A building that leaves during the walk is skipped; one
 * that appears is walked last. An iterator is not copied: it holds a place in the registry.
 */
class HEROESOFLIBERTY_API FHOLBuildingIterator
{
public:
	explicit FHOLBuildingIterator(const UWorld* InWorld);
	~FHOLBuildingIterator();
	FHOLBuildingIterator(const FHOLBuildingIterator&) = delete;
	FHOLBuildingIterator& operator=(const FHOLBuildingIterator&) = delete;

	explicit operator bool() const { return Current != nullptr; }
	FHOLBuildingIterator& operator++()
	{
		Advance();
		return *this;
	}
	AHOLBuilding* operator*() const { return Current; }
	AHOLBuilding* operator->() const { return Current; }

private:
	/** To the next valid building of the world after Index, or to the end (Current null). */
	void Advance();

	const UWorld* World;
	int32 Index = INDEX_NONE;
	AHOLBuilding* Current = nullptr;
};
