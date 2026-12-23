// PT5 (D725, D1118): the end-of-match survey's rules (Script/Match/HOLSurveyRules.as): 13 questions (the 10 of GDD § 17.1 and 3 general ones),
// each -1 no answer / 0 not applicable / 1 to 5, a note of 280 characters at most; the server's refusals; the "not applicable" preselection from
// what is known; when the survey opens; the file's JSON and the replacement of a player's answer. Helpers are prefixed SVR_.

TArray<int> SVR_Answers(int Value)
{
	TArray<int> Answers;
	for (int Index = 0; Index < 13; Index++)
		Answers.Add(Value);
	return Answers;
}

FString SVR_Repeat(int Count)
{
	FString Text = "";
	for (int Index = 0; Index < Count; Index++)
		Text += "a";
	return Text;
}

// The 13 questions in the order of § 17.1, then length, fun, readability; each has a French label.
void Test_SurveyQuestions(FUnitTest& T)
{
	const int Count = HOLSurvey::QuestionCount();
	T.AssertEquals(Count, 13, "the 10 questions of GDD 17.1 and 3 general ones");
	T.AssertEquals(HOLSurvey::QuestionId(0), "hero", "1. Hero first");
	T.AssertEquals(HOLSurvey::QuestionId(3), "duel", "4. Duel");
	T.AssertEquals(HOLSurvey::QuestionId(7), "volcano", "8. Volcano");
	T.AssertEquals(HOLSurvey::QuestionId(9), "factions", "10. Factions");
	T.AssertEquals(HOLSurvey::QuestionId(10), "length", "the match's length after the 10");
	T.AssertEquals(HOLSurvey::QuestionId(12), "readability", "readability last");
	T.AssertEquals(HOLSurvey::QuestionIndex("snowball"), 8, "9. Snowball");
	for (int Index = 0; Index < Count; Index++)
		T.AssertFalse(HOLSurvey::QuestionText(Index).ToString().IsEmpty(), "French label of " + HOLSurvey::QuestionId(Index));
	T.AssertEquals(HOLSurvey::QuestionText(0).ToString(), "Héros : est-il important sans être obligatoire ?", "the hero's question as § 17.1 words it");
}

// The server's refusals: a value out of -1..5, not 13 answers, a note over 280 characters, a spectator (no slot), no name, the survey switched off.
void Test_SurveyRefusals(FUnitTest& T)
{
	TArray<int> Good = SVR_Answers(3);
	Good[2] = 0;
	Good[4] = -1;
	T.AssertEquals(HOLSurvey::Refusal(true, 0, "Alice", Good, "ok"), 0, "a full answer of a player is accepted");
	TArray<int> Six = SVR_Answers(3);
	Six[5] = 6;
	T.AssertEquals(HOLSurvey::Refusal(true, 0, "Alice", Six, ""), 4, "a value 6 is refused");
	TArray<int> Low = SVR_Answers(3);
	Low[0] = -2;
	T.AssertEquals(HOLSurvey::Refusal(true, 0, "Alice", Low, ""), 4, "a value -2 is refused");
	TArray<int> Short = SVR_Answers(3);
	Short.RemoveAt(12);
	T.AssertEquals(HOLSurvey::Refusal(true, 0, "Alice", Short, ""), 3, "12 answers are refused");
	T.AssertEquals(HOLSurvey::Refusal(true, 0, "Alice", Good, SVR_Repeat(500)), 5, "a note of 500 characters is refused");
	T.AssertEquals(HOLSurvey::Refusal(true, 0, "Alice", Good, SVR_Repeat(280)), 0, "a note of 280 characters is accepted");
	T.AssertEquals(HOLSurvey::Refusal(true, -1, "Spec", Good, ""), 2, "a spectator (no slot) is refused");
	T.AssertEquals(HOLSurvey::Refusal(true, 0, "", Good, ""), 6, "a player without a name is refused");
	T.AssertEquals(HOLSurvey::Refusal(false, 0, "Alice", Good, ""), 1, "hol.Survey.Enabled 0 refuses everything");
	T.AssertEquals(HOLSurvey::RefusalName(4), "value out of range", "the log's name of a refusal");
}

// "Not applicable" preselected from what is known: no duel played, no Catastrophe, one faction, the hero never dead (question 2); unknown: left open.
void Test_SurveyPreselectNoDuel(FUnitTest& T)
{
	FHOLSurveyFacts Unknown;
	TArray<int> Open = HOLSurvey::Preselect(Unknown);
	T.AssertEquals(Open.Num(), 13, "13 preselected values");
	for (int Index = 0; Index < Open.Num(); Index++)
		T.AssertEquals(Open[Index], -1, "nothing known: " + HOLSurvey::QuestionId(Index) + " left open");

	FHOLSurveyFacts NoDuel;
	NoDuel.bDuelsKnown = true;
	NoDuel.Duels = 0;
	TArray<int> Duel = HOLSurvey::Preselect(NoDuel);
	T.AssertEquals(Duel[HOLSurvey::QuestionIndex("duel")], 0, "no duel played: the duel's question not applicable");
	T.AssertEquals(Duel[HOLSurvey::QuestionIndex("hero")], -1, "the hero's question stays open");

	FHOLSurveyFacts Played;
	Played.bDuelsKnown = true;
	Played.Duels = 2;
	Played.bCatastropheKnown = true;
	Played.bCatastrophe = false;
	Played.Factions = 1;
	Played.bHeroDeathsKnown = true;
	Played.HeroDeaths = 0;
	TArray<int> Some = HOLSurvey::Preselect(Played);
	T.AssertEquals(Some[HOLSurvey::QuestionIndex("duel")], -1, "duels played: open");
	T.AssertEquals(Some[HOLSurvey::QuestionIndex("volcano")], 0, "no Catastrophe: the volcano's question not applicable");
	T.AssertEquals(Some[HOLSurvey::QuestionIndex("factions")], 0, "one faction: not applicable");
	T.AssertEquals(Some[HOLSurvey::QuestionIndex("death")], 0, "the hero never dead: question 2 not applicable");

	FHOLSurveyFacts Volcano;
	Volcano.bCatastropheKnown = true;
	Volcano.bCatastrophe = true;
	Volcano.Factions = 2;
	TArray<int> Both = HOLSurvey::Preselect(Volcano);
	T.AssertEquals(Both[HOLSurvey::QuestionIndex("volcano")], -1, "Catastrophe on: open");
	T.AssertEquals(Both[HOLSurvey::QuestionIndex("factions")], -1, "two factions: open");
}

// The survey opens by itself when the statistics close (D1118): switched on, a player (a slot), the match over.
void Test_SurveyOpenAfterStats(FUnitTest& T)
{
	T.AssertTrue(HOLSurvey::ShouldOpenAfterStats(true, true, true, 0, false), "a player, the match over: opens");
	T.AssertFalse(HOLSurvey::ShouldOpenAfterStats(true, true, true, -1, false), "a spectator: never");
	T.AssertFalse(HOLSurvey::ShouldOpenAfterStats(true, true, false, 0, false), "the match going on (a defeated player watching): not yet");
	T.AssertFalse(HOLSurvey::ShouldOpenAfterStats(false, true, true, 0, false), "hol.Survey.Enabled 0: never");
	T.AssertFalse(HOLSurvey::ShouldOpenAfterStats(true, false, true, 0, false), "nothing known of the match: never");
}

// D1119: once per match: sent or skipped, the survey does not open again when the statistics close a second time.
void Test_SurveyOpensOncePerMatch(FUnitTest& T)
{
	T.AssertFalse(HOLSurvey::ShouldOpenAfterStats(true, true, true, 0, true), "already sent or skipped in this match: not again");
	T.AssertTrue(HOLSurvey::ShouldOpenAfterStats(true, true, true, 0, false), "not yet answered: opens");
}

// D1119: the name an answer carries: solo, the settings' name when one is saved; on a network server, the player's name there.
void Test_SurveyNameForAnswer(FUnitTest& T)
{
	T.AssertEquals(HOLSurvey::NameForAnswer(true, "257", "Baudouin"), "Baudouin", "solo: the name saved in the settings, not the PlayerState's 257");
	T.AssertEquals(HOLSurvey::NameForAnswer(true, "257", ""), "257", "solo without a saved name: the PlayerState's name");
	T.AssertEquals(HOLSurvey::NameForAnswer(true, "257", "   "), "257", "solo with a blank saved name: the PlayerState's name");
	T.AssertEquals(HOLSurvey::NameForAnswer(false, "Alice", "Baudouin"), "Alice", "network server: the player's name there, as it is");
}

// The file's JSON: one section per player named after him, the note escaped; a second answer of the same player replaces the first.
void Test_SurveyJsonAndReplace(FUnitTest& T)
{
	FHOLSurveyBookState Book;
	Book.MatchId = "Local-1";
	FHOLSurveyEntry Alice;
	Alice.Name = "Alice";
	Alice.Slot = 0;
	Alice.Answers = SVR_Answers(2);
	Alice.Note = "dit \"oui\"\nfin";
	HOLSurvey::Put(Book.Entries, Alice);
	FHOLSurveyEntry Bob;
	Bob.Name = "Bob";
	Bob.Slot = 1;
	Bob.Answers = SVR_Answers(5);
	HOLSurvey::Put(Book.Entries, Bob);
	FHOLSurveyEntry Again = Alice;
	Again.Answers = SVR_Answers(4);
	Again.Note = "revu";
	HOLSurvey::Put(Book.Entries, Again);
	T.AssertEquals(Book.Entries.Num(), 2, "Alice answered twice: still two players");
	T.AssertEquals(Book.Entries[0].Answers[0], 4, "Alice's second answer replaced the first");
	T.AssertEquals(HOLSurvey::JsonString("a\"b\\c\nd"), "\"a\\\"b\\\\c\\nd\"", "quotes, backslashes and new lines escaped");
	T.AssertEquals(HOLSurvey::AnswersJson(SVR_Answers(1)), "[1,1,1,1,1,1,1,1,1,1,1,1,1]", "the answers as a JSON array");
	const FString Json = HOLSurvey::FileJson(Book);
	T.AssertTrue(Json.Contains("\"matchId\": \"Local-1\""), "the match's id");
	T.AssertTrue(Json.Contains("\"Alice\": {\"slot\": 0, \"answers\": [4,4,4,4,4,4,4,4,4,4,4,4,4], \"note\": \"revu\"}"), "Alice's section, her second answer");
	T.AssertTrue(Json.Contains("\"Bob\": {\"slot\": 1, \"answers\": [5,5,5,5,5,5,5,5,5,5,5,5,5], \"note\": \"\"}"), "Bob's section");
	T.AssertFalse(Json.Contains("[2,2,2"), "Alice's first answer is gone");
	const FString Body = HOLSurvey::ManagerBody("Local-1", Bob, "0.1.2", true);
	T.AssertEquals(Body, "{\"matchId\": \"Local-1\", \"playerName\": \"Bob\", \"answers\": [5,5,5,5,5,5,5,5,5,5,5,5,5], \"note\": \"\", \"gameVersion\": \"0.1.2\", \"solo\": true}", "the body of POST /surveys (PROTOCOL.md)");
}
