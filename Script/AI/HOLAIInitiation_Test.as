// The Initiation level (D1064, prio:310 of Tutoriel.md, HOLAIInitiation.as): slow economy, small army, no wave before the delay.
// The wave is judged by the REAL launch rule (HOLAIArmy::CanLaunch) on the real type tables, with the data Adjust computed.

FHOLAIOpeningData InitData(EHOLAIDifficulty Level)
{
	FHOLAIOpeningData Data = HOLAIOpening::DefaultData();
	HOLAIArmy::LoadFigures(Data.Army);
	FHOLAIInitiationSettings S;
	return HOLAIInitiation::Adjust(Level, Data, S);
}

// Ten Spearmen at home, the enemy centre known far away, no enemy soldier seen.
FHOLAISummary InitArmySummary()
{
	FHOLAISummary Summary;
	Summary.bHasCentre = true;
	Summary.CentreLocation = FVector(0, 0, 0);
	Summary.bHasEnemyCentre = true;
	Summary.EnemyCentreLocation = FVector(-8000, 0, 0);
	for (int Index = 0; Index < 10; Index++)
	{
		FHOLAIUnit Unit;
		Unit.Id = 1 + Index;
		Unit.OwnerSlot = 1;
		Unit.Type = n"Spearman";
		Unit.Health = 80;
		Unit.bIdle = true;
		Unit.TargetId = -1;
		Unit.Location = FVector(300.f + 50.f * Index, 0, 0);
		Summary.Army.Add(Unit);
	}
	return Summary;
}

void Test_InitiationSlowEconomySmallArmy(FUnitTest& T)
{
	const FHOLAIOpeningData Normal = InitData(EHOLAIDifficulty::Normal);
	const FHOLAIOpeningData Initiation = InitData(EHOLAIDifficulty::Initiation);
	const FHOLAIOpeningData Base = HOLAIOpening::DefaultData();
	T.AssertEquals(Normal.PeasantTarget, Base.PeasantTarget, "Normal keeps its Peasant target");
	T.AssertEquals(Normal.MaxPopulation, Base.MaxPopulation, "Normal keeps its population cap");
	T.AssertTrue(Initiation.PeasantTarget < Normal.PeasantTarget, "Initiation aims at fewer Peasants (slow economy)");
	T.AssertTrue(Initiation.QueueLength < Normal.QueueLength, "Initiation queues fewer Peasants at once");
	T.AssertTrue(Initiation.MaxPopulation < Normal.MaxPopulation, "Initiation keeps a small population (small army)");
	T.AssertTrue(Initiation.ArmyShareMax < Normal.ArmyShareMax, "Initiation spends a smaller share on its army");
}

void Test_InitiationNoWaveBeforeDelay(FUnitTest& T)
{
	FHOLAIWave Wave;
	const FHOLAISummary Summary = InitArmySummary();
	const FHOLAIOpeningData Normal = InitData(EHOLAIDifficulty::Normal);
	const FHOLAIOpeningData Initiation = InitData(EHOLAIDifficulty::Initiation);
	const bool bNormalAt500 = HOLAIArmy::CanLaunch(Wave, Summary, Normal.Army, false, 500.f);
	const bool bInitiationAt500 = HOLAIArmy::CanLaunch(Wave, Summary, Initiation.Army, false, 500.f);
	const bool bInitiationAt700 = HOLAIArmy::CanLaunch(Wave, Summary, Initiation.Army, false, 700.f);
	T.AssertTrue(bNormalAt500, "Normal launches its ten Spearmen at 500 s");
	T.AssertFalse(bInitiationAt500, "Initiation waits: no wave at 500 s (delay 600 s)");
	T.AssertTrue(bInitiationAt700, "after the delay the same army goes out");
}
