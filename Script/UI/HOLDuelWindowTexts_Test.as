// The duel window's texts (HOLDuelWindowTexts.as, CELEBORN-1155): the French source is composed by the real rules, English and Japanese are
// read from the Game.po files the localization gather imports (as Test_HowToPlayTranslations does), and the screen no longer holds a
// literal French button label. Helpers are prefixed DWT_ (a function name twice in the script folder drops the whole compilation).

// The line after the msgctxt "HOLDuelWindow,<Key>" whose msgstr is filled: true when the .po translates the key.
bool DWT_PoTranslates(const FString& Po, const FString& Key)
{
	TArray<FString> Lines;
	Po.ParseIntoArray(Lines, "\n", true);
	const FString Context = "msgctxt \"HOLDuelWindow," + Key + "\"";
	for (int Index = 0; Index < Lines.Num(); Index++)
	{
		if (Lines[Index].TrimStartAndEnd() != Context)
			continue;
		for (int Next = Index + 1; Next < Lines.Num() && Next <= Index + 3; Next++)
		{
			const FString Line = Lines[Next].TrimStartAndEnd();
			if (Line.StartsWith("msgstr \""))
				return Line != "msgstr \"\"";
		}
	}
	return false;
}

// French source: the title names the opponent's player number, the countdown shows the seconds; a challenge sent and one received differ.
void Test_DuelWindowFrenchTexts(FUnitTest& T)
{
	const FString Incoming = HOLDuelWindowTexts::Title(true, 1).ToString();
	const FString Sent = HOLDuelWindowTexts::Title(false, 2).ToString();
	const FString Timer = HOLDuelWindowTexts::Timer(27).ToString();
	T.AssertEquals(Incoming, "Le héros du joueur 2 te défie en duel", "challenge received: opponent slot 1 is player 2");
	T.AssertEquals(Sent, "Défi envoyé au héros du joueur 3", "challenge sent: opponent slot 2 is player 3");
	T.AssertEquals(Timer, "27 s", "the countdown shows the seconds");
	T.AssertEquals(HOLDuelWindowTexts::Text("Accept").ToString(), "Accepter", "the accept button source");
	T.AssertEquals(HOLDuelWindowTexts::Text("Refuse").ToString(), "Refuser", "the refuse button source");
}

// English and Japanese: every key of the window is translated in Game.po (title received, title sent, countdown, two buttons).
void Test_DuelWindowTranslations(FUnitTest& T)
{
	TArray<FString> Languages;
	Languages.Add("en");
	Languages.Add("ja");
	TArray<FString> Keys = HOLDuelWindowTexts::TextKeys();
	T.AssertEquals(Keys.Num(), 5, "Accept, Refuse, TitleIncoming, TitleSent, Timer");
	for (const FString& Language : Languages)
	{
		FString Po;
		const bool bRead = FFileHelper::LoadFileToString(Po, FPaths::ProjectContentDir() + "Localization/Game/" + Language + "/Game.po");
		T.AssertTrue(bRead, "Game.po read for " + Language);
		for (const FString& Key : Keys)
			T.AssertTrue(DWT_PoTranslates(Po, Key), Language + " translation of HOLDuelWindow," + Key);
	}
}

// The window is built from the texts above: the game screen keeps no French literal for the two buttons (FText::FromString("Accepter")).
void Test_DuelWindowScreenUsesTexts(FUnitTest& T)
{
	FString Source;
	const bool bRead = FFileHelper::LoadFileToString(Source, FPaths::ProjectDir() + "Script/UI/HOLGameScreenScript.as");
	T.AssertTrue(bRead, "HOLGameScreenScript.as read");
	T.AssertFalse(Source.Contains("FText::FromString(\"Accepter\")"), "the accept label is not a French literal");
	T.AssertFalse(Source.Contains("FText::FromString(\"Refuser\")"), "the refuse label is not a French literal");
	T.AssertTrue(Source.Contains("HOLDuelWindowTexts::"), "the duel window reads HOLDuelWindowTexts");
}
