// Dawn Honor, game values of D942 (FARAMIR-1415): the Monastere option (tier 2 option 1, after the Lices), the HP healed per Honor point once the
// Monastere applied (35, below the base 50) and the HP absorbed by a Knight's Challenge per Honor point (100) are set in Config/DefaultEngine.ini
// (the cvars hol.Honor.* are declared in HOLHealProcessor.cpp with the neutral defaults -1 / 0 / 0) and mirrored by HOLDawnValues.as for the sheet.
// The cvars are READ from the engine here (System::GetConsoleVariableIntValue), then run through the real rule HOLHonorSources::HealHpPerHonorOf
// and the real gauge HOLFactionResource::Gain: the Honor is calculated by the code under test, never copied from the constant.

int HonorGameValueCvar(const FString& Name)
{
	return System::GetConsoleVariableIntValue(Name);
}

// A Dawn seat on the REAL choice state (HOLSpecialization::Start / Advance), the tier 2 option applied. Own copy: a global function of another
// script file (HonorHealRateStateWith in HOLHonorHealRate_Test.as) is not visible here, so this file did not compile.
FHOLSpecializationState HonorGameValueSeatWith(int Tier2Option)
{
	FHOLSpecializationState State = HOLSpecialization::NewStateFor(EHOLFaction::DawnOrder);
	HOLSpecialization::Start(State, 1, 0, 2);
	HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(1), true);
	HOLSpecialization::Start(State, 2, Tier2Option, 2);
	HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(2), true);
	return State;
}

// The Monastere applied on a Dawn seat, at the rates the game runs on: a heal of 700 HP pays MORE Honor than at the base rate.
void Test_MonasteryAtTheGameRatePaysMoreHonorThanTheBaseRate(FUnitTest& T)
{
	const int Option = HonorGameValueCvar("hol.Honor.MonasteryOption");
	const int MonasteryRate = HonorGameValueCvar("hol.Honor.MonasteryHealHpPerPoint");
	FHOLHonorSourceValues Values;
	Values.HealHpPerHonor = HOLDawnValues::HonorHealPerPoint();
	Values.MonasteryHealHpPerHonor = MonasteryRate;
	T.AssertTrue(HOLHonorSources::ValuesAreCoherent(Values), "the Monastere rate is no worse than the base rate (a smaller HP-per-Honor number)");
	T.AssertTrue(Option >= 0, "hol.Honor.MonasteryOption names a tier 2 option");
	FHOLSpecializationState Monastery = HonorGameValueSeatWith(Option);
	const int AppliedRate = HOLHonorSources::HealHpPerHonorOf(Monastery, EHOLFaction::DawnOrder, Option, Values);
	T.AssertTrue(AppliedRate > 0, "a rate is set for the seat");
	T.AssertTrue(AppliedRate < Values.HealHpPerHonor, "the Monastere applied heals earn Honor at a SMALLER HP-per-Honor number than the base");
	if (AppliedRate <= 0)
		return;
	FHOLFactionResource Base = HOLFactionResource::Make(HOLDawnValues::HonorStart(), 0, 1000);
	FHOLFactionResource WithMonastery = HOLFactionResource::Make(HOLDawnValues::HonorStart(), 0, 1000);
	HOLFactionResource::Gain(Base, 700 / Values.HealHpPerHonor);
	HOLFactionResource::Gain(WithMonastery, 700 / AppliedRate);
	T.AssertTrue(WithMonastery.Value > Base.Value, "700 HP healed pay more Honor with the Monastere applied than at the base rate");
}

// The tier 2 option of the Monastere is the SECOND one of the Dawn (the Lices are the first, option 0): another option keeps the base rate.
void Test_TheLicesOptionKeepsTheBaseRateAtTheGameValues(FUnitTest& T)
{
	const int Option = HonorGameValueCvar("hol.Honor.MonasteryOption");
	FHOLHonorSourceValues Values;
	Values.HealHpPerHonor = HOLDawnValues::HonorHealPerPoint();
	Values.MonasteryHealHpPerHonor = HonorGameValueCvar("hol.Honor.MonasteryHealHpPerPoint");
	const int LicesOption = Option == 0 ? 1 : 0;
	FHOLSpecializationState Lices = HonorGameValueSeatWith(LicesOption);
	T.AssertTrue(Option >= 0, "hol.Honor.MonasteryOption names a tier 2 option");
	T.AssertEquals(Values.HealHpPerHonor, HOLHonorSources::HealHpPerHonorOf(Lices, EHOLFaction::DawnOrder, Option, Values), "the other tier 2 option: the base rate");
}

// A Knight's Challenge that absorbs 250 HP pays Honor at the game rate (hol.Honor.AbsorbHpPerPoint, read by UHOLHealProcessor::AddAbsorbHp).
void Test_AbsorbedHpPayHonorAtTheGameRate(FUnitTest& T)
{
	const int AbsorbRate = HonorGameValueCvar("hol.Honor.AbsorbHpPerPoint");
	T.AssertTrue(AbsorbRate > 0, "hol.Honor.AbsorbHpPerPoint is set (0 = the absorption pays nothing)");
	if (AbsorbRate <= 0)
		return;
	FHOLFactionResource Gauge = HOLFactionResource::Make(HOLDawnValues::HonorStart(), 0, HOLDawnValues::HonorCap());
	HOLFactionResource::Gain(Gauge, 250 / AbsorbRate);
	T.AssertTrue(Gauge.Value > 0, "250 HP absorbed by the Challenge pay at least one Honor");
}

// The sheet's home (HOLDawnValues.as) and the engine setting (DefaultEngine.ini) carry the same numbers.
void Test_DawnValuesMirrorTheEngineSettings(FUnitTest& T)
{
	T.AssertEquals(HOLDawnValues::HonorMonasteryOption(), HonorGameValueCvar("hol.Honor.MonasteryOption"), "Monastere option: HOLDawnValues = DefaultEngine.ini");
	T.AssertEquals(HOLDawnValues::HonorMonasteryHealHpPerPoint(), HonorGameValueCvar("hol.Honor.MonasteryHealHpPerPoint"), "Monastere HP per Honor: HOLDawnValues = DefaultEngine.ini");
	T.AssertEquals(HOLDawnValues::HonorAbsorbHpPerPoint(), HonorGameValueCvar("hol.Honor.AbsorbHpPerPoint"), "absorbed HP per Honor: HOLDawnValues = DefaultEngine.ini");
}
