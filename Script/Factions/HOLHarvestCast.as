// CELEBORN-2047 (D681, D1108, D1114, D1117; Docs/GDD/Factions/LegionsNoires/SeigneurDamne.md, passive "Moisson"): the world-touching part of the Damned Lord's Moisson (server and solo).
// The rule (circle, cap, duration, percent) is pure script in HOLHarvestStacks.as and tested in HOLHarvestStacks_Test.as; this file only carries it to the units:
// HOLUnitScript::GetUnitsOfType (who the Lords are), GetUnitLocation, GetRecentDeaths (the deaths), SetUnitStatBonus (the damage and attack speed percent laid on the Lord, C++ binding of this lot, HOLUnitScriptLibrary.cpp).
// The Mass bindings need a simulated world: not unit-tested here (same as HOLGreatHarvestCast.as ApplyNow). The caller (HOLRpcPlayer Tick, server) keeps the TArray<FHOLHarvestLord>.
struct FHOLHarvestLord
{
	int LordUnitId = -1;
	FHOLHarvestStacks Stacks;
	int LastSequence = 0;
}

namespace HOLHarvestCast
{
	int FindLord(const TArray<FHOLHarvestLord>& Lords, int LordUnitId)
	{
		for (int I = 0; I < Lords.Num(); I++)
		{
			if (Lords[I].LordUnitId == LordUnitId)
				return I;
		}
		return -1;
	}

	// Lays the percent of the stacks alive now on the Lord (the same percent on the damage and on the attack speed), for as long as they last (a fall is a fresh lay: the effect is replaced).
	void Lay(const FHOLHarvestLord& Lord, double NowSeconds)
	{
		const int Percent = HOLHarvest::BonusPercentAt(Lord.Stacks, NowSeconds);
		const int Remaining = int(Math::Max(0.0, Lord.Stacks.ExpirySeconds - NowSeconds) * 1000.0);
		HOLUnitScript::SetUnitStatBonus(Lord.LordUnitId, Percent, Percent, Remaining);
	}

	// Server tick: every living Damned Lord keeps its stacks from the deaths of the log around it; new Lords start from the log as it is (old deaths are not his), gone Lords leave the list.
	void Tick(TArray<FHOLHarvestLord>& Lords, double NowSeconds)
	{
		TArray<int> Ids;
		HOLUnitScript::GetUnitsOfType(n"DamnedLord", Ids);
		for (int I = Lords.Num() - 1; I >= 0; --I)
		{
			if (!Ids.Contains(Lords[I].LordUnitId))
				Lords.RemoveAt(I);
		}
		if (Ids.Num() == 0)
			return;
		TArray<FHOLUnitDeathRecord> Deaths;
		HOLUnitScript::GetRecentDeaths(Deaths);
		int NewestSequence = 0;
		for (int I = 0; I < Deaths.Num(); I++)
			NewestSequence = Math::Max(NewestSequence, Deaths[I].Sequence);
		for (int I = 0; I < Ids.Num(); I++)
		{
			int At = FindLord(Lords, Ids[I]);
			if (At < 0)
			{
				FHOLHarvestLord Fresh;
				Fresh.LordUnitId = Ids[I];
				Fresh.LastSequence = NewestSequence;
				Lords.Add(Fresh);
				continue;
			}
			FVector LordLocation = FVector(0.0, 0.0, 0.0);
			if (!HOLUnitScript::GetUnitLocation(Ids[I], LordLocation))
				continue;
			const HOLHarvest::FHOLHarvestFeed Feed = HOLHarvest::FeedDeaths(Lords[At].Stacks, LordLocation, Deaths, Lords[At].LastSequence, NowSeconds, false);
			Lords[At].LastSequence = Feed.LastSequence;
			if (Feed.Fed > 0)
				Lay(Lords[At], NowSeconds);
		}
	}

	// The Great Harvest: the stacks of this Lord go to the cap, fresh, and the bonus is laid at once (called at the impact, HOLRpcPlayer TickGreatHarvest).
	void SetToCapNow(TArray<FHOLHarvestLord>& Lords, int LordUnitId, double NowSeconds)
	{
		int At = FindLord(Lords, LordUnitId);
		if (At < 0)
		{
			FHOLHarvestLord Fresh;
			Fresh.LordUnitId = LordUnitId;
			Lords.Add(Fresh);
			At = Lords.Num() - 1;
		}
		HOLHarvest::SetToCap(Lords[At].Stacks, NowSeconds, false);
		Lay(Lords[At], NowSeconds);
	}
}