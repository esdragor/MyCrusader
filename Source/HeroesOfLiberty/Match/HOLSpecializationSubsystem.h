// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Match/HOLResources.h"
#include "Match/HOLSpecializationView.h"
#include "Subsystems/WorldSubsystem.h"
#include "HOLSpecializationSubsystem.generated.h"

class AHOLPlayerState;

/**
 * The specialization's board where the match runs (SP2, SpecializationInProgress.md; GDD 13, D07, D684, D785). The thinnest bridge,
 * modelled on UHOLSignalSubsystem: the server holds one FHOLSpecializationState per seat in its script subclass
 * (Script/Specialization/HOLSpecializationBoardScript.as, which applies HOLSpecialization::Start, Cancel, Advance), advances the
 * countdowns by the world's time (a paused world stops them) with the Forum's state (paused while it is down, answer A of Q2), and
 * copies each seat's view onto its AHOLPlayerState (owner only). The player controller's ServerStartSpecialization and
 * ServerCancelSpecialization call it. Abstract: only a script subclass is born. A client never decides (its tick does nothing).
 */
UCLASS(Abstract)
class HEROESOFLIBERTY_API UHOLSpecializationSubsystem : public UTickableWorldSubsystem
{
	GENERATED_BODY()

public:
	/** The answer when no script board exists (HOLSpecialization answers are 0 Ok to 8 NoForumComplete). */
	static constexpr int32 NoScript = -1;

	/** Applied: the seat, the tier and the option (the factions' worksites listen, SP5). Server and solo only. */
	DECLARE_MULTICAST_DELEGATE_ThreeParams(FOnSpecializationApplied, int32 /*Slot*/, int32 /*Tier*/, int32 /*Option*/);
	FOnSpecializationApplied OnApplied;

	/** The world's specialization board (its script subclass), or null (no script compiled, or no world). */
	static UHOLSpecializationSubsystem* Find(const UWorld* World);

	/**
	 * Aube A10 Lices (D124, HOLLices::KnightTrainTimeMs, script): the production time (ms) of UnitType for Slot; BaseMs when the seat's Lices are not applied,
	 * for another unit type, or without the board. LicesOption (the tier 2 option that is the Lices) and PercentFaster are the caller's (cvars
	 * hol.Lices.Option, hol.Lices.KnightFasterPercent: the game value is still to be proposed, D345).
	 */
	static int32 TrainTimeMsOf(const UWorld* World, int32 Slot, FName UnitType, int32 BaseMs, int32 LicesOption, int32 PercentFaster);

	/**
	 * D1006 Fosses de labeur (HOLLaborPits::ZombieGatherRate, script): the gather rate (per second) of UnitType for Slot; BaseRate when the seat's Fosses are
	 * not applied, for another unit type, or without the board. Read per entity and per step by the gather processor (UHOLGatherProcessor::GetSourceRate).
	 */
	static float GatherRateOf(const UWorld* World, int32 Slot, FName UnitType, float BaseRate);

	/**
	 * D937 (GALADRIEL-1329b): the cost hook of a seat's unit, one amount of the unit's cost (BaseCost) after the script's rules (HOLPitEffectRules::ScaledCost:
	 * the Legions' Damned Warrior costs 20 % less while one Damned Pit of the seat stands, never stacked); BaseCost without the board, a negative slot or
	 * another unit. The standing Pits are read from the world's buildings at each call (a finished, living DamnedPit of the seat), then handed to the script.
	 */
	static int32 UnitCostOf(const UWorld* World, int32 Slot, FName UnitType, int32 BaseCost);

	/**
	 * D937 (GALADRIEL-0932d): the duration hook of a seat's Damned Warrior rage, BaseMs after the script's rules (HOLPitEffectRules::ScaledDurationMs: 50 % longer
	 * while one Damned Pit of the seat stands, never stacked); BaseMs without the board or with a negative slot. The standing Pits are read as UnitCostOf reads them.
	 * Called by UHOLUnitSubsystem::CastRage on the NecroticRage row's DurationMs.
	 */
	static int32 RageDurationOf(const UWorld* World, int32 Slot, int32 BaseMs);

	/**
	 * D937 (GALADRIEL-0932e): the extra seconds a body of seat Slot lying at Position (cm, world XY) is held, after the script's rule (HOLBloodAltar::CorpseLifetimeMs:
	 * HOLCorpse::HoldSeconds lengthened once by 50 % inside the radius of a standing Blood Altar of the SAME seat, never stacked); 0 without the board, with a negative slot,
	 * or with no Altar near. The standing Altars are read from the world's buildings at each call. Called by HOLCorpse::Lay (answer A of Q-altar-cadavres-0932e).
	 */
	static float CorpseHoldExtraOf(const UWorld* World, int32 Slot, FVector2D Position);

	/**
	 * GALADRIEL-1235 (D184): how many bodies a dying Abomination bursts into: Burst, never more than the room left under the owner's cap given CorpsesOnMap
	 * (the script rule HOLAbomination::CorpsesOnDeath); 0 without the board. Called by HOLCorpse::CollectBurst.
	 */
	static int32 AbominationCorpsesOf(const UWorld* World, int32 Burst, int32 CorpsesOnMap);

	/**
	 * GALADRIEL-1300 (D184, Cursed Cemetery): the enemies that died since the last call inside the zone of a standing Cursed Cemetery rise as TEMPORARY Skeletons of
	 * its owner (the script rule HOLCursedCemetery::DeathsThatRise, run by the board's ScriptRiseCemeteries over the Cemeteries handed by CemeteryStanding; the Skeleton
	 * is born with a lifetime, UHOLUnitSubsystem::ExpireTemporaryUnits removes it, and its body leaves the field). Server and solo; nothing without the board.
	 * Called by UHOLUnitSubsystem::FlushDestructions.
	 */
	static void RiseCemeteriesOf(UWorld* World, class UHOLUnitSubsystem& Units);

	/**
	 * D937 (GALADRIEL-0932f): the strength of a Legions curse (attack weakening, slow, ...) cast by seat Slot, BaseStrength after the script's rule
	 * (HOLNecroTower::CurseStrength: +25 % once the seat researched the Necromancers' Tower, bTowerResearched, never stacked); BaseStrength without the board,
	 * with a negative slot or a null strength. The caller says whether the Tower is researched (as HealHpPerHonorOf takes the Monastere option). No curse is cast yet.
	 */
	static int32 CurseStrengthOf(const UWorld* World, int32 Slot, int32 BaseStrength, bool bTowerResearched);

	/**
	 * Aube Bastion (D944 Q2 = B, GLORFINDEL-2205; script rule HOLDawnBastion::BuildingMaxHealth, the ONE source): the maximum health of a wall or tower
	 * (Type) of Slot once the seat applied the tier 1 option Bastion (+hol.Spec.Bastion.BuildingHpPercent %); Base for any other building, seat or without the board.
	 */
	static int32 BastionMaxHealthOf(const UWorld* World, int32 Slot, FName BuildingType, int32 Base);

	/**
	 * Aube Bastion (script rule HOLDawnBastion::BlessedTowerHeal): the hit points a blessed tower (Type) of Slot gives an ally DistanceCm away over a step of
	 * DeltaSeconds (2 per second within 15 m by default); 0 for a seat without the Bastion, a wall, an ally too far or without the board.
	 */
	static float BastionTowerHealOf(const UWorld* World, int32 Slot, FName BuildingType, float DistanceCm, float DeltaSeconds);

	/**
	 * Aube A5b + A10 (HOLHonorSources::HealHpPerHonorOf, script): the HP healed per Honor of Slot's heals: the Monastere's rate once the seat applied the tier 2
	 * option MonasteryOption (-1 = none), else BaseHpPerHonor; 0 for a faction without a gauge. BaseHpPerHonor without the board (no script compiled, or no world).
	 */
	static int32 HealHpPerHonorOf(const UWorld* World, int32 Slot, int32 BaseHpPerHonor, int32 MonasteryOption, int32 MonasteryHpPerHonor);

	/**
	 * The seat has a complete Forum (HOLNomad::HasCompleteForum, answer B of Q-nomad-forum Q2: the button stays off without one).
	 * Read on the world's board (HasCompleteForumNow): a standard seat is true, a Nomad seat false until its first Forum is complete.
	 */
	static bool IsForumComplete(const UWorld* World, int32 Slot);

	/** Slot plays the Nomad option (FHOLMatchConfig::bNomad, HOLNomad::NewState): no complete Forum until its first one (N2, at the start). */
	void SetNomadNow(int32 Slot, bool bNomad);

	/** Slot's first Forum is complete (HOLNomad::NoteForumComplete): the normal rules for good. */
	void NoteForumCompleteNow(int32 Slot);

	/** HOLNomad::HasCompleteForum of Slot's state: true for a standard seat, and true without script. */
	bool HasCompleteForumNow(int32 Slot);

	/** HOLNomad::IsDefeated of Slot's state with PeasantCount Peasants left (D354): false for a standard seat, and false without script. */
	static bool IsNomadDefeated(const UWorld* World, int32 Slot, int32 PeasantCount);

	/**
	 * The stock a seat starts with (N2, answer A of Q-nomad-forum Q1): Standard itself without bNomad (nothing else read);
	 * with bNomad, HOLNomad::StartingAmount of each resource plus the secondary centre's price (HOLSecondaryCentre::Cost, D783)
	 * read by the script board; Standard without script.
	 */
	static FHOLResources StartingStock(const UWorld* World, bool bNomad, const FHOLResources& Standard);

	/** The price of a Nomad seat's first forum (BUG nomad_start point 1: the secondary centre's, D783, script); nothing without the board. */
	static FHOLResources FirstForumCost(const UWorld* World);

	/**
	 * BUG nomad_start point 2 (D207, D786): the sizes of a Nomad seat's starting groups of Peasants (HOLNomad::SplitIntoGroups,
	 * script); one group of all without the board.
	 */
	static TArray<int32> NomadGroups(const UWorld* World, int32 Peasants);

	/** D207, D786: a Nomad starting group this far (cm) from the closest other camp is far enough (HOLNomad::FarEnough); true without the board. */
	static bool NomadFarEnough(const UWorld* World, int32 DistanceToClosestEnemyCm);

	/** D702: the least distance (cm) from a Nomad starting group to the centre of a site of zone RadiusCm (HOLSiteOption::NomadMinDistanceCm). */
	static int32 NomadSiteDistance(const UWorld* World, int32 RadiusCm);

	/** The seat's Forum stands (not down, AHOLGameState::IsForumDown): the countdown runs, else it waits (Q2 answer A). */
	static bool IsForumStanding(const UWorld* World, int32 Slot);

	/** Slot starts the unlock of Option at Tier (PlayerTier = AHOLGameState::GetTier): the HOLSpecialization answer, NoScript without script. */
	int32 StartNow(int32 Slot, int32 Tier, int32 Option, int32 PlayerTier, bool bForumComplete);

	/** Slot cancels its running unlock: the HOLSpecialization answer, NoScript without script. */
	int32 CancelNow(int32 Slot);

	/** Slot's choice of Tier is open (the button lights, HOLSpecialization::IsOpen); false without script. */
	bool IsOpenNow(int32 Slot, int32 Tier, int32 PlayerTier, bool bForumComplete);

	/** Slot's countdown runs ElapsedMs of match time: the tier applied (0 for none), broadcast on OnApplied. */
	int32 AdvanceNow(int32 Slot, int32 ElapsedMs, bool bForumStanding);

	/** What Slot's owner reads (copied onto its AHOLPlayerState). */
	FHOLSpecializationView ViewNow(int32 Slot);

	/** Every seated player runs ElapsedMs (its Forum's state read from the game state), then its view is copied onto its player state. */
	void AdvanceAllNow(int32 ElapsedMs);

	/** Copies Slot's view onto its player state (after a start or a cancel, so the owner reads it at once). */
	void RefreshView(AHOLPlayerState& PlayerState);

	// UTickableWorldSubsystem: the server's and the solo's world time drives the countdowns.
	virtual void Tick(float DeltaTime) override;
	virtual TStatId GetStatId() const override;
	virtual bool ShouldCreateSubsystem(UObject* Outer) const override;

protected:
	virtual bool DoesSupportWorldType(const EWorldType::Type WorldType) const override;

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	int32 StartSpecialization(int32 Slot, int32 Tier, int32 Option, int32 PlayerTier, bool bForumComplete);
	virtual int32 StartSpecialization_Implementation(int32 Slot, int32 Tier, int32 Option, int32 PlayerTier, bool bForumComplete) { return NoScript; }

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	int32 CancelSpecialization(int32 Slot);
	virtual int32 CancelSpecialization_Implementation(int32 Slot) { return NoScript; }

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	bool IsSpecializationOpen(int32 Slot, int32 Tier, int32 PlayerTier, bool bForumComplete);
	virtual bool IsSpecializationOpen_Implementation(int32 Slot, int32 Tier, int32 PlayerTier, bool bForumComplete) { return false; }

	/** Script side of TrainTimeMsOf (the board's HOLLices rule); BaseMs without script. */
	UFUNCTION(BlueprintCallable, BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	int32 ScriptTrainTimeMs(int32 Slot, FName UnitType, int32 BaseMs, int32 LicesOption, int32 PercentFaster);
	virtual int32 ScriptTrainTimeMs_Implementation(int32 Slot, FName UnitType, int32 BaseMs, int32 LicesOption, int32 PercentFaster) { return BaseMs; }

	/** Script side of GatherRateOf (D1006, HOLLaborPits::ZombieGatherRate); BaseRate without script. */
	UFUNCTION(BlueprintCallable, BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	float ScriptGatherRate(int32 Slot, FName UnitType, float BaseRate);
	virtual float ScriptGatherRate_Implementation(int32 Slot, FName UnitType, float BaseRate) { return BaseRate; }

	/** Script side of UnitCostOf (D937, HOLPitEffectRules::ScaledCost over the registry of standing Pits); BaseCost without script. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	int32 ScriptUnitCost(int32 Slot, FName UnitType, int32 BaseCost);
	virtual int32 ScriptUnitCost_Implementation(int32 Slot, FName UnitType, int32 BaseCost) { return BaseCost; }

	/** Script side of RageDurationOf (D937, HOLPitEffectRules::ScaledDurationMs over the registry of standing Pits); BaseMs without script. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	int32 ScriptRageDurationMs(int32 Slot, int32 BaseMs);
	virtual int32 ScriptRageDurationMs_Implementation(int32 Slot, int32 BaseMs) { return BaseMs; }

	/** Script side of CorpseHoldExtraOf (D937, HOLBloodAltar::CorpseLifetimeMs over the Altars handed by AltarStanding); BaseMs without script. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	int32 ScriptCorpseLifetimeMs(int32 Slot, FVector2D Corpse, int32 BaseMs);
	virtual int32 ScriptCorpseLifetimeMs_Implementation(int32 Slot, FVector2D Corpse, int32 BaseMs) { return BaseMs; }

	/** Script side of AbominationCorpsesOf (D184, HOLAbomination::CorpsesOnDeath under the owner's corpse cap HOLCorpseRules::DefaultCapPerOwner); 0 without script. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	int32 ScriptAbominationCorpses(int32 Burst, int32 CorpsesOnMap);
	virtual int32 ScriptAbominationCorpses_Implementation(int32 Burst, int32 CorpsesOnMap) { return 0; }

	/** Script side of CurseStrengthOf (D937, HOLNecroTower::CurseStrength with HOLLegionsValues::TowerCursePercentMore); BaseStrength without script. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	int32 ScriptCurseStrength(int32 Slot, int32 BaseStrength, bool bTowerResearched);
	virtual int32 ScriptCurseStrength_Implementation(int32 Slot, int32 BaseStrength, bool bTowerResearched) { return BaseStrength; }

	/** Script side of BastionMaxHealthOf (HOLDawnBastion::BuildingMaxHealth over the seat's applied tier 1 option); Base without script. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	int32 ScriptBastionMaxHealth(int32 Slot, FName BuildingType, int32 Base);
	virtual int32 ScriptBastionMaxHealth_Implementation(int32 Slot, FName BuildingType, int32 Base) { return Base; }

	/** Script side of BastionTowerHealOf (HOLDawnBastion::BlessedTowerHeal over the seat's applied tier 1 option); 0 without script. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	float ScriptBastionTowerHeal(int32 Slot, FName BuildingType, float DistanceCm, float DeltaSeconds);
	virtual float ScriptBastionTowerHeal_Implementation(int32 Slot, FName BuildingType, float DistanceCm, float DeltaSeconds) { return 0.f; }

	/** GALADRIEL-1300 (D184): the standing Cursed Cemeteries handed to the script before it runs (forget them all, then one CemeteryStanding per finished living Cemetery), then ScriptRiseCemeteries reads the death log and spawns (HOLCursedCemetery::DeathsThatRise). */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	void ResetCemeteries();
	virtual void ResetCemeteries_Implementation() {}

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	void CemeteryStanding(int32 Slot, FVector2D Position);
	virtual void CemeteryStanding_Implementation(int32 Slot, FVector2D Position) {}

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	void ScriptRiseCemeteries();
	virtual void ScriptRiseCemeteries_Implementation() {}

	/** The newest death sequence ScriptRiseCemeteries has been asked about (the script's cursor does the rest): no script call while the log holds nothing newer. */
	int32 CemeteryLastSequence = 0;

	/** The standing Blood Altars handed to the script before a body's lifetime is asked: forget them all, then one AltarStanding per finished living Altar. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	void ResetAltars();
	virtual void ResetAltars_Implementation() {}

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	void AltarStanding(int32 Slot, FVector2D Position);
	virtual void AltarStanding_Implementation(int32 Slot, FVector2D Position) {}

	/** The standing Pits handed to the script before a cost is asked: forget them all, then one PitStanding per finished living Pit (Id = its actor's unique id). */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	void ResetPits();
	virtual void ResetPits_Implementation() {}

	/** ResetPits, then one PitStanding per finished living DamnedPit of the world (shared by UnitCostOf and RageDurationOf). */
	void FeedStandingPits(const UWorld* World);

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	void PitStanding(int32 Slot, int32 Id);
	virtual void PitStanding_Implementation(int32 Slot, int32 Id) {}

	/** Script side of HealHpPerHonorOf (HOLHonorSources::HealHpPerHonorOf); BaseHpPerHonor without script. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	int32 ScriptHealHpPerHonor(int32 Slot, int32 BaseHpPerHonor, int32 MonasteryOption, int32 MonasteryHpPerHonor);
	virtual int32 ScriptHealHpPerHonor_Implementation(int32 Slot, int32 BaseHpPerHonor, int32 MonasteryOption, int32 MonasteryHpPerHonor) { return BaseHpPerHonor; }

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	int32 AdvanceSpecialization(int32 Slot, int32 ElapsedMs, bool bForumStanding);
	virtual int32 AdvanceSpecialization_Implementation(int32 Slot, int32 ElapsedMs, bool bForumStanding) { return 0; }

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	FHOLSpecializationView ViewSpecialization(int32 Slot);
	virtual FHOLSpecializationView ViewSpecialization_Implementation(int32 Slot) { return FHOLSpecializationView(); }

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	void SetSeatNomad(int32 Slot, bool bNomad);
	virtual void SetSeatNomad_Implementation(int32 Slot, bool bNomad) {}

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	void NoteSeatForumComplete(int32 Slot);
	virtual void NoteSeatForumComplete_Implementation(int32 Slot) {}

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	bool SeatHasCompleteForum(int32 Slot);
	virtual bool SeatHasCompleteForum_Implementation(int32 Slot) { return true; }

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	bool SeatIsNomadDefeated(int32 Slot, int32 PeasantCount);
	virtual bool SeatIsNomadDefeated_Implementation(int32 Slot, int32 PeasantCount) { return false; }

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	int32 NomadStartingAmount(int32 Resource, int32 StandardAmount);
	/** One resource of a Nomad seat's starting stock (Resource: 0 food, 1 wood, 2 stone, 3 gold, EHOLResource order); StandardAmount without script. */
	virtual int32 NomadStartingAmount_Implementation(int32 Resource, int32 StandardAmount) { return StandardAmount; }

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	int32 NomadForumCost(int32 Resource);
	/** One resource of a Nomad seat's first forum's price (Resource: 0 food, 1 wood, 2 stone, 3 gold); nothing without script. */
	virtual int32 NomadForumCost_Implementation(int32 Resource) { return 0; }

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	int32 NomadGroupSizeAt(int32 Peasants, int32 Group);
	/** The size of the Nomad's starting group Group (HOLNomad::SplitIntoGroups), 0 past the last; one group of all without script. */
	virtual int32 NomadGroupSizeAt_Implementation(int32 Peasants, int32 Group) { return Group == 0 ? Peasants : 0; }

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	bool NomadGroupFarEnough(int32 DistanceToClosestEnemyCm);
	virtual bool NomadGroupFarEnough_Implementation(int32 DistanceToClosestEnemyCm) { return true; }

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Specialization")
	int32 NomadSiteMinDistanceCm(int32 RadiusCm);
	virtual int32 NomadSiteMinDistanceCm_Implementation(int32 RadiusCm) { return RadiusCm; }

private:
	/** The world time (ms) of the last tick, -1 before the first. */
	int64 LastTickMs = -1;
};
