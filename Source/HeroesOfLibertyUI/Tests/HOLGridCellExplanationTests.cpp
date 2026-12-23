#include "Blueprint/WidgetTree.h"
#include "Components/Border.h"
#include "Components/PanelWidget.h"
#include "Components/TextBlock.h"
#include "Components/Widget.h"
#include "Engine/Engine.h"
#include "Engine/LocalPlayer.h"
#include "Engine/World.h"
#include "GameFramework/PlayerController.h"
#include "Match/HOLResources.h"
#include "Misc/AutomationTest.h"
#include "Misc/ScopeExit.h"
#include "Widgets/HOLGridCell.h"

#if WITH_DEV_AUTOMATION_TESTS

// CELEBORN-1605i (D1104, GrilleDeCommandes.md task prio:5 step 4): the tooltip of a grid cell says the command's NAME and its EXPLANATION (what it does for the player), then its cost
// and its effect line. The explanation is a line of its own right under the name, given by the script (Script/UI/HOLCommandExplanation.as, through the UFUNCTION
// SetTooltipExplanation, after ApplyGridCell); SetTooltip (a cell reused for the next command) clears it; the journal of hol.HUD.Report (DescribeTooltip) reads it after the name.
// C++ test (not Angelscript): the tooltip panel is outside the cell's widget hierarchy (UWidgetTree::FindWidget of the script harness does not reach it), and SetTooltip /
// DescribeTooltip are not UFUNCTIONs (FHOLResources). The script side (the texts, their translations, the cell's UFUNCTIONs) is HOLCommandExplanation_Test.as.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellTooltipExplanationTest, "HeroesOfLiberty.UI.GridCell.TooltipExplanation",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellTooltipExplanationTest::RunTest(const FString& Parameters)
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
	const FText Name = FText::FromString(TEXT("Caserne"));
	const FText Explanation = FText::FromString(TEXT("Forme des unites"));
	const FText Effect = FText::FromString(TEXT("Produit : Lancier"));
	FHOLResources Cost;
	Cost[EHOLResource::Wood] = 150;
	Cell->SetCommand(Name, EHOLGridCellState::Ready);
	Cell->SetTooltip(Name, Cost, FHOLResources(), Effect);
	// CELEBORN-1715: without an explanation, the cell's text is drawn under the name, before the cost (HeroesOfLiberty.UI.GridCell.TooltipTextUnderName).
	TestEqual(TEXT("without an explanation the tooltip is the name, the text, then the cost"), Cell->DescribeTooltip(), FString(TEXT("Caserne | Produit : Lancier | W 150")));

	Cell->SetTooltipExplanation(Explanation);
	TestEqual(TEXT("the explanation is kept"), Cell->GetTooltipExplanation().ToString(), Explanation.ToString());
	TestEqual(TEXT("the journal reads the explanation right after the name, then the effect, then the cost (CELEBORN-1900)"), Cell->DescribeTooltip(), FString(TEXT("Caserne | Forme des unites | Produit : Lancier | W 150")));

	// The tooltip panel: name, explanation, effect, cost line, in that order (CELEBORN-1900, one order for every cell); the explanation drawn and wrapped.
	UBorder* Panel = Cast<UBorder>(Cell->GetToolTip());
	if (!TestNotNull(TEXT("the cell's tooltip is its panel"), Panel))
	{
		return false;
	}
	UPanelWidget* Column = Cast<UPanelWidget>(Panel->GetContent());
	if (!TestNotNull(TEXT("the panel holds a column"), Column))
	{
		return false;
	}
	int32 NameIndex = INDEX_NONE, ExplanationIndex = INDEX_NONE, CostIndex = INDEX_NONE, EffectIndex = INDEX_NONE;
	UTextBlock* ExplanationText = nullptr;
	for (int32 Index = 0; Index < Column->GetChildrenCount(); ++Index)
	{
		UWidget* Child = Column->GetChildAt(Index);
		const FName ChildName = Child ? Child->GetFName() : NAME_None;
		if (ChildName == TEXT("TooltipName")) { NameIndex = Index; }
		else if (ChildName == TEXT("TooltipExplanation")) { ExplanationIndex = Index; ExplanationText = Cast<UTextBlock>(Child); }
		else if (ChildName == TEXT("TooltipCostLine")) { CostIndex = Index; }
		else if (ChildName == TEXT("TooltipEffect")) { EffectIndex = Index; }
	}
	if (!TestNotNull(TEXT("the panel has an explanation line"), ExplanationText))
	{
		return false;
	}
	TestTrue(*FString::Printf(TEXT("the explanation is right under the name, then the effect, then the cost (name %d, explanation %d, effect %d, cost %d)"), NameIndex, ExplanationIndex,
		EffectIndex, CostIndex), NameIndex + 1 == ExplanationIndex && ExplanationIndex + 1 == EffectIndex && EffectIndex + 1 == CostIndex);
	TestEqual(TEXT("the explanation line shows the text"), ExplanationText->GetText().ToString(), Explanation.ToString());
	TestTrue(TEXT("the explanation line is drawn"), ExplanationText->GetVisibility() != ESlateVisibility::Collapsed && ExplanationText->GetVisibility() != ESlateVisibility::Hidden);
	TestEqual(TEXT("the explanation line wraps instead of widening the tooltip"), ExplanationText->GetWrapTextAt(), UHOLGridCell::TooltipExplanationWrapWidth);

	// A text on two lines: the journal keeps one line.
	Cell->SetTooltipExplanation(FText::FromString(TEXT("Tire a distance\nEfficace contre : cavalerie")));
	TestEqual(TEXT("an explanation on two lines is read on one line"), Cell->DescribeTooltip(),
		FString(TEXT("Caserne | Tire a distance / Efficace contre : cavalerie | Produit : Lancier | W 150")));

	// The cell reused for the next command: SetTooltip clears the explanation (the script gives the new one after it).
	Cell->SetTooltip(FText::FromString(TEXT("Maison")), FHOLResources(), FHOLResources(), FText());
	TestTrue(TEXT("SetTooltip clears the explanation"), Cell->GetTooltipExplanation().IsEmpty());
	TestTrue(TEXT("and the explanation line is no longer drawn"), ExplanationText->GetVisibility() == ESlateVisibility::Collapsed);
	TestEqual(TEXT("the journal no longer reads it"), Cell->DescribeTooltip(), FString(TEXT("Maison")));

	// An empty explanation: no line.
	Cell->SetTooltipExplanation(Explanation);
	Cell->SetTooltipExplanation(FText());
	TestTrue(TEXT("an empty explanation hides the line"), ExplanationText->GetVisibility() == ESlateVisibility::Collapsed);
	return true;
}

// CELEBORN-1715 then CELEBORN-1900 (D1104, user's decisions 2026-12-23 « sous le nom partout », then « tout au-dessus du coût »): ONE order for every cell's tooltip, name /
// explanation / the cell's own text (an effect, a reason such as « Palier non atteint ») / cost. A technology, an order or an ability has no explanation from the script
// (HOLCommandExplanation::ForGridType gives none): name / text / cost; a unit or a building with an explanation AND a text: name / explanation / text / cost.
// Read on the panel as DRAWN (the visible lines of the column, top to bottom, the cost line written COST) and in the journal of hol.HUD.Report (DescribeTooltip).
// RED while the cell's text of an explained unit or building stays under the cost. To SEE RED again: put TooltipEffect after TooltipCostLine in UHOLGridCell's column.
namespace UE::HeroesOfLiberty::UI::GridCellTooltipOrderTest
{
	/** The visible lines of the tooltip's column, top to bottom: a text line's text, the cost line as COST; joined by " | ". */
	FString DrawnOrder(UHOLGridCell* Cell)
	{
		UBorder* Panel = Cell ? Cast<UBorder>(Cell->GetToolTip()) : nullptr;
		UPanelWidget* Column = Panel ? Cast<UPanelWidget>(Panel->GetContent()) : nullptr;
		if (!Column)
		{
			return TEXT("<no panel>");
		}
		TArray<FString> Lines;
		for (int32 Index = 0; Index < Column->GetChildrenCount(); ++Index)
		{
			UWidget* Child = Column->GetChildAt(Index);
			if (!Child || Child->GetVisibility() == ESlateVisibility::Collapsed || Child->GetVisibility() == ESlateVisibility::Hidden)
			{
				continue;
			}
			if (const UTextBlock* Text = Cast<UTextBlock>(Child))
			{
				Lines.Add(Text->GetText().ToString());
			}
			else
			{
				Lines.Add(TEXT("COST"));
			}
		}
		return FString::Join(Lines, TEXT(" | "));
	}
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellTooltipTextUnderNameTest, "HeroesOfLiberty.UI.GridCell.TooltipTextUnderName",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellTooltipTextUnderNameTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::UI::GridCellTooltipOrderTest;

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
	FHOLResources Cost;
	Cost[EHOLResource::Food] = 100;
	Cost[EHOLResource::Gold] = 50;

	// A technology given by the C++ frame alone (no SetTooltipExplanation call), then with the script's empty explanation: name / text / cost.
	const FText Technology = FText::FromString(TEXT("Attaque de melee I"));
	Cell->SetCommand(Technology, EHOLGridCellState::Ready);
	Cell->SetTooltip(Technology, Cost, FHOLResources(), FText::FromString(TEXT("+1 attaque au corps a corps")));
	TestEqual(TEXT("a technology, journal: name, its text, then its cost"), Cell->DescribeTooltip(), FString(TEXT("Attaque de melee I | +1 attaque au corps a corps | F 100 | G 50")));
	TestEqual(TEXT("a technology, drawn: name, its text, then its cost"), DrawnOrder(Cell), FString(TEXT("Attaque de melee I | +1 attaque au corps a corps | COST")));
	Cell->SetTooltipExplanation(FText());
	TestEqual(TEXT("an empty explanation changes nothing (journal)"), Cell->DescribeTooltip(), FString(TEXT("Attaque de melee I | +1 attaque au corps a corps | F 100 | G 50")));
	TestEqual(TEXT("an empty explanation changes nothing (drawn)"), DrawnOrder(Cell), FString(TEXT("Attaque de melee I | +1 attaque au corps a corps | COST")));
	TestTrue(TEXT("the script's explanation stays empty"), Cell->GetTooltipExplanation().IsEmpty());

	// A unit with an explanation AND a reason (its tier not reached): name / explanation / reason / cost.
	const FText Unit = FText::FromString(TEXT("Chevalier"));
	Cell->SetTooltip(Unit, Cost, FHOLResources(), FText::FromString(TEXT("Palier non atteint")));
	Cell->SetTooltipExplanation(FText::FromString(TEXT("Cavalerie ; combat au corps a corps")));
	TestEqual(TEXT("a unit with an explanation and a reason, journal: name, explanation, reason, cost"), Cell->DescribeTooltip(),
		FString(TEXT("Chevalier | Cavalerie ; combat au corps a corps | Palier non atteint | F 100 | G 50")));
	TestEqual(TEXT("a unit with an explanation and a reason, drawn: name, explanation, reason, cost"), DrawnOrder(Cell),
		FString(TEXT("Chevalier | Cavalerie ; combat au corps a corps | Palier non atteint | COST")));

	// A building with an explanation AND an effect: name / explanation / effect / cost.
	const FText Building = FText::FromString(TEXT("Caserne"));
	FHOLResources Wood;
	Wood[EHOLResource::Wood] = 150;
	Cell->SetTooltip(Building, Wood, FHOLResources(), FText::FromString(TEXT("Produit : Lancier")));
	Cell->SetTooltipExplanation(FText::FromString(TEXT("Forme des unites")));
	TestEqual(TEXT("a building with an explanation and an effect, journal: name, explanation, effect, cost"), Cell->DescribeTooltip(),
		FString(TEXT("Caserne | Forme des unites | Produit : Lancier | W 150")));
	TestEqual(TEXT("a building with an explanation and an effect, drawn: name, explanation, effect, cost"), DrawnOrder(Cell),
		FString(TEXT("Caserne | Forme des unites | Produit : Lancier | COST")));

	// An order without a cost: name, text.
	Cell->SetTooltip(FText::FromString(TEXT("Arret")), FHOLResources(), FHOLResources(), FText::FromString(TEXT("Annule les ordres et le combat")));
	TestEqual(TEXT("an order: name, text (journal)"), Cell->DescribeTooltip(), FString(TEXT("Arret | Annule les ordres et le combat")));
	TestEqual(TEXT("an order: name, text (drawn)"), DrawnOrder(Cell), FString(TEXT("Arret | Annule les ordres et le combat")));

	// No text at all: the name alone.
	Cell->SetTooltip(FText::FromString(TEXT("Maison")), FHOLResources(), FHOLResources(), FText());
	TestEqual(TEXT("no text: the name alone (drawn)"), DrawnOrder(Cell), FString(TEXT("Maison")));
	return true;
}

#endif
