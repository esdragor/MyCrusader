// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "MassEntityQuery.h"
#include "MassProcessor.h"
#include "HOLHealProcessor.generated.h"

/**
 * The Monk's heal (Q-chapelle-moine = A), on the server and in solo: after the combat of the step, each unit whose type has a HealRate
 * (FHOLUnitTypeConstants::HealRate) heals one ally at a time within its HealRange (HOLHeal::ChooseTarget: never itself, never a King or a
 * siege engine, never a dying unit), HealRate health points per second, held at the target's maximum. Units are taken in identifier order,
 * so the outcome does not depend on the chunks. The target a healer keeps from step to step is remembered here (not replicated: a client
 * sees the health only).
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLHealProcessor : public UMassProcessor
{
	GENERATED_BODY()

public:
	UHOLHealProcessor();

	/** A heal of the last step: who heals whom (the presentation's line, the report). */
	struct FLink
	{
		uint32 HealerId = 0;
		uint32 TargetId = 0;
		/** T4b: the heal is the Monk's boosted one (Mains du guerisseur taken, Monk in an aura): the presentation draws it gold. */
		bool bBoosted = false;
	};
	/** The heals of the last step, in healer order (solo and host only: the simulation runs here). */
	static const TArray<FLink>& GetLinks() { return Links; }
	/** Health points healed since the program started. */
	static double GetTotalHealed() { return TotalHealed; }
	/** Steps with at least one heal since the program started: a Monk healing its allies one after the other counts each step once per Monk. */
	static int64 GetHealSteps() { return HealSteps; }
	/**
	 * Units gathered into the step's table (their camp, health, place...) in the last step: 0 when the step slept because no unit of the
	 * world can heal (PerfSpikeInProgress.md, part 1: the table of every light unit cost ~0.1 ms a step even with no Monk).
	 */
	static int32 GetLastCandidateCount() { return LastCandidateCount; }
	/**
	 * S1-e (D689, Honor of the Dawn from the heal): one Honor per HpPerPoint hit points healed by a slot's units and zones (a Sacred Light
	 * counts for its owner), credited to the slot's faction gauge (AHOLGameState::FactionResource) up to Cap. The two values come from the
	 * script (HOLDawnValues::HonorHealPerPoint / HonorCap, ONE source, D839): HpPerPoint 0 = off (the default). Server and solo only.
	 */
	static void ConfigureHonor(int32 HpPerPoint, int32 Cap, int32 KillGain = 0, int32 KillRadiusCm = 0);
	static int32 GetHonorHpPerPoint() { return HonorHpPerPoint; }
	static int32 GetHonorCap() { return HonorCap; }
	/** The hit points waiting to become Honor, per slot: empty until ConfigureHonor, emptied again by ResetHonor (REVUE-1123pm G3). */
	static const TArray<double>& GetHonorPendingHp() { return HonorPendingHp; }
	/**
	 * REVUE-1123pm G3: turns the Honor off and drops the pending hit points (the four settings to 0, the table empty). Called when a game world is
	 * cleaned up (a hook the processor installs itself, see the constructor); the rules are process-wide statics, so without it a game without the
	 * Dawn would keep the Honor of the previous one.
	 */
	static void ResetHonor();
	/**
	 * REVUE-1123pm G2: true when the reflected function has exactly ExpectedNumParms parameters (the return value counts) and its parameter block
	 * is ExpectedSize bytes: the check made before a ProcessEvent with a local struct (a function whose signature changed is never called).
	 */
	static bool ParmsSizeMatches(const UFunction* Function, int32 ExpectedSize, int32 ExpectedNumParms);

	/**
	 * The player's order (a right click on an ally with Monks selected, RequestHealUnit): Healer heals TargetId first, whatever is nearer,
	 * while it is healable and within its HealRange, for OrderSteps steps at most or until it is healed; one order per healer, a new one
	 * replaces it. Server and solo only (the simulation runs there).
	 */
	static void OrderHeal(uint32 HealerId, uint32 TargetId);
	static void ClearOrders();
	/**
	 * Forgets the heal orders of these units: another order of their player (a move, an attack, a stop...) replaces the heal order, as
	 * the walk it gave is replaced. Not while this processor gives its own walks (IsIssuing).
	 */
	static void CancelOrders(TConstArrayView<uint32> UnitIds);
	/** True while the processor gives a healer its walk or its stop (the command subsystem then keeps the heal order). */
	static bool IsIssuing() { return bIssuing; }
	/** The order lasts this many steps (30 s at 20 Hz). */
	static constexpr int64 OrderSteps = 600;

protected:
	virtual void ConfigureQueries(const TSharedRef<FMassEntityManager>& EntityManager) override;
	virtual void Execute(FMassEntityManager& EntityManager, FMassExecutionContext& Context) override;

private:
	FMassEntityQuery EntityQuery;
	/** The target of each healer, kept while it stays healable and in reach (healer id -> unit id). */
	TMap<uint32, uint32> Kept;

	struct FOrder
	{
		uint32 Target = 0;
		/** The step it was first seen at (-1: not yet). */
		int64 Step = -1;
		/** The order has been looked at once (the first look ends any earlier walk of the healer). */
		bool bStarted = false;
		/** A walk this order gave is on, towards Goal (the target's place when it was given). */
		bool bWalking = false;
		FVector2D Goal = FVector2D::ZeroVector;
	};
	static bool bIssuing;
	static TMap<uint32, FOrder> Orders;

	static TArray<FLink> Links;
	static double TotalHealed;
	static int64 HealSteps;
	static int32 LastCandidateCount;
	static int32 HonorHpPerPoint;
	static int32 HonorCap;
	/** The hit points healed by each slot and not yet turned into Honor (the remainder under HonorHpPerPoint waits for the next heal). */
	static TArray<double> HonorPendingHp;
	/** The hit points absorbed by each slot's Knights and not yet turned into Honor (A5d). */
	static TArray<double> HonorAbsorbPendingHp;
public:
	/** S1-e: adds the hit points a slot just healed to its pending Honor (no effect while the Honor is off). */
	static void AddHonorHp(int32 Slot, double Hp);
	/**
	 * A5d (Knight's Challenge): Hp absorbed by a Knight of Slot pay its faction's Honor at once, one per hol.Honor.AbsorbHpPerPoint HP, the remainder kept per slot
	 * (HonorAbsorbPendingHp). No effect while that cvar is 0, or while the Honor is not configured (no cap).
	 */
	static void AddAbsorbHp(const UWorld* World, int32 Slot, double Hp);
private:
	/** S1-e: turns each slot's pending hit points into whole Honor points on its faction gauge (the Dawn's only), up to the cap. */
	static void CreditHonor(const UWorld* World);
	/** S1-e: adds Points to the gauge of a slot's faction if it is the Dawn's, up to the cap (the ONE credit path, heal and kill). */
	static void CreditHonorPoints(const UWorld* World, int32 Slot, int32 Points);
public:
	/** S1-e (death): a Dawn slot has an enemy die within HonorKillRadiusCm of one of its units: credits it HonorKillGain. */
	static void CreditKillHonor(const UWorld* World, int32 Slot);
	/** Honor per kill made near the faction (0 = off) and the radius in cm of "near" (HOLDawnValues, installed by script). */
	static int32 GetHonorKillGain() { return HonorKillGain; }
	static int32 GetHonorKillRadiusCm() { return HonorKillRadiusCm; }
private:
	static int32 HonorKillGain;
	static int32 HonorKillRadiusCm;
};
