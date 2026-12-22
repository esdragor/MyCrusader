// Copyright Epic Games, Inc. All Rights Reserved.

#include "Engine/Engine.h"
#include "Engine/World.h"
#include "HeroesOfLibertyGameModeBase.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchConfig.h"
#include "Match/HOLMatchSettings.h"
#include "Match/HOLPlayerState.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"
#include "Simulation/HOLUnitView.h"
#include "Technologies/HOLTechnologyRules.h"

#if WITH_DEV_AUTOMATION_TESTS

// CELEBORN-2015 (prio:336, D838: the Mass simulation's tests stay C++), the Legions' tier 1 technologies on the real chain of a match's server. Two seats; seat 1
// researches the technology through AHOLPlayerState::AddTechnology, as the research queue does, and the EFFECT is read from code under test: the percent the
// player state gives (the technology table's), the percent a Skeleton's hit loses (HOLTechnology::GetArmorPercentFor, read by HOLCombatProcessor once a step), the
// health of a Zombie alive and born after (UHOLUnitSubsystem views). Nothing else moves: the other seat, the types the technology does not name.
namespace HOLLegionTechEffectsTestDetail
{
	struct FSeats
	{
		UWorld* World = nullptr;
		AHOLPlayerState* Plain = nullptr;
		AHOLPlayerState* Learned = nullptr;
		UHOLUnitSubsystem* Units = nullptr;
	};

	static FSeats MakeSeats()
	{
		FSeats Seats;
		Seats.World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
		FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
		Context.SetCurrentWorld(Seats.World);
		Seats.World->InitializeActorsForPlay(FURL());
		AHOLGameState* State = Seats.World->SpawnActor<AHOLGameState>();
		Seats.Units = Seats.World->GetSubsystem<UHOLUnitSubsystem>();
		if (State && Seats.Units)
		{
			FHOLMatchConfig Config = FHOLMatchConfig::MakeDefault();
			for (int32 Index = 0; Index < Config.Slots.Num(); ++Index)
			{
				Config.Slots[Index].State = Index < 2 ? EHOLSlotState::AI : EHOLSlotState::Closed;
			}
			State->InitVictory(Config);
			AHeroesOfLibertyGameModeBase::SpawnAIPlayerStates(*Seats.World, Config, GetDefault<UHOLMatchSettings>()->StartingResources);
			for (APlayerState* Each : State->PlayerArray)
			{
				AHOLPlayerState* HOLEach = Cast<AHOLPlayerState>(Each);
				if (HOLEach && HOLEach->GetPlayerIndex() == 0)
				{
					Seats.Plain = HOLEach;
				}
				else if (HOLEach && HOLEach->GetPlayerIndex() == 1)
				{
					Seats.Learned = HOLEach;
				}
			}
		}
		return Seats;
	}

	static void DestroySeats(FSeats& Seats)
	{
		GEngine->DestroyWorldContext(Seats.World);
		Seats.World->DestroyWorld(false);
	}
}

// Carved Bones (SkeletonArmor): the seat that learned it takes the percent off the hits its Skeletons take, added to the Forge armour they already have; the
// Zombie and the Damned Warrior (not Skeletons), the other seat and a seat without the technology take nothing off.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLLegionCarvedBonesTest, "HeroesOfLiberty.Technologies.LegionCarvedBones", EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLLegionCarvedBonesTest::RunTest(const FString& Parameters)
{
	HOLLegionTechEffectsTestDetail::FSeats Seats = HOLLegionTechEffectsTestDetail::MakeSeats();
	if (TestTrue(TEXT("test world ready"), Seats.Plain && Seats.Learned && Seats.Units))
	{
		TestEqual(TEXT("before the technology, seat 1 has no Skeleton armour"), Seats.Learned->GetTechnologyBonusPercent(HOLTechnology::SkeletonArmorStat), 0);
		Seats.Learned->AddTechnology(FName(TEXT("CarvedBones")), FVector2D::ZeroVector);
		const int32 Percent = Seats.Learned->GetTechnologyBonusPercent(HOLTechnology::SkeletonArmorStat);
		TestTrue(TEXT("the table gives the Carved Bones a percent"), Percent > 0);
		TestEqual(TEXT("the other seat has none"), Seats.Plain->GetTechnologyBonusPercent(HOLTechnology::SkeletonArmorStat), 0);

		const int32 LightInfantry = HOLArmorCategoryBit(EHOLArmorCategory::LightInfantry);
		const int32 Shooter = HOLArmorCategoryBit(EHOLArmorCategory::Ranged);
		const int32 Cavalry = HOLArmorCategoryBit(EHOLArmorCategory::Cavalry);
		const int32 Heavy = HOLArmorCategoryBit(EHOLArmorCategory::HeavyInfantry) | HOLArmorCategoryBit(EHOLArmorCategory::Heavy);
		const int32 Worker = HOLArmorCategoryBit(EHOLArmorCategory::Peasant);
		const int32 Forge = 10;
		for (const TCHAR* Skeleton : { TEXT("Spearman"), TEXT("Archer"), TEXT("Crossbowman"), TEXT("LightCavalry") })
		{
			TestTrue(FString::Printf(TEXT("%s is a Skeleton"), Skeleton), HOLTechnology::IsSkeletonType(FName(Skeleton)));
		}
		// The effect: the Skeleton's hits lose the Carved Bones' percent, with or without a Forge armour under it (added).
		TestEqual(TEXT("Spearman without Forge armour: the Carved Bones' percent"), HOLTechnology::GetArmorPercentFor(FName(TEXT("Spearman")), LightInfantry, 0, 0, Percent), Percent);
		TestEqual(TEXT("Spearman with Maille: Maille plus the Carved Bones"), HOLTechnology::GetArmorPercentFor(FName(TEXT("Spearman")), LightInfantry, Forge, 0, Percent), Forge + Percent);
		TestEqual(TEXT("Archer: the Carved Bones' percent"), HOLTechnology::GetArmorPercentFor(FName(TEXT("Archer")), Shooter, 0, 0, Percent), Percent);
		TestEqual(TEXT("LightCavalry with Barde: Barde plus the Carved Bones"), HOLTechnology::GetArmorPercentFor(FName(TEXT("LightCavalry")), Cavalry, 0, Forge, Percent), Forge + Percent);
		// Nothing else moves.
		TestEqual(TEXT("Zombie is not a Skeleton"), HOLTechnology::GetArmorPercentFor(FName(TEXT("Zombie")), Worker, 0, 0, Percent), 0);
		TestEqual(TEXT("DamnedWarrior is not a Skeleton"), HOLTechnology::GetArmorPercentFor(FName(TEXT("DamnedWarrior")), Heavy, 0, 0, Percent), 0);
		TestEqual(TEXT("a Spearman of a seat without the technology keeps its Forge armour only"), HOLTechnology::GetArmorPercentFor(FName(TEXT("Spearman")), LightInfantry, Forge, 0, Seats.Plain->GetTechnologyBonusPercent(HOLTechnology::SkeletonArmorStat)), Forge);
	}
	HOLLegionTechEffectsTestDetail::DestroySeats(Seats);
	return true;
}

// Putrid Flesh (ZombieHealth): the Zombies of the seat that learned it (alive: at full health of the new maximum; born after: born with it) have the percent more
// health; the other seat's Zombie, and the seat's own Spearman, do not.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLLegionPutridFleshTest, "HeroesOfLiberty.Technologies.LegionPutridFlesh", EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLLegionPutridFleshTest::RunTest(const FString& Parameters)
{
	HOLLegionTechEffectsTestDetail::FSeats Seats = HOLLegionTechEffectsTestDetail::MakeSeats();
	if (TestTrue(TEXT("test world ready"), Seats.Plain && Seats.Learned && Seats.Units))
	{
		UHOLUnitSubsystem* Units = Seats.Units;
		const auto Born = [&](const FName TypeName, const int32 Slot, const double X) -> uint32
		{
			FHOLUnitSpawnRequest Request;
			Request.TypeName = TypeName;
			Request.Count = 1;
			Request.OwnerPlayer = Slot;
			Request.Center = FVector(X, Slot * 3000.0, 0.0);
			TArray<uint32> Before;
			Units->GetAllUnitIds(Before);
			Units->RequestUnits(Request);
			Units->ServeBirthRequests();
			TArray<uint32> After;
			Units->GetAllUnitIds(After);
			After.RemoveAll([&Before](const uint32 Id) { return Before.Contains(Id); });
			return After.Num() == 1 ? After[0] : 0;
		};
		const auto ViewOf = [&](const uint32 UnitId)
		{
			FHOLUnitView View;
			if (UnitId == 0 || !Units->GetUnitView(UnitId, View))
			{
				View.MaxHealth = -1;
				View.Health = -1;
			}
			return View;
		};
		const FName Zombie(TEXT("Zombie"));
		const uint32 PlainZombie = Born(Zombie, 0, 0.0);
		const uint32 LearnedZombie = Born(Zombie, 1, 0.0);
		const uint32 LearnedSpearman = Born(FName(TEXT("Spearman")), 1, 600.0);
		if (TestTrue(TEXT("units are there"), PlainZombie && LearnedZombie && LearnedSpearman))
		{
			const int32 ZombieBase = ViewOf(LearnedZombie).MaxHealth;
			const int32 SpearmanBase = ViewOf(LearnedSpearman).MaxHealth;
			TestTrue(TEXT("the base figures are real"), ZombieBase > 0 && SpearmanBase > 0);
			Seats.Learned->AddTechnology(FName(TEXT("PutridFlesh")), FVector2D::ZeroVector);
			const int32 Percent = Seats.Learned->GetTechnologyBonusPercent(HOLTechnology::ZombieHealthStat);
			TestTrue(TEXT("the table gives the Putrid Flesh a percent"), Percent > 0);
			const FHOLUnitView Raised = ViewOf(LearnedZombie);
			TestEqual(TEXT("the Zombie alive has the percent more health"), Raised.MaxHealth, FMath::RoundToInt(static_cast<float>(ZombieBase) * (1.f + 0.01f * Percent)));
			TestEqual(TEXT("and is at full health of it"), Raised.Health, Raised.MaxHealth);
			const FHOLUnitView Late = ViewOf(Born(Zombie, 1, 300.0));
			TestEqual(TEXT("a Zombie born after has the percent more"), Late.MaxHealth, Raised.MaxHealth);
			TestEqual(TEXT("and is born at full health of it"), Late.Health, Late.MaxHealth);
			TestEqual(TEXT("the other seat's Zombie is unchanged"), ViewOf(PlainZombie).MaxHealth, ZombieBase);
			TestEqual(TEXT("a Spearman of the seat is not a Zombie"), ViewOf(LearnedSpearman).MaxHealth, SpearmanBase);
		}
	}
	HOLLegionTechEffectsTestDetail::DestroySeats(Seats);
	return true;
}

#endif
