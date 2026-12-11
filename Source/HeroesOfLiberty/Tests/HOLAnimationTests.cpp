// Copyright Epic Games, Inc. All Rights Reserved.

#include "Animation/AnimSequence.h"
#include "Art/HOLArtVisual.h"
#include "Animation/AnimSequenceTransformProviderData.h"
#include "Engine/SkinnedAsset.h"
#include "Engine/DataTable.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "MassCommonFragments.h"
#include "MassEntityManager.h"
#include "MassEntitySubsystem.h"
#include "Misc/AutomationTest.h"
#include "Presentation/HOLCorpse.h"
#include "Presentation/HOLUnitAnimation.h"
#include "Simulation/HOLCombatRules.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLUnitTypes.h"

#if WITH_DEV_AUTOMATION_TESTS

namespace UE::HeroesOfLiberty::Tests::ArtDressed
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

// J5c.1, J5c.2 and J6a.4 checks: the animation and the prop a client shows on a unit (D234, HOLUnitAnimation::Choose) and
// the Peasant's sequences and props in the type table and its animation provider.
namespace UE::HeroesOfLiberty::Tests::Animation
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;

	/** The Peasant's row as Tools/Data/UnitTypes.csv has it, written here so the rule is tested on its own. */
	FHOLUnitTypeConstants MakePeasant()
	{
		FHOLUnitTypeConstants Type;
		Type.Speed = 600.f;
		Type.MeshScale = 1.5f;
		Type.IdleSequence = 0;
		Type.WalkSequence = 1;
		Type.WalkPlayRate = 2.44f;
		Type.GatherSequences.Food = 4;
		Type.GatherSequences.Wood = 2;
		Type.GatherSequences.Stone = 3;
		Type.GatherSequences.Gold = 3;
		Type.GatherPlayRate = 1.f;
		Type.CarryWalkSequences.Food = 5;
		Type.CarryWalkSequences.Wood = 6;
		Type.CarryWalkSequences.Stone = 7;
		Type.CarryWalkSequences.Gold = 7;
		Type.CarryWalkPlayRate = 3.57f;
		Type.CarryIdleSequences.Food = 8;
		Type.CarryIdleSequences.Wood = 9;
		Type.CarryIdleSequences.Stone = 10;
		Type.CarryIdleSequences.Gold = 10;
		Type.GatherProps.Food = 0;
		Type.GatherProps.Wood = 1;
		Type.GatherProps.Stone = 2;
		Type.GatherProps.Gold = 2;
		Type.CarryProps.Food = 3;
		Type.CarryProps.Wood = 4;
		Type.CarryProps.Stone = 5;
		Type.CarryProps.Gold = 6;
		Type.BuildSequence = 11;
		Type.BuildPlayRate = 1.f;
		Type.BuildProp = 7;
		Type.AttackSequence = 13;
		Type.AttackProp = 8;
		Type.FallSequence = 12;
		Type.AttackInterval = 2.f;
		return Type;
	}

	FHOLUnitAnimationInput MakeInput(const EHOLUnitActivity Activity, const float Speed, const int32 PlayingSequence = INDEX_NONE)
	{
		FHOLUnitAnimationInput Input;
		Input.Activity = Activity;
		Input.Speed = Speed;
		Input.PlayingSequence = PlayingSequence;
		return Input;
	}

	FHOLUnitAnimationInput WithLoad(FHOLUnitAnimationInput Input, const EHOLResource Resource)
	{
		Input.bCarrying = true;
		Input.LoadResource = Resource;
		return Input;
	}

	FHOLUnitAnimationInput Gathering(const EHOLResource Resource, const float Speed = 0.f, const int32 PlayingSequence = INDEX_NONE)
	{
		FHOLUnitAnimationInput Input = MakeInput(EHOLUnitActivity::Gathering, Speed, PlayingSequence);
		Input.GatherResource = Resource;
		return Input;
	}
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLAnimationChoiceTest, "HeroesOfLiberty.Animation.Choice", UE::HeroesOfLiberty::Tests::Animation::Flags)
bool FHOLAnimationChoiceTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Animation;
	using HOLUnitAnimation::Choose;
	const FHOLUnitTypeConstants Peasant = MakePeasant();
	const float Walking = Peasant.Speed;
	const auto Sequence = [&Peasant](const FHOLUnitAnimationInput& Input) { return Choose(Peasant, Input).Sequence; };
	const auto Prop = [&Peasant](const FHOLUnitAnimationInput& Input) { return static_cast<int32>(Choose(Peasant, Input).Prop); };

	// Idle and walk as before (D234), the walk slowed by the mesh scale.
	const FHOLUnitAnimationChoice Idle = Choose(Peasant, MakeInput(EHOLUnitActivity::Idle, 0.f));
	TestEqual(TEXT("standing: idle"), Idle.Sequence, 0);
	TestEqual(TEXT("idle at its own rate"), Idle.PlayRate, 1.f);
	TestFalse(TEXT("idle: its own orientation"), Idle.bFacesSource);
	TestEqual(TEXT("idle: no prop"), static_cast<int32>(Idle.Prop), 0);
	const FHOLUnitAnimationChoice Walk = Choose(Peasant, MakeInput(EHOLUnitActivity::Moving, Walking));
	TestEqual(TEXT("walking: walk"), Walk.Sequence, 1);
	TestEqual(TEXT("walk rate: WalkPlayRate / MeshScale"), Walk.PlayRate, 2.44f / 1.5f, UE_KINDA_SMALL_NUMBER);
	TestEqual(TEXT("walk: no prop"), static_cast<int32>(Walk.Prop), 0);

	// J7a.4: a walk slower than its own (a group at its slowest unit's speed) plays in proportion, held to 0.5 - 1.2.
	const auto WalkAt = [&Peasant](const float Speed, const float WalkSpeed, const bool bCarrying = false)
	{
		FHOLUnitAnimationInput Input = MakeInput(EHOLUnitActivity::Moving, Speed);
		Input.WalkSpeed = WalkSpeed;
		return Choose(Peasant, bCarrying ? WithLoad(Input, EHOLResource::Wood) : Input).PlayRate;
	};
	TestEqual(TEXT("walk at its own speed: the table's rate"), WalkAt(Walking, Walking), 2.44f / 1.5f, UE_KINDA_SMALL_NUMBER);
	TestEqual(TEXT("walk at 3/4 of its speed: 3/4 of the rate"), WalkAt(Walking * 0.75f, Walking), 0.75f * 2.44f / 1.5f, 0.001f);
	TestEqual(TEXT("walk far slower: held at half the rate"), WalkAt(Walking * 0.3f, Walking), 0.5f * 2.44f / 1.5f, 0.001f);
	TestEqual(TEXT("walk faster: held at 1.2 times the rate"), WalkAt(Walking * 2.f, Walking), 1.2f * 2.44f / 1.5f, 0.001f);
	TestEqual(TEXT("walk speed of the cheats: in proportion to it"), WalkAt(Walking * 2.f, Walking * 2.f), 2.44f / 1.5f, 0.001f);
	TestEqual(TEXT("carrying walk at 3/4: 3/4 of its rate"), WalkAt(Walking * 0.75f, Walking, true), 0.75f * 3.57f / 1.5f, 0.001f);
	TestEqual(TEXT("no walk speed given: the table's rate"), WalkAt(Walking * 0.75f, 0.f), 2.44f / 1.5f, UE_KINDA_SMALL_NUMBER);

	// Gathering: the resource's gesture, whatever the speed or the load.
	const FHOLUnitAnimationChoice Chop = Choose(Peasant, Gathering(EHOLResource::Wood));
	TestEqual(TEXT("gathering wood: the axe"), Chop.Sequence, 2);
	TestEqual(TEXT("a gesture is not slowed by the mesh scale"), Chop.PlayRate, 1.f);
	TestTrue(TEXT("gathering: faces its source"), Chop.bFacesSource);
	TestEqual(TEXT("gathering stone: the pick"), Sequence(Gathering(EHOLResource::Stone)), 3);
	TestEqual(TEXT("gathering gold: the pick"), Sequence(Gathering(EHOLResource::Gold)), 3);
	TestEqual(TEXT("gathering food: the picking of berries"), Sequence(Gathering(EHOLResource::Food)), 4);
	TestEqual(TEXT("pushed aside while gathering: keeps chopping"), Sequence(Gathering(EHOLResource::Wood, Walking, 2)), 2);
	TestEqual(TEXT("gathering wood with a load of food (D306): the axe"), Sequence(WithLoad(Gathering(EHOLResource::Wood), EHOLResource::Food)), 2);

	// The tool of the gesture (J5c.2): axe for wood, pickaxe for stone and gold, bare hands for berries; the load is not
	// shown while gathering.
	TestEqual(TEXT("chopping: the axe"), static_cast<int32>(Chop.Prop), 1);
	TestEqual(TEXT("mining stone: the pickaxe"), Prop(Gathering(EHOLResource::Stone)), 2);
	TestEqual(TEXT("mining gold: the pickaxe"), Prop(Gathering(EHOLResource::Gold)), 2);
	TestEqual(TEXT("picking berries: bare hands"), Prop(Gathering(EHOLResource::Food)), 0);
	TestEqual(TEXT("chopping with a load of food: the axe, no basket"), Prop(WithLoad(Gathering(EHOLResource::Wood), EHOLResource::Food)), 1);

	// Building (J6a.4): the hammering and the hammer at its site, whatever the speed or the load, facing the site; walking
	// there (Moving) is a walk.
	const FHOLUnitAnimationChoice Hammer = Choose(Peasant, MakeInput(EHOLUnitActivity::Building, 0.f));
	TestEqual(TEXT("building: the hammering"), Hammer.Sequence, 11);
	TestEqual(TEXT("building: the hammer"), static_cast<int32>(Hammer.Prop), 7);
	TestEqual(TEXT("the hammering is not slowed by the mesh scale"), Hammer.PlayRate, 1.f);
	TestTrue(TEXT("building: faces its site"), Hammer.bFacesSite);
	TestFalse(TEXT("building: not a source to face"), Hammer.bFacesSource);
	TestFalse(TEXT("gathering: not a site to face"), Chop.bFacesSite);
	TestEqual(TEXT("pushed aside while building: keeps hammering"), Sequence(MakeInput(EHOLUnitActivity::Building, Walking, 11)), 11);
	TestEqual(TEXT("building with a load of wood (kept, D296): the hammering"),
		Sequence(WithLoad(MakeInput(EHOLUnitActivity::Building, 0.f), EHOLResource::Wood)), 11);
	TestEqual(TEXT("building with a load of wood: the hammer, no logs"), Prop(WithLoad(MakeInput(EHOLUnitActivity::Building, 0.f), EHOLResource::Wood)), 7);
	TestEqual(TEXT("walking to its site: walk"), Sequence(MakeInput(EHOLUnitActivity::Moving, Walking)), 1);
	TestEqual(TEXT("walking to its site with stone: carrying the sack"),
		Sequence(WithLoad(MakeInput(EHOLUnitActivity::Moving, Walking), EHOLResource::Stone)), 7);
	TestFalse(TEXT("the hammering is not a walk"), HOLUnitAnimation::IsWalkSequence(Peasant, 11));
	TestEqual(TEXT("between the thresholds, from the hammering, no longer building: idle"), Sequence(MakeInput(EHOLUnitActivity::Moving,
		Walking * (HOLUnitAnimation::WalkStartSpeedShare + HOLUnitAnimation::WalkStopSpeedShare) / 2.f, 11)), 0);

	// Walking with a load: the load's carrying walk, on any walk (its round trip, an order, a push).
	const FHOLUnitAnimationChoice CarryWood = Choose(Peasant, WithLoad(MakeInput(EHOLUnitActivity::GatherTrip, Walking), EHOLResource::Wood));
	TestEqual(TEXT("to the deposit with wood: carrying wood"), CarryWood.Sequence, 6);
	TestEqual(TEXT("carrying walk rate: CarryWalkPlayRate / MeshScale"), CarryWood.PlayRate, 3.57f / 1.5f, UE_KINDA_SMALL_NUMBER);
	TestFalse(TEXT("walking: faces its walk"), CarryWood.bFacesSource);
	TestEqual(TEXT("with food: carrying food"), Sequence(WithLoad(MakeInput(EHOLUnitActivity::GatherTrip, Walking), EHOLResource::Food)), 5);
	TestEqual(TEXT("with stone: carrying the sack"), Sequence(WithLoad(MakeInput(EHOLUnitActivity::GatherTrip, Walking), EHOLResource::Stone)), 7);
	TestEqual(TEXT("ordered away with gold (load kept, D296): carrying the sack"), Sequence(WithLoad(MakeInput(EHOLUnitActivity::Moving, Walking), EHOLResource::Gold)), 7);
	TestEqual(TEXT("back to its source, nothing carried: walk"), Sequence(MakeInput(EHOLUnitActivity::GatherTrip, Walking)), 1);

	// The load carried (J5c.2), walking and standing: basket, logs, hotte of stone or of gold.
	TestEqual(TEXT("carrying wood: the logs"), static_cast<int32>(CarryWood.Prop), 4);
	TestEqual(TEXT("carrying food: the basket"), Prop(WithLoad(MakeInput(EHOLUnitActivity::GatherTrip, Walking), EHOLResource::Food)), 3);
	TestEqual(TEXT("carrying stone: the hotte of stone"), Prop(WithLoad(MakeInput(EHOLUnitActivity::GatherTrip, Walking), EHOLResource::Stone)), 5);
	TestEqual(TEXT("carrying gold: the hotte of gold"), Prop(WithLoad(MakeInput(EHOLUnitActivity::Moving, Walking), EHOLResource::Gold)), 6);
	TestEqual(TEXT("back to its source, nothing carried: no prop"), Prop(MakeInput(EHOLUnitActivity::GatherTrip, Walking)), 0);
	const FHOLUnitAnimationChoice StandWood = Choose(Peasant, WithLoad(MakeInput(EHOLUnitActivity::GatherTrip, 0.f), EHOLResource::Wood));
	TestEqual(TEXT("standing with wood: the loaded idle of wood"), StandWood.Sequence, 9);
	TestEqual(TEXT("standing with wood: the logs stay shown"), static_cast<int32>(StandWood.Prop), 4);
	TestEqual(TEXT("a loaded idle plays at its own rate"), StandWood.PlayRate, 1.f);
	TestFalse(TEXT("standing with a load: its own orientation"), StandWood.bFacesSource);
	TestEqual(TEXT("standing with food: the loaded idle of food"), Sequence(WithLoad(MakeInput(EHOLUnitActivity::Idle, 0.f), EHOLResource::Food)), 8);
	TestEqual(TEXT("standing with food: the basket"), Prop(WithLoad(MakeInput(EHOLUnitActivity::Idle, 0.f), EHOLResource::Food)), 3);
	TestEqual(TEXT("standing with stone: the loaded idle of stone"), Sequence(WithLoad(MakeInput(EHOLUnitActivity::Idle, 0.f), EHOLResource::Stone)), 10);
	TestEqual(TEXT("standing with gold: the loaded idle of stone"), Sequence(WithLoad(MakeInput(EHOLUnitActivity::Moving, 0.f), EHOLResource::Gold)), 10);
	TestEqual(TEXT("standing with gold: the hotte of gold"), Prop(WithLoad(MakeInput(EHOLUnitActivity::Moving, 0.f), EHOLResource::Gold)), 6);

	// Hysteresis: between the two thresholds, a walk (plain or carrying) keeps walking, anything else stands.
	const float Between = Walking * (HOLUnitAnimation::WalkStartSpeedShare + HOLUnitAnimation::WalkStopSpeedShare) / 2.f;
	TestEqual(TEXT("between the thresholds, from idle: idle"), Sequence(MakeInput(EHOLUnitActivity::Moving, Between, 0)), 0);
	TestEqual(TEXT("between the thresholds, from the walk: walk"), Sequence(MakeInput(EHOLUnitActivity::Moving, Between, 1)), 1);
	TestEqual(TEXT("between the thresholds, from carrying wood: carrying wood"),
		Sequence(WithLoad(MakeInput(EHOLUnitActivity::GatherTrip, Between, 6), EHOLResource::Wood)), 6);
	TestEqual(TEXT("between the thresholds, from the axe: idle"), Sequence(MakeInput(EHOLUnitActivity::GatherTrip, Between, 2)), 0);
	TestEqual(TEXT("between the thresholds, from the loaded idle of wood: loaded idle"),
		Sequence(WithLoad(MakeInput(EHOLUnitActivity::GatherTrip, Between, 9), EHOLResource::Wood)), 9);
	TestEqual(TEXT("between the thresholds, from carrying wood: the logs stay shown"),
		Prop(WithLoad(MakeInput(EHOLUnitActivity::GatherTrip, Between, 6), EHOLResource::Wood)), 4);
	TestEqual(TEXT("above the start threshold, from the loaded idle: carrying walk"),
		Sequence(WithLoad(MakeInput(EHOLUnitActivity::GatherTrip, Walking, 9), EHOLResource::Wood)), 6);
	TestEqual(TEXT("first frame (no sequence yet), between the thresholds: idle"), Sequence(MakeInput(EHOLUnitActivity::Moving, Between)), 0);
	TestTrue(TEXT("the carrying walks are walks"), HOLUnitAnimation::IsWalkSequence(Peasant, 5) && HOLUnitAnimation::IsWalkSequence(Peasant, 7));
	TestFalse(TEXT("a gesture is not a walk"), HOLUnitAnimation::IsWalkSequence(Peasant, 3));
	TestFalse(TEXT("a loaded idle is not a walk"), HOLUnitAnimation::IsWalkSequence(Peasant, 8) || HOLUnitAnimation::IsWalkSequence(Peasant, 10));
	TestFalse(TEXT("no sequence is not a walk"), HOLUnitAnimation::IsWalkSequence(Peasant, INDEX_NONE));

	// A type without the sequences (a soldier, -1 everywhere): idle and walk only.
	FHOLUnitTypeConstants Soldier;
	Soldier.Speed = 300.f;
	Soldier.MeshScale = 1.5f;
	Soldier.WalkPlayRate = 1.22f;
	TestEqual(TEXT("no gesture: idle"), Choose(Soldier, Gathering(EHOLResource::Wood)).Sequence, Soldier.IdleSequence);
	TestFalse(TEXT("no gesture: its own orientation"), Choose(Soldier, Gathering(EHOLResource::Wood)).bFacesSource);
	const FHOLUnitAnimationChoice SoldierBuilding = Choose(Soldier, MakeInput(EHOLUnitActivity::Building, 0.f));
	TestEqual(TEXT("no building gesture: idle"), SoldierBuilding.Sequence, Soldier.IdleSequence);
	TestFalse(TEXT("no building gesture: its own orientation"), SoldierBuilding.bFacesSite);
	TestEqual(TEXT("no building gesture: no prop"), static_cast<int32>(SoldierBuilding.Prop), 0);
	TestEqual(TEXT("no carrying walk: walk"), Choose(Soldier, WithLoad(MakeInput(EHOLUnitActivity::Moving, 300.f), EHOLResource::Wood)).Sequence,
		Soldier.WalkSequence);
	const FHOLUnitAnimationChoice SoldierStanding = Choose(Soldier, WithLoad(MakeInput(EHOLUnitActivity::Idle, 0.f), EHOLResource::Gold));
	TestEqual(TEXT("no loaded idle: idle"), SoldierStanding.Sequence, Soldier.IdleSequence);
	TestEqual(TEXT("no props: none"), static_cast<int32>(SoldierStanding.Prop), 0);
	TestEqual(TEXT("no strike: idle"), Choose(Soldier, MakeInput(EHOLUnitActivity::Attacking, 0.f)).Sequence, Soldier.IdleSequence);
	TestEqual(TEXT("no fall: idle"), Choose(Soldier, MakeInput(EHOLUnitActivity::Dying, 0.f)).Sequence, Soldier.IdleSequence);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLAnimationStrikeTest, "HeroesOfLiberty.Animation.Strike", UE::HeroesOfLiberty::Tests::Animation::Flags)
bool FHOLAnimationStrikeTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Animation;
	using HOLUnitAnimation::Choose;

	// J7b.5: the strike, looped at the attack cadence, and the fall, once. A Spearman as the table has it (strike 4, fall
	// 5; its strike baked 56 frames at 30 fps, 1.867 s, for a 1.875 s cadence).
	FHOLUnitTypeConstants Spearman;
	Spearman.Speed = 583.f;
	Spearman.MeshScale = 1.5f;
	Spearman.IdleSequence = 2;
	Spearman.WalkSequence = 3;
	Spearman.AttackSequence = 4;
	Spearman.FallSequence = 5;
	Spearman.AttackInterval = 1.875f;
	Spearman.SequenceLengths = { 11.333f, 1.f, 11.333f, 1.f, 56.f / 30.f, 1.f };
	const FHOLUnitAnimationChoice Strike = Choose(Spearman, MakeInput(EHOLUnitActivity::Attacking, 0.f));
	TestEqual(TEXT("striking: the strike"), Strike.Sequence, 4);
	TestTrue(TEXT("striking: phased on the hits"), Strike.bStrike);
	TestFalse(TEXT("striking: looped"), Strike.bOnce);
	TestEqual(TEXT("one loop lasts one attack interval: its length / AttackInterval"), Strike.PlayRate, (56.f / 30.f) / 1.875f, UE_KINDA_SMALL_NUMBER);
	TestEqual(TEXT("striking: no prop"), static_cast<int32>(Strike.Prop), 0);
	TestEqual(TEXT("pushed while striking: keeps striking"), Choose(Spearman, MakeInput(EHOLUnitActivity::Attacking, 583.f, 4)).Sequence, 4);
	const FHOLUnitAnimationChoice Fall = Choose(Spearman, MakeInput(EHOLUnitActivity::Dying, 0.f));
	TestEqual(TEXT("dying: the fall"), Fall.Sequence, 5);
	TestTrue(TEXT("dying: once, held on its last frame"), Fall.bOnce);
	TestFalse(TEXT("dying: not a strike"), Fall.bStrike);
	TestEqual(TEXT("the fall at its own rate"), Fall.PlayRate, 1.f);
	TestEqual(TEXT("dying while pushed: the fall"), Choose(Spearman, MakeInput(EHOLUnitActivity::Dying, 583.f, 3)).Sequence, 5);
	FHOLUnitTypeConstants NoLength = Spearman;
	NoLength.SequenceLengths.Reset();
	TestEqual(TEXT("length unknown: the strike at rate 1"), Choose(NoLength, MakeInput(EHOLUnitActivity::Attacking, 0.f)).PlayRate, 1.f);

	// The Peasant (J7b: it fights on order): its knife stab (13, 60 frames at 30 fps for its 2 s cadence) and the knife
	// alone (prop 8, AttackProp: no axe, pick nor load while it strikes); its fall.
	FHOLUnitTypeConstants Peasant = MakePeasant();
	Peasant.SequenceLengths.Init(1.f, 14);
	Peasant.SequenceLengths[13] = 2.f;
	const FHOLUnitAnimationChoice PeasantStrike = Choose(Peasant, MakeInput(EHOLUnitActivity::Attacking, 0.f));
	TestEqual(TEXT("Peasant striking: its stab"), PeasantStrike.Sequence, 13);
	TestTrue(TEXT("Peasant striking: phased on the hits"), PeasantStrike.bStrike);
	TestEqual(TEXT("Peasant striking: one loop per attack interval"), PeasantStrike.PlayRate, 1.f, UE_KINDA_SMALL_NUMBER);
	TestEqual(TEXT("Peasant striking: the knife"), static_cast<int32>(PeasantStrike.Prop), 8);
	TestEqual(TEXT("Peasant striking with a load: the knife only"), static_cast<int32>(Choose(Peasant, WithLoad(MakeInput(EHOLUnitActivity::Attacking, 0.f),
		EHOLResource::Wood)).Prop), 8);
	TestEqual(TEXT("Peasant building: the hammer, not the knife"), static_cast<int32>(Choose(Peasant, MakeInput(EHOLUnitActivity::Building, 0.f)).Prop), 7);
	TestEqual(TEXT("Peasant idle: no knife"), static_cast<int32>(Choose(Peasant, MakeInput(EHOLUnitActivity::Idle, 0.f)).Prop), 0);
	TestEqual(TEXT("Peasant dying: its fall"), Choose(Peasant, MakeInput(EHOLUnitActivity::Dying, 0.f)).Sequence, 12);
	TestEqual(TEXT("Peasant dying with a load: its fall, the knife"), static_cast<int32>(Choose(Peasant, WithLoad(MakeInput(EHOLUnitActivity::Dying, 0.f),
		EHOLResource::Wood)).Prop), 8);
	TestEqual(TEXT("Spearman dying: no prop (its spear is in its mesh)"), static_cast<int32>(Fall.Prop), 0);

	// The gestures' hit is the server's wind-up, the type's (J7c, retour d'essai 8: hit and run): half the loop for the
	// melee (soldier_poses.py ATTACK_HIT_FRACTION, the table's default), 12 % for the Archer (its ARCHER_RELEASE 0.125).
	using HOLUnitAnimation::GetStrikeHitShare;
	TestEqual(TEXT("hit share = the wind-up: 50 % by default"), GetStrikeHitShare(Spearman), static_cast<float>(HOLCombat::DefaultWindUpPercent) / 100.f);
	TestEqual(TEXT("hit share: half the loop for the melee"), GetStrikeHitShare(Spearman), 0.5f);
	FHOLUnitTypeConstants Shooter = Spearman;
	Shooter.AttackWindUpPercent = 12;
	TestEqual(TEXT("hit share: 0.12 at 12 %"), GetStrikeHitShare(Shooter), 0.12f);
	Shooter.AttackWindUpPercent = 0;
	TestEqual(TEXT("hit share: 1 % at least"), GetStrikeHitShare(Shooter), 0.01f);
	Shooter.AttackWindUpPercent = 150;
	TestEqual(TEXT("hit share: the whole loop at most"), GetStrikeHitShare(Shooter), 1.f);

	// Start position: the hit (at HitShare of the loop) falls in SecondsToHit, at the play rate, wrapped into the loop.
	using HOLUnitAnimation::GetStrikeStartPosition;
	TestEqual(TEXT("hit now: start on the hit"), GetStrikeStartPosition(1.875f, 1.f, 0.f, 0.5f), 0.9375f, 0.0001f);
	TestEqual(TEXT("hit in half an interval: start at the loop's start"), GetStrikeStartPosition(1.875f, 1.f, 0.9375f, 0.5f), 0.f, 0.0001f);
	TestEqual(TEXT("hit in a whole interval: half a loop back, wrapped"), GetStrikeStartPosition(1.875f, 1.f, 1.875f, 0.5f), 0.9375f, 0.0001f);
	TestEqual(TEXT("hit in 1.2 s: wrapped into the loop"), GetStrikeStartPosition(1.875f, 1.f, 1.2f, 0.5f), 1.875f + 0.9375f - 1.2f, 0.0001f);
	TestEqual(TEXT("at the play rate: the sequence's own time"), GetStrikeStartPosition(1.4f, 1.4f / 1.375f, 0.6875f, 0.5f), 0.f, 0.0001f);
	TestEqual(TEXT("no length: 0"), GetStrikeStartPosition(0.f, 1.f, 0.5f, 0.5f), 0.f);
	// The Archer's (1.625 s, release at 12 %, 0.195 s): released now, start on the release; in 0.195 s, at the start.
	TestEqual(TEXT("release at 12 %, now: start on it"), GetStrikeStartPosition(1.625f, 1.f, 0.f, 0.12f), 0.195f, 0.0001f);
	TestEqual(TEXT("release at 12 %, in 0.195 s: the loop's start"), GetStrikeStartPosition(1.625f, 1.f, 0.195f, 0.12f), 0.f, 0.0001f);
	TestEqual(TEXT("release at 12 %, in half an interval: wrapped"), GetStrikeStartPosition(1.625f, 1.f, 0.8125f, 0.12f), 1.625f + 0.195f - 0.8125f, 0.0001f);

	// Time to the next hit: whole steps (the hit falls at the step that takes the cool-down to 0).
	using HOLUnitAnimation::GetSecondsToHit;
	TestEqual(TEXT("887 ms on 50 ms steps: 18 steps"), GetSecondsToHit(887, 50), 0.9f, 0.0001f);
	TestEqual(TEXT("900 ms: 18 steps"), GetSecondsToHit(900, 50), 0.9f, 0.0001f);
	TestEqual(TEXT("none left: now"), GetSecondsToHit(0, 50), 0.f);
	TestEqual(TEXT("negative: now"), GetSecondsToHit(-20, 50), 0.f);
	// A strike that just started (a client's guess): the wind-up less the step that brought it, its hit at half the loop
	// within a step.
	const int32 IntervalMs = HOLCombat::ToMilliseconds(1.875f);
	const float ClientStart = GetStrikeStartPosition(56.f / 30.f, Strike.PlayRate, GetSecondsToHit(HOLCombat::GetWindUpMilliseconds(IntervalMs,
		Spearman.AttackWindUpPercent) - 50, 50), GetStrikeHitShare(Spearman));
	TestTrue(TEXT("a client starts a strike near the loop's start"), ClientStart >= 0.f && ClientStart <= 0.06f);
	// The same at 12 % (the Archer's 1.625 s): its wind-up and its release, both 12 %, start the loop near 0.
	const float ShooterStart = GetStrikeStartPosition(1.625f, 1.f, GetSecondsToHit(HOLCombat::GetWindUpMilliseconds(1625, 12) - 50, 50), 0.12f);
	TestTrue(FString::Printf(TEXT("a shooter starts near the loop's start (%.3f)"), ShooterStart), ShooterStart >= 0.f && ShooterStart <= 0.06f);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLAnimationCorpseTest, "HeroesOfLiberty.Animation.Corpse", UE::HeroesOfLiberty::Tests::Animation::Flags)
bool FHOLAnimationCorpseTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Animation;

	// J7c, bodies kept 30 s: the body resumes its unit's fall where it was, holds its last frame, sinks between 30 and
	// 31 s and goes at 31 s; only a dying unit whose type has a fall leaves one.
	using HOLCorpse::GetResumePosition;
	TestEqual(TEXT("resumed at 1.0 s of a 1.15 s fall: 1.0 s"), GetResumePosition(1.f, 0., 1.f, 1.15f), 1.f, 0.0001f);
	TestEqual(TEXT("0.1 s later: it goes on"), GetResumePosition(1.f, 0.1, 1.f, 1.15f), 1.1f, 0.0001f);
	TestEqual(TEXT("0.5 s later: held on its last frame"), GetResumePosition(1.f, 0.5, 1.f, 1.15f), 1.15f, 0.0001f);
	TestEqual(TEXT("30 s later: still its last frame"), GetResumePosition(1.f, 30., 1.f, 1.15f), 1.15f, 0.0001f);
	TestEqual(TEXT("at its play rate"), GetResumePosition(0.f, 0.5, 2.f, 1.15f), 1.f, 0.0001f);
	TestEqual(TEXT("never negative"), GetResumePosition(-0.5f, 0., 1.f, 1.15f), 0.f);

	using HOLCorpse::GetSinkOffset;
	TestEqual(TEXT("fresh: not sunk"), GetSinkOffset(0.), 0.f);
	// D1007 / GALADRIEL-1351: a body is displayed as long as it stays raisable, 75 s (HOLCorpseRules::DefaultLifetime, LQ-13), then sinks in 1 s.
	TestEqual(TEXT("at 75 s: not sunk yet"), GetSinkOffset(75.), 0.f);
	TestEqual(TEXT("at 75.5 s: half sunk"), GetSinkOffset(75.5), HOLCorpse::SinkDepth / 2.f, 0.001f);
	TestEqual(TEXT("at 76 s: sunk"), GetSinkOffset(76.), HOLCorpse::SinkDepth, 0.001f);
	TestEqual(TEXT("past 76 s: no deeper"), GetSinkOffset(90.), HOLCorpse::SinkDepth, 0.001f);
	TestEqual(TEXT("at 31 s: a plain body is still entirely there"), GetSinkOffset(31.), 0.f);

	TestFalse(TEXT("at 75.99 s: still there"), HOLCorpse::IsExpired(75.99));
	TestFalse(TEXT("at 75 s: still there"), HOLCorpse::IsExpired(75.));
	TestTrue(TEXT("at 76 s: gone"), HOLCorpse::IsExpired(76.));

	const FHOLUnitTypeConstants Peasant = MakePeasant();
	TestTrue(TEXT("dying Peasant: a body"), HOLCorpse::LeavesCorpse(Peasant, EHOLUnitActivity::Dying, 0));
	TestTrue(TEXT("at 0 health, not yet dying: a body"), HOLCorpse::LeavesCorpse(Peasant, EHOLUnitActivity::Attacking, 0));
	TestFalse(TEXT("alive: no body"), HOLCorpse::LeavesCorpse(Peasant, EHOLUnitActivity::Idle, 20));
	FHOLUnitTypeConstants NoFall = Peasant;
	NoFall.FallSequence = INDEX_NONE;
	TestFalse(TEXT("no fall: no body"), HOLCorpse::LeavesCorpse(NoFall, EHOLUnitActivity::Dying, 0));
	return true;
}

// GALADRIEL-0918 (D1029, p6): a body the script raises leaves the field. The bodies are real Mass entities of the corpse archetype
// (tag, fragment, transform); TakeNearest finds the nearest of the owner within the radius and destroys it.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLAnimationCorpseTakeNearestTest, "HeroesOfLiberty.Animation.Corpse.TakeNearest", UE::HeroesOfLiberty::Tests::Animation::Flags)
bool FHOLAnimationCorpseTakeNearestTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
	if (TestNotNull(TEXT("entities"), EntitySubsystem))
	{
		FMassEntityManager& EntityManager = EntitySubsystem->GetMutableEntityManager();
		const UScriptStruct* const Fragments[] = { FTransformFragment::StaticStruct(), FHOLCorpseFragment::StaticStruct(), FHOLCorpseTag::StaticStruct() };
		const FMassArchetypeHandle Archetype = EntityManager.CreateArchetype(Fragments);
		const auto Lay = [&EntityManager, &Archetype](const FVector& Place, const uint8 Owner)
		{
			const FMassEntityHandle Body = EntityManager.CreateEntity(Archetype);
			FHOLCorpseFragment& Fragment = EntityManager.GetFragmentDataChecked<FHOLCorpseFragment>(Body);
			Fragment.Base = FTransform(Place);
			Fragment.OwnerPlayer = Owner;
			EntityManager.GetFragmentDataChecked<FTransformFragment>(Body).SetTransform(Fragment.Base);
			return Body;
		};
		const FMassEntityHandle Near = Lay(FVector(150.0, 0.0, 0.0), 1);
		const FMassEntityHandle Far = Lay(FVector(0.0, 0.0, 0.0), 1);
		const FMassEntityHandle OtherOwner = Lay(FVector(100.0, 20.0, 0.0), 2);
		const FMassEntityHandle OutOfRange = Lay(FVector(900.0, 0.0, 0.0), 1);

		const FVector Raised(100.0, 0.0, 0.0);
		TestTrue(TEXT("a body of the owner within 200 cm: one is taken"), HOLCorpse::TakeNearest(EntityManager, Raised, 1, 200.f));
		TestFalse(TEXT("the nearest of the owner (50 cm) is gone"), EntityManager.IsEntityValid(Near));
		TestTrue(TEXT("the farther one of the owner (100 cm) stays"), EntityManager.IsEntityValid(Far));
		TestTrue(TEXT("a body of another owner, though nearer (20 cm), stays"), EntityManager.IsEntityValid(OtherOwner));
		TestTrue(TEXT("a second raise takes the next one"), HOLCorpse::TakeNearest(EntityManager, Raised, 1, 200.f));
		TestFalse(TEXT("the second body of the owner is gone"), EntityManager.IsEntityValid(Far));
		TestFalse(TEXT("no body of the owner left within 200 cm: nothing taken"), HOLCorpse::TakeNearest(EntityManager, Raised, 1, 200.f));
		TestTrue(TEXT("the body 800 cm away stays"), EntityManager.IsEntityValid(OutOfRange));
		TestTrue(TEXT("the other owner's body is still there"), EntityManager.IsEntityValid(OtherOwner));
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLAnimationTableTest, "HeroesOfLiberty.Animation.Table", UE::HeroesOfLiberty::Tests::Animation::Flags)
bool FHOLAnimationTableTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Animation;
	const UDataTable* UnitTypes = GetDefault<UHOLSimulationSettings>()->UnitTypesTable.LoadSynchronous();
	const FHOLUnitTypeRow* Peasant = UnitTypes ? UnitTypes->FindRow<FHOLUnitTypeRow>(TEXT("Peasant"), TEXT("Animation test")) : nullptr;
	if (!TestNotNull(TEXT("Peasant in the unit type table"), Peasant))
	{
		return false;
	}
	const FHOLUnitTypeConstants Constants = UE::HeroesOfLiberty::Tests::ArtDressed::Dressed(*Peasant, TEXT("Peasant"));
	const FHOLUnitTypeConstants Expected = MakePeasant();
	TestTrue(TEXT("gathering sequences reach the shared fragment"), Constants.GatherSequences == Expected.GatherSequences);
	TestTrue(TEXT("carrying walks reach the shared fragment"), Constants.CarryWalkSequences == Expected.CarryWalkSequences);
	TestEqual(TEXT("gathering play rate"), Constants.GatherPlayRate, Expected.GatherPlayRate);
	// The project's rule (D234): Speed / planted-foot speed of the walk, 800 / 168.2 for A_SW_Unarmed_Walk's legs (D345 speed).
	TestEqual(TEXT("Peasant: 800 cm/s (D345)"), Constants.Speed, 800.f);
	TestEqual(TEXT("carrying walk play rate (800 / 168.2)"), Constants.CarryWalkPlayRate, 4.76f, 0.005f);
	TestEqual(TEXT("walk play rate (800 / 246.2)"), Constants.WalkPlayRate, 3.25f, 0.005f);
	TestTrue(TEXT("loaded idles reach the shared fragment"), Constants.CarryIdleSequences == Expected.CarryIdleSequences);
	TestTrue(TEXT("gathering props reach the shared fragment"), Constants.GatherProps == Expected.GatherProps);
	TestTrue(TEXT("carrying props reach the shared fragment"), Constants.CarryProps == Expected.CarryProps);
	TestEqual(TEXT("building sequence"), Constants.BuildSequence, Expected.BuildSequence);
	TestEqual(TEXT("building play rate"), Constants.BuildPlayRate, Expected.BuildPlayRate);
	TestEqual(TEXT("building prop: the hammer"), Constants.BuildProp, Expected.BuildProp);
	TestEqual(TEXT("strike sequence (J7b)"), Constants.AttackSequence, Expected.AttackSequence);
	TestEqual(TEXT("strike prop: the knife"), Constants.AttackProp, Expected.AttackProp);
	TestEqual(TEXT("fall sequence (J7b.5)"), Constants.FallSequence, Expected.FallSequence);
	// The props live in the Peasant's own mesh, drawn with the material that hides all but the one named (J5c.2).
	TestEqual(TEXT("Peasant's mesh"), Constants.SkinnedMesh.GetAssetName(), TEXT("SKM_Peasant"));

	// The provider plays them by index: each index is the sequence made for it (Tools/Editor/make_skinned_mannequin.py).
	const UAnimSequenceTransformProviderData* Provider = Cast<UAnimSequenceTransformProviderData>(Constants.AnimationProvider.TryLoad());
	if (!TestNotNull(TEXT("Peasant's animation provider"), Provider))
	{
		return false;
	}
	const auto SequenceName = [Provider](const int32 Index)
	{
		const TArray<FAnimSequenceTransformProviderSequence>& Sequences = Provider->GetSequences();
		return Sequences.IsValidIndex(Index) && Sequences[Index].Sequence ? Sequences[Index].Sequence->GetName() : FString(TEXT("none"));
	};
	TestEqual(TEXT("idle"), SequenceName(Constants.IdleSequence), TEXT("A_SW_Idle"));
	TestEqual(TEXT("walk"), SequenceName(Constants.WalkSequence), TEXT("A_SW_Walk_F"));
	TestEqual(TEXT("gathering food"), SequenceName(Constants.GatherSequences.Food), TEXT("A_Peasant_GatherBerries"));
	TestEqual(TEXT("gathering wood"), SequenceName(Constants.GatherSequences.Wood), TEXT("A_Peasant_ChopWood"));
	TestEqual(TEXT("gathering stone"), SequenceName(Constants.GatherSequences.Stone), TEXT("A_Peasant_MinePick"));
	TestEqual(TEXT("gathering gold"), SequenceName(Constants.GatherSequences.Gold), TEXT("A_Peasant_MinePick"));
	TestEqual(TEXT("carrying food"), SequenceName(Constants.CarryWalkSequences.Food), TEXT("A_Peasant_CarryFood"));
	TestEqual(TEXT("carrying wood"), SequenceName(Constants.CarryWalkSequences.Wood), TEXT("A_Peasant_CarryWood"));
	TestEqual(TEXT("carrying stone"), SequenceName(Constants.CarryWalkSequences.Stone), TEXT("A_Peasant_CarryStone"));
	TestEqual(TEXT("carrying gold"), SequenceName(Constants.CarryWalkSequences.Gold), TEXT("A_Peasant_CarryStone"));
	TestEqual(TEXT("standing with food"), SequenceName(Constants.CarryIdleSequences.Food), TEXT("A_Peasant_IdleCarryFood"));
	TestEqual(TEXT("standing with wood"), SequenceName(Constants.CarryIdleSequences.Wood), TEXT("A_Peasant_IdleCarryWood"));
	TestEqual(TEXT("standing with stone"), SequenceName(Constants.CarryIdleSequences.Stone), TEXT("A_Peasant_IdleCarryStone"));
	TestEqual(TEXT("standing with gold"), SequenceName(Constants.CarryIdleSequences.Gold), TEXT("A_Peasant_IdleCarryStone"));
	TestEqual(TEXT("building"), SequenceName(Constants.BuildSequence), TEXT("A_Peasant_Build"));
	TestEqual(TEXT("falling"), SequenceName(Constants.FallSequence), TEXT("A_Peasant_Fall"));
	TestEqual(TEXT("striking"), SequenceName(Constants.AttackSequence), TEXT("A_Peasant_Attack"));
	// Sequences 0-7 are the soldiers' provider's, in its order (the same indices for both meshes).
	const FHOLUnitTypeRow* LightInfantryRow = UnitTypes->FindRow<FHOLUnitTypeRow>(TEXT("LightInfantry"), TEXT("Animation test"));
	const UAnimSequenceTransformProviderData* SoldierProvider = LightInfantryRow ? Cast<UAnimSequenceTransformProviderData>(UE::HeroesOfLiberty::Tests::ArtDressed::Dressed(*LightInfantryRow, TEXT("LightInfantry")).AnimationProvider.TryLoad()) : nullptr;
	if (TestNotNull(TEXT("soldiers' animation provider"), SoldierProvider))
	{
		const TArray<FAnimSequenceTransformProviderSequence>& Shared = SoldierProvider->GetSequences();
		bool bSameStart = Shared.Num() <= Provider->GetSequences().Num();
		for (int32 Index = 0; bSameStart && Index < Shared.Num(); ++Index)
		{
			bSameStart = Shared[Index].Sequence == Provider->GetSequences()[Index].Sequence;
		}
		TestTrue(TEXT("the Peasant's provider starts with the soldiers' sequences, same order"), bSameStart);
	}
	TestEqual(TEXT("the Peasant's provider: 14 sequences"), Provider->GetSequences().Num(), 14);

	// The soldiers keep idle 0 and walk 1 of the same provider, and nothing else.
	for (const TCHAR* Soldier : { TEXT("LightInfantry") })
	{
		const FHOLUnitTypeRow* Row = UnitTypes->FindRow<FHOLUnitTypeRow>(Soldier, TEXT("Animation test"));
		if (TestNotNull(*FString::Printf(TEXT("%s in the unit type table"), Soldier), Row))
		{
			const FHOLUnitTypeConstants Art = UE::HeroesOfLiberty::Tests::ArtDressed::Dressed(*Row, Soldier);
			TestTrue(*FString::Printf(TEXT("%s: idle 0, walk 1, no gesture, carrying walk, loaded idle, building nor prop"), Soldier), Art.IdleSequence == 0
				&& Art.WalkSequence == 1 && Art.GatherSequences == FHOLResourceSequences() && Art.CarryWalkSequences == FHOLResourceSequences()
				&& Art.CarryIdleSequences == FHOLResourceSequences() && Art.GatherProps == FHOLResourceProps() && Art.CarryProps == FHOLResourceProps()
				&& Art.BuildSequence == INDEX_NONE && Art.BuildProp == 0 && Art.AttackSequence == INDEX_NONE && Art.AttackProp == 0 && Art.FallSequence == INDEX_NONE);
			TestEqual(*FString::Printf(TEXT("%s keeps the mannequin's mesh"), Soldier), Art.SkinnedMesh.GetAssetName(),
				TEXT("SKM_Mannequin_Classic"));
		}
	}

	// The Spearman, the Man-at-arms (J7a.3) and the Archer (J7c.1): their own mesh and provider, their own sequences only (0 idle and 1 walk of
	// the mannequin, 2 the armed idle, 3 the armed walk; user's choice; J7b.5: 4 the strike, 5 the fall), idle 2, walk 3,
	// strike 4, fall 5, no gesture nor prop.
	struct FArmedSoldier { const TCHAR* Name; const TCHAR* Mesh; const TCHAR* Idle; const TCHAR* Walk; const TCHAR* Attack; const TCHAR* Fall; };
	for (const FArmedSoldier& Soldier : { FArmedSoldier{ TEXT("Spearman"), TEXT("SKM_Spearman"), TEXT("A_Spearman_Idle"), TEXT("A_Spearman_Walk"),
				TEXT("A_Spearman_Attack"), TEXT("A_Spearman_Fall") },
			FArmedSoldier{ TEXT("ManAtArms"), TEXT("SKM_ManAtArms"), TEXT("A_ManAtArms_Idle"), TEXT("A_ManAtArms_Walk"), TEXT("A_ManAtArms_Attack"),
				TEXT("A_ManAtArms_Fall") },
			FArmedSoldier{ TEXT("Archer"), TEXT("SKM_Archer"), TEXT("A_Archer_Idle"), TEXT("A_Archer_Walk"), TEXT("A_Archer_Attack"),
				TEXT("A_Archer_Fall") },
			FArmedSoldier{ TEXT("Crossbowman"), TEXT("SKM_Crossbowman"), TEXT("A_Crossbow_Idle"), TEXT("A_Crossbow_Walk"), TEXT("A_Crossbow_Attack"),
				TEXT("A_Crossbow_Fall") },
			// The Arquebusier (2026-11-14): his own mesh, idle and walk with the gun on the shoulder, the shot and its ramrod reload, the fall.
			FArmedSoldier{ TEXT("Arquebusier"), TEXT("SKM_Arquebusier"), TEXT("A_Arquebus_Idle"), TEXT("A_Arquebus_Walk"), TEXT("A_Arquebus_Attack"),
				TEXT("A_Arquebus_Fall") } })
	{
		const FHOLUnitTypeRow* Row = UnitTypes->FindRow<FHOLUnitTypeRow>(Soldier.Name, TEXT("Animation test"));
		if (!TestNotNull(*FString::Printf(TEXT("%s in the unit type table"), Soldier.Name), Row))
		{
			continue;
		}
		const FHOLUnitTypeConstants Art = UE::HeroesOfLiberty::Tests::ArtDressed::Dressed(*Row, Soldier.Name);
		TestEqual(*FString::Printf(TEXT("%s: its own mesh"), Soldier.Name), Art.SkinnedMesh.GetAssetName(), FString(Soldier.Mesh));
		TestTrue(*FString::Printf(TEXT("%s: idle 2, walk 3, no gesture, carrying walk, loaded idle, building nor prop"), Soldier.Name), Art.IdleSequence == 2
			&& Art.WalkSequence == 3 && Art.GatherSequences == FHOLResourceSequences() && Art.CarryWalkSequences == FHOLResourceSequences()
			&& Art.CarryIdleSequences == FHOLResourceSequences() && Art.GatherProps == FHOLResourceProps() && Art.CarryProps == FHOLResourceProps()
			&& Art.BuildSequence == INDEX_NONE && Art.BuildProp == 0);
		TestTrue(*FString::Printf(TEXT("%s: strike 4, fall 5"), Soldier.Name), Art.AttackSequence == 4 && Art.AttackProp == 0 && Art.FallSequence == 5);
		const UAnimSequenceTransformProviderData* SoldierOwn = Cast<UAnimSequenceTransformProviderData>(Art.AnimationProvider.TryLoad());
		if (TestNotNull(*FString::Printf(TEXT("%s's animation provider"), Soldier.Name), SoldierOwn))
		{
			const TArray<FAnimSequenceTransformProviderSequence>& Own = SoldierOwn->GetSequences();
			const auto OwnName = [&Own](int32 Index)
			{
				return Own.IsValidIndex(Index) && Own[Index].Sequence ? Own[Index].Sequence->GetName() : FString(TEXT("none"));
			};
			TestEqual(*FString::Printf(TEXT("%s's provider: 6 sequences"), Soldier.Name), Own.Num(), 6);
			TestEqual(*FString::Printf(TEXT("%s: 0 the mannequin's idle"), Soldier.Name), OwnName(0), FString(TEXT("A_SW_Idle")));
			TestEqual(*FString::Printf(TEXT("%s: 1 the mannequin's walk"), Soldier.Name), OwnName(1), FString(TEXT("A_SW_Walk_F")));
			TestEqual(*FString::Printf(TEXT("%s: 2 the armed idle"), Soldier.Name), OwnName(2), FString(Soldier.Idle));
			TestEqual(*FString::Printf(TEXT("%s: 3 the armed walk"), Soldier.Name), OwnName(3), FString(Soldier.Walk));
			TestEqual(*FString::Printf(TEXT("%s: 4 the strike"), Soldier.Name), OwnName(4), FString(Soldier.Attack));
			TestEqual(*FString::Printf(TEXT("%s: 5 the fall"), Soldier.Name), OwnName(5), FString(Soldier.Fall));
			TestTrue(*FString::Printf(TEXT("%s's provider drives its own mesh"), Soldier.Name), SoldierOwn->GetSkinnedAsset() != nullptr
				&& SoldierOwn->GetSkinnedAsset()->GetName() == Soldier.Mesh);
		}
	}
	return true;
}

#endif
