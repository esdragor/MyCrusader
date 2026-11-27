// Building-based specialisation effects of the Legions (L9, LQ-14): the Blood Altar (tier 1) and the Damned Pit (tier 2) are real
// buildings, several may stand, the effect is on while at least one stands and never stacks; destroying the last one removes it.
// Pure rule, no engine type. Values are passed in (the game's values are still to be proposed, so nothing is decided here).

struct FHOLPitRegistry
{
	TArray<int> Owners;
	TArray<int> Ids;
}

namespace HOLPitEffectRules
{
	// A building of the effect finished for Owner (Id = the building's id). The same id twice is one building.
	void Built(FHOLPitRegistry& Registry, int Owner, int Id)
	{
		if (Registry.Ids.Contains(Id))
		{
			return;
		}
		Registry.Owners.Add(Owner);
		Registry.Ids.Add(Id);
	}

	// A building of the effect was destroyed; returns false if the id was unknown.
	bool Destroyed(FHOLPitRegistry& Registry, int Id)
	{
		const int Index = Registry.Ids.FindIndex(Id);
		if (Index < 0)
		{
			return false;
		}
		Registry.Ids.RemoveAt(Index);
		Registry.Owners.RemoveAt(Index);
		return true;
	}

	int CountOf(const FHOLPitRegistry& Registry, int Owner)
	{
		int Count = 0;
		for (int Index = 0; Index < Registry.Owners.Num(); Index++)
		{
			if (Registry.Owners[Index] == Owner)
			{
				Count++;
			}
		}
		return Count;
	}

	bool IsActive(const FHOLPitRegistry& Registry, int Owner)
	{
		return CountOf(Registry, Owner) >= 1;
	}

	// Cost after the effect: BaseCost reduced once by PercentOff when active, whatever the number of buildings.
	int ScaledCost(const FHOLPitRegistry& Registry, int Owner, int BaseCost, int PercentOff)
	{
		if (!IsActive(Registry, Owner))
		{
			return BaseCost;
		}
		int Kept = 100 - PercentOff;
		if (Kept < 0)
		{
			Kept = 0;
		}
		if (Kept > 100)
		{
			Kept = 100;
		}
		return (BaseCost * Kept) / 100;
	}

	// Duration after the effect: BaseMs lengthened once by PercentMore when active, whatever the number of buildings.
	int ScaledDurationMs(const FHOLPitRegistry& Registry, int Owner, int BaseMs, int PercentMore)
	{
		if (!IsActive(Registry, Owner))
		{
			return BaseMs;
		}
		int More = PercentMore;
		if (More < 0)
		{
			More = 0;
		}
		return (BaseMs * (100 + More)) / 100;
	}
}
