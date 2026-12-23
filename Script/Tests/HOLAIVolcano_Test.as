// The AI and the volcano (V11, D427): when a slot asks for the evacuation of its units out of a flow's corridor. HOLAIVolcano (Script/AI/HOLAIVolcano.as)
// is pure; the site views are the game's own struct (FHOLVolcanoSiteView).

FHOLVolcanoSiteView SiteIn(int Phase, int SecondsToErupt)
{
	FHOLVolcanoSiteView View;
	View.Phase = Phase;
	View.SecondsToErupt = SecondsToErupt;
	View.FlowIndex = 0;
	return View;
}

TArray<FHOLVolcanoSiteView> OneSite(int Phase, int SecondsToErupt)
{
	TArray<FHOLVolcanoSiteView> Sites;
	Sites.Add(SiteIn(Phase, SecondsToErupt));
	return Sites;
}

// Normal and Hard leave as soon as the alert begins, however far the lava is.
void Test_AIVolcanoNormalAndHardEvacuateAtTheAlert(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	const bool bNormal = HOLAIVolcano::ShouldEvacuate(EHOLAIDifficulty::Normal, OneSite(2, 80), Data);
	const bool bHard = HOLAIVolcano::ShouldEvacuate(EHOLAIDifficulty::Hard, OneSite(2, 80), Data);
	T.AssertTrue(bNormal, "Normal leaves at once, 80 s before the lava");
	T.AssertTrue(bHard, "Hard leaves at once, 80 s before the lava");
}

// Easy evacuates late (D427): nothing while the alert is long, the order once few seconds are left.
void Test_AIVolcanoEasyEvacuatesLate(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	const bool bEarly = HOLAIVolcano::ShouldEvacuate(EHOLAIDifficulty::Easy, OneSite(2, 80), Data);
	const bool bLate = HOLAIVolcano::ShouldEvacuate(EHOLAIDifficulty::Easy, OneSite(2, 15), Data);
	T.AssertFalse(bEarly, "Easy stays put 80 s before the lava");
	T.AssertTrue(bLate, "Easy leaves with 15 s left");
}

// Whatever the level, the lava on the move is no time to wait.
void Test_AIVolcanoEveryLevelEvacuatesWhileErupting(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	const bool bEasy = HOLAIVolcano::ShouldEvacuate(EHOLAIDifficulty::Easy, OneSite(3, -1), Data);
	const bool bHard = HOLAIVolcano::ShouldEvacuate(EHOLAIDifficulty::Hard, OneSite(3, -1), Data);
	T.AssertTrue(bEasy, "Easy leaves while the lava runs");
	T.AssertTrue(bHard, "Hard leaves while the lava runs");
}

// Nothing to leave while the sites sleep, wait, cool or rest; the late threshold is the data's (a longer one makes Easy leave earlier).
void Test_AIVolcanoQuietSitesAskNothing(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	const bool bArmed = HOLAIVolcano::ShouldEvacuate(EHOLAIDifficulty::Hard, OneSite(1, -1), Data);
	const bool bCooling = HOLAIVolcano::ShouldEvacuate(EHOLAIDifficulty::Hard, OneSite(4, -1), Data);
	const bool bNoSite = HOLAIVolcano::ShouldEvacuate(EHOLAIDifficulty::Hard, TArray<FHOLVolcanoSiteView>(), Data);
	T.AssertFalse(bArmed, "an armed site asks nothing");
	T.AssertFalse(bCooling, "a cooling site asks nothing");
	T.AssertFalse(bNoSite, "no site asks nothing");
	FHOLAIVolcanoData Longer;
	Longer.EasyLateSeconds = 50.f;
	const bool bEasyLonger = HOLAIVolcano::ShouldEvacuate(EHOLAIDifficulty::Easy, OneSite(2, 40), Longer);
	T.AssertTrue(bEasyLonger, "Easy leaves at 40 s when its late threshold is 50 s");
}

// One site's layout: a straight flow along X from the crater (0, 0) to (20000, 0).
TArray<FHOLVolcanoSiteLayout> OneLayout()
{
	FHOLVolcanoFlowLine Line;
	Line.Points.Add(FVector(0.f, 0.f, 0.f));
	Line.Points.Add(FVector(20000.f, 0.f, 0.f));
	FHOLVolcanoSiteLayout Layout;
	Layout.Flows.Add(Line);
	TArray<FHOLVolcanoSiteLayout> Layouts;
	Layouts.Add(Layout);
	return Layouts;
}

// While the next eruption window is far (the flow cooling or the site at rest), a deposit on the slope (near the flow's line) weighs more; one far from it does not.
void Test_AIVolcanoSlopeDepositWeighsWhileTheWindowIsFar(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	const float NearRest = HOLAIVolcano::SlopeBonus(OneSite(5, -1), OneLayout(), FVector(10000.f, 2500.f, 0.f), Data);
	const float NearCooling = HOLAIVolcano::SlopeBonus(OneSite(4, -1), OneLayout(), FVector(10000.f, 2500.f, 0.f), Data);
	const float FarRest = HOLAIVolcano::SlopeBonus(OneSite(5, -1), OneLayout(), FVector(10000.f, 9000.f, 0.f), Data);
	T.AssertEquals(Data.SlopeBonus, NearRest, "a slope deposit weighs at rest");
	T.AssertEquals(Data.SlopeBonus, NearCooling, "a slope deposit weighs while the flow cools");
	T.AssertEquals(0.f, FarRest, "a deposit 90 m from the flow is not on the slope");
}

// The AI leaves the slopes at the alert and does not settle there while the window is near: no weight in the alert, the eruption, or the armed wait.
void Test_AIVolcanoSlopeDepositIgnoredWhileTheWindowIsNear(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	const float Warning = HOLAIVolcano::SlopeBonus(OneSite(2, 80), OneLayout(), FVector(10000.f, 2500.f, 0.f), Data);
	const float Erupting = HOLAIVolcano::SlopeBonus(OneSite(3, -1), OneLayout(), FVector(10000.f, 2500.f, 0.f), Data);
	const float Armed = HOLAIVolcano::SlopeBonus(OneSite(1, -1), OneLayout(), FVector(10000.f, 2500.f, 0.f), Data);
	const float NoSite = HOLAIVolcano::SlopeBonus(TArray<FHOLVolcanoSiteView>(), TArray<FHOLVolcanoSiteLayout>(), FVector(10000.f, 2500.f, 0.f), Data);
	T.AssertEquals(0.f, Warning, "no slope weight in the alert");
	T.AssertEquals(0.f, Erupting, "no slope weight in the eruption");
	T.AssertEquals(0.f, Armed, "no slope weight while the alert can start");
	T.AssertEquals(0.f, NoSite, "no slope weight without a site");
}

FHOLAISourceNear SourceAt(int Index, float X, float Y)
{
	FHOLAISourceNear Source;
	Source.SourceIndex = Index;
	Source.Location = FVector(X, Y, 0.f);
	return Source;
}

// The real chain of the choice (ELROND-1940): the sources of a resource, read with the site views and the layouts, come back with the slope ones first while the
// window is far, the others keeping their order; in the alert (or with no site) the order is left alone.
void Test_AIVolcanoOrderSourcesPutsTheSlopeFirstWhileTheWindowIsFar(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	TArray<FHOLAISourceNear> Sources;
	Sources.Add(SourceAt(10, 10000.f, 9000.f));
	Sources.Add(SourceAt(11, 10000.f, 2500.f));
	Sources.Add(SourceAt(12, 3000.f, 9000.f));
	Sources.Add(SourceAt(13, 15000.f, -1500.f));

	const TArray<FHOLAISourceNear> AtRest = HOLAIVolcano::OrderSources(OneSite(5, -1), OneLayout(), TArray<FHOLVolcanoFreshView>(), Sources, Data);
	T.AssertEquals(4, AtRest.Num(), "no source is lost");
	T.AssertEquals(11, AtRest[0].SourceIndex, "the first slope source leads at rest");
	T.AssertEquals(13, AtRest[1].SourceIndex, "the second slope source follows");
	T.AssertEquals(10, AtRest[2].SourceIndex, "the first off-slope source keeps its place after them");
	T.AssertEquals(12, AtRest[3].SourceIndex, "the second off-slope source closes");

	const TArray<FHOLAISourceNear> InAlert = HOLAIVolcano::OrderSources(OneSite(2, 60), OneLayout(), TArray<FHOLVolcanoFreshView>(), Sources, Data);
	T.AssertEquals(10, InAlert[0].SourceIndex, "in the alert the order is left alone");
	const TArray<FHOLAISourceNear> NoSite = HOLAIVolcano::OrderSources(TArray<FHOLVolcanoSiteView>(), TArray<FHOLVolcanoSiteLayout>(), TArray<FHOLVolcanoFreshView>(), Sources, Data);
	T.AssertEquals(10, NoSite[0].SourceIndex, "without a site the order is left alone");
}

// The sources are visited slope first: the order of the source indexes by weight, the heaviest first, the ones of equal weight keeping their order.
void Test_AIVolcanoSlopeSourcesComeFirst(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	TArray<float> Weights;
	Weights.Add(0.f);
	Weights.Add(Data.SlopeBonus);
	Weights.Add(0.f);
	Weights.Add(Data.SlopeBonus);
	const TArray<int> Order = HOLAIVolcano::SlopeFirstOrder(Weights);
	T.AssertEquals(4, Order.Num(), "every source is in the order");
	T.AssertEquals(1, Order[0], "the first slope source leads");
	T.AssertEquals(3, Order[1], "the second slope source follows");
	T.AssertEquals(0, Order[2], "the first off-slope source comes next");
	T.AssertEquals(2, Order[3], "the second off-slope source closes");

	TArray<float> Flat;
	Flat.Add(0.f);
	Flat.Add(0.f);
	Flat.Add(0.f);
	const TArray<int> Same = HOLAIVolcano::SlopeFirstOrder(Flat);
	T.AssertEquals(0, Same[0], "with no slope weight the order is left alone (first)");
	T.AssertEquals(2, Same[2], "with no slope weight the order is left alone (last)");
}

// One site's fresh deposit as the registry gives it (GetFreshDeposit): present, at Where.
TArray<FHOLVolcanoFreshView> OneFresh(bool bPresent, float X, float Y)
{
	FHOLVolcanoFreshView View;
	View.bPresent = bPresent;
	View.Location = FVector(X, Y, 0.f);
	TArray<FHOLVolcanoFreshView> List;
	List.Add(View);
	return List;
}

// Once the lava has cooled (or the site is at rest) the fresh deposit weighs more than a plain slope deposit; one elsewhere, or none yet, does not (ELROND-2140, D427).
void Test_AIVolcanoFreshDepositWeighsOnceTheLavaCooled(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	const FVector Where(15000.f, -1500.f, 0.f);
	const float Cooling = HOLAIVolcano::FreshBonus(OneSite(4, -1), OneFresh(true, 15000.f, -1500.f), Where, Data);
	const float Rest = HOLAIVolcano::FreshBonus(OneSite(5, -1), OneFresh(true, 15100.f, -1500.f), Where, Data);
	const float Elsewhere = HOLAIVolcano::FreshBonus(OneSite(5, -1), OneFresh(true, 15000.f, -1500.f), FVector(10000.f, 2500.f, 0.f), Data);
	const float NoneYet = HOLAIVolcano::FreshBonus(OneSite(4, -1), OneFresh(false, 15000.f, -1500.f), Where, Data);
	const float InAlert = HOLAIVolcano::FreshBonus(OneSite(2, 60), OneFresh(true, 15000.f, -1500.f), Where, Data);
	T.AssertEquals(Data.FreshBonus, Cooling, "the fresh deposit weighs while the flow cools");
	T.AssertEquals(Data.FreshBonus, Rest, "a source 1 m from the registry's location is the fresh deposit, at rest");
	T.AssertEquals(0.f, Elsewhere, "a deposit 50 m away is not the fresh one");
	T.AssertEquals(0.f, NoneYet, "no weight before the flow has left its deposit");
	T.AssertEquals(0.f, InAlert, "no run to the fresh deposit in the alert: the AI leaves the slopes");
	T.AssertTrue(Data.FreshBonus > Data.SlopeBonus, "the fresh deposit outweighs a plain slope deposit");
}

// The real chain of the choice: the fresh deposit leads the order (above the plain slope sources) once the lava has cooled; before it exists, or in the alert, it does not.
void Test_AIVolcanoOrderSourcesRunsToTheFreshDeposit(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	TArray<FHOLAISourceNear> Sources;
	Sources.Add(SourceAt(10, 10000.f, 9000.f));
	Sources.Add(SourceAt(11, 10000.f, 2500.f));
	Sources.Add(SourceAt(13, 15000.f, -1500.f));

	const TArray<FHOLAISourceNear> Cooled = HOLAIVolcano::OrderSources(OneSite(4, -1), OneLayout(), OneFresh(true, 15000.f, -1500.f), Sources, Data);
	T.AssertEquals(3, Cooled.Num(), "no source is lost");
	T.AssertEquals(13, Cooled[0].SourceIndex, "the fresh deposit leads once the lava has cooled");
	T.AssertEquals(11, Cooled[1].SourceIndex, "the plain slope source follows");
	T.AssertEquals(10, Cooled[2].SourceIndex, "the off-slope source closes");

	const TArray<FHOLAISourceNear> NoFresh = HOLAIVolcano::OrderSources(OneSite(4, -1), OneLayout(), OneFresh(false, 15000.f, -1500.f), Sources, Data);
	T.AssertEquals(11, NoFresh[0].SourceIndex, "with no fresh deposit the slope order stands (first slope source)");
	T.AssertEquals(13, NoFresh[1].SourceIndex, "with no fresh deposit the slope order stands (second slope source)");

	const TArray<FHOLAISourceNear> InAlert = HOLAIVolcano::OrderSources(OneSite(2, 60), OneLayout(), OneFresh(true, 15000.f, -1500.f), Sources, Data);
	T.AssertEquals(10, InAlert[0].SourceIndex, "in the alert the order is left alone");
}

FHOLAIUnit ArmyUnit(int Id, FName Type, int GarrisonKind)
{
	FHOLAIUnit Unit;
	Unit.Id = Id;
	Unit.Type = Type;
	Unit.GarrisonKind = GarrisonKind;
	return Unit;
}

TArray<FHOLAIUnit> MixedArmy()
{
	TArray<FHOLAIUnit> Army;
	Army.Add(ArmyUnit(31, n"Spearman", 0));
	Army.Add(ArmyUnit(32, n"LightCavalry", 2));
	Army.Add(ArmyUnit(33, n"Archer", 1));
	Army.Add(ArmyUnit(34, n"LightCavalry", 2));
	return Army;
}

// The bait (ELROND-2240, Q-volcan-ia-appat-2215: Q1 = A, Q2 = B). Hard, 20 s before the lava (BaitLeaveSeconds 15 + BaitLeadSeconds 5): one light cavalryman walks to the start
// of the track, 50 m along the flow's line from the crater; the order carries the unit and the point.
void Test_AIVolcanoBaitIsOneLightCavalryOnTheTrackStart(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	const FHOLAIBaitPlan Plan = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 20), OneLayout(), MixedArmy(), Data);
	T.AssertTrue(Plan.bSend, "Hard sends a bait 20 s before the lava");
	T.AssertEquals(1, Plan.UnitIds.Num(), "one bait unit");
	if (Plan.UnitIds.Num() == 1)
	{
		T.AssertEquals(32, Plan.UnitIds[0], "the first light cavalryman, not the spearman before him");
	}
	T.AssertEquals(5000.f, Plan.Target.X, "50 m along the flow from the crater");
	T.AssertEquals(0.f, Plan.Target.Y, "on the line");
}

// With no cavalry the first soldier of the army serves; two bait units take the cavalry first, then the others.
void Test_AIVolcanoBaitFallsBackToTheFirstSoldier(FUnitTest& T)
{
	TArray<FHOLAIUnit> Foot;
	Foot.Add(ArmyUnit(41, n"Spearman", 0));
	Foot.Add(ArmyUnit(42, n"Archer", 1));
	const FHOLAIVolcanoData Data;
	const FHOLAIBaitPlan Plan = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 18), OneLayout(), Foot, Data);
	T.AssertTrue(Plan.bSend, "a bait is sent without cavalry");
	if (Plan.UnitIds.Num() == 1)
	{
		T.AssertEquals(41, Plan.UnitIds[0], "the first soldier serves");
	}
	FHOLAIVolcanoData Two;
	Two.BaitUnits = 2;
	const FHOLAIBaitPlan TwoPlan = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 20), OneLayout(), MixedArmy(), Two);
	T.AssertEquals(2, TwoPlan.UnitIds.Num(), "BaitUnits 2: two units");
	if (TwoPlan.UnitIds.Num() == 2)
	{
		T.AssertEquals(32, TwoPlan.UnitIds[0], "the cavalry first");
		T.AssertEquals(34, TwoPlan.UnitIds[1], "the second cavalryman");
	}
}

// ELROND-1100 (D1110, Q-volcan-appat-changement-unite = B): ONE bait per alert. Two foot soldiers, no cavalry: the far one (id 52, 21000 cm, 30 s walk) opens its window first and is
// ordered at 40 s; the near one (id 51, 7000 cm, 10 s walk, FIRST in the army) opens its own at 31 s. The brain keeps the identifier it ordered: from then on the plan still names 52 and
// never 51 (volcano_natural: unit 24 was recalled by unit 20 at 27 s, two units went to the band).
void Test_AIVolcanoBaitKeepsTheUnitItOrdered(FUnitTest& T)
{
	TArray<FHOLAIUnit> Army;
	FHOLAIUnit Near = ArmyUnit(51, n"Spearman", 0);
	Near.Location = FVector(12000.f, 0.f, 0.f);
	FHOLAIUnit Far = ArmyUnit(52, n"Spearman", 0);
	Far.Location = FVector(26000.f, 0.f, 0.f);
	Army.Add(Near);
	Army.Add(Far);
	const FHOLAIVolcanoData Data;
	const FHOLAIBaitPlan First = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 40), OneLayout(), Army, Data);
	T.AssertEquals(1, First.UnitIds.Num(), "40 s: only the far soldier's window is open");
	if (First.UnitIds.Num() != 1)
	{
		return;
	}
	T.AssertEquals(52, First.UnitIds[0], "the far soldier is ordered first");
	const FHOLAIBaitPlan Later = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 30), OneLayout(), Army, Data, First.UnitIds);
	T.AssertTrue(Later.bSend, "30 s: the bait is still on its way");
	T.AssertEquals(1, Later.UnitIds.Num(), "one bait unit, not two");
	if (Later.UnitIds.Num() == 1)
	{
		T.AssertEquals(52, Later.UnitIds[0], "the near soldier opened its window at 31 s but does not replace the one ordered");
	}
	// The unit the brain kept is gone (dead, or too far to arrive): another one serves.
	TArray<FHOLAIUnit> WithoutFar;
	WithoutFar.Add(Near);
	const FHOLAIBaitPlan Replaced = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 30), OneLayout(), WithoutFar, Data, First.UnitIds);
	T.AssertEquals(1, Replaced.UnitIds.Num(), "the kept unit is gone: the near soldier serves");
	if (Replaced.UnitIds.Num() == 1)
	{
		T.AssertEquals(51, Replaced.UnitIds[0], "the near soldier replaces a unit that no longer exists");
	}
}

// Hard only, and only in the window: not Easy or Normal, not in the long alert (21 s and more), not once the bait has to leave (15 s and less), not in the eruption,
// not without a flow or without an army.
void Test_AIVolcanoBaitOnlyHardAndOnlyInItsWindow(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	T.AssertFalse(HOLAIVolcano::PlanBait(EHOLAIDifficulty::Normal, OneSite(2, 20), OneLayout(), MixedArmy(), Data).bSend, "Normal sends no bait");
	T.AssertFalse(HOLAIVolcano::PlanBait(EHOLAIDifficulty::Easy, OneSite(2, 20), OneLayout(), MixedArmy(), Data).bSend, "Easy sends no bait");
	T.AssertFalse(HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 28), OneLayout(), MixedArmy(), Data).bSend, "28 s: too early (HALDIR-2045: the window is BaitLeadSeconds 5 s plus the time the unit needs to walk its 50 m from the crater: cavalry 5.7 s, up to 25.7 s; ELROND-1245: the foot soldiers walk at BaitFootSpeed, 7.1 s, up to 27.1 s)");
	T.AssertFalse(HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 15), OneLayout(), MixedArmy(), Data).bSend, "15 s: the bait leaves");
	T.AssertFalse(HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(3, -1), OneLayout(), MixedArmy(), Data).bSend, "no bait in the eruption");
	T.AssertFalse(HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 20), TArray<FHOLVolcanoSiteLayout>(), MixedArmy(), Data).bSend, "no layout, no track");
	T.AssertFalse(HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 20), OneLayout(), TArray<FHOLAIUnit>(), Data).bSend, "no army, no bait");
}
// HALDIR-2045 (prio:323, cause proved by the "volcano bait trace" lines of the scenario volcano_bait): the bait window was a fixed 5 s, but the light cavalryman starts 72 m from
// the track and walks 8.8 m/s: sent at 20 s it was still 29 m away at 15 s, entered the lava corridor's margin at 13 s and was recalled there, never on the orange band.
// The first thought that sends the bait must leave it time to ARRIVE: it stands on the target at least BaitLeadSeconds - 1 s before it has to leave (thoughts one second apart).
void Test_AIVolcanoBaitArrivesOnTheTrackBeforeItLeaves(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	TArray<FHOLAIUnit> Army = MixedArmy();
	for (int Index = 0; Index < Army.Num(); Index++)
	{
		Army[Index].Location = FVector(12000.f, 0.f, 0.f);
	}
	float FirstSent = -1.f;
	for (int Seconds = 45; Seconds > 15 && FirstSent < 0.f; Seconds--)
	{
		if (HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, Seconds), OneLayout(), Army, Data).bSend)
		{
			FirstSent = float(Seconds);
		}
	}
	T.AssertTrue(FirstSent > 0.f, "a bait is sent in the alert");
	const FHOLAIBaitPlan Plan = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, int(FirstSent)), OneLayout(), Army, Data);
	const float Travel = (Army[1].Location - Plan.Target).Size() / Data.BaitSpeed;
	const float OnTheTrackAt = FirstSent - Travel;
	T.AssertTrue(OnTheTrackAt - Data.BaitLeaveSeconds >= Data.BaitLeadSeconds - 1.f, f"the bait stands on the track {Data.BaitLeadSeconds} s before it leaves (first sent at {FirstSent} s, there at {OnTheTrackAt} s)");
	T.AssertFalse(HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, int(Data.BaitLeaveSeconds + Data.BaitMaxLeadSeconds) + 1), OneLayout(), Army, Data).bSend, "never earlier than the longest lead");
}

// GLORFINDEL-1156 (prio:323, cause seen in the log of volcano_bait: "volcano bait trace ... unit 17" at 8900 -5000 +-110 cm from 20 s to 15 s, 8 reversals, and ~36 "sent to" lines
// for it): the brain thinks every 5 steps and PlanBait named the bait again while it already stood on the target, so the move order was reissued to the point it was standing on and
// the cavalryman paced across it. A bait that stands on the target (within BaitArriveDistance) is not sent again, and no other soldier takes its place (it still counts as the bait).
void Test_AIVolcanoBaitIsNotSentAgainOnceOnTheTarget(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	TArray<FHOLAIUnit> Army = MixedArmy();
	const FHOLAIBaitPlan Away = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 20), OneLayout(), Army, Data);
	T.AssertTrue(Away.bSend, "the bait is sent while it walks");
	Army[1].Location = FVector(Away.Target.X + 100.f, Away.Target.Y - 100.f, 0.f);
	const FHOLAIBaitPlan There = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 20), OneLayout(), Army, Data);
	T.AssertFalse(There.bSend, "the bait stands on the target 1.4 m away: no order again (it paced across the point)");
	T.AssertEquals(0, There.UnitIds.Num(), "and no other soldier takes its place");
	Army[1].Location = FVector(Away.Target.X + 1500.f, Away.Target.Y, 0.f);
	T.AssertTrue(HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 20), OneLayout(), Army, Data).bSend, "15 m away it is still sent");
}

// ELROND-2015d (prio:64, cause seen in the "volcano bait trace" lines of volcano_bait 2026-12-22 21:06: branch bait, bait, evacuate, evacuate every second from 25 s, "window margin" -0.3 -> +0.2 s inside
// each second): the view's seconds are CeilToInt of the true time (a staircase, 1 s steps) while the bait's walk time shrinks continuously, so the test Seconds - Leave <= Lead + Travel held for the first
// two thoughts of a second and lapsed for the last two: the bait was dropped, the C++ evacuation recalled it as soon as it entered the corridor (sec 21, "1 of 1 units leave the corridor", HUD 0:21 not 0:13).
// The brain thinks four times a second; a bait that walks at BaitSpeed from far away stays in charge (no evacuation) in every thought of its window, until it has to leave.
void Test_AIVolcanoWalkingBaitIsNeverDroppedBetweenTwoSeconds(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	TArray<FHOLAIUnit> Army = MixedArmy();
	Army[1].Location = FVector(13000.f, 0.f, 0.f);
	bool bInCharge = false;
	int Dropped = 0;
	int Thoughts = 0;
	for (int Quarter = 0; Quarter < 56; Quarter++)
	{
		const float TrueSeconds = 30.f - float(Quarter) * 0.25f;
		if (TrueSeconds <= Data.BaitLeaveSeconds + 1.f)
		{
			break;
		}
		const FHOLAIBaitPlan Plan = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, Math::CeilToInt(TrueSeconds)), OneLayout(), Army, Data);
		if (Plan.bHold)
		{
			bInCharge = true;
			Thoughts++;
		}
		else if (bInCharge)
		{
			Dropped++;
		}
		if (Plan.bSend)
		{
			const FVector ToTarget = Plan.Target - Army[1].Location;
			const float Step = Data.BaitSpeed * 0.25f;
			Army[1].Location = ToTarget.Size() <= Step ? Plan.Target : Army[1].Location + ToTarget.GetSafeNormal() * Step;
		}
	}
	T.AssertTrue(Thoughts > 20, f"the bait was in charge for many thoughts ({Thoughts})");
	T.AssertEquals(0, Dropped, "a bait in charge is never dropped between two seconds of the view (the C++ evacuation recalled it, sec 21)");
}

// ELROND-2015 (prio:64, cause seen in the log of volcano_bait 2026-12-22 20:07: "Volcano evacuation ... 1 of 1 units leave the corridor" at sec 20, the HUD said 0:20 and was right, not 13 s):
// the bait that ARRIVED on the target is not ordered again (GLORFINDEL-1156), so the brain saw "no bait order" and ran the C++ evacuation, which recalled it out of the corridor at once; the
// next thought sent it back, and it paced between the bait and the evacuation from 20 s to 15 s without ever standing on the band. In the bait's window (15 s < seconds <= 20 s + its walk)
// a bait in charge, walking or arrived, means no evacuation; at 15 s the ordinary evacuation resumes and brings it home.
void Test_AIVolcanoArrivedBaitIsNotEvacuatedBeforeItLeaves(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	TArray<FHOLAIUnit> Army = MixedArmy();
	const FHOLAIBaitPlan Away = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 20), OneLayout(), Army, Data);
	T.AssertFalse(HOLAIVolcano::ShouldEvacuateNow(EHOLAIDifficulty::Hard, OneSite(2, 20), Data, Away), "the bait walks: no evacuation in the window");
	Army[1].Location = FVector(Away.Target.X + 100.f, Away.Target.Y - 100.f, 0.f);
	const FHOLAIBaitPlan There = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 20), OneLayout(), Army, Data);
	T.AssertFalse(There.bSend, "arrived: no order");
	T.AssertFalse(HOLAIVolcano::ShouldEvacuateNow(EHOLAIDifficulty::Hard, OneSite(2, 20), Data, There), "the bait stands on the track at 20 s: it is not evacuated (it was, at once)");
	T.AssertFalse(HOLAIVolcano::ShouldEvacuateNow(EHOLAIDifficulty::Hard, OneSite(2, 16), Data, HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 16), OneLayout(), Army, Data)), "still on the track at 16 s");
	const FHOLAIBaitPlan Gone = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 15), OneLayout(), Army, Data);
	T.AssertTrue(HOLAIVolcano::ShouldEvacuateNow(EHOLAIDifficulty::Hard, OneSite(2, 15), Data, Gone), "at 15 s the evacuation resumes and brings the bait home");
	T.AssertTrue(HOLAIVolcano::ShouldEvacuateNow(EHOLAIDifficulty::Normal, OneSite(2, 20), Data, HOLAIVolcano::PlanBait(EHOLAIDifficulty::Normal, OneSite(2, 20), OneLayout(), Army, Data)), "Normal has no bait: it evacuates as before");
}

// ELROND-2015 (prio:64, point 3, tuning by SWEEP, not one value at a time): BaitStartDistance 20 / 50 / 80 m x BaitLeadSeconds 3 / 5 / 8 s, the unit 120 m from the crater's line (the
// distance the volcano_bait run measured, 880 cm/s): whatever the pair, the first thought that sends the bait leaves it on the target at least Lead - 1 s before it leaves, and from
// then until 15 s the bait holds (no evacuation) and keeps its place (no order again).
void Test_AIVolcanoBaitSweepStandsOnTheTrackAndHolds(FUnitTest& T)
{
	TArray<float> Starts;
	Starts.Add(2000.f);
	Starts.Add(5000.f);
	Starts.Add(8000.f);
	TArray<float> Leads;
	Leads.Add(3.f);
	Leads.Add(5.f);
	Leads.Add(8.f);
	for (int StartIndex = 0; StartIndex < Starts.Num(); StartIndex++)
	{
		for (int LeadIndex = 0; LeadIndex < Leads.Num(); LeadIndex++)
		{
			FHOLAIVolcanoData Data;
			Data.BaitStartDistance = Starts[StartIndex];
			Data.BaitLeadSeconds = Leads[LeadIndex];
			TArray<FHOLAIUnit> Army = MixedArmy();
			for (int Index = 0; Index < Army.Num(); Index++)
			{
				Army[Index].Location = FVector(12000.f, 0.f, 0.f);
			}
			const FString Tag = f"start {Starts[StartIndex]} cm lead {Leads[LeadIndex]} s: ";
			float FirstSent = -1.f;
			for (int Seconds = 45; Seconds > 15 && FirstSent < 0.f; Seconds--)
			{
				if (HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, Seconds), OneLayout(), Army, Data).bSend)
				{
					FirstSent = float(Seconds);
				}
			}
			T.AssertTrue(FirstSent > 0.f, Tag + "a bait is sent");
			const FHOLAIBaitPlan Plan = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, int(FirstSent)), OneLayout(), Army, Data);
			const float OnTheTrackAt = FirstSent - (Army[1].Location - Plan.Target).Size() / Data.BaitSpeed;
			T.AssertTrue(OnTheTrackAt - Data.BaitLeaveSeconds >= Data.BaitLeadSeconds - 1.f, Tag + f"on the track at {OnTheTrackAt} s, first sent at {FirstSent} s");
			Army[1].Location = Plan.Target;
			const FHOLAIBaitPlan Holds = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 16), OneLayout(), Army, Data);
			T.AssertFalse(Holds.bSend, Tag + "standing on the track: not ordered again");
			T.AssertFalse(HOLAIVolcano::ShouldEvacuateNow(EHOLAIDifficulty::Hard, OneSite(2, 16), Data, Holds), Tag + "and not evacuated at 16 s");
		}
	}
}

// ELROND-1245 (RESTE 1 of ELROND-1120, default rule of the task: only a unit that can reach the target before the lava arrives is a bait): the volcano_bait run sent unit 11, a
// foot soldier ~21500 cm from the track, 79 times; at 20 s it walks 21500 / BaitSpeed = 24 s and can never be there. A far foot soldier is not named (the near cavalryman is), and
// with only that foot soldier in the army no bait is sent at all.
void Test_AIVolcanoBaitIsOnlyAUnitThatCanReachTheTarget(FUnitTest& T)
{
	FHOLAIVolcanoData Data;
	Data.BaitUnits = 2;
	TArray<FHOLAIUnit> Army;
	FHOLAIUnit Far = ArmyUnit(11, n"Spearman", 0);
	Far.Location = FVector(26500.f, 0.f, 0.f);
	Army.Add(Far);
	FHOLAIUnit Near = ArmyUnit(12, n"LightCavalry", 2);
	Near.Location = FVector(9000.f, 0.f, 0.f);
	Army.Add(Near);
	const FHOLAIBaitPlan Plan = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 20), OneLayout(), Army, Data);
	T.AssertTrue(Plan.bSend, "the near cavalryman is sent");
	T.AssertEquals(1, Plan.UnitIds.Num(), "only the unit that can arrive: the foot soldier 21500 cm away is not named");
	if (Plan.UnitIds.Num() == 1)
	{
		T.AssertEquals(12, Plan.UnitIds[0], "the cavalryman");
	}
	TArray<FHOLAIUnit> OnlyFar;
	OnlyFar.Add(Far);
	T.AssertFalse(HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 20), OneLayout(), OnlyFar, Data).bSend, "no unit can arrive in time: no bait");
	T.AssertTrue(HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 45), OneLayout(), OnlyFar, Data).bSend, "with the time to walk (45 s) the same foot soldier is sent");
}

// ELROND-2015b (prio:64 rest: "the foot soldier unit 11 is sent from 45 s"; cause seen in the log of volcano_bait 2026-12-22 20:29: "volcano bait: 1 unit(s) sent to ... sec 45, unit 11 kind
// ManAtArms (fast soldiers in the army: 1)", 84 orders, then the cavalryman took over at ~28 s): D1083 / Q1 = A says "ONE FAST soldier (light cavalry if the army has some, else a foot
// soldier)". The foot soldier's long walk made its window open at 45 s, before the cavalryman's (a few seconds), so it was named although cavalry could do the job. A foot soldier is
// only the bait when no fast soldier can reach the target before the lava; a cavalryman that cannot (too far) does not block it.
void Test_AIVolcanoBaitIsNotAFootSoldierWhileACavalrymanCanServe(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	TArray<FHOLAIUnit> Army;
	FHOLAIUnit Foot = ArmyUnit(11, n"ManAtArms", 0);
	Foot.Location = FVector(26500.f, 0.f, 0.f);
	Army.Add(Foot);
	FHOLAIUnit Horse = ArmyUnit(12, n"LightCavalry", 2);
	Horse.Location = FVector(9000.f, 0.f, 0.f);
	Army.Add(Horse);
	int FootNamed = 0;
	int HorseNamed = 0;
	for (int Seconds = 45; Seconds > 15; Seconds--)
	{
		const FHOLAIBaitPlan Plan = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, Seconds), OneLayout(), Army, Data);
		for (int Index = 0; Index < Plan.UnitIds.Num(); Index++)
		{
			FootNamed += (Plan.UnitIds[Index] == 11) ? 1 : 0;
			HorseNamed += (Plan.UnitIds[Index] == 12) ? 1 : 0;
		}
	}
	T.AssertEquals(0, FootNamed, "the foot soldier is never the bait while a cavalryman can reach the target");
	T.AssertTrue(HorseNamed > 0, "the cavalryman is the bait, in its own window");
	T.AssertFalse(HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 45), OneLayout(), Army, Data).bSend, "45 s: nobody is sent yet (the cavalryman's window is not open)");

	Army[1].Location = FVector(60000.f, 0.f, 0.f);
	const FHOLAIBaitPlan Late = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 45), OneLayout(), Army, Data);
	T.AssertTrue(Late.bSend, "a cavalryman too far to arrive does not block the foot soldier that can");
	if (Late.UnitIds.Num() == 1)
	{
		T.AssertEquals(11, Late.UnitIds[0], "the foot soldier serves when no cavalryman can");
	}
}

// ELROND-2015c (prio:64 rest: "second bait slot when BaitUnits > 1", NON VERIFIE of ELROND-2015b: with BaitUnits 2 and ONE cavalryman the 2nd slot stayed empty): the foot-soldier rule of
// ELROND-2015b (a foot soldier is the bait only when a fast soldier cannot serve) holds per SLOT: with BaitUnits 2 one cavalryman fills only one slot, so the foot soldier takes the other,
// in its own window (long walk first), and the cavalryman in his; never more than BaitUnits at once. With BaitUnits 1 (D1083) nothing changes (the test above).
void Test_AIVolcanoBaitSecondSlotIsAFootSoldierWhenOneCavalrymanIsNotEnough(FUnitTest& T)
{
	FHOLAIVolcanoData Data;
	Data.BaitUnits = 2;
	TArray<FHOLAIUnit> Army;
	FHOLAIUnit Foot = ArmyUnit(11, n"ManAtArms", 0);
	Foot.Location = FVector(26500.f, 0.f, 0.f);
	Army.Add(Foot);
	FHOLAIUnit Horse = ArmyUnit(12, n"LightCavalry", 2);
	Horse.Location = FVector(9000.f, 0.f, 0.f);
	Army.Add(Horse);
	int FootNamed = 0;
	int HorseNamed = 0;
	int MostAtOnce = 0;
	for (int Seconds = 45; Seconds > 15; Seconds--)
	{
		const FHOLAIBaitPlan Plan = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, Seconds), OneLayout(), Army, Data);
		MostAtOnce = Math::Max(MostAtOnce, Plan.UnitIds.Num());
		for (int Index = 0; Index < Plan.UnitIds.Num(); Index++)
		{
			FootNamed += (Plan.UnitIds[Index] == 11) ? 1 : 0;
			HorseNamed += (Plan.UnitIds[Index] == 12) ? 1 : 0;
		}
	}
	T.AssertTrue(FootNamed > 0, "BaitUnits 2: the foot soldier fills the second slot, one cavalryman is not enough");
	T.AssertTrue(HorseNamed > 0, "and the cavalryman fills the first");
	T.AssertTrue(MostAtOnce <= Data.BaitUnits, "never more than BaitUnits at once");
	T.AssertTrue(HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, OneSite(2, 45), OneLayout(), Army, Data).bSend, "45 s: the foot soldier (long walk) is already on its way");
}

// ELROND-1115 (prio:62, D427, cause proved by ELROND-1025): the bait aims at the flow the cycle DREW (the site view's FlowIndex), not at Flows[0]. Two flows: flow 0 along X from the
// crater, flow 1 along Y; a site whose FlowIndex is 1 sends the bait to the point of flow 1, 50 m along it; a site with no flow drawn (-1) sends none.
TArray<FHOLVolcanoSiteLayout> TwoFlowLayout()
{
	FHOLVolcanoFlowLine AlongX;
	AlongX.Points.Add(FVector(0.f, 0.f, 0.f));
	AlongX.Points.Add(FVector(20000.f, 0.f, 0.f));
	FHOLVolcanoFlowLine AlongY;
	AlongY.Points.Add(FVector(0.f, 0.f, 0.f));
	AlongY.Points.Add(FVector(0.f, 20000.f, 0.f));
	FHOLVolcanoSiteLayout Layout;
	Layout.Flows.Add(AlongX);
	Layout.Flows.Add(AlongY);
	TArray<FHOLVolcanoSiteLayout> Layouts;
	Layouts.Add(Layout);
	return Layouts;
}

void Test_AIVolcanoBaitAimsAtTheFlowTheCycleDrew(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	TArray<FHOLVolcanoSiteView> Drew1 = OneSite(2, 20);
	Drew1[0].FlowIndex = 1;
	const FHOLAIBaitPlan Plan = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, Drew1, TwoFlowLayout(), MixedArmy(), Data);
	T.AssertTrue(Plan.bSend, "a bait is sent for the drawn flow");
	T.AssertEquals(0.f, Plan.Target.X, "not on flow 0's line (along X)");
	T.AssertEquals(5000.f, Plan.Target.Y, "50 m along flow 1 (along Y) from the crater");
	TArray<FHOLVolcanoSiteView> Drew0 = OneSite(2, 20);
	const FHOLAIBaitPlan Plan0 = HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, Drew0, TwoFlowLayout(), MixedArmy(), Data);
	T.AssertEquals(5000.f, Plan0.Target.X, "FlowIndex 0: along flow 0");
	TArray<FHOLVolcanoSiteView> None = OneSite(2, 20);
	None[0].FlowIndex = -1;
	T.AssertFalse(HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, None, TwoFlowLayout(), MixedArmy(), Data).bSend, "no flow drawn: no bait");
	TArray<FHOLVolcanoSiteView> Past = OneSite(2, 20);
	Past[0].FlowIndex = 2;
	T.AssertFalse(HOLAIVolcano::PlanBait(EHOLAIDifficulty::Hard, Past, TwoFlowLayout(), MixedArmy(), Data).bSend, "an index past the layout's flows: no bait");
}

// ELROND-2250 (prio:62, D427): the Peasants already at work on the same resource go and work the fresh deposit (the idle ones and the new choices already do, OrderSources).
FHOLAIUnit WorkerOn(int Id, int SourceIndex, float X)
{
	FHOLAIUnit Unit;
	Unit.Id = Id;
	Unit.Type = n"Peasant";
	Unit.Location = FVector(X, 0.f, 0.f);
	Unit.GatherSourceIndex = SourceIndex;
	return Unit;
}

FHOLAISourceNear PlacesAt(int Index, float X, float Y, int Places, int Occupants)
{
	FHOLAISourceNear Source = SourceAt(Index, X, Y);
	Source.Places = Places;
	Source.Occupants = Occupants;
	return Source;
}

FHOLAISummary WoodSummary()
{
	FHOLAISummary Summary;
	Summary.Wood.Sources.Add(PlacesAt(11, 10000.f, 2500.f, 0, 0));
	Summary.Wood.Sources.Add(PlacesAt(20, 15000.f, -1500.f, 4, 1));
	Summary.Food.Sources.Add(PlacesAt(30, 9000.f, 0.f, 0, 0));
	Summary.Peasants.Add(WorkerOn(5, 11, 12000.f));
	Summary.Peasants.Add(WorkerOn(6, 11, 11000.f));
	Summary.Peasants.Add(WorkerOn(7, -1, 0.f));
	Summary.Peasants.Add(WorkerOn(8, 20, 15000.f));
	Summary.Peasants.Add(WorkerOn(9, 30, 9000.f));
	return Summary;
}

// The cooled flow's fresh deposit (source 20, wood, 3 free places of 4): the two Peasants on the other wood source go, nearest the deposit first; not the idle one, not the one
// already on the deposit, not the one on food.
void Test_AIVolcanoWorkingPeasantsGoToTheFreshDeposit(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	const FHOLAIFreshPlan Plan = HOLAIVolcano::PlanFreshWorkers(OneSite(4, -1), OneFresh(true, 15000.f, -1500.f), WoodSummary(), Data);
	T.AssertTrue(Plan.bSend, "the fresh deposit calls its workers");
	T.AssertEquals(20, Plan.SourceIndex, "to the fresh deposit's source");
	T.AssertEquals(2, Plan.UnitIds.Num(), "the two wood workers of the other source");
	if (Plan.UnitIds.Num() == 2)
	{
		T.AssertEquals(5, Plan.UnitIds[0], "the nearest to the deposit first");
		T.AssertEquals(6, Plan.UnitIds[1], "then the next");
	}
}

// Only while the window is far with a fresh deposit; capped by its free places (and FreshMaxWorkers); not into a full source.
void Test_AIVolcanoFreshWorkersOnlyWhenTheWindowIsFarAndThereIsRoom(FUnitTest& T)
{
	const FHOLAIVolcanoData Data;
	T.AssertFalse(HOLAIVolcano::PlanFreshWorkers(OneSite(2, 60), OneFresh(true, 15000.f, -1500.f), WoodSummary(), Data).bSend, "no relocation in the alert");
	T.AssertFalse(HOLAIVolcano::PlanFreshWorkers(OneSite(4, -1), OneFresh(false, 15000.f, -1500.f), WoodSummary(), Data).bSend, "no fresh deposit, no relocation");
	T.AssertFalse(HOLAIVolcano::PlanFreshWorkers(OneSite(4, -1), TArray<FHOLVolcanoFreshView>(), WoodSummary(), Data).bSend, "no registry, no relocation");

	FHOLAISummary Tight = WoodSummary();
	Tight.Wood.Sources[1].Places = 2;
	Tight.Wood.Sources[1].Occupants = 1;
	const FHOLAIFreshPlan One = HOLAIVolcano::PlanFreshWorkers(OneSite(5, -1), OneFresh(true, 15000.f, -1500.f), Tight, Data);
	T.AssertEquals(1, One.UnitIds.Num(), "one free place: one worker");

	FHOLAISummary Full = WoodSummary();
	Full.Wood.Sources[1].bFull = true;
	T.AssertFalse(HOLAIVolcano::PlanFreshWorkers(OneSite(4, -1), OneFresh(true, 15000.f, -1500.f), Full, Data).bSend, "a full source takes nobody");

	FHOLAIVolcanoData Few;
	Few.FreshMaxWorkers = 1;
	T.AssertEquals(1, HOLAIVolcano::PlanFreshWorkers(OneSite(4, -1), OneFresh(true, 15000.f, -1500.f), WoodSummary(), Few).UnitIds.Num(), "FreshMaxWorkers 1: one worker");
}
