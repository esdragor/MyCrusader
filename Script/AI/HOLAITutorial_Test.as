// The scripted tutorial's AI (prio:311 lot 2, HOLAITutorial.as): no wave before the combat chapter, ONE wave when it begins, none after;
// the wave is judged by the REAL launch rule (HOLAIArmy::CanLaunch, HOLAIArmy::UpdateWave) on the real type tables, with the data the
// Initiation level and the tutorial computed (as Test_InitiationNoWaveBeforeDelay). Other levels and the guided skirmish keep their behaviour.
// Helpers are prefixed TAI_ (a function name twice in the script folder drops the whole compilation).

FHOLAIOpeningData TAI_Data(EHOLAIDifficulty Level, int Phase)
{
	FHOLAIOpeningData Data = HOLAIOpening::DefaultData();
	HOLAIArmy::LoadFigures(Data.Army);
	FHOLAIInitiationSettings S;
	Data = HOLAIInitiation::Adjust(Level, Data, S);
	return HOLAITutorial::Adjust(Data, Phase, 3);
}

// Count Halberdiers of the AI at home, the enemy centre known; Seen enemy Halberdiers of the player near its own base.
FHOLAISummary TAI_Summary(int Count, int Seen)
{
	FHOLAISummary Summary;
	Summary.bHasCentre = true;
	Summary.CentreLocation = FVector(0, 0, 0);
	Summary.bHasEnemyCentre = true;
	Summary.EnemyCentreLocation = FVector(-27000, 0, 0);
	for (int Index = 0; Index < Count; Index++)
	{
		FHOLAIUnit Unit;
		Unit.Id = 1 + Index;
		Unit.OwnerSlot = 1;
		Unit.Type = n"Halberdier";
		Unit.Health = 100;
		Unit.bIdle = true;
		Unit.TargetId = -1;
		Unit.Location = FVector(300.f + 50.f * Index, 0, 0);
		Summary.Army.Add(Unit);
	}
	for (int Index = 0; Index < Seen; Index++)
	{
		FHOLAIUnit Enemy;
		Enemy.Id = 100 + Index;
		Enemy.OwnerSlot = 0;
		Enemy.Type = n"Halberdier";
		Enemy.Health = 100;
		Enemy.bIdle = true;
		Enemy.TargetId = -1;
		Enemy.Location = FVector(-26000.f + 50.f * Index, 0, 0);
		Summary.Enemies.Add(Enemy);
	}
	return Summary;
}

// Before the combat chapter: no wave, even late in the game; at the combat chapter: the small wave goes at once whatever the ratio; then none.
void Test_TutorialAIWavesOnlyAtTheCombatChapter(FUnitTest& T)
{
	const int Before = HOLAITutorial::Phase(true, EHOLAIDifficulty::Initiation, false, false);
	const int Combat = HOLAITutorial::Phase(true, EHOLAIDifficulty::Initiation, true, false);
	const int After = HOLAITutorial::Phase(true, EHOLAIDifficulty::Initiation, true, true);
	T.AssertEquals(Before, HOLAITutorial::PhaseBeforeCombat(), "launched by the tutorial, before the combat chapter");
	T.AssertEquals(Combat, HOLAITutorial::PhaseCombat(), "the combat chapter, the wave not sent");
	T.AssertEquals(After, HOLAITutorial::PhaseWaveSent(), "the wave sent");

	FHOLAIWave Wave;
	const FHOLAISummary Ten = TAI_Summary(10, 0);
	const bool bBeforeLate = HOLAIArmy::CanLaunch(Wave, Ten, TAI_Data(EHOLAIDifficulty::Initiation, Before).Army, false, 5000.f);
	T.AssertFalse(bBeforeLate, "before the combat chapter: no wave, even at 5000 s with ten soldiers");

	// Three of its soldiers against five of the player's seen: the ratio would hold an ordinary wave back.
	const FHOLAISummary Small = TAI_Summary(3, 5);
	const bool bOrdinary = HOLAIArmy::CanLaunch(Wave, Small, TAI_Data(EHOLAIDifficulty::Initiation, HOLAITutorial::PhaseNone()).Army, false, 5000.f);
	T.AssertFalse(bOrdinary, "an Initiation AI outside the tutorial does not send three soldiers against five");
	const bool bCombatEarly = HOLAIArmy::CanLaunch(Wave, Small, TAI_Data(EHOLAIDifficulty::Initiation, Combat).Army, false, 60.f);
	T.AssertTrue(bCombatEarly, "the combat chapter: the small wave goes at once, at 60 s, whatever the ratio");
	const FHOLAISummary Two = TAI_Summary(2, 0);
	const bool bTooFew = HOLAIArmy::CanLaunch(Wave, Two, TAI_Data(EHOLAIDifficulty::Initiation, Combat).Army, false, 60.f);
	T.AssertFalse(bTooFew, "two soldiers are not the wave of three: it waits for the soldiers it is given");

	// The real wave: launched once by UpdateWave, then home again: the phase moves to "sent" and no other wave goes.
	FHOLAIWave Real;
	const FHOLAIWaveStep Launch = HOLAIArmy::UpdateWave(Real, Small, TAI_Data(EHOLAIDifficulty::Initiation, Combat).Army, false, false, FVector(0, 0, 0), 60.f);
	T.AssertTrue(Launch.bLaunched, "UpdateWave launches the tutorial's wave");
	T.AssertEquals(Launch.Left, 3, "with its three soldiers");
	const int Next = HOLAITutorial::Phase(true, EHOLAIDifficulty::Initiation, true, Launch.bLaunched);
	FHOLAIWave Later;
	const bool bAgain = HOLAIArmy::CanLaunch(Later, Ten, TAI_Data(EHOLAIDifficulty::Initiation, Next).Army, false, 5000.f);
	T.AssertFalse(bAgain, "after the wave: no other wave, even with ten soldiers at 5000 s");
}

// The guided skirmish (an Initiation AI not launched by the tutorial) and the other levels keep their waves.
void Test_TutorialAIKeepsOtherMatches(FUnitTest& T)
{
	T.AssertEquals(HOLAITutorial::Phase(false, EHOLAIDifficulty::Initiation, true, false), HOLAITutorial::PhaseNone(), "the guided skirmish: not the tutorial");
	T.AssertEquals(HOLAITutorial::Phase(true, EHOLAIDifficulty::Normal, true, false), HOLAITutorial::PhaseNone(), "a Normal AI: not the tutorial's");
	T.AssertEquals(HOLAITutorial::Phase(true, EHOLAIDifficulty::Easy, false, false), HOLAITutorial::PhaseNone(), "an Easy AI: not the tutorial's");
	FHOLAIWave Wave;
	const FHOLAISummary Ten = TAI_Summary(10, 0);
	const int None = HOLAITutorial::PhaseNone();
	const bool bGuided500 = HOLAIArmy::CanLaunch(Wave, Ten, TAI_Data(EHOLAIDifficulty::Initiation, None).Army, false, 500.f);
	const bool bGuided700 = HOLAIArmy::CanLaunch(Wave, Ten, TAI_Data(EHOLAIDifficulty::Initiation, None).Army, false, 700.f);
	const bool bNormal500 = HOLAIArmy::CanLaunch(Wave, Ten, TAI_Data(EHOLAIDifficulty::Normal, None).Army, false, 500.f);
	T.AssertFalse(bGuided500, "the guided skirmish's Initiation AI still waits its delay (500 s)");
	T.AssertTrue(bGuided700, "and still attacks after it (700 s)");
	T.AssertTrue(bNormal500, "a Normal AI still launches at 500 s");
	FHOLAIOpeningData Base = HOLAIOpening::DefaultData();
	HOLAIArmy::LoadFigures(Base.Army);
	const FHOLAIOpeningData Same = HOLAITutorial::Adjust(Base, None, 3);
	T.AssertEquals(Same.Army.AttackMinSoldiers, Base.Army.AttackMinSoldiers, "outside the tutorial the wave's size is unchanged");
	T.AssertTrue(Same.Army.AttackLaunchRatio == Base.Army.AttackLaunchRatio, "and its ratio");
}

// The soldiers given once when the combat chapter begins: the missing ones of the wave, never twice, never in another phase.
void Test_TutorialAIGetsItsWaveOnce(FUnitTest& T)
{
	T.AssertEquals(HOLAITutorial::MissingSoldiers(HOLAITutorial::PhaseCombat(), 0, 3, false), 3, "no soldier: three given");
	T.AssertEquals(HOLAITutorial::MissingSoldiers(HOLAITutorial::PhaseCombat(), 1, 3, false), 2, "one soldier: two more");
	T.AssertEquals(HOLAITutorial::MissingSoldiers(HOLAITutorial::PhaseCombat(), 5, 3, false), 0, "five soldiers: none");
	T.AssertEquals(HOLAITutorial::MissingSoldiers(HOLAITutorial::PhaseCombat(), 0, 3, true), 0, "already given: never twice");
	T.AssertEquals(HOLAITutorial::MissingSoldiers(HOLAITutorial::PhaseBeforeCombat(), 0, 3, false), 0, "before the combat chapter: none");
	T.AssertEquals(HOLAITutorial::MissingSoldiers(HOLAITutorial::PhaseNone(), 0, 3, false), 0, "outside the tutorial: none");
}

// The duel chapter: the AI's hero walks to the middle of the map, then challenges the player's hero within reach; nothing outside the chapter.
void Test_TutorialAIDuelSteps(FUnitTest& T)
{
	const FVector Own = FVector(13500, 0, 0);
	const FVector Enemy = FVector(-13500, 0, 0);
	const FVector Meeting = HOLAITutorial::MeetingPoint(Own, Enemy);
	T.AssertTrue(HOLAITutorial::Flat(Meeting, FVector(0, 0, 0)) < 1.0, "the meeting point is halfway between the two Forums");
	const FVector Far = FVector(-12000, 0, 0);
	T.AssertEquals(HOLAITutorial::DuelStep(false, true, 0, true, Own, Far, Meeting, 100.0, -1000.0, -1000.0), HOLAITutorial::StepNone(), "not the duel chapter: nothing");
	T.AssertEquals(HOLAITutorial::DuelStep(true, true, 0, true, Own, Far, Meeting, 100.0, -1000.0, -1000.0), HOLAITutorial::StepWalk(), "the duel chapter: the hero walks to the middle");
	T.AssertEquals(HOLAITutorial::DuelStep(true, true, 0, true, Own, Far, Meeting, 100.0, -1000.0, 98.0), HOLAITutorial::StepNone(), "the walk is not ordered again at once");
	T.AssertEquals(HOLAITutorial::DuelStep(true, true, 0, true, Meeting, Far, Meeting, 100.0, -1000.0, -1000.0), HOLAITutorial::StepNone(), "arrived: it waits");
	const FVector Near = Meeting + FVector(800, 0, 0);
	T.AssertEquals(HOLAITutorial::DuelStep(true, true, 0, true, Meeting, Near, Meeting, 100.0, -1000.0, -1000.0), HOLAITutorial::StepChallenge(), "the player's hero within reach: the challenge");
	T.AssertEquals(HOLAITutorial::DuelStep(true, true, 0, false, Meeting, Near, Meeting, 100.0, -1000.0, -1000.0), HOLAITutorial::StepNone(), "not seen: no challenge");
	T.AssertEquals(HOLAITutorial::DuelStep(true, true, 0, true, Meeting, Near, Meeting, 100.0, 90.0, -1000.0), HOLAITutorial::StepNone(), "asked 10 s ago: it waits");
	T.AssertEquals(HOLAITutorial::DuelStep(true, true, 2, true, Meeting, Near, Meeting, 100.0, -1000.0, -1000.0), HOLAITutorial::StepNone(), "a challenge already waiting: nothing");
	T.AssertEquals(HOLAITutorial::DuelStep(true, false, 0, true, Meeting, Near, Meeting, 100.0, -1000.0, -1000.0), HOLAITutorial::StepNone(), "its hero dead: nothing");
}
