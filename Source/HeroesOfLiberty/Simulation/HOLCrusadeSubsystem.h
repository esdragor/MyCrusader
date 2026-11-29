// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Simulation/HOLCrusadeBoard.h"
#include "Subsystems/WorldSubsystem.h"
#include "HOLCrusadeSubsystem.generated.h"

/**
 * The Templar crusade state of a match, per slot, on the server (and in solo) (SAURON-1128c, GDD 13.7). It COUNTS, MEASURES and KEEPS;
 * every number comes from the world's UHOLCrusadeBoard (script: HOLCrusadeBonuses.as, HOLCrusadeRules.as, HOLCrusadeCooldowns.as):
 *  - the glory ranks of the slot (D90, rank per contingent capped by the rule): kept here, raised by NoteMainCallSuccess / NoteDuelVictory;
 *  - the seconds the Preacher has marched alive with the column (D135): measured by TickPreacher, frozen while he is dead;
 *  - the two independent cooldowns (D136): started, ticked once a second of simulation, the mini one reset by the Counter-crusade (D185).
 * The simulation step ticks the cooldowns (OnStepEnded). The callers still to write (counting the living citadels, the Preacher entity,
 * the call command, the duel's winner) call the doors below; none decides a number.
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLCrusadeSubsystem : public UWorldSubsystem
{
	GENERATED_BODY()

public:
	virtual bool DoesSupportWorldType(EWorldType::Type WorldType) const override;
	virtual void OnWorldBeginPlay(UWorld& InWorld) override;
	virtual void Deinitialize() override;

	/** The size of the slot's next call: its glory and Preacher seconds are read here, the citadels and commanderies are counted by the caller. */
	FHOLCrusadeBoardSize ComposeCall(int32 Slot, int32 Commanderies, int32 Tier, int32 Citadels);

	/**
	 * The native caller of the call command (rassemblement, D96; SAURON-1329c): the board's script counts the slot's commanderies, tier and
	 * citadels (CrusadeReadCounts), the call is composed from them, and a successful main call is noted with the counted contingents (so the
	 * glory cap and a later NoteDuelWon use them). The size is returned; OutGain, if given, gets the glory and the gold of the call.
	 */
	FHOLCrusadeBoardSize CallMainCrusade(int32 Slot, int32 MainCallGold, FHOLCrusadeBoardGain* OutGain = nullptr);

	/**
	 * The call COMMAND (rassemblement, D96; SAURON-1329d): false and nothing changed while the slot's main-call cooldown runs; else the main
	 * cooldown of CooldownSeconds starts and the call is made by CallMainCrusade (size in OutSize, glory raised, gold in OutGain for the caller to pay).
	 */
	bool CallMainNow(int32 Slot, int32 MainCallGold, int32 CooldownSeconds, FHOLCrusadeBoardSize* OutSize = nullptr, FHOLCrusadeBoardGain* OutGain = nullptr);

	/**
	 * The binding of the call command for the SCRIPT (SAURON-0932a, D839: the player's RPC and the grid button are script; this is the one door they
	 * call, the same code as the console command hol.Crusade.Call): CallMainNow, and the call's gold paid to the slot's stock. Server or solo only
	 * (false on a client). OutTroops is the size of the column, OutGold the gold of the call, paid to the slot's stock when it has one (0 when refused). False and nothing changed while the cooldown runs.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Crusade")
	bool CallMainForSlot(int32 Slot, int32 MainCallGold, int32 CooldownSeconds, int32& OutTroops, int32& OutGold);

	/** A successful MAIN call: the slot's ranks go up (rule, capped per contingent) and the gold of the call is returned for the caller to pay. */
	FHOLCrusadeBoardGain NoteMainCallSuccess(int32 Slot, int32 Contingents, int32 MainCallGold);

	/** A won duel (D100): the slot's ranks go up like a successful call, no gold. */
	FHOLCrusadeBoardGain NoteDuelVictory(int32 Slot, int32 Contingents);

	/** A won duel handed over by the duel bridge (UHOLDuelSubsystem::TickNow): NoteDuelVictory with the contingents the slot's last call counted (1 before any call: provisional). */
	void NoteDuelWon(int32 Slot);

	/** Where a call gathers (D96): the standing citadel nearest to the target, else the main centre (D88). */
	struct FRally
	{
		FVector Point = FVector::ZeroVector;
		/** True when Point is a citadel (Citadel is its index in the list given), false when it is the main centre. */
		bool bCitadel = false;
		int32 Citadel = INDEX_NONE;
	};

	/** The rally point of a call at Target (D88, D96): pure geometry, in the plane (Z ignored); the first of two equal citadels wins. */
	static FRally ChooseRally(const FVector& Target, TConstArrayView<FVector> Citadels, const FVector& MainCentre);

	/** The announced target of the slot's call (D88): kept so the column, the announcement to the opponent and the rally read the same point. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Crusade")
	void SetCallTarget(int32 Slot, const FVector& Target);
	/** False while the slot has announced no target. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Crusade")
	bool GetCallTarget(int32 Slot, FVector& OutTarget) const;

	/**
	 * The rally of the slot's announced call for the SCRIPT (SAURON-0932e, D88, D96; D839: the RPC is script, the geometry stays the one native ChooseRally):
	 * false (OutPoint untouched) while the slot has announced no target; else OutPoint is the standing citadel nearest to that target (bOutCitadel true)
	 * among the Citadels the caller counted, or MainCentre when there is none.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Crusade")
	bool ChooseRallyForSlot(int32 Slot, const TArray<FVector>& Citadels, const FVector& MainCentre, FVector& OutPoint, bool& bOutCitadel) const;

	/** DeltaSeconds go by with the column: counted only while bPreacherAlive (killed, the pilgrims already joined stay). */
	void TickPreacher(int32 Slot, bool bPreacherAlive, float DeltaSeconds);

	/** The mini-crusade ends: the outcome (gold, Disillusion, cooldown) from the rule; its cooldown starts here. */
	FHOLCrusadeBoardMini ResolveMiniCrusade(int32 Slot, bool bSucceeded, int32 MainCallGold);

	/** The main call leaves: false (and nothing started) while its cooldown runs, else its cooldown of Seconds starts. */
	bool LaunchMain(int32 Slot, int32 Seconds);
	/** The mini-crusade leaves: as LaunchMain, for the mini cooldown. */
	bool LaunchMini(int32 Slot, int32 Seconds);

	/** The Counter-crusade (D185) resets ONLY the mini-crusade cooldown. */
	void ResetMiniCooldown(int32 Slot);

	/** DeltaSeconds of simulation go by: the cooldowns of every slot tick (whole seconds; the rest is kept for the next call). */
	void AdvanceSeconds(float DeltaSeconds);

	int32 GetGloryRanks(int32 Slot) const;
	/** Whole seconds the slot's Preacher has marched alive. */
	int32 GetPreacherMarchSeconds(int32 Slot) const;
	FHOLCrusadeBoardFronts GetFronts(int32 Slot) const;

private:
	struct FSlotState
	{
		int32 GloryRanks = 0;
		/** The contingents (commanderies) of the slot's last call, set by ComposeCall / NoteMainCallSuccess. */
		int32 Contingents = 1;
		double PreacherSeconds = 0.0;
		FVector CallTarget = FVector::ZeroVector;
		bool bHasCallTarget = false;
		FHOLCrusadeBoardFronts Fronts;
	};

	void OnStepEnded(int64 StepIndex);
	bool Launch(int32 Slot, bool bMain, int32 Seconds);

	TMap<int32, FSlotState> Slots;
	double CooldownCarry = 0.0;
	FDelegateHandle StepEndedHandle;
};
