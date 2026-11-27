// Dawn Honor sources A5a (defend) and A5c (duels), HOLHonorSources.as on the gauge of HOLFactionResourceRules.as.
// Fixture numbers only: no game value is asserted.

FHOLHonorSourceValues HonorFixtureValues()
{
	FHOLHonorSourceValues Values;
	Values.DefendRadius = 1500.f;
	Values.DefendGain = 3;
	Values.DuelAcceptGain = 5;
	Values.DuelWinGain = 20;
	Values.DuelRefuseLoss = 2;
	return Values;
}

// An enemy killed near a Dawn structure gives Honor; the gauge really rises.
void Test_HonorDefendKillNearStructureGains(FUnitTest& T)
{
	FHOLFactionResource Gauge = HOLFactionResource::Make(10, 0, 100);
	TArray<FVector> Structures;
	Structures.Add(FVector(0, 0, 0));
	const int Gained = HOLHonorSources::ApplyDefendKill(Gauge, EHOLFaction::DawnOrder, FVector(1000, 0, 0), Structures, HonorFixtureValues());
	T.AssertEquals(3, Gained, "a kill 10 m from a structure gives the table amount");
	T.AssertEquals(13, Gauge.Value, "the gauge rose");
}

// Too far from every structure: nothing. Exactly at the radius counts (inclusive edge).
void Test_HonorDefendKillFarGivesNothing(FUnitTest& T)
{
	FHOLFactionResource Gauge = HOLFactionResource::Make(10, 0, 100);
	TArray<FVector> Structures;
	Structures.Add(FVector(0, 0, 0));
	Structures.Add(FVector(5000, 0, 0));
	const int Far = HOLHonorSources::ApplyDefendKill(Gauge, EHOLFaction::DawnOrder, FVector(2500, 0, 0), Structures, HonorFixtureValues());
	T.AssertEquals(0, Far, "25 m from both structures: no Honor");
	T.AssertEquals(10, Gauge.Value, "gauge untouched");
	const int Edge = HOLHonorSources::ApplyDefendKill(Gauge, EHOLFaction::DawnOrder, FVector(1500, 0, 0), Structures, HonorFixtureValues());
	T.AssertEquals(3, Edge, "exactly at the radius counts");
	TArray<FVector> None;
	const int NoStructure = HOLHonorSources::ApplyDefendKill(Gauge, EHOLFaction::DawnOrder, FVector(0, 0, 0), None, HonorFixtureValues());
	T.AssertEquals(0, NoStructure, "no structure, no defence");
}

// The Legions have no Honor: the same kill gives them nothing, whatever the gauge they might carry.
void Test_HonorDefendKillOnlyForDawn(FUnitTest& T)
{
	FHOLFactionResource Gauge = HOLFactionResource::Make(10, 0, 100);
	TArray<FVector> Structures;
	Structures.Add(FVector(0, 0, 0));
	const int Gained = HOLHonorSources::ApplyDefendKill(Gauge, EHOLFaction::BlackLegions, FVector(100, 0, 0), Structures, HonorFixtureValues());
	T.AssertEquals(0, Gained, "Legions never gain Honor");
	T.AssertEquals(10, Gauge.Value, "gauge untouched");
}

// The cap holds: the amount returned is what fitted, not what was offered.
void Test_HonorDefendKillRespectsCap(FUnitTest& T)
{
	FHOLFactionResource Gauge = HOLFactionResource::Make(99, 0, 100);
	TArray<FVector> Structures;
	Structures.Add(FVector(0, 0, 0));
	const int Gained = HOLHonorSources::ApplyDefendKill(Gauge, EHOLFaction::DawnOrder, FVector(100, 0, 0), Structures, HonorFixtureValues());
	T.AssertEquals(1, Gained, "only 1 point of room");
	T.AssertEquals(100, Gauge.Value, "stopped at the cap");
}

// Duels (D35, D76): accepting gives a little, winning a lot, refusing costs, and the floor holds.
void Test_HonorDuelAcceptWinRefuse(FUnitTest& T)
{
	FHOLFactionResource Gauge = HOLFactionResource::Make(10, 0, 100);
	const int Accept = HOLHonorSources::ApplyDuel(Gauge, EHOLFaction::DawnOrder, EHOLHonorDuelEvent::Accepted, HonorFixtureValues());
	T.AssertEquals(5, Accept, "accepting gives the small gain");
	const int Win = HOLHonorSources::ApplyDuel(Gauge, EHOLFaction::DawnOrder, EHOLHonorDuelEvent::Won, HonorFixtureValues());
	T.AssertEquals(20, Win, "winning gives the big gain");
	T.AssertEquals(35, Gauge.Value, "10 + 5 + 20");
	const int Refuse = HOLHonorSources::ApplyDuel(Gauge, EHOLFaction::DawnOrder, EHOLHonorDuelEvent::Refused, HonorFixtureValues());
	T.AssertEquals(-2, Refuse, "refusing costs");
	T.AssertEquals(33, Gauge.Value, "35 - 2");
	T.AssertTrue(Accept < Win, "winning beats accepting");
}

// The refusal stops at the floor and reports what was really lost; the Legions lose nothing here (D76).
void Test_HonorDuelRefuseFloorAndFaction(FUnitTest& T)
{
	FHOLFactionResource Low = HOLFactionResource::Make(1, 0, 100);
	const int Lost = HOLHonorSources::ApplyDuel(Low, EHOLFaction::DawnOrder, EHOLHonorDuelEvent::Refused, HonorFixtureValues());
	T.AssertEquals(-1, Lost, "only 1 point left to lose");
	T.AssertEquals(0, Low.Value, "floor held");
	FHOLFactionResource Other = HOLFactionResource::Make(10, 0, 100);
	const int Legion = HOLHonorSources::ApplyDuel(Other, EHOLFaction::BlackLegions, EHOLHonorDuelEvent::Refused, HonorFixtureValues());
	T.AssertEquals(0, Legion, "the Legions lose no Honor by refusing");
	T.AssertEquals(10, Other.Value, "gauge untouched");
}

// The table is coherent only if win > accept > refusal loss >= 0 and the defend values are positive.
void Test_HonorValuesCoherence(FUnitTest& T)
{
	T.AssertTrue(HOLHonorSources::ValuesAreCoherent(HonorFixtureValues()), "the fixture table is coherent");
	FHOLHonorSourceValues Bad = HonorFixtureValues();
	Bad.DuelRefuseLoss = 5;
	T.AssertFalse(HOLHonorSources::ValuesAreCoherent(Bad), "refusal loss equal to the acceptance gain is refused (D76)");
	Bad = HonorFixtureValues();
	Bad.DuelWinGain = 5;
	T.AssertFalse(HOLHonorSources::ValuesAreCoherent(Bad), "winning equal to accepting is refused (D35)");
	Bad = HonorFixtureValues();
	Bad.DuelRefuseLoss = -1;
	T.AssertFalse(HOLHonorSources::ValuesAreCoherent(Bad), "negative loss is refused");
	Bad = HonorFixtureValues();
	Bad.DefendRadius = 0.f;
	T.AssertFalse(HOLHonorSources::ValuesAreCoherent(Bad), "a null defend radius is refused");
}
