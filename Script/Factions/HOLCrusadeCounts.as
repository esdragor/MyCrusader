// What the Templar crusade counts for a slot (SAURON-1329b, GDD 13.7 D96 / D139): the standing citadels and the commanderies (the contingents
// of a call or of a duel). One source: the C++ caller (UHOLCrusadeSubsystem) asks ReadCitadels / ReadCommanderies instead of counting itself
// (the exposure of this question to C++ is listed in the SAURON-1329b report). Counted by the rule tests (HOLCrusadeCounts_Test.as).
namespace HOLCrusadeCounts
{
	// D139: the pilgrim base (tier 0) is always a contingent, each tier 1 to 3 already chosen adds its commandery (4 at the end of a game).
	const int PilgrimBaseContingents = 1;

	// D96: the citadels the slot owns and that STAND (finished; a foundation or a site is not a citadel yet, a razed one is gone from the summary).
	int CountLiveCitadels(const FHOLAISummary& Summary, int Slot)
	{
		int Count = 0;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			const FHOLAIBuilding& Building = Summary.Buildings[Index];
			if (Building.OwnerPlayer == Slot && Building.TypeName == n"Citadel" && Building.State == EHOLConstructionState::Finished)
				Count++;
		}
		return Count;
	}

	// D88 / D96 (SAURON-1435a): where the slot's standing citadels are, the candidates of the rally (UHOLCrusadeSubsystem::ChooseRallyForSlot picks the
	// nearest to the announced target, the main centre when the list is empty). The same filter as CountLiveCitadels (own, finished).
	TArray<FVector> LiveCitadelPoints(const FHOLAISummary& Summary, int Slot)
	{
		TArray<FVector> Points;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			const FHOLAIBuilding& Building = Summary.Buildings[Index];
			if (Building.OwnerPlayer == Slot && Building.TypeName == n"Citadel" && Building.State == EHOLConstructionState::Finished)
				Points.Add(Building.Location);
		}
		return Points;
	}

	// The options already chosen at tiers 1, 2 and 3 (-1 = none yet, HOLSpecializationRead::GetChosenOptionForSlot).
	int CountCommanderies(int Tier1Option, int Tier2Option, int Tier3Option)
	{
		int Count = PilgrimBaseContingents;
		if (Tier1Option >= 0)
			Count++;
		if (Tier2Option >= 0)
			Count++;
		if (Tier3Option >= 0)
			Count++;
		return Count;
	}

	// The player's tier for the call (Maltese from tier 3): the highest tier 1-3 already chosen, 0 before any (SAURON-1329c).
	int CountTier(int Tier1Option, int Tier2Option, int Tier3Option)
	{
		if (Tier3Option >= 0)
			return 3;
		if (Tier2Option >= 0)
			return 2;
		if (Tier1Option >= 0)
			return 1;
		return 0;
	}

	// Server side: the slot's live citadels read from the world.
	int ReadCitadels(int Slot)
	{
		return CountLiveCitadels(HOLAISummary::ReadAISummary(Slot), Slot);
	}

	// Server side: everything a call needs, read from the world (the board's CrusadeReadCounts answer).
	FHOLCrusadeBoardCounts ReadCounts(int Slot)
	{
		const int Tier1Option = HOLSpecializationRead::GetChosenOptionForSlot(Slot, 1);
		const int Tier2Option = HOLSpecializationRead::GetChosenOptionForSlot(Slot, 2);
		const int Tier3Option = HOLSpecializationRead::GetChosenOptionForSlot(Slot, 3);
		FHOLCrusadeBoardCounts Counts;
		Counts.Citadels = ReadCitadels(Slot);
		Counts.Commanderies = CountCommanderies(Tier1Option, Tier2Option, Tier3Option);
		Counts.Tier = CountTier(Tier1Option, Tier2Option, Tier3Option);
		return Counts;
	}

	// Server side: the slot's contingents read from the specialization board.
	int ReadCommanderies(int Slot)
	{
		return CountCommanderies(HOLSpecializationRead::GetChosenOptionForSlot(Slot, 1), HOLSpecializationRead::GetChosenOptionForSlot(Slot, 2),
			HOLSpecializationRead::GetChosenOptionForSlot(Slot, 3));
	}
}
