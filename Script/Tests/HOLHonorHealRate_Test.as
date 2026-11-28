// Dawn Honor A5b + A10 (AubeInProgress.md, FARAMIR-1329a): the HP-per-Honor rate a seat's heals run at, read from the seat's REAL choice state
// (HOLSpecialization::Start / Advance) and fed to the real gauge rule (ApplyPerHp). Fixture numbers only: no game value is asserted.

const int HealRateFixtureMonastery = 1;

FHOLHonorSourceValues HonorHealRateValues()
{
	FHOLHonorSourceValues Values;
	Values.HealHpPerHonor = 10;
	Values.MonasteryHealHpPerHonor = 5;
	return Values;
}

FHOLSpecializationState HonorHealRateStateWith(int Tier2Option, bool bApplyTier2)
{
	FHOLSpecializationState State = HOLSpecialization::NewStateFor(EHOLFaction::DawnOrder);
	HOLSpecialization::Start(State, 1, 0, 2);
	HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(1), true);
	HOLSpecialization::Start(State, 2, Tier2Option, 2);
	if (bApplyTier2)
		HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(2), true);
	return State;
}

// The Monastere applied gives the seat the better rate, and the same 27 HP healed then pay more Honor on the gauge than at the base rate.
void Test_HealRateOfAMonasterySeatPaysMoreHonor(FUnitTest& T)
{
	const FHOLHonorSourceValues Values = HonorHealRateValues();
	FHOLSpecializationState Monastery = HonorHealRateStateWith(HealRateFixtureMonastery, true);
	FHOLSpecializationState Lices = HonorHealRateStateWith(0, true);
	const int MonasteryRate = HOLHonorSources::HealHpPerHonorOf(Monastery, EHOLFaction::DawnOrder, HealRateFixtureMonastery, Values);
	const int LicesRate = HOLHonorSources::HealHpPerHonorOf(Lices, EHOLFaction::DawnOrder, HealRateFixtureMonastery, Values);
	T.AssertEquals(5, MonasteryRate, "the Monastere applied: its rate");
	T.AssertEquals(10, LicesRate, "the other tier 2 option: the base rate");
	FHOLFactionResource MonasteryGauge = HOLFactionResource::Make(10, 0, 100);
	int MonasteryCarry = 0;
	HOLHonorSources::ApplyPerHp(MonasteryGauge, EHOLFaction::DawnOrder, 27, MonasteryRate, MonasteryCarry);
	FHOLFactionResource LicesGauge = HOLFactionResource::Make(10, 0, 100);
	int LicesCarry = 0;
	HOLHonorSources::ApplyPerHp(LicesGauge, EHOLFaction::DawnOrder, 27, LicesRate, LicesCarry);
	T.AssertEquals(15, MonasteryGauge.Value, "27 HP at the Monastere rate: +5 Honor");
	T.AssertEquals(12, LicesGauge.Value, "27 HP at the base rate: +2 Honor");
}

// A countdown still running, an unset Monastere option and a null Monastere rate keep the base rate; a null base rate or another faction is off (0).
void Test_HealRateKeepsTheBaseRateUntilTheMonastereApplies(FUnitTest& T)
{
	const FHOLHonorSourceValues Values = HonorHealRateValues();
	FHOLSpecializationState Running = HonorHealRateStateWith(HealRateFixtureMonastery, false);
	T.AssertEquals(10, HOLHonorSources::HealHpPerHonorOf(Running, EHOLFaction::DawnOrder, HealRateFixtureMonastery, Values), "a countdown not ended: base rate");
	FHOLSpecializationState Monastery = HonorHealRateStateWith(HealRateFixtureMonastery, true);
	T.AssertEquals(10, HOLHonorSources::HealHpPerHonorOf(Monastery, EHOLFaction::DawnOrder, -1, Values), "no Monastere option set: base rate");
	FHOLHonorSourceValues NoBonus = HonorHealRateValues();
	NoBonus.MonasteryHealHpPerHonor = 0;
	T.AssertEquals(10, HOLHonorSources::HealHpPerHonorOf(Monastery, EHOLFaction::DawnOrder, HealRateFixtureMonastery, NoBonus), "null Monastere rate: no bonus");
	FHOLHonorSourceValues Off = HonorHealRateValues();
	Off.HealHpPerHonor = 0;
	T.AssertEquals(0, HOLHonorSources::HealHpPerHonorOf(Monastery, EHOLFaction::DawnOrder, HealRateFixtureMonastery, Off), "base source off: the Monastere does not turn it on");
	T.AssertEquals(0, HOLHonorSources::HealHpPerHonorOf(Monastery, EHOLFaction::BlackLegions, HealRateFixtureMonastery, Values), "the Legions have no gauge: off");
}
