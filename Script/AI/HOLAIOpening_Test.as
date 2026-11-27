// The opening rules alone (IA1.5): summaries built by hand, HOLAIOpening::ChooseBuild, ChooseProduction and SplitGather
// asked. The chain (C++ summary -> script -> orders -> queue) is tested in C++ (HeroesOfLiberty.AI.Opening.*).

FHOLAISourceNear OpeningSource(int SourceIndex, FVector Where)
{
	FHOLAISourceNear Source;
	Source.SourceIndex = SourceIndex;
	Source.Location = Where;
	Source.Remaining = 200;
	return Source;
}

// A slot with its finished centre at the origin, 5 Peasants (ids 1 to 5, all idle), pop 5 of 10, 200 of each resource, one
// source of food (#10) and of wood (#11) on the +X side.
FHOLAISummary OpeningSummary()
{
	FHOLAISummary Summary;
	Summary.Food.Stock = 200;
	Summary.Wood.Stock = 200;
	Summary.Stone.Stock = 200;
	Summary.Gold.Stock = 200;
	for (int Id = 1; Id <= 5; Id++)
	{
		Summary.IdlePeasants.Add(Id);
		Summary.PeasantIds.Add(Id);
	}
	Summary.Food.Sources.Add(OpeningSource(10, FVector(1000, 0, 0)));
	Summary.Wood.Sources.Add(OpeningSource(11, FVector(1000, 500, 0)));
	Summary.bHasPopulation = true;
	Summary.PopulationUsed = 5;
	Summary.PopulationCap = 10;
	Summary.bHasCentre = true;
	Summary.CentreLocation = FVector(0, 0, 0);
	FHOLAIBuilding Centre;
	Centre.TypeName = n"MainCentre";
	Centre.State = EHOLConstructionState::Finished;
	Centre.Location = FVector(0, 0, 0);
	Summary.Buildings.Add(Centre);
	return Summary;
}

FHOLAIOpeningData OpeningDataWithSteps()
{
	return HOLAIOpening::DefaultData();
}

void AddBuilding(FHOLAISummary& Summary, FName Type, EHOLConstructionState State)
{
	FHOLAIBuilding Building;
	Building.TypeName = Type;
	Building.State = State;
	Building.Location = FVector(-3000, 0, 0);
	Summary.Buildings.Add(Building);
}

// The default data is the opening of the game: lumber camp then mill, 3 food for 2 wood; the houses are a rule of their own.
void Test_DefaultDataIsTheOpening(FUnitTest& T)
{
	FHOLAIOpeningData Data = HOLAIOpening::DefaultData();
	T.AssertEquals(2, Data.Steps.Num(), "two buildings (the houses are repeated by their rule)");
	if (Data.Steps.Num() == 2)
	{
		T.AssertTrue(Data.Steps[0].Type == n"LumberCamp" && Data.Steps[0].NearResource == 1, "first the lumber camp near the wood");
		T.AssertTrue(Data.Steps[1].Type == n"Mill" && Data.Steps[1].NearResource == 0, "then the mill near the food");
	}
	T.AssertEquals(3, Data.WeightFood, "food weight");
	T.AssertEquals(2, Data.WeightWood, "wood weight");
	T.AssertEquals(8, Data.FarmCount, "a block of eight farms");
	T.AssertEquals(75, Data.Farm.CostWood, "the farm's wood, as the table has it");
}

// The Watch Tower's search starts beside the soldiers' rally point, not on it (ai_tower replay 2026-11-27: soldiers standing where the tower
// rose spun when it was finished). The distance is CALCULATED from the two points the brain uses, toward an enemy on +X and on a diagonal.
void Test_TowerAnchorIsBesideTheRallyPoint(FUnitTest& T)
{
	FHOLAIOpeningData Data = HOLAIOpening::DefaultData();
	FHOLAISummary Summary = OpeningSummary();
	Summary.bHasEnemyCentre = true;
	Summary.EnemyCentreLocation = FVector(30000, 0, 0);
	FVector Rally = HOLAIOpening::RallyPointOf(Summary, Data);
	FVector Tower = HOLAIOpening::TowerAnchor(Summary, Data);
	float Apart = (Tower - Rally).Size();
	T.AssertTrue(Apart >= Data.TowerSideOffset - 1.f, "the tower's search starts at least TowerSideOffset from the rally point (toward +X)");

	Summary.EnemyCentreLocation = FVector(20000, 20000, 0);
	Rally = HOLAIOpening::RallyPointOf(Summary, Data);
	Tower = HOLAIOpening::TowerAnchor(Summary, Data);
	Apart = (Tower - Rally).Size();
	T.AssertTrue(Apart >= Data.TowerSideOffset - 1.f, "the same on a diagonal");
	float FromCentre = (Tower - Summary.CentreLocation).Size();
	T.AssertTrue(FromCentre < Data.MilitaryDistance + Data.TowerSideOffset + 1.f, "and it stays near the centre (not thrown away)");
}

// The Stable's and the barracks' search starts beside the rally point too, and on the other side than the tower's (same coincidence as
// the tower: MilitaryDistance == RallyDistance). Distances CALCULATED from the points the brain uses, on +X and on a diagonal.
void Test_MilitaryBuildingAnchorIsBesideTheRallyPoint(FUnitTest& T)
{
	FHOLAIOpeningData Data = HOLAIOpening::DefaultData();
	FHOLAISummary Summary = OpeningSummary();
	Summary.bHasEnemyCentre = true;
	Summary.EnemyCentreLocation = FVector(30000, 0, 0);
	FVector Rally = HOLAIOpening::RallyPointOf(Summary, Data);
	FVector Military = HOLAIOpening::MilitaryBuildingAnchor(Summary, Data);
	FVector Tower = HOLAIOpening::TowerAnchor(Summary, Data);
	float Apart = (Military - Rally).Size();
	T.AssertTrue(Apart >= Data.MilitarySideOffset - 1.f, "the military building's search starts at least MilitarySideOffset from the rally point (toward +X)");
	float FromTower = (Military - Tower).Size();
	T.AssertTrue(FromTower >= Data.MilitarySideOffset, "and not where the tower's search starts");

	Summary.EnemyCentreLocation = FVector(20000, 20000, 0);
	Rally = HOLAIOpening::RallyPointOf(Summary, Data);
	Military = HOLAIOpening::MilitaryBuildingAnchor(Summary, Data);
	Apart = (Military - Rally).Size();
	T.AssertTrue(Apart >= Data.MilitarySideOffset - 1.f, "the same on a diagonal");
	float FromCentre = (Military - Summary.CentreLocation).Size();
	T.AssertTrue(FromCentre < Data.MilitaryDistance + Data.MilitarySideOffset + 1.f, "and it stays near the centre (not thrown away)");
}

// The 5 starting Peasants spread 3 on the food, 2 on the wood, each group to its resource's nearest source.
void Test_StartingPeasantsSpread(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	TArray<FHOLAIGatherGroup> Groups = HOLAIOpening::SplitGather(Summary, HOLAIOpening::DefaultData(), Summary.IdlePeasants);
	T.AssertEquals(2, Groups.Num(), "two groups");
	if (Groups.Num() == 2)
	{
		T.AssertEquals(0, Groups[0].Resource, "first group: food");
		T.AssertEquals("Food", Groups[0].ResourceName, "first group's name");
		T.AssertEquals(10, Groups[0].SourceIndex, "first group: the food source");
		T.AssertEquals(3, Groups[0].Peasants.Num(), "three on food");
		T.AssertEquals(1, Groups[1].Resource, "second group: wood");
		T.AssertEquals(11, Groups[1].SourceIndex, "second group: the wood source");
		T.AssertEquals(2, Groups[1].Peasants.Num(), "two on wood");
		int Sent = 0;
		for (int Index = 0; Index < Groups.Num(); Index++)
		{
			Sent += Groups[Index].Peasants.Num();
		}
		T.AssertEquals(5, Sent, "every Peasant sent once");
	}
}

// Peasants already gathering count: with 3 on food and none on wood, two more go to the wood.
void Test_SplitCountsGatherers(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	Summary.Food.Peasants = 3;
	TArray<int> Free;
	Free.Add(4);
	Free.Add(5);
	TArray<FHOLAIGatherGroup> Groups = HOLAIOpening::SplitGather(Summary, HOLAIOpening::DefaultData(), Free);
	T.AssertEquals(1, Groups.Num(), "one group");
	if (Groups.Num() == 1)
	{
		T.AssertEquals(1, Groups[0].Resource, "wood");
		T.AssertEquals(2, Groups[0].Peasants.Num(), "both");
	}
}

// No source for the weighted resources: the lowest stock among those with a source (the IA0.4 rule).
void Test_SplitFallsBackToLowestStock(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	Summary.Food.Sources.Empty();
	Summary.Wood.Sources.Empty();
	Summary.Stone.Sources.Add(OpeningSource(12, FVector(500, 0, 0)));
	Summary.Gold.Sources.Add(OpeningSource(13, FVector(600, 0, 0)));
	Summary.Gold.Stock = 100;
	TArray<FHOLAIGatherGroup> Groups = HOLAIOpening::SplitGather(Summary, HOLAIOpening::DefaultData(), Summary.IdlePeasants);
	T.AssertEquals(1, Groups.Num(), "one group");
	if (Groups.Num() == 1)
	{
		T.AssertEquals(3, Groups[0].Resource, "gold, the lowest stock");
		T.AssertEquals(5, Groups[0].Peasants.Num(), "all five");
	}
}

void Test_SplitNothingWithoutFreePeasant(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	TArray<int> Free;
	T.AssertEquals(0, HOLAIOpening::SplitGather(Summary, HOLAIOpening::DefaultData(), Free).Num(), "no Peasant, no group");
	Summary.Food.Sources.Empty();
	Summary.Wood.Sources.Empty();
	T.AssertEquals(0, HOLAIOpening::SplitGather(Summary, HOLAIOpening::DefaultData(), Summary.IdlePeasants).Num(), "no source, no group");
}

// The margin is what the production brings in during the house's building: one producer, 10 s of house and 5 s of walk at
// 20 s a Peasant = 1 place; two producers, 2.
void Test_HouseMarginFollowsProduction(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	T.AssertEquals(1, HOLAIOpening::HouseMargin(Summary, HOLAIOpening::DefaultData()), "the centre alone: 1");
	Summary.Buildings[0].bProducing = true;
	T.AssertEquals(1, HOLAIOpening::HouseMargin(Summary, HOLAIOpening::DefaultData()), "the centre producing: 1");
	AddBuilding(Summary, n"Barracks", EHOLConstructionState::Finished);
	Summary.Buildings[1].bProducing = true;
	T.AssertEquals(2, HOLAIOpening::HouseMargin(Summary, HOLAIOpening::DefaultData()), "two producing: 2");
}

// The house waits until the places left fall to the margin (1); the places left count the Peasants waiting in a queue.
void Test_HouseWaitsForLowRoom(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	Summary.PopulationUsed = 8;
	FHOLAIBuildChoice Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertFalse(Choice.bBuild && Choice.Type == n"House", "2 places left: no house yet");

	// 9 used (one in production), none waiting: 1 left.
	Summary.PopulationUsed = 9;
	Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertTrue(Choice.bBuild, "1 place left: the house");
	T.AssertTrue(Choice.Type == n"House", "a house");
	T.AssertEquals(1, Choice.Builder, "built by the first idle Peasant");

	// 8 used, one more waiting in the queue behind the one in production: 10 - 8 - 1 = 1 left.
	Summary.PopulationUsed = 8;
	Summary.Buildings[0].Queue.Add(n"Peasant");
	Summary.Buildings[0].Queue.Add(n"Peasant");
	Summary.Buildings[0].bProducing = true;
	Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertTrue(Choice.bBuild && Choice.Type == n"House", "the Peasant waiting takes a place: the house");
}

// The houses come again: a finished house does not end the rule, a house under construction counts its places (no second one
// while they come), and none above the population's cap of the game.
void Test_HousesRepeat(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	AddBuilding(Summary, n"House", EHOLConstructionState::Finished);
	Summary.PopulationCap = 20;
	Summary.PopulationUsed = 19;
	FHOLAIBuildChoice Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertTrue(Choice.bBuild && Choice.Type == n"House", "a second house when the room is low again");

	AddBuilding(Summary, n"House", EHOLConstructionState::UnderConstruction);
	T.AssertEquals(10, HOLAIOpening::PlacesComing(Summary, OpeningDataWithSteps()), "a house under construction: 10 places coming");
	Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertFalse(Choice.bBuild && Choice.Type == n"House", "no third house while the second comes");

	Summary = OpeningSummary();
	Summary.PopulationCap = 175;
	Summary.PopulationUsed = 174;
	Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertFalse(Choice.bBuild && Choice.Type == n"House", "no house at the cap of 175");

	Summary.PopulationCap = 170;
	Summary.PopulationUsed = 169;
	AddBuilding(Summary, n"House", EHOLConstructionState::Foundation);
	Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertFalse(Choice.bBuild && Choice.Type == n"House", "170 + 10 coming reach the cap: no more");
}

// The house goes on the side of the centre away from the nearest food and wood, 1500 cm out.
void Test_HouseAwayFromSources(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	Summary.Food.Sources[0].Location = FVector(1000, 0, 0);
	Summary.Wood.Sources[0].Location = FVector(1000, 0, 0);
	Summary.PopulationUsed = 9;
	FHOLAIBuildChoice Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertTrue(Choice.bBuild, "the house");
	T.AssertTrue(Math::Abs(Choice.Anchor.X + 1500.0) < 1.0, "1500 cm to the -X side");
	T.AssertTrue(Math::Abs(Choice.Anchor.Y) < 1.0, "on the axis");

	// A centre elsewhere: the anchor is measured from it.
	Summary.CentreLocation = FVector(5000, 2000, 0);
	Summary.Food.Sources[0].Location = FVector(5000, 3000, 0);
	Summary.Wood.Sources[0].Location = FVector(5000, 3000, 0);
	Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertTrue(Math::Abs(Choice.Anchor.X - 5000.0) < 1.0 && Math::Abs(Choice.Anchor.Y - 500.0) < 1.0, "1500 cm to the -Y side of the centre");
}

// Not enough wood: nothing, and the house is not skipped for the next building.
void Test_HouseNeedsWood(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	Summary.PopulationUsed = 9;
	Summary.Wood.Stock = 49;
	FHOLAIBuildChoice Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertFalse(Choice.bBuild, "49 wood: no house");
	T.AssertEquals("no wood", Choice.Nothing, "why");
}

// The lumber camp is first, beside the wood; then the mill, beside the food; then done.
void Test_OpeningGoesInOrder(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	FHOLAIBuildChoice Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertTrue(Choice.bBuild, "the lumber camp");
	T.AssertTrue(Choice.Type == n"LumberCamp", "a lumber camp");
	T.AssertTrue(Math::Abs(Choice.Anchor.X - 1000.0) < 1.0 && Math::Abs(Choice.Anchor.Y - 500.0) < 1.0, "beside the nearest wood");

	AddBuilding(Summary, n"LumberCamp", EHOLConstructionState::UnderConstruction);
	Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertTrue(Choice.bBuild && Choice.Type == n"Mill", "the mill");
	T.AssertTrue(Math::Abs(Choice.Anchor.X - 1000.0) < 1.0 && Math::Abs(Choice.Anchor.Y) < 1.0, "beside the nearest food");

	AddBuilding(Summary, n"Mill", EHOLConstructionState::Finished);
	Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertFalse(Choice.bBuild, "opening done");
	T.AssertEquals("done", Choice.Nothing, "why");
}

// A camp with no source of its resource, or not enough wood, or nobody to build: nothing, with the reason. A step with no
// source is skipped (the next one may have its source).
void Test_BuildNothingReasons(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	Summary.Wood.Sources.Empty();
	FHOLAIBuildChoice Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertTrue(Choice.bBuild && Choice.Type == n"Mill", "no wood source: the mill goes first");

	AddBuilding(Summary, n"Mill", EHOLConstructionState::Finished);
	T.AssertEquals("no source", HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps()).Nothing, "mill built, no wood source: nothing");

	Summary = OpeningSummary();
	Summary.Wood.Stock = 99;
	T.AssertEquals("no wood", HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps()).Nothing, "99 wood for a camp");

	Summary = OpeningSummary();
	Summary.IdlePeasants.Empty();
	Summary.PeasantIds.Empty();
	T.AssertEquals("no builder", HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps()).Nothing, "no Peasant");

	Summary = OpeningSummary();
	Summary.bHasCentre = false;
	T.AssertEquals("no centre", HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps()).Nothing, "no centre");
}

// None idle: the builder is the Peasant with the highest identifier (the latest born, nearest the centre).
void Test_BuilderWithoutIdle(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	Summary.IdlePeasants.Empty();
	FHOLAIBuildChoice Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertTrue(Choice.bBuild, "a camp");
	T.AssertEquals(5, Choice.Builder, "the latest Peasant");
}

// The centre queues a Peasant when it has room in its queue, in the population and the food.
void Test_CentreProducesPeasants(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	FHOLAIProduceChoice Choice = HOLAIOpening::ChooseProduction(Summary, HOLAIOpening::DefaultData());
	T.AssertTrue(Choice.bProduce, "a Peasant");
	T.AssertTrue(Choice.Centre.Equals(FVector(0, 0, 0), 1.0), "at the centre");
	T.AssertEquals(0, Choice.RallyResource, "the rally: food, the biggest deficit");
	T.AssertEquals(10, Choice.RallySource, "the rally: the food source");

	// The rally follows the deficit: 3 on food, none on wood.
	Summary.Food.Peasants = 3;
	Choice = HOLAIOpening::ChooseProduction(Summary, HOLAIOpening::DefaultData());
	T.AssertEquals(1, Choice.RallyResource, "the rally: wood");
	T.AssertEquals(11, Choice.RallySource, "the rally: the wood source");
}

void Test_ProductionStops(FUnitTest& T)
{
	FHOLAIOpeningData Data = HOLAIOpening::DefaultData();

	// Queue of two (one in production): full.
	FHOLAISummary Summary = OpeningSummary();
	Summary.PopulationUsed = 6;
	Summary.Buildings[0].Queue.Add(n"Peasant");
	Summary.Buildings[0].Queue.Add(n"Peasant");
	Summary.Buildings[0].bProducing = true;
	T.AssertEquals("queue full", HOLAIOpening::ChooseProduction(Summary, Data).Nothing, "two in the queue");

	// No room: 10 of 10.
	Summary = OpeningSummary();
	Summary.PopulationUsed = 10;
	T.AssertEquals("no room", HOLAIOpening::ChooseProduction(Summary, Data).Nothing, "population full");

	// The Peasant waiting in the queue takes the last place: 9 used (one in production) + 1 waiting = 10.
	Summary = OpeningSummary();
	Summary.PopulationUsed = 9;
	Summary.Buildings[0].Queue.Add(n"Peasant");
	Summary.Buildings[0].Queue.Add(n"Peasant");
	Summary.Buildings[0].bProducing = true;
	Data.QueueLength = 3;
	T.AssertEquals("no room", HOLAIOpening::ChooseProduction(Summary, Data).Nothing, "the waiting Peasant takes the last place");
	Data.QueueLength = 2;

	// No food.
	Summary = OpeningSummary();
	Summary.Food.Stock = 49;
	T.AssertEquals("no food", HOLAIOpening::ChooseProduction(Summary, Data).Nothing, "49 food");

	// Target reached: 5 Peasants alive, target 5.
	Summary = OpeningSummary();
	Data.PeasantTarget = 5;
	T.AssertEquals("target reached", HOLAIOpening::ChooseProduction(Summary, Data).Nothing, "target");
	Data.PeasantTarget = 80;

	// Centre not finished.
	Summary = OpeningSummary();
	Summary.Buildings[0].State = EHOLConstructionState::UnderConstruction;
	T.AssertEquals("no centre", HOLAIOpening::ChooseProduction(Summary, Data).Nothing, "centre not finished");
}

// The sites under way are few: at the limit of the data (3) nothing new but a house, and a house is not stopped by it.
void Test_SitesAreLimited(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	AddBuilding(Summary, n"House", EHOLConstructionState::UnderConstruction);
	AddBuilding(Summary, n"LumberCamp", EHOLConstructionState::Foundation);
	T.AssertEquals(2, HOLAIOpening::SitesUnderWay(Summary), "two sites under way");
	T.AssertTrue(HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps()).bBuild, "two sites: the mill still goes");
	AddBuilding(Summary, n"Farm", EHOLConstructionState::Foundation);
	FHOLAIBuildChoice Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertFalse(Choice.bBuild, "three sites: nothing more");
	T.AssertEquals("busy", Choice.Nothing, "why");

	// The house is not held back: room low, no house coming (the sites under way are not houses).
	Summary = OpeningSummary();
	AddBuilding(Summary, n"LumberCamp", EHOLConstructionState::Foundation);
	AddBuilding(Summary, n"Mill", EHOLConstructionState::Foundation);
	AddBuilding(Summary, n"Farm", EHOLConstructionState::Foundation);
	Summary.PopulationUsed = 9;
	Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertTrue(Choice.bBuild && Choice.Type == n"House", "the house goes whatever the sites");
}

// The builders already sent to a site are not sent again: the next idle one, else the next Peasant from the latest.
void Test_BuilderSkipsTheBusyOnes(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	TArray<int> Busy;
	Busy.Add(1);
	Busy.Add(2);
	FHOLAIFarmPlan Plan;
	FHOLAIBuildChoice Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps(), Plan, Busy);
	T.AssertTrue(Choice.bBuild, "a camp");
	T.AssertEquals(3, Choice.Builder, "the first idle one not busy");

	Summary.IdlePeasants.Empty();
	Busy.Empty();
	Busy.Add(5);
	Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps(), Plan, Busy);
	T.AssertEquals(4, Choice.Builder, "none idle: the latest born that is not busy");

	Busy.Empty();
	for (int Id = 1; Id <= 5; Id++)
	{
		Busy.Add(Id);
	}
	Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps(), Plan, Busy);
	T.AssertEquals("no builder", Choice.Nothing, "all busy");
}

// With the camp and the mill built, a camp comes again when the nearest wood is far from every camp (the first massif is cut):
// beside the nearest tree, so at the edge of the massif; not while it is near, not for a resource nobody needs.
void Test_FarCampAtTheEdgeOfTheMassif(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	AddBuilding(Summary, n"LumberCamp", EHOLConstructionState::Finished);
	AddBuilding(Summary, n"Mill", EHOLConstructionState::Finished);
	T.AssertEquals("done", HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps()).Nothing, "wood near its camp: nothing");

	Summary.Wood.Sources[0].DepositDistance = 3000.f;
	FHOLAIBuildChoice Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertTrue(Choice.bBuild && Choice.Type == n"LumberCamp", "wood far from the camp: a second camp");
	T.AssertTrue(Math::Abs(Choice.Anchor.X - 1000.0) < 1.0 && Math::Abs(Choice.Anchor.Y - 500.0) < 1.0, "beside the nearest wood");

	// Stone far from the centre but nobody asks for stone (no spending on it): no mining camp.
	Summary.Wood.Sources[0].DepositDistance = 300.f;
	Summary.Stone.Sources.Add(OpeningSource(12, FVector(5000, 0, 0)));
	Summary.Stone.Sources[0].DepositDistance = 5000.f;
	T.AssertEquals("done", HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps()).Nothing, "no mining camp for stone nobody needs");

	// A camp under construction already: the far wood waits for it.
	Summary.Wood.Sources[0].DepositDistance = 3000.f;
	AddBuilding(Summary, n"LumberCamp", EHOLConstructionState::Foundation);
	T.AssertFalse(HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps()).bBuild, "a camp is coming: no other");
}

// The berries last less than the lead (240 s at the pace of their gatherers): the farm block is to be planned, from the centre.
void Test_FarmsWhenTheBerriesGoDown(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	AddBuilding(Summary, n"LumberCamp", EHOLConstructionState::Finished);
	AddBuilding(Summary, n"Mill", EHOLConstructionState::Finished);
	Summary.Food.Peasants = 3;
	Summary.Food.Sources[0].Remaining = 100000;
	T.AssertFalse(HOLAIOpening::FarmsWanted(Summary, HOLAIOpening::DefaultData()), "plenty of berries: no farms");
	T.AssertEquals("done", HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps()).Nothing, "plenty of berries: done");

	Summary.Food.Sources[0].Remaining = 100;
	T.AssertTrue(HOLAIOpening::FarmsWanted(Summary, HOLAIOpening::DefaultData()), "berries low: farms");
	FHOLAIBuildChoice Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertFalse(Choice.bBuild, "no order before the block is planned");
	T.AssertTrue(Choice.bPlanFarms, "the block is to be planned");

	// No berries at all: farms too.
	Summary.Food.Sources.Empty();
	T.AssertTrue(HOLAIOpening::FarmsWanted(Summary, HOLAIOpening::DefaultData()), "no food source: farms");
	// Not without the wood to pay a mill: the plan waits.
	Summary.Wood.Stock = 40;
	Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps());
	T.AssertFalse(Choice.bPlanFarms, "no plan without wood");
}

FHOLAIFarmPlan MakePlan()
{
	FHOLAIFarmPlan Plan;
	Plan.bActive = true;
	Plan.Mill = FVector(0, 4000, 0);
	for (int Index = 0; Index < 8; Index++)
	{
		Plan.Farms.Add(FVector(float(Index) * 1000.f - 3500.f, 5000, 0));
	}
	return Plan;
}

void AddBuildingAt(FHOLAISummary& Summary, FName Type, EHOLConstructionState State, FVector Where)
{
	FHOLAIBuilding Building;
	Building.TypeName = Type;
	Building.State = State;
	Building.Location = Where;
	Summary.Buildings.Add(Building);
}

// The plan in order: its mill first, then its farms one by one at the planned spots; a farm built (any state) is skipped; all
// nine built: done. The wood is the farm's (75).
void Test_FarmBlockInOrder(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	AddBuilding(Summary, n"LumberCamp", EHOLConstructionState::Finished);
	AddBuilding(Summary, n"Mill", EHOLConstructionState::Finished);
	Summary.Food.Peasants = 3;
	Summary.Food.Sources[0].Remaining = 100;
	TArray<int> NoBusy;
	FHOLAIFarmPlan Plan = MakePlan();
	FHOLAIBuildChoice Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps(), Plan, NoBusy);
	T.AssertTrue(Choice.bBuild && Choice.Type == n"Mill" && Choice.bAtSpot, "the block's mill first, at its spot");
	T.AssertTrue(Choice.Spot.Equals(Plan.Mill, 1.0), "at the planned spot");

	AddBuildingAt(Summary, n"Mill", EHOLConstructionState::Finished, Plan.Mill);
	Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps(), Plan, NoBusy);
	T.AssertTrue(Choice.bBuild && Choice.Type == n"Farm" && Choice.bAtSpot, "then a farm");
	T.AssertTrue(Choice.Spot.Equals(Plan.Farms[0], 1.0), "the first planned farm");

	AddBuildingAt(Summary, n"Farm", EHOLConstructionState::Finished, Plan.Farms[0]);
	AddBuildingAt(Summary, n"Farm", EHOLConstructionState::Foundation, Plan.Farms[1]);
	Choice = HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps(), Plan, NoBusy);
	T.AssertTrue(Choice.bBuild && Choice.Spot.Equals(Plan.Farms[2], 1.0), "the third farm after two (a foundation counts)");

	Summary.Wood.Stock = 74;
	T.AssertEquals("no wood", HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps(), Plan, NoBusy).Nothing, "75 wood a farm");
	Summary.Wood.Stock = 500;

	// The foundation of the second farm done: only three sites... the plan goes on to the end.
	Summary.Buildings[Summary.Buildings.Num() - 1].State = EHOLConstructionState::Finished;
	for (int Index = 2; Index < 8; Index++)
	{
		AddBuildingAt(Summary, n"Farm", EHOLConstructionState::Finished, Plan.Farms[Index]);
	}
	T.AssertEquals("done", HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps(), Plan, NoBusy).Nothing, "all nine: done");
}

// The farms the plan wants count in the spending (75 wood each) while the berries are low, and not when they last.
void Test_FarmsCountInTheSpending(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	Summary.Food.Sources[0].Remaining = 100000;
	TArray<float> Plenty = HOLAINeeds::SpendOf(Summary, HOLAIOpening::DefaultData());
	Summary.Food.Sources[0].Remaining = 100;
	TArray<float> Low = HOLAINeeds::SpendOf(Summary, HOLAIOpening::DefaultData());
	T.AssertTrue(OpeningNear(Low[1] - Plenty[1], 600.f), "8 farms of 75 wood more");
	AddBuilding(Summary, n"Farm", EHOLConstructionState::Finished);
	AddBuilding(Summary, n"Farm", EHOLConstructionState::Foundation);
	TArray<float> Some = HOLAINeeds::SpendOf(Summary, HOLAIOpening::DefaultData());
	T.AssertTrue(OpeningNear(Low[1] - Some[1], 150.f), "two built: 6 farms left to pay");
}

bool OpeningNear(float A, float B)
{
	return Math::Abs(A - B) < 0.01f;
}

// A lone Peasant does not leave its work to build: below two Peasants nobody is sent, whatever the site.
void Test_NobodyBuildsWithTooFewPeasants(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	Summary.IdlePeasants.Empty();
	Summary.PeasantIds.Empty();
	Summary.IdlePeasants.Add(1);
	Summary.PeasantIds.Add(1);
	T.AssertEquals("no builder", HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps()).Nothing, "one Peasant: the camp waits");
	Summary.PopulationUsed = 9;
	T.AssertEquals("no builder", HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps()).Nothing, "one Peasant: not even the house");
	Summary.IdlePeasants.Add(2);
	Summary.PeasantIds.Add(2);
	T.AssertTrue(HOLAIOpening::ChooseBuild(Summary, OpeningDataWithSteps()).bBuild, "two Peasants: the house");
}

// IA1.7b: a farm field has one place (Places 1). A field source of the food, its place held or free.
FHOLAISourceNear OpeningField(int SourceIndex, FVector Where, int Occupants)
{
	FHOLAISourceNear Field = OpeningSource(SourceIndex, Where);
	Field.Places = 1;
	Field.Occupants = Occupants;
	return Field;
}

// How many Peasants the groups send to a source, and how many in all.
int SentTo(const TArray<FHOLAIGatherGroup>& Groups, int SourceIndex)
{
	int Sent = 0;
	for (int Index = 0; Index < Groups.Num(); Index++)
	{
		if (Groups[Index].SourceIndex == SourceIndex)
		{
			Sent += Groups[Index].Peasants.Num();
		}
	}
	return Sent;
}

int SentInAll(const TArray<FHOLAIGatherGroup>& Groups)
{
	int Sent = 0;
	for (int Index = 0; Index < Groups.Num(); Index++)
	{
		Sent += Groups[Index].Peasants.Num();
	}
	return Sent;
}

// Idle Peasants on a food of fields (one place each): none to a field already held, one at most to each free one, the rest
// to what has room (the wood); every Peasant sent once.
void Test_IdlePeasantsSpreadOverFreeFields(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	Summary.Food.Sources.Empty();
	Summary.Food.Sources.Add(OpeningField(20, FVector(1000, 0, 0), 1));
	Summary.Food.Sources.Add(OpeningField(21, FVector(1000, 300, 0), 0));
	Summary.Food.Sources.Add(OpeningField(22, FVector(1000, 600, 0), 0));
	Summary.Food.Peasants = 1;
	Summary.PeasantIds.Add(6);
	TArray<int> Free;
	for (int Id = 1; Id <= 4; Id++)
	{
		Free.Add(Id);
	}
	TArray<FHOLAIGatherGroup> Groups = HOLAIOpening::SplitGather(Summary, HOLAIOpening::DefaultData(), Free);
	T.AssertEquals(0, SentTo(Groups, 20), "none to the field already held");
	T.AssertTrue(SentTo(Groups, 21) <= 1 && SentTo(Groups, 22) <= 1, "one place, one Peasant at most");
	T.AssertTrue(SentTo(Groups, 21) + SentTo(Groups, 22) >= 1, "the free fields are used");
	T.AssertEquals(4, SentInAll(Groups), "every Peasant sent once");
}

// Every field held: the food has no room, the Peasants go to the wood.
void Test_FullFieldsSendThePeasantsToTheWood(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	Summary.Food.Sources.Empty();
	Summary.Food.Sources.Add(OpeningField(20, FVector(1000, 0, 0), 1));
	Summary.Food.Sources.Add(OpeningField(21, FVector(1000, 300, 0), 1));
	TArray<FHOLAIGatherGroup> Groups = HOLAIOpening::SplitGather(Summary, HOLAIOpening::DefaultData(), Summary.IdlePeasants);
	T.AssertEquals(0, SentTo(Groups, 20) + SentTo(Groups, 21), "none to a held field");
	T.AssertEquals(5, SentTo(Groups, 11), "all five to the wood");
}

// The rally of the new Peasants aims at a field with its place free, and nowhere on the food when all are held.
void Test_RallySkipsHeldFields(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	Summary.IdlePeasants.Empty();
	Summary.Wood.Sources.Empty();
	Summary.Food.Sources.Empty();
	Summary.Food.Sources.Add(OpeningField(20, FVector(1000, 0, 0), 1));
	Summary.Food.Sources.Add(OpeningField(21, FVector(1000, 300, 0), 0));
	FHOLAIProduceChoice Choice = HOLAIOpening::ChooseProduction(Summary, HOLAIOpening::DefaultData());
	T.AssertTrue(Choice.bProduce, "a Peasant is queued");
	T.AssertEquals(21, Choice.RallySource, "the rally on the free field");
	Summary.Food.Sources.Empty();
	Summary.Food.Sources.Add(OpeningField(20, FVector(1000, 0, 0), 1));
	Summary.Food.Sources.Add(OpeningField(21, FVector(1000, 300, 0), 1));
	Choice = HOLAIOpening::ChooseProduction(Summary, HOLAIOpening::DefaultData());
	T.AssertEquals(-1, Choice.RallyResource, "every field held: no rally");
}

// IA2.6b: a source that has just turned a Peasant away for want of room (a vein with every spot taken, bFull) is not sent to
// again: with the food held and the wood used up, the five idle Peasants get no order instead of the same one every thought.
void Test_FullVeinGetsNoPeasant(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	Summary.Food.Sources.Empty();
	Summary.Food.Sources.Add(OpeningField(20, FVector(1000, 0, 0), 1));
	Summary.Wood.Sources.Empty();
	Summary.Gold.Stock = 100;
	FHOLAISourceNear Vein = OpeningSource(30, FVector(2000, 0, 0));
	Vein.bFull = true;
	Summary.Gold.Sources.Add(Vein);
	TArray<FHOLAIGatherGroup> Groups = HOLAIOpening::SplitGather(Summary, HOLAIOpening::DefaultData(), Summary.IdlePeasants);
	T.AssertEquals(0, Groups.Num(), "no order to a full vein, nowhere else with room");
}

// The same vein not full takes them; full, the Peasants go to the wood that has room.
void Test_FullVeinSendsThemToTheWood(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	Summary.Gold.Stock = 100;
	FHOLAISourceNear Vein = OpeningSource(30, FVector(2000, 0, 0));
	Summary.Gold.Sources.Add(Vein);
	Summary.Food.Sources.Empty();
	Summary.Food.Sources.Add(OpeningField(20, FVector(1000, 0, 0), 1));
	FHOLAISummary NoWood = Summary;
	NoWood.Wood.Sources.Empty();
	TArray<FHOLAIGatherGroup> Groups = HOLAIOpening::SplitGather(NoWood, HOLAIOpening::DefaultData(), NoWood.IdlePeasants);
	T.AssertTrue(SentTo(Groups, 30) > 0, "the open vein, the only room, takes Peasants");
	Summary.Gold.Sources[0].bFull = true;
	Groups = HOLAIOpening::SplitGather(Summary, HOLAIOpening::DefaultData(), Summary.IdlePeasants);
	T.AssertEquals(0, SentTo(Groups, 30), "none to the full vein");
	T.AssertEquals(5, SentTo(Groups, 11), "all five to the wood");
}

// IA2.7: a slot with its first block built (the mill and the 8 farms, all finished), no berries, every field held, the food short.
FHOLAISummary SecondBlockSummary()
{
	FHOLAISummary Summary = OpeningSummary();
	AddBuilding(Summary, n"LumberCamp", EHOLConstructionState::Finished);
	AddBuilding(Summary, n"Mill", EHOLConstructionState::Finished);
	FHOLAIFarmPlan Plan = MakePlan();
	AddBuildingAt(Summary, n"Mill", EHOLConstructionState::Finished, Plan.Mill);
	Summary.Food.Sources.Empty();
	for (int Index = 0; Index < 8; Index++)
	{
		AddBuildingAt(Summary, n"Farm", EHOLConstructionState::Finished, Plan.Farms[Index]);
		Summary.Food.Sources.Add(OpeningField(20 + Index, Plan.Farms[Index], 1));
	}
	Summary.Food.Stock = 20;
	Summary.Food.Peasants = 8;
	Summary.Wood.Stock = 500;
	return Summary;
}

// The Peasants outnumber the places: a second block is wanted once the first is built and every field is held with the food short.
void Test_SecondBlockWhenEveryFieldIsHeld(FUnitTest& T)
{
	FHOLAISummary Summary = SecondBlockSummary();
	const FHOLAIOpeningData Data = HOLAIOpening::DefaultData();
	T.AssertTrue(HOLAIOpening::SecondBlockWanted(Summary, Data), "all fields held, food short: a second block");
	T.AssertEquals(16, HOLAIOpening::FarmTarget(Summary, Data), "sixteen farms are the target");
	TArray<int> NoBusy;
	FHOLAIBuildChoice Choice = HOLAIOpening::ChooseBuild(Summary, Data, MakePlan(), NoBusy);
	T.AssertTrue(Choice.bPlanFarms && !Choice.bBuild, "the first plan is built: a new block is to be planned");
}

void Test_NoSecondBlockWhileThereIsRoom(FUnitTest& T)
{
	const FHOLAIOpeningData Data = HOLAIOpening::DefaultData();
	FHOLAISummary Summary = SecondBlockSummary();
	Summary.Food.Sources[3].Occupants = 0;
	T.AssertFalse(HOLAIOpening::SecondBlockWanted(Summary, Data), "a field is free: no second block");
	T.AssertEquals(8, HOLAIOpening::FarmTarget(Summary, Data), "eight farms");

	Summary = SecondBlockSummary();
	Summary.Food.Stock = 500;
	T.AssertFalse(HOLAIOpening::SecondBlockWanted(Summary, Data), "plenty of food: no second block");

	Summary = SecondBlockSummary();
	Summary.Buildings[Summary.Buildings.Num() - 1].State = EHOLConstructionState::Foundation;
	T.AssertFalse(HOLAIOpening::SecondBlockWanted(Summary, Data), "the first block is not finished");

	Summary = SecondBlockSummary();
	Summary.Food.Sources.Add(OpeningSource(40, FVector(900, 0, 0)));
	T.AssertFalse(HOLAIOpening::SecondBlockWanted(Summary, Data), "a source with room all around (berries): not yet");
}

// Once the ninth farm stands the second block goes on to the end (the fields of the new block are free), and stops at two blocks.
void Test_SecondBlockGoesOnAndStops(FUnitTest& T)
{
	const FHOLAIOpeningData Data = HOLAIOpening::DefaultData();
	FHOLAISummary Summary = SecondBlockSummary();
	AddBuildingAt(Summary, n"Farm", EHOLConstructionState::Foundation, FVector(0, 9000, 0));
	Summary.Food.Sources[0].Occupants = 0;
	T.AssertEquals(16, HOLAIOpening::FarmTarget(Summary, Data), "a ninth farm: the second block is under way");
	for (int Index = 1; Index < 16; Index++)
	{
		AddBuildingAt(Summary, n"Farm", EHOLConstructionState::Finished, FVector(float(Index) * 1000.f, 9000, 0));
	}
	T.AssertEquals(16, HOLAIOpening::FarmTarget(Summary, Data), "sixteen farms: still the target");
	for (int Index = 0; Index < 8; Index++)
	{
		Summary.Food.Sources[Index].Occupants = 1;
	}
	T.AssertFalse(HOLAIOpening::SecondBlockWanted(Summary, Data), "two blocks are the most");
	TArray<int> NoBusy;
	FHOLAIBuildChoice Choice = HOLAIOpening::ChooseBuild(Summary, Data, MakePlan(), NoBusy);
	T.AssertFalse(Choice.bPlanFarms, "no third block");
}

// The farms of the second block count in the spending too.
void Test_SecondBlockCountsInTheSpending(FUnitTest& T)
{
	FHOLAISummary Summary = SecondBlockSummary();
	TArray<float> Held = HOLAINeeds::SpendOf(Summary, HOLAIOpening::DefaultData());
	Summary.Food.Sources[0].Occupants = 0;
	TArray<float> Free = HOLAINeeds::SpendOf(Summary, HOLAIOpening::DefaultData());
	T.AssertTrue(OpeningNear(Held[1] - Free[1], 600.f), "8 more farms of 75 wood once the second block is wanted");
}

// A mining camp costs its wood like the other buildings (100): an order is not sent while the wood is short (it was, at 0 wood, every
// quarter second, a different Peasant each time, all refused by the server).
void Test_MiningCampNeedsItsWood(FUnitTest& T)
{
	const FHOLAIOpeningData Data = HOLAIOpening::DefaultData();
	T.AssertEquals(100, HOLAIOpening::WoodCostOf(Data, n"MiningCamp"), "the mining camp's wood");
	FHOLAISummary Summary = OpeningSummary();
	Summary.Wood.Stock = 30;
	TArray<int> NoBusy;
	T.AssertEquals("no wood", HOLAIOpening::OrderOf(Summary, Data, n"MiningCamp", FVector(5000, 0, 0), false, NoBusy).Nothing, "30 wood: no order for a mining camp");
}

// ----- IA fix (2026-11-01): the economy under an enemy at the berries (found in a real game of ai_easy) -----

FHOLAIUnit OpeningEnemy(int Id, FName Type, FVector Where)
{
	FHOLAIUnit Unit;
	Unit.Id = Id;
	Unit.OwnerSlot = 0;
	Unit.Type = Type;
	Unit.Health = 100;
	Unit.Location = Where;
	Unit.TargetId = -1;
	return Unit;
}

// A source with an enemy soldier within reach of its Peasants (they would run again, the FleeRadius of HOLAIArmy) is not given to
// the idle Peasants: they went back to the berries the soldiers stood at, ran again, and so on in a loop; none of the AI's buildings
// followed. The food source #10 has an enemy Spearman beside it: nobody goes there, all go to the wood (#11), the rally neither.
void Test_NoGatheringAtTheSourceAnEnemyStandsBy(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	const FHOLAIOpeningData Data = HOLAIOpening::DefaultData();
	// 1640 cm from the food (within the Peasants' reach), 2060 cm from the wood (outside it).
	Summary.Enemies.Add(OpeningEnemy(50, n"Spearman", FVector(2000, -1300, 0)));
	TArray<FHOLAIGatherGroup> Groups = HOLAIOpening::SplitGather(Summary, Data, Summary.IdlePeasants);
	int OnFood = 0;
	int Sent = 0;
	for (int Index = 0; Index < Groups.Num(); Index++)
	{
		Sent += Groups[Index].Peasants.Num();
		if (Groups[Index].SourceIndex == 10)
		{
			OnFood += Groups[Index].Peasants.Num();
		}
	}
	T.AssertEquals(0, OnFood, "nobody sent to the food an enemy soldier stands by");
	T.AssertEquals(5, Sent, "the five go to the wood");
	const FHOLAIProduceChoice Produce = HOLAIOpening::ChooseProduction(Summary, Data);
	T.AssertTrue(Produce.RallySource != 10, "the new Peasants' rally is not on that source either");

	// Far from the source (beyond the reach, and an enemy Peasant is no threat): back to normal.
	Summary.Enemies.Empty();
	Summary.Enemies.Add(OpeningEnemy(51, n"Spearman", FVector(1000 + Data.Army.FleeRadius + 2500, 0, 0)));
	Summary.Enemies.Add(OpeningEnemy(52, n"Peasant", FVector(1000, 100, 0)));
	Groups = HOLAIOpening::SplitGather(Summary, Data, Summary.IdlePeasants);
	T.AssertTrue(Groups.Num() > 0 && Groups[0].SourceIndex == 10, "enemy far, or a Peasant: the food is gathered again");
}

// IAQ-S, precision 1/4 = B (D619, the user's answer of 2026-11-01): when every source is within FleeRadius + 300 cm of an enemy soldier (soldiers at
// the berries AND at the wood), OpenSummary leaves no source and SplitGather gives no group; the idle Peasants no longer wait without limit: after
// StrandedSeconds (30 s) of inactivity they go to the source FARTHEST from any enemy soldier (here the food: its nearest soldier is farther than the
// wood's). Before the 30 s they stay idle. As soon as one source is clear again they go back to work as usual (and the wait starts over).
void Test_AllSourcesUnderTheEnemySendsThePeasantsToTheFarthestSourceAfter30Seconds(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	const FHOLAIOpeningData Data = HOLAIOpening::DefaultData();
	const float Reach = Data.Army.FleeRadius + 300.f;
	// One soldier 100 cm inside the reach of the food (#10 at 1000, 0), one 500 cm inside the reach of the wood (#11 at 1000, 500).
	Summary.Enemies.Add(OpeningEnemy(50, n"Spearman", FVector(1000, -Reach + 100.f, 0)));
	Summary.Enemies.Add(OpeningEnemy(51, n"Spearman", FVector(1000, 500 + Reach - 500.f, 0)));
	T.AssertEquals(0, HOLAIOpening::OpenSummary(Summary, Data).Food.Sources.Num(), "no food source left open");
	T.AssertEquals(0, HOLAIOpening::OpenSummary(Summary, Data).Wood.Sources.Num(), "no wood source left open");
	T.AssertEquals(0, HOLAIOpening::SplitGather(Summary, Data, Summary.IdlePeasants).Num(), "no group by the usual rules");

	FHOLAIStranded Memory;
	T.AssertEquals(0, HOLAIOpening::StrandedGroups(Memory, Summary, Data, Summary.IdlePeasants, 100.f).Num(), "first seen stranded: they wait");
	T.AssertEquals(0, HOLAIOpening::StrandedGroups(Memory, Summary, Data, Summary.IdlePeasants, 100.f + HOLAIOpening::StrandedSeconds - 1.f).Num(), "29 s later: still waiting");
	TArray<FHOLAIGatherGroup> Groups = HOLAIOpening::StrandedGroups(Memory, Summary, Data, Summary.IdlePeasants, 100.f + HOLAIOpening::StrandedSeconds);
	int Sent = 0;
	for (int Index = 0; Index < Groups.Num(); Index++)
	{
		Sent += Groups[Index].Peasants.Num();
		T.AssertEquals(10, Groups[Index].SourceIndex, "after 30 s: the source farthest from any soldier, the food");
	}
	T.AssertEquals(5, Sent, "all five go");
	// They run again from the soldier; the wait starts over, 30 s again.
	T.AssertEquals(0, HOLAIOpening::StrandedGroups(Memory, Summary, Data, Summary.IdlePeasants, 100.f + HOLAIOpening::StrandedSeconds + 1.f).Num(), "idle again: the wait starts over");

	// The wood soldier dies: the usual rules work again, on the wood only (the food is still watched), and the wait is forgotten.
	Summary.Enemies.RemoveAt(1);
	Groups = HOLAIOpening::StrandedGroups(Memory, Summary, Data, Summary.IdlePeasants, 200.f);
	Sent = 0;
	for (int Index = 0; Index < Groups.Num(); Index++)
	{
		Sent += Groups[Index].Peasants.Num();
		T.AssertEquals(11, Groups[Index].SourceIndex, "only the wood is open");
	}
	T.AssertEquals(5, Sent, "all five go back to work on the wood");
	T.AssertTrue(Memory.Since < 0.f, "the wait is forgotten");
}

// A site whose builder left it (it ran from a soldier) is built again: the foundation counted as a house coming for ever, so no other house was
// asked, the population stayed at its cap and the AI never reached the Peasants a Barracks wants. A site whose progress has not moved for
// StalledSeconds gets a Peasant (build order), not twice in a row.
void Test_AbandonedSiteIsBuiltAgain(FUnitTest& T)
{
	FHOLAISummary Summary = OpeningSummary();
	FHOLAIBuilding House;
	House.TypeName = n"House";
	House.State = EHOLConstructionState::Foundation;
	House.Progress = 0.f;
	House.Location = FVector(-2000, 500, 0);
	Summary.Buildings.Add(House);
	TArray<int> NoBusy;
	FHOLAISiteMemory Memory;
	FVector Site;
	T.AssertEquals(-1, HOLAIOpening::ResumeSite(Memory, Summary, NoBusy, 100.f, Site), "first seen: nobody sent");
	T.AssertEquals(-1, HOLAIOpening::ResumeSite(Memory, Summary, NoBusy, 105.f, Site), "5 s later, still: nobody yet");
	const int Builder = HOLAIOpening::ResumeSite(Memory, Summary, NoBusy, 100.f + HOLAIOpening::StalledSeconds + 1.f, Site);
	T.AssertTrue(Builder >= 1 && Builder <= 5, "stalled: a Peasant is sent");
	T.AssertTrue((Site - House.Location).Size() < 1.f, "to that site");
	T.AssertEquals(-1, HOLAIOpening::ResumeSite(Memory, Summary, NoBusy, 100.f + HOLAIOpening::StalledSeconds + 2.f, Site), "not twice in a row");

	// A site that rises is not stalled.
	FHOLAISiteMemory Rising;
	for (int Second = 0; Second < 40; Second += 5)
	{
		Summary.Buildings[Summary.Buildings.Num() - 1].Progress = float(Second) / 100.f;
		T.AssertEquals(-1, HOLAIOpening::ResumeSite(Rising, Summary, NoBusy, 200.f + Second, Site), "a site that rises is being built");
	}

	// A finished building, or the main centre, is never resumed.
	Summary.Buildings[Summary.Buildings.Num() - 1].State = EHOLConstructionState::Finished;
	FHOLAISiteMemory Done;
	HOLAIOpening::ResumeSite(Done, Summary, NoBusy, 0.f, Site);
	T.AssertEquals(-1, HOLAIOpening::ResumeSite(Done, Summary, NoBusy, 500.f, Site), "finished: nothing to resume");
}

// ----- IAQ-S-2 / IAQ-S-3 (D621, 2026-11-01): the mill and the farms destroyed are built again near the refuge, only when one is destroyed -----

// The slot with its nine buildings of the farm block standing (MakePlan's spots), a lumber camp, room in the population and 200 wood.
FHOLAISummary BlockSummary(FHOLAIFarmPlan Plan)
{
	FHOLAISummary Summary = OpeningSummary();
	Summary.PopulationCap = 100;
	AddBuildingAt(Summary, n"LumberCamp", EHOLConstructionState::Finished, FVector(1000, 700, 0));
	AddBuildingAt(Summary, n"Mill", EHOLConstructionState::Finished, Plan.Mill);
	for (int Index = 0; Index < Plan.Farms.Num(); Index++)
	{
		AddBuildingAt(Summary, n"Farm", EHOLConstructionState::Finished, Plan.Farms[Index]);
	}
	return Summary;
}

void RemoveBuildingAt(FHOLAISummary& Summary, FName Type, FVector Where)
{
	for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
	{
		if (Summary.Buildings[Index].TypeName == Type && (Summary.Buildings[Index].Location - Where).Size() < 100.f)
		{
			Summary.Buildings.RemoveAt(Index);
			return;
		}
	}
}

// Nothing is destroyed: nothing is asked (the block stands, no reserve, no rebuilding on a threat). A mill destroyed: it is built again, its spot
// moved near the refuge (4000 cm behind the centre, away from the enemy), at the normal cost: the AI waits for the wood. A farm destroyed: the
// same, the mill left where it stands.
void Test_DestroyedMillAndFarmAreBuiltAgainNearTheRefuge(FUnitTest& T)
{
	FHOLAIOpeningData Data = HOLAIOpening::DefaultData();
	FHOLAIFarmPlan Plan = MakePlan();
	FHOLAISummary Summary = BlockSummary(Plan);
	const FVector Refuge = HOLAIOpening::RefugeCentreOf(Summary, Data);
	T.AssertTrue((Refuge - FVector(-4000, 0, 0)).Size() < 1.f, "the refuge: 40 m behind the centre, away from the enemy side (+X when unknown)");

	FHOLAIBlockSeen Seen;
	TArray<int> NoBusy;
	FHOLAIBlockLoss Loss = HOLAIOpening::BlockLoss(Seen, Summary, Plan);
	T.AssertFalse(Loss.bMill || Loss.Farms.Num() > 0, "standing: nothing lost");
	T.AssertFalse(HOLAIOpening::ChooseBuild(Summary, Data, Plan, NoBusy).bBuild, "standing: nothing built");

	// The mill is destroyed: lost once, and its spot moves near the refuge.
	RemoveBuildingAt(Summary, n"Mill", Plan.Mill);
	Loss = HOLAIOpening::BlockLoss(Seen, Summary, Plan);
	T.AssertTrue(Loss.bMill && Loss.Farms.Num() == 0, "the mill is lost, no farm");
	// The brain tells the opening that the slot had a mill and has none now.
	Data.bMillLost = Seen.bAnyMill && !HOLAIOpening::HasBuilding(Summary, n"Mill");
	T.AssertTrue(Data.bMillLost, "the slot had a mill and has none");
	T.AssertFalse(HOLAIOpening::BlockLoss(Seen, Summary, Plan).bMill, "told once");
	const FVector NewMill = Refuge + FVector(0, 800, 0);
	TArray<FVector> NewFarms;
	for (int Index = 0; Index < 8; Index++)
	{
		NewFarms.Add(Refuge + FVector(float(Index) * 300.f, -900, 0));
	}
	HOLAIOpening::RelocateLost(Plan, Seen, Loss, NewMill, NewFarms);
	T.AssertTrue((Plan.Mill - NewMill).Size() < 1.f, "the mill's spot is near the refuge");
	const FHOLAIBuildChoice Rebuild = HOLAIOpening::ChooseBuild(Summary, Data, Plan, NoBusy);
	T.AssertTrue(Rebuild.bBuild && Rebuild.Type == n"Mill" && (Rebuild.Spot - NewMill).Size() < 1.f, "the mill is built again near the refuge");
	Summary.Wood.Stock = 50;
	T.AssertFalse(HOLAIOpening::ChooseBuild(Summary, Data, Plan, NoBusy).bBuild, "normal cost: without the wood it waits");
	Summary.Wood.Stock = 200;

	// The mill stands again at its new spot; a farm is destroyed: only that farm is built again, near the refuge.
	AddBuildingAt(Summary, n"Mill", EHOLConstructionState::Finished, NewMill);
	HOLAIOpening::BlockLoss(Seen, Summary, Plan);
	Data.bMillLost = Seen.bAnyMill && !HOLAIOpening::HasBuilding(Summary, n"Mill");
	T.AssertFalse(Data.bMillLost, "a mill stands again");
	RemoveBuildingAt(Summary, n"Farm", Plan.Farms[3]);
	Loss = HOLAIOpening::BlockLoss(Seen, Summary, Plan);
	T.AssertTrue(!Loss.bMill && Loss.Farms.Num() == 1 && Loss.Farms[0] == 3, "farm 3 is lost");
	HOLAIOpening::RelocateLost(Plan, Seen, Loss, NewMill, NewFarms);
	const FHOLAIBuildChoice Farm = HOLAIOpening::ChooseBuild(Summary, Data, Plan, NoBusy);
	T.AssertTrue(Farm.bBuild && Farm.Type == n"Farm" && (Farm.Spot - Refuge).Size() < 1500.f, "the farm is built again near the refuge");
}

// The opening's mill (beside the berries) destroyed: it is built again near the refuge, not at the berries where the enemy stood; before any
// mill was ever built, the opening goes as ever.
void Test_DestroyedOpeningMillIsBuiltAgainNearTheRefuge(FUnitTest& T)
{
	FHOLAIOpeningData Data = HOLAIOpening::DefaultData();
	FHOLAISummary Summary = OpeningSummary();
	Summary.PopulationCap = 100;
	AddBuildingAt(Summary, n"LumberCamp", EHOLConstructionState::Finished, FVector(1000, 700, 0));
	FHOLAIBuildChoice Choice = HOLAIOpening::ChooseBuild(Summary, Data);
	T.AssertTrue(Choice.bBuild && Choice.Type == n"Mill" && (Choice.Anchor - FVector(1000, 0, 0)).Size() < 1.f, "no mill yet, never lost: beside the berries");
	Data.bMillLost = true;
	Choice = HOLAIOpening::ChooseBuild(Summary, Data);
	T.AssertTrue(Choice.bBuild && Choice.Type == n"Mill" && (Choice.Anchor - HOLAIOpening::RefugeCentreOf(Summary, Data)).Size() < 1.f, "mill lost: near the refuge");
}
