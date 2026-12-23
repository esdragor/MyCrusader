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
	TestEqual(TEXT("the journal reads the explanation right after the name"), Cell->DescribeTooltip(), FString(TEXT("Caserne | Forme des unites | W 150 | Produit : Lancier")));

	// The tooltip panel: name, explanation, cost line, effect, in that order; the explanation drawn and wrapped.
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
	TestTrue(*FString::Printf(TEXT("the explanation is right under the name, before the cost and the effect (name %d, explanation %d, cost %d, effect %d)"), NameIndex, ExplanationIndex,
		CostIndex, EffectIndex), NameIndex + 1 == ExplanationIndex && ExplanationIndex < CostIndex && CostIndex < EffectIndex);
	TestEqual(TEXT("the explanation line shows the text"), ExplanationText->GetText().ToString(), Explanation.ToString());
	TestTrue(TEXT("the explanation line is drawn"), ExplanationText->GetVisibility() != ESlateVisibility::Collapsed && ExplanationText->GetVisibility() != ESlateVisibility::Hidden);
	TestEqual(TEXT("the explanation line wraps instead of widening the tooltip"), ExplanationText->GetWrapTextAt(), UHOLGridCell::TooltipExplanationWrapWidth);

	// A text on two lines: the journal keeps one line.
	Cell->SetTooltipExplanation(FText::FromString(TEXT("Tire a distance\nEfficace contre : cavalerie")));
	TestEqual(TEXT("an explanation on two lines is read on one line"), Cell->DescribeTooltip(),
		FString(TEXT("Caserne | Tire a distance / Efficace contre : cavalerie | W 150 | Produit : Lancier")));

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

// CELEBORN-1715 (D1104, user's decision 2026-12-23 « sous le nom partout »): every cell's tooltip reads in the same order, name / explanation / cost. A technology, an order or
// an ability has no explanation from the script (HOLCommandExplanation::ForGridType gives none): its text (SetTooltip's effect) IS what it does, so it is drawn right under
// the name, before the cost, like a unit's or a building's explanation; a cell with an explanation keeps its effect line (figures, a reason) under the cost.
// RED while the effect stays under the cost. To SEE RED again: in UHOLGridCell::ShowTooltipTexts, always draw the effect under the cost.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGridCellTooltipTextUnderNameTest, "HeroesOfLiberty.UI.GridCell.TooltipTextUnderName",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGridCellTooltipTextUnderNameTest::RunTest(const FString& Parameters)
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
	const FText Name = FText::FromString(TEXT("Attaque de melee I"));
	const FText Effect = FText::FromString(TEXT("+1 attaque au corps a corps"));
	FHOLResources Cost;
	Cost[EHOLResource::Food] = 100;
	Cost[EHOLResource::Gold] = 50;
	Cell->SetCommand(Name, EHOLGridCellState::Ready);
	Cell->SetTooltip(Name, Cost, FHOLResources(), Effect);

	UBorder* Panel = Cast<UBorder>(Cell->GetToolTip());
	UPanelWidget* Column = Panel ? Cast<UPanelWidget>(Panel->GetContent()) : nullptr;
	if (!TestNotNull(TEXT("the cell's tooltip is its panel, a column"), Column))
	{
		return false;
	}
	UTextBlock* UnderName = nullptr;
	UTextBlock* UnderCost = nullptr;
	for (int32 Index = 0; Index < Column->GetChildrenCount(); ++Index)
	{
		UWidget* Child = Column->GetChildAt(Index);
		const FName ChildName = Child ? Child->GetFName() : NAME_None;
		if (ChildName == TEXT("TooltipExplanation")) { UnderName = Cast<UTextBlock>(Child); }
		else if (ChildName == TEXT("TooltipEffect")) { UnderCost = Cast<UTextBlock>(Child); }
	}
	if (!TestNotNull(TEXT("the line under the name"), UnderName) || !TestNotNull(TEXT("the line under the cost"), UnderCost))
	{
		return false;
	}
	auto Drawn = [](const UTextBlock* Text) { return Text->GetVisibility() != ESlateVisibility::Collapsed && Text->GetVisibility() != ESlateVisibility::Hidden; };

	// A technology given by the C++ frame alone (no SetTooltipExplanation call).
	TestEqual(TEXT("a technology: name, its text, then its cost"), Cell->DescribeTooltip(), FString(TEXT("Attaque de melee I | +1 attaque au corps a corps | F 100 | G 50")));
	TestEqual(TEXT("its text is drawn under the name"), UnderName->GetText().ToString(), Effect.ToString());
	TestTrue(TEXT("the line under the name is drawn"), Drawn(UnderName));
	TestFalse(TEXT("nothing under the cost"), Drawn(UnderCost));

	// The script's empty explanation (HOLCommandGridPanel gives ForGridType's, empty for a technology): the same.
	Cell->SetTooltipExplanation(FText());
	TestEqual(TEXT("an empty explanation: the text stays under the name"), Cell->DescribeTooltip(), FString(TEXT("Attaque de melee I | +1 attaque au corps a corps | F 100 | G 50")));
	TestEqual(TEXT("and it is drawn there"), UnderName->GetText().ToString(), Effect.ToString());
	TestTrue(TEXT("the line under the name is still drawn"), Drawn(UnderName));
	TestFalse(TEXT("still nothing under the cost"), Drawn(UnderCost));
	TestTrue(TEXT("the script's explanation stays empty"), Cell->GetTooltipExplanation().IsEmpty());

	// An explanation given: it takes the place under the name, the effect line goes under the cost.
	const FText Explanation = FText::FromString(TEXT("Forme des unites"));
	Cell->SetTooltipExplanation(Explanation);
	TestEqual(TEXT("with an explanation: name, explanation, cost, effect"), Cell->DescribeTooltip(), FString(TEXT("Attaque de melee I | Forme des unites | F 100 | G 50 | +1 attaque au corps a corps")));
	TestEqual(TEXT("the explanation under the name"), UnderName->GetText().ToString(), Explanation.ToString());
	TestEqual(TEXT("the effect under the cost"), UnderCost->GetText().ToString(), Effect.ToString());
	TestTrue(TEXT("the effect line is drawn"), Drawn(UnderCost));

	// An order without a cost: name, text.
	Cell->SetTooltip(FText::FromString(TEXT("Arret")), FHOLResources(), FHOLResources(), FText::FromString(TEXT("Annule les ordres et le combat")));
	TestEqual(TEXT("an order: name, text"), Cell->DescribeTooltip(), FString(TEXT("Arret | Annule les ordres et le combat")));
	TestEqual(TEXT("its text under the name"), UnderName->GetText().ToString(), FString(TEXT("Annule les ordres et le combat")));
	TestFalse(TEXT("nothing under the (absent) cost"), Drawn(UnderCost));

	// No text at all: no line.
	Cell->SetTooltip(FText::FromString(TEXT("Maison")), FHOLResources(), FHOLResources(), FText());
	TestFalse(TEXT("no text: no line under the name"), Drawn(UnderName));
	TestFalse(TEXT("no text: no line under the cost"), Drawn(UnderCost));
	return true;
}

#endif
