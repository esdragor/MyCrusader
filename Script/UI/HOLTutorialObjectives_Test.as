// Tutorial objectives engine (D1063, prio:309, HOLTutorialObjectives.as): each condition read on a state handed in, the chaining, the end.

void Test_TutorialObjectiveConditions(FUnitTest& T)
{
	FHOLTutorialState State;
	State.Resources.Add(n"Food", 150);
	State.Buildings.Add(n"House", 2);
	State.Units.Add(n"Villager", 3);
	State.Age = 2;
	State.DuelsWon = 1;

	bool bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindResource(), n"Food", 100, FText()), State);
	T.AssertTrue(bMet, "150 food: at least 100 food is met");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindResource(), n"Food", 200, FText()), State);
	T.AssertFalse(bMet, "150 food: at least 200 food is not met");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindResource(), n"Wood", 1, FText()), State);
	T.AssertFalse(bMet, "no wood at all: not met");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindBuilding(), n"House", 2, FText()), State);
	T.AssertTrue(bMet, "two houses built: two houses met");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindBuilding(), n"Barracks", 1, FText()), State);
	T.AssertFalse(bMet, "no barracks: not met");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindUnit(), n"Villager", 4, FText()), State);
	T.AssertFalse(bMet, "three villagers: four not met");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindUnit(), n"Villager", 3, FText()), State);
	T.AssertTrue(bMet, "three villagers: three met");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindAge(), NAME_None, 2, FText()), State);
	T.AssertTrue(bMet, "age 2: age 2 reached");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindAge(), NAME_None, 3, FText()), State);
	T.AssertFalse(bMet, "age 2: age 3 not reached");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindDuelWon(), NAME_None, 1, FText()), State);
	T.AssertTrue(bMet, "one duel won: met");
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindEnemyDefeated(), NAME_None, 1, FText()), State);
	T.AssertFalse(bMet, "enemy standing: not defeated");
	State.bEnemyDefeated = true;
	bMet = HOLTutorialObjectives::IsMet(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindEnemyDefeated(), NAME_None, 1, FText()), State);
	T.AssertTrue(bMet, "enemy defeated: met");
}

void Test_TutorialObjectiveChaining(FUnitTest& T)
{
	TArray<FHOLTutorialObjective> List;
	List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindResource(), n"Food", 100, FText()));
	List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindBuilding(), n"House", 1, FText()));
	List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindAge(), NAME_None, 2, FText()));
	FHOLTutorialProgress Progress;
	FHOLTutorialState State;

	int Moved = HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Moved, 0, "nothing met: no objective validated");
	T.AssertEquals(Progress.Current, 0, "still on the first objective");

	// A house alone does not skip the first objective: the order holds.
	State.Buildings.Add(n"House", 1);
	Moved = HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 0, "a house before the food: still on the food");

	State.Resources.Add(n"Food", 120);
	Moved = HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Moved, 2, "food then the house already built: two objectives validated in order");
	T.AssertEquals(Progress.Current, 2, "now on the age objective");
	bool bDone = HOLTutorialObjectives::IsFinished(List, Progress);
	T.AssertFalse(bDone, "the age is left: not finished");

	// A met objective stays met: losing the food later does not move back.
	State.Resources.Add(n"Food", 0);
	State.Age = 2;
	Moved = HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Moved, 1, "age 2 reached: the last objective validated");
	bDone = HOLTutorialObjectives::IsFinished(List, Progress);
	T.AssertTrue(bDone, "all validated: finished");
	Moved = HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Moved, 0, "finished: nothing more to validate");
	T.AssertEquals(Progress.Current, 3, "the index stays at the end");
}

// The reading: a slot's FHOLAISummary (the HOLAIBrain read) becomes the state, then the chain validates on it.
void Test_TutorialObjectiveReadsSummary(FUnitTest& T)
{
	FHOLAISummary Summary;
	Summary.Food.Stock = 120;
	Summary.Tier = 1;
	FHOLAIBuilding Built;
	Built.TypeName = n"House";
	Built.State = EHOLConstructionState::Finished;
	Summary.Buildings.Add(Built);
	FHOLAIBuilding Rising;
	Rising.TypeName = n"Barracks";
	Rising.State = EHOLConstructionState::UnderConstruction;
	Summary.Buildings.Add(Rising);
	FHOLAIUnit Peasant;
	Peasant.Type = n"Peasant";
	Summary.Peasants.Add(Peasant);
	Summary.Peasants.Add(Peasant);

	FHOLTutorialState State = HOLTutorialStateRead::FromSummary(Summary, false, 0);
	TArray<FHOLTutorialObjective> List;
	List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindResource(), n"Food", 100, FText()));
	List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindUnit(), n"Peasant", 2, FText()));
	List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindBuilding(), n"House", 1, FText()));
	List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindAge(), NAME_None, 1, FText()));
	List.Add(HOLTutorialObjectives::Make(HOLTutorialObjectives::KindBuilding(), n"Barracks", 1, FText()));
	FHOLTutorialProgress Progress;
	int Moved = HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Moved, 4, "food, two peasants, a finished house, tier 1: four validated");
	T.AssertEquals(Progress.Current, 4, "stopped on the barracks still under construction");
}