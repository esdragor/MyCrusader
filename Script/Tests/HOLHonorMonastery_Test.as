// Dawn Honor source A10, the Monastere (tier 2 option): healing earns more Honor once it is applied, and only then. HOLHonorSources.as on
// the gauge of HOLFactionResourceRules.as and the choice of HOLSpecializationRules.as. Fixture numbers only: no game value is asserted.

const int MonasteryFixtureOption = 1;

FHOLHonorSourceValues HonorMonasteryFixtureValues()
{
	FHOLHonorSourceValues Values;
	Values.HealHpPerHonor = 10;
	Values.MonasteryHealHpPerHonor = 5;
	return Values;
}

// The state after the player applied tier 1 (option 0) and then tier 2 (Option), through the real choice chain.
FHOLSpecializationState HonorMonasteryStateWith(int Tier2Option, bool bApplyTier2)
{
	FHOLSpecializationState State = HOLSpecialization::NewStateFor(EHOLFaction::DawnOrder);
	HOLSpecialization::Start(State, 1, 0, 2);
	HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(1), true);
	HOLSpecialization::Start(State, 2, Tier2Option, 2);
	if (bApplyTier2)
		HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(2), true);
	return State;
}

// Only the applied choice of tier 2 counts: the Monastere yes, the Lices no, a countdown still running no.
void Test_MonasteryActiveOnlyWhenChosenAndApplied(FUnitTest& T)
{
	FHOLSpecializationState Monastery = HonorMonasteryStateWith(MonasteryFixtureOption, true);
	T.AssertTrue(HOLHonorSources::IsMonasteryActive(Monastery, MonasteryFixtureOption), "the Monastere applied is active");
	FHOLSpecializationState Lices = HonorMonasteryStateWith(0, true);
	T.AssertFalse(HOLHonorSources::IsMonasteryActive(Lices, MonasteryFixtureOption), "the other tier 2 option leaves it off");
	FHOLSpecializationState Running = HonorMonasteryStateWith(MonasteryFixtureOption, false);
	T.AssertFalse(HOLHonorSources::IsMonasteryActive(Running, MonasteryFixtureOption), "a countdown that has not ended is not applied");
}

// The same heal earns more Honor with the Monastere: the rate comes from the seat's real choice state (HealHpPerHonorOf, the one the C++ heal
// credit asks the board for), and the carry follows the rate in use. (The ApplyHealedAs twin was removed: one source, D839.)
void Test_MonasteryHealEarnsMoreHonor(FUnitTest& T)
{
	const FHOLHonorSourceValues Values = HonorMonasteryFixtureValues();
	FHOLSpecializationState Monastery = HonorMonasteryStateWith(MonasteryFixtureOption, true);
	FHOLSpecializationState Lices = HonorMonasteryStateWith(0, true);
	const int BaseRate = HOLHonorSources::HealHpPerHonorOf(Lices, EHOLFaction::DawnOrder, MonasteryFixtureOption, Values);
	const int MonasteryRate = HOLHonorSources::HealHpPerHonorOf(Monastery, EHOLFaction::DawnOrder, MonasteryFixtureOption, Values);
	FHOLFactionResource Base = HOLFactionResource::Make(10, 0, 100);
	int BaseCarry = 0;
	const int WithoutIt = HOLHonorSources::ApplyPerHp(Base, EHOLFaction::DawnOrder, 27, BaseRate, BaseCarry);
	T.AssertEquals(2, WithoutIt, "27 HP at 10 per Honor give 2");
	T.AssertEquals(7, BaseCarry, "7 HP carried");
	FHOLFactionResource Boosted = HOLFactionResource::Make(10, 0, 100);
	int BoostedCarry = 0;
	const int WithIt = HOLHonorSources::ApplyPerHp(Boosted, EHOLFaction::DawnOrder, 27, MonasteryRate, BoostedCarry);
	T.AssertEquals(5, WithIt, "27 HP at 5 per Honor give 5");
	T.AssertEquals(15, Boosted.Value, "the gauge rose by 5");
	T.AssertEquals(2, BoostedCarry, "2 HP carried");
}

// A null Monastere rate means no bonus (the base rate stays); a null base rate means the source is off, Monastere or not; only the Dawn gains.
void Test_MonasteryHealNullRatesAndFactions(FUnitTest& T)
{
	FHOLSpecializationState Monastery = HonorMonasteryStateWith(MonasteryFixtureOption, true);
	FHOLFactionResource Gauge = HOLFactionResource::Make(10, 0, 100);
	int Carry = 0;
	FHOLHonorSourceValues NoBonus = HonorMonasteryFixtureValues();
	NoBonus.MonasteryHealHpPerHonor = 0;
	const int PlainRate = HOLHonorSources::HealHpPerHonorOf(Monastery, EHOLFaction::DawnOrder, MonasteryFixtureOption, NoBonus);
	const int Plain = HOLHonorSources::ApplyPerHp(Gauge, EHOLFaction::DawnOrder, 30, PlainRate, Carry);
	T.AssertEquals(3, Plain, "no Monastere rate: the base rate (30 HP at 10 give 3)");
	FHOLHonorSourceValues Off = HonorMonasteryFixtureValues();
	Off.HealHpPerHonor = 0;
	const int OffRate = HOLHonorSources::HealHpPerHonorOf(Monastery, EHOLFaction::DawnOrder, MonasteryFixtureOption, Off);
	const int Disabled = HOLHonorSources::ApplyPerHp(Gauge, EHOLFaction::DawnOrder, 30, OffRate, Carry);
	T.AssertEquals(0, Disabled, "the base source off: the Monastere does not turn it on");
	const int LegionRate = HOLHonorSources::HealHpPerHonorOf(Monastery, EHOLFaction::BlackLegions, MonasteryFixtureOption, HonorMonasteryFixtureValues());
	const int Legion = HOLHonorSources::ApplyPerHp(Gauge, EHOLFaction::BlackLegions, 30, LegionRate, Carry);
	T.AssertEquals(0, Legion, "the Legions never gain Honor");
	T.AssertEquals(13, Gauge.Value, "only the first heal moved the gauge");
}
// The Monastere rewards, it never punishes: a negative rate, or a rate above the base one, is refused.
void Test_MonasteryValuesAreCoherent(FUnitTest& T)
{
	T.AssertTrue(HOLHonorSources::ValuesAreCoherent(HonorMonasteryFixtureValues()), "the fixture is coherent");
	FHOLHonorSourceValues Negative = HonorMonasteryFixtureValues();
	Negative.MonasteryHealHpPerHonor = -1;
	T.AssertFalse(HOLHonorSources::ValuesAreCoherent(Negative), "a negative Monastere rate is refused");
	FHOLHonorSourceValues Worse = HonorMonasteryFixtureValues();
	Worse.MonasteryHealHpPerHonor = 20;
	T.AssertFalse(HOLHonorSources::ValuesAreCoherent(Worse), "a Monastere rate worse than the base one is refused");
}
