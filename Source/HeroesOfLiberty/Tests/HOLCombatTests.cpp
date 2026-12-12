// Copyright Epic Games, Inc. All Rights Reserved.

#include "Algo/Reverse.h"
#include "Art/HOLArtVisual.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Buildings/HOLConstructionRules.h"
#include "Components/InstancedStaticMeshComponent.h"
#include "Engine/DataTable.h"
#include "Engine/Engine.h"
#include "Engine/StaticMesh.h"
#include "Engine/World.h"
#include "HAL/IConsoleManager.h"
#include "Materials/MaterialInterface.h"
#include "MassEntitySubsystem.h"
#include "MassExecutor.h"
#include "MassNavigationFragments.h"
#include "MassProcessingContext.h"
#include "Math/RandomStream.h"
#include "Misc/AutomationTest.h"
#include "Presentation/HOLArrowSubsystem.h"
#include "Simulation/HOLCombatRules.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationProcessors.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"
#include "Simulation/HOLUnitView.h"

#if WITH_DEV_AUTOMATION_TESTS

namespace UE::HeroesOfLiberty::Tests::ArtDressedCombat
{
	/** D925 (AR0-d2): the type's constants as registered: its row's (visual fields neutral), dressed by /Game/Art/Units/<Type>/DA_Art_<Type>. */
	inline FHOLUnitTypeConstants Dressed(const FHOLUnitTypeRow& Row, const TCHAR* TypeName)
	{
		FHOLUnitTypeConstants Constants = Row.ToConstants(TypeName);
		const FString Name = FString::Printf(TEXT("DA_Art_%s"), TypeName);
		if (const UHOLArtVisual* Art = LoadObject<UHOLArtVisual>(nullptr, *FString::Printf(TEXT("/Game/Art/Units/%s/%s.%s"), TypeName, *Name, *Name), nullptr, LOAD_NoWarn | LOAD_Quiet))
		{
			Art->ApplyTo(Constants);
		}
		return Constants;
	}
}

// J7b.1 checks (J7-Q4): the pure rules of the melee (damage, cadence, reach, target choice), on the table's numbers.
namespace UE::HeroesOfLiberty::Tests::Combat
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;

	/** A type of the unit table as the simulation sees it (its shared fragment); false when the row is missing. */
	bool GetType(FAutomationTestBase& Test, const FName Name, FHOLUnitTypeConstants& OutConstants)
	{
		const UDataTable* UnitTypes = GetDefault<UHOLSimulationSettings>()->UnitTypesTable.LoadSynchronous();
		const FHOLUnitTypeRow* Row = UnitTypes ? UnitTypes->FindRow<FHOLUnitTypeRow>(Name, TEXT("Combat test")) : nullptr;
		if (!Test.TestNotNull(*FString::Printf(TEXT("%s in the unit type table"), *Name.ToString()), Row))
		{
			return false;
		}
		OutConstants = Row->ToConstants(Name);
		return true;
	}

	int32 StepMs()
	{
		return HOLCombat::ToMilliseconds(GetDefault<UHOLSimulationSettings>()->GetStepSeconds());
	}

	/** Steps from the start of an attack to each of the first HitCount hits. */
	TArray<int32> HitSteps(const int32 IntervalMs, const int32 HitCount, const int32 WindUpPercent = HOLCombat::DefaultWindUpPercent)
	{
		TArray<int32> Steps;
		int32 Cooldown = HOLCombat::StartAttack(0, IntervalMs, WindUpPercent);
		for (int32 Step = 1; Steps.Num() < HitCount && Step < 100000; ++Step)
		{
			if (HOLCombat::TickAttack(Cooldown, StepMs(), IntervalMs))
			{
				Steps.Add(Step);
			}
		}
		return Steps;
	}

	HOLCombat::FCandidate Enemy(const uint64 Id, const double X, const double Y = 0.)
	{
		HOLCombat::FCandidate Candidate;
		Candidate.Id = Id;
		Candidate.Position = FVector2D(X, Y);
		return Candidate;
	}

	/** A soldier at the origin: body 60 cm, reach 50 cm, aggression 12 m (pure-rule numbers, not the table's). */
	HOLCombat::FSeeker Soldier(const HOLCombat::ESeekMode Mode = HOLCombat::ESeekMode::Auto, const float Aggression = 1200.f)
	{
		HOLCombat::FSeeker Seeker;
		Seeker.AggressionRadius = Aggression;
		Seeker.Mode = Mode;
		return Seeker;
	}

	/** The Id chosen, 0 for none. */
	uint64 Chosen(const HOLCombat::FSeeker& Seeker, TConstArrayView<HOLCombat::FCandidate> Candidates)
	{
		const int32 Index = HOLCombat::ChooseTarget(Seeker, Candidates);
		return Index == INDEX_NONE ? 0 : Candidates[Index].Id;
	}

	/** EtapeDefini O.5: a place's ring about Box (1: off it by Radius + Gap, each next 2 radii farther), 0 when on none. */
	int32 PlaceRing(const FVector2D& Place, const float Radius, const FBox2D& Box, const double Gap)
	{
		const double Rings = (HOLCombat::GetEdgeDistanceToBox(Place, Radius, Box) - Gap) / (2.0 * Radius);
		const int32 Ring = FMath::RoundToInt32(Rings);
		return Ring >= 0 && FMath::Abs(Rings - Ring) * 2.0 * Radius <= 0.5 ? Ring + 1 : 0;
	}

	/** The way out from the box at Place (from the box's point nearest it): a column's places lie along it, ring after ring. */
	FVector2D PlaceOutward(const FVector2D& Place, const FBox2D& Box)
	{
		const FVector2D Nearest(FMath::Clamp(Place.X, Box.Min.X, Box.Max.X), FMath::Clamp(Place.Y, Box.Min.Y, Box.Max.Y));
		return (Place - Nearest).GetSafeNormal();
	}

	/** Rings 1 to 4's counts of a set of places, as text. */
	FString RingCounts(TConstArrayView<FVector2D> Places, const float Radius, const FBox2D& Box, const double Gap, int32 (&OutCounts)[5])
	{
		for (int32& Count : OutCounts)
		{
			Count = 0;
		}
		for (const FVector2D& Place : Places)
		{
			++OutCounts[FMath::Clamp(PlaceRing(Place, Radius, Box, Gap), 0, 4)];
		}
		return FString::Printf(TEXT("rings %d/%d/%d/%d, %d off the rings"), OutCounts[1], OutCounts[2], OutCounts[3], OutCounts[4], OutCounts[0]);
	}

	/**
	 * O.5 (the user's rule of 2026-10-28): a block facing the side the units came from. Every place on rings 1 to 3; each of
	 * ring k > 1 straight behind one of ring k - 1 (2 radii in along its way out: a column, no hole in depth); the front
	 * (ring 1) one arc, its neighbours (by angle round the box, the widest turn left out: the void) 0.75 to 1.5 x 2 radii
	 * apart in a straight line (building_crowd's criterion (5)); no two places nearer than 2 radii.
	 */
	bool CheckBlock(FAutomationTestBase& Test, const FString& Name, TConstArrayView<FVector2D> Places, const float Radius, const FBox2D& Box, const double Gap)
	{
		int32 Counts[5];
		const FString Rings = RingCounts(Places, Radius, Box, Gap, Counts);
		int32 NotBehind = 0;
		TArray<FVector2D> Front;
		double Least = TNumericLimits<double>::Max();
		for (int32 Index = 0; Index < Places.Num(); ++Index)
		{
			const FVector2D& Place = Places[Index];
			for (int32 Other = Index + 1; Other < Places.Num(); ++Other)
			{
				Least = FMath::Min(Least, FVector2D::Distance(Place, Places[Other]));
			}
			const int32 Ring = PlaceRing(Place, Radius, Box, Gap);
			if (Ring == 1)
			{
				Front.Add(Place);
				continue;
			}
			const FVector2D Before = Place - PlaceOutward(Place, Box) * 2.0 * Radius;
			bool bBehind = false;
			for (const FVector2D& Other : Places)
			{
				bBehind |= Other.Equals(Before, 1.0);
			}
			NotBehind += bBehind ? 0 : 1;
		}
		const FVector2D Centre = Box.GetCenter();
		const auto Angle = [&Centre](const FVector2D& P) { return FMath::Atan2(P.Y - Centre.Y, P.X - Centre.X); };
		Front.Sort([&Angle](const FVector2D& A, const FVector2D& B) { return Angle(A) < Angle(B); });
		int32 VoidIndex = INDEX_NONE;
		double Void = -1.0;
		for (int32 Index = 0; Index < Front.Num(); ++Index)
		{
			double Turn = Angle(Front[(Index + 1) % Front.Num()]) - Angle(Front[Index]);
			Turn += Turn <= 0.0 ? 2.0 * UE_DOUBLE_PI : 0.0;
			if (Turn > Void)
			{
				Void = Turn;
				VoidIndex = Index;
			}
		}
		int32 Holes = 0, Pressed = 0;
		double Nearest = 0.0, Farthest = 0.0;
		for (int32 Index = 0; Front.Num() > 1 && Index < Front.Num(); ++Index)
		{
			if (Index == VoidIndex)
			{
				continue;
			}
			const double Apart = FVector2D::Distance(Front[Index], Front[(Index + 1) % Front.Num()]);
			Nearest = Nearest == 0.0 ? Apart : FMath::Min(Nearest, Apart);
			Farthest = FMath::Max(Farthest, Apart);
			Holes += Apart > 1.5 * 2.0 * Radius + 1.0 ? 1 : 0;
			Pressed += Apart + 1.0 < 0.75 * 2.0 * Radius ? 1 : 0;
		}
		const bool bOk = Counts[0] == 0 && Counts[4] == 0 && NotBehind == 0 && Holes == 0 && Pressed == 0 && (Places.Num() < 2 || Least >= 2.0 * Radius - 0.5);
		return Test.TestTrue(FString::Printf(TEXT("%s: a block (%s, %d not behind a place, front %d holes %d pressed, neighbours %.0f to %.0f cm, closest pair %.0f cm)"),
			*Name, *Rings, NotBehind, Holes, Pressed, Nearest, Farthest, Places.Num() < 2 ? 0.0 : Least), bOk);
	}
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatComeToAidTest, "HeroesOfLiberty.Combat.ComeToAid", UE::HeroesOfLiberty::Tests::Combat::Flags)

bool FHOLCombatComeToAidTest::RunTest(const FString& Parameters)
{
	// MV.4, choice C (AoE4): an idle melee soldier comes to the aid of a friend fighting within the aid radius.
	using HOLCombat::ESeekMode;
	constexpr float Aid = HOLCombat::DefaultAidRadius;
	constexpr float Aggression = 1600.f;
	TestTrue(TEXT("a friend striking: fighting"), HOLCombat::IsFriendFighting(true, 0, false));
	TestTrue(TEXT("a friend taken on by an enemy: fighting"), HOLCombat::IsFriendFighting(false, 1, false));
	TestTrue(TEXT("a friend hit (an arrow): fighting"), HOLCombat::IsFriendFighting(false, 0, true));
	TestFalse(TEXT("a friend idle: not fighting"), HOLCombat::IsFriendFighting(false, 0, false));
	TestTrue(TEXT("an idle melee, a fighting friend 18 m off: comes to its aid"), HOLCombat::ShouldComeToAid(ESeekMode::Auto, false, Aggression, false, 1800., Aid));
	TestTrue(TEXT("a fighting friend at the radius: comes to its aid"), HOLCombat::ShouldComeToAid(ESeekMode::Auto, false, Aggression, false, Aid, Aid));
	TestFalse(TEXT("a fighting friend beyond the radius: stays"), HOLCombat::ShouldComeToAid(ESeekMode::Auto, false, Aggression, false, Aid + 1., Aid));
	TestFalse(TEXT("no fighting friend: stays"), HOLCombat::ShouldComeToAid(ESeekMode::Auto, false, Aggression, false, -1., Aid));
	TestFalse(TEXT("aid off (radius 0): stays"), HOLCombat::ShouldComeToAid(ESeekMode::Auto, false, Aggression, false, 0., 0.f));
	TestFalse(TEXT("on Hold: stays"), HOLCombat::ShouldComeToAid(ESeekMode::Hold, false, Aggression, false, 500., Aid));
	TestFalse(TEXT("on an attack-move: its own search"), HOLCombat::ShouldComeToAid(ESeekMode::AttackMove, false, Aggression, false, 500., Aid));
	TestFalse(TEXT("a ranged unit: stays"), HOLCombat::ShouldComeToAid(ESeekMode::Auto, true, Aggression, false, 500., Aid));
	TestFalse(TEXT("a Peasant (no aggression): stays"), HOLCombat::ShouldComeToAid(ESeekMode::Auto, false, 0.f, false, 500., Aid));
	TestFalse(TEXT("a target already: keeps it"), HOLCombat::ShouldComeToAid(ESeekMode::Auto, false, Aggression, true, 500., Aid));
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatNeutralAssistTest, "HeroesOfLiberty.Combat.NeutralAssist", UE::HeroesOfLiberty::Tests::Combat::Flags)

bool FHOLCombatNeutralAssistTest::RunTest(const FString& Parameters)
{
	// D769 (the user, 2026-11-10): a Neutral never strikes first, but a free Neutral within R of a struck comrade takes on whoever strikes.
	constexpr float R = 600.f;
	// (radius, same camp, aggressor passive to him, aggressor alive, neighbour free, busy, neighbour->victim, neighbour->aggressor)
	TestTrue(TEXT("a free comrade at 300 cm of the struck one, the aggressor 400 cm away: helps"),
		HOLCombat::ShouldAssistNeighbour(R, true, true, true, true, false, 300.f, 400.f));
	TestTrue(TEXT("exactly at the radius: helps"), HOLCombat::ShouldAssistNeighbour(R, true, true, true, true, false, R, 400.f));
	TestFalse(TEXT("beyond the radius: stays"), HOLCombat::ShouldAssistNeighbour(R, true, true, true, true, false, R + 1.f, 400.f));
	TestFalse(TEXT("radius 0 (off): stays as before"), HOLCombat::ShouldAssistNeighbour(0.f, true, true, true, true, false, 100.f, 200.f));
	TestFalse(TEXT("another camp's soldier struck: not his comrade"), HOLCombat::ShouldAssistNeighbour(R, false, true, true, true, false, 300.f, 400.f));
	TestFalse(TEXT("an aggressor he takes on by himself (enemy) or never (ally): the ordinary search"),
		HOLCombat::ShouldAssistNeighbour(R, true, false, true, true, false, 300.f, 400.f));
	TestFalse(TEXT("a dead aggressor: nothing to take on"), HOLCombat::ShouldAssistNeighbour(R, true, true, false, true, false, 300.f, 400.f));
	TestFalse(TEXT("already busy with a target or a last attacker: keeps it"), HOLCombat::ShouldAssistNeighbour(R, true, true, true, false, false, 300.f, 400.f));
	TestFalse(TEXT("a worker at its task: stays at it"), HOLCombat::ShouldAssistNeighbour(R, true, true, true, true, true, 300.f, 400.f));
	TestTrue(TEXT("the aggressor at the pursuit limit: helps"), HOLCombat::ShouldAssistNeighbour(R, true, true, true, true, false, 300.f, HOLCombat::NeutralAssistPursuit));
	TestFalse(TEXT("the aggressor beyond the pursuit limit: stays"),
		HOLCombat::ShouldAssistNeighbour(R, true, true, true, true, false, 300.f, HOLCombat::NeutralAssistPursuit + 1.f));
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatAssistNearestTest, "HeroesOfLiberty.Combat.AssistNearestAggressor", UE::HeroesOfLiberty::Tests::Combat::Flags)

bool FHOLCombatAssistNearestTest::RunTest(const FString& Parameters)
{
	// D769b: (in contact, has current, current distance, current id, new distance, new id)
	TestTrue(TEXT("a nearer aggressor replaces the farther one he walks to"), HOLCombat::PrefersAssistAggressor(false, true, 500.f, 4, 150.f, 5));
	TestFalse(TEXT("a farther one does not"), HOLCombat::PrefersAssistAggressor(false, true, 150.f, 5, 500.f, 4));
	TestTrue(TEXT("equal distance: the smaller id wins"), HOLCombat::PrefersAssistAggressor(false, true, 300.f, 6, 300.f, 3));
	TestFalse(TEXT("equal distance: the larger id loses"), HOLCombat::PrefersAssistAggressor(false, true, 300.f, 3, 300.f, 6));
	TestFalse(TEXT("in contact (fighting): keeps his target, even when another is nearer"), HOLCombat::PrefersAssistAggressor(true, true, 500.f, 4, 150.f, 5));
	TestFalse(TEXT("in contact and none: no change either"), HOLCombat::PrefersAssistAggressor(true, false, 0.f, 0, 150.f, 5));
	TestTrue(TEXT("none yet: takes it"), HOLCombat::PrefersAssistAggressor(false, false, 0.f, 0, 400.f, 5));
	TestFalse(TEXT("an aggressor beyond the pursuit limit: refused, even with none"), HOLCombat::PrefersAssistAggressor(false, false, 0.f, 0, HOLCombat::NeutralAssistPursuit + 1.f, 5));
	TestFalse(TEXT("beyond the pursuit limit: refused though nearer than the current"), HOLCombat::PrefersAssistAggressor(false, true, 5000.f, 4, HOLCombat::NeutralAssistPursuit + 1.f, 5));
	// D769c: the hysteresis (..., new id, switch margin)
	TestFalse(TEXT("margin 100: a new one only 40 cm nearer does not replace"), HOLCombat::PrefersAssistAggressor(false, true, 300.f, 4, 260.f, 5, 100.f));
	TestFalse(TEXT("margin 100: exactly 100 cm nearer does not replace either"), HOLCombat::PrefersAssistAggressor(false, true, 300.f, 4, 200.f, 5, 100.f));
	TestTrue(TEXT("margin 100: 150 cm nearer replaces"), HOLCombat::PrefersAssistAggressor(false, true, 400.f, 4, 250.f, 5, 100.f));
	TestFalse(TEXT("margin 100: a tie with the smaller id does not replace"), HOLCombat::PrefersAssistAggressor(false, true, 300.f, 6, 300.f, 3, 100.f));
	TestTrue(TEXT("margin 100: none yet, takes the first"), HOLCombat::PrefersAssistAggressor(false, false, 0.f, 0, 400.f, 5, 100.f));
	TestFalse(TEXT("margin 100: in contact, never"), HOLCombat::PrefersAssistAggressor(true, true, 900.f, 4, 150.f, 5, 100.f));
	TestFalse(TEXT("margin 100: beyond the pursuit limit, never"), HOLCombat::PrefersAssistAggressor(false, true, 5000.f, 4, HOLCombat::NeutralAssistPursuit + 1.f, 5, 100.f));
	TestTrue(TEXT("margin 0 keeps the old rule: 40 cm nearer replaces"), HOLCombat::PrefersAssistAggressor(false, true, 300.f, 4, 260.f, 5, 0.f));
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatPassiveTargetTest,"HeroesOfLiberty.Combat.PassiveTarget", UE::HeroesOfLiberty::Tests::Combat::Flags)

bool FHOLCombatPassiveTargetTest::RunTest(const FString& Parameters)
{
	// D769 (the assistants' flicker): (ordered, auto foe, attacks me, remembered last attacker)
	TestTrue(TEXT("a Neutral that does not strike back, not ordered, not remembered: let go (D6, D401)"), HOLCombat::ShouldDropPassiveTarget(false, false, false, false));
	TestFalse(TEXT("the aggressor of a helped comrade (remembered as last attacker): kept, though it strikes another"), HOLCombat::ShouldDropPassiveTarget(false, false, false, true));
	TestFalse(TEXT("an ordered target: kept"), HOLCombat::ShouldDropPassiveTarget(true, false, false, false));
	TestFalse(TEXT("an automatic foe: kept"), HOLCombat::ShouldDropPassiveTarget(false, true, false, false));
	TestFalse(TEXT("a Neutral that strikes me: kept"), HOLCombat::ShouldDropPassiveTarget(false, false, true, false));
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatLastAttackerTest,"HeroesOfLiberty.Combat.LastAttacker", UE::HeroesOfLiberty::Tests::Combat::Flags)

bool FHOLCombatLastAttackerTest::RunTest(const FString& Parameters)
{
	// EtapeDefini S: the last enemy that hit a unit is remembered LastAttackerMemoryMs (5 s) past its last hit, no longer.
	constexpr int32 StepMs = 50;
	constexpr int64 Memory = HOLCombat::LastAttackerMemoryMs / StepMs; // 100 steps at 20 Hz
	TestFalse(TEXT("never hit: nothing to remember"), HOLCombat::KeepsLastAttacker(1000, -1, StepMs));
	TestTrue(TEXT("hit at this very step: remembered"), HOLCombat::KeepsLastAttacker(1000, 1000, StepMs));
	TestTrue(TEXT("hit a step ago: remembered"), HOLCombat::KeepsLastAttacker(1001, 1000, StepMs));
	TestTrue(TEXT("hit 4.95 s ago (99 steps): still remembered"), HOLCombat::KeepsLastAttacker(1000 + Memory - 1, 1000, StepMs));
	TestFalse(TEXT("hit 5 s ago (100 steps): forgotten"), HOLCombat::KeepsLastAttacker(1000 + Memory, 1000, StepMs));
	TestFalse(TEXT("hit long ago: forgotten"), HOLCombat::KeepsLastAttacker(1000 + 10 * Memory, 1000, StepMs));
	TestTrue(TEXT("a new hit renews the memory"), HOLCombat::KeepsLastAttacker(1000 + Memory + 10, 1000 + Memory, StepMs));
	TestFalse(TEXT("at 10 Hz (100 ms steps), 50 steps: forgotten"), HOLCombat::KeepsLastAttacker(1050, 1000, 100));
	TestTrue(TEXT("at 10 Hz, 49 steps: remembered"), HOLCombat::KeepsLastAttacker(1049, 1000, 100));
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatDamageTest, "HeroesOfLiberty.Combat.Damage", UE::HeroesOfLiberty::Tests::Combat::Flags)

bool FHOLCombatDamageTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Combat;
	FHOLUnitTypeConstants Spearman, ManAtArms, Peasant, Archer;
	if (!GetType(*this, TEXT("Spearman"), Spearman) || !GetType(*this, TEXT("ManAtArms"), ManAtArms)
		|| !GetType(*this, TEXT("Peasant"), Peasant) || !GetType(*this, TEXT("Archer"), Archer))
	{
		return false;
	}

	// The table reaches the shared fragment (J7a.1 numbers, D345 speeds, reaches and aggression).
	TestEqual(TEXT("Spearman: 80 HP"), Spearman.MaxHealth, 80);
	TestEqual(TEXT("Spearman: attack 8"), Spearman.Attack, 8);
	TestEqual(TEXT("Spearman: every 1.875 s"), Spearman.AttackInterval, 1.875f);
	TestEqual(TEXT("Spearman: one bonus"), Spearman.Bonuses.Num(), 1);
	if (Spearman.Bonuses.Num() == 1)
	{
		TestEqual(TEXT("Spearman: +17"), Spearman.Bonuses[0].Damage, 17);
		TestEqual(TEXT("Spearman: against cavalry"), int32(Spearman.Bonuses[0].Category), int32(EHOLArmorCategory::Cavalry));
	}
	TestEqual(TEXT("Spearman: armours 0 / 0 / 0 / 0"), Spearman.MeleeArmor + Spearman.RangedArmor + Spearman.SiegeArmor + Spearman.HeroArmor, 0);
	TestEqual(TEXT("Spearman: light infantry only (D345)"), Spearman.ArmorCategoryMask, HOLArmorCategoryBit(EHOLArmorCategory::LightInfantry));
	TestEqual(TEXT("Spearman: melee attack (D345)"), int32(Spearman.AttackType), int32(EHOLAttackType::Melee));
	TestEqual(TEXT("Spearman: reach 1.3 m, its spear (J7c.4)"), Spearman.AttackRange, 130.f);
	TestEqual(TEXT("Spearman: aggression 16 m"), Spearman.AggressionRadius, 1600.f);
	TestEqual(TEXT("Man-at-arms: 155 HP"), ManAtArms.MaxHealth, 155);
	TestEqual(TEXT("Man-at-arms: attack 12"), ManAtArms.Attack, 12);
	TestEqual(TEXT("Man-at-arms: every 1.375 s"), ManAtArms.AttackInterval, 1.375f);
	TestEqual(TEXT("Man-at-arms: aggression 16 m"), ManAtArms.AggressionRadius, 1600.f);
	TestEqual(TEXT("Man-at-arms: melee armour 4"), ManAtArms.MeleeArmor, 4);
	TestEqual(TEXT("Man-at-arms: ranged armour 4"), ManAtArms.RangedArmor, 4);
	TestEqual(TEXT("Man-at-arms: siege armour 0"), ManAtArms.SiegeArmor, 0);
	TestEqual(TEXT("Man-at-arms: hero armour 2 (D345)"), ManAtArms.HeroArmor, 2);
	TestEqual(TEXT("Man-at-arms: heavy infantry and Heavy (D428)"), ManAtArms.ArmorCategoryMask, HOLArmorCategoryBit(EHOLArmorCategory::HeavyInfantry) | HOLArmorCategoryBit(EHOLArmorCategory::Heavy));
	TestEqual(TEXT("Man-at-arms: melee attack"), int32(ManAtArms.AttackType), int32(EHOLAttackType::Melee));
	TestEqual(TEXT("Man-at-arms: no bonus"), ManAtArms.Bonuses.Num(), 0);
	TestEqual(TEXT("Peasant: Peasant only"), Peasant.ArmorCategoryMask, HOLArmorCategoryBit(EHOLArmorCategory::Peasant));
	TestEqual(TEXT("Peasant: melee attack"), int32(Peasant.AttackType), int32(EHOLAttackType::Melee));
	TestEqual(TEXT("Archer: Ranged only"), Archer.ArmorCategoryMask, HOLArmorCategoryBit(EHOLArmorCategory::Ranged));
	TestEqual(TEXT("Archer: ranged attack (D345)"), int32(Archer.AttackType), int32(EHOLAttackType::Ranged));
	TestEqual(TEXT("Archer: two bonuses"), Archer.Bonuses.Num(), 2);
	TestEqual(TEXT("Archer: siege and hero armours 0"), Archer.SiegeArmor + Archer.HeroArmor, 0);
	TestEqual(TEXT("Peasant: attack 3"), Peasant.Attack, 3);
	TestEqual(TEXT("Peasant: every 3.7 s"), Peasant.AttackInterval, 3.7f);
	TestEqual(TEXT("Peasant: reach 1.16 m"), Peasant.AttackRange, 116.f);
	TestEqual(TEXT("Peasant: no aggression"), Peasant.AggressionRadius, 0.f);
	TestEqual(TEXT("Archer: reach 20 m"), Archer.AttackRange, 2000.f);
	TestEqual(TEXT("Archer: aggression 21.33 m"), Archer.AggressionRadius, 2133.f);
	// The wind-up per type (J7c, retour d'essai 8: hit and run): the Archer looses at 12 % (~0.2 s), the melee at half.
	TestEqual(TEXT("Archer: wind-up 12 %"), Archer.AttackWindUpPercent, 12);
	TestEqual(TEXT("Spearman: wind-up 50 %"), Spearman.AttackWindUpPercent, 50);
	TestEqual(TEXT("Man-at-arms: wind-up 50 %"), ManAtArms.AttackWindUpPercent, 50);
	TestEqual(TEXT("Peasant: wind-up 50 %"), Peasant.AttackWindUpPercent, 50);

	// Damage = attack + the bonuses on the target's categories - its armour of the attack's type, 1 at least (D21, D345).
	TestEqual(TEXT("Spearman on Man-at-arms: 8 - 4"), HOLCombat::GetDamage(Spearman, ManAtArms), 4.f);
	TestEqual(TEXT("Man-at-arms on Spearman: 12 - 0"), HOLCombat::GetDamage(ManAtArms, Spearman), 12.f);
	TestEqual(TEXT("Spearman on Spearman: no bonus"), HOLCombat::GetDamage(Spearman, Spearman), 8.f);
	FHOLUnitTypeConstants Horseman;
	Horseman.ArmorCategoryMask = HOLArmorCategoryBit(EHOLArmorCategory::Cavalry);
	Horseman.MeleeArmor = 2;
	Horseman.RangedArmor = 5;
	Horseman.SiegeArmor = 7;
	Horseman.HeroArmor = 3;
	TestEqual(TEXT("Spearman on cavalry: 8 + 17 - 2"), HOLCombat::GetDamage(Spearman, Horseman), 23.f);
	TestEqual(TEXT("Peasant on Man-at-arms: 3 - 4, 1 at least"), HOLCombat::GetDamage(Peasant, ManAtArms), 1.f);
	TestEqual(TEXT("Archer on Spearman: 5 + 5 (light infantry), ranged armour 0"), HOLCombat::GetDamage(Archer, Spearman), 10.f);
	TestEqual(TEXT("Archer on Man-at-arms: 5 - 4 (ranged armour)"), HOLCombat::GetDamage(Archer, ManAtArms), 1.f);
	TestEqual(TEXT("Archer on Archer: no bonus on Ranged"), HOLCombat::GetDamage(Archer, Archer), 5.f);

	// T6: the percent an attacker's player gained on its attack scales the Attack before the bonuses and the armour; 0 changes nothing.
	TestEqual(TEXT("+0 %: the same hit"), HOLCombat::GetDamage(ManAtArms, Spearman, 1, 0, 0), 12.f);
	TestEqual(TEXT("Man-at-arms +10 % on Spearman: 12 x 1.1"), HOLCombat::GetDamage(ManAtArms, Spearman, 1, 0, 10), 13.2f, 0.001f);
	TestEqual(TEXT("Man-at-arms +20 % on Spearman: 12 x 1.2"), HOLCombat::GetDamage(ManAtArms, Spearman, 1, 0, 20), 14.4f, 0.001f);
	TestEqual(TEXT("Spearman +20 % on Man-at-arms: 8 x 1.2 - 4 (the armour is not scaled)"), HOLCombat::GetDamage(Spearman, ManAtArms, 1, 0, 20), 5.6f, 0.001f);
	TestEqual(TEXT("Spearman +20 % on cavalry: 8 x 1.2 + 17 - 2 (the bonus is not scaled)"), HOLCombat::GetDamage(Spearman, Horseman, 1, 0, 20), 24.6f, 0.001f);
	TestEqual(TEXT("Archer +10 % on Spearman: 5 x 1.1 + 5"), HOLCombat::GetDamage(Archer, Spearman, 1, 0, 10), 10.5f, 0.001f);
	TestEqual(TEXT("+20 % with the level and the armour bonus together"), HOLCombat::GetDamage(ManAtArms, Spearman, 1, 3, 20), 11.4f, 0.001f);
	TestEqual(TEXT("Peasant +20 % on Man-at-arms: still 1 at least"), HOLCombat::GetDamage(Peasant, ManAtArms, 1, 0, 20), 1.f);
	// F2: the defender's Forge armour percent takes that share off the hit after the armour (1 at least).
	TestEqual(TEXT("armour +0 %: the same hit"), HOLCombat::GetDamage(Spearman, ManAtArms, 1, 0, 0, 0), 4.f);
	TestEqual(TEXT("Maille I (10 %) on Man-at-arms: 4 -> 3.6"), HOLCombat::GetDamage(Spearman, ManAtArms, 1, 0, 0, 10), 3.6f, 0.001f);
	TestEqual(TEXT("Maille II (20 %) on Man-at-arms: 4 -> 3.2"), HOLCombat::GetDamage(Spearman, ManAtArms, 1, 0, 0, 20), 3.2f, 0.001f);
	TestEqual(TEXT("Barde I (10 %) on cavalry: 8 + 17 - 2 = 23 -> 20.7"), HOLCombat::GetDamage(Spearman, Horseman, 1, 0, 0, 10), 20.7f, 0.001f);
	TestEqual(TEXT("armour percent and attack percent together: (12 x 1.2) x 0.9"), HOLCombat::GetDamage(ManAtArms, Spearman, 1, 0, 20, 10), 12.96f, 0.001f);
	TestEqual(TEXT("Peasant on Man-at-arms with armour: still 1 at least"), HOLCombat::GetDamage(Peasant, ManAtArms, 1, 0, 0, 20), 1.f);

	// The armour taken off is the one of the attack's type (D345), whatever the reach.
	FHOLUnitTypeConstants Typed = Spearman;
	TestEqual(TEXT("melee hit: melee armour"), HOLCombat::GetDamage(Typed, Horseman), static_cast<float>(8 + 17 - 2));
	Typed.AttackType = EHOLAttackType::Ranged;
	TestEqual(TEXT("ranged hit: ranged armour"), HOLCombat::GetDamage(Typed, Horseman), static_cast<float>(8 + 17 - 5));
	Typed.AttackType = EHOLAttackType::Siege;
	TestEqual(TEXT("siege hit: siege armour"), HOLCombat::GetDamage(Typed, Horseman), static_cast<float>(8 + 17 - 7));
	Typed.AttackType = EHOLAttackType::Hero;
	TestEqual(TEXT("hero hit: hero armour"), HOLCombat::GetDamage(Typed, Horseman), static_cast<float>(8 + 17 - 3));
	TestEqual(TEXT("hero hit on a Man-at-arms: 8 - 2 (hero armour 2)"), HOLCombat::GetDamage(Typed, ManAtArms), 6.f);
	TestEqual(TEXT("GetArmor: hero"), HOLCombat::GetArmor(ManAtArms, EHOLAttackType::Hero), 2);
	TestEqual(TEXT("GetArmor: siege"), HOLCombat::GetArmor(Horseman, EHOLAttackType::Siege), 7);
	FHOLUnitTypeConstants LongMelee = Spearman;
	LongMelee.AttackRange = 2000.f;
	TestEqual(TEXT("a long reach does not make it ranged: melee armour"), HOLCombat::GetDamage(LongMelee, ManAtArms), 4.f);
	Typed.Attack = 1;
	Typed.Bonuses.Reset();
	TestEqual(TEXT("1 at least against every armour"), HOLCombat::GetDamage(Typed, Horseman), 1.f);

	// Several categories (D345): every bonus aimed at one of them adds up.
	FHOLUnitTypeConstants Musketeer;
	Musketeer.ArmorCategoryMask = HOLArmorCategoryBit(EHOLArmorCategory::LightInfantry) | HOLArmorCategoryBit(EHOLArmorCategory::GunpowderInfantry);
	TestTrue(TEXT("two categories: light infantry"), Musketeer.HasArmorCategory(EHOLArmorCategory::LightInfantry));
	TestTrue(TEXT("two categories: gunpowder infantry"), Musketeer.HasArmorCategory(EHOLArmorCategory::GunpowderInfantry));
	TestFalse(TEXT("two categories: not cavalry"), Musketeer.HasArmorCategory(EHOLArmorCategory::Cavalry));
	TestEqual(TEXT("Archer on light + gunpowder infantry: 5 + 5 + 5"), HOLCombat::GetDamage(Archer, Musketeer), 15.f);
	Musketeer.RangedArmor = 3;
	TestEqual(TEXT("... minus its ranged armour"), HOLCombat::GetDamage(Archer, Musketeer), 12.f);
	FHOLUnitTypeConstants Gunner;
	Gunner.ArmorCategoryMask = HOLArmorCategoryBit(EHOLArmorCategory::Ranged) | HOLArmorCategoryBit(EHOLArmorCategory::GunpowderInfantry);
	TestEqual(TEXT("Archer on ranged + gunpowder infantry: one bonus"), HOLCombat::GetDamage(Archer, Gunner), 10.f);
	FHOLUnitTypeConstants NoBonus = Spearman;
	NoBonus.Bonuses.Reset();
	TestEqual(TEXT("no bonus: no bonus"), HOLCombat::GetDamage(NoBonus, Horseman), 6.f);
	if (Spearman.Bonuses.Num() == 1)
	{
		FHOLUnitTypeConstants ZeroBonus = Spearman;
		ZeroBonus.Bonuses[0].Damage = 0;
		TestEqual(TEXT("a bonus of 0: no bonus"), HOLCombat::GetDamage(ZeroBonus, Horseman), 6.f);
	}

	// Hits to kill (the matchup the user will see first).
	TestEqual(TEXT("Spearman kills a Man-at-arms in 39 hits"), HOLCombat::GetHitsToKill(ManAtArms.MaxHealth, HOLCombat::GetDamage(Spearman, ManAtArms)), 39);
	TestEqual(TEXT("Man-at-arms kills a Spearman in 7 hits"), HOLCombat::GetHitsToKill(Spearman.MaxHealth, HOLCombat::GetDamage(ManAtArms, Spearman)), 7);
	TestEqual(TEXT("Spearman kills a Spearman in 10 hits"), HOLCombat::GetHitsToKill(80, 8), 10);
	TestEqual(TEXT("one more HP, one more hit"), HOLCombat::GetHitsToKill(81, 8), 11);
	TestEqual(TEXT("dead: no hit"), HOLCombat::GetHitsToKill(0, 8), 0);
	TestEqual(TEXT("zero damage counts as 1"), HOLCombat::GetHitsToKill(3, 0), 3);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatCrossbowmanTest, "HeroesOfLiberty.Combat.Crossbowman", UE::HeroesOfLiberty::Tests::Combat::Flags)

bool FHOLCombatCrossbowmanTest::RunTest(const FString& Parameters)
{
	// AR8 (AR-Q1): the Crossbowman, AoE4's numbers at our scales, read from the real row of the unit table.
	using namespace UE::HeroesOfLiberty::Tests::Combat;
	FHOLUnitTypeConstants Crossbowman, ManAtArms, Spearman;
	if (!GetType(*this, TEXT("Crossbowman"), Crossbowman) || !GetType(*this, TEXT("ManAtArms"), ManAtArms)
		|| !GetType(*this, TEXT("Spearman"), Spearman))
	{
		return false;
	}
	const double Tile = UHOLBuildingSettings::GetTileSize();
	TestEqual(TEXT("Crossbowman: 80 HP"), Crossbowman.MaxHealth, 80);
	TestEqual(TEXT("Crossbowman: Ranged only"), Crossbowman.ArmorCategoryMask, HOLArmorCategoryBit(EHOLArmorCategory::Ranged));
	TestEqual(TEXT("Crossbowman: ranged attack"), int32(Crossbowman.AttackType), int32(EHOLAttackType::Ranged));
	TestEqual(TEXT("Crossbowman: attack 12"), Crossbowman.Attack, 12);
	TestEqual(TEXT("Crossbowman: every 2.125 s"), Crossbowman.AttackInterval, 2.125f);
	TestEqual(TEXT("Crossbowman: wind-up 12 %, as the Archer"), Crossbowman.AttackWindUpPercent, 12);
	TestTrue(TEXT("Crossbowman: reach 5 tiles (20 m)"), FMath::IsNearlyEqual(double(Crossbowman.AttackRange), 5. * Tile));
	TestTrue(TEXT("Crossbowman: aggression = reach + 1/3 tile"),
		FMath::IsNearlyEqual(double(Crossbowman.AggressionRadius), double(Crossbowman.AttackRange) + Tile / 3., 1.));
	TestEqual(TEXT("Crossbowman: armours 0 / 0 / 0 / 0"), Crossbowman.MeleeArmor + Crossbowman.RangedArmor + Crossbowman.SiegeArmor + Crossbowman.HeroArmor, 0);
	TestTrue(TEXT("Crossbowman: 1.8 tiles/s (720 cm/s)"), FMath::IsNearlyEqual(double(Crossbowman.Speed), 1.8 * Tile));
	TestEqual(TEXT("Crossbowman: one bonus"), Crossbowman.Bonuses.Num(), 1);
	if (Crossbowman.Bonuses.Num() == 1)
	{
		TestEqual(TEXT("Crossbowman: +10"), Crossbowman.Bonuses[0].Damage, 10);
		TestEqual(TEXT("Crossbowman: against Heavy (D428)"), int32(Crossbowman.Bonuses[0].Category), int32(EHOLArmorCategory::Heavy));
	}

	// Damage by the real rule (D21, D345): attack + the bonus on the target's categories - its ranged armour.
	TestEqual(TEXT("Crossbowman on Man-at-arms: 12 + 10 - its ranged armour"), HOLCombat::GetDamage(Crossbowman, ManAtArms),
		float(12 + 10 - ManAtArms.RangedArmor));
	TestEqual(TEXT("Crossbowman on Man-at-arms: 18"), HOLCombat::GetDamage(Crossbowman, ManAtArms), 18.f);
	TestEqual(TEXT("Crossbowman on Spearman: 12 - its ranged armour, no bonus"), HOLCombat::GetDamage(Crossbowman, Spearman), float(12 - Spearman.RangedArmor));
	TestEqual(TEXT("Crossbowman on Crossbowman: 12, no bonus on Ranged"), HOLCombat::GetDamage(Crossbowman, Crossbowman), 12.f);

	// Against the buildings: the same attack, 1 left after their ranged armour.
	TestTrue(TEXT("Crossbowman's building attack: ranged, 12, 2.125 s, its reach"), Crossbowman.BuildingAttackType == EHOLAttackType::Ranged
		&& Crossbowman.BuildingAttack == 12 && FMath::IsNearlyEqual(Crossbowman.BuildingAttackInterval, 2.125f)
		&& FMath::IsNearlyEqual(Crossbowman.BuildingAttackRange, Crossbowman.AttackRange));
	const FHOLBuildingTypeRow* House = UHOLBuildingSettings::FindType(HOLBuildingTypeNames::House);
	if (TestNotNull(TEXT("House in the building table"), House))
	{
		TestEqual(TEXT("A bolt does 1 to a building"), HOLConstruction::GetBuildingDamage(Crossbowman.BuildingAttack, Crossbowman.BuildingAttackType,
			House->RangedArmor), 1);
	}

	// Production (AR-Q1) and presentation (AR6), on the row itself (its provider's sequences: HeroesOfLiberty.Animation).
	const UDataTable* UnitTypes = GetDefault<UHOLSimulationSettings>()->UnitTypesTable.LoadSynchronous();
	const FHOLUnitTypeRow* Row = UnitTypes ? UnitTypes->FindRow<FHOLUnitTypeRow>(TEXT("Crossbowman"), TEXT("Combat test")) : nullptr;
	if (!TestNotNull(TEXT("Crossbowman row"), Row))
	{
		return false;
	}
	TestTrue(TEXT("Crossbowman: 80 food + 40 gold"), Row->Cost.Food == 80 && Row->Cost.Wood == 0 && Row->Cost.Stone == 0 && Row->Cost.Gold == 40);
	TestEqual(TEXT("Crossbowman: 22 s"), Row->BuildTime, 22.f);
	TestEqual(TEXT("Crossbowman: population 1"), Row->Population, 1);
	TestTrue(TEXT("Crossbowman: ripostes, as the Archer"), Row->Ripostes);
	TestEqual(TEXT("Crossbowman: walk play rate 4.28 (720 / 168.2)"), UE::HeroesOfLiberty::Tests::ArtDressedCombat::Dressed(*Row, TEXT("Crossbowman")).WalkPlayRate, 4.28f);
	TestEqual(TEXT("Crossbowman: mesh scale as the Archer"), UE::HeroesOfLiberty::Tests::ArtDressedCombat::Dressed(*Row, TEXT("Crossbowman")).MeshScale, 1.5f);
	return true;
}

// AR9 (AR-Q5): each shooter's projectile, from the Projectile column of the real table (SM_Arrow for the Archer, SM_Bolt
// for the Crossbowman, empty for the melee types), and a shot launched in the arrow display drawn with its shooter type's
// mesh: an instance in that mesh's own component. The flight itself is the same (HOLCombat::GetArrowSpeed).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatProjectilesTest, "HeroesOfLiberty.Combat.Projectiles", UE::HeroesOfLiberty::Tests::Combat::Flags)

bool FHOLCombatProjectilesTest::RunTest(const FString& Parameters)
{
	const UDataTable* UnitTypes = GetDefault<UHOLSimulationSettings>()->UnitTypesTable.LoadSynchronous();
	const FHOLUnitTypeRow* Archer = UnitTypes ? UnitTypes->FindRow<FHOLUnitTypeRow>(TEXT("Archer"), TEXT("Combat test")) : nullptr;
	const FHOLUnitTypeRow* Crossbowman = UnitTypes ? UnitTypes->FindRow<FHOLUnitTypeRow>(TEXT("Crossbowman"), TEXT("Combat test")) : nullptr;
	const FHOLUnitTypeRow* ManAtArms = UnitTypes ? UnitTypes->FindRow<FHOLUnitTypeRow>(TEXT("ManAtArms"), TEXT("Combat test")) : nullptr;
	if (!TestNotNull(TEXT("Archer row"), Archer) || !TestNotNull(TEXT("Crossbowman row"), Crossbowman) || !TestNotNull(TEXT("ManAtArms row"), ManAtArms))
	{
		return false;
	}
	TestEqual(TEXT("Archer's projectile: SM_Arrow"), HOLArtVisual::ResolveProjectile(nullptr, TEXT("Archer"), NAME_None, FSoftObjectPath()).ToString(), FString(TEXT("/Game/Units/Props/SM_Arrow.SM_Arrow")));
	TestEqual(TEXT("Crossbowman's projectile: SM_Bolt"), HOLArtVisual::ResolveProjectile(nullptr, TEXT("Crossbowman"), NAME_None, FSoftObjectPath()).ToString(), FString(TEXT("/Game/Units/Props/SM_Bolt.SM_Bolt")));
	TestTrue(TEXT("Man-at-arms: no projectile"), HOLArtVisual::ResolveProjectile(nullptr, TEXT("ManAtArms"), NAME_None, FSoftObjectPath()).IsNull());

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	UHOLArrowSubsystem* Display = World->GetSubsystem<UHOLArrowSubsystem>();
	if (TestNotNull(TEXT("arrow display in a game world"), Display))
	{
		const UStaticMesh* Arrow = LoadObject<UStaticMesh>(nullptr, TEXT("/Game/Units/Props/SM_Arrow.SM_Arrow"));
		const UStaticMesh* Bolt = LoadObject<UStaticMesh>(nullptr, TEXT("/Game/Units/Props/SM_Bolt.SM_Bolt"));
		TestNotNull(TEXT("SM_Arrow"), Arrow);
		TestNotNull(TEXT("SM_Bolt"), Bolt);
		TestTrue(TEXT("an Archer shoots SM_Arrow"), Display->GetProjectileMesh(TEXT("Archer")) == Arrow);
		TestTrue(TEXT("a Crossbowman shoots SM_Bolt"), Display->GetProjectileMesh(TEXT("Crossbowman")) == Bolt);
		TestTrue(TEXT("an empty column: SM_Arrow"), Display->GetProjectileMesh(TEXT("ManAtArms")) == Arrow);

		// Two bolts and an arrow in flight: drawn at the next tick, each in its mesh's own component, without shadow (D258).
		FHOLArrowLaunch Launch;
		Launch.From = FVector(0.0, 0.0, 0.0);
		Launch.To = FVector(2000.0, 0.0, 0.0);
		Launch.FlightMs = HOLCombat::GetArrowFlightMilliseconds(FVector2D(Launch.From), FVector2D(Launch.To), HOLCombat::GetArrowSpeed());
		Launch.ShooterType = TEXT("Crossbowman");
		Display->Launch(Launch);
		Display->Launch(Launch);
		Launch.ShooterType = TEXT("Archer");
		Display->Launch(Launch);
		Display->Tick(0.01f);
		const UInstancedStaticMeshComponent* Bolts = Display->GetInstances(Bolt);
		const UInstancedStaticMeshComponent* Arrows = Display->GetInstances(Arrow);
		TestTrue(TEXT("two bolts drawn as SM_Bolt"), Bolts && Bolts->GetInstanceCount() == 2);
		TestTrue(TEXT("one arrow drawn as SM_Arrow"), Arrows && Arrows->GetInstanceCount() == 1);
		TestTrue(TEXT("no shadow (D258)"), (!Bolts || !Bolts->CastShadow) && (!Arrows || !Arrows->CastShadow));
		TestEqual(TEXT("three in flight"), Display->GetInFlightCount(), 3);
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

// Arquebusier (2026-11-14): his ball (SM_Bullet) and the powder smoke at his muzzle (the MuzzleSmoke column, SM_PowderSmoke), from the
// real table. Only he has them: a shot launched for him draws a ball and ONE puff at the muzzle (ahead of the shooter, at the height of
// his shoulder), a Crossbowman's draws a bolt and no puff.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatMuzzleSmokeTest, "HeroesOfLiberty.Combat.MuzzleSmoke", UE::HeroesOfLiberty::Tests::Combat::Flags)

bool FHOLCombatMuzzleSmokeTest::RunTest(const FString& Parameters)
{
	const UDataTable* UnitTypes = GetDefault<UHOLSimulationSettings>()->UnitTypesTable.LoadSynchronous();
	const FHOLUnitTypeRow* Arquebusier = UnitTypes ? UnitTypes->FindRow<FHOLUnitTypeRow>(TEXT("Arquebusier"), TEXT("Combat test")) : nullptr;
	const FHOLUnitTypeRow* Crossbowman = UnitTypes ? UnitTypes->FindRow<FHOLUnitTypeRow>(TEXT("Crossbowman"), TEXT("Combat test")) : nullptr;
	const FHOLUnitTypeRow* Archer = UnitTypes ? UnitTypes->FindRow<FHOLUnitTypeRow>(TEXT("Archer"), TEXT("Combat test")) : nullptr;
	if (!TestNotNull(TEXT("Arquebusier row"), Arquebusier) || !TestNotNull(TEXT("Crossbowman row"), Crossbowman) || !TestNotNull(TEXT("Archer row"), Archer))
	{
		return false;
	}
	TestEqual(TEXT("Arquebusier's projectile: SM_Bullet"), HOLArtVisual::ResolveProjectile(nullptr, TEXT("Arquebusier"), NAME_None, FSoftObjectPath()).ToString(), FString(TEXT("/Game/Units/Props/SM_Bullet.SM_Bullet")));
	TestEqual(TEXT("Arquebusier's muzzle smoke: SM_PowderSmoke"), HOLArtVisual::ResolveMuzzleSmoke(nullptr, TEXT("Arquebusier"), NAME_None, FSoftObjectPath()).ToString(),
		FString(TEXT("/Game/Units/Props/SM_PowderSmoke.SM_PowderSmoke")));
	TestTrue(TEXT("Crossbowman: no muzzle smoke"), HOLArtVisual::ResolveMuzzleSmoke(nullptr, TEXT("Crossbowman"), NAME_None, FSoftObjectPath()).IsNull());
	TestTrue(TEXT("Archer: no muzzle smoke"), HOLArtVisual::ResolveMuzzleSmoke(nullptr, TEXT("Archer"), NAME_None, FSoftObjectPath()).IsNull());

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	UHOLArrowSubsystem* Display = World->GetSubsystem<UHOLArrowSubsystem>();
	if (TestNotNull(TEXT("arrow display in a game world"), Display))
	{
		const UStaticMesh* Bullet = LoadObject<UStaticMesh>(nullptr, TEXT("/Game/Units/Props/SM_Bullet.SM_Bullet"));
		const UStaticMesh* Smoke = LoadObject<UStaticMesh>(nullptr, TEXT("/Game/Units/Props/SM_PowderSmoke.SM_PowderSmoke"));
		TestNotNull(TEXT("SM_Bullet"), Bullet);
		TestNotNull(TEXT("SM_PowderSmoke"), Smoke);
		TestTrue(TEXT("an Arquebusier shoots SM_Bullet"), Display->GetProjectileMesh(TEXT("Arquebusier")) == Bullet);
		TestTrue(TEXT("his muzzle smoke: SM_PowderSmoke"), Display->GetMuzzleSmokeMesh(TEXT("Arquebusier")) == Smoke);
		TestTrue(TEXT("a Crossbowman has no muzzle smoke"), Display->GetMuzzleSmokeMesh(TEXT("Crossbowman")) == nullptr);

		FHOLArrowLaunch Launch;
		Launch.From = FVector(0.0, 0.0, 0.0);
		Launch.To = FVector(2000.0, 0.0, 0.0);
		Launch.FlightMs = HOLCombat::GetArrowFlightMilliseconds(FVector2D(Launch.From), FVector2D(Launch.To), HOLCombat::GetArrowSpeed());
		Launch.ShooterType = TEXT("Crossbowman");
		Display->Launch(Launch);
		TestEqual(TEXT("a crossbow shot: no puff"), Display->GetSmokeInFlightCount(), 0);
		Launch.ShooterType = TEXT("Arquebusier");
		Display->Launch(Launch);
		TestEqual(TEXT("an arquebus shot: one puff"), Display->GetSmokeInFlightCount(), 1);
		const FVector Muzzle = Launch.From + FVector(UHOLArrowSubsystem::MuzzleForward, 0.0, UHOLArrowSubsystem::MuzzleHeight);
		TestTrue(TEXT("the puff at the muzzle: ahead of the shooter, at his shoulder's height"), Display->GetLastSmokeOrigin().Equals(Muzzle, 1.0));
		Display->Tick(0.01f);
		const UInstancedStaticMeshComponent* Puffs = Display->GetInstances(Smoke);
		const UInstancedStaticMeshComponent* Balls = Display->GetInstances(Bullet);
		TestTrue(TEXT("one puff drawn as SM_PowderSmoke"), Puffs && Puffs->GetInstanceCount() == 1);
		TestTrue(TEXT("one ball drawn as SM_Bullet"), Balls && Balls->GetInstanceCount() == 1);
		TestTrue(TEXT("no shadow (D258)"), (!Puffs || !Puffs->CastShadow) && (!Balls || !Balls->CastShadow));
		TestTrue(TEXT("the puff lasts a second or two"), UHOLArrowSubsystem::SmokeSeconds >= 1.0 && UHOLArrowSubsystem::SmokeSeconds <= 3.0);
		// The user's setting of 2026-11-14 (arquebusier_gestes: "divide the smoke's size by 5"): the first trial's puff swelled to a
		// radius of 100 cm (SM_PowderSmoke is a 50 cm ball, scale 2); now 20 cm at its biggest, starting at 5 cm.
		TestTrue(TEXT("the puff swells to a radius of 20 cm at most (a fifth of the first trial's 100 cm)"), 50.0 * UHOLArrowSubsystem::SmokeEndScale <= 20.0 + UE_DOUBLE_SMALL_NUMBER);
		TestTrue(TEXT("and starts at a radius of 5 cm at most"), 50.0 * UHOLArrowSubsystem::SmokeStartScale <= 5.0 + UE_DOUBLE_SMALL_NUMBER);

		// Translucent smoke (2026-11-14, the user's decision after arquebusier_gestes: the opaque white ball becomes a cloud): the
		// material blends, each puff carries its own opacity (per-instance custom data 0) and it fades out over its life.
		const UMaterialInterface* SmokeMaterial = Smoke ? Smoke->GetMaterial(0) : nullptr;
		TestTrue(TEXT("SM_PowderSmoke's material is translucent"), SmokeMaterial && IsTranslucentBlendMode(SmokeMaterial->GetBlendMode()));
		TestTrue(TEXT("the puffs carry one custom value each (their opacity)"), Puffs && Puffs->NumCustomDataFloats == 1 && Puffs->PerInstanceSMCustomData.Num() == 1);
		TestTrue(TEXT("the balls carry none"), Balls && Balls->NumCustomDataFloats == 0);
		const float First = Puffs && Puffs->PerInstanceSMCustomData.Num() == 1 ? Puffs->PerInstanceSMCustomData[0] : -1.0f;
		TestTrue(TEXT("a new puff is visible, at the peak at most"), First > 0.0f && First <= UHOLArrowSubsystem::SmokeOpacity + UE_KINDA_SMALL_NUMBER);
		TestTrue(TEXT("the peak is a cloud's, not a ball's (between 0.2 and 0.8)"), UHOLArrowSubsystem::SmokeOpacity > 0.2 && UHOLArrowSubsystem::SmokeOpacity < 0.8);
		TestTrue(TEXT("the opacity fades with the age"), UHOLArrowSubsystem::GetSmokeOpacity(0.5) < UHOLArrowSubsystem::GetSmokeOpacity(0.1)
			&& UHOLArrowSubsystem::GetSmokeOpacity(0.9) < UHOLArrowSubsystem::GetSmokeOpacity(0.5));
		TestTrue(TEXT("and is gone at the end of the life"), UHOLArrowSubsystem::GetSmokeOpacity(1.0) <= UE_DOUBLE_SMALL_NUMBER);
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatCadenceTest, "HeroesOfLiberty.Combat.Cadence", UE::HeroesOfLiberty::Tests::Combat::Flags)

bool FHOLCombatCadenceTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Combat;
	TestEqual(TEXT("fixed step of 50 ms"), StepMs(), 50);
	TestEqual(TEXT("1.875 s"), HOLCombat::ToMilliseconds(1.875f), 1875);
	TestEqual(TEXT("1.375 s"), HOLCombat::ToMilliseconds(1.375f), 1375);
	TestEqual(TEXT("wind-up: half the interval"), HOLCombat::GetWindUpMilliseconds(1875, 50), 937);
	TestEqual(TEXT("wind-up: 12 % of the Archer's 1.625 s"), HOLCombat::GetWindUpMilliseconds(1625, 12), 195);
	TestEqual(TEXT("wind-up: 1 % at least"), HOLCombat::GetWindUpMilliseconds(1000, 0), 10);
	TestEqual(TEXT("wind-up: the whole interval at most"), HOLCombat::GetWindUpMilliseconds(1000, 250), 1000);

	// Spearman: first hit after the wind-up (937 ms -> 19 steps), then 37 or 38 steps apart, exactly 1.875 s on average.
	const TArray<int32> Spear = HitSteps(1875, 9);
	if (TestEqual(TEXT("9 hits"), Spear.Num(), 9))
	{
		TestEqual(TEXT("Spearman: first hit at step 19 (0.95 s)"), Spear[0], 19);
		for (int32 Hit = 1; Hit < Spear.Num(); ++Hit)
		{
			const int32 Gap = Spear[Hit] - Spear[Hit - 1];
			TestTrue(FString::Printf(TEXT("Spearman: gap %d is 37 or 38 steps (%d)"), Hit, Gap), Gap == 37 || Gap == 38);
		}
		TestEqual(TEXT("Spearman: 8 intervals = 15 s = 300 steps, no drift"), Spear[8] - Spear[0], 300);
	}

	// Man-at-arms kills a Spearman: 10 hits, 0.6875 + 9 x 1.375 = 13.06 s, within one step.
	const TArray<int32> Arms = HitSteps(1375, 10);
	if (TestEqual(TEXT("10 hits"), Arms.Num(), 10))
	{
		const int32 Ms = Arms.Last() * StepMs();
		TestTrue(FString::Printf(TEXT("Man-at-arms kills a Spearman in 13.06 s (%d ms)"), Ms), Ms >= 13062 && Ms < 13062 + 50);
	}

	// A switch of target keeps the rhythm, never a free hit; idle runs the cool-down down to 0.
	TestEqual(TEXT("start: wind-up at least"), HOLCombat::StartAttack(100, 1375, 50), 687);
	TestEqual(TEXT("start: keeps a longer wait"), HOLCombat::StartAttack(1000, 1375, 50), 1000);
	TestEqual(TEXT("start: the type's wind-up"), HOLCombat::StartAttack(100, 1625, 12), 195);
	int32 Cooldown = 120;
	HOLCombat::TickIdle(Cooldown, 50);
	TestEqual(TEXT("idle: runs down"), Cooldown, 70);
	HOLCombat::TickIdle(Cooldown, 50);
	HOLCombat::TickIdle(Cooldown, 50);
	TestEqual(TEXT("idle: stays at 0"), Cooldown, 0);

	// One hit per step at most, even with an interval shorter than the step.
	Cooldown = 0;
	int32 Hits = 0;
	for (int32 Step = 0; Step < 10; ++Step)
	{
		Hits += HOLCombat::TickAttack(Cooldown, 50, 10) ? 1 : 0;
	}
	TestEqual(TEXT("short interval: one hit per step"), Hits, 10);
	return true;
}

// J7c, retour d'essai 8 (hit and run): the Archer looses 12 % of its cadence after it stops (the table's wind-up),
// walks off while it reloads (TickIdle, as a player's move leaves its cool-down, Disengage), and stops again: its next
// arrow then falls when the cool-down left runs out, the wind-up at least, never sooner than had it stood.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatHitAndRunTest, "HeroesOfLiberty.Combat.HitAndRun", UE::HeroesOfLiberty::Tests::Combat::Flags)

bool FHOLCombatHitAndRunTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Combat;
	FHOLUnitTypeConstants Archer, Spearman;
	if (!GetType(*this, TEXT("Archer"), Archer) || !GetType(*this, TEXT("Spearman"), Spearman))
	{
		return false;
	}
	const int32 Step = StepMs();
	const int32 IntervalMs = HOLCombat::ToMilliseconds(Archer.AttackInterval);
	TestEqual(TEXT("Archer: 1625 ms"), IntervalMs, 1625);

	// First arrow: the wind-up (195 ms -> 4 steps, 0.2 s), a fifth of the melee's (Spearman: 937 ms -> 19 steps).
	const TArray<int32> Shots = HitSteps(IntervalMs, 2, Archer.AttackWindUpPercent);
	if (TestEqual(TEXT("2 arrows"), Shots.Num(), 2))
	{
		TestEqual(TEXT("Archer: first arrow at step 4 (0.2 s)"), Shots[0], 4);
		const int32 Gap = Shots[1] - Shots[0];
		TestTrue(FString::Printf(TEXT("Archer: second 32 or 33 steps later, 1.625 s (%d)"), Gap), Gap == 32 || Gap == 33);
	}
	const TArray<int32> Strikes = HitSteps(HOLCombat::ToMilliseconds(Spearman.AttackInterval), 1, Spearman.AttackWindUpPercent);
	TestEqual(TEXT("Spearman: first hit still at step 19 (0.95 s)"), Strikes.Num() == 1 ? Strikes[0] : 0, 19);

	// Shoot, walk WalkSteps (idle), stop and shoot again: the step of the next arrow, counted from the first step.
	const auto NextShot = [Step, IntervalMs, &Archer](const int32 WalkSteps, int32& OutFirst)
	{
		int32 Cooldown = HOLCombat::StartAttack(0, IntervalMs, Archer.AttackWindUpPercent);
		int32 At = 0;
		OutFirst = 0;
		while (OutFirst == 0 && At < 1000)
		{
			++At;
			OutFirst = HOLCombat::TickAttack(Cooldown, Step, IntervalMs) ? At : 0;
		}
		for (int32 Walk = 0; Walk < WalkSteps; ++Walk)
		{
			++At;
			HOLCombat::TickIdle(Cooldown, Step);
		}
		Cooldown = HOLCombat::StartAttack(Cooldown, IntervalMs, Archer.AttackWindUpPercent);
		while (At < 10000)
		{
			++At;
			if (HOLCombat::TickAttack(Cooldown, Step, IntervalMs))
			{
				return At;
			}
		}
		return 0;
	};
	int32 First = 0;
	const int32 Stood = NextShot(0, First);
	TestEqual(TEXT("first arrow at step 4"), First, 4);
	TestEqual(TEXT("standing: the next arrow one interval later, step 37"), Stood, 37);
	// A short walk (10 steps, 0.5 s): the cool-down left (1120 ms) is longer than the wind-up: the same step as standing.
	TestEqual(TEXT("short walk: the next arrow when the cool-down runs out, as had it stood"), NextShot(10, First), 37);
	// A walk of 25 steps (1.25 s): 370 ms left, still longer than the wind-up (195 ms): the same step as standing.
	TestEqual(TEXT("walk of 1.25 s: still as had it stood"), NextShot(25, First), 37);
	// A walk of 30 steps (1.5 s): 120 ms left, the wind-up longer: 4 steps after it stops (step 34 + 4).
	TestEqual(TEXT("walk of 1.5 s: the wind-up after it stops"), NextShot(30, First), 4 + 30 + 4);
	// A long walk (3 s): reloaded, the wind-up only.
	TestEqual(TEXT("long walk: the wind-up after it stops"), NextShot(60, First), 4 + 60 + 4);
	// Never sooner than had it stood.
	for (int32 Walk = 0; Walk <= 40; ++Walk)
	{
		const int32 Next = NextShot(Walk, First);
		TestTrue(*FString::Printf(TEXT("walk of %d steps: next arrow at %d, not before %d"), Walk, Next, Stood), Next >= Stood && Next >= 4 + Walk + 4);
	}
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatArmorPenetrationTest, "HeroesOfLiberty.Combat.ArmorPenetration", UE::HeroesOfLiberty::Tests::Combat::Flags)

bool FHOLCombatArmorPenetrationTest::RunTest(const FString& Parameters)
{
	// Palier 3 G2 + G3 (D713): the Arquebusier's shot ignores half the armour of its target. The test reads the REAL rows of the
	// unit table and asserts the EFFECT on the target's health, through the real damage rule and the real landing of a shot.
	using namespace UE::HeroesOfLiberty::Tests::Combat;
	FHOLUnitTypeConstants Arquebusier, ManAtArms, Spearman, Crossbowman;
	if (!GetType(*this, TEXT("Arquebusier"), Arquebusier) || !GetType(*this, TEXT("ManAtArms"), ManAtArms)
		|| !GetType(*this, TEXT("Spearman"), Spearman) || !GetType(*this, TEXT("Crossbowman"), Crossbowman))
	{
		return false;
	}
	const double Tile = UHOLBuildingSettings::GetTileSize();
	TestEqual(TEXT("Arquebusier: 70 HP"), Arquebusier.MaxHealth, 70);
	TestEqual(TEXT("Arquebusier: attack 40"), Arquebusier.Attack, 40);
	TestEqual(TEXT("Arquebusier: every 4.0 s"), Arquebusier.AttackInterval, 4.f);
	TestEqual(TEXT("Arquebusier: reach 15 m"), Arquebusier.AttackRange, 1500.f);
	TestEqual(TEXT("Arquebusier: 720 cm/s"), Arquebusier.Speed, 720.f);
	TestEqual(TEXT("Arquebusier: penetration 50 %"), Arquebusier.ArmorPenetration, 50);
	TestEqual(TEXT("Arquebusier: ranged attack"), int32(Arquebusier.AttackType), int32(EHOLAttackType::Ranged));
	TestEqual(TEXT("Arquebusier: Ranged and gunpowder infantry"), Arquebusier.ArmorCategoryMask,
		HOLArmorCategoryBit(EHOLArmorCategory::Ranged) | HOLArmorCategoryBit(EHOLArmorCategory::GunpowderInfantry));
	TestEqual(TEXT("Arquebusier: no bonus of category"), Arquebusier.Bonuses.Num(), 0);
	TestEqual(TEXT("no other unit penetrates"), Crossbowman.ArmorPenetration + ManAtArms.ArmorPenetration + Spearman.ArmorPenetration, 0);
	TestEqual(TEXT("Man-at-arms: ranged armour 4 (the numbers below depend on it)"), ManAtArms.RangedArmor, 4);

	// The effect on the health of a Man-at-arms (155, ranged armour 4 -> 2): 40 - 2 = 38 a shot, landed by the real rule.
	const auto Shot = [](const FHOLUnitTypeConstants& From, const FHOLUnitTypeConstants& To, float& Health)
	{
		const float Damage = HOLCombat::GetDamage(From, To);
		HOLCombat::ResolveArrow(true, Health, Damage);
		return Damage;
	};
	float Health = static_cast<float>(ManAtArms.MaxHealth);
	TestEqual(TEXT("one shot on a Man-at-arms: 38"), Shot(Arquebusier, ManAtArms, Health), 38.f);
	TestEqual(TEXT("its health: 155 - 38 = 117"), Health, 117.f);
	FHOLUnitTypeConstants NoPenetration = Arquebusier;
	NoPenetration.ArmorPenetration = 0;
	Health = static_cast<float>(ManAtArms.MaxHealth);
	TestEqual(TEXT("same shot without penetration: 36 (the penetration is worth 2)"), Shot(NoPenetration, ManAtArms, Health), 36.f);
	TestEqual(TEXT("its health: 155 - 36 = 119"), Health, 119.f);
	// Against no armour the penetration changes nothing.
	Health = static_cast<float>(Spearman.MaxHealth);
	TestEqual(TEXT("a Spearman (ranged armour 0) takes 40 either way"), Shot(Arquebusier, Spearman, Health), 40.f);
	TestEqual(TEXT("without the penetration too"), HOLCombat::GetDamage(NoPenetration, Spearman), 40.f);
	TestEqual(TEXT("a Spearman's health: 80 - 40"), Health, 40.f);

	// Other penetrations: 100 % takes all the armour, 25 % takes a quarter (4 -> 3), 0 % none.
	FHOLUnitTypeConstants Probe = Arquebusier;
	Probe.ArmorPenetration = 100;
	TestEqual(TEXT("100 %: the whole armour ignored, 40"), HOLCombat::GetDamage(Probe, ManAtArms), 40.f);
	Probe.ArmorPenetration = 25;
	TestEqual(TEXT("25 %: armour 4 -> 3, 37"), HOLCombat::GetDamage(Probe, ManAtArms), 37.f);
	// The hit stays 1 at least; the penetration cannot raise it above the attack alone.
	Probe.Attack = 1;
	Probe.ArmorPenetration = 50;
	TestEqual(TEXT("a weak hit (1) on armour 4 -> 2: still 1"), HOLCombat::GetDamage(Probe, ManAtArms), 1.f);
	Probe.Attack = 3;
	TestEqual(TEXT("3 - 2 = 1"), HOLCombat::GetDamage(Probe, ManAtArms), 1.f);
	Probe.Attack = 5;
	TestEqual(TEXT("5 - 2 = 3 (without it 1)"), HOLCombat::GetDamage(Probe, ManAtArms), 3.f);
	// Against a hero the troop factor 0.3 comes AFTER the armour (penetration, then the subtraction, then x 0.3).
	FHOLUnitTypeConstants HeroLike = ManAtArms;
	HeroLike.ArmorCategoryMask |= HOLArmorCategoryBit(EHOLArmorCategory::Hero);
	TestEqual(TEXT("on a hero: (40 - 2) x 0.3"), HOLCombat::GetDamage(Arquebusier, HeroLike), 38.f * HOLCombat::HeroTroopDamageFactor);
	// The armour a talent adds (T4) is cut by the penetration too: (4 + 2) -> 3 -> 37. The attack percent of a technology does not
	// touch it: 80 - 2 = 78. The Forge percent comes off the hit after the armour: 38 x 0.9.
	TestEqual(TEXT("talent armour +2: 6 -> 3, 37"), HOLCombat::GetDamage(Arquebusier, ManAtArms, 1, 2), 37.f);
	TestEqual(TEXT("technology attack +100 %: 80 - 2"), HOLCombat::GetDamage(Arquebusier, ManAtArms, 1, 0, 100), 78.f);
	TestEqual(TEXT("Forge armour 10 %: 38 x 0.9"), HOLCombat::GetDamage(Arquebusier, ManAtArms, 1, 0, 0, 10), 38.f * 0.9f);
	// The penetration is not added to itself: one hit, the same damage each time.
	TestEqual(TEXT("a second shot does the same"), HOLCombat::GetDamage(Arquebusier, ManAtArms), HOLCombat::GetDamage(Arquebusier, ManAtArms));

	// Against a building (Q2 = B): the penetration does not count, the hit is the table's building attack on the full armour.
	TestTrue(TEXT("Arquebusier's building attack: ranged, 40, 4 s, its reach"), Arquebusier.BuildingAttackType == EHOLAttackType::Ranged
		&& Arquebusier.BuildingAttack == 40 && FMath::IsNearlyEqual(Arquebusier.BuildingAttackInterval, 4.f)
		&& FMath::IsNearlyEqual(Arquebusier.BuildingAttackRange, Arquebusier.AttackRange));
	const FHOLBuildingTypeRow* House = UHOLBuildingSettings::FindType(HOLBuildingTypeNames::House);
	if (TestNotNull(TEXT("House in the building type table"), House))
	{
		TestEqual(TEXT("a shot on a building: its full ranged armour, whatever the penetration"),
			HOLConstruction::GetBuildingDamage(Arquebusier.BuildingAttack, Arquebusier.BuildingAttackType, House->RangedArmor),
			HOLConstruction::GetBuildingDamage(NoPenetration.BuildingAttack, NoPenetration.BuildingAttackType, House->RangedArmor));
		TestEqual(TEXT("40 - the House's ranged armour, 1 at least"), HOLConstruction::GetBuildingDamage(Arquebusier.BuildingAttack,
			Arquebusier.BuildingAttackType, House->RangedArmor), FMath::Max(40 - House->RangedArmor, 1));
	}

	// The row: the Archery range, tier 3, 60 food + 80 gold, 25 s, population 1.
	const UDataTable* UnitTypes = GetDefault<UHOLSimulationSettings>()->UnitTypesTable.LoadSynchronous();
	const FHOLUnitTypeRow* Row = UnitTypes ? UnitTypes->FindRow<FHOLUnitTypeRow>(TEXT("Arquebusier"), TEXT("Combat test")) : nullptr;
	if (TestNotNull(TEXT("Arquebusier row"), Row))
	{
		TestTrue(TEXT("Arquebusier: 60 food + 80 gold"), Row->Cost.Food == 60 && Row->Cost.Wood == 0 && Row->Cost.Stone == 0 && Row->Cost.Gold == 80);
		TestEqual(TEXT("Arquebusier: 25 s"), Row->BuildTime, 25.f);
		TestEqual(TEXT("Arquebusier: population 1"), Row->Population, 1);
		TestEqual(TEXT("Arquebusier: opens at tier 3"), Row->MinTier, 3);
		TestEqual(TEXT("Arquebusier: row penetration 50"), Row->ArmorPenetration, 50);
	}
	const FHOLBuildingTypeRow* Range = UHOLBuildingSettings::FindType(HOLBuildingTypeNames::ArcheryRange);
	if (TestNotNull(TEXT("Archery range"), Range))
	{
		TestTrue(TEXT("the Archery range produces the Arquebusier"), Range->Produces.Contains(FName(TEXT("Arquebusier"))));
	}
	(void)Tile;
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatRangeTest, "HeroesOfLiberty.Combat.Range", UE::HeroesOfLiberty::Tests::Combat::Flags)

bool FHOLCombatRangeTest::RunTest(const FString& Parameters)
{
	const FVector2D Origin(0., 0.);
	TestEqual(TEXT("edge distance: 200 - 60 - 60"), HOLCombat::GetEdgeDistance(Origin, 60.f, FVector2D(200., 0.), 60.f), 80., 1e-9);
	TestTrue(TEXT("reach 50: edges 50 apart, in"), HOLCombat::IsInRange(Origin, 60.f, FVector2D(170., 0.), 60.f, 50.f));
	TestFalse(TEXT("reach 50: edges 50.1 apart, out"), HOLCombat::IsInRange(Origin, 60.f, FVector2D(170.1, 0.), 60.f, 50.f));
	TestTrue(TEXT("pushed into each other: in"), HOLCombat::IsInRange(Origin, 60.f, FVector2D(100., 0.), 60.f, 50.f));
	TestTrue(TEXT("diagonal: in"), HOLCombat::IsInRange(Origin, 60.f, FVector2D(120., 120.), 60.f, 50.f));
	TestFalse(TEXT("diagonal: out"), HOLCombat::IsInRange(Origin, 60.f, FVector2D(121., 121.), 60.f, 50.f));
	TestTrue(TEXT("larger body reached from further"), HOLCombat::IsInRange(Origin, 60.f, FVector2D(400., 0.), 300.f, 50.f));
	TestTrue(TEXT("Archer: 15 m edge to edge"), HOLCombat::IsInRange(Origin, 52.f, FVector2D(1612., 0.), 60.f, 1500.f));
	TestFalse(TEXT("Archer: beyond 15 m"), HOLCombat::IsInRange(Origin, 52.f, FVector2D(1613., 0.), 60.f, 1500.f));
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatPushTest, "HeroesOfLiberty.Combat.Push", UE::HeroesOfLiberty::Tests::Combat::Flags)

bool FHOLCombatPushTest::RunTest(const FString& Parameters)
{
	// The user's trial of J7b: two enemies never push each other back; one player's units keep the soft push (D292).
	for (const bool bWalkingA : { false, true })
	{
		for (const bool bWalkingB : { false, true })
		{
			TestEqual(*FString::Printf(TEXT("allies (walking %d, %d): half each"), bWalkingA, bWalkingB), HOLCombat::GetOverlapShare(false, bWalkingA, bWalkingB), 0.5);
		}
	}
	TestEqual(TEXT("walker against a standing enemy: it takes it all"), HOLCombat::GetOverlapShare(true, true, false), 1.);
	TestEqual(TEXT("pushed by its own side into a standing enemy: it takes it all"), HOLCombat::GetOverlapShare(true, false, false), 1.);
	TestEqual(TEXT("an enemy walker against a standing unit: the walker takes it all"), HOLCombat::GetOverlapShare(true, false, true), 0.);
	TestEqual(TEXT("two enemies walking into each other: half each"), HOLCombat::GetOverlapShare(true, true, true), 0.5);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatRankSlideTest, "HeroesOfLiberty.Combat.RankSlide", UE::HeroesOfLiberty::Tests::Combat::Flags)

// D577 (the user's rule after the `surplus` trial): the rank does not stand like a statue. A soldier walking to fight, pressing on
// a friend that strikes, slides it along its enemy (never in, never out of the fight, only while a place is left around the
// enemy) so that the half places beside it become one; the real separation processor on the real unit table. Case A: an enemy E
// at the origin, a striker F touching it with a half place (60 cm) between F and its neighbour G; a walking friend R overlaps F
// from behind and beside. Before (hol.Combat.RankSlide 0) F is a wall; after, F slides toward G. Case B: F at the edge of its
// reach, any slide would take it out of the fight: it stays. Case C: six bodies round E, no place left: nobody slides.
bool FHOLCombatRankSlideTest::RunTest(const FString& Parameters)
{
	IConsoleVariable* Slide = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Combat.RankSlide"));
	if (!TestNotNull(TEXT("hol.Combat.RankSlide"), Slide))
	{
		return false;
	}
	const int32 FormerSlide = Slide->GetInt();

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
	if (TestNotNull(TEXT("units"), Units) && TestNotNull(TEXT("simulation"), Simulation) && TestNotNull(TEXT("entities"), EntitySubsystem))
	{
		TSharedPtr<FMassEntityManager> EntityManager = EntitySubsystem->GetMutableEntityManager().AsShared();
		UHOLUnitSeparationProcessor* Separation = NewObject<UHOLUnitSeparationProcessor>(Simulation);
		Separation->CallInitialize(Simulation, EntityManager.ToSharedRef());
		const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
		const auto Place = [Units](const int32 Owner, const FVector2D& Location)
		{
			TArray<uint32> Before;
			Units->GetAllUnitIds(Before);
			FHOLUnitSpawnRequest Request;
			Request.TypeName = FName(TEXT("ManAtArms"));
			Request.Count = 1;
			Request.OwnerPlayer = static_cast<uint8>(Owner);
			Request.Center = FVector(Location.X, Location.Y, 0.0);
			Units->RequestUnits(Request);
			Units->ServeBirthRequests();
			TArray<uint32> After;
			Units->GetAllUnitIds(After);
			uint32 Born = 0;
			for (const uint32 Id : After)
			{
				Born = Before.Contains(Id) ? Born : Id;
			}
			return Born;
		};
		// Fighting: its target, striking (a striker, of the front) or walking to it (Move action, approaching).
		const auto Fight = [Units, &EntityManager, World](const uint32 Id, const uint32 Target, const bool bWalking)
		{
			const FMassEntityHandle Entity = Units->FindEntity(Id);
			FHOLCombatFragment* Combat = EntityManager->GetFragmentDataPtr<FHOLCombatFragment>(Entity);
			if (!Combat)
			{
				return;
			}
			Combat->Target = Units->FindEntity(Target);
			Combat->bAttacking = !bWalking;
			Combat->bApproaching = bWalking;
			if (bWalking)
			{
				EntityManager->GetFragmentDataPtr<FMassMoveTargetFragment>(Entity)->CreateNewAction(EMassMovementAction::Move, *World);
			}
		};
		const auto Where = [Units](const uint32 Id)
		{
			FHOLUnitView View;
			Units->GetUnitView(Id, View);
			return FVector2D(View.Location.X, View.Location.Y);
		};
		const auto Run = [&]
		{
			FMassProcessingContext ProcessingContext(EntityManager, StepSeconds);
			UE::Mass::Executor::Run(*Separation, ProcessingContext);
		};
		struct FCase
		{
			uint32 Foe = 0, Front = 0, Next = 0, Rear = 0;
		};
		// Bodies of 60 cm radius, a striker 125 cm from the foe's centre (5 cm of gap, within the contact gap of 10).
		const auto Build = [&](const FVector2D& Origin, const double FrontDistance, const bool bNext)
		{
			FCase Case;
			Case.Foe = Place(1, Origin);
			Case.Front = Place(0, Origin + FVector2D(FrontDistance, 0.0));
			// 91.5 degrees on: 180 cm between the two centres, a half place (60 cm) between the bodies.
			Case.Next = bNext ? Place(0, Origin + FVector2D(-3.3, 124.9)) : 0u;
			Case.Rear = Place(0, Origin + FVector2D(200.0, -75.0));
			Fight(Case.Foe, Case.Front, false);
			Fight(Case.Front, Case.Foe, false);
			if (Case.Next != 0)
			{
				Fight(Case.Next, Case.Foe, false);
			}
			Fight(Case.Rear, Case.Foe, true);
			return Case;
		};

		// Before: the front is a wall (hol.Combat.RankSlide 0).
		Slide->Set(0, ECVF_SetByCode);
		const FVector2D OriginOld(0.0, 0.0);
		const FCase Old = Build(OriginOld, 125.0, true);
		if (TestTrue(TEXT("the units of the old case born"), Old.Foe != 0 && Old.Front != 0 && Old.Next != 0 && Old.Rear != 0))
		{
			Run();
			TestTrue(TEXT("before (RankSlide 0): the striker is a wall, it does not move along its enemy"), FMath::Abs(Where(Old.Front).Y - OriginOld.Y) < 0.01);
		}

		// After.
		Slide->Set(1, ECVF_SetByCode);
		const FVector2D OriginA(0.0, 30000.0);
		const FCase A = Build(OriginA, 125.0, true);
		const FVector2D OriginB(30000.0, 30000.0);
		const FCase B = Build(OriginB, 129.9, false);
		const FVector2D OriginC(0.0, 60000.0);
		FCase C = Build(OriginC, 125.0, false);
		TArray<uint32> Ring;
		for (const double Degrees : { 60.0, 120.0, 180.0, 240.0, 300.0 })
		{
			const double Radians = FMath::DegreesToRadians(Degrees);
			const uint32 Id = Place(0, OriginC + FVector2D(125.0 * FMath::Cos(Radians), 125.0 * FMath::Sin(Radians)));
			Fight(Id, C.Foe, false);
			Ring.Add(Id);
		}
		if (TestTrue(TEXT("the units of the cases A, B and C born"), A.Foe != 0 && A.Front != 0 && A.Next != 0 && A.Rear != 0 && B.Front != 0 && B.Rear != 0 && C.Front != 0 && C.Rear != 0 && !Ring.Contains(0u)))
		{
			Run();
			const FVector2D Front = Where(A.Front);
			TestTrue(*FString::Printf(TEXT("A: the striker slides toward its neighbour (y %.1f)"), Front.Y - OriginA.Y), Front.Y - OriginA.Y > 1.0);
			TestTrue(TEXT("A: it still touches its enemy (centres 130 cm apart at most)"), FVector2D::Distance(Front, Where(A.Foe)) <= 130.0 + 0.01);
			TestTrue(TEXT("A: the enemy is not moved"), FVector2D::Distance(Where(A.Foe), OriginA) < 0.01);
			TestTrue(TEXT("A: the two friends are parted"), FVector2D::Distance(Front, Where(A.Rear)) >= 119.5);
			TestTrue(TEXT("A: the pusher does not take the striker's place (no nearer the enemy than before)"), FVector2D::Distance(Where(A.Rear), Where(A.Foe)) >= FVector2D::Distance(OriginA + FVector2D(200.0, -75.0), OriginA) - 0.01);
			TestTrue(TEXT("B: a slide would take the striker out of the fight: it stays"), FMath::Abs(Where(B.Front).Y - OriginB.Y) < 0.01);
			TestTrue(TEXT("B: the friends are parted anyway (the pusher took it all)"), FVector2D::Distance(Where(B.Front), Where(B.Rear)) >= 119.5);
			TestTrue(TEXT("C: six bodies round the enemy, no place left: the striker stays"), FMath::Abs(Where(C.Front).Y - OriginC.Y) < 0.01);
		}
	}
	Slide->Set(FormerSlide, ECVF_SetByCode);
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatTargetTest, "HeroesOfLiberty.Combat.Target", UE::HeroesOfLiberty::Tests::Combat::Flags)

bool FHOLCombatTargetTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Combat;
	using HOLCombat::ESeekMode;
	using HOLCombat::FCandidate;

	// Search radius.
	TestEqual(TEXT("search: aggression radius"), HOLCombat::GetSearchRadius(Soldier()), 1200.f);
	TestEqual(TEXT("search: none without aggression"), HOLCombat::GetSearchRadius(Soldier(ESeekMode::Auto, 0.f)), 0.f);
	TestEqual(TEXT("search: attack-move gives 16 m"), HOLCombat::GetSearchRadius(Soldier(ESeekMode::AttackMove, 0.f)), HOLCombat::AttackMoveRadius);
	TestEqual(TEXT("search: hold, the reach only"), HOLCombat::GetSearchRadius(Soldier(ESeekMode::Hold)), 50.f);

	TestEqual(TEXT("nobody: none"), Chosen(Soldier(), {}), uint64(0));
	TestEqual(TEXT("nearest edge to edge"), Chosen(Soldier(), { Enemy(1, 400.), Enemy(2, 300.) }), uint64(2));
	{
		TArray<FCandidate> Set = { Enemy(1, 160.), Enemy(2, 250.) };
		Set[1].bAttacksMe = true;
		TestEqual(TEXT("in reach before one attacking me out of reach"), Chosen(Soldier(), Set), uint64(1));
		Set[0].Position = FVector2D(300., 0.);
		Set[1].Position = FVector2D(600., 0.);
		TestEqual(TEXT("out of reach: one attacking me before a nearer one"), Chosen(Soldier(), Set), uint64(2));
	}
	{
		// Tie-break: same edge distance, smallest id, in any order.
		const TArray<FCandidate> Set = { Enemy(7, 300.), Enemy(3, -300.), Enemy(5, 0., 300.) };
		const TArray<FCandidate> Reversed = { Set[2], Set[1], Set[0] };
		TestEqual(TEXT("tie: smallest id"), Chosen(Soldier(), Set), uint64(3));
		TestEqual(TEXT("tie: same in reverse order"), Chosen(Soldier(), Reversed), uint64(3));
	}
	{
		// Aggression radius: 1380 cm edge to edge is beyond 12 m, unless it attacks me (riposte).
		TArray<FCandidate> Set = { Enemy(1, 1500.) };
		TestEqual(TEXT("beyond the aggression radius: none"), Chosen(Soldier(), Set), uint64(0));
		Set[0].bAttacksMe = true;
		TestEqual(TEXT("beyond, but attacking me: riposte"), Chosen(Soldier(), Set), uint64(1));
		Set[0].Position = FVector2D(150., 0.);
		TestEqual(TEXT("Peasant (no aggression): even attacked, none"), Chosen(Soldier(ESeekMode::Auto, 0.f), Set), uint64(0));
		TestEqual(TEXT("Peasant on an attack-move: takes it on"), Chosen(Soldier(ESeekMode::AttackMove, 0.f), Set), uint64(1));
	}
	{
		// Hold position: in reach only, never a chase, even when attacked from further.
		TArray<FCandidate> Set = { Enemy(1, 300.) };
		Set[0].bAttacksMe = true;
		TestEqual(TEXT("hold: out of reach, attacking me, none"), Chosen(Soldier(ESeekMode::Hold), Set), uint64(0));
		Set.Add(Enemy(2, 165.));
		TestEqual(TEXT("hold: the one in reach"), Chosen(Soldier(ESeekMode::Hold), Set), uint64(2));
		TestEqual(TEXT("hold: Peasant hits back in reach"), Chosen(Soldier(ESeekMode::Hold, 0.f), Set), uint64(2));
	}
	{
		// The current target in reach is kept; out of reach, the choice is made again.
		TArray<FCandidate> Set = { Enemy(1, 130.), Enemy(2, 165.) };
		Set[1].bIsCurrentTarget = true;
		TestEqual(TEXT("current target in reach: kept"), Chosen(Soldier(), Set), uint64(2));
		Set[1].Position = FVector2D(400., 0.);
		TestEqual(TEXT("current target out of reach: the one in reach"), Chosen(Soldier(), Set), uint64(1));
	}
	{
		// A unit before a building (hook), even a building in reach.
		TArray<FCandidate> Set = { Enemy(1, 150.), Enemy(2, 600.) };
		Set[0].bIsBuilding = true;
		TestEqual(TEXT("unit before building"), Chosen(Soldier(), Set), uint64(2));
		Set.RemoveAt(1);
		TestEqual(TEXT("a building alone is taken on"), Chosen(Soldier(), Set), uint64(1));
	}
	{
		// Spreading: out of reach, a crowded enemy comes after a free one further away; in reach, never passed over.
		TArray<FCandidate> Set = { Enemy(1, 300.), Enemy(2, 500.) };
		Set[0].AttackerCount = HOLCombat::MaxAttackers;
		TestEqual(TEXT("spreading: the free one"), Chosen(Soldier(), Set), uint64(2));
		Set[0].AttackerCount = HOLCombat::MaxAttackers - 1;
		TestEqual(TEXT("spreading: room left, the nearest"), Chosen(Soldier(), Set), uint64(1));
		Set[0].AttackerCount = HOLCombat::MaxAttackers + 2;
		Set[0].Position = FVector2D(160., 0.);
		TestEqual(TEXT("spreading: crowded but in reach, taken"), Chosen(Soldier(), Set), uint64(1));
	}
	{
		// Determinism: 40 enemies (ties included), shuffled 20 times, always the same one.
		FRandomStream Random(7);
		TArray<FCandidate> Set;
		for (int32 Index = 0; Index < 40; ++Index)
		{
			FCandidate Candidate = Enemy(100 + Index, 200. + 100. * Random.RandRange(0, 9), 100. * Random.RandRange(-5, 5));
			Candidate.bAttacksMe = Random.RandRange(0, 3) == 0;
			Candidate.AttackerCount = Random.RandRange(0, 8);
			Set.Add(Candidate);
		}
		const uint64 First = Chosen(Soldier(), Set);
		TestTrue(TEXT("determinism: one is chosen"), First != 0);
		bool bSame = true;
		for (int32 Shuffle = 0; Shuffle < 20; ++Shuffle)
		{
			for (int32 Index = Set.Num() - 1; Index > 0; --Index)
			{
				Set.Swap(Index, Random.RandRange(0, Index));
			}
			bSame &= Chosen(Soldier(), Set) == First;
		}
		TestTrue(TEXT("determinism: same choice in any order"), bSame);
	}
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatArrowTest, "HeroesOfLiberty.Combat.Arrow", UE::HeroesOfLiberty::Tests::Combat::Flags)

// J7c.2 checks (J7c-Q1 to Q4, Q6): the flight of an arrow by the distance, its landing, a shooter's target.
bool FHOLCombatArrowTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Combat;
	FHOLUnitTypeConstants Archer;
	FHOLUnitTypeConstants Spearman;
	if (!GetType(*this, TEXT("Archer"), Archer) || !GetType(*this, TEXT("Spearman"), Spearman))
	{
		return false;
	}
	// Shooters: the Archer's 20 m, not a melee's reach.
	TestTrue(TEXT("the Archer shoots"), HOLCombat::IsRangedAttack(Archer.AttackRange));
	TestFalse(TEXT("the Spearman does not"), HOLCombat::IsRangedAttack(Spearman.AttackRange));
	TestEqual(TEXT("default arrow speed 37.5 m/s (D345 trial)"), HOLCombat::DefaultArrowSpeed, 3750.f);

	// The flight: centre-to-centre distance over the speed (a round 25 m/s here): 15 m in 600 ms, 5 m in 200 ms, 0 at point-blank.
	const float Speed = 2500.f;
	TestEqual(TEXT("15 m in 600 ms"), HOLCombat::GetArrowFlightMilliseconds(FVector2D(0, 0), FVector2D(1500, 0), Speed), 600);
	TestEqual(TEXT("5 m (3, 4) in 200 ms"), HOLCombat::GetArrowFlightMilliseconds(FVector2D(100, 100), FVector2D(400, 500), Speed), 200);
	TestEqual(TEXT("point-blank in 0 ms"), HOLCombat::GetArrowFlightMilliseconds(FVector2D(0, 0), FVector2D(0, 0), Speed), 0);
	TestEqual(TEXT("twice the speed, half the flight"), HOLCombat::GetArrowFlightMilliseconds(FVector2D(0, 0), FVector2D(1500, 0), 2.f * Speed), 300);

	// The landing step: the flight in whole steps rounded up, 1 at least (never in the release's own step).
	TestEqual(TEXT("600 ms = 12 steps of 50 ms"), HOLCombat::GetArrowFlightSteps(600, 50), 12);
	TestEqual(TEXT("601 ms = 13 steps"), HOLCombat::GetArrowFlightSteps(601, 50), 13);
	TestEqual(TEXT("0 ms = 1 step"), HOLCombat::GetArrowFlightSteps(0, 50), 1);
	TestEqual(TEXT("10 ms = 1 step"), HOLCombat::GetArrowFlightSteps(10, 50), 1);
	const int32 Step = StepMs();
	TestEqual(TEXT("an Archer's full-reach shot at the table's step"), HOLCombat::GetArrowFlightSteps(HOLCombat::GetArrowFlightMilliseconds(FVector2D(0, 0),
		FVector2D(Archer.AttackRange + Archer.Radius + Spearman.Radius, 0), Speed), Step), FMath::DivideAndRoundUp(FMath::RoundToInt32((Archer.AttackRange + Archer.Radius + Spearman.Radius) * 1000.f / Speed), Step));

	// The landing: always hits a standing target (no dodge, J7c-Q1); lost on a dead or gone one (J7c-Q2).
	const float Damage = HOLCombat::GetDamage(Archer, Spearman);
	float Health = static_cast<float>(Spearman.MaxHealth);
	TestEqual(TEXT("hits a standing target"), HOLCombat::ResolveArrow(true, Health, Damage), HOLCombat::EArrowOutcome::Hit);
	TestEqual(TEXT("its damage off the health"), Health, static_cast<float>(Spearman.MaxHealth) - Damage);
	Health = Damage;
	TestEqual(TEXT("kills a target at its damage"), HOLCombat::ResolveArrow(true, Health, Damage), HOLCombat::EArrowOutcome::Kill);
	TestTrue(TEXT("at 0 or less"), Health <= 0);
	float Dead = 0.f;
	TestEqual(TEXT("lost on a target already at 0 (died in flight)"), HOLCombat::ResolveArrow(true, Dead, Damage), HOLCombat::EArrowOutcome::Lost);
	TestEqual(TEXT("no damage on it"), Dead, 0.f);
	float Gone = 40.f;
	TestEqual(TEXT("lost on a target gone (destroyed)"), HOLCombat::ResolveArrow(false, Gone, Damage), HOLCombat::EArrowOutcome::Lost);
	TestEqual(TEXT("its health untouched"), Gone, 40.f);

	// The target of a shooter (J7c-Q6): no spreading, the nearest even crowded, the current one kept while in reach.
	HOLCombat::FSeeker Shooter;
	Shooter.Radius = Archer.Radius;
	Shooter.AttackRange = Archer.AttackRange;
	Shooter.AggressionRadius = Archer.AggressionRadius;
	Shooter.bRanged = true;
	{
		// Out of reach both (edges 20.2 and 20.9 m: beyond the 20 m reach, within the 21.33 m aggression): a melee seeker spreads, a shooter does not.
		HOLCombat::FCandidate Near = Enemy(1, 2130.);
		Near.AttackerCount = HOLCombat::MaxAttackers;
		const HOLCombat::FCandidate Far = Enemy(2, 2200.);
		const HOLCombat::FCandidate Pair[] = { Near, Far };
		HOLCombat::FSeeker Melee = Shooter;
		Melee.bRanged = false;
		TestEqual(TEXT("a melee seeker passes the crowded nearest over"), Chosen(Melee, Pair), uint64(2));
		TestEqual(TEXT("a shooter takes the nearest, crowded or not"), Chosen(Shooter, Pair), uint64(1));
	}
	{
		// Its current target at 14 m kept while in reach, a nearer one at 3 m notwithstanding.
		HOLCombat::FCandidate Current = Enemy(5, 1400.);
		Current.bIsCurrentTarget = true;
		const HOLCombat::FCandidate Nearer = Enemy(6, 300.);
		const HOLCombat::FCandidate Pair[] = { Nearer, Current };
		TestEqual(TEXT("current target kept while in reach"), Chosen(Shooter, Pair), uint64(5));
		// Out of reach (22 m, edge 20.9 m): the nearest again.
		Current.Position = FVector2D(2200., 0.);
		const HOLCombat::FCandidate Away[] = { Nearer, Current };
		TestEqual(TEXT("out of reach: the nearest"), Chosen(Shooter, Away), uint64(6));
	}
	return true;
}

// D345.2b: units attack buildings. A unit before a building; a building only with no enemy unit (the processor asks
// ChooseBuilding only then); the Peasant never at rest; reach measured to the body's box; the table's building attacks.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatBuildingAttackTest, "HeroesOfLiberty.Combat.BuildingAttack", UE::HeroesOfLiberty::Tests::Combat::Flags)

bool FHOLCombatBuildingAttackTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Combat;
	FHOLUnitTypeConstants Peasant, Spearman, ManAtArms, Archer, Light;
	if (!GetType(*this, TEXT("Peasant"), Peasant) || !GetType(*this, TEXT("Spearman"), Spearman) || !GetType(*this, TEXT("ManAtArms"), ManAtArms)
		|| !GetType(*this, TEXT("Archer"), Archer) || !GetType(*this, TEXT("LightInfantry"), Light))
	{
		return false;
	}
	// The table's columns.
	TestEqual(TEXT("Peasant building attack"), Peasant.BuildingAttack, 10);
	TestEqual(TEXT("Spearman building attack"), Spearman.BuildingAttack, 20);
	TestEqual(TEXT("Man-at-arms building attack"), ManAtArms.BuildingAttack, 20);
	TestEqual(TEXT("Archer building attack"), Archer.BuildingAttack, 5);
	TestTrue(TEXT("Archer's building attack is ranged"), HOLCombat::IsBuildingShot(Archer) && !HOLCombat::IsBuildingShot(Spearman));
	TestTrue(TEXT("Spearman's building attack is melee, 1 tile"), Spearman.BuildingAttackType == EHOLAttackType::Melee && FMath::IsNearlyEqual(Spearman.BuildingAttackRange, 400.f));
	TestEqual(TEXT("Light infantry (stress tests) never attacks a building"), Light.BuildingAttack, 0);
	TestEqual(TEXT("An Archer's arrow does 1 to a building (ranged armour 40)"), HOLConstruction::GetBuildingDamage(Archer.BuildingAttack, Archer.BuildingAttackType, 40), 1);
	TestEqual(TEXT("A Spearman's blow does 20 to a building"), HOLConstruction::GetBuildingDamage(Spearman.BuildingAttack, Spearman.BuildingAttackType, 40), 20);

	// A unit before a building, whatever the order and the distance.
	HOLCombat::FSeeker Seeker;
	Seeker.Radius = Spearman.Radius;
	Seeker.AttackRange = Spearman.AttackRange;
	Seeker.AggressionRadius = Spearman.AggressionRadius;
	TArray<HOLCombat::FCandidate> Candidates;
	HOLCombat::FCandidate& Building = Candidates.AddDefaulted_GetRef();
	Building.Id = 1;
	Building.Position = FVector2D(100.0, 0.0);
	Building.bIsBuilding = true;
	HOLCombat::FCandidate& Unit = Candidates.AddDefaulted_GetRef();
	Unit.Id = 2;
	Unit.Position = FVector2D(1200.0, 0.0);
	TestEqual(TEXT("An enemy unit is taken before a building"), HOLCombat::ChooseTarget(Seeker, Candidates), 1);

	// An Archer shooting a building (trial 5): an enemy unit within its aggression, even beyond its reach, is taken (it
	// drops the building); one beyond its aggression is not. Edge to edge: 21 m within 21.33 m, 22 m beyond.
	HOLCombat::FSeeker ArcherSeeker;
	ArcherSeeker.Radius = Archer.Radius;
	ArcherSeeker.AttackRange = Archer.AttackRange;
	ArcherSeeker.AggressionRadius = Archer.AggressionRadius;
	ArcherSeeker.bRanged = HOLCombat::IsRangedAttack(Archer.AttackRange);
	TArray<HOLCombat::FCandidate> ArcherCandidates;
	HOLCombat::FCandidate& Near = ArcherCandidates.AddDefaulted_GetRef();
	Near.Id = 3;
	Near.Radius = Spearman.Radius;
	Near.Position = FVector2D(static_cast<double>(Archer.Radius) + Spearman.Radius + 2100.0, 0.0);
	TestEqual(TEXT("An Archer takes an enemy 21 m away, beyond its reach, within its aggression"), HOLCombat::ChooseTarget(ArcherSeeker, ArcherCandidates), 0);
	Near.Position.X += 100.0;
	TestEqual(TEXT("An Archer takes no enemy 22 m away, beyond its aggression"), HOLCombat::ChooseTarget(ArcherSeeker, ArcherCandidates), INDEX_NONE);
	// D345: that search runs for a building taken on by itself, at rest or on an attack-move (it drops it for the enemy 21 m
	// away); never for an ordered one (a right click, Shift or not): struck until it falls. An ordered unit target as before.
	TestTrue(TEXT("Its own building, at rest: it looks for enemy units (drops it)"), HOLCombat::MaySeek(false, false, false, false));
	TestTrue(TEXT("Its own building, on an attack-move: it looks for enemy units (drops it)"), HOLCombat::MaySeek(true, true, false, false));
	TestFalse(TEXT("An ordered building: no enemy unit taken on (never dropped)"), HOLCombat::MaySeek(false, false, false, true));
	TestFalse(TEXT("An ordered unit target: none taken on either"), HOLCombat::MaySeek(false, false, true, false));
	TestFalse(TEXT("A plain walk: none taken on"), HOLCombat::MaySeek(true, false, false, false));
	// Q5 = C (hol.Combat.WalkRiposteSteps): a walk that no longer progresses ripostes; an ordered target or building still shields
	TestTrue(TEXT("A walk that made no headway for 10 steps: it takes the enemy that strikes it on"), HOLCombat::MaySeek(true, false, false, false, HOLCombat::IsWalkStalled(10, 10)));
	TestFalse(TEXT("A walk 9 steps without headway: still a plain walk"), HOLCombat::MaySeek(true, false, false, false, HOLCombat::IsWalkStalled(9, 10)));
	TestFalse(TEXT("The rule off (0): never stalled"), HOLCombat::IsWalkStalled(1000, 0));
	TestFalse(TEXT("A stalled walk to an ordered unit target: still none taken on"), HOLCombat::MaySeek(true, false, true, false, true));
	TestFalse(TEXT("A stalled walk to an ordered building: still none taken on"), HOLCombat::MaySeek(true, false, false, true, true));

	// Search radii: at rest the aggression, the Peasant none; attack-move; hold its reach.
	TestTrue(TEXT("A Spearman at rest looks for buildings within its aggression"), FMath::IsNearlyEqual(HOLCombat::GetBuildingSearchRadius(Seeker, Spearman), Spearman.AggressionRadius));
	HOLCombat::FSeeker PeasantSeeker;
	PeasantSeeker.AggressionRadius = Peasant.AggressionRadius;
	TestEqual(TEXT("A Peasant at rest never takes on a building"), HOLCombat::GetBuildingSearchRadius(PeasantSeeker, Peasant), 0.f);
	PeasantSeeker.Mode = HOLCombat::ESeekMode::AttackMove;
	TestTrue(TEXT("A Peasant on an attack-move looks within AttackMoveRadius"), FMath::IsNearlyEqual(HOLCombat::GetBuildingSearchRadius(PeasantSeeker, Peasant), HOLCombat::AttackMoveRadius));
	HOLCombat::FSeeker HoldSeeker = Seeker;
	HoldSeeker.Mode = HOLCombat::ESeekMode::Hold;
	TestTrue(TEXT("On hold, only its building reach"), FMath::IsNearlyEqual(HOLCombat::GetBuildingSearchRadius(HoldSeeker, Spearman), Spearman.BuildingAttackRange));
	HOLCombat::FSeeker LightSeeker;
	LightSeeker.AggressionRadius = Light.AggressionRadius;
	TestEqual(TEXT("Light infantry never looks for buildings"), HOLCombat::GetBuildingSearchRadius(LightSeeker, Light), 0.f);

	// Reach to the body's box (D324), edge to edge.
	const FBox2D Box(FVector2D(0.0, 0.0), FVector2D(400.0, 400.0));
	TestTrue(TEXT("Edge distance to the box's side"), FMath::IsNearlyEqual(HOLCombat::GetEdgeDistanceToBox(FVector2D(600.0, 200.0), 60.f, Box), 140.0));
	TestTrue(TEXT("Edge distance to the box's corner"), FMath::IsNearlyEqual(HOLCombat::GetEdgeDistanceToBox(FVector2D(700.0, 800.0), 0.f, Box), 500.0));
	// EtapeDefini O.7 (a crowd, AoE4): in reach within its building reach, walking or not: it strikes as soon as it comes within it.
	TestTrue(TEXT("Walking in, a melee strikes once beside the wall"), HOLCombat::IsBuildingInReach(Spearman, 140.0));
	TestTrue(TEXT("Walking in, it strikes from 3 m too (O.7: no shorter reach on its way)"), HOLCombat::IsBuildingInReach(Spearman, 300.0));
	TestTrue(TEXT("At its tile of reach, it strikes"), HOLCombat::IsBuildingInReach(Spearman, 400.0));
	TestFalse(TEXT("Beyond its tile, never"), HOLCombat::IsBuildingInReach(Spearman, 410.0));
	TestTrue(TEXT("An Archer shoots from 19 m"), HOLCombat::IsBuildingInReach(Archer, 1900.0));

	// The nearest building within the radius, smallest id on a tie.
	TArray<HOLCombat::FBuildingCandidate> Buildings;
	Buildings.Add({ 7, FBox2D(FVector2D(1000.0, 0.0), FVector2D(1400.0, 400.0)) });
	Buildings.Add({ 5, FBox2D(FVector2D(-1400.0, 0.0), FVector2D(-1000.0, 400.0)) });
	Buildings.Add({ 9, FBox2D(FVector2D(0.0, 3000.0), FVector2D(400.0, 3400.0)) });
	TestEqual(TEXT("Nearest building, smallest id on a tie"), HOLCombat::ChooseBuilding(FVector2D(0.0, 200.0), 60.f, 1600.f, Buildings), 1);
	TestEqual(TEXT("None within the radius"), HOLCombat::ChooseBuilding(FVector2D(0.0, 200.0), 60.f, 500.f, Buildings), INDEX_NONE);
	TestEqual(TEXT("No radius, none"), HOLCombat::ChooseBuilding(FVector2D(0.0, 200.0), 60.f, 0.f, Buildings), INDEX_NONE);

	// Q-melee-sur-pierre = A (ELROND-1543): a building whose MeleeDamagePercent is 0 is no target for a melee or hero blow (the
	// stone wall: siege only); the rule says so from the same blow the building takes (GetBuildingDamage), siege and arrows keep it.
	{
		const EHOLAttackType AttackTypes[] = { EHOLAttackType::Melee, EHOLAttackType::Ranged, EHOLAttackType::Siege, EHOLAttackType::Hero };
		const int32 Percents[] = { 0, 1, 50, 100 };
		for (const EHOLAttackType AttackType : AttackTypes)
		{
			for (const int32 Percent : Percents)
			{
				const int32 Dealt = HOLConstruction::GetBuildingDamage(40, AttackType, 0, Percent);
				TestEqual(*FString::Printf(TEXT("IsUnhurtBy agrees with the blow dealt (type %d, %d percent, dealt %d)"), static_cast<int32>(AttackType), Percent, Dealt),
					HOLConstruction::IsUnhurtBy(AttackType, Percent), Dealt <= 0);
			}
		}
		TestTrue(TEXT("A melee blow does nothing to a 0 percent building (stone wall)"), HOLConstruction::IsUnhurtBy(EHOLAttackType::Melee, 0));
		TestTrue(TEXT("A hero blow does nothing to a 0 percent building"), HOLConstruction::IsUnhurtBy(EHOLAttackType::Hero, 0));
		TestFalse(TEXT("A siege blow always hurts the stone wall"), HOLConstruction::IsUnhurtBy(EHOLAttackType::Siege, 0));
		TestTrue(TEXT("An arrow does nothing to a 0 percent building either (D692 (1))"), HOLConstruction::IsUnhurtBy(EHOLAttackType::Ranged, 0));
		TestFalse(TEXT("An arrow still hurts a wooden wall (50 percent)"), HOLConstruction::IsUnhurtBy(EHOLAttackType::Ranged, 50));
		TestFalse(TEXT("A melee blow hurts a wooden wall (50 percent)"), HOLConstruction::IsUnhurtBy(EHOLAttackType::Melee, 50));
		TestFalse(TEXT("A melee blow hurts a building at 100 percent"), HOLConstruction::IsUnhurtBy(EHOLAttackType::Melee, 100));
		TestTrue(TEXT("A negative column reads as 0 (as the damage rule does)"), HOLConstruction::IsUnhurtBy(EHOLAttackType::Melee, -5));
	}

	// The approach point: off the nearest side by its radius and the gap.
	const FVector2D Point = HOLCombat::GetBuildingApproachPoint(FVector2D(1000.0, 200.0), 60.f, Box, 40.0);
	TestTrue(TEXT("Approach point beside the nearest side"), Point.Equals(FVector2D(500.0, 200.0), 0.01));

	// EtapeDefini O.7b loop 3: the free wall point (the crowd's nearer free end), on the box pushed out by 50 + 10 cm.
	const FBox2D Wall(FVector2D(0.0, 0.0), FVector2D(1000.0, 400.0));
	const FVector2D From(500.0, -1000.0);
	const FVector2D Facing(500.0, -60.0);
	TestTrue(TEXT("Free wall point: the facing one when nobody covers it"),
		HOLCombat::GetFreeBuildingWallPoint(From, 50.f, Wall, 10.0, 400.0, {}, {}).Equals(Facing, 0.01));
	// Two strikers on it and just right of it: the nearest free point along the wall is on the left, where the crowd ends.
	const TArray<FVector2D> Crowd = { FVector2D(500.0, -60.0), FVector2D(560.0, -60.0) };
	const TArray<float> CrowdRadii = { 50.f, 50.f };
	TestTrue(TEXT("Free wall point: the nearest one beside the crowd, on its free side"),
		HOLCombat::GetFreeBuildingWallPoint(From, 50.f, Wall, 10.0, 400.0, Crowd, CrowdRadii).Equals(FVector2D(400.0, -60.0), 0.01));
	// Loop 9: a walker near the left corner, its facing point taken, the bottom side's round covered to the right (one wide
	// body), and a striker on the left side's round at (-360, 40), 300 cm off its point (-60, 40): the walker stands beside
	// that column (at no depth in it), yet the striker is within the reach depth (390 cm) and covers it; the first free point
	// is further up the left side, (-60, 140), two radii from that striker's column.
	const TArray<FVector2D> Corner = { FVector2D(40.0, -60.0), FVector2D(600.0, -60.0), FVector2D(-360.0, 40.0) };
	const TArray<float> CornerRadii = { 50.f, 500.f, 50.f };
	TestTrue(TEXT("Free wall point: a striker in a column round the corner, within reach depth, covers its point"),
		HOLCombat::GetFreeBuildingWallPoint(FVector2D(40.0, -1000.0), 50.f, Wall, 10.0, 400.0, Corner, CornerRadii).Equals(FVector2D(-60.0, 140.0), 0.01));
	// O.7b loop 6: a striker in the column ahead of the facing point, off the wall (the crowd's back rows) leaves no slot in
	// reach behind it: the column is full, the walk goes to the next one. One beyond reach (no striker's), or beside the
	// column, does not count.
	const TArray<FVector2D> Column = { FVector2D(500.0, -400.0) };
	TestTrue(TEXT("Free wall point: a striker in the column ahead, off the wall, fills the facing column"),
		HOLCombat::GetFreeBuildingWallPoint(From, 50.f, Wall, 10.0, 400.0, Column, CrowdRadii).Equals(FVector2D(600.0, -60.0), 0.01));
	const TArray<FVector2D> Behind = { FVector2D(500.0, -1200.0) };
	TestTrue(TEXT("Free wall point: a striker beyond reach in the column counts for nothing"),
		HOLCombat::GetFreeBuildingWallPoint(From, 50.f, Wall, 10.0, 400.0, Behind, CrowdRadii).Equals(Facing, 0.01));
	const TArray<FVector2D> Beside = { FVector2D(620.0, -400.0) };
	TestTrue(TEXT("Free wall point: a striker beside the column covers nothing"),
		HOLCombat::GetFreeBuildingWallPoint(From, 50.f, Wall, 10.0, 400.0, Beside, CrowdRadii).Equals(Facing, 0.01));
	// The whole round covered: the facing one.
	const TArray<FVector2D> Everywhere = { FVector2D(500.0, 200.0) };
	const TArray<float> EverywhereRadii = { 5000.f };
	TestTrue(TEXT("Free wall point: the facing one when the whole round is covered"),
		HOLCombat::GetFreeBuildingWallPoint(From, 50.f, Wall, 10.0, 400.0, Everywhere, EverywhereRadii).Equals(Facing, 0.01));
	return true;
}

// L114 (the Spearman that goes round): a melee held behind its line and flanking round the end does not take its own target as the
// "free enemy" met on the way before it is round the end (it ended the flank 0.2 s after it began, walked back to the same blocked
// place, waited, set off again). Seen on the real chain (TMPFLANK trace: free = target after 0.2 s), orbit scenario.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatFlankTakeTest, "HeroesOfLiberty.Combat.FlankTake", EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLCombatFlankTakeTest::RunTest(const FString& Parameters)
{
	// Side -1 (the line's low end, End = -158): at Along -50 it is still behind the end, at Along -300 it is round it.
	TestFalse(TEXT("its own target, not yet round the end: not a free enemy"), HOLCombat::CanFlankTakeEnemy(true, -1, -50.0, -158.0));
	TestTrue(TEXT("its own target, round the end: taken"), HOLCombat::CanFlankTakeEnemy(true, -1, -300.0, -158.0));
	TestTrue(TEXT("another enemy, not yet round the end: taken"), HOLCombat::CanFlankTakeEnemy(false, -1, -50.0, -158.0));
	// Side +1 mirrors it (End = 165).
	TestFalse(TEXT("its own target, side +1, not yet round the end: not a free enemy"), HOLCombat::CanFlankTakeEnemy(true, 1, 80.0, 165.0));
	TestTrue(TEXT("its own target, side +1, round the end: taken"), HOLCombat::CanFlankTakeEnemy(true, 1, 300.0, 165.0));
	// Q-flank-tours = A (the user, 2026-11-02): a unit goes round only if the line's end is within 600 cm; else it waits behind.
	const IConsoleVariable* MaxShift = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Combat.RearFlankMaxShift"));
	TestTrue(TEXT("the flank's cap is 600 cm by default"), MaxShift && FMath::IsNearlyEqual(MaxShift->GetFloat(), 600.f));
	// The tours: nobody with a free place at the end = no going round, whatever the distance; the cap still holds.
	TestFalse(TEXT("no free enemy beyond the end: it waits behind the line"), HOLCombat::ShouldGoRound(false, 200.0, 600.0));
	TestTrue(TEXT("a free enemy beyond the end, the end near: it goes round"), HOLCombat::ShouldGoRound(true, 200.0, 600.0));
	TestFalse(TEXT("a free enemy beyond the end, the end too far: it waits"), HOLCombat::ShouldGoRound(true, 700.0, 600.0));
	TestTrue(TEXT("no cap (0): the distance does not count"), HOLCombat::ShouldGoRound(true, 5000.0, 0.0));
	TestTrue(TEXT("side -1: an enemy 50 cm short of the end, within the 100 cm slack, is beyond it"), HOLCombat::IsBeyondLineEnd(-1, -108.0, -158.0, 100.0));
	TestFalse(TEXT("side +1: an enemy 150 cm short of the end is not"), HOLCombat::IsBeyondLineEnd(1, 15.0, 165.0, 100.0));
	return true;
}

#endif
