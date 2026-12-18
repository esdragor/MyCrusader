// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "HOLCampLayout.generated.h"

/** One neutral camp a map lays (N2, D32, D613): the camp's type (a row name of Tools/Data/Camps.csv, `Brigands`) and its post on the ground in centimetres. */
USTRUCT(BlueprintType)
struct FHOLPlacedCamp
{
	GENERATED_BODY()

	UPROPERTY(EditAnywhere, Category = "Camp")
	FName Type = TEXT("Brigands");

	UPROPERTY(EditAnywhere, Category = "Camp")
	FVector Location = FVector::ZeroVector;
};

/**
 * The neutral camps of a map (N2, prio:257), as data: the map script (Tools/Editor/maps/common.py, `camp_sites(recipe)` of the map) fills the list;
 * UHOLCampSubsystem::LoadLayout reads it when the match begins and calls AddCamp for each. Like the relay layout, nothing of this actor is drawn or sent
 * (a client sees the camps it has in sight through its state's views, N7).
 */
UCLASS(NotBlueprintable)
class HEROESOFLIBERTY_API AHOLCampLayout : public AActor
{
	GENERATED_BODY()

public:
	AHOLCampLayout();

	const TArray<FHOLPlacedCamp>& GetCamps() const { return Camps; }
	/** For the tests and the map scripts. */
	void SetCamps(const TArray<FHOLPlacedCamp>& InCamps) { Camps = InCamps; }

private:
	UPROPERTY(EditAnywhere, Category = "Camp")
	TArray<FHOLPlacedCamp> Camps;
};
