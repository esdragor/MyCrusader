// CELEBORN-1157c (D1108, D1114, D1117, D839, D838): the Damned Lord's passive "Moisson" (HOLHarvest in Script/Factions/HOLHarvestStacks.as). Every value is READ from the rule
// (cap, seconds, radius, percent) and the scene is built around it; the answers are computed by the code under test.
// Red on the first commit (stubs: nothing counted, cap 0, radius 0), green with the rule.

const FVector HarvestLord = FVector(0.0, 0.0, 0.0);

// A tolerance check is written inline (Math::Abs < 0.0001): T has no near-equal assert.
// A death at a given distance from the Lord on the X axis.
FVector HarvestDeathAt(double Distance)
{
	return FVector(Distance, 0.0, 0.0);
}

// Effect: a death inside the circle adds one stack, a death outside does nothing, and the circle is permanent (no zone needed); the edge counts (distance <= radius).
void Test_HarvestStackCountsOnlyTheDeathsAroundTheLord(FUnitTest& T)
{
	const double Radius = HOLHarvest::RadiusCm();
	T.AssertTrue(Radius > 0.0, "the circle has a real radius");
	FHOLHarvestStacks Stacks;
	const bool bInside = HOLHarvest::OnDeath(Stacks, HarvestLord, HarvestDeathAt(Radius - 100.0), 0.0, false);
	const bool bAtEdge = HOLHarvest::OnDeath(Stacks, HarvestLord, HarvestDeathAt(Radius), 0.0, false);
	const bool bOutside = HOLHarvest::OnDeath(Stacks, HarvestLord, HarvestDeathAt(Radius + 100.0), 0.0, false);
	T.AssertTrue(bInside, "a death inside the circle feeds the stacks");
	T.AssertTrue(bAtEdge, "a death exactly on the edge feeds the stacks");
	T.AssertFalse(bOutside, "a death outside the circle does not");
	const int Count = HOLHarvest::CountAt(Stacks, 0.0);
	T.AssertEquals(2, Count, "two stacks: the death outside gave none");
}

// Effect: the stacks never pass the cap, and the Hunger talent (Faim insatiable) raises it.
void Test_HarvestStackStopsAtTheCapAndTheHungerTalentRaisesIt(FUnitTest& T)
{
	const int Cap = HOLHarvest::CapOf(false);
	const int CapWithHunger = HOLHarvest::CapOf(true);
	T.AssertTrue(Cap > 0, "the cap is a real number of stacks");
	T.AssertTrue(CapWithHunger > Cap, "the Hunger talent raises the cap");
	FHOLHarvestStacks Plain;
	FHOLHarvestStacks Hungry;
	for (int I = 0; I < CapWithHunger + 5; I++)
	{
		HOLHarvest::OnDeath(Plain, HarvestLord, HarvestDeathAt(10.0), 0.0, false);
		HOLHarvest::OnDeath(Hungry, HarvestLord, HarvestDeathAt(10.0), 0.0, true);
	}
	const int PlainCount = HOLHarvest::CountAt(Plain, 0.0);
	const int HungryCount = HOLHarvest::CountAt(Hungry, 0.0);
	T.AssertEquals(Cap, PlainCount, "without the talent the stacks stop at the cap");
	T.AssertEquals(CapWithHunger, HungryCount, "with the talent they stop at the raised cap");
}

// Effect: the stacks fall once the duration has passed since the LAST death, and a new death renews them all.
void Test_HarvestStackExpiresAfterTheLastDeathAndEveryDeathRenews(FUnitTest& T)
{
	const double Seconds = HOLHarvest::SecondsOf();
	T.AssertTrue(Seconds > 1.0, "the stacks last a real duration");
	FHOLHarvestStacks Stacks;
	HOLHarvest::OnDeath(Stacks, HarvestLord, HarvestDeathAt(10.0), 0.0, false);
	HOLHarvest::OnDeath(Stacks, HarvestLord, HarvestDeathAt(10.0), 5.0, false);
	const int JustBefore = HOLHarvest::CountAt(Stacks, 5.0 + Seconds - 0.5);
	const int AtTheEnd = HOLHarvest::CountAt(Stacks, 5.0 + Seconds + 0.5);
	T.AssertEquals(2, JustBefore, "both stacks live until the duration after the last death (the first death's own end passed: it was renewed)");
	T.AssertEquals(0, AtTheEnd, "all the stacks are gone once the duration has passed since the last death");
	HOLHarvest::OnDeath(Stacks, HarvestLord, HarvestDeathAt(10.0), 5.0 + Seconds + 1.0, false);
	const int AfterRestart = HOLHarvest::CountAt(Stacks, 5.0 + Seconds + 1.0);
	T.AssertEquals(1, AfterRestart, "a death after the stacks fell starts again from one, not from the old count");
}

// Effect: each stack gives its percent of damage and of attack speed; with none the multipliers are 1.
void Test_HarvestStackRaisesDamageAndAttackSpeed(FUnitTest& T)
{
	const int Percent = HOLHarvest::DamagePercentPerStack();
	T.AssertTrue(Percent > 0, "a stack gives a real percent");
	FHOLHarvestStacks Stacks;
	const double None = HOLHarvest::DamageMultiplier(Stacks, 0.0);
	T.AssertTrue(Math::Abs(1.0 - None) < 0.0001, "without stacks the damage is unchanged");
	for (int I = 0; I < 4; I++)
		HOLHarvest::OnDeath(Stacks, HarvestLord, HarvestDeathAt(10.0), 0.0, false);
	const double Damage = HOLHarvest::DamageMultiplier(Stacks, 0.0);
	const double Speed = HOLHarvest::AttackSpeedMultiplier(Stacks, 0.0);
	const double Expected = 1.0 + 4.0 * double(Percent) / 100.0;
	T.AssertTrue(Math::Abs(Expected - Damage) < 0.0001, "four stacks: four times the percent more damage");
	T.AssertTrue(Math::Abs(Expected - Speed) < 0.0001, "four stacks: four times the percent more attack speed");
	const double Late = HOLHarvest::DamageMultiplier(Stacks, 1000.0);
	T.AssertTrue(Math::Abs(1.0 - Late) < 0.0001, "expired stacks give nothing");
}

// Effect: the Great Harvest puts the stacks at the cap, from none, and they last the full duration; the cap with the talent is the raised one.
void Test_HarvestStackGreatHarvestSetsTheCap(FUnitTest& T)
{
	FHOLHarvestStacks Stacks;
	HOLHarvest::SetToCap(Stacks, 100.0, false);
	const int Count = HOLHarvest::CountAt(Stacks, 100.0);
	T.AssertEquals(HOLHarvest::CapOf(false), Count, "the stacks are at the cap");
	T.AssertTrue(Count > 0, "the cap is real (the stub cap of 0 cannot pass)");
	const int StillThere = HOLHarvest::CountAt(Stacks, 100.0 + HOLHarvest::SecondsOf() - 0.5);
	T.AssertEquals(Count, StillThere, "they last the full duration from the cast");
	FHOLHarvestStacks Hungry;
	HOLHarvest::SetToCap(Hungry, 0.0, true);
	const int HungryCount = HOLHarvest::CountAt(Hungry, 0.0);
	T.AssertEquals(HOLHarvest::CapOf(true), HungryCount, "with the talent the Great Harvest reaches the raised cap");
}

// CELEBORN-2047: a record of the log of deaths, as UHOLUnitSubsystem::RecordUnitDeath writes it (Sequence rising, a place).
FHOLUnitDeathRecord HarvestLoggedDeath(int Sequence, double Distance)
{
	FHOLUnitDeathRecord Record;
	Record.Sequence = Sequence;
	Record.Location = FVector(Distance, 0.0, 0.0);
	return Record;
}

// Effect: the stacks are CALCULATED from the log of deaths: a death in the circle (ally or enemy, the log does not say) feeds them, outside none, and a death already read is not counted twice.
void Test_HarvestFeedCountsTheLoggedDeathsAroundTheLordOnce(FUnitTest& T)
{
	const double Radius = HOLHarvest::RadiusCm();
	TArray<FHOLUnitDeathRecord> Log;
	Log.Add(HarvestLoggedDeath(11, Radius - 100.0));
	Log.Add(HarvestLoggedDeath(12, Radius + 100.0));
	Log.Add(HarvestLoggedDeath(13, 0.0));
	FHOLHarvestStacks Stacks;
	const HOLHarvest::FHOLHarvestFeed First = HOLHarvest::FeedDeaths(Stacks, HarvestLord, Log, 10, 5.0, false);
	T.AssertEquals(2, First.Fed, "two of the three deaths are in the circle");
	T.AssertEquals(13, First.LastSequence, "the last sequence read is given back");
	T.AssertEquals(2, HOLHarvest::CountAt(Stacks, 5.0), "two stacks");
	Log.Add(HarvestLoggedDeath(14, 10.0));
	const HOLHarvest::FHOLHarvestFeed Second = HOLHarvest::FeedDeaths(Stacks, HarvestLord, Log, First.LastSequence, 6.0, false);
	T.AssertEquals(1, Second.Fed, "only the new death is read again");
	T.AssertEquals(3, HOLHarvest::CountAt(Stacks, 6.0), "three stacks, the old deaths were not counted twice");
	const HOLHarvest::FHOLHarvestFeed Third = HOLHarvest::FeedDeaths(Stacks, HarvestLord, Log, Second.LastSequence, 7.0, false);
	T.AssertEquals(0, Third.Fed, "nothing new, nothing counted");
	T.AssertEquals(14, Third.LastSequence, "the sequence stays");
}

// Effect: the damage and attack speed percent laid on the Lord is the stacks times the percent of one stack, and nothing once they fell.
void Test_HarvestBonusPercentFollowsTheStacksFedByTheLog(FUnitTest& T)
{
	TArray<FHOLUnitDeathRecord> Log;
	for (int I = 1; I <= 4; I++)
		Log.Add(HarvestLoggedDeath(I, 100.0));
	FHOLHarvestStacks Stacks;
	HOLHarvest::FeedDeaths(Stacks, HarvestLord, Log, 0, 0.0, false);
	const int Count = HOLHarvest::CountAt(Stacks, 0.0);
	T.AssertEquals(4, Count, "four stacks from four deaths");
	const int Percent = HOLHarvest::BonusPercentAt(Stacks, 0.0);
	T.AssertEquals(Count * HOLHarvest::DamagePercentPerStack(), Percent, "the bonus is the stacks times the percent of one stack");
	T.AssertTrue(Percent > 0, "a real bonus");
	T.AssertEquals(0, HOLHarvest::BonusPercentAt(Stacks, 1000.0), "expired stacks give no bonus");
}
