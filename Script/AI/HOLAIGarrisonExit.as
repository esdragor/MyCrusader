// The AI's garrison exit (S4-b, D696 Q2 A): which of the AI's towers let their occupants out in this think. Pure function on the
// summary, built on HOLAIGarrison::OccupantsLeave (HOLAIGarrisonRules.as). The order itself (UngarrisonAll of the tower, owner = the AI's slot)
// is HOLAIGarrisonOrder::IssueAIUngarrisonOrder (C++ binding, HOLAIGarrisonOrders.h), called from HOLAIBrain.ThinkGarrison.

namespace HOLAIGarrisonExit
{
	// A King this close to a building's centre (cm, flat) is taken as sitting inside it: a garrisoned unit stays at the building.
	const float KingInsideRadius = 600.f;
	// Two building locations this close (cm, flat) are the same building: the remembered refuge is found again in each summary.
	const float RefugeSameBuilding = 100.f;

	// Indices into Summary.Buildings of the slot's finished towers with occupants whose calm lasted CalmSeconds. SinceLastHits is aligned to
	// Summary.Buildings (empty, short or < 0 = not given: the tower's own SecondsSinceHit is read, -1 there = never hit = calm).
	TArray<int> TowersToEmpty(int PlayerIndex, const FHOLAISummary& Summary, const TArray<float>& SinceLastHits, float CalmSeconds)
	{
		return TowersToEmpty(PlayerIndex, Summary, SinceLastHits, CalmSeconds, false, FVector::ZeroVector);
	}

	// D365 (GALADRIEL-0935): bHasRefuge / RefugeLocation = the building the brain sent its King into (FHOLAIKingMemory). A garrisoned King is
	// not in the summary (bHasKing false or his Location is not the building's), so the distance test alone never kept him in.
	TArray<int> TowersToEmpty(int PlayerIndex, const FHOLAISummary& Summary, const TArray<float>& SinceLastHits, float CalmSeconds, bool bHasRefuge, FVector RefugeLocation)
	{
		TArray<int> Out;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			const FHOLAIBuilding Building = Summary.Buildings[Index];
			if (Building.OwnerPlayer != PlayerIndex || Building.State != EHOLConstructionState::Finished || Building.GarrisonSlots <= 0 || Building.Occupants <= 0)
				continue;
			// D365 (GALADRIEL-0900): the building the King fell back into (HOLAIBrain step 3c) keeps him; it emptied the MainCentre 5 steps after he went in.
			if (Summary.bHasKing && HOLAIArmy::FlatDistance(Summary.King.Location, Building.Location) <= KingInsideRadius)
				continue;
			if (bHasRefuge && HOLAIArmy::FlatDistance(RefugeLocation, Building.Location) <= RefugeSameBuilding)
				continue;
			float SinceLastHit = SinceLastHits.IsValidIndex(Index) ? SinceLastHits[Index] : -1.f;
			if (SinceLastHit < 0.f)
				SinceLastHit = Building.SecondsSinceHit;
			if (HOLAIGarrison::OccupantsLeave(SinceLastHit, CalmSeconds))
				Out.Add(Index);
		}
		return Out;
	}
}
