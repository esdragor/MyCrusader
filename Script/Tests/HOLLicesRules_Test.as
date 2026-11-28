// Dawn A10, the Lices de l'Aube (HOLLicesRules.as): the Virtuous Knight is trained faster once tier 2 applied the Lices, and only then. The base
// time is the game's own (UnitTypes.csv through HOLAIOrder::ReadAIUnitFigures), the choice goes through the real HOLSpecialization chain.
// Fixture percentage only: no game value is asserted.

const int LicesFixtureOption = 0;
const int LicesFixtureOther = 1;

// The state after the player applied tier 1 (option 0) and then tier 2 (Option; applied only when bApplyTier2), through the real choice chain.
FHOLSpecializationState LicesStateWith(int Tier2Option, bool bApplyTier2)
{
	FHOLSpecializationState State = HOLSpecialization::NewStateFor(EHOLFaction::DawnOrder);
	HOLSpecialization::Start(State, 1, 0, 2);
	HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(1), true);
	HOLSpecialization::Start(State, 2, Tier2Option, 2);
	if (bApplyTier2)
		HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(2), true);
	return State;
}

int LicesKnightBaseMs()
{
	FHOLAITypeFigures Knight;
	HOLAIOrder::ReadAIUnitFigures(n"VirtuousKnight", Knight);
	return int(Knight.BuildTime * 1000.f);
}

// The Lices applied: the Knight's real production time (22 s in the table) drops by the percentage given (25 % -> 16.5 s).
void Test_LicesTrainsTheKnightFaster(FUnitTest& T)
{
	const int BaseMs = LicesKnightBaseMs();
	T.AssertEquals(22000, BaseMs, "the Knight's base production time comes from the unit table");
	FHOLSpecializationState Lices = LicesStateWith(LicesFixtureOption, true);
	const int Faster = HOLLices::KnightTrainTimeMs(Lices, LicesFixtureOption, BaseMs, 25);
	T.AssertEquals(16500, Faster, "the Lices applied: 25 % faster, 22 s -> 16.5 s");
}

// The other tier 2 option, or a countdown still running, leaves the time alone.
void Test_LicesOnlyWhenChosenAndApplied(FUnitTest& T)
{
	const int BaseMs = LicesKnightBaseMs();
	FHOLSpecializationState Other = LicesStateWith(LicesFixtureOther, true);
	const int OtherMs = HOLLices::KnightTrainTimeMs(Other, LicesFixtureOption, BaseMs, 25);
	T.AssertEquals(BaseMs, OtherMs, "the other option (Monastere) does not speed the Knight");
	FHOLSpecializationState Running = LicesStateWith(LicesFixtureOption, false);
	const int RunningMs = HOLLices::KnightTrainTimeMs(Running, LicesFixtureOption, BaseMs, 25);
	T.AssertEquals(BaseMs, RunningMs, "a countdown that has not ended changes nothing");
}

// Edges: 0 % changes nothing, a negative percentage never slows the Knight, 100 % or more never goes below 0, an unset option (-1) is off, rounded down.
void Test_LicesEdges(FUnitTest& T)
{
	FHOLSpecializationState Lices = LicesStateWith(LicesFixtureOption, true);
	T.AssertEquals(22000, HOLLices::KnightTrainTimeMs(Lices, LicesFixtureOption, 22000, 0), "0 %: the base time");
	T.AssertEquals(22000, HOLLices::KnightTrainTimeMs(Lices, LicesFixtureOption, 22000, -10), "a negative percentage never slows the Knight");
	T.AssertEquals(0, HOLLices::KnightTrainTimeMs(Lices, LicesFixtureOption, 22000, 150), "100 % or more: never below 0");
	T.AssertEquals(22000, HOLLices::KnightTrainTimeMs(Lices, -1, 22000, 25), "no Lices option known (-1): off");
	T.AssertEquals(6, HOLLices::KnightTrainTimeMs(Lices, LicesFixtureOption, 10, 33), "10 ms at 33 % faster = 6.7 rounds down to 6");
}
