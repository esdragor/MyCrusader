// Templar crusade composition (ELROND-1304, GDD 13.7 D90 / D133 / D330 / D893): the crusaders are one contingent per commandery chosen plus the armed
// pilgrims, not the Temple Sergeant alone. Every test goes through the real chain: chosen options -> CountCommanderies -> ComposeCall (the size of the
// call, citadels included) -> HOLCrusadeContingents::Compose; the numbers asserted are the ones the chain computes, none is copied from a constant.

// The troops of a call for these chosen options (a standing-citadel bonus makes the call bigger, the total must follow it).
int ContingentsCallTroops(int Tier1Option, int Tier2Option, int Tier3Option, int Citadels)
{
	FHOLCrusadeBonusInputs Inputs;
	Inputs.Commanderies = HOLCrusadeCounts::CountCommanderies(Tier1Option, Tier2Option, Tier3Option);
	Inputs.Tier = HOLCrusadeCounts::CountTier(Tier1Option, Tier2Option, Tier3Option);
	Inputs.Citadels = Citadels;
	const FHOLCrusadeSize Size = HOLCrusadeBonuses::ComposeCall(Inputs);
	return Size.Troops;
}

// EFFECT: without a lane (tier 0) the crusaders are the armed pilgrims alone, the whole call.
void Test_NoLaneTheCrusadersAreArmedPilgrimsAlone(FUnitTest& T)
{
	const int Troops = ContingentsCallTroops(-1, -1, -1, 0);
	const TArray<FHOLCrusadeContingent> List = HOLCrusadeContingents::Compose(-1, -1, -1, Troops);
	const int Pilgrims = HOLCrusadeContingents::CountOf(List, HOLCrusadeContingents::ArmedPilgrimType());
	const int Total = HOLCrusadeContingents::TotalOf(List);
	T.AssertTrue(Troops > 0, "the call has troops");
	T.AssertEquals(Troops, Pilgrims, "all of them are armed pilgrims");
	T.AssertEquals(Troops, Total, "the total is the size of the call");
	const int Sergeants = HOLCrusadeContingents::CountOf(List, n"TempleSergeant");
	T.AssertEquals(0, Sergeants, "no Temple Sergeant without the Iron lane");
}

// EFFECT: tier 1 Iron / Faith / Stone adds ITS unit next to the armed pilgrims (Temple Sergeant, Infirmary Brother, Pavise Crossbowman), and only that one.
void Test_EachTier1LaneAddsItsOwnUnitNextToThePilgrims(FUnitTest& T)
{
	TArray<FName> LaneUnits;
	LaneUnits.Add(n"TempleSergeant");
	LaneUnits.Add(n"InfirmaryBrother");
	LaneUnits.Add(n"PaviseCrossbowman");
	for (int Lane = 0; Lane < 3; Lane++)
	{
		const int Troops = ContingentsCallTroops(Lane, -1, -1, 0);
		const TArray<FHOLCrusadeContingent> List = HOLCrusadeContingents::Compose(Lane, -1, -1, Troops);
		const int Pilgrims = HOLCrusadeContingents::CountOf(List, HOLCrusadeContingents::ArmedPilgrimType());
		const int Own = HOLCrusadeContingents::CountOf(List, LaneUnits[Lane]);
		const int Total = HOLCrusadeContingents::TotalOf(List);
		T.AssertTrue(Pilgrims > 0, "the armed pilgrims stay in the column (per lane)");
		T.AssertTrue(Own > 0, "the lane's own unit joins the column (per lane)");
		T.AssertEquals(Troops, Total, "the total is the size of the call (per lane)");
		for (int Other = 0; Other < 3; Other++)
		{
			if (Other == Lane)
				continue;
			const int Foreign = HOLCrusadeContingents::CountOf(List, LaneUnits[Other]);
			T.AssertEquals(0, Foreign, "a lane not chosen adds nothing (per lane)");
		}
	}
}

// EFFECT: the total never moves with the composition, with a bonus from standing citadels, an odd size, or tiers 2 and 3 chosen (their unit does not
// exist yet: they add no type of their own, their share does not vanish).
void Test_TheTotalOfTheCallDoesNotChangeWithTheComposition(FUnitTest& T)
{
	const int Bigger = ContingentsCallTroops(1, -1, -1, 3);
	const TArray<FHOLCrusadeContingent> WithCitadels = HOLCrusadeContingents::Compose(1, -1, -1, Bigger);
	const int TotalWithCitadels = HOLCrusadeContingents::TotalOf(WithCitadels);
	T.AssertEquals(Bigger, TotalWithCitadels, "citadels make the call bigger and the column follows");
	const TArray<FHOLCrusadeContingent> Odd = HOLCrusadeContingents::Compose(0, -1, -1, 13);
	const int TotalOdd = HOLCrusadeContingents::TotalOf(Odd);
	T.AssertEquals(13, TotalOdd, "an odd size loses no crusader");
	const int Late = ContingentsCallTroops(0, 1, 2, 0);
	const TArray<FHOLCrusadeContingent> Full = HOLCrusadeContingents::Compose(0, 1, 2, Late);
	const int TotalFull = HOLCrusadeContingents::TotalOf(Full);
	const int FullSergeants = HOLCrusadeContingents::CountOf(Full, n"TempleSergeant");
	T.AssertEquals(Late, TotalFull, "tiers 2 and 3 chosen: the total is still the size of the call");
	T.AssertTrue(FullSergeants > 0, "the tier 1 contingent is still there");
	for (int Index = 0; Index < Full.Num(); Index++)
		T.AssertTrue(Full[Index].Count > 0, "no empty contingent in the list");
}
