// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "MassEntityQuery.h"
#include "MassProcessor.h"
#include "Match/HOLMatchConfig.h"
#include "Match/HOLVictoryRules.h"
#include "Simulation/HOLCombatRules.h"
#include "Simulation/HOLDamageRedirectRules.h"
#include "HOLCombatProcessor.generated.h"

struct FHOLCombatFragment;
struct FHOLMoraleFragment;
struct FHOLMoveOrderFragment;
struct FHOLUnitStateFragment;
struct FHOLUnitTypeConstants;
struct FMassDesiredMovementFragment;
struct FMassMoveTargetFragment;
class AHOLBuilding;
class UHOLUnitSubsystem;
enum class EHOLAttackType : uint8;

/**
 * The melee (J7b.2, J7-Q4: a processor of our own, AoE4-like rules in HOLCombat), on the server. Last of the Tasks group,
 * after the orders, the gathering and the building: it sees the step's walks applied, and the walk it gives a unit to
 * its target is a task's move order, applied at the next step as the gathering's are. The positions it reads are those
 * the movement of the step before left, the same the separation ended on.
 *
 * Each unit looks for an enemy about 5 times a second (one step of 4, staggered by its identifier), in its search radius
 * (HOLCombat::GetSearchRadius) through a hashed grid of the step's positions, plus the last enemy that hit it (riposte),
 * and takes the one HOLCombat::ChooseTarget gives. Out of reach, it walks to it (a new walk at most at the search rate,
 * once the target moved away from where it walked to); in reach, it stops and strikes at the table's cadence
 * (HOLCombat::StartAttack, TickAttack), each hit taking HOLCombat::GetDamage off the target's health. A unit at 0 is
 * queued for destruction at the end of the step (D224, UHOLUnitSubsystem: its population freed); its attackers look for
 * another at once. Units are taken in identifier order, so the outcome does not depend on the chunks.
 *
 * A shooter's hit (HOLCombat::IsRangedAttack, J7c.2) is an arrow: at the hit's moment it is queued with its damage and
 * its landing step (HOLCombat::GetArrowFlightSteps), and lands at the start of that step, before the units are taken:
 * on its target if it still stands (lost otherwise). A unit killed by an arrow dies as one killed in melee (KillUnit).
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLCombatProcessor : public UMassProcessor
{
	GENERATED_BODY()

public:
	UHOLCombatProcessor();

	/** Hits struck, damage dealt and units killed since the program started (hol.Combat.Report). */
	static int64 GetTotalHits() { return TotalHits; }
	static int64 GetTotalKills() { return TotalKills; }
	/** Arrows released, landed on their target and lost (target dead in flight) since the program started. */
	static int64 GetTotalArrowsReleased() { return TotalArrowsReleased; }
	/** S3-a: launch lines written by hol.Combat.LogBuildingShots (one per arrow of a building, at its release); 0 while the cvar is off. For the tests. */
	static int64 GetTotalBuildingShotsLogged() { return TotalBuildingShotsLogged; }
	static int64 GetTotalArrowsLanded() { return TotalArrowsLanded; }
	static int64 GetTotalArrowsLost() { return TotalArrowsLost; }
	/** Arrows in flight (the tests). */
	int32 GetArrowsInFlight() const { return Arrows.Num(); }
	/** FNV-1a over the arrows in flight, in list order (J7c.4, determinism probe, hol.Simulation.StepHashes). */
	uint64 HashArrows() const;
	/** F8 T4: the buildings that hold a firing countdown right now (the tests: an entry per standing armed building, none after it is gone). */
	int32 GetBuildingCooldownCount() const { return BuildingCooldownMs.Num(); }
	/**
	 * F8 T6 (D884, confirmed 2026-11-23): the arrows a building looses at each shot, given the occupants of its garrison: 1 + one per occupant.
	 * The ONE place the number lives (test HeroesOfLiberty.BuildingShot.ArrowsPerOccupant).
	 */
	static int32 GetBuildingArrowCount(int32 Occupants);
	/**
	 * F8 T8 (measure): what the building shots cost the simulation, counted by ReleaseBuildingArrows. A SEARCH is one armed, ready building that looks for a target
	 * this step; a CANDIDATE is one fighter it tests for that search. Searches x fighters is the worst case a step can pay (10 towers x 200 units = 2000 tests).
	 * Last* = the latest step, Total* = since the processor was built (or ResetBuildingShotCost), MaxStepCandidates = the dearest step seen.
	 */
	struct FBuildingShotCost
	{
		int32 LastStepSearches = 0;
		int32 LastStepCandidates = 0;
		int64 TotalSearches = 0;
		int64 TotalCandidates = 0;
		int64 StepsCounted = 0;
		int32 MaxStepCandidates = 0;
	};
	const FBuildingShotCost& GetBuildingShotCost() const { return BuildingShotCost; }
	void ResetBuildingShotCost() { BuildingShotCost = FBuildingShotCost(); }

protected:
	virtual void ConfigureQueries(const TSharedRef<FMassEntityManager>& EntityManager) override;
	virtual void Execute(FMassEntityManager& EntityManager, FMassExecutionContext& Context) override;

	/** A unit of the step. The pointers stay valid through Execute: nothing changes the archetypes meanwhile. */
	struct FFighter
	{
		FMassEntityHandle Entity;
		uint32 UnitId = 0;
		FVector Location = FVector::ZeroVector;
		FHOLCombatFragment* Combat = nullptr;
		FHOLUnitStateFragment* State = nullptr;
		/** Its morale effects (null when the entity has none): the damage-taken lever is read from here (GetDamageTakenPercent). */
		FHOLMoraleFragment* Morale = nullptr; // read-write: the necrotic rage takes its own effect off at its stop floor
		FHOLMoveOrderFragment* Order = nullptr;
		FMassMoveTargetFragment* MoveTarget = nullptr;
		FMassDesiredMovementFragment* Movement = nullptr;
		/** Its deploy state when it is a deployable engine (Palier3InProgress.md G6): it fires only once deployed. */
		struct FHOLDeployFragment* Deploy = nullptr;
		const FHOLUnitTypeConstants* Constants = nullptr;
		/** It gathers or builds: a worker at its task takes on nobody by itself (J7b.3 gives orders). */
		bool bBusy = false;
		/** FORTIFICATIONS prio:249: carries FHOLOnRampartTag (on the wall walk of a stone wall segment). */
		bool bOnRampart = false;
		/** Its owner's camp of the step (FHOLCampTable): units of one camp never fight each other. */
		uint8 Camp = 0;
	};

	/** The step's relations between owners (read once in Execute). In the Diplomacy mode (D6) each owner is its own camp and the relations are the book's. */
	FHOLCampTable StepCamps;
	/** Whether A takes B on by itself: always outside the Diplomacy mode (the lists hold only other camps), in it only at war (D369: Neutral and allies no). */
	bool IsAutoFoe(const FFighter& A, const FFighter& B) const;

	/** D769 (hol.Combat.NeutralAssistRadius): the free soldiers of a struck Neutral's camp near him take on who struck him (his blow becomes their LastAttacker). */
	void AssistNeighbours(int32 VictimIndex, const FFighter& Aggressor, int64 StepIndex, int32 StepMs);
	/** D769b: the recent strikes on a Neutral camp's soldiers (aggressor, struck camp, where the comrade stood, step): the helpers choose the nearest of them. */
	struct FAssistStrike
	{
		FMassEntityHandle Aggressor;
		uint8 VictimCamp = 0;
		FVector2D VictimLocation = FVector2D::ZeroVector;
		int64 Step = 0;
	};
	TArray<FAssistStrike> AssistStrikes;

	/** Stops it dead where it stands (as the order processor's arrival, D290): its walk to the target is over. */
	void StopWalk(const UWorld& World, FFighter& Fighter) const;
	static int32 BucketOf(const FIntPoint& Cell);
	/**
	 * The dying path (J7b.4, J7-Q5), whatever killed it (a melee hit, an arrow, another way): stopped dead, out of the
	 * fight and of its task, Dying, its population freed at once, destroyed DyingSteps later.
	 */
	void KillUnit(const UWorld* World, UHOLUnitSubsystem& Units, FFighter& Victim, int64 StepIndex, int32 KillerPlayer = INDEX_NONE) const;
	/** A unit at 0 health: Dying if it is not yet, into Deaths once Dying for DyingSteps (the combat off too). */
	void FinishDying(const UWorld* World, UHOLUnitSubsystem& Units, FFighter& Fighter, int64 StepIndex);

	/** An arrow in flight (J7c.2): its damage falls on Target at the start of ArrivalStep, if it still stands. */
	struct FArrow
	{
		FMassEntityHandle Shooter;
		FMassEntityHandle Target;
		uint32 ShooterId = 0;
		uint32 TargetId = 0;
		FName ShooterType;
		int32 ShooterSlot = INDEX_NONE;
		/** On a unit, HOLCombat::GetDamage's; on a building (TargetBuilding), the shooter's BuildingAttack, whole. */
		float Damage = 0.f;
		int64 ReleaseStep = 0;
		int64 ArrivalStep = 0;
		/** D345.2b: an arrow at a building (Target unset): its damage of BuildingAttackType through DamageBuilding when it lands. */
		TWeakObjectPtr<AHOLBuilding> TargetBuilding;
		uint8 BuildingAttackType = 0;
		/** S4 (SQ1 = B): the area (cm) around the unit it lands on within which the shooter's enemies take the same blow (the Mangonel's 250); 0: none. */
		float AreaRadius = 0.f;
		/** ELROND-1030 (D692 (3)): the shooter's BuildingAttack (of BuildingAttackType) the area deals the foe's buildings around the landing point; 0: none. */
		int32 AreaBuildingDamage = 0;
		/** The shooter's camp: who is an enemy of the area. */
		int32 ShooterCamp = INDEX_NONE;
	};
	/** In release order (the outcome does not depend on the chunks). */
	TArray<FArrow> Arrows;

	/**
	 * F8 T2 (D884): the finished buildings of the step whose row has BuildingAttack > 0 and BuildingFiresEmpty (or, F8 T6, at least one occupant) loose arrows at the nearest
	 * enemy within HOLCombat::IsInBuildingShotRange (StepCamps.FiresAtOnce). Called once a step before the arrows land.
	 * The arrow is a FArrow with no shooter entity (T3: the ranged armour of the target, the kill credited to the owner slot).
	 * F8 T4: the cadence is one countdown per building (BuildingCooldownMs, simulation milliseconds): the first arrow at once, then one every row interval
	 * (BuildingAttackInterval, the carry kept so it is exact), none piled up while no enemy is in reach. A building looses at most one arrow a step;
	 * several buildings each loose theirs in the same step. The countdown of a building that is gone is dropped.
	 */
	void ReleaseBuildingArrows(const UWorld& World, int64 StepIndex, int32 StepMs, const class UHOLVisionSubsystem* Vision);
	/** F8 T4: the firing countdown of one standing armed building. RemainingMs: time left before its next arrow (<= 0 = ready; below zero = the carry kept so the interval holds exactly). SeenStep: the last step the building was met (a stale entry is dropped). */
	struct FBuildingCooldown
	{
		int32 RemainingMs = 0;
		int64 SeenStep = INDEX_NONE;
	};
	/** Building identifier -> countdown; an entry only for a standing, finished, armed building (none otherwise: nothing to pay for). */
	TMap<uint32, FBuildingCooldown> BuildingCooldownMs;
	/** F8 T8: the cost counters (see GetBuildingShotCost). */
	FBuildingShotCost BuildingShotCost;

	FMassEntityQuery EntityQuery;

	/**
	 * The step's buildings that can be attacked (D345.2b): standing, not a bare foundation (unseen by the enemy), their body
	 * box (D324). Gathered once a step, before the units are taken; one destroyed in the step is marked gone.
	 */
	struct FStepBuilding
	{
		AHOLBuilding* Building = nullptr;
		FBox2D Box = FBox2D(ForceInit);
		/** EtapeDefini J loop 8: its visible wall's box (AHOLBuilding::GetVisibleBodyBounds): a melee walks to it and is pushed in to it (O.7). */
		FBox2D VisibleBox = FBox2D(ForceInit);
		uint32 Id = 0;
		uint8 OwnerPlayer = 0;
		/** Its owner's camp (FHOLCampTable): a building of the fighter's camp is never attacked. */
		uint8 Camp = 0;
		bool bGone = false;
	};
	TArray<FStepBuilding> StepBuildings;
	TArray<HOLCombat::FBuildingCandidate> BuildingCandidates;
	TArray<int32> BuildingCandidateIndices;
	/** EtapeDefini O.7b: the fighters (indices) striking a building as melee at the step's start (a closing-in one stops behind them). */
	TArray<int32> BuildingStrikers;
	/** The step's entry of a building, INDEX_NONE if it is not one of them (gone, a foundation). */
	int32 FindStepBuilding(const AHOLBuilding* Building) const;

	/** The step's units in identifier order, and the index of each entity. */
	TArray<FFighter> Fighters;

	/** J8c.2: where a slot's aura covers this step (J8c-Q1, Q3): its living hero, its banner. */
	struct FAuraSource
	{
		FVector2D Location = FVector2D::ZeroVector;
		uint8 Owner = 0;
		bool bHero = false;
	};
	TArray<FAuraSource> AuraSources;
	/**
	 * J8c.2: the share of a hit Victim takes (HOLHeroAbility::GetDamageTakenPercent): within an aura of its owner
	 * (AuraSources), under its hero's cry (the CloseRanks effect of its morale fragment).
	 */
	int32 GetDamageTakenPercent(const FFighter& Victim) const;
	/** CELEBORN-1046 (D36): the part of a blow (Damage, after the morale and the redirect) Victim really takes: cut to what leaves it at the floor while it carries Dernier Rempart (HOLMorale::FloorCappedDamage, the one rule). */
	float GetFloorCappedDamage(const FFighter& Victim, float Damage) const;
	/** D810 (F5): the match's terrain zones of the step (set at the top of Execute; null on a map without zones): a victim in a painted ford takes 120 % of a hit. */
	const class UHOLTerrainSubsystem* StepTerrain = nullptr;
	/** T4, CELEBORN-1950: whether Victim stands within an aura (AuraSources) laid by one of SourceOwners (a slot mask) that reaches it: the owner's own units and his friends' (camp, or mutual Ally stance in Diplomacy). */
	bool IsInAura(const FFighter& Victim, uint32 SourceOwners) const;
	/**
	 * D864 + D865 (Defi du Chevalier, passive): who takes which part of a blow of Damage on Victim. The Knights are the living units of Victim's camp
	 * whose type has DamageRedirectPercent > 0 (HOLUnitTypes.h); the rule is HOLDamageRedirect::Redirect (HOLDamageRedirectRules.h, the one source), in
	 * the Nearest mode. Kept = what Victim still takes; a step with no such unit (bAnyDamageRedirect false) returns Kept = Damage at once.
	 */
	HOLDamageRedirect::FResult GetDamageRedirect(const FFighter& Victim, float Damage) const;
	/** Takes the shares of a GetDamageRedirect result off the Knights' health (the sequential hit loop: same order as the blows, reproducible). */
	void ApplyDamageRedirect(const HOLDamageRedirect::FResult& Redirect);
	/** Whether a living unit with DamageRedirectPercent > 0 exists this step (set by the gather of Execute). */
	bool bAnyDamageRedirect = false;
	/** FARAMIR-1241: the step of the Execute running (GetDamageRedirect reads which Knights have a challenge in progress). */
	int64 RedirectStepIndex = 0;
	/** T4: the armour Victim gets from its owner's talents (Boucliers levees: in the aura, HOLHeroAbility::ShieldsUpArmorBonus). */
	int32 GetTalentArmorBonus(const FFighter& Victim) const;
	/** T4: one bit per slot whose hero took a talent giving armour in the aura (read from the hero sheets, each step). */
	uint32 ShieldsUpOwners = 0;
	/**
	 * T6: the percent each slot's technologies add to the attack of its melee and ranged units (Lames affutees, Empennage),
	 * read from the player states of this machine (the server's: it has them all) once a step.
	 */
	int32 MeleeAttackPercent[FHOLMatchConfig::MaxSlots] = {};
	int32 RangedAttackPercent[FHOLMatchConfig::MaxSlots] = {};
	/** F2: the percent each slot's Forge armours (Maille, Barde) take off the hits its covered units take. */
	int32 InfantryArmorPercent[FHOLMatchConfig::MaxSlots] = {};
	int32 CavalryArmorPercent[FHOLMatchConfig::MaxSlots] = {};
	/** CELEBORN-2015 (prio:336): the percent each slot's Carved Bones (SkeletonArmor) take off the hits its Legions Skeletons take (HOLTechnology::GetArmorPercentFor). */
	int32 SkeletonArmorPercent[FHOLMatchConfig::MaxSlots] = {};
	/** CELEBORN-2015b (prio:336): the percent each slot's Poisoned Blades (PoisonDamage) lay as poison, and the poison running on each victim (by unit identifier; ticked once a step, before the blows). */
	int32 PoisonPercent[FHOLMatchConfig::MaxSlots] = {};
	struct FPoison
	{
		int32 TicksLeft = 0;
		int32 MsToTick = 0;
		float PerTick = 0.f;
	};
	TMap<uint32, FPoison> Poisoned;
	/** S5: the percent each slot's technologies add to the Mangonel's damage (Heavy Munitions, HOLSiege::GetDamageStat). */
	int32 MangonelDamagePercent[FHOLMatchConfig::MaxSlots] = {};
	/** HALDIR-2350 (prio:131): the percent each slot's Tempered Halberds and Blessing of Arms add to a blow against a category (HOLTechnology::GetVersusAttackPercent). */
	int32 HalberdsVsHeavyPercent[FHOLMatchConfig::MaxSlots] = {};
	int32 BlessingVsProfanePercent[FHOLMatchConfig::MaxSlots] = {};
	/** T6: the percent the technologies of Attacker's player add to its attack, by the attack's type (S5: or by its type, the Mangonel's). */
	int32 GetTechnologyAttackPercent(const FFighter& Attacker, const FFighter& Victim) const;
	/** HALDIR-2350: the percent Attacker's technologies add to its blow because of what Victim is (0 for the pairs no technology names). */
	int32 GetTechnologyVersusPercent(const FFighter& Attacker, const FFighter& Victim) const;

	/** F2: the percent Victim's player took off a hit of this attack type by Forge armours (0 for a unit no armour covers). */
	int32 GetTechnologyArmorPercent(const FFighter& Victim, EHOLAttackType AttackType) const;
	/** S5: Attacker's BuildingAttack with its player's technologies (Heavy Munitions on the Mangonel: 45 -> 54), whole. */
	int32 GetBuildingAttackWithTechnology(const FFighter& Attacker) const;
	/** D581: one bit per slot whose hero took Pas de l'Aube (the formation under the cry advances at reduced speed). */
	uint32 DawnStepOwners = 0;
	TMap<FMassEntityHandle, int32> IndexOfEntity;
	/**
	 * The fast paths' index of each entity (J7c.4, S3, hol.Combat.FastPaths): a flat table by the entity's index, an entry
	 * being the step's when its stamp is LookupStamp and its serial the entity's. Kept between steps (it only grows).
	 */
	struct FEntitySlot
	{
		int32 SerialNumber = 0;
		int32 Fighter = INDEX_NONE;
		uint32 Stamp = 0;
	};
	TArray<FEntitySlot> FighterOfEntity;
	uint32 LookupStamp = 0;
	/** The fast paths' identifier sort (J7c.4, S3): (identifier, index) keys, then the fighters moved in their order. */
	TArray<uint64> SortKeys;
	TArray<FFighter> SortedFighters;
	/** Cells of the positions, hashed into buckets (as UHOLUnitSeparationProcessor's). */
	TArray<int32> CellHeads;
	TArray<int32> NextInCell;
	TArray<FIntPoint> Cells;
	float MaxRadius = 1.f;
	/** FORTIFICATIONS prio:249: the percent a shooter on the wall walk adds to its blow, asked of the script board once a step (UHOLRampartBoard). */
	int32 RampartHeightDamagePercent = 0;
	/** FORTIFICATIONS prio:249: the percent a shooter on the wall walk adds to its reach, asked of the script board once a step (UHOLRampartBoard). */
	int32 RampartHeightRangePercent = 0;
	/** HALDIR-2245 prio:249 (bInTower): the percents a shooter garrisoned in a tower adds to its arrow and to the tower's reach, asked of the script board once a step. */
	int32 TowerHeightDamagePercent = 0;
	int32 TowerHeightRangePercent = 0;
	/**
	 * The fast paths' search grid (J7c.4, S3), rebuilt each step over the units' box, in the very cells of the hashed one
	 * (CellSize): the units sorted by (side, cell, identifier) by a counting sort, so a searcher walks each enemy side's
	 * row of cells as one contiguous range of plain position, radius and fighter values. False when the box is too large
	 * (the hashed grid then, as before).
	 */
	bool BuildDenseGrid();
	struct FGridUnit
	{
		double X = 0.;
		double Y = 0.;
		float Radius = 0.f;
		int32 Fighter = INDEX_NONE;
	};
	bool bDenseGrid = false;
	TArray<FGridUnit> GridUnits;
	/** Start of each (side, cell) range in GridUnits, one more at the end. */
	TArray<int32> GridStarts;
	TArray<int32> GridCursor;
	/** The camp of each side (FHOLCampTable: allies are one side), and the side of each fighter. */
	TArray<int32> Sides;
	TArray<int32> SideOfFighter;
	FIntPoint GridMin = FIntPoint::ZeroValue;
	int32 GridWidth = 0;
	int32 GridHeight = 0;
	/**
	 * The dense grid's units of other sides whose edge distance to the fighter's is at most Reach, in the hashed walk's
	 * cells (Position +- Reach): the step's constants only (positions, radii, owners), not the health, so it can run
	 * ahead of the serial pass, in parallel.
	 */
	void GatherNearby(int32 Index, double Reach, TArray<int32>& Out) const;
	/** MV.4 (coming to aid): GatherNearby on the fighter's own side, itself left out (the dense grid only). */
	void GatherFriends(int32 Index, double Reach, TArray<int32>& Out) const;
	/**
	 * J7c.4, trial feedback (hol.Combat.PreferFreeTarget): the living bodies of every side (the fighter left out) whose
	 * edge stands within Gap of the fighter's on the dense grid, at most Limit counted: the places taken around it.
	 */
	int32 CountBodiesAround(int32 Index, double Gap, int32 Limit) const;
	/** Its count of the step for each fighter, -1 not yet counted. */
	TArray<int32> PlacesTaken;
	/**
	 * Gathered ahead (J7c.4, S3), in parallel, for the units that will likely search this step: the list of each, its
	 * Reach, and the slot of each fighter (INDEX_NONE: none, a search falls back to GatherNearby in the serial pass).
	 */
	TArray<int32> AheadSlotOfFighter;
	TArray<int32> AheadFighters;
	TArray<double> AheadReach;
	TArray<TArray<int32>> AheadLists;
	/**
	 * Perf (hol.Combat.ParallelAhead): the contact list (hol.Combat.StopAtContact) of each unit walking to fight at the
	 * step's start, gathered ahead in parallel with the lists above; its slot by fighter (INDEX_NONE: gathered serially).
	 */
	TArray<int32> ContactSlotOfFighter;
	TArray<int32> ContactFighters;
	TArray<TArray<int32>> ContactLists;
	/**
	 * Perf (hol.Combat.ParallelAhead): the places taken around each living enemy of the melee units gathered ahead,
	 * counted in parallel once the arrows have landed (-1: not counted); read in place of CountBodiesAround while no unit
	 * has died since (the count would then be the same).
	 */
	TArray<int32> AheadPlaces;
	TArray<int32> AheadPlaceFighters;
	/**
	 * Perf (hol.Combat.ParallelSearch): the search of each unit gathered ahead (by its slot), made in parallel on the step's
	 * state once the arrows have landed: its target and last attacker then, the fighter chosen (INDEX_NONE: none), and the
	 * candidates whose places it read, with whether they were full. bDone false: not made (no search, its target kept).
	 */
	struct FAheadSearch
	{
		bool bDone = false;
		int32 Target = INDEX_NONE;
		int32 LastAttacker = INDEX_NONE;
		int32 Chosen = INDEX_NONE;
		TArray<int32> PlaceFighters;
		TArray<bool> PlaceFull;
	};
	TArray<FAheadSearch> AheadSearches;
	/**
	 * Perf (hol.Combat.ParallelSearch): 1 for a fighter whose target, attackers or life the serial pass changed this step
	 * (what a search reads of a candidate, its position aside): weighed again by a search taking a choice made ahead.
	 */
	TArray<uint8> SearchTouched;
	/** A fighter is a candidate of the current search when its stamp is SearchStamp (in place of a scan of the list). */
	TArray<uint32> SeenStamp;
	uint32 SearchStamp = 0;
	/** Kept between steps to spare the allocations. */
	TArray<int32> Nearby;
	/** Scratch of GatherFriends (coming to aid). */
	TArray<int32> Friends;
	TArray<HOLCombat::FCandidate> Candidates;
	/** The fighter of each candidate. */
	TArray<int32> CandidateFighters;
	TArray<uint32> Deaths;

	static int64 TotalHits;
	static int64 TotalKills;
	static int64 TotalArrowsReleased;
	static int64 TotalBuildingShotsLogged;
	static int64 TotalArrowsLanded;
	static int64 TotalArrowsLost;
};
