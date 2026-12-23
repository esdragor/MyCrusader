// PT5 (D725, D1118): the server's handling of an answer (Script/Net/HOLSurveyServer.as, HOLSurveyServer::Accept, the body of the RPC ServerSubmitSurvey and
// of the solo game's local path): the file <Dir>/<MatchId>.json holds the answer under the player's name (atomic rewrite by the C++ HOLSurveyFiles::WriteTextAtomic),
// a second answer replaces the first, a value 6, a note of 500 characters and a spectator are refused and write nothing. The survey screen (HOLSurveyScreen.as):
// Escape skips and writes nothing, Send writes. Each test writes in its own folder under Saved/SurveysTest/. Helpers are prefixed SVS_.

FString SVS_Dir(const FString& Name)
{
	return HOLSurveyFiles::GetSurveysDir() + "../SurveysTest/" + Name + "-" + HOLSurveyFiles::MakeLocalMatchId("T") + "/";
}

TArray<int> SVS_Answers(int Value)
{
	TArray<int> Answers;
	for (int Index = 0; Index < 13; Index++)
		Answers.Add(Value);
	return Answers;
}

FString SVS_Read(const FString& Path)
{
	FString Text = "";
	if (!FFileHelper::LoadFileToString(Text, Path))
		return "";
	return Text;
}

FHOLSurveyBookState SVS_Book()
{
	FHOLSurveyBookState Book;
	Book.MatchId = "Local-test";
	return Book;
}

// A player answers: the file holds his answer under his name.
void Test_SurveyServerWritesTheAnswer(FUnitTest& T)
{
	const FString Dir = SVS_Dir("writes");
	FHOLSurveyBookState Book = SVS_Book();
	TArray<int> Answers = SVS_Answers(4);
	Answers[3] = 0;
	const int Refusal = HOLSurveyServer::Accept(Book, Dir, 0, "Alice", Answers, "Bonne partie", true);
	T.AssertEquals(Refusal, 0, "Alice's answer accepted");
	const FString Text = SVS_Read(HOLSurveyServer::FilePath(Dir, "Local-test"));
	T.AssertTrue(Text.Contains("\"Alice\": {\"slot\": 0, \"answers\": [4,4,4,0,4,4,4,4,4,4,4,4,4], \"note\": \"Bonne partie\"}"), "the file holds Alice's answer under her name");
	T.AssertTrue(SVS_Read(HOLSurveyServer::FilePath(Dir, "Local-test") + ".tmp").IsEmpty(), "no temporary file left");
}

// A second answer replaces the first; another player's stays.
void Test_SurveyServerSecondAnswerReplaces(FUnitTest& T)
{
	const FString Dir = SVS_Dir("replaces");
	FHOLSurveyBookState Book = SVS_Book();
	HOLSurveyServer::Accept(Book, Dir, 0, "Alice", SVS_Answers(2), "premier", true);
	HOLSurveyServer::Accept(Book, Dir, 1, "Bob", SVS_Answers(5), "", true);
	HOLSurveyServer::Accept(Book, Dir, 0, "Alice", SVS_Answers(3), "second", true);
	const FString Text = SVS_Read(HOLSurveyServer::FilePath(Dir, "Local-test"));
	T.AssertTrue(Text.Contains("\"Alice\": {\"slot\": 0, \"answers\": [3,3,3,3,3,3,3,3,3,3,3,3,3], \"note\": \"second\"}"), "Alice's second answer in the file");
	T.AssertFalse(Text.Contains("premier"), "her first answer is gone");
	T.AssertTrue(Text.Contains("\"Bob\": {\"slot\": 1"), "Bob's answer stays");
}

// A value 6, a note of 500 characters, a spectator: refused, nothing written.
void Test_SurveyServerRefusals(FUnitTest& T)
{
	const FString Dir = SVS_Dir("refusals");
	FHOLSurveyBookState Book = SVS_Book();
	TArray<int> Six = SVS_Answers(3);
	Six[0] = 6;
	T.AssertEquals(HOLSurveyServer::Accept(Book, Dir, 0, "Alice", Six, "", true), 4, "a value 6 is refused");
	FString Long = "";
	for (int Index = 0; Index < 500; Index++)
		Long += "x";
	T.AssertEquals(HOLSurveyServer::Accept(Book, Dir, 0, "Alice", SVS_Answers(3), Long, true), 5, "a note of 500 characters is refused");
	T.AssertEquals(HOLSurveyServer::Accept(Book, Dir, -1, "Spec", SVS_Answers(3), "", true), 2, "a spectator is refused");
	T.AssertEquals(HOLSurveyServer::Accept(Book, Dir, 0, "Alice", SVS_Answers(3), "", false), 1, "hol.Survey.Enabled 0: refused");
	T.AssertTrue(SVS_Read(HOLSurveyServer::FilePath(Dir, "Local-test")).IsEmpty(), "nothing written");
	T.AssertEquals(Book.Entries.Num(), 0, "nothing kept");
}

UHOLSurveyScreen SVS_MakeScreen(FUnitTest& T, const FString& Dir)
{
	TSubclassOf<UUserWidget> Wanted = UHOLSurveyScreen::StaticClass();
	UHOLSurveyScreen Screen = Cast<UHOLSurveyScreen>(HOLScreenTest::CreateScreenForTest(Wanted));
	if (Screen == nullptr)
	{
		T.AssertTrue(false, "the survey screen is created");
		return nullptr;
	}
	Screen.TestDir = Dir;
	FHOLSurveyFacts Facts;
	Screen.Build(Facts);
	return Screen;
}

// Escape skips: the screen closes and nothing is written; Send (after a score clicked) writes the player's answer.
void Test_SurveyScreenEscapeWritesNothing(FUnitTest& T)
{
	const FString Dir = SVS_Dir("escape");
	UHOLSurveyScreen Skipped = SVS_MakeScreen(T, Dir);
	if (Skipped == nullptr)
		return;
	Skipped.Press(n"SurveyScore_0_4");
	Skipped.HandleScreenKey(n"Escape");
	T.AssertFalse(Skipped.bOpen, "Escape closes the survey");
	T.AssertTrue(SVS_Read(HOLSurveyServer::FilePath(Dir, Skipped.TestMatchId)).IsEmpty(), "Escape writes nothing");

	UHOLSurveyScreen Sent = SVS_MakeScreen(T, Dir);
	Sent.Press(n"SurveyScore_0_4");
	Sent.Press(n"SurveyScore_7_0");
	const bool bSent = Sent.Press(n"SurveySend");
	T.AssertTrue(bSent, "Send pressed");
	T.AssertFalse(Sent.bOpen, "Send closes the survey");
	const FString Text = SVS_Read(HOLSurveyServer::FilePath(Dir, Sent.TestMatchId));
	T.AssertTrue(Text.Contains("\"answers\": [4,-1,-1,-1,-1,-1,-1,0,-1,-1,-1,-1,-1]"), "Send writes the scores clicked (hero 4, volcano not applicable, the rest open)");
}

// D1119: once per match: Escape (Skip) or Send marks the survey done in this world's match, so closing the statistics again does not reopen it.
void Test_SurveyScreenDoneOncePerMatch(FUnitTest& T)
{
	const FString Dir = SVS_Dir("once");
	UHOLSurveyScreen Skipped = SVS_MakeScreen(T, Dir);
	if (Skipped == nullptr)
		return;
	UHOLSurveyEntryHolder Holder = UHOLSurveyEntryHolder::Get();
	T.AssertTrue(Holder != nullptr, "the world's survey holder");
	if (Holder == nullptr)
		return;
	Holder.bDone = false;
	Skipped.HandleScreenKey(n"Escape");
	T.AssertTrue(HOLSurveyOpen::DoneThisMatch(), "Escape: done for this match");

	UHOLSurveyScreen Sent = SVS_MakeScreen(T, Dir);
	Holder = UHOLSurveyEntryHolder::Get();
	if (Sent == nullptr || Holder == nullptr)
		return;
	Holder.bDone = false;
	Sent.Press(n"SurveySend");
	T.AssertTrue(HOLSurveyOpen::DoneThisMatch(), "Send: done for this match");
	Holder.bDone = false;
}
