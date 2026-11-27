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
	FHOLCrusadeFronts StartMain(const FHOLCrusadeFronts In, int Seconds)
	{
		FHOLCrusadeFronts Fronts = In;
		Fronts.MainCooldown = Math::Max(Seconds, 0);
		return Fronts;
	}

	FHOLCrusadeFronts StartMini(const FHOLCrusadeFronts In, int Seconds)
	{
		FHOLCrusadeFronts Fronts = In;
		Fronts.MiniCooldown = Math::Max(Seconds, 0);
		return Fronts;
	}

	FHOLCrusadeFronts Tick(const FHOLCrusadeFronts In, int DeltaSeconds)
	{
		FHOLCrusadeFronts Fronts = In;
		const int Delta = Math::Max(DeltaSeconds, 0);
		Fronts.MainCooldown = Math::Max(Fronts.MainCooldown - Delta, 0);
		Fronts.MiniCooldown = Math::Max(Fronts.MiniCooldown - Delta, 0);
		return Fronts;
	}

	FHOLCrusadeFronts ResetMini(const FHOLCrusadeFronts In)
	{
		FHOLCrusadeFronts Fronts = In;
		Fronts.MiniCooldown = 0;
		return Fronts;
	}

	bool CanLaunchMain(const FHOLCrusadeFronts In)
	{
		return In.MainCooldown <= 0;
	}

	bool CanLaunchMini(const FHOLCrusadeFronts In)
	{
		return In.MiniCooldown <= 0;
	}
}
