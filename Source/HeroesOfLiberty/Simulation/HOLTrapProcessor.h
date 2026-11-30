// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Kismet/BlueprintFunctionLibrary.h"
#include "MassEntityQuery.h"
#include "MassEntityTypes.h"
#include "MassProcessor.h"
#include "Simulation/HOLTrapBoard.h"
#include "HOLTrapProcessor.generated.h"

/** Marks a Shadow Circle trap entity (SAURON-1435d, D159). The processor below reads only it, its fragment and its position. */
USTRUCT()
struct HEROESOFLIBERTY_API FHOLTrapTag : public FMassTag
{
	GENERATED_BODY()
};

/** What a trap keeps (the script's FHOLTrap without the position, which is the entity's transform). Team = the owner player's slot. */
USTRUCT()
struct HEROESOFLIBERTY_API FHOLTrapFragment : public FMassFragment
{
	GENERATED_BODY()

	UPROPERTY()
	int32 Team = 0;
	/** -1 while no alert runs; else the simulation time (ms) at which the trap closes. */
	UPROPERTY()
	int32 AlertEndsMs = -1;
	UPROPERTY()
	bool bSpent = false;
};

/** A hit the processor got from the script rule, kept for the effects (slow, reveal, poison: lot after this one) and for tests. */
struct FHOLTrapHitRecord
{
	int32 UnitId = 0;
	int32 SlowPercent = 0;
	bool bRevealed = false;
	bool bPoisoned = false;
	int32 AtMs = 0;
};

/**
 * The traps of the Shadow Circle Trapper (SAURON-1435d, D159, GDD 13.5), on the server and in solo: each fixed step, every unspent trap
 * entity is shown the living units (measured: id, owner, worker or not, position, immunity), the world's UHOLTrapBoard (script,
 * HOLTrapRules.as) says whether its alert starts (Step) and, once the alert is over, who is hit (Resolve) and who is then immune
 * (GrantImmunity). A MEASURE, not a rule: nothing of HOLTrapRules.as is copied here. C++ because it runs per entity per step (D839: Mass
 * processor). The numbers (radius, cap, immunity, slow) are the caller's Values: all 0 = traps off (D345, not chosen here).
 * Applying the hits (slow through the speed multiplier, reveal through the visibility gate, poison through the effect gate) is the next lot:
 * the hits are kept in Hits.
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLTrapProcessor : public UMassProcessor
{
	GENERATED_BODY()

public:
	UHOLTrapProcessor();

	/** The numbers handed to the rules. */
	FHOLTrapBoardValues Values;

	/** Every hit resolved since the processor was born, in order. */
	TArray<FHOLTrapHitRecord> Hits;

	/** What the hits left on the units (the script rule owns the list: ApplyHits, SpeedPercentOf, IsRevealed, PoisonDamageNow). */
	TArray<FHOLTrapBoardEffect> Effects;

	/** Lays one armed trap of Team at Location (the caller has already asked HOLTrap::TryPlace); returns the entity. */
	static FMassEntityHandle SpawnTrap(FMassEntityManager& EntityManager, int32 Team, const FVector& Location);

	/**
	 * The table of numbers behind cvars (hol.Trap.*, SAURON-0953a: coded defaults, no question asked): alert, radius, cap per Trapper, immunity,
	 * slow, and the duration of each effect. Handed to the rules as Values; a test overwrites the fields it needs after construction.
	 */
	static FHOLTrapBoardValues MakeDefaultValues();

	/** Queues the player's pose (ServerPlaceTrap): the next step asks the rule (HOLTrap::TryPlace) and, if it says yes, lays the trap (hidden: a server entity, never sent). */
	static void QueuePlace(const UWorld* World, int32 Team, float XCm, float YCm);

protected:
	virtual void ConfigureQueries(const TSharedRef<FMassEntityManager>& EntityManager) override;
	virtual void Execute(FMassEntityManager& EntityManager, FMassExecutionContext& Context) override;

private:
	FMassEntityQuery TrapQuery;
	FMassEntityQuery UnitQuery;
	/** Simulation time (ms), counted from the steps run. */
	double NowMs = 0.0;
	/** The immunity (D37) each hit unit got: unit id -> time (ms) until which it is immune. */
	TMap<int32, int32> ImmuneUntil;
};

/** Script access to the pose (ServerPlaceTrap, hol.Trap.Place). */
UCLASS()
class HEROESOFLIBERTY_API UHOLTrapLibrary : public UBlueprintFunctionLibrary
{
	GENERATED_BODY()

public:
	/** Queues one trap of the Trapper in slot Slot at (XCm, YCm); the rule decides at the next step (cap, off). False: no world. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Trap", meta = (WorldContext = "WorldContextObject"))
	static bool PlaceTrap(const UObject* WorldContextObject, int32 Slot, float XCm, float YCm);
};
