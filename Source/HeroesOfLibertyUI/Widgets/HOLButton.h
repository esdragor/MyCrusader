#pragma once

#include "CoreMinimal.h"
#include "CommonButtonBase.h"
#include "HOLButton.generated.h"

class UCommonTextBlock;

/**
 * Menu button: a label in the menu button style. Built in code when no Blueprint gives it a layout (D242).
 */
UCLASS()
class HEROESOFLIBERTYUI_API UHOLButton : public UCommonButtonBase
{
	GENERATED_BODY()

public:
	UHOLButton();

	void SetLabel(const FText& InLabel);

	/**
	 * A button of a row where one choice is shown (a tab, a series of the statistics' timeline; prio:125, as the Factions page's
	 * prio:123): selectable but NOT toggleable, interactable when selected. On a click CommonUI's UCommonButtonBase::HandleButtonClicked
	 * first runs OnClicked (the screen selects the clicked one), then toggles the selection itself (SetIsSelected(!bSelected)):
	 * toggleable, the clicked button was deselected again and nothing stayed highlighted. Interactable when selected, the shown
	 * one still takes the hover, the focus and a click. Clear it with SetChoiceShown(false).
	 */
	void MakeChoiceButton();

	/** Highlights a choice button (true) or clears it (false): ClearSelection, since a button that is not toggleable ignores SetIsSelected(false). */
	void SetChoiceShown(bool bShown);

protected:
	virtual void NativeOnInitialized() override;
	virtual void NativeOnCurrentTextStyleChanged() override;

	UPROPERTY(meta = (BindWidgetOptional))
	TObjectPtr<UCommonTextBlock> Label;
};
