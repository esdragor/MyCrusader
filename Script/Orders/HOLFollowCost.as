// The wall-clock cost of the follow step (FARAMIR-1950, prio:47, BILAN-1140): the bridge reads HOLScriptLog::WallSeconds around each Step that runs the follower loop,
// adds the reading here, and logs one "FollowCost: wall window" line per 5 s window (never per Step). Pure arithmetic: the clock is read by the caller.
struct FHOLFollowCostMeter
{
	int Steps = 0;
	int FollowerSteps = 0;
	double TotalSeconds = 0.0;
	double MaxSeconds = 0.0;
	// Wall time of the first record of the window; negative = no window open.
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
		if (Meter.Steps == 0)
			Meter.WindowStart = WallNow;
		Meter.Steps++;
		Meter.FollowerSteps += Followers;
		Meter.TotalSeconds += ElapsedSeconds;
		if (ElapsedSeconds > Meter.MaxSeconds)
			Meter.MaxSeconds = ElapsedSeconds;
	}

	bool WindowDue(const FHOLFollowCostMeter& Meter, double WallNow)
	{
		return Meter.Steps > 0 && WallNow - Meter.WindowStart >= WindowSeconds();
	}

	// One literal-prefixed line for waitlog, in whole microseconds; the meter starts over. An empty window gives an empty string.
	FString TakeLine(FHOLFollowCostMeter& Meter, double WallNow)
	{
		if (Meter.Steps == 0)
			return FString();
		const int Steps = Meter.Steps;
		const int MeanFollowers = Math::IntegerDivisionTrunc(Meter.FollowerSteps, Steps);
		const int MeanMicros = int(Meter.TotalSeconds * 1000000.0 / double(Steps) + 0.5);
		const int MaxMicros = int(Meter.MaxSeconds * 1000000.0 + 0.5);
		const int TotalMicros = int(Meter.TotalSeconds * 1000000.0 + 0.5);
		const int WindowMillis = int((WallNow - Meter.WindowStart) * 1000.0);
		Meter = FHOLFollowCostMeter();
		return f"FollowCost: wall window {WindowMillis} ms steps={Steps} followers={MeanFollowers} mean_us={MeanMicros} max_us={MaxMicros} total_us={TotalMicros}";
	}
}
