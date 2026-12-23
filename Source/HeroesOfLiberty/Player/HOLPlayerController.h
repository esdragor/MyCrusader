// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "GameFramework/PlayerController.h"
#include "Match/HOLMatchStats.h"
#include "Map/HOLVisionSubsystem.h"
#include "Match/HOLResources.h"
#include "Player/HOLCommandGrid.h"
#include "Siege/HOLDeployRules.h"
#include "Player/HOLUnitPicking.h"
#include "Simulation/HOLHeroAbilityRules.h"
#include "Player/HOLSignalInput.h"
#include "HOLPlayerController.generated.h"

class AHOLBuilding;
class AHOLPlayerState;
class AHOLRTSCamera;
class AHOLSelectionMarkers;
class UInputAction;
class UHOLFollowBridge;
struct FHOLPickCandidate;
struct FHOLSourceTypeRow;
struct FHOLUnitView;
struct FInputActionValue;

/**
 * What the player's own unit selected alone carries (D303), sent by the server to its owner at every change: the states
 * sent to everyone only say whether a unit carries (FHOLNetUnitState).
 */
USTRUCT()
struct FHOLWatchedLoad
{
	GENERATED_BODY()

	/** 0: no unit watched. */
	UPROPERTY()
	uint32 UnitId = 0;
	UPROPERTY()
	EHOLResource Resource = EHOLResource::Food;
	UPROPERTY()
	uint8 Amount = 0;

	bool operator==(const FHOLWatchedLoad& Other) const = default;
};

/**
 * One unload at a deposit, shown to the owner alone as a « +10 » rising above its Peasant (J5c.3, D298): sent by the
 * server to the owner's controller, the step's unloads in one unreliable call (UHOLGatherProcessor). ~9 bytes.
 */
USTRUCT()
struct FHOLDepositPopup
{
	GENERATED_BODY()

	/** Where the Peasant unloaded, on the ground (cm). */
	UPROPERTY()
	FVector_NetQuantize Location = FVector::ZeroVector;
	UPROPERTY()
	EHOLResource Resource = EHOLResource::Food;
	/** What it unloaded: its load, 10 at most for a Peasant. */
	UPROPERTY()
	uint8 Amount = 0;
};

/**
 * Controller of a player in a match map (a map with start slots, D255): no pawn, a visible cursor and, on the
 * player's own machine, the RTS camera (D254), placed above the player's start slot once the slot is known. Camera
 * keys come from IMC_Game (Tools/Editor/make_game_input.py); speed and edge scrolling from the Controls tab (D253).
 * Selection (D262, D288) lives here, on the player's machine only: units (their identifiers, D223), one building or one
 * resource source (J5b, D298). A left click selects the unit under the cursor (aimed at on the screen: light units have
 * no collision), else the building under it (its own or another player's), else the source under it, else nothing; a box (a press dragged past a few pixels) selects the
 * player's own units in it; Shift adds or removes; Escape selects nothing; "." selects the next idle worker of the
 * player and centres the camera on it (D30, J5b); the HUD shows it (J3, D281). A right click
 * sends the selected units of the player to the ground point, or puts the selected building's rally point there (J4);
 * on one of the player's sites not finished, its selected Peasants go and help build it (J6a.4, D312; Shift: queued).
 * Production (J3, D282): the cells of the command grid (keys of D30, or a click on the HUD) and the HUD's cancel
 * clicks become requests to the server (RPCs), which queues them in the order queue and applies them at its next step.
 * With builders (Peasants) selected, the grid shows the buildings they build, directly on A, Z, E (J6a.5, D313): a cell
 * starts the placement; a site selected shows « Annuler » on V. F1, F2, F3 select all the player's military, economic,
 * technological buildings (D30, the user's trial of J6a.5), their ghosts included; pressed again, the camera goes from
 * one to the next. Tab goes through the group's subgroups (« Tous », each type, each main centre alone), whose cells the
 * grid shows; a unit asked of several is spread evenly among them (the user's 2nd trial of J6a.5).
 * Placement (J6a.3, D311): in placement mode a ghost of the building follows the cursor tile by tile, green where the
 * server would accept it from what this machine knows (the rules of HOLConstruction) and the stock covers its cost,
 * red otherwise; a left click places it (an RPC, checked again and paid by the server) and leaves the mode, Shift +
 * click places it and stays; Escape or a right click leave the mode. In the mode, clicks never select nor order. The
 * player's selected units are sent to build what is placed (J6a.4, D312): with Shift, each foundation at the end of
 * their queue, built in that order.
 */
UCLASS()
class HEROESOFLIBERTY_API AHOLPlayerController : public APlayerController
{
	GENERATED_BODY()

	// HALDIR-1117o (NOT COMPILED): the script RPC bridge calls the _Implementation of the RPCs it takes over (one body, one journal).
	friend class UHOLRpcBridgeLibrary;

public:
	AHOLPlayerController();

	AHOLRTSCamera* GetRTSCamera() const { return RTSCamera; }
	AHOLSelectionMarkers* GetSelectionMarkers() const { return SelectionMarkers; }

	/**
	 * V4.3: puts the camera above a slot's main forum (AHOLGameState::FindPrimaryForum), standing or down; above its start
	 * (AHOLStartSlot, as hol.Camera.FocusSlot) when it has none. False when neither is found.
	 */
	bool FocusCameraOnForum(int32 Slot);

	/** The building under a point of the viewport (0 to 1 each way), on the selection channel, or null. */
	AHOLBuilding* FindBuildingAt(const FVector2D& ViewportFraction) const;
	/** The unit drawn under a point of the viewport, the one in front (D288), or 0. */
	uint32 FindUnitAt(const FVector2D& ViewportFraction) const;
	/**
	 * Another player's unit a right click there takes as its target (J7c, retour d'essai 8, loop 3): the one drawn under
	 * the point (bOutDirect true), or else the one drawn nearest to it within hol.Select.TargetMargin (pixels at 1080
	 * high, HOLUnitPicking::PickNear); 0 when none.
	 */
	uint32 FindTargetAt(const FVector2D& ViewportFraction, bool& bOutDirect) const;
	/**
	 * An ally's (or the player's own) unit a right click there takes to heal or follow (GLORFINDEL-1122e): the one whose
	 * drawn body holds the point (no margin, HOLUnitPicking::PickAllyAt), never an enemy, a neutral unit nor one of
	 * Excluded (a follow passes the selection) and, with bSkipOwn (a follow with hol.Follow.OwnUnits 0), none of the player's own; 0 when none. FindTargetAt only gathers the hostile units.
	 */
	uint32 FindAllyAt(const FVector2D& ViewportFraction, TConstArrayView<uint32> Excluded, bool bSkipOwn = false) const;
	/**
	 * The standing resource source drawn under a point of the viewport, the one in front (J5, D298), or INDEX_NONE. A
	 * linked source (a farm field, IA1.2 F7) is never taken: the click falls on its building.
	 */
	int32 FindSourceAt(const FVector2D& ViewportFraction) const;
	/** IA1.2 F7: a source of this type is picked by a click (FindSourceAt); a linked one (a farm field) is not. */
	static bool IsPickableSource(const FHOLSourceTypeRow& Type);
	/**
	 * A left click at a point of the viewport: the unit under it, else the building, else the source, else nothing. With bAdd (Shift), the
	 * first side of the selection and the unit wins (D.2, HOLUnitPicking::CombineClick): of the selection's side, the unit is added, or
	 * removed when it already is one; an enemy never joins the player's own units; the selection stays when nothing is under the cursor.
	 */
	void SelectAt(const FVector2D& ViewportFraction, bool bAdd = false);
	/**
	 * A double click or Ctrl + click there (A.1): on a unit, all the units of its type and of its owner on the screen
	 * (HOLUnitPicking::PickSameTypeOnScreen; D.2: an enemy's too), added with bAdd to the selection of their side (the first
	 * side of the whole kept); elsewhere, as SelectAt.
	 */
	void SelectSameTypeAt(const FVector2D& ViewportFraction, bool bAdd = false);
	/**
	 * A box between two points of the viewport: the units in it of the first side present, own > ally > enemy > neutral
	 * (D.1: an enemy group too, its panel without commands); with bAdd, the first side of the selection and the box wins,
	 * of the same side added, or removed when all already are (HOLUnitPicking::CombineBox).
	 */
	void SelectInBox(const FVector2D& CornerA, const FVector2D& CornerB, bool bAdd = false);
	/**
	 * A right click at a point of the viewport: the selected own units gather the source under it (J5, D298), build the
	 * player's site under it (J6a.4) or go there; or the selected own building's rally point, on the source or the site
	 * under it if there is one. With Shift held (or bQueue, scripts), a site or a source goes at the end of the units'
	 * queue (the user's trial of J6a.4).
	 */
	void OrderAt(const FVector2D& ViewportFraction, bool bQueue = false);
	/**
	 * A right-button drag from Start to End (viewport fractions; J7a.4, J7-Q3): the selected own units, two or more, go
	 * in formation with their front on that line (its middle the target, facing away from the group; the user's 1st
	 * trial: the default width, or with Ctrl, bWidth, the line's length); Shift (bQueue): after their current move. A
	 * press on a source or one of the player's sites, a single unit or a building's selection: a right click at Start
	 * (OrderAt).
	 */
	void OrderLineAt(const FVector2D& Start, const FVector2D& End, bool bWidth = false, bool bQueue = false);
	/** Ctrl held (the user's 1st trial of J7a.4): a right-button drag sets the front's width too. */
	bool IsOrderWidthHeld() const;
	/**
	 * The right button held and dragged past a few pixels with two or more own units selected (J7a.4): the front line
	 * on the ground, for its preview (the local player only).
	 */
	bool GetOrderLine(FVector& OutStart, FVector& OutEnd) const;
	/** Selects a building, or nothing (null). */
	void SetSelection(AHOLBuilding* Building);
	/**
	 * Selects several of the player's own buildings (an F key, D30): one alone is selected as SetSelection does; several
	 * make a group, GetSelection() then null.
	 */
	void SetBuildingSelection(TArray<AHOLBuilding*> Buildings);
	/** The selected buildings: the one of GetSelection(), or a group's (the player's own), or none. */
	void GetSelectedBuildings(TArray<AHOLBuilding*>& OutBuildings) const;
	/** Several of the player's buildings are selected together (an F key). */
	bool HasBuildingGroup() const { return !SelectedBuildings.IsEmpty(); }
	/**
	 * A group's subgroups (the user's 2nd trial of J6a.5, HOLCommandGrid::SplitSubgroups): « Tous », then one per type in
	 * the group's order, each main centre alone; indices in GetSelectedBuildings' order. Empty without a group.
	 */
	void GetSubgroups(TArray<FHOLSubgroup>& OutSubgroups) const;
	/** The subgroup Tab made active (0: « Tous », a new group's), whose cells the grid shows; false without a group. */
	bool GetActiveSubgroup(FHOLSubgroup& OutSubgroup) const;
	/**
	 * Tab (AoE4's way): the next subgroup of the group, back to « Tous » after the last one; the same through a selection
	 * of units of several types (GetUnitSubgroups); nothing else.
	 */
	void CycleSubgroup();
	/**
	 * The subgroups of the player's own selected units (the user's trial of J7b), when they are of several types: « Tous »,
	 * then one per type, the soldiers first, the Peasants last (each by name); OutUnits (optional): their ids, the indices
	 * of the subgroups' members. Empty for one type, or no own unit.
	 */
	void GetUnitSubgroups(TArray<FHOLSubgroup>& OutSubgroups, TArray<uint32>* OutUnits = nullptr) const;
	/** The units' subgroup Tab made active (« Tous » for a new selection); false without unit subgroups. */
	bool GetActiveUnitSubgroup(FHOLSubgroup& OutSubgroup) const;
	/** Whether a building of the group is in its active subgroup (its frame drawn brighter); true outside a group. */
	bool IsInActiveSubgroup(const AHOLBuilding* Building) const;
	/** "All (7)", "House x6", "MainCentre", "Peasant x3": the active subgroup, for the logs; empty without one. */
	FString DescribeSubgroup() const;
	/**
	 * The buildings the grid's commands go to: the player's own building selected alone, or the active subgroup's (the
	 * whole group for « Tous »).
	 */
	void GetCommandBuildings(TArray<AHOLBuilding*>& OutBuildings) const;
	/**
	 * Selects units (their identifiers), or nothing (empty), on the subgroup of type ActiveType (« Tous » by default; a
	 * type none of them has reads as « Tous », GetActiveUnitSubgroup).
	 */
	void SetUnitSelection(TArray<uint32> UnitIds, FName ActiveType = NAME_None);
	/** Selects a standing resource source (its index in UHOLSourceSubsystem), or nothing (INDEX_NONE). */
	void SetSourceSelection(int32 SourceIndex);
	AHOLBuilding* GetSelection() const { return Selection.Get(); }
	const TArray<uint32>& GetSelectedUnits() const { return SelectedUnits; }
	/** The selected resource source, or INDEX_NONE (J5b, D298). */
	int32 GetSelectedSource() const { return SelectedSource; }

	/**
	 * The player's idle workers known here (J5b, D307): its own units that gather, standing with nothing to do, in
	 * increasing identifiers; read again four times a second.
	 */
	const TArray<uint32>& GetIdleWorkers() const { return IdleWorkers; }
	/** The "." key or a click on the HUD's counter (D30): the next idle worker selected alone, the camera above it. */
	void SelectNextIdleWorker();
	/** The box the player is drawing, in viewport fractions; false when none (J4.6 draws it). */
	bool GetSelectionBox(FVector2D& OutMin, FVector2D& OutMax) const;
	/** "MainCentre of slot 3 (own)", "none": for the logs of the scripted checks. */
	FString DescribeBuilding(const AHOLBuilding* Building) const;
	/**
	 * The building as DescribeBuilding, "3 buildings (own): MainCentre x1, House x2", "Peasant #12 of slot 3 (own)", "4 units
	 * (own): Peasant x4", "source 12 GoldVein (2500 left)" or "none".
	 */
	FString DescribeSelection() const;

	/** The selection changed (on this machine only, D262). For the HUD. */
	DECLARE_MULTICAST_DELEGATE(FOnSelectionChanged);
	FOnSelectionChanged OnSelectionChanged;
	/** The player gave an order on the ground (units or rally point): the HUD marks the point briefly (J4.6). */
	DECLARE_MULTICAST_DELEGATE_OneParam(FOnOrderGiven, const FVector& /*Point*/);
	FOnOrderGiven OnOrderGiven;
	/** An attack order (J7b.3): the target's place marked as an order's point, in red. */
	FOnOrderGiven OnAttackOrderGiven;

	AHOLPlayerState* GetHOLPlayerState() const;
	/** The selected building if it is the player's own, else null: only the owner gives it orders. */
	AHOLBuilding* GetOwnSelection() const;
	/** CELEBORN-1308: the selection is ONE own wall (finished or ghost): its grid is the builders' one cut to the Gate case (the wall becomes a gate, RequestGateOnWall), plus its Cancel cell. */
	bool IsOwnWallSelected() const;

	/** Number of cells of the command grid (D30: A Z E R / Q S D F / W X C V). */
	static constexpr int32 NumGridCells = HOLCommandGrid::NumCells;
	/**
	 * Unit type a cell of the grid produces at the selected building (its own), or None: the building's Produces
	 * list, in order, fills the cells.
	 */
	FName GetGridCellUnitType(int32 Cell) const;
	/**
	 * What each cell of the grid does with the selection (D30, D281, D313): the selected building's production, or its
	 * « Annuler » when it is one of the player's sites; a group of buildings, the cells of its active subgroup's buildings
	 * merged (HOLCommandGrid::MergeCommands: in « Tous », a key two of them use goes to the main centre, then to the
	 * group's order; a subgroup of one site alone has its « Annuler »); with builders (Peasants) selected, the buildings
	 * they build, directly on A, Z, E; NumGridCells commands.
	 */
	void GetGridCommands(TArray<FHOLGridCommand>& OutCommands) const;
	/**
	 * The building (of the player's own, finished) that would take a unit of TypeName: the selected one, or, of the
	 * active subgroup, the next one of an even spread (HOLCommandGrid::PickEvenly); null when none produces it or every
	 * queue is full. With bOutAny, whether one of them produces it at all.
	 */
	AHOLBuilding* FindProductionBuilding(FName TypeName, bool* bOutAny = nullptr) const;
	/**
	 * What the rules tell of researching Technology at the building of the selection that takes it (T4): the facts of this player as
	 * this machine knows them (the tier, the hero level, his technologies, the research queued anywhere, his stock) are gathered here
	 * (GatherResearchFacts), the verdict (soon / no producer / queues full / the rule's refusals) is the script's
	 * (HOLCommandGridAction::DecideCosted through UHOLGridActionBridge, G-5b rest, D839); None when the server would take it.
	 * The grid greys the cell and the click says why from this.
	 */
	FHOLCommandFeedback GetResearchFeedback(FName Technology) const;
	/** The facts the script's verdict on a technology needs; returns the building of the selection that would take it (null: none, or every queue full). */
	AHOLBuilding* GatherResearchFacts(FName Technology, struct FHOLGridCostFactsIn& OutFacts) const;
	/**
	 * A cell of the grid, by its key or a click on the HUD: asks the server to produce its unit type, starts the
	 * placement of its building (D313), or asks the server to cancel the selected site (D311). What does not go
	 * through (not enough resources, queue full) or waits (population full) is told (OnCommandFeedback).
	 */
	void ActivateGridCell(int32 Cell);
	/**
	 * The orders' panel left of the grid (the user's choice of 2026-10-21, AoE4's places): with own units selected and no
	 * building, Q attack-move (soldiers among them), S stop, V hold; NumGridCells commands.
	 */
	void GetOrderCommands(TArray<FHOLGridCommand>& OutCommands) const;
	/** A cell of the orders' panel, by its key or a click on the HUD. */
	void ActivateOrderCell(int32 Cell);
	/**
	 * A key of the grid (A Z E R / Q S D F / W X C V, HOLCommandGrid::PressKey): to the grid on the right (production),
	 * the builders' age panels (A Z E R choose an age, then all 12 keys start its buildings' ghosts) or the orders' panel.
	 */
	void PressGridKey(int32 Cell);
	/** A click on the builders' panel of Age: its header (Cell INDEX_NONE) or its building at Cell (HOLCommandGrid::ClickAge). */
	void ClickAge(int32 Age, int32 Cell);
	/** The age chosen to the keys (0 to 3; INDEX_NONE: none), kept until its ghost is placed or cancelled. */
	int32 GetChosenAge() const { return ChosenAge; }
	/** The context of the selected units (no building): builders, soldiers, what they build, the age reached (HOLCommandGrid). */
	void GetUnitsContext(FHOLGridContext& OutContext) const;

	/** A command did not go through as asked (D313): the HUD shows a short message above the grid. */
	DECLARE_MULTICAST_DELEGATE_OneParam(FOnCommandFeedback, const FHOLCommandFeedback& /*Feedback*/);
	FOnCommandFeedback OnCommandFeedback;

	/**
	 * The F1, F2, F3 keys (D30, the user's trial of J6a.5): all the player's buildings of Category selected (finished,
	 * under construction and its ghosts, HOLCommandGrid::IsSelectedByCategory), in the order of their cycle (the centre,
	 * then by type), « Tous » active, the camera where it is; pressed again while that selection stays, the camera goes to
	 * the next one (HOLCommandGrid::NextInCycle), the active subgroup kept. None: a short message.
	 */
	void SelectBuildingCategory(EHOLBuildingCategory Category);

	/**
	 * Control groups (D30, J7a.5), 1 to 9 and 0, kept on this machine only, as the selection they come from (D262): the
	 * server needs none, every order still names its units. A group holds the player's own units (identifiers, D223) or
	 * its own buildings, one kind at a time, as the selection; dead units and buildings gone drop out when it is read.
	 */
	static constexpr int32 NumControlGroups = 10;
	/**
	 * The digit: the group replaces the selection; pressed again within ControlGroupDoublePress seconds, the camera goes
	 * to its centroid as well (F1's camera move). An empty group changes nothing.
	 */
	void SelectControlGroup(int32 Group);
	/**
	 * Shift + digit: the group made of the selection's own units (or buildings) when empty, otherwise the selection added
	 * to it; another kind than the group's replaces it. Ctrl + digit alone does nothing (the user's trial of J7a.5).
	 */
	void AddToControlGroup(int32 Group);
	/** Ctrl + Shift + digit: the selection's own units and buildings leave the group. */
	void RemoveFromControlGroup(int32 Group);
	/** The group's members still here: units (identifiers) and buildings; false when it is empty. */
	bool GetControlGroup(int32 Group, TArray<uint32>& OutUnits, TArray<AHOLBuilding*>& OutBuildings) const;
	/** Ctrl + A (D30): all the player's soldiers known here (every unit type but the Peasant), no building. */
	void SelectArmy();
	/**
	 * F4 (D30, J8a-Q4): the player's hero alone (a unit of the Hero armour category, alive: a dying one is left out), the
	 * camera where it is; pressed again while he alone is selected, the camera on him. No hero: nothing changes.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Hero")
	void SelectHero();
	/** Two presses of a group's key this close (s, real time): the camera goes to the group. */
	static constexpr double ControlGroupDoublePress = 0.3;
	/** The group last selected (its key, a click on its slot or the command), INDEX_NONE before any, and when (real time). */
	int32 GetLastSelectedGroup(double& OutTime) const { OutTime = LastGroupSelectTime; return LastSelectedGroup; }

	/**
	 * Placement mode (J6a.3, D311) for a type the builders build (the Peasant's grid of J6a.5 starts it; a development
	 * command meanwhile): the ghost follows the cursor until a click places it or Escape / a right click ends it.
	 */
	void BeginPlacement(FName TypeName);
	void EndPlacement();
	bool IsPlacing() const { return !PlacementType.IsNone(); }
	FName GetPlacementType() const { return PlacementType; }
	/**
	 * A left click in placement mode: places the ghost's building if it is green, staying in the mode with bKeep (Shift,
	 * several foundations in a row) or leaving it; nothing on a red ghost.
	 */
	void ClickPlacement(bool bKeep);
	/** The ghost to draw: its type, footprint, ground height and colour; false when none is shown. */
	bool GetPlacementGhost(FName& OutType, FBox2D& OutFootprint, double& OutGroundZ, bool& bOutValid) const;
	/** D1044 (CELEBORN-1746): the yaw the placement ghost is turned by around its centre (a gate on a wall that is not straight); 0 for every other ghost (its footprint lies along the grid). */
	float GetPlacementGhostYaw() const { return GhostDrawYaw; }
	/**
	 * Whether this machine sees a foundation of TypeName on Footprint as possible (the ghost's colour): the rules of
	 * UHOLConstructionSubsystem::CheckPlacement, then the stock; OutReason says why not ("" when possible).
	 */
	bool CheckPlacementHere(FName TypeName, const FBox2D& Footprint, FString& OutReason, FHOLCommandFeedback* OutFeedback = nullptr, float Yaw = 0.f) const;
	/**
	 * Asks the server to place a foundation of TypeName around a ground point (snapped to the tiles); it checks everything
	 * again. The player's selected units are sent to build it (J6a.4), at the end of their queue with bQueue (Shift).
	 */
	void RequestPlaceBuilding(FName TypeName, const FVector& Point, bool bQueue = false);
	/** F4 drag: the press, then the release, of a wall type (HOLWallLine::WallTypes, empty until F5) lays the line's cells (ServerPlaceWallLine); the cells shown meanwhile come from the script rule through UHOLWallLineBridge. */
	void RequestPlaceWallLine(FName TypeName, const FVector& Start, const FVector& End, bool bQueue = false);
	/** CELEBORN-1240: a click on a wall of the seat (finished or ghost) turns it into a gate when there is room (ServerGateOnWall, the rule HOLWallLine::GateOnWallClick). */
	void RequestGateOnWall(const FVector& Click, bool bQueue = false);
	bool IsWallDragging() const { return bWallDragging; }
	const TArray<FIntPoint>& GetWallDragCells() const { return WallDragCells; }
	double GetWallDragTile() const { return WallDragTile; }
	/** F4 drag, read by script (the ghost drawer, Script\Buildings\HOLWallGhostDrawer.as): true while a wall line is dragged, with the press point, the cursor ground point and the tile size. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Construction")
	bool GetWallDragView(FVector& OutStart, FVector& OutEnd, double& OutTile) const;
	/** Asks the server to have units build (help) one of the player's sites not finished (J6a.4, D312); bQueue: Shift. */
	void RequestBuildUnits(TConstArrayView<uint32> UnitIds, AHOLBuilding* Building, bool bQueue = false);
	/**
	 * Asks the server to have units unload at one of the player's finished buildings taking deliveries (D485, EtapeDefini L):
	 * it sorts them (it alone knows each load): the carriers of a resource it takes unload there, the others walk to Point.
	 */
	void RequestDropOffUnits(TConstArrayView<uint32> UnitIds, AHOLBuilding* Building, const FVector& Point, bool bQueue = false);
	/** F7 lot 4b: asks the server to put UnitIds in Building, one of the player's own finished buildings with places (HOLPlayerOrders::Garrison). */
	void RequestGarrisonUnits(TConstArrayView<uint32> UnitIds, AHOLBuilding* Building);
	/** F7 lot 4a: asks the server to take every occupant out of Building (HOLPlayerOrders::UngarrisonAll), for the coming button (Retours/Q-garrison-ui.md Q1). */
	void RequestUngarrisonAll(AHOLBuilding* Building);
	/** F7 lot 4a: asks the server to take this one unit out of the building it is garrisoned in (HOLPlayerOrders::UngarrisonUnit), for the frame's portrait click. */
	void RequestUngarrisonUnit(uint32 UnitId);
	/** Asks the server to cancel one of the player's buildings not yet finished (refunded, D311). */
	void RequestCancelBuilding(AHOLBuilding* Building);

	/** Asks the server to queue one unit of TypeName at the selected building (its own). */
	void RequestProduction(FName TypeName);
	/** Asks the server to cancel the item at Index of the selected building's queue (its own). */
	void RequestCancelProduction(int32 Index);
	/**
	 * M4c/M5 (Market, GDD 5.5): asks the server to trade Lots lots (100 goods each) of Resource (0 food, 1 wood, 2 stone) at the
	 * selected Market (its own, finished): sold for gold, or bought with gold when bBuy. The server prices it at the common book.
	 */
	void RequestMarketTrade(int32 Resource, int32 Lots, bool bBuy);
	/** D372: asks the server to give Amount of Resource (0 food, 1 wood, 2 stone, 3 gold) to the player at slot Receiver, from the selected Market (its own, finished); taxed. */
	void RequestTribute(int32 Receiver, int32 Resource, int32 Amount);
	/**
	 * D387 (the Diplomacy panel): the same tribute without selecting anything: the player's own finished Market is found here (the panel's
	 * button asks for it); no Market, nothing. Amount of Resource (0 food, 1 wood, 2 stone, 3 gold) to the player at Receiver, taxed.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Diplomacy")
	void RequestPanelTribute(int32 Receiver, int32 Resource, int32 Amount);
	/**
	 * Asks the server to move units to a ground point, as one group (J4, D288); it moves only the player's own. bQueue
	 * (Shift, the user's 1st trial of J7a.4): after their current move.
	 */
	void RequestMoveUnits(TConstArrayView<uint32> UnitIds, const FVector& Target, bool bQueue = false);
	/**
	 * GLORFINDEL-0947 (prio:215): the Follow step of a pure client (Script/Orders/HOLFollowOrders.as) sends its Move / Attack to the server through the same RPC route as the
	 * Request* above, but WITHOUT their Follow hook (NativeManualOrder: a step is not a manual order) and without the attack ping. Never queued in the local subsystem.
	 */
	void SendFollowMove(TConstArrayView<uint32> UnitIds, const FVector& Target);
	void SendFollowAttack(TConstArrayView<uint32> UnitIds, uint32 TargetUnitId);
	/** D846: a right-button drag (the two ends of the front line): a Request like the others (it was a direct RPC call), so the route, the cvar and the measure reach it. */
	void RequestMoveUnitsInLine(TConstArrayView<uint32> UnitIds, const FVector& Start, const FVector& End, bool bWidth, bool bQueue = false);
	/** Asks the server to have units attack an enemy unit (J7b.3, a right click on it); it checks the units and the target. */
	void RequestAttackUnit(TConstArrayView<uint32> UnitIds, uint32 TargetUnitId, bool bQueue = false);
	/**
	 * Q-chapelle-moine = A, the heal order (a right click on an ally with a Monk selected): the units walk to the ally, and the ones that
	 * heal (a HealRate) heal it first, whatever is nearer (UHOLHealProcessor::OrderHeal); the others only walk there.
	 */
	void RequestHealUnit(TConstArrayView<uint32> UnitIds, uint32 TargetUnitId, bool bQueue = false);
	/**
	 * Asks the server to have units strike an enemy building (D345.2b, a right click on it); it checks the units and the building.
	 * bQueue (Shift, D345): at the end of each unit's queue, as an attack on a unit.
	 */
	void RequestAttackBuilding(TConstArrayView<uint32> UnitIds, AHOLBuilding* Building, bool bQueue = false);
	/** Asks the server for an attack-move of units to a ground point (J7b.3), as one group. */
	void RequestAttackMove(TConstArrayView<uint32> UnitIds, const FVector& Target, bool bQueue = false);
	/** Asks the server to stop units (J7b.3), or to stop them holding their position (bHold). */
	void RequestStopUnits(TConstArrayView<uint32> UnitIds, bool bHold);
	/** Asks the server for the Mount / Dismount button on units (Palier3InProgress.md G6 d): the engines among them toggle. */
	void RequestToggleDeploy(TConstArrayView<uint32> UnitIds);
	/**
	 * Attack-move mode (J7b.3, the grid's A): the next left click on the ground sends the selected soldiers there (Shift:
	 * queued); a right click or Escape leaves it.
	 */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|GridAction")
	bool IsAttackMoveArmed() const { return FactionAimIndex == GridAttackMoveMode; }
	/**
	 * The grid's armed modes as the script numbers them (HOLCommandGridAction::GetAimAttackMove / GetAimBanner, Script\Player\HOLCommandGridAction.as;
	 * a change there is made here too). The grid arms them through SetArmedMode (G-5a); Script/Tests/HOLControllerArmedMode_Test.as checks them through the script's own GetAim* numbers.
	 */
	static constexpr int32 GridAttackMoveMode = 100;
	static constexpr int32 GridBannerMode = 101;
	/** The patrol's armed mode (HOLCommandGridAction::GetAimPatrol, F on the grid, prio:219): its legs are attack-moves, so it waits for its point with the attack cross too. */
	static constexpr int32 GridPatrolMode = 104;
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|GridAction")
	bool IsPatrolArmed() const { return FactionAimIndex == GridPatrolMode; }
	/** The cursor this controller wants (PlayerTick applies it): the red attack cross while the attack-move or the patrol waits for its point, else the arrow (A.2). */
	EMouseCursor::Type GetWantedMouseCursor() const;
	/** GetWantedMouseCursor as EMouseCursor's number, for the script's tests (compare with HOLCommandGridRead::GetCursorCrosshairs / GetCursorDefault). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|GridAction")
	int32 GetWantedMouseCursorIndex() const { return static_cast<int32>(GetWantedMouseCursor()); }
	/** The attack-move of the mode at a viewport point (a left click, or hol.Select.AttackMove). */
	void AttackMoveAt(const FVector2D& ViewportFraction, bool bQueue);
	/** Scripted checks: a real left click at a viewport point, as the input's press and release (hol.Select.LeftClickGround). */
	void ScriptLeftClick(const FVector2D& ViewportFraction);
	/** Scripted checks: a real right click at a viewport point, as the input's press and release (hol.Select.RightClickGround). */
	void ScriptRightClickAt(const FVector2D& ViewportFraction, bool bShiftHeld = false);
	/**
	 * Banner aiming (J8c.4, the grid's Z with the hero commanded): the next left click on the ground plants it there (the
	 * server checks the reach); a right click or Escape leaves it.
	 */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|GridAction")
	bool IsBannerArmed() const { return FactionAimIndex == GridBannerMode; }
	/**
	 * Faction power aiming (D839, GALADRIEL-1120f): the aim of the faction power Index (-1: none). While it is armed a left click on
	 * the ground never selects: it is kept for the script (ConsumeFactionAimClick), which casts or cancels. Escape, a right click
	 * and any other order arming (banner, attack-move, placement) leave it. RangeCm: the reach drawn around the hero.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Faction")
	void SetFactionAim(int32 Index, double RangeCm);
	/** The faction power being aimed (-1: none). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Faction")
	int32 GetFactionAim() const;
	/** The reach given to the last SetFactionAim (cm), drawn by the selection markers while the aim is armed. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Faction")
	double GetFactionAimRangeCm() const;
	/** The ground click the aim kept (point and aimed power); true once, then it is emptied. The aim itself stays armed. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Faction")
	bool ConsumeFactionAimClick(FVector& OutPoint, int32& OutIndex);
	/**
	 * G-4 (ELROND-1125ma): the ONE armed mode ("then a click on the ground") as the script names it; it is the faction aim above under a
	 * general name (no second field). Mode >= 0 arms it (the script picks the number, faction powers keep 0..), -1 leaves it. UnitId: the
	 * unit that will cast (the Monk of the Seal), 0 none. Escape, a right click, the spectator and any other mode's arming leave it.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|GridAction")
	void SetArmedMode(int32 Mode, double RangeCm, int32 UnitId);
	/** The armed mode (-1: none). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|GridAction")
	int32 GetArmedMode() const;
	/** The unit given to the last SetArmedMode (0: none). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|GridAction")
	int32 GetArmedUnitId() const;
	/** The ground click the armed mode kept (point and mode); true once, then emptied (ConsumeFactionAimClick). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|GridAction")
	bool ConsumeArmedClick(FVector& OutPoint, int32& OutMode);
	/** Scripted checks: the Escape key (HandleDeselect), and a right click press (HandleOrder). Callable from the script's tests (CLAUDE-1125s). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|GridAction")
	void ScriptEscape();
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|GridAction")
	void ScriptRightClick();
	/** The player's own hero among the units commanded (the active subgroup's, J8c.4); 0 when he is not. */
	uint32 GetCommandHero() const;
	/** The ground point under the cursor (the test cursor when set): the banner's aim draws its aura there (J8c.4). */
	bool GetCursorGroundPoint(FVector& OutPoint) const;
	/** The selected units that are the player's own (an order moves only them). */
	TArray<uint32> GetOwnSelectedUnits() const;
	/** The player's own soldiers among the selection (every type but those that gather). */
	TArray<uint32> GetOwnSelectedSoldiers() const;
	/**
	 * The player's own selected units the grid's commands go to (the user's trial of J7b): those of the active unit
	 * subgroup (Tab), all of them for « Tous » or a selection of one type.
	 */
	TArray<uint32> GetCommandUnits() const;
	/**
	 * D869b: the selected engine that is deploying (1) or packing (3): its phase and its bar (permille, HOLDeploy::ProgressPermille), from the LOCAL
	 * time since this phase was first seen (the client receives the phase only, not the elapsed time). False when none is changing state.
	 */
	bool GetDeployProgress(int32& OutPhase, int32& OutPermille) const;
	mutable HOLDeploy::FWatch DeployWatch; // the clock of the change of state shown on the D cell (starts at the order)
	/**
	 * Asks the server to have units gather a resource source (J5, D298); it sends only the player's own. bQueue (Shift): at
	 * the end of their queue, after their sites (the user's trial of J6a.4).
	 */
	void RequestGatherUnits(TConstArrayView<uint32> UnitIds, int32 SourceIndex, bool bQueue = false);
	/**
	 * Asks the server to put the selected building's rally point (own) at a ground point, on a resource source (J5) when
	 * SourceIndex is one, on one of the player's sites not finished when Site is one (the units born there build it, the
	 * user's trial of J6a.4), or to clear it (on the building).
	 */
	void RequestRallyPoint(const FVector& Point, int32 SourceIndex = INDEX_NONE, AHOLBuilding* Site = nullptr, bool bQueue = false);
	/** D846: the rally point of ONE given building (the group's salve calls it for each producing building: one RPC each, as before); RequestRallyPoint is it for the selected one. */
	void RequestSetRallyPointOf(AHOLBuilding* Building, const FVector& Point, int32 SourceIndex = INDEX_NONE, AHOLBuilding* Site = nullptr, bool bQueue = false);

	/**
	 * Development cheats for the trials (hol.Cheat.*; never in a Shipping build: no command registers them and the
	 * server refuses them). Resources added to the player's stock (never below 0), instant production for every
	 * player, places added to the player's population cap (still 175 at most, D03), every unit walking Scale times as
	 * fast (hol.Units.SpeedScale, for every player), every gatherer gathering Scale times as fast (hol.Gather.SpeedScale,
	 * for every player).
	 */
	/** The engine's ServerExec (any console command on the server): a cheat, refused as the others (R3.5). */
	virtual void ServerExecRPC_Implementation(const FString& Msg) override;

	void RequestCheatResources(const FHOLResources& Amount);
	void RequestCheatFastBuild(bool bOn);
	void RequestCheatPopulation(int32 Places);
	/** T6, scenarios: the local player has Technology researched at once, free, its building or not (hol.Cheat.Technology). */
	void RequestCheatTechnology(FName Technology);
	/** G0 (D710), scenarios: forces the tier of Slot (-1: the local player's, -2: every slot) to Tier (0 to 3; below 0 lifts it), the hero's level untouched (hol.Cheat.Tier). */
	void RequestCheatTier(int32 Tier, int32 Slot);
	void RequestCheatUnitSpeed(float Scale);
	void RequestCheatGatherSpeed(float Scale);
	/** Q-chapelle-moine, scenarios: every living unit of the local player, but the King, is wounded to Percent of its maximum health (hol.Cheat.Wound). */
	void RequestCheatWound(int32 Percent);
	/** GLORFINDEL-V4B, scenarios (hol.Cheat.KillSelected): every unit of the current selection, any owner, dies at once. Solo and listen host only (the simulation lives there). */
	void DoCheatKillSelected();
	/**
	 * D345.2a, until the units attack buildings: Amount of damage of AttackType (EHOLAttackType as a byte) on the building
	 * nearest Point on the server (any player's), its armour taken off; destroyed at 0 (hol.Cheat.DamageNear, DamageSelected).
	 */
	void RequestCheatDamageBuilding(const FVector& Point, int32 Amount, uint8 AttackType);
	/** D345.2b, scenarios: a finished building of TypeName for Slot, on the tile grid around Point (hol.Cheat.SpawnBuilding). */
	void RequestCheatSpawnBuilding(FName TypeName, int32 Slot, const FVector& Point);
	/** V1.1: any slot loses at once, an AI's too (hol.Victory.Defeat), as a surrender would but with the reason Cheat. */
	void RequestCheatDefeat(int32 Slot);
	/** V2.1: the slot's main forum at 0 health by the path of damage (hol.Victory.FallForum): a fall, a life less. */
	void RequestCheatFallForum(int32 Slot);
	/** V2.1: the slot's main forum leaves its phase at once, ruin -> rebuilding -> rebuilt (hol.Victory.SkipRuin). */
	void RequestCheatSkipForum(int32 Slot);
	/** V3.1: who stands in the zone of the slot's forum down, fixed until off (hol.Victory.HoldPresence). */
	void RequestCheatHoldPresence(int32 Slot, bool bOff, bool bAttackers, bool bDefenders, int32 AttackerSlot);

	/**
	 * D356: the player gives up, an immediate defeat (hol.Victory.Surrender until the in-game menu of V1.3). The server
	 * defeats the player's own slot only, not already defeated, the match not over.
	 */
	void RequestSurrender();

	/**
	 * J8a.4: the player buys its dead hero's return (hol.Hero.Return until the button of the interface). The order goes
	 * through the order queue; at the next step the server prices it (HOLHeroReturn::PriceAt at that step), takes the gold
	 * and has the hero born by its forum, or refuses it with nothing taken (Script/Hero/HOLHeroReturnRule.as).
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Hero")
	void RequestReturnHero();

	/**
	 * J8c.3: the player casts its hero's Ability (the cry; the banner on Location, cm). The order goes through the order
	 * queue; at the next step the server checks it (alive, level, cool-down, the banner's reach: HOLHeroAbility) and casts
	 * it, or refuses it. The aura (passive) is never sent.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Hero")
	void RequestHeroAbility(EHOLHeroAbility Ability, FVector Location);
	/** L4: the grid's button of the necrotic rage: the units named, the server keeps the player's own Damned Warriors (the script RPC actor's ServerCastRage). */
	void RequestCastRage(TConstArrayView<uint32> UnitIds);
	/** S1-d (D862): the Monk's unit ability from the grid: the script RPC actor's ServerCastUnitAbility(AbilityId, UnitId, Point). Nothing for a spectator or unit 0. */
	void RequestCastUnitAbility(int32 AbilityId, uint32 UnitId, const FVector& Point);
	/** CELEBORN-0935 (D1089): the Damned Lord's Great Harvest from the grid: the script RPC actor's ServerCastGreatHarvest(LordUnitId). Nothing for a spectator or unit 0. */
	void RequestCastGreatHarvest(uint32 LordUnitId);

	/**
	 * T3: the player takes the talent of Family (0 Guardian, 1 Captain, 2 Champion for the Dawn Order) in the next row of its hero.
	 * The order goes through the order queue; at the next step the server checks it (HOLHeroTalent::CanPick) and writes it, or refuses it.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Hero")
	void RequestHeroTalent(int32 Family);

	/**
	 * D4: the player's hero challenges the hero of TargetSlot to a duel (GDD 10.1). Through the order queue; at the next step the
	 * server has the duel book check the conditions (HOLDuel::CanChallenge) and makes the challenge, or refuses it.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Duel")
	void RequestDuelChallenge(int32 TargetSlot);

	/** D4: the player answers the challenge waiting for his hero: accepted or refused (D80: final; the silence counts as a refusal). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Duel")
	void RequestDuelAnswer(bool bAccept);

	/**
	 * D5 (DiplomacyInProgress.md, D369): the player says Stance (HOLDiplomacy::Enemy 0 / Neutral 1 / Ally 2) toward the player at TargetSlot.
	 * Through the order queue; at the next step the server has HOLDiplomacy::SetStance decide (Diplomacy mode only), stores it, tells all.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Diplomacy")
	void RequestStance(int32 TargetSlot, int32 Stance);

	/** SG2 (D386): the player places a map signal of Kind (HOLSignal: 0 neutral, 1 attack... 5 scout) at Location. */
	void RequestSignal(int32 Kind, const FVector& Location);

	/** SG2: the signals this seat received so far. */
	int32 GetNumReceivedSignals() const { return NumReceivedSignals; }
	/** A4 (D385): the player sends Text on Channel (HOLChat: 0 All, 1 Allies, 2 Private to TargetSlot); the server decides who reads it. */
	void RequestChat(int32 Channel, const FString& Text, int32 TargetSlot);

	/** A4: the chat messages this seat received so far (hol.Chat.Report). */
	int32 GetNumReceivedChats() const { return NumReceivedChats; }

	/** SG3: the received signals still alive (hol.Signal.IconSeconds), for the minimap's icons (HOLGameScreenScript). */
	UFUNCTION(BlueprintCallable, Category = "Signals")
	TArray<FHOLReceivedSignal> GetActiveSignals() const;
	/** SG3: what the script RPC actor's ClientReceiveSignal does on this machine, through its bridge (keeps the signal for the minimap and the ground mark, D825; its thread line). */
	void ReceiveSignal(int32 Sender, int32 Kind, const FVector& Location);

	/** A4: a chat message this seat reads (the script RPC actor's ClientReceiveChat, through its bridge): its line in the thread (AHOLGameState::NoteChatReceived). */
	void ReceiveChat(int32 SenderSlot, int32 Channel, const FString& Text);

private:
	/** SG3: the received signals (ReceiveSignal), faded by HOLSignalInput::Expire. */
	TArray<FHOLReceivedSignal> ReceivedSignals;
	/** SG3: an Alt + click pressed (resolved at the release: brief = neutral, a drag = the wheel's kind). */
	bool bSignalPressed = false;
	FVector2D SignalPressFraction = FVector2D::ZeroVector;

public:

	/** SP2 (GDD 13, D07): the player starts the unlock of Option (0, 1, or 2 for the Templars) at Tier at his Forum; the server decides. */
	void RequestSpecialization(int32 Tier, int32 Option);

	/** The Follow bridge of this controller (UHOLFollowBridge::GetFor creates it from the script class): an instance owned by the controller, never the CDO (GLORFINDEL-1122a). */
	UPROPERTY(Transient)
	TObjectPtr<UHOLFollowBridge> FollowBridge;

	/** SP2: the player cancels his running unlock (the option is free again, its delay starts over). */
	void RequestCancelSpecialization();

	/** D5 (D371): the player lets the player at TargetSlot see what he sees (bShare), or stops (allies only; the server checks it). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Diplomacy")
	void RequestShareVision(int32 TargetSlot, bool bShare);

	/** D356: Escape with nothing to undo asks the interface to open the in-game menu (on this machine only). */
	DECLARE_MULTICAST_DELEGATE(FOnGameMenuRequested);
	FOnGameMenuRequested OnGameMenuRequested;
	/** The interface says when its in-game menu opens or closes (D356: Escape then closes it). */
	void SetGameMenuOpen(bool bOpen) { bGameMenuOpen = bOpen; }
	bool IsGameMenuOpen() const { return bGameMenuOpen; }
	/**
	 * D357: the player's slot is defeated, or he joined without a slot (R3.2, M6-Q8): he only watches: camera and selection
	 * kept (the units' details), no order, no grid, no placement sent from this machine (the server refuses them anyway, V1.2).
	 */
	bool IsSpectator() const;
	/** Units, a building, a group of buildings or a source selected. */
	bool HasSelection() const;

	/** A « +10 » shown on this machine (J5c.3): the unload, when it arrived, and its line over others at the same place. */
	struct FShownDepositPopup
	{
		FHOLDepositPopup Popup;
		float BornSeconds = 0.f;
		int32 Stack = 0;
	};
	/** Seconds a « +10 » shows (it rises, then fades), and how many show at once at most (the oldest go first). */
	static constexpr float DepositPopupSeconds = 1.2f;
	static constexpr int32 MaxDepositPopups = 30;
	/** The « +10 » of the player's own unloads still showing, oldest first; the HUD draws them. */
	TConstArrayView<FShownDepositPopup> GetDepositPopups() const { return DepositPopups; }

	/**
	 * From the server (or the simulation, in solo): the player's unloads of one step (J5c.3, D298), to this player alone
	 * (a client call reaches the owning connection only). Unreliable: a « +10 » lost is not missed.
	 */
	UFUNCTION(Client, Unreliable)
	void ClientShowDepositPopups(const TArray<FHOLDepositPopup>& Popups);

	/**
	 * C3: asks the server for the match statistics from each player's sample FromSample and from event FromEvent on; the
	 * server answers by ClientReceiveMatchStats, or ClientMatchStatsRefused for a player during the match (M6-Q11).
	 */
	UFUNCTION(Server, Reliable)
	void ServerRequestMatchStats(int32 FromSample, int32 FromEvent);

	/** A chunk of the statistics (MaxSamples a player at most, ~56 bytes a sample): the client merges it and asks for the rest. */
	UFUNCTION(Client, Reliable)
	void ClientReceiveMatchStats(const FHOLMatchStatsChunk& Chunk);

	UFUNCTION(Client, Reliable)
	void ClientMatchStatsRefused();

	/**
	 * F6e.3 (D520, R7): to a player who comes back, the cells his camp explored (run lengths, FHOLVisionMap::GetExploredRuns) and the
	 * buildings it remembers; his client takes them into its own fog (UHOLVisionSubsystem::ReceiveMemory).
	 */
	UFUNCTION(Client, Reliable)
	void ClientReceiveFogMemory(const TArray<uint32>& ExploredRuns, const TArray<FHOLFogGhostNet>& BuildingGhosts);

	/**
	 * P5 (D513): the Pause button of the Escape menu (and hol.Match.Pause / hol.Match.Resume): the server's game state
	 * decides (AHOLGameState::RequestPause, RequestResume), every machine sees the result by replication.
	 */
	// D845: the pause and resume RPCs are in the script RPC actor (HOLRpc::RequestPause / RequestResume, one body in UHOLRpcBridgeLibrary); no C++ RPC here.

	/** P5: the Escape menu's « Pause » and the pause screen's « Reprendre » (the server decides). Logs "Pause: asked by this player". */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Match")
	void RequestPause();
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Match")
	void RequestResume();

	/**
	 * P5 (D513): the match is paused: nothing from this player's keys and mouse, no camera, no selection, no order (the
	 * server refuses the orders too); Escape still opens the menu, the pause screen's « Reprendre » still answers.
	 */
	bool IsInputFrozen() const;

	/** Samples a player in one chunk: 8 players x 20 x ~56 bytes, ~9 KB a reliable call; an hour (360 samples) in 18 chunks. */
	static constexpr int32 MatchStatsChunkSamples = 20;

	/** Swaps the engine's default HUD for the match HUD of the UI module (D281), on the player's machine. */
	virtual void ClientSetHUD_Implementation(TSubclassOf<AHUD> NewHUDClass) override;

	virtual void GetLifetimeReplicatedProps(TArray<FLifetimeProperty>& OutLifetimeProps) const override;

protected:
	virtual void BeginPlay() override;
	virtual void SetupInputComponent() override;
	virtual void PlayerTick(float DeltaTime) override;
	virtual void Tick(float DeltaSeconds) override;

private:
	/** Places the camera above the player's start slot, once its slot has reached this machine. */
	void TryPlaceCamera();
	/** Cursor position in the viewport, 0 to 1 each way; the test cursor (hol.Camera.TestCursor) when set. */
	bool GetCursorFraction(FVector2D& OutFraction) const;
	FVector2D GetEdgeScroll() const;
	void UpdateDrag();
	/** Pixels of a point of the viewport given in fractions. */
	FVector2D ToPixels(const FVector2D& ViewportFraction) const;
	/**
	 * Units known here as drawn on the screen (D288); with bOwnOnly, the player's own only; with bHostileOnly, the units of
	 * other camps only (not an ally's, D.3). Ids match the candidates.
	 */
	void GatherPickCandidates(bool bOwnOnly, TArray<FHOLPickCandidate>& OutCandidates, TArray<uint32>& OutUnitIds, bool bHostileOnly = false) const;
	/**
	 * Every unit known here by its side for the local player (D.1), and the selected units known here with their first
	 * side (OutSelectedSide untouched when none is).
	 */
	void GatherSelectionSides(TMap<uint32, EHOLSelectionSide>& OutSideOf, TArray<uint32>& OutSelected, EHOLSelectionSide& OutSelectedSide) const;
	/** Units that left this machine (dead, out of view of a client) leave the selection, a used-up source too. */
	void PurgeSelection(TConstArrayView<FHOLUnitView> Views);
	/** The player's idle workers among the units known here (Views). */
	void UpdateIdleWorkers(TConstArrayView<FHOLUnitView> Views);
	void BroadcastSelection();
	/** On a client: tells the server which unit the player watches (its own unit selected alone, D303), when it changes. */
	void UpdateWatchedUnit();
	/** On the server: the watched unit's load, sent to the owner when it changed. */
	void SendWatchedLoad();
	UFUNCTION()
	void OnRep_WatchedLoad();

	void HandlePan(const FInputActionValue& Value, FVector2D Direction);
	void HandleZoom(const FInputActionValue& Value);
	void HandleDragStarted();
	void HandleDragCompleted();
	void HandleSelectStarted();
	void HandleSelectCompleted();
	void HandleSelectAdd(bool bHeld);
	void HandleOrder();
	void HandleOrderCompleted();
	void HandleDeselect();
	void HandleNextIdle();
	/** Enter: a test scenario waiting on a waitkey step goes on (HOLTestHooks::PressContinueKey). */
	void HandleContinueKey();
	void HandleCategoryKey(EHOLBuildingCategory Category);
	void HandleHeroKey();
	void HandleSubgroupKey();
	/** The group's buildings as the pure rules read them (their type, a main centre alone). */
	void GetGroupMembers(TConstArrayView<AHOLBuilding*> Group, TArray<FHOLGroupMember>& OutMembers) const;
	/** After the group changed (a building gone, an F key again): the subgroup of that building active again, else « Tous ». */
	void RestoreSubgroup(uint32 FirstKey);
	/** Logs and broadcasts a command's feedback (OnCommandFeedback). */
	void NotifyFeedback(const FHOLCommandFeedback& Feedback);
	void HandleGridKey(const FInputActionValue& Value, int32 Cell);
	/** A control group's digit key (IA_Group_N): Ctrl, Shift or both read here, never the character the layout gives. */
	void HandleGroupKey(const FInputActionValue& Value, int32 Group);
	/** The selection's own units and own buildings (the group keys' source). */
	void GetOwnSelectionForGroup(TArray<uint32>& OutUnits, TArray<AHOLBuilding*>& OutBuildings) const;
	bool IsCtrlHeld() const;
	bool IsShiftHeld() const;
	/** The ghost under the cursor, its colour checked again (placement mode, every frame). */
	void UpdatePlacementGhost();

	// D845: the economy RPCs are in the script RPC actor (Script/Net/HOLRpcPlayer.as); these are the bodies its bridge (friend UHOLRpcBridgeLibrary) calls on the server, no C++ RPC.
	void DoQueueProduction(AHOLBuilding* Building, FName TypeName);

	void DoCancelProduction(AHOLBuilding* Building, int32 Index);

	/** M4c: an exchange at a Market (UHOLProductionSubsystem::ApplyMarketTrade checks the owner, the Market, the lots and the stock). */
	void DoMarketTrade(AHOLBuilding* Building, int32 Resource, int32 Lots, bool bBuy);

	/** D372: a tribute from a Market (UHOLProductionSubsystem::ApplyTribute checks the owner, the Market, the receiver, the resource and the stock). */
	void DoTribute(AHOLBuilding* Building, int32 Receiver, int32 Resource, int32 Amount);

	/** D846: the bodies of the 16 order RPCs (the script RPC actor's bridge calls them); no C++ RPC. */
	void DoMoveUnits(const TArray<uint32>& UnitIds, FVector_NetQuantize Target, bool bQueue);
	void DoAttackUnit(const TArray<uint32>& UnitIds, uint32 TargetUnitId, bool bQueue);
	void DoHealUnit(const TArray<uint32>& UnitIds, uint32 TargetUnitId, bool bQueue);
	void DoAttackBuilding(const TArray<uint32>& UnitIds, AHOLBuilding* Building, bool bQueue);
	void DoAttackMove(const TArray<uint32>& UnitIds, FVector_NetQuantize Target, bool bQueue);
	void DoStopUnits(const TArray<uint32>& UnitIds, bool bHold);
	void DoToggleDeploy(const TArray<uint32>& UnitIds);
	void DoMoveUnitsInLine(const TArray<uint32>& UnitIds, FVector_NetQuantize Start, FVector_NetQuantize End, bool bWidth, bool bQueue);
	void DoGatherUnits(const TArray<uint32>& UnitIds, int32 SourceIndex, bool bQueue);
	void DoPlaceBuilding(FName TypeName, FVector_NetQuantize Point, const TArray<uint32>& UnitIds, bool bQueue, int32 CostPercent = 100, int32 CostCellIndex = 0, float Yaw = 0.f);
	void DoBuildUnits(const TArray<uint32>& UnitIds, AHOLBuilding* Building, bool bQueue);
	void DoDropOffUnits(const TArray<uint32>& UnitIds, AHOLBuilding* Building, FVector_NetQuantize Point, bool bQueue);
	void DoGarrisonUnits(const TArray<uint32>& UnitIds, AHOLBuilding* Building);
	void DoUngarrisonAll(AHOLBuilding* Building);
	void DoUngarrisonUnit(uint32 UnitId);
	void DoCancelBuilding(AHOLBuilding* Building);
	void DoSetRallyPoint(AHOLBuilding* Building, FVector_NetQuantize Point, int32 SourceIndex, AHOLBuilding* Site, bool bQueue);
	/** D845: the RPC is in the script RPC actor; this is the body its bridge calls on the server. */
	void DoWatchUnit(uint32 UnitId);

	/** R3.5 (R-Q7): true, and logged, when this server refuses a client's cheat (FHOLCheatRules); every cheat RPC asks it. */
	bool IsCheatRefused(const TCHAR* What) const;

	/** D845: the RPC is in the script RPC actor; this is the body its bridge (friend UHOLRpcBridgeLibrary) calls on the server. */
	void DoCheatResources(FHOLResources Amount);

	void DoCheatFastBuild(bool bOn);

	void DoCheatPopulation(int32 Places);

	void DoCheatTechnology(FName Technology);

	void DoCheatTier(int32 Tier, int32 Slot);

	/** Cheat (morceau 8, NOT COMPILED): this player's seat starts Option of Tier at once (StartNow, the tier and Forum rules apply) then its unlock ends at once (AdvanceNow). A refused start is reported, nothing forced. */
	void DoCheatSpecialization(int32 Tier, int32 Option);

	void DoCheatUnitSpeed(float Scale);

	void DoCheatGatherSpeed(float Scale);

	void DoCheatWound(int32 Percent);

	void DoCheatDamageBuilding(FVector_NetQuantize Point, int32 Amount, uint8 AttackType);

	void DoCheatSpawnBuilding(FName TypeName, int32 Slot, FVector_NetQuantize Point);

	void DoCheatDefeat(int32 Slot);

	void DoCheatFallForum(int32 Slot);

	void DoCheatSkipForum(int32 Slot);

	void DoCheatHoldPresence(int32 Slot, bool bOff, bool bAttackers, bool bDefenders, int32 AttackerSlot);

	// D845: the surrender RPC is in the script RPC actor; the one body is UHOLRpcBridgeLibrary::Surrender (DefeatSlot), no C++ RPC here.

	/** J8a.4: the player's own slot's hero return, queued (UHOLCommandSubsystem::IssueHeroReturnOrder); no argument to trust. D845: the RPC is in the script RPC actor; this is the body its bridge calls on the server. */
	void DoReturnHero();

	/** J8c.3: the player's own slot's hero ability, queued (UHOLCommandSubsystem::IssueHeroAbilityOrder); the server checks the rest. */
	/** D845: the RPC is in the script RPC actor; this is the body its bridge calls on the server. */
	void DoHeroAbility(EHOLHeroAbility Ability, FVector_NetQuantize Location);

	/** L4: the player's necrotic rage order (UHOLCommandSubsystem::IssueRageOrder); the simulation checks the owner, the type, the health and the cool-down. */
	/** D845: the RPC is in the script RPC actor; this is the body its bridge calls on the server. */
	void DoCastRage(const TArray<uint32>& UnitIds);

	/** T3: the player's own slot's talent pick, queued (UHOLCommandSubsystem::IssueHeroTalentOrder); the server checks the rest. D845: the RPC is in the script RPC actor; this is the body its bridge calls on the server. */
	void DoHeroTalent(int32 Family);

	// D845: the duel challenge / answer RPCs are in the script RPC actor; the one body is UHOLRpcBridgeLibrary::QueueDuelOrder (UHOLCommandSubsystem::IssueDuelOrder), no C++ RPC here.

	/** D5: the player's own slot's shared vision, queued (UHOLCommandSubsystem::IssueDiplomacyOrder); the game state checks the rest. D845: the stance and the vision RPCs are in the script RPC actor (UHOLRpcBridgeLibrary::QueueDiplomacyOrder), no C++ RPC here. */

	/** SG2 (D386): the server's board takes the signal (HOLSignal::Post) and sends it to the seats that see it (HOLSignal::Sees). */
	/** D845: the RPC is in the script RPC actor; this is the body its bridge calls on the server (the relay to the seats stays the Client RPC below). */
	void DoPostSignal(int32 Kind, FVector Location);

	/** SG2: the signals this seat received so far (a test reads it; SG3 draws them). */
	int32 NumReceivedSignals = 0;
	/** A4 (D385, D376, D792): the server's gate (HOLChat::CheckPost: length, rate), then each seat the message reaches (HOLChat::Reaches). */
	/** D845: the RPC is in the script RPC actor; this is the body its bridge calls on the server (the relay to the seats stays the Client RPC below). */
	void DoPostChat(int32 Channel, const FString& Text, int32 TargetSlot);

	/** A4: the chat messages this seat received so far. */
	int32 NumReceivedChats = 0;
	/** A4, server: this player's recent posts (ms of the world's time), the rate of HOLChat::CheckPost. */
	TArray<int32> ChatPostTimesMs;

	/** SP2 (D07, D684): the server's board starts the unlock of Option at Tier for this player's seat (HOLSpecialization::Start). */
	void DoStartSpecialization(int32 Tier, int32 Option);

	/** SP2: the server's board cancels this player's running unlock (HOLSpecialization::Cancel). D845: bodies of the script RPC actor's RPCs, called by its bridge. */
	void DoCancelSpecialization();

	UPROPERTY(Transient)
	TObjectPtr<AHOLRTSCamera> RTSCamera;

	/** What the ground shows of the selection (J4.6), local only like the camera. */
	UPROPERTY(Transient)
	TObjectPtr<AHOLSelectionMarkers> SelectionMarkers;

	/** Sum of the held arrow keys this frame. */
	FVector2D KeyPan = FVector2D::ZeroVector;
	bool bCameraPlaced = false;
	bool bDragging = false;
	/** Ground point under the cursor when the drag began: the drag keeps it under the cursor. */
	FVector DragAnchor = FVector::ZeroVector;

	TWeakObjectPtr<AHOLBuilding> Selection;
	/** Selected units (D223 identifiers), never with a building: several of the player's own, or one of anyone's. */
	TArray<uint32> SelectedUnits;
	/** Selected resource source, never with a building or units; INDEX_NONE: none. */
	int32 SelectedSource = INDEX_NONE;
	/** The interface's in-game menu is open (D356). */
	bool bGameMenuOpen = false;
	TArray<uint32> IdleWorkers;
	/** The idle worker the last "." selected: the next press goes on from it. */
	uint32 LastIdleWorker = 0;
	/** Several of the player's buildings selected together (an F key), never with Selection, units or a source: 2 at least. */
	TArray<TWeakObjectPtr<AHOLBuilding>> SelectedBuildings;
	/**
	 * The last F key (D30): its category, the buildings it selected (unique ids on this machine) and the one the camera
	 * went to last; a press again while they are still the selection goes on from it.
	 */
	TOptional<EHOLBuildingCategory> LastCategory;
	TArray<uint32> LastCategorySelection;
	uint32 LastCategoryBuilding = 0;
	/** The group's active subgroup (Tab), an index of GetSubgroups: 0, « Tous », for a new group. */
	int32 ActiveSubgroup = 0;
	/** The units' active subgroup (Tab, the user's trial of J7b): its type, None for « Tous »; kept while units of it are. */
	FName ActiveUnitType;
	/** By unit type, the building of a group that took the last one (unique id here): the next press goes on from it. */
	TMap<FName, uint32> LastProductionBuilding;
	/** Left button held: where it was pressed (viewport fractions); its release clicks or ends the box. */
	bool bSelectPressed = false;
	FVector2D SelectPressFraction = FVector2D::ZeroVector;
	/** When it was pressed (real seconds); the last single click's press and pixels, the first of a double click (A.1). */
	double SelectPressTime = -1.;
	double LastClickTime = -1.;
	FVector2D LastClickPixels = FVector2D::ZeroVector;
	/** Right button held (J7a.4): where it was pressed; its release orders there, or along the drag. */
	bool bOrderPressed = false;
	/** Faction power aiming (D839): the aimed power (-1: none), the reach to draw, and the ground click kept for the script. */
	int32 FactionAimIndex = -1;
	double FactionAimRangeCm = 800.0;
	bool bFactionAimClicked = false;
	/** G-4: the unit given to SetArmedMode (the Monk of the Seal), 0 none. */
	int32 ArmedUnitId = 0;
	FVector FactionAimPoint = FVector::ZeroVector;	/** The builders' age chosen to the keys (the user's 1st trial of G.1; INDEX_NONE: none). */
	int32 ChosenAge = INDEX_NONE;
	void SetChosenAge(int32 Age);
	/** Does what a key or a click of the builders' panels gives (HOLCommandGrid::PressKey, ClickAge), the chosen age after it. */
	void ApplyAgeKey(const FHOLGridKeyResult& Result, int32 Cell);
	/** Does a command of the grid or of the orders' panel. */
	void ExecuteGridCommand(const FHOLGridCommand& Command);
	FVector2D OrderPressFraction = FVector2D::ZeroVector;
	/** Shift held (IA_SelectAdd). */
	bool bSelectAddHeld = false;
	float SincePurge = 0.f;

	/** The unit this client last asked the server to watch (D303). */
	uint32 SentWatchedUnitId = 0;
	/** On the server: the unit the player watches. */
	uint32 WatchedUnitId = 0;
	/** Replicated to the owner alone. */
	UPROPERTY(ReplicatedUsing = OnRep_WatchedLoad)
	FHOLWatchedLoad WatchedLoad;

	/** The « +10 » showing (J5c.3), MaxDepositPopups at most. */
	TArray<FShownDepositPopup> DepositPopups;

	/** A control group (J7a.5): the player's own units, or its own buildings, never both. */
	struct FControlGroup
	{
		TArray<uint32> Units;
		TArray<TWeakObjectPtr<AHOLBuilding>> Buildings;
	};
	FControlGroup ControlGroups[NumControlGroups];
	/** The last group selected by its key and when (real time): a press again soon centres the camera. */
	int32 LastGroupPressed = INDEX_NONE;
	double LastGroupPressTime = -1.0;
	/** The group last selected, double press or not (the HUD lights its slot). */
	int32 LastSelectedGroup = INDEX_NONE;
	double LastGroupSelectTime = -1.0;

	/** Placement mode (J6a.3): the type placed, None outside the mode; the ghost under the cursor and its colour. */
	FName PlacementType;
	/** F4 drag of a wall type: the ground under the press, the cells shown (script rule), the tile read once at the press. */
	bool bWallDragging = false;
	FVector WallDragStart = FVector::ZeroVector; FVector WallDragEnd = FVector::ZeroVector;
	TArray<FIntPoint> WallDragCells;
	double WallDragTile = 400.0;
	bool BeginWallDrag();
	void EndWallDrag();
	bool GetCursorGround(FVector& OutGround) const;
	bool bGhostShown = false;
	bool bGhostValid = false;
	FBox2D GhostFootprint = FBox2D(ForceInit);
	/** GetPlacementGhostYaw. */
	float GhostDrawYaw = 0.f;
	double GhostGroundZ = 0.0;
	FString GhostReason;
	/** ", moved beside the building (ring 1)" when the ghost left the cursor for a free spot (the user's trial of J7b, feedback 3). */
	FString GhostMoved;
	/** Why the ghost is red, as told to the player when it is clicked (D313). */
	FHOLCommandFeedback GhostFeedback;
};
