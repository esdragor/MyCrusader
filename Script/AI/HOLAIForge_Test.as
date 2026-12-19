// The AI's Forge, alone (HOLAIForge.as, prio:253 (2), D696, FARAMIR-V4A): when it places its Forge. The values asserted come from the rule
// (CountForges, WantsForge) read on a real summary, not from a constant copied here.

FHOLAISummary ForgeSummary(int Tier, bool bHasCentre, int Wood)
{
	FHOLAISummary Summary;
	Summary.Tier = Tier;
	Summary.bHasCentre = bHasCentre;
	Summary.Wood.Stock = Wood;
	return Summary;
}

FHOLAIBuilding ForgeBuilding(FName Type, bool bFinished)
{
	FHOLAIBuilding Building;
	Building.TypeName = Type;
	Building.State = bFinished ? EHOLConstructionState::Finished : EHOLConstructionState::UnderConstruction;
	return Building;
}

// D696: every level builds a Forge (Easy "the Forge only", Normal and Hard everything): the rule has no difficulty switch, a slot with the tier,
// a centre and 150 wood and no Forge wants one.
void Test_AIForgeIsWantedOnceTheTierIsOpen(FUnitTest& T)
{
	FHOLAIForgeSettings Rule;
	FHOLAISummary Summary = ForgeSummary(Rule.BuildTier, true, 150);
	T.AssertTrue(HOLAIForge::WantsForge(Rule, Summary, 150), "tier open, centre, the exact wood: it places its Forge");
	T.AssertEquals(0, HOLAIForge::CountForges(Summary), "no building: no Forge counted");
}

// Finished or under way, a Forge is counted and holds the next one back; other buildings do not count.
void Test_AIForgeStopsAtOne(FUnitTest& T)
{
	FHOLAIForgeSettings Rule;
	FHOLAISummary Summary = ForgeSummary(Rule.BuildTier, true, 400);
	Summary.Buildings.Add(ForgeBuilding(n"Farm", true));
	T.AssertEquals(0, HOLAIForge::CountForges(Summary), "a Farm is not a Forge");
	T.AssertTrue(HOLAIForge::WantsForge(Rule, Summary, 150), "a Farm only: still wants a Forge");
	Summary.Buildings.Add(ForgeBuilding(n"Forge", false));
	T.AssertEquals(1, HOLAIForge::CountForges(Summary), "a Forge under way counts");
	T.AssertFalse(HOLAIForge::WantsForge(Rule, Summary, 150), "one Forge under way: no second");
	Summary.Buildings[1].State = EHOLConstructionState::Finished;
	T.AssertFalse(HOLAIForge::WantsForge(Rule, Summary, 150), "one Forge finished: no second");
}

// Each condition holds it back alone: the tier, no centre, too little wood.
void Test_AIForgeEachConditionHoldsItBack(FUnitTest& T)
{
	FHOLAIForgeSettings Rule;
	T.AssertFalse(HOLAIForge::WantsForge(Rule, ForgeSummary(Rule.BuildTier - 1, true, 400), 150), "tier below the Forge's");
	T.AssertFalse(HOLAIForge::WantsForge(Rule, ForgeSummary(Rule.BuildTier, false, 400), 150), "no centre to build around");
	T.AssertFalse(HOLAIForge::WantsForge(Rule, ForgeSummary(Rule.BuildTier, true, 149), 150), "149 wood for 150");
	T.AssertTrue(HOLAIForge::WantsForge(Rule, ForgeSummary(Rule.BuildTier, true, 150), 150), "the exact wood");
}
