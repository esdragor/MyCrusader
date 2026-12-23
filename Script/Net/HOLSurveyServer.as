// PT5 (D725, D1118): the server's side of the end-of-match survey. RED STUB (SAURON-SURVEY-1623).
const FConsoleVariable CVar_SurveyEnabled("hol.Survey.Enabled", 1);
const FConsoleVariable CVar_SurveySendToManager("hol.Survey.SendToManager", 1);
const FConsoleVariable CVar_SurveyTestValue("hol.Survey.TestValue", 0);

class UHOLSurveyBook : UScriptWorldSubsystem
{
	FHOLSurveyBookState State;
}

namespace HOLSurveyServer
{
	bool IsEnabled() { return CVar_SurveyEnabled.GetInt() != 0; }
	FString FilePath(const FString& Dir, const FString& MatchId) { return ""; }
	int Accept(FHOLSurveyBookState& Book, const FString& Dir, int Slot, const FString& Name, const TArray<int>& Answers, const FString& Note, bool bEnabled) { return 0; }
}
