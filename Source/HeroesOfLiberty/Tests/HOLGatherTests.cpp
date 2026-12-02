// Copyright Epic Games, Inc. All Rights Reserved.

#include "Buildings/HOLBuilding.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Commands/HOLPlayerOrders.h"
#include "Commands/HOLUnitOrderProcessor.h"
#include "Engine/DataTable.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "MassCommonFragments.h"
#include "MassEntitySubsystem.h"
#include "MassExecutor.h"
#include "MassProcessingContext.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchConfig.h"
#include "Match/HOLPlayerState.h"
#include "Match/HOLSiteView.h"
#include "Simulation/HOLSiteSubsystem.h"
#include "Misc/AutomationTest.h"
#include "Misc/ScopeExit.h"
#include "Resources/HOLSourceLayout.h"
#include "Resources/HOLSourceSubsystem.h"
#include "Resources/HOLSourceTypes.h"
#include "Simulation/HOLCrusadeSubsystem.h"
#include "Simulation/HOLGatherProcessor.h"
#include "Simulation/HOLGatherRules.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"

#if WITH_DEV_AUTOMATION_TESTS

// J5 checks (D299): the gathering rules (D296) and the provisional values of the tables (D296, D297).
namespace UE::HeroesOfLiberty::Tests::Gather
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;

	/** The fixed step of D217 (20 Hz). */
	constexpr float TestStepSeconds = 0.05f;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGatherTablesTest, "HeroesOfLiberty.Gather.Tables", UE::HeroesOfLiberty::Tests::Gather::Flags)
bool FHOLGatherTablesTest::RunTest(const FString& Parameters)
{
	struct FExpectedSource
	{
		FName Name;
		EHOLResource Resource;
		int32 Amount;
	};
	const FExpectedSource Expected[] = {
		{ HOLSourceTypeNames::Tree, EHOLResource::Wood, 100 },
		{ HOLSourceTypeNames::BerryBush, EHOLResource::Food, 300 },
		{ HOLSourceTypeNames::StoneVein, EHOLResource::Stone, 3000 },
		{ HOLSourceTypeNames::GoldVein, EHOLResource::Gold, 3000 },
		// M-Q9: the veins in other sizes (small 500, medium 1 000, big 5 000), the same behaviour as the standard ones.
		{ HOLSourceTypeNames::StoneVeinSmall, EHOLResource::Stone, 2000 },
		{ HOLSourceTypeNames::StoneVeinMedium, EHOLResource::Stone, 2500 },
		{ HOLSourceTypeNames::StoneVeinBig, EHOLResource::Stone, 4000 },
		{ HOLSourceTypeNames::GoldVeinSmall, EHOLResource::Gold, 2000 },
		{ HOLSourceTypeNames::GoldVeinMedium, EHOLResource::Gold, 2500 },
		{ HOLSourceTypeNames::GoldVeinBig, EHOLResource::Gold, 4000 },
	};
	for (const FExpectedSource& Source : Expected)
	{
		const FString Name = Source.Name.ToString();
		const FHOLSourceTypeRow* Row = UHOLSourceSettings::FindType(Source.Name);
		if (TestNotNull(*FString::Printf(TEXT("%s in the source type table"), *Name), Row))
		{
			TestEqual(*FString::Printf(TEXT("%s: resource"), *Name), int32(Row->Resource), int32(Source.Resource));
			TestEqual(*FString::Printf(TEXT("%s: amount (D297)"), *Name), Row->Amount, Source.Amount);
			TestTrue(*FString::Printf(TEXT("%s: a body"), *Name), Row->Radius > 0.f);
			// The map's sources keep their behaviour (IA1.2): places all around, own rate, used up, placed by the map.
			TestEqual(*FString::Printf(TEXT("%s: places all around"), *Name), Row->Places, 0);
			TestEqual(*FString::Printf(TEXT("%s: rate scale 1"), *Name), Row->RateScale, 1.f);
			TestFalse(*FString::Printf(TEXT("%s: used up"), *Name), Row->Endless);
			TestFalse(*FString::Printf(TEXT("%s: not linked"), *Name), Row->Linked);
		}
	}

	// The farm's field (IA1.2): food, one place, endless, linked to its building, 0.55/s for the Peasant (his 0.7/s
	// through the row's GatherRate, the one rate function of the gathering, F3).
	const FHOLSourceTypeRow* Field = UHOLSourceSettings::FindType(HOLSourceTypeNames::FarmField);
	if (TestNotNull(TEXT("FarmField in the source type table"), Field))
	{
		TestEqual(TEXT("FarmField: resource"), int32(Field->Resource), int32(EHOLResource::Food));
		TestTrue(TEXT("FarmField: a body"), Field->Radius > 0.f);
		TestEqual(TEXT("FarmField: one place"), Field->Places, 1);
		TestTrue(TEXT("FarmField: endless"), Field->Endless);
		TestTrue(TEXT("FarmField: linked"), Field->Linked);
		const UDataTable* Units = GetDefault<UHOLSimulationSettings>()->UnitTypesTable.LoadSynchronous();
		const FHOLUnitTypeRow* Farmer = Units ? Units->FindRow<FHOLUnitTypeRow>(TEXT("Peasant"), TEXT("Gather test")) : nullptr;
		if (TestNotNull(TEXT("Peasant for the farm rate"), Farmer))
		{
			const FHOLUnitTypeConstants Constants = Farmer->ToConstants(TEXT("Peasant"));
			TestEqual(TEXT("FarmField: the Peasant gathers 0.55/s, exactly"),
				Field->GatherRate(Constants.GatherRates[EHOLResource::Food]), 0.55f, 0.f);
		}
	}

	const UDataTable* UnitTypes = GetDefault<UHOLSimulationSettings>()->UnitTypesTable.LoadSynchronous();
	if (TestNotNull(TEXT("unit type table"), UnitTypes))
	{
		const FHOLUnitTypeRow* Peasant = UnitTypes->FindRow<FHOLUnitTypeRow>(TEXT("Peasant"), TEXT("Gather test"));
		if (TestNotNull(TEXT("Peasant in the unit type table"), Peasant))
		{
			TestEqual(TEXT("Peasant carries 10 (D296)"), Peasant->CarryCapacity, 10);
			TestTrue(TEXT("Peasant gathers the 4 resources at 0.7/s (D296)"), Peasant->GatherRates == FHOLResourceRates(0.7f, 0.7f, 0.7f, 0.7f));
			const FHOLUnitTypeConstants Constants = Peasant->ToConstants(TEXT("Peasant"));
			TestEqual(TEXT("carry reaches the shared fragment"), Constants.CarryCapacity, 10);
			TestEqual(TEXT("wood rate reaches the shared fragment"), Constants.GatherRates[EHOLResource::Wood], 0.7f);
		}
		const FHOLUnitTypeRow* Infantry = UnitTypes->FindRow<FHOLUnitTypeRow>(TEXT("LightInfantry"), TEXT("Gather test"));
		if (TestNotNull(TEXT("LightInfantry in the unit type table"), Infantry))
		{
			TestEqual(TEXT("a soldier carries nothing"), Infantry->CarryCapacity, 0);
			TestTrue(TEXT("a soldier gathers nothing"), Infantry->GatherRates == FHOLResourceRates());
		}
	}

	const FHOLBuildingTypeRow* MainCentre = UHOLBuildingSettings::FindType(HOLBuildingTypeNames::MainCentre);
	if (TestNotNull(TEXT("main centre in the building type table"), MainCentre))
	{
		TestTrue(TEXT("the main centre takes the four resources (D295)"), MainCentre->AcceptsResource(EHOLResource::Food)
			&& MainCentre->AcceptsResource(EHOLResource::Wood) && MainCentre->AcceptsResource(EHOLResource::Stone)
			&& MainCentre->AcceptsResource(EHOLResource::Gold));
	}
	return true;
}

// M-Q9: each size of vein, placed by a map on the real source registry, holds its amount, is gathered load by load (the
// Peasant's 10) down to nothing and then leaves the map: the whole amount comes out, no more.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGatherVeinSizesTest, "HeroesOfLiberty.Gather.VeinSizes", UE::HeroesOfLiberty::Tests::Gather::Flags)
bool FHOLGatherVeinSizesTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Gather;
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	UHOLSourceSubsystem* Registry = World->GetSubsystem<UHOLSourceSubsystem>();
	AHOLSourceLayout* Layout = World->SpawnActor<AHOLSourceLayout>();
	const FArrayProperty* LayoutSources = FindFProperty<FArrayProperty>(AHOLSourceLayout::StaticClass(), TEXT("Sources"));
	if (TestNotNull(TEXT("source registry"), Registry) && TestNotNull(TEXT("map layout"), Layout) && TestNotNull(TEXT("the layout's source list"), LayoutSources))
	{
		struct FSize
		{
			FName Type;
			EHOLResource Resource;
			int32 Amount;
		};
		const FSize Sizes[] = {
			{ HOLSourceTypeNames::StoneVeinSmall, EHOLResource::Stone, 2000 }, { HOLSourceTypeNames::StoneVeinMedium, EHOLResource::Stone, 2500 },
			{ HOLSourceTypeNames::StoneVein, EHOLResource::Stone, 3000 }, { HOLSourceTypeNames::StoneVeinBig, EHOLResource::Stone, 4000 },
			{ HOLSourceTypeNames::GoldVeinSmall, EHOLResource::Gold, 2000 }, { HOLSourceTypeNames::GoldVeinMedium, EHOLResource::Gold, 2500 },
			{ HOLSourceTypeNames::GoldVein, EHOLResource::Gold, 3000 }, { HOLSourceTypeNames::GoldVeinBig, EHOLResource::Gold, 4000 },
		};
		TArray<FHOLPlacedSource>& Placed = *LayoutSources->ContainerPtrToValuePtr<TArray<FHOLPlacedSource>>(Layout);
		for (int32 Number = 0; Number < UE_ARRAY_COUNT(Sizes); ++Number)
		{
			Placed.Add(FHOLPlacedSource{ Sizes[Number].Type, FVector(3000.0 * Number, 0.0, 0.0) });
		}
		Registry->OnWorldBeginPlay(*World);
		TestEqual(TEXT("every vein placed"), Registry->GetSources().Num(), int32(UE_ARRAY_COUNT(Sizes)));
		for (int32 Number = 0; Number < Registry->GetSources().Num() && Number < UE_ARRAY_COUNT(Sizes); ++Number)
		{
			const FHOLSource& Vein = Registry->GetSources()[Number];
			const FString Name = Sizes[Number].Type.ToString();
			TestEqual(*FString::Printf(TEXT("%s: resource"), *Name), int32(Vein.Resource), int32(Sizes[Number].Resource));
			TestEqual(*FString::Printf(TEXT("%s: amount"), *Name), Vein.Remaining, Sizes[Number].Amount);
			TestTrue(*FString::Printf(TEXT("%s stands"), *Name), Vein.IsStanding());
			TestTrue(*FString::Printf(TEXT("%s: a bigger pile has a bigger body, up to the standard's"), *Name), Vein.Radius > 0.f);

			// Gathered by loads of 10 (a Peasant), then by the processor's rule: the whole amount comes out, and the vein is used up.
			int32 Taken = 0;
			while (Registry->GetSources()[Number].IsStanding() && Taken <= Sizes[Number].Amount + 20)
			{
				Taken += Registry->Take(Number, 10);
			}
			TestEqual(*FString::Printf(TEXT("%s: all of it taken, no more"), *Name), Taken, Sizes[Number].Amount);
			TestFalse(*FString::Printf(TEXT("%s: used up"), *Name), Registry->GetSources()[Number].IsStanding());

			FHOLGatherLoad Load;
			HOLGather::StartGathering(Load, Sizes[Number].Resource);
			int32 Remaining = Sizes[Number].Amount;
			int32 Gathered = 0;
			for (int32 Step = 0; Step < 2000000 && Remaining > 0; ++Step)
			{
				Gathered += HOLGather::Gather(Load, Sizes[Number].Resource, 0.7f, TestStepSeconds, 10, Remaining);
				if (HOLGather::IsFull(Load, 10))
				{
					Load = FHOLGatherLoad();
					HOLGather::StartGathering(Load, Sizes[Number].Resource);
				}
			}
			TestEqual(*FString::Printf(TEXT("%s: a Peasant gathers it to its end"), *Name), Gathered, Sizes[Number].Amount);
			TestEqual(*FString::Printf(TEXT("%s: nothing left"), *Name), Remaining, 0);
		}
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

// IA1.2 F2: a farm field on the real source registry, in a test world. Added by code with its owner, it has no shape and
// no hole in the navmesh (its farm stands for it), the map never places one, gathering never counts it down, and
// RemoveSource takes it off the map (its index kept, skipped like a used-up source). The map's tree is untouched.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGatherLinkedSourceTest, "HeroesOfLiberty.Gather.LinkedSource", UE::HeroesOfLiberty::Tests::Gather::Flags)
bool FHOLGatherLinkedSourceTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	UHOLSourceSubsystem* Registry = World->GetSubsystem<UHOLSourceSubsystem>();
	AHOLSourceLayout* Layout = World->SpawnActor<AHOLSourceLayout>();
	const FArrayProperty* LayoutSources = FindFProperty<FArrayProperty>(AHOLSourceLayout::StaticClass(), TEXT("Sources"));
	if (TestNotNull(TEXT("source registry"), Registry) && TestNotNull(TEXT("map layout"), Layout)
		&& TestNotNull(TEXT("the layout's source list"), LayoutSources))
	{
		// The map asks for a tree and a farm field: only the tree is placed.
		TArray<FHOLPlacedSource>& Placed = *LayoutSources->ContainerPtrToValuePtr<TArray<FHOLPlacedSource>>(Layout);
		Placed.Add(FHOLPlacedSource{ HOLSourceTypeNames::Tree, FVector(0.0, 0.0, 0.0) });
		Placed.Add(FHOLPlacedSource{ HOLSourceTypeNames::FarmField, FVector(600.0, 0.0, 0.0) });
		Registry->OnWorldBeginPlay(*World);
		TestEqual(TEXT("the map placed its tree, not its farm field"), Registry->GetSources().Num(), 1);
		const int32 Tree = 0;
		const int32 TreeAmount = Registry->GetSources().IsValidIndex(Tree) ? Registry->GetSources()[Tree].Remaining : 0;
		TestTrue(TEXT("the map's tree belongs to no one"), Registry->GetSources().IsValidIndex(Tree)
			&& Registry->GetSources()[Tree].OwnerSlot == FHOLSource::NoOwner);

		const int32 Farm = Registry->AddSource(HOLSourceTypeNames::FarmField, FVector(2000.0, 0.0, 0.0), INDEX_NONE, 2);
		if (TestTrue(TEXT("a farm field added by code"), Registry->GetSources().IsValidIndex(Farm)))
		{
			const FHOLSource& Field = Registry->GetSources()[Farm];
			TestEqual(TEXT("the farm field's owner"), static_cast<int32>(Field.OwnerSlot), 2);
			TestTrue(TEXT("the farm field stands"), Field.IsStanding());
			TestEqual(TEXT("two standing"), Registry->GetNumStanding(), 2);
			const FString Report = Registry->MakeReport();
			AddInfo(Report);
			TestTrue(TEXT("the farm field has no shape and no hole: shown 1, navmesh 1 (the tree alone)"),
				Report.EndsWith(TEXT("; shown 1, navmesh 1")));
			TestTrue(TEXT("the report says it is endless"), Report.Contains(TEXT("FarmField 1: endless")));
			TestEqual(TEXT("the food nearest the field: the field"), Registry->FindNearestStanding(FVector(2000.0, 0.0, 0.0), EHOLResource::Food), Farm);

			// Gathering takes from it many times: it gives all that is asked and never goes down.
			const int32 Before = Field.Remaining;
			int32 Taken = 0;
			for (int32 Load = 0; Load < 100; ++Load)
			{
				Taken += Registry->Take(Farm, 10);
			}
			TestEqual(TEXT("100 loads of 10 taken from the endless field"), Taken, 1000);
			TestEqual(TEXT("its remaining unchanged"), Registry->GetSources()[Farm].Remaining, Before);
			TestTrue(TEXT("still standing"), Registry->GetSources()[Farm].IsStanding());
			TestEqual(TEXT("a huge take given whole, not counted down"), Registry->Take(Farm, MAX_int32), MAX_int32);
			TestTrue(TEXT("still standing after it"), Registry->GetSources()[Farm].IsStanding());

			// The farm dies: its field leaves the map.
			TestTrue(TEXT("the field removed"), Registry->RemoveSource(Farm));
			TestFalse(TEXT("no longer standing"), Registry->GetSources()[Farm].IsStanding());
			TestEqual(TEXT("its index kept"), Registry->GetSources().Num(), 2);
			TestEqual(TEXT("one standing: the tree"), Registry->GetNumStanding(), 1);
			TestEqual(TEXT("no food left near it"), Registry->FindNearestStanding(FVector(2000.0, 0.0, 0.0), EHOLResource::Food), INDEX_NONE);
			TestEqual(TEXT("the nearest source: the tree"), Registry->FindNearestStanding(FVector(2000.0, 0.0, 0.0)), Tree);
			TestEqual(TEXT("nothing taken from a removed field"), Registry->Take(Farm, 10), 0);
			TestFalse(TEXT("removed twice: no"), Registry->RemoveSource(Farm));
			const FString After = Registry->MakeReport();
			AddInfo(After);
			TestTrue(TEXT("the report: one standing of two, the tree still shown"), After.Contains(TEXT(": 1 standing of 2 ("))
				&& After.EndsWith(TEXT("; shown 1, navmesh 1")) && !After.Contains(TEXT("FarmField")));
			TestTrue(TEXT("the map's tree untouched"), Registry->GetSources()[Tree].IsStanding()
				&& Registry->GetSources()[Tree].Remaining == TreeAmount && TreeAmount > 0);
		}
		TestFalse(TEXT("nothing removed at a bad index"), Registry->RemoveSource(99));
	}
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

// IA1.2 F3: farm fields on the real chain, as a match's server: a test world, the order queue (HOLPlayerOrders, what the
// controller's RPCs and the AI call), the order processor then the gathering at the fixed step (no movement runs: the
// Peasants are set down touching their sources).
namespace UE::HeroesOfLiberty::Tests::GatherFarm
{
	const FName Peasant(TEXT("Peasant"));

	/** TestSteps the gatherers work (10 s at 20 Hz): a Peasant's load of 10 is not full yet, at a field nor at the berries. */
	constexpr int32 TestSteps = 200;

	/** The test world: a game state (slot 0 human, slot 1 AI), the subsystems, slot 0's mill and the step's processors. */
	struct FFarmWorld
	{
		UWorld* World = nullptr;
		UHOLUnitSubsystem* Units = nullptr;
		UHOLSourceSubsystem* Sources = nullptr;
		TSharedPtr<FMassEntityManager> EntityManager;
		UHOLGatherProcessor* Gather = nullptr;
		UHOLUnitOrderProcessor* Orders = nullptr;
		AHOLBuilding* Mill = nullptr;

		FFarmWorld()
		{
			World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
			FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
			Context.SetCurrentWorld(World);
			World->InitializeActorsForPlay(FURL());
			AHOLGameState* State = World->SpawnActor<AHOLGameState>();
			Units = World->GetSubsystem<UHOLUnitSubsystem>();
			Sources = World->GetSubsystem<UHOLSourceSubsystem>();
			UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>();
			UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
			if (!State || !Units || !Sources || !Simulation || !EntitySubsystem)
			{
				return;
			}
			FHOLMatchConfig Config = FHOLMatchConfig::MakeDefault();
			for (int32 Index = 0; Index < Config.Slots.Num(); ++Index)
			{
				Config.Slots[Index].State = Index == 0 ? EHOLSlotState::Human : (Index == 1 ? EHOLSlotState::AI : EHOLSlotState::Closed);
			}
			State->InitVictory(Config);
			Sources->OnWorldBeginPlay(*World);
			// Slot 0's deposit of food, finished: its farms' spots face it.
			Mill = World->SpawnActor<AHOLBuilding>(FVector(0.0, 0.0, 0.0), FRotator::ZeroRotator);
			if (Mill)
			{
				Mill->Setup(HOLBuildingTypeNames::Mill, 0, 0);
			}
			EntityManager = EntitySubsystem->GetMutableEntityManager().AsShared();
			Gather = NewObject<UHOLGatherProcessor>(Simulation);
			Gather->CallInitialize(Simulation, EntityManager.ToSharedRef());
			Orders = NewObject<UHOLUnitOrderProcessor>(Simulation);
			Orders->CallInitialize(Simulation, EntityManager.ToSharedRef());
		}

		~FFarmWorld()
		{
			GEngine->DestroyWorldContext(World);
			World->DestroyWorld(false);
		}

		bool IsReady() const { return Gather && Orders && Mill; }

		/** One fixed step: the order processor, then the gathering (the pipeline's order). */
		void RunStep()
		{
			const float TestStepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
			{
				FMassProcessingContext ProcessingContext(EntityManager, TestStepSeconds);
				UE::Mass::Executor::Run(*Orders, ProcessingContext);
			}
			{
				FMassProcessingContext ProcessingContext(EntityManager, TestStepSeconds);
				UE::Mass::Executor::Run(*Gather, ProcessingContext);
			}
		}

		/** A Peasant born for Owner (far from every source); its identifier, 0 if none was born. */
		uint32 PlacePeasant(const int32 Owner, const FName TypeName = Peasant)
		{
			TArray<uint32> Before;
			Units->GetAllUnitIds(Before);
			FHOLUnitSpawnRequest Request;
			Request.TypeName = TypeName;
			Request.Count = 1;
			Request.OwnerPlayer = static_cast<uint8>(Owner);
			Request.Center = FVector(-20000.0, -20000.0, 0.0);
			Units->RequestUnits(Request);
			Units->ServeBirthRequests();
			TArray<uint32> After;
			Units->GetAllUnitIds(After);
			After.RemoveAll([&Before](const uint32 Id) { return Before.Contains(Id); });
			return After.Num() == 1 ? After[0] : 0;
		}

		/** Sets the unit down at Location (its height kept). */
		void SetDown(const uint32 UnitId, const FVector2D& Location)
		{
			const FMassEntityHandle Entity = Units->FindEntity(UnitId);
			if (FTransformFragment* Transform = EntityManager->IsEntityValid(Entity) ? EntityManager->GetFragmentDataPtr<FTransformFragment>(Entity) : nullptr)
			{
				const double Z = Transform->GetTransform().GetLocation().Z;
				Transform->GetMutableTransform().SetLocation(FVector(Location, Z));
			}
		}

		const FHOLGatherFragment* GetGather(const uint32 UnitId) const
		{
			const FMassEntityHandle Entity = Units->FindEntity(UnitId);
			return EntityManager->IsEntityValid(Entity) ? EntityManager->GetFragmentDataPtr<FHOLGatherFragment>(Entity) : nullptr;
		}

		const FHOLUnitTypeConstants* GetConstants(const uint32 UnitId) const
		{
			const FMassEntityHandle Entity = Units->FindEntity(UnitId);
			return EntityManager->IsEntityValid(Entity) ? &EntityManager->GetConstSharedFragmentDataChecked<FHOLUnitTypeConstants>(Entity) : nullptr;
		}

		/** The unit gathers at SourceIndex now (touching it, taking from it). */
		bool IsGatheringAt(const uint32 UnitId, const int32 SourceIndex) const
		{
			const FHOLGatherFragment* Fragment = GetGather(UnitId);
			return Fragment && Fragment->Phase == EHOLGatherPhase::Gathering && Fragment->SourceIndex == SourceIndex;
		}

		/** Food the unit gathered: whole units carried and the share of the next one. */
		double GetFoodGathered(const uint32 UnitId) const
		{
			const FHOLGatherFragment* Fragment = GetGather(UnitId);
			if (!Fragment)
			{
				return 0.0;
			}
			const double Whole = Fragment->Load.Resource == EHOLResource::Food ? Fragment->Load.Amount : 0.0;
			const double Share = Fragment->Load.ProgressResource == EHOLResource::Food ? Fragment->Load.Progress : 0.0;
			return Whole + Share;
		}
	};
}

// (a) A Peasant of slot 0 sent to its own farm field, by its mill, gathers 0.55 food a second: the field's RateScale times
// its own rate, both read from the real tables; the endless field never sends it away. (b) A second Peasant sent with it
// never works the field at the same time (one place): it goes to the free farm 6 m away (its massif); at a farm alone, it
// stands idle. (c) A Peasant of slot 1 never gathers slot 0's field: its order to it is refused, and the berries of the
// map it used up do not send it to slot 0's farm beside them. (d) The map's berries keep the Peasant's own rate (0.7).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGatherFarmFieldTest, "HeroesOfLiberty.Gather.FarmField", UE::HeroesOfLiberty::Tests::Gather::Flags)
bool FHOLGatherFarmFieldTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::GatherFarm;
	FFarmWorld Test;
	if (!TestTrue(TEXT("test world ready"), Test.IsReady()))
	{
		return false;
	}
	UWorld& World = *Test.World;
	UHOLSourceSubsystem& Registry = *Test.Sources;
	// Every group 70 m or more from the others (beyond a nearby grove's 20 m, D309 point 6).
	const int32 Farm = Registry.AddSource(HOLSourceTypeNames::FarmField, FVector(1000.0, 0.0, 0.0), INDEX_NONE, 0);
	const int32 NextFarm = Registry.AddSource(HOLSourceTypeNames::FarmField, FVector(1000.0, 600.0, 0.0), INDEX_NONE, 0);
	const int32 LoneFarm = Registry.AddSource(HOLSourceTypeNames::FarmField, FVector(1000.0, 8000.0, 0.0), INDEX_NONE, 0);
	const int32 GuardedFarm = Registry.AddSource(HOLSourceTypeNames::FarmField, FVector(1000.0, -8000.0, 0.0), INDEX_NONE, 0);
	const int32 LastBerries = Registry.AddSource(HOLSourceTypeNames::BerryBush, FVector(-8000.0, 0.0, 0.0), 1);
	const int32 FarmByBerries = Registry.AddSource(HOLSourceTypeNames::FarmField, FVector(-8000.0, 600.0, 0.0), INDEX_NONE, 0);
	const int32 Berries = Registry.AddSource(HOLSourceTypeNames::BerryBush, FVector(8000.0, 0.0, 0.0));
	const TArray<FHOLSource>& Sources = Registry.GetSources();
	if (!TestTrue(TEXT("five farm fields of slot 0 and two bushes of the map"), Sources.Num() == 7 && Farm != INDEX_NONE && NextFarm != INDEX_NONE
		&& LoneFarm != INDEX_NONE && GuardedFarm != INDEX_NONE && LastBerries != INDEX_NONE && FarmByBerries != INDEX_NONE && Berries != INDEX_NONE))
	{
		return false;
	}
	const FHOLSourceTypeRow* FieldRow = Registry.GetType(Sources[Farm].TypeIndex);
	const FHOLSourceTypeRow* BushRow = Registry.GetType(Sources[Berries].TypeIndex);
	if (!TestNotNull(TEXT("the farm field's row"), FieldRow) || !TestNotNull(TEXT("the berry bush's row"), BushRow))
	{
		return false;
	}

	// Slot 0: two Peasants for the farm by the mill, two for the lone farm, one for the berries; slot 1: one sent to slot
	// 0's farm, one to the last berries.
	const uint32 First = Test.PlacePeasant(0);
	const uint32 Second = Test.PlacePeasant(0);
	const uint32 LoneFirst = Test.PlacePeasant(0);
	const uint32 LoneSecond = Test.PlacePeasant(0);
	const uint32 Picker = Test.PlacePeasant(0);
	const uint32 Intruder = Test.PlacePeasant(1);
	const uint32 Passer = Test.PlacePeasant(1);
	const FHOLUnitTypeConstants* Constants = Test.GetConstants(First);
	if (!TestTrue(TEXT("seven Peasants born"), First && Second && LoneFirst && LoneSecond && Picker && Intruder && Passer)
		|| !TestNotNull(TEXT("the Peasant's constants"), Constants))
	{
		return false;
	}
	const float TestStepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
	const float UnitRate = Constants->GatherRates[EHOLResource::Food];
	const float FieldRate = FieldRow->GatherRate(UnitRate);
	const float BushRate = BushRow->GatherRate(UnitRate);
	TestTrue(TEXT("the field gives less than the Peasant's own rate (RateScale of the table)"), UnitRate > 0.f && FieldRate < UnitRate);
	TestEqual(TEXT("the berries give the Peasant's own rate"), BushRate, UnitRate);
	TestEqual(TEXT("one place at a field (the table)"), FieldRow->Places, 1);

	// Each one touching its source (within the contact gap, D296): no walk needed, none is run.
	const double BodyRadius = Constants->Radius;
	const auto Touching = [&Sources, BodyRadius](const int32 SourceIndex, const FVector2D& Direction)
	{
		return FVector2D(Sources[SourceIndex].Location) + Direction * (Sources[SourceIndex].Radius + BodyRadius + 10.0);
	};
	Test.SetDown(First, Touching(Farm, FVector2D(-1.0, 0.0)));         // between the field and the mill
	Test.SetDown(Second, Touching(Farm, FVector2D(1.0, 0.0)));         // the other side, 3.4 m from the first
	Test.SetDown(LoneFirst, Touching(LoneFarm, FVector2D(-1.0, 0.0)));
	Test.SetDown(LoneSecond, Touching(LoneFarm, FVector2D(1.0, 0.0)));
	Test.SetDown(Picker, Touching(Berries, FVector2D(-1.0, 0.0)));
	Test.SetDown(Intruder, Touching(GuardedFarm, FVector2D(-1.0, 0.0)));
	Test.SetDown(Passer, Touching(LastBerries, FVector2D(0.0, -1.0))); // the side away from slot 0's farm

	TestTrue(TEXT("slot 0's order to its farm"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ First, Second }), Farm));
	TestTrue(TEXT("slot 0's order to its lone farm"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ LoneFirst, LoneSecond }), LoneFarm));
	TestTrue(TEXT("slot 0's order to the berries"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ Picker }), Berries));
	TestTrue(TEXT("slot 1's order to slot 0's farm enters the queue (the gathering decides)"),
		HOLPlayerOrders::Gather(World, 1, TArray<uint32>({ Intruder }), GuardedFarm));
	TestTrue(TEXT("slot 1's order to the last berries"), HOLPlayerOrders::Gather(World, 1, TArray<uint32>({ Passer }), LastBerries));

	// The first step: the orders applied, each one touching its source starts at once, or looks elsewhere.
	Test.RunStep();
	const bool bFirstHolds = Test.IsGatheringAt(First, Farm);
	const uint32 Holder = bFirstHolds ? First : Second;
	const uint32 Other = bFirstHolds ? Second : First;
	TestTrue(TEXT("(a) one Peasant gathers the farm by the mill"), Test.IsGatheringAt(Holder, Farm));
	TestFalse(TEXT("(b) the other does not gather it with him"), Test.IsGatheringAt(Other, Farm));
	const FHOLGatherFragment* OtherGather = Test.GetGather(Other);
	TestTrue(TEXT("(b) the other goes to the free farm of its massif, 6 m away"), OtherGather && OtherGather->IsGathering()
		&& OtherGather->SourceIndex == NextFarm);
	const bool bLoneFirstHolds = Test.IsGatheringAt(LoneFirst, LoneFarm);
	const uint32 LoneOther = bLoneFirstHolds ? LoneSecond : LoneFirst;
	TestTrue(TEXT("(b) one Peasant gathers the lone farm"), Test.IsGatheringAt(bLoneFirstHolds ? LoneFirst : LoneSecond, LoneFarm));
	const FHOLGatherFragment* LoneOtherGather = Test.GetGather(LoneOther);
	TestTrue(TEXT("(b) the other one, no free farm near, stands idle"), LoneOtherGather && !LoneOtherGather->IsGathering());
	const FHOLGatherFragment* IntruderGather = Test.GetGather(Intruder);
	TestTrue(TEXT("(c) slot 1's Peasant refused at slot 0's farm: not gathering"), IntruderGather && !IntruderGather->IsGathering());

	// The steps after: at most one at a time on each field; slot 1 never at slot 0's fields.
	int32 MostOnFarm = 0;
	int32 MostOnLoneFarm = 0;
	bool bIntruderGathered = false;
	bool bPasserToFarm = false;
	for (int32 Step = 1; Step < TestSteps; ++Step)
	{
		Test.RunStep();
		MostOnFarm = FMath::Max(MostOnFarm, (Test.IsGatheringAt(First, Farm) ? 1 : 0) + (Test.IsGatheringAt(Second, Farm) ? 1 : 0));
		MostOnLoneFarm = FMath::Max(MostOnLoneFarm, (Test.IsGatheringAt(LoneFirst, LoneFarm) ? 1 : 0) + (Test.IsGatheringAt(LoneSecond, LoneFarm) ? 1 : 0));
		const FHOLGatherFragment* Intruding = Test.GetGather(Intruder);
		bIntruderGathered |= !Intruding || Intruding->IsGathering() || Test.GetFoodGathered(Intruder) > 0.0;
		const FHOLGatherFragment* Passing = Test.GetGather(Passer);
		bPasserToFarm |= !Passing || Passing->SourceIndex == FarmByBerries;
	}

	// (a) 0.55 a second at the field, give or take the first step (spent starting).
	const double Seconds = TestSteps * TestStepSeconds;
	TestTrue(TEXT("(a) the holder still gathers its field (endless: never used up)"), Test.IsGatheringAt(Holder, Farm));
	TestEqual(TEXT("(a) food gathered at the field: the field's rate"), Test.GetFoodGathered(Holder), FieldRate * Seconds, FieldRate * TestStepSeconds + 1e-3);
	TestTrue(TEXT("(a) the field still stands"), Sources[Farm].IsStanding());
	// (b)
	TestEqual(TEXT("(b) never two at once at the farm by the mill"), MostOnFarm, 1);
	TestEqual(TEXT("(b) never two at once at the lone farm"), MostOnLoneFarm, 1);
	// (c)
	TestFalse(TEXT("(c) slot 1's Peasant never gathered slot 0's farm"), bIntruderGathered);
	TestFalse(TEXT("(c) the last berries used up"), Sources[LastBerries].IsStanding());
	TestEqual(TEXT("(c) slot 1's Peasant took the last berry"), Test.GetFoodGathered(Passer), 1.0, 1e-3);
	TestFalse(TEXT("(c) ... and was never sent to slot 0's farm beside them"), bPasserToFarm);
	// (d)
	TestTrue(TEXT("(d) the berries' Peasant still gathers"), Test.IsGatheringAt(Picker, Berries));
	TestEqual(TEXT("(d) food gathered at the berries: the Peasant's own rate"), Test.GetFoodGathered(Picker), BushRate * Seconds, BushRate * TestStepSeconds + 1e-3);
	return true;
}

// D602: the farm fields within 30 m of a finished Sanctuary of the Dawn of their owner give 15 % more food (the pure rule, then
// the real chain: a Peasant at a field in the zone, one at a field out of it, one at a field by a rival's Sanctuary).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGatherSanctuaryTest, "HeroesOfLiberty.Gather.Sanctuary", UE::HeroesOfLiberty::Tests::Gather::Flags)
bool FHOLGatherSanctuaryTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::GatherFarm;
	// The rule: the zone's edge, nothing without a Sanctuary, no stacking.
	TArray<FVector2D> Sanctuaries;
	TestEqual(TEXT("no Sanctuary: no bonus"), HOLGather::GetSanctuaryFarmPercent(Sanctuaries, FVector2D(100.0, 0.0)), 0);
	Sanctuaries.Add(FVector2D(0.0, 0.0));
	TestEqual(TEXT("a field 29 m away"), HOLGather::GetSanctuaryFarmPercent(Sanctuaries, FVector2D(2900.0, 0.0)), 15);
	TestEqual(TEXT("a field at 30 m"), HOLGather::GetSanctuaryFarmPercent(Sanctuaries, FVector2D(3000.0, 0.0)), 15);
	TestEqual(TEXT("a field 31 m away"), HOLGather::GetSanctuaryFarmPercent(Sanctuaries, FVector2D(3100.0, 0.0)), 0);
	Sanctuaries.Add(FVector2D(1000.0, 0.0));
	TestEqual(TEXT("two Sanctuaries do not stack"), HOLGather::GetSanctuaryFarmPercent(Sanctuaries, FVector2D(500.0, 0.0)), 15);

	FFarmWorld Test;
	if (!TestTrue(TEXT("test world ready"), Test.IsReady()))
	{
		return false;
	}
	UWorld& World = *Test.World;
	UHOLSourceSubsystem& Registry = *Test.Sources;
	const int32 Near = Registry.AddSource(HOLSourceTypeNames::FarmField, FVector(1000.0, 0.0, 0.0), INDEX_NONE, 0);
	const int32 Far = Registry.AddSource(HOLSourceTypeNames::FarmField, FVector(1000.0, 8000.0, 0.0), INDEX_NONE, 0);
	const int32 Rival = Registry.AddSource(HOLSourceTypeNames::FarmField, FVector(1000.0, -8000.0, 0.0), INDEX_NONE, 0);
	AHOLBuilding* Own = World.SpawnActor<AHOLBuilding>(FVector(1000.0, 2500.0, 0.0), FRotator::ZeroRotator);
	AHOLBuilding* Enemy = World.SpawnActor<AHOLBuilding>(FVector(1000.0, -6000.0, 0.0), FRotator::ZeroRotator);
	if (!TestTrue(TEXT("three fields and two Sanctuaries"), Near != INDEX_NONE && Far != INDEX_NONE && Rival != INDEX_NONE && Own && Enemy))
	{
		return false;
	}
	Own->Setup(HOLBuildingTypeNames::Sanctuary, 0, 0);
	Enemy->Setup(HOLBuildingTypeNames::Sanctuary, 1, 1);
	const TArray<FHOLSource>& Sources = Registry.GetSources();
	const FHOLSourceTypeRow* FieldRow = Registry.GetType(Sources[Near].TypeIndex);
	const uint32 InZone = Test.PlacePeasant(0);
	const uint32 OutOfZone = Test.PlacePeasant(0);
	const uint32 ByRival = Test.PlacePeasant(0);
	const FHOLUnitTypeConstants* Constants = Test.GetConstants(InZone);
	if (!TestNotNull(TEXT("the field's row"), FieldRow) || !TestTrue(TEXT("three Peasants born"), InZone && OutOfZone && ByRival) || !TestNotNull(TEXT("constants"), Constants))
	{
		return false;
	}
	const float TestStepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
	const float FieldRate = FieldRow->GatherRate(Constants->GatherRates[EHOLResource::Food]);
	const double BodyRadius = Constants->Radius;
	const auto Touching = [&Sources, BodyRadius](const int32 SourceIndex)
	{
		return FVector2D(Sources[SourceIndex].Location) + FVector2D(-1.0, 0.0) * (Sources[SourceIndex].Radius + BodyRadius + 10.0);
	};
	Test.SetDown(InZone, Touching(Near));
	Test.SetDown(OutOfZone, Touching(Far));
	Test.SetDown(ByRival, Touching(Rival));
	TestTrue(TEXT("order to the field in the zone"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ InZone }), Near));
	TestTrue(TEXT("order to the field out of the zone"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ OutOfZone }), Far));
	TestTrue(TEXT("order to the field by the rival's Sanctuary"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ ByRival }), Rival));
	for (int32 Step = 0; Step < TestSteps; ++Step)
	{
		Test.RunStep();
	}
	const double Seconds = TestSteps * TestStepSeconds;
	const double Slack = FieldRate * TestStepSeconds * 1.15 + 1e-3;
	TestEqual(TEXT("in the zone of its Sanctuary: the field's rate + 15 %"), Test.GetFoodGathered(InZone), FieldRate * 1.15 * Seconds, Slack);
	TestEqual(TEXT("out of the zone: the field's rate"), Test.GetFoodGathered(OutOfZone), FieldRate * Seconds, Slack);
	TestEqual(TEXT("by a rival's Sanctuary: the field's rate"), Test.GetFoodGathered(ByRival), FieldRate * Seconds, Slack);
	return true;
}

// D690 (the Dawn's field chapel, ELROND-1435e): a finished FieldChapel of the owner gives its farm fields within 30 m the same +15 % as the
// Sanctuary, and the two do not stack (the real chain: a Peasant at a field by a chapel, one at a field far from any, one at a field by
// a chapel AND a Sanctuary).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGatherFieldChapelTest, "HeroesOfLiberty.Gather.FieldChapel", UE::HeroesOfLiberty::Tests::Gather::Flags)
bool FHOLGatherFieldChapelTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::GatherFarm;
	FFarmWorld Test;
	if (!TestTrue(TEXT("test world ready"), Test.IsReady()))
	{
		return false;
	}
	UWorld& World = *Test.World;
	UHOLSourceSubsystem& Registry = *Test.Sources;
	const int32 ByChapel = Registry.AddSource(HOLSourceTypeNames::FarmField, FVector(1000.0, 0.0, 0.0), INDEX_NONE, 0);
	const int32 Far = Registry.AddSource(HOLSourceTypeNames::FarmField, FVector(1000.0, 8000.0, 0.0), INDEX_NONE, 0);
	const int32 ByBoth = Registry.AddSource(HOLSourceTypeNames::FarmField, FVector(1000.0, -8000.0, 0.0), INDEX_NONE, 0);
	AHOLBuilding* Chapel = World.SpawnActor<AHOLBuilding>(FVector(1000.0, 2500.0, 0.0), FRotator::ZeroRotator);
	AHOLBuilding* BothChapel = World.SpawnActor<AHOLBuilding>(FVector(1000.0, -5500.0, 0.0), FRotator::ZeroRotator);
	AHOLBuilding* BothSanctuary = World.SpawnActor<AHOLBuilding>(FVector(1000.0, -6000.0, 0.0), FRotator::ZeroRotator);
	if (!TestTrue(TEXT("three fields and three buildings"), ByChapel != INDEX_NONE && Far != INDEX_NONE && ByBoth != INDEX_NONE && Chapel && BothChapel && BothSanctuary))
	{
		return false;
	}
	Chapel->Setup(HOLBuildingTypeNames::FieldChapel, 0, 0);
	BothChapel->Setup(HOLBuildingTypeNames::FieldChapel, 0, 0);
	BothSanctuary->Setup(HOLBuildingTypeNames::Sanctuary, 0, 0);
	const TArray<FHOLSource>& Sources = Registry.GetSources();
	const FHOLSourceTypeRow* FieldRow = Registry.GetType(Sources[ByChapel].TypeIndex);
	const uint32 AtChapel = Test.PlacePeasant(0);
	const uint32 AtFar = Test.PlacePeasant(0);
	const uint32 AtBoth = Test.PlacePeasant(0);
	const FHOLUnitTypeConstants* Constants = Test.GetConstants(AtChapel);
	if (!TestNotNull(TEXT("the field's row"), FieldRow) || !TestTrue(TEXT("three Peasants born"), AtChapel && AtFar && AtBoth) || !TestNotNull(TEXT("constants"), Constants))
	{
		return false;
	}
	const float TestStepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
	const float FieldRate = FieldRow->GatherRate(Constants->GatherRates[EHOLResource::Food]);
	const double BodyRadius = Constants->Radius;
	const auto Touching = [&Sources, BodyRadius](const int32 SourceIndex)
	{
		return FVector2D(Sources[SourceIndex].Location) + FVector2D(-1.0, 0.0) * (Sources[SourceIndex].Radius + BodyRadius + 10.0);
	};
	Test.SetDown(AtChapel, Touching(ByChapel));
	Test.SetDown(AtFar, Touching(Far));
	Test.SetDown(AtBoth, Touching(ByBoth));
	TestTrue(TEXT("order to the field by the chapel"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ AtChapel }), ByChapel));
	TestTrue(TEXT("order to the field far from any"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ AtFar }), Far));
	TestTrue(TEXT("order to the field by a chapel and a Sanctuary"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ AtBoth }), ByBoth));
	for (int32 Step = 0; Step < TestSteps; ++Step)
	{
		Test.RunStep();
	}
	const double Seconds = TestSteps * TestStepSeconds;
	const double Slack = FieldRate * TestStepSeconds * 1.15 + 1e-3;
	TestEqual(TEXT("by a field chapel: the field's rate + 15 %"), Test.GetFoodGathered(AtChapel), FieldRate * 1.15 * Seconds, Slack);
	TestEqual(TEXT("far from any: the field's rate"), Test.GetFoodGathered(AtFar), FieldRate * Seconds, Slack);
	TestEqual(TEXT("by a chapel and a Sanctuary: +15 %, not +30 %"), Test.GetFoodGathered(AtBoth), FieldRate * 1.15 * Seconds, Slack);
	return true;
}

// The top bar's income tooltip (Retours/Q-sites-gold-line.md, answer "other": every source of the resource, its Peasants counted on it).
// (a) Slot 0's Peasants at their sources each count their rate there, read from the real tables: one at its farm field (the field's
// RateScale), two at berry bushes (the Peasant's own rate); the food a minute is their sum times 60, nothing for the other resources,
// nothing for slot 1 (no gatherer). (b) The gold counts the sacred sites the player holds (its own views whose owner is its slot): two
// held and one seen held by slot 1 = 2 x hol.Site.GoldPerMinute, the food unchanged; slot 1 gets nothing from what slot 0 sees.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGatherIncomeTest, "HeroesOfLiberty.Gather.Income", UE::HeroesOfLiberty::Tests::Gather::Flags)
bool FHOLGatherIncomeTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::GatherFarm;
	FFarmWorld Test;
	if (!TestTrue(TEXT("test world ready"), Test.IsReady()))
	{
		return false;
	}
	UWorld& World = *Test.World;
	AHOLGameState* GameState = World.GetGameState<AHOLGameState>();
	if (!TestNotNull(TEXT("the game state"), GameState))
	{
		return false;
	}
	AHOLPlayerState* Players[2] = {};
	for (int32 Slot = 0; Slot < 2; ++Slot)
	{
		Players[Slot] = World.SpawnActor<AHOLPlayerState>();
		if (!TestNotNull(TEXT("a player state"), Players[Slot]))
		{
			return false;
		}
		Players[Slot]->SetMatchSlot(Slot, Slot);
		GameState->AddPlayerState(Players[Slot]);
	}
	UHOLSourceSubsystem& Registry = *Test.Sources;
	const int32 Farm = Registry.AddSource(HOLSourceTypeNames::FarmField, FVector(1000.0, 0.0, 0.0), INDEX_NONE, 0);
	const int32 Berries = Registry.AddSource(HOLSourceTypeNames::BerryBush, FVector(8000.0, 0.0, 0.0));
	const int32 OtherBerries = Registry.AddSource(HOLSourceTypeNames::BerryBush, FVector(8000.0, 8000.0, 0.0));
	const TArray<FHOLSource>& Sources = Registry.GetSources();
	if (!TestTrue(TEXT("a farm field of slot 0 and two bushes"), Farm != INDEX_NONE && Berries != INDEX_NONE && OtherBerries != INDEX_NONE))
	{
		return false;
	}
	const FHOLSourceTypeRow* FieldRow = Registry.GetType(Sources[Farm].TypeIndex);
	const FHOLSourceTypeRow* BushRow = Registry.GetType(Sources[Berries].TypeIndex);
	const uint32 Farmer = Test.PlacePeasant(0);
	const uint32 Picker = Test.PlacePeasant(0);
	const uint32 OtherPicker = Test.PlacePeasant(0);
	const FHOLUnitTypeConstants* Constants = Test.GetConstants(Farmer);
	if (!TestTrue(TEXT("the rows, three Peasants and their constants"), FieldRow && BushRow && Farmer && Picker && OtherPicker && Constants))
	{
		return false;
	}
	const double BodyRadius = Constants->Radius;
	const auto Touching = [&Sources, BodyRadius](const int32 SourceIndex, const FVector2D& Direction)
	{
		return FVector2D(Sources[SourceIndex].Location) + Direction * (Sources[SourceIndex].Radius + BodyRadius + 10.0);
	};
	Test.SetDown(Farmer, Touching(Farm, FVector2D(-1.0, 0.0)));
	Test.SetDown(Picker, Touching(Berries, FVector2D(-1.0, 0.0)));
	Test.SetDown(OtherPicker, Touching(OtherBerries, FVector2D(-1.0, 0.0)));
	TestTrue(TEXT("slot 0's order to its farm"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ Farmer }), Farm));
	TestTrue(TEXT("slot 0's order to the berries"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ Picker }), Berries));
	TestTrue(TEXT("slot 0's order to the other berries"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ OtherPicker }), OtherBerries));
	Test.RunStep();
	Test.RunStep();
	TestTrue(TEXT("the three gather at their sources"), Test.IsGatheringAt(Farmer, Farm) && Test.IsGatheringAt(Picker, Berries)
		&& Test.IsGatheringAt(OtherPicker, OtherBerries));

	// (a) The Peasants (D788): each one's rate at its source, from the tables, slowed by its round trip to the nearest deposit.
	// The farmer's field faces the mill (a short trip: close to the field's rate); the two pickers' bushes are 80 m away
	// (a long trip: well under the Peasant's own rate). The sum is under the rates at the sources, not their sum (D788: ~+350,
	// not +600, for Peasants far from their deposit).
	const float UnitRate = Constants->GatherRates[EHOLResource::Food];
	const float FieldRate = FieldRow->GatherRate(UnitRate);
	const float AtSources = 60.f * (FieldRate + 2.f * BushRow->GatherRate(UnitRate));
	TestTrue(TEXT("the Peasant gathers food (the table)"), AtSources > 0.f);
	const FHOLResources Income = Players[0]->GetIncomePerMinute();
	TestTrue(*FString::Printf(TEXT("(a) slot 0's food a minute (%d) is under the rates at the sources (%.0f): the trips count"), Income.Food, AtSources),
		Income.Food > 0 && Income.Food <= FMath::RoundToInt(0.8f * AtSources));
	TestTrue(*FString::Printf(TEXT("(a) the farmer by its mill still counts most of its field's rate (%d >= %.0f)"), Income.Food, 0.8f * 60.f * FieldRate),
		Income.Food >= FMath::RoundToInt(0.8f * 60.f * FieldRate));
	TestEqual(TEXT("(a) the gatherers' part is the same"), Players[0]->GetGatherIncome().Food, Income.Food);
	const int32 FoodWithBushesFar = Income.Food;
	TestEqual(TEXT("(a) no wood"), Income.Wood, 0);
	TestEqual(TEXT("(a) no stone"), Income.Stone, 0);
	TestEqual(TEXT("(a) no gold"), Income.Gold, 0);
	TestTrue(TEXT("(a) slot 1, no gatherer: nothing"), Players[1]->GetIncomePerMinute() == FHOLResources());

	// (b) The sacred sites slot 0 holds pay it their gold a minute; the one it sees held by slot 1 does not.
	const int32 Rate = UHOLSiteSubsystem::GetGoldPerMinute();
	TestTrue(TEXT("a site pays some gold (hol.Site.GoldPerMinute)"), Rate > 0);
	TArray<FHOLSiteView> Views;
	for (int32 Index = 0; Index < 3; ++Index)
	{
		FHOLSiteView& View = Views.AddDefaulted_GetRef();
		View.Index = static_cast<uint8>(Index);
		View.Owner = Index < 2 ? 0 : 1;
	}
	Players[0]->SetSiteViews(Views);
	const FHOLResources WithSites = Players[0]->GetIncomePerMinute();
	TestEqual(TEXT("(b) two sites held: twice the rate in gold"), WithSites.Gold, 2 * Rate);
	TestEqual(TEXT("(b) the food unchanged"), WithSites.Food, FoodWithBushesFar);
	TestEqual(TEXT("(b) slot 1 gets nothing from slot 0's views"), Players[1]->GetIncomePerMinute().Gold, 0);
	return true;
}

// BUG-ai_peasant-spin: a Peasant whose walk ends short of its spot at a source whose massif is full (nothing else to go to)
// must stand before it, not take a new spot of the same ring and walk round the source for ever (the AI's Peasant #7 of
// ai_tower: 1520 cm of path for 0 net in 8 s). The real chain: the player-order queue, the order processor, the gathering at
// the fixed step; no movement runs, so the walk's end is set on the unit's move fragment each step (its walk ended, the
// spot taken: it stands where it is, outside the arrival gap).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGatherFullMassifTest, "HeroesOfLiberty.Gather.FullMassifNoSpin", UE::HeroesOfLiberty::Tests::Gather::Flags)
bool FHOLGatherFullMassifTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::GatherFarm;
	FFarmWorld Test;
	if (!TestTrue(TEXT("test world ready"), Test.IsReady()))
	{
		return false;
	}
	UWorld& World = *Test.World;
	const int32 Bush = Test.Sources->AddSource(HOLSourceTypeNames::BerryBush, FVector(8000.0, 0.0, 0.0));
	const uint32 Picker = Test.PlacePeasant(0);
	const FHOLUnitTypeConstants* Constants = Test.GetConstants(Picker);
	if (!TestTrue(TEXT("a lone bush (its massif: itself), a Peasant and its constants"), Bush != INDEX_NONE && Picker && Constants))
	{
		return false;
	}
	const FHOLSource& Source = Test.Sources->GetSources()[Bush];
	// 4 m short of the ring: far outside the arrival gap.
	const FVector2D Short = FVector2D(Source.Location) + FVector2D(-1.0, 0.0) * (Source.Radius + Constants->Radius + 400.0);
	Test.SetDown(Picker, Short);
	TestTrue(TEXT("slot 0's order to the bush"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ Picker }), Bush));

	const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
	int32 WalksIssued = 0;
	for (int32 Step = 0; Step < 120; ++Step)
	{
		{
			FMassProcessingContext ProcessingContext(Test.EntityManager, StepSeconds);
			UE::Mass::Executor::Run(*Test.Orders, ProcessingContext);
		}
		// Its walk ended where it stood, as if the spot had been taken: a new serial, then no phase.
		const FMassEntityHandle Entity = Test.Units->FindEntity(Picker);
		const FHOLGatherFragment* Gather = Test.GetGather(Picker);
		FHOLMoveOrderFragment* Move = Test.EntityManager->IsEntityValid(Entity) ? Test.EntityManager->GetFragmentDataPtr<FHOLMoveOrderFragment>(Entity) : nullptr;
		if (Gather && Move && Gather->bWalkIssued)
		{
			++WalksIssued;
			Move->OrderSerial = Gather->OrderSerialBefore + 1;
			Move->Phase = EHOLMovePhase::None;
		}
		{
			FMassProcessingContext ProcessingContext(Test.EntityManager, StepSeconds);
			UE::Mass::Executor::Run(*Test.Gather, ProcessingContext);
		}
	}
	const FHOLGatherFragment* Gather = Test.GetGather(Picker);
	if (!TestNotNull(TEXT("its gather fragment"), Gather))
	{
		return false;
	}
	AddInfo(FString::Printf(TEXT("walks given in 6 s: %d, phase %d"), WalksIssued, static_cast<int32>(Gather->Phase)));
	TestTrue(TEXT("it does not walk round the full source any more: it stands (not going to its source)"),
		Gather->Phase != EHOLGatherPhase::ToSource);
	TestTrue(TEXT("it never took a place it did not reach (not gathering)"), Gather->Phase != EHOLGatherPhase::Gathering);
	TestTrue(*FString::Printf(TEXT("few walks, not one every few steps (%d)"), WalksIssued), WalksIssued <= 8);
	TestEqual(TEXT("its load kept (empty)"), static_cast<int32>(Gather->Load.Amount), 0);
	return true;
}

// BUG-ai_peasant-spin (GALADRIEL-1125c/e): a full massif, gatherers that ARRIVE on their spot and are pushed off it by the
// neighbours (the Peasants of the ring) walk round the source for ever: every arrival resets Misses and UnreachableWalks,
// so neither the exit of 17e7722 (3 missed arrivals in a row) nor MaxUnreachableWalks ever counts. The path of each one
// over the last 8 s must stay within 2 x its net displacement + 300 cm (or it stands still).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGatherPushedBackTest, "HeroesOfLiberty.Gather.PushedBackNoSpin", UE::HeroesOfLiberty::Tests::Gather::Flags)
bool FHOLGatherPushedBackTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::GatherFarm;
	FFarmWorld Test;
	if (!TestTrue(TEXT("test world ready"), Test.IsReady()))
	{
		return false;
	}
	UWorld& World = *Test.World;
	const int32 Bush = Test.Sources->AddSource(HOLSourceTypeNames::BerryBush, FVector(8000.0, 0.0, 0.0));
	if (!TestTrue(TEXT("a lone bush (its massif: itself)"), Bush != INDEX_NONE))
	{
		return false;
	}
	const FHOLSource& Source = Test.Sources->GetSources()[Bush];
	constexpr int32 Crowd = 6;
	TArray<uint32> Pickers;
	for (int32 Index = 0; Index < Crowd; ++Index)
	{
		const uint32 Picker = Test.PlacePeasant(0);
		const FHOLUnitTypeConstants* Constants = Test.GetConstants(Picker);
		if (!TestTrue(TEXT("a Peasant and its constants"), Picker && Constants))
		{
			return false;
		}
		// Round the source, 4 m short of its ring: far outside the arrival gap.
		const double Angle = 2.0 * PI * Index / Crowd;
		Test.SetDown(Picker, FVector2D(Source.Location) + FVector2D(FMath::Cos(Angle), FMath::Sin(Angle)) * (Source.Radius + Constants->Radius + 400.0));
		Pickers.Add(Picker);
	}
	TestTrue(TEXT("slot 0's order to the bush"), HOLPlayerOrders::Gather(World, 0, Pickers, Bush));

	const auto LocationOf = [&Test](const uint32 UnitId)
	{
		const FMassEntityHandle Entity = Test.Units->FindEntity(UnitId);
		const FTransformFragment* Transform = Test.EntityManager->IsEntityValid(Entity) ? Test.EntityManager->GetFragmentDataPtr<FTransformFragment>(Entity) : nullptr;
		return Transform ? FVector2D(Transform->GetTransform().GetLocation()) : FVector2D::ZeroVector;
	};
	constexpr int32 TotalSteps = 400;
	constexpr int32 WindowSteps = 160;
	TArray<double> Path;
	TArray<FVector2D> WindowStart;
	Path.Init(0.0, Crowd);
	WindowStart.Init(FVector2D::ZeroVector, Crowd);
	TArray<FVector2D> Last;
	for (const uint32 Picker : Pickers)
	{
		Last.Add(LocationOf(Picker));
	}
	for (int32 Step = 0; Step < TotalSteps; ++Step)
	{
		{
			const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
			FMassProcessingContext ProcessingContext(Test.EntityManager, StepSeconds);
			UE::Mass::Executor::Run(*Test.Orders, ProcessingContext);
		}
		for (int32 Index = 0; Index < Crowd; ++Index)
		{
			// Its walk to the source ends ON its spot (an arrival that succeeds: Misses and UnreachableWalks go back to 0).
			const FMassEntityHandle Entity = Test.Units->FindEntity(Pickers[Index]);
			const FHOLGatherFragment* Gather = Test.GetGather(Pickers[Index]);
			FHOLMoveOrderFragment* Move = Test.EntityManager->IsEntityValid(Entity) ? Test.EntityManager->GetFragmentDataPtr<FHOLMoveOrderFragment>(Entity) : nullptr;
			if (Gather && Move && Gather->Phase == EHOLGatherPhase::ToSource && Gather->bWalkIssued)
			{
				Move->OrderSerial = Gather->OrderSerialBefore + 1;
				Move->Phase = EHOLMovePhase::None;
				Test.SetDown(Pickers[Index], FVector2D(Gather->Spot));
			}
		}
		{
			const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
			FMassProcessingContext ProcessingContext(Test.EntityManager, StepSeconds);
			UE::Mass::Executor::Run(*Test.Gather, ProcessingContext);
		}
		for (int32 Index = 0; Index < Crowd; ++Index)
		{
			// Then a passer-by of the crowded ring pushes the one standing on its spot 2 m off it (D292: more than 120 cm).
			const FHOLGatherFragment* Gather = Test.GetGather(Pickers[Index]);
			const FHOLUnitTypeConstants* Constants = Test.GetConstants(Pickers[Index]);
			if (Gather && Constants && Gather->Phase == EHOLGatherPhase::Gathering)
			{
				const FVector2D Away = (LocationOf(Pickers[Index]) - FVector2D(Source.Location)).GetSafeNormal();
				Test.SetDown(Pickers[Index], FVector2D(Source.Location) + Away * (Source.Radius + Constants->Radius + 200.0));
			}
			const FVector2D Now = LocationOf(Pickers[Index]);
			if (Step == TotalSteps - WindowSteps)
			{
				WindowStart[Index] = Last[Index];
			}
			if (Step >= TotalSteps - WindowSteps)
			{
				Path[Index] += FVector2D::Distance(Last[Index], Now);
			}
			Last[Index] = Now;
		}
	}
	for (int32 Index = 0; Index < Crowd; ++Index)
	{
		const double Net = FVector2D::Distance(WindowStart[Index], Last[Index]);
		AddInfo(FString::Printf(TEXT("gatherer %d: %.0f cm walked in the last 8 s for %.0f cm net"), Index, Path[Index], Net));
		TestTrue(*FString::Printf(TEXT("gatherer %d does not walk round the full source (%.0f cm for %.0f cm net)"), Index, Path[Index], Net),
			Path[Index] <= 2.0 * Net + 300.0);
	}
	return true;
}

// BUG-ai_peasant-zigzag (GLORFINDEL-1128a/b): FindSourceSpot took the first free spot of the ring in the deposit-side-first
// order, whatever the walk to it: a Peasant coming from the far side of a source walked round it to the spot facing the
// mill (the AI's Peasants of ai_tower: 2254 cm walked for 1295 cm straight). The real chain: the order queue, the order
// processor, the gathering at the fixed step; the spot it is sent to must be on its own side of the source (the shortest
// walk of the free ones), not the mill's side across the bush (no navmesh in a test world: the straight line then).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGatherNearestSpotTest, "HeroesOfLiberty.Gather.NearestSpotNoZigzag", UE::HeroesOfLiberty::Tests::Gather::Flags)
bool FHOLGatherNearestSpotTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::GatherFarm;
	FFarmWorld Test;
	if (!TestTrue(TEXT("test world ready"), Test.IsReady()))
	{
		return false;
	}
	UWorld& World = *Test.World;
	// The mill is at the origin: the bush's spot of rank 0 faces it (-X side); the Peasant comes from the +X side.
	const int32 Bush = Test.Sources->AddSource(HOLSourceTypeNames::BerryBush, FVector(8000.0, 0.0, 0.0));
	const uint32 Picker = Test.PlacePeasant(0);
	const FHOLUnitTypeConstants* Constants = Test.GetConstants(Picker);
	if (!TestTrue(TEXT("a lone bush, a Peasant and its constants"), Bush != INDEX_NONE && Picker && Constants))
	{
		return false;
	}
	const FHOLSource& Source = Test.Sources->GetSources()[Bush];
	const FVector2D Start = FVector2D(Source.Location) + FVector2D(1.0, 0.0) * (Source.Radius + Constants->Radius + 400.0);
	Test.SetDown(Picker, Start);
	TestTrue(TEXT("slot 0's order to the bush"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ Picker }), Bush));
	FVector2D Spot = FVector2D::ZeroVector;
	for (int32 Step = 0; Step < 4 && Spot.IsZero(); ++Step)
	{
		Test.RunStep();
		const FHOLGatherFragment* Gather = Test.GetGather(Picker);
		if (Gather && Gather->bWalkIssued)
		{
			Spot = FVector2D(Gather->Spot);
		}
	}
	if (!TestFalse(TEXT("its walk to a spot was issued"), Spot.IsZero()))
	{
		return false;
	}
	const double Walk = FVector2D::Distance(Start, Spot);
	const double ToCentre = FVector2D::Distance(Start, FVector2D(Source.Location));
	AddInfo(FString::Printf(TEXT("spot (%.0f, %.0f) for a Peasant at (%.0f, %.0f): %.0f cm of walk, the source's centre %.0f cm away"), Spot.X, Spot.Y, Start.X, Start.Y, Walk, ToCentre));
	TestTrue(*FString::Printf(TEXT("it goes to the spot on its own side of the source, not round it to the mill's side (%.0f cm for %.0f cm to the centre)"), Walk, ToCentre),
		Walk <= ToCentre);
	return true;
}

// BUG-gather-zig-0932 (GLORFINDEL-0932a/b, ai_tower source 75): FindSourceSpot priced the walk OUT to a spot only; a spot
// of the back of a grove, cheap to reach from the Peasant's flank, cost 1994 cm to come back to the deposit (798 out):
// 2.9 times the straight line. The real chain (order queue, order processor, the gathering at the fixed step); a test
// world has no navmesh, so the walks are priced through UE::HeroesOfLiberty::Gather::PathCostOverride (the straight line,
// +1200 cm for a segment crossing a wall). The wall lies between the south of the bush and the mill, not on the Peasant's
// way out: the spot the walk is issued for must be one whose way back is open (out + back, not out alone).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGatherRoundTripSpotTest, "HeroesOfLiberty.Gather.RoundTripSpot", UE::HeroesOfLiberty::Tests::Gather::Flags)
bool FHOLGatherRoundTripSpotTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::GatherFarm;
	FFarmWorld Test;
	if (!TestTrue(TEXT("test world ready"), Test.IsReady()))
	{
		return false;
	}
	UWorld& World = *Test.World;
	// The mill is at the origin; the bush 80 m east of it; the wall: x 1000..7000, y -5000..-50 (the bush's south side faces it).
	const int32 Bush = Test.Sources->AddSource(HOLSourceTypeNames::BerryBush, FVector(8000.0, 0.0, 0.0));
	const uint32 Picker = Test.PlacePeasant(0);
	const FHOLUnitTypeConstants* Constants = Test.GetConstants(Picker);
	if (!TestTrue(TEXT("a lone bush, a Peasant and its constants"), Bush != INDEX_NONE && Picker && Constants))
	{
		return false;
	}
	constexpr double WallMinX = 1000.0, WallMaxX = 7000.0, WallMinY = -5000.0, WallMaxY = -50.0;
	auto CrossesWall = [](const FVector& From, const FVector& To)
	{
		double T0 = 0.0, T1 = 1.0;
		const double Delta[2] = { To.X - From.X, To.Y - From.Y };
		const double Start[2] = { From.X, From.Y };
		const double Min[2] = { WallMinX, WallMinY };
		const double Max[2] = { WallMaxX, WallMaxY };
		for (int32 Axis = 0; Axis < 2; ++Axis)
		{
			if (FMath::IsNearlyZero(Delta[Axis]))
			{
				if (Start[Axis] < Min[Axis] || Start[Axis] > Max[Axis])
				{
					return false;
				}
				continue;
			}
			double TNear = (Min[Axis] - Start[Axis]) / Delta[Axis];
			double TFar = (Max[Axis] - Start[Axis]) / Delta[Axis];
			if (TNear > TFar)
			{
				Swap(TNear, TFar);
			}
			T0 = FMath::Max(T0, TNear);
			T1 = FMath::Min(T1, TFar);
			if (T0 > T1)
			{
				return false;
			}
		}
		return true;
	};
	UE::HeroesOfLiberty::Gather::PathCostOverride = [&CrossesWall](const FVector& From, const FVector& To)
	{
		return FVector::Dist2D(From, To) + (CrossesWall(From, To) ? 1200.0 : 0.0);
	};
	ON_SCOPE_EXIT { UE::HeroesOfLiberty::Gather::PathCostOverride = nullptr; };
	const FHOLSource& Source = Test.Sources->GetSources()[Bush];
	// The Peasant stands straight under the bush (south), 4 m from its ring: the nearest spot to walk to is the south one.
	const FVector2D Start = FVector2D(Source.Location) + FVector2D(0.0, -1.0) * (Source.Radius + Constants->Radius + 400.0);
	Test.SetDown(Picker, Start);
	TestTrue(TEXT("slot 0's order to the bush"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ Picker }), Bush));
	FVector2D Spot = FVector2D::ZeroVector;
	for (int32 Step = 0; Step < 4 && Spot.IsZero(); ++Step)
	{
		Test.RunStep();
		const FHOLGatherFragment* Gather = Test.GetGather(Picker);
		if (Gather && Gather->bWalkIssued)
		{
			Spot = FVector2D(Gather->Spot);
		}
	}
	if (!TestFalse(TEXT("its walk to a spot was issued"), Spot.IsZero()))
	{
		return false;
	}
	AddInfo(FString::Printf(TEXT("spot (%.0f, %.0f) for a Peasant at (%.0f, %.0f), the bush at (%.0f, %.0f), the wall's top edge y %.0f"), Spot.X, Spot.Y, Start.X, Start.Y, Source.Location.X, Source.Location.Y, WallMaxY));
	TestTrue(*FString::Printf(TEXT("it goes to a spot whose way back to the mill is open, not to the south one (%.0f) whose way back crosses the wall: out + back, not out alone"), Spot.Y),
		Spot.Y >= WallMaxY);
	return true;
}

// BUG-gather-zig-0932 (GLORFINDEL-0932d/e, ai_tower unit 7): the price of the way back (FindSourceSpot) was asked at the
// deposit's point in front of the spot (Along 0), but WalkToDeposit sends the Peasant to its OWN point along the wall, 170 cm
// further, behind a navmesh barrier: 311 cm priced, 2967 walked. The real chain: a Peasant sent to a bush it must walk to
// (the spot priced), set down at that spot, gathering until it is full, then its walk to the deposit. A test world has no
// navmesh: the prices are asked through PathCostOverride, which records every point the way back was priced to. The effect:
// the point the Peasant is sent to unload at is one the price was asked for.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGatherReturnPricedAtSentPointTest, "HeroesOfLiberty.Gather.ReturnPricedAtSentPoint", UE::HeroesOfLiberty::Tests::Gather::Flags)
bool FHOLGatherReturnPricedAtSentPointTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::GatherFarm;
	FFarmWorld Test;
	if (!TestTrue(TEXT("test world ready"), Test.IsReady()))
	{
		return false;
	}
	UWorld& World = *Test.World;
	// The mill is at the origin; the bush 80 m east of it; the Peasant 4 m from the bush's ring, south of it (a walk to issue).
	const int32 Bush = Test.Sources->AddSource(HOLSourceTypeNames::BerryBush, FVector(8000.0, 0.0, 0.0));
	const uint32 Picker = Test.PlacePeasant(0);
	const FHOLUnitTypeConstants* Constants = Test.GetConstants(Picker);
	if (!TestTrue(TEXT("a lone bush, a Peasant and its constants"), Bush != INDEX_NONE && Picker && Constants))
	{
		return false;
	}
	TArray<FVector2D> PricedPoints;
	UE::HeroesOfLiberty::Gather::PathCostOverride = [&PricedPoints](const FVector& From, const FVector& To)
	{
		PricedPoints.Add(FVector2D(To));
		return FVector::Dist2D(From, To);
	};
	ON_SCOPE_EXIT { UE::HeroesOfLiberty::Gather::PathCostOverride = nullptr; };
	const FHOLSource& Source = Test.Sources->GetSources()[Bush];
	const FVector2D Start = FVector2D(Source.Location) + FVector2D(0.0, -1.0) * (Source.Radius + Constants->Radius + 400.0);
	Test.SetDown(Picker, Start);
	TestTrue(TEXT("slot 0's order to the bush"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ Picker }), Bush));
	FVector2D Spot = FVector2D::ZeroVector;
	for (int32 Step = 0; Step < 4 && Spot.IsZero(); ++Step)
	{
		Test.RunStep();
		const FHOLGatherFragment* Gather = Test.GetGather(Picker);
		if (Gather && Gather->bWalkIssued)
		{
			Spot = FVector2D(Gather->Spot);
		}
	}
	if (!TestFalse(TEXT("its walk to a spot was issued"), Spot.IsZero()))
	{
		return false;
	}
	// It arrives (the test world moves nobody): set down at the spot, it gathers until full, then walks to the deposit.
	Test.SetDown(Picker, Spot);
	FVector2D Sent = FVector2D::ZeroVector;
	for (int32 Step = 0; Step < 2000 && Sent.IsZero(); ++Step)
	{
		Test.RunStep();
		const FHOLGatherFragment* Gather = Test.GetGather(Picker);
		if (Gather && Gather->Phase == EHOLGatherPhase::ToDeposit && Gather->bWalkIssued)
		{
			Sent = FVector2D(Gather->Spot);
		}
	}
	if (!TestFalse(TEXT("its walk to the deposit was issued once full"), Sent.IsZero()))
	{
		return false;
	}
	double Nearest = TNumericLimits<double>::Max();
	for (const FVector2D& Priced : PricedPoints)
	{
		Nearest = FMath::Min(Nearest, FVector2D::Distance(Priced, Sent));
	}
	AddInfo(FString::Printf(TEXT("spot (%.0f, %.0f), sent to (%.0f, %.0f), %d points priced, the nearest %.0f cm from the sent one"), Spot.X, Spot.Y, Sent.X, Sent.Y, PricedPoints.Num(), Nearest));
	TestTrue(*FString::Printf(TEXT("the way back was priced to the point the Peasant is sent to (the nearest priced point %.0f cm away)"), Nearest), Nearest <= 1.0);
	return true;
}

// D936 (Q-gather-detour-1128 = B for the AI's orders only, A for the player's): when the best free spot of the source a
// Peasant was sent to costs more than hol.Gather.SwitchRatio times its straight distance to that source (the near side
// held by others: the walk round the bush), the AI's Peasant takes the neighbouring source of the same massif whose free
// spot costs least; a human's Peasant keeps the source it was sent to (A). The real chain: the order queue, the order
// processor, the gathering at the fixed step; the effect asserted is the source the Peasant's walk is issued for.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGatherAISwitchSourceTest, "HeroesOfLiberty.Gather.AISwitchSource", UE::HeroesOfLiberty::Tests::Gather::Flags)
bool FHOLGatherAISwitchSourceTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::GatherFarm;
	FFarmWorld Test;
	if (!TestTrue(TEXT("test world ready"), Test.IsReady()))
	{
		return false;
	}
	UWorld& World = *Test.World;
	// Two bushes side by side (the same massif): A where the crowd is sent, B 3.5 m beside it on the Peasants' side.
	const int32 BushA = Test.Sources->AddSource(HOLSourceTypeNames::BerryBush, FVector(8000.0, 0.0, 0.0));
	const int32 BushB = Test.Sources->AddSource(HOLSourceTypeNames::BerryBush, FVector(8350.0, 0.0, 0.0));
	if (!TestTrue(TEXT("two bushes"), BushA != INDEX_NONE && BushB != INDEX_NONE))
	{
		return false;
	}
	const FHOLSource& Source = Test.Sources->GetSources()[BushA];
	// Six human Peasants fill bush A's side facing them, one after the other (their own spots, nearest first).
	TArray<uint32> Crowd;
	for (int32 Index = 0; Index < 6; ++Index)
	{
		Crowd.Add(Test.PlacePeasant(0));
	}
	const uint32 Human = Test.PlacePeasant(0);
	const uint32 Bot = Test.PlacePeasant(1);
	const FHOLUnitTypeConstants* Constants = Test.GetConstants(Bot);
	if (!TestTrue(TEXT("Peasants and their constants"), !Crowd.Contains(0u) && Human && Bot && Constants))
	{
		return false;
	}
	const FVector2D Start = FVector2D(Source.Location) + FVector2D(1.0, 0.0) * (Source.Radius + Constants->Radius + 20.0);
	auto SendAndWait = [&](const uint32 Unit, const int32 Slot)
	{
		Test.SetDown(Unit, Start);
		HOLPlayerOrders::Gather(World, Slot, TArray<uint32>({ Unit }), BushA);
		for (int32 Step = 0; Step < 6; ++Step)
		{
			Test.RunStep();
			const FHOLGatherFragment* Gather = Test.GetGather(Unit);
			if (Gather && Gather->bWalkIssued)
			{
				break;
			}
		}
	};
	for (const uint32 Unit : Crowd)
	{
		SendAndWait(Unit, 0);
	}
	SendAndWait(Human, 0);
	SendAndWait(Bot, 1);
	const FHOLGatherFragment* HumanGather = Test.GetGather(Human);
	const FHOLGatherFragment* BotGather = Test.GetGather(Bot);
	if (!TestTrue(TEXT("both walks were issued"), HumanGather && BotGather && HumanGather->bWalkIssued && BotGather->bWalkIssued))
	{
		return false;
	}
	AddInfo(FString::Printf(TEXT("human at (%.0f, %.0f) source %d, bot at (%.0f, %.0f) source %d (A %d, B %d)"),
		HumanGather->Spot.X, HumanGather->Spot.Y, HumanGather->SourceIndex, BotGather->Spot.X, BotGather->Spot.Y, BotGather->SourceIndex, BushA, BushB));
	TestEqual(TEXT("the human's Peasant keeps the bush it was sent to, A, the walk round it as it is"), HumanGather->SourceIndex, BushA);
	TestEqual(TEXT("the AI's Peasant takes the neighbouring bush B, whose free spot costs less than the walk round A"), BotGather->SourceIndex, BushB);
	return true;
}

// D91 / D1028 (ELROND-1805c, Q-frere-convers-1250 Q2 = A): the Templars' Lay Brother gathers 15 % faster from the call of its seat's crusade to
// its end; the Peasant never does. The real chain, as a match's server: a Lay Brother and a Peasant of slot 0 at their own farm field, 5 s before
// the crusade (the plain rate), 5 s during it (the Lay Brother at +15 %, the Peasant at the plain rate), 5 s after its end (the plain rate again).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGatherLayBrotherCrusadeTest, "HeroesOfLiberty.Gather.LayBrotherCrusade", UE::HeroesOfLiberty::Tests::Gather::Flags)
bool FHOLGatherLayBrotherCrusadeTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::GatherFarm;
	const FName LayBrotherName(TEXT("LayBrother"));
	// The rule alone.
	TestEqual(TEXT("the Lay Brother on a crusade: +15 %"), HOLGather::GetCrusadeGatherPercent(LayBrotherName, true), 15);
	TestEqual(TEXT("the Lay Brother at home: nothing"), HOLGather::GetCrusadeGatherPercent(LayBrotherName, false), 0);
	TestEqual(TEXT("the Peasant on a crusade: nothing"), HOLGather::GetCrusadeGatherPercent(Peasant, true), 0);

	FFarmWorld Test;
	if (!TestTrue(TEXT("test world ready"), Test.IsReady()))
	{
		return false;
	}
	UWorld& World = *Test.World;
	UHOLSourceSubsystem& Registry = *Test.Sources;
	UHOLCrusadeSubsystem* Crusade = World.GetSubsystem<UHOLCrusadeSubsystem>();
	const int32 BrotherField = Registry.AddSource(HOLSourceTypeNames::FarmField, FVector(1000.0, 0.0, 0.0), INDEX_NONE, 0);
	const int32 PeasantField = Registry.AddSource(HOLSourceTypeNames::FarmField, FVector(1000.0, 8000.0, 0.0), INDEX_NONE, 0);
	if (!TestNotNull(TEXT("the crusade subsystem"), Crusade) || !TestTrue(TEXT("two fields"), BrotherField != INDEX_NONE && PeasantField != INDEX_NONE))
	{
		return false;
	}
	const TArray<FHOLSource>& Sources = Registry.GetSources();
	const FHOLSourceTypeRow* FieldRow = Registry.GetType(Sources[BrotherField].TypeIndex);
	const uint32 Brother = Test.PlacePeasant(0, LayBrotherName);
	const uint32 Peasant0 = Test.PlacePeasant(0);
	const FHOLUnitTypeConstants* BrotherConstants = Brother ? Test.GetConstants(Brother) : nullptr;
	const FHOLUnitTypeConstants* PeasantConstants = Peasant0 ? Test.GetConstants(Peasant0) : nullptr;
	if (!TestNotNull(TEXT("the field's row"), FieldRow) || !TestTrue(TEXT("a Lay Brother and a Peasant born"), BrotherConstants && PeasantConstants))
	{
		return false;
	}
	const float TestStepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
	const float BrotherRate = FieldRow->GatherRate(BrotherConstants->GatherRates[EHOLResource::Food]);
	const float PeasantRate = FieldRow->GatherRate(PeasantConstants->GatherRates[EHOLResource::Food]);
	const int32 PhaseSteps = TestSteps / 2;
	const double PhaseSeconds = PhaseSteps * TestStepSeconds;
	const double Slack = FMath::Max(BrotherRate, PeasantRate) * TestStepSeconds * 1.15 + 1e-3;
	const auto Touching = [&Sources](const int32 SourceIndex, const double BodyRadius)
	{
		return FVector2D(Sources[SourceIndex].Location) + FVector2D(-1.0, 0.0) * (Sources[SourceIndex].Radius + BodyRadius + 10.0);
	};
	Test.SetDown(Brother, Touching(BrotherField, BrotherConstants->Radius));
	Test.SetDown(Peasant0, Touching(PeasantField, PeasantConstants->Radius));
	TestTrue(TEXT("order of the Lay Brother to its field"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ Brother }), BrotherField));
	TestTrue(TEXT("order of the Peasant to its field"), HOLPlayerOrders::Gather(World, 0, TArray<uint32>({ Peasant0 }), PeasantField));
	const auto Run = [&Test, PhaseSteps]()
	{
		for (int32 Step = 0; Step < PhaseSteps; ++Step)
		{
			Test.RunStep();
		}
	};

	Run();
	const double BrotherBefore = Test.GetFoodGathered(Brother);
	const double PeasantBefore = Test.GetFoodGathered(Peasant0);
	TestEqual(TEXT("before the crusade: the Lay Brother at the field's rate"), BrotherBefore, BrotherRate * PhaseSeconds, Slack);

	Crusade->BeginCrusade(0);
	TestTrue(TEXT("the seat is on a crusade"), Crusade->IsCrusading(0));
	Run();
	const double BrotherDuring = Test.GetFoodGathered(Brother) - BrotherBefore;
	const double PeasantDuring = Test.GetFoodGathered(Peasant0) - PeasantBefore;
	TestEqual(TEXT("during the crusade: the Lay Brother's field rate + 15 %"), BrotherDuring, BrotherRate * 1.15 * PhaseSeconds, Slack);
	TestEqual(TEXT("during the crusade: the Peasant's field rate, unchanged"), PeasantDuring, PeasantRate * PhaseSeconds, Slack);

	Crusade->EndCrusade(0);
	TestFalse(TEXT("the crusade is over"), Crusade->IsCrusading(0));
	const double BrotherMid = Test.GetFoodGathered(Brother);
	Run();
	TestEqual(TEXT("after the crusade: the Lay Brother back at the field's rate"), Test.GetFoodGathered(Brother) - BrotherMid, BrotherRate * PhaseSeconds, Slack);
	return true;
}
#endif