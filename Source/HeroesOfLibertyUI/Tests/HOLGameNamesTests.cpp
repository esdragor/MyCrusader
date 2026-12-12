#include "HUD/HOLGameNames.h"
#include "Match/HOLFactionRules.h"
#include "Technologies/HOLTechnologyTypes.h"
#include "Internationalization/TextKey.h"
#include "Internationalization/Text.h"
#include "Internationalization/Internationalization.h"
#include "Internationalization/Culture.h"
#include "Internationalization/TextLocalizationResource.h"
#include "Misc/Paths.h"
#include "Kismet/KismetInternationalizationLibrary.h"
#include "Misc/AutomationTest.h"

#if WITH_DEV_AUTOMATION_TESTS

namespace
{
	/** The game's language for a test, the machine's put back after. */
	struct FScopedLanguage
	{
		FString Previous;
		explicit FScopedLanguage(const TCHAR* Culture)
		{
			// The same call as hol.UI.Language / Settings > Language: it also loads the localization resources of the culture (a bare
			// SetCurrentCulture left en and ja on the French source text in the test editor, 2026-11-07).
			Previous = FInternationalization::Get().GetCurrentLanguage()->GetName();
			UKismetInternationalizationLibrary::SetCurrentLanguage(Culture, /*SaveToConfig*/ false);
		}
		~FScopedLanguage() { UKismetInternationalizationLibrary::SetCurrentLanguage(Previous, /*SaveToConfig*/ false); }
	};
}

// L2 (LegionsInProgress.md): the UI takes its names by type key; a faction with `DisplayName` overrides (the Legions, FactionOverrides.csv)
// has its own key per type. Every DisplayName row of the real table must read back as that faction's name, and the Dawn and the
// unfactioned call keep the base names.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGameNamesFactionTest, "HeroesOfLiberty.UI.GameNames.FactionNames",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGameNamesFactionTest::RunTest(const FString& Parameters)
{
	// The table's DisplayName is the French source text: the check reads the French names (the language of the machine put back after).
	const FScopedLanguage French(TEXT("fr"));
	const FName Legions(TEXT("Legions"));
	const FName Dawn(TEXT("Dawn"));
	const FName Spearman(TEXT("Spearman"));
	TestEqual(TEXT("the Legions' Spearman"), HOLGameNames::GetUnitName(Spearman, nullptr, Legions).ToString(), FString(TEXT("Lancier squelette")));
	TestEqual(TEXT("the Dawn's Spearman keeps the base name"), HOLGameNames::GetUnitName(Spearman, nullptr, Dawn).ToString(), HOLGameNames::GetUnitName(Spearman, nullptr).ToString());
	TestEqual(TEXT("no faction keeps the base name"), HOLGameNames::GetUnitName(Spearman, nullptr, NAME_None).ToString(), HOLGameNames::GetUnitName(Spearman, nullptr).ToString());
	TestNotEqual(TEXT("the Legions' name is not the Dawn's"), HOLGameNames::GetUnitName(Spearman, nullptr, Legions).ToString(), HOLGameNames::GetUnitName(Spearman, nullptr, Dawn).ToString());

	// Every name the data gives a faction is shown: the texts cannot drift from the table.
	int32 Names = 0;
	for (const HOLFactionRules::FOverrideRow& Row : HOLFactionRules::GetTable().Overrides)
	{
		if (Row.Field == TEXT("DisplayName"))
		{
			++Names;
			TestEqual(*FString::Printf(TEXT("%s of %s"), *Row.Type.ToString(), *Row.Faction.ToString()),
				HOLGameNames::GetUnitName(Row.Type, nullptr, Row.Faction).ToString(), Row.Value);
		}
	}
	TestEqual(TEXT("the Legions' seven names are in the table"), Names, 7);
	return true;
}

// The Legions' seven names in French (source), English and Japanese (LegionsInProgress.md, user answers of 2026-11-07): the text the
// screen shows follows the language; the Dawn keeps its own names in French (Lancier, Homme d'armes, Archer, Arbalétrier), and in each
// language the Legions' name differs from the Dawn's.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGameNamesLegionsLanguagesTest, "HeroesOfLiberty.UI.GameNames.LegionsLanguages",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGameNamesLegionsLanguagesTest::RunTest(const FString& Parameters)
{
	const FName Legions(TEXT("Legions"));
	const FName Dawn(TEXT("Dawn"));
	const TCHAR* const Types[] = { TEXT("Spearman"), TEXT("ManAtArms"), TEXT("Archer"), TEXT("Crossbowman"), TEXT("LightCavalry"), TEXT("Ram"), TEXT("Mangonel") };
	const TCHAR* const French[] = { TEXT("Lancier squelette"), TEXT("Garde noire"), TEXT("Archer squelette"), TEXT("Arbalétrier squelette"),
		TEXT("Cavalier funeste"), TEXT("Bélier d'os"), TEXT("Mangonneau d'os") };
	const TCHAR* const English[] = { TEXT("Skeleton Spearman"), TEXT("Black Guard"), TEXT("Skeleton Archer"), TEXT("Skeleton Crossbowman"),
		TEXT("Doom Rider"), TEXT("Bone Ram"), TEXT("Bone Mangonel") };
	const TCHAR* const Japanese[] = { TEXT("スケルトン槍兵"), TEXT("黒の衛兵"), TEXT("スケルトン弓兵"),
		TEXT("スケルトン弩兵"), TEXT("冥府の騎兵"), TEXT("骨の破城槌"),
		TEXT("骨のマンゴネル") };
	const TCHAR* const* const Expected[] = { French, English, Japanese };
	const TCHAR* const Cultures[] = { TEXT("fr"), TEXT("en"), TEXT("ja") };
	// French is the source text: the code's own call. English and Japanese cannot be switched live in the test editor (the game
	// localization is loaded there only by an asynchronous preview), so their text is read from the very files the game loads
	// (Content/Localization/Game/<culture>/Game.locres, namespace HOLGameNames, key Legions_<Type>); the running game's side of it
	// (hol.UI.Language, real clicks) is the scenario legions_roster_gesture.
	{
		const FScopedLanguage Scoped(TEXT("fr"));
		for (int32 Index = 0; Index < 7; ++Index)
		{
			const FString Own = HOLGameNames::GetUnitName(FName(Types[Index]), nullptr, Legions).ToString();
			TestEqual(*FString::Printf(TEXT("%s of the Legions in fr"), Types[Index]), Own, FString(French[Index]));
			TestNotEqual(*FString::Printf(TEXT("%s: the Legions' name is not the Dawn's in fr"), Types[Index]),
				Own, HOLGameNames::GetUnitName(FName(Types[Index]), nullptr, Dawn).ToString());
		}
	}
	for (int32 Language = 1; Language < 3; ++Language)
	{
		FTextLocalizationResource Resource;
		const FString File = FPaths::Combine(FPaths::ProjectContentDir(), TEXT("Localization/Game"), Cultures[Language], TEXT("Game.locres"));
		if (!TestTrue(*FString::Printf(TEXT("%s is readable"), *File), Resource.LoadFromFile(File, 0)))
		{
			continue;
		}
		for (int32 Index = 0; Index < 7; ++Index)
		{
			const FTextLocalizationResource::FEntry* Entry = Resource.Entries.Find(FTextId(FTextKey(TEXT("HOLGameNames")), FTextKey(*FString::Printf(TEXT("Legions_%s"), Types[Index]))));
			const FString Own = Entry && Entry->LocalizedString.IsValid() ? *Entry->LocalizedString : FString();
			TestEqual(*FString::Printf(TEXT("%s of the Legions in %s"), Types[Index], Cultures[Language]), Own, FString(Expected[Language][Index]));
			TestNotEqual(*FString::Printf(TEXT("%s: the %s name is translated, not the French source"), Types[Index], Cultures[Language]), Own, FString(French[Index]));
		}
	}
	// The Dawn keeps its names (French).
	{
		const FScopedLanguage Scoped(TEXT("fr"));
		const TCHAR* const DawnNames[][2] = { { TEXT("Spearman"), TEXT("Lancier") }, { TEXT("ManAtArms"), TEXT("Homme d'armes") },
			{ TEXT("Archer"), TEXT("Archer") }, { TEXT("Crossbowman"), TEXT("Arbalétrier") } };
		for (const TCHAR* const* Pair : DawnNames)
		{
			TestEqual(*FString::Printf(TEXT("%s of the Dawn keeps its name"), Pair[0]), HOLGameNames::GetUnitName(FName(Pair[0]), nullptr, Dawn).ToString(), FString(Pair[1]));
		}
	}
	return true;
}

// ARWEN-1124sj (RECETTE-1124b): the specialization panel's option lines read HOLGameNames SpecializationOptionA/B/C (HOLSpecializationSlot.as
// OptionTextOf), so in Japanese they are the .po's "dan-kai {0} no ruuto A/B/C" lines, not the French source "Voie A du palier {0}" the
// f-string showed. The test editor cannot switch the game's language live (see LegionsLanguages above), so the text is read from the
// file the game loads: Content/Localization/Game/ja/Game.locres. The characters are \u escapes to stay independent of the file's encoding.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGameNamesSpecializationOptionsJaTest, "HeroesOfLiberty.UI.GameNames.SpecializationOptionsJa",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGameNamesSpecializationOptionsJaTest::RunTest(const FString& Parameters)
{
	const TCHAR* const Keys[] = { TEXT("SpecializationOptionA"), TEXT("SpecializationOptionB"), TEXT("SpecializationOptionC") };
	const TCHAR* const Letters[] = { TEXT("A"), TEXT("B"), TEXT("C") };
	const TCHAR* const FrenchSource[] = { TEXT("Voie A du palier {0}"), TEXT("Voie B du palier {0}"), TEXT("Voie C du palier {0}") };
	// U+6BB5 U+968E "{0}" U+306E U+30EB U+30FC U+30C8, then the letter (the .po's msgstr of the three keys).
	const FString JapanesePrefix = TEXT("段階{0}のルート");

	FTextLocalizationResource Resource;
	const FString File = FPaths::Combine(FPaths::ProjectContentDir(), TEXT("Localization/Game"), TEXT("ja"), TEXT("Game.locres"));
	if (!TestTrue(*FString::Printf(TEXT("%s is readable"), *File), Resource.LoadFromFile(File, 0)))
	{
		return true;
	}
	for (int32 Option = 0; Option < 3; ++Option)
	{
		const FTextLocalizationResource::FEntry* Entry = Resource.Entries.Find(FTextId(FTextKey(TEXT("HOLGameNames")), FTextKey(Keys[Option])));
		if (!TestTrue(*FString::Printf(TEXT("%s has a ja entry"), Keys[Option]), Entry != nullptr && Entry->LocalizedString.IsValid()))
		{
			continue;
		}
		const FString Own = *Entry->LocalizedString;
		TestEqual(*FString::Printf(TEXT("option %s in ja"), Letters[Option]), Own, JapanesePrefix + Letters[Option]);
		TestNotEqual(*FString::Printf(TEXT("option %s: the ja text is translated, not the French source"), Letters[Option]), Own, FString(FrenchSource[Option]));
	}
	return true;
}

// F1: the Forge has its own localization key (the .po files carry `HOLGameNames,Forge`), so its name follows the language; with no row, the
// name still comes from the code, not from the table's French DisplayName.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGameNamesForgeTest, "HeroesOfLiberty.UI.GameNames.ForgeKey",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGameNamesForgeTest::RunTest(const FString& Parameters)
{
	const FText Name = HOLGameNames::GetBuildingName(TEXT("Forge"), nullptr);
	TestEqual(TEXT("its localization key"), FTextInspector::GetKey(Name).Get(FString()), FString(TEXT("Forge")));
	TestEqual(TEXT("its localization namespace"), FTextInspector::GetNamespace(Name).Get(FString()), FString(TEXT("HOLGameNames")));
	return true;
}

// prio:307 (GLORFINDEL-1121, VAGUE2-1050): the Stable and the four wall buildings (Palisade, PalisadeGate, TowerWood, StoneWall) showed
// their table's French DisplayName in en and ja (no localization key): each has its own key now, so its name follows the language once
// translated (the four wall names wait for the answer to Q-noms-murs-en-ja).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGameNamesBuildingKeysTest, "HeroesOfLiberty.UI.GameNames.BuildingKeys",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGameNamesBuildingKeysTest::RunTest(const FString& Parameters)
{
	// ARWEN-1447 (prio:241 / prio:250): the Stone gate, Stone tower and Reinforced tower rows (Tools/Data/BuildingTypes.csv) have their own key too (en / ja in Game.po).
	const TCHAR* const Types[] = { TEXT("Stable"), TEXT("Palisade"), TEXT("PalisadeGate"), TEXT("TowerWood"), TEXT("StoneWall"), TEXT("StoneGate"), TEXT("StoneTower"), TEXT("ReinforcedTower") };
	for (const TCHAR* Type : Types)
	{
		const FText Name = HOLGameNames::GetBuildingName(FName(Type), nullptr);
		TestEqual(*FString::Printf(TEXT("%s has a localization key"), Type), FTextInspector::GetKey(Name).Get(FString()), FString(Type));
		TestEqual(*FString::Printf(TEXT("%s is in HOLGameNames"), Type), FTextInspector::GetNamespace(Name).Get(FString()), FString(TEXT("HOLGameNames")));
	}
	return true;
}

// ELROND-1450 (Q-croisade-contingents-1304 q.2, default A): the Templars' Armed Pilgrim has no table row, so its interface name must come
// from HOLGameNames (its own key, translated in Game.po fr / en / ja), not from the raw type id.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGameNamesArmedPilgrimTest, "HeroesOfLiberty.UI.GameNames.ArmedPilgrim",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGameNamesArmedPilgrimTest::RunTest(const FString& Parameters)
{
	const FText Name = HOLGameNames::GetUnitName(FName(TEXT("ArmedPilgrim")), nullptr);
	TestFalse(TEXT("the Armed Pilgrim has a name"), Name.IsEmpty());
	TestNotEqual(TEXT("the name is not the raw type id"), Name.ToString(), FString(TEXT("ArmedPilgrim")));
	TestEqual(TEXT("its localization key"), FTextInspector::GetKey(Name).Get(FString()), FString(TEXT("ArmedPilgrim")));
	TestEqual(TEXT("its localization namespace"), FTextInspector::GetNamespace(Name).Get(FString()), FString(TEXT("HOLGameNames")));
	return true;
}

// prio:307 (VAGUE2-1050): the Necromancers' Tower's two statistics showed their raw type ids ("NecromancerRaiseSpeed +25 %") instead of a
// localized title; the effect line now reads the localized titles, in the source language (French) too.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLGameNamesTechStatTitlesTest, "HeroesOfLiberty.UI.GameNames.TechStatTitles",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLGameNamesTechStatTitlesTest::RunTest(const FString& Parameters)
{
	const FScopedLanguage French(TEXT("fr"));
	FHOLTechnologyRow Row;
	Row.Stats = { FName(TEXT("NecromancerRaiseSpeed")), FName(TEXT("CurseStrength")) };
	Row.Percent = 25;
	const FString Effect = HOLGameNames::GetTechnologyEffect(Row).ToString();
	TestTrue(TEXT("the raise speed is a title, not the raw id"), Effect.Contains(TEXT("Vitesse de levée +25 %")));
	TestTrue(TEXT("the curse strength is a title, not the raw id"), Effect.Contains(TEXT("Puissance des malédictions +25 %")));
	TestFalse(TEXT("no raw statistic id stays in the effect"), Effect.Contains(TEXT("NecromancerRaiseSpeed")) || Effect.Contains(TEXT("CurseStrength")));
	return true;
}

#endif
