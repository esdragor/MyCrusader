// The Necromancer's raise (HOLRaiseRules.as, on the corpses of HOLCorpseRules.as). Fixture numbers; the game's values (LQ-10) are
// checked through the Default* functions only.

// A raise in range turns one corpse into one Skeleton: the corpse is gone and the population grows by the cost.
void Test_RaiseConsumesCorpseAndAddsPopulation(FUnitTest& T)
{
	FHOLCorpseStore Store = HOLCorpseRules::MakeStore(75.0f, 60);
	HOLCorpseRules::Add(Store, 1, n"Spearman", FVector(500, 0, 0), 10.0f);
	HOLCorpseRules::Add(Store, 1, n"Spearman", FVector(900, 0, 0), 11.0f);
	int Population = 10;
	const EHOLRaiseResult Result = HOLRaiseRules::CompleteRaise(Store, FVector(0, 0, 0), 1200.0f, 20.0f, Population, 50, 1);
	T.AssertTrue(Result == EHOLRaiseResult::Raised, "a corpse in range is raised");
	T.AssertEquals(11, Population, "the Skeleton counts in the population");
	T.AssertEquals(1, HOLCorpseRules::CountOf(Store, 1), "exactly one corpse was consumed (1 corpse = 1 Skeleton)");
}

// No corpse in range (too far, or none): refused, nothing changes.
void Test_RaiseRefusedWithoutCorpseInRange(FUnitTest& T)
{
	FHOLCorpseStore Store = HOLCorpseRules::MakeStore(75.0f, 60);
	HOLCorpseRules::Add(Store, 1, n"Spearman", FVector(1300, 0, 0), 10.0f);
	int Population = 10;
	const EHOLRaiseResult Far = HOLRaiseRules::CompleteRaise(Store, FVector(0, 0, 0), 1200.0f, 20.0f, Population, 50, 1);
	T.AssertTrue(Far == EHOLRaiseResult::NoCorpse, "13 m away is out of the 12 m range");
	T.AssertEquals(10, Population, "no population gained");
	T.AssertEquals(1, HOLCorpseRules::CountOf(Store, 1), "the far corpse is kept");
	FHOLCorpseStore Empty = HOLCorpseRules::MakeStore(75.0f, 60);
	const EHOLRaiseResult None = HOLRaiseRules::CanRaise(Empty, FVector(0, 0, 0), 1200.0f, 20.0f, 0, 50, 1);
	T.AssertTrue(None == EHOLRaiseResult::NoCorpse, "an empty field refuses the order");
}

// Population full (D391): the Skeleton does not arrive, and the corpse is NOT consumed.
void Test_RaiseBlockedByPopulationKeepsCorpse(FUnitTest& T)
{
	FHOLCorpseStore Store = HOLCorpseRules::MakeStore(75.0f, 60);
	HOLCorpseRules::Add(Store, 0, n"Peasant", FVector(100, 0, 0), 10.0f);
	int Population = 50;
	const EHOLRaiseResult Check = HOLRaiseRules::CanRaise(Store, FVector(0, 0, 0), 1200.0f, 20.0f, Population, 50, 1);
	T.AssertTrue(Check == EHOLRaiseResult::PopulationFull, "50 of 50: no room");
	const EHOLRaiseResult Result = HOLRaiseRules::CompleteRaise(Store, FVector(0, 0, 0), 1200.0f, 20.0f, Population, 50, 1);
	T.AssertTrue(Result == EHOLRaiseResult::PopulationFull, "the raise is blocked");
	T.AssertEquals(50, Population, "population unchanged");
	T.AssertEquals(1, HOLCorpseRules::CountOf(Store, 0), "the corpse stays for a later raise");
	Population = 49;
	const EHOLRaiseResult Fits = HOLRaiseRules::CompleteRaise(Store, FVector(0, 0, 0), 1200.0f, 20.0f, Population, 50, 1);
	T.AssertTrue(Fits == EHOLRaiseResult::Raised, "49 of 50 leaves room for one");
	T.AssertEquals(50, Population, "now full");
}

// The channel lasts 3 s (LQ-10) unless the talent removes it; a corpse that ends DURING the channel is lost to the raise.
void Test_RaiseChannelAndCorpseExpiringDuringIt(FUnitTest& T)
{
	const float Channel = HOLRaiseRules::DefaultChannelSeconds();
	T.AssertTrue(Channel == 3.0f, "3 s of channel by default");
	T.AssertTrue(HOLRaiseRules::ChannelOf(true) == 0.0f, "Levee prompte removes the channel");
	T.AssertTrue(HOLRaiseRules::ChannelOf(false) == 3.0f, "no talent, 3 s");
	T.AssertEquals(1, HOLRaiseRules::DefaultPopulationCost(), "a Skeleton costs 1 population");
	FHOLCorpseStore Store = HOLCorpseRules::MakeStore(75.0f, 60);
	HOLCorpseRules::Add(Store, 1, n"Spearman", FVector(0, 0, 0), 0.0f);
	const float StartTime = 73.0f;
	int Population = 0;
	const EHOLRaiseResult AtStart = HOLRaiseRules::CanRaise(Store, FVector(0, 0, 0), 1200.0f, StartTime, Population, 50, 1);
	T.AssertTrue(AtStart == EHOLRaiseResult::Raised, "at 73 s the corpse (ends at 75 s) can be started on");
	const float Finish = HOLRaiseRules::FinishTime(StartTime, false);
	T.AssertTrue(Finish == 76.0f, "73 s + 3 s of channel");
	const EHOLRaiseResult AtEnd = HOLRaiseRules::CompleteRaise(Store, FVector(0, 0, 0), 1200.0f, Finish, Population, 50, 1);
	T.AssertTrue(AtEnd == EHOLRaiseResult::NoCorpse, "the corpse ended at 75 s, before the channel did");
	T.AssertEquals(0, Population, "no Skeleton arrived");
	const float QuickFinish = HOLRaiseRules::FinishTime(StartTime, true);
	const EHOLRaiseResult Quick = HOLRaiseRules::CompleteRaise(Store, FVector(0, 0, 0), 1200.0f, QuickFinish, Population, 50, 1);
	T.AssertTrue(Quick == EHOLRaiseResult::Raised, "with the talent the raise ends at 73 s, the corpse is still there");
}

// Two Necromancers on one corpse: only the first raise gets it (the channel of the second finds nothing), population +1 once.
void Test_RaiseTwoNecromancersOneCorpse(FUnitTest& T)
{
	FHOLCorpseStore Store = HOLCorpseRules::MakeStore(75.0f, 60);
	HOLCorpseRules::Add(Store, 1, n"Spearman", FVector(0, 0, 0), 10.0f);
	int Population = 5;
	const EHOLRaiseResult First = HOLRaiseRules::CompleteRaise(Store, FVector(0, 0, 0), 1200.0f, 20.0f, Population, 50, 1);
	const EHOLRaiseResult Second = HOLRaiseRules::CompleteRaise(Store, FVector(100, 0, 0), 1200.0f, 20.0f, Population, 50, 1);
	T.AssertTrue(First == EHOLRaiseResult::Raised, "the first gets the corpse");
	T.AssertTrue(Second == EHOLRaiseResult::NoCorpse, "the second finds nothing");
	T.AssertEquals(6, Population, "one Skeleton only");
}

// Funeral rites (D317): a raise heals a wounded Skeleton by 10 % of its max health, never above the max, and never a dead one.
void Test_FuneralRitesHealTenPercentOfMax(FUnitTest& T)
{
	const float Percent = HOLRaiseRules::DefaultFuneralRitesPercent();
	T.AssertTrue(Percent == 0.1f, "about 10 % by default (D317)");
	const float Healed = HOLRaiseRules::HealthAfterFuneralRites(80.0f, 30.0f, Percent);
	T.AssertTrue(Healed > 37.9f && Healed < 38.1f, "30 + 10 % of 80 = 38");
	const float Capped = HOLRaiseRules::HealthAfterFuneralRites(80.0f, 75.0f, Percent);
	T.AssertTrue(Capped == 80.0f, "75 + 8 is capped at the max 80");
	const float Dead = HOLRaiseRules::HealthAfterFuneralRites(80.0f, 0.0f, Percent);
	T.AssertTrue(Dead == 0.0f, "the rites do not bring back a dead Skeleton");
}

// The corpse of the dead enemy and of an ally can both be raised, and the nearest one goes first.
void Test_RaiseTakesTheNearestCorpse(FUnitTest& T)
{
	FHOLCorpseStore Store = HOLCorpseRules::MakeStore(75.0f, 60);
	HOLCorpseRules::Add(Store, 0, n"Zombie", FVector(1000, 0, 0), 5.0f);
	HOLCorpseRules::Add(Store, 1, n"Spearman", FVector(200, 0, 0), 6.0f);
	int Population = 0;
	HOLRaiseRules::CompleteRaise(Store, FVector(0, 0, 0), 1200.0f, 10.0f, Population, 50, 1);
	T.AssertEquals(1, HOLCorpseRules::CountOf(Store, 0), "the far ally corpse stays");
	T.AssertEquals(0, HOLCorpseRules::CountOf(Store, 1), "the near enemy corpse was raised");
}

// GALADRIEL-1110 (D937, D1029): the raise's channel read by the caller: 3 s, 2.25 s once the Tower is researched, nothing with the quick raise.
void Test_RaiseChannelMsFollowsTheTower(FUnitTest& T)
{
	T.AssertEquals(3000, HOLRaiseRules::ChannelMs(false, false), "without the Tower the channel is 3 s");
	T.AssertEquals(2250, HOLRaiseRules::ChannelMs(true, false), "with the Tower the channel is 25 % shorter (2.25 s)");
	T.AssertEquals(0, HOLRaiseRules::ChannelMs(true, true), "the quick-raise talent removes the channel even with the Tower");
	T.AssertEquals(0, HOLRaiseRules::ChannelMs(false, true), "the quick-raise talent removes the channel");
}