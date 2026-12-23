// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Map/HOLVisionSubsystem.h"
#include "UObject/Object.h"
#include "HOLStealthNetTestFilter.generated.h"

/**
 * ARWEN-1304: a stealth filter for the C++ test of the network binding (HeroesOfLiberty.Vision.Match.StealthNetwork). It stands in for the script
 * filter (UHOLStealthRuleFilter) so the test can check what the C++ binding (UHOLVisionSubsystem::GetCampsSeeingUnit -> UHOLStealthFilter::MaskCamps)
 * asks and applies: it answers bVisible and records the last question. It carries no rule (the rule stays in script, D836).
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLStealthNetTestFilter : public UHOLStealthFilter
{
	GENERATED_BODY()

public:
	/** The answer to every question. */
	bool bVisible = false;

	/** How many times the network binding asked, and the last question. */
	mutable int32 NumAsked = 0;
	mutable int32 LastViewerCamp = INDEX_NONE;
	mutable int32 LastUnitCamp = INDEX_NONE;
	mutable FVector2D LastPosition = FVector2D::ZeroVector;

	mutable bool bLastTrapRevealed = false;

	/** CELEBORN-0200: true = the answer is also yes for a unit a trap reveals (as the script rule HOLStealth::IsVisibleToCamp does). */
	bool bRevealedShows = false;

	virtual bool BP_IsVisibleToCamp_Implementation(int32 ViewerCamp, int32 UnitCamp, FVector2D UnitPosition, bool bTrapRevealed) const override
	{
		++NumAsked;
		bLastTrapRevealed = bTrapRevealed;
		LastViewerCamp = ViewerCamp;
		LastUnitCamp = UnitCamp;
		LastPosition = UnitPosition;
		return bVisible || (bRevealedShows && bTrapRevealed);
	}
};
