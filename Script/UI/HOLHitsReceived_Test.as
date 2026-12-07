// D804 B ("attaque ailleurs"): the hits the player's buildings took that the HUD reads (UHOLScriptScreen::ObserveHitsReceived, the rule behind
// GetHitsReceivedNow). The first observation takes the baseline; a hit later than the latest seen counts once, with its place and time; the count
// then feeds HOLAlertRules::ShouldAlertAttackedElsewhere (one line per 30 s).
// Not compiled when written (GALADRIEL-1121sc): the stub counts nothing, so these tests are red on the first commit.

void Test_HitsReceivedCountedOnceWithPlaceAndTime(FUnitTest& T)
{
	FHOLHitsWatch Watch;
	TArray<FVector2D> Places;
	TArray<float> Times;
	Places.Add(FVector2D(100.0, 200.0));
	Times.Add(5.0);
	// Baseline: a hit that was there before the first read counts for nothing.
	UHOLScriptScreen::ObserveHitsReceived(Watch, Places, Times);
	int AtBaseline = Watch.HitsReceived;
	T.AssertEquals(0, AtBaseline, "the baseline counts nothing");

	// A second building is hit later, far away.
	Places.Add(FVector2D(3000.0, 400.0));
	Times.Add(9.0);
	UHOLScriptScreen::ObserveHitsReceived(Watch, Places, Times);
	int AfterOne = Watch.HitsReceived;
	T.AssertEquals(1, AfterOne, "one new hit: the count went up by one");
	T.AssertTrue(Watch.LastHitLocation.X > 1000.0, "the place is the second building's");
	T.AssertTrue(Math::Abs(Watch.LastHitSeconds - 9.0) < 0.001, "the time is the hit's own");

	// The same readings again: nothing more.
	UHOLScriptScreen::ObserveHitsReceived(Watch, Places, Times);
	int AfterAgain = Watch.HitsReceived;
	T.AssertEquals(1, AfterAgain, "a hit is counted once");

	// Two buildings hit between two reads: both count, the latest gives the place.
	Times[0] = 10.0;
	Times[1] = 12.0;
	Places[0] = FVector2D(-500.0, 50.0);
	UHOLScriptScreen::ObserveHitsReceived(Watch, Places, Times);
	int AfterTwo = Watch.HitsReceived;
	T.AssertEquals(3, AfterTwo, "two more hits in one read: the count is 3");
	T.AssertTrue(Watch.LastHitLocation.X > 1000.0, "the place is the newest hit's (time 12)");
}

// A thing never hit (negative time) counts for nothing; the count and the alert rule meet: a hit out of view gives the line.
void Test_HitsReceivedFeedsTheAttackedElsewhereAlert(FUnitTest& T)
{
	FHOLHitsWatch Watch;
	TArray<FVector2D> Places;
	TArray<float> Times;
	Places.Add(FVector2D(100.0, 200.0));
	Times.Add(-1.0);
	UHOLScriptScreen::ObserveHitsReceived(Watch, Places, Times);
	Times[0] = 20.0;
	UHOLScriptScreen::ObserveHitsReceived(Watch, Places, Times);
	int Hits = Watch.HitsReceived;
	T.AssertEquals(1, Hits, "a building never hit, then hit: one hit");

	FHOLAttackAlertWatch Alert;
	bool bLine = false;
	if (Hits > 0)
		bLine = HOLAlertRules::ShouldAlertAttackedElsewhere(Alert, false, Watch.LastHitSeconds, HOLAlertRules::AttackRepeatSeconds);
	T.AssertTrue(bLine, "the hit counted by the accessor's rule gives the attacked elsewhere line");
}

// D804 B, a UNIT's hit (GALADRIEL-1436): a client has no hit record for a unit, only its health (replicated). A health that went DOWN since the last
// read is one hit, at the unit's place and at the read's time; the baseline, a rise, a new unit and a unit gone count for nothing. Red first: the stub counts nothing.
void Test_UnitHitCountedWhenItsHealthGoesDown(FUnitTest& T)
{
	FHOLHitsWatch Watch;
	TArray<int> Ids;
	TArray<int> Healths;
	TArray<FVector2D> Places;
	Ids.Add(7);
	Healths.Add(100);
	Places.Add(FVector2D(100.0, 200.0));
	Ids.Add(8);
	Healths.Add(80);
	Places.Add(FVector2D(5000.0, 300.0));

	// Baseline: counts nothing.
	UHOLScriptScreen::ObserveUnitHitsReceived(Watch, Ids, Healths, Places, 10.0);
	int AtBaseline = Watch.HitsReceived;
	T.AssertEquals(0, AtBaseline, "the baseline counts nothing");

	// The second unit takes damage: one hit, at its place and the read's time.
	Healths[1] = 60;
	UHOLScriptScreen::ObserveUnitHitsReceived(Watch, Ids, Healths, Places, 12.0);
	int AfterOne = Watch.HitsReceived;
	T.AssertEquals(1, AfterOne, "a unit whose health went down: one hit");
	T.AssertTrue(Watch.LastHitLocation.X > 1000.0, "the place is the hurt unit's");
	T.AssertTrue(Math::Abs(Watch.LastHitSeconds - 12.0) < 0.001, "the time is the read's");

	// The same readings again: nothing more.
	UHOLScriptScreen::ObserveUnitHitsReceived(Watch, Ids, Healths, Places, 13.0);
	int AfterAgain = Watch.HitsReceived;
	T.AssertEquals(1, AfterAgain, "a hit is counted once");

	// Healing is no hit; a unit not seen before is no hit; both units hurt in one read count twice.
	Healths[1] = 70;
	Ids.Add(9);
	Healths.Add(50);
	Places.Add(FVector2D(-40.0, 10.0));
	UHOLScriptScreen::ObserveUnitHitsReceived(Watch, Ids, Healths, Places, 14.0);
	int AfterHeal = Watch.HitsReceived;
	T.AssertEquals(1, AfterHeal, "a rise and a new unit count for nothing");
	Healths[0] = 90;
	Healths[2] = 20;
	UHOLScriptScreen::ObserveUnitHitsReceived(Watch, Ids, Healths, Places, 15.0);
	int AfterTwo = Watch.HitsReceived;
	T.AssertEquals(3, AfterTwo, "two hurt units in one read: two more hits");
}

// The unit's count meets the alert rule: a unit hit far from the camera gives the attacked elsewhere line.
void Test_UnitHitFeedsTheAttackedElsewhereAlert(FUnitTest& T)
{
	FHOLHitsWatch Watch;
	TArray<int> Ids;
	TArray<int> Healths;
	TArray<FVector2D> Places;
	Ids.Add(3);
	Healths.Add(100);
	Places.Add(FVector2D(9000.0, 9000.0));
	UHOLScriptScreen::ObserveUnitHitsReceived(Watch, Ids, Healths, Places, 1.0);
	Healths[0] = 85;
	UHOLScriptScreen::ObserveUnitHitsReceived(Watch, Ids, Healths, Places, 2.0);
	int Hits = Watch.HitsReceived;
	T.AssertEquals(1, Hits, "the unit's hit is counted");

	FHOLAttackAlertWatch Alert;
	bool bLine = false;
	if (Hits > 0)
		bLine = HOLAlertRules::ShouldAlertAttackedElsewhere(Alert, false, Watch.LastHitSeconds, HOLAlertRules::AttackRepeatSeconds);
	T.AssertTrue(bLine, "a unit hit out of view gives the attacked elsewhere line");
}
