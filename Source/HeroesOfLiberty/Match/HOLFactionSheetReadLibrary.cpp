// Copyright Epic Games, Inc. All Rights Reserved.

#include "Match/HOLFactionSheetReadLibrary.h"

#include "Buildings/HOLBuildingTypes.h"
#include "Engine/DataTable.h"
#include "Match/HOLFactionRules.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLUnitTypes.h"
#include "Technologies/HOLTechnologyTypes.h"

namespace UE::HeroesOfLiberty::FactionSheet
{
	/** The rows of a table whose `Faction` column names the key, in the table's order. */
	template <typename RowType>
	TArray<FName> OwnRows(const UDataTable* Table, const FName FactionKey)
	{
		TArray<FName> Own;
		if (!Table || FactionKey.IsNone())
		{
			return Own;
		}
		for (const TPair<FName, uint8*>& Pair : Table->GetRowMap())
		{
			const RowType* Row = reinterpret_cast<const RowType*>(Pair.Value);
			if (Row && UHOLFactionSheetReadLibrary::NamesFaction(Row->Faction, FactionKey))
			{
				Own.Add(Pair.Key);
			}
		}
		return Own;
	}
}

bool UHOLFactionSheetReadLibrary::NamesFaction(const FName ColumnValue, const FName FactionKey)
{
	if (ColumnValue.IsNone() || FactionKey.IsNone() || ColumnValue == HOLFactionRules::Common)
	{
		return false;
	}
	TArray<FString> Keys;
	ColumnValue.ToString().ParseIntoArray(Keys, TEXT(";"), /*bCullEmpty*/ true);
	return Keys.ContainsByPredicate([FactionKey](const FString& Each) { return FName(*Each.TrimStartAndEnd()) == FactionKey; });
}

TArray<FName> UHOLFactionSheetReadLibrary::GetOwnUnitTypes(const FName FactionKey)
{
	return UE::HeroesOfLiberty::FactionSheet::OwnRows<FHOLUnitTypeRow>(GetDefault<UHOLSimulationSettings>()->UnitTypesTable.LoadSynchronous(), FactionKey);
}

TArray<FName> UHOLFactionSheetReadLibrary::GetOwnBuildingTypes(const FName FactionKey)
{
	return UE::HeroesOfLiberty::FactionSheet::OwnRows<FHOLBuildingTypeRow>(GetDefault<UHOLBuildingSettings>()->BuildingTypesTable.LoadSynchronous(), FactionKey);
}

TArray<FName> UHOLFactionSheetReadLibrary::GetOwnTechnologies(const FName FactionKey)
{
	return UE::HeroesOfLiberty::FactionSheet::OwnRows<FHOLTechnologyRow>(UHOLTechnologySettings::GetTable(), FactionKey);
}

bool UHOLFactionSheetReadLibrary::FindTechnologySheet(const FName Technology, FHOLTechnologySheet& OutSheet)
{
	const FHOLTechnologyRow* Row = Technology.IsNone() ? nullptr : UHOLTechnologySettings::FindTechnology(Technology);
	if (!Row)
	{
		return false;
	}
	OutSheet = FHOLTechnologySheet();
	OutSheet.Cost = Row->Cost;
	OutSheet.MinTier = Row->MinTier;
	OutSheet.Building = Row->Building;
	OutSheet.ResearchTime = Row->ResearchTime;
	OutSheet.bImplemented = Row->Implemented;
	return true;
}
