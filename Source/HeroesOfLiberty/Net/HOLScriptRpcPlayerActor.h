// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "Kismet/BlueprintFunctionLibrary.h"
#include "Simulation/HOLHeroAbilityRules.h" // EHOLHeroAbility (UENUM) for HeroAbility

#include "HOLScriptRpcPlayerActor.generated.h"

class APlayerController;
class AHOLBuilding;

/**
 * MIG2-S3 pilot (D842 Q1 = A, ELROND-1117o): C++ base of the per-player RPC actor written in script (Script/Net/HOLRpcPlayer.as). Same model as the proven
 * probe (AHOLScriptRpcProbeActor): the script subclass declares the UFUNCTION(Server) / UFUNCTION(Client) RPCs; the server spawns one per controller, owned
 * by it, in PostLogin (HOLScriptRpcPlayerBridge::SpawnAllFor), replicated and always relevant. Never put the script in Script/Dev, Developers, Examples or Editor.
 */
UCLASS(Abstract, Blueprintable)
class HEROESOFLIBERTY_API AHOLScriptRpcPlayerActor : public AActor
{
	GENERATED_BODY()

public:
	AHOLScriptRpcPlayerActor()
	{
		bReplicates = true;
		bAlwaysRelevant = true;
	}
};

/**
 * What the script's RPC bodies use and cannot reach by themselves (script namespace HOLRpcBridge::): the actor of a controller, the sender's slot read from the
 * owner (never from the client: D288), and the order queue. Envelopes only; the rules stay where they are.
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLRpcBridgeLibrary : public UBlueprintFunctionLibrary
{
	GENERATED_BODY()

public:
	/** The player's RPC actor (an AHOLScriptRpcPlayerActor owned by Controller); null: none (client before replication, no script). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Rpc")
	static AActor* FindPlayerActor(const APlayerController* Controller);

	/** The match slot of the player who owns RpcActor (AHOLPlayerState::GetPlayerIndex); -1: no owner, no state, or a spectator. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Rpc")
	static int32 GetSenderSlot(const AActor* RpcActor);

	/** Server: queues a diplomacy order (UHOLCommandSubsystem::IssueDiplomacyOrder) for the owner's own slot. Kind 0 stance, 1 vision. False: nothing queued. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool QueueDiplomacyOrder(AActor* RpcActor, int32 Kind, int32 OtherSlot, int32 Value);

	/**
	 * Server: queues a duel order (UHOLCommandSubsystem::IssueDuelOrder) for the owner's own slot (D288). Kind is an EHOLDuelOrderKind as an int (enum class without UENUM):
	 * 0 Challenge (OtherSlot = the challenged slot), 1 Accept, 2 Refuse (OtherSlot ignored). Logs the same "Duel order: ... queued" line as the C++ RPC. False: nothing queued.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool QueueDuelOrder(AActor* RpcActor, int32 Kind, int32 OtherSlot);

	/** Server: AHOLGameState::RequestPause for the owner's player state, at the server time (the one body of the pause RPC, D845). False: refused (the game state logs why) or no state. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool RequestPause(AActor* RpcActor);

	/** Server: AHOLGameState::RequestResume, same model as RequestPause. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool RequestResume(AActor* RpcActor);

	/** Server: AHOLGameState::DefeatSlot(owner's slot, EHOLDefeatReason::Surrender) (the only source of the surrender since lot E: the controller has no ServerSurrender any more); logs "Victory: surrender of slot N refused" when refused. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool Surrender(AActor* RpcActor);

	// ---- HALDIR-1117o (NOT COMPILED), MIG2-S3 T4 lot L1: Specialization and Hero. Each calls the owner controller's Do<X> (DoHeroTalent, DoHeroAbility, DoCastRage, DoWatchUnit, called by the bridge, D845, lot E), same body, same journal line. False: no owner controller.
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool StartSpecialization(AActor* RpcActor, int32 Tier, int32 Option);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CancelSpecialization(AActor* RpcActor);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool ReturnHero(AActor* RpcActor);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool HeroTalent(AActor* RpcActor, int32 Family);

	/** Ability is an EHOLHeroAbility (UENUM); DoHeroAbility keeps only CloseRanks, Banner and LastBulwark. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool HeroAbility(AActor* RpcActor, EHOLHeroAbility Ability, double X, double Y, double Z);

	/** UnitIds as int32 (uint32 is not BlueprintCallable): cast back to uint32 for DoCastRage. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CastRage(AActor* RpcActor, const TArray<int32>& UnitIds);

	/** UnitId as int32 (cast back to uint32); 0 stops watching. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool WatchUnit(AActor* RpcActor, int32 UnitId);

	// ---- CHEATS A (ELROND-1117q, NOT COMPILED), MIG2-S3 L4 group A: the seven cheat RPCs. Each calls the owner controller's DoCheat<X> (called by the bridge, D845; same body, same journal; the cheat gate IsCheatRefused is theirs). False: no owner controller.
	/** True when the cheats are refused here (R3.5; logs the C++ line "Cheat refused: What from ..."); also true with no owner controller. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CheatRefused(AActor* RpcActor, const FString& What);

	/** FHOLResources is not callable from script: its four stocks travel as ints (Food, Wood, Stone, Gold). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CheatResources(AActor* RpcActor, int32 Food, int32 Wood, int32 Stone, int32 Gold);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CheatFastBuild(AActor* RpcActor, bool bOn);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CheatPopulation(AActor* RpcActor, int32 Places);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CheatTechnology(AActor* RpcActor, FName Technology);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CheatTier(AActor* RpcActor, int32 Tier, int32 Slot);

	/** Morceau 8 (NOT COMPILED): the owner controller's DoCheatSpecialization(Tier, Option). False: no owner controller. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CheatSpecialization(AActor* RpcActor, int32 Tier, int32 Option);

	/** Scale as a double (the script's float), narrowed to the C++ float. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CheatUnitSpeed(AActor* RpcActor, double Scale);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CheatGatherSpeed(AActor* RpcActor, double Scale);
	// ---- CHEATS B (CELEBORN-1117q, NOT COMPILED), MIG2-S3 T9 lot L4: the owner controller's DoCheat<X> does the work (called by the bridge, D845; friend class; same body, same "Cheat: ..." journal). False: no owner controller.
	/** R3.5: true when the cheats are active on this server; false (and the C++ line "Cheat refused: <What> from ...") otherwise. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CheatsAllowed(AActor* RpcActor, const FString& What);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CheatWound(AActor* RpcActor, int32 Percent);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CheatDamageBuilding(AActor* RpcActor, double X, double Y, double Z, int32 Amount, int32 AttackType);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CheatSpawnBuilding(AActor* RpcActor, const FString& TypeName, int32 Slot, double X, double Y, double Z);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CheatDefeat(AActor* RpcActor, int32 Slot);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CheatFallForum(AActor* RpcActor, int32 Slot);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CheatSkipForum(AActor* RpcActor, int32 Slot);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CheatHoldPresence(AActor* RpcActor, int32 Slot, bool bOff, bool bAttackers, bool bDefenders, int32 AttackerSlot);

	// ---- HALDIR-1117p (NOT COMPILED), MIG2-S3 T5 lot L1: Signals and chat. Same model: the owner controller does the work (board, fan-out, journal). The fan-out
	// reaches each viewer by its script Client RPC (ReceiveSignal / ReceiveChat of the script, no C++ fallback since lot E; HOLPlayerController.cpp, HOLRpcScriptRoute_Haldir1117n::CallEx). False: no owner controller.
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool PostSignal(AActor* RpcActor, int32 Kind, double X, double Y, double Z);

	/** Client: AHOLPlayerController::ReceiveSignal (keeps the signal for the minimap, the ground mark, the thread line). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool ReceiveSignal(AActor* RpcActor, int32 Sender, int32 Kind, double X, double Y, double Z);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool PostChat(AActor* RpcActor, int32 Channel, const FString& Text, int32 TargetSlot);

	/** Client: AHOLPlayerController::ReceiveChat (counts it, adds the thread line). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool ReceiveChat(AActor* RpcActor, int32 SenderSlot, int32 Channel, const FString& Text);

	// ---- HALDIR-1117q (NOT COMPILED), MIG2-S3 T8 lot L3: Economy. Same model: the owner controller's _Implementation builds the FHOLProductionCommand and calls UHOLCommandSubsystem::IssueProductionOrder.
	// Building (AHOLBuilding*, UCLASS) and TypeName (FName) are passed as they are. False: no owner controller.
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool QueueProduction(AActor* RpcActor, AHOLBuilding* Building, FName TypeName);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool CancelProduction(AActor* RpcActor, AHOLBuilding* Building, int32 Index);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool Tribute(AActor* RpcActor, AHOLBuilding* Building, int32 Receiver, int32 Resource, int32 Amount);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool MarketTrade(AActor* RpcActor, AHOLBuilding* Building, int32 Resource, int32 Lots, bool bBuy);

	// ---- L2 ORDERS (ELROND-1118f C2, NOT COMPILED), D845/D846: the 16 player orders. Each calls the owner controller's Do<X> (the former Server<X>_Implementation, private, called by the bridge as friend class): same body, same journal line. UnitIds as int32 (uint32 is not BlueprintCallable), copied back to uint32; points as X, Y, Z doubles (FVector_NetQuantize, same pattern as HeroAbility). False: no owner controller. Guards (empty ids, spectator, cap of 200) stay in the controller / HOLPlayerOrders.
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderMove(AActor* RpcActor, const TArray<int32>& UnitIds, double X, double Y, double Z, bool bQueue);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderAttackUnit(AActor* RpcActor, const TArray<int32>& UnitIds, int32 TargetUnitId, bool bQueue);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderHealUnit(AActor* RpcActor, const TArray<int32>& UnitIds, int32 TargetUnitId, bool bQueue);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderAttackBuilding(AActor* RpcActor, const TArray<int32>& UnitIds, AHOLBuilding* Building, bool bQueue);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderAttackMove(AActor* RpcActor, const TArray<int32>& UnitIds, double X, double Y, double Z, bool bQueue);

	/** DoStopUnits (bHold: hold position instead of a plain stop). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderStop(AActor* RpcActor, const TArray<int32>& UnitIds, bool bHold);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderToggleDeploy(AActor* RpcActor, const TArray<int32>& UnitIds);

	/** DoMoveUnitsInLine: Start (StartX, StartY, StartZ) and End (EndX, EndY, EndZ) are two separate points. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderMoveInLine(AActor* RpcActor, const TArray<int32>& UnitIds, double StartX, double StartY, double StartZ, double EndX, double EndY, double EndZ, bool bWidth, bool bQueue);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderGather(AActor* RpcActor, const TArray<int32>& UnitIds, int32 SourceIndex, bool bQueue);

	/**
	 * G10 (gate on a wall line): the sender's own FINISHED building is removed at once, before the gate is laid in its place (UHOLConstructionSubsystem::DestroyBuilding: rubble stays 10 s
	 * and blocks nothing). Refused (false, nothing happens) for a building that is not the sender's, not finished, or null. The refund rule is NOT decided here (DestroyBuilding refunds the
	 * production queue, a finished building nothing): a question for the design, see Retours.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderRemoveOwnBuilding(AActor* RpcActor, AHOLBuilding* Building);

	/**
	 * D1003 (was D921, per piece): the pieces of the sender (the others are skipped) leave as RetireBuildingsForGate says: ONE credit of RefundPercent % of the total price PAID, rounded down.
	 * Returns the number removed. The percentage is decided by the script (cvar hol.Wall.GateRefundPercent), not here.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static int32 OrderRemoveOwnBuildingsRefund(AActor* RpcActor, const TArray<AHOLBuilding*>& Buildings, int32 RefundPercent);

	/**
	 * D932 (ELROND-1128c), D1003 (CELEBORN-2210): the finished buildings (server) leave WITHOUT rubble and each owner is credited, ONCE for all the pieces, RefundPercent % of the total price actually PAID
	 * (AHOLBuilding::GetPaidCost, the table price when none was recorded), each resource rounded DOWN (HOLConstruction::GetPercentRefundDown). No RPC actor needed (the slot is each building's owner).
	 * Called by the gate bridge at the first work of a gate. Returns the number removed.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static int32 RetireBuildingsForGate(const TArray<AHOLBuilding*>& Pieces, int32 RefundPercent);

	/** TypeName is the FName of the building type; the builders are UnitIds. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderPlaceBuilding(AActor* RpcActor, FName TypeName, double X, double Y, double Z, const TArray<int32>& UnitIds, bool bQueue, int32 CostPercent, int32 CostCellIndex, double Yaw);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderBuildUnits(AActor* RpcActor, const TArray<int32>& UnitIds, AHOLBuilding* Building, bool bQueue);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderDropOff(AActor* RpcActor, const TArray<int32>& UnitIds, AHOLBuilding* Building, double X, double Y, double Z, bool bQueue);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderGarrison(AActor* RpcActor, const TArray<int32>& UnitIds, AHOLBuilding* Building);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderUngarrisonAll(AActor* RpcActor, AHOLBuilding* Building);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderUngarrisonUnit(AActor* RpcActor, int32 UnitId);

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderCancelBuilding(AActor* RpcActor, AHOLBuilding* Building);

	/** Site is the optional second building (may be null). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Rpc")
	static bool OrderSetRallyPoint(AActor* RpcActor, AHOLBuilding* Building, double X, double Y, double Z, int32 SourceIndex, AHOLBuilding* Site, bool bQueue);
};

/** Server entry point the script cannot have by itself (generalises HOLScriptRpcProbeBridge): one actor per script class derived from the base. */
namespace HOLScriptRpcPlayerBridge
{
	/** Server only: spawns, owned by Controller, one instance of each live script class derived from AHOLScriptRpcPlayerActor; returns how many. */
	HEROESOFLIBERTY_API int32 SpawnAllFor(APlayerController* Controller);
}
