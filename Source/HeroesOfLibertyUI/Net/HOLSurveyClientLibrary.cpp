// Copyright Epic Games, Inc. All Rights Reserved.

#include "Net/HOLSurveyClientLibrary.h"

#include "Engine/GameInstance.h"
#include "Engine/World.h"
#include "Net/HOLManagerClient.h"

bool UHOLSurveyClientLibrary::PostSurveyToManager(const UObject* WorldContext, const FString& Body)
{
	const UWorld* World = WorldContext ? WorldContext->GetWorld() : nullptr;
	UGameInstance* GameInstance = World ? World->GetGameInstance() : nullptr;
	UHOLManagerClient* Client = GameInstance ? GameInstance->GetSubsystem<UHOLManagerClient>() : nullptr;
	if (!Client)
	{
		return false;
	}
	Client->PostSurvey(Body);
	return true;
}
