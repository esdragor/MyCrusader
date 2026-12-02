// ELROND-1110 (prio:13, D966, D1028; Auto_Journey_File.md "1c: textes"): the Templars' Lay Brother (`LayBrother`) has its name and its tooltip line in every language of
// the game. The chain is the real one: the shipped Content/Localization/Game/<culture>/Game.po files, read as text through the project file reader (the files the
// engine loads at run time), not a list typed here. Names: the fr text is the GDD's ("Frere convers", Docs/GDD/Factions/Templiers/FrereConvers.md), the en text is the
// GDD's English name ("Lay brother"); the ja text is a PROPOSAL (ja_terms_test.ps1 is the vocabulary check), so only "is there one, and is it Japanese" is asserted.
// Red while Game.po has no `HOLGameNames,LayBrother` / `HOLGameScreen,LayBrotherEffect` block: the Lay Brother then shows the raw DisplayName "Lay Brother" in every
// language (HOLGameNames.cpp: the row's DisplayName is the fallback). The LOCTEXT lines that make the game read these keys are C++ (lot of the session).

// The index of Needle in Text from Start, or -1 (a plain scan: the script FString has no Find that the other tests rely on).
int LBIndexOf(const FString& Text, const FString& Needle, int Start)
{
	const int NeedleLength = Needle.Len();
	const int Last = Text.Len() - NeedleLength;
	for (int At = Start; At <= Last; At++)
	{
		if (Text.Mid(At, NeedleLength) == Needle)
		{
			return At;
		}
	}
	return -1;
}

// The msgstr of the block whose msgctxt is Context in the .po text of Culture ("" when the file or the block is missing).
FString LBPoText(const FString& Culture, const FString& Context)
{
	FString Po;
	if (!HOLMatchConfigRead::LoadProjectFileText("Content/Localization/Game/" + Culture + "/Game.po", Po))
	{
		return "";
	}
	const int Block = LBIndexOf(Po, "msgctxt \"" + Context + "\"", 0);
	if (Block < 0)
	{
		return "";
	}
	const FString Marker = "msgstr \"";
	const int Open = LBIndexOf(Po, Marker, Block);
	if (Open < 0)
	{
		return "";
	}
	const int From = Open + Marker.Len();
	const int Close = LBIndexOf(Po, "\"", From);
	if (Close < 0)
	{
		return "";
	}
	return Po.Mid(From, Close - From);
}

// A Japanese text: at least one character that has no case (kana or kanji; digits and separators do not count).
bool LBHasJapanese(const FString& Text)
{
	// A letter with no upper / lower case (kana, kanji) that is not one of the separators of a sentence.
	for (int At = 0; At < Text.Len(); At++)
	{
		const FString Letter = Text.Mid(At, 1);
		if (Letter.ToLower() == Letter.ToUpper() && Letter != " " && Letter != ";" && Letter != "." && Letter != "-")
		{
			return true;
		}
	}
	return false;
}

void Test_LayBrotherNameIsReadInFrenchEnglishAndJapanese(FUnitTest& T)
{
	const FString Key = "HOLGameNames,LayBrother";
	const FString French = LBPoText("fr", Key);
	const FString English = LBPoText("en", Key);
	const FString Japanese = LBPoText("ja", Key);
	T.AssertEquals("Frère convers", French, "fr Game.po: the Lay Brother's name is the GDD's");
	T.AssertEquals("Lay brother", English, "en Game.po: the Lay Brother's name is the English one");
	T.AssertTrue(Japanese.Len() > 0 && LBHasJapanese(Japanese), "ja Game.po: the Lay Brother has a Japanese name (kana or kanji)");
	T.AssertTrue(Japanese != French && Japanese != English, "ja Game.po: the Japanese name is neither the French nor the English text");
}

void Test_LayBrotherTooltipLineIsReadInFrenchEnglishAndJapanese(FUnitTest& T)
{
	const FString Key = "HOLGameScreen,LayBrotherEffect";
	const FString French = LBPoText("fr", Key);
	const FString English = LBPoText("en", Key);
	const FString Japanese = LBPoText("ja", Key);
	T.AssertEquals("Se défend bien ; collecte plus vite pendant une croisade", French, "fr Game.po: the tooltip line of the Lay Brother (GDD 13.7)");
	T.AssertTrue(English.Len() > 0 && English != French, "en Game.po: the tooltip line is translated (not the French source)");
	T.AssertTrue(Japanese.Len() > 0 && LBHasJapanese(Japanese) && Japanese != French, "ja Game.po: the tooltip line is Japanese");
}
