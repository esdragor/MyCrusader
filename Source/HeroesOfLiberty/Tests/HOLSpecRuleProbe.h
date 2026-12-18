// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Simulation/HOLSpecEffectsLibrary.h"
#include "UObject/Object.h"
#include "HOLSpecRuleProbe.generated.h"

/**
 * FARAMIR-2250: a test stand-in for the script's UHOLSpecRuleInstaller. Its UFUNCTION is the rule BindDamageRuleByName binds by name; it counts its calls
 * and doubles the blow, so the test reads the effect (the victim loses twice as much) and not only that the call happened. A UCLASS in a header of its own
 * because UHT does not read a UCLASS from a .cpp (model: HOLGameStateTestLibrary.h).
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLSpecRuleProbe : public UObject
{
	GENERATED_BODY()

public:
	UFUNCTION()
	int32 Rule(const FHOLSpecDamageInputs& Inputs)
	{
		++Calls;
		return Inputs.Base * 2;
	}

	int32 Calls = 0;
};
