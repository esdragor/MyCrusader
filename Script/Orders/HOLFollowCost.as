// The wall-clock cost of the follow step (FARAMIR-1950, prio:47, BILAN-1140): the bridge reads HOLScriptLog::WallSeconds around each Step that runs the follower loop,
// adds the reading here, and logs one "FollowCost: wall window" line per 5 s window (never per Step). Pure arithmetic: the clock is read by the caller.
// STUB (red): the meter records nothing and the line is empty; the tests in Script/Tests/HOLFollowCost_Test.as fail until the real code lands.
struct FHOLFollowCostMeter
{
	int Steps = 0;
	int FollowerSteps = 0;
	double TotalSeconds = 0.0;
	double MaxSeconds = 0.0;
	double WindowStart = -1.0;
}

namespace HOLFollowCost
{
	// Length of one measure window, in wall seconds.
	double WindowSeconds()
	{
		return 5.0;
	}

	void Record(FHOLFollowCostMeter& Meter, double WallNow, double ElapsedSeconds, int Followers)
	{
	}

	bool WindowDue(const FHOLFollowCostMeter& Meter, double WallNow)
	{
		return false;
	}

	FString TakeLine(FHOLFollowCostMeter& Meter, double WallNow)
	{
		return FString();
	}
}
