// PT5 (D725, D1118): the server's side of the end-of-match survey, and the client's call. The RPC AHOLRpcPlayer::ServerSubmitSurvey (Script/Net/HOLRpcPlayer.as)
// and the solo game (the same RPC, run locally) end in HOLSurveyServer::Submit: the world's book (UHOLSurveyBook) keeps one entry per player, the whole file
// Saved/Surveys/<MatchId>.json is rewritten atomically at each accepted answer (C++ HOLSurveyFiles::WriteTextAtomic), then the answer goes to the lobby manager
// (POST /surveys): from a server launched by the manager (its -ManagerUrl=, HOLSurveyFiles::SendSurveyToManager), or from a solo game to the manager of its
// servers.json (HOLSurveyClient::PostSurveyToManager); a server launched by hand sends nothing. The match's id is the manager's -MatchId=, else drawn once per
// world ("Solo-..." in a solo game, "Local-..." on a server launched by hand). Accepted as long as the server runs (no end time).
// This file lives in Script/Net: the plugin skips Script/Dev, Developers, Examples and Editor outside the interactive editor.
// hol.Survey.Enabled (1): 0 switches everything off (the screen never opens, the server refuses). hol.Survey.SendToManager (1): 0 keeps the answers in the file
// only (the scenarios and tests, so that they never write in the host's manager). hol.Survey.TestValue (0): on a client, 1 to 6 sends once, 3 s after its RPC
// actor arrives, 13 answers of that value and the note "test <value>" (Tools\Scenarios\rpc_survey_run.ps1; 6 must be refused).
const FConsoleVariable CVar_SurveyEnabled("hol.Survey.Enabled", 1);
const FConsoleVariable CVar_SurveySendToManager("hol.Survey.SendToManager", 1);
const FConsoleVariable CVar_SurveyTestValue("hol.Survey.TestValue", 0);

// The answers of the match on this server (or solo game), one book per world.
class UHOLSurveyBook : UScriptWorldSubsystem
{
	FHOLSurveyBookState State;
}

namespace HOLSurveyServer
{
	bool IsEnabled()
	{
		return CVar_SurveyEnabled.GetInt() != 0;
	}

	// hol.Survey.TestValue (a file constant is not visible from HOLRpcPlayer.as).
	int TestValue()
	{
		return CVar_SurveyTestValue.GetInt();
	}

	FString FilePath(const FString& Dir, const FString& MatchId)
	{
		return Dir + MatchId + ".json";
	}

	// One answer: refused (the HOLSurvey::Refusal code, nothing kept nor written), or kept in Book (replacing the player's previous one) and the whole
	// file Dir/<Book.MatchId>.json rewritten; 7 when the file could not be written (the answer stays in the book).
	int Accept(FHOLSurveyBookState& Book, const FString& Dir, int Slot, const FString& Name, const TArray<int>& Answers, const FString& Note, bool bEnabled)
	{
		const int Refusal = HOLSurvey::Refusal(bEnabled, Slot, Name, Answers, Note);
		if (Refusal != 0)
		{
			Log(n"LogHOLMatch", f"Survey: refused ({Refusal}, {HOLSurvey::RefusalName(Refusal)}) for '{Name}' slot {Slot}");
			return Refusal;
		}
		FHOLSurveyEntry Entry;
		Entry.Name = Name;
		Entry.Slot = Slot;
		Entry.Answers = Answers;
		Entry.Note = Note;
		HOLSurvey::Put(Book.Entries, Entry);
		const FString Path = FilePath(Dir, Book.MatchId);
		if (!HOLSurveyFiles::WriteTextAtomic(Path, HOLSurvey::FileJson(Book)))
		{
			Log(n"LogHOLMatch", f"Survey: '{Name}' kept but {Path} not written");
			return 7;
		}
		Log(n"LogHOLMatch", f"Survey: '{Name}' slot {Slot} answered {HOLSurvey::AnswersLine(Answers)}, {Book.Entries.Num()} player(s) in {Path}");
		return 0;
	}

	// The RPC's body (Context: the player's RPC actor, on the server or in the solo game): the world's book and its match id, the file in Saved/Surveys/,
	// then the manager (hol.Survey.SendToManager). Returns the refusal code (0 accepted).
	int Submit(AActor Context, int Slot, const FString& PlayerStateName, const TArray<int>& Answers, const FString& Note)
	{
		UHOLSurveyBook Book = UHOLSurveyBook::Get();
		if (Book == nullptr || Context == nullptr)
		{
			Log(n"LogHOLMatch", "Survey: no book in this world, answer dropped");
			return 8;
		}
		APlayerController Owner = Cast<APlayerController>(Context.GetOwner());
		// Solo: the answer is handled in the player's own game (authority and the local controller).
		const bool bSolo = Context.HasAuthority() && Owner != nullptr && Owner.IsLocalController();
		// D1119: solo, the name saved in the game's settings (not the PlayerState's default such as "257"); a network server keeps the player's name there.
		const FString Name = HOLSurvey::NameForAnswer(bSolo, PlayerStateName, bSolo ? HOLSurveyFiles::GetSettingsPlayerName() : "");
		if (Name != PlayerStateName)
			Log(n"LogHOLMatch", "Survey: solo answer named '" + Name + "' (settings) instead of '" + PlayerStateName + "'");
		if (Book.State.MatchId.IsEmpty())
		{
			const FString Managed = HOLSurveyFiles::GetManagedMatchId(Context);
			Book.State.MatchId = !Managed.IsEmpty() ? Managed : HOLSurveyFiles::MakeLocalMatchId(bSolo ? "Solo" : "Local");
		}
		const int Refusal = Accept(Book.State, HOLSurveyFiles::GetSurveysDir(), Slot, Name, Answers, Note, IsEnabled());
		if (Refusal != 0 && Refusal != 7)
			return Refusal;
		if (CVar_SurveySendToManager.GetInt() == 0)
		{
			Log(n"LogHOLMatch", "Survey: not sent to the manager (hol.Survey.SendToManager 0)");
			return Refusal;
		}
		FHOLSurveyEntry Entry;
		Entry.Name = Name;
		Entry.Slot = Slot;
		Entry.Answers = Answers;
		Entry.Note = Note;
		const FString Body = HOLSurvey::ManagerBody(Book.State.MatchId, Entry, HOLVersionRead::Get(), bSolo);
		if (HOLSurveyFiles::SendSurveyToManager(Context, Body))
			Log(n"LogHOLMatch", "Survey: sent to the manager (managed server)");
		else if (bSolo && HOLSurveyClient::PostSurveyToManager(Context, Body))
			Log(n"LogHOLMatch", "Survey: sent to the manager of servers.json (solo)");
		else
			Log(n"LogHOLMatch", "Survey: not sent to the manager (server launched without -ManagerUrl)");
		return Refusal;
	}
}

namespace HOLSurveySend
{
	// The client's call (the screen's Send, hol.Survey.Submit): through the RPC actor of this controller; in a solo game the RPC runs locally.
	bool Send(APlayerController Controller, const TArray<int>& Answers, const FString& Note)
	{
		if (Controller == nullptr)
			return false;
		AHOLRpcPlayer Rpc = Cast<AHOLRpcPlayer>(HOLRpcBridge::FindPlayerActor(Controller));
		if (Rpc == nullptr)
		{
			Log(n"LogHOLMatch", "Survey: not sent, no script RPC actor");
			return false;
		}
		Log(n"LogHOLMatch", f"Survey: the client sends {HOLSurvey::AnswersLine(Answers)}");
		Rpc.ServerSubmitSurvey(Answers, Note);
		return true;
	}

	// hol.Survey.TestValue's answer: 13 times Value, the note "test <Value>".
	void SendTestAnswer(AActor RpcActor, int Value)
	{
		AHOLRpcPlayer Rpc = Cast<AHOLRpcPlayer>(RpcActor);
		if (Rpc == nullptr)
			return;
		TArray<int> Answers;
		for (int Index = 0; Index < HOLSurvey::QuestionCount(); Index++)
			Answers.Add(Value);
		Log(n"LogHOLMatch", f"Survey: the client sends the test answer {Value}");
		Rpc.ServerSubmitSurvey(Answers, f"test {Value}");
	}
}

// hol.Survey.Submit <a1,a2,...,a13> [note words...]: the local player's answer sent as the screen's Send does (tests, scenarios, by hand).
void HOLSurveySubmitCommand(const TArray<FString>& Args)
{
	if (Args.Num() < 1)
	{
		Log(n"LogHOLMatch", "Survey: usage hol.Survey.Submit a1,...,a13 [note]");
		return;
	}
	TArray<FString> Parts;
	Args[0].ParseIntoArray(Parts, ",", true);
	TArray<int> Answers;
	for (int Index = 0; Index < Parts.Num(); Index++)
		Answers.Add(String::Conv_StringToInt(Parts[Index]));
	FString Note = "";
	for (int Index = 1; Index < Args.Num(); Index++)
		Note += (Index > 1 ? " " : "") + Args[Index];
	HOLSurveySend::Send(Gameplay::GetPlayerController(0), Answers, Note);
}

const FConsoleCommand HOLSurveySubmitConsole("hol.Survey.Submit", n"HOLSurveySubmitCommand");
