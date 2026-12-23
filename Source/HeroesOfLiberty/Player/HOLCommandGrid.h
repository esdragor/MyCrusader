// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "GenericPlatform/ICursor.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Buildings/HOLConstructionRules.h"
#include "Match/HOLResources.h"
#include "Match/HOLSpecializationView.h"
#include "Simulation/HOLHeroAbilityRules.h"
#include "Technologies/HOLTechnologyRules.h"

/** What a cell of the command grid does (D30, D313). */
enum class EHOLGridCommand : uint8
{
	None,
	/** Queues a unit at the player's selected building (J3, D282). */
	Produce,
	/** Starts the placement of a building (J6a.5, D313): the builders' grid, A house, Z lumber camp, E mining camp. */
	Build,
	/** Cancels the player's selected site, refunded (D311). */
	CancelConstruction,
	/** Attack-move (J7b.3): the next left click on the ground sends the soldiers there, taking on the enemies on the way. */
	AttackMove,
	/** Stop (J7b.3): the units stand, their orders, queue and fight forgotten. */
	Stop,
	/** Hold position (J7b.3): stop, then only enemies in reach, never a chase, until a move order. */
	Hold,
	/**
	 * A hero's ability (J8c.4, J8c-Q4): A Serrez les rangs (cast at once), Z Bannière de l'Aube (the next left click on the
	 * ground plants it, 16 m at most from the hero).
	 */
	HeroAbility,
	/** L4: orders the necrotic rage of the selection's Damned Warriors (Context.bRageUnit): the cell GetRageCell. */
	NecroticRage,
	/** Researches a technology at the player's selected building (T4, GDD 11): the technology row on W X C V, through the building's queue. */
	Research,
	/**
	 * M5 (Market, GDD 5.5): the selected finished Market sells 100 of Resource or buys with 100 gold (Shift: 500) at the common book's price;
	 * buy on A Z E (food, wood, stone), sell on Q S D (HOLCommandGrid::GetTradeCell).
	 */
	Trade,
	/** Mount / Dismount (Palier3InProgress.md G6 d): the selected engine that deploys is set up (bPack false) or packed up (bPack true). */
	Deploy,
	/** SP3 (GDD 13, D332, D684): the selected main Forum starts the unlock of Option at Tier (ServerStartSpecialization); free, 30/45/60 s. */
	Specialize,
	/** SP3 (D684): the running unlock is cancelled at no cost (ServerCancelSpecialization), the choice open again. */
	CancelSpecialization,
	/** D813 (Q-garrison-ui Q1 C): the selected finished building with occupants sends everyone out (RequestUngarrisonAllSelected); cell HOLCommandGridRules::GetUngarrisonAllCell. */
	UngarrisonAll,
	/** Sceau de lumiere (Monk, GLORFINDEL-1123a): the selection holds a Monk (Context.bMonkUnit); the cell and the ground aim stay in HOLCommandGridRules.as, the RPC call in script. */
	LightSeal,
	/** D923 (FARAMIR-1126m3): the Virtuous Knight's challenge (Context.bKnightUnit); cell HOLCommandGridRules::GetKnightChallengeCell (cell 8: key W, D997; Q stays the attack-move); cast without aim: the script's answer carries the ability id and the caster. */
	KnightChallenge,
	/** GALADRIEL-1435c: the Necromancer's curse (Context.bNecromancerUnit); cell HOLCommandGridRules::GetNecroCurseCell; cast without aim: the script's answer carries the ability id (HOLUnitAbilityTable::NecroticCurse) and the caster. */
	NecroticCurse,
	/** ELROND-1415 (D948, D956): the Templar crusade call, on the finished main Forum of a Templar seat (Context.bCrusadeSeat); cell HOLCommandGridRules::GetCrusadeCallCell; no aim, the executor runs the gesture hol.Crusade.Request (ServerCrusadeCall: the slot, the gold and the cooldown are the server's). */
	CrusadeCall,
	/** GALADRIEL-2230 (D1029 = A): the Necromancer raises the nearest corpse into a Skeleton (Context.bNecromancerUnit); cell HOLCommandGridRules::GetRaiseCorpseCell; no aim, the script's answer carries the ability id (HOLRaiseOrder::AbilityId) and the caster. */
	RaiseCorpse,
	/** GLORFINDEL-1044 (p219, D818 Q-patrol-follow): the patrol, case F of the units' orders panel (soldiers, no king alone); arms the ground click (aim mode 104, script HOLPatrolBridge); same number as EHOLGridCommandKind::Patrol. */
	Patrol,
	/** GLORFINDEL-1320 (D883, answer 2026-12-11): the alarm bell of the finished secondary centre (Context.bSecondaryCentre); cell HOLCommandGridRules::GetAlarmBellCell (key W); instant order, no aim: the executor garrisons the owner's Peasants near the building in it (UHOLControllerCommandLibrary::RequestAlarmBellSelected); same number as EHOLGridCommandKind::AlarmBell. */
	AlarmBell,
	/** CELEBORN-0935 (D36, D55, D1089): the Damned Lord's Great Harvest, level 10 cell of his kit (Context.bDamnedLord); cell HOLCommandGridRules::GetGreatHarvestCell; instant order, no aim: the script's answer carries the Lord, the executor calls the server RPC ServerCastGreatHarvest (rule, level and cool-down are the server's); same number as EHOLGridCommandKind::GreatHarvest. */
	GreatHarvest,
};

/** A cell's command and the type it names (the unit produced, the building placed). */
struct FHOLGridCommand
{
	EHOLGridCommand Command = EHOLGridCommand::None;
	FName TypeName;
	/** Build: the age of its panel (0 to 3); bGreyed: an age the player has not reached, shown greyed, a press does nothing. */
	int32 Age = INDEX_NONE;
	bool bGreyed = false;
	/** HeroAbility: which one; bGreyed while it is not open at the hero's level or cooling down (CooldownSeconds left). */
	EHOLHeroAbility Ability = EHOLHeroAbility::Aura;
	int32 CooldownSeconds = 0;
	/** Trade: the good (food, wood or stone) and the side (bBuy: bought with gold, else sold for gold). */
	EHOLResource Resource = EHOLResource::Food;
	bool bBuy = false;
	/** Deploy: the press packs the engine up (it is deploying or deployed), else it sets it up. */
	bool bPack = false;
	/** Specialize / CancelSpecialization (SP3): the tier (1 to 3) and its option (0 or 1); CancelSpecialization: the match time left. */
	int32 Tier = 0;
	int32 Option = INDEX_NONE;
	int32 RemainingMs = 0;

	bool IsNone() const { return Command == EHOLGridCommand::None; }
	bool operator==(const FHOLGridCommand& Other) const = default;
};

/** What the player is told when a command does not go through as asked (D313): a short message above the grid. */
enum class EHOLCommandFeedback : uint8
{
	None,
	/** The stock does not cover the cost: nothing done. */
	NotEnoughResources,
	/** The building's queue is full (D283): nothing queued. */
	QueueFull,
	/** No room in the population: queued, but the production waits (« Population maximale — construisez des maisons »). */
	PopulationFull,
	/** A red ghost clicked: nothing placed. */
	PlacementRefused,
	/** An F key (D30) while the player has no building of its category (« Aucun bâtiment militaire »): nothing selected. */
	NoBuilding,
	/** A technology the rules of GDD 11 refuse (Block): nothing queued. The stock and the full queue have their own kinds. */
	ResearchRefused,
};

struct FHOLCommandFeedback
{
	EHOLCommandFeedback Kind = EHOLCommandFeedback::None;
	/** NotEnoughResources: the first resource missing, in the order Food, Wood, Stone, Gold. */
	EHOLResource Resource = EHOLResource::Food;
	/** PlacementRefused: why. */
	EHOLPlacementRefusal Refusal = EHOLPlacementRefusal::None;
	/** NoBuilding: the category of the F key. */
	EHOLBuildingCategory Category = EHOLBuildingCategory::Economic;
	/** ResearchRefused: why. */
	HOLTechnology::EBlock Block = HOLTechnology::EBlock::None;

	bool IsNone() const { return Kind == EHOLCommandFeedback::None; }
	bool operator==(const FHOLCommandFeedback& Other) const = default;
};

/** D781: what a Market's trade cell shows it gives (HOLCommandGrid::GetTradeGain): « +Amount » then the logo of Logo. */
struct FHOLTradeGain
{
	int32 Amount = 0;
	EHOLResource Logo = EHOLResource::Gold;
};

/** What the command grid is read from: the player's selection as this machine knows it. */
struct FHOLGridContext
{
	/**
	 * The player's own building is selected: finished, it produces; not finished, its site may be cancelled. One of
	 * several shown together (bBuildingGroup: « Tous » or a subgroup of several, an F key, D30): its cells are read the
	 * same, never « Annuler » (a group is never cancelled at once), then merged with the others' (MergeCommands).
	 */
	bool bOwnBuilding = false;
	bool bBuildingGroup = false;
	bool bBuildingFinished = false;
	/** V2.3a: the main forum down (ruin or rebuilding): it produces nothing, nothing to cancel; its cells are empty. */
	bool bForumDown = false;
	/** M5: the building is a Market (HOLBuildingTypeNames::Market): finished, its cells are the trades' (GetTradeCell). */
	bool bMarket = false;
	TArray<FName> Produces;
	/** The technologies the building researches (T4), in the order of the technology table: its research row, from ResearchFirstCell. */
	TArray<FName> Researches;

	/** The technologies the owner has researched (D856: the script rule shows, per line of technologies, the next level not yet researched; the rule itself is in HOLCommandGridRules.as). */
	TArray<FName> Researched;
	/**
	 * The player's own selected units count at least one builder (a unit that gathers, CarryCapacity > 0: what the
	 * server checks for a build order, J6a.4).
	 */
	bool bBuilders = false;
	/**
	 * The player's own units are selected (J7b.3: stop, hold); among them soldiers (every type but the Peasant: attack-move,
	 * on Q, the builders' grid hidden: the user's trial of J7b).
	 */
	bool bOwnUnits = false;
	bool bSoldiers = false;
	/**
	 * Every selected unit is a King (V5.3, Regicide): no attack-move nor hold, which would have it take on enemies by itself;
	 * stop only (the move and the attack on an enemy unit are the right click's). A mixed selection keeps them for the
	 * others: the server then gives the King a plain move (HOLCombat::GetSearchRadius).
	 */
	bool bOnlyKings = false;
	/** G6 d: among the selected units, one deploys (HOLUnitView::DeployPhase >= 0); bDeployedAny: one is deploying or deployed (the button then packs up). */
	bool bDeployables = false;
	bool bDeployedAny = false;
	/** D813: the selected finished building holds at least one garrisoned unit (AHOLBuilding::GetGarrisonOccupants): the Sortir tous cell shows. */
	bool bGarrisonOccupied = false;
	/**
	 * The player's own hero is among the units commanded (J8c.4): his abilities on the grid on the right (HeroAbilityCell),
	 * read from his level and the seconds left of each ability's cool-down (indexed by EHOLHeroAbility; the owner's private
	 * sheet, J8-Q5).
	 */
	bool bHero = false;
	/** L4: a Damned Warrior is among the units commanded: the necrotic rage on the grid (GetRageCell). */
	bool bRageUnit = false;
	/** Sceau de lumiere: a Monk is among the units commanded (the cell is chosen by HOLCommandGridRules.as, no rule here). */
	bool bMonkUnit = false;
	/** D923: a Virtuous Knight is among the units commanded (the cell is chosen by HOLCommandGridRules.as). */
	bool bKnightUnit = false;
	/** GALADRIEL-1435c: a Necromancer is among the units commanded (the cell is chosen by HOLCommandGridRules.as). */
	bool bNecromancerUnit = false;
	/** CELEBORN-0935 (D1089): a Damned Lord is among the units commanded (the Great Harvest cell, chosen by HOLCommandGridRules.as). */
	bool bDamnedLord = false;
	/** ELROND-1415 (D948): the selected building is the main Forum of a Templar seat (the crusade call cell, chosen by HOLCommandGridRules.as; the rule also asks it finished). */
	bool bCrusadeSeat = false;
	/** GLORFINDEL-1320 (D883): the selected building is a secondary centre (the alarm bell cell, chosen by HOLCommandGridRules.as; the rule also asks it finished). */
	bool bSecondaryCentre = false;
	int32 HeroLevel = 0;
	int32 HeroCooldownSeconds[4] = {};
	/** The types builders build, their cell and their age (BuildGridSlot, Age of the building type table). */
	TArray<FHOLBuildable> Buildable;
	/** The last age the player has reached (P3: AHOLGameState::GetTier, the tier his hero level opens): the panels after it greyed. */
	int32 ReachedAge = 0;
	/** ELROND-1415 (File:20 item 5): the option the seat applied at specialization tier 1 (FHOLSpecializationView::GetChosen(1), -1 none): the script greys the lane buildings (Field Chapel) without their lane. */
	int32 FirstTierOption = INDEX_NONE;
	/** GALADRIEL-1040: the option applied at specialization tier 2 (GetChosen(2), -1 none): the Damned Pit is greyed without its tier 2 option. */
	int32 SecondTierOption = INDEX_NONE;
	/**
	 * SP3: the player's own main Forum is selected alone (finished, standing): its specialization cells (GetSpecializationCell). The tier
	 * whose choice it offers (SetSpecialization: 0 none), the option running there (INDEX_NONE none) and its match time left.
	 */
	bool bPrimaryForum = false;
	int32 SpecializationTier = 0;
	int32 SpecializationPendingOption = INDEX_NONE;
	int32 SpecializationRemainingMs = 0;
	/** D868: the EHOLFaction index of the Forum owner's seat (INDEX_NONE: unknown, two lanes); the script grid draws as many lanes as the faction has (3 for the Templars). */
	int32 SpecializationFaction = INDEX_NONE;
};

/** Where a key of the grid goes (the user's choice of 2026-10-21, AoE4's way): the grid on the right, the orders on the left. */
enum class EHOLGridKeyTarget : uint8
{
	/** Nothing (an age not reached, an empty cell of the chosen age). */
	None,
	/** The grid on the right: a building's production or its site's « Annuler ». */
	Grid,
	/** The orders' panel on the left: attack-move, stop, hold. */
	Orders,
	/** An age chosen (A Z E R, or a click on its header): its keys build. */
	Age,
	/** The ghost of TypeName, a building of the chosen age (a ghost shown before: replaced). */
	Build,
};

struct FHOLGridKeyResult
{
	EHOLGridKeyTarget Target = EHOLGridKeyTarget::None;
	/** The age chosen after the press (INDEX_NONE: none). */
	int32 ChosenAge = INDEX_NONE;
	/** Build: the building whose ghost starts. */
	FName TypeName;

	bool operator==(const FHOLGridKeyResult& Other) const = default;
};

/** What closes the chosen age (the user's 1st trial of G.1): the ghost placed or cancelled, Escape, another selection. */
enum class EHOLAgeEvent : uint8
{
	/** The ghost placed (a left click): the placement ends. */
	Placed,
	/** The ghost placed with Shift: the ghost kept for the next one, and the age. */
	PlacedKept,
	/** The ghost cancelled (Escape, a right click). */
	Cancelled,
	/** Escape with no ghost. */
	Escape,
	SelectionChanged,
};

/** One of the player's buildings in the cycle of an F key (D30): its rank (its type) and a key stable on this machine. */
struct FHOLCycleBuilding
{
	int32 Rank = 0;
	uint32 Key = 0;
};

/** One of the selected buildings that could take a unit (a group, D30): its queue, its limit, its key. */
struct FHOLQueueChoice
{
	int32 QueueLength = 0;
	int32 MaxQueue = 0;
	uint32 Key = 0;
};

/** One building of a group (an F key, D30), for its subgroups: its type, and whether it is a subgroup to itself. */
struct FHOLGroupMember
{
	FName TypeName;
	/** A main centre (the user's 2nd trial of J6a.5: « un forum n'a pas de catégorie ; deux forums sont distincts »). */
	bool bAlone = false;
};

/**
 * A subgroup of a group of buildings, the one Tab makes active (the user's 2nd trial of J6a.5, AoE4's way): « Tous »
 * (every building of the group), the buildings of one type, or one main centre alone. The selection stays the group.
 */
struct FHOLSubgroup
{
	bool bAll = false;
	/** None for « Tous ». */
	FName TypeName;
	/** Its buildings: their indices in the group, in the group's order. */
	TArray<int32> Members;

	bool operator==(const FHOLSubgroup& Other) const = default;
};

/**
 * What a cell of the grid shows of its command (the user's trial of J6a.5): its icon, its name while it has none; never
 * its cost, which only its tooltip gives (what is missing in red there), a greyed cell telling it cannot be paid.
 */
struct FHOLGridCellFace
{
	bool bIcon = false;
	bool bName = false;
	bool bCost = false;
};

/**
 * Pure rules of the command grid (D30, D281, D313), tested on their own: what each cell does for the selection, what
 * a cell shows, what a press tells the player when it does not go through, and the F keys: the player's buildings of a
 * category selected together, then the camera from one to the next (the user's trial of J6a.5); a group's subgroups
 * (Tab), whose cells merge, and the even spread of its production (the user's 2nd trial of J6a.5).
 */
namespace HOLCommandGrid
{
	/** Cells of the grid (A Z E R / Q S D F / W X C V), and of the orders' panel on its left (the same keys). */
	inline constexpr int32 NumCells = 12;
	/** The cell of a selected site's « Annuler » (V, bottom right: far from the keys that build). */
	inline constexpr int32 CancelCell = 11;
	/** The first cell of a building's research row (W X C V, the technology row of D30): its technologies follow, in table order. */
	inline constexpr int32 ResearchFirstCell = 8;
	/**
	 * The builders' panels (the user's trials of G.1, AoE4's way): the 4 ages side by side (I to IV, ages 0 to 3: Fondation,
	 * Essor, Puissance, Légende), each a medallion (its numeral, its key A Z E R) over its buildings at the places of their
	 * keys, all 12 cells (BuildGridSlot), one row per category (the user's 3rd trial of G.1): A Z E R economic, Q S D F
	 * military, W X C V technology (the F keys' F2 / F1 / F3); an age not reached greyed.
	 */
	inline constexpr int32 NumAges = 4;
	inline constexpr int32 GridColumns = 4;
	inline constexpr int32 NumGridRows = NumCells / GridColumns;
	/** M5: the goods a Market trades against gold, food, wood, stone (the first three EHOLResource). */
	inline constexpr int32 TradableGoods = 3;

	/**
	 * The row of the builders' panels where the buildings of Category stand: 0 economic, 1 military, 2 technology. One
	 * exception, written in the table (BuildGridSlot): the Farm, economic, on W (IA1.2-Q1: the economic row of age I is full).
	 */
	HEROESOFLIBERTY_API int32 GetCategoryRow(EHOLBuildingCategory Category);
	/**
	 * The units' orders, in the panel left of the grid at AoE4's places (the user's choice of 2026-10-21): Q attack-move
	 * (soldiers among the selection: a Peasant alone has none), S stop, V hold position.
	 */
	inline constexpr int32 AttackMoveCell = 4;
	inline constexpr int32 StopCell = 5;
	inline constexpr int32 HoldCell = 11;
	/** G6 d: Mount / Dismount, D (the cell is PROPOSED, Retours/Q-palier3-deploy-button.md: the orders' panel keeps Q S V). */
	inline constexpr int32 DeployCell = 6;

	/**
	 * The hero's abilities on the grid on the right (J8c-Q4, the top row: the units' orders are on the left): A Serrez les
	 * rangs, Z Bannière de l'Aube. INDEX_NONE for the passive aura (its box is the hero's block's alone).
	 */
	HEROESOFLIBERTY_API int32 GetHeroAbilityCell(EHOLHeroAbility Ability);
	/** L4: the cell of the necrotic rage, after the hero's two (to confirm against the AoE4 grid). */
	HEROESOFLIBERTY_API int32 GetRageCell();
	/** B2: reads one selected unit's type into the grid context: a Damned Warrior sets bRageUnit, a Monk sets bMonkUnit (what the player controller calls per selected unit). */
	HEROESOFLIBERTY_API void NoteSelectedUnitType(FHOLGridContext& Context, FName TypeName);
	/** CELEBORN-1101 (D1081, D1089): the hero level the grid reads (Context.HeroLevel). It is wanted for a carrier of the hero abilities (Context.bHero) AND for the Damned Lord (Context.bDamnedLord: not a carrier, yet his Great Harvest cell opens at a level); any other selection keeps 0. */
	HEROESOFLIBERTY_API void NoteHeroLevel(FHOLGridContext& Context, int32 Level);
	/** D1011: true for a unit type that can cast the Seal of Light: the Monk and the Dawn's Luminous Monk (the grid cell and the player controller's caster filter). */
	HEROESOFLIBERTY_API bool IsSealCasterType(FName TypeName);

	/** SP3: the default options of a tier's choice (D07: 2); a Templar seat has 3 commanderies (D131), drawn from FHOLGridContext::SpecializationFaction by HOLCommandGridRules.as. */
	inline constexpr int32 SpecializationOptions = 2;
	/**
	 * SP3: the cell of the Forum's grid that offers Option (0 or 1; the Templars' third lane shifts the row one cell left, 5 6 7, D868, HOLCommandGridRules.as): hol.UI.SpecializationCell (default 6, D then F: the middle row,
	 * free on a Forum; Retours/Q-specialization-ui.md), Option after it.
	 */
	HEROESOFLIBERTY_API int32 GetSpecializationCell(int32 Option);
	/**
	 * SP3: the tier whose choice the Forum offers, read from the owner's view (the server's board decides, D203): the running one,
	 * else the lowest tier not chosen when the hero has reached it (D785: tier N only once N-1 is applied), else 0.
	 */
	HEROESOFLIBERTY_API int32 GetOpenSpecializationTier(int32 PlayerTier, const FHOLSpecializationView& View);
	/** SP3: fills Context's specialization fields from the view (bPrimaryForum is the caller's). */
	HEROESOFLIBERTY_API void SetSpecialization(FHOLGridContext& Context, int32 PlayerTier, const FHOLSpecializationView& View);
	/**
	 * SP3: the name hol.HUD.Report gives a specialization cell (Â« SpecializeT1A Â», running Â« CancelSpecializationT1A Â»: tier, then
	 * option A or B), so a scenario waits for it in the standard HUD report; None for any other command.
	 */
	HEROESOFLIBERTY_API FName GetReportName(const FHOLGridCommand& Command);

	/**
	 * The cell of the Market's trade of Resource (food, wood, stone): the sales on the top row, A Z E, the purchases below, Q S D
	 * (the same keys as the units' orders on the left, another panel); INDEX_NONE for gold, which is the money.
	 */
	HEROESOFLIBERTY_API int32 GetTradeCell(EHOLResource Resource, bool bBuy);

	/**
	 * D781 (the user's REGLAGE on the trial `market`, 2026-11-11): what a trade cell shows under the good's name, « +X » then
	 * the logo of what the trade gives: the good for a purchase (Received units of it), gold for a sale (Received gold).
	 */
	HEROESOFLIBERTY_API FHOLTradeGain GetTradeGain(EHOLResource Resource, bool bBuy, int32 Received);
	/** « +96 »: the gain's amount as the cell writes it, before its logo (no « 100 or = X »). */
	HEROESOFLIBERTY_API FString GetTradeGainText(const FHOLTradeGain& Gain);

	/**
	 * The mouse cursor (the user's trial of A.2, AoE4's way): the red attack cursor (Crosshairs, SHOLAttackCursor) while
	 * the attack-move waits for its point (Q), the default arrow otherwise, placement mode included (its ghost shows it).
	 */
	HEROESOFLIBERTY_API EMouseCursor::Type GetMouseCursor(bool bAttackMoveArmed, bool bPlacing);

	/**
	 * What Cell of the grid on the right does: the selected building's production (finished) or its cancel cell (a site);
	 * the hero's abilities when he is among the units commanded (greyed below their level or cooling down); else nothing (the builders' are the age panels': GetAgeBuilding; the units' orders the orders' panel's: GetOrder).
	 * The rule is the script board's alone (UHOLCommandGridBoard): no board in a game world = an empty command + one log line per function and world.
	 */
	HEROESOFLIBERTY_API FHOLGridCommand GetCommand(const FHOLGridContext& Context, int32 Cell);

	/** What Cell of the orders' panel does: with own units and no building, attack-move with soldiers (Q), stop (S), hold (V). */
	HEROESOFLIBERTY_API FHOLGridCommand GetOrder(const FHOLGridContext& Context, int32 Cell);

	/** The builders' age panels are shown: builders selected, no soldier among them, no building. */
	HEROESOFLIBERTY_API bool IsBuildGrid(const FHOLGridContext& Context);

	/** Age (0 to 3) is reached: its panel's buildings may be placed. */
	HEROESOFLIBERTY_API bool IsAgeReached(const FHOLGridContext& Context, int32 Age);
	/** The age reached, or a page holding a type built whatever the tier (FHOLBuildable::bAlwaysOpen: a Nomad's first forum, D797). */
	HEROESOFLIBERTY_API bool IsAgeOpen(const FHOLGridContext& Context, int32 Age);
	/** The render opacity of a page not open (IsAgeOpen false): faded, its medallion locked. */
	inline constexpr float LockedAgePanelOpacity = 0.55f;
	/** The render opacity of Age's page: whole when open (IsAgeOpen), else LockedAgePanelOpacity. */
	HEROESOFLIBERTY_API float GetAgePanelOpacity(const FHOLGridContext& Context, int32 Age);

	/**
	 * The building at Cell (0 to 11) of the panel of Age, the builders' (IsBuildGrid): Build, its type, its age, greyed
	 * when the age is not reached; else nothing.
	 */
	HEROESOFLIBERTY_API FHOLGridCommand GetAgeBuilding(const FHOLGridContext& Context, int32 Age, int32 Cell);

	/**
	 * Where a key of Cell goes, ChosenAge the age chosen before it (the user's 1st trial of G.1, AoE4's way). A building
	 * selected: the grid, no age. The builders' panels, no age chosen: A Z E R choose their age (one not reached: nothing),
	 * Q S D F / W X C V the orders; an age chosen, every key of the grid starts the ghost of its building there (the user's
	 * 3rd trial of G.1: A then A the house; an empty cell: nothing, never another age), the age kept until the ghost is
	 * placed or cancelled (GetChosenAgeAfter): another key of it changes the ghost. Else: the grid for the hero's
	 * cells (A Z, the hero among the units commanded), the orders for the others.
	 */
	HEROESOFLIBERTY_API FHOLGridKeyResult PressKey(const FHOLGridContext& Context, int32 ChosenAge, int32 Cell);

	/**
	 * A click on the builders' panel of Age: on its header (Cell INDEX_NONE) the age chosen, as its key; on its building at
	 * Cell its ghost, the age chosen. An age not reached: nothing, the chosen age kept.
	 */
	HEROESOFLIBERTY_API FHOLGridKeyResult ClickAge(const FHOLGridContext& Context, int32 ChosenAge, int32 Age, int32 Cell);

	/** The age chosen after Event: kept only by a ghost placed with Shift (the next one); else closed. */
	HEROESOFLIBERTY_API int32 GetChosenAgeAfter(int32 ChosenAge, EHOLAgeEvent Event);

	/** The first resource of Cost the stock does not cover (Food, Wood, Stone, Gold); false when it covers it all. */
	HEROESOFLIBERTY_API bool FindMissingResource(const FHOLResources& Stock, const FHOLResources& Cost, EHOLResource& OutResource);

	/**
	 * A unit asked at a building: queue full first, then the cost (both refused by the server, D282), then the population
	 * (queued, the production waits for room: PopulationFull, which does not block). None: it goes through.
	 */
	HEROESOFLIBERTY_API FHOLCommandFeedback CheckProduction(const FHOLResources& Stock, const FHOLResources& Cost, int32 QueueLength, int32 MaxQueue,
		int32 PopulationUsed, int32 PopulationCap, int32 Places);

	/**
	 * A technology asked at a building (T4): the rules of GDD 11 in their order (HOLTechnology::Check; Facts.bCanPay is read from
	 * Stock and the row's cost here), an unpaid cost as NotEnoughResources (the first resource missing), then the queue full
	 * (the server refuses in that order). None: it goes through.
	 */
	HEROESOFLIBERTY_API FHOLCommandFeedback CheckResearch(const FHOLTechnologyRow& Row, HOLTechnology::FFacts Facts, const FHOLResources& Stock,
		int32 QueueLength, int32 MaxQueue);

	/** A building asked (D313): its cost, taken at its placement (D311). */
	HEROESOFLIBERTY_API FHOLCommandFeedback CheckBuild(const FHOLResources& Stock, const FHOLResources& Cost);

	/** The command is not sent (the population's feedback is only told: the unit is queued). */
	HEROESOFLIBERTY_API bool Blocks(const FHOLCommandFeedback& Feedback);

	/** A unit of Places waits for room in the population (the production stops, D313). */
	HEROESOFLIBERTY_API bool IsPopulationBlocked(int32 PopulationUsed, int32 PopulationCap, int32 Places);

	/** "not enough Wood", "queue full", "population full", "placement refused (on a building)", "no Military building", "none": for the logs. */
	HEROESOFLIBERTY_API FString Describe(const FHOLCommandFeedback& Feedback);

	/** What a cell shows (the user's trial of J6a.5): the icon when the command has one, else its name; the cost never. */
	HEROESOFLIBERTY_API FHOLGridCellFace GetCellFace(bool bHasIcon);

	/** The rank of a type in the cycle of its F key: the main centre first (no grid slot), then by its slot in the builders' grid. */
	HEROESOFLIBERTY_API int32 GetCycleRank(const FHOLBuildingTypeRow& Type);

	/**
	 * Whether the F key of Category selects a building of Type (D30, the user's trial of J6a.5): its category, whatever
	 * its state: finished, under construction, or a foundation not started (a ghost, its owner's alone: the user's 2nd
	 * trial of J6a.5).
	 */
	HEROESOFLIBERTY_API bool IsSelectedByCategory(const FHOLBuildingTypeRow& Type, EHOLBuildingCategory Category);

	/**
	 * A press of an F key repeats the last one (the camera goes to the next building, the selection stays) when it is the
	 * same key and the selection is still what that key selected (the same buildings, in any order); else it selects the
	 * category's buildings again, the camera where it is.
	 */
	HEROESOFLIBERTY_API bool IsRepeatPress(TConstArrayView<uint32> Selected, TConstArrayView<uint32> LastSelected, bool bSameKey);

	/**
	 * The cycle of an F key (D30): of the category's buildings, sorted by rank then key, the index (in Buildings) of the
	 * first one after LastKey, or of the first of all after the last one or when LastKey is not one of them; INDEX_NONE
	 * when there is none. Each repeated press goes to the next one.
	 */
	HEROESOFLIBERTY_API int32 NextInCycle(TConstArrayView<FHOLCycleBuilding> Buildings, uint32 LastKey);

	/** A building of this type is a subgroup to itself in a group: the main centre. */
	HEROESOFLIBERTY_API bool IsAloneInGroup(FName TypeName);

	/**
	 * The subgroups Tab goes through (the user's 2nd trial of J6a.5): « Tous » first, then one per type in the group's
	 * order (the first building of each type places it), except each main centre, a subgroup to itself at its place. A
	 * group of one type and no centre still has « Tous » then its type. None for an empty group.
	 */
	HEROESOFLIBERTY_API TArray<FHOLSubgroup> SplitSubgroups(TConstArrayView<FHOLGroupMember> Members);

	/** The order in which the buildings of « Tous » give their cells: the main centres first, then the group's order. */
	HEROESOFLIBERTY_API TArray<int32> GetCommandPriority(TConstArrayView<FHOLGroupMember> Members);

	/**
	 * The cells of several buildings shown together (« Tous », a subgroup): PerBuilding holds each building's cells
	 * (NumCells each, in the group's order), Priority the order they are read in; a cell two of them fill goes to the
	 * first one (« Tous »: the forum's Peasant on A before a mill's technology on A).
	 */
	HEROESOFLIBERTY_API TArray<FHOLGridCommand> MergeCommands(TConstArrayView<TArray<FHOLGridCommand>> PerBuilding, TConstArrayView<int32> Priority);

	/**
	 * The building of a group (or subgroup) that takes a unit asked, spread evenly (the user's 2nd trial of J6a.5): of
	 * those with room, the fewest queued; between equals, the first after the one LastKey names in the group's order
	 * (each press goes to the next one: 4 presses on 2 centres give 2 + 2, even before their queues reach this machine),
	 * or the first of them when LastKey is none of them. INDEX_NONE when every queue is full.
	 */
	HEROESOFLIBERTY_API int32 PickEvenly(TConstArrayView<FHOLQueueChoice> Choices, uint32 LastKey);
}
