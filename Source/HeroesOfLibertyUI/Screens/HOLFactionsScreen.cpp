#include "Screens/HOLFactionsScreen.h"

#include "Blueprint/WidgetTree.h"
#include "CommonTextBlock.h"
#include "Components/VerticalBox.h"
#include "HeroesOfLibertyUILog.h"
#include "Screens/HOLGameMenuScreen.h"
#include "Style/HOLUIStyles.h"
#include "UObject/UObjectIterator.h"
#include "Widgets/HOLButton.h"
#include "Widgets/HOLRootLayout.h"

UHOLFactionsScreen* UHOLFactionsScreen::Open(APlayerController* PlayerController, const FName FactionKey)
{
	UHOLRootLayout* Layout = UHOLRootLayout::Get(PlayerController);
	if (!Layout)
	{
		return nullptr;
	}
	UHOLFactionsScreen* Screen = Cast<UHOLFactionsScreen>(Layout->GetActiveMenu());
	if (!Screen)
	{
		const TSubclassOf<UHOLFactionsScreen> ScriptClass = FindScriptClass();
		if (!ScriptClass)
		{
			UE_LOG(LogHOLUI, Warning, TEXT("Factions: no script class (Script/UI/HOLFactionsScreen.as)"));
			return nullptr;
		}
		Screen = Cast<UHOLFactionsScreen>(Layout->PushMenu(ScriptClass));
	}
	if (Screen)
	{
		Screen->BP_ShowFaction(FactionKey);
	}
	return Screen;
}

UHOLFactionsScreen* UHOLFactionsScreen::OpenFactions(APlayerController* PlayerController, const FName FactionKey)
{
	return Open(PlayerController, FactionKey);
}

TSubclassOf<UHOLFactionsScreen> UHOLFactionsScreen::FindScriptClass()
{
	// Angelscript's hot reload keeps the older classes, flagged CLASS_NewerVersionExists.
	for (TObjectIterator<UClass> It; It; ++It)
	{
		if (*It != StaticClass() && It->IsChildOf(StaticClass()) && !It->HasAnyClassFlags(CLASS_Abstract | CLASS_NewerVersionExists | CLASS_Deprecated))
		{
			return *It;
		}
	}
	return nullptr;
}

UVerticalBox* UHOLFactionsScreen::MakeFactionsColumn()
{
	return MakeDialogColumn();
}

UCommonTextBlock* UHOLFactionsScreen::MakeFactionsText(const FName Name, const FText& Text, const int32 Style, const float WrapWidth)
{
	UCommonTextBlock* Block = WidgetTree->ConstructWidget<UCommonTextBlock>(UCommonTextBlock::StaticClass(), Name);
	switch (Style)
	{
	case 0: Block->SetStyle(UHOLTextStyleHeading::StaticClass()); break;
	case 2: Block->SetStyle(UHOLTextStyleNote::StaticClass()); break;
	case 3: Block->SetStyle(UHOLTextStyleTitle::StaticClass()); break;
	default: Block->SetStyle(UHOLTextStyleBody::StaticClass()); break;
	}
	Block->SetText(Text);
	Block->SetJustification(ETextJustify::Left);
	if (WrapWidth > 0.f)
	{
		Block->SetAutoWrapText(false);
		Block->SetWrapTextAt(WrapWidth);
	}
	return Block;
}

UHOLButton* UHOLFactionsScreen::MakeFactionsButton(const FName Name, const FText& Label)
{
	UHOLButton* Button = WidgetTree->ConstructWidget<UHOLButton>(UHOLButton::StaticClass(), Name);
	Button->SetLabel(Label);
	return Button;
}

void UHOLFactionsScreen::FactionsLog(const FString& Line)
{
	UE_LOG(LogHOLUI, Display, TEXT("%s"), *Line);
}

void UHOLFactionsScreen::CloseFactions()
{
	if (IsActivated())
	{
		DeactivateWidget();
		UE_LOG(LogHOLUI, Display, TEXT("Factions screen: closed"));
	}
}

void UHOLFactionsScreen::BuildLayout()
{
	BP_BuildFactions();
}

void UHOLFactionsScreen::NativeOnActivated()
{
	Super::NativeOnActivated();
	const UHOLRootLayout* Layout = UHOLRootLayout::Get(GetOwningPlayer());
	bOverMatch = Layout && Layout->IsOverMatch();
	if (bOverMatch)
	{
		UHOLGameMenuScreen::SetMatchMenuInput(GetOwningPlayer(), true, this);
	}
	UE_LOG(LogHOLUI, Display, TEXT("Factions screen: opened%s"), bOverMatch ? TEXT(" over the match") : TEXT(""));
}

void UHOLFactionsScreen::NativeOnDeactivated()
{
	if (bOverMatch)
	{
		UHOLGameMenuScreen::SetMatchMenuInput(GetOwningPlayer(), false, this);
	}
	Super::NativeOnDeactivated();
}

bool UHOLFactionsScreen::NativeOnHandleBackAction()
{
	CloseFactions();
	return true;
}

UWidget* UHOLFactionsScreen::NativeGetDesiredFocusTarget() const
{
	return FocusTarget;
}
