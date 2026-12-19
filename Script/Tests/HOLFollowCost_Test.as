// The meter of the follow step cost (FARAMIR-1950, prio:47): the bridge adds the wall seconds of each Step, and one line per 5 s window carries the count, mean and max.

// Three steps of 1, 2 and 3 ms with 20 followers: the meter holds their count, their sum and their largest.
void Test_FollowCostRecordAccumulates(FUnitTest& T)
{
	FHOLFollowCostMeter Meter;
	HOLFollowCost::Record(Meter, 100.0, 0.001, 20);
	HOLFollowCost::Record(Meter, 100.2, 0.002, 20);
	HOLFollowCost::Record(Meter, 100.4, 0.003, 20);
	T.AssertTrue(Meter.Steps == 3, "three recorded steps are counted");
	T.AssertTrue(Meter.FollowerSteps == 60, "the followers of each step are added (3 x 20)");
	T.AssertTrue(Math::Abs(Meter.TotalSeconds - 0.006) < 0.0000001, "the total is the sum of the three readings (6 ms)");
	T.AssertTrue(Math::Abs(Meter.MaxSeconds - 0.003) < 0.0000001, "the max is the largest reading (3 ms)");
}

// The window opens at the first record and is due only once 5 wall seconds have passed.
void Test_FollowCostWindowDueAfterFiveSeconds(FUnitTest& T)
{
	FHOLFollowCostMeter Meter;
	T.AssertTrue(!HOLFollowCost::WindowDue(Meter, 100.0), "an empty meter is never due");
	HOLFollowCost::Record(Meter, 100.0, 0.001, 20);
	T.AssertTrue(!HOLFollowCost::WindowDue(Meter, 104.9), "4.9 s after the first record the window is not due");
	T.AssertTrue(HOLFollowCost::WindowDue(Meter, 105.0), "5.0 s after the first record the window is due");
}

// The line carries the counts in whole microseconds (steps, followers, mean, max) and the meter starts over after it.
void Test_FollowCostTakeLineReportsAndResets(FUnitTest& T)
{
	FHOLFollowCostMeter Meter;
	HOLFollowCost::Record(Meter, 100.0, 0.001, 20);
	HOLFollowCost::Record(Meter, 100.2, 0.002, 20);
	HOLFollowCost::Record(Meter, 100.4, 0.003, 20);
	const FString Line = HOLFollowCost::TakeLine(Meter, 105.0);
	T.AssertTrue(Line.Contains("FollowCost: wall window"), "the line opens with the literal waitlog text");
	T.AssertTrue(Line.Contains("steps=3"), "the line gives the step count");
	T.AssertTrue(Line.Contains("followers=20"), "the line gives the mean followers per step (60 / 3)");
	T.AssertTrue(Line.Contains("mean_us=2000"), "the line gives the mean cost in microseconds (6000 / 3)");
	T.AssertTrue(Line.Contains("max_us=3000"), "the line gives the max cost in microseconds");
	T.AssertTrue(Meter.Steps == 0 && Meter.TotalSeconds == 0.0 && Meter.MaxSeconds == 0.0, "taking the line empties the meter");
	T.AssertTrue(HOLFollowCost::TakeLine(Meter, 110.0).IsEmpty(), "an empty window gives no line");
}
