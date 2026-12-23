#include "Widgets/HOLGridCell.h"

#include "Blueprint/WidgetTree.h"
#include "Brushes/SlateRoundedBoxBrush.h"
#include "CommonTextBlock.h"
#include "Components/Border.h"
#include "Components/HorizontalBox.h"
#include "Components/HorizontalBoxSlot.h"
#include "Components/Image.h"
#include "Components/Overlay.h"
#include "Components/SizeBox.h"
#include "Engine/Texture2D.h"
#include "HUD/HOLResourceIcons.h"
#include "Fonts/FontMeasure.h"
#include "HAL/IConsoleManager.h"
#include "Misc/PackageName.h"
#include "Framework/Application/SlateApplication.h"
#include "Rendering/SlateRenderer.h"
#include "Components/OverlaySlot.h"
#include "Components/VerticalBox.h"
#include "Components/VerticalBoxSlot.h"
#include "Player/HOLCommandGrid.h"
#include "Style/HOLUIStyles.h"

namespace UE::HeroesOfLiberty::UI::GridCell
{
	constexpr int32 NumResources = 4;
	constexpr float MarkerSize = 8.f;
	/** FARAMIR-2047: the size of a resource's T_Res_* icon on a tooltip's cost line (the coloured square keeps MarkerSize while the texture is missing). */
	constexpr float CostIconSize = 14.f;
	/** Opacity of the name of a greyed cell. */
	constexpr float GreyedOpacity = 0.4f;
	const EHOLResource Resources[NumResources] = { EHOLResource::Food, EHOLResource::Wood, EHOLResource::Stone, EHOLResource::Gold };
	const TCHAR* const ResourceLetters[NumResources] = { TEXT("F"), TEXT("W"), TEXT("S"), TEXT("G") };
	/** The gain's logo in the scripted checks (DescribeContent, D781), in the order of EHOLResource. */
	const TCHAR* const ResourceWords[NumResources] = { TEXT("Food"), TEXT("Wood"), TEXT("Stone"), TEXT("Gold") };
	/** The gain's logo on the cell (D781): the resource's marker, larger than the tooltip's, while the resource's icon is not imported. */
	constexpr float GainMarkerSize = 10.f;
	/**
	 * GLORFINDEL-1700r: the gain's logo when it is the resource's icon (HOLResourceIcons, T_Res_*): the room of the square as it is really drawn, the default brush's
	 * 32 px (GainMarkerSize is set before the Slate widget exists, which UImage::SetDesiredSizeOverride drops), so the cell's layout does not move when the icons come.
	 */
	constexpr float GainIconSize = 32.f;
	/** ARWEN-1156x: the room around the command's icon in the cell. */
	constexpr float IconPadding = 4.f;
	/** The room under the status line's text, at the bottom of the cell. */
	constexpr float StatusBottomPad = 2.f;
	/** A text line of the Tiny style when it cannot be measured (no renderer, as in a commandlet): 11 pt = 14.7 px, about 1.2 lines. */
	constexpr float FallbackLineHeight = 18.f;
	/** Width of a character of the Tiny style when it cannot be measured (no renderer): 11 pt, half a line for a Latin letter, a line for a CJK one. */
	constexpr float FallbackCharWidth = 5.5f;
	constexpr float FallbackWideCharWidth = 11.f;

	FLinearColor GetResourceColor(const EHOLResource Resource)
	{
		switch (Resource)
		{
		case EHOLResource::Food: return HOLUIStyle::Food;
		case EHOLResource::Wood: return HOLUIStyle::Wood;
		case EHOLResource::Stone: return HOLUIStyle::Stone;
		default: return HOLUIStyle::Gold;
		}
	}
}

// HALDIR-2015d (prio:335, Retours\Q-haldir-2015d-nom-sans-statut.md): 1 = a cell WITHOUT a status also keeps its name in a bounded zone (the room under the top band,
// minus the gain line), so a name of 3-4 lines that overflows the cell gets the smaller font of HALDIR-2015; 0 = as before (nothing bounded without a status).
static TAutoConsoleVariable<int32> CVarGridCellBoundNameWithoutStatus(TEXT("hol.UI.GridCell.BoundNameWithoutStatus"), 1,
	TEXT("1: the name of a grid cell without a status is bounded to the lines the cell keeps (smaller font if it wraps in more); 0: not bounded (previous behavior)."),
	ECVF_Default);

UHOLGridCell::UHOLGridCell()
{
	Style = UHOLHUDButtonStyle::StaticClass();
	SetIsFocusable(false);
}

void UHOLGridCell::BuildCostLine(UHorizontalBox* Row, const FString& Prefix, TArray<TObjectPtr<UImage>>& Markers,
	TArray<TObjectPtr<UCommonTextBlock>>& Amounts)
{
	using namespace UE::HeroesOfLiberty::UI::GridCell;

	const FLinearColor Colors[NumResources] = { HOLUIStyle::Food, HOLUIStyle::Wood, HOLUIStyle::Stone, HOLUIStyle::Gold };
	for (int32 Index = 0; Index < NumResources; ++Index)
	{
		UImage* Marker = WidgetTree->ConstructWidget<UImage>(UImage::StaticClass(), *FString::Printf(TEXT("%sMarker%d"), *Prefix, Index));
		Marker->SetColorAndOpacity(Colors[Index]);
		Marker->SetDesiredSizeOverride(FVector2D(MarkerSize, MarkerSize));
		UHorizontalBoxSlot* MarkerSlot = Row->AddChildToHorizontalBox(Marker);
		MarkerSlot->SetVerticalAlignment(VAlign_Center);
		MarkerSlot->SetPadding(FMargin(0.f, 0.f, 3.f, 0.f));
		Markers.Add(Marker);

		UCommonTextBlock* Amount = WidgetTree->ConstructWidget<UCommonTextBlock>(UCommonTextBlock::StaticClass(), *FString::Printf(TEXT("%sAmount%d"), *Prefix, Index));
		Amount->SetStyle(UHOLTextStyleHUDSmall::StaticClass());
		UHorizontalBoxSlot* AmountSlot = Row->AddChildToHorizontalBox(Amount);
		AmountSlot->SetVerticalAlignment(VAlign_Center);
		AmountSlot->SetPadding(FMargin(0.f, 0.f, 5.f, 0.f));
		Amounts.Add(Amount);
	}
}

void UHOLGridCell::NativeOnInitialized()
{
	// Runs inside UCommonButtonBase::Initialize, before it wraps the root widget into its internal button.
	if (!WidgetTree->RootWidget)
	{
		UOverlay* CellContent = WidgetTree->ConstructWidget<UOverlay>(UOverlay::StaticClass(), TEXT("Content"));
		WidgetTree->RootWidget = CellContent;

		// ARWEN-1156x (D1103, D1104): the command's icon, the cell's first layer (the key and the name are drawn over it); collapsed until SetIcon gives a texture.
		IconImage = WidgetTree->ConstructWidget<UImage>(UImage::StaticClass(), TEXT("IconImage"));
		IconImage->SetVisibility(ESlateVisibility::Collapsed);
		UOverlaySlot* IconSlot = CellContent->AddChildToOverlay(IconImage);
		IconSlot->SetHorizontalAlignment(HAlign_Fill);
		IconSlot->SetVerticalAlignment(VAlign_Fill);
		IconSlot->SetPadding(FMargin(UE::HeroesOfLiberty::UI::GridCell::IconPadding));

		Key = WidgetTree->ConstructWidget<UCommonTextBlock>(UCommonTextBlock::StaticClass(), TEXT("Key"));
		Key->SetStyle(UHOLTextStyleHUDLabel::StaticClass());
		UOverlaySlot* KeySlot = CellContent->AddChildToOverlay(Key);
		KeySlot->SetHorizontalAlignment(HAlign_Left);
		KeySlot->SetVerticalAlignment(VAlign_Top);

		// The name alone (no icon yet, no cost: the tooltip's), in the middle under the key's line. The box fills the
		// cell's width so that the name wraps on it (« Camp de » / « bûcherons »), each line centred.
		UnitBox = WidgetTree->ConstructWidget<UVerticalBox>(UVerticalBox::StaticClass(), TEXT("UnitBox"));
		UnitSlot = CellContent->AddChildToOverlay(UnitBox);
		UnitSlot->SetHorizontalAlignment(HAlign_Fill);
		UnitSlot->SetVerticalAlignment(VAlign_Center);
		UnitSlot->SetPadding(FMargin(0.f, 12.f, 0.f, 0.f));

		UnitName = WidgetTree->ConstructWidget<UCommonTextBlock>(UCommonTextBlock::StaticClass(), TEXT("UnitName"));
		UnitName->SetStyle(UHOLTextStyleHUDTiny::StaticClass());
		UnitName->SetJustification(ETextJustify::Center);
		UnitName->SetAutoWrapText(true);
		// The name sits in a box that SetStatus bounds to whole lines (clipped to its bounds: a name too long is cut at a line, not in the
		// middle of one); not bounded on a cell without a status.
		NameBox = WidgetTree->ConstructWidget<USizeBox>(USizeBox::StaticClass(), TEXT("NameBox"));
		NameBox->SetClipping(EWidgetClipping::ClipToBounds);
		NameBox->SetContent(UnitName);
		UnitBox->AddChildToVerticalBox(NameBox)->SetHorizontalAlignment(HAlign_Fill);

		// The status (Bientot): a line of its own at the bottom of the cell, outside the name's box, hidden until SetStatus gives one.
		StatusText = WidgetTree->ConstructWidget<UCommonTextBlock>(UCommonTextBlock::StaticClass(), TEXT("StatusText"));
		StatusText->SetStyle(UHOLTextStyleHUDTiny::StaticClass());
		StatusText->SetJustification(ETextJustify::Center);
		StatusText->SetVisibility(ESlateVisibility::Collapsed);
		// The status sits in a clipping box: reduced to the cell's width (NativeTick), a text still too wide is cut, never drawn on the next cell.
		StatusClip = WidgetTree->ConstructWidget<USizeBox>(USizeBox::StaticClass(), TEXT("StatusClip"));
		StatusClip->SetClipping(EWidgetClipping::ClipToBounds);
		StatusClip->SetVisibility(ESlateVisibility::HitTestInvisible);
		StatusClip->SetContent(StatusText);
		UOverlaySlot* StatusSlot = CellContent->AddChildToOverlay(StatusClip);
		StatusSlot->SetHorizontalAlignment(HAlign_Fill);
		StatusSlot->SetVerticalAlignment(VAlign_Bottom);
		StatusSlot->SetPadding(FMargin(0.f, 0.f, 0.f, UE::HeroesOfLiberty::UI::GridCell::StatusBottomPad));
	}

	// A key given before the widget was initialized (a script panel builds the cell and keys it at once, H-8).
	if (Key && !KeyText.IsEmpty())
	{
		Key->SetText(KeyText);
	}

	// D781: a trade cell's gain under the name, « +96 » then the logo of what it gives; hidden on every other cell.
	if (UnitBox && !GainLine)
	{
		using namespace UE::HeroesOfLiberty::UI::GridCell;
		GainLine = WidgetTree->ConstructWidget<UHorizontalBox>(UHorizontalBox::StaticClass(), TEXT("GainLine"));
		GainAmount = WidgetTree->ConstructWidget<UCommonTextBlock>(UCommonTextBlock::StaticClass(), TEXT("GainAmount"));
		GainAmount->SetStyle(UHOLTextStyleHUDTiny::StaticClass());
		UHorizontalBoxSlot* AmountSlot = GainLine->AddChildToHorizontalBox(GainAmount);
		AmountSlot->SetVerticalAlignment(VAlign_Center);
		AmountSlot->SetPadding(FMargin(0.f, 0.f, 3.f, 0.f));
		GainMarker = WidgetTree->ConstructWidget<UImage>(UImage::StaticClass(), TEXT("GainMarker"));
		GainMarker->SetDesiredSizeOverride(FVector2D(GainMarkerSize, GainMarkerSize));
		GainLine->AddChildToHorizontalBox(GainMarker)->SetVerticalAlignment(VAlign_Center);
		UnitBox->AddChildToVerticalBox(GainLine)->SetHorizontalAlignment(HAlign_Center);
		GainLine->SetVisibility(ESlateVisibility::Collapsed);
	}

	// The tooltip (D313), outside the cell's hierarchy: shown by Slate over the cell hovered.
	TooltipPanel = WidgetTree->ConstructWidget<UBorder>(UBorder::StaticClass(), TEXT("TooltipPanel"));
	TooltipPanel->SetBrush(FSlateRoundedBoxBrush(HOLUIStyle::HUDPanel.CopyWithNewOpacity(0.96f), 4.f, HOLUIStyle::TextMuted, 1.f));
	TooltipPanel->SetPadding(FMargin(10.f, 6.f));
	UVerticalBox* TooltipColumn = WidgetTree->ConstructWidget<UVerticalBox>(UVerticalBox::StaticClass(), TEXT("TooltipColumn"));
	TooltipPanel->SetContent(TooltipColumn);
	TooltipName = WidgetTree->ConstructWidget<UCommonTextBlock>(UCommonTextBlock::StaticClass(), TEXT("TooltipName"));
	TooltipName->SetStyle(UHOLTextStyleHUDHeading::StaticClass());
	TooltipColumn->AddChildToVerticalBox(TooltipName)->SetPadding(FMargin(0.f, 0.f, 0.f, 3.f));
	// D1104 (CELEBORN-1605i): what the command does, under its name and before its cost; wrapped so that a sentence does not widen the panel. ONE order for every cell
	// (CELEBORN-1715 then CELEBORN-1900, user's decisions 2026-12-23): name / explanation / the cell's own text (effect, reason) / cost.
	TooltipExplanation = WidgetTree->ConstructWidget<UCommonTextBlock>(UCommonTextBlock::StaticClass(), TEXT("TooltipExplanation"));
	TooltipExplanation->SetStyle(UHOLTextStyleHUD::StaticClass());
	TooltipExplanation->SetAutoWrapText(false);
	TooltipExplanation->SetWrapTextAt(TooltipExplanationWrapWidth);
	TooltipExplanation->SetVisibility(ESlateVisibility::Collapsed);
	TooltipColumn->AddChildToVerticalBox(TooltipExplanation)->SetPadding(FMargin(0.f, 0.f, 0.f, 3.f));
	// The cell's own text (a technology's effect, an order's, « Produit : ... », a reason), above the cost like the explanation, wrapped the same way.
	TooltipEffect = WidgetTree->ConstructWidget<UCommonTextBlock>(UCommonTextBlock::StaticClass(), TEXT("TooltipEffect"));
	TooltipEffect->SetStyle(UHOLTextStyleHUD::StaticClass());
	TooltipEffect->SetAutoWrapText(false);
	TooltipEffect->SetWrapTextAt(TooltipExplanationWrapWidth);
	TooltipEffect->SetVisibility(ESlateVisibility::Collapsed);
	TooltipColumn->AddChildToVerticalBox(TooltipEffect)->SetPadding(FMargin(0.f, 0.f, 0.f, 3.f));
	TooltipCostLine = WidgetTree->ConstructWidget<UHorizontalBox>(UHorizontalBox::StaticClass(), TEXT("TooltipCostLine"));
	TooltipColumn->AddChildToVerticalBox(TooltipCostLine);
	BuildCostLine(TooltipCostLine, TEXT("Tooltip"), TooltipMarkers, TooltipAmounts);

	Super::NativeOnInitialized();
	OnClicked().AddUObject(this, &UHOLGridCell::BroadcastCellClicked);
	ClearUnit();
}

void UHOLGridCell::BroadcastCellClicked()
{
	OnCellClicked.Broadcast(this);
}

void UHOLGridCell::SetKey(const FText& InKey)
{
	KeyText = InKey;
	if (Key)
	{
		Key->SetText(InKey);
	}
}

void UHOLGridCell::ShowCost(const TConstArrayView<TObjectPtr<UImage>> Markers, const TConstArrayView<TObjectPtr<UCommonTextBlock>> Amounts,
	const FHOLResources& Cost, const FHOLResources& Missing, const float Opacity)
{
	using namespace UE::HeroesOfLiberty::UI::GridCell;

	for (int32 Index = 0; Index < NumResources; ++Index)
	{
		// Only the resources it takes.
		const int32 Amount = Cost[Resources[Index]];
		const bool bMissing = Missing[Resources[Index]] > 0;
		const ESlateVisibility Shown = Amount > 0 ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed;
		if (Markers.IsValidIndex(Index) && Markers[Index])
		{
			Markers[Index]->SetVisibility(Shown);
			Markers[Index]->SetRenderOpacity(Opacity);
			// FARAMIR-2047: the resource's icon (HOLResourceIcons, the ONE source of the existence test of its texture) in place of the coloured square when the texture is
			// imported (white, not tinted), the square of before otherwise. The brush is changed only when the texture changes (the line is refreshed at every SetTooltip).
			UTexture2D* Icon = HOLResourceIcons::LoadIcon(Resources[Index]);
			if (Markers[Index]->GetBrush().GetResourceObject() != Icon)
			{
				FSlateBrush Brush;
				if (Icon)
				{
					Brush.SetResourceObject(Icon);
					Brush.ImageSize = FVector2D(CostIconSize, CostIconSize);
				}
				Markers[Index]->SetBrush(Brush);
				Markers[Index]->SetDesiredSizeOverride(FVector2D(Icon ? CostIconSize : MarkerSize, Icon ? CostIconSize : MarkerSize));
			}
			Markers[Index]->SetColorAndOpacity(Icon ? FLinearColor::White : GetResourceColor(Resources[Index]));
		}
		if (Amounts.IsValidIndex(Index) && Amounts[Index])
		{
			UCommonTextBlock* Text = Amounts[Index];
			Text->SetVisibility(Shown);
			Text->SetText(FText::AsNumber(Amount, &FNumberFormattingOptions::DefaultNoGrouping()));
			// What the stock lacks in red, whole; the rest as the cell.
			Text->SetColorAndOpacity(bMissing ? HOLUIStyle::Missing : HOLUIStyle::Text);
			Text->SetRenderOpacity(bMissing ? 1.f : Opacity);
		}
	}
}

void UHOLGridCell::SetCommand(const FText& InName, const EHOLGridCellState InState)
{
	using namespace UE::HeroesOfLiberty::UI::GridCell;

	// A command's status (SetStatus) is given after it: the cell reused for a new command shows none.
	SetStatus(FText::GetEmpty());
	// Likewise its icon (SetIcon, after this call).
	SetIcon(FString());

	// No icon yet: the name (the user's trial of J6a.5); the cost only in the tooltip.
	const FHOLGridCellFace Face = HOLCommandGrid::GetCellFace(/*bHasIcon*/ false);
	const float Opacity = InState == EHOLGridCellState::Ready ? 1.f : GreyedOpacity;
	if (UnitBox)
	{
		UnitBox->SetVisibility(ESlateVisibility::HitTestInvisible);
	}
	if (UnitName)
	{
		UnitName->SetText(Face.bName ? InName : FText::GetEmpty());
		UnitName->SetVisibility(Face.bName ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
		UnitName->SetRenderOpacity(Opacity);
		// GALADRIEL-1110: the new name is fitted at once on the last known width (NativeTick keeps it on the laid-out one).
		FitNameToWidth(FittedCellWidth);
	}
	if (GainLine)
	{
		// Only a trade cell has a gain (SetGain, after this call).
		GainLine->SetVisibility(ESlateVisibility::Collapsed);
		GainLine->SetRenderOpacity(Opacity);
	}
	if (State != InState)
	{
		// A greyed cell still takes a click (D313): enabled, its look darker.
		SetStyle(InState == EHOLGridCellState::Greyed ? UHOLHUDButtonStyleGreyed::StaticClass() : UHOLHUDButtonStyle::StaticClass());
	}
	State = InState;
	SetIsEnabled(InState != EHOLGridCellState::Disabled);
}

void UHOLGridCell::SetIcon(const FString& IconPath)
{
	using namespace UE::HeroesOfLiberty::UI::GridCell;

	// ARWEN-1156x (D1103, D1104): the texture of the command, dimmed as the name when the cell is not ready; a path that loads no texture (a type without art yet) shows none.
	// FARAMIR-1630t: a texture not imported yet (the technologies' T_Tech_<Name>) is not loaded: LoadObject would write "Failed to find object" at every drawing of the grid.
	UTexture2D* Texture = IconPath.IsEmpty() ? nullptr : FindObject<UTexture2D>(nullptr, *IconPath);
	if (!Texture && !IconPath.IsEmpty() && FPackageName::DoesPackageExist(FPackageName::ObjectPathToPackageName(IconPath)))
	{
		Texture = LoadObject<UTexture2D>(nullptr, *IconPath);
	}
	// ARWEN-1440i (D1104, RECETTE-1300 bug prio:4): a cell with an icon draws the icon, its key letter and its status; its name is in the tooltip only (a name on 2 lines,
	// "Camp de bucherons", overlapped the bottom of the icon). The name keeps its text (LockWithReason and the scenarios' DescribeContent read it); a cell without an icon draws it.
	const FHOLGridCellFace Face = HOLCommandGrid::GetCellFace(/*bHasIcon*/ IconImage && Texture);
	if (UnitName)
	{
		UnitName->SetVisibility(Face.bName ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
	}
	if (!IconImage || !Texture)
	{
		ShownIconPath.Reset();
		if (IconImage)
		{
			IconImage->SetVisibility(ESlateVisibility::Collapsed);
		}
		return;
	}
	IconImage->SetBrushFromTexture(Texture, /*bMatchSize*/ false);
	IconImage->SetRenderOpacity(State == EHOLGridCellState::Ready ? 1.f : GreyedOpacity);
	IconImage->SetVisibility(ESlateVisibility::HitTestInvisible);
	ShownIconPath = IconPath;
}

FString UHOLGridCell::GetIconPath() const
{
	return ShownIconPath;
}

bool UHOLGridCell::HasIcon() const
{
	return IconImage && !ShownIconPath.IsEmpty() && IconImage->GetVisibility() != ESlateVisibility::Collapsed;
}

void UHOLGridCell::SetGain(const FHOLTradeGain& Gain)
{
	using namespace UE::HeroesOfLiberty::UI::GridCell;

	if (!GainLine || !GainAmount || !GainMarker)
	{
		return;
	}
	GainAmount->SetText(FText::FromString(HOLCommandGrid::GetTradeGainText(Gain)));
	// GLORFINDEL-1700r: the resource's icon when its texture is imported (white, not tinted), the coloured square of before otherwise (the default brush, as built).
	// The brush is changed only when the logo's texture changes (SetGain runs at every refresh of the grid).
	UTexture2D* Icon = HOLResourceIcons::LoadIcon(Gain.Logo);
	if (GainMarker->GetBrush().GetResourceObject() != Icon)
	{
		FSlateBrush Brush;
		if (Icon)
		{
			Brush.SetResourceObject(Icon);
			Brush.ImageSize = FVector2D(GainIconSize, GainIconSize);
		}
		GainMarker->SetBrush(Brush);
	}
	GainMarker->SetColorAndOpacity(Icon ? FLinearColor::White : GetResourceColor(Gain.Logo));
	bGainIcon = Icon != nullptr;
	ShownGainLogo = Gain.Logo;
	GainLine->SetVisibility(ESlateVisibility::HitTestInvisible);
}

bool UHOLGridCell::HasGainIcon() const
{
	return bGainIcon && GainLine && GainLine->GetVisibility() != ESlateVisibility::Collapsed;
}

void UHOLGridCell::LockWithReason(const FText& InReason)
{
	const FText Shown = UnitName ? UnitName->GetText() : FText::GetEmpty();
	const FString ShownIcon = ShownIconPath;
	SetCommand(Shown, EHOLGridCellState::Disabled);
	SetIcon(ShownIcon);
	SetTooltip(Shown, FHOLResources(), FHOLResources(), InReason);
}

void UHOLGridCell::SetTooltip(const FText& InName, const FHOLResources& Cost, const FHOLResources& Missing, const FText& InEffect)
{
	using namespace UE::HeroesOfLiberty::UI::GridCell;

	if (InName.IsEmpty() || !TooltipPanel)
	{
		ShownTooltipName = FText::GetEmpty();
		ShownTooltipEffect = FText::GetEmpty();
		ShownTooltipExplanation = FText::GetEmpty();
		ShownTooltipCost = FHOLResources();
		ShownTooltipMissing = FHOLResources();
		SetToolTip(nullptr);
		return;
	}
	TooltipName->SetText(InName);
	ShowCost(TooltipMarkers, TooltipAmounts, Cost, Missing, 1.f);
	TooltipCostLine->SetVisibility(Cost == FHOLResources() ? ESlateVisibility::Collapsed : ESlateVisibility::HitTestInvisible);
	// The explanation belongs to the command shown before: the script gives the new one after this call (SetTooltipExplanation).
	ShownTooltipExplanation = FText::GetEmpty();
	ShownTooltipName = InName;
	ShownTooltipCost = Cost;
	ShownTooltipMissing = Missing;
	ShownTooltipEffect = InEffect;
	ShowTooltipTexts();
	if (GetToolTip() != TooltipPanel)
	{
		SetToolTip(TooltipPanel);
	}
}

void UHOLGridCell::SetTooltipExplanation(const FText& InExplanation)
{
	ShownTooltipExplanation = InExplanation;
	ShowTooltipTexts();
}

void UHOLGridCell::ShowTooltipTexts()
{
	if (!TooltipExplanation || !TooltipEffect)
	{
		return;
	}
	// CELEBORN-1900 (« tout au-dessus du coût »): name / explanation / the cell's text / cost for every cell, the column's order (NativeOnInitialized); a line without
	// text is not drawn (a technology, an order or an ability has no explanation: name / text / cost).
	TooltipExplanation->SetText(ShownTooltipExplanation);
	TooltipExplanation->SetVisibility(ShownTooltipExplanation.IsEmpty() ? ESlateVisibility::Collapsed : ESlateVisibility::HitTestInvisible);
	TooltipEffect->SetText(ShownTooltipEffect);
	TooltipEffect->SetVisibility(ShownTooltipEffect.IsEmpty() ? ESlateVisibility::Collapsed : ESlateVisibility::HitTestInvisible);
}

FString UHOLGridCell::DescribeTooltip() const
{
	using namespace UE::HeroesOfLiberty::UI::GridCell;

	// Joined here, at the read, from the texts SetTooltip was given: a LOCTEXT name or effect follows the current language (HALDIR-1240).
	if (ShownTooltipName.IsEmpty())
	{
		return FString();
	}
	TArray<FString> Parts = { ShownTooltipName.ToString() };
	// In the drawn order (NativeOnInitialized's column): the explanation (D1104), the cell's text, then the cost (CELEBORN-1900); lines joined by " / " so that the
	// journal stays on one line.
	if (!ShownTooltipExplanation.IsEmpty())
	{
		Parts.Add(ShownTooltipExplanation.ToString().Replace(TEXT("\n"), TEXT(" / ")));
	}
	if (!ShownTooltipEffect.IsEmpty())
	{
		Parts.Add(ShownTooltipEffect.ToString().Replace(TEXT("\n"), TEXT(" / ")));
	}
	for (int32 Index = 0; Index < NumResources; ++Index)
	{
		if (ShownTooltipCost[Resources[Index]] > 0)
		{
			Parts.Add(FString::Printf(TEXT("%s %d%s"), ResourceLetters[Index], ShownTooltipCost[Resources[Index]], ShownTooltipMissing[Resources[Index]] > 0 ? TEXT(" missing") : TEXT("")));
		}
	}
	return FString::Join(Parts, TEXT(" | "));
}

FString UHOLGridCell::DescribeContent() const
{
	using namespace UE::HeroesOfLiberty::UI::GridCell;

	// The texts the cell shows, its key apart; a trade's gain after them, its logo by the resource's word (D781).
	if (!UnitBox || UnitBox->GetVisibility() == ESlateVisibility::Collapsed)
	{
		return FString();
	}
	// ARWEN-1440i (D1104): the command's name even on a cell with an icon, where it is drawn in the tooltip only (the scenarios' pins name the command; SetCommand leaves no text
	// when the face shows no name).
	FString Content = UnitName ? UnitName->GetText().ToString() : FString();
	if (StatusText && StatusText->GetVisibility() != ESlateVisibility::Collapsed)
	{
		// The status is a line of its own under the name (the text the scripted checks read is the one the glued text gave).
		Content += TEXT("\n") + ShownStatus;
	}
	if (GainLine && GainLine->GetVisibility() != ESlateVisibility::Collapsed && GainAmount && GainMarker
		&& GainMarker->GetVisibility() != ESlateVisibility::Collapsed)
	{
		const int32 Logo = static_cast<int32>(ShownGainLogo);
		Content += FString::Printf(TEXT(" %s [%s]"), *GainAmount->GetText().ToString(), Logo >= 0 && Logo < NumResources ? ResourceWords[Logo] : TEXT("?"));
	}
	return Content;
}

void UHOLGridCell::ClearUnit()
{
	SetStatus(FText::GetEmpty());
	SetIcon(FString());
	if (UnitBox)
	{
		UnitBox->SetVisibility(ESlateVisibility::Collapsed);
	}
	if (State == EHOLGridCellState::Greyed)
	{
		SetStyle(UHOLHUDButtonStyle::StaticClass());
	}
	State = EHOLGridCellState::Disabled;
	SetIsEnabled(false);
	SetTooltip(FText::GetEmpty(), FHOLResources(), FHOLResources(), FText::GetEmpty());
}

FString UHOLGridCell::BreakStatusLines(const FString& Status)
{
	// A status of several words takes two lines at most: broken at the space nearest its middle ("Coming soon" -> "Coming" / "soon").
	// A single word, or a text already broken, is returned as it is.
	if (Status.Contains(TEXT("\n")))
	{
		return Status;
	}
	const int32 Middle = Status.Len() / 2;
	int32 Best = INDEX_NONE;
	for (int32 Index = 0; Index < Status.Len(); ++Index)
	{
		if (Status[Index] == TEXT(' ') && (Best == INDEX_NONE || FMath::Abs(Index - Middle) < FMath::Abs(Best - Middle)))
		{
			Best = Index;
		}
	}
	return Best == INDEX_NONE ? Status : Status.Left(Best) + TEXT("\n") + Status.Mid(Best + 1);
}

int32 UHOLGridCell::GetStatusLineCount() const
{
	return StatusLineCount;
}

FHOLGridCellNameZone UHOLGridCell::ComputeNameZone(const float CellSize, const float TopBand, const float LineHeight, const bool bHasStatus, const int32 StatusLines)
{
	using namespace UE::HeroesOfLiberty::UI::GridCell;

	// Without a status the cell is as before: nothing bounded, no line kept.
	FHOLGridCellNameZone Zone;
	if (!bHasStatus || LineHeight <= 0.f)
	{
		return Zone;
	}
	// The status takes its lines (one, or two for a text broken in two: D889) at the bottom; the name keeps the whole lines left under the top band, at least one.
	Zone.StatusHeight = FMath::Max(1, StatusLines) * LineHeight + StatusBottomPad;
	// GALADRIEL-1146: the cell's content sits inside the button style's padding (ContentInset on each side), so that is the room the band, the name and the status share.
	const float Room = FMath::Max(0.f, CellSize - 2.f * ContentInset - TopBand - Zone.StatusHeight);
	Zone.NameLines = FMath::Max(1, FMath::FloorToInt(Room / LineHeight));
	Zone.NameHeight = Zone.NameLines * LineHeight;
	return Zone;
}

FHOLGridCellNameZone UHOLGridCell::ComputeNameZoneWithoutStatus(const float CellSize, const float TopBand, const float LineHeight)
{
	using namespace UE::HeroesOfLiberty::UI::GridCell;

	// HALDIR-2015d: no status line to share the cell with, so the name keeps the whole room under the top band (inside the button style's padding), in whole lines.
	FHOLGridCellNameZone Zone;
	if (LineHeight <= 0.f)
	{
		return Zone;
	}
	const float Room = FMath::Max(0.f, CellSize - 2.f * ContentInset - TopBand);
	Zone.NameLines = FMath::Max(1, FMath::FloorToInt(Room / LineHeight));
	Zone.NameHeight = Zone.NameLines * LineHeight;
	return Zone;
}

void UHOLGridCell::SetStatus(const FText& InStatus)
{
	using namespace UE::HeroesOfLiberty::UI::GridCell;

	const bool bHasStatus = !InStatus.IsEmpty();
	StatusSource = InStatus;
	ShownStatus = InStatus.ToString();
	StatusLineCount = bHasStatus ? 1 : 0;
	if (StatusText)
	{
		StatusText->SetText(InStatus);
		StatusText->SetVisibility(bHasStatus ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
		StatusText->SetRenderOpacity(State == EHOLGridCellState::Ready ? 1.f : GreyedOpacity);
	}
	// D889: the break into two lines is decided on the width of the cell (FitStatusToWidth), here on the last known one; NativeTick keeps it
	// on the real width once the cell is laid out.
	FitStatusToWidth(FittedCellWidth);
	RefreshNameZone();
}

void UHOLGridCell::FitStatusToWidth(const float CellWidth)
{
	FittedCellWidth = CellWidth;
	// The localized text is re-read on every fit: a language switch changes it without a new SetStatus (the stale string put the French text back over the English one).
	if (!StatusSource.IsEmpty())
	{
		ShownStatus = StatusSource.ToString();
	}
	const bool bHasStatus = !ShownStatus.IsEmpty();
	int32 Lines = bHasStatus ? 1 : 0;
	FString Shown = ShownStatus;
	// D889: a status wider than the cell on one line ("Coming soon") is broken in two lines instead of being reduced past the readable bound;
	// measured on the font the text has NOW, against the real width of the cell (not a constant).
	if (bHasStatus && MeasureTextWidth(ShownStatus) > CellWidth - 2.f * StatusSidePad)
	{
		const FString Broken = BreakStatusLines(ShownStatus);
		if (Broken != ShownStatus)
		{
			Shown = Broken;
			Lines = 2;
		}
	}
	if (StatusText && bHasStatus && StatusText->GetText().ToString() != Shown)
	{
		StatusText->SetText(Lines == 1 && !StatusSource.IsEmpty() ? StatusSource : FText::FromString(Shown));
	}
	if (Lines != StatusLineCount)
	{
		StatusLineCount = Lines;
		RefreshNameZone();
	}
}

void UHOLGridCell::RefreshNameZone()
{
	using namespace UE::HeroesOfLiberty::UI::GridCell;

	const bool bHasStatus = !ShownStatus.IsEmpty();
	EnsureNameBaseFont();
	// The height of a name line: measured on the name's font (at its natural size, HALDIR-2015) when a renderer exists, a constant otherwise.
	float LineHeight = FallbackLineHeight;
	// HALDIR-2015d: a cell without a status is bounded too when the cvar says so (the name of the greyed V cell of the field chapel overflowed it).
	const bool bBoundBare = !bHasStatus && CVarGridCellBoundNameWithoutStatus.GetValueOnGameThread() != 0;
	if ((bHasStatus || bBoundBare) && UnitName && FSlateApplication::IsInitialized() && FSlateApplication::Get().GetRenderer())
	{
		const TSharedRef<FSlateFontMeasure> Measure = FSlateApplication::Get().GetRenderer()->GetFontMeasureService();
		const float Measured = Measure->GetMaxCharacterHeight(GetNameMeasureFont());
		LineHeight = Measured > 0.f ? Measured : FallbackLineHeight;
	}
	// GALADRIEL-1122h: the band under the key badge is the badge's real height, not the 12 px constant.
	AppliedTopBand = ComputeTopBand(MeasureKeyHeight());
	const FHOLGridCellNameZone Zone = bBoundBare ? ComputeNameZoneWithoutStatus(DefaultCellSize, AppliedTopBand, LineHeight)
		: ComputeNameZone(DefaultCellSize, AppliedTopBand, LineHeight, bHasStatus, FMath::Max(1, StatusLineCount));
	NameZoneHeight = Zone.NameHeight;
	NameZoneLines = (bHasStatus || bBoundBare) ? Zone.NameLines : 0;
	if (NameBox)
	{
		if (bHasStatus || (bBoundBare && Zone.NameLines > 0))
		{
			NameBox->SetMaxDesiredHeight(Zone.NameHeight);
		}
		else
		{
			NameBox->ClearMaxDesiredHeight();
		}
	}
	if (UnitSlot)
	{
		// The status line's room is taken from the bottom of the name's slot: the name and the gain line never reach it.
		UnitSlot->SetPadding(FMargin(0.f, AppliedTopBand, 0.f, Zone.StatusHeight));
	}
	// HALDIR-2015: the lines the zone keeps just changed (a status came, left, or took a second line): the name is fitted to them now.
	FitNameToWidth(FittedCellWidth);
}

float UHOLGridCell::ComputeTopBand(const float KeyLineHeight)
{
	return FMath::Max(NameTopBand, KeyLineHeight);
}

float UHOLGridCell::MeasureKeyHeight() const
{
	using namespace UE::HeroesOfLiberty::UI::GridCell;

	// Same measure as the name's line (RefreshNameZone): the font's tallest character, a constant without a renderer.
	if (Key && FSlateApplication::IsInitialized() && FSlateApplication::Get().GetRenderer())
	{
		const TSharedRef<FSlateFontMeasure> Measure = FSlateApplication::Get().GetRenderer()->GetFontMeasureService();
		const float Measured = Measure->GetMaxCharacterHeight(Key->GetFont());
		if (Measured > 0.f)
		{
			return Measured;
		}
	}
	return FallbackLineHeight;
}

float UHOLGridCell::GetNameTopBand() const
{
	return AppliedTopBand;
}

float UHOLGridCell::GetNameZoneHeight() const
{
	return NameZoneHeight;
}

void UHOLGridCell::MeasureNameWords(TArray<float>& OutUnitWidths, TArray<float>& OutGapsBefore) const
{
	using namespace UE::HeroesOfLiberty::UI::GridCell;

	OutUnitWidths.Reset();
	OutGapsBefore.Reset();
	if (!UnitName)
	{
		return;
	}
	// A name wraps at its spaces, and between any two characters of a word with wide ones (HALDIR-0805, ja): each break unit is measured on its own
	// (HALDIR-2015: with the gap before it, a space or nothing, to count the lines the name takes).
	TArray<FString> Units;
	TArray<bool> AfterSpace;
	SplitNameBreakUnits(UnitName->GetText().ToString(), Units, AfterSpace);
	const bool bCanMeasure = FSlateApplication::IsInitialized() && FSlateApplication::Get().GetRenderer();
	const FSlateFontInfo Font = GetNameMeasureFont();
	float SpaceWidth = 0.f;
	if (bCanMeasure)
	{
		const TSharedRef<FSlateFontMeasure> Measure = FSlateApplication::Get().GetRenderer()->GetFontMeasureService();
		SpaceWidth = static_cast<float>(Measure->Measure(TEXT(" "), Font).X);
	}
	if (SpaceWidth <= 0.f)
	{
		SpaceWidth = FallbackCharWidth;
	}
	for (int32 Index = 0; Index < Units.Num(); ++Index)
	{
		float UnitWidth = 0.f;
		if (bCanMeasure)
		{
			const TSharedRef<FSlateFontMeasure> Measure = FSlateApplication::Get().GetRenderer()->GetFontMeasureService();
			UnitWidth = static_cast<float>(Measure->Measure(Units[Index], Font).X);
		}
		if (UnitWidth <= 0.f)
		{
			for (const TCHAR Character : Units[Index])
			{
				UnitWidth += Character >= 0x2E80 ? FallbackWideCharWidth : FallbackCharWidth;
			}
		}
		OutUnitWidths.Add(UnitWidth);
		OutGapsBefore.Add(AfterSpace[Index] ? SpaceWidth : 0.f);
	}
}

float UHOLGridCell::MeasureNameWordWidth() const
{
	// GALADRIEL-1110: only the widest word of the name can be wider than the cell (« Malédiction », one word, was cut on both sides).
	TArray<float> WordWidths;
	TArray<float> Gaps;
	MeasureNameWords(WordWidths, Gaps);
	float Widest = 0.f;
	for (const float WordWidth : WordWidths)
	{
		Widest = FMath::Max(Widest, WordWidth);
	}
	return Widest;
}

void UHOLGridCell::EnsureNameBaseFont()
{
	if (!bNameBaseFontSet && UnitName)
	{
		NameBaseFont = UnitName->GetFont();
		bNameBaseFontSet = true;
	}
}

FSlateFontInfo UHOLGridCell::GetNameMeasureFont() const
{
	return bNameBaseFontSet ? NameBaseFont : (UnitName ? UnitName->GetFont() : FSlateFontInfo());
}

void UHOLGridCell::SplitNameBreakUnits(const FString& Name, TArray<FString>& OutUnits, TArray<bool>& OutAfterSpace)
{
	OutUnits.Reset();
	OutAfterSpace.Reset();
	TArray<FString> Words;
	Name.ParseIntoArrayWS(Words);
	for (const FString& Word : Words)
	{
		// Inside a word, a break is possible on either side of a wide character (the text block wraps a name without spaces between any two characters).
		FString Unit;
		bool bPreviousWide = false;
		bool bFirstOfWord = true;
		for (const TCHAR Character : Word)
		{
			const bool bWide = Character >= 0x2E80;
			if (!Unit.IsEmpty() && (bWide || bPreviousWide))
			{
				OutUnits.Add(Unit);
				OutAfterSpace.Add(bFirstOfWord && OutUnits.Num() > 1);
				bFirstOfWord = false;
				Unit.Reset();
			}
			Unit.AppendChar(Character);
			bPreviousWide = bWide;
		}
		if (!Unit.IsEmpty())
		{
			OutUnits.Add(Unit);
			OutAfterSpace.Add(bFirstOfWord && OutUnits.Num() > 1);
		}
	}
}

int32 UHOLGridCell::CountNameLines(const TArray<float>& WordWidths, const float SpaceWidth, const float AvailableWidth)
{
	TArray<float> Gaps;
	Gaps.Init(SpaceWidth, WordWidths.Num());
	return CountNameLines(WordWidths, Gaps, AvailableWidth);
}

int32 UHOLGridCell::CountNameLines(const TArray<float>& UnitWidths, const TArray<float>& GapsBefore, const float AvailableWidth)
{
	// Greedy wrap, as the text block does: a unit goes on the current line when it fits after its gap (a space, or nothing between two characters), else it starts the next one.
	int32 Lines = 0;
	float Used = 0.f;
	for (int32 Index = 0; Index < UnitWidths.Num(); ++Index)
	{
		const float UnitWidth = UnitWidths[Index];
		const float Gap = GapsBefore.IsValidIndex(Index) ? GapsBefore[Index] : 0.f;
		if (Lines == 0)
		{
			Lines = 1;
			Used = UnitWidth;
		}
		else if (Used + Gap + UnitWidth <= AvailableWidth)
		{
			Used += Gap + UnitWidth;
		}
		else
		{
			++Lines;
			Used = UnitWidth;
		}
	}
	return Lines;
}

float UHOLGridCell::ComputeNameLineFit(const TArray<float>& WordWidths, const float SpaceWidth, const float AvailableWidth, const int32 AllowedLines)
{
	TArray<float> Gaps;
	Gaps.Init(SpaceWidth, WordWidths.Num());
	return ComputeNameLineFit(WordWidths, Gaps, AvailableWidth, AllowedLines);
}

float UHOLGridCell::ComputeNameLineFit(const TArray<float>& UnitWidths, const TArray<float>& GapsBefore, const float AvailableWidth, const int32 AllowedLines)
{
	if (AllowedLines <= 0 || UnitWidths.Num() == 0)
	{
		return 1.f;
	}
	// Largest scale first, in steps of 5 %, down to the readable bound: the first one at which the name wraps in the lines kept.
	for (int32 Step = 0; ; ++Step)
	{
		const float Scale = FMath::Max(MinStatusScale, 1.f - 0.05f * Step);
		TArray<float> ScaledWidths;
		TArray<float> ScaledGaps;
		for (int32 Index = 0; Index < UnitWidths.Num(); ++Index)
		{
			ScaledWidths.Add(UnitWidths[Index] * Scale);
			ScaledGaps.Add((GapsBefore.IsValidIndex(Index) ? GapsBefore[Index] : 0.f) * Scale);
		}
		if (CountNameLines(ScaledWidths, ScaledGaps, AvailableWidth) <= AllowedLines || Scale <= MinStatusScale)
		{
			return Scale;
		}
	}
}

float UHOLGridCell::GetNameFontScale() const
{
	return AppliedNameFontScale;
}

int32 UHOLGridCell::GetNameLineCount() const
{
	TArray<float> WordWidths;
	TArray<float> Gaps;
	MeasureNameWords(WordWidths, Gaps);
	for (float& WordWidth : WordWidths)
	{
		WordWidth *= AppliedNameFontScale;
	}
	for (float& Gap : Gaps)
	{
		Gap *= AppliedNameFontScale;
	}
	return CountNameLines(WordWidths, Gaps, FittedCellWidth - 2.f * ContentInset);
}

int32 UHOLGridCell::GetNameZoneLines() const
{
	return NameZoneLines;
}

void UHOLGridCell::FitNameToWidth(const float CellWidth)
{
	using namespace UE::HeroesOfLiberty::UI::GridCell;

	FittedCellWidth = CellWidth;
	EnsureNameBaseFont();
	TArray<float> WordWidths;
	TArray<float> Gaps;
	MeasureNameWords(WordWidths, Gaps);
	float Widest = 0.f;
	for (const float WordWidth : WordWidths)
	{
		Widest = FMath::Max(Widest, WordWidth);
	}
	// HALDIR-2015: a name that wraps in more lines than its zone keeps (a greyed cell with a status keeps 2: "Chapelle de campagne" took 3 and the last was cut)
	// gets a smaller font, which wraps again (a render scale does not); the width is the cell's, minus the button style's padding on each side.
	const float FontScale = NameZoneLines > 0 ? ComputeNameLineFit(WordWidths, Gaps, CellWidth - 2.f * ContentInset, NameZoneLines) : 1.f;
	if (!FMath::IsNearlyEqual(FontScale, AppliedNameFontScale))
	{
		AppliedNameFontScale = FontScale;
		if (UnitName && bNameBaseFontSet)
		{
			FSlateFontInfo Font = NameBaseFont;
			Font.Size = NameBaseFont.Size * FontScale;
			UnitName->SetFont(Font);
		}
	}
	// Same rule and same readable bound as the status line; the name is centred, so the default pivot keeps a word wider than the box inside it.
	// The widest word is taken at the font scale just applied, so the two reductions do not add up.
	const float Scale = ComputeStatusFit(Widest * AppliedNameFontScale, CellWidth - 2.f * StatusSidePad).Scale;
	if (!FMath::IsNearlyEqual(Scale, AppliedNameScale))
	{
		AppliedNameScale = Scale;
		if (UnitName)
		{
			UnitName->SetRenderScale(FVector2D(Scale, Scale));
		}
	}
}

float UHOLGridCell::GetNameScale() const
{
	return AppliedNameScale;
}

float UHOLGridCell::MeasureStatusWidth() const
{
	using namespace UE::HeroesOfLiberty::UI::GridCell;

	if (!StatusText || StatusText->GetVisibility() == ESlateVisibility::Collapsed)
	{
		return 0.f;
	}
	return MeasureTextWidth(StatusText->GetText().ToString());
}

float UHOLGridCell::MeasureTextWidth(const FString& Text) const
{
	using namespace UE::HeroesOfLiberty::UI::GridCell;

	if (!StatusText || Text.IsEmpty())
	{
		return 0.f;
	}
	// The widest line (a status broken in two lines, D889, is as wide as its wider half).
	TArray<FString> Lines;
	Text.ParseIntoArrayLines(Lines, false);
	const bool bCanMeasure = FSlateApplication::IsInitialized() && FSlateApplication::Get().GetRenderer();
	float Widest = 0.f;
	for (const FString& Line : Lines)
	{
		float LineWidth = 0.f;
		if (bCanMeasure)
		{
			const TSharedRef<FSlateFontMeasure> Measure = FSlateApplication::Get().GetRenderer()->GetFontMeasureService();
			LineWidth = static_cast<float>(Measure->Measure(Line, StatusText->GetFont()).X);
		}
		if (LineWidth <= 0.f)
		{
			for (const TCHAR Character : Line)
			{
				LineWidth += Character >= 0x2E80 ? FallbackWideCharWidth : FallbackCharWidth;
			}
		}
		Widest = FMath::Max(Widest, LineWidth);
	}
	return Widest;
}

FHOLGridCellStatusFit UHOLGridCell::ComputeStatusFit(const float TextWidth, const float AvailableWidth)
{
	// A text that fits (or an empty one) is not reduced; a wider one shrinks to the room, never below the readable bound.
	FHOLGridCellStatusFit Fit;
	Fit.Width = TextWidth;
	if (TextWidth <= 0.f || AvailableWidth >= TextWidth)
	{
		return Fit;
	}
	Fit.Scale = FMath::Clamp(AvailableWidth / TextWidth, MinStatusScale, 1.f);
	Fit.Width = TextWidth * Fit.Scale;
	return Fit;
}

void UHOLGridCell::NativeTick(const FGeometry& MyGeometry, const float InDeltaTime)
{
	Super::NativeTick(MyGeometry, InDeltaTime);

	// GALADRIEL-1110: the name follows the real width of the cell too (the label of a cell without status, « Malédiction »).
	if (MyGeometry.GetLocalSize().X > 1.0)
	{
		FitNameToWidth(static_cast<float>(MyGeometry.GetLocalSize().X));
	}
	// Only a cell showing a status is measured; the others are not touched.
	if (!StatusText || StatusText->GetVisibility() == ESlateVisibility::Collapsed)
	{
		return;
	}
	const FVector2D LocalSize = MyGeometry.GetLocalSize();
	// D889: the break into two lines follows the real width of the cell (the cell is laid out only now), before the reduction.
	if (LocalSize.X > 1.0)
	{
		FitStatusToWidth(static_cast<float>(LocalSize.X));
	}
	const float Available = static_cast<float>(LocalSize.X) - 2.f * StatusSidePad;
	const float Scale = ComputeStatusFit(MeasureStatusWidth(), Available).Scale;
	if (!FMath::IsNearlyEqual(Scale, AppliedStatusScale))
	{
		AppliedStatusScale = Scale;
		StatusText->SetRenderScale(FVector2D(Scale, Scale));
	}
}