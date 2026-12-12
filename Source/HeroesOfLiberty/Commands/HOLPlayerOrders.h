// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"

class AHOLBuilding;
class UHOLCommandSubsystem;
class UWorld;

/**
 * A player's orders on its units (IA0.2): the limits every order of a slot meets before it enters the queue
 * (UHOLCommandSubsystem), whoever gives it: a human through its controller's RPCs (AHOLPlayerController::ServerXxx) or an
 * AI slot's brain on the server (UHOLAIOrderLibrary), which has no controller. Server and solo only (the queue's world).
 *
 * The rules: the order names a player's slot (0 to MaxSlots - 1: never INDEX_NONE, the server's own orders, which every
 * unit obeys), at most MaxOrderedUnits units, the chains drawn (FPlayerOrderScope, D328); an order to gather or to build
 * sends the slot's units that do not work (the soldiers) walking to its point instead (J7a.2). The queue and the order
 * processors check the rest at the next step: the units' owner (D288), a defeated slot (D358), the target.
 *
 * Each function returns whether the order entered the queue (false: refused here; the queue may still drop it, D358).
 */
namespace HOLPlayerOrders
{
	/** Units of one order at most: a player's whole population (D03), a client could send more. */
	inline constexpr int32 MaxOrderedUnits = 200;

	/** Whether PlayerIndex is a player's slot and NumUnits fits one order (the cap above). */
	HEROESOFLIBERTY_API bool IsAccepted(int32 PlayerIndex, int32 NumUnits);

	/**
	 * The units that neither gather nor build (CarryCapacity 0: the soldiers, J7a.2) taken out of an order to gather or to
	 * build: they walk to its point instead (the user's choice, J7a.2), as a move order of the player's (D288). Only
	 * PlayerIndex's own: another's stay in the list and are refused by the order's processor. bQueue (Shift): their walk
	 * goes at the end of their queue of orders.
	 */
	HEROESOFLIBERTY_API void SendNonWorkersTo(UWorld& World, UHOLCommandSubsystem& Commands, int32 PlayerIndex, TArray<uint32>& InOutUnitIds,
		const FVector& Point, bool bQueue = false);

	/** Go there (D286, D287); FrontLine and bFrontWidth: a drag's arrow (J7a.4). */
	HEROESOFLIBERTY_API bool Move(UWorld& World, int32 PlayerIndex, TConstArrayView<uint32> UnitIds, const FVector& Target, bool bQueue = false,
		const FVector2D& FrontLine = FVector2D::ZeroVector, bool bFrontWidth = false);
	/** Attack a unit (J7b.3). */
	HEROESOFLIBERTY_API bool Attack(UWorld& World, int32 PlayerIndex, TConstArrayView<uint32> UnitIds, uint32 TargetUnitId, bool bQueue = false);
	/** Attack a building (D345.2b). */
	HEROESOFLIBERTY_API bool AttackBuilding(UWorld& World, int32 PlayerIndex, TConstArrayView<uint32> UnitIds, AHOLBuilding* Building, bool bQueue = false);
	/** Attack-move (J7b.3). */
	HEROESOFLIBERTY_API bool AttackMove(UWorld& World, int32 PlayerIndex, TConstArrayView<uint32> UnitIds, const FVector& Target, bool bQueue = false);
	/** Stop, or hold the position (J7b.3). */
	HEROESOFLIBERTY_API bool Stop(UWorld& World, int32 PlayerIndex, TConstArrayView<uint32> UnitIds, bool bHold);
	/** The Mount / Dismount button (Palier3InProgress.md G6 d): through the queue as the other combat orders; the deploy processor decides (HOLDeploy::Toggle). */
	HEROESOFLIBERTY_API bool ToggleDeploy(UWorld& World, int32 PlayerIndex, TConstArrayView<uint32> UnitIds);
	/** Gather a source (J5, D296), by its index in UHOLSourceSubsystem::GetSources; the soldiers walk to it. */
	HEROESOFLIBERTY_API bool Gather(UWorld& World, int32 PlayerIndex, TConstArrayView<uint32> UnitIds, int32 SourceIndex, bool bQueue = false);
	/** Build or repair a building (J6a.4, D312); the soldiers walk to it. */
	HEROESOFLIBERTY_API bool Build(UWorld& World, int32 PlayerIndex, TConstArrayView<uint32> UnitIds, AHOLBuilding* Building, bool bQueue = false);
	/**
	 * A right click on one of the player's finished buildings that takes deliveries (D485, EtapeDefini L): the units carrying
	 * a resource it takes unload there, then stand idle; the others (nothing taken carried, soldiers) walk to Point. The
	 * sorting is the server's: a client does not know each unit's load. Not the player's, or no deposit: all walk to Point.
	 * With bQueue (Shift, L.3): every worker gets the deposit at the end of its queue (its load judged at its turn): a
	 * builder with a queue of work in that queue, the others in their queue of moves (L.5b); the soldiers a walk to Point
	 * at the end of theirs. All go through the queue of moves (EHOLOrderKind::DropOff), sorted there by the server.
	 */
	HEROESOFLIBERTY_API bool DropOff(UWorld& World, int32 PlayerIndex, TConstArrayView<uint32> UnitIds, AHOLBuilding* Building, const FVector& Point,
		bool bQueue = false);
	/**
	 * Place a foundation (J6a.3, D311): the slot pays and owns it; its builders are UnitIds, none above the cap (the
	 * foundation is placed all the same).
	 */
	HEROESOFLIBERTY_API bool Place(UWorld& World, int32 PlayerIndex, FName TypeName, const FVector& Point, TConstArrayView<uint32> UnitIds, bool bQueue = false);
	/** Queue one unit of TypeName at Building (J3, D282): paid and born by the production at a step; the owner's building only. */
	HEROESOFLIBERTY_API bool QueueProduction(UWorld& World, int32 PlayerIndex, AHOLBuilding* Building, FName TypeName);
	/** M4c/M6: a trade of Lots lots (100 goods each) of Resource (0 food, 1 wood, 2 stone) at Building, a Market of the player's; checked, priced and paid by the production at a step. */
	HEROESOFLIBERTY_API bool MarketTrade(UWorld& World, int32 PlayerIndex, AHOLBuilding* Building, int32 Resource, int32 Lots, bool bBuy);
	/**
	 * Set Building's rally point (J4, D288): Point on the ground, or SourceIndex a standing source (J5, D298), or Site one of the
	 * player's sites not finished (they gather, they build); bQueue (Shift) adds a step. The production checks the owner.
	 */
	HEROESOFLIBERTY_API bool SetRally(UWorld& World, int32 PlayerIndex, AHOLBuilding* Building, const FVector& Point, int32 SourceIndex = INDEX_NONE,
		AHOLBuilding* Site = nullptr, bool bQueue = false);
	/**
	 * F7 lot 4b (FortificationsInProgress.md, D693 « ordre sur un bâtiment », D374): whether a right click of PlayerIndex's units on Building is a
	 * garrison order: the player's own building, finished, with places (GarrisonSlots of its row), and the setting hol.Garrison.RightClickEnters
	 * on (default 1, Retours/Q-garrison-ui.md). Read by the client (AHOLPlayerController::OrderAt, after the sites, the attacks and the
	 * deposits) and again by the server (Garrison below). Kinds and free places are the garrison's at the step (the script's HOLGarrison::Admitted).
	 */
	HEROESOFLIBERTY_API bool TakesGarrisonOrder(const AHOLBuilding& Building, int32 PlayerIndex);
	/**
	 * FARAMIR-1255 (D813 Q2, Retours/Q-garrison-clic-droit.md answer B): a right click of UnitIds on a building that is a deposit AND has garrison places (Forum,
	 * secondary Centre) garrisons when no selected unit carries a resource the building accepts (the client knows the carried resource from the unit view); one
	 * carrier of an accepted resource keeps it a drop-off. Read by AHOLPlayerController::OrderAt before the deposit branch, behind TakesGarrisonOrder.
	 */
	HEROESOFLIBERTY_API bool GarrisonInsteadOfDeposit(UWorld& World, const AHOLBuilding& Building, TConstArrayView<uint32> UnitIds);
	/** F7 lot 4b: UnitIds enter Building (UHOLCommandSubsystem::IssueGarrisonOrder) when TakesGarrisonOrder; false: refused here, the caller moves them. */
	HEROESOFLIBERTY_API bool Garrison(UWorld& World, int32 PlayerIndex, TConstArrayView<uint32> UnitIds, AHOLBuilding* Building);
	/** F7 lot 4a: every occupant of Building out (UHOLCommandSubsystem::IssueUngarrisonAllOrder), the building's owner only. */
	HEROESOFLIBERTY_API bool UngarrisonAll(UWorld& World, int32 PlayerIndex, AHOLBuilding* Building);
	/** One occupant out: UnitId, garrisoned in a building of PlayerIndex (UHOLCommandSubsystem::IssueUngarrisonUnitOrder); false when it is on the field, unknown, or in another player's building. */
	HEROESOFLIBERTY_API bool UngarrisonUnit(UWorld& World, int32 PlayerIndex, uint32 UnitId);
}
