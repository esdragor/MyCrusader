#include "Blueprint/WidgetTree.h"
#include "Components/Image.h"
#include "Engine/Engine.h"
#include "Engine/LocalPlayer.h"
#include "Engine/Texture2D.h"
#include "Engine/World.h"
#include "GameFramework/PlayerController.h"
#include "HUD/HOLRelationIcons.h"
#include "HUD/HOLResourceIcons.h"
#include "Match/HOLResources.h"
#include "Misc/AutomationTest.h"
#include "Misc/OutputDevice.h"
#include "Misc/ScopeExit.h"
#include "Player/HOLCommandGrid.h"
#include "Style/HOLUIStyles.h"
#include "Widgets/HOLGridCell.h"
#include "Widgets/SWidget.h"

#if WITH_DEV_AUTOMATION_TESTS

// GLORFINDEL-1700r (Placeholders.txt « Icônes des ressources » ; the user's decision of 2026-12-23: 4 generated 2D icons, /Game/UI/Icons/Resources/T_Res_*, made on 2026-12-27):
// one source of the four paths (HOLResourceIcons), a quiet load while a texture is missing, and the Market's trade cell (D781) showing the icon in place of its coloured square
// when the texture exists, the square otherwise. C++ test, not Angelscript: SetGain, HasGainIcon and the cell's gain marker are not reachable from the script (no UFUNCTION), and the
// warning catcher needs GLog.
namespace
{
	/** Counts the warnings and errors logged while it is registered. */
	struct FHOLWarningCatcher : public FOutputDevice
	{
		int32 Count = 0;
		FString First;

		virtual void Serialize(const TCHAR* Text, ELogVerbosity::Type Verbosity, const FName& Category) override
		{
			if ((Verbosity & ELogVerbosity::VerbosityMask) <= ELogVerbosity::Warning)
			{
				if (Count++ == 0)
				{
					First = Text;
				}
			}
		}
	};

	const TCHAR* const MissingTexture = TEXT("/Game/UI/Icons/Resources/T_Res_NoSuchResource.T_Res_NoSuchResource");
}

// The four paths, one per resource, under /Game/UI/Icons/Resources (the convention of the user's decision); nothing for a value outside the four.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLResourceIconsPathTest, "HeroesOfLiberty.UI.ResourceIcons.Path",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLResourceIconsPathTest::RunTest(const FString& Parameters)
{
	TestEqual(TEXT("food"), HOLResourceIcons::GetIconPath(EHOLResource::Food), FString(TEXT("/Game/UI/Icons/Resources/T_Res_Food.T_Res_Food")));
	TestEqual(TEXT("wood"), HOLResourceIcons::GetIconPath(EHOLResource::Wood), FString(TEXT("/Game/UI/Icons/Resources/T_Res_Wood.T_Res_Wood")));
	TestEqual(TEXT("stone"), HOLResourceIcons::GetIconPath(EHOLResource::Stone), FString(TEXT("/Game/UI/Icons/Resources/T_Res_Stone.T_Res_Stone")));
	TestEqual(TEXT("gold"), HOLResourceIcons::GetIconPath(EHOLResource::Gold), FString(TEXT("/Game/UI/Icons/Resources/T_Res_Gold.T_Res_Gold")));
	TestEqual(TEXT("the script's wrapper gives the same path (1 = wood)"), UHOLResourceIconsLibrary::GetIconPath(1), FString(TEXT("/Game/UI/Icons/Resources/T_Res_Wood.T_Res_Wood")));
	TestTrue(TEXT("no path outside the four"), UHOLResourceIconsLibrary::GetIconPath(4).IsEmpty() && UHOLResourceIconsLibrary::GetIconPath(-1).IsEmpty());
	TestNull(TEXT("no icon outside the four"), UHOLResourceIconsLibrary::LoadIcon(7));
	return true;
}

// A texture that is not imported yet: nullptr, and NOT ONE warning in the log (LoadObject alone writes "Failed to find object"); an imported one loads.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLResourceIconsQuietMissTest, "HeroesOfLiberty.UI.ResourceIcons.QuietWhenMissing",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLResourceIconsQuietMissTest::RunTest(const FString& Parameters)
{
	FHOLWarningCatcher Catcher;
	GLog->AddOutputDevice(&Catcher);
	UTexture2D* Missing = HOLResourceIcons::LoadTextureIfExists(MissingTexture);
	UTexture2D* MissingIcon = nullptr;
	{
		const HOLResourceIcons::FScopedIconPathOverride Override(EHOLResource::Stone, MissingTexture);
		MissingIcon = HOLResourceIcons::LoadIcon(EHOLResource::Stone);
	}
	GLog->RemoveOutputDevice(&Catcher);
	TestNull(TEXT("a texture not imported gives nullptr"), Missing);
	TestNull(TEXT("a resource whose texture is not imported has no icon"), MissingIcon);
	TestEqual(*FString::Printf(TEXT("no warning for a missing icon (first: %s)"), *Catcher.First), Catcher.Count, 0);
	TestNotNull(TEXT("an imported texture loads (the Ally icon)"), HOLResourceIcons::LoadTextureIfExists(HOLRelationIcons::AllyPath));
	return true;
}

// The Market's trade cell (D781): "+X" then the logo of what is received. With the resource's texture, the logo is that texture (white, no tint); without it, the coloured square
// as before. The scenarios' reader still says "[Wood]". The cell reused for a resource without a texture goes back to the square.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLResourceIconsTradeCellTest, "HeroesOfLiberty.UI.ResourceIcons.TradeCell",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLResourceIconsTradeCellTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
	Context.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	ULocalPlayer* Player = NewObject<ULocalPlayer>(GEngine);
	APlayerController* Controller = World->SpawnActor<APlayerController>();
	Controller->Player = Player;
	Player->PlayerController = Controller;
	if (!World->GetPlayerControllerIterator())
	{
		World->AddController(Controller);
	}
	ON_SCOPE_EXIT
	{
		GEngine->DestroyWorldContext(World);
		World->DestroyWorld(false);
	};

	UHOLGridCell* Cell = CreateWidget<UHOLGridCell>(Controller);
	if (!TestNotNull(TEXT("the cell is built"), Cell) || !TestNotNull(TEXT("the cell has its widget tree"), Cell->WidgetTree.Get()))
	{
		return false;
	}
	const UImage* Marker = Cast<UImage>(Cell->WidgetTree->FindWidget(TEXT("GainMarker")));
	if (!TestNotNull(TEXT("the cell has its gain marker"), Marker))
	{
		return false;
	}
	UTexture2D* StandIn = LoadObject<UTexture2D>(nullptr, HOLRelationIcons::AllyPath);
	if (!TestNotNull(TEXT("the stand-in texture loads (the Ally icon)"), StandIn))
	{
		return false;
	}

	// Wood has a texture (the stand-in), food has none.
	const HOLResourceIcons::FScopedIconPathOverride WoodIcon(EHOLResource::Wood, HOLRelationIcons::AllyPath);
	const HOLResourceIcons::FScopedIconPathOverride FoodIcon(EHOLResource::Food, MissingTexture);

	// The size the marker is really drawn at (its Slate widget built, as on the screen: an override set before that is dropped by UImage). The square is drawn at the
	// default brush's 32 px on the screen today (market_1080 capture): it must not change while the icons are missing, and the icon takes the same room.
	const TSharedRef<SWidget> CellSlate = Cell->TakeWidget();
	auto DrawnSize = [Marker]()
	{
		const TSharedPtr<SWidget> Slate = Marker->GetCachedWidget();
		if (!Slate.IsValid())
		{
			return FVector2D::ZeroVector;
		}
		Slate->SlatePrepass(1.f);
		return FVector2D(Slate->GetDesiredSize());
	};
	const FVector2D SquareSize(FSlateBrush().GetImageSize());

	FHOLTradeGain Gain;
	Gain.Amount = 96;
	Gain.Logo = EHOLResource::Food;
	Cell->SetCommand(FText::FromString(TEXT("Nourriture")), EHOLGridCellState::Ready);
	Cell->SetGain(Gain);
	TestEqual(TEXT("no icon yet: the square is drawn at its size of before (the default brush)"), DrawnSize(), SquareSize);

	Gain.Logo = EHOLResource::Wood;
	Cell->SetCommand(FText::FromString(TEXT("Bois")), EHOLGridCellState::Ready);
	Cell->SetGain(Gain);
	TestTrue(TEXT("wood bought: the logo is the wood's icon"), Cell->HasGainIcon());
	TestTrue(TEXT("the marker draws the icon's texture"), Marker->GetBrush().GetResourceObject() == StandIn);
	TestTrue(TEXT("the icon is not tinted with the wood's colour"), Marker->GetColorAndOpacity().Equals(FLinearColor::White));
	TestEqual(TEXT("the icon is drawn in the square's room"), DrawnSize(), SquareSize);
	TestEqual(TEXT("the scenarios still read the logo by its word"), Cell->DescribeContent(), FString(TEXT("Bois +96 [Wood]")));

	Gain.Logo = EHOLResource::Food;
	Cell->SetCommand(FText::FromString(TEXT("Nourriture")), EHOLGridCellState::Ready);
	Cell->SetGain(Gain);
	TestFalse(TEXT("food has no texture: no icon"), Cell->HasGainIcon());
	TestNull(TEXT("the marker is the plain square again (no texture)"), Marker->GetBrush().GetResourceObject());
	TestTrue(TEXT("in the food's colour"), Marker->GetColorAndOpacity().Equals(HOLUIStyle::Food));
	TestEqual(TEXT("drawn at the square's size of before"), DrawnSize(), SquareSize);
	TestEqual(TEXT("and read as before"), Cell->DescribeContent(), FString(TEXT("Nourriture +96 [Food]")));
	return true;
}

#endif
