// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Subsystems/WorldSubsystem.h"
#include "HOLRampartBoard.generated.h"

/**
 * FORTIFICATIONS prio:249 (D23, D693): the rampart's height bonus where the combat asks for it. The thinnest bridge, as UHOLGarrisonBoard: the combat
 * processor (Mass, C++) asks the world's board ONCE a step for the percent a shooter on the wall walk adds to its blow; the script subclass
 * (Script/Buildings/HOLRampartBoardScript.as) answers by HOLRampart::HeightDamage (HOLRampartRules.as, the single source). Never one script call per blow.
 * Abstract: only a script subclass is born. Without it the bonus is 0 (no C++ copy of the rule). Server and solo only.
 */
UCLASS(Abstract)
class HEROESOFLIBERTY_API UHOLRampartBoard : public UWorldSubsystem
{
	GENERATED_BODY()

public:
	/** The world's rampart board (its script subclass), or null (no script compiled, or no world). */
	static UHOLRampartBoard* Find(const UWorld* World);

	/** The percent a shooter on the wall walk adds to its blow now: the board's answer, 0 without a board. Asked once a step. */
	static int32 HeightDamagePercentNow(const UWorld* World);

	/** The percent a shooter on the wall walk adds to its reach now (HOLRampart::HeightRange): the board's answer, 0 without a board. Asked once a step. */
	static int32 HeightRangePercentNow(const UWorld* World);

	virtual bool ShouldCreateSubsystem(UObject* Outer) const override;

protected:
	virtual bool DoesSupportWorldType(const EWorldType::Type WorldType) const override;

	/** Overridden by the script board: HOLRampart::HeightDamage of a ranged unit on the wall, as a percent. The default is 0 (no C++ rule). */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Rampart")
	int32 RampartHeightDamagePercent();
	virtual int32 RampartHeightDamagePercent_Implementation();

	/** Overridden by the script board: HOLRampart::HeightRange of a ranged unit on the wall, as a percent. The default is 0 (no C++ rule). */
	UFUNCTION(BlueprintNativeEvent, Category = "HeroesOfLiberty|Rampart")
	int32 RampartHeightRangePercent();
	virtual int32 RampartHeightRangePercent_Implementation();
};
