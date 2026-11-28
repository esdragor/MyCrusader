// Dawn tier 2 option A10, the Lices: Knights trained faster and a stronger Challenge once it is applied, and only then.
// HOLTiltyardRules.as on the choice of HOLSpecializationRules.as. Fixture numbers only: no game value is asserted.

const int TiltyardFixtureOption = 0;

FHOLTiltyardValues TiltyardFixtureValues()
{
	FHOLTiltyardValues Values;
	Values.KnightTrainPercentFaster = 25;
	Values.ChallengeRedirectBonusPoints = 15;
	Values.ChallengeDurationBonusMs = 2000;
	return Values;
}

// The state after the player applied tier 1 (option 0) and then tier 2 (Option), through the real choice chain.
FHOLSpecializationState TiltyardStateWith(int Tier2Option, bool bApplyTier2)
{
	FHOLSpecializationState State = HOLSpecialization::NewStateFor(EHOLFaction::DawnOrder);
	HOLSpecialization::Start(State, 1, 0, 2);
	HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(1), true);
	HOLSpecialization::Start(State, 2, Tier2Option, 2);
	if (bApplyTier2)
		HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(2), true);
	return State;
}

// Only the applied choice of tier 2 counts: the Lices yes, the other option no, a countdown still running no.
void Test_TiltyardActiveOnlyWhenChosenAndApplied(FUnitTest& T)
{
	FHOLSpecializationState Lices = TiltyardStateWith(TiltyardFixtureOption, true);
	T.AssertTrue(HOLTiltyardRules::IsActive(Lices, TiltyardFixtureOption), "the Lices applied are active");
	FHOLSpecializationState Monastery = TiltyardStateWith(1, true);
	T.AssertFalse(HOLTiltyardRules::IsActive(Monastery, TiltyardFixtureOption), "the other tier 2 option leaves them off");
	FHOLSpecializationState Running = TiltyardStateWith(TiltyardFixtureOption, false);
	T.AssertFalse(HOLTiltyardRules::IsActive(Running, TiltyardFixtureOption), "a countdown that has not ended is not applied");
}

// The Knight trains faster with the Lices, rounded up, and not at all faster without them or with the bonus off.
void Test_TiltyardKnightTrainsFaster(FUnitTest& T)
{
	const FHOLTiltyardValues Values = TiltyardFixtureValues();
	const int With = HOLTiltyardRules::KnightTrainMs(22000, true, Values);
	T.AssertEquals(16500, With, "25 percent faster than 22 s");
	const int Without = HOLTiltyardRules::KnightTrainMs(22000, false, Values);
	T.AssertEquals(22000, Without, "without the Lices the time is the base");
	const int Odd = HOLTiltyardRules::KnightTrainMs(10001, true, Values);
	T.AssertEquals(7501, Odd, "rounded up: 7500.75 ms is 7501");
	const FHOLTiltyardValues Off;
	const int BonusOff = HOLTiltyardRules::KnightTrainMs(22000, true, Off);
	T.AssertEquals(22000, BonusOff, "a bonus at 0 changes nothing");
}

// The Challenge redirects a larger share and lasts longer with the Lices; the share never passes 100.
void Test_TiltyardChallengeIsStronger(FUnitTest& T)
{
	const FHOLTiltyardValues Values = TiltyardFixtureValues();
	const int Share = HOLTiltyardRules::ChallengeRedirectPercent(50, true, Values);
	T.AssertEquals(65, Share, "50 percent plus 15 points");
	const int ShareWithout = HOLTiltyardRules::ChallengeRedirectPercent(50, false, Values);
	T.AssertEquals(50, ShareWithout, "without the Lices the share is the base");
	const int Capped = HOLTiltyardRules::ChallengeRedirectPercent(95, true, Values);
	T.AssertEquals(100, Capped, "the share is capped at 100");
	const int Duration = HOLTiltyardRules::ChallengeDurationMs(8000, true, Values);
	T.AssertEquals(10000, Duration, "8 s plus 2 s");
	const int DurationWithout = HOLTiltyardRules::ChallengeDurationMs(8000, false, Values);
	T.AssertEquals(8000, DurationWithout, "without the Lices the duration is the base");
}

// The values must be a bonus: no negative amount, and a training time never cut to nothing (100 percent or more).
void Test_TiltyardValuesCoherence(FUnitTest& T)
{
	T.AssertTrue(HOLTiltyardRules::ValuesAreCoherent(TiltyardFixtureValues()), "the fixture is coherent");
	FHOLTiltyardValues Negative = TiltyardFixtureValues();
	Negative.ChallengeDurationBonusMs = -1;
	T.AssertFalse(HOLTiltyardRules::ValuesAreCoherent(Negative), "a shorter Challenge is not a bonus");
	FHOLTiltyardValues Instant = TiltyardFixtureValues();
	Instant.KnightTrainPercentFaster = 100;
	T.AssertFalse(HOLTiltyardRules::ValuesAreCoherent(Instant), "a Knight trained in no time is refused");
	FHOLTiltyardValues Slower = TiltyardFixtureValues();
	Slower.KnightTrainPercentFaster = -5;
	T.AssertFalse(HOLTiltyardRules::ValuesAreCoherent(Slower), "a slower Knight is not a bonus");
	FHOLTiltyardValues Weaker = TiltyardFixtureValues();
	Weaker.ChallengeRedirectBonusPoints = -1;
	T.AssertFalse(HOLTiltyardRules::ValuesAreCoherent(Weaker), "a smaller redirected share is not a bonus");
}
