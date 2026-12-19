// The AI repairs its damaged buildings (HOLAIRepair.as, FARAMIR-1447, prio:253). The inputs are plain (a summary of buildings and Peasants, the damage read
// alongside); the plan runs the real rule chain (HOLAIRepair::Plan -> HOLRepairRules::CanRepair), and the EFFECT is read back through the repair rule
// (HOLRepairRules::PointsRepaired on the crew the plan chose): the health of the building goes up.

// A finished building of slot 1 at X metres on the ground line.
FHOLAIBuilding AirBuilding(int Owner, EHOLConstructionState State, float X)
{
	FHOLAIBuilding Building;
	Building.OwnerPlayer = Owner;
	Building.TypeName = n"House";
	Building.State = State;
	Building.Location = FVector(X * 100.f, 0.f, 0.f);
	return Building;
}

FHOLAIUnit AirPeasant(int Id, float X)
{
	FHOLAIUnit Unit;
	Unit.Id = Id;
	Unit.Location = FVector(X * 100.f, 0.f, 0.f);
	return Unit;
}

// Three finished own buildings (all 1000 points): index 0 at 90 % (100 damage), index 1 at 40 % (600 damage, the worst), index 2 at 70 % (300 damage).
// Peasants 7, 8, 9 stand at 50, 5 and 20 m: building 1 is at 0 m, so the nearest two are 8 then 9... (5 m, 20 m), the one at 50 m stays out.
void AirScene(FHOLAISummary& Summary, TArray<int>& Free, TArray<int>& Damages, TArray<int>& MaxHealths)
{
	Summary.Buildings.Add(AirBuilding(1, EHOLConstructionState::Finished, 0.f));
	Summary.Buildings.Add(AirBuilding(1, EHOLConstructionState::Finished, 0.f));
	Summary.Buildings.Add(AirBuilding(1, EHOLConstructionState::Finished, 0.f));
	Damages.Add(100);
	Damages.Add(600);
	Damages.Add(300);
	MaxHealths.Add(1000);
	MaxHealths.Add(1000);
	MaxHealths.Add(1000);
	Summary.Peasants.Add(AirPeasant(7, 50.f));
	Summary.Peasants.Add(AirPeasant(8, 5.f));
	Summary.Peasants.Add(AirPeasant(9, 20.f));
	Free.Add(7);
	Free.Add(8);
	Free.Add(9);
}

// EFFECT: with free Peasants and a building at 40 % health, the plan sends the 2 nearest Peasants to it (the worst hurt, not the 90 % or the 70 % one), and
// the repair rule run on that crew brings its health up: 1000 * 2 % * 2 Peasants * 10 s = 400 points, 40 % -> 80 %.
void Test_AIRepairSendsTheNearestPeasantsToTheWorstBuilding(FUnitTest& T)
{
	FHOLAISummary Summary;
	TArray<int> Free;
	TArray<int> Damages;
	TArray<int> MaxHealths;
	AirScene(Summary, Free, Damages, MaxHealths);
	const FHOLAIRepairCall Call = HOLAIRepair::Plan(1, Summary, Free, Damages, MaxHealths, false);
	T.AssertEquals(1, Call.BuildingIndex, "the building at 40 percent is repaired first");
	T.AssertEquals(2, Call.PeasantIds.Num(), "the crew is hol.AI.RepairCrew Peasants");
	if (Call.PeasantIds.Num() == 2)
	{
		T.AssertEquals(8, Call.PeasantIds[0], "the nearest Peasant (5 m) first");
		T.AssertEquals(9, Call.PeasantIds[1], "then the next one (20 m); the one at 50 m stays at its work");
	}
	const int Before = HOLAIRepair::HealthPercent(1000, Damages[1]);
	const float Restored = HOLRepairRules::PointsRepaired(1000, Damages[1], Call.PeasantIds.Num(), 10.f);
	const int After = HOLAIRepair::HealthPercent(1000, Damages[1] - int(Restored));
	T.AssertEquals(40, Before, "the building starts at 40 percent");
	T.AssertTrue(After > Before, "the repair brings its health up");
	T.AssertEquals(80, After, "400 points restored in 10 s by 2 Peasants");
}

// EFFECT: no order during an assault, even with free Peasants (the same scene repairs when the base is calm).
void Test_AIRepairWaitsDuringAnAssault(FUnitTest& T)
{
	FHOLAISummary Summary;
	TArray<int> Free;
	TArray<int> Damages;
	TArray<int> MaxHealths;
	AirScene(Summary, Free, Damages, MaxHealths);
	T.AssertEquals(-1, HOLAIRepair::Plan(1, Summary, Free, Damages, MaxHealths, true).BuildingIndex, "assault: no repair order");
	T.AssertEquals(1, HOLAIRepair::Plan(1, Summary, Free, Damages, MaxHealths, false).BuildingIndex, "calm: the same scene is repaired");
}

// EFFECT: no free Peasant, no order (the busy ones are never taken off their work).
void Test_AIRepairNeedsAFreePeasant(FUnitTest& T)
{
	FHOLAISummary Summary;
	TArray<int> Free;
	TArray<int> Damages;
	TArray<int> MaxHealths;
	AirScene(Summary, Free, Damages, MaxHealths);
	TArray<int> NoOne;
	const FHOLAIRepairCall Call = HOLAIRepair::Plan(1, Summary, NoOne, Damages, MaxHealths, false);
	T.AssertEquals(-1, Call.BuildingIndex, "no free Peasant: no order");
	T.AssertEquals(0, Call.PeasantIds.Num(), "nobody is sent");
}

// An intact building, a site, a building of another slot or one at 95 % are not repaired; a lone free Peasant is sent alone.
void Test_AIRepairSkipsWhatIsNotToRepair(FUnitTest& T)
{
	FHOLAISummary Summary;
	TArray<int> Free;
	TArray<int> Damages;
	TArray<int> MaxHealths;
	Summary.Buildings.Add(AirBuilding(1, EHOLConstructionState::Finished, 0.f)); // intact
	Summary.Buildings.Add(AirBuilding(1, EHOLConstructionState::UnderConstruction, 0.f)); // a site: built, not repaired
	Summary.Buildings.Add(AirBuilding(2, EHOLConstructionState::Finished, 0.f)); // the foe's
	Summary.Buildings.Add(AirBuilding(1, EHOLConstructionState::Finished, 0.f)); // 95 percent
	Damages.Add(0);
	Damages.Add(500);
	Damages.Add(500);
	Damages.Add(50);
	for (int Index = 0; Index < 4; Index++)
		MaxHealths.Add(1000);
	Summary.Peasants.Add(AirPeasant(7, 3.f));
	Free.Add(7);
	T.AssertEquals(-1, HOLAIRepair::Plan(1, Summary, Free, Damages, MaxHealths, false).BuildingIndex, "nothing of its own is hurt enough");
	Damages[3] = 400;
	const FHOLAIRepairCall Call = HOLAIRepair::Plan(1, Summary, Free, Damages, MaxHealths, false);
	T.AssertEquals(3, Call.BuildingIndex, "the own finished building at 60 percent is repaired");
	T.AssertEquals(1, Call.PeasantIds.Num(), "the lone free Peasant goes alone");
	TArray<int> NoDamage;
	T.AssertEquals(-1, HOLAIRepair::Plan(1, Summary, Free, NoDamage, NoDamage, false).BuildingIndex, "health not given (empty arrays): nothing to repair");
}

// FARAMIR-1300 EFFECT: the health the summary carries (FHOLAIBuilding.DamageTaken / MaxHealth, filled by HOLAISummary::GatherBuildings) is what the brain hands to
// Plan (HOLAIRepair::HealthArrays): a house at 40 % in the summary + a free Peasant = a repair order for that house, the 2 nearest Peasants.
void Test_AIRepairReadsTheHealthOfTheSummary(FUnitTest& T)
{
	FHOLAISummary Summary;
	TArray<int> Free;
	TArray<int> Unused;
	TArray<int> UnusedMax;
	AirScene(Summary, Free, Unused, UnusedMax);
	Summary.Buildings[0].MaxHealth = 1000;
	Summary.Buildings[0].DamageTaken = 100;
	Summary.Buildings[1].MaxHealth = 1000;
	Summary.Buildings[1].DamageTaken = 600;
	Summary.Buildings[2].MaxHealth = 1000;
	Summary.Buildings[2].DamageTaken = 300;
	TArray<int> Damages;
	TArray<int> MaxHealths;
	HOLAIRepair::HealthArrays(Summary, Damages, MaxHealths);
	T.AssertEquals(3, Damages.Num(), "one damage per building of the summary");
	T.AssertEquals(3, MaxHealths.Num(), "one maximum per building of the summary");
	const FHOLAIRepairCall Call = HOLAIRepair::Plan(1, Summary, Free, Damages, MaxHealths, false);
	T.AssertEquals(1, Call.BuildingIndex, "the house at 40 percent of the summary is repaired");
	T.AssertEquals(2, Call.PeasantIds.Num(), "the crew is sent");
}
