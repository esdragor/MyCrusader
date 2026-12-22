// The AI garrisons its Forum (MainCentre) in defence, like its towers (D693 (1): the Forum takes the general garrison; D384; SAURON-1329).
// The plan is read from the AI's summary exactly as the brain reads it (HOLAIGarrisonCall::PlanFromSummary): the Forum's places are the REAL
// row of Tools/Data/BuildingTypes.csv (HOLGarrison::SlotsOf -> HOLBuildingType::FindRow), never a typed figure. The summary's own reader of
// the hits (FHOLAIBuilding::SecondsSinceHit) says the Forum is attacked. Pure script, no C++: the call has no building-type test
// (HOLAIGarrisonCall.as takes every finished building of the slot with GarrisonSlots > 0; the summary's places come from
// UHOLGarrisonSubsystem::GetSlots, HOLAISummary.cpp:414).

FHOLAISummary AifForumSummary(float SecondsSinceHit, int Archers, int Lancers)
{
	FHOLAISummary Summary;
	FHOLAIBuilding Forum;
	Forum.OwnerPlayer = 1;
	Forum.TypeName = n"MainCentre";
	Forum.State = EHOLConstructionState::Finished;
	Forum.Location = FVector(0.f, 0.f, 0.f);
	Forum.GarrisonSlots = HOLGarrison::SlotsOf(n"MainCentre");
	Forum.Occupants = 0;
	Forum.SecondsSinceHit = SecondsSinceHit;
	// First hit long before the last one (past every reaction delay of HOLAIGarrison::ReactSeconds); never hit stays -1.
	Forum.SecondsSinceFirstHit = (SecondsSinceHit >= 0.f) ? SecondsSinceHit + 60.f : -1.f;
	Summary.Buildings.Add(Forum);
	for (int Index = 0; Index < Archers + Lancers; Index++)
	{
		FHOLAIUnit Unit;
		Unit.Id = 300 + Index;
		Unit.OwnerSlot = 1;
		Unit.Location = FVector(150.f * float(Index + 1), 0.f, 0.f);
		Unit.GarrisonKind = (Index < Archers) ? HOLGarrison::KindRangedInfantry : HOLGarrison::KindMeleeInfantry;
		Summary.Army.Add(Unit);
	}
	return Summary;
}

// An attacked Forum calls the ranged units near it, up to its places; the call is the Forum's.
void Test_AIGarrisonsAttackedForum(FUnitTest& T)
{
	const int Places = HOLGarrison::SlotsOf(n"MainCentre");
	T.AssertTrue(Places > 0, "the Forum row carries garrison places (D693 (1))");
	TArray<float> None;
	const FHOLAISummary Summary = AifForumSummary(1.f, 4, 0);
	const TArray<FHOLAIGarrisonCall> Calls = HOLAIGarrisonCall::PlanFromSummary(1, HOLAIGarrison::RuleRangedFoot, EHOLAIDifficulty::Normal, Summary, None, None, HOLAIGarrison::RadiusFromCVar());
	T.AssertEquals(Calls.Num(), 1, "the attacked Forum makes one call");
	if (Calls.Num() == 1)
	{
		T.AssertEquals(Calls[0].TowerIndex, 0, "the call is the Forum's (first building of the summary)");
		T.AssertEquals(Calls[0].UnitIds.Num(), Math::Min(4, Places), "the four Archers near the Forum fill its places (up to the places)");
	}
}

// A calm Forum calls nobody (the AI does not garrison for nothing), and the ranged-foot rule does not call melee units.
void Test_AIForumCallsOnlyWhenAttackedAndOnlyItsKinds(FUnitTest& T)
{
	TArray<float> None;
	const float Radius = HOLAIGarrison::RadiusFromCVar();
	const FHOLAISummary Calm = AifForumSummary(-1.f, 4, 0);
	T.AssertEquals(HOLAIGarrisonCall::PlanFromSummary(1, HOLAIGarrison::RuleRangedFoot, EHOLAIDifficulty::Normal, Calm, None, None, Radius).Num(), 0, "a never-hit Forum calls nobody");
	const FHOLAISummary OnlyLancers = AifForumSummary(1.f, 0, 3);
	T.AssertEquals(HOLAIGarrisonCall::PlanFromSummary(1, HOLAIGarrison::RuleRangedFoot, EHOLAIDifficulty::Normal, OnlyLancers, None, None, Radius).Num(), 0, "the ranged-foot rule does not send melee units into the Forum");
}
