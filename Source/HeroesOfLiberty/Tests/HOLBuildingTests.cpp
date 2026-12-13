// Copyright Epic Games, Inc. All Rights Reserved.

#include "Art/HOLArtVisual.h"
#include "Buildings/HOLBuilding.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Components/BoxComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/Engine.h"
#include "Engine/StaticMesh.h"
#include "StaticMeshResources.h"
#include "Engine/World.h"
#include "GameFramework/PlayerController.h"
#include "HOLCollision.h"
#include "Match/HOLPlayerColors.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "Player/HOLPlayerController.h"
#include "Misc/AutomationTest.h"
#include "Buildings/HOLConstructionSubsystem.h"
#include "Buildings/HOLConstructionRules.h"
#include "Buildings/HOLRubble.h"
#include "Match/HOLPlayerState.h"
#include "EngineUtils.h"
#include "Resources/HOLSourceSubsystem.h"
#include "Resources/HOLSourceTypes.h"
#include "Simulation/HOLUnitTypes.h"

#if WITH_DEV_AUTOMATION_TESTS

// J2 checks (D264): the building type table (D260) and the provisional look of a building (D261).
namespace UE::HeroesOfLiberty::Tests::Buildings
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;

	/** Pieces of a building painted with the given player colour, at the given tone. */
	int32 CountPiecesOfColor(const AHOLBuilding& Building, const int32 ColorIndex, const float Tone = 1.f)
	{
		FLinearColor Expected = FLinearColor(HOLPlayerColors::GetLinearColor(ColorIndex)) * Tone;
		Expected.A = 1.f;
		TArray<UStaticMeshComponent*> Pieces;
		Building.GetComponents(Pieces);
		int32 Count = 0;
		for (const UStaticMeshComponent* Piece : Pieces)
		{
			FLinearColor Color;
			const UMaterialInstanceDynamic* Material = Cast<UMaterialInstanceDynamic>(Piece->GetMaterial(0));
			if (Material && Material->GetVectorParameterValue(FHashedMaterialParameterInfo(TEXT("Color")), Color)
				&& Color.Equals(Expected, 1.e-4f))
			{
				++Count;
			}
		}
		return Count;
	}
}

// Buildings.Types moved to Script/Tests/HOLBuilding_Test.as (rouge vu 1496/1499, vert 1497/1499, 2026-11-17).

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBuildingAppearanceTest, "HeroesOfLiberty.Buildings.Appearance", UE::HeroesOfLiberty::Tests::Buildings::Flags)
bool FHOLBuildingAppearanceTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Buildings;

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	// As in a match: the actors spawned from now on are initialised (a building builds its look once initialised).
	World->InitializeActorsForPlay(FURL());

	// The Forum has a model since VisualInProgress V3a: the provisional shape of D261 is a house's (800 x 800 cm, 400 high).
	const FHOLBuildingTypeRow* Type = UHOLBuildingSettings::FindType(HOLBuildingTypeNames::House);
	if (!TestNotNull(TEXT("house in the table"), Type))
	{
		return false;
	}
	const double Tiles = Type->Footprint.X;
	AHOLBuilding* Building = World->SpawnActor<AHOLBuilding>();
	if (TestNotNull(TEXT("building spawned"), Building))
	{
		TestTrue(TEXT("replicated"), Building->GetIsReplicated());
		Building->Setup(HOLBuildingTypeNames::House, 2, 3);
		// The look is applied at the frame (D325): at once here.
		Building->ApplyPendingAppearance();
		TestEqual(TEXT("owner"), Building->GetOwnerPlayer(), static_cast<uint8>(2));

		TArray<UStaticMeshComponent*> Pieces;
		Building->GetComponents(Pieces);
		TestEqual(TEXT("a block, its top, a tower and its roof"), Pieces.Num(), 4);

		// The shape fills the type's visible size (D324 refined: its 16 x 16 m of tiles inset by VisualInset on every side,
		// at least 90 % of them) and height, standing on the ground, centred on the actor; its body, narrower, blocks.
		FBox Box(ForceInit);
		for (const UStaticMeshComponent* Piece : Pieces)
		{
			Box += Piece->Bounds.GetBox();
		}
		const double Seen = Tiles - 2.0 * UHOLBuildingSettings::GetVisualInset();
		const double Body = Tiles - 2.0 * UHOLBuildingSettings::GetBodyInset();
		TestTrue(FString::Printf(TEXT("the visible size of its footprint (%.0f cm)"), Seen), Box.GetSize().Equals(FVector(Seen, Seen, static_cast<double>(Type->Height)), 1.0));
		TestTrue(TEXT("at least 90 % of its tiles"), Seen >= 0.9 * Tiles - 0.01);
		TestTrue(TEXT("on the ground, centred"), Box.Min.Equals(FVector(-Seen * 0.5, -Seen * 0.5, 0.0), 1.0));
		TestTrue(TEXT("its body box"), Building->GetBodyBounds().GetSize().Equals(FVector2D(Body), 0.01));
		TestTrue(TEXT("its tiles box"), Building->GetFootprintBounds().GetSize().Equals(FVector2D(Tiles), 0.01));

		// The navmesh's forbidden area: the body widened by the bodies' clearance (D310), as tall as the shape.
		TArray<UBoxComponent*> Boxes;
		Building->GetComponents(Boxes);
		const double Clearance = UHOLBuildingSettings::GetBodyClearance();
		TestTrue(TEXT("forbidden area: the body and the clearance"), Boxes.Num() == 1 && Boxes[0]->CanEverAffectNavigation()
			&& Boxes[0]->GetScaledBoxExtent().Equals(FVector(Body * 0.5 + Clearance, Body * 0.5 + Clearance, Type->Height * 0.5), 1.0));

		TestEqual(TEXT("the roof at the owner's colour"), CountPiecesOfColor(*Building, 3), 1);
		TestEqual(TEXT("the top of the block at a darker tone of it"), CountPiecesOfColor(*Building, 3, AHOLBuilding::BaseTopTone), 1);
		Building->Setup(HOLBuildingTypeNames::House, 2, 5);
		// The look is applied at the frame (D325): at once here.
		Building->ApplyPendingAppearance();
		TestEqual(TEXT("a new colour repaints them"),
			CountPiecesOfColor(*Building, 5) + CountPiecesOfColor(*Building, 5, AHOLBuilding::BaseTopTone), 2);
		Building->GetComponents(Pieces);
		TestEqual(TEXT("without rebuilding the pieces"), Pieces.Num(), 4);
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

// VisualInProgress V3b (VI-Q3): the Forum's model (SM_Forum, a kit's pieces in one mesh) wears the player's colour on its
// material slot named "owner", on the cloth of the banners of its four turrets (VI-Q3 = B).
// The same checks as the provisional shape: repainted without rebuilding, a click on it selects it (D262), greyed when only
// remembered (F7.3 b).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBuildingForumColourTest, "HeroesOfLiberty.Buildings.ForumColour", UE::HeroesOfLiberty::Tests::Buildings::Flags)
bool FHOLBuildingForumColourTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Buildings;

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	AHOLBuilding* Building = World->SpawnActor<AHOLBuilding>();
	if (TestNotNull(TEXT("building spawned"), Building))
	{
		const FName OwnerSlot(TEXT("owner"));
		// The model's piece, the index of its "owner" slot (-1: none), and what that slot wears.
		const auto GetModel = [Building]() -> UStaticMeshComponent*
		{
			TArray<UStaticMeshComponent*> Pieces;
			Building->GetComponents(Pieces);
			return Pieces.Num() == 1 ? Pieces[0] : nullptr;
		};
		const auto OwnerSlotsOf = [OwnerSlot](const UStaticMeshComponent& Model)
		{
			TArray<int32> Result;
			const UStaticMesh* Mesh = Model.GetStaticMesh();
			for (int32 Index = 0; Mesh && Index < Mesh->GetStaticMaterials().Num(); ++Index)
			{
				if (Mesh->GetStaticMaterials()[Index].MaterialSlotName == OwnerSlot)
				{
					Result.Add(Index);
				}
			}
			return Result;
		};
		const auto SlotColor = [](const UStaticMeshComponent& Model, const int32 Index, FLinearColor& Out)
		{
			const UMaterialInstanceDynamic* Material = Cast<UMaterialInstanceDynamic>(Model.GetMaterial(Index));
			return Material && Material->GetVectorParameterValue(FHashedMaterialParameterInfo(TEXT("Color")), Out);
		};
		const auto Expected = [](const int32 ColorIndex)
		{
			FLinearColor Color(HOLPlayerColors::GetLinearColor(ColorIndex));
			Color.A = 1.f;
			return Color;
		};

		Building->Setup(HOLBuildingTypeNames::MainCentre, 2, 3);
		Building->ApplyPendingAppearance();
		UStaticMeshComponent* Model = GetModel();
		if (TestNotNull(TEXT("the Forum is one piece: its model"), Model))
		{
			TArray<int32> OwnerSlots = OwnerSlotsOf(*Model);
			TestEqual(TEXT("the model has one material slot named owner (the player's colour)"), OwnerSlots.Num(), 1);
			FLinearColor Painted;
			if (OwnerSlots.Num() == 1)
			{
				TestTrue(TEXT("the owner slot is painted with the player's colour"), SlotColor(*Model, OwnerSlots[0], Painted) && Painted.Equals(Expected(3), 1.e-4f));
				// The kit's own textures stay (no dynamic colour on the other slots).
				int32 Plain = 0;
				for (int32 Index = 0; Index < Model->GetNumMaterials(); ++Index)
				{
					Plain += Index != OwnerSlots[0] && !Cast<UMaterialInstanceDynamic>(Model->GetMaterial(Index)) ? 1 : 0;
				}
				TestTrue(TEXT("the other slots keep the kit's materials"), Plain >= 1);

				// A new colour repaints the same piece.
				Building->Setup(HOLBuildingTypeNames::MainCentre, 2, 5);
				Building->ApplyPendingAppearance();
				TestTrue(TEXT("a new colour repaints the model without rebuilding it"), GetModel() == Model
					&& SlotColor(*Model, OwnerSlots[0], Painted) && Painted.Equals(Expected(5), 1.e-4f));
			}

			// D262: a click over its middle selects the building; one beyond its footprint finds nothing.
			FHitResult Hit;
			World->LineTraceSingleByChannel(Hit, FVector(0.0, 0.0, 5000.0), FVector(0.0, 0.0, -100.0), HOLCollision::Selection);
			TestTrue(TEXT("the selection ray over its middle hits the Forum"), Hit.GetActor() == Building);
			FHitResult Miss;
			World->LineTraceSingleByChannel(Miss, FVector(1500.0, 1500.0, 5000.0), FVector(1500.0, 1500.0, -100.0), HOLCollision::Selection);
			TestTrue(TEXT("the selection ray beyond its footprint finds nothing"), Miss.GetActor() != Building);
		}

		Building->Setup(HOLBuildingTypeNames::MainCentre, 2, 5);
		Building->ApplyPendingAppearance();
		// VI-Q3 = B (the user, 2026-11-04): the colour is on the banners of the four turrets (a pole in the kit's planks, a cloth in
		// the owner slot), the roof keeps its wood texture; the whole stays within the table's 10 m.
		const UStaticMeshComponent* Banners = GetModel();
		if (TestNotNull(TEXT("banners: one piece"), Banners) && Banners->GetStaticMesh())
		{
			TestEqual(TEXT("the table's model is the banner one"), Banners->GetStaticMesh()->GetName(), FString(TEXT("SM_Forum")));
			bool bPoles = false;
			for (const FStaticMaterial& Slot : Banners->GetStaticMesh()->GetStaticMaterials())
			{
				bPoles |= Slot.MaterialSlotName == TEXT("planks");
			}
			TestTrue(TEXT("the poles' wood slot is there"), bPoles);
			TestTrue(TEXT("no taller than the table's 10 m"), Banners->Bounds.GetBox().Max.Z <= 1000.0);
			// The owner slot holds the four cloths alone (4 boxes of 12 triangles): the pyramid roof keeps the kit's wood.
			int32 OwnerTriangles = 0;
			const FStaticMeshRenderData* RenderData = Banners->GetStaticMesh()->GetRenderData();
			const TArray<int32> BannerOwnerSlots = OwnerSlotsOf(*Banners);
			if (RenderData && RenderData->LODResources.Num() > 0)
			{
				for (const FStaticMeshSection& Section : RenderData->LODResources[0].Sections)
				{
					OwnerTriangles += BannerOwnerSlots.Contains(Section.MaterialIndex) ? static_cast<int32>(Section.NumTriangles) : 0;
				}
			}
			TestEqual(TEXT("the owner slot is the four cloths, not the roof"), OwnerTriangles, 4 * 12);
		}

		// F7.3 (b): seen once, then out of sight: no texture left to grey, every slot a plain colour toward the memory's grey, the
		// owner's too (ApplyColors).
		Building->SetFogDraw(EHOLBuildingDraw::Memory, EHOLBuildingSight::Standing);
		Building->ApplyPendingAppearance();
		const UStaticMeshComponent* Remembered = GetModel();
		if (TestNotNull(TEXT("remembered: one piece"), Remembered))
		{
			bool bAllPainted = true;
			for (int32 Index = 0; Index < Remembered->GetNumMaterials(); ++Index)
			{
				bAllPainted &= Cast<UMaterialInstanceDynamic>(Remembered->GetMaterial(Index)) != nullptr;
			}
			TestTrue(TEXT("remembered: every slot is a plain colour"), bAllPainted);
			const TArray<int32> Slots = OwnerSlotsOf(*Remembered);
			FLinearColor Painted;
			TestTrue(TEXT("remembered: the owner's colour is greyed"), Slots.Num() == 1 && SlotColor(*Remembered, Slots[0], Painted)
				&& !Painted.Equals(Expected(5), 1.e-3f));
		}
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

// AR7a checks (AR-Q2a, AR-Q2b): the Archery range's row of the real table, the Barracks' double, and its provisional
// shape built from it: a low shelter along one side, no tower, three targets at the owner's colour in the yard. The
// Barracks keeps the block and tower of D261.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBuildingArcheryRangeTest, "HeroesOfLiberty.Buildings.ArcheryRange", UE::HeroesOfLiberty::Tests::Buildings::Flags)
bool FHOLBuildingArcheryRangeTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Buildings;

	const FHOLBuildingTypeRow* Range = UHOLBuildingSettings::FindType(HOLBuildingTypeNames::ArcheryRange);
	const FHOLBuildingTypeRow* Barracks = UHOLBuildingSettings::FindType(HOLBuildingTypeNames::Barracks);
	if (!TestNotNull(TEXT("Archery range in the building type table"), Range) || !TestNotNull(TEXT("Barracks in the table"), Barracks))
	{
		return false;
	}
	// AR-Q2a: the Barracks' double.
	TestFalse(TEXT("named"), Range->DisplayName.IsEmpty());
	TestEqual(TEXT("3 x 3 tiles (12 x 12 m)"), Range->Footprint, FVector2D(1200.0, 1200.0));
	TestEqual(TEXT("height 600"), Range->Height, 600.f);
	TestEqual(TEXT("1500 health points"), Range->MaxHealth, 1500);
	TestEqual(TEXT("ranged armour 40"), Range->RangedArmor, 40);
	TestEqual(TEXT("150 wood, nothing else"), Range->Cost.ToString(), FHOLResources(0, 150, 0, 0).ToString());
	TestEqual(TEXT("built in 20 s"), Range->BuildTime, 20.f);
	TestEqual(TEXT("queue of 5"), Range->MaxQueue, 5);
	TestTrue(TEXT("military"), Range->Category == EHOLBuildingCategory::Military);
	TestEqual(TEXT("age 0"), Range->Age, 0);
	TestEqual(TEXT("no population"), Range->PopulationProvided, 0);
	TestTrue(TEXT("no deposit"), Range->Accepts.IsEmpty());
	TestTrue(TEXT("no final mesh: its provisional shape"), HOLArtVisual::ResolveMesh(nullptr, HOLBuildingTypeNames::ArcheryRange, NAME_None, FSoftObjectPath()).IsNull());
	TestTrue(TEXT("its shape: a range (AR-Q2b)"), Range->Shape == EHOLBuildingShape::Range);
	TestTrue(TEXT("the Barracks keeps the block and tower (D261)"), Barracks->Shape == EHOLBuildingShape::BlockAndTower);

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	const auto GetBox = [](const TArray<UStaticMeshComponent*>& Pieces)
	{
		FBox Box(ForceInit);
		for (const UStaticMeshComponent* Piece : Pieces)
		{
			Box += Piece->Bounds.GetBox();
		}
		return Box;
	};

	// The finished range, at colour 4.
	AHOLBuilding* Building = World->SpawnActor<AHOLBuilding>();
	if (TestNotNull(TEXT("range spawned"), Building))
	{
		Building->Setup(HOLBuildingTypeNames::ArcheryRange, 1, 4);
		Building->ApplyPendingAppearance();
		TArray<UStaticMeshComponent*> Pieces;
		Building->GetComponents(Pieces);
		const FBox Box = GetBox(Pieces);
		const double Seen = UHOLBuildingSettings::GetVisualSize(Range->Footprint).X;
		TestTrue(FString::Printf(TEXT("the visible size of its 12 x 12 m (%.0f cm), on the ground, centred"), Seen),
			FVector2D(Box.GetSize()).Equals(FVector2D(Seen), 1.0) && Box.Min.Equals(FVector(-Seen * 0.5, -Seen * 0.5, 0.0), 1.0));

		// Low: nothing higher than the shelter, the block of D261 without its tower.
		const double BlockTop = Range->Height * AHOLBuilding::BaseHeightRatio;
		const double ShelterTop = Range->Height * (AHOLBuilding::BaseHeightRatio + AHOLBuilding::CapThicknessRatio);
		TestTrue(FString::Printf(TEXT("low, no tower: top at %.0f cm, the shelter's %.0f"), Box.Max.Z, ShelterTop),
			FMath::IsNearlyEqual(Box.Max.Z, ShelterTop, 1.0));
		// The pieces reaching the block's height: the shelter and its roof, along one whole side, at most half the depth.
		int32 Tall = 0;
		bool bShelterAlongASide = true;
		FBox Shelter(ForceInit);
		for (const UStaticMeshComponent* Piece : Pieces)
		{
			const FBox PieceBox = Piece->Bounds.GetBox();
			if (PieceBox.Max.Z >= BlockTop - 1.0)
			{
				++Tall;
				Shelter += PieceBox;
				bShelterAlongASide &= FMath::IsNearlyEqual(PieceBox.GetSize().Y, Seen, 1.0) && PieceBox.GetSize().X <= Seen * 0.5;
			}
		}
		TestEqual(TEXT("the shelter and its roof alone reach the block's height"), Tall, 2);
		TestTrue(TEXT("the shelter: one whole side, at most half the depth"), bShelterAlongASide
			&& (FMath::IsNearlyEqual(Shelter.Min.X, -Seen * 0.5, 1.0) || FMath::IsNearlyEqual(Shelter.Max.X, Seen * 0.5, 1.0)));
		TestEqual(TEXT("its roof at the darker tone of the owner's colour"), CountPiecesOfColor(*Building, 4, AHOLBuilding::BaseTopTone), 1);

		// Three targets' marks at the owner's colour, in the yard (out of the shelter), seen from above (not edge-on).
		int32 Targets = 0;
		int32 InYard = 0;
		FLinearColor Expected = FLinearColor(HOLPlayerColors::GetLinearColor(4));
		Expected.A = 1.f;
		for (const UStaticMeshComponent* Piece : Pieces)
		{
			FLinearColor Color;
			const UMaterialInstanceDynamic* Material = Cast<UMaterialInstanceDynamic>(Piece->GetMaterial(0));
			if (Material && Material->GetVectorParameterValue(FHashedMaterialParameterInfo(TEXT("Color")), Color) && Color.Equals(Expected, 1.e-4f))
			{
				++Targets;
				const FBox PieceBox = Piece->Bounds.GetBox();
				const bool bOutOfShelter = PieceBox.Min.X > Shelter.Max.X || PieceBox.Max.X < Shelter.Min.X;
				const bool bSeenFromAbove = PieceBox.GetSize().X >= 0.5 * PieceBox.GetSize().Y;
				InYard += bOutOfShelter && bSeenFromAbove ? 1 : 0;
			}
		}
		TestEqual(TEXT("three targets' marks at the owner's colour"), Targets, 3);
		TestEqual(TEXT("in the yard, facing up"), InYard, 3);
		Building->Destroy();
	}

	// The Barracks: still a block and a tower, as high as its type.
	AHOLBuilding* Other = World->SpawnActor<AHOLBuilding>();
	if (TestNotNull(TEXT("barracks spawned"), Other))
	{
		Other->Setup(HOLBuildingTypeNames::Barracks, 1, 4);
		Other->ApplyPendingAppearance();
		TArray<UStaticMeshComponent*> Pieces;
		Other->GetComponents(Pieces);
		TestEqual(TEXT("barracks: a block, its top, a tower and its roof"), Pieces.Num(), 4);
		TestTrue(TEXT("barracks: its tower as high as its type"), FMath::IsNearlyEqual(GetBox(Pieces).Max.Z, static_cast<double>(Barracks->Height), 1.0));
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

// J6a.3 checks: a foundation (D311, D312) blocks nothing, is selected like a building; finished, it is a building. J6a.4: a
// foundation is a ghost its owner alone sees (nothing elsewhere), a site shows its slab and the building rising from it.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBuildingFoundationTest, "HeroesOfLiberty.Buildings.Foundation", UE::HeroesOfLiberty::Tests::Buildings::Flags)
bool FHOLBuildingFoundationTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Buildings;

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	// Another player's foundation (no local owner here): nothing shown, nothing to click (J6a.4).
	AHOLBuilding* Other = World->SpawnActor<AHOLBuilding>();
	if (TestNotNull(TEXT("another player's building spawned"), Other))
	{
		Other->Setup(HOLBuildingTypeNames::House, 1, 3, EHOLConstructionState::Foundation);
		// The look is applied at the frame (D325): at once here.
		Other->ApplyPendingAppearance();
		TArray<UStaticMeshComponent*> Pieces;
		Other->GetComponents(Pieces);
		TestFalse(TEXT("another player's foundation: not seen here"), Other->IsSeenHere());
		TestEqual(TEXT("another player's foundation: no piece"), Pieces.Num(), 0);
		FHitResult Hit;
		const FVector Above(100.0, 100.0, 5000.0);
		TestFalse(TEXT("another player's foundation: nothing to click"),
			World->LineTraceSingleByChannel(Hit, Above, Above - FVector(0.0, 0.0, 10000.0), HOLCollision::Selection));
		Other->Destroy();
	}

	// The player's own: its local controller owns it, as the server spawns it (J6a.3; local as the game mode makes it).
	APlayerController* Owner = World->SpawnActor<APlayerController>();
	if (Owner)
	{
		Owner->SetAsLocalPlayerController();
	}
	AHOLBuilding* Building = World->SpawnActor<AHOLBuilding>();
	const FHOLBuildingTypeRow* House = UHOLBuildingSettings::FindType(HOLBuildingTypeNames::House);
	if (TestNotNull(TEXT("building spawned"), Building) && TestNotNull(TEXT("controller spawned"), Owner) && TestNotNull(TEXT("house in the table"), House))
	{
		Building->SetOwner(Owner);
		Building->Setup(HOLBuildingTypeNames::House, 0, 2, EHOLConstructionState::Foundation);
		// The look is applied at the frame (D325): at once here.
		Building->ApplyPendingAppearance();
		TestTrue(TEXT("a foundation"), Building->IsFoundation() && !Building->IsFinished() && !Building->HasWorkStarted());
		TestTrue(TEXT("its owner's: seen here"), Building->IsSeenHere());

		// A ghost (J6a.4): the frame on the ground, the edges of its volume, an unseen box to click; no slab.
		TArray<UStaticMeshComponent*> Pieces;
		Building->GetComponents(Pieces);
		FBox Box(ForceInit);
		int32 Unseen = 0;
		for (const UStaticMeshComponent* Piece : Pieces)
		{
			Box += Piece->Bounds.GetBox();
			Unseen += Piece->IsVisible() ? 0 : 1;
		}
		TestEqual(TEXT("a ghost: 4 frame pieces, 8 edges, an unseen box"), Pieces.Num(), 13);
		TestEqual(TEXT("one piece unseen (the box a click hits)"), Unseen, 1);
		TestTrue(TEXT("over the visible shape (D324 refined: inset in its 6 x 6 m)"), FVector2D(Box.GetSize()).Equals(UHOLBuildingSettings::GetVisualSize(House->Footprint), 1.0));
		TestTrue(TEXT("as high as the building"), FMath::IsNearlyEqual(Box.Max.Z, static_cast<double>(House->Height), 1.0));
		TestEqual(TEXT("no piece at the owner's plain colour (lightened)"), CountPiecesOfColor(*Building, 2), 0);

		// Blocks nothing (D312), selected like a building (D262).
		TArray<UBoxComponent*> Boxes;
		Building->GetComponents(Boxes);
		TestTrue(TEXT("its forbidden area does not count for the navmesh"), Boxes.Num() == 1 && !Boxes[0]->CanEverAffectNavigation());
		FHitResult Hit;
		const FVector Above(100.0, 100.0, 5000.0);
		World->LineTraceSingleByChannel(Hit, Above, Above - FVector(0.0, 0.0, 10000.0), HOLCollision::Selection);
		TestTrue(TEXT("the selection ray hits the ghost"), Hit.GetActor() == Building);

		// Its first work (D312): a site, the foundation's slab, border and stakes, the building over it barely risen; its
		// forbidden area counted.
		Building->SetConstructionState(EHOLConstructionState::UnderConstruction);
		// The look is applied at the frame (D325): at once here.
		Building->ApplyPendingAppearance();
		Building->GetComponents(Pieces);
		Box = FBox(ForceInit);
		for (const UStaticMeshComponent* Piece : Pieces)
		{
			Box += Piece->Bounds.GetBox();
		}
		TestEqual(TEXT("a site: the foundation (9) and the building (4)"), Pieces.Num(), 13);
		TestEqual(TEXT("its border and the roof at the owner's colour"), CountPiecesOfColor(*Building, 2), 5);
		TestTrue(TEXT("barely risen"), Box.Max.Z <= AHOLBuilding::FoundationStakeHeight + 1.0);
		TestTrue(TEXT("a site: its forbidden area counts"), Boxes.Num() == 1 && Boxes[0]->CanEverAffectNavigation());
		// Half its work: half its height.
		Building->SetConstructionWork(Building->GetTotalWork() / 2);
		// The look is applied at the frame (D325): at once here.
		Building->ApplyPendingAppearance();
		Box = FBox(ForceInit);
		for (const UStaticMeshComponent* Piece : Pieces)
		{
			Box += Piece->Bounds.GetBox();
		}
		TestTrue(FString::Printf(TEXT("half its work: half its height (%.0f cm)"), Box.Max.Z), FMath::IsNearlyEqual(Box.Max.Z, House->Height * 0.5, 2.0));

		// Finished: the building's shape, whole, its forbidden area counted.
		Building->SetConstructionState(EHOLConstructionState::Finished);
		// The look is applied at the frame (D325): at once here.
		Building->ApplyPendingAppearance();
		Building->GetComponents(Pieces);
		Box = FBox(ForceInit);
		for (const UStaticMeshComponent* Piece : Pieces)
		{
			Box += Piece->Bounds.GetBox();
		}
		TestEqual(TEXT("finished: a block, its top, a tower and its roof"), Pieces.Num(), 4);
		TestTrue(TEXT("finished: whole"), FMath::IsNearlyEqual(Box.Max.Z, static_cast<double>(House->Height), 1.0));
		TestTrue(TEXT("finished: its forbidden area counts"), Boxes.Num() == 1 && Boxes[0]->CanEverAffectNavigation());
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

// D692 / D1001 (ELROND-1304, NOT COMPILED, red by design: the stub reads no MeleeDamagePercent and the CSV has no such column yet):
// a stone wall is hurt by siege only, a wooden building takes a reduced melee blow plus the full siege one. Through the real
// chain: the type row, then UHOLConstructionSubsystem::DamageBuilding on a finished building (health read back).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBuildingMeleeVersusMaterialTest, "HeroesOfLiberty.Buildings.MeleeVersusMaterial", UE::HeroesOfLiberty::Tests::Buildings::Flags)
bool FHOLBuildingMeleeVersusMaterialTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	const FName StoneName(TEXT("StoneWall"));
	const FName WoodName(TEXT("TowerWood"));
	const FHOLBuildingTypeRow* Stone = UHOLBuildingSettings::FindType(StoneName);
	const FHOLBuildingTypeRow* Wood = UHOLBuildingSettings::FindType(WoodName);
	AHOLBuilding* StoneWall = World->SpawnActor<AHOLBuilding>();
	AHOLBuilding* WoodTower = World->SpawnActor<AHOLBuilding>();
	if (TestNotNull(TEXT("StoneWall in the table"), Stone) && TestNotNull(TEXT("TowerWood in the table"), Wood)
		&& TestNotNull(TEXT("stone spawned"), StoneWall) && TestNotNull(TEXT("wood spawned"), WoodTower))
	{
		TestEqual(TEXT("stone: no melee reaches it (column MeleeDamagePercent 0)"), Stone->MeleeDamagePercent, 0);
		TestTrue(TEXT("wood: a reduced melee blow (column between 1 and 99)"), Wood->MeleeDamagePercent > 0 && Wood->MeleeDamagePercent < 100);

		for (AHOLBuilding* Building : { StoneWall, WoodTower })
		{
			Building->Setup(Building == StoneWall ? StoneName : WoodName, 0, 1, EHOLConstructionState::Foundation);
			Building->SetConstructionState(EHOLConstructionState::Finished);
			Building->SetConstructionWork(Building->GetTotalWork());
		}
		const int32 StoneFull = StoneWall->GetHealth();
		const int32 WoodFull = WoodTower->GetHealth();
		constexpr int32 Blow = 100;

		TestEqual(TEXT("stone, melee blow: nothing dealt"), UHOLConstructionSubsystem::DamageBuilding(*StoneWall, Blow, EHOLAttackType::Melee), 0);
		TestEqual(TEXT("stone, hero blow: nothing dealt"), UHOLConstructionSubsystem::DamageBuilding(*StoneWall, Blow, EHOLAttackType::Hero), 0);
		// D692 (1) (the user, 2026-12-11): an arrow takes nothing off stone either (no 1-damage floor), the health is the proof.
		TestEqual(TEXT("stone, arrow: nothing dealt"), UHOLConstructionSubsystem::DamageBuilding(*StoneWall, Blow, EHOLAttackType::Ranged), 0);
		TestEqual(TEXT("stone, after melee, hero and arrow: health unchanged"), StoneWall->GetHealth(), StoneFull);
		TestEqual(TEXT("stone, siege blow: all of it dealt"), UHOLConstructionSubsystem::DamageBuilding(*StoneWall, Blow, EHOLAttackType::Siege), Blow);
		TestEqual(TEXT("stone, health after the siege blow"), StoneWall->GetHealth(), StoneFull - Blow);

		const int32 WoodMelee = UHOLConstructionSubsystem::DamageBuilding(*WoodTower, Blow, EHOLAttackType::Melee);
		TestTrue(TEXT("wood, melee blow: something dealt, less than the blow"), WoodMelee > 0 && WoodMelee < Blow);
		TestEqual(TEXT("wood, melee blow: the column's share of it"), WoodMelee, Blow * Wood->MeleeDamagePercent / 100);
		TestEqual(TEXT("wood, siege blow: all of it dealt"), UHOLConstructionSubsystem::DamageBuilding(*WoodTower, Blow, EHOLAttackType::Siege), Blow);
		TestEqual(TEXT("wood, health after both"), WoodTower->GetHealth(), WoodFull - WoodMelee - Blow);
		// Wood is unchanged (Q-bois-tirs-zero, default: stone only): an arrow still loses RangedArmor, 1 at least.
		TestEqual(TEXT("wood, arrow: the blow less RangedArmor"), UHOLConstructionSubsystem::DamageBuilding(*WoodTower, Blow, EHOLAttackType::Ranged), Blow - Wood->RangedArmor);

		// The pure rule, with a percent the table does not carry (not the only proof: the two blocks above run the chain).
		TestEqual(TEXT("rule: 0 percent melee, no 1-damage floor"), HOLConstruction::GetBuildingDamage(100, EHOLAttackType::Melee, 40, 0), 0);
		TestEqual(TEXT("rule: 50 percent melee"), HOLConstruction::GetBuildingDamage(100, EHOLAttackType::Melee, 40, 50), 50);
		TestEqual(TEXT("rule: 0 percent, siege untouched"), HOLConstruction::GetBuildingDamage(100, EHOLAttackType::Siege, 40, 0), 100);
		TestEqual(TEXT("rule: 0 percent, an arrow does nothing (no 1-damage floor)"), HOLConstruction::GetBuildingDamage(100, EHOLAttackType::Ranged, 40, 0), 0);
		TestEqual(TEXT("rule: 50 percent, an arrow keeps the 3-argument rule"), HOLConstruction::GetBuildingDamage(100, EHOLAttackType::Ranged, 40, 50), 60);
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

// D692 (1), Q-bois-tirs-zero = A (ELROND-1345): stone takes nothing from arrows, wood keeps the floor of 1 health per arrow (an arrow
// weaker than RangedArmor still scratches the Palisade, the Palisade Gate and the wooden Tower). Through the real chain: the type row,
// then UHOLConstructionSubsystem::DamageBuilding on a finished building, the health read back.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBuildingWoodArrowFloorTest, "HeroesOfLiberty.Buildings.WoodArrowFloor", UE::HeroesOfLiberty::Tests::Buildings::Flags)
bool FHOLBuildingWoodArrowFloorTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	const FName Names[] = { FName(TEXT("Palisade")), FName(TEXT("PalisadeGate")), FName(TEXT("TowerWood")), FName(TEXT("StoneWall")), FName(TEXT("StoneGate")), FName(TEXT("StoneTower")) };
	for (const FName& Name : Names)
	{
		const bool bStone = Name.ToString().StartsWith(TEXT("Stone"));
		const FHOLBuildingTypeRow* Type = UHOLBuildingSettings::FindType(Name);
		AHOLBuilding* Building = World->SpawnActor<AHOLBuilding>();
		if (!TestNotNull(*FString::Printf(TEXT("%s in the table"), *Name.ToString()), Type) || !TestNotNull(TEXT("building spawned"), Building))
		{
			continue;
		}
		Building->Setup(Name, 0, 1, EHOLConstructionState::Foundation);
		Building->SetConstructionState(EHOLConstructionState::Finished);
		Building->SetConstructionWork(Building->GetTotalWork());
		const int32 Full = Building->GetHealth();
		TestTrue(*FString::Printf(TEXT("%s: an arrow weaker than its RangedArmor (%d)"), *Name.ToString(), Type->RangedArmor), Type->RangedArmor > 5);

		// Five arrows of 5 damage, each less than the armour: wood loses 1 health per arrow, stone nothing.
		const int32 PerArrow = bStone ? 0 : 1;
		for (int32 Arrow = 1; Arrow <= 5; ++Arrow)
		{
			TestEqual(*FString::Printf(TEXT("%s, weak arrow %d: dealt"), *Name.ToString(), Arrow), UHOLConstructionSubsystem::DamageBuilding(*Building, 5, EHOLAttackType::Ranged), PerArrow);
		}
		TestEqual(*FString::Printf(TEXT("%s: health after five weak arrows"), *Name.ToString()), Building->GetHealth(), Full - 5 * PerArrow);
		// An arrow of 0 damage (a modifier took it all) is still 1 on wood.
		TestEqual(*FString::Printf(TEXT("%s, 0-damage arrow: dealt"), *Name.ToString()), UHOLConstructionSubsystem::DamageBuilding(*Building, 0, EHOLAttackType::Ranged), PerArrow);
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

// D345.2a: a building's health (its work's share, the damage kept), its armour against arrows, its destruction (its
// footprint reopened, rubble that blocks nothing nor answers a click).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBuildingDamageTest, "HeroesOfLiberty.Buildings.Damage", UE::HeroesOfLiberty::Tests::Buildings::Flags)
bool FHOLBuildingDamageTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	const FHOLBuildingTypeRow* House = UHOLBuildingSettings::FindType(HOLBuildingTypeNames::House);
	AHOLBuilding* Site = World->SpawnActor<AHOLBuilding>();
	if (TestNotNull(TEXT("house in the table"), House) && TestNotNull(TEXT("site spawned"), Site))
	{
		TestEqual(TEXT("every building: 40 ranged armour (D345)"), House->RangedArmor, 40);
		Site->Setup(HOLBuildingTypeNames::House, 0, 1, EHOLConstructionState::Foundation);
		TestEqual(TEXT("a bare foundation: 1 health"), Site->GetHealth(), 1);
		Site->SetConstructionState(EHOLConstructionState::UnderConstruction);
		Site->SetConstructionWork(Site->GetTotalWork() / 2);
		TestEqual(TEXT("half built: half the health"), Site->GetHealth(), House->MaxHealth / 2);
		TestEqual(TEXT("50 ranged: 10 dealt"), UHOLConstructionSubsystem::DamageBuilding(*Site, 50, EHOLAttackType::Ranged), 10);
		TestTrue(TEXT("hurt"), Site->IsHurt());
		Site->SetConstructionWork(Site->GetTotalWork());
		Site->SetConstructionState(EHOLConstructionState::Finished);
		TestEqual(TEXT("finished: the damage kept"), Site->GetHealth(), House->MaxHealth - 10);

		TArray<UBoxComponent*> Boxes;
		Site->GetComponents(Boxes);
		TestTrue(TEXT("its footprint blocks the navmesh"), Boxes.Num() == 1 && Boxes[0]->CanEverAffectNavigation());
		TestEqual(TEXT("a blow of all its health: all of it dealt"), UHOLConstructionSubsystem::DamageBuilding(*Site, 100000, EHOLAttackType::Melee),
			House->MaxHealth - 10);
		TestTrue(TEXT("destroyed"), !IsValid(Site));
		TestTrue(TEXT("its footprint no longer blocks"), Boxes.Num() == 1 && !Boxes[0]->CanEverAffectNavigation());
		int32 Rubbles = 0;
		for (TActorIterator<AHOLRubble> It(World); It; ++It)
		{
			++Rubbles;
			TestEqual(TEXT("the rubble of a house"), It->GetTypeName(), HOLBuildingTypeNames::House);
			TestTrue(TEXT("it goes away after 10 s"), FMath::IsNearlyEqual(It->GetLifeSpan(), AHOLRubble::LifeSeconds, 0.5f));
			FHitResult Hit;
			const FVector Above = It->GetActorLocation() + FVector(0.0, 0.0, 5000.0);
			TestFalse(TEXT("the rubble answers no click"), World->LineTraceSingleByChannel(Hit, Above, Above - FVector(0.0, 0.0, 10000.0), HOLCollision::Selection));
		}
		TestEqual(TEXT("rubble left"), Rubbles, 1);
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

// IA1.2 F5 (IA1.2-Q3): a farm (a Walkable type of the real table) is walked over and stood on, finished or not: its footprint
// never blocks the navmesh (no forbidden area, so no keep-out nor body on the paths, which all read BlocksNavigation); a mill
// still does. Another building is still refused on a farm, and a farm on another building (the placement ignores units).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBuildingWalkableTest, "HeroesOfLiberty.Buildings.Walkable", UE::HeroesOfLiberty::Tests::Buildings::Flags)
bool FHOLBuildingWalkableTest::RunTest(const FString& Parameters)
{
	using EState = EHOLConstructionState;

	const FHOLBuildingTypeRow* Farm = UHOLBuildingSettings::FindType(HOLBuildingTypeNames::Farm);
	const FHOLBuildingTypeRow* Mill = UHOLBuildingSettings::FindType(HOLBuildingTypeNames::Mill);
	if (!TestNotNull(TEXT("farm in the building type table"), Farm) || !TestNotNull(TEXT("mill in the building type table"), Mill))
	{
		return false;
	}
	TestTrue(TEXT("the farm is walked over (table)"), Farm->Walkable);
	TestFalse(TEXT("the mill is not (table)"), Mill->Walkable);

	// The rule: a Walkable type never blocks; any other as D312 (not as a bare foundation).
	TestFalse(TEXT("rule: walkable foundation"), HOLConstruction::BlocksNavigation(EState::Foundation, true));
	TestFalse(TEXT("rule: walkable site"), HOLConstruction::BlocksNavigation(EState::UnderConstruction, true));
	TestFalse(TEXT("rule: walkable, finished"), HOLConstruction::BlocksNavigation(EState::Finished, true));
	TestFalse(TEXT("rule: other foundation"), HOLConstruction::BlocksNavigation(EState::Foundation, false));
	TestTrue(TEXT("rule: other site"), HOLConstruction::BlocksNavigation(EState::UnderConstruction, false));
	TestTrue(TEXT("rule: other, finished"), HOLConstruction::BlocksNavigation(EState::Finished, false));

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	// A farm at the origin (8 x 8 m: -400 to 400), through its whole construction, as the build chain sets its states.
	AHOLBuilding* FarmBuilding = World->SpawnActor<AHOLBuilding>(FVector::ZeroVector, FRotator::ZeroRotator);
	// A finished mill 30 m away (2600 to 3400 along X).
	AHOLBuilding* MillBuilding = World->SpawnActor<AHOLBuilding>(FVector(3000.0, 0.0, 0.0), FRotator::ZeroRotator);
	if (TestNotNull(TEXT("farm spawned"), FarmBuilding) && TestNotNull(TEXT("mill spawned"), MillBuilding))
	{
		TArray<UBoxComponent*> FarmBoxes;
		FarmBuilding->GetComponents(FarmBoxes);
		const auto FarmAreaCounts = [&FarmBoxes]() { return FarmBoxes.Num() == 1 && FarmBoxes[0]->CanEverAffectNavigation(); };

		FarmBuilding->Setup(HOLBuildingTypeNames::Farm, 0, 1, EState::Foundation);
		TestFalse(TEXT("farm foundation: does not block (D312)"), FarmBuilding->BlocksNavigation());
		TestFalse(TEXT("farm foundation: no forbidden area"), FarmAreaCounts());

		FarmBuilding->SetConstructionState(EState::UnderConstruction);
		FarmBuilding->SetConstructionWork(FarmBuilding->GetTotalWork() / 2);
		TestFalse(TEXT("farm site: does not block"), FarmBuilding->BlocksNavigation());
		TestFalse(TEXT("farm site: no forbidden area"), FarmAreaCounts());

		FarmBuilding->SetConstructionWork(FarmBuilding->GetTotalWork());
		FarmBuilding->SetConstructionState(EState::Finished);
		TestTrue(TEXT("farm finished"), FarmBuilding->IsFinished());
		TestFalse(TEXT("farm finished: does not block"), FarmBuilding->BlocksNavigation());
		TestFalse(TEXT("farm finished: no forbidden area"), FarmAreaCounts());

		MillBuilding->Setup(HOLBuildingTypeNames::Mill, 1, 2);
		TArray<UBoxComponent*> MillBoxes;
		MillBuilding->GetComponents(MillBoxes);
		TestTrue(TEXT("mill finished: blocks"), MillBuilding->BlocksNavigation());
		TestTrue(TEXT("mill finished: its forbidden area counts"), MillBoxes.Num() == 1 && MillBoxes[0]->CanEverAffectNavigation());

		// What the keep-out of the bodies and the paths read (HOLSimulationProcessors, HOLUnitOrderProcessor): the mill alone.
		int32 Blocking = 0;
		for (TActorIterator<AHOLBuilding> It(World); It; ++It)
		{
			Blocking += It->GetType() && It->BlocksNavigation() ? 1 : 0;
		}
		TestEqual(TEXT("one footprint kept out of: the mill's"), Blocking, 1);

		// The placement: buildings still refused over a farm, a farm still refused over a building (D311: touching is fine).
		const auto Check = [World](const FVector2D& Min, const FVector2D& Max)
		{
			return int32(UHOLConstructionSubsystem::CheckPlacement(*World, FBox2D(Min, Max), 0));
		};
		TestEqual(TEXT("a second farm half over the farm: refused"),
			Check(FVector2D(0.0, -400.0), FVector2D(800.0, 400.0)), int32(EHOLPlacementRefusal::Building));
		TestEqual(TEXT("a house on the farm: refused"),
			Check(FVector2D(-400.0, -400.0), FVector2D(400.0, 400.0)), int32(EHOLPlacementRefusal::Building));
		TestEqual(TEXT("a farm half over the mill: refused"),
			Check(FVector2D(2800.0, -400.0), FVector2D(3600.0, 400.0)), int32(EHOLPlacementRefusal::Building));
		TestNotEqual(TEXT("a house touching the farm: no building in the way"),
			Check(FVector2D(400.0, -400.0), FVector2D(1200.0, 400.0)), int32(EHOLPlacementRefusal::Building));
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

// IA1.2 F6a (IA1.2-Q2): a farm's field is born and dies with the farm, on the real chain in a test world: the real building
// and source tables, the real source registry started as at the match start, the states set as the build chain sets them
// (HOLBuildProcessor ends a site by SetConstructionState(Finished), its one place), the destruction through DamageBuilding
// (what the combat calls). A farm under construction has no field; finished, it has one at its centre, its owner's; a mill
// none; a farm born finished (a deferred spawn set up finished, as hol.Cheat.SpawnBuilding of the scenarios, or set up
// finished after a spawn) has its own; a destroyed farm's field leaves the map, once, and the others stay.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBuildingFarmFieldTest, "HeroesOfLiberty.Buildings.FarmField", UE::HeroesOfLiberty::Tests::Buildings::Flags)
bool FHOLBuildingFarmFieldTest::RunTest(const FString& Parameters)
{
	using EState = EHOLConstructionState;

	const FHOLBuildingTypeRow* Farm = UHOLBuildingSettings::FindType(HOLBuildingTypeNames::Farm);
	const FHOLBuildingTypeRow* Mill = UHOLBuildingSettings::FindType(HOLBuildingTypeNames::Mill);
	if (!TestNotNull(TEXT("farm in the building type table"), Farm) || !TestNotNull(TEXT("mill in the building type table"), Mill))
	{
		return false;
	}
	TestEqual(TEXT("the farm's source (table)"), Farm->Source, HOLSourceTypeNames::FarmField);
	TestTrue(TEXT("the mill has none (table)"), Mill->Source.IsNone());

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	UHOLSourceSubsystem* Sources = World->GetSubsystem<UHOLSourceSubsystem>();
	if (TestNotNull(TEXT("source registry"), Sources))
	{
		// As the match starts: the registry takes sources from now on (no map here: none of its own).
		Sources->OnWorldBeginPlay(*World);
		const int32 FieldType = Sources->GetTypeNames().IndexOfByKey(HOLSourceTypeNames::FarmField);
		TestTrue(TEXT("FarmField in the source type table"), FieldType != INDEX_NONE);
		// The standing farm fields of a slot (any slot when negative).
		const auto CountFields = [Sources, FieldType](const int32 Slot)
		{
			int32 Count = 0;
			for (const FHOLSource& Source : Sources->GetSources())
			{
				Count += Source.IsStanding() && Source.TypeIndex == FieldType && (Slot < 0 || Source.OwnerSlot == Slot) ? 1 : 0;
			}
			return Count;
		};

		// Slot 1's farm through its whole construction, as the build chain sets its states.
		AHOLBuilding* FarmBuilding = World->SpawnActor<AHOLBuilding>(FVector(1200.0, 800.0, 0.0), FRotator::ZeroRotator);
		AHOLBuilding* MillBuilding = World->SpawnActor<AHOLBuilding>(FVector(5000.0, 0.0, 0.0), FRotator::ZeroRotator);
		if (TestNotNull(TEXT("farm spawned"), FarmBuilding) && TestNotNull(TEXT("mill spawned"), MillBuilding))
		{
			FarmBuilding->Setup(HOLBuildingTypeNames::Farm, 1, 1, EState::Foundation);
			TestEqual(TEXT("a farm foundation: no field"), CountFields(-1), 0);
			TestEqual(TEXT("a farm foundation: no linked source"), FarmBuilding->GetLinkedSource(), int32(INDEX_NONE));
			FarmBuilding->SetConstructionState(EState::UnderConstruction);
			FarmBuilding->SetConstructionWork(FarmBuilding->GetTotalWork() / 2);
			TestEqual(TEXT("a farm site half built: no field"), CountFields(-1), 0);
			TestEqual(TEXT("a farm site: no linked source"), FarmBuilding->GetLinkedSource(), int32(INDEX_NONE));

			// Finished as HOLBuildProcessor ends a site: all its work, then the state.
			FarmBuilding->SetConstructionWork(FarmBuilding->GetTotalWork());
			FarmBuilding->SetConstructionState(EState::Finished);
			TestTrue(TEXT("the farm finished"), FarmBuilding->IsFinished());
			const int32 Field = FarmBuilding->GetLinkedSource();
			TestEqual(TEXT("the finished farm: one field standing"), CountFields(-1), 1);
			TestEqual(TEXT("the field is slot 1's"), CountFields(1), 1);
			if (TestTrue(TEXT("the finished farm holds its field's index"), Sources->GetSources().IsValidIndex(Field)))
			{
				const FHOLSource& Source = Sources->GetSources()[Field];
				TestTrue(TEXT("its field stands"), Source.IsStanding());
				TestEqual(TEXT("its field is a FarmField"), static_cast<int32>(Source.TypeIndex), FieldType);
				TestEqual(TEXT("its field at its centre"), Source.Location, FarmBuilding->GetActorLocation());
				TestEqual(TEXT("its field's owner: the farm's"), static_cast<int32>(Source.OwnerSlot), 1);
				TestTrue(TEXT("its field gives food"), Source.Resource == EHOLResource::Food);
				TestTrue(TEXT("its field is linked (no shape, no hole)"), Sources->IsLinked(Field));
			}
			// Told again (the state set again, set up again finished): still the one field, the same index.
			FarmBuilding->SetConstructionState(EState::Finished);
			FarmBuilding->Setup(HOLBuildingTypeNames::Farm, 1, 1);
			TestEqual(TEXT("told again: still one field"), CountFields(-1), 1);
			TestEqual(TEXT("told again: the same index"), FarmBuilding->GetLinkedSource(), Field);

			// A mill finished the same way: no source of its own.
			const int32 SourcesBeforeMill = Sources->GetSources().Num();
			MillBuilding->Setup(HOLBuildingTypeNames::Mill, 1, 1, EState::Foundation);
			MillBuilding->SetConstructionState(EState::UnderConstruction);
			MillBuilding->SetConstructionWork(MillBuilding->GetTotalWork());
			MillBuilding->SetConstructionState(EState::Finished);
			TestTrue(TEXT("the mill finished"), MillBuilding->IsFinished());
			TestEqual(TEXT("the finished mill: no source added"), Sources->GetSources().Num(), SourcesBeforeMill);
			TestEqual(TEXT("the mill: no linked source"), MillBuilding->GetLinkedSource(), int32(INDEX_NONE));

			// Born finished as hol.Cheat.SpawnBuilding (the scenarios), the main centres and the stress test do it: a deferred
			// spawn set up finished, then finished spawning.
			const FTransform BornTransform(FRotator::ZeroRotator, FVector(-3000.0, 0.0, 0.0));
			AHOLBuilding* BornFarm = World->SpawnActorDeferred<AHOLBuilding>(AHOLBuilding::StaticClass(), BornTransform, nullptr, nullptr,
				ESpawnActorCollisionHandlingMethod::AlwaysSpawn);
			if (TestNotNull(TEXT("farm born finished spawned"), BornFarm))
			{
				BornFarm->Setup(HOLBuildingTypeNames::Farm, 2, 2);
				BornFarm->FinishSpawning(BornTransform);
				const int32 BornField = BornFarm->GetLinkedSource();
				if (TestTrue(TEXT("born finished: its field's index"), Sources->GetSources().IsValidIndex(BornField)))
				{
					const FHOLSource& Source = Sources->GetSources()[BornField];
					TestTrue(TEXT("born finished: its field stands"), Source.IsStanding());
					TestEqual(TEXT("born finished: its field at its centre"), Source.Location, BornFarm->GetActorLocation());
					TestEqual(TEXT("born finished: its field slot 2's"), static_cast<int32>(Source.OwnerSlot), 2);
				}
			}
			// Set up finished after a plain spawn (as the tests do).
			AHOLBuilding* SetUpFarm = World->SpawnActor<AHOLBuilding>(FVector(-3000.0, 3000.0, 0.0), FRotator::ZeroRotator);
			if (TestNotNull(TEXT("farm set up finished spawned"), SetUpFarm))
			{
				SetUpFarm->Setup(HOLBuildingTypeNames::Farm, 0, 0);
				TestTrue(TEXT("set up finished: its field"), Sources->GetSources().IsValidIndex(SetUpFarm->GetLinkedSource()));
			}
			TestEqual(TEXT("three fields standing"), CountFields(-1), 3);

			// Slot 1's farm destroyed the combat's way (D345.2a): all its health in one blow.
			const int32 StandingBefore = Sources->GetNumStanding();
			TestTrue(TEXT("the blow dealt the farm's health"), UHOLConstructionSubsystem::DamageBuilding(*FarmBuilding, 100000, EHOLAttackType::Melee) > 0);
			TestFalse(TEXT("the farm destroyed"), IsValid(FarmBuilding));
			TestTrue(TEXT("its field no longer stands"), Sources->GetSources().IsValidIndex(Field) && !Sources->GetSources()[Field].IsStanding());
			TestEqual(TEXT("its linked source forgotten"), FarmBuilding->GetLinkedSource(), int32(INDEX_NONE));
			TestEqual(TEXT("one source standing less"), Sources->GetNumStanding(), StandingBefore - 1);
			TestEqual(TEXT("no field of slot 1 left"), CountFields(1), 0);
			TestEqual(TEXT("the two other fields still stand"), CountFields(-1), 2);
			int32 Rubbles = 0;
			for (TActorIterator<AHOLRubble> It(World); It; ++It)
			{
				++Rubbles;
			}
			TestEqual(TEXT("the farm's rubble left (D345.2a)"), Rubbles, 1);

			// Destroyed again (a second blow, a second destruction, a second release): nothing more taken off the map.
			TestEqual(TEXT("a second blow: nothing dealt"), UHOLConstructionSubsystem::DamageBuilding(*FarmBuilding, 100000, EHOLAttackType::Melee), 0);
			UHOLConstructionSubsystem::DestroyBuilding(*FarmBuilding);
			FarmBuilding->ReleaseLinkedSource();
			TestEqual(TEXT("destroyed twice: still two fields"), CountFields(-1), 2);
			TestEqual(TEXT("destroyed twice: nothing more removed"), Sources->GetNumStanding(), StandingBefore - 1);

			// The mill destroyed: no field taken with it.
			UHOLConstructionSubsystem::DamageBuilding(*MillBuilding, 100000, EHOLAttackType::Melee);
			TestFalse(TEXT("the mill destroyed"), IsValid(MillBuilding));
			TestEqual(TEXT("the mill destroyed: the two fields still stand"), CountFields(-1), 2);
		}
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

// IA1.2 F7: a right click on one of the player's farms finished gathers its field (the rally point too), on every machine:
// a client has no LinkedSource (server only), so the controller finds the field by AHOLBuilding::FindLinkedSourceHere (the
// standing linked source at the farm's centre, UHOLSourceSubsystem::FindLinkedSourceAt), the same index as the server's
// GetLinkedSource. Real building and source tables, the real registry in a test world. A farm under construction or
// destroyed has none; a berry bush at a mill's centre is not taken for a field; a field is never picked by a click
// (AHOLPlayerController::IsPickableSource, read by FindSourceAt: the click falls on the farm), a bush and a tree are.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBuildingFarmClickTest, "HeroesOfLiberty.Buildings.FarmClick", UE::HeroesOfLiberty::Tests::Buildings::Flags)
bool FHOLBuildingFarmClickTest::RunTest(const FString& Parameters)
{
	using EState = EHOLConstructionState;

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	UHOLSourceSubsystem* Sources = World->GetSubsystem<UHOLSourceSubsystem>();
	if (TestNotNull(TEXT("source registry"), Sources))
	{
		// As the match starts: the registry takes sources from now on.
		Sources->OnWorldBeginPlay(*World);
		const auto FindType = [Sources](const FName Name) -> const FHOLSourceTypeRow*
		{
			const int32 Index = Sources->GetTypeNames().IndexOfByKey(Name);
			return Index == INDEX_NONE ? nullptr : Sources->GetType(static_cast<uint8>(Index));
		};

		// The picking rule, from the real source type table.
		const FHOLSourceTypeRow* FieldType = FindType(HOLSourceTypeNames::FarmField);
		const FHOLSourceTypeRow* BushType = FindType(HOLSourceTypeNames::BerryBush);
		const FHOLSourceTypeRow* TreeType = FindType(HOLSourceTypeNames::Tree);
		if (TestNotNull(TEXT("FarmField in the source type table"), FieldType))
		{
			TestFalse(TEXT("a farm field is not picked by a click"), AHOLPlayerController::IsPickableSource(*FieldType));
		}
		if (TestNotNull(TEXT("BerryBush in the source type table"), BushType))
		{
			TestTrue(TEXT("a berry bush is picked by a click"), AHOLPlayerController::IsPickableSource(*BushType));
		}
		if (TestNotNull(TEXT("Tree in the source type table"), TreeType))
		{
			TestTrue(TEXT("a tree is picked by a click"), AHOLPlayerController::IsPickableSource(*TreeType));
		}

		// Slot 1's farm through its construction, as the build chain sets its states.
		AHOLBuilding* FarmBuilding = World->SpawnActor<AHOLBuilding>(FVector(1200.0, 800.0, 0.0), FRotator::ZeroRotator);
		AHOLBuilding* MillBuilding = World->SpawnActor<AHOLBuilding>(FVector(5000.0, 0.0, 0.0), FRotator::ZeroRotator);
		if (TestNotNull(TEXT("farm spawned"), FarmBuilding) && TestNotNull(TEXT("mill spawned"), MillBuilding))
		{
			const FVector Centre = FarmBuilding->GetActorLocation();
			FarmBuilding->Setup(HOLBuildingTypeNames::Farm, 1, 1, EState::Foundation);
			TestEqual(TEXT("a farm foundation: no field found"), FarmBuilding->FindLinkedSourceHere(), int32(INDEX_NONE));
			FarmBuilding->SetConstructionState(EState::UnderConstruction);
			FarmBuilding->SetConstructionWork(FarmBuilding->GetTotalWork() / 2);
			TestEqual(TEXT("a farm site: no field found"), FarmBuilding->FindLinkedSourceHere(), int32(INDEX_NONE));
			TestEqual(TEXT("a farm site: no linked source at its centre"), Sources->FindLinkedSourceAt(Centre), int32(INDEX_NONE));

			// Finished as HOLBuildProcessor ends a site.
			FarmBuilding->SetConstructionWork(FarmBuilding->GetTotalWork());
			FarmBuilding->SetConstructionState(EState::Finished);
			const int32 Field = FarmBuilding->GetLinkedSource();
			if (TestTrue(TEXT("the finished farm has its field (F6a)"), Sources->GetSources().IsValidIndex(Field)))
			{
				TestEqual(TEXT("the finished farm: its field found, the server's index"), FarmBuilding->FindLinkedSourceHere(), Field);
				TestEqual(TEXT("its field found at its centre"), Sources->FindLinkedSourceAt(Centre), Field);
				// A client's place travels as floats (FHOLNetSource): a few cm off is still the field.
				TestEqual(TEXT("its field found a few cm off"), Sources->FindLinkedSourceAt(Centre + FVector(3.0, -2.0, 0.0)), Field);
				TestEqual(TEXT("no field 5 m off"), Sources->FindLinkedSourceAt(Centre + FVector(500.0, 0.0, 0.0)), int32(INDEX_NONE));
			}

			// Slot 2's farm born finished elsewhere: its own field, not slot 1's.
			const FTransform BornTransform(FRotator::ZeroRotator, FVector(-3000.0, 0.0, 0.0));
			AHOLBuilding* BornFarm = World->SpawnActorDeferred<AHOLBuilding>(AHOLBuilding::StaticClass(), BornTransform, nullptr, nullptr,
				ESpawnActorCollisionHandlingMethod::AlwaysSpawn);
			if (TestNotNull(TEXT("farm born finished spawned"), BornFarm))
			{
				BornFarm->Setup(HOLBuildingTypeNames::Farm, 2, 2);
				BornFarm->FinishSpawning(BornTransform);
				const int32 BornField = BornFarm->GetLinkedSource();
				TestTrue(TEXT("born finished: its field (F6a)"), Sources->GetSources().IsValidIndex(BornField));
				TestEqual(TEXT("born finished: its field found, the server's index"), BornFarm->FindLinkedSourceHere(), BornField);
				TestNotEqual(TEXT("born finished: not slot 1's field"), BornFarm->FindLinkedSourceHere(), Field);
			}

			// A finished mill with a berry bush at its very centre: a bush is no field.
			MillBuilding->Setup(HOLBuildingTypeNames::Mill, 1, 1);
			const int32 Bush = Sources->AddSource(HOLSourceTypeNames::BerryBush, MillBuilding->GetActorLocation());
			TestTrue(TEXT("the bush added"), Sources->GetSources().IsValidIndex(Bush));
			TestEqual(TEXT("a mill: no field found"), MillBuilding->FindLinkedSourceHere(), int32(INDEX_NONE));
			TestEqual(TEXT("a bush at a building's centre is no linked source"), Sources->FindLinkedSourceAt(MillBuilding->GetActorLocation()),
				int32(INDEX_NONE));

			// Slot 1's farm destroyed the combat's way: its field gone, nothing found where it stood; slot 2's still found.
			UHOLConstructionSubsystem::DamageBuilding(*FarmBuilding, 100000, EHOLAttackType::Melee);
			TestFalse(TEXT("the farm destroyed"), IsValid(FarmBuilding));
			TestEqual(TEXT("the farm destroyed: no field at its centre"), Sources->FindLinkedSourceAt(Centre), int32(INDEX_NONE));
			if (BornFarm)
			{
				TestEqual(TEXT("the other farm's field still found"), BornFarm->FindLinkedSourceHere(), BornFarm->GetLinkedSource());
			}
		}
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

// IA1.2 F8: a farm is a flat field a unit walks over, on the real chain in a test world: the real building table, the looks
// built as at the frame (ApplyPendingAppearance) through the states the build chain sets. Its owner's bare foundation (the
// ghost), its site (at its first work, half built) and the finished farm: the visible pieces under FieldMaxHeight and over
// its 8 x 8 m (10 %); finished, its soil, a border at the owner's colour and FieldRowCount rows of crops; the selection ray
// over its centre finds it. A mill keeps its high shape.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBuildingFarmShapeTest, "HeroesOfLiberty.Buildings.FarmShape", UE::HeroesOfLiberty::Tests::Buildings::Flags)
bool FHOLBuildingFarmShapeTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Buildings;
	using EState = EHOLConstructionState;

	const FHOLBuildingTypeRow* Farm = UHOLBuildingSettings::FindType(HOLBuildingTypeNames::Farm);
	const FHOLBuildingTypeRow* Mill = UHOLBuildingSettings::FindType(HOLBuildingTypeNames::Mill);
	if (!TestNotNull(TEXT("farm in the building type table"), Farm) || !TestNotNull(TEXT("mill in the building type table"), Mill))
	{
		return false;
	}
	TestTrue(TEXT("the farm: walked over, no mesh (table)"), Farm->Walkable && HOLArtVisual::ResolveMesh(nullptr, HOLBuildingTypeNames::Farm, NAME_None, FSoftObjectPath()).IsNull());
	// What the health bar and the selection marker read (HOLSelectionMarkers): as low as the field.
	TestTrue(FString::Printf(TEXT("the farm's height in the table (%.0f cm) under %.0f cm"), Farm->Height, AHOLBuilding::FieldMaxHeight),
		Farm->Height > 0.f && Farm->Height < AHOLBuilding::FieldMaxHeight);

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	// The box of the visible pieces (the ghost's unseen click box left out).
	const auto VisibleBox = [](const AHOLBuilding& Building, int32* OutCount = nullptr)
	{
		TArray<UStaticMeshComponent*> Pieces;
		Building.GetComponents(Pieces);
		FBox Box(ForceInit);
		int32 Count = 0;
		for (const UStaticMeshComponent* Piece : Pieces)
		{
			if (Piece->IsVisible())
			{
				Box += Piece->Bounds.GetBox();
				++Count;
			}
		}
		if (OutCount)
		{
			*OutCount = Count;
		}
		return Box;
	};
	const auto CheckFlat = [this, Farm](const FBox& Box, const TCHAR* State)
	{
		TestTrue(FString::Printf(TEXT("%s: pieces seen"), State), Box.IsValid != 0);
		TestTrue(FString::Printf(TEXT("%s: under %.0f cm (%.1f cm)"), State, AHOLBuilding::FieldMaxHeight, Box.Max.Z),
			Box.IsValid && Box.Max.Z < AHOLBuilding::FieldMaxHeight);
		TestTrue(FString::Printf(TEXT("%s: on the ground (%.1f cm)"), State, Box.Min.Z), Box.IsValid && FMath::IsNearlyZero(Box.Min.Z, 1.0));
		const FVector2D Size(Box.GetSize());
		TestTrue(FString::Printf(TEXT("%s: over its 8 x 8 m at 10 %% (%.0f x %.0f cm)"), State, Size.X, Size.Y),
			Box.IsValid && FMath::Abs(Size.X - Farm->Footprint.X) <= 0.1 * Farm->Footprint.X
			&& FMath::Abs(Size.Y - Farm->Footprint.Y) <= 0.1 * Farm->Footprint.Y);
	};
	const auto HitsCentre = [World](const AHOLBuilding& Building)
	{
		FHitResult Hit;
		const FVector Above = Building.GetActorLocation() + FVector(0.0, 0.0, 5000.0);
		World->LineTraceSingleByChannel(Hit, Above, Above - FVector(0.0, 0.0, 10000.0), HOLCollision::Selection);
		return Hit.GetActor() == &Building;
	};

	// The player's own farm (its local controller owns it, as in Buildings.Foundation), at the origin.
	APlayerController* Owner = World->SpawnActor<APlayerController>();
	if (Owner)
	{
		Owner->SetAsLocalPlayerController();
	}
	AHOLBuilding* FarmBuilding = World->SpawnActor<AHOLBuilding>(FVector::ZeroVector, FRotator::ZeroRotator);
	AHOLBuilding* MillBuilding = World->SpawnActor<AHOLBuilding>(FVector(3000.0, 0.0, 0.0), FRotator::ZeroRotator);
	if (TestNotNull(TEXT("controller spawned"), Owner) && TestNotNull(TEXT("farm spawned"), FarmBuilding)
		&& TestNotNull(TEXT("mill spawned"), MillBuilding))
	{
		FarmBuilding->SetOwner(Owner);
		FarmBuilding->Setup(HOLBuildingTypeNames::Farm, 0, 2, EState::Foundation);
		// The look is applied at the frame (D325): at once here.
		FarmBuilding->ApplyPendingAppearance();
		TestTrue(TEXT("foundation: its owner's, seen here"), FarmBuilding->IsSeenHere());
		CheckFlat(VisibleBox(*FarmBuilding), TEXT("foundation (ghost)"));
		TestTrue(TEXT("foundation: the selection ray over its centre finds it"), HitsCentre(*FarmBuilding));

		FarmBuilding->SetConstructionState(EState::UnderConstruction);
		FarmBuilding->ApplyPendingAppearance();
		CheckFlat(VisibleBox(*FarmBuilding), TEXT("site, first work"));
		TestTrue(TEXT("site: the selection ray over its centre finds it"), HitsCentre(*FarmBuilding));
		FarmBuilding->SetConstructionWork(FarmBuilding->GetTotalWork() / 2);
		FarmBuilding->ApplyPendingAppearance();
		int32 SitePieces = 0;
		CheckFlat(VisibleBox(*FarmBuilding, &SitePieces), TEXT("site, half built"));

		FarmBuilding->SetConstructionWork(FarmBuilding->GetTotalWork());
		FarmBuilding->SetConstructionState(EState::Finished);
		FarmBuilding->ApplyPendingAppearance();
		int32 FieldPieces = 0;
		CheckFlat(VisibleBox(*FarmBuilding, &FieldPieces), TEXT("finished"));
		TestEqual(TEXT("finished: its soil, 4 border pieces and its rows of crops"), FieldPieces, 1 + 4 + AHOLBuilding::FieldRowCount);
		TestEqual(TEXT("finished: the border at the owner's colour"), CountPiecesOfColor(*FarmBuilding, 2), 4);
		TestTrue(TEXT("site: the foundation under the rising field"), SitePieces > FieldPieces);
		TestTrue(TEXT("finished: the selection ray over its centre finds it"), HitsCentre(*FarmBuilding));

		// A mill, finished: its block and tower, as high as before.
		MillBuilding->Setup(HOLBuildingTypeNames::Mill, 1, 3);
		MillBuilding->ApplyPendingAppearance();
		const FBox MillBox = VisibleBox(*MillBuilding);
		TestTrue(FString::Printf(TEXT("the mill keeps its high shape (%.0f cm)"), MillBox.Max.Z), MillBox.IsValid && MillBox.Max.Z > 100.0);
		TestTrue(TEXT("the mill still found by the selection ray"), HitsCentre(*MillBuilding));
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

// D879 (SecondaryCentersInProgress.md, SC3): the C++ uses of MainCentre that mean "any centre" take the secondary centre too. A centre
// (main or secondary) accepts the four resources but sends no builders to gather (they would walk off a forum); a camp does.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBuildingAnyCentreTest, "HeroesOfLiberty.Buildings.AnyCentre", UE::HeroesOfLiberty::Tests::Buildings::Flags)
bool FHOLBuildingAnyCentreTest::RunTest(const FString& Parameters)
{
	const TArray<EHOLResource> AllFour = { EHOLResource::Food, EHOLResource::Wood, EHOLResource::Stone, EHOLResource::Gold };
	const TArray<EHOLResource> WoodOnly = { EHOLResource::Wood };
	TestTrue(TEXT("the main centre is a centre"), HOLBuildingTypeNames::IsCentre(HOLBuildingTypeNames::MainCentre));
	TestTrue(TEXT("the secondary centre is a centre"), HOLBuildingTypeNames::IsCentre(HOLBuildingTypeNames::SecondaryCentre));
	TestFalse(TEXT("a house is not a centre"), HOLBuildingTypeNames::IsCentre(HOLBuildingTypeNames::House));
	TestFalse(TEXT("no name is not a centre"), HOLBuildingTypeNames::IsCentre(NAME_None));
	TestFalse(TEXT("the main centre sends no builders to gather"), HOLConstruction::SendsBuildersToGather(HOLBuildingTypeNames::MainCentre, AllFour));
	TestFalse(TEXT("the secondary centre sends no builders to gather"), HOLConstruction::SendsBuildersToGather(HOLBuildingTypeNames::SecondaryCentre, AllFour));
	TestTrue(TEXT("a lumber camp sends its builders to gather"), HOLConstruction::SendsBuildersToGather(HOLBuildingTypeNames::LumberCamp, WoodOnly));
	return true;
}

// D879 (SC3): the player's centre read (FindMainCentre, console Rally / Queue / RallySite / DropOff / PointNear) falls back to the secondary
// centre when no main centre is owned; the main centre still wins when both are owned.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBuildingCentrePickTest, "HeroesOfLiberty.Buildings.CentrePick", UE::HeroesOfLiberty::Tests::Buildings::Flags)
bool FHOLBuildingCentrePickTest::RunTest(const FString& Parameters)
{
	const FName Main = HOLBuildingTypeNames::MainCentre;
	const FName Second = HOLBuildingTypeNames::SecondaryCentre;
	const FName House = HOLBuildingTypeNames::House;
	TestEqual(TEXT("a secondary centre alone is picked"), HOLBuildingTypeNames::FindCentreIndex({ House, Second }), 1);
	TestEqual(TEXT("the main centre wins over a secondary one listed first"), HOLBuildingTypeNames::FindCentreIndex({ Second, House, Main }), 2);
	TestEqual(TEXT("the main centre alone is picked"), HOLBuildingTypeNames::FindCentreIndex({ Main }), 0);
	TestEqual(TEXT("no centre gives INDEX_NONE"), HOLBuildingTypeNames::FindCentreIndex({ House }), static_cast<int32>(INDEX_NONE));
	TestEqual(TEXT("nothing gives INDEX_NONE"), HOLBuildingTypeNames::FindCentreIndex({}), static_cast<int32>(INDEX_NONE));
	return true;
}

// D938 (CELEBORN-0932a): the footprint of a piece turned 45 degrees is the oriented box, not the bounds of the turned box (whose empty
// corners would block the neighbour piece of a diagonal line and the Peasants that must walk beside it).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBuildingOrientedFootprintTest, "HeroesOfLiberty.Buildings.OrientedFootprint", UE::HeroesOfLiberty::Tests::Buildings::Flags)
bool FHOLBuildingOrientedFootprintTest::RunTest(const FString& Parameters)
{
	using namespace HOLConstruction;
	// A 400 x 100 piece turned 45 degrees: long axis along (1, 1).
	const FOrientedFootprint Long = GetOrientedFootprint(FVector2D::ZeroVector, FVector2D(400., 100.), 45.f);
	TestTrue(TEXT("a point on the long axis, 141 cm out, is inside"), OrientedFootprintContains(Long, FVector2D(100., 100.)));
	TestFalse(TEXT("a point on the long axis 212 cm out is outside (inside the bounds of the turned box)"), OrientedFootprintContains(Long, FVector2D(150., 150.)));
	TestFalse(TEXT("a point 141 cm off the long axis is outside (inside the bounds of the turned box)"), OrientedFootprintContains(Long, FVector2D(100., -100.)));
	// Two 1 m diagonal pieces (141.42 x 100, the sub-cell pitch of HOLWallDiagonal), end to end along the diagonal: they touch, they do not overlap.
	const double Piece = 100. * UE_DOUBLE_SQRT_2;
	const FOrientedFootprint First = GetOrientedFootprint(FVector2D(0., 0.), FVector2D(Piece, 100.), 45.f);
	const FOrientedFootprint Next = GetOrientedFootprint(FVector2D(100., 100.), FVector2D(Piece, 100.), 45.f);
	const FOrientedFootprint Beside = GetOrientedFootprint(FVector2D(100., -100.), FVector2D(Piece, 100.), 45.f);
	const FOrientedFootprint Same = GetOrientedFootprint(FVector2D(50., 50.), FVector2D(Piece, 100.), 45.f);
	TestFalse(TEXT("the next piece of the diagonal line does not overlap this one"), OrientedFootprintsOverlap(First, Next));
	TestFalse(TEXT("the piece of the parallel line beside it does not overlap"), OrientedFootprintsOverlap(First, Beside));
	TestTrue(TEXT("a piece half a step along it does overlap"), OrientedFootprintsOverlap(First, Same));
	// A piece on the grid's quarter turn keeps its box: 400 x 100 along X.
	const FOrientedFootprint Straight = GetOrientedFootprint(FVector2D(10., 20.), FVector2D(400., 100.), 0.f);
	TestTrue(TEXT("a straight piece: the corner is inside"), OrientedFootprintContains(Straight, FVector2D(10. + 199., 20. + 49.)));
	TestFalse(TEXT("a straight piece: beyond its width is outside"), OrientedFootprintContains(Straight, FVector2D(10., 20. + 51.)));
	return true;
}
// D938 (CELEBORN-0932b): CheckPlacement reads the oriented boxes of the pieces turned off the grid; the bounds of a 45-degree piece over-cover it (its empty corners
// refuse the neighbour piece of the diagonal and the building standing in the corner).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBuildingOrientedPlacementTest, "HeroesOfLiberty.Buildings.OrientedPlacement", UE::HeroesOfLiberty::Tests::Buildings::Flags)
bool FHOLBuildingOrientedPlacementTest::RunTest(const FString& Parameters)
{
	using namespace HOLConstruction;
	const double Piece = 100. * UE_DOUBLE_SQRT_2;
	const FVector2D Size(Piece, 100.);
	const TArray<FOrientedFootprint> Turned = { GetOrientedFootprint(FVector2D::ZeroVector, Size, 45.f) };
	// A turned piece of the same size placed at Centre, with the (aligned) buildings already there.
	auto Check = [&Turned, &Size](const FVector2D& Centre, const TArray<FBox2D>& Aligned)
	{
		FHOLPlacementQuery Query;
		Query.Footprint = GetFootprintBounds(Centre, Size, 45.f);
		Query.Buildings = Aligned;
		Query.OrientedBuildings = Turned;
		Query.bOriented = true;
		Query.OrientedFootprint = GetOrientedFootprint(Centre, Size, 45.f);
		return CheckPlacement(Query);
	};
	TestTrue(TEXT("a quarter turn is on the grid, 45 degrees is off it"), !IsTurnedOffGrid(90.f) && !IsTurnedOffGrid(0.f) && IsTurnedOffGrid(45.f));
	TestEqual(TEXT("the next piece of the diagonal line is free"), int32(Check(FVector2D(100., 100.), {})), int32(EHOLPlacementRefusal::None));
	TestEqual(TEXT("the piece of the parallel line beside it is free"), int32(Check(FVector2D(100., -100.), {})), int32(EHOLPlacementRefusal::None));
	TestEqual(TEXT("a piece half a step along it is refused"), int32(Check(FVector2D(50., 50.), {})), int32(EHOLPlacementRefusal::Building));
	// An aligned 100 x 100 building whose corner (80, 80) sits in the empty corner of the bounds of the turned piece: it does not touch the piece.
	const TArray<FBox2D> Corner = { FBox2D(FVector2D(80., 80.), FVector2D(180., 180.)) };
	FHOLPlacementQuery CornerQuery;
	CornerQuery.Footprint = GetFootprintBounds(FVector2D::ZeroVector, Size, 45.f);
	CornerQuery.Buildings = Corner;
	CornerQuery.bOriented = true;
	CornerQuery.OrientedFootprint = GetOrientedFootprint(FVector2D::ZeroVector, Size, 45.f);
	TestEqual(TEXT("a turned piece next to a building in its empty corner is free"), int32(CheckPlacement(CornerQuery)), int32(EHOLPlacementRefusal::None));
	return true;
}
// D938 (CELEBORN-0932c): the client's ghost asks CheckPlacementHere with the yaw the server will place with; a house turned 45 degrees at the origin and a
// turned candidate edge to edge along the diagonal: it does not overlap the house, so the ghost must not be refused for a building.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBuildingGhostYawTest, "HeroesOfLiberty.Buildings.GhostYaw", UE::HeroesOfLiberty::Tests::Buildings::Flags)
bool FHOLBuildingGhostYawTest::RunTest(const FString& Parameters)
{
	const FHOLBuildingTypeRow* House = UHOLBuildingSettings::FindType(HOLBuildingTypeNames::House);
	if (!TestNotNull(TEXT("house in the building type table"), House))
	{
		return false;
	}
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	AHOLBuilding* Turned = World->SpawnActor<AHOLBuilding>(FVector::ZeroVector, FRotator(0.0, 45.0, 0.0));
	AHOLPlayerState* PlayerState = World->SpawnActor<AHOLPlayerState>();
	AHOLPlayerController* Controller = World->SpawnActor<AHOLPlayerController>();
	if (TestNotNull(TEXT("house spawned"), Turned) && TestNotNull(TEXT("player state spawned"), PlayerState) && TestNotNull(TEXT("controller spawned"), Controller))
	{
		Turned->Setup(HOLBuildingTypeNames::House, 1, 1);
		PlayerState->SetMatchSlot(0, 0);
		Controller->PlayerState = PlayerState;
		const FVector2D Size = UHOLConstructionSubsystem::SnapFootprint(*House, FVector::ZeroVector, 45.f).GetSize();
		const double Along = Size.X + 1.0; /* same type both sides: the world gathers the house by its footprint */ // edge to edge along (1, 1), plus a centimetre
		const FVector2D Centre = FVector2D(Along, Along) / UE_DOUBLE_SQRT_2;
		const FBox2D Footprint(Centre - Size * 0.5, Centre + Size * 0.5);
		TestFalse(TEXT("the turned candidate does not overlap the turned house"),
			HOLConstruction::OrientedFootprintsOverlap(HOLConstruction::GetOrientedFootprint(Centre, Size, 45.f), Turned->GetOrientedFootprint()));
		FString Reason;
		FHOLCommandFeedback Feedback;
		Controller->CheckPlacementHere(HOLBuildingTypeNames::House, Footprint, Reason, &Feedback, 45.f);
		TestFalse(TEXT("the ghost turned 45 degrees beside the turned house is not refused for a building"),
			Feedback.Kind == EHOLCommandFeedback::PlacementRefused && Feedback.Refusal == EHOLPlacementRefusal::Building);
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLBuildingFinePieceBodyTest, "HeroesOfLiberty.Buildings.FinePieceBody", UE::HeroesOfLiberty::Tests::Buildings::Flags)
bool FHOLBuildingFinePieceBodyTest::RunTest(const FString& Parameters)
{
	// D938 lot C++ (CELEBORN-1435b): the body (collision, navmesh) of a FINISHED fine wall piece is its 1 m piece, and a piece turned 45 degrees is 1.41 m long, so a diagonal line has no slot.
	const FName Palisade(TEXT("Palisade"));
	const FHOLBuildingTypeRow* Type = UHOLBuildingSettings::FindType(Palisade);
	if (!TestNotNull(TEXT("palisade in the building type table"), Type))
	{
		return false;
	}
	const int32 SubDivision = HOLConstruction::GetWallSubDivision();
	TestTrue(TEXT("the fine grid is on"), SubDivision > 1);
	const FVector2D Piece = HOLConstruction::GetPieceFootprint(Palisade, Type->Footprint, SubDivision);
	const FVector2D Turned = HOLConstruction::GetTurnedPieceFootprint(Palisade, Type->Footprint, SubDivision, 45.f);
	TestTrue(TEXT("a turned wall piece is sqrt(2) longer along its own X"), FMath::IsNearlyEqual(Turned.X, Piece.X * UE_DOUBLE_SQRT_2, 0.5) && FMath::IsNearlyEqual(Turned.Y, Piece.Y, 0.5));
	TestTrue(TEXT("a quarter turn keeps the piece"), HOLConstruction::GetTurnedPieceFootprint(Palisade, Type->Footprint, SubDivision, 90.f).Equals(Piece, 0.5));
	TestTrue(TEXT("the server snaps a piece turned 45 degrees to the turned length"),
		FMath::IsNearlyEqual(UHOLConstructionSubsystem::SnapFootprint(*Type, FVector(100., 100., 0.), 45.f).GetSize().X, Piece.X * UE_DOUBLE_SQRT_2, 0.5));

	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());

	AHOLBuilding* Straight = World->SpawnActor<AHOLBuilding>(FVector(1000., 0., 0.), FRotator::ZeroRotator);
	AHOLBuilding* First = World->SpawnActor<AHOLBuilding>(FVector::ZeroVector, FRotator(0.0, 45.0, 0.0));
	AHOLBuilding* Next = World->SpawnActor<AHOLBuilding>(FVector(100., 100., 0.), FRotator(0.0, 45.0, 0.0));
	if (TestNotNull(TEXT("straight piece spawned"), Straight) && TestNotNull(TEXT("first turned piece spawned"), First) && TestNotNull(TEXT("next turned piece spawned"), Next))
	{
		Straight->Setup(Palisade, 1, 1);
		First->Setup(Palisade, 1, 1);
		Next->Setup(Palisade, 1, 1);
		TestTrue(TEXT("the body of a finished 1 m palisade is its 1 m piece, not the 4 m row footprint"), Straight->GetBodySize().Equals(Piece, 0.5));
		TestTrue(TEXT("the turned piece footprint is 1.41 m long"), FMath::IsNearlyEqual(First->GetOrientedFootprint().HalfExtent.X * 2.0, Turned.X, 0.5));
		TestTrue(TEXT("the turned piece body is 1.41 m long"), FMath::IsNearlyEqual(First->GetOrientedBody().HalfExtent.X * 2.0, Turned.X, 0.5));
		// Pieces 1.41 m apart along (1, 1): the point just before the joint is the first piece's, the point just after is the next piece's, for the footprint and for the body.
		TestTrue(TEXT("no slot in the footprints at the joint (first piece)"), HOLConstruction::OrientedFootprintContains(First->GetOrientedFootprint(), FVector2D(49.6, 49.6)));
		TestTrue(TEXT("no slot in the footprints at the joint (next piece)"), HOLConstruction::OrientedFootprintContains(Next->GetOrientedFootprint(), FVector2D(50.4, 50.4)));
		TestTrue(TEXT("no slot in the bodies at the joint (first piece)"), HOLConstruction::OrientedFootprintContains(First->GetOrientedBody(), FVector2D(49.6, 49.6)));
		TestTrue(TEXT("no slot in the bodies at the joint (next piece)"), HOLConstruction::OrientedFootprintContains(Next->GetOrientedBody(), FVector2D(50.4, 50.4)));
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(/*bInformEngineOfWorld*/ false);
	return true;
}
#endif
