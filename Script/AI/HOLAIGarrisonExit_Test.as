// The AI's garrison exit (HOLAIGarrisonExit.as, S4-b): a tower of the AI with occupants lets them out once it has been calm for
// CalmSeconds; an attacked tower, an empty tower, a foe's tower and CalmSeconds 0 (they stay until the tower falls) empty nothing.
// The towers come from a real FHOLAISummary; the decision runs HOLAIGarrison::OccupantsLeave.

FHOLAIBuilding AgxTower(int Owner, int Occupants, float SecondsSinceHit, bool bFinished)
{
	FHOLAIBuilding Tower;
	Tower.OwnerPlayer = Owner;
	Tower.TypeName = n"TowerWood";
	Tower.State = bFinished ? EHOLConstructionState::Finished : EHOLConstructionState::UnderConstruction;
	Tower.Location = FVector(0.f, 0.f, 0.f);
	Tower.GarrisonSlots = 3;
	Tower.Occupants = Occupants;
	Tower.SecondsSinceHit = SecondsSinceHit;
	return Tower;
}

FString AgxList(const TArray<int>& List)
{
	FString Text = "";
	for (int Index = 0; Index < List.Num(); Index++)
	{
		if (Index > 0)
			Text += ",";
		Text += f"{List[Index]}";
	}
	return Text;
}

FHOLAISummary AgxSummary()
{
	FHOLAISummary Summary;
	Summary.Buildings.Add(AgxTower(1, 2, 20.f, true));   // 0: own, occupied, hit long ago: they leave
	Summary.Buildings.Add(AgxTower(1, 2, 3.f, true));    // 1: own, occupied, hit 3 s ago: still attacked, they stay
	Summary.Buildings.Add(AgxTower(1, 0, 20.f, true));   // 2: own, empty: nothing to let out
	Summary.Buildings.Add(AgxTower(0, 2, 20.f, true));   // 3: the foe's: never ours to empty
	Summary.Buildings.Add(AgxTower(1, 1, -1.f, true));   // 4: own, one occupant, never hit: calm, he leaves
	Summary.Buildings.Add(AgxTower(1, 2, 20.f, false));  // 5: own, not finished: no garrison
	return Summary;
}

void Test_AIGarrisonExitEmptiesTheCalmOccupiedTowers(FUnitTest& T)
{
	const float Calm = HOLAIGarrison::ExitCalmSecondsFromCVar();
	TArray<float> None;
	const FHOLAISummary Summary = AgxSummary();
	const TArray<int> Out = HOLAIGarrisonExit::TowersToEmpty(1, Summary, None, Calm);
	T.AssertEquals(AgxList(Out), "0,4", "only the own, finished, occupied towers calm for the delay let their occupants out");
}

// GALADRIEL-0900 (D365): the log "Ungarrison order ... (AI)" right after "King enters MainCentre (refuge, forum fallen)" came from here
// (HOLAIBrain.ThinkGarrison -> TowersToEmpty, "1 tower(s) emptied"): the exit let the King out of his refuge 5 steps after he went in.
// The building the King sits in keeps its occupants; the others still empty.
void Test_AIGarrisonExitKeepsTheKingInHisRefuge(FUnitTest& T)
{
	const float Calm = HOLAIGarrison::ExitCalmSecondsFromCVar();
	TArray<float> None;
	FHOLAISummary Summary;
	FHOLAIBuilding Centre = AgxTower(1, 1, 20.f, true);
	Centre.TypeName = n"MainCentre";
	Centre.Location = FVector(-500.f, 0.f, 0.f);
	Centre.GarrisonSlots = 10;
	Summary.Buildings.Add(Centre);                         // 0: the King is inside
	FHOLAIBuilding Tower = AgxTower(1, 2, 20.f, true);
	Tower.Location = FVector(20000.f, 0.f, 0.f);
	Summary.Buildings.Add(Tower);                          // 1: a tower far from the King, calm, soldiers inside: they leave
	Summary.bHasKing = true;
	Summary.King.Id = 20;
	Summary.King.OwnerSlot = 1;
	Summary.King.Type = n"King";
	Summary.King.Location = Centre.Location;
	const TArray<int> Out = HOLAIGarrisonExit::TowersToEmpty(1, Summary, None, Calm);
	T.AssertEquals(AgxList(Out), "1", "the building holding the King is not emptied, the calm tower still is");
}

// GALADRIEL-0935 (D365): the replay of ai_king_refuge still showed "1 tower(s) emptied" after "King enters MainCentre": once garrisoned the King is
// not in the summary (bHasKing false), so only the building the brain remembered can keep him. Red first: the remembered refuge is ignored.
void Test_AIGarrisonExitKeepsTheRememberedRefugeWhenTheKingIsNotInTheSummary(FUnitTest& T)
{
	const float Calm = HOLAIGarrison::ExitCalmSecondsFromCVar();
	TArray<float> None;
	FHOLAISummary Summary;
	FHOLAIBuilding Centre = AgxTower(1, 1, 20.f, true);
	Centre.TypeName = n"MainCentre";
	Centre.Location = FVector(-500.f, 0.f, 0.f);
	Centre.GarrisonSlots = 10;
	Summary.Buildings.Add(Centre);                         // 0: the King went in, the summary does not list him
	FHOLAIBuilding Tower = AgxTower(1, 2, 20.f, true);
	Tower.Location = FVector(20000.f, 0.f, 0.f);
	Summary.Buildings.Add(Tower);                          // 1: calm tower elsewhere: its soldiers leave
	T.AssertEquals(Summary.bHasKing, false, "the garrisoned King is not in the summary");
	const TArray<int> Kept = HOLAIGarrisonExit::TowersToEmpty(1, Summary, None, Calm, true, Centre.Location);
	T.AssertEquals(AgxList(Kept), "1", "the remembered refuge keeps its occupants, the calm tower still empties");
	const TArray<int> Forgotten = HOLAIGarrisonExit::TowersToEmpty(1, Summary, None, Calm, false, FVector::ZeroVector);
	T.AssertEquals(AgxList(Forgotten), "0,1", "no remembered refuge (forum rebuilt, cvar off): both empty as before");
}

// GALADRIEL-0957 (D365): the King comes out when the forum is rebuilt. The brain's remembered refuge (FHOLAIKingMemory) ends with the fallen forum
// (HOLAIForum::RefugeStillHeld), and the garrison exit then empties the building he sat in. While the forum is down (ruin, rising again) he stays;
// when no own building stands at the remembered place any more the memory ends too. The result of RefugeStillHeld feeds TowersToEmpty (the chain).
void Test_AIKingLeavesHisRefugeWhenTheForumIsRebuilt(FUnitTest& T)
{
	const float Calm = HOLAIGarrison::ExitCalmSecondsFromCVar();
	TArray<float> None;
	FHOLAISummary Summary;
	FHOLAIBuilding Centre = AgxTower(1, 1, 20.f, true);
	Centre.TypeName = n"MainCentre";
	Centre.Location = FVector(-500.f, 0.f, 0.f);
	Centre.GarrisonSlots = 10;
	Summary.Buildings.Add(Centre);                         // 0: the King sits inside, the summary does not list him
	Summary.bHasOwnForum = true;
	Summary.OwnForum.bDown = true;                         // the forum is rising again
	FHOLAIKingMemory Memory;
	Memory.bHasRefuge = true;
	Memory.RefugeLocation = Centre.Location;

	const bool bHeldWhileDown = HOLAIForum::RefugeStillHeld(1, Memory, Summary);
	T.AssertEquals(bHeldWhileDown, true, "forum still down: the refuge is still the King's");
	const TArray<int> Stays = HOLAIGarrisonExit::TowersToEmpty(1, Summary, None, Calm, bHeldWhileDown, Memory.RefugeLocation);
	T.AssertEquals(Stays.Num(), 0, "forum still down: the building holding the King is not emptied");

	Summary.OwnForum.bDown = false;                        // the forum is rebuilt
	const bool bHeldWhenUp = HOLAIForum::RefugeStillHeld(1, Memory, Summary);
	T.AssertEquals(bHeldWhenUp, false, "forum rebuilt: the refuge ends");
	const TArray<int> Leaves = HOLAIGarrisonExit::TowersToEmpty(1, Summary, None, Calm, bHeldWhenUp, Memory.RefugeLocation);
	T.AssertEquals(AgxList(Leaves), "0", "forum rebuilt: the building the King sat in empties, he comes out");

	FHOLAISummary Gone;
	Gone.bHasOwnForum = true;
	Gone.OwnForum.bDown = true;
	const bool bHeldWhenGone = HOLAIForum::RefugeStillHeld(1, Memory, Gone);
	T.AssertEquals(bHeldWhenGone, false, "no own building at the remembered place any more: the refuge ends");
	FHOLAIKingMemory NoRefuge;
	const bool bHeldWithNone = HOLAIForum::RefugeStillHeld(1, NoRefuge, Summary);
	T.AssertEquals(bHeldWithNone, false, "nothing remembered: nothing held");
}

void Test_AIGarrisonExitReadsTheGivenHitTimesFirstAndStaysWhenCalmIsZero(FUnitTest& T)
{
	const float Calm = HOLAIGarrison::ExitCalmSecondsFromCVar();
	const FHOLAISummary Summary = AgxSummary();
	// Given hit times override the summary's own: tower 0 was hit 1 s ago, tower 1 long ago (-1 = not given, the summary's own is read).
	TArray<float> Given;
	Given.Add(1.f);
	Given.Add(Calm + 5.f);
	const TArray<int> Out = HOLAIGarrisonExit::TowersToEmpty(1, Summary, Given, Calm);
	T.AssertEquals(AgxList(Out), "1,4", "the given hit times decide for towers 0 and 1; tower 4 reads its own (never hit)");
	const TArray<int> Never = HOLAIGarrisonExit::TowersToEmpty(1, Summary, Given, 0.f);
	T.AssertEquals(Never.Num(), 0, "CalmSeconds 0: the occupants stay until the tower falls, nothing is emptied");
}
