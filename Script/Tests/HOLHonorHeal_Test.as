// Dawn Honor sources A5b (healing) and A5d (damage absorbed by the Knight's Challenge), HOLHonorSources.as on the gauge of
// HOLFactionResourceRules.as. The A5b conversion is the ONE rule of HOLHonorSources::ApplyPerHp at the heal rate (the C++ heal credit,
// UHOLHealProcessor::CreditHonor, is its source in play; the ApplyHealed twin was removed, D839). Fixture numbers only: no game value is asserted.

FHOLHonorSourceValues HonorHealFixtureValues()
{
	FHOLHonorSourceValues Values;
	Values.HealHpPerHonor = 10;
	Values.AbsorbHpPerHonor = 20;
	return Values;
}

// Healed HP turn into Honor by the table rate, and the remainder is carried to the next heal (no HP is lost to rounding).
void Test_HonorHealedCarriesTheRemainder(FUnitTest& T)
{
	FHOLFactionResource Gauge = HOLFactionResource::Make(10, 0, 100);
	int Carry = 0;
	const int First = HOLHonorSources::ApplyPerHp(Gauge, EHOLFaction::DawnOrder, 25, HonorHealFixtureValues().HealHpPerHonor, Carry);
	T.AssertEquals(2, First, "25 HP at 10 per Honor give 2");
	T.AssertEquals(12, Gauge.Value, "the gauge rose by 2");
	T.AssertEquals(5, Carry, "5 HP are carried");
	const int Second = HOLHonorSources::ApplyPerHp(Gauge, EHOLFaction::DawnOrder, 5, HonorHealFixtureValues().HealHpPerHonor, Carry);
	T.AssertEquals(1, Second, "the carried 5 plus 5 healed make one more Honor");
	T.AssertEquals(13, Gauge.Value, "12 + 1");
	T.AssertEquals(0, Carry, "nothing left to carry");
}

// Only the Dawn gains; a null rate switches the source off; a negative amount changes nothing. The carry stays untouched.
void Test_HonorHealedOnlyForDawnAndWhenOn(FUnitTest& T)
{
	FHOLFactionResource Gauge = HOLFactionResource::Make(10, 0, 100);
	int Carry = 3;
	const int Legion = HOLHonorSources::ApplyPerHp(Gauge, EHOLFaction::BlackLegions, 100, HonorHealFixtureValues().HealHpPerHonor, Carry);
	T.AssertEquals(0, Legion, "the Legions never gain Honor");
	T.AssertEquals(3, Carry, "carry untouched for another faction");
	FHOLHonorSourceValues Off = HonorHealFixtureValues();
	Off.HealHpPerHonor = 0;
	const int Disabled = HOLHonorSources::ApplyPerHp(Gauge, EHOLFaction::DawnOrder, 100, Off.HealHpPerHonor, Carry);
	T.AssertEquals(0, Disabled, "a null rate means the source is off");
	const int Negative = HOLHonorSources::ApplyPerHp(Gauge, EHOLFaction::DawnOrder, -50, HonorHealFixtureValues().HealHpPerHonor, Carry);
	T.AssertEquals(0, Negative, "a negative heal gives nothing");
	T.AssertEquals(10, Gauge.Value, "gauge untouched");
	T.AssertEquals(3, Carry, "carry untouched");
}

// The cap holds: the amount returned is what fitted, and the surplus does not stay in the carry.
void Test_HonorHealedRespectsCap(FUnitTest& T)
{
	FHOLFactionResource Gauge = HOLFactionResource::Make(99, 0, 100);
	int Carry = 0;
	const int Gained = HOLHonorSources::ApplyPerHp(Gauge, EHOLFaction::DawnOrder, 57, HonorHealFixtureValues().HealHpPerHonor, Carry);
	T.AssertEquals(1, Gained, "only 1 point of room");
	T.AssertEquals(100, Gauge.Value, "stopped at the cap");
	T.AssertEquals(7, Carry, "the remainder below one Honor is still carried, the lost surplus is not");
}

// A5d has its own rate and its own carry: the same 45 HP give 4 when healed and 2 when absorbed, both through the ONE rule ApplyPerHp (the ApplyAbsorbed twin of the C++ AddAbsorbHp is removed, D839).
void Test_HonorAbsorbedUsesItsOwnRate(FUnitTest& T)
{
	FHOLFactionResource Gauge = HOLFactionResource::Make(0, 0, 100);
	int HealCarry = 0;
	int AbsorbCarry = 0;
	const int Healed = HOLHonorSources::ApplyPerHp(Gauge, EHOLFaction::DawnOrder, 45, HonorHealFixtureValues().HealHpPerHonor, HealCarry);
	const int Absorbed = HOLHonorSources::ApplyPerHp(Gauge, EHOLFaction::DawnOrder, 45, HonorHealFixtureValues().AbsorbHpPerHonor, AbsorbCarry);
	T.AssertEquals(4, Healed, "45 HP healed at 10 per Honor");
	T.AssertEquals(2, Absorbed, "45 HP absorbed at 20 per Honor");
	T.AssertEquals(6, Gauge.Value, "4 + 2");
	T.AssertEquals(5, HealCarry, "heal remainder");
	T.AssertEquals(5, AbsorbCarry, "absorb remainder, separate from the heal one");
	FHOLFactionResource Other = HOLFactionResource::Make(0, 0, 100);
	const int Legion = HOLHonorSources::ApplyPerHp(Other, EHOLFaction::BlackLegions, 100, HonorHealFixtureValues().AbsorbHpPerHonor, AbsorbCarry);
	T.AssertEquals(0, Legion, "the Legions never gain Honor");
	T.AssertEquals(0, Other.Value, "gauge untouched");
}

// A negative rate is not a table: refused; a null rate is allowed (source off).
void Test_HonorRatesCoherence(FUnitTest& T)
{
	T.AssertTrue(HOLHonorSources::ValuesAreCoherent(HonorHealFixtureValues()), "the fixture table is coherent");
	FHOLHonorSourceValues Bad = HonorHealFixtureValues();
	Bad.HealHpPerHonor = -1;
	T.AssertFalse(HOLHonorSources::ValuesAreCoherent(Bad), "a negative heal rate is refused");
	Bad = HonorHealFixtureValues();
	Bad.AbsorbHpPerHonor = -5;
	T.AssertFalse(HOLHonorSources::ValuesAreCoherent(Bad), "a negative absorb rate is refused");
	Bad = HonorHealFixtureValues();
	Bad.HealHpPerHonor = 0;
	Bad.AbsorbHpPerHonor = 0;
	T.AssertTrue(HOLHonorSources::ValuesAreCoherent(Bad), "null rates mean the sources are off, still coherent");
}
