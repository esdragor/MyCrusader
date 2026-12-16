// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Kismet/BlueprintFunctionLibrary.h"
#include "Match/HOLResources.h"
#include "HOLFactionSheetReadLibrary.generated.h"

/** What the Factions page shows of one technology (a row of Tools/Data/Technologies.csv); FHOLTechnologyRow is no script type. */
USTRUCT(BlueprintType)
struct HEROESOFLIBERTY_API FHOLTechnologySheet
{
	GENERATED_BODY()

	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|FactionSheet")
	FHOLResources Cost;

	/** The civilisation tier the hero must have opened. */
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|FactionSheet")
	int32 MinTier = 0;

	/** The building it is researched in. */
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|FactionSheet")
	FName Building;

	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|FactionSheet")
	float ResearchTime = 0.f;

	/** False while no code applies its effect: the grid shows it greyed « Bientôt » (D601). */
	UPROPERTY(BlueprintReadWrite, Category = "HeroesOfLiberty|FactionSheet")
	bool bImplemented = false;
};

/**
 * D1062 (the Factions page): the types a faction has of its OWN, read from the `Faction` column of the unit type, building type and
 * technology tables (UnitTypes.csv, BuildingTypes.csv, Technologies.csv), for Angelscript (namespace HOLFactionSheetRead there). A type is
 * the faction's own when its column names the faction's key (`Dawn`, `Legions`; several keys joined by ';'): `Common` rows, shared by every
 * faction, are left out. Table order kept. The page's rules are Script/UI/HOLFactionInfoRules.as.
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLFactionSheetReadLibrary : public UBlueprintFunctionLibrary
{
	GENERATED_BODY()

public:
	/** Whether a `Faction` column value names the key itself (`Common` and an empty value never do). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|FactionSheet")
	static bool NamesFaction(FName ColumnValue, FName FactionKey);

	/** The unit types of the faction's own (UHOLSimulationSettings::UnitTypesTable); empty without the table. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|FactionSheet")
	static TArray<FName> GetOwnUnitTypes(FName FactionKey);

	/** The building types of the faction's own (UHOLBuildingSettings::BuildingTypesTable). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|FactionSheet")
	static TArray<FName> GetOwnBuildingTypes(FName FactionKey);

	/** The technologies of the faction's own (UHOLTechnologySettings::TechnologiesTable). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|FactionSheet")
	static TArray<FName> GetOwnTechnologies(FName FactionKey);

	/** A technology's row as the page shows it; false (OutSheet left as it was) when the table or the row is missing. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|FactionSheet")
	static bool FindTechnologySheet(FName Technology, FHOLTechnologySheet& OutSheet);
};
