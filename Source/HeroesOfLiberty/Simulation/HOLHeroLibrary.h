// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Kismet/BlueprintFunctionLibrary.h"
#include "Simulation/HOLHeroAbilityRules.h"
#include "Simulation/HOLHeroSheet.h"
#include "HOLHeroLibrary.generated.h"

/**
 * The hero's return for Blueprint and Angelscript (J8a.4, J8a4-Q6 = A): the rule and the decision live in script
 * (Script/Hero, namespace HOLHero:: there, the library's name without U and Library); C++ keeps the network, the gold and
 * the birth. Slots and steps in int32 (script has no uint8 nor int64). Reading works everywhere (a client reads its
 * copies); acting is for the authority (server, solo) and answers false on a client.
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLHeroLibrary : public UBlueprintFunctionLibrary
{
	GENERATED_BODY()

public:
	/** The slot's hero state: the true sheet on the server, the game state's public copy on a client. None out of range. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static EHOLHeroState GetHeroState(const UObject* WorldContextObject, int32 Slot);

	/** The slot's hero level (0 without a hero), as GetHeroState reads it. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetHeroLevel(const UObject* WorldContextObject, int32 Slot);

	/** The slot's hero exact HP (0 dead or without a hero), as GetHeroState reads it (J8a.5: the hero's block). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetHeroHealth(const UObject* WorldContextObject, int32 Slot);

	/**
	 * A hero's HP when whole: the Hero type's MaxHealth (450, J8a-Q1) at the level of the slot's public sheet (J8b-Q3: 486
	 * at level 2; level 1 for Slot -1 or no level yet); 0 without the unit types (J8a.5: the hero's block).
	 */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetHeroMaxHealth(const UObject* WorldContextObject, int32 Slot = -1);

	/**
	 * The step the slot's hero fell at (-1 alive or without a hero): the true sheet on the server; on a client, the local
	 * player's own private copy, -1 for any other slot (private, D270).
	 */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetHeroDeathStep(const UObject* WorldContextObject, int32 Slot);

	/**
	 * J8b.4: the slot's hero XP where it is known (J8-Q5: to its owner alone): the true sheet on the server or in solo; on a
	 * client, the local player's own private copy, -1 for any other slot.
	 */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetHeroXP(const UObject* WorldContextObject, int32 Slot);

	/** J8b.4: the total XP to reach Level (HOLHeroXP::GetLevelXP: 0, 200, 600, 1 300, 2 200, 3 300, 4 600, 6 100, 7 800, 9 700; clamped to 1..10). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero")
	static int32 GetLevelXP(int32 Level);

	/** J8b.4: the last level (HOLHeroXP::MaxLevel, 10 since CELEBORN-1925). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero")
	static int32 GetMaxLevel();

	/** Slots of a match (FHOLMatchConfig::MaxSlots): the slots run 0 to this less one. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero")
	static int32 GetNumSlots();

	/** The slot is out of the match (AHOLGameState::IsSlotDefeated); false without a game state. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static bool IsSlotDefeated(const UObject* WorldContextObject, int32 Slot);

	/**
	 * The slot's gold (J8a.5 loop 1b, the return's quote): its stock on the server; on a client, the local player's own,
	 * -1 for any other slot (its stock replicates to its owner only); -1 without stock (an AI slot, no player state).
	 */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetSlotGold(const UObject* WorldContextObject, int32 Slot);

	/** Simulation steps per second (UHOLSimulationSettings::SimulationRateHz, D217). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero")
	static int32 GetSimulationRateHz();

	/**
	 * The return times' percent (hol.Hero.ReturnTimePercent, J8a.4 loop 5): the delay and the price's drop at this percent of
	 * the rules' for the network test; 100 (the default) the real rules; 1 at least.
	 */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero")
	static int32 GetReturnTimePercent();

	/**
	 * The simulation's step (UHOLSimulationSubsystem::GetStepIndex, the clock of the death steps) on the server; on a
	 * client, the server's step estimated by the reception clock, -1 before its first sample.
	 */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetServerStep(const UObject* WorldContextObject);

	/**
	 * J8c.3: the step the slot's Ability is ready again (private sheet, J8-Q5: the owner's slot only on a client; compare
	 * with GetServerStep); 0 never cast; -1 unknown (another's slot on a client, out of range).
	 */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetHeroAbilityReadyStep(const UObject* WorldContextObject, int32 Slot, EHOLHeroAbility Ability);

	/** T3: the number of talents the slot's hero took (private sheet: the owner's slot only on a client); -1 unknown. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetHeroTalentCount(const UObject* WorldContextObject, int32 Slot);

	/** T3: the family of the slot's hero's Index-th talent (the row 2 + Index), -1 none or unknown. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetHeroTalentFamily(const UObject* WorldContextObject, int32 Slot, int32 Index);

	/** T3: the families holding a seal / a key talent (one bit each, public sheet), 0 unknown. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetHeroTalentSeals(const UObject* WorldContextObject, int32 Slot);
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetHeroTalentKeys(const UObject* WorldContextObject, int32 Slot);

	/** T3: the server's rule (HOLHeroTalent::CanPick), here so the script's own rules are checked against it. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero")
	static bool CanPickTalent(int32 Level, int32 NumPicks, int32 Family);

	/** T6: whether the talent of Family in Row (2 to 9) has an effect in the game (HOLHeroTalent::HasEffect). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero")
	static bool TalentHasEffect(int32 Row, int32 Family);

	/** T5: the name of the talent of Family in Row, as Tools/Data/Talents.csv (the dev table, GDD 13.2) spells it; empty when the file is missing (a package).
	 * Only the test that keeps the game's names (HOLTalentNames.as) equal to the table reads it. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero")
	static FString GetTalentCsvName(int32 Row, int32 Family);

	/** T5: the sound that tells a talent point was just spent (the hero's level-up sound for now, 2D, locally). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static void PlayTalentTakenSound(const UObject* WorldContextObject);

	/** J8c.3: the level the hero's Ability opens at (D52: 1, the banner 4). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero")
	static int32 GetHeroAbilityUnlockLevel(EHOLHeroAbility Ability);

	/** J8c.4: the whole cool-down of the hero's Ability, in seconds (the cry 60, the banner 120; the aura 0). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero")
	static int32 GetHeroAbilityCooldownSeconds(EHOLHeroAbility Ability);

	/** J8c.3: the slot's hero's cries so far (public sheet, wraps at 256): one more, the cry is shown. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetHeroCries(const UObject* WorldContextObject, int32 Slot);

	/**
	 * D4: the slot's hero's duel as the public sheet shows it (every machine): the code (0 none, 1 a challenge sent waits, 2 one
	 * received waits, 3 a duel is on), the other hero's slot (-1 none) and the step the window closes or the duel times out at (-1 none).
	 */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetHeroDuelCode(const UObject* WorldContextObject, int32 Slot);
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetHeroDuelOpponent(const UObject* WorldContextObject, int32 Slot);
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetHeroDuelEndStep(const UObject* WorldContextObject, int32 Slot);
	/** D4: the circle of the slot's duel on (cm): centre X, Y and the radius in Z; Z 0 when none. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static FVector GetHeroDuelArena(const UObject* WorldContextObject, int32 Slot);

	/** J8c.3: the step the slot's last banner falls at (public sheet; -1 never planted), and where it stands (cm). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetHeroBannerEndStep(const UObject* WorldContextObject, int32 Slot);

	/** CELEBORN-0830: the step the slot's Dernier Rempart zone falls at (public sheet; -1 never launched): a new, later value is a new launch (the screen's announcement). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetHeroLastBulwarkEndStep(const UObject* WorldContextObject, int32 Slot);
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static FIntPoint GetHeroBannerLocation(const UObject* WorldContextObject, int32 Slot);

	/** The slot's main forum is in the world and not down (ruin, rebuilding). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static bool IsMainForumStanding(const UObject* WorldContextObject, int32 Slot);

	/** The slot's main forum's place (cm, rounded), standing or down; (0, 0) without one. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static FIntPoint GetMainForumPosition(const UObject* WorldContextObject, int32 Slot);

	/** The slot's other forums' places (cm), in the order RequestHeroReturn's PlaceIndex names them (UHOLHeroSubsystem::FindOtherForums: its finished secondary centres, D540, D783). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static TArray<FIntPoint> GetOtherForumPositions(const UObject* WorldContextObject, int32 Slot);

	/** Server: the slot's dead hero ready to return (UHOLHeroSubsystem::SetReturnReady). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static bool SetHeroReturnReady(const UObject* WorldContextObject, int32 Slot);

	/**
	 * Server: Amount gold taken from the slot's stock if it has that much (true), nothing taken otherwise (false). False
	 * for a negative amount and for a slot without stock (no AHOLPlayerState: an AI slot before IA0.1).
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static bool TryPayGold(const UObject* WorldContextObject, int32 Slot, int32 Amount);

	/** Server: the slot's dead hero born again by a forum (UHOLHeroSubsystem::RequestReturn; PlaceIndex -1 the main forum). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static bool RequestHeroReturn(const UObject* WorldContextObject, int32 Slot, int32 PlaceIndex);

	/**
	 * Server: the slot's paid return in one block (UHOLHeroSubsystem::BuyReturn): Price gold taken only if the slot has it
	 * and the hero is born (PlaceIndex as RequestHeroReturn's); refused, nothing is taken.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static bool BuyHeroReturn(const UObject* WorldContextObject, int32 Slot, int32 PlaceIndex, int32 Price);

	/**
	 * Server (D891, GLORFINDEL-1123pb): the slot's hero plants his banner at Location (cm) by UHOLHeroSubsystem::PlantBanner, the very function the
	 * player's order reaches (IssueHeroAbilityOrder, then the hero subsystem's step): same refusals (hero dead, level, cool-down, reach). False when
	 * refused and on a client. The AI's HOLAIBrain::ThinkPowers calls it; the rule that picks the point is HOLAIPowerCall::PlanBanner (script).
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static bool PlantHeroBanner(const UObject* WorldContextObject, int32 Slot, const FVector& Location);

	/**
	 * GLORFINDEL-1123pd (D891): where the slot's hero stands (cm, his place of the simulation step, never the interpolated view), the ONE position reader of the script (the AI's banner place, the
	 * player's cast origin when no soldier is left). False (and the origin in OutLocation) without a living hero on the map, and on a client. Server and solo.
	 */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static bool GetHeroLocation(const UObject* WorldContextObject, int32 Slot, FVector& OutLocation);

	/**
	 * GLORFINDEL-1124b (D839: a binding to expose, for D900): the unit id of the slot's living hero (the id the unit table and the orders name him by), the same
	 * hero GetHeroLocation reads (FindHeroUnit). -1 without a living hero on the map, on a client (no unit table) and without a world. Server and solo.
	 */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Hero", meta = (WorldContext = "WorldContextObject"))
	static int32 GetHeroUnitId(const UObject* WorldContextObject, int32 Slot);
};
