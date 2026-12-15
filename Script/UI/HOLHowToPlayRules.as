// The "How to play" screen's rules (Tutoriel.md prio:308, D1063 form 4, D1064). STUB of the red commit: compiles, does nothing yet.

struct FHOLHowToPlayState
{
	int Page = 0;
	bool bOpen = false;
}

namespace HOLHowToPlayRules
{
	int PageCount()
	{
		return 6;
	}

	FName PageId(int Page)
	{
		return NAME_None;
	}

	FHOLHowToPlayState Open()
	{
		FHOLHowToPlayState State;
		State.Page = 0;
		State.bOpen = true;
		return State;
	}

	FHOLHowToPlayState Apply(FHOLHowToPlayState State, FName Action)
	{
		return State;
	}

	bool IsFirst(int Page)
	{
		return false;
	}

	bool IsLast(int Page)
	{
		return false;
	}

	TArray<FString> TextKeys()
	{
		TArray<FString> Keys;
		return Keys;
	}

	FText Text(const FString& Key)
	{
		return FText::FromString("");
	}
}
