// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Subsystems/WorldSubsystem.h"
#include "HOLTrapBoard.generated.h"

// The Shadow Circle Trapper's traps where the server thinks (SAURON-1435d, GDD 13.5, D159 "the announced ambush", D345, D836 point 3 style:
// the script is the only source). The structures below are the bridge's own minimal copies of the script's (Script/Factions/HOLTrapRules.as):
// the script subclass (HOLTrapBoardScript.as) converts them. C++ never decides a number or a rule: UHOLTrapProcessor counts, measures and keeps,
// the board answers (Step: does the alert start; Resolve: who is hit when it ends; GrantImmunity: who is immune afterwards).

/** As FHOLTrapValues of HOLTrapRules.as. 0 = off, nothing is chosen here (D345); only the alert (about 1 s in the GDD) has a default. */
USTRUCT(BlueprintType)
struct HEROESOFLIBERTY_API FHOLTrapBoardValues
{
	GENERATED_BODY()

	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 AlertMs = 1000;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 RadiusCm = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 MaxActivePerTrapper = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 ImmunityMs = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 SlowPercent = 0;
	/** How long each effect of a hit lasts (0 = that effect is off, D345) and the poison pace (SAURON-1435e, SAURON-0953a). */
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 SlowMs = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 RevealMs = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 PoisonMs = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 PoisonDamage = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 PoisonTickMs = 1000;
};

/** As FHOLTrapEffect of HOLTrapRules.as: what a hit leaves on one unit until it expires (the processor keeps the list, the rule owns it). */
USTRUCT(BlueprintType)
struct HEROESOFLIBERTY_API FHOLTrapBoardEffect
{
	GENERATED_BODY()

	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 UnitId = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 SlowPercent = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 SlowUntilMs = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 RevealUntilMs = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 PoisonUntilMs = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 NextPoisonMs = 0;
};

/** The answer of PoisonDamageNow: the damage due now and the effects after the ticks were paid. */
USTRUCT(BlueprintType)
struct HEROESOFLIBERTY_API FHOLTrapBoardPoison
{
	GENERATED_BODY()

	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 Damage = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	TArray<FHOLTrapBoardEffect> Effects;
};

/** As FHOLTrap of HOLTrapRules.as (Team = the owner player's slot). */
USTRUCT(BlueprintType)
struct HEROESOFLIBERTY_API FHOLTrapBoardTrap
{
	GENERATED_BODY()

	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 Team = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	float X = 0.f;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	float Y = 0.f;
	/** -1 while no alert is running. */
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 AlertEndsMs = -1;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	bool bSpent = false;
};

/** As FHOLTrapUnit of HOLTrapRules.as: what the processor MEASURES of a living unit. */
USTRUCT(BlueprintType)
struct HEROESOFLIBERTY_API FHOLTrapBoardUnit
{
	GENERATED_BODY()

	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 Id = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 Team = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	bool bWorker = false;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	float X = 0.f;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	float Y = 0.f;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 ImmuneUntilMs = 0;
};

/** As FHOLTrapHit of HOLTrapRules.as. */
USTRUCT(BlueprintType)
struct HEROESOFLIBERTY_API FHOLTrapBoardHit
{
	GENERATED_BODY()

	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 UnitId = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	int32 SlowPercent = 0;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	bool bRevealed = false;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	bool bPoisoned = false;
};

/** The answer of Resolve: the trap after the alert (spent when it closed) and the units it hit. */
USTRUCT(BlueprintType)
struct HEROESOFLIBERTY_API FHOLTrapBoardResolve
{
	GENERATED_BODY()

	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	FHOLTrapBoardTrap Trap;
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|Trap")
	TArray<FHOLTrapBoardHit> Hits;
};

/**
 * The trap rules for the server, as UHOLCrusadeBoard: UHOLTrapProcessor (C++, per trap and per step) asks the world's board; the script
 * subclass (Script/Factions/HOLTrapBoardScript.as) answers by HOLTrap::Step / Resolve / GrantImmunity of HOLTrapRules.as. Abstract: only a
 * script subclass is born. Without it there is no C++ rule to fall back on: the default of each event is inert (nothing starts, nobody is hit)
 * and logs an error. Server and solo only.
 */
UCLASS(Abstract)
class HEROESOFLIBERTY_API UHOLTrapBoard : public UWorldSubsystem
{
	GENERATED_BODY()

public:
	/** The world's trap board (its script subclass), or null (no script compiled, or no world). */
	static UHOLTrapBoard* Find(const UWorld* World);

	virtual bool ShouldCreateSubsystem(UObject* Outer) const override;

	/** HOLTrap::Step: the alert starts when an enemy fighting unit steps in (once). */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Trap")
	FHOLTrapBoardTrap TrapStep(const FHOLTrapBoardTrap& Trap, const TArray<FHOLTrapBoardUnit>& Units, int32 NowMs, const FHOLTrapBoardValues& Values);
	virtual FHOLTrapBoardTrap TrapStep_Implementation(const FHOLTrapBoardTrap& Trap, const TArray<FHOLTrapBoardUnit>& Units, int32 NowMs, const FHOLTrapBoardValues& Values);

	/** HOLTrap::Resolve: once the alert is over, the units still in the zone (not workers, not immune) are hit and the trap is spent. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Trap")
	FHOLTrapBoardResolve TrapResolve(const FHOLTrapBoardTrap& Trap, const TArray<FHOLTrapBoardUnit>& Units, int32 NowMs, const FHOLTrapBoardValues& Values);
	virtual FHOLTrapBoardResolve TrapResolve_Implementation(const FHOLTrapBoardTrap& Trap, const TArray<FHOLTrapBoardUnit>& Units, int32 NowMs, const FHOLTrapBoardValues& Values);

	/** HOLTrap::GrantImmunity (D37): the same units, the ones hit now immune for ImmunityMs. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Trap")
	TArray<FHOLTrapBoardUnit> TrapGrantImmunity(const TArray<FHOLTrapBoardUnit>& Units, const TArray<FHOLTrapBoardHit>& Hits, int32 NowMs, const FHOLTrapBoardValues& Values);
	virtual TArray<FHOLTrapBoardUnit> TrapGrantImmunity_Implementation(const TArray<FHOLTrapBoardUnit>& Units, const TArray<FHOLTrapBoardHit>& Hits, int32 NowMs, const FHOLTrapBoardValues& Values);

	/** HOLTrap::ApplyHits (SAURON-1435e): the effects after the hits (slow, reveal, poison, each refreshed, the longer end wins). */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Trap")
	TArray<FHOLTrapBoardEffect> TrapApplyHits(const TArray<FHOLTrapBoardEffect>& Effects, const TArray<FHOLTrapBoardHit>& Hits, int32 NowMs, const FHOLTrapBoardValues& Values);
	virtual TArray<FHOLTrapBoardEffect> TrapApplyHits_Implementation(const TArray<FHOLTrapBoardEffect>& Effects, const TArray<FHOLTrapBoardHit>& Hits, int32 NowMs, const FHOLTrapBoardValues& Values);

	/** HOLTrap::SpeedPercentOf: the share of its walk a unit takes (100 = no slow, never 0). */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Trap")
	int32 TrapSpeedPercent(const TArray<FHOLTrapBoardEffect>& Effects, int32 UnitId, int32 NowMs);
	virtual int32 TrapSpeedPercent_Implementation(const TArray<FHOLTrapBoardEffect>& Effects, int32 UnitId, int32 NowMs);

	/** HOLTrap::IsRevealed: a reveal runs on this unit. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Trap")
	bool TrapIsRevealed(const TArray<FHOLTrapBoardEffect>& Effects, int32 UnitId, int32 NowMs);
	virtual bool TrapIsRevealed_Implementation(const TArray<FHOLTrapBoardEffect>& Effects, int32 UnitId, int32 NowMs);

	/** HOLTrap::PoisonDamageNow: the poison damage due now (every tick paid once, the unit keeps 1 health) and the effects after it. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Trap")
	FHOLTrapBoardPoison TrapPoisonDamage(const TArray<FHOLTrapBoardEffect>& Effects, int32 UnitId, int32 NowMs, int32 Health, const FHOLTrapBoardValues& Values);
	virtual FHOLTrapBoardPoison TrapPoisonDamage_Implementation(const TArray<FHOLTrapBoardEffect>& Effects, int32 UnitId, int32 NowMs, int32 Health, const FHOLTrapBoardValues& Values);

	/** HOLTrap::TryPlace (D159 cap): may one more trap be laid? Traps = the unspent traps of that Trapper (Team) only; the answer is the rule's. */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Trap")
	bool TrapTryPlace(const TArray<FHOLTrapBoardTrap>& Traps, int32 Team, float X, float Y, const FHOLTrapBoardValues& Values);
	virtual bool TrapTryPlace_Implementation(const TArray<FHOLTrapBoardTrap>& Traps, int32 Team, float X, float Y, const FHOLTrapBoardValues& Values);

protected:
	virtual bool DoesSupportWorldType(const EWorldType::Type WorldType) const override;
};
