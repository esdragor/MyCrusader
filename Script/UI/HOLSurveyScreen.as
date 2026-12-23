// PT5 (D725, D1118): the end-of-match survey screen. RED STUB (SAURON-SURVEY-1623).
class UHOLSurveyScreen : UHOLScriptScreen
{
	bool bOpen = false;
	FString TestDir = "";
	FString TestMatchId = "Local-screen";

	void Build(const FHOLSurveyFacts& Facts)
	{
		bOpen = true;
	}

	bool Press(FName Name)
	{
		return false;
	}

	void HandleScreenKey(FName KeyName)
	{
		if (KeyName == n"Escape")
			bOpen = false;
	}
}
