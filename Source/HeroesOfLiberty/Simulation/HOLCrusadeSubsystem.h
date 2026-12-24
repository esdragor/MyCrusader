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
	 * citadels (CrusadeReadCounts), the call is composed from them, and the counted contingents are kept (the glory cap of a later NoteDuelWon uses them).
	 * D963: the call itself gives no gold and no glory, a SUCCESSFUL crusade does (D90 / D91, NoteMainCallSuccess: no caller yet). The size is returned.
	 */
	FHOLCrusadeBoardSize CallMainCrusade(int32 Slot);

	/**
	 * The call COMMAND (rassemblement, D96; SAURON-1329d): false and nothing changed while the slot's main-call cooldown runs; else the main
	 * cooldown of CooldownSeconds starts and the call is made by CallMainCrusade (size in OutSize; no gold, no glory: D963).
	 */
	bool CallMainNow(int32 Slot, int32 CooldownSeconds, FHOLCrusadeBoardSize* OutSize = nullptr);

	/**
	 * The binding of the call command for the SCRIPT (SAURON-0932a, D839: the player's RPC and the grid button are script; this is the one door they
	 * call, the same code as the console command hol.Crusade.Call): CallMainNow. Server or solo only
	 * (false on a client). OutTroops is the size of the column (0 when refused). False and nothing changed while the cooldown runs. The slot's stock never changes (D963).
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Crusade")
	bool CallMainForSlot(int32 Slot, int32 CooldownSeconds, int32& OutTroops);

	/** A successful MAIN call: the slot's ranks go up (rule, capped per contingent) and the gold of the call is returned for the caller to pay. */
	FHOLCrusadeBoardGain NoteMainCallSuccess(int32 Slot, int32 Contingents, int32 MainCallGold);

	/**
	 * The binding of the crusade SUCCESS for the SCRIPT (D963, D90 / D91; D839: the script decides that the target is taken, this is the one door that
	 * pays): false and nothing changed unless the slot's seat is on a crusade (IsCrusading: no double payment) and this is the server or solo. Else
	 * NoteMainCallSuccess with the contingents of the slot's last call, the crusade ends, and the gold of the call is PAID to the slot's stock.
	 * OutRanks is the slot's glory ranks after the success, OutGold the gold paid.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Crusade")
	bool NoteMainCallSuccessForSlot(int32 Slot, int32 MainCallGold, int32& OutRanks, int32& OutGold);

	/** The crusade FAILS for the SCRIPT (the column is dead or the target stays): EndCrusade, no gain. Server or solo only. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Crusade")
	void EndCrusadeForSlot(int32 Slot);

	/** True while the slot's seat is on a crusade (its +15 % Lay Brother flag); readable by the script. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Crusade")
	bool IsCrusadingSlot(int32 Slot) const;

	/** The delay of a crusade in seconds (Q-crusade-delai, default 300 behind the cvar hol.Crusade.DelaySeconds): past it the crusade fails by itself. */
	static int32 GetCrusadeDelaySeconds();

	/** A won duel (D100): the slot's ranks go up like a successful call, no gold. */
	FHOLCrusadeBoardGain NoteDuelVictory(int32 Slot, int32 Contingents);

	/** A won duel handed over by the duel bridge (UHOLDuelSubsystem::TickNow): NoteDuelVictory with the contingents the slot's last call counted (1 before any call: provisional). */
	/** FARAMIR-1400 (D1064): also counts the won duel for GetDuelsWonForSlot (even without the script board). Callable by the script (test of the count). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Crusade")
	void NoteDuelWon(int32 Slot);

	/** FARAMIR-1400 (D1064): how many duels the slot has won in this match (NoteDuelWon calls), 0 for a slot that won none; readable by the script (tutorial objective). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Crusade")
	int32 GetDuelsWonForSlot(int32 Slot) const;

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

	/** The unit type the crusaders are born as (PROVISIONAL: the Temple Sergeant stands in until the crusader has its own row, Placeholders.txt). */
	static FName GetCrusaderTypeName();

	/**
	 * The crusaders of the slot's call are BORN at the rally (D96, D88/D89): Troops units of GetCrusaderTypeName() of the slot, outside its population
	 * (no place used), at the standing citadel nearest to the announced target among the Citadels the caller counted, else at MainCentre; with a target
	 * announced (SetCallTarget) they march to it by themselves, without one they stand at the main centre. Call it after CallMainForSlot made the call
	 * (Troops is its size). Server or solo only. Returns how many were asked for (0: client, no troops, no unit subsystem).
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Crusade")
	int32 BirthCrusaders(int32 Slot, int32 Troops, const TArray<FVector>& Citadels, const FVector& MainCentre);

	/**
	 * ELROND-1351 (D96, D330, D893; Q-croisade-contingents-1304): the crusaders are BORN by contingent. Types[i] x Counts[i] is the list the script rule
	 * HOLCrusadeContingents::Compose returns (armed pilgrims plus the unit of the tier 1 lane); same rally, march and "outside the population" as
	 * BirthCrusaders, whose single contingent it is. A type missing from the unit table is skipped with an error. Behind the cvar hol.Crusade.Contingents
	 * (default 1): 0 gives back the old behaviour, the whole call born as GetCrusaderTypeName(). Returns how many were asked for.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Crusade")
	int32 BirthContingents(int32 Slot, const TArray<FName>& Types, const TArray<int32>& Counts, const TArray<FVector>& Citadels, const FVector& MainCentre);

	/** GALADRIEL-0235a (D140: the surplus of the bonuses is veterancy): the surplus above the envelope of the slot's last call (CallMainForSlot), 0 before any call. The rule that turns it into a level is script (HOLCrusadeRules::VeteranLevel). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Crusade")
	int32 GetVeteransForSlot(int32 Slot) const;

	/** BirthContingents with the crusaders BORN at VeteranLevel (1 = plain troops, the same as BirthContingents): their attack and maximum health follow the level. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Crusade")
	int32 BirthContingentsAtLevel(int32 Slot, const TArray<FName>& Types, const TArray<int32>& Counts, const TArray<FVector>& Citadels, const FVector& MainCentre, int32 VeteranLevel);

	/** DeltaSeconds go by with the column: counted only while bPreacherAlive (killed, the pilgrims already joined stay). */
	void TickPreacher(int32 Slot, bool bPreacherAlive, float DeltaSeconds);

	/** The mini-crusade ends: the outcome (gold, Disillusion, cooldown) from the rule; its cooldown starts here. */
	FHOLCrusadeBoardMini ResolveMiniCrusade(int32 Slot, bool bSucceeded, int32 MainCallGold);

	/** The main call leaves: false (and nothing started) while its cooldown runs, else its cooldown of Seconds starts. */
	bool LaunchMain(int32 Slot, int32 Seconds);
	/**
	 * prio:21 (GDD 13.7, D88 / D138): the failure's LONG cooldown for the SCRIPT. The slot's main cooldown is SET to Seconds (it may run already or be over:
	 * the gate of CallMainForSlot then holds for Seconds). False on a client or with no script board. Authority only.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Crusade")
	bool StartMainCooldownForSlot(int32 Slot, int32 Seconds);

	/** prio:21: the seconds left of the slot's main cooldown (0 = a call may leave); readable by the script. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Crusade")
	int32 GetMainCooldownSecondsForSlot(int32 Slot) const;

	/** The mini-crusade leaves: as LaunchMain, for the mini cooldown. */
	bool LaunchMini(int32 Slot, int32 Seconds);

	/** The Counter-crusade (D185) resets ONLY the mini-crusade cooldown. */
	void ResetMiniCooldown(int32 Slot);

	/** DeltaSeconds of simulation go by: the cooldowns of every slot tick (whole seconds; the rest is kept for the next call). */
	void AdvanceSeconds(float DeltaSeconds);

	/**
	 * D1028 (Q2 = A): the slot's seat is on a crusade, from its call (CallMainCrusade) to its end (NoteMainCallSuccess, or EndCrusade: the failure
	 * and the elapsed delay, D963, call it). Read by the gathering (the Lay Brother's +15 %).
	 */
	void BeginCrusade(int32 Slot);
	void EndCrusade(int32 Slot);
	bool IsCrusading(int32 Slot) const;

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
		/** GALADRIEL-0235a (D140): the surplus above the envelope of the slot's last call (FHOLCrusadeBoardSize::Veterans), read by GetVeteransForSlot. */
		int32 Veterans = 0;
		/** FARAMIR-1400 (D1064): the duels the slot won (NoteDuelWon), read by GetDuelsWonForSlot. */
		int32 DuelsWon = 0;
		double PreacherSeconds = 0.0;
		FVector CallTarget = FVector::ZeroVector;
		bool bHasCallTarget = false;
		/** D1028: the seat's crusade is on (BeginCrusade .. EndCrusade). */
		bool bCrusading = false;
		/** Whole seconds since BeginCrusade, and the delay read from the cvar at that moment (Q-crusade-delai): at Elapsed >= Delay the crusade fails by itself. */
		int32 CrusadeElapsedSeconds = 0;
		int32 CrusadeDelaySeconds = 0;
		FHOLCrusadeBoardFronts Fronts;
	};

	/** CELEBORN-2245 (D89): the slot's crusade is over: its crusaders (units outside the population) are removed, alive and silent. */
	void DisbandCrusaders(int32 Slot);
	void OnStepEnded(int64 StepIndex);
	bool Launch(int32 Slot, bool bMain, int32 Seconds);

	TMap<int32, FSlotState> Slots;
	double CooldownCarry = 0.0;
	FDelegateHandle StepEndedHandle;
};
