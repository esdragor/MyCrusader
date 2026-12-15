// The Initiation level of the AI (D1064, form 3 of D1063, prio:310 of Docs/GDD/Systemes/15_Interface/Tutoriel.md): the AI of the guided
// skirmish. A slow economy (few Peasants, one in the queue at a time), a small army (low population cap, low army share) and no attack
// wave before a delay (hol.AI.InitiationAttackDelay, 10 min by default).
// RULES (pure, tested without a match, HOLAIInitiation_Test.as): Adjust turns the slot's thought data into the Initiation data; every
// other level gets its data back unchanged. The brain (HOLAIBrain.as, ThinkRules) applies it after reading the figures, so the
// economy, the training and the wave (HOLAIArmy::CanLaunch) all read the same adjusted data.

const FConsoleVariable CVar_AIInitiationAttackDelay("hol.AI.InitiationAttackDelay", 600.f);
const FConsoleVariable CVar_AIInitiationPeasants("hol.AI.InitiationPeasants", 12);
const FConsoleVariable CVar_AIInitiationPopulation("hol.AI.InitiationPopulation", 20);

// The numbers of the level (settings; the cvars above in a match, by hand in the tests).
struct FHOLAIInitiationSettings
{
	// No attack wave before this game time (s), enemy seen or not.
	float AttackDelaySeconds = 600.f;
	// The Peasants the AI aims at (Normal: FHOLAIOpeningData::PeasantTarget, 80).
	int PeasantTarget = 12;
	// The population cap of the AI (Peasants + soldiers; Normal: 175).
	int MaxPopulation = 20;
	// The share of the income the army may take at most (Normal: FHOLAIOpeningData::ArmyShareMax, 0.45).
	float ArmyShareMax = 0.2f;
	// Peasants queued at once at the centre (Normal: 2).
	int QueueLength = 1;
}

namespace HOLAIInitiation
{
	FHOLAIInitiationSettings Settings()
	{
		FHOLAIInitiationSettings S;
		S.AttackDelaySeconds = CVar_AIInitiationAttackDelay.GetFloat();
		S.PeasantTarget = CVar_AIInitiationPeasants.GetInt();
		S.MaxPopulation = CVar_AIInitiationPopulation.GetInt();
		return S;
	}

	// The data the slot thinks with at this level: the Initiation numbers for Initiation, the data unchanged otherwise.
	FHOLAIOpeningData Adjust(EHOLAIDifficulty Level, const FHOLAIOpeningData& Data, const FHOLAIInitiationSettings& S)
	{
		if (Level != EHOLAIDifficulty::Initiation)
		{
			return Data;
		}
		FHOLAIOpeningData Slow = Data;
		Slow.PeasantTarget = Math::Min(Data.PeasantTarget, S.PeasantTarget);
		Slow.QueueLength = Math::Min(Data.QueueLength, S.QueueLength);
		Slow.MaxPopulation = Math::Min(Data.MaxPopulation, S.MaxPopulation);
		Slow.ArmyShareMax = Math::Min(Data.ArmyShareMax, S.ArmyShareMax);
		Slow.ArmyShareBase = Math::Min(Data.ArmyShareBase, Slow.ArmyShareMax);
		Slow.Army.AttackMinSeconds = Math::Max(Data.Army.AttackMinSeconds, S.AttackDelaySeconds);
		Slow.Army.AttackMinSecondsUnseen = Math::Max(Data.Army.AttackMinSecondsUnseen, S.AttackDelaySeconds);
		return Slow;
	}
}
