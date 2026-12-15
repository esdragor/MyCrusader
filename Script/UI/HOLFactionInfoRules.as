// The Factions page's content (D1062): which factions it lists, and each sheet. STUB (red test first): nothing listed yet.

// One entry of a sheet's Units, Buildings or Technologies tab.
struct FHOLFactionSheetEntry
{
	FName Type;
	FText Name;
	FString IconPath;
	FText Stats;
	FText Effect;
	int Health = 0;
	int Attack = 0;
	bool bSoon = false;
}

struct FHOLFactionMechanic
{
	FText Title;
	FText Text;
}

namespace HOLFactionInfoRules
{
	TArray<FName> PlayableFactionKeys()
	{
		TArray<FName> Keys;
		return Keys;
	}

	FText FactionName(FName Key)
	{
		return FText();
	}

	int Difficulty(FName Key)
	{
		return 0;
	}

	FText Presentation(FName Key)
	{
		return FText();
	}

	TArray<FHOLFactionMechanic> Mechanics(FName Key)
	{
		TArray<FHOLFactionMechanic> None;
		return None;
	}

	TArray<FHOLFactionSheetEntry> Units(FName Key)
	{
		TArray<FHOLFactionSheetEntry> None;
		return None;
	}

	TArray<FHOLFactionSheetEntry> Buildings(FName Key)
	{
		TArray<FHOLFactionSheetEntry> None;
		return None;
	}

	TArray<FHOLFactionSheetEntry> Technologies(FName Key)
	{
		TArray<FHOLFactionSheetEntry> None;
		return None;
	}
}
