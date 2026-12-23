#pragma once

#include "CoreMinimal.h"
#include "CommonButtonBase.h"
#include "Fonts/SlateFontInfo.h"
#include "Match/HOLResources.h"
#include "HOLGridCell.generated.h"

class UBorder;
class UCommonTextBlock;
class UHorizontalBox;
class UImage;
class UOverlaySlot;
class USizeBox;
class UVerticalBox;
struct FHOLTradeGain;
class UHOLGridCell;

/**
 * The zone of a cell's face (GALADRIEL-1122g): a status line of its own at the bottom of the cell (Bientot, always visible) and,
 * above it, the zone of the name bounded to whole lines, so that a name of 3 to 4 lines no longer pushes the status out of the cell.
 */
struct FHOLGridCellNameZone
{
	/** Height of the name's zone, a whole number of lines; 0: not bounded (a cell without a status). */
	float NameHeight = 0.f;
	/** The lines of the name that fit in that zone (at least 1); 0 without a status. */
	int32 NameLines = 0;
	/** Height kept at the bottom of the cell for the status line; 0 without a status. */
	float StatusHeight = 0.f;
};

/** The status line's text once reduced to fit a width (GALADRIEL-1122h): Scale in [MinStatusScale, 1], Width the text's width after it. */
struct FHOLGridCellStatusFit
{
	float Scale = 1.f;
	float Width = 0.f;
};

/** How a cell of the grid takes a click. */
UENUM(BlueprintType)
enum class EHOLGridCellState : uint8
{
	/** Clickable, its command goes through. */
	Ready,
	/**
	 * Clickable but dimmed (D313), the resources missing in red in its tooltip: the click does nothing but say why (« Pas
	 * assez de bois »).
	 */
	Greyed,
	/** Not clickable. */
	Disabled,
};

/** A cell's click, for the script (HUD H-8: the age panels' cells are built by the script). */
DECLARE_DYNAMIC_MULTICAST_DELEGATE_OneParam(FHOLGridCellClickedEvent, UHOLGridCell*, Cell);

/**
 * A cell of the command grid (D30, J3): a square with its key in the top left corner and, when it has a command (a unit
 * produced, a building placed, J6a.5, or a site cancelled), its icon, or its name while there is none (the user's trial
 * of J6a.5: no cost on the cell, HOLCommandGrid::GetCellFace). Hovered, a tooltip: name, cost (only the resources it
 * takes, each after the resource's marker; what the stock lacks in red), effect (D313). An empty cell is a plain dark
 * square, greyed. Never takes the keyboard focus: the grid's keys belong to the game (IMC_Game).
 * Built in code when no Blueprint gives it a layout (D242).
 */
UCLASS()
class HEROESOFLIBERTYUI_API UHOLGridCell : public UCommonButtonBase
{
	GENERATED_BODY()

public:
	UHOLGridCell();

	/** Broadcast by the button's click (HUD H-8): the script's age panels listen to it. */
	UPROPERTY(BlueprintAssignable, Category = "HeroesOfLiberty|UI")
	FHOLGridCellClickedEvent OnCellClicked;

	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|UI")
	void SetKey(const FText& InKey);
	/** Shows a command: its name (no icon yet), dimmed when greyed; its cost is the tooltip's. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|UI")
	void SetCommand(const FText& InName, EHOLGridCellState InState);
	/**
	 * ARWEN-1156x (D1103, D1104): the icon of the command, under its key letter and its status. ARWEN-1440i (D1104): with an icon the name is no longer drawn in the cell (it is in
	 * the tooltip; DescribeContent still gives it); without one, the name is drawn as before. IconPath is the texture's object path; empty, or a path that loads no texture: no icon.
	 * SetCommand and ClearUnit drop it: set it after SetCommand.
	 */
	void SetIcon(const FString& IconPath);
	/** The icon path now shown (empty: none), for the checks. */
	FString GetIconPath() const;
	/** True while a texture is on the cell, for the checks. */
	bool HasIcon() const;
	/**
	 * D781 (a Market's trade cell): under the name set by SetCommand (which hides it), « +X » then the logo of what the trade
	 * gives (the resource's icon, HOLResourceIcons, or its coloured square while the texture is not imported), dimmed as the name.
	 */
	void SetGain(const FHOLTradeGain& Gain);
	/** GLORFINDEL-1700r: true while the gain's logo is the resource's icon (HOLResourceIcons), false while it is the coloured square; for the checks. */
	bool HasGainIcon() const;
	/**
	 * Its tooltip (D313): the name, the cost line (or what a cancel gives back; Missing holds, for each resource, more
	 * than 0 where the stock does not cover the cost, shown in red) and what it gives; an empty name: none.
	 */
	void SetTooltip(const FText& InName, const FHOLResources& Cost, const FHOLResources& Missing, const FText& InEffect);
	/**
	 * D1104 (CELEBORN-1605i, prio:5 step 4): the tooltip's EXPLANATION line, right under the name and before the cost line: what the command does for the player
	 * (the script's HOLCommandExplanation gives it, from the game's tables: Script/UI/HOLCommandExplanation.as). SetTooltip clears it (a cell is reused for the next
	 * command), so it is given after SetTooltip / ApplyGridCell / LockWithReason; empty: no line. Without a tooltip (empty name) it is kept and not shown.
	 * CELEBORN-1715 (user's decision 2026-12-23, « sous le nom partout »): every tooltip reads name / explanation / cost. Without an explanation (a technology, an order, an
	 * ability: the script gives none), SetTooltip's effect text IS what the command does and takes the place under the name; with one, the effect line stays under the cost.
	 */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|UI")
	void SetTooltipExplanation(const FText& InExplanation);
	/** What SetTooltipExplanation was given (empty: none), for the script's tests. */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|UI")
	FText GetTooltipExplanation() const { return ShownTooltipExplanation; }
	/** The wrap width (px) of the explanation line: a long sentence goes on several lines instead of widening the tooltip. */
	static constexpr float TooltipExplanationWrapWidth = 320.f;
	/** D934 (ARWEN-1128e): the cell as it is shown now (its name stays), made DISABLED (dark, not clickable) with a tooltip: that name and the reason, no cost line. For the script: SetTooltip takes FHOLResources. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|UI")
	void LockWithReason(const FText& InReason);
	/** Shows the key only, greyed. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|UI")
	void ClearUnit();

	/**
	 * A status under the name (Bientot, the technologies without an effect, D601): a line of its own at the bottom of the cell,
	 * the name's zone bounded above it. Empty: none, the name is not bounded. SetCommand clears it: set it after SetCommand.
	 */
	void SetStatus(const FText& InStatus);
	/** The height the name's zone is bounded to while a status is shown (0: not bounded), for the checks. */
	float GetNameZoneHeight() const;
	/**
	 * The zone of the name and of the status in a square cell of side CellSize: TopBand is the band under the key's line, LineHeight the
	 * height of a text line. With a status: the status line takes one line at the bottom, the name keeps the whole lines left (at least 1).
	 * Without: nothing is bounded, the cell is as before.
	 */
	static FHOLGridCellNameZone ComputeNameZone(float CellSize, float TopBand, float LineHeight, bool bHasStatus, int32 StatusLines = 1);
	/**
	 * HALDIR-2015d: the zone of the name of a cell WITHOUT a status (cvar hol.UI.GridCell.BoundNameWithoutStatus): all the room under the top band, in whole lines
	 * (at least 1), no status height. A zero or negative LineHeight leaves it unbounded.
	 */
	static FHOLGridCellNameZone ComputeNameZoneWithoutStatus(float CellSize, float TopBand, float LineHeight);
	/** D889: Status broken in two lines at the space nearest its middle ("Coming soon" -> "Coming\nsoon"); a single word or a text with a line break is returned as it is. */
	static FString BreakStatusLines(const FString& Status);
	/** The lines the status takes in the cell (0: no status, 1, or 2 when a status wider than the cell was broken, D889), for the checks. */
	int32 GetStatusLineCount() const;

	/** The side of a cell of the grid (the script's size box, HOLCommandGridPanel.as CellSize, and HOLGameScreen.cpp CellSize). */
	static constexpr float DefaultCellSize = 76.f;
	/** GALADRIEL-1146: the padding of the button style (UHOLHUDButtonStyle::ButtonPadding, 4 px) around the cell's content; ComputeNameZone shares the cell minus 2 x this between band, name and status (GridCell.ContentInset test reads the real style). */
	static constexpr float ContentInset = 4.f;
	/** The band under the key's line, above the name. */
	static constexpr float NameTopBand = 12.f;
	/**
	 * GALADRIEL-1122h: the band the name keeps under the key's badge: the badge's real line height (MeasureKeyHeight), never less than
	 * NameTopBand. The 12 px constant alone was shorter than the badge, which then overlapped the name's first line (WCloche, Wallebarde).
	 */
	static float ComputeTopBand(float KeyLineHeight);
	/** GALADRIEL-1122h: the height of the key badge's line, measured on its font like the name's line; a constant when it cannot be measured. */
	float MeasureKeyHeight() const;
	/** GALADRIEL-1122h: the top band the name's zone and the name's slot use now (RefreshNameZone), for the checks. */
	float GetNameTopBand() const;
	/** The room left on each side of the status line's text in the cell. */
	static constexpr float StatusSidePad = 2.f;
	/** The status line's smallest scale (the text stays readable); a narrower cell cuts it (the scale box clips). */
	static constexpr float MinStatusScale = 0.6f;
	/** The width of the status line's text at its natural size, in Slate units (0: no status); estimated when there is no renderer. */
	float MeasureStatusWidth() const;
	/** The width of Text (its widest line) on the status line's font at its natural size (0: empty); estimated when there is no renderer. */
	float MeasureTextWidth(const FString& Text) const;
	/**
	 * D889: decides the status' line count on the REAL width of the cell (not a constant): a status wider than CellWidth - 2 * StatusSidePad on one
	 * line is broken in two (BreakStatusLines), else it keeps one. Called by SetStatus (last known width) and by NativeTick (laid out width).
	 */
	void FitStatusToWidth(float CellWidth);
	/** The name's zone and the room taken at the bottom for the status' lines (one or two), from the status shown and its line count. */
	void RefreshNameZone();
	/** GALADRIEL-1110: the width of the widest WORD of the name (a single word cannot wrap, so it decides whether the name is cut), on the name's font; 0: no name. Estimated without a renderer. */
	float MeasureNameWordWidth() const;
	/**
	 * HALDIR-2015: the width of each break unit of the name (SplitNameBreakUnits: a word, or a character of a word with wide ones, HALDIR-0805) and the gap before it
	 * (a space's width after a space, 0 between two characters), on the name's font at its natural size (estimated without a renderer).
	 */
	void MeasureNameWords(TArray<float>& OutUnitWidths, TArray<float>& OutGapsBefore) const;
	/** HALDIR-2015: remembers the name's font as the layout gave it, before FitNameToWidth reduces it; measures use that font so a reduction never feeds back. */
	void EnsureNameBaseFont();
	/** HALDIR-2015: the name's font at its natural size (the remembered one once EnsureNameBaseFont has run). */
	FSlateFontInfo GetNameMeasureFont() const;
	/** GALADRIEL-1110: reduces the name to the cell's width when its widest word is wider than CellWidth - 2 * StatusSidePad (ComputeStatusFit, same bound as the status); a name that fits keeps scale 1. */
	void FitNameToWidth(float CellWidth);
	/** The scale applied to the name by FitNameToWidth (1: not reduced), for the checks. */
	float GetNameScale() const;
	/**
	 * HALDIR-2015 (fieldchapel_cell, "Chapelle de campagne" cut on 3 lines): the lines a name made of words of WordWidths (separated by SpaceWidth) takes when
	 * wrapped at its spaces in AvailableWidth; a word wider than the width takes a line of its own; 0 for no word.
	 */
	static int32 CountNameLines(const TArray<float>& WordWidths, float SpaceWidth, float AvailableWidth);
	/**
	 * HALDIR-0805: same wrap with the gap BEFORE each unit given (the first unit's gap is ignored): SpaceWidth between two words, 0 between two characters of a
	 * name without spaces (Japanese), which the text block breaks between any two characters. Units and gaps come from SplitNameBreakUnits.
	 */
	static int32 CountNameLines(const TArray<float>& UnitWidths, const TArray<float>& GapsBefore, float AvailableWidth);
	/**
	 * HALDIR-0805: the break units of a name: its words (split at the spaces), each word with a wide character (>= 0x2E80, CJK) further split between its characters
	 * (a Latin run stays one unit). OutAfterSpace[i] is true when a space precedes unit i (the first unit never has one), false when it is joined to the unit before.
	 */
	static void SplitNameBreakUnits(const FString& Name, TArray<FString>& OutUnits, TArray<bool>& OutAfterSpace);
	/**
	 * HALDIR-2015: the font scale in [MinStatusScale, 1] (largest first, steps of 5 %) at which the name wraps in at most AllowedLines in AvailableWidth;
	 * 1 when it already does (or AllowedLines is 0: not bounded), MinStatusScale when even that is not enough (the name is then cut, as the status is).
	 */
	static float ComputeNameLineFit(const TArray<float>& WordWidths, float SpaceWidth, float AvailableWidth, int32 AllowedLines);
	/** HALDIR-0805: ComputeNameLineFit with the gap before each unit given (see CountNameLines). */
	static float ComputeNameLineFit(const TArray<float>& UnitWidths, const TArray<float>& GapsBefore, float AvailableWidth, int32 AllowedLines);
	/** HALDIR-2015: the font scale FitNameToWidth applied to the name so that it wraps in the lines its zone keeps (1: not reduced), for the checks. */
	float GetNameFontScale() const;
	/** HALDIR-2015: the lines the name takes now (at its font scale, in the cell's width minus the padding), 0 without a name; for the checks. */
	int32 GetNameLineCount() const;
	/** HALDIR-2015: the lines the name's zone keeps (ComputeNameZone), 0 when the zone is not bounded (no status); for the checks. */
	int32 GetNameZoneLines() const;
	/**
	 * The reduction of the status line so that its text fits in AvailableWidth (a cell at 1280x720 is about 51 px wide, "Coming soon" is wider):
	 * Scale is 1 when it fits, else AvailableWidth / TextWidth bounded below by MinStatusScale; Width is the text's width once reduced.
	 */
	static FHOLGridCellStatusFit ComputeStatusFit(float TextWidth, float AvailableWidth);

	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|UI")
	EHOLGridCellState GetState() const { return State; }
	/** What the tooltip says in its drawn order, for the scripted checks (hol.HUD.Report): with an explanation "Maison | Augmente ... | W 50 | +10 population" (D1104); without one, the
	 * effect text under the name (CELEBORN-1715): "Attaque de melee I | +1 attaque | F 100 | G 50". */
	FString DescribeTooltip() const;
	/**
	 * "Maison": the command's name (empty: nothing), for the scripted checks (hol.HUD.Report); drawn in the cell without an icon, in the tooltip only with one (D1104,
	 * ARWEN-1440i); its status after it; a gain shown (D781) follows it with its logo's resource: "Bois +96 [Wood]".
	 */
	FString DescribeContent() const;

protected:
	virtual void NativeOnInitialized() override;
	/** Fits the status line's text to the cell's width (ComputeStatusFit): the cell's width is known only once laid out. */
	virtual void NativeTick(const FGeometry& MyGeometry, float InDeltaTime) override;

	UPROPERTY(meta = (BindWidgetOptional))
	TObjectPtr<UCommonTextBlock> Key;

	/** The name (the icon to come), dimmed when the cell is greyed. */
	UPROPERTY(meta = (BindWidgetOptional))
	TObjectPtr<UVerticalBox> UnitBox;

	UPROPERTY(meta = (BindWidgetOptional))
	TObjectPtr<UCommonTextBlock> UnitName;

private:
	/** Fills a cost line: a marker and an amount for each resource Cost takes, the missing ones in red. */
	static void ShowCost(TConstArrayView<TObjectPtr<UImage>> Markers, TConstArrayView<TObjectPtr<UCommonTextBlock>> Amounts, const FHOLResources& Cost,
		const FHOLResources& Missing, float Opacity);
	/** Builds a cost line in Row (Food, Wood, Stone, Gold) into Markers and Amounts. */
	void BuildCostLine(UHorizontalBox* Row, const FString& Prefix, TArray<TObjectPtr<UImage>>& Markers, TArray<TObjectPtr<UCommonTextBlock>>& Amounts);
	/** CELEBORN-1715: draws the line under the name (the explanation, else the effect text) and the line under the cost (the effect, only when an explanation is there). */
	void ShowTooltipTexts();

	/** The tooltip (D313): a HUD panel with the name, the cost line and the effect. */
	UPROPERTY(Transient)
	TObjectPtr<UBorder> TooltipPanel;

	UPROPERTY(Transient)
	TObjectPtr<UCommonTextBlock> TooltipName;

	/** D1104 (CELEBORN-1605i): the explanation line under the name (SetTooltipExplanation). */
	UPROPERTY(Transient)
	TObjectPtr<UCommonTextBlock> TooltipExplanation;

	UPROPERTY(Transient)
	TObjectPtr<UHorizontalBox> TooltipCostLine;

	/** Marker and amount of each resource on the tooltip's cost line, in the order Food, Wood, Stone, Gold. */
	UPROPERTY(Transient)
	TArray<TObjectPtr<UImage>> TooltipMarkers;

	UPROPERTY(Transient)
	TArray<TObjectPtr<UCommonTextBlock>> TooltipAmounts;

	UPROPERTY(Transient)
	TObjectPtr<UCommonTextBlock> TooltipEffect;

	/** D781: the gain line under the name of a trade cell, « +X » then the marker of the resource received. */
	UPROPERTY(Transient)
	TObjectPtr<UHorizontalBox> GainLine;

	UPROPERTY(Transient)
	TObjectPtr<UCommonTextBlock> GainAmount;

	UPROPERTY(Transient)
	TObjectPtr<UImage> GainMarker;

	/** ARWEN-1156x: the command's icon, the first layer of the cell (behind the key and the name), collapsed while there is none; ShownIconPath is the path whose texture it shows. */
	UPROPERTY(Transient)
	TObjectPtr<UImage> IconImage;

	FString ShownIconPath;

	/** The name's box (bounded to whole lines while a status is shown), the name's slot of the cell and the status line. */
	UPROPERTY(Transient)
	TObjectPtr<USizeBox> NameBox;

	UPROPERTY(Transient)
	TObjectPtr<UOverlaySlot> UnitSlot;

	UPROPERTY(Transient)
	TObjectPtr<UCommonTextBlock> StatusText;

	/** The status line's clipping box (the text, reduced to the cell's width, never spills onto the next cell) and the scale applied to the text. */
	UPROPERTY(Transient)
	TObjectPtr<USizeBox> StatusClip;

	float AppliedStatusScale = 1.f;
	/** GALADRIEL-1110: the scale the name is shown at (FitNameToWidth). */
	float AppliedNameScale = 1.f;
	/** HALDIR-2015: the font scale the name is shown at so that it wraps in NameZoneLines lines (FitNameToWidth), the lines its zone keeps, and the font as the layout gave it. */
	float AppliedNameFontScale = 1.f;
	int32 NameZoneLines = 0;
	FSlateFontInfo NameBaseFont;
	bool bNameBaseFontSet = false;
	/** The cell's width the status was last fitted to (D889): the default size until the cell is laid out. */
	float FittedCellWidth = DefaultCellSize;

	/** The status as given (the text the checks read; StatusText holds it broken in two lines when it is wider than the cell, D889) and its line count. */
	/** D889 fix (GALADRIEL-1123k): the status as the FText it was given, so the shown text follows a language switch (ShownStatus is re-read from it each fit). */
	FText StatusSource;
	FString ShownStatus;
	int32 StatusLineCount = 0;

	/** The height the name's zone is bounded to (GetNameZoneHeight); 0: not bounded. */
	float NameZoneHeight = 0.f;
	/** GALADRIEL-1122h: the band under the key badge applied by RefreshNameZone (GetNameTopBand). */
	float AppliedTopBand = NameTopBand;

	/** The button's native click, broadcast as OnCellClicked. */
	void BroadcastCellClicked();

	EHOLGridCellState State = EHOLGridCellState::Disabled;
	/** What SetTooltip was given (HALDIR-1240, prio:335): DescribeTooltip joins them at the read, so the journal follows hol.UI.Language (a joined string was frozen in the language of SetTooltip). Empty name: no tooltip. */
	FText ShownTooltipName;
	FHOLResources ShownTooltipCost;
	FHOLResources ShownTooltipMissing;
	FText ShownTooltipEffect;
	/** What SetTooltipExplanation was given (CELEBORN-1605i): DescribeTooltip puts it after the name. */
	FText ShownTooltipExplanation;
	/** The key last given by SetKey: kept so that one given before NativeOnInitialized built the text block is shown. */
	FText KeyText;
	/** The resource of the gain's logo, while the gain line is shown (DescribeContent). */
	EHOLResource ShownGainLogo = EHOLResource::Gold;
	/** GLORFINDEL-1700r: the gain's logo is the resource's icon (SetGain found its texture), not the coloured square. */
	bool bGainIcon = false;
};
