// What the Templar crusade counts for a slot (SAURON-1329b, GDD 13.7 D96 / D139): the standing citadels and the commanderies (the contingents
// of a call or of a duel). Rule only; the C++ caller (UHOLCrusadeSubsystem) still has to ASK for these numbers (listed in the report).
namespace HOLCrusadeCounts
{
	// Placeholder stub: the real counts come with the fix commit.
	int CountLiveCitadels(const FHOLAISummary& Summary, int Slot)
	{
		return 0;
	}

	int CountCommanderies(int Tier1Option, int Tier2Option, int Tier3Option)
	{
		return 0;
	}
}
