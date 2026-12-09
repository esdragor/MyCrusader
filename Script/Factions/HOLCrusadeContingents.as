// Templar crusade composition, pure rule (ELROND-1304, GDD 13.7 D90 / D133 / D330 / D893): which unit types make the crusaders of a call and how many of
// each. STUB (red first): returns no contingent.
struct FHOLCrusadeContingent
{
	FName TypeName;
	int Count = 0;
}

namespace HOLCrusadeContingents
{
	FName ArmedPilgrimType()
	{
		return n"ArmedPilgrim";
	}

	TArray<FHOLCrusadeContingent> Compose(int Tier1Option, int Tier2Option, int Tier3Option, int Troops)
	{
		TArray<FHOLCrusadeContingent> List;
		return List;
	}

	int CountOf(const TArray<FHOLCrusadeContingent>& List, FName UnitType)
	{
		int Count = 0;
		for (int Index = 0; Index < List.Num(); Index++)
		{
			if (List[Index].TypeName == UnitType)
				Count += List[Index].Count;
		}
		return Count;
	}

	int TotalOf(const TArray<FHOLCrusadeContingent>& List)
	{
		int Total = 0;
		for (int Index = 0; Index < List.Num(); Index++)
			Total += List[Index].Count;
		return Total;
	}
}
