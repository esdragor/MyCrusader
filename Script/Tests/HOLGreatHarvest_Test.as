// GALADRIEL-V4A (D839, D838; D681 (2), D36, D55): the selection rule of the Damned Lord's "Grande Moisson" (HOLGreatHarvest in Script/Factions/HOLGreatHarvest.as). The threshold
// is READ from the rule (never retyped here), the targets are built around it; the answer is computed by the code under test.
// RED on the first commit (IsExecuted executes nobody, so Plan and CountOf find nothing).

// A zone of targets (all with the same maximum, none a hero unless said): health values in percent of that maximum.
void GreatHarvestZone(const TArray<float>& Percents, TArray<float>& Health, TArray<float>& MaxHealth, TArray<bool>& IsHero)
{
	for (int I = 0; I < Percents.Num(); I++)
	{
		Health.Add(Percents[I]);
		MaxHealth.Add(100.f);
		IsHero.Add(false);
	}
}

// Effect: of five ordinary enemies, only the one under the threshold (and alive) is executed; one exactly AT the threshold, one above, a full one and a dead one are spared.
void Test_GreatHarvestExecutesOnlyTheOrdinaryUnderTheThreshold(FUnitTest& T)
{
	const float Share = float(HOLGreatHarvest::ThresholdPercent());
	T.AssertTrue(Share > 0.f && Share < 100.f, "the threshold is a real share of the maximum");
	TArray<float> Percents;
	Percents.Add(Share - 1.f);
	Percents.Add(Share);
	Percents.Add(Share + 1.f);
	Percents.Add(100.f);
	Percents.Add(0.f);
	TArray<float> Health;
	TArray<float> MaxHealth;
	TArray<bool> IsHero;
	GreatHarvestZone(Percents, Health, MaxHealth, IsHero);
	const TArray<bool> Executed = HOLGreatHarvest::Plan(Health, MaxHealth, IsHero);
	T.AssertEquals(Percents.Num(), Executed.Num(), "one answer per target");
	if (Executed.Num() != Percents.Num())
		return;
	T.AssertTrue(Executed[0], "an ordinary enemy just under the threshold is executed");
	T.AssertFalse(Executed[1], "an enemy exactly at the threshold is not (strictly under)");
	T.AssertFalse(Executed[2], "an enemy just above the threshold is spared");
	T.AssertFalse(Executed[3], "a full-health enemy is spared");
	T.AssertFalse(Executed[4], "an enemy already dead is not executed a second time");
	T.AssertEquals(1, HOLGreatHarvest::CountOf(Executed), "exactly one execution in the zone");
}

// Heroes are never executed (D37, D57), however low they are; an ordinary unit as low as the hero is.
void Test_GreatHarvestNeverExecutesAHero(FUnitTest& T)
{
	TArray<float> Health;
	TArray<float> MaxHealth;
	TArray<bool> IsHero;
	Health.Add(1.f);
	MaxHealth.Add(450.f);
	IsHero.Add(true);
	Health.Add(1.f);
	MaxHealth.Add(100.f);
	IsHero.Add(false);
	const TArray<bool> Executed = HOLGreatHarvest::Plan(Health, MaxHealth, IsHero);
	T.AssertEquals(2, Executed.Num(), "one answer per target");
	if (Executed.Num() != 2)
		return;
	T.AssertFalse(Executed[0], "a hero at 1 health is spared");
	T.AssertTrue(Executed[1], "an ordinary unit at 1 health is executed");
	T.AssertEquals(1, HOLGreatHarvest::CountOf(Executed), "only the ordinary unit counts");
}

// The share is of each target's own maximum: 30 health is under the threshold for a 450-health unit, not for a 100-health one.
void Test_GreatHarvestThresholdFollowsTheMaximum(FUnitTest& T)
{
	TArray<float> Health;
	TArray<float> MaxHealth;
	TArray<bool> IsHero;
	Health.Add(30.f);
	MaxHealth.Add(450.f);
	IsHero.Add(false);
	Health.Add(30.f);
	MaxHealth.Add(100.f);
	IsHero.Add(false);
	const TArray<bool> Executed = HOLGreatHarvest::Plan(Health, MaxHealth, IsHero);
	T.AssertEquals(2, Executed.Num(), "one answer per target");
	if (Executed.Num() != 2)
		return;
	T.AssertTrue(Executed[0], "30 of 450 is under the threshold share");
	T.AssertFalse(Executed[1], "30 of 100 is above the threshold share");
}

// A target without a maximum or a hero flag (lists of different lengths) is left alone, no crash.
void Test_GreatHarvestLeavesAnUnknownTargetAlone(FUnitTest& T)
{
	TArray<float> Health;
	Health.Add(1.f);
	Health.Add(1.f);
	TArray<float> MaxHealth;
	MaxHealth.Add(100.f);
	TArray<bool> IsHero;
	IsHero.Add(false);
	const TArray<bool> Executed = HOLGreatHarvest::Plan(Health, MaxHealth, IsHero);
	T.AssertEquals(2, Executed.Num(), "one answer per health value");
	if (Executed.Num() != 2)
		return;
	T.AssertTrue(Executed[0], "the target with its maximum and flag is executed");
	T.AssertFalse(Executed[1], "the target without them is left alone");
}

// GALADRIEL-V4B (Q-grande-moisson-valeurs-V4A.md Q1 default A): the Lord's heal follows the executions the plan finds, through the real chain Plan -> CountOf -> HealOf.
// RED on the first commit (HealOf is a stub that heals nothing).
void Test_GreatHarvestHealFollowsTheExecutionsOfThePlan(FUnitTest& T)
{
	const float Share = float(HOLGreatHarvest::ThresholdPercent());
	TArray<float> Percents;
	Percents.Add(Share - 1.f);
	Percents.Add(Share - 2.f);
	Percents.Add(Share + 10.f);
	TArray<float> Health;
	TArray<float> MaxHealth;
	TArray<bool> IsHero;
	GreatHarvestZone(Percents, Health, MaxHealth, IsHero);
	const int Executions = HOLGreatHarvest::CountOf(HOLGreatHarvest::Plan(Health, MaxHealth, IsHero));
	T.AssertEquals(2, Executions, "two ordinary enemies are executed in the zone");
	const float OneHeal = HOLGreatHarvest::HealOf(1, 1000.f);
	const float Heal = HOLGreatHarvest::HealOf(Executions, 1000.f);
	T.AssertTrue(OneHeal > 0.f, "one execution heals the Lord");
	T.AssertTrue(Heal > OneHeal, "two executions heal more than one");
	T.AssertEquals(2.f * OneHeal, Heal, "under the cap the heal is proportional to the executions");
	T.AssertEquals(0.f, HOLGreatHarvest::HealOf(0, 1000.f), "no execution, no heal");
	T.AssertEquals(0.f, HOLGreatHarvest::HealOf(3, 0.f), "a Lord without a maximum gains nothing");
}

// The heal is capped per cast: a huge zone cannot heal more than the cap share of the Lord's maximum.
void Test_GreatHarvestHealIsCappedPerCast(FUnitTest& T)
{
	const float Max = 1000.f;
	const float Cap = Max * float(HOLGreatHarvest::HealCapPercent()) / 100.f;
	T.AssertTrue(Cap > 0.f && Cap < Max, "the cap is a real share of the maximum");
	T.AssertEquals(Cap, HOLGreatHarvest::HealOf(1000, Max), "a thousand executions heal exactly the cap");
	T.AssertTrue(HOLGreatHarvest::HealOf(1, Max) < Cap, "one execution is under the cap");
}

// The Lord never gains more than he lacks, and a dead Lord gains nothing.
void Test_GreatHarvestHealNeverOverhealsNorRaisesTheDead(FUnitTest& T)
{
	const float Max = 1000.f;
	const float OneHeal = HOLGreatHarvest::HealOf(1, Max);
	T.AssertTrue(OneHeal > 0.f, "one execution heals the Lord");
	T.AssertEquals(OneHeal, HOLGreatHarvest::HealApplied(Max - OneHeal - 100.f, Max, 1), "a wounded Lord gets the whole heal");
	T.AssertEquals(5.f, HOLGreatHarvest::HealApplied(Max - 5.f, Max, 1), "a nearly full Lord gets only what he lacks");
	T.AssertEquals(0.f, HOLGreatHarvest::HealApplied(Max, Max, 4), "a full Lord gets nothing");
	T.AssertEquals(0.f, HOLGreatHarvest::HealApplied(0.f, Max, 4), "a dead Lord is not raised by the heal");
}

// The fiche's figure (~25 %, SeigneurDamne.md, D36) is the default of the cvar.
void Test_GreatHarvestDefaultThresholdIsTheFiches(FUnitTest& T)
{
	T.AssertEquals(25, HOLGreatHarvest::ThresholdPercent(), "the default threshold is the fiche's 25 percent");
}

// GALADRIEL-1120 (D1089, prio:55): the CALLER of the rule. RED on the first commit (Victims finds nobody, Announce / Tick do nothing).
// Effect: of the enemies round the announced centre, exactly the ordinary ones under the threshold are picked (their ids); a hero, a healthy one, one OUTSIDE the zone are spared.
void Test_GreatHarvestVictimsAreTheOrdinaryWoundedInsideTheZone(FUnitTest& T)
{
	const float Share = float(HOLGreatHarvest::ThresholdPercent());
	const double Radius = HOLGreatHarvest::RadiusCm();
	T.AssertTrue(Radius > 0.0, "the zone has a real radius");
	const FVector Centre = FVector(1000.0, 2000.0, 0.0);
	TArray<int> Ids;
	TArray<FVector> Locations;
	TArray<float> Health;
	TArray<float> MaxHealth;
	TArray<bool> IsHero;
	// 0: wounded ordinary inside; 1: wounded HERO inside; 2: healthy inside; 3: wounded ordinary OUTSIDE; 4: wounded elite (ordinary flag) at the edge inside.
	TArray<float> Percents;
	Percents.Add(Share - 1.f);	Percents.Add(1.f);	Percents.Add(100.f);	Percents.Add(1.f);	Percents.Add(Share - 5.f);
	TArray<double> Offsets;
	Offsets.Add(0.0);	Offsets.Add(10.0);	Offsets.Add(20.0);	Offsets.Add(Radius * 2.0);	Offsets.Add(Radius - 1.0);
	for (int I = 0; I < 5; I++)
	{
		Ids.Add(100 + I);
		Locations.Add(FVector(Centre.X + Offsets[I], Centre.Y, 0.0));
		Health.Add(Percents[I]);
		MaxHealth.Add(100.f);
		IsHero.Add(I == 1);
	}
	const TArray<int> Victims = HOLGreatHarvest::Victims(Ids, Locations, Health, MaxHealth, IsHero, Centre, Radius);
	T.AssertEquals(2, Victims.Num(), "two ordinary wounded enemies are inside the zone");
	if (Victims.Num() != 2)
		return;
	T.AssertEquals(100, Victims[0], "the wounded ordinary enemy at the centre is executed");
	T.AssertEquals(104, Victims[1], "the wounded one at the edge of the zone is executed too (elites included)");
	// The heal the caller applies follows the number of victims, through the real rule.
	const float Heal = HOLGreatHarvest::HealApplied(500.f, 1000.f, Victims.Num());
	T.AssertEquals(HOLGreatHarvest::HealOf(2, 1000.f), Heal, "the Lord regains the heal of two executions");
}

// The zone is ANNOUNCED: nothing is due before the impact, the impact is due once, then the zone is spent.
void Test_GreatHarvestZoneIsAnnouncedThenStrikesOnce(FUnitTest& T)
{
	const double Delay = HOLGreatHarvest::DelaySeconds();
	T.AssertTrue(Delay > 0.0, "the zone is announced before it strikes");
	FHOLGreatHarvestZone Zone = HOLGreatHarvest::Announce(FVector(1.0, 2.0, 0.0), 50.0, Delay);
	T.AssertTrue(Zone.bActive, "an announced zone is active");
	T.AssertFalse(HOLGreatHarvest::Tick(Zone, 50.0 + Delay * 0.5), "nothing strikes before the impact");
	T.AssertTrue(Zone.bActive, "the zone waits");
	T.AssertTrue(HOLGreatHarvest::Tick(Zone, 50.0 + Delay), "the zone strikes at the impact");
	T.AssertFalse(Zone.bActive, "the zone is spent after the strike");
	T.AssertFalse(HOLGreatHarvest::Tick(Zone, 50.0 + Delay + 1.0), "it strikes once only");
}

// CELEBORN-2150 (D1089, prio:55): the server's list of announced casts. RED on the first commit (TickStrikes finds nothing due).
// Effect: two Lords announce at different moments; each impact is handed back ONCE, with its Lord's id, and the spent strike leaves the list while the other keeps waiting.
void Test_GreatHarvestStrikesComeDueOneByOneAndAreSpent(FUnitTest& T)
{
	const double Delay = HOLGreatHarvest::DelaySeconds();
	T.AssertTrue(Delay > 0.0, "a cast is announced before it strikes");
	TArray<FHOLGreatHarvestStrike> Strikes;
	Strikes.Add(HOLGreatHarvest::Begin(7, FVector(0.0, 0.0, 0.0), 10.0, Delay));
	Strikes.Add(HOLGreatHarvest::Begin(9, FVector(500.0, 0.0, 0.0), 12.0, Delay));
	T.AssertEquals(2, Strikes.Num(), "two casts wait");
	TArray<int> Due = HOLGreatHarvest::TickStrikes(Strikes, 10.0 + Delay * 0.5);
	T.AssertEquals(0, Due.Num(), "nothing is due before the first impact");
	T.AssertEquals(2, Strikes.Num(), "both casts still wait");
	Due = HOLGreatHarvest::TickStrikes(Strikes, 10.0 + Delay);
	T.AssertEquals(1, Due.Num(), "the first cast strikes at its impact");
	if (Due.Num() != 1)
		return;
	T.AssertEquals(7, Due[0], "the first Lord's id comes back");
	T.AssertEquals(1, Strikes.Num(), "the spent cast leaves the list");
	Due = HOLGreatHarvest::TickStrikes(Strikes, 10.0 + Delay + 0.5);
	T.AssertEquals(0, Due.Num(), "the first cast does not strike twice, the second is not due yet");
	Due = HOLGreatHarvest::TickStrikes(Strikes, 12.0 + Delay);
	T.AssertEquals(1, Due.Num(), "the second cast strikes at its own impact");
	if (Due.Num() != 1)
		return;
	T.AssertEquals(9, Due[0], "the second Lord's id comes back");
	T.AssertEquals(0, Strikes.Num(), "the list is empty once both are spent");
}

// CELEBORN-2150b (D1089, D681 (2), prio:55): the kit cell's decision. RED on the first commit (Decide is a stub that never accepts).
// Effect: the refusals come in the order dead / level / cool-down; an accepted cast writes a cool-down end that refuses the next cast until it ends, and its announced strike
// then comes due at the impact (the real chain Decide -> Begin -> TickStrikes).
void Test_GreatHarvestCellIsDecidedByLevelLifeAndCooldown(FUnitTest& T)
{
	const int Unlock = HOLGreatHarvest::UnlockLevel();
	T.AssertEquals(10, Unlock, "the Great Harvest is the level 10 ultimate (fiche, D42)");
	const FHOLGreatHarvestLaunch Dead = HOLGreatHarvest::Decide(Unlock, false, 0, 5000);
	T.AssertFalse(Dead.bAccepted, "a dead Lord does not cast");
	T.AssertEquals(HOLGreatHarvest::RefusalDead(), Dead.Refusal, "the refusal says dead");
	const FHOLGreatHarvestLaunch Low = HOLGreatHarvest::Decide(Unlock - 1, true, 0, 5000);
	T.AssertFalse(Low.bAccepted, "a level 9 Lord does not cast");
	T.AssertEquals(HOLGreatHarvest::RefusalLevel(), Low.Refusal, "the refusal says level");
	const FHOLGreatHarvestLaunch Busy = HOLGreatHarvest::Decide(Unlock, true, 9000, 5000);
	T.AssertFalse(Busy.bAccepted, "a cast still cooling down is refused");
	T.AssertEquals(HOLGreatHarvest::RefusalCooldown(), Busy.Refusal, "the refusal says cool-down");
	T.AssertEquals(9000, Busy.NewCooldownEndMs, "a refusal leaves the cool-down alone");
	const FHOLGreatHarvestLaunch Ok = HOLGreatHarvest::Decide(Unlock, true, 0, 5000);
	T.AssertTrue(Ok.bAccepted, "a living level 10 Lord with no cool-down casts");
	T.AssertEquals(5000 + HOLGreatHarvest::CooldownMs(), Ok.NewCooldownEndMs, "the cast writes its cool-down end");
	const FHOLGreatHarvestLaunch Again = HOLGreatHarvest::Decide(Unlock + 1, true, Ok.NewCooldownEndMs, 5001);
	T.AssertFalse(Again.bAccepted, "a second cast right after is refused");
	const FHOLGreatHarvestLaunch Later = HOLGreatHarvest::Decide(Unlock, true, Ok.NewCooldownEndMs, Ok.NewCooldownEndMs);
	T.AssertTrue(Later.bAccepted, "the cool-down ends AT its end");
	if (!Ok.bAccepted)
		return;
	TArray<FHOLGreatHarvestStrike> Strikes;
	const double Delay = HOLGreatHarvest::DelaySeconds();
	Strikes.Add(HOLGreatHarvest::Begin(3, FVector(0.0, 0.0, 0.0), 5.0, Delay));
	const TArray<int> Due = HOLGreatHarvest::TickStrikes(Strikes, 5.0 + Delay);
	T.AssertEquals(1, Due.Num(), "the accepted cast strikes at its impact");
}
