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
