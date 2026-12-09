// The Dawn's Blessed Rampart (Rempart beni, tier 1 power, D85 / D686 / D1009, Docs/GDD/Factions/OrdreDeLAube.md): a stretch of wall
// becomes invulnerable for a few seconds. Pure rules, no world (D839): the values of the row, and which wall segments a cast covers.
// STUB (FARAMIR-1304): compiles, every value is 0 / empty, so the test in Script/Tests/HOLBlessedRampart_Test.as is red.
namespace HOLBlessedRampart
{
	// Length of the protected stretch, centred on the segment nearest to the click.
	int LengthCm()
	{
		return 0;
	}

	// How long the protected segments are invulnerable.
	int DurationMs()
	{
		return 0;
	}

	// The click must land within this distance of a wall segment centre, else the cast has no target.
	int ReachCm()
	{
		return 0;
	}

	FHOLPowerRow Row()
	{
		FHOLPowerRow Result;
		return Result;
	}

	// Indices (into Centres) of the wall segments the cast at Point covers.
	TArray<int> CoveredSegments(const TArray<FVector>& Centres, const FVector& Point)
	{
		TArray<int> None;
		return None;
	}
}
