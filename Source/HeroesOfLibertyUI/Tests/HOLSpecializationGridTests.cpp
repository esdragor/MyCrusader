// Copyright Epic Games, Inc. All Rights Reserved.

#include "Engine/Engine.h"
#include "Engine/World.h"
#include "HUD/HOLGameScreen.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchConfig.h"
#include "Match/HOLSpecializationSubsystem.h"
#include "Misc/AutomationTest.h"
#include "Misc/PackageName.h"
#include "Player/HOLCommandGrid.h"
#include "Player/HOLCommandGridBoard.h"
#include "Player/HOLGridFaceBridge.h"
#include "Simulation/HOLHeroAbilityRules.h"

#if WITH_DEV_AUTOMATION_TESTS

// SP3 (SpecializationInProgress.md; GDD 13, D07, D332, D684, D785, answer B of Q-specialization-switch): the Forum's grid offers the
// choice of the open tier, read from the view the server's script board computes (the real chain: board -> FHOLSpecializationView ->
// HOLCommandGrid::SetSpecialization -> GetCommand):
// - tier 1 reached, nothing chosen: the Forum's two specialization cells start option 0 / option 1 of tier 1;
// - option 1 started on the board: its cell cancels (the countdown the board computes, 30 s), the other option's cell still starts (B);
// - applied 30 s later: tier 1 is final, no cell any more at tier 1 (one choice per tier); tier 2 reached: tier 2's two cells;
// - another building of the player's (not its main Forum): no specialization cell.
namespace UE::HeroesOfLiberty::Tests::SpecializationGrid
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;

	FHOLGridContext ForumContext(const int32 PlayerTier, const FHOLSpecializationView& View)
	{
		FHOLGridContext Context;
		Context.bOwnBuilding = true;
		Context.bBuildingFinished = true;
		Context.bPrimaryForum = true;
		Context.Produces = { FName(TEXT("Peasant")) };
		HOLCommandGrid::SetSpecialization(Context, PlayerTier, View);
		return Context;
	}
}

// FARAMIR-0025b (GALADRIEL-1650s saw it): the Templars' third way (option 2) reads "C" in hol.HUD.Report, like the script's HOLCommandGridRules::GetReportName.
// A and B stay what they were; the same letter for Specialize and CancelSpecialization, at every tier.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLSpecializationReportNameTest, "HeroesOfLiberty.Specialization.ReportNameThirdWay", UE::HeroesOfLiberty::Tests::SpecializationGrid::Flags)

bool FHOLSpecializationReportNameTest::RunTest(const FString& Parameters)
{
	const TCHAR* Letters[] = { TEXT("A"), TEXT("B"), TEXT("C") };
	for (int32 Tier = 1; Tier <= 3; ++Tier)
	{
		for (int32 Option = 0; Option <= 2; ++Option)
		{
			FHOLGridCommand Start;
			Start.Command = EHOLGridCommand::Specialize;
			Start.Tier = Tier;
			Start.Option = Option;
			FHOLGridCommand Cancel = Start;
			Cancel.Command = EHOLGridCommand::CancelSpecialization;
			TestEqual(FString::Printf(TEXT("Start, tier %d, option %d"), Tier, Option), HOLCommandGrid::GetReportName(Start).ToString(),
				FString::Printf(TEXT("SpecializeT%d%s"), Tier, Letters[Option]));
			TestEqual(FString::Printf(TEXT("Cancel, tier %d, option %d"), Tier, Option), HOLCommandGrid::GetReportName(Cancel).ToString(),
				FString::Printf(TEXT("CancelSpecializationT%d%s"), Tier, Letters[Option]));
		}
	}
	return true;
}

// FARAMIR-0115b (D836, one source): the report name of a specialization cell is the script board's answer (HOLCommandGridRules::GetReportName), not a C++ twin.
// The real chain: HOLCommandGrid::GetReportName -> UHOLCommandGridBoard::AskGetReportName -> the script board -> HOLCommandGridRules::GetReportName.
// Every tier x option x Specialize / CancelSpecialization reads like the C++ rule always read (A, B, C), and any other command stays None.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLSpecializationReportNameBoardTest, "HeroesOfLiberty.Specialization.ReportNameFromScriptBoard", UE::HeroesOfLiberty::Tests::SpecializationGrid::Flags)

bool FHOLSpecializationReportNameBoardTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& WorldContext = GEngine->CreateNewWorldContext(EWorldType::Game);
	WorldContext.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	const TCHAR* Letters[] = { TEXT("A"), TEXT("B"), TEXT("C") };
	for (int32 Tier = 1; Tier <= 3; ++Tier)
	{
		for (int32 Option = 0; Option <= 2; ++Option)
		{
			FHOLGridCommand Start;
			Start.Command = EHOLGridCommand::Specialize;
			Start.Tier = Tier;
			Start.Option = Option;
			FHOLGridCommand Cancel = Start;
			Cancel.Command = EHOLGridCommand::CancelSpecialization;
			FName StartName;
			FName CancelName;
			TestTrue(FString::Printf(TEXT("The script board answers Start, tier %d, option %d"), Tier, Option), UHOLCommandGridBoard::AskGetReportName(Start, StartName));
			TestTrue(FString::Printf(TEXT("The script board answers Cancel, tier %d, option %d"), Tier, Option), UHOLCommandGridBoard::AskGetReportName(Cancel, CancelName));
			TestEqual(FString::Printf(TEXT("Start, tier %d, option %d"), Tier, Option), StartName.ToString(), FString::Printf(TEXT("SpecializeT%d%s"), Tier, Letters[Option]));
			TestEqual(FString::Printf(TEXT("Cancel, tier %d, option %d"), Tier, Option), CancelName.ToString(), FString::Printf(TEXT("CancelSpecializationT%d%s"), Tier, Letters[Option]));
			TestEqual(FString::Printf(TEXT("HOLCommandGrid::GetReportName agrees (tier %d, option %d)"), Tier, Option), HOLCommandGrid::GetReportName(Start), StartName);
		}
	}
	FHOLGridCommand Produce;
	Produce.Command = EHOLGridCommand::Produce;
	FName ProduceName = FName(TEXT("NotSet"));
	TestTrue(TEXT("The script board answers a command that is not a specialization cell"), UHOLCommandGridBoard::AskGetReportName(Produce, ProduceName));
	TestTrue(TEXT("None for it"), ProduceName.IsNone());
	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLSpecializationGridTest, "HeroesOfLiberty.Specialization.ForumGrid", UE::HeroesOfLiberty::Tests::SpecializationGrid::Flags)

bool FHOLSpecializationGridTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::SpecializationGrid;
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
	FWorldContext& WorldContext = GEngine->CreateNewWorldContext(EWorldType::Game);
	WorldContext.SetCurrentWorld(World);
	World->InitializeActorsForPlay(FURL());
	AHOLGameState* GameState = World->SpawnActor<AHOLGameState>();
	World->SetGameState(GameState);

	UHOLSpecializationSubsystem* Board = UHOLSpecializationSubsystem::Find(World);
	const int32 CellA = HOLCommandGrid::GetSpecializationCell(0);
	const int32 CellB = HOLCommandGrid::GetSpecializationCell(1);
	if (TestNotNull(TEXT("the script board of specializations"), Board))
	{
		TestTrue(TEXT("Two distinct cells of the grid"), CellA >= 0 && CellB < HOLCommandGrid::NumCells && CellA != CellB);
		TestTrue(TEXT("The Peasant stays on A"), HOLCommandGrid::GetCommand(ForumContext(1, Board->ViewNow(0)), 0).Command == EHOLGridCommand::Produce);

		FHOLGridCommand A = HOLCommandGrid::GetCommand(ForumContext(1, Board->ViewNow(0)), CellA);
		FHOLGridCommand B = HOLCommandGrid::GetCommand(ForumContext(1, Board->ViewNow(0)), CellB);
		TestTrue(TEXT("Tier 1 open: the first cell starts a specialization"), A.Command == EHOLGridCommand::Specialize);
		TestEqual(TEXT("Of tier 1"), A.Tier, 1);
		TestEqual(TEXT("Option 0"), A.Option, 0);
		TestTrue(TEXT("The second cell starts one too"), B.Command == EHOLGridCommand::Specialize);
		TestEqual(TEXT("Option 1 of tier 1"), B.Tier * 10 + B.Option, 11);
		TestTrue(TEXT("Tier 0: no choice"), HOLCommandGrid::GetCommand(ForumContext(0, Board->ViewNow(0)), CellA).Command == EHOLGridCommand::None);

		// The click's way (ExecuteGridCommand -> ServerStartSpecialization -> StartNow), then what the owner's grid reads.
		TestEqual(TEXT("The board starts option 1 of tier 1"), Board->StartNow(0, B.Tier, B.Option, 1, true), 0);
		B = HOLCommandGrid::GetCommand(ForumContext(1, Board->ViewNow(0)), CellB);
		A = HOLCommandGrid::GetCommand(ForumContext(1, Board->ViewNow(0)), CellA);
		TestTrue(TEXT("Running: its cell cancels"), B.Command == EHOLGridCommand::CancelSpecialization);
		TestEqual(TEXT("It shows the board's 30 s left (D684)"), B.RemainingMs, 30000);
		TestTrue(TEXT("The other option still starts (answer B: it replaces)"), A.Command == EHOLGridCommand::Specialize);

		// ELROND-1115i (Retours/E-specialization_button.md: four lines overflowed cell D): the running cell's text, from the game's
		// text table, fits the cell: two lines at most, none longer than the other option's cell label, the name left to the tooltip.
		// GALADRIEL-1650s (D1104): the faces come from the script's single table (HOLSpecializationNames.as) through UHOLGridFaceBridge, for the seat's faction (Dawn here).
		const int32 Dawn = static_cast<int32>(EHOLFaction::DawnOrder);
		FHOLGridFaceAnswer RunningFace;
		FHOLGridFaceAnswer OtherFace;
		TestTrue(TEXT("The script answers the running cell's face"), UHOLGridFaceBridge::NativeGetSpecializationFace(Dawn, B.Tier, B.Option, true, B.RemainingMs, RunningFace));
		TestTrue(TEXT("And the other cell's"), UHOLGridFaceBridge::NativeGetSpecializationFace(Dawn, A.Tier, A.Option, false, A.RemainingMs, OtherFace));
		const FString Running = RunningFace.Label.ToString();
		const FString Other = OtherFace.Label.ToString();
		TArray<FString> Lines;
		Running.ParseIntoArrayLines(Lines);
		int32 Longest = 0;
		for (const FString& Line : Lines)
		{
			Longest = FMath::Max(Longest, Line.Len());
		}
		const FString Shown = Running.Replace(TEXT("\n"), TEXT(" / "));
		TestTrue(FString::Printf(TEXT("The running cell writes two lines at most ('%s': %d)"), *Shown, Lines.Num()), Lines.Num() >= 1 && Lines.Num() <= 2);
		TestTrue(FString::Printf(TEXT("No line longer than the other cell's label '%s' (%d, %d)"), *Other, Longest, Other.Len()), Longest <= Other.Len());
		// ELROND-1116a (specialization_button_running.png: "En cours 29 s" wrapped to a third line and "Annuler" was cut): one line of a
		// grid cell holds "Voie A du" (9 characters, specialization_button_open.png), so no line of the running cell is longer.
		TestTrue(FString::Printf(TEXT("Each running line fits one line of the cell, 9 characters ('%s': %d)"), *Shown, Longest), Longest <= 9);
		TestFalse(FString::Printf(TEXT("The option's name is in the tooltip only, not on the running cell ('%s')"), *Shown),
			Running.Contains(RunningFace.TooltipName.ToString()));
		TestTrue(FString::Printf(TEXT("It writes the board's seconds left ('%s')"), *Shown), Running.Contains(FString::FromInt(FMath::DivideAndRoundUp(B.RemainingMs, 1000))));

		// hol.HUD.Report lists the specialization cells (ShownGridTypes), so a scenario waits for them in the standard report.
		const FName StartReport = HOLCommandGrid::GetReportName(A);
		const FName RunningReport = HOLCommandGrid::GetReportName(B);
		TestFalse(TEXT("The report names the cell that starts"), StartReport.IsNone());
		TestFalse(TEXT("And the running one"), RunningReport.IsNone());
		TestNotEqual(TEXT("Starting and cancelling read apart in the report"), StartReport, RunningReport);
		TestEqual(TEXT("The running one: cancel, tier 1, option B"), RunningReport.ToString(), FString(TEXT("CancelSpecializationT1B")));
		TestEqual(TEXT("The other: start, tier 1, option A"), StartReport.ToString(), FString(TEXT("SpecializeT1A")));
		TestTrue(TEXT("The Peasant keeps its own report name"), HOLCommandGrid::GetReportName(HOLCommandGrid::GetCommand(ForumContext(1, Board->ViewNow(0)), 0)).IsNone());
		Board->AdvanceNow(0, 10000, true);
		TestEqual(TEXT("10 s later: 20 s left on the cell"), HOLCommandGrid::GetCommand(ForumContext(1, Board->ViewNow(0)), CellB).RemainingMs, 20000);

		TestEqual(TEXT("20 s more: tier 1 applied"), Board->AdvanceNow(0, 20000, true), 1);
		TestTrue(TEXT("Tier 1 final: no cell at tier 1"), HOLCommandGrid::GetCommand(ForumContext(1, Board->ViewNow(0)), CellA).Command == EHOLGridCommand::None);
		TestTrue(TEXT("Nor the other"), HOLCommandGrid::GetCommand(ForumContext(1, Board->ViewNow(0)), CellB).Command == EHOLGridCommand::None);
		const FHOLGridCommand Tier2 = HOLCommandGrid::GetCommand(ForumContext(2, Board->ViewNow(0)), CellA);
		TestTrue(TEXT("Tier 2 reached: its choice"), Tier2.Command == EHOLGridCommand::Specialize);
		TestEqual(TEXT("Of tier 2"), Tier2.Tier, 2);

		FHOLGridContext Barracks = ForumContext(2, Board->ViewNow(0));
		Barracks.bPrimaryForum = false;
		TestTrue(TEXT("Another building: no specialization"), HOLCommandGrid::GetCommand(Barracks, CellA).Command == EHOLGridCommand::None);
	}

	GEngine->DestroyWorldContext(World);
	World->DestroyWorld(false);
	return true;
}

// GALADRIEL-1650s (D1104, user's decision 2026-12-23 "Vrais noms + icônes"): a specialization cell of the main Forum gives the option's REAL name (GDD 13 of the seat's
// faction: 13.2 Dawn, 13.3 Legions, 13.7 Templars' commanderies), its effect and its unlock line in the tooltip, and its own icon key (T_Spec_<Id>). Read through the real
// chain the screen uses (UHOLGridFaceBridge::NativeGetSpecializationFace -> the script's HOLSpecializationNames::Face, UHOLGameScreen::GetGridCommandIconPath, the real cell).
// C++ test (not Angelscript): GetGridCommandIconPath and the cell's SetIcon / DescribeContent are not reachable from the script (no UFUNCTION).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLSpecializationGridNamesTest, "HeroesOfLiberty.Specialization.ForumGridNames", UE::HeroesOfLiberty::Tests::SpecializationGrid::Flags)

bool FHOLSpecializationGridNamesTest::RunTest(const FString& Parameters)
{
	const int32 Dawn = static_cast<int32>(EHOLFaction::DawnOrder);
	const int32 Legions = static_cast<int32>(EHOLFaction::BlackLegions);
	const int32 Templars = static_cast<int32>(EHOLFaction::Templars);
	struct FCase { int32 Faction; int32 Tier; int32 Option; const TCHAR* Name; const TCHAR* Id; };
	const FCase Cases[] = {
		{ Dawn, 1, 0, TEXT("Bastion de l'Aube"), TEXT("DawnBastion") },
		{ Dawn, 1, 1, TEXT("Chapelle de campagne"), TEXT("FieldChapel") },
		{ Dawn, 3, 1, TEXT("Crypte des saints"), TEXT("SaintsCrypt") },
		{ Legions, 1, 0, TEXT("Fosses de labeur"), TEXT("LaborPits") },
		{ Legions, 2, 1, TEXT("Tour des nécromanciens"), TEXT("NecroTower") },
		{ Templars, 1, 2, TEXT("Arbalétrier à pavois"), TEXT("PaviseCrossbowman") },
		{ Templars, 3, 2, TEXT("Beffroi"), TEXT("Belfry") },
	};
	for (const FCase& Case : Cases)
	{
		FHOLGridFaceAnswer Face;
		if (!TestTrue(FString::Printf(TEXT("The script answers %s's face"), Case.Id), UHOLGridFaceBridge::NativeGetSpecializationFace(Case.Faction, Case.Tier, Case.Option, false, 0, Face)))
		{
			return false;
		}
		TestEqual(FString::Printf(TEXT("Faction %d tier %d option %d: the cell names it (no icon yet)"), Case.Faction, Case.Tier, Case.Option), Face.Label.ToString(), FString(Case.Name));
		TestTrue(FString::Printf(TEXT("%s: the tooltip's title ('%s')"), Case.Id, *Face.TooltipName.ToString()), Face.TooltipName.ToString().StartsWith(Case.Name));
		TestEqual(FString::Printf(TEXT("%s: its icon key"), Case.Id), Face.IconKey, FName(Case.Id));
		const FString Effect = Face.TooltipEffect.ToString();
		TestTrue(FString::Printf(TEXT("%s: the tooltip says what it does, then how it unlocks ('%s')"), Case.Id, *Effect), Effect.Contains(TEXT("\n")) && Effect.Contains(TEXT("Gratuit")));
		// No texture yet (Placeholders.txt): no path, so the cell keeps its name and nothing is loaded (no warning).
		TestTrue(FString::Printf(TEXT("%s: no icon path while T_Spec_%s does not exist"), Case.Id, Case.Id),
			UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::Specialize, Face.IconKey, EHOLHeroAbility::Aura, NAME_None).IsEmpty());
	}

	// GALADRIEL-1650s (user's answers 2026-12-23): an option whose effect is not coded yet is greyed "Bientôt" (D601, D686); the icons are REUSED: a building option shows
	// the building's icon, a commandery its unit's (the Produce cell's resolution), the others their own T_Spec_<Id>; a texture that does not exist gives no path.
	FHOLGridFaceAnswer Bastion;
	FHOLGridFaceAnswer Chapel;
	FHOLGridFaceAnswer Sergeant;
	UHOLGridFaceBridge::NativeGetSpecializationFace(Dawn, 1, 0, false, 0, Bastion);
	UHOLGridFaceBridge::NativeGetSpecializationFace(Dawn, 1, 1, false, 0, Chapel);
	UHOLGridFaceBridge::NativeGetSpecializationFace(Templars, 1, 0, false, 0, Sergeant);
	TestEqual(TEXT("The Bastion (not coded, D686) is greyed"), Bastion.State, HOLGridFaceState::Greyed);
	TestEqual(TEXT("Its status line says Bientôt"), Bastion.Status.ToString(), FString(TEXT("Bientôt")));
	TestEqual(TEXT("Its tooltip's title says (bientôt)"), Bastion.TooltipName.ToString(), FString(TEXT("Bastion de l'Aube (bientôt)")));
	TestEqual(TEXT("The Field Chapel (coded) is ready"), Chapel.State, HOLGridFaceState::Ready);
	TestTrue(TEXT("Without a status"), Chapel.Status.IsEmpty());
	TestEqual(TEXT("The Field Chapel borrows the building's icon"), Chapel.IconCommand, static_cast<int32>(EHOLGridCommand::Build));
	TestEqual(TEXT("The Temple Sergeant's commandery borrows the unit's icon"), Sergeant.IconCommand, static_cast<int32>(EHOLGridCommand::Produce));
	TestEqual(TEXT("The Bastion has its own icon"), Bastion.IconCommand, -1);
	const FString SergeantPath = UHOLGameScreen::GetSpecializationIconPath(Sergeant, NAME_None);
	TestEqual(TEXT("The commandery shows the unit's icon (the Produce cell's path)"), SergeantPath,
		UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::Produce, TEXT("TempleSergeant"), EHOLHeroAbility::Aura, NAME_None));
	TestFalse(TEXT("Which exists (T_Unit_TempleSergeant)"), SergeantPath.IsEmpty());
	const FString ChapelBuildPath = UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::Build, TEXT("FieldChapel"), EHOLHeroAbility::Aura, NAME_None);
	FString ChapelPackage;
	ChapelBuildPath.Split(TEXT("."), &ChapelPackage, nullptr);
	TestEqual(TEXT("The Field Chapel shows the Build cell's icon when it exists, none otherwise"), UHOLGameScreen::GetSpecializationIconPath(Chapel, NAME_None),
		FPackageName::DoesPackageExist(ChapelPackage) ? ChapelBuildPath : FString());
	TestTrue(TEXT("The Bastion: no icon until T_Spec_DawnBastion exists"), UHOLGameScreen::GetSpecializationIconPath(Bastion, NAME_None).IsEmpty());
	// GALADRIEL-1800 (user's answer 2026-12-23 "Réutiliser"): the Necromancers' Tower and the Suture Pit are also researches: they show the research cell's T_Tech_<Id>.
	FHOLGridFaceAnswer Tower;
	UHOLGridFaceBridge::NativeGetSpecializationFace(Legions, 2, 1, false, 0, Tower);
	TestEqual(TEXT("The Necromancers' Tower borrows the research's icon"), Tower.IconCommand, static_cast<int32>(EHOLGridCommand::Research));
	TestTrue(TEXT("Its icon is resolved as a Research cell's (T_Tech_NecroTower)"), UHOLGameScreen::GetSpecializationIconCommand(Tower) == EHOLGridCommand::Research);
	TestTrue(TEXT("A commandery's as a Produce cell's"), UHOLGameScreen::GetSpecializationIconCommand(Sergeant) == EHOLGridCommand::Produce);
	TestTrue(TEXT("A building option's as a Build cell's"), UHOLGameScreen::GetSpecializationIconCommand(Chapel) == EHOLGridCommand::Build);
	TestTrue(TEXT("The others' as their own Specialize icon"), UHOLGameScreen::GetSpecializationIconCommand(Bastion) == EHOLGridCommand::Specialize);

	FHOLGridFaceAnswer Running;
	TestTrue(TEXT("The script answers a running cell's face"), UHOLGridFaceBridge::NativeGetSpecializationFace(Dawn, 1, 0, true, 29001, Running));
	TestEqual(TEXT("Running: the cell keeps its two lines, the seconds left then Annuler"), Running.Label.ToString(), FString(TEXT("30 s\nAnnuler")));
	TestTrue(TEXT("Running: the name in the tooltip"), Running.TooltipName.ToString().StartsWith(TEXT("Bastion de l'Aube")));
	TestTrue(TEXT("Running: no icon (the text stays readable)"), Running.IconKey.IsNone());
	TestTrue(FString::Printf(TEXT("Running: the tooltip says the unlock runs ('%s')"), *Running.TooltipEffect.ToString()), Running.TooltipEffect.ToString().Contains(TEXT("Déblocage en cours")));

	FHOLGridFaceAnswer Other;
	TestTrue(TEXT("The script answers for a faction out of the game"), UHOLGridFaceBridge::NativeGetSpecializationFace(static_cast<int32>(EHOLFaction::DragonChildren), 1, 0, false, 0, Other));
	TestEqual(TEXT("A faction without GDD names keeps the generic name"), Other.Label.ToString(), FString(TEXT("Voie A du palier 1")));
	TestTrue(TEXT("And no icon"), Other.IconKey.IsNone());
	TestTrue(TEXT("No key, no icon path"), UHOLGameScreen::GetGridCommandIconPath(EHOLGridCommand::Specialize, NAME_None, EHOLHeroAbility::Aura, NAME_None).IsEmpty());
	return true;
}

#endif
