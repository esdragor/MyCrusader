// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Kismet/BlueprintFunctionLibrary.h"
#include "HOLSurveyFilesLibrary.generated.h"

/**
 * PT5 (D725, D1118): what the end-of-match survey written in script (Script/Match/HOLSurveyRules.as, Script/Net/HOLSurveyServer.as)
 * cannot reach by itself: the atomic rewrite of its file Saved/Surveys/<MatchId>.json (write beside, then rename over), the
 * manager's call of a managed server (UHOLManagerLink, POST {ManagerUrl}/surveys), the match id the manager gave, and the
 * replicated Catastrophe option (the "not applicable" preselection of the volcano's question). Script name: HOLSurveyFiles::.
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLSurveyFilesLibrary : public UBlueprintFunctionLibrary
{
	GENERATED_BODY()

public:
	/** Saved/Surveys/ as a full path, with its last slash. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Survey")
	static FString GetSurveysDir();

	/**
	 * Writes Text (UTF-8 without BOM) to Path.tmp, then moves it over Path (replacing it): a reader never sees half a file.
	 * Creates the folder. False (and no Path.tmp left) when either step fails.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Survey")
	static bool WriteTextAtomic(const FString& Path, const FString& Text);

	/** The id of a match the survey file is named after when no manager gave one: Prefix-yyyyMMdd-HHmmss-xxxx (4 random hex digits). */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Survey")
	static FString MakeLocalMatchId(const FString& Prefix);

	/** -MatchId= of a server launched by the manager (UHOLManagerLink active); empty otherwise. WorldContext: any object of the world. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Survey")
	static FString GetManagedMatchId(const UObject* WorldContext);

	/** POST {ManagerUrl}/surveys with Body from a server launched by the manager (answer logged, never waited for); false when not managed. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|Survey")
	static bool SendSurveyToManager(const UObject* WorldContext, const FString& Body);

	/** D1119: the name saved in the game's settings (UHOLGameUserSettings, the Multiplayer screen's name); empty until the player gives one. A solo answer carries it. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Survey")
	static FString GetSettingsPlayerName();

	/** The match's Catastrophe option (AHOLGameState's replicated launch configuration); false without a game state. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Survey")
	static bool GetLaunchCatastrophe(const UObject* WorldContext);
};
