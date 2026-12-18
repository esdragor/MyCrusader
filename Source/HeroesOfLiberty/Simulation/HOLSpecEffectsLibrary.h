// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Kismet/BlueprintFunctionLibrary.h"
#include "UObject/ObjectMacros.h"
#include "HOLSpecEffectsLibrary.generated.h"

/**
 * NOT COMPILED (SAURON-1455). What the combat hands the lanes' damage rule for ONE blow (the rule is HOLSpecEffects in Script/Specialization/HOLSpecEffects.as,
 * the single source, D839: no C++ twin). The processor (Mass, per entity and per step) only reads the Mass state and fills this; the script decides.
 * Base is the plain blow in HUNDREDTHS of a health point (the script rules are integer percents): 5.6 is handed over as 560 and comes back /100.
 */
USTRUCT(BlueprintType)
struct HEROESOFLIBERTY_API FHOLSpecDamageInputs
{
	GENERATED_BODY()

	UPROPERTY(BlueprintReadWrite, Category = "Spec")
	int32 Base = 0;

	UPROPERTY(BlueprintReadWrite, Category = "Spec")
	int32 AttackerSlot = 0;

	UPROPERTY(BlueprintReadWrite, Category = "Spec")
	FName AttackerType;

	UPROPERTY(BlueprintReadWrite, Category = "Spec")
	FName TargetType;

	UPROPERTY(BlueprintReadWrite, Category = "Spec")
	bool bTargetIsCavalry = false;

	/** The attacker's first blow of this engagement (Combat.Hits == 0). */
	UPROPERTY(BlueprintReadWrite, Category = "Spec")
	bool bFirstBlow = false;

	/** Not in the Mass state yet: always false (TYPES_A_EXPOSER, SAURON-1455 report). */
	UPROPERTY(BlueprintReadWrite, Category = "Spec")
	bool bLeftSergeantLine = false;

	/** Not in the Mass state yet: always false. */
	UPROPERTY(BlueprintReadWrite, Category = "Spec")
	bool bEngagedByKnight = false;

	/** FARAMIR-2250 (Stone lane): the blow is an arrow / bolt / stone (HOLCombat::IsRangedAttack of the attacker's range). */
	UPROPERTY(BlueprintReadWrite, Category = "Spec")
	bool bRanged = false;

	/** FARAMIR-2250 (Stone lane): the attacker stands in the front half-plane of the target's facing (its formation's FrontYaw); false when the target has no facing. */
	UPROPERTY(BlueprintReadWrite, Category = "Spec")
	bool bFromFront = false;

	/** FARAMIR-2250 (Stone lane): the target is a wall or a gate (the unit-versus-unit blow is never one: false; the building blow fills it). */
	UPROPERTY(BlueprintReadWrite, Category = "Spec")
	bool bTargetIsWall = false;

	UPROPERTY(BlueprintReadWrite, Category = "Spec")
	int32 SinceEngagedSeconds = 0;

	/** Not in the Mass state yet: a large value (no Marshal in reach). */
	UPROPERTY(BlueprintReadWrite, Category = "Spec")
	float DistanceToMarshal = 1000000.f;
};

/** The script's damage rule: the blow's figure with the lane's effects (the processor calls it once per blow). */
DECLARE_DYNAMIC_DELEGATE_RetVal_OneParam(int32, FHOLSpecDamageRule, const FHOLSpecDamageInputs&, Inputs);

/**
 * The link between the combat (C++) and the lanes' rules (script). hol.Spec.Effects.Enabled (default 0) gates it: at 0 the combat never asks and the game
 * does not change until Q-voies-effets-valeurs-1415 is answered.
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLSpecEffectsLibrary : public UBlueprintFunctionLibrary
{
	GENERATED_BODY()

public:
	/** Script side: binds the rule the combat calls (one rule; binding again replaces it). */
	UFUNCTION(BlueprintCallable, Category = "HOL|Spec")
	static void BindDamageRule(const FHOLSpecDamageRule& Rule);

	/**
	 * Script side (FARAMIR-2250, plan ELROND-1418): binds the rule as the UFUNCTION FunctionName of Owner (int32 Rule(const FHOLSpecDamageInputs&)).
	 * The script cannot build a const& delegate itself, hence this name-based bind. An invalid Owner or an unknown name binds nothing (a warning, no crash).
	 */
	UFUNCTION(BlueprintCallable, Category = "HOL|Spec")
	static void BindDamageRuleByName(UObject* Owner, FName FunctionName);

	/** Script side: forgets the rule. */
	UFUNCTION(BlueprintCallable, Category = "HOL|Spec")
	static void UnbindDamageRule();

	/** C++ side (tests): a native rule in place of the script's. */
	static void SetNativeDamageRule(TFunction<int32(const FHOLSpecDamageInputs&)> Rule);

	/** C++ side (tests): forgets whichever rule is bound. */
	static void ClearDamageRule();

	/** hol.Spec.Effects.Enabled != 0 and a rule is bound. */
	static bool IsActive();

	/** The blow with the rule applied; Inputs.Base when inactive. */
	static int32 ApplyDamageRule(const FHOLSpecDamageInputs& Inputs);
};
