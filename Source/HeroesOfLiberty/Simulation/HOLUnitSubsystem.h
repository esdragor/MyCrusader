// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Mass/EntityHandle.h"
#include "Simulation/HOLUnitScriptLibrary.h"
#include "Simulation/HOLUnitTypes.h"
#include "Subsystems/WorldSubsystem.h"
#include "HOLUnitSubsystem.generated.h"

class AHOLBuilding;
class UDataTable;
class UMassEntityTraitBase;
struct FMassEntityTemplate;

/** What a unit template is built for (D272): the server's simulated unit, or a client's display entity (D271). */
enum class EHOLUnitTemplateKind : uint8
{
	/** Movement, avoidance, navigation and drawing: the authoritative unit (server, solo game). */
	Simulation,
	/** Drawing only, placed from the replicated states (UHOLNetUnitDisplayProcessor). */
	Display,
	/**
	 * A body (J7c, bodies kept 30 s): drawn like the unit, laid where it died by a displaying machine (client, solo),
	 * with nothing of the simulation (UHOLCorpseTrait).
	 */
	Corpse,
};

/** A step of a rally point before its last one (EtapeDefini N.1): the units born pass it first, as a Shift order's step. */
struct FHOLUnitSpawnWaypoint
{
	FVector Point = FVector::ZeroVector;
	/** A source there (gathered, as a Shift + right click on it would), INDEX_NONE: the ground. */
	int32 GatherSource = INDEX_NONE;
	/** A site there (built, or a camp's source gathered), null: the ground or a source. */
	TWeakObjectPtr<AHOLBuilding> BuildSite;
};

/** Birth request (D224): "Count units of TypeName, on the navmesh around Center within Radius". */
struct FHOLUnitSpawnRequest
{
	FName TypeName;
	int32 Count = 0;
	FVector Center = FVector::ZeroVector;
	float Radius = 0.f;
	/** Player the units belong to (D233). */
	uint8 OwnerPlayer = 0;
	/** The units take no population place (the Templar crusaders, D88 / D96: a call's column does not use the slot's cap). */
	bool bOutsidePopulation = false;
	/** GALADRIEL-0235a (D140, veterancy): the level the units are BORN at (1 = a plain troop). Above 1 their combat level is that one: attack and maximum health follow (HOLCombat::GetDamage, GetMaxHealth), the health is born full at that level. */
	uint8 BornLevel = 1;
	/** GALADRIEL-1300 (D184, Cursed Cemetery): above 0, the units are TEMPORARY: removed alive (no body) this many seconds after their birth (ExpireTemporaryUnits). */
	float LifetimeSeconds = 0.f;
	/** Once born, the units go there (a building's rally point, J4, D288). */
	bool bHasMoveTarget = false;
	FVector MoveTarget = FVector::ZeroVector;
	/** ... and gather this source there (a rally point on a source, J5, D298), if it still stands. */
	int32 GatherSource = INDEX_NONE;
	/** ... or build this site there (a rally point on a site, the user's trial of J6a.4), if it is not finished. */
	TWeakObjectPtr<AHOLBuilding> BuildSite;
	/**
	 * The rally point's steps before MoveTarget (EtapeDefini N.1), in order: the units get the queue a player's Shift orders
	 * would give them, these steps then the last one (MoveTarget, GatherSource, BuildSite).
	 */
	TArray<FHOLUnitSpawnWaypoint> Waypoints;
};

/**
 * Authority over the units (D223, D224, D225), server side only (D29): the unit type table, the Mass entity
 * configurations built from it (one archetype per type), the identifier table and the birth and destruction
 * queues. Nothing else creates or destroys a unit.
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLUnitSubsystem : public UWorldSubsystem
{
	GENERATED_BODY()

public:
	/** Row of a type of the table; nullptr when the table is missing or has no such row. */
	const FHOLUnitTypeRow* FindTypeRow(FName TypeName) const;

	/**
	 * L0 (LQ-7, D677): the row of a type as a faction fields it: the table's row with the faction's overrides written over it
	 * (Tools/Data/FactionOverrides.csv: name, cost, time, mesh...), built once and kept. The table's own row (the same pointer)
	 * when the faction overrides nothing of the type, the Dawn included: two Dawn slots read what they always read.
	 */
	const FHOLUnitTypeRow* FindTypeRow(FName TypeName, FName FactionKey) const;

	/**
	 * Types of the table in lexical order: the same list on the server and on the clients, so the unit replication
	 * sends a type as its index in it (D270).
	 */
	void GetTypeNames(TArray<FName>& OutTypeNames) const;

	/** Puts a birth request in the queue (D224); UHOLUnitBirthProcessor serves it at the next steps. True when the request was queued, false when it was refused (client, no count, unknown type, defeated slot D358). */
	bool RequestUnits(const FHOLUnitSpawnRequest& Request);

	/** Creates entities for the queued requests, up to the per-step budget (D224). Returns how many were created. */
	int32 ServeBirthRequests();

	/** Queues a destruction, applied by FlushDestructions() at the end of the step (D224). */
	void RequestDestroyUnits(TConstArrayView<uint32> UnitIds);
	/**
	 * A unit at 0 health (J7b.4): its population places are free from now on (the user's trial of J7b), not when it is
	 * destroyed DyingSteps later. Once is enough; GetPopulationByOwner skips it. Its death goes to the match statistics
	 * (C2), a kill for KillerPlayer (INDEX_NONE: nobody's).
	 */
	void MarkUnitDying(uint32 UnitId, int32 KillerPlayer = INDEX_NONE);
	/** GALADRIEL-2230 (D1029): logs the death of a living unit (owner, type, place, time) in a bounded list the script reads (UHOLUnitScriptLibrary::GetRecentDeaths); no rule here (lifetime, range and cap are HOLCorpseRules / HOLRaiseOrder). Call before MarkUnitDying. */
	void RecordUnitDeath(uint32 UnitId, const FVector& Location);
	/** The logged deaths, oldest first. */
	void GetDeathLog(TArray<FHOLUnitDeathRecord>& OutDeaths) const { OutDeaths = DeathLog; }
	/** A raised body leaves the log; false when the sequence is no longer there. */
	bool TakeDeath(int32 Sequence);
	/**
	 * GALADRIEL-0918 (D1029, p6): the places (Location, OwnerSlot) of the bodies TakeDeath raised since the last call, oldest first; the list
	 * is emptied. The displaying machine's reception takes them off the field (HOLCorpse::TakeNearest).
	 */
	void DrainBodiesTaken(TArray<FHOLUnitDeathRecord>& OutBodies);
	/** GALADRIEL-1300 (D184): queues the removal, alive and silent (no body), of every temporary unit whose time (FHOLUnitSpawnRequest::LifetimeSeconds) is up at Now (world seconds). Returns how many. */
	int32 ExpireTemporaryUnits(double Now);
	/** GALADRIEL-1300: one entry (the owner's slot) per living temporary unit, so the script counts them against its cap. */
	void GetTemporaryOwners(TArray<int32>& OutOwners) const;
	void RequestDestroyAllUnits();
	/**
	 * D358: a defeated slot collapses. Every living unit of Owner goes to 0 health and Dying (MarkUnitDying): the combat
	 * processor takes it on its dying path at its next step (FinishDying: its fall, then its body kept 30 s), as a unit
	 * killed in combat; its births waiting are dropped. Returns how many units were killed. V5.2: with a TypeName, only
	 * the living units of that type, no birth dropped (hol.Victory.KillKing).
	 */
	int32 KillUnitsOfOwner(uint8 Owner, FName TypeName = NAME_None);
	/**
	 * V5 (volcano): every living unit for which Doomed(UnitId, TypeName, Owner, Location, Radius) is true goes to 0 health and Dying, as
	 * KillUnitsOfOwner does (its death noted in the match statistics, a kill for nobody). Returns how many were killed.
	 */
	int32 KillUnitsWhere(TFunctionRef<bool(uint32 UnitId, FName TypeName, uint8 Owner, const FVector& Location, float Radius)> Doomed);
	/**
	 * GLORFINDEL-V4B (hol.Cheat.KillSelected): the living units among UnitIds go to 0 health and Dying as KillUnitsWhere does (a kill for nobody); an id that is
	 * unknown, already dying or already dead is skipped. Returns how many were killed.
	 */
	int32 KillUnitIds(TConstArrayView<uint32> UnitIds);
	/**
	 * V3.2: calls Visit(Owner, Location) for every living unit (not dying, health above 0), in one walk of the units; the
	 * births waiting are not there yet. Returns how many units were walked (the dying included).
	 */
	int32 ForEachLivingUnit(TFunctionRef<void(uint8 Owner, const FVector& Location)> Visit) const;
	/** F3: the same walk, with each unit's identifier and type (the fog's observers). */
	int32 ForEachLivingUnitWithType(TFunctionRef<void(uint32 UnitId, FName TypeName, uint8 Owner, const FVector& Location)> Visit) const;
	/** Destroys the queued units; returns how many were destroyed. Called at the end of the fixed step. */
	int32 FlushDestructions();

	/**
	 * L4 step 5: the necrotic rage of a Damned Warrior (HOLUnitAbility, UnitAbilities.csv), ordered like the player's button does it.
	 * Refused (false) for another type, a dying unit, under 30 health, during the cool-down, or on a client; the effect itself is
	 * applied by the combat processor from the NecroticRage morale effect (no RageMs).
	 */
	bool CastRage(uint32 UnitId, int32 RequiredOwner = INDEX_NONE);

	/**
	 * SAURON-1125b (Dawn A7, D919): the Virtuous Knight's challenge, the LIAISON of the script rule (HOLKnightChallenge.as computes EndStep from the table row).
	 * Refused (false) for another type, a dying unit, another owner, during the cool-down, or on a client; otherwise writes ChallengeEndStep, ChallengeRadiusCm and
	 * KnightChallengeCooldownMs on the Knight's combat fragment (the combat reads them: HOLCombat::FCandidate::bChallengesMe).
	 */
	bool CastKnightChallenge(uint32 UnitId, int32 RequiredOwner, int64 EndStep, float RadiusCm, int32 CooldownMs);

	/**
	 * GLORFINDEL-1131 (prio:57, D1091): the nearest recharge of the Defi among the LIVING Virtuous Knights of OwnerSlot: the smallest KnightChallengeCooldownMs left
	 * (ms), 0 when one of them is ready (never cast included) or when the slot has no Knight. The script rule HOLKnightChallenge::NoteCast mirrors it for the cell.
	 */
	int32 GetNearestKnightRechargeMs(int32 OwnerSlot);

	/**
	 * GALADRIEL-1435a (Q-curses-0932f = A, D937): the Necromancer's curse, the LIAISON of the script rule (HOLNecroCurse.as). Lays the NecroticCurse morale effect
	 * (Effects.csv: a Dealt malus, a duration, a radius) on every living unit of ANOTHER owner within that radius of the caster; the strength goes through
	 * UHOLSpecializationSubsystem::CurseStrengthOf (+25 % once bTowerResearched, never stacked). Returns how many units were cursed; 0 for another type, a dying
	 * caster, another owner than RequiredOwner (INDEX_NONE = any), or on a client.
	 */
	int32 CastNecroCurse(uint32 UnitId, int32 RequiredOwner, bool bTowerResearched);

	/**
	 * GALADRIEL-1415 (D950 / D958): the curse AIMED at the ground. Same rules as CastNecroCurse, but the zone (the NecroticCurse radius) is centred on Point, not on the
	 * caster; refused (0) when Point is further than AimRangeCm (2D) from the caster (a negative AimRangeCm = not aimed: centred on the caster, what CastNecroCurse does) (the script rule HOLNecroCurse::AimRangeCm sends it; the walk to the range is the
	 * script's pending cast, HOLRpcPlayer.as).
	 */
	int32 CastNecroCurseAt(uint32 UnitId, int32 RequiredOwner, bool bTowerResearched, const FVector& Point, float AimRangeCm);

	/** Entity of a unit identifier (D223); an invalid handle when the unit is gone. */
	FMassEntityHandle FindEntity(uint32 UnitId) const;
	/** Identifier of an entity, 0 when it is not a unit (the reverse table of D223). */
	uint32 FindUnitId(FMassEntityHandle Entity) const;
	/**
	 * J8a.3: the unit identifier of a slot's hero (a unit of the Hero armour category, HOLIsHero), noted at his birth; 0
	 * before it and once his entity is destroyed (still there while he is dying). The last one born for a slot.
	 */
	uint32 FindHeroUnit(int32 Slot) const;

	/** Identifiers of the units of a type, in creation order. */
	void GetUnitIdsOfType(FName TypeName, TArray<uint32>& OutUnitIds) const;
	/** Identifiers of every living unit, in creation order. */
	void GetAllUnitIds(TArray<uint32>& OutUnitIds) const;

	int32 GetNumUnits() const { return Units.Num(); }
	int32 GetNumPendingBirths() const { return BirthQueue.Num(); }
	void GetUnitCountsByType(TMap<FName, int32>& OutCounts) const;
	/**
	 * Population places taken by each player's units (J3, D282), births waiting in the queue included, the dying left out
	 * (MarkUnitDying): OutPopulation gets one entry per OwnerPlayer (D233) up to the highest one with a unit.
	 */
	void GetPopulationByOwner(TArray<int32>& OutPopulation) const;
	/**
	 * Living units of each player (the dying and the births waiting left out), workers (a CarryCapacity) apart from the
	 * others: one entry per OwnerPlayer up to the highest one with a unit (the match statistics, C2).
	 */
	void GetLivingCountsByOwner(TArray<int32>& OutWorkers, TArray<int32>& OutMilitary) const;
	/** Whether units of this type gather (a CarryCapacity): a worker for the match statistics (C2). */
	bool IsWorkerType(FName TypeName) const;
	/** "3 units: #1 Peasant slot 0 at (x, y, z) LOD 0 visible, drawn as instances; ...", the first MaxUnits (hol.Units.Report). */
	FString DescribeUnits(int32 MaxUnits) const;
	/** The units simulated here (solo, server), where they are (J4: what the player selects and orders in solo). */
	void GetUnitViews(TArray<struct FHOLUnitView>& OutUnits) const;
	/** One unit simulated here; false when it is gone. */
	bool GetUnitView(uint32 UnitId, struct FHOLUnitView& OutUnit) const;
	/** The type of a unit simulated here, garrisoned or not (GetUnitView skips the garrisoned); NAME_None when the unit is gone. */
	FName GetUnitTypeName(uint32 UnitId) const;
	/** ELROND-0955 (D89): born outside the population (the crusaders, FHOLUnitSpawnRequest::bOutsidePopulation): the player gives them no order. False for a unit that is gone. */
	bool IsOutsidePopulation(uint32 UnitId) const;
	/**
	 * CELEBORN-2245 (D89, the crusaders are "ephemeral"): queues the removal (alive and silent, no body: RequestDestroyUnits) of every living unit of Owner born
	 * outside the population and not temporary (the temporary ones, LifetimeSeconds, keep their own clock). Applied by FlushDestructions. Returns how many were queued.
	 */
	int32 RemoveOutsidePopulationUnitsOf(uint8 Owner);

	/**
	 * F7 lot 2 (FortificationsInProgress.md, D693): puts a unit in a building's garrison (null Building: back on the field), server and solo,
	 * without any check (UHOLGarrisonSubsystem applies the rule). A garrisoned unit leaves the views (GetUnitViews, GetUnitView: neither
	 * selected, ordered nor aimed at) and keeps its population place (GetPopulationByOwner). False for an unknown unit.
	 */
	bool SetGarrison(uint32 UnitId, AHOLBuilding* Building);
	/** The building a unit is garrisoned in; null on the field or unknown. */
	AHOLBuilding* GetGarrison(uint32 UnitId) const;
	/** The units garrisoned in a building, in identifier order. */
	void GetGarrisonUnitIds(const AHOLBuilding* Building, TArray<uint32>& OutUnitIds) const;

	/**
	 * FORTIFICATIONS prio:251 (D24): puts a unit on the wall walk of a wall segment (null Segment: back on the ground), server and solo, without any
	 * check (the access rule is the script's HOLRampart::MayClimb). The unit carries FHOLOnRampartTag and is listed in the segment's RampartOccupants.
	 * False for an unknown unit.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rampart")
	bool SetOnRampart(int32 UnitId, AHOLBuilding* Segment);
	/** Whether the unit stands on a wall segment's wall walk now (false: on the ground, or unknown). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rampart")
	bool IsOnRampart(int32 UnitId) const;
	/** A unit record without a Mass body (tests of the identifier table, HOLTestWorld::AddBodylessUnit): returns its identifier. */
	uint32 RegisterBodylessUnit(FName TypeName, uint8 OwnerPlayer);

	/**
	 * S5 (Reinforced Ram, GDD 11.1; Veterans, D695): the percent a slot's technologies add to the health of units of this type (0 for a type
	 * that no technology changes, HOLSiege::GetHealthStat: the Ram reads RamHealth, a unit of the base CoreUnitHealth). Server and solo only:
	 * the clients do not know the other players' technologies.
	 */
	int32 GetTechnologyHealthPercent(const FHOLUnitTypeConstants& Constants, int32 Slot) const;
	/**
	 * S5: a slot's technologies changed the percent of the health statistic Stat (RamHealth, CoreUnitHealth) from Before to After
	 * (AHOLPlayerState::AddTechnology): kept for the births and views, and the living units that read Stat (HOLSiege::GetHealthStat) gain the
	 * difference of their maximum, as a hero levelling up (HOLHeroXP::GetHealthAfterLevelUp), the damage they took staying. Returns how many it raised.
	 */
	int32 ApplyTechnologyHealth(int32 Slot, FName Stat, int32 Before, int32 After);
	/**
	 * Development (hol.Cheat.Wound, scenarios of the heal): every living unit of Slot, but the King, goes to Percent (1-100) of its maximum
	 * health. Returns how many it wounded.
	 */
	int32 WoundUnits(int32 Slot, int32 Percent);

	/** Restarts the draw of birth positions: two stress tests in one process start from the same crowd (D230). */
	void ResetSpawnSeed() { SpawnRandom.Initialize(SpawnSeed); }
	/** Restarts it from a given seed: a test scenario's births laid out the same whatever was born before it (hol.Units.SpawnSeed). */
	void ResetSpawnSeed(const int32 Seed) { SpawnRandom.Initialize(Seed); }

	/** Mass entity template of a type, built once from its row and cached (D225); nullptr for an unknown type. */
	const FMassEntityTemplate* FindTemplate(FName TypeName, EHOLUnitTemplateKind Kind = EHOLUnitTemplateKind::Simulation, FName FactionKey = NAME_None);

	/**
	 * L2 (LQ-7): the row of a type as the faction of a slot fields it (FindTypeRow(TypeName, the slot's faction)): the table's own
	 * row when the slot's faction overrides nothing of it. What a unit of that slot is born with, pays and is called.
	 */
	const FHOLUnitTypeRow* FindTypeRowFor(FName TypeName, int32 OwnerPlayer) const;

	/**
	 * L2: the key a template of a type is cached under for a faction: the type's name when the faction's row builds the same constants
	 * as the table's (a name or a cost override: nothing to build twice), else the name with the faction's key ("Spearman@Legions":
	 * health, attack, speed or mesh of its own, so a template of its own).
	 */
	FName GetTemplateKey(FName TypeName, FName FactionKey) const;

	/** L2 (client model): whether the template of a type for a faction is built (cached under GetTemplateKey). */
	bool HasTemplate(FName TypeName, EHOLUnitTemplateKind Kind, FName FactionKey = NAME_None) const;

	/**
	 * L2 (client model): builds, for the kind this world uses, the templates the factions' overrides give a model of their own
	 * ("Spearman@Legions": health, speed or mesh of the faction's), with their assets, so that the first unit of a faction
	 * loads nothing in the middle of the match. Called by PreloadTypes after the table's own types.
	 */
	void PreloadFactionTemplates(EHOLUnitTemplateKind Kind);

protected:
	virtual bool DoesSupportWorldType(const EWorldType::Type WorldType) const override;
	virtual void OnWorldBeginPlay(UWorld& InWorld) override;
	virtual void Deinitialize() override;

private:
	/** A unit of the identifier table (D223). */
	struct FHOLUnitRecord
	{
		FMassEntityHandle Entity;
		FName TypeName;
		uint8 OwnerPlayer = 0;
		/** At 0 health, waiting for its destruction (MarkUnitDying): no population place. */
		bool bDying = false;
		/** Born outside the population (FHOLUnitSpawnRequest::bOutsidePopulation): no place, ever. */
		bool bOutsidePopulation = false;
		/** GALADRIEL-1300: world time (s) at which a temporary unit is removed (FHOLUnitSpawnRequest::LifetimeSeconds); 0 = permanent. */
		double ExpiresAt = 0.0;
		/** F7 lot 2: the building it is garrisoned in (SetGarrison); null on the field. A building gone lets it back into the views. */
		TWeakObjectPtr<AHOLBuilding> Garrison;
		/** FORTIFICATIONS prio:251: the wall segment whose wall walk it stands on (SetOnRampart); null on the ground. */
		TWeakObjectPtr<AHOLBuilding> OnRampart;
	};

	const UDataTable* GetTypeTable() const;
	/**
	 * Builds the template of every type of the table, the kind this world uses (display entities on a client), with
	 * their mesh and animation provider, while the map loads: the first birth of a type loads nothing in the match.
	 */
	void PreloadTypes(UWorld& InWorld);
	/** Births created in one step: the setting, or the whole queue when it is 0 (stress tests measure the peak). */
	int32 GetBirthBudget() const;
	void CreateUnitEntities(const FHOLUnitSpawnRequest& Request, const FMassEntityTemplate& Template, int32 Count);

	/** Identifiers and their entities (D223), plus the reverse lookup. */
	TMap<uint32, FHOLUnitRecord> Units;
	TMap<FMassEntityHandle, uint32> EntityToId;
	/** J8a.3: each slot's hero (FindHeroUnit), by OwnerPlayer. */
	TMap<uint8, uint32> HeroUnitBySlot;
	uint32 NextUnitId = 1;
	/** S5: each slot's percent on the health of the types a technology changes, by statistic (the Ram's RamHealth, the base's CoreUnitHealth); empty = none. */
	TMap<FName, TArray<int32>> TechnologyHealthPercent;

	/** Births waiting for their share of the per-step budget, and units to destroy at the end of the step (D224). */
	TArray<FHOLUnitSpawnRequest> BirthQueue;
	TArray<uint32> PendingDestruction;

	/** One Mass entity configuration, so one archetype, per type, built from the table (D225). */
	TMap<FName, TSharedPtr<struct FMassEntityConfig>> TemplateCache;
	/** The same, drawing only, for a client's display entities (D271). */
	TMap<FName, TSharedPtr<struct FMassEntityConfig>> DisplayTemplateCache;
	/** The same for the bodies (J7c, bodies kept 30 s). */
	TMap<FName, TSharedPtr<struct FMassEntityConfig>> CorpseTemplateCache;
	/** Fingerprint of each type's constants (D222), to catch two types sharing one copy. */
	TMap<uint32, FName> ConstantsCrcToType;
	/** PreloadTypes() ran: a template built from now on is a load in the middle of the match (logged as a warning). */
	bool bTypesPreloaded = false;
	/** Keeps the traits alive: FMassEntityConfig is held outside of a UPROPERTY. */
	UPROPERTY(Transient)
	TArray<TObjectPtr<UMassEntityTraitBase>> Traits;

	/** A UPROPERTY, so that the garbage collector keeps the table (J3: the HUD and the production read it all along). */
	UPROPERTY(Transient)
	mutable TObjectPtr<const UDataTable> CachedTypeTable = nullptr;
	mutable bool bTypeTableLookedUp = false;

	/** L0: the rows with a faction's overrides, by faction then type; dropped when the faction tables change (HOLFactionRules::GetTableVersion). */
	mutable TMap<FName, TMap<FName, TSharedPtr<FHOLUnitTypeRow>>> FactionRows;
	mutable int32 FactionRowsVersion = 0;

	/** Birth positions come from a fixed seed, so two runs of a stress test are comparable (D230). */
	static constexpr int32 SpawnSeed = 1066;
	FRandomStream SpawnRandom{ SpawnSeed };
	/** GALADRIEL-2230: the bounded log of deaths (RecordUnitDeath), 512 at most. */
	TArray<FHOLUnitDeathRecord> DeathLog;
	/** GALADRIEL-1300: a temporary unit was born (ExpireTemporaryUnits walks the units only then). */
	bool bAnyTemporary = false;
	int32 NextDeathSequence = 1;
	/** GALADRIEL-0918: the deaths TakeDeath raised, read once by DrainBodiesTaken; 64 at most (a machine that draws nothing never drains). */
	TArray<FHOLUnitDeathRecord> BodiesTaken;
};
