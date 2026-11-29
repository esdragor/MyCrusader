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
	T.AssertEquals(1, HOLDawnPowers::Rows().Num(), "default 0: the book is the Sacred Light alone");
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
