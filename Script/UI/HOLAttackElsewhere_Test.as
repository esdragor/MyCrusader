// D804 B ("attaque ailleurs", GALADRIEL-1036): the line goes when the hits counter (UHOLScriptScreen::GetHitsReceivedNow) rises while the latest hit
// is out of the camera's view (the ground quad of UHOLMinimapView::GetCameraGround), once per 30 s. Not compiled when written: the stubs say
// "never in view" and "nothing goes", so the tests of the line and of the view are red on the first commit.

void Test_GroundPlaceInViewTellsInsideFromOutside(FUnitTest& T)
{
	// A camera footprint, a trapezoid as a tilted camera gives (wider far than near), in order around the quad.
	TArray<FVector2D> Corners;
	Corners.Add(FVector2D(-1000.0, -500.0));
	Corners.Add(FVector2D(1000.0, -500.0));
	Corners.Add(FVector2D(1500.0, 800.0));
	Corners.Add(FVector2D(-1500.0, 800.0));
	T.AssertTrue(HOLAlertRules::GroundPlaceInView(Corners, FVector2D(0.0, 0.0)), "the middle of the footprint is in view");
	T.AssertTrue(HOLAlertRules::GroundPlaceInView(Corners, FVector2D(1300.0, 700.0)), "near the far corner, inside the wider far edge: in view");
	T.AssertFalse(HOLAlertRules::GroundPlaceInView(Corners, FVector2D(1300.0, -400.0)), "near side, beyond the narrower near edge: out of view");
	T.AssertFalse(HOLAlertRules::GroundPlaceInView(Corners, FVector2D(5000.0, 0.0)), "far to the right: out of view");
	// The camera is not known (no corners): nothing is out of view, no false alarm.
	TArray<FVector2D> None;
	T.AssertTrue(HOLAlertRules::GroundPlaceInView(None, FVector2D(5000.0, 0.0)), "no camera footprint: counted in view");
}

void Test_NewHitsOutOfViewGiveTheLineOncePer30s(FUnitTest& T)
{
	FHOLHitsAlertWatch Watch;
	T.AssertFalse(HOLAlertRules::ShouldAlertNewHits(Watch, 0, false, 100.0), "the first read takes the baseline: no line");
	T.AssertFalse(HOLAlertRules::ShouldAlertNewHits(Watch, 0, false, 101.0), "no new hit: no line");
	T.AssertTrue(HOLAlertRules::ShouldAlertNewHits(Watch, 2, false, 102.0), "two new hits out of view: the line goes");
	T.AssertFalse(HOLAlertRules::ShouldAlertNewHits(Watch, 2, false, 103.0), "the same count again: nothing more");
	T.AssertFalse(HOLAlertRules::ShouldAlertNewHits(Watch, 5, false, 110.0), "more hits 8 s after the line: still quiet (once per 30 s)");
	T.AssertTrue(HOLAlertRules::ShouldAlertNewHits(Watch, 6, false, 133.0), "a new hit 31 s after the line: the line goes again");
}

void Test_NewHitsInViewGiveNoLine(FUnitTest& T)
{
	FHOLHitsAlertWatch Watch;
	HOLAlertRules::ShouldAlertNewHits(Watch, 0, false, 100.0);
	T.AssertFalse(HOLAlertRules::ShouldAlertNewHits(Watch, 3, true, 101.0), "hits in view: the player sees them, no line");
	T.AssertTrue(HOLAlertRules::ShouldAlertNewHits(Watch, 4, false, 102.0), "a hit out of view right after: the line goes (the in-view hits did not count)");
}
