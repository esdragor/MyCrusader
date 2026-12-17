// The "Learn" screen (Tutoriel.md prio:308, D1064): STUB of the red commit (CELEBORN-1033); the real screen comes with the fix.

namespace HOLLearnRules
{
	FName TutorialName() { return n"LearnTutorial"; }
	FName GuidedSkirmishName() { return n"LearnGuidedSkirmish"; }
	FName HowToPlayName() { return n"LearnHowToPlay"; }
	FName BackName() { return n"LearnBack"; }

	TArray<FName> Entries()
	{
		TArray<FName> List;
		return List;
	}

	bool IsAvailable(FName Entry)
	{
		return true;
	}

	FText Text(const FString& Key)
	{
		return FText::FromString("");
	}

	TArray<FString> TextKeys()
	{
		TArray<FString> Keys;
		return Keys;
	}
}

class UHOLLearnScreen : UHOLScriptScreen
{
	bool bDryRun = false;
	bool bClosed = false;
	FName LastAction;
	FString LastLaunchLine;
	UButton TutorialButton;
	UButton GuidedSkirmishButton;
	UButton HowToPlayButton;
	UButton BackButton;

	void Build()
	{
	}

	bool Press(FName Name)
	{
		return false;
	}

	FString ReportLine() const
	{
		return "";
	}
}
