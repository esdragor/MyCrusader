// Copyright Epic Games, Inc. All Rights Reserved.

#include "Simulation/HOLHeroLibrary.h"

#include "Buildings/HOLBuilding.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "GameFramework/PlayerController.h"
#include "HAL/IConsoleManager.h"
#include "HAL/PlatformTime.h"
#include "Kismet/GameplayStatics.h"
#include "MassCommonFragments.h"
#include "MassEntitySubsystem.h"
#include "Match/HOLForumMessages.h"
#include "Misc/FileHelper.h"
#include "Misc/Paths.h"
#include "Sound/SoundBase.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchConfig.h"
#include "Match/HOLPlayerState.h"
#include "Match/HOLStartRules.h"
#include "Match/HOLFactionRules.h"
#include "Net/HOLUnitReceptionSubsystem.h"
#include "Simulation/HOLHeroAbilityRules.h"
#include "Simulation/HOLHeroSubsystem.h"
#include "Simulation/HOLHeroXPRules.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitView.h"

namespace
{
	/**
	 * J8a.4 loop 5: the hero's return times (the delay and the price's drop) at this percent of the rules', for the
	 * network test (quick_check's net hero phase). 100, the default: the real rules. The price keeps its formula.
	 */
	TAutoConsoleVariable<int32> CVarHeroReturnTimePercent(
		TEXT("hol.Hero.ReturnTimePercent"),
		100,
		TEXT("Tests (J8a.4): the hero's return delay and price drop at this percent of the rules' (100: the rules; 1 at least). "
			 "Set it on the server and the clients alike."),
		ECVF_Cheat);

	UWorld* GetWorldOf(const UObject* WorldContextObject)
	{
		return GEngine ? GEngine->GetWorldFromContextObject(WorldContextObject, EGetWorldErrorMode::LogAndReturnNull) : nullptr;
	}

	/** The hero subsystem where the true sheets live (server, solo); null on a client. */
	UHOLHeroSubsystem* GetAuthorityHeroes(const UWorld* World)
	{
		return World && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLHeroSubsystem>() : nullptr;
	}

	/** The slot's public sheet: the true one on the server, the game state's copy on a client; the default otherwise. */
	FHOLHeroSheet GetPublicSheet(const UWorld* World, const int32 Slot)
	{
		if (const UHOLHeroSubsystem* Heroes = GetAuthorityHeroes(World))
		{
			return Heroes->GetSheets(Slot).Public;
		}
		const AHOLGameState* GameState = World ? World->GetGameState<AHOLGameState>() : nullptr;
		return GameState ? GameState->GetHeroSheet(Slot) : FHOLHeroSheet();
	}
}

EHOLHeroState UHOLHeroLibrary::GetHeroState(const UObject* WorldContextObject, const int32 Slot)
{
	return GetPublicSheet(GetWorldOf(WorldContextObject), Slot).State;
}

int32 UHOLHeroLibrary::GetHeroLevel(const UObject* WorldContextObject, const int32 Slot)
{
	return GetPublicSheet(GetWorldOf(WorldContextObject), Slot).Level;
}

int32 UHOLHeroLibrary::GetHeroHealth(const UObject* WorldContextObject, const int32 Slot)
{
	return GetPublicSheet(GetWorldOf(WorldContextObject), Slot).Health;
}

int32 UHOLHeroLibrary::GetHeroMaxHealth(const UObject* WorldContextObject, const int32 Slot)
{
	const UWorld* World = GetWorldOf(WorldContextObject);
	const UHOLUnitSubsystem* Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	const FHOLUnitTypeRow* Row = Units ? Units->FindTypeRow(HOLFactionRules::GetRoleTypeName(World, Slot, HOLFactionRules::Roles::Hero), HOLFactionRules::GetSlotFactionKey(World, Slot)) : nullptr;
	if (!Row)
	{
		return 0;
	}
	const int32 Level = Slot >= 0 ? FMath::Max<int32>(GetPublicSheet(World, Slot).Level, 1) : 1;
	return FMath::RoundToInt(HOLHeroXP::GetLevelStat(static_cast<float>(Row->MaxHealth), Level));
}

int32 UHOLHeroLibrary::GetHeroXP(const UObject* WorldContextObject, const int32 Slot)
{
	const UWorld* World = GetWorldOf(WorldContextObject);
	if (const UHOLHeroSubsystem* Heroes = GetAuthorityHeroes(World))
	{
		return Slot >= 0 && Slot < FHOLMatchConfig::MaxSlots ? Heroes->GetSheets(Slot).Private.XP : -1;
	}
	// A client knows its own private sheet only.
	const APlayerController* Controller = World ? World->GetFirstPlayerController() : nullptr;
	const AHOLPlayerState* Local = Controller ? Controller->GetPlayerState<AHOLPlayerState>() : nullptr;
	return Local && Local->GetPlayerIndex() == Slot ? Local->GetHeroPrivate().XP : -1;
}

int32 UHOLHeroLibrary::GetHeroAbilityReadyStep(const UObject* WorldContextObject, const int32 Slot, const EHOLHeroAbility Ability)
{
	const UWorld* World = GetWorldOf(WorldContextObject);
	const FHOLHeroPrivateSheet* Private = nullptr;
	if (const UHOLHeroSubsystem* Heroes = GetAuthorityHeroes(World))
	{
		Private = Slot >= 0 && Slot < FHOLMatchConfig::MaxSlots ? &Heroes->GetSheets(Slot).Private : nullptr;
	}
	else
	{
		// A client knows its own private sheet only.
		const APlayerController* Controller = World ? World->GetFirstPlayerController() : nullptr;
		const AHOLPlayerState* Local = Controller ? Controller->GetPlayerState<AHOLPlayerState>() : nullptr;
		Private = Local && Local->GetPlayerIndex() == Slot ? &Local->GetHeroPrivate() : nullptr;
	}
	if (!Private)
	{
		return -1;
	}
	const int32 Index = static_cast<int32>(Ability);
	return Private->CooldownEndSteps.IsValidIndex(Index) ? Private->CooldownEndSteps[Index] : 0;
}

int32 UHOLHeroLibrary::GetHeroAbilityUnlockLevel(const EHOLHeroAbility Ability)
{
	return HOLHeroAbility::GetUnlockLevel(Ability);
}

int32 UHOLHeroLibrary::GetHeroAbilityCooldownSeconds(const EHOLHeroAbility Ability)
{
	return HOLHeroAbility::GetCooldownMs(Ability) / 1000;
}

namespace
{
	/** T3: the slot's private sheet as GetHeroAbilityReadyStep reads it (the server's true one, a client's own); nullptr unknown. */
	const FHOLHeroPrivateSheet* FindPrivateSheet(const UWorld* World, const int32 Slot)
	{
		if (const UHOLHeroSubsystem* Heroes = World ? World->GetSubsystem<UHOLHeroSubsystem>() : nullptr)
		{
			if (World->GetNetMode() != NM_Client)
			{
				return Slot >= 0 && Slot < FHOLMatchConfig::MaxSlots ? &Heroes->GetSheets(Slot).Private : nullptr;
			}
		}
		const APlayerController* Controller = World ? World->GetFirstPlayerController() : nullptr;
		const AHOLPlayerState* Local = Controller ? Controller->GetPlayerState<AHOLPlayerState>() : nullptr;
		return Local && Local->GetPlayerIndex() == Slot ? &Local->GetHeroPrivate() : nullptr;
	}
}

int32 UHOLHeroLibrary::GetHeroTalentCount(const UObject* WorldContextObject, const int32 Slot)
{
	const FHOLHeroPrivateSheet* Private = FindPrivateSheet(GetWorldOf(WorldContextObject), Slot);
	return Private ? Private->TalentPicks.Num() : -1;
}

int32 UHOLHeroLibrary::GetHeroTalentFamily(const UObject* WorldContextObject, const int32 Slot, const int32 Index)
{
	const FHOLHeroPrivateSheet* Private = FindPrivateSheet(GetWorldOf(WorldContextObject), Slot);
	return Private && Private->TalentPicks.IsValidIndex(Index) ? static_cast<int32>(Private->TalentPicks[Index]) : -1;
}

int32 UHOLHeroLibrary::GetHeroTalentSeals(const UObject* WorldContextObject, const int32 Slot)
{
	return GetPublicSheet(GetWorldOf(WorldContextObject), Slot).TalentSeals;
}

int32 UHOLHeroLibrary::GetHeroTalentKeys(const UObject* WorldContextObject, const int32 Slot)
{
	return GetPublicSheet(GetWorldOf(WorldContextObject), Slot).TalentKeys;
}

bool UHOLHeroLibrary::CanPickTalent(const int32 Level, const int32 NumPicks, const int32 Family)
{
	return HOLHeroTalent::CanPick(Level, NumPicks, Family);
}

bool UHOLHeroLibrary::TalentHasEffect(const int32 Row, const int32 Family)
{
	return HOLHeroTalent::HasEffect(Row, Family);
}

int32 UHOLHeroLibrary::GetHeroCries(const UObject* WorldContextObject, const int32 Slot)
{
	return GetPublicSheet(GetWorldOf(WorldContextObject), Slot).Cries;
}

int32 UHOLHeroLibrary::GetHeroDuelCode(const UObject* WorldContextObject, const int32 Slot)
{
	return GetPublicSheet(GetWorldOf(WorldContextObject), Slot).DuelCode;
}

int32 UHOLHeroLibrary::GetHeroDuelOpponent(const UObject* WorldContextObject, const int32 Slot)
{
	const FHOLHeroSheet Sheet = GetPublicSheet(GetWorldOf(WorldContextObject), Slot);
	return Sheet.DuelCode > 0 ? static_cast<int32>(Sheet.DuelOpponent) : -1;
}

int32 UHOLHeroLibrary::GetHeroDuelEndStep(const UObject* WorldContextObject, const int32 Slot)
{
	return GetPublicSheet(GetWorldOf(WorldContextObject), Slot).DuelEndStep;
}

FVector UHOLHeroLibrary::GetHeroDuelArena(const UObject* WorldContextObject, const int32 Slot)
{
	const FHOLHeroSheet Sheet = GetPublicSheet(GetWorldOf(WorldContextObject), Slot);
	return FVector(Sheet.DuelCenter.X, Sheet.DuelCenter.Y, Sheet.DuelCode == 3 ? Sheet.DuelRadius : 0);
}

int32 UHOLHeroLibrary::GetHeroBannerEndStep(const UObject* WorldContextObject, const int32 Slot)
{
	return GetPublicSheet(GetWorldOf(WorldContextObject), Slot).BannerEndStep;
}

int32 UHOLHeroLibrary::GetHeroLastBulwarkEndStep(const UObject* WorldContextObject, const int32 Slot)
{
	return GetPublicSheet(GetWorldOf(WorldContextObject), Slot).LastBulwarkEndStep;
}

FIntPoint UHOLHeroLibrary::GetHeroBannerLocation(const UObject* WorldContextObject, const int32 Slot)
{
	return GetPublicSheet(GetWorldOf(WorldContextObject), Slot).BannerLocation;
}

int32 UHOLHeroLibrary::GetLevelXP(const int32 Level)
{
	return HOLHeroXP::GetLevelXP(Level);
}

int32 UHOLHeroLibrary::GetMaxLevel()
{
	return HOLHeroXP::MaxLevel;
}

int32 UHOLHeroLibrary::GetHeroDeathStep(const UObject* WorldContextObject, const int32 Slot)
{
	const UWorld* World = GetWorldOf(WorldContextObject);
	if (const UHOLHeroSubsystem* Heroes = GetAuthorityHeroes(World))
	{
		return Heroes->GetSheets(Slot).Private.DeathStep;
	}
	// A client knows its own private sheet only.
	const APlayerController* Controller = World ? World->GetFirstPlayerController() : nullptr;
	const AHOLPlayerState* Local = Controller ? Controller->GetPlayerState<AHOLPlayerState>() : nullptr;
	return Local && Local->GetPlayerIndex() == Slot ? Local->GetHeroPrivate().DeathStep : -1;
}

int32 UHOLHeroLibrary::GetSlotGold(const UObject* WorldContextObject, const int32 Slot)
{
	const UWorld* World = GetWorldOf(WorldContextObject);
	if (!World || Slot < 0 || Slot >= FHOLMatchConfig::MaxSlots)
	{
		return -1;
	}
	if (World->GetNetMode() == NM_Client)
	{
		// A client gets its own stock only (COND_OwnerOnly): the others' reads 0 there, not their gold.
		const APlayerController* Controller = World->GetFirstPlayerController();
		const AHOLPlayerState* Local = Controller ? Controller->GetPlayerState<AHOLPlayerState>() : nullptr;
		return Local && Local->GetPlayerIndex() == Slot ? Local->GetResources().Gold : -1;
	}
	const AHOLPlayerState* PlayerState = UHOLHeroSubsystem::FindPlayerState(*World, Slot);
	return PlayerState ? PlayerState->GetResources().Gold : -1;
}

int32 UHOLHeroLibrary::GetSimulationRateHz()
{
	return GetDefault<UHOLSimulationSettings>()->SimulationRateHz;
}

int32 UHOLHeroLibrary::GetReturnTimePercent()
{
	return FMath::Max(1, CVarHeroReturnTimePercent.GetValueOnAnyThread());
}

int32 UHOLHeroLibrary::GetServerStep(const UObject* WorldContextObject)
{
	const UWorld* World = GetWorldOf(WorldContextObject);
	if (!World)
	{
		return -1;
	}
	if (World->GetNetMode() == NM_Client)
	{
		const UHOLUnitReceptionSubsystem* Reception = World->GetSubsystem<UHOLUnitReceptionSubsystem>();
		return Reception && Reception->GetClock().IsValid()
			? FMath::FloorToInt32(Reception->GetClock().GetStep(FPlatformTime::Seconds())) : -1;
	}
	const UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>();
	return Simulation ? static_cast<int32>(Simulation->GetStepIndex()) : -1;
}

bool UHOLHeroLibrary::IsMainForumStanding(const UObject* WorldContextObject, const int32 Slot)
{
	const UWorld* World = GetWorldOf(WorldContextObject);
	const AHOLBuilding* Forum = World ? AHOLGameState::FindPrimaryForum(*World, Slot) : nullptr;
	return Forum && !Forum->IsForumDown();
}

FIntPoint UHOLHeroLibrary::GetMainForumPosition(const UObject* WorldContextObject, const int32 Slot)
{
	const UWorld* World = GetWorldOf(WorldContextObject);
	const AHOLBuilding* Forum = World ? AHOLGameState::FindPrimaryForum(*World, Slot) : nullptr;
	if (!Forum)
	{
		return FIntPoint::ZeroValue;
	}
	const FVector Location = Forum->GetActorLocation();
	return FIntPoint(FMath::RoundToInt32(Location.X), FMath::RoundToInt32(Location.Y));
}

int32 UHOLHeroLibrary::GetNumSlots()
{
	return FHOLMatchConfig::MaxSlots;
}

bool UHOLHeroLibrary::IsSlotDefeated(const UObject* WorldContextObject, const int32 Slot)
{
	const UWorld* World = GetWorldOf(WorldContextObject);
	const AHOLGameState* GameState = World ? World->GetGameState<AHOLGameState>() : nullptr;
	return GameState && GameState->IsSlotDefeated(Slot);
}

TArray<FIntPoint> UHOLHeroLibrary::GetOtherForumPositions(const UObject* WorldContextObject, const int32 Slot)
{
	// D540, D384, D783: the finished secondary centres, in the order RequestHeroReturn's PlaceIndex names them.
	TArray<FIntPoint> Positions;
	const UWorld* World = GetWorldOf(WorldContextObject);
	if (!World)
	{
		return Positions;
	}
	TArray<const AHOLBuilding*> Forums;
	UHOLHeroSubsystem::FindOtherForums(*World, Slot, Forums);
	for (const AHOLBuilding* Forum : Forums)
	{
		const FVector Location = Forum->GetActorLocation();
		Positions.Add(FIntPoint(FMath::RoundToInt32(Location.X), FMath::RoundToInt32(Location.Y)));
	}
	return Positions;
}

bool UHOLHeroLibrary::SetHeroReturnReady(const UObject* WorldContextObject, const int32 Slot)
{
	UHOLHeroSubsystem* Heroes = GetAuthorityHeroes(GetWorldOf(WorldContextObject));
	return Heroes && Heroes->SetReturnReady(Slot);
}

bool UHOLHeroLibrary::TryPayGold(const UObject* WorldContextObject, const int32 Slot, const int32 Amount)
{
	const UWorld* World = GetWorldOf(WorldContextObject);
	if (!World || World->GetNetMode() == NM_Client || Amount < 0 || Slot < 0 || Slot >= FHOLMatchConfig::MaxSlots)
	{
		return false;
	}
	AHOLPlayerState* PlayerState = UHOLHeroSubsystem::FindPlayerState(*World, Slot);
	if (!PlayerState || PlayerState->GetResources().Gold < Amount)
	{
		return false;
	}
	FHOLResources Stock = PlayerState->GetResources();
	Stock.Gold -= Amount;
	PlayerState->SetResources(Stock);
	return true;
}

bool UHOLHeroLibrary::RequestHeroReturn(const UObject* WorldContextObject, const int32 Slot, const int32 PlaceIndex)
{
	UHOLHeroSubsystem* Heroes = GetAuthorityHeroes(GetWorldOf(WorldContextObject));
	return Heroes && Heroes->RequestReturn(Slot, PlaceIndex);
}

bool UHOLHeroLibrary::BuyHeroReturn(const UObject* WorldContextObject, const int32 Slot, const int32 PlaceIndex, const int32 Price)
{
	UHOLHeroSubsystem* Heroes = GetAuthorityHeroes(GetWorldOf(WorldContextObject));
	return Heroes && Heroes->BuyReturn(Slot, PlaceIndex, Price);
}

FString UHOLHeroLibrary::GetTalentCsvName(const int32 Row, const int32 Family)
{
	// Lines: header, then rows 2 to 9 of three families, Guardian, Captain, Champion (HeroesOfLiberty.Talents.Csv keeps that shape).
	TArray<FString> Lines;
	if (Family < 0 || Family > 2 || Row < 2 || Row > 9 || !FFileHelper::LoadFileToStringArray(Lines, *FPaths::Combine(FPaths::ProjectDir(), TEXT("Tools/Data/Talents.csv"))))
	{
		return FString();
	}
	Lines.RemoveAll([](const FString& Line) { return Line.TrimStartAndEnd().IsEmpty(); });
	const int32 Index = 1 + (Row - 2) * 3 + Family;
	TArray<FString> Cells;
	if (!Lines.IsValidIndex(Index))
	{
		return FString();
	}
	Lines[Index].TrimStartAndEnd().ParseIntoArray(Cells, TEXT(","), false);
	return Cells.IsValidIndex(3) ? Cells[3] : FString();
}

void UHOLHeroLibrary::PlayTalentTakenSound(const UObject* WorldContextObject)
{
	if (USoundBase* Sound = LoadObject<USoundBase>(nullptr, HOLForumMessages::HeroLevelSoundPath))
	{
		UGameplayStatics::PlaySound2D(WorldContextObject, Sound);
	}
}

bool UHOLHeroLibrary::PlantHeroBanner(const UObject* WorldContextObject, const int32 Slot, const FVector& Location)
{
	// D891: the player's own function, so the same refusals (hero dead, level, cool-down, reach; false on a client).
	UHOLHeroSubsystem* Heroes = GetAuthorityHeroes(GetWorldOf(WorldContextObject));
	return Heroes && Heroes->PlantBanner(Slot, Location);
}

bool UHOLHeroLibrary::GetHeroLocation(const UObject* WorldContextObject, const int32 Slot, FVector& OutLocation)
{
	// D891 (REVUE-1123pm gene 3): the hero's place of the SIMULATION STEP (his entity's transform), never the interpolated view (it moves with the
	// frame's alpha); the same hero the sheets follow (FindHeroUnit). A garrisoned, dead or absent hero, a client (no step here), no world: false.
	OutLocation = FVector::ZeroVector;
	const UWorld* World = GetWorldOf(WorldContextObject);
	const UHOLUnitSubsystem* Units = World && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	const UMassEntitySubsystem* Entities = World ? World->GetSubsystem<UMassEntitySubsystem>() : nullptr;
	const uint32 HeroId = Units ? Units->FindHeroUnit(Slot) : 0u;
	FHOLUnitView View;
	if (!Units || !Entities || !Units->GetUnitView(HeroId, View) || View.Health <= 0)
	{
		return false;
	}
	const FTransformFragment* Step = Entities->GetEntityManager().GetFragmentDataPtr<FTransformFragment>(Units->FindEntity(HeroId));
	if (!Step)
	{
		return false;
	}
	OutLocation = Step->GetTransform().GetLocation();
	return true;
}

int32 UHOLHeroLibrary::GetHeroUnitId(const UObject* WorldContextObject, const int32 Slot)
{
	// The hero GetHeroLocation reads (FindHeroUnit), alive on the map; a client has no unit table. One id for the script's walk order (D900).
	const UWorld* World = GetWorldOf(WorldContextObject);
	const UHOLUnitSubsystem* Units = World && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	const uint32 HeroId = Units ? Units->FindHeroUnit(Slot) : 0u;
	FHOLUnitView View;
	if (HeroId == 0u || !Units->GetUnitView(HeroId, View) || View.Health <= 0)
	{
		return -1;
	}
	return static_cast<int32>(HeroId);
}