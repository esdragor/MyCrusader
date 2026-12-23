#include "HUD/HOLHeroLevelAlert.h"
#include "Internationalization/Internationalization.h"
#include "Internationalization/Culture.h"
#include "Kismet/KismetInternationalizationLibrary.h"
#include "Match/HOLFactionRules.h"
#include "Misc/AutomationTest.h"

#if WITH_DEV_AUTOMATION_TESTS

// CELEBORN-1925 (L11): the level alert of a hero is named for his faction, the name computed by the code from the faction table
// (Factions.csv `Hero` role: Dawn -> Hero, Legions -> DamnedLord) and the UI's names, in the player's language (French source here).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLHeroLevelAlertNamesTheHeroTest, "HeroesOfLiberty.UI.HeroLevelAlert.NamesTheHero",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLHeroLevelAlertNamesTheHeroTest::RunTest(const FString& Parameters)
{
	const FString Previous = FInternationalization::Get().GetCurrentLanguage()->GetName();
	UKismetInternationalizationLibrary::SetCurrentLanguage(TEXT("fr"), /*SaveToConfig*/ false);

	const auto Lines = [](const FName FactionKey, const int32 OldLevel, const int32 NewLevel)
	{
		TArray<FString> Out;
		for (const FHOLForumMessage& Message : HOLHeroLevelAlert::GetMessages(FactionKey, OldLevel, NewLevel))
		{
			Out.Add(Message.Shown);
		}
		return FString::Join(Out, TEXT(" | "));
	};
	const FName Legions(TEXT("Legions"));
	const FName Dawn(TEXT("Dawn"));
	TestEqual(TEXT("the Dawn's hero: the Paladin-Commander"), Lines(Dawn, 1, 2), FString(TEXT("Hero message: Paladin-Commandant : niveau 2")));
	TestEqual(TEXT("no faction: the Dawn's hero"), Lines(NAME_None, 1, 2), FString(TEXT("Hero message: Paladin-Commandant : niveau 2")));
	TestEqual(TEXT("the Legions' hero: the Damned Lord, level and tier lines"), Lines(Legions, 2, 3),
		FString(TEXT("Hero message: Seigneur damné : niveau 3 | Hero message: Palier 1 atteint")));
	TestEqual(TEXT("the Legions' hero, a plain level"), Lines(Legions, 3, 4), FString(TEXT("Hero message: Seigneur damné : niveau 4")));
	TestEqual(TEXT("the hero's name is the table's role type, shown by the UI's names"), HOLHeroLevelAlert::GetHeroName(Legions).ToString(), FString(TEXT("Seigneur damné")));
	TestEqual(TEXT("not up: none"), Lines(Legions, 3, 3), FString());

	UKismetInternationalizationLibrary::SetCurrentLanguage(Previous, /*SaveToConfig*/ false);
	return true;
}

#endif
