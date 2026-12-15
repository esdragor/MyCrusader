// The guided skirmish's objectives (prio:310 of Tutoriel.md, HOLTutorialGuidedSkirmish.as): a typical game in order, played through the
// REAL engine (HOLTutorialObjectives::Advance) on states that grow as a game does.

void Test_GuidedSkirmishObjectivesOfATypicalGame(FUnitTest& T)
{
	const TArray<FHOLTutorialObjective> List = HOLTutorialGuidedSkirmish::Objectives();
	T.AssertEquals(List.Num(), 6, "six objectives: Peasants, resources, building, tier, army, victory");
	if (List.Num() != 6)
		return;
	T.AssertTrue(List[0].Kind == HOLTutorialObjectives::KindUnit() && List[0].Type == n"Peasant", "first: train Peasants");
	T.AssertTrue(List[1].Kind == HOLTutorialObjectives::KindResource(), "then: gather resources");
	T.AssertTrue(List[2].Kind == HOLTutorialObjectives::KindBuilding(), "then: build");
	T.AssertTrue(List[3].Kind == HOLTutorialObjectives::KindAge(), "then: pass a tier");
	T.AssertTrue(List[4].Kind == HOLTutorialObjectives::KindUnit() && List[4].Type != n"Peasant", "then: an army");
	T.AssertTrue(List[5].Kind == HOLTutorialObjectives::KindEnemyDefeated(), "last: the victory");
	for (int Index = 0; Index < List.Num(); Index++)
	{
		T.AssertFalse(List[Index].Text.IsEmpty(), f"objective {Index} has a text");
	}

	// A game that grows: the engine validates them in order, and not before their time.
	FHOLTutorialProgress Progress;
	FHOLTutorialState State;
	State.Age = 0;
	HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 0, "nothing done at the start");
	State.Units.Add(n"Peasant", 10);
	State.Resources.Add(n"Food", 1000);
	State.Resources.Add(n"Wood", 1000);
	HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 2, "Peasants and resources done, the building waits");
	State.Buildings.Add(List[2].Type, List[2].Amount);
	State.Age = List[3].Amount;
	State.Units.Add(List[4].Type, List[4].Amount);
	HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertEquals(Progress.Current, 5, "building, tier and army done, the victory waits");
	State.bEnemyDefeated = true;
	HOLTutorialObjectives::Advance(List, Progress, State);
	T.AssertTrue(HOLTutorialObjectives::IsFinished(List, Progress), "the enemy defeated ends the list");
}
