#include "Engine/Engine.h"
#include "Engine/World.h"
#include "HAL/IConsoleManager.h"
#include "MassEntityManager.h"
#include "MassEntityQuery.h"
#include "MassEntitySubsystem.h"
#include "MassExecutionContext.h"
#include "MassExecutor.h"
#include "MassProcessingContext.h"
#include "Misc/AutomationTest.h"
#include "Buildings/HOLBuilding.h"
#include "Match/HOLSpecializationSubsystem.h"
#include "Presentation/HOLCombatSoundSubsystem.h"
#include "Presentation/HOLCorpse.h"
#include "Simulation/HOLCombatProcessor.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"

#if WITH_DEV_AUTOMATION_TESTS

namespace UE::HeroesOfLiberty::Tests::CombatSound
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;

	/** A unit of Type born for Owner at Location, its identifier a multiple of 4 (it searches each step: HOLRegicideTests). */
	uint32 PlaceUnit(UHOLUnitSubsystem& Units, const FName Type, const int32 Owner, const FVector& Location)
	{
		for (int32 Attempt = 0; Attempt < 8; ++Attempt)
		{
			TArray<uint32> Before;
			Units.GetAllUnitIds(Before);
			FHOLUnitSpawnRequest Request;
			Request.TypeName = Type;
			Request.Count = 1;
			Request.OwnerPlayer = static_cast<uint8>(Owner);
			Request.Center = Location;
			Units.RequestUnits(Request);
			Units.ServeBirthRequests();
			TArray<uint32> After;
			Units.GetAllUnitIds(After);
			uint32 Born = 0;
			for (const uint32 Id : After)
			{
				Born = Before.Contains(Id) ? Born : Id;
			}
			if (Born == 0 || Born % 4 == 0)
			{
				return Born;
			}
			const uint32 Again[] = { Born };
			Units.RequestDestroyUnits(Again);
			Units.FlushDestructions();
		}
		return 0;
	}
}

// AR6-c (ArtistesInProgress.md): the combat sound events come from the real simulation: two Men-at-arms fighting through the
// combat processor raise ONE Attack event per blow (the number of blows counted by the processor itself, not per step), and the
// bodies HOLCorpse::Lay lays raise one Death event each (the number of bodies made by Lay). A game world has the subsystem (solo /
// host / client), a dedicated server does not.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCombatSoundEventsTest, "HeroesOfLiberty.Combat.SoundEvents", UE::HeroesOfLiberty::Tests::CombatSound::Flags)

bool FHOLCombatSoundEventsTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::CombatSound;

	IConsoleVariable* CombatEnabled = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Combat.Enabled"));
	if (!TestNotNull(TEXT("hol.Combat.Enabled"), CombatEnabled))
	{
		return false;
	}
	const int32 FormerEnabled = CombatEnabled->GetInt();
	CombatEnabled->Set(1, ECVF_SetByCode);

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
	UHOLCombatSoundSubsystem* Sounds = World->GetSubsystem<UHOLCombatSoundSubsystem>();
	if (TestNotNull(TEXT("units"), Units) && TestNotNull(TEXT("simulation"), Simulation) && TestNotNull(TEXT("entities"), EntitySubsystem)
		&& TestNotNull(TEXT("the combat sounds in a game world"), Sounds))
	{
		TSharedPtr<FMassEntityManager> EntityManager = EntitySubsystem->GetMutableEntityManager().AsShared();
		UHOLCombatProcessor* Combat = NewObject<UHOLCombatProcessor>(Simulation);
		Combat->CallInitialize(Simulation, EntityManager.ToSharedRef());
		const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
		int64 Step = 0;
		const auto RunStep = [Simulation, Units, Combat, &EntityManager, StepSeconds, &Step]
		{
			++Step;
			Simulation->GetOnStepStarted().Broadcast(Step);
			Units->ServeBirthRequests();
			FMassProcessingContext ProcessingContext(EntityManager, StepSeconds);
			UE::Mass::Executor::Run(*Combat, ProcessingContext);
			Units->FlushDestructions();
			Simulation->GetOnStepEnded().Broadcast(Step);
		};

		const uint32 Soldier = PlaceUnit(*Units, FName(TEXT("ManAtArms")), 0, FVector(0.0, 0.0, 0.0));
		const uint32 Foe = PlaceUnit(*Units, FName(TEXT("ManAtArms")), 1, FVector(150.0, 0.0, 0.0));
		TestTrue(TEXT("two Men-at-arms born"), Soldier != 0 && Foe != 0);

		// Bound as the game screen binds it: what reaches the script is what is counted.
		int32 Heard = 0;
		const int64 HitsBefore = UHOLCombatProcessor::GetTotalHits();
		const int32 AttacksBefore = Sounds->GetEventCount(UHOLCombatSoundSubsystem::AttackSlot);
		const int32 Steps = FMath::CeilToInt(10.f / StepSeconds);
		for (int32 Index = 0; Index < Steps; ++Index)
		{
			RunStep();
		}
		const int64 Hits = UHOLCombatProcessor::GetTotalHits() - HitsBefore;
		const int32 Attacks = Sounds->GetEventCount(UHOLCombatSoundSubsystem::AttackSlot) - AttacksBefore;
		TestTrue(TEXT("they strike in 10 s"), Hits > 0);
		TestEqual(TEXT("one Attack sound event per blow (the processor's count)"), static_cast<int64>(Attacks), Hits);
		TestTrue(TEXT("a blow is not a step: fewer events than steps x fighters"), Attacks < Steps * 2);
		Heard = Attacks;

		// Two bodies laid (a death each): one Death event each, at the body's place.
		TArray<FHOLCorpseSeed> Seeds;
		for (int32 Slot = 0; Slot < 2; ++Slot)
		{
			FHOLCorpseSeed& Seed = Seeds.AddDefaulted_GetRef();
			Seed.TypeName = FName(TEXT("ManAtArms"));
			Seed.Corpse.TypeName = Seed.TypeName;
			Seed.Corpse.OwnerPlayer = static_cast<uint8>(Slot);
			Seed.Corpse.Base = FTransform(FVector(1000.0 * (Slot + 1), 0.0, 0.0));
		}
		const int32 DeathsBefore = Sounds->GetEventCount(UHOLCombatSoundSubsystem::DeathSlot);
		TArray<FMassEntityHandle> Bodies;
		HOLCorpse::Lay(EntitySubsystem->GetMutableEntityManager(), *Units, Seeds, &Bodies);
		TestTrue(TEXT("bodies laid"), Bodies.Num() > 0);
		TestEqual(TEXT("one Death sound event per body laid"), Sounds->GetEventCount(UHOLCombatSoundSubsystem::DeathSlot) - DeathsBefore, Bodies.Num());
		TestTrue(TEXT("the attack events were heard"), Heard > 0);
	}
	CombatEnabled->Set(FormerEnabled, ECVF_SetByCode);
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

// AR6-d (ArtistesInProgress.md): an order of the local player raises one Order sound event of the type of the first commanded unit this machine knows
// (HOLUnitView::Find), nothing without a unit; a foundation laid raises one Construction event of its building type. Counted by the subsystem itself.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLOrderSoundEventsTest, "HeroesOfLiberty.Audio.OrderSoundEvents", UE::HeroesOfLiberty::Tests::CombatSound::Flags)

bool FHOLOrderSoundEventsTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::CombatSound;

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UHOLCombatSoundSubsystem* Sounds = World->GetSubsystem<UHOLCombatSoundSubsystem>();
	if (TestNotNull(TEXT("units"), Units) && TestNotNull(TEXT("the sound subsystem in a game world"), Sounds))
	{
		const FName ManAtArms(TEXT("ManAtArms"));
		const FName House(TEXT("House"));
		const uint32 Soldier = PlaceUnit(*Units, ManAtArms, 0, FVector(0.0, 0.0, 0.0));
		TestTrue(TEXT("a Man-at-arms born"), Soldier != 0);
		const uint32 Ids[] = { Soldier };
		TestEqual(TEXT("the first unit's type"), UHOLCombatSoundSubsystem::GetFirstUnitType(World, Ids), ManAtArms);
		TestEqual(TEXT("no unit: no type"), UHOLCombatSoundSubsystem::GetFirstUnitType(World, TConstArrayView<uint32>()), FName(NAME_None));

		const int32 OrdersBefore = Sounds->GetEventCount(UHOLCombatSoundSubsystem::OrderSlot);
		const int32 TypedBefore = Sounds->GetEventCountFor(ManAtArms, UHOLCombatSoundSubsystem::OrderSlot);
		UHOLCombatSoundSubsystem::RaiseOrder(World, UHOLCombatSoundSubsystem::MoveKind, Ids, FVector(500.0, 0.0, 0.0));
		TestEqual(TEXT("one Order event per order"), Sounds->GetEventCount(UHOLCombatSoundSubsystem::OrderSlot) - OrdersBefore, 1);
		TestEqual(TEXT("the Order event is the Man-at-arms'"), Sounds->GetEventCountFor(ManAtArms, UHOLCombatSoundSubsystem::OrderSlot) - TypedBefore, 1);
		UHOLCombatSoundSubsystem::RaiseOrder(World, UHOLCombatSoundSubsystem::MoveKind, TConstArrayView<uint32>(), FVector::ZeroVector);
		TestEqual(TEXT("an order without units rings nothing"), Sounds->GetEventCount(UHOLCombatSoundSubsystem::OrderSlot) - OrdersBefore, 1);

		const int32 PlacedBefore = Sounds->GetEventCountFor(House, UHOLCombatSoundSubsystem::ConstructionSlot);
		UHOLCombatSoundSubsystem::RaisePlacement(World, House, FVector(2000.0, 0.0, 0.0));
		TestEqual(TEXT("a foundation laid rings its building's Construction once"), Sounds->GetEventCountFor(House, UHOLCombatSoundSubsystem::ConstructionSlot) - PlacedBefore, 1);
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

// ELROND-1445 (prio:6, Necromancer): in solo nobody drains UHOLUnitSubsystem::BodiesTaken (the reception's ReadSlots needs a replicator), so a body
// the script raised stayed lying. TakeDeath in a standalone world takes the nearest body of the dead unit's owner within 200 cm off the field at once.
// The REAL chain: PlaceUnit -> RecordUnitDeath (the log the script reads) -> HOLCorpse::Lay (the body) -> TakeDeath.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLRaisedBodyLeavesInSoloTest, "HeroesOfLiberty.Animation.Corpse.RaisedBodyLeavesInSolo", UE::HeroesOfLiberty::Tests::CombatSound::Flags)

bool FHOLRaisedBodyLeavesInSoloTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::CombatSound;

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
	if (TestNotNull(TEXT("units"), Units) && TestNotNull(TEXT("entities"), EntitySubsystem))
	{
		TestEqual(TEXT("a world with no network driver is standalone"), static_cast<int32>(World->GetNetMode()), static_cast<int32>(NM_Standalone));
		FMassEntityManager& EntityManager = EntitySubsystem->GetMutableEntityManager();
		const FVector Fell(500.0, 0.0, 0.0);
		const uint32 Dead = PlaceUnit(*Units, FName(TEXT("ManAtArms")), 1, Fell);
		if (TestTrue(TEXT("a Man-at-arms of slot 1 born"), Dead != 0))
		{
			Units->RecordUnitDeath(Dead, Fell);
			TArray<FHOLUnitDeathRecord> Deaths;
			Units->GetDeathLog(Deaths);
			if (TestEqual(TEXT("one death logged"), Deaths.Num(), 1))
			{
				// Bodies laid: the dead unit's (slot 1, where it fell), another of slot 1 far away, one of slot 0 on the spot.
				TArray<FHOLCorpseSeed> Seeds;
				const auto AddSeed = [&Seeds](const uint8 Owner, const FVector& Place)
				{
					FHOLCorpseSeed& Seed = Seeds.AddDefaulted_GetRef();
					Seed.TypeName = FName(TEXT("ManAtArms"));
					Seed.Corpse.TypeName = Seed.TypeName;
					Seed.Corpse.OwnerPlayer = Owner;
					Seed.Corpse.Base = FTransform(Place);
				};
				AddSeed(1, Fell);
				AddSeed(1, FVector(5000.0, 0.0, 0.0));
				AddSeed(0, Fell);
				TArray<FMassEntityHandle> Bodies;
				HOLCorpse::Lay(EntityManager, *Units, Seeds, &Bodies);
				if (TestEqual(TEXT("three bodies laid"), Bodies.Num(), 3))
				{
					// Lay groups by template: find each body by its place and owner, not by its order.
					FMassEntityHandle Own, Far, Other;
					for (const FMassEntityHandle Body : Bodies)
					{
						const FHOLCorpseFragment& Fragment = EntityManager.GetFragmentDataChecked<FHOLCorpseFragment>(Body);
						(Fragment.OwnerPlayer == 0 ? Other : (Fragment.Base.GetLocation().X > 1000.0 ? Far : Own)) = Body;
					}
					TestTrue(TEXT("the raised unit's body is lying"), EntityManager.IsEntityValid(Own));
					TestTrue(TEXT("the script raises the body (TakeDeath on the logged death)"), Units->TakeDeath(Deaths[0].Sequence));
					TestFalse(TEXT("the raised body leaves the field in solo"), EntityManager.IsEntityValid(Own));
					TestTrue(TEXT("another body of the owner, 4500 cm away, stays"), EntityManager.IsEntityValid(Far));
					TestTrue(TEXT("a body of another owner on the spot stays"), EntityManager.IsEntityValid(Other));
				}
			}
		}
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

// GALADRIEL-1235 (prio:62, Legions tier 3, D184): the Abomination bursts into corpses when it dies: HOLCorpse::AbominationBurst bodies of its owner around where it fell,
// never beyond the owner's cap (script rule HOLAbomination::CorpsesOnDeath through the board's ScriptAbominationCorpses). The REAL chain: PlaceUnit (Abomination) ->
// 0 health -> MarkUnitDying -> RequestDestroyUnits -> FlushDestructions (CollectSeeds + CollectBurst + Lay) -> the bodies that lie. A Man-at-arms bursts into nothing.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLAbominationBurstTest, "HeroesOfLiberty.Animation.Corpse.AbominationBursts", UE::HeroesOfLiberty::Tests::CombatSound::Flags)

bool FHOLAbominationBurstTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::CombatSound;

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
	if (TestNotNull(TEXT("units"), Units) && TestNotNull(TEXT("entities"), EntitySubsystem))
	{
		FMassEntityManager& EntityManager = EntitySubsystem->GetMutableEntityManager();
		const FVector Fell(800.0, 0.0, 0.0);
		// A unit of slot 0 killed where it stands (0 health, as the combat leaves it), flushed as the simulation does; returns the bodies of slot 0 it left.
		const auto KillAndCount = [&](const FName Type) -> int32
		{
			const int32 Before = HOLCorpse::CountBodiesOf(EntityManager, 0);
			const uint32 Id = PlaceUnit(*Units, Type, 0, Fell);
			if (TestTrue(*FString::Printf(TEXT("a %s of slot 0 born"), *Type.ToString()), Id != 0))
			{
				EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Units->FindEntity(Id)).CurrentHealth = 0.f;
				Units->MarkUnitDying(Id);
				const uint32 Doomed[] = { Id };
				Units->RequestDestroyUnits(Doomed);
				Units->FlushDestructions();
			}
			return HOLCorpse::CountBodiesOf(EntityManager, 0) - Before;
		};
		TestTrue(TEXT("the Abomination dies: at least its burst of corpses lies (the body of its own is optional)"), KillAndCount(FName(TEXT("Abomination"))) >= HOLCorpse::AbominationBurst);
		// Each body lies where it fell, within the burst's ring (+ the body's own at the centre).
		bool bAllNear = true;
		FMassEntityQuery Query(EntityManager.AsShared());
		Query.AddTagRequirement<FHOLCorpseTag>(EMassFragmentPresence::All);
		Query.AddRequirement<FHOLCorpseFragment>(EMassFragmentAccess::ReadOnly);
		FMassExecutionContext ExecutionContext(EntityManager);
		Query.ForEachEntityChunk(ExecutionContext, [&](FMassExecutionContext& Chunk)
		{
			for (const FHOLCorpseFragment& Body : Chunk.GetFragmentView<FHOLCorpseFragment>())
			{
				bAllNear = bAllNear && FVector::DistXY(Body.Base.GetLocation(), Fell) <= HOLCorpse::BurstRadiusCm + 50.f;
			}
		});
		TestTrue(TEXT("every body lies within the burst ring of where the Abomination fell"), bAllNear);
		TestTrue(TEXT("a Man-at-arms dying leaves at most its own body (no burst)"), KillAndCount(FName(TEXT("ManAtArms"))) <= 1);
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

// GALADRIEL-1300 (prio:62, Legions tier 3, D184): the Cursed Cemetery raises an ENEMY that dies in its zone as a TEMPORARY Skeleton of the Cemetery's owner
// (script rule HOLCursedCemetery::DeathsThatRise through UHOLSpecializationSubsystem::RiseCemeteriesOf, called by FlushDestructions), who is removed alive once its
// time is up (UHOLUnitSubsystem::ExpireTemporaryUnits); an ALLY dying there raises nothing. The REAL chain: PlaceUnit -> RecordUnitDeath -> 0 health ->
// MarkUnitDying -> RequestDestroyUnits -> FlushDestructions -> ServeBirthRequests -> the living units of the owner.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLCursedCemeteryRisesTest, "HeroesOfLiberty.Animation.Corpse.CursedCemeteryRises", UE::HeroesOfLiberty::Tests::CombatSound::Flags)

bool FHOLCursedCemeteryRisesTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::CombatSound;

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
	if (TestNotNull(TEXT("units"), Units) && TestNotNull(TEXT("entities"), EntitySubsystem) && TestNotNull(TEXT("the script board"), UHOLSpecializationSubsystem::Find(World)))
	{
		FMassEntityManager& EntityManager = EntitySubsystem->GetMutableEntityManager();
		AHOLBuilding* Cemetery = World->SpawnActor<AHOLBuilding>(FVector(500.0, 0.0, 0.0), FRotator::ZeroRotator);
		if (TestNotNull(TEXT("a Cursed Cemetery of seat 0"), Cemetery))
		{
			Cemetery->Setup(FName(TEXT("CursedCemetery")), 0, 0);
			const FVector Fell(800.0, 0.0, 0.0);
			// The living units of seat 0 (the births served first).
			const auto LivingOfSeatZero = [&]() -> int32
			{
				Units->ServeBirthRequests();
				int32 Count = 0;
				Units->ForEachLivingUnit([&Count](const uint8 Owner, const FVector&) { Count += Owner == 0 ? 1 : 0; });
				return Count;
			};
			// A unit of Owner killed where it stands (0 health, its death logged as the combat does), flushed as the simulation does.
			const auto Kill = [&](const int32 Owner)
			{
				const uint32 Id = PlaceUnit(*Units, FName(TEXT("ManAtArms")), Owner, Fell);
				if (TestTrue(TEXT("a victim born"), Id != 0))
				{
					EntityManager.GetFragmentDataChecked<FHOLUnitStateFragment>(Units->FindEntity(Id)).CurrentHealth = 0.f;
					Units->RecordUnitDeath(Id, Fell);
					Units->MarkUnitDying(Id);
					const uint32 Doomed[] = { Id };
					Units->RequestDestroyUnits(Doomed);
					Units->FlushDestructions();
				}
			};
			TestEqual(TEXT("no unit of seat 0 to begin with"), LivingOfSeatZero(), 0);
			Kill(0);
			TestEqual(TEXT("an ally of seat 0 dying in the zone raises nothing"), LivingOfSeatZero(), 0);
			Kill(1);
			TestEqual(TEXT("an enemy dying in the zone rises as ONE Skeleton of seat 0"), LivingOfSeatZero(), 1);
			Units->ExpireTemporaryUnits(World->GetTimeSeconds() + 31.0);
			Units->FlushDestructions();
			TestEqual(TEXT("the temporary Skeleton is removed alive once its ~30 s are up"), LivingOfSeatZero(), 0);
			Cemetery->Destroy();
			Kill(1);
			TestEqual(TEXT("no Cemetery standing: an enemy dying raises nothing"), LivingOfSeatZero(), 0);
		}
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

#endif
