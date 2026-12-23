// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Simulation/HOLZoneEffectRules.h"
#include "Simulation/HOLHeroSheet.h"
#include "Subsystems/WorldSubsystem.h"
#include "HOLHeroSubsystem.generated.h"

class AHOLBuilding;
class AHOLPlayerState;
enum class EHOLHeroAbility : uint8;
enum class EHOLXPSource : uint8;
struct FHOLCombatFragment;
struct FHOLUnitStateFragment;
struct FHOLUnitTypeConstants;

/** J8a.4: a simulation step's end, the hero sheets already written (Step: UHOLSimulationSubsystem::GetStepIndex). */
DECLARE_DYNAMIC_MULTICAST_DELEGATE_OneParam(FHOLOnHeroStep, int32, Step);

/**
 * The true hero sheets (J8-Q5, J8a3-Q1 = A), where the simulation runs (solo, server; it does nothing on a client): at
 * the end of every simulation step, each slot's sheet is made from his entity (HOLHeroSheet::Make: present, health, death
 * step) and its copies written, only when they change: the public part in AHOLGameState (every machine), the private part
 * in the slot's AHOLPlayerState (its owner; an AI slot has none, its private part stays here). It only reads the
 * simulation.
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLHeroSubsystem : public UWorldSubsystem
{
	GENERATED_BODY()

public:
	/** The slot's true sheet (solo, server); the default (None) out of range or on a client. */
	const FHOLHeroSheets& GetSheets(int32 Slot) const;

	/** Follows the simulation's steps (OnWorldBeginPlay; a test world calls it itself). Refused on a client: false. */
	bool BindSteps();

	/** Makes every slot's sheet from its hero now and writes the copies that changed (the end of each step). */
	void UpdateSheets();

	/**
	 * J8b.2: XP earned by the slot's side (a kill, a building finished; HOLHeroXP), added to his true sheet; the copies and
	 * his body's level follow at the step's end (UpdateSheets). Nothing out of range, on a client, or for XP <= 0.
	 */
	void AddXP(int32 Slot, int32 XP, EHOLXPSource Source);

	/** D859 n. 9: a duel won, 150 XP (HOLHeroXP::DuelXP at the Duel source) added to the slot's sheet; the script's duel ledger calls it (authority only, nothing on a client). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Hero")
	void AwardDuelXP(int32 Slot);

	/** prio:21 (GDD 13.7, D88 / D138): the XP of a successful crusade, added to the slot's sheet (AddXP, the Combat source); the script rule decides the amount. Authority only. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Hero")
	void AwardCrusadeXP(int32 Slot, int32 XP);

	/** Development (hol.Hero.SetXP): the slot's XP set, its copies written at once. False out of range or on a client. */
	bool SetXP(int32 Slot, int32 XP);

	/** R7.10: the slot's copies written again now (a player back with a new player state). False out of range or on a client. */
	bool RewriteCopies(int32 Slot);

	/**
	 * J8a.4: the script's return rule (Script/Hero) follows the steps here: broadcast at the end of each simulation step,
	 * right after UpdateSheets, where the simulation runs (solo, server; never on a client).
	 */
	UPROPERTY(BlueprintAssignable, Category = "HeroesOfLiberty|Hero")
	FHOLOnHeroStep OnHeroStep;

	/**
	 * J8a.4: the slot's dead hero may come back (the delay over): his true sheet ReadyToReturn, kept until he is born
	 * again (HOLHeroSheet::Make), the copies written at once. False out of range, on a client, or when he is not dead.
	 */
	bool SetReturnReady(int32 Slot);

	/**
	 * J8a.4: the slot's dead hero born again at full health by its forum: PlaceIndex -1 the main forum (it must stand),
	 * another index one of the slot's other forums (FindOtherForums, D540, D384, D783). Born at the next step's start,
	 * through the starting hero's path (RequestUnits). False: on a client, out of range, the slot defeated, its hero not
	 * dead (alive, none, or a return already asked), or no such place.
	 */
	bool RequestReturn(int32 Slot, int32 PlaceIndex);

	/**
	 * D540, D384, D783: the slot's other forums, the places a hero can come back to besides its main forum: its finished
	 * secondary centres (HOLBuildingTypeNames::SecondaryCentre), sorted by X then Y so that an index names the same forum
	 * on every call. The one source of UHOLHeroLibrary::GetOtherForumPositions and of RequestReturn's PlaceIndex.
	 */
	static void FindOtherForums(const UWorld& World, int32 Slot, TArray<const AHOLBuilding*>& OutForums);

	/**
	 * J8a.4 loop 4: the slot's paid return in one block: Price gold taken from its stock only if it has that much and the
	 * hero is born (RequestReturn), nothing taken otherwise. False: on a client, Price negative, no stock (an AI slot, no
	 * player state), not enough gold, or RequestReturn refused (alive, a return already asked, no such place, defeated).
	 */
	bool BuyReturn(int32 Slot, int32 PlaceIndex, int32 Price);

	/**
	 * J8c.2: the slot's hero cries Serrez les rangs (J8c-Q2): his cool-down starts, and at the next combat step his units
	 * within HOLHeroAbility::AuraRadius of him are under the cry (ConsumeCloseRanks). False: on a client, out of range, the
	 * hero not alive, or the cry not ready (HOLHeroAbility::CanCast).
	 */
	bool CastCloseRanks(int32 Slot);

	/**
	 * CELEBORN-0805 (prio:53, D1090): the slot's hero launches Dernier Rempart: the cast decision is HOLHeroAbility::CanCast (alive, level 10, cool-down over), then the effect 901
	 * is laid around his place (UHOLMoraleLibrary::ApplyEffectAround, radius and duration of the script's cvars) on his own units, his camp's and his mutual allies' (the processor's aura rule).
	 * False: on a client, no living hero, below level 10 or not ready.
	 */
	bool CastLastBulwark(int32 Slot);

	/**
	 * T3: the slot's hero takes the talent of Family in his next row (D105: a point kept in reserve may be spent when the
	 * player wants, even dead). Checked by HOLHeroTalent::CanPick against his level; written to his true sheet, the copies
	 * at once. False: on a client, out of range, no hero yet, no point in reserve, no row left or no such family.
	 */
	bool PickTalent(int32 Slot, int32 Family);

	/** Development (hol.Hero.ResetTalents, tests): the slot's talents given back, every point in reserve again. False on a client or out of range. */
	bool ResetTalents(int32 Slot);

	/** J8c.2, the combat processor: whether the slot's hero cried since its last step (then forgotten). */
	bool ConsumeCloseRanks(int32 Slot);

	/**
	 * J8c.2: the slot's hero plants his banner at Location (J8c-Q3): it gives his aura there for HOLHeroAbility::
	 * BannerDurationMs, even once he is dead; one at a time, his cool-down starts. False: on a client, out of range, the
	 * hero not alive, below level 4 or the banner not ready (HOLHeroAbility::CanCast), or Location farther than
	 * HOLHeroAbility::BannerPlantRange from him.
	 */
	bool PlantBanner(int32 Slot, const FVector& Location);

	/** J8c.2: where the slot's banner stands; false when it has none standing. */
	bool GetBanner(int32 Slot, FVector& OutLocation) const;

	/**
	 * D859: the slot puts a Seal of Light at Center: a zone (HOLZoneEffect::LightSeal*) that slows the units hostile to the slot while it
	 * lasts; one per slot at a time (a new one replaces it). Where the simulation runs: false on a client or out of range of the slots.
	 * The cast range (800 cm) and the cool-down (40 s) are the caller's (the UnitAbilities line), not checked here.
	 */
	bool StartLightSeal(int32 Slot, const FVector& Center);

	/**
	 * GLORFINDEL-1110 (D964, the Necromancer's curse slows the WALK): the slot lays a slow zone of RadiusCm at Center for DurationMs that slows the units hostile to
	 * the slot by SlowPercent (-30 % -> they walk at 70 %), read by the same step as the Seal of Light (ZoneSpeedPercent). Not one per slot (two Necromancers both
	 * slow); the slot's Seal of Light and Sacred Light stay. Server or solo only; false on a client or a bad slot / radius / duration / percent.
	 */
	bool StartNecroCurseSlow(int32 Slot, const FVector& Center, int32 RadiusCm, int32 DurationMs, int32 SlowPercent);

	/** D689, Sacred Light: the slot puts a healing zone at Center (S1-a). One per slot and per kind: the slot's Seal stays. Server or solo only. */
	bool StartSacredLight(int32 Slot, const FVector& Center);

	/** D859: the zones put down (expired ones are dropped when another starts; HOLZoneEffect::ZoneActive says which are active now). */
	const TArray<HOLZoneEffect::FZone>& GetZones() const { return Zones; }

	/** D859: the zones' clock in milliseconds (counted at each step's end like the cool-downs): the NowMs of HOLZoneEffect::ZoneActive. */
	int32 GetZoneNowMs() const { return ZoneClockMs; }

	/** Renforts de l'Aube (D689, D391): a squad called at Center. The light column (a pending call) stands for AnnounceMs for EVERY slot to see; then the squad of
	 * SquadSize Virtuous Knights appears at the centre if the WHOLE squad fits (population used + SquadPopulation <= PopulationCap), else nothing arrives.
	 * The order's rules (cost, cool-down, tier, room) are the script's (HOLDawnReinforcements::CanCall), checked before. Server or solo only. */
	struct FHOLReinforcementCall
	{
		int32 OwnerSlot = -1;
		int32 CenterXCm = 0;
		int32 CenterYCm = 0;
		int32 ArriveMs = 0;
		int32 SquadSize = 0;
		int32 SquadPopulation = 0;
		int32 PopulationCap = 0;
	};
	bool StartReinforcements(int32 Slot, const FVector& Center, int32 SquadSize, int32 SquadPopulation, int32 PopulationCap, int32 AnnounceMs);

	/** The light columns standing (the calls waiting to arrive), visible to every slot, the enemy's included. */
	const TArray<FHOLReinforcementCall>& GetReinforcementColumns() const { return Reinforcements; }

	/** J8c.2: milliseconds before the slot's hero can cast Ability again (0: ready; the aura: 0). */
	int32 GetCooldownMs(int32 Slot, EHOLHeroAbility Ability) const;

	/** J8c.2 (hol.Hero.ResetAbilities, tests): the slot's cool-downs over, its banner and a pending cry gone. False out of range or on a client. */
	bool ResetAbilities(int32 Slot);

	/**
	 * SAURON-V4B (D35, GDD 10.5): the slot's banner cool-down over at once (the Dawn's duel victory: "recharge immediate de la Banniere de l'Aube"); the
	 * banner standing, if any, and the cry's cool-down are left alone. The script's duel ledger calls it (authority only). False out of range or on a client.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Hero")
	bool ResetBannerCooldown(int32 Slot);

	/** The slot's AHOLPlayerState in the game state's PlayerArray (as HOLAISummary::ReadStock); nullptr for an AI slot. */
	static AHOLPlayerState* FindPlayerState(const UWorld& World, int32 Slot);

protected:
	virtual bool DoesSupportWorldType(const EWorldType::Type WorldType) const override;
	virtual void Initialize(FSubsystemCollectionBase& Collection) override;
	virtual void OnWorldBeginPlay(UWorld& InWorld) override;
	virtual void Deinitialize() override;

private:
	void OnStepEnded(int64 StepIndex);
	/** The slot's copies (game state, player state), each written only when it changed. */
	void WriteCopies(int32 Slot) const;
	/** D4: the slot's duel (the script book's view) copied into its public sheet, the end step from the clock. */
	void CopyDuelView(int32 Slot);
	/** D5b: sends the units that are not duelists out of each duel circle (server and solo), once each, while the circle stands. */
	void ClearDuelCircles();
	/** The units already sent out of a circle (taken off when they stand outside it or the duel ends). */
	TSet<uint32> SentOutOfDuel;
	/** J8b.2: his body brought to the level of his XP (attack, max health; the HP gained added), alive only. */
	void ApplyLevel(int32 Slot, FHOLUnitStateFragment* State, FHOLCombatFragment* Combat, const FHOLUnitTypeConstants* Constants) const;
	void UnbindSteps();

	/** One per slot (FHOLMatchConfig::MaxSlots). */
	TArray<FHOLHeroSheets> Sheets;
	FDelegateHandle StepEndedHandle;
	/** J8a.4: one bit per slot whose return was asked, until his new body is seen (UpdateSheets). */
	uint8 PendingReturns = 0;

	/** J8c.2: a slot's abilities where the simulation runs (cool-downs, banner), counted down at each step's end. */
	struct FAbilities
	{
		int32 CloseRanksCooldownMs = 0;
		int32 BannerCooldownMs = 0;
		int32 LastBulwarkCooldownMs = 0;
		/** Milliseconds its banner still stands at BannerLocation; 0: none. */
		int32 BannerMs = 0;
		FVector BannerLocation = FVector::ZeroVector;
		/** Cried since the combat processor's last step (ConsumeCloseRanks). */
		bool bCloseRanksPending = false;
	};
	/** One per slot, as Sheets. */
	TArray<FAbilities> Abilities;
	/** D859: the zones standing (at most one per slot). */
	TArray<HOLZoneEffect::FZone> Zones;
	int32 ZoneClockMs = 0;
	/** The Dawn's reinforcements waiting for their arrival (StartReinforcements), served by TickAbilities. */
	TArray<FHOLReinforcementCall> Reinforcements;
	void TickReinforcements();
	/** J8c.2: the cool-downs and the banners counted down by a step (OnStepEnded). */
	void TickAbilities();
	/** J8c.3: the step Milliseconds from now (the simulation's step, rounded up to whole steps). */
	int32 GetStepsFromNow(int32 Milliseconds) const;
	/** J8c.3: the step the slot's Ability is ready again, in his private sheet (J8-Q5). */
	void SetReadyStep(int32 Slot, EHOLHeroAbility Ability, int32 Step);
};
