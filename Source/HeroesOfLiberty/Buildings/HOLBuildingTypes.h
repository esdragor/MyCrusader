// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Engine/DataTable.h"
#include "Engine/DeveloperSettings.h"
#include "Match/HOLResources.h"
#include "HOLBuildingTypes.generated.h"

class UStaticMesh;

/**
 * Where a building stands in its construction (J6, D311, D312), replicated with it. The main centres (and the camps
 * the stress tests place by code) are born finished; a building placed by a player is born a foundation.
 */
UENUM(BlueprintType)
enum class EHOLConstructionState : uint8
{
	/** Placed and paid (D311): a flat outline on the ground, no work yet; never blocks the navmesh (D312). */
	Foundation,
	/** Its first work done (J6a.4): blocks the navmesh, rises from the ground; still gives nothing. */
	UnderConstruction,
	/** Serves its owner: population (D83), deposit (D296), production. */
	Finished,
};

/**
 * What a building is for (D30, the user's trial of J6a.5): F1 selects the player's military buildings, F2 its economic
 * ones, F3 its technological ones. The centre, houses and camps are economic (§ 17), the Barracks military (J7-Q2).
 */
UENUM(BlueprintType)
enum class EHOLBuildingCategory : uint8
{
	Economic,
	Military,
	Technological,
};

/**
 * The provisional shape of a building with no final model (D261, AR-Q2b): made of the engine's basic pieces, its tops at
 * the owner's colour (what the RTS camera sees from above).
 */
UENUM(BlueprintType)
enum class EHOLBuildingShape : uint8
{
	/** D261: a block and a central tower (the centres, houses, camps, the Barracks). */
	BlockAndTower,
	/** AR-Q2b, the Archery range: a low shelter along one side, three straw targets standing in the yard. No tower. */
	Range,
};

/**
 * One building type (D260): a row of /Game/Buildings/BuildingTypes, imported from Tools/Data/BuildingTypes.csv by
 * Tools/Editor/make_building_types.py, like the unit types (D221, D227). The values are provisional by nature and
 * are balanced in the CSV.
 */
USTRUCT(BlueprintType)
struct HEROESOFLIBERTY_API FHOLBuildingTypeRow : public FTableRowBase
{
	GENERATED_BODY()

	/** Shown to the player (J3 panel) and in the logs. */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Display")
	FText DisplayName;

	/** L0 (LQ-7, D677): the factions that build it: `Common` (every faction, the default) or the keys of those that do (`Dawn`; several joined by ';'). */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Faction")
	FName Faction = TEXT("Common");

	/** Ground footprint (cm), X by Y: whole tiles (UHOLBuildingSettings::TileSize, D311). */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Building", meta = (ForceUnits = "cm"))
	FVector2D Footprint = FVector2D(1200.0, 1200.0);

	/** Height of the provisional shape (cm). */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Building", meta = (ClampMin = "1", ForceUnits = "cm"))
	float Height = 1000.f;

	/** Health points (D312: they grow with the work; D345: damage takes them off, destroyed at 0). */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Building", meta = (ClampMin = "1"))
	int32 MaxHealth = 2000;

	/** Armour against ranged attacks (D345: 40 for every building): an arrow loses this much, 1 damage at least. */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Building", meta = (ClampMin = "0"))
	int32 RangedArmor = 40;

	/**
	 * D692 / D1001 (ELROND-1304 stub, NOT COMPILED): percent of a melee or hero blow that reaches the building, 100 = all of it (every
	 * row today), 0 = only siege hurts it (StoneWall), between = reduced melee (TowerWood, Palisade, PalisadeGate). Siege always
	 * deals its full damage; ranged keeps RangedArmor. STUB: read by nothing yet (GetBuildingDamage ignores it).
	 */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Building", meta = (ClampMin = "0", ClampMax = "100"))
	int32 MeleeDamagePercent = 100;

	// AR0-d2 (3): no Mesh column any more; the final model is the type's DA_Art (HOLArtVisual::ResolveMesh), none = the
	// provisional shape of D261 (a block and a tower, the top at the owner's colour).

	/** Population places the building gives its owner (D83: the centres give a base, the houses add to it). */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Production", meta = (ClampMin = "0"))
	int32 PopulationProvided = 0;

	/**
	 * F7 (D693, D793 Q1 A): garrison places, 0 = no garrison. Read by the script's rule (HOLGarrison::SlotsOf, Script/Garrison/
	 * HOLGarrisonRules.as); 0 on every row until the towers exist (F8, F10, F12 plan 3 / 5 / 8).
	 */
	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Garrison", meta = (ClampMin = "0"))
	int32 GarrisonSlots = 0;

	/** Unit types the building produces (rows of the unit type table), in the order of its command grid (D30). */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Production")
	TArray<FName> Produces;

	/** Longest production queue (D283). */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Production", meta = (ClampMin = "1"))
	int32 MaxQueue = 5;

	/**
	 * Resources its owner's gatherers bring to it (J5, D296): the main centre takes the four, the lumber camp wood,
	 * the mining camp stone and gold (D310). Empty: not a deposit.
	 */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Gathering")
	TArray<EHOLResource> Accepts;

	bool AcceptsResource(const EHOLResource Resource) const { return Accepts.Contains(Resource); }

	/** What placing its foundation costs (D311: taken at placement, given back if cancelled or lost unfinished: the share not built, D345). */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Construction")
	FHOLResources Cost;

	/** Construction time (s) for a single builder (D312); more builders shorten it, less and less (HOLConstruction). */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Construction", meta = (ClampMin = "0", ForceUnits = "s"))
	float BuildTime = 0.f;

	/**
	 * Its cell in the construction grid of the builders (D313), in the panel of its age: the grid of D30 read row by row,
	 * its row its category's (A Z E R economic, Q S D F military, W X C V technology). In the table: 0 = A (the House),
	 * 1 = Z (the Lumber camp), 2 = E (the Mining camp), 3 = R (the Mill), 4 = Q (the Barracks), 5 = S (the Archery range);
	 * 8 = W (the Farm, IA1.2-Q1: the economic row of age I is full) ... 11 = V. -1: nobody builds it (the main centre comes
	 * with the map).
	 */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Construction", meta = (ClampMin = "-1", ClampMax = "11"))
	int32 BuildGridSlot = INDEX_NONE;

	/** Its age (0 to 3: Fondation, Essor, Puissance, Légende, GDD § 11.1): the tab of the builders' grid it is in (I to IV). */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Construction", meta = (ClampMin = "0", ClampMax = "3"))
	int32 Age = 0;

	bool IsBuildable() const { return BuildGridSlot != INDEX_NONE; }

	/** Its category (D30): the F key that selects it with the others of its kind (F1 military, F2 economic, F3 technological). */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Display")
	EHOLBuildingCategory Category = EHOLBuildingCategory::Economic;

	/** Units walk over it and stop on it, finished or not (IA1.2, the farm, IA1.2-Q3): it never blocks the navmesh. */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Building")
	bool Walkable = false;

	/**
	 * The source it is born with once finished and loses when destroyed (IA1.2): a row of the source type table, linked
	 * (the farm's FarmField). None: no source of its own.
	 */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Gathering")
	FName Source;

	/** Its provisional shape while its DA_Art has no mesh (AR-Q2b): the block and tower of D261 by default. */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Presentation")
	EHOLBuildingShape Shape = EHOLBuildingShape::BlockAndTower;

	/**
	 * F2 (D383, D523): radius (cm) of its sight once finished, a disc around its centre (HOLVisionRules): houses, camps,
	 * mill and farm 5 tiles, production 8, the main centre 16 (provisional). A site sees half as far, rubble nothing (F3).
	 */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Vision", meta = (ClampMin = "0", ForceUnits = "cm"))
	float SightRadius = 0.f;

	/**
	 * F8 (D884): damage of ONE arrow shot by this building, 0 = the building does not shoot (every row but TowerWood). DATA ONLY: no
	 * processor reads it yet (the building fire is a later C++ lot); the number of arrows per occupant is not decided here.
	 */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Attack", meta = (ClampMin = "0"))
	int32 BuildingAttack = 0;

	/** F8 (D884): seconds between two shots of the building (1.625 for TowerWood), 0 with no attack. Data only, read by nothing yet. */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Attack", meta = (ClampMin = "0", ForceUnits = "s"))
	float BuildingAttackInterval = 0.f;

	/** F8 (D884): reach (cm) of its shots (3000 for TowerWood), 0 with no attack. Data only, read by nothing yet. */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Attack", meta = (ClampMin = "0", ForceUnits = "cm"))
	float BuildingAttackRange = 0.f;

	/** F8 (D884): true = it shoots even with nobody inside (TowerWood), false = it shoots only when garrisoned. Data only, read by nothing yet. */
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Attack")
	bool BuildingFiresEmpty = false;
};

class UWorld;

/** A type builders build: its cell in the builders' grid (4 to 11, the page under the tabs) and its age tab (0 to 3). */
struct FHOLBuildable
{
	FName TypeName;
	int32 Cell = INDEX_NONE;
	int32 Age = 0;
	/** Built whatever the tier reached: its age page opens for it alone (a Nomad seat's first forum, D797). */
	bool bAlwaysOpen = false;
};

/** Where the building type table lives (DefaultGame.ini). */
UCLASS(config = Game, defaultconfig, meta = (DisplayName = "HeroesOfLiberty Buildings"))
class HEROESOFLIBERTY_API UHOLBuildingSettings : public UDeveloperSettings
{
	GENERATED_BODY()

public:
	/** Building type table (D260): one row per type. Nothing builds without it. */
	UPROPERTY(config, EditAnywhere, Category = "Buildings")
	TSoftObjectPtr<UDataTable> BuildingTypesTable;

	/**
	 * Gap (cm) every unit's body keeps from a building's footprint (D310, J6a.1), the same for every building: the
	 * navmesh's forbidden area is the footprint widened by it (the navmesh widens it again by the agent's radius, the
	 * largest body). A body pushed into a footprint anyway is put back against its wall (UHOLFootprintKeepOutProcessor).
	 */
	UPROPERTY(config, EditAnywhere, Category = "Buildings", meta = (ClampMin = "0", ForceUnits = "cm"))
	float BodyClearance = 25.f;

	static float GetBodyClearance() { return FMath::Max(0.f, GetDefault<UHOLBuildingSettings>()->BodyClearance); }

	/**
	 * How far (cm) a building's body stands inside its tiles, on every side, whatever its size (D324, the user's rule of
	 * 2026-10-17). The tiles (the table's Footprint) are what it occupies: grid, placement, overlaps, map, anti-rush, the
	 * placement ghost's validity. The body (HOLConstruction::GetBodySize) is what blocks (its visible shape is wider,
	 * VisualInset): the navmesh's forbidden area (widened by BodyClearance, D310), the footprints' guard, the builders' and the
	 * deposits' spots, the ways a new building cuts (J6b.2). Two neighbours whose tiles touch leave twice this between their
	 * bodies: room for one Peasant (1.2 m wide), not for two abreast.
	 */
	UPROPERTY(config, EditAnywhere, Category = "Buildings", meta = (ClampMin = "0", ForceUnits = "cm"))
	float BodyInset = 105.f;

	static float GetBodyInset() { return FMath::Max(0.f, GetDefault<UHOLBuildingSettings>()->BodyInset); }

	/** The body of a building whose tiles measure Footprint (D324): inset by BodyInset on every side. */
	static FVector2D GetBodySize(const FVector2D& Footprint);

	/**
	 * How far (cm) a building's visible shape stands inside its tiles, on every side, whatever its size (D324 refined, the
	 * user's rule of 2026-10-17: what is seen fills at least 90 % of the tiles). Its provisional shape (D261), its slab and
	 * rising site, its planned ghost, the placement ghost's volume edges, its selection frame and the click (its pieces) use
	 * it; everything that blocks or places units keeps the body (BodyInset), narrower: Peasants walk a little into the
	 * shape, still one at a time between two neighbours.
	 */
	UPROPERTY(config, EditAnywhere, Category = "Buildings", meta = (ClampMin = "0", ForceUnits = "cm"))
	float VisualInset = 30.f;

	static float GetVisualInset() { return FMath::Max(0.f, GetDefault<UHOLBuildingSettings>()->VisualInset); }

	/** The visible shape of a building whose tiles measure Footprint (D324 refined): inset by VisualInset on every side. */
	static FVector2D GetVisualSize(const FVector2D& Footprint);

	/**
	 * Side of a tile (cm, D311, user's choice of 2026-10-16; 4 m since D344, 3 m before): the placement grid. Footprints
	 * are whole tiles (main centre 4 x 4, houses and camps 2 x 2), their corners on the grid lines, the main centres included (placed on it
	 * at their start, AHOLStartSlot::GetMainCentreLocation): every building lines up and touches its neighbours.
	 */
	UPROPERTY(config, EditAnywhere, Category = "Construction", meta = (ClampMin = "1", ForceUnits = "cm"))
	float TileSize = 400.f;

	static double GetTileSize() { return FMath::Max(1.0, static_cast<double>(GetDefault<UHOLBuildingSettings>()->TileSize)); }

	/**
	 * Anti-rush radius (cm, D22): no footprint may come nearer than this to the middle of an enemy main centre.
	 * Indicative, to tune in test: start slots are 115 m apart at 8 players, the contested veins ~60 m from each.
	 */
	UPROPERTY(config, EditAnywhere, Category = "Construction", meta = (ClampMin = "0", ForceUnits = "cm"))
	float AntiRushRadius = 4000.f;

	/**
	 * Diminishing returns of several builders (D312): N builders work N^BuilderExponent times as fast as one.
	 * 0.63 (ln 2 / ln 3): 3 builders twice as fast, 2 x1.55, 4 x2.4, 6 x3.1, 10 x4.3. 1 = each as useful as the first.
	 */
	UPROPERTY(config, EditAnywhere, Category = "Construction", meta = (ClampMin = "0", ClampMax = "1"))
	float BuilderExponent = 0.63f;

	/** V2 (D352): a main forum that fell lies in ruin this long (s), unbreakable and inert, before its rebuilding starts. */
	UPROPERTY(config, EditAnywhere, Category = "Forum", meta = (ClampMin = "0", ForceUnits = "s"))
	float ForumRuinTime = 30.f;

	/** V2 (D352): its rebuilding alone (s); each Peasant adds by BuilderExponent, one as much as the rebuilding alone. */
	UPROPERTY(config, EditAnywhere, Category = "Forum", meta = (ClampMin = "1", ForceUnits = "s"))
	float ForumRebuildTime = 120.f;

	/** V2 (D349): a main forum's lives are 2 + this tier - its falls (no tier in the game yet: 0, 2 lives). */
	UPROPERTY(config, EditAnywhere, Category = "Forum", meta = (ClampMin = "0"))
	int32 ForumLivesTier = 0;

	/** V3 (D348): a main forum down held this long (s) by attackers without contest has its foundations razed, a new fall. */
	UPROPERTY(config, EditAnywhere, Category = "Forum", meta = (ClampMin = "0.1", ForceUnits = "s"))
	float ForumHoldTime = 60.f;

	/** V3 (V3-Q3): with no attacker in the zone, the hold goes back down this many seconds a second (rounded to whole steps). */
	UPROPERTY(config, EditAnywhere, Category = "Forum", meta = (ClampMin = "0"))
	float ForumHoldDecay = 2.f;

	/** V3.2 (V3-Q1): the hold's zone reaches this far from the forum's edge (cm). */
	UPROPERTY(config, EditAnywhere, Category = "Forum", meta = (ClampMin = "0", ForceUnits = "cm"))
	float ForumHoldRadius = 1200.f;

	/** The row of a type, or null (logged) if the table or the row is missing. */
	static const FHOLBuildingTypeRow* FindType(FName TypeName);

	/** The types builders build, each with its cell in their grid and its age tab (BuildGridSlot, Age, D313), in the table's order. */
	static void GetBuildableTypes(TArray<FHOLBuildable>& OutTypes, FName FactionKey = NAME_None);

	/**
	 * What a slot's builders build (the command grid's list): its faction's types (GetBuildableTypes), and, for a Nomad seat with no
	 * forum yet (IsFirstForumOpen), the main centre at age I in the cell hol.Nomad.ForumCell (BUG nomad_start point 1, 2026-11-14).
	 */
	static void GetBuildableTypesForSlot(const UWorld* World, int32 Slot, TArray<FHOLBuildable>& OutTypes);

	/** A Nomad seat with no complete forum and no forum foundation of its own: it may place its first forum (an exception to tier 1). */
	static bool IsFirstForumOpen(const UWorld* World, int32 Slot);

	/** A slot may place this type: a buildable row (D313), or the main centre while its first forum is open. */
	static bool IsBuildableBy(const UWorld* World, FName TypeName, int32 Slot);

	/** What placing this type costs the slot: the table's cost, but the secondary centre's price (D783, script) for a Nomad seat's first forum. */
	static FHOLResources GetBuildCost(const UWorld* World, FName TypeName, int32 Slot);
};

/** Row names of the building type table used by the code. */
namespace HOLBuildingTypeNames
{
	inline const FName MainCentre(TEXT("MainCentre"));
	/** The secondary centre (D879, SC3): a forum more, without the anti-rush zone of the main centre (D22). */
	inline const FName SecondaryCentre(TEXT("SecondaryCentre"));
	/**
	 * "Any centre" (D879): the main centre or a secondary one. The one source of every C++ use of a centre that is not "main forum only"
	 * (HOLConstruction::SendsBuildersToGather, the Nomad first-forum bit of HOLBuildProcessor); the script twin is HOLCentreKind::IsCentre.
	 */
	inline bool IsCentre(const FName TypeName)
	{
		return TypeName == MainCentre || TypeName == SecondaryCentre;
	}
	/**
	 * Which of these building types a "the player's centre" read takes (D879 option A, SC3): the index of the first MainCentre, else of the
	 * first other centre (a player whose forum is lost or not yet placed still has its secondary one), else INDEX_NONE. Used by
	 * UHOLControllerReadLibrary::FindMainCentre, the single source of the console commands and the script RPC reads. The enemy / AI / Nomad
	 * rules stay "main forum only" (SC6).
	 */
	inline int32 FindCentreIndex(const TArray<FName>& Types)
	{
		const int32 Main = Types.IndexOfByKey(MainCentre);
		if (Main != INDEX_NONE)
		{
			return Main;
		}
		return Types.IndexOfByPredicate([](const FName Type) { return IsCentre(Type); });
	}
	/** +10 population (D83, D310). */
	inline const FName House(TEXT("House"));
	/** Wood deposit (D310); S7 places some by code. */
	inline const FName LumberCamp(TEXT("LumberCamp"));
	/** Stone and gold deposit (D310). */
	inline const FName MiningCamp(TEXT("MiningCamp"));
	/** Food deposit, the food camp (D346): on R of the Peasant's grid. */
	inline const FName Mill(TEXT("Mill"));
	/** Military (J7-Q2): produces the Spearman and the Man-at-arms; on R of the Peasant's grid (J7a.2). */
	inline const FName Barracks(TEXT("Barracks"));
	/** Food (IA1.2): walked over, born with its FarmField; on W of the Peasant's grid (IA1.2-Q1, the economic row is full). */
	inline const FName Farm(TEXT("Farm"));
	/** Military (AR-Q2a): the Barracks' double, its provisional shape a range (AR-Q2b). */
	inline const FName ArcheryRange(TEXT("ArcheryRange"));
	/** Economic, age II (M3, GDD 5.5): exchanges food, wood and stone for gold at the common rate; on A of the Peasant's grid, page II. */
	inline const FName Market(TEXT("Market"));
	/** Military, age II (S2, GDD 6.1, 11.1): produces the Ram and the Mangonel; on Q of the Peasant's grid, page II. */
	inline const FName SiegeWorkshop(TEXT("SiegeWorkshop"));
	/** Technological, tier 0 (SC-Q1 = B, D602): the Dawn's Sanctuary; the farm fields within 30 m of it give 15 % more food (HOLGather::GetSanctuaryFarmPercent). */
	inline const FName Sanctuary(TEXT("Sanctuary"));
	/** Military, off the grid until the Dawn's tier 1 path unlocks it (D690): the field chapel, a small Sanctuary; its farm bonus is the Sanctuary's and does not stack with it (HOLGatherProcessor RefreshDeposits). */
	inline const FName FieldChapel(TEXT("FieldChapel"));
}
