// Dawn Honor source A5e (hold a neutral relay under enemy pressure), HOLHonorSources.as on the gauge of HOLFactionResourceRules.as
// and on the relay state of HOLRelayRules.as. The relay is driven by the real HOLRelay::StepWith; fixture numbers only: no game value
// is asserted (the duration and the gain are parameters of FHOLHonorSourceValues, not decided, D345).

FHOLHonorSourceValues HonorHoldFixtureValues()
{
	FHOLHonorSourceValues Values;
	Values.DefendRadius = 1500.f;
	Values.DefendGain = 3;
	Values.DuelAcceptGain = 5;
	Values.DuelWinGain = 20;
	Values.DuelRefuseLoss = 2;
	Values.HoldPressureSteps = 20;
	Values.HoldGain = 4;
	return Values;
}

// Teams of the four slots: slot 0 (the Dawn) is alone in its team; the enemy is slot 1.
TArray<int> HonorHoldTeams()
{
	TArray<int> Teams;
	Teams.Add(0);
	Teams.Add(1);
	Teams.Add(2);
	Teams.Add(3);
	return Teams;
}

TArray<int> HonorHoldUnits(int Dawn, int Enemy)
{
	TArray<int> Units;
	Units.Add(Dawn);
	Units.Add(Enemy);
	Units.Add(0);
	Units.Add(0);
	return Units;
}

HOLRelay::FHOLRelayState HonorHoldOwnedBy(int Owner)
{
	HOLRelay::FHOLRelayState Relay;
	Relay.Owner = Owner;
	return Relay;
}

// One step of the real chain: the relay moves by its own rule, then the Honor rule reads the new state. Returns the Honor added.
int HonorHoldStep(FHOLFactionResource& Gauge, HOLRelay::FHOLRelayState& Relay, FHOLHonorHoldMemory& Memory, int DawnUnits, int EnemyUnits, int CaptureSteps = 1000)
{
	const TArray<int> Teams = HonorHoldTeams();
	const TArray<int> Units = HonorHoldUnits(DawnUnits, EnemyUnits);
	Relay = HOLRelay::StepWith(Relay, Units, Teams, CaptureSteps, 2);
	return HOLHonorSources::ApplyHoldPoint(Gauge, EHOLFaction::DawnOrder, 0, Relay, Units, Teams, Memory, HonorHoldFixtureValues());
}

// A relay held under pressure pays once the duration is reached, not before, and then starts counting again.
void Test_HonorHoldPaysAfterThePressureDuration(FUnitTest& T)
{
	FHOLFactionResource Gauge = HOLFactionResource::Make(10, 0, 100);
	HOLRelay::FHOLRelayState Relay = HonorHoldOwnedBy(0);
	FHOLHonorHoldMemory Memory;
	int Total = 0;
	for (int Step = 0; Step < 19; Step++)
	{
		Total += HonorHoldStep(Gauge, Relay, Memory, 2, 3);
	}
	T.AssertEquals(0, Total, "19 pressure steps of 20: nothing yet");
	T.AssertEquals(10, Gauge.Value, "the gauge did not move");
	const int Last = HonorHoldStep(Gauge, Relay, Memory, 2, 3);
	T.AssertEquals(4, Last, "the 20th pressure step pays the hold gain");
	T.AssertEquals(14, Gauge.Value, "10 + 4");
	T.AssertEquals(0, Memory.PressureSteps, "the count starts again");
	T.AssertEquals(0, Relay.Owner, "the Dawn still owns the relay (its units froze the enemy count)");
	for (int Step = 0; Step < 20; Step++)
	{
		Total += HonorHoldStep(Gauge, Relay, Memory, 2, 3);
	}
	T.AssertEquals(4, Total, "20 more pressure steps pay once more");
	T.AssertEquals(18, Gauge.Value, "14 + 4");
}

// No enemy in the zone: nothing is earned, and the pressure already counted is kept (it is paused, not erased).
void Test_HonorHoldNeedsEnemyPressureAndKeepsTheCount(FUnitTest& T)
{
	FHOLFactionResource Gauge = HOLFactionResource::Make(10, 0, 100);
	HOLRelay::FHOLRelayState Relay = HonorHoldOwnedBy(0);
	FHOLHonorHoldMemory Memory;
	int Total = 0;
	for (int Step = 0; Step < 200; Step++)
	{
		Total += HonorHoldStep(Gauge, Relay, Memory, 2, 0);
	}
	T.AssertEquals(0, Total, "a calm relay pays nothing, however long");
	for (int Step = 0; Step < 10; Step++)
	{
		Total += HonorHoldStep(Gauge, Relay, Memory, 2, 3);
	}
	T.AssertEquals(10, Memory.PressureSteps, "10 pressure steps counted");
	for (int Step = 0; Step < 50; Step++)
	{
		Total += HonorHoldStep(Gauge, Relay, Memory, 2, 0);
	}
	T.AssertEquals(10, Memory.PressureSteps, "calm steps keep the count");
	for (int Step = 0; Step < 10; Step++)
	{
		Total += HonorHoldStep(Gauge, Relay, Memory, 2, 3);
	}
	T.AssertEquals(4, Total, "10 + 10 pressure steps pay once");
}

// The enemy alone takes the relay: the Dawn is no longer the owner, nothing is earned and the count is erased.
void Test_HonorHoldLostRelayPaysNothingAndResets(FUnitTest& T)
{
	FHOLFactionResource Gauge = HOLFactionResource::Make(10, 0, 100);
	HOLRelay::FHOLRelayState Relay = HonorHoldOwnedBy(0);
	FHOLHonorHoldMemory Memory;
	int Total = 0;
	for (int Step = 0; Step < 4; Step++)
	{
		Total += HonorHoldStep(Gauge, Relay, Memory, 0, 3, 5);
	}
	T.AssertEquals(0, Relay.Owner, "4 steps of a 5-step capture: still the Dawn's");
	T.AssertEquals(4, Memory.PressureSteps, "4 pressure steps counted");
	Total += HonorHoldStep(Gauge, Relay, Memory, 0, 3, 5);
	T.AssertEquals(1, Relay.Owner, "the enemy took the relay");
	T.AssertEquals(0, Total, "nothing earned");
	T.AssertEquals(10, Gauge.Value, "the gauge did not move");
	T.AssertEquals(0, Memory.PressureSteps, "the count is erased with the relay");
}

// Only the Dawn has a gauge; the cap holds (the surplus is lost); a null duration or a null gain switches the source off.
void Test_HonorHoldOnlyForDawnCappedAndSwitchable(FUnitTest& T)
{
	TArray<int> Teams = HonorHoldTeams();
	TArray<int> Units = HonorHoldUnits(2, 3);
	HOLRelay::FHOLRelayState Relay = HonorHoldOwnedBy(0);
	FHOLFactionResource LegionGauge = HOLFactionResource::Make(10, 0, 100);
	FHOLHonorHoldMemory LegionMemory;
	int Legion = 0;
	for (int Step = 0; Step < 40; Step++)
	{
		Legion += HOLHonorSources::ApplyHoldPoint(LegionGauge, EHOLFaction::BlackLegions, 0, Relay, Units, Teams, LegionMemory, HonorHoldFixtureValues());
	}
	T.AssertEquals(0, Legion, "the Legions never gain Honor");
	FHOLFactionResource NearCap = HOLFactionResource::Make(98, 0, 100);
	FHOLHonorHoldMemory CapMemory;
	int Capped = 0;
	for (int Step = 0; Step < 20; Step++)
	{
		Capped += HOLHonorSources::ApplyHoldPoint(NearCap, EHOLFaction::DawnOrder, 0, Relay, Units, Teams, CapMemory, HonorHoldFixtureValues());
	}
	T.AssertEquals(2, Capped, "only the room below the cap is added");
	T.AssertEquals(100, NearCap.Value, "the gauge stops at the cap");
	FHOLHonorSourceValues Off = HonorHoldFixtureValues();
	Off.HoldGain = 0;
	FHOLFactionResource OffGauge = HOLFactionResource::Make(10, 0, 100);
	FHOLHonorHoldMemory OffMemory;
	int OffTotal = 0;
	for (int Step = 0; Step < 40; Step++)
	{
		OffTotal += HOLHonorSources::ApplyHoldPoint(OffGauge, EHOLFaction::DawnOrder, 0, Relay, Units, Teams, OffMemory, Off);
	}
	T.AssertEquals(0, OffTotal, "a null gain is a source switched off");
	Off.HoldGain = 4;
	Off.HoldPressureSteps = 0;
	for (int Step = 0; Step < 40; Step++)
	{
		OffTotal += HOLHonorSources::ApplyHoldPoint(OffGauge, EHOLFaction::DawnOrder, 0, Relay, Units, Teams, OffMemory, Off);
	}
	T.AssertEquals(0, OffTotal, "a null duration is a source switched off");
}

// A negative hold value is incoherent.
void Test_HonorHoldValuesAreCoherentRefuseNegative(FUnitTest& T)
{
	FHOLHonorSourceValues Values = HonorHoldFixtureValues();
	T.AssertTrue(HOLHonorSources::ValuesAreCoherent(Values), "the fixture is coherent");
	Values.HoldGain = -1;
	T.AssertFalse(HOLHonorSources::ValuesAreCoherent(Values), "a negative gain is refused");
	Values = HonorHoldFixtureValues();
	Values.HoldPressureSteps = -1;
	T.AssertFalse(HOLHonorSources::ValuesAreCoherent(Values), "a negative duration is refused");
}
