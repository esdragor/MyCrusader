// The worker the AI names for each faction (HOLAIWorker, D966; GALADRIEL-1800, DIAG-ZOMBIE-2305): since 0868356e the AI reads the Worker role
// of the seat's faction (the Zombie for the Legions, the Lay Brother for the Templars, the Peasant for the Dawn) instead of writing
// n"Peasant". Rules alone (summaries built by hand); the chain in a world (a Legions AI seat with a Zombie in the Forum queue after a few
// thoughts, model HOLAIOpeningTests.cpp:767) stays to do in C++.

FHOLAISourceNear WorkerSource(int SourceIndex, FVector Where)
{
	FHOLAISourceNear Source;
	Source.SourceIndex = SourceIndex;
	Source.Location = Where;
	Source.Remaining = 200;
	return Source;
}

// A seat of the given faction with its finished Forum at the origin, 5 workers (ids 1 to 5), 1000 food, room for more.
FHOLAISummary WorkerSummary(FName Faction)
{
	FHOLAISummary Summary;
	Summary.Faction = Faction;
	Summary.Food.Stock = 1000;
	Summary.Wood.Stock = 200;
	Summary.Stone.Stock = 200;
	Summary.Gold.Stock = 200;
	for (int Id = 1; Id <= 5; Id++)
	{
		Summary.IdlePeasants.Add(Id);
		Summary.PeasantIds.Add(Id);
	}
	Summary.Food.Sources.Add(WorkerSource(10, FVector(1000, 0, 0)));
	Summary.Wood.Sources.Add(WorkerSource(11, FVector(1000, 500, 0)));
	Summary.bHasPopulation = true;
	Summary.PopulationUsed = 5;
	Summary.PopulationCap = 30;
	Summary.bHasCentre = true;
	Summary.CentreLocation = FVector(0, 0, 0);
	FHOLAIBuilding Centre;
	Centre.TypeName = n"MainCentre";
	Centre.State = EHOLConstructionState::Finished;
	Centre.Location = FVector(0, 0, 0);
	Summary.Buildings.Add(Centre);
	return Summary;
}

// The type of each faction's worker comes from the roles table, not from a constant.
void Test_WorkerTypeFollowsTheFaction(FUnitTest& T)
{
	const FName OfLegions = HOLAIWorker::TypeOf(n"Legions");
	const FName OfTemplars = HOLAIWorker::TypeOf(n"Templars");
	const FName OfDawn = HOLAIWorker::TypeOf(n"Dawn");
	const FName OfNone = HOLAIWorker::TypeOf(NAME_None);
	T.AssertTrue(OfLegions == n"Zombie", "the Legions' worker is the Zombie");
	T.AssertTrue(OfTemplars == n"LayBrother", "the Templars' worker is the Lay Brother");
	T.AssertTrue(OfDawn == n"Peasant", "the Dawn's worker is the Peasant");
	T.AssertTrue(OfNone == n"Peasant", "no faction keeps the Peasant");
}

// A Zombie is the Legions' worker, not a soldier of their army; a Peasant is not their worker.
void Test_ZombieIsALegionsWorkerNotASoldier(FUnitTest& T)
{
	const bool bZombieWorks = HOLAIWorker::IsWorkerOf(n"Legions", n"Zombie");
	const bool bPeasantWorks = HOLAIWorker::IsWorkerOf(n"Legions", n"Peasant");
	T.AssertTrue(bZombieWorks, "a Zombie is a worker of the Legions (not counted in the army)");
	T.AssertFalse(bPeasantWorks, "a Peasant is no worker of the Legions");
}

// The Forum of a Legions seat queues a Zombie (the effect: the order's unit), a Dawn seat a Peasant.
void Test_ForumQueuesTheFactionsWorker(FUnitTest& T)
{
	const FHOLAIOpeningData Data = HOLAIOpening::DefaultData();
	const FHOLAIProduceChoice Legions = HOLAIOpening::ChooseProduction(WorkerSummary(n"Legions"), Data);
	const FHOLAIProduceChoice Dawn = HOLAIOpening::ChooseProduction(WorkerSummary(n"Dawn"), Data);
	T.AssertTrue(Legions.bProduce, "the Legions seat produces a worker");
	T.AssertTrue(Legions.Type == n"Zombie", "the Legions' Forum queues a Zombie");
	T.AssertTrue(Dawn.bProduce, "the Dawn seat produces a worker");
	T.AssertTrue(Dawn.Type == n"Peasant", "the Dawn's Forum queues a Peasant");
}

// The workers counted are the ones alive plus the ones of the faction in a queue: a Zombie in the Forum queue counts for the Legions
// (an AI that did not count it queued Zombies without end), and a Peasant in that queue counts for nothing.
void Test_AZombieInTheQueueIsCounted(FUnitTest& T)
{
	FHOLAISummary Summary = WorkerSummary(n"Legions");
	const int Alive = HOLAINeeds::PeasantsCounted(Summary);
	Summary.Buildings[0].Queue.Add(n"Zombie");
	const int WithAZombie = HOLAINeeds::PeasantsCounted(Summary);
	Summary.Buildings[0].Queue.Add(n"Peasant");
	const int WithAPeasantToo = HOLAINeeds::PeasantsCounted(Summary);
	T.AssertEquals(5, Alive, "5 alive, none in a queue");
	T.AssertEquals(6, WithAZombie, "a Zombie in the queue is counted");
	T.AssertEquals(6, WithAPeasantToo, "a Peasant in a Legions queue is not");
}

// The target stops the production: with the target of workers reached by alive Zombies and queued ones, nothing more is queued.
void Test_ProductionStopsAtTheTargetWithZombies(FUnitTest& T)
{
	FHOLAIOpeningData Data = HOLAIOpening::DefaultData();
	FHOLAISummary Summary = WorkerSummary(n"Legions");
	Summary.PeasantIds.Empty();
	for (int Id = 1; Id < Data.PeasantTarget; Id++)
	{
		Summary.PeasantIds.Add(Id);
	}
	Summary.PopulationCap = 300;
	Summary.PopulationUsed = Data.PeasantTarget - 1;
	const bool bOneMore = HOLAIOpening::ChooseProduction(Summary, Data).bProduce;
	Summary.Buildings[0].Queue.Add(n"Zombie");
	Summary.Buildings[0].bProducing = true;
	const FHOLAIProduceChoice Reached = HOLAIOpening::ChooseProduction(Summary, Data);
	T.AssertTrue(bOneMore, "one under the target: one more Zombie");
	T.AssertFalse(Reached.bProduce, "target reached with a Zombie in production: nothing more");
	T.AssertEquals("target reached", Reached.Nothing, "the reason");
}

// An enemy Zombie (the Legions' worker, D987) is a worker like the Peasant and the Lay Brother: no attack for the AI (Q-ia-zombie-ennemi-1815,
// default A). A Spearman stays a threat; the type of the Zombie comes from the roles table, not typed.
void Test_AnEnemyZombieIsNoThreat(FUnitTest& T)
{
	FHOLAIUnit Zombie;
	Zombie.Id = 1;
	Zombie.Type = HOLAIWorker::TypeOf(n"Legions");
	Zombie.Health = 35;
	FHOLAIUnit Spearman;
	Spearman.Id = 2;
	Spearman.Type = n"Spearman";
	Spearman.Health = 100;
	const bool bWorker = HOLAIWorker::IsEnemyWorker(Zombie.Type);
	const bool bZombieThreat = HOLAIArmy::IsThreatening(Zombie);
	const bool bSpearmanThreat = HOLAIArmy::IsThreatening(Spearman);
	T.AssertTrue(bWorker, "an enemy Zombie is a worker");
	T.AssertFalse(bZombieThreat, "an enemy Zombie is no attack for the AI (default A of Q-ia-zombie-ennemi-1815)");
	T.AssertTrue(bSpearmanThreat, "an enemy Spearman is still a threat");
}
