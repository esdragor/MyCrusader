// The "How to play" screen's rules (HOLHowToPlayRules.as, Tutoriel.md prio:308, D1063 form 4, D1064): the pages, the navigation (next,
// previous, back) and the texts in the three languages. Helpers are prefixed HTP_ (a function name twice in the script folder drops the
// whole compilation). The script cannot switch the language: French (the source) is read from the rules, English and Japanese from the
// Game.po files the localization gather imports (Content/Localization/Game/{en,ja}/Game.po).

// Next walks the six pages in order and stops on the last; Previous walks back and stops on the first.
void Test_HowToPlayNavigation(FUnitTest& T)
{
	T.AssertEquals(HOLHowToPlayRules::PageCount(), 6, "six pages: Economy, Base, Units, Hero, Duel, Victory");
	FHOLHowToPlayState State = HOLHowToPlayRules::Open();
	T.AssertEquals(State.Page, 0, "the screen opens on the first page");
	T.AssertTrue(State.bOpen, "the screen is open");
	for (int Step = 0; Step < 8; Step++)
		State = HOLHowToPlayRules::Apply(State, n"Next");
	const int Last = State.Page;
	T.AssertEquals(Last, 5, "Next stops on the last page (Victory)");
	State = HOLHowToPlayRules::Apply(State, n"Previous");
	const int OneBack = State.Page;
	T.AssertEquals(OneBack, 4, "Previous goes back one page (Duel)");
	for (int Step = 0; Step < 8; Step++)
		State = HOLHowToPlayRules::Apply(State, n"Previous");
	const int First = State.Page;
	T.AssertEquals(First, 0, "Previous stops on the first page");
	const FName FirstId = HOLHowToPlayRules::PageId(0);
	const FName LastId = HOLHowToPlayRules::PageId(5);
	T.AssertTrue(FirstId == n"Economy", "the first page is Economy");
	T.AssertTrue(LastId == n"Victory", "the last page is Victory");
}

// Back closes the screen from any page; the buttons Previous / Next are greyed on the first / last page.
void Test_HowToPlayBack(FUnitTest& T)
{
	FHOLHowToPlayState State = HOLHowToPlayRules::Open();
	State = HOLHowToPlayRules::Apply(State, n"Next");
	State = HOLHowToPlayRules::Apply(State, n"Next");
	T.AssertFalse(HOLHowToPlayRules::IsFirst(State.Page), "page 2 is not the first");
	State = HOLHowToPlayRules::Apply(State, n"Back");
	T.AssertFalse(State.bOpen, "Back closes the screen");
	T.AssertTrue(HOLHowToPlayRules::IsFirst(0), "Previous greyed on the first page");
	T.AssertTrue(HOLHowToPlayRules::IsLast(5), "Next greyed on the last page");
	FHOLHowToPlayState Unknown = HOLHowToPlayRules::Apply(HOLHowToPlayRules::Open(), n"Nothing");
	T.AssertEquals(Unknown.Page, 0, "an unknown action changes nothing");
	T.AssertTrue(Unknown.bOpen, "an unknown action keeps the screen open");
}

// Every page has a title and a short body (French source), and the Factions page is pointed to instead of faction sheets.
void Test_HowToPlayFrenchTexts(FUnitTest& T)
{
	TArray<FString> Keys = HOLHowToPlayRules::TextKeys();
	T.AssertEquals(Keys.Num(), 2 * HOLHowToPlayRules::PageCount() + 5, "a title and a body per page, the Factions note and 4 labels");
	for (const FString& Key : Keys)
	{
		const FString Text = HOLHowToPlayRules::Text(Key).ToString();
		T.AssertFalse(Text.IsEmpty(), "French text of " + Key);
		T.AssertTrue(Text.Len() <= 260, "a short text for " + Key);
	}
	T.AssertTrue(Keys.Contains("Factions"), "the Factions page is pointed to");
}

// The line after the msgctxt "HOLHowToPlay,<Key>" whose msgstr is filled: true when the .po translates the key.
bool HTP_PoTranslates(const FString& Po, const FString& Key)
{
	TArray<FString> Lines;
	Po.ParseIntoArray(Lines, "\n", true);
	const FString Context = "msgctxt \"HOLHowToPlay," + Key + "\"";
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

// English and Japanese: every key of the screen is translated in Game.po.
void Test_HowToPlayTranslations(FUnitTest& T)
{
	TArray<FString> Languages;
	Languages.Add("en");
	Languages.Add("ja");
	TArray<FString> Keys = HOLHowToPlayRules::TextKeys();
	T.AssertTrue(Keys.Num() > 0, "the screen has texts");
	for (const FString& Language : Languages)
	{
		FString Po;
		const bool bRead = FFileHelper::LoadFileToString(Po, FPaths::ProjectContentDir() + "Localization/Game/" + Language + "/Game.po");
		T.AssertTrue(bRead, "Game.po read for " + Language);
		for (const FString& Key : Keys)
			T.AssertTrue(HTP_PoTranslates(Po, Key), Language + " translation of HOLHowToPlay," + Key);
	}
}
