// The Dawn's "Renforts de l'Aube" (HOLDawnReinforcements.as, D689, D391) through the real chain (HOLFactionResource, HOLPowerBook::StateOf).
// Fixture numbers (the game's cost, cool-down and squad size are not decided: Retours/Q-aube-renforts-valeurs-0932e.md).

FHOLPowerRow ReinforcementsRowForTest()
{
	FHOLPowerRow Row;
	Row.Key = "DawnReinforcements";
	Row.Cost = 40;
	Row.CooldownMs = 30000;
	Row.MinTier = 2;
	Row.bEffectCoded = true;
	return Row;
}

// The whole squad does not fit: the order is refused, the Honor is NOT spent and the population does not move.
void Test_ReinforcementsRefusedWhenWholeSquadDoesNotFit(FUnitTest& T)
{
	const FHOLPowerRow Row = ReinforcementsRowForTest();
	FHOLFactionResource Honor = HOLFactionResource::Make(100, 0, 100);
	const int Squad = HOLDawnReinforcements::SquadPopulation(5, 2);
	T.AssertEquals(10, Squad, "5 Knights of 2 population take 10");
	// 41 of 50: 9 places are free, the squad needs 10.
	const EHOLReinforceResult Result = HOLDawnReinforcements::Call(Row, Honor, 0, 2, 41, 50, Squad);
	T.AssertTrue(Result == EHOLReinforceResult::PopulationFull, "9 places for a squad of 10: refused");
	T.AssertEquals(100, Honor.Value, "a refused order costs no Honor");
}

// Exactly enough room: the order is accepted, the Honor cost is spent, the squad then arrives and fills the population.
void Test_ReinforcementsFitExactlyAreCalledAndArrive(FUnitTest& T)
{
	const FHOLPowerRow Row = ReinforcementsRowForTest();
	FHOLFactionResource Honor = HOLFactionResource::Make(100, 0, 100);
	const int Squad = HOLDawnReinforcements::SquadPopulation(5, 2);
	int Population = 40;
	const EHOLReinforceResult Result = HOLDawnReinforcements::Call(Row, Honor, 0, 2, Population, 50, Squad);
	T.AssertTrue(Result == EHOLReinforceResult::Called, "10 places for a squad of 10: accepted");
	T.AssertEquals(60, Honor.Value, "the Honor cost is spent at the order");
	const EHOLReinforceResult Arrival = HOLDawnReinforcements::Arrive(Population, 50, Squad);
	T.AssertTrue(Arrival == EHOLReinforceResult::Called, "the squad arrives");
	T.AssertEquals(50, Population, "the squad counts in the population");
}

// No partial squad (D689): when the room has gone by the arrival, nobody arrives and the population is unchanged.
void Test_ReinforcementsNeverArriveInPart(FUnitTest& T)
{
	const int Squad = HOLDawnReinforcements::SquadPopulation(5, 2);
	int Population = 43;
	const EHOLReinforceResult Arrival = HOLDawnReinforcements::Arrive(Population, 50, Squad);
	T.AssertTrue(Arrival == EHOLReinforceResult::PopulationFull, "7 places for a squad of 10: it does not arrive");
	T.AssertEquals(43, Population, "no Knight is added in part");
}

// The power book's refusals come before the population's, and none of them spends Honor.
void Test_ReinforcementsBookRefusalsComeFirst(FUnitTest& T)
{
	const FHOLPowerRow Row = ReinforcementsRowForTest();
	FHOLFactionResource Poor = HOLFactionResource::Make(39, 0, 100);
	const EHOLReinforceResult Short = HOLDawnReinforcements::Call(Row, Poor, 0, 2, 50, 50, 10);
	T.AssertTrue(Short == EHOLReinforceResult::ShortOfHonor, "39 Honor for a cost of 40, population full too: Honor first");
	T.AssertEquals(39, Poor.Value, "nothing spent");
	FHOLFactionResource Rich = HOLFactionResource::Make(100, 0, 100);
	const EHOLReinforceResult Early = HOLDawnReinforcements::Call(Row, Rich, 0, 1, 0, 50, 10);
	T.AssertTrue(Early == EHOLReinforceResult::TierLocked, "tier 1 before the tier 2 power");
	const EHOLReinforceResult Cooling = HOLDawnReinforcements::Call(Row, Rich, 5000, 2, 0, 50, 10);
	T.AssertTrue(Cooling == EHOLReinforceResult::Cooling, "the cool-down is respected");
	T.AssertEquals(100, Rich.Value, "no refusal spent Honor");
	FHOLPowerRow NotCoded = Row;
	NotCoded.bEffectCoded = false;
	const EHOLReinforceResult Soon = HOLDawnReinforcements::CanCall(NotCoded, 100, 0, 2, 0, 50, 10);
	T.AssertTrue(Soon == EHOLReinforceResult::Soon, "a power without a coded effect stays Soon");
}

// The arrival is announced ~5 s ahead (D689) and "Renforts aguerris" adds one Knight, which can turn a fitting call into a refusal.
void Test_ReinforcementsAnnounceAndVeteranSquad(FUnitTest& T)
{
	const float Arrival = HOLDawnReinforcements::ArrivalTime(10.0f);
	T.AssertTrue(Math::Abs(Arrival - 15.0f) < 0.01f, "announced at 10 s, the squad appears at 15 s");
	const FHOLPowerRow Row = ReinforcementsRowForTest();
	const int PlainSize = HOLDawnReinforcements::SquadSizeOf(4, false);
	const int VeteranSize = HOLDawnReinforcements::SquadSizeOf(4, true);
	T.AssertEquals(4, PlainSize, "no talent: the base squad");
	T.AssertEquals(5, VeteranSize, "Renforts aguerris: +1 Knight");
	// 42 of 50 with 2 population per Knight: 8 places, the plain squad (8) fits, the veteran squad (10) does not.
	const EHOLReinforceResult Plain = HOLDawnReinforcements::CanCall(Row, 100, 0, 2, 42, 50, HOLDawnReinforcements::SquadPopulation(PlainSize, 2));
	T.AssertTrue(Plain == EHOLReinforceResult::Called, "the plain squad fits");
	const EHOLReinforceResult Veteran = HOLDawnReinforcements::CanCall(Row, 100, 0, 2, 42, 50, HOLDawnReinforcements::SquadPopulation(VeteranSize, 2));
	T.AssertTrue(Veteran == EHOLReinforceResult::PopulationFull, "the veteran squad needs 2 more places");
}

// FARAMIR-1036 (L24): the client read of the light column. An accepted call writes the arrival time and the centre into the slot's replicated mirror
// (indices 8, 9, 10); a client reads them back to draw the column. The expected arrival is CALCULATED from the announce time, the centre is the call's own.
// RED on the first commit (NoteCall and ColumnStanding are stubs).
void Test_ReinforcementsMirror(FUnitTest& T)
{
	const int Now = 200000;
	const int Slot = 1;
	const int AnnounceMs = int(HOLDawnReinforcements::AnnounceSeconds() * 1000.0f);
	T.AssertTrue(HOLDawnReinforcements::MirrorArriveIndex() > 7, "the indices come after the Knight's challenge mirror (5, 6, 7)");
	T.AssertTrue(HOLDawnReinforcements::MirrorCentreXIndex() != HOLDawnReinforcements::MirrorCentreYIndex(), "the indices differ");

	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "a test world is created");
	if (TestWorld == nullptr)
		return;
	AHOLGameState State = HOLTestWorld::SpawnGameState(TestWorld, 0, 0);
	T.AssertTrue(State != nullptr, "game state");
	if (State != nullptr)
	{
		T.AssertEquals(0, State.GetPowerCooldownEndMs(Slot, HOLDawnReinforcements::MirrorArriveIndex()), "a call never made: no column");
		HOLDawnReinforcements::NoteCall(State, Slot, 123400, -56700, Now + AnnounceMs);
		const int ArriveEnd = State.GetPowerCooldownEndMs(Slot, HOLDawnReinforcements::MirrorArriveIndex());
		T.AssertEquals(Now + AnnounceMs, ArriveEnd, "the arrival is the call plus the announce time");
		T.AssertEquals(123400, State.GetPowerCooldownEndMs(Slot, HOLDawnReinforcements::MirrorCentreXIndex()), "the centre X is the call's");
		T.AssertEquals(-56700, State.GetPowerCooldownEndMs(Slot, HOLDawnReinforcements::MirrorCentreYIndex()), "the centre Y is the call's");
		T.AssertEquals(0, State.GetPowerCooldownEndMs(0, HOLDawnReinforcements::MirrorArriveIndex()), "another slot is untouched");
		T.AssertEquals(0, State.GetPowerCooldownEndMs(Slot, 0), "the Seal of Light's index is untouched");
		T.AssertEquals(0, State.GetPowerCooldownEndMs(Slot, 7), "the Knight's challenge index is untouched");

		T.AssertTrue(HOLDawnReinforcements::ColumnStanding(ArriveEnd, Now), "the column stands at the call");
		T.AssertTrue(HOLDawnReinforcements::ColumnStanding(ArriveEnd, ArriveEnd - 1), "the column stands until the last millisecond");
		T.AssertFalse(HOLDawnReinforcements::ColumnStanding(ArriveEnd, ArriveEnd), "the column is gone when the squad arrives");
		T.AssertFalse(HOLDawnReinforcements::ColumnStanding(0, Now), "never called: no column");
	}
	HOLTestWorld::DestroyTestWorld(TestWorld);
}
