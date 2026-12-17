// The scripted tutorial's AI (prio:311 lot 2 of Docs/GDD/Systemes/15_Interface/Tutoriel.md, D1063 form 1 "une IA scriptée", D1065).
// The tutorial's opponent is an Initiation AI (HOLAIInitiation.as) launched by hol.Tutorial.Start (the game instance's UHOLTutorialSession,
// HOLTutorialChapters.as). On top of the Initiation numbers it follows the player's chapter:
// - WAVE: no attack wave at all before the combat chapter (whatever the time, a fallen forum included); when the combat chapter begins,
//   ONE small wave: its soldiers go whatever the time and the ratio (hol.AI.TutorialWaveSoldiers at least, the missing ones given to the AI
//   at its Forum once, the "scripted" part); once it left, no other wave. The wave that falls back or ends is the wave repelled (the
//   combat chapter's condition, HOLTutorialObjectives::KindWaveRepelled).
// - DUEL: in the duel chapter its hero walks to the middle of the map (between the two Forums, far from both: a duel is refused within
//   HOLDuelCommand's Forum zone) and challenges the player's hero when it stands within reach; the player answers with the challenge window.
// RULES (pure, tested without a match, HOLAITutorial_Test.as): Phase, Adjust (the data CanLaunch reads), MissingSoldiers, DuelStep,
// MeetingPoint. The brain (HOLAIBrain.as) reads the session and applies them; every other level and every other match: Phase -1, data unchanged.

const FConsoleVariable CVar_AITutorialWaveSoldiers("hol.AI.TutorialWaveSoldiers", 3);

namespace HOLAITutorial
{
	// The phases (ints: a constant of a file is not visible from another one).
	int PhaseNone() { return -1; }        // not the scripted tutorial: nothing changes
	int PhaseBeforeCombat() { return 0; } // no wave
	int PhaseCombat() { return 1; }       // the one wave goes
	int PhaseWaveSent() { return 2; }     // no other wave

	// A wave never goes: more soldiers than any army.
	int NoWaveSoldiers() { return 1000000; }

	// The reach of the tutorial's challenge (cm): under the arena's fit (HOLDuelArena FitsInArena, 1200 cm between the heroes).
	float ChallengeReach() { return 1100.0; }
	// The hero's walk is ordered again at most this often (s), and stops this close to the meeting point (cm).
	float WalkEvery() { return 5.0; }
	float WalkArrived() { return 400.0; }
	// A challenge again at most this often (s; the brain's own rule waits 20 s too).
	float AskEvery() { return 20.0; }

	int WaveSoldiers() { return Math::Max(1, CVar_AITutorialWaveSoldiers.GetInt()); }

	// The type given to the AI for its wave: the Dawn Order's base infantry (D79, Tools/Data/UnitTypes.csv Halberdier, the tutorial is
	// the Dawn Order against the Dawn Order, D1065).
	FName WaveType() { return n"Halberdier"; }

	// The slot's phase: launched by the tutorial and an Initiation AI, then where the player's chapters are.
	int Phase(bool bStartedByTheTutorial, EHOLAIDifficulty Level, bool bCombatChapter, bool bWaveLaunched)
	{
		if (!bStartedByTheTutorial || Level != EHOLAIDifficulty::Initiation)
			return PhaseNone();
		if (!bCombatChapter)
			return PhaseBeforeCombat();
		return bWaveLaunched ? PhaseWaveSent() : PhaseCombat();
	}

	// The data the slot thinks with: the wave of the phase (CanLaunch reads these numbers); unchanged outside the tutorial.
	FHOLAIOpeningData Adjust(const FHOLAIOpeningData& Data, int Phase, int Soldiers)
	{
		if (Phase == PhaseNone())
			return Data;
		FHOLAIOpeningData Scripted = Data;
		if (Phase == PhaseCombat())
		{
			// The one wave: as soon as it has its soldiers, whatever the time (enemies seen or not) and the ratio.
			Scripted.Army.AttackMinSoldiers = Math::Max(1, Soldiers);
			Scripted.Army.AttackMinSeconds = 0.f;
			Scripted.Army.AttackMinSecondsUnseen = 0.f;
			Scripted.Army.AttackLaunchRatio = 0.f;
			return Scripted;
		}
		// Before the combat chapter and after the wave: never enough soldiers (a fallen forum opens the time window, not the size).
		Scripted.Army.AttackMinSoldiers = NoWaveSoldiers();
		return Scripted;
	}

	// The soldiers the AI is given once when the combat chapter begins, so that its wave has Soldiers of them.
	int MissingSoldiers(int Phase, int SoldiersNow, int Soldiers, bool bAlreadyGiven)
	{
		if (Phase != PhaseCombat() || bAlreadyGiven)
			return 0;
		return Math::Max(0, Soldiers - SoldiersNow);
	}

	// The duel's step: 0 nothing, 1 walk the hero to the meeting point, 2 challenge the enemy hero.
	int StepNone() { return 0; }
	int StepWalk() { return 1; }
	int StepChallenge() { return 2; }

	int DuelStep(bool bDuelChapter, bool bHeroAlive, int DuelCode, bool bEnemyHeroSeen, FVector MyHero, FVector EnemyHero, FVector Meeting,
		float Now, float LastAsk, float LastWalk)
	{
		if (!bDuelChapter || !bHeroAlive || DuelCode != 0)
			return StepNone();
		if (bEnemyHeroSeen && Flat(MyHero, EnemyHero) <= ChallengeReach())
			return Now - LastAsk >= AskEvery() ? StepChallenge() : StepNone();
		if (Flat(MyHero, Meeting) > WalkArrived() && Now - LastWalk >= WalkEvery())
			return StepWalk();
		return StepNone();
	}

	// The middle of the map for a 1 against 1: halfway between the two Forums.
	FVector MeetingPoint(FVector OwnCentre, FVector EnemyCentre)
	{
		return (OwnCentre + EnemyCentre) * 0.5;
	}

	float Flat(FVector A, FVector B)
	{
		FVector Away = A - B;
		Away.Z = 0;
		return Away.Size();
	}
}
