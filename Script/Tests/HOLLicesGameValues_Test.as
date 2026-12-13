// Dawn tier 2, the Lices de l'Aube at the game values (SAURON-1410, D124, D345): hol.Lices.Option names the Lices (tier 2 option 0, the first of the
// Dawn; the Monastere is option 1, hol.Honor.MonasteryOption) and hol.Lices.KnightFasterPercent is the percentage faster the Virtuous Knight is trained
// once they are applied. Both cvars are declared in HOLProductionSubsystem.cpp with the neutral defaults -1 / 0 (no effect) and set in
// Config/DefaultEngine.ini; HOLDawnValues.as mirrors them for the sheet. The cvars are READ from the engine here (System::GetConsoleVariableIntValue)
// and run through the REAL rule HOLLices::KnightTrainTimeMs on a REAL choice state: the faster time is calculated by the code under test.

int LicesGameValueCvar(const FString& Name)
{
	return System::GetConsoleVariableIntValue(Name);
}

// A Dawn seat on the REAL choice state (HOLSpecialization::Start / Advance), the tier 2 option applied (own copy: a global function of another script
// file is not visible here).
FHOLSpecializationState LicesGameValueSeatWith(int Tier2Option)
{
	FHOLSpecializationState State = HOLSpecialization::NewStateFor(EHOLFaction::DawnOrder);
	HOLSpecialization::Start(State, 1, 0, 2);
	HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(1), true);
	HOLSpecialization::Start(State, 2, Tier2Option, 2);
	HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(2), true);
	return State;
}

// The Lices applied on a Dawn seat, at the values the game runs on: the Virtuous Knight (22 s in the table) is trained faster than the base time.
void Test_TheLicesTrainTheKnightFasterAtTheGameValues(FUnitTest& T)
{
	const int Option = LicesGameValueCvar("hol.Lices.Option");
	const int Percent = LicesGameValueCvar("hol.Lices.KnightFasterPercent");
	T.AssertTrue(Option >= 0, "hol.Lices.Option names a tier 2 option (-1 = the Lices change nothing)");
	T.AssertTrue(Percent > 0, "hol.Lices.KnightFasterPercent is set (0 = the Knight is formed at the same speed)");
	const int BaseMs = 22000;
	FHOLSpecializationState Lices = LicesGameValueSeatWith(Option >= 0 ? Option : 0);
	const int FasterMs = HOLLices::KnightTrainTimeMs(Lices, Option, BaseMs, Percent);
	T.AssertTrue(FasterMs < BaseMs, "the Lices applied: the Knight's production time is below the base time");
	T.AssertTrue(FasterMs > 0, "the Lices never make the Knight free");
}

// The Monastere is the OTHER tier 2 option: with the Monastere applied the Knight keeps its base production time at the game values.
void Test_TheMonasteryLeavesTheKnightTimeAtTheGameValues(FUnitTest& T)
{
	const int Option = LicesGameValueCvar("hol.Lices.Option");
	const int Percent = LicesGameValueCvar("hol.Lices.KnightFasterPercent");
	const int MonasteryOption = LicesGameValueCvar("hol.Honor.MonasteryOption");
	T.AssertTrue(Option >= 0, "hol.Lices.Option names a tier 2 option");
	T.AssertTrue(Option != MonasteryOption, "the Lices and the Monastere are two different options");
	FHOLSpecializationState Monastery = LicesGameValueSeatWith(MonasteryOption);
	T.AssertEquals(22000, HOLLices::KnightTrainTimeMs(Monastery, Option, 22000, Percent), "the Monastere applied: the Knight's base time");
}

// The sheet's home (HOLDawnValues.as) and the engine setting (DefaultEngine.ini) carry the same numbers.
void Test_DawnLicesValuesMirrorTheEngineSettings(FUnitTest& T)
{
	T.AssertEquals(HOLDawnValues::LicesOption(), LicesGameValueCvar("hol.Lices.Option"), "Lices option: HOLDawnValues = DefaultEngine.ini");
	T.AssertEquals(HOLDawnValues::LicesKnightFasterPercent(), LicesGameValueCvar("hol.Lices.KnightFasterPercent"), "Lices Knight faster percent: HOLDawnValues = DefaultEngine.ini");
}
