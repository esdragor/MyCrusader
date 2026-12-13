// Dawn tier 2, the Lices de l'Aube widen the Knight's Challenge (SAURON-1330, prio:42, D1058 = Q-lices-valeurs-1410 Q2: radius +25 %, hol.Lices.ChallengeRadiusPercent
// default 25, 0 = as before). The radius is CALCULATED by HOLKnightChallenge::ChallengeRadiusCm from a REAL choice state (HOLSpecialization::Start / Advance) and the
// engine's cvars; the cast (CastChallenge) and the client mirror (NoteCast) read the same helper for the seat.

// A Dawn seat on the REAL choice state, the tier 2 option applied (own copy: a global function of another script file is not visible here).
FHOLSpecializationState LicesChallengeSeatWith(int Tier2Option)
{
	FHOLSpecializationState State = HOLSpecialization::NewStateFor(EHOLFaction::DawnOrder);
	HOLSpecialization::Start(State, 1, 0, 2);
	HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(1), true);
	HOLSpecialization::Start(State, 2, Tier2Option, 2);
	HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(2), true);
	return State;
}

// The Lices applied at the game values: the Challenge reaches further than the table's radius, by the cvar's percentage.
void Test_TheLicesWidenTheKnightChallengeAtTheGameValues(FUnitTest& T)
{
	const int Option = System::GetConsoleVariableIntValue("hol.Lices.Option");
	const int Percent = System::GetConsoleVariableIntValue("hol.Lices.ChallengeRadiusPercent");
	T.AssertEquals(25, Percent, "hol.Lices.ChallengeRadiusPercent defaults to 25 (D1058)");
	FHOLSpecializationState Lices = LicesChallengeSeatWith(Option >= 0 ? Option : 0);
	const int Base = HOLDawnValues::RadiusCm();
	const int Radius = HOLKnightChallenge::ChallengeRadiusCm(Lices);
	T.AssertTrue(Radius > Base, "the Lices applied: the Challenge radius is above the table's radius");
	T.AssertEquals(Base * (100 + Percent) / 100, Radius, "the radius is the table's radius plus the cvar's percentage");
}

// The Monastere is the OTHER tier 2 option, and no choice at all: the Challenge keeps the table's radius.
void Test_WithoutTheLicesTheKnightChallengeKeepsItsRadius(FUnitTest& T)
{
	const int MonasteryOption = System::GetConsoleVariableIntValue("hol.Honor.MonasteryOption");
	FHOLSpecializationState Monastery = LicesChallengeSeatWith(MonasteryOption);
	T.AssertEquals(HOLDawnValues::RadiusCm(), HOLKnightChallenge::ChallengeRadiusCm(Monastery), "the Monastere applied: the table's radius");
	FHOLSpecializationState Nothing = HOLSpecialization::NewStateFor(EHOLFaction::DawnOrder);
	T.AssertEquals(HOLDawnValues::RadiusCm(), HOLKnightChallenge::ChallengeRadiusCm(Nothing), "no choice: the table's radius");
}

// Percentage 0 (or negative) = as before, the Lices applied or not; a larger percentage widens it further.
void Test_TheLicesRadiusFollowsThePercentage(FUnitTest& T)
{
	const int Option = System::GetConsoleVariableIntValue("hol.Lices.Option");
	FHOLSpecializationState Lices = LicesChallengeSeatWith(Option >= 0 ? Option : 0);
	T.AssertEquals(800, HOLLices::ChallengeRadiusCm(Lices, Option, 800, 0), "0 % = as before");
	T.AssertEquals(800, HOLLices::ChallengeRadiusCm(Lices, Option, 800, -10), "a negative percentage never narrows it");
	T.AssertEquals(1000, HOLLices::ChallengeRadiusCm(Lices, Option, 800, 25), "+25 % of 8 m = 10 m");
	T.AssertEquals(1200, HOLLices::ChallengeRadiusCm(Lices, Option, 800, 50), "+50 % of 8 m = 12 m");
	T.AssertEquals(800, HOLLices::ChallengeRadiusCm(Lices, -1, 800, 25), "an unset Lices option: as before");
}
