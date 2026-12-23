// Copyright Epic Games, Inc. All Rights Reserved.

#include "Match/HOLSurveyFilesLibrary.h"

#include "Engine/GameInstance.h"
#include "Engine/World.h"
#include "HAL/FileManager.h"
#include "HeroesOfLibertyLog.h"
#include "Match/HOLGameState.h"
#include "Math/UnrealMathUtility.h"
#include "Misc/DateTime.h"
#include "Misc/FileHelper.h"
#include "Misc/Paths.h"
#include "Net/HOLManagerLink.h"
#include "Settings/HOLGameUserSettings.h"

namespace
{
	UHOLManagerLink* FindManagerLink(const UObject* WorldContext)
	{
		const UWorld* World = WorldContext ? WorldContext->GetWorld() : nullptr;
		UGameInstance* GameInstance = World ? World->GetGameInstance() : nullptr;
		return GameInstance ? GameInstance->GetSubsystem<UHOLManagerLink>() : nullptr;
	}
}

FString UHOLSurveyFilesLibrary::GetSurveysDir()
{
	FString Dir = FPaths::ConvertRelativePathToFull(FPaths::ProjectSavedDir() / TEXT("Surveys"));
	if (!Dir.EndsWith(TEXT("/")))
	{
		Dir += TEXT("/");
	}
	return Dir;
}

bool UHOLSurveyFilesLibrary::WriteTextAtomic(const FString& Path, const FString& Text)
{
	if (Path.IsEmpty())
	{
		return false;
	}
	IFileManager& Files = IFileManager::Get();
	Files.MakeDirectory(*FPaths::GetPath(Path), true);
	const FString Temporary = Path + TEXT(".tmp");
	if (!FFileHelper::SaveStringToFile(Text, *Temporary, FFileHelper::EEncodingOptions::ForceUTF8WithoutBOM))
	{
		UE_LOG(LogHOLMatch, Warning, TEXT("Survey: could not write %s"), *Temporary);
		Files.Delete(*Temporary, false, true, true);
		return false;
	}
	if (!Files.Move(*Path, *Temporary, true, true))
	{
		UE_LOG(LogHOLMatch, Warning, TEXT("Survey: could not move %s over %s"), *Temporary, *Path);
		Files.Delete(*Temporary, false, true, true);
		return false;
	}
	return true;
}

FString UHOLSurveyFilesLibrary::MakeLocalMatchId(const FString& Prefix)
{
	return FString::Printf(TEXT("%s-%s-%04x"), *Prefix, *FDateTime::Now().ToString(TEXT("%Y%m%d-%H%M%S")), FMath::RandRange(0, 0xFFFF));
}

FString UHOLSurveyFilesLibrary::GetManagedMatchId(const UObject* WorldContext)
{
	const UHOLManagerLink* Link = FindManagerLink(WorldContext);
	return Link ? Link->GetManagedMatchId() : FString();
}

bool UHOLSurveyFilesLibrary::SendSurveyToManager(const UObject* WorldContext, const FString& Body)
{
	UHOLManagerLink* Link = FindManagerLink(WorldContext);
	return Link && Link->SendSurvey(Body);
}

FString UHOLSurveyFilesLibrary::GetSettingsPlayerName()
{
	const UHOLGameUserSettings* Settings = UHOLGameUserSettings::Get();
	return Settings ? Settings->GetPlayerName().TrimStartAndEnd() : FString();
}

bool UHOLSurveyFilesLibrary::GetLaunchCatastrophe(const UObject* WorldContext)
{
	const UWorld* World = WorldContext ? WorldContext->GetWorld() : nullptr;
	const AHOLGameState* State = World ? World->GetGameState<AHOLGameState>() : nullptr;
	return State && State->GetLaunchConfig().bCatastrophe;
}
