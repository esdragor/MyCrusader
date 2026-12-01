// The AI's Field Chapel, alone (HOLAIChapel.as, ELROND-1455): it asks for the placement when the Dawn seat chose option B (Chapelle de campagne) at tier 1,
// has no Chapel yet and can pay. The lane is read through the SAME gate as the server's refusal of a placement (HOLSpecBuildingUnlock::CanBuild), so the
// AI never asks for an order the server would refuse.

FHOLSpecializationView ChapelView(int Tier1Option)
{
	FHOLSpecializationView View;
	View.Chosen.Add(-1);
	View.Chosen.Add(Tier1Option);
	return View;
}

// Option B chosen, no Chapel, an enemy centre known, the wood: it places one.
void Test_AIChapelWantedWithTheChapelLane(FUnitTest& T)
{
	FHOLAIChapelSettings Rule;
	const bool bWants = HOLAIChapel::WantsChapel(Rule, EHOLFaction::DawnOrder, ChapelView(HOLSpecBuildingUnlock::FieldChapelOption), 0, true, 400, 150);
	T.AssertTrue(bWants, "Dawn, option B at tier 1, no Chapel, 400 wood for 150: it places the Field Chapel");
}

// Not before the lane: nothing chosen, or option A (Bastion de l'Aube), or another faction's seat.
void Test_AIChapelNotWithoutTheChapelLane(FUnitTest& T)
{
	FHOLAIChapelSettings Rule;
	T.AssertFalse(HOLAIChapel::WantsChapel(Rule, EHOLFaction::DawnOrder, ChapelView(HOLSpecialization::None), 0, true, 400, 150), "no tier 1 option chosen: no Chapel");
	T.AssertFalse(HOLAIChapel::WantsChapel(Rule, EHOLFaction::DawnOrder, ChapelView(0), 0, true, 400, 150), "option A (Bastion de l'Aube): no Chapel");
	T.AssertFalse(HOLAIChapel::WantsChapel(Rule, EHOLFaction::Templars, ChapelView(HOLSpecBuildingUnlock::FieldChapelOption), 0, true, 400, 150), "a Templars seat never places the Dawn's Chapel");
}

// Not a second time: the Chapel finished or under way counts.
void Test_AIChapelNotTwice(FUnitTest& T)
{
	FHOLAIChapelSettings Rule;
	T.AssertFalse(HOLAIChapel::WantsChapel(Rule, EHOLFaction::DawnOrder, ChapelView(HOLSpecBuildingUnlock::FieldChapelOption), 1, true, 400, 150), "one Chapel stands or is under way: no second");
}

// Not without resources, and not without a centre; the exact wood passes.
void Test_AIChapelNeedsTheWoodAndACentre(FUnitTest& T)
{
	FHOLAIChapelSettings Rule;
	const FHOLSpecializationView View = ChapelView(HOLSpecBuildingUnlock::FieldChapelOption);
	T.AssertFalse(HOLAIChapel::WantsChapel(Rule, EHOLFaction::DawnOrder, View, 0, true, 149, 150), "149 wood for 150: not yet");
	T.AssertTrue(HOLAIChapel::WantsChapel(Rule, EHOLFaction::DawnOrder, View, 0, true, 150, 150), "the exact wood passes");
	T.AssertFalse(HOLAIChapel::WantsChapel(Rule, EHOLFaction::DawnOrder, View, 0, false, 400, 150), "no centre to build around: no Chapel");
}
