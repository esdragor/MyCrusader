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

// The fiche's figure (~25 %, SeigneurDamne.md, D36) is the default of the cvar.
void Test_GreatHarvestDefaultThresholdIsTheFiches(FUnitTest& T)
{
	T.AssertEquals(25, HOLGreatHarvest::ThresholdPercent(), "the default threshold is the fiche's 25 percent");
}
