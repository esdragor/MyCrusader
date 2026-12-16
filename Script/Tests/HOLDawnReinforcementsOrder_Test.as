// FARAMIR-1435d: the Dawn's Reinforcements ORDER (script side of the C++ lot FARAMIR-1435c): the row is coded behind hol.Dawn.Reinforcements (default 0),
// the server routes the row to its own order (HOLFactionPowerServer::IsReinforcementsPower), the order is decided by the REAL chain
// (HOLDawnReinforcements::CanCall over HOLPowerBook::StateOf, HOLFactionResource::TrySpend, HOLGroundAbility::CooldownEndMs), and the button of the
// faction slot launches it at the click (no ground aim: the column stands at the main centre). Values come from the book row, never copied.

namespace ReinforcementsOrderTest
{
	FHOLPowerRow ReinforcementsRow()
	{
		TArray<FHOLPowerRow> On = HOLDawnPowers::RowsWith(true);
		FHOLPowerRow Row;
		if (On.Num() >= 2)
			Row = On[1];
		return Row;
	}

	int SquadPopulation()
	{
		return HOLDawnReinforcements::SquadPopulation(HOLDawnReinforcements::BaseSquadSize(), HOLDawnReinforcements::KnightPopulation());
	}
}

// The row is coded when it exists (the cvar keeps it out of the player's book by default).
void Test_ReinforcementsRowIsCodedBehindTheSwitch(FUnitTest& T)
{
	T.AssertEquals(2, HOLDawnPowers::Rows().Num(), "default Reinforcements 0: the book is the Sacred Light and the Blessed Rampart, no Reinforcements");
	const FHOLPowerRow Row = ReinforcementsOrderTest::ReinforcementsRow();
	T.AssertEquals("DawnReinforcements", Row.Key, "row 1 is the Reinforcements");
	T.AssertTrue(Row.bEffectCoded, "the effect is coded (HOLZoneEffect::StartReinforcements): the book no longer says Soon");
	T.AssertEquals(4, HOLDawnReinforcements::BaseSquadSize(), "default A of Q-aube-renforts-valeurs-0932e: 4 Knights");
}

// The server finds the Reinforcements by the row's key, not by an index copied from the book.
void Test_ReinforcementsPowerIsFoundByKey(FUnitTest& T)
{
	TArray<FHOLPowerRow> On = HOLDawnPowers::RowsWith(true);
	TArray<FHOLPowerRow> Off = HOLDawnPowers::RowsWith(false);
	T.AssertTrue(HOLFactionPowerServer::IsReinforcementsPower(On, 1), "switch on: power 1 is the Reinforcements");
	T.AssertFalse(HOLFactionPowerServer::IsReinforcementsPower(On, 0), "power 0 stays the Sacred Light");
	T.AssertFalse(HOLFactionPowerServer::IsReinforcementsPower(Off, 1), "switch off: no power 1");
	T.AssertFalse(HOLFactionPowerServer::IsReinforcementsPower(On, -1), "no negative index");
}

// An accepted order pays the row's Honor and starts the row's cool-down, written together by the caller (the effect starts first, PutDown rule).
void Test_ReinforcementsOrderAcceptedPaysHonorAndCooldown(FUnitTest& T)
{
	const FHOLPowerRow Row = ReinforcementsOrderTest::ReinforcementsRow();
	const FHOLFactionPowerDecision Decision = HOLFactionPowerServer::ReinforcementDecisionOf(Row, 100, 0, 1000, 2, 10, 50, ReinforcementsOrderTest::SquadPopulation());
	T.AssertTrue(Decision.bAccepted, "tier 2, 100 Honor, room for the squad: accepted");
	T.AssertEquals(100 - Row.Cost, Decision.NewGaugeValue, "the gauge lost exactly the row's cost");
	T.AssertEquals(1000 + Row.CooldownMs, Decision.NewCooldownEndMs, "the cool-down ends one row cool-down after the order");
}

// The whole squad or nothing, and a refusal costs nothing: gauge and cool-down come back unchanged, with the reason of the refusal.
void Test_ReinforcementsOrderRefusalsCostNothing(FUnitTest& T)
{
	const FHOLPowerRow Row = ReinforcementsOrderTest::ReinforcementsRow();
	const int Squad = ReinforcementsOrderTest::SquadPopulation();
	const FHOLFactionPowerDecision Full = HOLFactionPowerServer::ReinforcementDecisionOf(Row, 100, 0, 1000, 2, 50 - Squad + 1, 50, Squad);
	T.AssertFalse(Full.bAccepted, "one place short for the whole squad: refused");
	T.AssertEquals(HOLFactionPowerCast::RefusalPopulation(), Full.Refusal, "the reason is the population");
	T.AssertEquals(100, Full.NewGaugeValue, "no Honor spent");
	T.AssertEquals(0, Full.NewCooldownEndMs, "no cool-down started");
	const FHOLFactionPowerDecision Exact = HOLFactionPowerServer::ReinforcementDecisionOf(Row, 100, 0, 1000, 2, 50 - Squad, 50, Squad);
	T.AssertTrue(Exact.bAccepted, "the whole squad fits exactly: accepted");
	const FHOLFactionPowerDecision Early = HOLFactionPowerServer::ReinforcementDecisionOf(Row, 100, 0, 1000, 1, 0, 50, Squad);
	T.AssertFalse(Early.bAccepted, "tier 1: refused");
	T.AssertEquals(HOLFactionPowerCast::RefusalTier(), Early.Refusal, "the reason is the tier");
	const FHOLFactionPowerDecision Poor = HOLFactionPowerServer::ReinforcementDecisionOf(Row, Row.Cost - 1, 0, 1000, 2, 0, 50, Squad);
	T.AssertEquals(HOLFactionPowerCast::RefusalGaugeShort(), Poor.Refusal, "short Honor: the gauge reason");
	const FHOLFactionPowerDecision Cooling = HOLFactionPowerServer::ReinforcementDecisionOf(Row, 100, 5000, 1000, 2, 0, 50, Squad);
	T.AssertEquals(HOLFactionPowerCast::RefusalCooldown(), Cooling.Refusal, "cool-down not over: the cool-down reason");
	T.AssertEquals(5000, Cooling.NewCooldownEndMs, "the running cool-down is left as it was");
}

// The button: a click on the ready Reinforcements box launches the order at once (no ground aim), a box not ready refuses; the Sacred Light still aims.
void Test_ReinforcementsButtonLaunchesAtTheClick(FUnitTest& T)
{
	TArray<int> Cooldowns;
	Cooldowns.Add(0);
	Cooldowns.Add(0);
	const FHOLFactionSlotView Ready = HOLFactionSlot::Make(EHOLFaction::DawnOrder, HOLFactionResource::Make(100, 0, 100), HOLDawnPowers::RowsWith(true), Cooldowns, 2, false, false);
	const FHOLFactionAimStep Click = HOLFactionAim::OnBoxFor(Ready, -1, 1, 3);
	T.AssertTrue(Click.bSend, "the click sends the order");
	T.AssertEquals(1, Click.PowerIndex, "the order names the Reinforcements");
	T.AssertEquals(3, Click.Slot, "for the clicking slot");
	T.AssertEquals(-1, Click.AimIndex, "no aim is armed");
	const FHOLFactionAimStep Sacred = HOLFactionAim::OnBoxFor(Ready, -1, 0, 3);
	T.AssertFalse(Sacred.bSend, "the Sacred Light still waits for the ground click");
	T.AssertEquals(0, Sacred.AimIndex, "the Sacred Light arms its aim");
	const FHOLFactionSlotView Early = HOLFactionSlot::Make(EHOLFaction::DawnOrder, HOLFactionResource::Make(100, 0, 100), HOLDawnPowers::RowsWith(true), Cooldowns, 1, false, false);
	T.AssertFalse(HOLFactionAim::OnBoxFor(Early, -1, 1, 3).bSend, "tier 1: the box is locked, nothing is sent");
}

// FARAMIR-1435f: a refused Reinforcements order SAYS WHY (population, tier), like the short Honor gauge. The notice key comes from the refusal the order's rule COMPUTED
// (ReinforcementDecisionOf over CanCall), the notice is queued for the clicking slot and read back by TakeNoticeFrom, and nothing was paid.
void Test_ReinforcementsPopulationRefusalSpeaksToThePlayer(FUnitTest& T)
{
	const FHOLPowerRow Row = ReinforcementsOrderTest::ReinforcementsRow();
	const int Squad = ReinforcementsOrderTest::SquadPopulation();
	T.AssertTrue(Squad > 1, "the squad takes several places (else the test proves nothing)");
	const FHOLFactionPowerDecision Full = HOLFactionPowerServer::ReinforcementDecisionOf(Row, 100, 0, 1000, 2, 50 - Squad + 1, 50, Squad);
	T.AssertFalse(Full.bAccepted, "one place short for the whole squad: refused");
	T.AssertEquals(HOLFactionPowerCast::RefusalPopulation(), Full.Refusal, "the reason is the population");
	T.AssertEquals(100, Full.NewGaugeValue, "a refusal costs no Honor");
	T.AssertEquals("PowerRefusedPopulation", HOLFactionPowerServer::RefusalNoticeKeyOf(Full.Refusal), "the population refusal has its own notice");
	T.AssertTrue(HOLFactionPowerServer::RefusalNoticeTextOf(Full.Refusal).ToString().Len() > 0, "the notice has a text in the current language");
	TArray<FHOLPendingNotice> Notices;
	T.AssertTrue(HOLFactionPowerServer::RaiseRefusalNotice(Notices, 3, Full.Refusal), "the refusal is queued as a notice");
	T.AssertEquals(HOLFactionPowerCast::RefusalPopulation(), HOLFactionPowerServer::TakeNoticeFrom(Notices, 3), "the clicking slot reads the population refusal");
	const FHOLFactionPowerDecision Fits = HOLFactionPowerServer::ReinforcementDecisionOf(Row, 100, 0, 1000, 2, 50 - Squad, 50, Squad);
	T.AssertTrue(Fits.bAccepted, "the whole squad fits: accepted");
	T.AssertEquals("", HOLFactionPowerServer::RefusalNoticeKeyOf(Fits.Refusal), "an accepted order raises no notice");
}

void Test_ReinforcementsTierRefusalSpeaksToThePlayer(FUnitTest& T)
{
	const FHOLPowerRow Row = ReinforcementsOrderTest::ReinforcementsRow();
	const FHOLFactionPowerDecision Early = HOLFactionPowerServer::ReinforcementDecisionOf(Row, 100, 0, 1000, 1, 0, 50, ReinforcementsOrderTest::SquadPopulation());
	T.AssertFalse(Early.bAccepted, "tier 1: the power is locked");
	T.AssertEquals(HOLFactionPowerCast::RefusalTier(), Early.Refusal, "the reason is the tier");
	T.AssertEquals(100, Early.NewGaugeValue, "a refusal costs no Honor");
	T.AssertEquals("PowerRefusedTier", HOLFactionPowerServer::RefusalNoticeKeyOf(Early.Refusal), "the tier refusal has its own notice");
	T.AssertTrue(HOLFactionPowerServer::RefusalNoticeTextOf(Early.Refusal).ToString().Len() > 0, "the notice has a text in the current language");
	TArray<FHOLPendingNotice> Notices;
	T.AssertTrue(HOLFactionPowerServer::RaiseRefusalNotice(Notices, 2, Early.Refusal), "the refusal is queued as a notice");
	T.AssertEquals(0, HOLFactionPowerServer::TakeNoticeFrom(Notices, 3), "another slot reads nothing");
	T.AssertEquals(HOLFactionPowerCast::RefusalTier(), HOLFactionPowerServer::TakeNoticeFrom(Notices, 2), "the clicking slot reads the tier refusal");
}

// FARAMIR-1435f: "Renforts aguerris" (row 9, Captain family) is found in the hero's picks and adds one Knight to the squad the order asks the population for.
void Test_ReinforcementsVeteranTalentIsFoundInThePicks(FUnitTest& T)
{
	TArray<int> Seven;
	for (int Each = 0; Each < 7; Each++)
		Seven.Add(1);
	T.AssertFalse(HOLDawnReinforcements::HasVeteranTalent(Seven), "seven picks: row 9 is not taken yet");
	TArray<int> Captain = Seven;
	Captain.Add(1);
	T.AssertTrue(HOLDawnReinforcements::HasVeteranTalent(Captain), "the eighth pick (row 9) in the Captain family: Renforts aguerris");
	TArray<int> Guardian = Seven;
	Guardian.Add(0);
	T.AssertFalse(HOLDawnReinforcements::HasVeteranTalent(Guardian), "row 9 taken in another family: no Renforts aguerris");
	T.AssertEquals(HOLDawnReinforcements::BaseSquadSize(), HOLDawnReinforcements::SquadSizeForPicks(Seven), "no talent: the base squad");
	T.AssertEquals(HOLDawnReinforcements::BaseSquadSize() + 1, HOLDawnReinforcements::SquadSizeForPicks(Captain), "the talent: +1 Knight");
}

void Test_ReinforcementsVeteranSquadNeedsOnePlaceMore(FUnitTest& T)
{
	const FHOLPowerRow Row = ReinforcementsOrderTest::ReinforcementsRow();
	TArray<int> Picks;
	for (int Each = 0; Each < 8; Each++)
		Picks.Add(1);
	const int Per = HOLDawnReinforcements::KnightPopulation();
	const int Plain = HOLDawnReinforcements::SquadPopulation(HOLDawnReinforcements::BaseSquadSize(), Per);
	const int Veteran = HOLDawnReinforcements::SquadPopulation(HOLDawnReinforcements::SquadSizeForPicks(Picks), Per);
	T.AssertEquals(Plain + Per, Veteran, "the veteran squad takes one Knight's place more");
	// Exactly room for the plain squad: it is accepted, the veteran squad is refused for the population.
	const FHOLFactionPowerDecision PlainOrder = HOLFactionPowerServer::ReinforcementDecisionOf(Row, 100, 0, 1000, 2, 50 - Plain, 50, Plain);
	T.AssertTrue(PlainOrder.bAccepted, "room for the plain squad: accepted");
	const FHOLFactionPowerDecision VeteranOrder = HOLFactionPowerServer::ReinforcementDecisionOf(Row, 100, 0, 1000, 2, 50 - Plain, 50, Veteran);
	T.AssertFalse(VeteranOrder.bAccepted, "the same room is one place short for the veteran squad");
	T.AssertEquals(HOLFactionPowerCast::RefusalPopulation(), VeteranOrder.Refusal, "the reason is the population");
}
