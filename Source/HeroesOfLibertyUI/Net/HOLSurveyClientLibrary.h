// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Kismet/BlueprintFunctionLibrary.h"
#include "HOLSurveyClientLibrary.generated.h"

/**
 * PT5 (D1118): a solo match's survey to the lobby manager of servers.json (UHOLManagerClient::PostSurvey, with the kit's key),
 * so that the testers' solo answers reach the host. In the interface module (UHOLManagerClient is never on a dedicated server).
 * Script name: HOLSurveyClient::.
 */
UCLASS()
class HEROESOFLIBERTYUI_API UHOLSurveyClientLibrary : public UBlueprintFunctionLibrary
{
	GENERATED_BODY()

public:
	/** POST /surveys with Body to the first manager of servers.json (http://127.0.0.1:7700 without one); false when there is no client (dedicated server). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Survey")
	static bool PostSurveyToManager(const UObject* WorldContext, const FString& Body);
};
