#include "Blueprint/UserWidget.h"
#include "Engine/Engine.h"
#include "Engine/LocalPlayer.h"
#include "Engine/World.h"
#include "GameFramework/PlayerController.h"
#include "HAL/IConsoleManager.h"
#include "Misc/AutomationTest.h"
#include "Misc/ScopeExit.h"
#include "HUD/HOLGameNames.h"
#include "HUD/HOLGameScreen.h"
#include "Internationalization/Culture.h"
#include "Internationalization/Internationalization.h"
#include "Kismet/KismetInternationalizationLibrary.h"
#include "Match/HOLForumMessagesReadLibrary.h"
#include "Match/HOLResources.h"
#include "Style/HOLUIStyles.h"
#include "Widgets/HOLGridCell.h"

#if WITH_DEV_AUTOMATION_TESTS

// HALDIR-2015d: sets hol.UI.GridCell.BoundNameWithoutStatus for the scope of a test (the tests of the status rules pin the previous behavior, 0: a cell without a status is not bounded;
// the new default, 1, is covered by GridCell.NameWithoutStatus).
namespace
{
	struct FScopedBareNameBound
	{
		IConsoleVariable* Variable = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.UI.GridCell.BoundNameWithoutStatus"));
		int32 Previous = 1;
		explicit FScopedBareNameBound(const int32 Value)
		{
			if (Variable)
			{
				Previous = Variable->GetInt();
				Variable->Set(Value, ECVF_SetByCode);
			}
		}
		~FScopedBareNameBound()
		{
			if (Variable)
			{
				Variable->Set(Previous, ECVF_SetByCode);
			}
		}
	};
}

// GALADRIEL-1122g (InterfaceInProgress.md, Auto_Journey_File.md): in a 76 px cell, "Bientot" glued under a name of 3 to 4 lines was cut by the
// cell. The status is now a line of its own at the bottom of the cell and the name keeps a zone bounded to whole lines above it. Layout
// rule: the zone of the name, its top band and the status line fit in the cell; a cell without status is not touched (no bound).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellNameZoneTest, "HeroesOfLiberty.UI.GridCell.NameZone",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellNameZoneTest::RunTest(const FString& Parameters)
{
	const float Cell = UHOLGridCell::DefaultCellSize;
	const float Top = UHOLGridCell::NameTopBand;
	const float Line = 15.f;

	// With a status: the name's zone, the top band and the status line fit in the cell, the zone is whole lines, and a name of 4 lines
	// (4 x 15 + 12 + the status line > 76) is cut to fewer.
	const FHOLGridCellNameZone Zone = UHOLGridCell::ComputeNameZone(Cell, Top, Line, /*bHasStatus*/ true);
	TestTrue(TEXT("the status line has a height (a line of its own)"), Zone.StatusHeight >= Line);
	TestTrue(TEXT("top band + name zone + status line fit in the cell"), Top + Zone.NameHeight + Zone.StatusHeight <= Cell);
	TestTrue(TEXT("the name keeps at least one line"), Zone.NameLines >= 1);
	TestTrue(TEXT("a name of 4 lines is bounded"), Zone.NameLines < 4);
	TestEqual(TEXT("the name's zone is a whole number of lines"), Zone.NameHeight, Zone.NameLines * Line);

	// A larger cell gives the name more lines (the zone is computed, not a constant).
	const FHOLGridCellNameZone Large = UHOLGridCell::ComputeNameZone(Cell + 30.f, Top, Line, true);
	TestTrue(TEXT("a larger cell keeps more name lines"), Large.NameLines > Zone.NameLines);

	// A line taller than the room left still keeps one line of the name.
	const FHOLGridCellNameZone Tall = UHOLGridCell::ComputeNameZone(Cell, Top, 60.f, true);
	TestEqual(TEXT("the name keeps one line when the lines are tall"), Tall.NameLines, 1);

	// A cell without a status is not modified: no bound, no line kept.
	const FHOLGridCellNameZone None = UHOLGridCell::ComputeNameZone(Cell, Top, Line, /*bHasStatus*/ false);
	TestEqual(TEXT("no status: the name is not bounded"), None.NameHeight, 0.f);
	TestEqual(TEXT("no status: no line kept"), None.StatusHeight, 0.f);
	return true;
}

// The real cell: its widgets built (the engine builds them only with a player, as the New game screen test), the name given by SetCommand
// and the status by SetStatus; the text the cell shows keeps them apart (DescribeContent: name, new line, status, as the former glued text,
// so the scripted checks read the same) and the name's zone is bounded only on the cell that has a status.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellStatusTest, "HeroesOfLiberty.UI.GridCell.StatusLine",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellStatusTest::RunTest(const FString& Parameters)
{
	const FScopedBareNameBound PreviousBehavior(0);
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

	const FText Name = FText::FromString(TEXT("Cloche d'alarme amelioree"));
	const FText Status = FText::FromString(TEXT("Bientot"));

	UHOLGridCell* Soon = CreateWidget<UHOLGridCell>(Controller);
	if (!TestNotNull(TEXT("the cell is built"), Soon))
	{
		return false;
	}
	Soon->SetCommand(Name, EHOLGridCellState::Greyed);
	TestEqual(TEXT("no status yet: the cell shows the name alone"), Soon->DescribeContent(), Name.ToString());
	TestEqual(TEXT("no status: the name is not bounded"), Soon->GetNameZoneHeight(), 0.f);

	Soon->SetStatus(Status);
	TestEqual(TEXT("the name and the status are two lines of the cell"), Soon->DescribeContent(), Name.ToString() + TEXT("\n") + Status.ToString());
	const float Zone = Soon->GetNameZoneHeight();
	TestTrue(TEXT("the name has a bounded zone"), Zone > 0.f);
	TestTrue(TEXT("the zone, its top band and a status line fit in the cell"),
		UHOLGridCell::NameTopBand + Zone < UHOLGridCell::DefaultCellSize);

	// A new command resets the status (the cell is reused by the grid for the next command).
	Soon->SetCommand(Name, EHOLGridCellState::Ready);
	TestEqual(TEXT("a new command clears the status"), Soon->DescribeContent(), Name.ToString());
	TestEqual(TEXT("a new command unbounds the name"), Soon->GetNameZoneHeight(), 0.f);
	return true;
}

// The cache the script's grid panel applies to the cell (HUD H-10, FHOLGridCellFill, ApplyGridCell): RefreshGrid writes the status there
// after the command, SetCommand of a new command drops it, ClearUnit drops it too (the cell is rebuilt each frame).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellFillStatusTest, "HeroesOfLiberty.UI.GridCell.FillStatus",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellFillStatusTest::RunTest(const FString& Parameters)
{
	const FText Status = FText::FromString(TEXT("Bientot"));
	FHOLGridCellFill Fill;
	Fill.SetCommand(FText::FromString(TEXT("Hallebardes trempees")), EHOLGridCellState::Greyed);
	TestTrue(TEXT("a command alone has no status"), Fill.Status.IsEmpty());
	Fill.SetStatus(Status);
	TestEqual(TEXT("the fill keeps the status for the cell"), Fill.Status.ToString(), Status.ToString());
	TestEqual(TEXT("the name stays the name alone"), Fill.Name.ToString(), FString(TEXT("Hallebardes trempees")));
	Fill.SetCommand(FText::FromString(TEXT("Maison")), EHOLGridCellState::Ready);
	TestTrue(TEXT("a new command drops the status"), Fill.Status.IsEmpty());
	Fill.SetStatus(Status);
	Fill.ClearUnit();
	TestTrue(TEXT("a cleared fill has no status"), Fill.Status.IsEmpty());
	return true;
}

// GALADRIEL-1122h (recette 1122d): at 1280x720 a cell is about 51 px wide and "Coming soon" (about 60 px) overflowed onto the next cell. The status
// line is reduced to the width of the cell (bounded below), in the 3 languages, and a cell without a status is not touched.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellStatusFitTest, "HeroesOfLiberty.UI.GridCell.StatusFit",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellStatusFitTest::RunTest(const FString& Parameters)
{
	const FScopedBareNameBound PreviousBehavior(0);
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
	if (!TestNotNull(TEXT("the cell is built"), Cell))
	{
		return false;
	}
	const FText Name = FText::FromString(TEXT("Hallebardes trempees"));
	const float CellWidth = 51.f;
	const float Available = CellWidth - 2.f * UHOLGridCell::StatusSidePad;

	// The 3 languages of the status (FR, EN, JA), measured by the cell on its own font; the line, once fitted, is not wider than the cell.
	const TCHAR* const Statuses[] = { TEXT("Bientot"), TEXT("Coming soon"), TEXT("近日公開") };
	bool bAnyReduced = false;
	for (const TCHAR* const Text : Statuses)
	{
		Cell->SetCommand(Name, EHOLGridCellState::Greyed);
		Cell->SetStatus(FText::FromString(Text));
		const float Width = Cell->MeasureStatusWidth();
		TestTrue(*FString::Printf(TEXT("'%s' has a measured width"), Text), Width > 0.f);
		const FHOLGridCellStatusFit Fit = UHOLGridCell::ComputeStatusFit(Width, Available);
		TestTrue(*FString::Printf(TEXT("'%s' fits in a 51 px cell (%.1f <= %.1f)"), Text, Fit.Width, Available), Fit.Width <= Available + KINDA_SMALL_NUMBER);
		TestTrue(*FString::Printf(TEXT("'%s': the scale stays in [min, 1]"), Text), Fit.Scale >= UHOLGridCell::MinStatusScale && Fit.Scale <= 1.f);
		if (Width <= Available)
		{
			TestEqual(*FString::Printf(TEXT("'%s' already fits: not reduced"), Text), Fit.Scale, 1.f);
		}
		else
		{
			bAnyReduced = true;
		}
	}
	TestTrue(TEXT("at least one language is wider than the cell (the reduction is exercised)"), bAnyReduced);

	// D889: "Coming soon" is too wide for one line at the readable bound (55.8 px for 47), so it takes TWO lines ("Coming" / "soon"), each of
	// them readable (scale above the bound, the fitted width inside the cell); the one-word statuses keep one line, and the name's zone makes room.
	Cell->SetCommand(Name, EHOLGridCellState::Greyed);
	Cell->SetStatus(FText::FromString(TEXT("Bientot")));
	TestEqual(TEXT("a one-word status takes one line"), Cell->GetStatusLineCount(), 1);
	const float OneLineZone = Cell->GetNameZoneHeight();
	Cell->SetCommand(Name, EHOLGridCellState::Greyed);
	Cell->SetStatus(FText::FromString(TEXT("Coming soon")));
	TestEqual(TEXT("'Coming soon' takes two lines"), Cell->GetStatusLineCount(), 2);
	TestEqual(TEXT("the content still reads the status as given"), Cell->DescribeContent(), Name.ToString() + TEXT("\nComing soon"));
	const float TwoLinesWidth = Cell->MeasureStatusWidth();
	const FHOLGridCellStatusFit TwoLinesFit = UHOLGridCell::ComputeStatusFit(TwoLinesWidth, Available);
	TestTrue(*FString::Printf(TEXT("two lines fit in the 51 px cell (%.1f <= %.1f)"), TwoLinesFit.Width, Available), TwoLinesFit.Width <= Available + KINDA_SMALL_NUMBER);
	TestTrue(TEXT("two lines are not reduced to the bound"), TwoLinesFit.Scale > UHOLGridCell::MinStatusScale);
	TestTrue(TEXT("the name's zone is not taller with two status lines"), Cell->GetNameZoneHeight() <= OneLineZone + KINDA_SMALL_NUMBER);
	TestEqual(TEXT("a status broken stays a single word when it has no space"), UHOLGridCell::BreakStatusLines(TEXT("Bientot")), FString(TEXT("Bientot")));
	TestEqual(TEXT("a status is broken at the space nearest its middle"), UHOLGridCell::BreakStatusLines(TEXT("Coming soon")), FString(TEXT("Coming\nsoon")));

	// GALADRIEL-1123j (D889, recette 1123i): the break follows the REAL width of the cell, not a constant. The cell is laid out at 51 px (1280x720) then
	// at 76 px (1920x1080): "Coming soon", measured by the cell on its own font, is wider than both and takes TWO lines each time; a one-word status
	// and a text without a space keep one line; a cell wide enough for the whole text keeps one line (the break is undone when the cell widens).
	const float NarrowWidths[] = { 51.f, 76.f };
	for (const float LaidOutWidth : NarrowWidths)
	{
		Cell->SetCommand(Name, EHOLGridCellState::Greyed);
		Cell->SetStatus(FText::FromString(TEXT("Coming soon")));
		Cell->FitStatusToWidth(LaidOutWidth);
		TestEqual(*FString::Printf(TEXT("'Coming soon' in a %.0f px cell takes two lines"), LaidOutWidth), Cell->GetStatusLineCount(), 2);
		Cell->FitStatusToWidth(1000.f);
		TestEqual(*FString::Printf(TEXT("'Coming soon' in a 1000 px cell takes one line (after %.0f px)"), LaidOutWidth), Cell->GetStatusLineCount(), 1);
		Cell->FitStatusToWidth(LaidOutWidth);
		TestEqual(*FString::Printf(TEXT("'Coming soon' back in a %.0f px cell takes two lines"), LaidOutWidth), Cell->GetStatusLineCount(), 2);
		Cell->SetStatus(FText::FromString(TEXT("近日公開")));
		Cell->FitStatusToWidth(LaidOutWidth);
		TestEqual(*FString::Printf(TEXT("a Japanese status without a space keeps one line in %.0f px"), LaidOutWidth), Cell->GetStatusLineCount(), 1);
		Cell->SetStatus(FText::FromString(TEXT("Bientot")));
		Cell->FitStatusToWidth(LaidOutWidth);
		TestEqual(*FString::Printf(TEXT("a one-word status keeps one line in %.0f px"), LaidOutWidth), Cell->GetStatusLineCount(), 1);
	}

	// A cell too narrow for the bound keeps the bound (the text is cut by the clip, never made unreadable).
	TestEqual(TEXT("the reduction is bounded"), UHOLGridCell::ComputeStatusFit(100.f, 5.f).Scale, UHOLGridCell::MinStatusScale);

	// A cell without a status is not touched: no width, the name alone, no bound.
	Cell->SetCommand(Name, EHOLGridCellState::Ready);
	TestEqual(TEXT("no status: no width"), Cell->MeasureStatusWidth(), 0.f);
	TestEqual(TEXT("no status: the name alone"), Cell->DescribeContent(), Name.ToString());
	TestEqual(TEXT("no status: the name is not bounded"), Cell->GetNameZoneHeight(), 0.f);
	return true;
}

// GALADRIEL-1110 (SUIVI-2323, ESSAIS-2305): the label "Malédiction" (a single word, 11 letters) of the Necromancer's curse cell was cut on both
// sides: a word wider than the cell cannot wrap, and the name box clips it. The name is now reduced to the cell's width like the status, by
// the width of its widest word, with the same readable bound; a name whose words fit is not touched.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellNameFitTest, "HeroesOfLiberty.UI.GridCell.NameFit",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellNameFitTest::RunTest(const FString& Parameters)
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
	if (!TestNotNull(TEXT("the cell is built"), Cell))
	{
		return false;
	}

	// A single long word in a narrow cell (40 px, 36 px of room): measured, reduced, inside the bound.
	const float NarrowWidth = 40.f;
	const float Available = NarrowWidth - 2.f * UHOLGridCell::StatusSidePad;
	Cell->SetCommand(FText::FromString(TEXT("Malédiction")), EHOLGridCellState::Ready);
	const float WordWidth = Cell->MeasureNameWordWidth();
	TestTrue(TEXT("the word has a measured width"), WordWidth > 0.f);
	TestTrue(*FString::Printf(TEXT("the word (%.1f) is wider than the narrow cell's room (%.1f)"), WordWidth, Available), WordWidth > Available);
	Cell->FitNameToWidth(NarrowWidth);
	const float Scale = Cell->GetNameScale();
	TestTrue(*FString::Printf(TEXT("'Malédiction' is reduced in a narrow cell (scale %.2f)"), Scale), Scale < 1.f);
	TestEqual(TEXT("the reduction is the status' (same rule, same bound)"), Scale, UHOLGridCell::ComputeStatusFit(WordWidth, Available).Scale);
	TestTrue(TEXT("the scale keeps the readable bound"), Scale >= UHOLGridCell::MinStatusScale);

	// The cell widens: the name is back to its natural size.
	Cell->FitNameToWidth(1000.f);
	TestEqual(TEXT("a wide cell keeps the name at scale 1"), Cell->GetNameScale(), 1.f);

	// A name of short words wraps and is not reduced; only the widest WORD counts, not the whole text.
	Cell->SetCommand(FText::FromString(TEXT("Camp de bûcherons")), EHOLGridCellState::Ready);
	const float LongWord = Cell->MeasureNameWordWidth();
	Cell->SetCommand(FText::FromString(TEXT("bûcherons")), EHOLGridCellState::Ready);
	TestEqual(TEXT("the widest word of a name decides, not its whole text"), LongWord, Cell->MeasureNameWordWidth());
	Cell->SetCommand(FText::FromString(TEXT("Lancier")), EHOLGridCellState::Ready);
	Cell->FitNameToWidth(1000.f);
	TestEqual(TEXT("a short name keeps scale 1"), Cell->GetNameScale(), 1.f);

	// A cell reused for another command re-fits its name on the last known width (no stale reduction from the previous name).
	Cell->SetCommand(FText::FromString(TEXT("Malédiction")), EHOLGridCellState::Ready);
	Cell->FitNameToWidth(NarrowWidth);
	Cell->SetCommand(FText::FromString(TEXT("Lancier")), EHOLGridCellState::Ready);
	TestEqual(TEXT("a new command's name is fitted on the last width, by its own word"), Cell->GetNameScale(),
		UHOLGridCell::ComputeStatusFit(Cell->MeasureNameWordWidth(), Available).Scale);
	Cell->SetCommand(FText::FromString(TEXT("Malédiction")), EHOLGridCellState::Ready);
	TestTrue(TEXT("a new long name is reduced at once on the last width, before any tick"), Cell->GetNameScale() < 1.f);
	return true;
}

// GALADRIEL-1122h (recette 1122d): the key badge (W) overlapped the first line of the name of a status cell (WCloche, Wallebarde): the top band
// was the 12 px constant, shorter than the badge's line. The band is now the badge's measured height (never under the constant), and the name's
// zone computed on it still fits in the cell.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellKeyBandTest, "HeroesOfLiberty.UI.GridCell.KeyBand",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellKeyBandTest::RunTest(const FString& Parameters)
{
	// The rule on values: a badge taller than the constant sets the band; a shorter one leaves the constant.
	TestEqual(TEXT("a badge of 20 px sets the band"), UHOLGridCell::ComputeTopBand(20.f), 20.f);
	TestEqual(TEXT("a badge shorter than the constant keeps the constant"), UHOLGridCell::ComputeTopBand(5.f), UHOLGridCell::NameTopBand);
	const float Cell = UHOLGridCell::DefaultCellSize;
	const float Line = 15.f;
	const FHOLGridCellNameZone Zone = UHOLGridCell::ComputeNameZone(Cell, UHOLGridCell::ComputeTopBand(20.f), Line, /*bHasStatus*/ true);
	TestTrue(TEXT("the larger band, the name's zone and the status line still fit in the cell"), 20.f + Zone.NameHeight + Zone.StatusHeight <= Cell);

	// The real cell (its widgets built, its key given by SetKey, a status): the band it applies covers the badge it measures.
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

	UHOLGridCell* Soon = CreateWidget<UHOLGridCell>(Controller);
	if (!TestNotNull(TEXT("the cell is built"), Soon))
	{
		return false;
	}
	Soon->SetKey(FText::FromString(TEXT("W")));
	Soon->SetCommand(FText::FromString(TEXT("Cloche d'alarme")), EHOLGridCellState::Greyed);
	Soon->SetStatus(FText::FromString(TEXT("Bientot")));
	const float KeyHeight = Soon->MeasureKeyHeight();
	const float Band = Soon->GetNameTopBand();
	TestTrue(TEXT("the badge has a measured height"), KeyHeight > 0.f);
	TestTrue(*FString::Printf(TEXT("the name's top band (%.1f) covers the key badge (%.1f)"), Band, KeyHeight), Band >= KeyHeight);
	TestTrue(*FString::Printf(TEXT("the band (%.1f) and the name's zone (%.1f) leave room for the status in the cell"), Band, Soon->GetNameZoneHeight()),
		Band + Soon->GetNameZoneHeight() < UHOLGridCell::DefaultCellSize);
	return true;
}

// GALADRIEL-1146 (WCloche, 76 px cell): the name's second line ("d'alarme") and the status ("Bientot") overlapped on screen. The cell's content
// is wrapped by the button style's padding (4 px on each side), so the room the name, its top band and the status share is the cell minus that
// padding, not the whole 76 px. The padding is read from the real style, the zone is computed by the real ComputeNameZone.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellContentInsetTest, "HeroesOfLiberty.UI.GridCell.ContentInset",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellContentInsetTest::RunTest(const FString& Parameters)
{
	const FMargin Padding = GetDefault<UHOLHUDButtonStyle>()->ButtonPadding;
	const float Inner = UHOLGridCell::DefaultCellSize - Padding.Top - Padding.Bottom;
	TestTrue(TEXT("the button style pads the cell's content"), Inner < UHOLGridCell::DefaultCellSize);
	const float Bands[] = { UHOLGridCell::NameTopBand, UHOLGridCell::ComputeTopBand(20.f) };
	const float Lines[] = { 15.f, 18.f, 20.f };
	for (const float Band : Bands)
	{
		for (const float Line : Lines)
		{
			for (int32 StatusLines = 1; StatusLines <= 2; ++StatusLines)
			{
				const FHOLGridCellNameZone Zone = UHOLGridCell::ComputeNameZone(UHOLGridCell::DefaultCellSize, Band, Line, /*bHasStatus*/ true, StatusLines);
				// A name never goes below one line; only the cases where one line fits are asserted.
				if (Band + Line + Zone.StatusHeight <= Inner)
				{
					TestTrue(*FString::Printf(TEXT("band %.0f + name %.0f + status %.0f stay inside the padded content (%.0f), line %.0f, %d status line(s)"),
						Band, Zone.NameHeight, Zone.StatusHeight, Inner, Line, StatusLines), Band + Zone.NameHeight + Zone.StatusHeight <= Inner);
				}
			}
		}
	}
	return true;
}

// HALDIR-1240 (prio:335, RECETTE-1155): the journal "HUD tooltips" of hol.HUD.Report (DescribeTooltip) stayed French after hol.UI.Language because the
// cell froze the joined string at SetTooltip. The text must be rebuilt at the read from the FText the cell was given (a LOCTEXT name follows the
// language). The expected English text is CALCULATED by the game's names (GetTechnologyName under "en"), not copied; the French one must differ from it.
// A widget test of the C++ cell (UHOLGridCell::DescribeTooltip is not a UFUNCTION and a cell needs a player controller), not a Mass simulation test.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellTooltipLanguageTest, "HeroesOfLiberty.UI.GridCell.TooltipFollowsLanguage",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellTooltipLanguageTest::RunTest(const FString& Parameters)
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
	const FString PreviousLanguage = FInternationalization::Get().GetCurrentLanguage()->GetName();
	ON_SCOPE_EXIT
	{
		UHOLForumMessagesReadLibrary::SetLanguageName(PreviousLanguage);
		GEngine->DestroyWorldContext(World);
		World->DestroyWorld(false);
	};

	UHOLGridCell* Cell = CreateWidget<UHOLGridCell>(Controller);
	if (!TestNotNull(TEXT("the cell is built"), Cell))
	{
		return false;
	}
	// SetLanguageName = the call of hol.UI.Language / Settings > Language that also loads the game .locres in the test editor (HALDIR-2015b: a bare SetCurrentLanguage left the language on the French source there, Localization.ForceLoadGameLocalizationInEditor; "en" is the process language, which SetLanguageName never force-loads, so the test switches to ja).
	UHOLForumMessagesReadLibrary::SetLanguageName(TEXT("fr"));
	const FName Technology(TEXT("MeleeAttackI"));
	Cell->SetTooltip(HOLGameNames::GetTechnologyName(Technology, nullptr), FHOLResources(0, 50, 0, 0), FHOLResources(), FText::GetEmpty());
	const FString French = Cell->DescribeTooltip();

	UHOLForumMessagesReadLibrary::SetLanguageName(TEXT("ja"));
	const FString Japanese = Cell->DescribeTooltip();
	const FString ExpectedJapanese = HOLGameNames::GetTechnologyName(Technology, nullptr).ToString() + TEXT(" | W 50");
	TestEqual(TEXT("after the switch to ja the tooltip read is the Japanese name, not the French frozen at SetTooltip"), Japanese, ExpectedJapanese);
	TestNotEqual(TEXT("the French and Japanese tooltips differ"), French, Japanese);
	return true;
}

// HALDIR-2015 (prio:335, RECETTE-1155 fieldchapel_cell fr): "Chapelle de campagne" took 3 lines in the greyed V cell whose zone keeps 2, and the third was
// cut by the bottom of the cell. A name that wraps in more lines than its zone keeps now gets a smaller font (never under MinStatusScale), which wraps again.
// The rule (CountNameLines, ComputeNameLineFit) is asserted on words of known widths; the effect on the real cell: the lines the name takes (measured on its
// font and the cell's width, GetNameLineCount) stay within the lines the real ComputeNameZone gave it, or the font is at its readable bound.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellNameLinesFitTest, "HeroesOfLiberty.UI.GridCell.NameLinesFit",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellNameLinesFitTest::RunTest(const FString& Parameters)
{
	// The rule on values: three words of 44, 11 and 44 px, a space of 5.5 px (the widths of "Chapelle", "de", "campagne" without a renderer).
	const TArray<float> Words = { 44.f, 11.f, 44.f };
	const float Space = 5.5f;
	TestEqual(TEXT("no word, no line"), UHOLGridCell::CountNameLines(TArray<float>(), Space, 68.f), 0);
	TestEqual(TEXT("everything fits on one line in a wide room"), UHOLGridCell::CountNameLines(Words, Space, 200.f), 1);
	TestEqual(TEXT("the third word does not fit after the first two (60.5 + 5.5 + 44 > 68)"), UHOLGridCell::CountNameLines(Words, Space, 68.f), 2);
	TestEqual(TEXT("each word wider than the room takes its own line"), UHOLGridCell::CountNameLines(Words, Space, 40.f), 3);
	TestEqual(TEXT("a name that already wraps in the lines kept is not reduced"), UHOLGridCell::ComputeNameLineFit(Words, Space, 68.f, 2), 1.f);
	TestEqual(TEXT("a zone that is not bounded does not reduce the name"), UHOLGridCell::ComputeNameLineFit(Words, Space, 68.f, 0), 1.f);
	const float Fit = UHOLGridCell::ComputeNameLineFit(Words, Space, 68.f, 1);
	TestTrue(*FString::Printf(TEXT("a name of 2 lines in a zone of 1 is reduced (%.2f)"), Fit), Fit < 1.f);
	TestTrue(TEXT("never below the readable bound"), Fit >= UHOLGridCell::MinStatusScale);
	TArray<float> Reduced;
	for (const float Word : Words)
	{
		Reduced.Add(Word * Fit);
	}
	TestEqual(TEXT("at the reduced scale the name wraps in the line kept"), UHOLGridCell::CountNameLines(Reduced, Space * Fit, 68.f), 1);

	// The effect on the real cell: the V cell of the field chapel, greyed, with its status.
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
	if (!TestNotNull(TEXT("the cell is built"), Cell))
	{
		return false;
	}
	Cell->SetKey(FText::FromString(TEXT("V")));
	Cell->SetCommand(FText::FromString(TEXT("Chapelle de campagne")), EHOLGridCellState::Greyed);
	Cell->SetStatus(FText::FromString(TEXT("Bientot")));
	const int32 ZoneLines = Cell->GetNameZoneLines();
	TestTrue(TEXT("a cell with a status keeps a bounded zone for the name"), ZoneLines >= 1);
	const bool bAtBound = Cell->GetNameFontScale() <= UHOLGridCell::MinStatusScale + KINDA_SMALL_NUMBER;
	TestTrue(*FString::Printf(TEXT("the name takes %d line(s) at font scale %.2f, its zone keeps %d (or the font is at its readable bound)"),
		Cell->GetNameLineCount(), Cell->GetNameFontScale(), ZoneLines), Cell->GetNameLineCount() <= ZoneLines || bAtBound);

	// A cell that loses its status keeps the whole name: the font returns to its natural size.
	const FScopedBareNameBound PreviousBehavior(0);
	Cell->SetStatus(FText::GetEmpty());
	TestEqual(TEXT("without a status the name is not reduced"), Cell->GetNameFontScale(), 1.f);

	// HALDIR-0805 (prio:334, forum_name ja): a Japanese name has no space, so it was ONE word: CountNameLines said 1 line, FitNameToWidth never reduced the font, and
	// the text block (which breaks between any two characters) ran a second line under the cell's "soon" line. The break units are now the characters.
	const FString JapaneseName = TEXT("\u5B88\u5099\u968A\u306E\u5FB4\u96C6");	// 6 characters
	TArray<FString> Units;
	TArray<bool> AfterSpace;
	UHOLGridCell::SplitNameBreakUnits(JapaneseName, Units, AfterSpace);
	TestEqual(TEXT("a Japanese name without space is split between its characters"), Units.Num(), 6);
	UHOLGridCell::SplitNameBreakUnits(TEXT("Garrison Levy"), Units, AfterSpace);
	TestEqual(TEXT("a Latin name stays split at its spaces only"), Units.Num(), 2);
	TestTrue(TEXT("the second Latin word follows a space, the first one does not"), AfterSpace.Num() == 2 && !AfterSpace[0] && AfterSpace[1]);
	UHOLGridCell::SplitNameBreakUnits(TEXT("X\u5B88\u5099 Lv2"), Units, AfterSpace);
	TestEqual(TEXT("a Latin run stays one unit next to Japanese characters (X, one, two, Lv2)"), Units.Num(), 4);
	TestTrue(TEXT("a character is joined to the unit before it, a word after a space is not"), AfterSpace.Num() == 4 && !AfterSpace[1] && !AfterSpace[2] && AfterSpace[3]);
	// Six characters of 11 px = 66 px: one line in 68 px, two in 40 px (3 per line: 33 px, a 4th would make 44 > 40).
	const TArray<float> CharWidths = { 11.f, 11.f, 11.f, 11.f, 11.f, 11.f };
	const TArray<float> NoGaps = { 0.f, 0.f, 0.f, 0.f, 0.f, 0.f };
	TestEqual(TEXT("six joined characters fit one line in 68 px"), UHOLGridCell::CountNameLines(CharWidths, NoGaps, 68.f), 1);
	TestEqual(TEXT("six joined characters wrap at the character in 40 px, 2 lines"), UHOLGridCell::CountNameLines(CharWidths, NoGaps, 40.f), 2);
	TestTrue(TEXT("a name wider than its lines is reduced at the character (6 joined characters, 1 line, 40 px)"), UHOLGridCell::ComputeNameLineFit(CharWidths, NoGaps, 40.f, 1) < 1.f);

	// The effect on the real cell: a long Japanese name (18 characters, 198 px unreduced against 68 px = 3 lines) in the greyed cell whose zone keeps 2.
	const FString LongJapaneseName = JapaneseName + JapaneseName + JapaneseName;
	Cell->SetCommand(FText::FromString(LongJapaneseName), EHOLGridCellState::Greyed);
	Cell->SetStatus(FText::FromString(TEXT("Bientot")));
	const int32 JapaneseZoneLines = Cell->GetNameZoneLines();
	TestTrue(TEXT("the Japanese cell with a status keeps a bounded zone for the name"), JapaneseZoneLines >= 1);
	TestTrue(*FString::Printf(TEXT("the long Japanese name is reduced to stay in the %d line(s) of its zone (font scale %.2f)"), JapaneseZoneLines, Cell->GetNameFontScale()),
		Cell->GetNameFontScale() < 1.f);
	TestTrue(*FString::Printf(TEXT("the Japanese name takes %d line(s) at font scale %.2f, its zone keeps %d (or the font is at its readable bound)"),
		Cell->GetNameLineCount(), Cell->GetNameFontScale(), JapaneseZoneLines),
		Cell->GetNameLineCount() <= JapaneseZoneLines || Cell->GetNameFontScale() <= UHOLGridCell::MinStatusScale + KINDA_SMALL_NUMBER);
	return true;
}

// HALDIR-0900 (prio:334, GLORFINDEL-0830 forum_name en; KNOWN RED, Tools\Tests\known_reds.txt, question Retours\Q-haldir-0900-alarm-bell-w.md): "Improved Alarm Bell" in the
// greyed W cell with "Coming soon" took 3 lines and its name overlapped the key letter above and the status below. Cause (measured): the status breaks in two lines
// (D889), the key badge band is 20 px, so the name zone keeps 1 line of 18 px for a room of 10 px; the name is at its readable bound (0.60) and still takes 2 lines
// (the 3 on screen) in a zone of 1, so it overflows the box it is clipped to. The lines the name takes, on the real font and the real width of the cell, must stay
// within the lines of its zone (no "or at the bound" excuse: at the bound the name may be cut, not overflow).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellNameInStatusZoneTest, "HeroesOfLiberty.UI.GridCell.NameInStatusZone",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellNameInStatusZoneTest::RunTest(const FString& Parameters)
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
	if (!TestNotNull(TEXT("the cell is built"), Cell))
	{
		return false;
	}
	Cell->SetKey(FText::FromString(TEXT("W")));
	Cell->SetCommand(FText::FromString(TEXT("Improved Alarm Bell")), EHOLGridCellState::Greyed);
	Cell->SetStatus(FText::FromString(TEXT("Coming soon")));
	TestTrue(*FString::Printf(TEXT("\"Improved Alarm Bell\" takes %d line(s) at font scale %.2f, its zone keeps %d (status on %d line(s), key band %.1f px, name zone %.1f px)"),
		Cell->GetNameLineCount(), Cell->GetNameFontScale(), Cell->GetNameZoneLines(), Cell->GetStatusLineCount(), Cell->GetNameTopBand(), Cell->GetNameZoneHeight()),
		Cell->GetNameLineCount() <= Cell->GetNameZoneLines());
	return true;
}
// HALDIR-2015d (prio:335, Retours\Q-haldir-2015d-nom-sans-statut.md; RECETTE-1155 fieldchapel_cell fr, HALDIR-2015c): the V cell of the field chapel is greyed WITHOUT a
// status and "Chapelle de campagne" still overflowed it, because the name's zone was bounded only with a status (HOLGridCell.cpp RefreshNameZone). Behind the cvar
// hol.UI.GridCell.BoundNameWithoutStatus (coded default 1) a cell without a status keeps its name in a bounded zone too, and a name that wraps in more lines gets the smaller font.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellNameWithoutStatusTest, "HeroesOfLiberty.UI.GridCell.NameWithoutStatus",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellNameWithoutStatusTest::RunTest(const FString& Parameters)
{
	IConsoleVariable* Bound = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.UI.GridCell.BoundNameWithoutStatus"));
	if (!TestNotNull(TEXT("the cvar hol.UI.GridCell.BoundNameWithoutStatus exists"), Bound))
	{
		return false;
	}
	const int32 PreviousBound = Bound->GetInt();
	ON_SCOPE_EXIT
	{
		Bound->Set(PreviousBound, ECVF_SetByCode);
	};
	TestEqual(TEXT("the coded default bounds the name of a cell without a status (the Q default)"), PreviousBound, 1);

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

	// A name of six words that wraps in 4 lines at the natural font in a 68 px width (3 lines are kept without a status): the zone must make it smaller.
	const FText LongName = FText::FromString(TEXT("Chapelle de campagne fortifiee du Nord"));
	Bound->Set(1, ECVF_SetByCode);
	UHOLGridCell* Bounded = CreateWidget<UHOLGridCell>(Controller);
	if (!TestNotNull(TEXT("the cell is built"), Bounded))
	{
		return false;
	}
	Bounded->SetKey(FText::FromString(TEXT("V")));
	Bounded->SetCommand(LongName, EHOLGridCellState::Greyed);
	const int32 ZoneLines = Bounded->GetNameZoneLines();
	TestTrue(*FString::Printf(TEXT("a cell without a status keeps a bounded zone for its name (%d line(s))"), ZoneLines), ZoneLines >= 1);
	const bool bAtBound = Bounded->GetNameFontScale() <= UHOLGridCell::MinStatusScale + KINDA_SMALL_NUMBER;
	TestTrue(*FString::Printf(TEXT("the name takes %d line(s) at font scale %.2f, the zone keeps %d (or the font is at its readable bound)"),
		Bounded->GetNameLineCount(), Bounded->GetNameFontScale(), ZoneLines), ZoneLines >= 1 && (Bounded->GetNameLineCount() <= ZoneLines || bAtBound));
	TestTrue(TEXT("a name that wrapped in more lines than the zone keeps is shown smaller"), Bounded->GetNameFontScale() < 1.f);

	// The cvar at 0 gives back the previous behavior: nothing bounded, the name at its natural size.
	Bound->Set(0, ECVF_SetByCode);
	UHOLGridCell* Unbounded = CreateWidget<UHOLGridCell>(Controller);
	if (!TestNotNull(TEXT("the second cell is built"), Unbounded))
	{
		return false;
	}
	Unbounded->SetKey(FText::FromString(TEXT("V")));
	Unbounded->SetCommand(LongName, EHOLGridCellState::Greyed);
	TestEqual(TEXT("cvar 0: the zone is not bounded"), Unbounded->GetNameZoneLines(), 0);
	TestEqual(TEXT("cvar 0: the name is not reduced"), Unbounded->GetNameFontScale(), 1.f);
	return true;
}

#endif
