// The scripted tutorial (D1063 form 1, D1064, D1065, prio:311 of Docs/GDD/Systemes/15_Interface/Tutoriel.md), script only.
// RED STUB (CELEBORN-1322): the API the tests call; the chapters, the launch and the mark come with the fix.

// One chapter: a title, a short instruction, the conditions (objectives engine, HOLTutorialObjectives.as) that close it, all of them.
struct FHOLTutorialChapter
{
	FName Key;
	FText Title;
	FText Instruction;
	TArray<FHOLTutorialObjective> Conditions;
}

// Where the player is: the current chapter (= Num when finished) and the state read when it began (its conditions count from there).
struct FHOLTutorialChapterProgress
{
	int Current = 0;
	bool bStarted = false;
	FHOLTutorialState Start;
}

namespace HOLTutorialChapters
{
	TArray<FHOLTutorialChapter> Chapters()
	{
		TArray<FHOLTutorialChapter> List;
		return List;
	}

	bool IsChapterMet(const FHOLTutorialChapter& Chapter, const FHOLTutorialState& State, const FHOLTutorialState& Start)
	{
		return false;
	}

	bool Advance(const TArray<FHOLTutorialChapter>& List, FHOLTutorialChapterProgress& Progress, const FHOLTutorialState& State)
	{
		return false;
	}

	bool IsFinished(const TArray<FHOLTutorialChapter>& List, const FHOLTutorialChapterProgress& Progress)
	{
		return false;
	}

	FString Describe(const TArray<FHOLTutorialChapter>& List, const FHOLTutorialChapterProgress& Progress)
	{
		return "";
	}

	TArray<FString> TextContexts()
	{
		TArray<FString> Contexts;
		return Contexts;
	}

	FString MapPath() { return ""; }
	FString ConfigJson() { return ""; }
	FString ConfigPath() { return ""; }

	FString PrepareLaunch()
	{
		return "";
	}

	bool IsScriptedMatch(const TArray<int>& SlotLevels, int LocalSlot, bool bStartedByTheTutorial)
	{
		return false;
	}
}
