// Templar crusade cooldowns, pure rule (GDD § 13.7, D136 / D185). The main call and the mini-crusade have independent cooldowns.

// EFFECT: starting the mini-crusade cooldown blocks the mini-crusade only; the main call stays available (two fronts).
void Test_MiniCooldownDoesNotBlockTheMainCall(FUnitTest& T)
{
	FHOLCrusadeFronts Fronts;
	Fronts = HOLCrusadeCooldowns::StartMini(Fronts, 240);
	T.AssertFalse(HOLCrusadeCooldowns::CanLaunchMini(Fronts), "the mini-crusade is on cooldown");
	T.AssertTrue(HOLCrusadeCooldowns::CanLaunchMain(Fronts), "the main call is not blocked by the mini-crusade cooldown");
	T.AssertEquals(0, Fronts.MainCooldown, "the main cooldown is untouched");
}

// EFFECT: starting the main call's cooldown does not block or lengthen the mini-crusade: a second front can open while the first is out.
void Test_MainCooldownDoesNotBlockTheMiniCrusade(FUnitTest& T)
{
	FHOLCrusadeFronts Fronts;
	Fronts = HOLCrusadeCooldowns::StartMain(Fronts, 600);
	T.AssertFalse(HOLCrusadeCooldowns::CanLaunchMain(Fronts), "the main call is on cooldown");
	T.AssertTrue(HOLCrusadeCooldowns::CanLaunchMini(Fronts), "the mini-crusade is available during the main cooldown");
	Fronts = HOLCrusadeCooldowns::StartMini(Fronts, 240);
	T.AssertEquals(600, Fronts.MainCooldown, "starting the mini-crusade does not change the main cooldown");
	T.AssertEquals(240, Fronts.MiniCooldown, "the mini-crusade has its own cooldown");
}

// EFFECT: time passes on both cooldowns separately, never below zero, and each front becomes available when ITS cooldown ends.
void Test_CooldownsTickIndependentlyAndNeverBelowZero(FUnitTest& T)
{
	FHOLCrusadeFronts Fronts;
	Fronts = HOLCrusadeCooldowns::StartMain(Fronts, 600);
	Fronts = HOLCrusadeCooldowns::StartMini(Fronts, 240);
	Fronts = HOLCrusadeCooldowns::Tick(Fronts, 100);
	T.AssertEquals(500, Fronts.MainCooldown, "100 s elapsed on the main cooldown");
	T.AssertEquals(140, Fronts.MiniCooldown, "100 s elapsed on the mini cooldown");
	Fronts = HOLCrusadeCooldowns::Tick(Fronts, 140);
	T.AssertTrue(HOLCrusadeCooldowns::CanLaunchMini(Fronts), "the mini-crusade is available when its own cooldown ends");
	T.AssertFalse(HOLCrusadeCooldowns::CanLaunchMain(Fronts), "the main call is still on cooldown");
	Fronts = HOLCrusadeCooldowns::Tick(Fronts, 10000);
	T.AssertEquals(0, Fronts.MainCooldown, "never below zero (main)");
	T.AssertEquals(0, Fronts.MiniCooldown, "never below zero (mini)");
}

// EFFECT: the Counter-crusade (D185) makes the mini-crusade available at once, with the main cooldown left as it was.
void Test_CounterCrusadeResetsOnlyTheMiniCooldown(FUnitTest& T)
{
	FHOLCrusadeFronts Fronts;
	Fronts = HOLCrusadeCooldowns::StartMain(Fronts, 600);
	Fronts = HOLCrusadeCooldowns::StartMini(Fronts, 480);
	Fronts = HOLCrusadeCooldowns::ResetMini(Fronts);
	T.AssertTrue(HOLCrusadeCooldowns::CanLaunchMini(Fronts), "the mini-crusade is available at once after a repelled assault");
	T.AssertEquals(600, Fronts.MainCooldown, "the main cooldown is not reset");
}

// EFFECT (real chain): a FAILED mini-crusade gives the long cooldown through ResolveMiniCrusade; the mini-crusade stays blocked for exactly that
// long and the main call is never affected.
void Test_FailedMiniCrusadeBlocksOnlyTheMiniFrontForTheLongCooldown(FUnitTest& T)
{
	const HOLCrusadeRules::FHOLMiniCrusadeOutcome Lost = HOLCrusadeRules::ResolveMiniCrusade(false, 1000, 40, 120, 240, 480);
	FHOLCrusadeFronts Fronts;
	Fronts = HOLCrusadeCooldowns::StartMini(Fronts, Lost.CooldownSeconds);
	Fronts = HOLCrusadeCooldowns::Tick(Fronts, Lost.CooldownSeconds - 1);
	T.AssertFalse(HOLCrusadeCooldowns::CanLaunchMini(Fronts), "still blocked one second before the long cooldown ends");
	T.AssertTrue(HOLCrusadeCooldowns::CanLaunchMain(Fronts), "the main call was never blocked");
	Fronts = HOLCrusadeCooldowns::Tick(Fronts, 1);
	T.AssertTrue(HOLCrusadeCooldowns::CanLaunchMini(Fronts), "available exactly when the long cooldown ends");
}
