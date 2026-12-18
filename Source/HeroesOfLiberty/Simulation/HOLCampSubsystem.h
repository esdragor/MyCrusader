// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Simulation/HOLCampBoard.h"
#include "Simulation/HOLCampRules.h"
#include "Match/HOLCampView.h"
#include "Subsystems/WorldSubsystem.h"
#include "HOLCampSubsystem.generated.h"

namespace HOLCamps
{
	/** The unit is a member of a neutral camp that stands at its post or walks back to it: it takes on nobody by itself (the combat processor reads it). */
	HEROESOFLIBERTY_API bool IsPassive(uint32 UnitId);

	/** A hit on a neutral unit, noted by the combat processor (melee and arrows) for the camp it belongs to; Damage in health points. */
	HEROESOFLIBERTY_API void NoteHit(uint32 VictimId, int32 AttackerOwner, float Damage);

	/**
	 * The unit types of a camp type, one unit each (N2): `Brigands` = Spearman, ManAtArms, Archer, Crossbowman, as Tools/Data/Camps.csv says (the C++ side has no
	 * table of it yet, so this list is its twin until Camps.csv becomes a data table; Tools/Tests/camp_table_test.py checks the CSV against UnitTypes.csv).
	 * Empty for a type it does not know.
	 */
	HEROESOFLIBERTY_API TArray<FName> MembersOfType(FName CampType);
}

// The script door GetCampState casts EState to the bridge's enumeration: the two stay in the same order.
static_assert(static_cast<uint8>(HOLCampRules::EState::Guarding) == static_cast<uint8>(EHOLCampBoardState::Guarding)
	&& static_cast<uint8>(HOLCampRules::EState::Fighting) == static_cast<uint8>(EHOLCampBoardState::Fighting)
	&& static_cast<uint8>(HOLCampRules::EState::Returning) == static_cast<uint8>(EHOLCampBoardState::Returning)
	&& static_cast<uint8>(HOLCampRules::EState::Cleared) == static_cast<uint8>(EHOLCampBoardState::Cleared),
	"HOLCampRules::EState and EHOLCampBoardState must stay in the same order");
/**
 * The neutral camps of a match (NeutralsInProgress.md N3 to N5, GDD 8.4, D32), on the server (and in solo). A camp is a post and a
 * group of units of the Neutral owner (FHOLMatchConfig::NeutralOwner, hostile to every slot, D401). Its thoughts come from
 * HOLCampRules' types and Script/Neutrals/HOLCampRules.as (the rule, through UHOLCampBoard): at the tail of every fourth step the camp reads its living members
 * and the adversary units near its post, takes the step, and acts on it: guarding or returning members are passive (the combat
 * processor leaves them alone), fighting ones are not and are sent at the intruder (attack-move, a server order), a cleared camp
 * is cleared for good and its XP is shared out among the heroes by the credit rule (Exploration source). The cvars hol.Camp.Aggro
 * (0 on sight, 1 when attacked: NQ1) and hol.Camp.Credit (0 last blow, 1 most damage, 2 shared: NQ2) pick the two open design
 * choices. Camps come from hol.Camp.Add for now (the maps place none yet: N2).
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLCampSubsystem : public UWorldSubsystem
{
	GENERATED_BODY()

public:
	virtual bool DoesSupportWorldType(EWorldType::Type WorldType) const override;
	virtual void OnWorldBeginPlay(UWorld& InWorld) override;
	virtual void Deinitialize() override;

	/** A camp of Count units of TypeName around Post (cm); its id. The units are born at the next step and adopted then. */
	int32 AddCamp(const FVector& Post, FName TypeName, int32 Count);

	/** A camp of one unit of each of TypeNames around Post (a camp type of Camps.csv, HOLCamps::MembersOfType); its id, INDEX_NONE without a unit subsystem or a type. */
	int32 AddMixedCamp(const FVector& Post, const TArray<FName>& TypeNames);

	/**
	 * N2 (prio:257): the camps the map lays (AHOLCampLayout, data of the map) are added, one AddMixedCamp each (the members of its type). Done as the match begins,
	 * server or solo only; no layout in the world = nothing added; a layout read twice adds its camps once (the camps of an earlier read are not added again).
	 * Returns how many camps it added.
	 */
	int32 LoadLayout();

	/** The camp's state (guarding, fighting, returning, cleared) for the script door below; an unknown id reads as cleared. */
	HOLCampRules::EState GetCampStateRaw(int32 CampId) const { return Camps.IsValidIndex(CampId) ? Camps[CampId].State : HOLCampRules::EState::Cleared; }

	// N7: the doors of the script (the camp indicator reads them through UHOLCampSubsystem::Get()). The camps live where the
	// simulation runs (solo, server): on a client there are none, so a client reads 0 camps (NeutralsInProgress.md N7, question
	// Retours\Q-neutrals-camp-indicator.md: whether the state is replicated).

	/** The camp's state as the script reads it (N7 indicator): guarding, fighting, returning or cleared; an unknown id reads as cleared. Same order as HOLCampRules::EState. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Neutrals")
	EHOLCampBoardState GetCampState(int32 CampId) const { return static_cast<EHOLCampBoardState>(GetCampStateRaw(CampId)); }
	/** How many camps the match has (0 on a client). Camp ids are 0 to this minus one. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Neutrals")
	int32 GetNumCamps() const { return Camps.Num(); }

	/** Cleared for good (its members all fallen: never reverses); false while it lives (guarding, fighting or returning). An unknown id reads as cleared. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Neutrals")
	bool IsCampCleared(int32 CampId) const { return GetCampStateRaw(CampId) == HOLCampRules::EState::Cleared; }

	/** The members alive at the camp's last thought (every fourth step); 0 for an unknown id. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Neutrals")
	int32 GetCampLivingMembers(int32 CampId) const { return Camps.IsValidIndex(CampId) ? Camps[CampId].Members : 0; }

	/** The camp's post (cm); the origin for an unknown id. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|Neutrals")
	FVector GetCampPost(int32 CampId) const { return Camps.IsValidIndex(CampId) ? Camps[CampId].Post : FVector::ZeroVector; }

	/** One line per camp (hol.Camp.Report). */
	FString MakeReport() const;

	/** The rules' settings from the cvars. */
	static HOLCampRules::FSettings MakeSettings();

private:
	struct FCamp
	{
		FVector Post = FVector::ZeroVector;
		TArray<uint32> MemberIds;
		HOLCampRules::EState State = HOLCampRules::EState::Guarding;
		TArray<HOLCampRules::FHit> Hits;
		bool bAdopted = false;
		bool bAttacked = false;
		int32 Members = 0;
		int32 Size = 0;
	};

	void OnStepEnded(int64 StepIndex);

	/** N7 (Q1 C): writes to each player's state the camps his camp has had in sight (live in sight, as last seen out of it). */
	void WriteViews();

	/** N7: what one slot knows of one camp. */
	struct FKnownCamp
	{
		bool bKnown = false;
		FHOLCampView View;
	};

	TArray<FCamp> Camps;
	/** N2: the map's layout was read (LoadLayout reads it once). */
	bool bLayoutLoaded = false;
	/** N7: per slot, per camp. */
	TArray<TArray<FKnownCamp>> Known;
	FDelegateHandle StepEndedHandle;
};
