// Templar crusade composition, pure rule (ELROND-1304, GDD 13.7 D90 / D133 / D330 / D893): which unit types make the crusaders of a call and how many of
// each. The call's Troops (HOLCrusadeRules::Compose) are shared evenly between the contingents: the armed pilgrims of the base (tier 0, D330) and one
// contingent per commandery chosen whose unit exists (tier 1 today: HOLSpecUnlock::UnitOfTier1Lane). Provisional defaults, to be settled by the user
// (Retours\Q-croisade-contingents-1304.md): the split is even, the remainder and the share of a commandery whose unit does not exist yet (tiers 2
// and 3) go to the armed pilgrims, so the total never changes. "Outside the population" stays the caller's (BirthCrusaders, C++).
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
		if (Troops <= 0)
			return List;
		const int Shares = HOLCrusadeCounts::CountCommanderies(Tier1Option, Tier2Option, Tier3Option);
		const int PerContingent = Troops / Math::Max(Shares, 1);
		const FName Tier1Unit = HOLSpecUnlock::UnitOfTier1Lane(Tier1Option);
		int LaneTroops = 0;
		if (Tier1Unit != NAME_None)
			LaneTroops = PerContingent;
		FHOLCrusadeContingent Pilgrims;
		Pilgrims.TypeName = ArmedPilgrimType();
		Pilgrims.Count = Troops - LaneTroops;
		if (Pilgrims.Count > 0)
			List.Add(Pilgrims);
		if (LaneTroops > 0)
		{
			FHOLCrusadeContingent Lane;
			Lane.TypeName = Tier1Unit;
			Lane.Count = LaneTroops;
			List.Add(Lane);
		}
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
