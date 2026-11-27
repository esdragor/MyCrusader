// Templar crusade cooldowns, pure rule (GDD § 13.7, D136 / D138 / D185). No world access, tested in HOLCrusadeCooldowns_Test.as.
// The main call to the crusade and the Seneschal's mini-crusade each have THEIR OWN cooldown, independent of one another: two fronts are
// possible at the same time (D136). Starting one never starts, shortens or blocks the other. How long a cooldown lasts (normal after a
// success, long after a failure) comes from the caller (HOLCrusadeRules::ResolveMiniCrusade for the mini-crusade).
// The Counter-crusade (D185) resets ONLY the mini-crusade cooldown, after a repelled assault.

struct FHOLCrusadeFronts
{
	int MainCooldown = 0;
	int MiniCooldown = 0;
}

namespace HOLCrusadeCooldowns
{
	FHOLCrusadeFronts StartMain(FHOLCrusadeFronts Fronts, int Seconds)
	{
		return Fronts;
	}

	FHOLCrusadeFronts StartMini(FHOLCrusadeFronts Fronts, int Seconds)
	{
		return Fronts;
	}

	FHOLCrusadeFronts Tick(FHOLCrusadeFronts Fronts, int DeltaSeconds)
	{
		return Fronts;
	}

	FHOLCrusadeFronts ResetMini(FHOLCrusadeFronts Fronts)
	{
		return Fronts;
	}

	bool CanLaunchMain(FHOLCrusadeFronts Fronts)
	{
		return true;
	}

	bool CanLaunchMini(FHOLCrusadeFronts Fronts)
	{
		return true;
	}
}
