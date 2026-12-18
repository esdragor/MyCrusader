// The AI and the volcano (V11, D427): when a slot asks for the evacuation of its units out of a flow's corridor. HOLAIVolcano (Script/AI/HOLAIVolcano.as)
// is pure; the site views are the game's own struct (FHOLVolcanoSiteView).

FHOLVolcanoSiteView SiteIn(int Phase, int SecondsToErupt)
{
	FHOLVolcanoSiteView View;
	View.Phase = Phase;
	View.SecondsToErupt = SecondsToErupt;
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

	const TArray<FHOLAISourceNear> AtRest = HOLAIVolcano::OrderSources(OneSite(5, -1), OneLayout(), Sources, Data);
	T.AssertEquals(4, AtRest.Num(), "no source is lost");
	T.AssertEquals(11, AtRest[0].SourceIndex, "the first slope source leads at rest");
	T.AssertEquals(13, AtRest[1].SourceIndex, "the second slope source follows");
	T.AssertEquals(10, AtRest[2].SourceIndex, "the first off-slope source keeps its place after them");
	T.AssertEquals(12, AtRest[3].SourceIndex, "the second off-slope source closes");

	const TArray<FHOLAISourceNear> InAlert = HOLAIVolcano::OrderSources(OneSite(2, 60), OneLayout(), Sources, Data);
	T.AssertEquals(10, InAlert[0].SourceIndex, "in the alert the order is left alone");
	const TArray<FHOLAISourceNear> NoSite = HOLAIVolcano::OrderSources(TArray<FHOLVolcanoSiteView>(), TArray<FHOLVolcanoSiteLayout>(), Sources, Data);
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
