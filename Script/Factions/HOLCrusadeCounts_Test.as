// Templar crusade counts, pure rule (GDD 13.7, D96 / D139): what the call and the duel bridge read instead of the provisional default of 1.

FHOLAIBuilding MakeCountedBuilding(int Owner, FName Type, EHOLConstructionState State)
{
	FHOLAIBuilding Building;
	Building.OwnerPlayer = Owner;
	Building.TypeName = Type;
	Building.State = State;
	return Building;
}

// SAURON-1435a (D88 / D96): the rally candidates are the slot's own FINISHED citadels, at their places, in the summary's order. RED with the stub (no point).
void Test_LiveCitadelPointsAreTheSlotsStandingOnes(FUnitTest& T)
{
	FHOLAISummary Summary;
	FHOLAIBuilding First = MakeCountedBuilding(0, n"Citadel", EHOLConstructionState::Finished);
	First.Location = FVector(1000.0, 200.0, 0.0);
	FHOLAIBuilding Second = MakeCountedBuilding(0, n"Citadel", EHOLConstructionState::Finished);
	Second.Location = FVector(-3000.0, 4000.0, 0.0);
	FHOLAIBuilding Foundation = MakeCountedBuilding(0, n"Citadel", EHOLConstructionState::Foundation);
	Foundation.Location = FVector(50.0, 50.0, 0.0);
	FHOLAIBuilding Enemy = MakeCountedBuilding(1, n"Citadel", EHOLConstructionState::Finished);
	Enemy.Location = FVector(9000.0, 9000.0, 0.0);
	FHOLAIBuilding House = MakeCountedBuilding(0, n"House", EHOLConstructionState::Finished);
	House.Location = FVector(7.0, 7.0, 0.0);
	Summary.Buildings.Add(First);
	Summary.Buildings.Add(Foundation);
	Summary.Buildings.Add(Enemy);
	Summary.Buildings.Add(House);
	Summary.Buildings.Add(Second);

	const TArray<FVector> Points = HOLCrusadeCounts::LiveCitadelPoints(Summary, 0);
	T.AssertEquals(HOLCrusadeCounts::CountLiveCitadels(Summary, 0), Points.Num(), "one point per standing citadel of the slot");
	if (Points.Num() == 2)
	{
		T.AssertEquals(1000.0, Points[0].X, "first citadel X");
		T.AssertEquals(4000.0, Points[1].Y, "second citadel Y");
	}
	T.AssertEquals(0, HOLCrusadeCounts::LiveCitadelPoints(Summary, 3).Num(), "a slot without a citadel gives no point (the main centre then, D88)");
}

// EFFECT: only the slot's own FINISHED citadels count (a foundation, a site, another slot's citadel or another type do not).
void Test_OnlyTheSlotsFinishedCitadelsCount(FUnitTest& T)
{
	FHOLAISummary Summary;
	Summary.Buildings.Add(MakeCountedBuilding(0, n"Citadel", EHOLConstructionState::Finished));
	Summary.Buildings.Add(MakeCountedBuilding(0, n"Citadel", EHOLConstructionState::Finished));
	Summary.Buildings.Add(MakeCountedBuilding(0, n"Citadel", EHOLConstructionState::Foundation));
	Summary.Buildings.Add(MakeCountedBuilding(0, n"Citadel", EHOLConstructionState::UnderConstruction));
	Summary.Buildings.Add(MakeCountedBuilding(1, n"Citadel", EHOLConstructionState::Finished));
	Summary.Buildings.Add(MakeCountedBuilding(0, n"Chapel", EHOLConstructionState::Finished));
	T.AssertEquals(2, HOLCrusadeCounts::CountLiveCitadels(Summary, 0), "two finished citadels of slot 0");
	T.AssertEquals(1, HOLCrusadeCounts::CountLiveCitadels(Summary, 1), "one finished citadel of slot 1");
	T.AssertEquals(0, HOLCrusadeCounts::CountLiveCitadels(Summary, 2), "slot 2 has none");
}

// EFFECT: the contingents are the pilgrim base plus one per tier already chosen (-1 = no option yet): 1 at the start, 4 at the end of a game.
void Test_CommanderiesAreThePilgrimBasePlusTheChosenTiers(FUnitTest& T)
{
	T.AssertEquals(1, HOLCrusadeCounts::CountCommanderies(-1, -1, -1), "no tier chosen: the pilgrim base only");
	T.AssertEquals(2, HOLCrusadeCounts::CountCommanderies(0, -1, -1), "tier 1 chosen: 2 contingents");
	T.AssertEquals(3, HOLCrusadeCounts::CountCommanderies(2, 1, -1), "tiers 1 and 2 chosen: 3 contingents");
	T.AssertEquals(4, HOLCrusadeCounts::CountCommanderies(1, 0, 2), "all three tiers chosen: 4 contingents");
}

// EFFECT (chain): the counted citadels and commanderies fill the call (counts -> ComposeCall -> Compose): a standing citadel makes it bigger.
void Test_CountedCitadelsAndCommanderiesFeedTheCall(FUnitTest& T)
{
	FHOLAISummary None;
	FHOLAISummary Built;
	Built.Buildings.Add(MakeCountedBuilding(0, n"Citadel", EHOLConstructionState::Finished));
	Built.Buildings.Add(MakeCountedBuilding(0, n"Citadel", EHOLConstructionState::Finished));
	FHOLCrusadeBonusInputs Plain;
	Plain.Commanderies = HOLCrusadeCounts::CountCommanderies(0, 1, -1);
	Plain.Tier = 2;
	Plain.Citadels = HOLCrusadeCounts::CountLiveCitadels(None, 0);
	FHOLCrusadeBonusInputs WithCitadels = Plain;
	WithCitadels.Citadels = HOLCrusadeCounts::CountLiveCitadels(Built, 0);
	const FHOLCrusadeSize Before = HOLCrusadeBonuses::ComposeCall(Plain);
	const FHOLCrusadeSize After = HOLCrusadeBonuses::ComposeCall(WithCitadels);
	T.AssertEquals(3, Before.Commanderies, "3 contingents (base + 2 tiers)");
	T.AssertTrue(After.Total > Before.Total, "two standing citadels make the call bigger");
}

// EFFECT: the tier of the call is the highest tier already chosen (Maltese from tier 3), 0 before any.
void Test_TheCallTierIsTheHighestChosenTier(FUnitTest& T)
{
	T.AssertEquals(0, HOLCrusadeCounts::CountTier(-1, -1, -1), "no tier chosen");
	T.AssertEquals(1, HOLCrusadeCounts::CountTier(0, -1, -1), "tier 1 chosen");
	T.AssertEquals(2, HOLCrusadeCounts::CountTier(2, 1, -1), "tiers 1 and 2 chosen");
	T.AssertEquals(3, HOLCrusadeCounts::CountTier(1, 0, 2), "all three chosen");
	T.AssertEquals(HOLCrusadeRules::MalteseTier, HOLCrusadeCounts::CountTier(1, 0, 2), "the last tier is the one that unlocks the Maltese");
}
