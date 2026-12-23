// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

class UDataTable;

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "Match/HOLForumMessages.h"
#include "Simulation/HOLUnitView.h"
#include "HOLSelectionMarkers.generated.h"

class AHOLPlayerController;
class UInstancedStaticMeshComponent;
class UMaterialInstanceDynamic;
class UStaticMesh;
class UStaticMeshComponent;

/**
 * What the ground shows of the local player's selection (J4, D288), on the player's machine only (never replicated,
 * like the RTS camera): a ring under each selected unit or around the selected resource source (J5b), and a square
 * frame under the selected building (under each of a group, an F key, D30), a neutral
 * white; a brief ring where the player gave an order; the rally flag of the player's own selected building, at its
 * colour (of each building of a group's active subgroup that has one, all of them for « Tous », the user's 3rd trial
 * of J6a.5); in placement mode (J6a.3, D311), the ghost of the building: its footprint on the ground, tile by tile, and the
 * edges of its volume, green where it may go, red where not.
 * Above the units (J7b.5, J7-Q5 and the user's nuance), their health bars: always for a selected unit, otherwise only for
 * a wounded one, the player's own or another's; none for a dying unit.
 * Between the queued orders (Shift, D328) of the selected units, lines on the ground, step by step (J7b.5b-2).
 * Unlit masked planes (Tools/Editor/make_marker_materials.py), instanced, with no collision and no shadow.
 */
UCLASS(NotPlaceable, Transient)
class HEROESOFLIBERTY_API AHOLSelectionMarkers : public AActor
{
	GENERATED_BODY()

public:
	AHOLSelectionMarkers();

	/** Follows that controller's selection and orders. */
	void Init(AHOLPlayerController* InController);

	virtual void Tick(float DeltaSeconds) override;

	/**
	 * "rings 3, frame 1, flag 1 at (-16800, -1500), ghost valid": what the ground shows, for the scripted checks
	 * (hol.Select.Report); each flag shown is followed by its foot.
	 */
	FString Describe() const;

	/**
	 * "bars 3 (shown #12 41/155 selected, ...), unhurt unselected 40": the health bars shown, for the scripted checks
	 * (hol.Units.Bars), and how many units stand unhurt and unselected (without one).
	 */
	FString DescribeHealthBars() const;

	/**
	 * Whether a unit shows its health bar (J7-Q5 and the user's nuance, D.1): always when selected, whatever its side (an
	 * enemy group selected shows its bars, full or not), otherwise only when wounded.
	 */
	static bool ShowsHealthBar(bool bSelected, bool bFullHealth);

protected:
	virtual void EndPlay(const EEndPlayReason::Type EndPlayReason) override;

private:
	void HandleOrderGiven(const FVector& Point);
	void HandleAttackOrderGiven(const FVector& Point);
	void UpdateRings();
	void UpdateFrame();
	void UpdateFlag();
	void UpdateGhost();
	void UpdateHealthBars();
	void UpdateOrderLines();
	/** V3.3 (V3-Q5): the hold's ring around each main forum down (HOLForumRules::GetRing), from the replicated state. */
	void UpdateForumRings();
	/**
	 * R5: the ring of each neutral relay (AHOLGameState::GetRelayViews, replicated): the zone's outline thin in its owner's colour (dark while nobody
	 * owns it), the capture's arc thick from the top, clockwise, in the taker's colour. To everyone, at the ground's height.
	 */
	void UpdateRelayRings();
	/**
	 * J8c.4 (J8c-Q4): the player's own auras on the ground, to him alone: a light golden circle of 12 m around his living
	 * hero and around his standing banner; while the banner is aimed, the 16 m of its reach around the hero and its aura
	 * under the cursor (golden within reach, red beyond). Circles of strips, each at the ground's height (hills).
	 */
	void UpdateAuraRings();
	/**
	 * Duel D5 (GDD 10.2): the circle of every duel on, to everyone (spectators too): a ring on the ground at the centre and the
	 * radius the two duellists' public sheets carry (replicated, so a client draws it as the host). One circle a pair.
	 */
	void UpdateDuelRings();
	/** A pole and its cloth more for the flags (one per building with a rally point), made the first time needed. */
	void AddFlag();

	/**
	 * V3.3 (V3-Q5): the rings of the forums down, to everyone (D353, no fog yet): strips on the ground along the zone's
	 * outline (HOLForumRules::GetZoneOutlinePoint), the hold's arc thick in its colour, the rest a thin dark line.
	 */
	UPROPERTY(VisibleAnywhere)
	TObjectPtr<UInstancedStaticMeshComponent> ForumRings;
	/** SAURON-0935: the strips UpdateForumRings drew last (-1 = none yet), so the "ForumRings: N strip(s) drawn" journal line is written once per change. */
	int32 LastForumStrips = -1;

	UPROPERTY(Transient)
	TObjectPtr<UInstancedStaticMeshComponent> RelayRings;
	/** "1 | #0 (x, y) r1200 owner 0 taker -1 fill 0 ": what UpdateRelayRings drew last (the views it read), "0" without relay. */
	FString RelayRingsDescription = TEXT("0");

	UPROPERTY(VisibleAnywhere)
	TObjectPtr<UInstancedStaticMeshComponent> Rings;

	UPROPERTY(VisibleAnywhere)
	TObjectPtr<UInstancedStaticMeshComponent> Frames;

	/** The health bars (J7b.5): two planes each facing the camera, the dark back and the coloured fill. */
	UPROPERTY(VisibleAnywhere)
	TObjectPtr<UInstancedStaticMeshComponent> HealthBars;

	/**
	 * The lines between queued orders (D328, J7b.5b-2): for each chain with a selected unit, a filled strip on the ground from
	 * the chain's units' centre to its first step, then step to step, coloured by the step it reaches; and a disc on each step.
	 * Also, white, from each selected building's edge to its rally flag (the flags' set, the user's trial of D328).
	 */
	UPROPERTY(VisibleAnywhere)
	TObjectPtr<UInstancedStaticMeshComponent> OrderLines;

	UPROPERTY(VisibleAnywhere)
	TObjectPtr<UInstancedStaticMeshComponent> OrderPoints;

	/** The rally flags, a pole and a cloth each, as many as ever shown together (hidden beyond the number shown). */
	UPROPERTY(Transient)
	TArray<TObjectPtr<UStaticMeshComponent>> FlagPoles;

	UPROPERTY(Transient)
	TArray<TObjectPtr<UStaticMeshComponent>> FlagCloths;

	UPROPERTY(Transient)
	TObjectPtr<UMaterialInstanceDynamic> PoleMaterial;

	UPROPERTY(Transient)
	TObjectPtr<UMaterialInstanceDynamic> ClothMaterial;

	UPROPERTY(Transient)
	TObjectPtr<UStaticMesh> CubeMesh;

	/** The placement ghost (J6a.3): its outline and tiles on the ground, and the edges of its volume (4 posts, 4 beams). */
	UPROPERTY(VisibleAnywhere)
	TObjectPtr<UInstancedStaticMeshComponent> GhostFrames;

	UPROPERTY(VisibleAnywhere)
	TArray<TObjectPtr<UStaticMeshComponent>> GhostEdges;

	UPROPERTY(Transient)
	TObjectPtr<UMaterialInstanceDynamic> GhostMaterial;

	/** What the ghost shows: none, valid (green) or refused (red). */
	enum class EGhost : uint8 { None, Valid, Refused };
	EGhost ShownGhost = EGhost::None;
	/** Frames of a group drawn thinner (out of its active subgroup, Tab), for Describe. */
	int32 DimmedFrames = 0;
	/** The feet of the flags shown, for Describe. */
	TArray<FVector> FlagFeet;

	/** The units as drawn this frame (D271), gathered once for the rings and the health bars. */
	TArray<FHOLUnitView> Views;
	/** The bars shown, for DescribeHealthBars: the unit, its health of its maximum (J7-Q5 revised), whether it is selected. */
	struct FShownBar
	{
		uint32 UnitId = 0;
		int32 Health = 0;
		int32 MaxHealth = 0;
		bool bSelected = false;
	};
	TArray<FShownBar> ShownBars;
	int32 UnhurtUnselected = 0;

	TWeakObjectPtr<AHOLPlayerController> Controller;
	FDelegateHandle OrderHandle;
	FDelegateHandle AttackOrderHandle;
	/** The last order's ping is an attack's (J7b.3): red. */
	bool bAttackPing = false;

	/** The last order's point, and the seconds since it was given (the ring shows while under PingSeconds). */
	FVector PingPoint = FVector::ZeroVector;
	float PingAge = TNumericLimits<float>::Max();

	/**
	 * J8b.4 (J8b-Q4): the heroes gone up, as this machine sees their public sheets (every player, spectators too): a slot's
	 * golden flash on its hero, the seconds since it started (HeroFlashSeconds).
	 */
	void UpdateHeroFlashes(float DeltaSeconds);
	FHOLHeroLevelWatch HeroLevelWatch;
	TMap<int32, float> HeroFlashes;
	/** The flash's rings drawn this frame (not counted as rings in Describe). */
	int32 HeroFlashRings = 0;

	/**
	 * J8c.4 loop 5 (J8c-Q4): the heroes' cries, as this machine sees their public sheets (every player, spectators too): a
	 * brief white flash on each unit of the hero's player within 12 m of him when he cried (the units as they were then,
	 * followed as they are drawn), and the cry's sound.
	 */
	struct FCryFlash
	{
		int32 Slot = INDEX_NONE;
		float Age = 0.f;
		TArray<uint32> Units;
	};
	void UpdateCryFlashes(float DeltaSeconds);
	FHOLHeroCryWatch HeroCryWatch;
	TArray<FCryFlash> CryFlashes;
	/** The flash's rings drawn this frame (not counted as rings in Describe). */
	int32 CryFlashRings = 0;

	UPROPERTY(Transient)
	TObjectPtr<UInstancedStaticMeshComponent> AuraRings;
	/** "hero (x, y) 1200, banner (x, y) 1200, reach 1600, aim (x, y) ok" or "none": what UpdateAuraRings drew last. */
	FString AuraRingsDescription = TEXT("none");

	UPROPERTY(Transient)
	TObjectPtr<UInstancedStaticMeshComponent> DuelRings;
	/** "1 | (x, y) r600 slots 0-1 style 1" or "none": what UpdateDuelRings drew last. */
	FString DuelRingsDescription = TEXT("none");

	/**
	 * D825 (the user's trial of signals_altclick): the received signals' marks in the world, at their point, while they live (5 s, D784):
	 * a diamond on the ground with a cross in it, in the kind's colour (D821). Placeholder shape (Placeholders.txt).
	 */
	UPROPERTY(Transient)
	TObjectPtr<UInstancedStaticMeshComponent> SignalMarks;
	/** "1 | kind 1 (x, y)" or "none": what UpdateSignalMarks drew last. */
	FString SignalMarksDescription = TEXT("none");

	/** V9b: the flows' traces on the ground (see UpdateVolcanoFlows). */
	UPROPERTY(Transient)
	TObjectPtr<UInstancedStaticMeshComponent> VolcanoFlows;
	FString VolcanoFlowsDescription = TEXT("none");

public:
	/** D825: draws the controller's living signals (GetActiveSignals) on the ground; each Tick, and a test calls it. */
	void UpdateSignalMarks();
	/** The signals' ground marks drawn (hol.Select.Report's "Signal marks:" line, logged at each change). */
	const FString& DescribeSignalMarks() const { return SignalMarksDescription; }
	/** Their instances (SignalMarkPieces per signal), for the test. */
	const UInstancedStaticMeshComponent* GetSignalMarks() const { return SignalMarks; }
	/** The pieces of one signal's mark: the diamond's frame and the cross's two strips. */
	static constexpr int32 SignalMarkPieces = 3;

	/**
	 * V9b (GDD 12.2, Volcan.md): the traces of the flows from the alert on, to everyone and through the fog (custom stencil, as the signals' marks): for each
	 * site whose replicated view (AHOLGameState::GetVolcanoViews) carries a flow line (phases Warning and Eruption), strips on the ground along that line, in
	 * the lava's orange. Each Tick, and a test calls it.
	 */
	void UpdateVolcanoFlows();
	/** The flows' strips (VolcanoFlowPieces are cut per site and per segment), for the test. */
	const UInstancedStaticMeshComponent* GetVolcanoFlows() const { return VolcanoFlows; }
	/** "2 | site 0 flow 1 (3 points)" or "none": what UpdateVolcanoFlows drew last (hol.Select.Report's "Volcano flows:" line). */
	const FString& DescribeVolcanoFlows() const { return VolcanoFlowsDescription; }

	/** The duel circles drawn (hol.Select.Report's "Duel rings:" line). */
	const FString& DescribeDuelRings() const { return DuelRingsDescription; }
	/** The player's aura circles drawn (hol.Select.Report's "Aura rings:" line). */
	const FString& DescribeAuraRings() const { return AuraRingsDescription; }
	/** D864 + D865: a Virtuous Knight's ring on the ground (its damage redirect, DamageRedirectRadius of the unit type table), and the part of AuraRingsDescription it adds. */
	struct FKnightRing
	{
		/** GLORFINDEL-1131 (prio:57, D1091): the Knight's unit id, so the Defi ring follows only the Knight that cast (the mirror's caster index). */
		uint32 UnitId = 0;
		FVector Location = FVector::ZeroVector;
		double Radius = 0.0;
		FString Description;
	};
	/** The rings of the units of OwnerSlot in UnitViews whose type row has DamageRedirectPercent > 0 (radius read from the table, never 800 in the code). */
	static void CollectKnightRings(const TArray<FHOLUnitView>& UnitViews, int32 OwnerSlot, const UDataTable* UnitTypes, TArray<FKnightRing>& OutRings);
	/** The relay rings drawn (hol.Select.Report's "Relay rings:" line). */
	const FString& DescribeRelayRings() const { return RelayRingsDescription; }

	/**
	 * Sacred sites (S5, D701; GLORFINDEL-1115): the ring of each site the local player knows (his player state's SiteViews, the
	 * server's replicated and frozen view): the zone's outline thin in its owner's colour (dark while nobody owns it), the capture's arc
	 * thick from the top, clockwise, in the taker's colour; as the relays' ring. Each Tick, and a test calls it.
	 */
	void UpdateSiteRings();
	/** The site rings' instances (SiteRingPieces circle pieces a site at least), for the test. */
	const UInstancedStaticMeshComponent* GetSiteRings() const { return SiteRings; }
	/** "2 | #0 (x, y) r1200 owner 0 taker -1 fill 0 | #1 ..." or "0": what UpdateSiteRings drew last (hol.Select.Report's "Site rings:" line). */
	const FString& DescribeSiteRings() const { return SiteRingsDescription; }

private:
	UPROPERTY(Transient)
	TObjectPtr<UInstancedStaticMeshComponent> SiteRings;
	FString SiteRingsDescription = TEXT("0");
};
