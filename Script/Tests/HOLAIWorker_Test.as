// ELROND-2240 (D966, Auto_Journey_File prio:14): the AI's worker is the Worker role of its seat's faction, not a Peasant written in the script.
// Real chains: the unit the production rule queues (HOLAIOpening::ChooseProduction on a summary of the seat), the soldier counts of the army, the
// altar and the relay (HOLAIArmy::SoldierIds, HOLAIAltar::SoldierCount, HOLAIRelay::SoldierCount), the workers counted in a queue
// (HOLAINeeds::PeasantsCounted) and the threat test (HOLAIArmy::IsThreatening); the worker type itself is read from the real roles table, never typed
// as an expected value computed by the code under test.

FHOLAISummary WKSummary(FName Faction)
{
	FHOLAISummary Summary;
	Summary.Faction = Faction;
	Summary.Food.Stock = 500;
	Summary.bHasPopulation = true;
	Summary.PopulationUsed = 5;
	Summary.PopulationCap = 50;
	Summary.bHasCentre = true;
	FHOLAIBuilding Centre;
	Centre.TypeName = n"MainCentre";
	Centre.State = EHOLConstructionState::Finished;
	Summary.Buildings.Add(Centre);
	return Summary;
}

FHOLAIUnit WKUnit(int Id, FName Type, int Health)
{
	FHOLAIUnit Unit;
	Unit.Id = Id;
	Unit.Type = Type;
	Unit.Health = Health;
	return Unit;
}

FName WKRoleWorker(const FString& Faction)
{
	FString RolesText;
	HOLMatchConfigRead::LoadProjectFileText("Tools/Data/Factions.csv", RolesText);
	return FName(HOLFactionRulesRead::FindRoleType(RolesText, Faction, "Worker"));
}

// A Templars seat queues the Lay Brother at the Forum, the Dawn seat keeps the Peasant (the type is the file's Worker role of each faction).
void Test_AISeatQueuesItsFactionsWorker(FUnitTest& T)
{
	const FName TemplarsWorker = WKRoleWorker("Templars");
	const FName DawnWorker = WKRoleWorker("Dawn");
	T.AssertTrue(TemplarsWorker == n"LayBrother", "the roles file names the Lay Brother as the Templars' Worker");
	T.AssertTrue(DawnWorker == n"Peasant", "the roles file keeps the Peasant as the Dawn's Worker");
	FHOLAIProduceChoice Templars = HOLAIOpening::ChooseProduction(WKSummary(n"Templars"), HOLAIOpening::DefaultData());
	T.AssertTrue(Templars.bProduce, "a Templars seat with a finished Forum, room and food queues a worker");
	T.AssertTrue(Templars.Type == TemplarsWorker, "a Templars seat queues the Worker role of the Templars (the Lay Brother), not a Peasant");
	FHOLAIProduceChoice Dawn = HOLAIOpening::ChooseProduction(WKSummary(n"Dawn"), HOLAIOpening::DefaultData());
	T.AssertTrue(Dawn.bProduce && Dawn.Type == DawnWorker, "a Dawn seat queues the Peasant");
	FHOLAIProduceChoice NoFaction = HOLAIOpening::ChooseProduction(WKSummary(NAME_None), HOLAIOpening::DefaultData());
	T.AssertTrue(NoFaction.bProduce && NoFaction.Type == DawnWorker, "a summary without a faction keeps the Peasant");
}

// The Lay Brother is no soldier of a Templars army (nor of its altar's or relay's squads); the Peasant stays none of the Dawn's.
void Test_AIArmyDoesNotCountItsWorkerAsASoldier(FUnitTest& T)
{
	FHOLAISummary Templars = WKSummary(n"Templars");
	Templars.Army.Add(WKUnit(1, n"LayBrother", 70));
	Templars.Army.Add(WKUnit(2, n"TempleSergeant", 100));
	const TArray<int> Ids = HOLAIArmy::SoldierIds(Templars);
	T.AssertEquals(1, Ids.Num(), "Templars army: the Temple Sergeant is the only soldier of the army");
	T.AssertEquals(1, HOLAIAltar::SoldierCount(Templars), "Templars altar: the Lay Brother is not counted as a soldier");
	T.AssertEquals(1, HOLAIRelay::SoldierCount(Templars), "Templars relay: the Lay Brother is not counted as a soldier");
	T.AssertFalse(HOLAIArmy::IsThreatening(WKUnit(3, n"LayBrother", 70)), "an enemy Lay Brother is no attack (a builder, like the Peasant)");
	T.AssertTrue(HOLAIArmy::IsThreatening(WKUnit(4, n"TempleSergeant", 100)), "an enemy Temple Sergeant is a threat");

	FHOLAISummary Dawn = WKSummary(n"Dawn");
	Dawn.Army.Add(WKUnit(1, n"Peasant", 70));
	Dawn.Army.Add(WKUnit(2, n"Spearman", 100));
	T.AssertEquals(1, HOLAIArmy::SoldierIds(Dawn).Num(), "Dawn army: the Peasant is still no soldier");
	T.AssertEquals(1, HOLAIAltar::SoldierCount(Dawn), "Dawn altar: the Peasant is still no soldier");
	T.AssertEquals(1, HOLAIRelay::SoldierCount(Dawn), "Dawn relay: the Peasant is still no soldier");
	T.AssertFalse(HOLAIArmy::IsThreatening(WKUnit(5, n"Peasant", 70)), "an enemy Peasant is still no attack");
}

// The workers a seat has queued are its faction's: a Lay Brother in a Templars queue counts, as a Peasant in a Dawn queue.
void Test_AIWorkersCountedInTheQueueAreTheFactionsWorkers(FUnitTest& T)
{
	FHOLAISummary Templars = WKSummary(n"Templars");
	Templars.Buildings[0].Queue.Add(n"LayBrother");
	Templars.Buildings[0].Queue.Add(n"LayBrother");
	T.AssertEquals(2, HOLAINeeds::PeasantsCounted(Templars), "Templars: two Lay Brothers waiting in the Forum's queue count as two workers");
	FHOLAISummary Dawn = WKSummary(n"Dawn");
	Dawn.Buildings[0].Queue.Add(n"Peasant");
	T.AssertEquals(1, HOLAINeeds::PeasantsCounted(Dawn), "Dawn: a Peasant waiting in the queue counts as a worker");
}

// SAURON-1110 (DIAG-ZOMBIE-2305, prio:60): the Legions' Worker role is the Zombie (Factions.csv: Legions_Worker); the AI must read it from the faction like
// the Lay Brother, with the real figures of that type (the Zombie costs no food: UnitTypes.csv Cost Food=0, so a Legions seat at 0 food still queues one).
void Test_AILegionsWorkerIsTheZombieAndIsQueuedAtZeroFood(FUnitTest& T)
{
	const FName LegionsWorker = WKRoleWorker("Legions");
	T.AssertTrue(LegionsWorker == n"Zombie", "the roles file names the Zombie as the Legions' Worker");
	T.AssertTrue(HOLAIWorker::TypeOf(n"Legions") == LegionsWorker, "the AI reads the Legions' worker from the roles table: the Zombie");
	FHOLAIOpeningData Data = HOLAIOpening::DefaultData();
	FHOLAITypeFigures Figures;
	T.AssertTrue(HOLAIOrder::ReadAIUnitFigures(HOLAIWorker::TypeOf(n"Legions"), Figures), "the unit table has the figures of the Legions' worker");
	Data.Peasant = Figures;
	FHOLAISummary Legions = WKSummary(n"Legions");
	Legions.Food.Stock = 0;
	FHOLAIProduceChoice Choice = HOLAIOpening::ChooseProduction(Legions, Data);
	T.AssertTrue(Choice.bProduce, "a Legions seat with a finished Forum, room and 0 food queues a worker (the Zombie costs no food)");
	T.AssertTrue(Choice.Type == LegionsWorker, "a Legions seat queues the Zombie, not a Peasant the server would refuse");
}

// The Zombie waiting in a Legions queue counts as a worker; a Zombie of the Legions army is no soldier (nor of its altar's or relay's squads).
void Test_AILegionsZombieCountsAsWorkerNotSoldier(FUnitTest& T)
{
	FHOLAISummary Queue = WKSummary(n"Legions");
	Queue.Buildings[0].Queue.Add(n"Zombie");
	T.AssertEquals(1, HOLAINeeds::PeasantsCounted(Queue), "Legions: a Zombie waiting in the Forum's queue counts as a worker");
	FHOLAISummary Legions = WKSummary(n"Legions");
	Legions.Army.Add(WKUnit(1, n"Zombie", 35));
	Legions.Army.Add(WKUnit(2, n"DamnedWarrior", 100));
	T.AssertEquals(1, HOLAIArmy::SoldierIds(Legions).Num(), "Legions army: the Damned Warrior is the only soldier, the Zombie is a worker");
	T.AssertEquals(1, HOLAIAltar::SoldierCount(Legions), "Legions altar: the Zombie is not counted as a soldier");
	T.AssertEquals(1, HOLAIRelay::SoldierCount(Legions), "Legions relay: the Zombie is not counted as a soldier");
}

// An enemy Zombie is the Legions' builder, like an enemy Peasant or Lay Brother: it is no attack (same melee 3 as the Peasant, UnitTypes.csv), so the
// threat test, the flight of our workers and the defence radius ignore it. Decision documented here: IsEnemyWorker covers every faction's Worker role.
void Test_AIEnemyZombieIsAWorkerNotAThreat(FUnitTest& T)
{
	T.AssertTrue(HOLAIWorker::IsEnemyWorker(HOLAIWorker::TypeOf(n"Legions")), "the Legions' worker (the Zombie) is an enemy worker, like the Peasant and the Lay Brother");
	T.AssertFalse(HOLAIArmy::IsThreatening(WKUnit(6, n"Zombie", 35)), "an enemy Zombie is no attack (a builder, like the Peasant)");
	T.AssertTrue(HOLAIArmy::IsThreatening(WKUnit(7, n"DamnedWarrior", 100)), "an enemy Damned Warrior is a threat");
}
