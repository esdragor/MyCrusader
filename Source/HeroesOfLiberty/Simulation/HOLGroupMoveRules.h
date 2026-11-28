// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"

/**
 * Pure rules of a group's move order (J4, D286, D287), on the ground plane (cm). The server cuts the ordered units
 * into clusters of neighbours, one path each (D286); at the end of its path, each unit walks to its own slot of a
 * tight honeycomb around the target, oriented along the march, the slots given so that the units keep their relative
 * places and their paths do not cross (D230: two units whose paths cross go through each other). No formation: each
 * unit at its own speed. No engine state: tested on their own.
 */
namespace HOLGroupMove
{
	/** Units closer than this to another unit of a cluster belong to it (D286). */
	inline constexpr double ClusterLinkDistance = 1500.;

	/** Gap between the centres of two slots, in body diameters (D287: a diameter and ~20 %). */
	inline constexpr double SlotSpacingInDiameters = 1.2;

	/**
	 * Cuts units into clusters: two units closer than LinkDistance are in the same cluster, and so are their own
	 * neighbours (a chain of units is one cluster). OutClusterOfUnit[i] is the cluster of unit i, numbered from 0 in
	 * the order of their first unit; returns the number of clusters.
	 */
	HEROESOFLIBERTY_API int32 MakeClusters(TConstArrayView<FVector2D> Positions, double LinkDistance, TArray<int32>& OutClusterOfUnit);

	/**
	 * The Count slots nearest the target on a honeycomb of Spacing (cm), as offsets in the march's frame (X forward,
	 * Y to the right), nearest first; the first one is the target itself. Asking for more slots than units lets the
	 * caller skip those it cannot use (in an obstacle) and keep the disc tight.
	 */
	HEROESOFLIBERTY_API void MakeSlots(int32 Count, double Spacing, TArray<FVector2D>& OutOffsets);

	/** A slot offset of the march's frame turned into the world: Forward is the march's direction (normalised here). */
	HEROESOFLIBERTY_API FVector2D ToWorld(const FVector2D& Offset, const FVector2D& Forward);

	/**
	 * Gives each unit a slot, keeping the units' places relative to each other: the units' offsets from their centre
	 * and the slots' offsets from theirs are brought to the same spread, then the closest unit and slot are paired
	 * first, and so on. A group already in the slots' shape keeps it; the unit on the left arrives on the left.
	 * Positions are world points, Slots world points too (as many slots as units, or more: the extra ones stay free).
	 * OutSlotOfUnit[i] is the index in Slots given to unit i.
	 */
	HEROESOFLIBERTY_API void AssignSlots(TConstArrayView<FVector2D> Positions, TConstArrayView<FVector2D> Slots, TArray<int32>& OutSlotOfUnit);

	/** The turn rate of a walker's velocity (degrees a second): Mass' steering turns it at about this rate (D290). */
	inline constexpr double WalkerTurnDegrees = 50.;

	/** The slowest a walker brakes to on its final leg (cm/s), so that it still reaches its slot. */
	inline constexpr double MinArrivalSpeed = 40.;

	/**
	 * The speed (cm/s) of a unit on its final leg, SlotDistance (cm) from its slot: braked so that its turning circle
	 * (speed over turn rate) is no wider than half the distance, else a unit that arrives sideways at full speed orbits
	 * its slot without reaching it (Bug #19 of ai_tower: a Spearman of a block of 5 circled its place for 12 s). Never
	 * above Speed, never below MinArrivalSpeed.
	 */
	HEROESOFLIBERTY_API double ArrivalSpeed(double Speed, double SlotDistance);

	/**
	 * Whether a unit on its final leg brakes (ArrivalSpeed): only a member that left its group's block march and walks back to its place
	 * (PaceCap > 0; a straggler coming from afar keeps its speed). A gatherer, a builder, a carrier or a lone walker keeps its speed: the brake made them
	 * crawl the last metres and the walks of the build scenarios (camp, gap, farm, dropoff...) no longer arrived (INTEG-1126m5).
	 */
	HEROESOFLIBERTY_API bool BrakesOnFinalLeg(bool bFormation, bool bStraggler, float PaceCap);
}
