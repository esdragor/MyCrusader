#pragma once

#include "CoreMinimal.h"
#include "Screens/HOLScreen.h"
#include "HOLFactionsScreen.generated.h"

class APlayerController;
class UCommonTextBlock;
class UHOLButton;
class UVerticalBox;

/**
 * The Factions page (D1062), as Age of Empires IV's civilisations page: the playable factions listed on the left, the chosen one's sheet
 * on the right with its tabs Présentation / Unités / Bâtiments / Technologies. Opened from the title screen (« Factions »), from the New
 * game screen (the « i » beside a faction list, on that faction) and from the in-game menu (« Factions », on the player's own faction);
 * « Retour » or Back closes it. Its tree, texts and clicks are written in script (a class deriving from this one, FindScriptClass:
 * Script/UI/HOLFactionsScreen.as; the sheet's content: Script/UI/HOLFactionInfoRules.as); this base keeps what the script cannot reach:
 * the opening (the root layout), the input of a screen over the match and the widget helpers.
 */
UCLASS(Abstract, Blueprintable)
class HEROESOFLIBERTYUI_API UHOLFactionsScreen : public UHOLScreen
{
	GENERATED_BODY()

public:
	/** Opens the page over the menu or the match of the given player, on the faction of key FactionKey (Dawn, Legions...; None: the first listed); the one already open is reused. Null without a layout or a script class. */
	static UHOLFactionsScreen* Open(APlayerController* PlayerController, FName FactionKey);

	/** Open for the script (the title screen's, the New game screen's and the in-game menu's buttons). */
	UFUNCTION(BlueprintCallable, Category = "HOL|Factions")
	static UHOLFactionsScreen* OpenFactions(APlayerController* PlayerController, FName FactionKey);

	/** The script's page (the newest class deriving from this one); null: none. */
	UFUNCTION(BlueprintPure, Category = "HOL|Factions")
	static TSubclassOf<UHOLFactionsScreen> FindScriptClass();

	/** UHOLScreen::MakeDialogColumn for the script (the panel over a veil, centred). */
	UFUNCTION(BlueprintCallable, Category = "HOL|Factions")
	UVerticalBox* MakeFactionsColumn();

	/** A text block, not added anywhere: Style 0 heading, 1 body, 2 note, 3 title; WrapWidth > 0 wraps the text at that width; left-justified. */
	UFUNCTION(BlueprintCallable, Category = "HOL|Factions")
	UCommonTextBlock* MakeFactionsText(FName Name, const FText& Text, int32 Style, float WrapWidth);

	/** A menu button with its label, not added anywhere; its clicks: OnButtonBaseClicked. */
	UFUNCTION(BlueprintCallable, Category = "HOL|Factions")
	UHOLButton* MakeFactionsButton(FName Name, const FText& Label);

	/** A line of LogHOLUI (Display), read by the tests and scenarios (« Factions screen: ... »). */
	UFUNCTION(BlueprintCallable, Category = "HOL|Factions")
	static void FactionsLog(const FString& Line);

	/** Closes the page (« Retour », Back). */
	UFUNCTION(BlueprintCallable, Category = "HOL|Factions")
	void CloseFactions();

	/** The widget focused on activation, set by the script (the selected faction's button). */
	UPROPERTY(BlueprintReadWrite, Category = "HOL|Factions")
	TObjectPtr<UWidget> FocusTarget;

protected:
	virtual void BuildLayout() override;
	virtual void NativeOnActivated() override;
	virtual void NativeOnDeactivated() override;
	virtual bool NativeOnHandleBackAction() override;
	virtual UWidget* NativeGetDesiredFocusTarget() const override;

	/** The script builds the page (in place of BuildLayout). */
	UFUNCTION(BlueprintImplementableEvent, Category = "HOL|Factions")
	void BP_BuildFactions();

	/** The script shows the sheet of the faction of key FactionKey (None: the first listed), on its first tab; called by Open. */
	UFUNCTION(BlueprintImplementableEvent, Category = "HOL|Factions")
	void BP_ShowFaction(FName FactionKey);

private:
	/** Opened over a match: the input of the match's screens (UHOLGameMenuScreen::SetMatchMenuInput) while it is open. */
	bool bOverMatch = false;
};
