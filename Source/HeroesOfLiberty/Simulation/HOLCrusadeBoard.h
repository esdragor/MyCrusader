// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Subsystems/WorldSubsystem.h"
#include "HOLCrusadeBoard.generated.h"

// The Templar crusade rules where the server thinks (SAURON-1128c, GDD 13.7, D90 / D91 / D96 / D100 / D135 / D136 / D139 / D140 / D185,
// D836 point 3 style: the script is the only source). The structures below are the bridge's own minimal copies of the script's
// (Script/Factions/HOLCrusadeRules.as, HOLCrusadeBonuses.as, HOLCrusadeCooldowns.as): the script subclass converts them. C++ never decides
// a number: it counts, measures and keeps, the board answers.

/** What the slot owns, READ BY THE SCRIPT from the world (HOLCrusadeCounts.as): the caller of a call passes no count (SAURON-1329c). */
USTRUCT(BlueprintType)
struct HEROESOFLIBERTY_API FHOLCrusadeBoardCounts
{
	GENERATED_BODY()

	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 Commanderies = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 Tier = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 Citadels = 0;
};

/** As FHOLCrusadeBonusInputs of HOLCrusadeBonuses.as: what the player owns. */
USTRUCT(BlueprintType)
struct HEROESOFLIBERTY_API FHOLCrusadeBoardInputs
{
	GENERATED_BODY()

	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 Commanderies = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 Tier = 0;
	/** Templar citadels standing (counted by the caller). */
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 Citadels = 0;
	/** Seconds the Preacher has marched ALIVE with the column. */
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 PreacherMarchSeconds = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 GloryRanks = 0;
};

/** As FHOLCrusadeSize of HOLCrusadeRules.as. */
USTRUCT(BlueprintType)
struct HEROESOFLIBERTY_API FHOLCrusadeBoardSize
{
	GENERATED_BODY()

	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 Commanderies = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 Envelope = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 Troops = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 Veterans = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 MalteseCannons = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 MalteseArquebusiers = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 Total = 0;
};

/** As FHOLGloryGain of HOLCrusadeBonuses.as: the glory ranks the slot holds AFTER the event (not a delta) and the gold it pays. */
USTRUCT(BlueprintType)
struct HEROESOFLIBERTY_API FHOLCrusadeBoardGain
{
	GENERATED_BODY()

	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 Ranks = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 Gold = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	bool bCapped = false;
};

/** As FHOLMiniCrusadeOutcome of HOLCrusadeRules.as. */
USTRUCT(BlueprintType)
struct HEROESOFLIBERTY_API FHOLCrusadeBoardMini
{
	GENERATED_BODY()

	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 Gold = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 GloryRanks = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	bool bTroopsControllable = false;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	bool bDisillusion = false;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 DisillusionSeconds = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 CooldownSeconds = 0;
};

/** As FHOLCrusadeFronts of HOLCrusadeCooldowns.as: the two independent cooldowns (seconds). */
USTRUCT(BlueprintType)
struct HEROESOFLIBERTY_API FHOLCrusadeBoardFronts
{
	GENERATED_BODY()

	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 MainCooldown = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Crusade")
	int32 MiniCooldown = 0;
};

/**
 * The crusade rules for the server, as UHOLCampBoard: UHOLCrusadeSubsystem (C++, the state per slot) asks the world's board; the script
 * subclass (Script/Factions/HOLCrusadeBoardScript.as) answers by HOLCrusadeBonuses / HOLCrusadeRules / HOLCrusadeCooldowns. Abstract: only a
 * script subclass is born. Without it there is no C++ rule to fall back on: the default of each event is inert (zeros, nothing launches)
 * and logs an error. Server and solo only.
 */
UCLASS(Abstract)
class HEROESOFLIBERTY_API UHOLCrusadeBoard : public UWorldSubsystem
{
	GENERATED_BODY()

public:
	/** The world's crusade board (its script subclass), or null (no script compiled, or no world). */
	static UHOLCrusadeBoard* Find(const UWorld* World);

	virtual bool ShouldCreateSubsystem(UObject* Outer) const override;

	/** HOLCrusadeCounts: the commanderies (contingents), the tier and the standing citadels of the slot, counted from the world by the script. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Crusade")
	FHOLCrusadeBoardCounts CrusadeReadCounts(int32 Slot);
	virtual FHOLCrusadeBoardCounts CrusadeReadCounts_Implementation(int32 Slot);

	/** ComposeCall: citadels + Preacher + glory -> the size of the call (envelope, veterancy, Maltese contingent). */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Crusade")
	FHOLCrusadeBoardSize CrusadeCompose(const FHOLCrusadeBoardInputs& Inputs);
	virtual FHOLCrusadeBoardSize CrusadeCompose_Implementation(const FHOLCrusadeBoardInputs& Inputs);

	/** MainCallSuccess (D90 / D91): the ranks held after a successful MAIN call and the gold of the call. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Crusade")
	FHOLCrusadeBoardGain CrusadeMainSuccess(int32 Ranks, int32 Contingents, int32 MainCallGold);
	virtual FHOLCrusadeBoardGain CrusadeMainSuccess_Implementation(int32 Ranks, int32 Contingents, int32 MainCallGold);

	/** DuelVictory (D100): the ranks held after a won duel, no gold. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Crusade")
	FHOLCrusadeBoardGain CrusadeDuelVictory(int32 Ranks, int32 Contingents);
	virtual FHOLCrusadeBoardGain CrusadeDuelVictory_Implementation(int32 Ranks, int32 Contingents);

	/** ResolveMiniCrusade (D136): the outcome of a mini-crusade. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Crusade")
	FHOLCrusadeBoardMini CrusadeResolveMini(bool bSucceeded, int32 MainCallGold);
	virtual FHOLCrusadeBoardMini CrusadeResolveMini_Implementation(bool bSucceeded, int32 MainCallGold);

	/** HOLCrusadeCooldowns: StartMain / StartMini (bMain), Tick, ResetMini (D185), CanLaunchMain / CanLaunchMini. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Crusade")
	FHOLCrusadeBoardFronts CrusadeFrontsStart(const FHOLCrusadeBoardFronts& Fronts, bool bMain, int32 Seconds);
	virtual FHOLCrusadeBoardFronts CrusadeFrontsStart_Implementation(const FHOLCrusadeBoardFronts& Fronts, bool bMain, int32 Seconds);

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Crusade")
	FHOLCrusadeBoardFronts CrusadeFrontsTick(const FHOLCrusadeBoardFronts& Fronts, int32 DeltaSeconds);
	virtual FHOLCrusadeBoardFronts CrusadeFrontsTick_Implementation(const FHOLCrusadeBoardFronts& Fronts, int32 DeltaSeconds);

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Crusade")
	FHOLCrusadeBoardFronts CrusadeFrontsResetMini(const FHOLCrusadeBoardFronts& Fronts);
	virtual FHOLCrusadeBoardFronts CrusadeFrontsResetMini_Implementation(const FHOLCrusadeBoardFronts& Fronts);

	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Crusade")
	bool CrusadeFrontsCanLaunch(const FHOLCrusadeBoardFronts& Fronts, bool bMain);
	virtual bool CrusadeFrontsCanLaunch_Implementation(const FHOLCrusadeBoardFronts& Fronts, bool bMain);

protected:
	virtual bool DoesSupportWorldType(const EWorldType::Type WorldType) const override;
};
