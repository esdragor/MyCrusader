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
