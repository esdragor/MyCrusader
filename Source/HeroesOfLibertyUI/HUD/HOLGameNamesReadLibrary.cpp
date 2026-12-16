// Copyright Epic Games, Inc. All Rights Reserved.

#include "HUD/HOLGameNamesReadLibrary.h"

#include "HUD/HOLGameNames.h"
#include "Technologies/HOLTechnologyTypes.h"

FText UHOLGameNamesReadLibrary::GetUnitName(const FName TypeName)
{
	return HOLGameNames::GetUnitName(TypeName, nullptr);
}

FText UHOLGameNamesReadLibrary::GetUnitNameForFaction(const FName TypeName, const FName FactionKey)
{
	return HOLGameNames::GetUnitName(TypeName, nullptr, FactionKey);
}

FText UHOLGameNamesReadLibrary::GetBuildingName(const FName TypeName)
{
	return HOLGameNames::GetBuildingName(TypeName, nullptr);
}

FText UHOLGameNamesReadLibrary::GetTechnologyName(const FName TypeName)
{
	return HOLGameNames::GetTechnologyName(TypeName, TypeName.IsNone() ? nullptr : UHOLTechnologySettings::FindTechnology(TypeName));
}

FText UHOLGameNamesReadLibrary::GetTechnologyEffect(const FName TypeName)
{
	const FHOLTechnologyRow* Row = TypeName.IsNone() ? nullptr : UHOLTechnologySettings::FindTechnology(TypeName);
	return Row ? HOLGameNames::GetTechnologyEffect(*Row) : FText::GetEmpty();
}
