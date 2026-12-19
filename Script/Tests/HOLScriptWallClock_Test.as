// The wall clock of the script (FARAMIR-1915, liaison D839): HOLScriptLog::WallSeconds reads FPlatformTime::Seconds, so a script can time its own work
// (the cost of follow_cost, BILAN-1140). The reads go through the real C++ library: nothing is typed by hand.

// Two reads of the wall clock around a spin: a clock that is the real one is positive and moves forward (a stub that returns 0 never does).
void Test_ScriptWallClockMovesForward(FUnitTest& T)
{
	const double Before = HOLScriptLog::WallSeconds();
	double After = Before;
	int Spins = 0;
	while (After - Before < 0.002 && Spins < 5000000)
	{
		After = HOLScriptLog::WallSeconds();
		Spins++;
	}
	T.AssertTrue(Before > 0.0, "the wall clock reads a positive time of day");
	T.AssertTrue(After - Before >= 0.002, "the wall clock moves forward by at least 2 ms during a spin of reads");
}

// The elapsed time of a stretch of work is the difference of two reads and never negative: the measure follow_cost needs.
void Test_ScriptWallClockElapsedNeverNegative(FUnitTest& T)
{
	const double Start = HOLScriptLog::WallSeconds();
	double Sum = 0.0;
	for (int Index = 0; Index < 20000; Index++)
	{
		Sum += Math::Sqrt(float(Index));
	}
	const double Elapsed = HOLScriptLog::WallSeconds() - Start;
	T.AssertTrue(Elapsed >= 0.0, "the elapsed wall time of a stretch of work is not negative");
	T.AssertTrue(Start > 0.0 && Sum > 0.0, "the clock and the work both ran");
}