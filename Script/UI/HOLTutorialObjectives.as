// Tutorial, the player's objectives engine (D1063 forms 1 and 3, prio:309 of Docs/GDD/Systemes/15_Interface/Tutoriel.md), script only.
// RULES (pure, tested without a match, HOLTutorialObjectives_Test.as): an ordered list of objectives, each with a localised text and a
// condition read on a game state handed in (FHOLTutorialState); a met objective moves to the next one; finished when all are met.
// The READING of the match (UHOLTutorialStateReader) fills FHOLTutorialState; the panel (UHOLTutorialObjectivesPanel) draws the list.
// Not hooked into a match yet: the guided skirmish (prio:310) will build the panel and call Tick.

namespace HOLTutorialObjectives
{
	// Condition kinds as ints (a constant of a file is not visible from another one).
	int KindResource() { return 0; }      // resource Type at least Amount in stock
	int KindBuilding() { return 1; }      // at least Amount finished buildings of Type
	int KindUnit() { return 2; }          // at least Amount trained units of Type
	int KindAge() { return 3; }           // age Amount reached (1 = first age)
	int KindEnemyDefeated() { return 4; } // the enemy is defeated
	int KindDuelWon() { return 5; }       // at least Amount duels won
}

// One objective: its text and its condition.
struct FHOLTutorialObjective
{
	int Kind = 0;
	FName Type;
	int Amount = 1;
	FText Text;
}

// The game state the conditions read (filled by UHOLTutorialStateReader in a match, by hand in the tests).
struct FHOLTutorialState
{
	TMap<FName, int> Resources;
	TMap<FName, int> Buildings;
	TMap<FName, int> Units;
	int Age = 1;
	bool bEnemyDefeated = false;
	int DuelsWon = 0;
}

// Where the player is in the list: the index of the current objective (= Num when finished).
struct FHOLTutorialProgress
{
	int Current = 0;
}

namespace HOLTutorialObjectives
{
	FHOLTutorialObjective Make(int Kind, FName Type, int Amount, FText Text)
	{
		FHOLTutorialObjective Objective;
		Objective.Kind = Kind;
		Objective.Type = Type;
		Objective.Amount = Amount;
		Objective.Text = Text;
		return Objective;
	}

	// RED STUB (prio:309): the condition is never met.
	bool IsMet(const FHOLTutorialObjective& Objective, const FHOLTutorialState& State)
	{
		return false;
	}

	// RED STUB (prio:309): nothing moves on.
	int Advance(const TArray<FHOLTutorialObjective>& Objectives, FHOLTutorialProgress& Progress, const FHOLTutorialState& State)
	{
		return 0;
	}

	bool IsFinished(const TArray<FHOLTutorialObjective>& Objectives, const FHOLTutorialProgress& Progress)
	{
		return false;
	}
}
