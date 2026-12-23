// PT5 (D725, D1118): the end-of-match survey's rules, written once for the server, the solo game and the screen. RED STUB (SAURON-SURVEY-1623).

// What the client knows when the survey opens, for the "not applicable" preselection. A fact not known (no data yet without PT1 / PT2) leaves its question open.
struct FHOLSurveyFacts
{
	bool bCatastropheKnown = false;
	bool bCatastrophe = false;
	// Factions played by the slots held (0: not known).
	int Factions = 0;
	bool bDuelsKnown = false;
	int Duels = 0;
	bool bHeroDeathsKnown = false;
	int HeroDeaths = 0;
}

// One player's answer as the server keeps it.
struct FHOLSurveyEntry
{
	FString Name;
	int Slot = -1;
	TArray<int> Answers;
	FString Note;
}

// The answers of one match on the server (or the solo game): the file's id and one entry per player.
struct FHOLSurveyBookState
{
	FString MatchId;
	TArray<FHOLSurveyEntry> Entries;
}

namespace HOLSurvey
{
	int QuestionCount() { return 0; }
	int NoAnswer() { return -1; }
	int NotApplicable() { return 0; }
	int MaxScore() { return 5; }
	int MaxNoteLength() { return 280; }
	FString QuestionId(int Index) { return ""; }
	int QuestionIndex(const FString& Id) { return -1; }
	FText QuestionText(int Index) { return FText(); }
	FText Text(const FString& Key) { return FText(); }
	int Refusal(bool bEnabled, int Slot, const FString& Name, const TArray<int>& Answers, const FString& Note) { return 0; }
	FString RefusalName(int Refusal) { return ""; }
	TArray<int> Preselect(const FHOLSurveyFacts& Facts) { TArray<int> None; return None; }
	bool ShouldOpenAfterStats(bool bEnabled, bool bKnown, bool bMatchOver, int MySlot) { return false; }
	FString JsonString(const FString& Text) { return ""; }
	FString AnswersJson(const TArray<int>& Answers) { return ""; }
	FString FileJson(const FHOLSurveyBookState& Book) { return ""; }
	FString ManagerBody(const FString& MatchId, const FHOLSurveyEntry& Entry, const FString& GameVersion, bool bSolo) { return ""; }
	void Put(TArray<FHOLSurveyEntry>& Entries, const FHOLSurveyEntry& Entry) {}
	FString AnswersLine(const TArray<int>& Answers) { return ""; }
}
