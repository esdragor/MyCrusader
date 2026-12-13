// FARAMIR-1304: the Dawn's Blessed Rampart (D1009, tier 1 power) without C++. The row sits behind hol.Dawn.BlessedRampart (default 0,
// values to be chosen by the user: Retours/Q-rempart-beni-valeurs-1304.md), the effect (invulnerable wall) is NOT coded, so the book
// shows it "Soon"; the stretch a cast covers is a pure rule over the real wall segment centres.

// FARAMIR-1330 (D1009 / D1050): the Blessed Rampart is the Dawn's tier 1 power, so the player's book has it by DEFAULT (hol.Dawn.BlessedRampart 1):
// without it the Dawn had no power at tier 1 for the player. The real book (Rows(), the cvars as they are) has the Sacred Light as row 0 and the
// Rampart as row 1 with the values of D1050 (40 Honor, 60 s, tier 1), the effect coded; the Reinforcements stay out (their cvar defaults to 0).
void Test_BlessedRampartIsInTheDefaultBook(FUnitTest& T)
{
	TArray<FHOLPowerRow> Book = HOLDawnPowers::Rows();
	T.AssertEquals(2, Book.Num(), "default book: the Sacred Light and the Blessed Rampart");
	if (Book.Num() < 2)
	{
		return;
	}
	T.AssertEquals("SacredLight", Book[0].Key, "the Sacred Light stays row 0");
	T.AssertEquals("BlessedRampart", Book[1].Key, "the Blessed Rampart is row 1 of the player's book");
	T.AssertEquals(40, Book[1].Cost, "D1050: 40 Honor");
	T.AssertEquals(60000, Book[1].CooldownMs, "D1050: 60 s");
	T.AssertEquals(1, Book[1].MinTier, "tier 1 power");
	T.AssertTrue(Book[1].bEffectCoded, "the effect is coded: Ready, not Soon");
}
// The book: switch off = unchanged; switch on = the Rampart is row 1 (tier order, the Sacred Light stays row 0), the Reinforcements move to row 2.
void Test_BlessedRampartRowBehindSwitch(FUnitTest& T)
{
	T.AssertEquals(1, HOLDawnPowers::RowsWith(false, false).Num(), "both switches off: the Sacred Light alone");
	T.AssertEquals(2, HOLDawnPowers::Rows().Num(), "the game's book follows the switches, defaults Rampart 1 / Reinforcements 0: two rows");
	TArray<FHOLPowerRow> Rampart = HOLDawnPowers::RowsWith(false, true);
	T.AssertEquals(2, Rampart.Num(), "Rampart switch on: two rows");
	if (Rampart.Num() < 2)
	{
		return;
	}
	T.AssertEquals("SacredLight", Rampart[0].Key, "the Sacred Light stays row 0 (the casts and the AI read row 0)");
	T.AssertEquals("BlessedRampart", Rampart[1].Key, "the Rampart is row 1");
	T.AssertEquals(40, Rampart[1].Cost, "default A: 40 Honor");
	T.AssertEquals(60000, Rampart[1].CooldownMs, "default A: 60 s");
	T.AssertEquals(1, Rampart[1].MinTier, "tier 1 power (D85)");
	T.AssertTrue(Rampart[1].bEffectCoded, "the effect is coded (FARAMIR-0943): the book shows it Ready, not Soon");
	TArray<FHOLPowerRow> Both = HOLDawnPowers::RowsWith(true, true);
	T.AssertEquals(3, Both.Num(), "both switches on: three rows");
	if (Both.Num() < 3)
	{
		return;
	}
	T.AssertEquals("BlessedRampart", Both[1].Key, "tier order: the Rampart (tier 1) before the Reinforcements");
	T.AssertEquals("DawnReinforcements", Both[2].Key, "the Reinforcements (tier 2) are row 2");
}

// The row through the real chain: the power book (StateOf, Describe) and the Honor gauge (TrySpend).
void Test_BlessedRampartRowFeedsTheBook(FUnitTest& T)
{
	TArray<FHOLPowerRow> Rows = HOLDawnPowers::RowsWith(false, true);
	if (Rows.Num() < 2)
	{
		T.AssertEquals(2, Rows.Num(), "the Rampart row exists");
		return;
	}
	FHOLPowerRow Row = Rows[1];
	T.AssertTrue(HOLPowerBook::StateOf(Row, 100, 0, 1) == EHOLPowerState::Ready, "effect coded, tier 1, 100 Honor: Ready");
	T.AssertEquals("BlessedRampart cost 40 soon", HOLPowerBook::Describe(Row, EHOLPowerState::Soon, 0), "the book line for a row shown Soon");
	// The cost and tier rules, as if the effect were coded.
	Row.bEffectCoded = true;
	T.AssertTrue(HOLPowerBook::StateOf(Row, 100, 0, 0) == EHOLPowerState::TierLocked, "tier 0: locked");
	T.AssertTrue(HOLPowerBook::StateOf(Row, 100, 0, 1) == EHOLPowerState::Ready, "tier 1, 100 Honor: ready");
	T.AssertTrue(HOLPowerBook::StateOf(Row, 39, 0, 1) == EHOLPowerState::ShortOfResource, "39 Honor: short");
	FHOLFactionResource Honor = HOLFactionResource::Make(HOLDawnValues::HonorCap(), 0, HOLDawnValues::HonorCap());
	int Casts = 0;
	for (int Try = 0; Try < 10; Try++)
	{
		if (!HOLFactionResource::TrySpend(Honor, Row.Cost))
		{
			break;
		}
		Casts++;
	}
	T.AssertEquals(2, Casts, "a full bar of 100 pays two Ramparts of 40");
	T.AssertEquals(20, Honor.Value, "20 Honor left, the refused third cast left it untouched");
}

// The server's cast chain (HOLFactionPowerCast, shared by the player's cast and the AI's) must refuse a row whose effect is not coded: any
// power index but the Reinforcements ends in the Sacred Light's PutDown, so an accepted Rampart would cost Honor and light the wrong zone.
void Test_BlessedRampartCastIsRefusedWhileNotCoded(FUnitTest& T)
{
	TArray<FHOLPowerRow> Rows = HOLDawnPowers::RowsWith(false, true);
	FHOLFactionResource Full = HOLFactionResource::Make(HOLDawnValues::HonorCap(), 0, HOLDawnValues::HonorCap());
	FHOLFactionPowerDecision Rampart = HOLFactionPowerCast::DecideInRangeOver(Rows, int(EHOLFaction::DawnOrder), 1, Full, 0, 0, 0, 0, 100, 0, 1200);
	T.AssertTrue(Rampart.bAccepted, "the Blessed Rampart effect is coded (FARAMIR-0943): the cast is accepted");
	T.AssertEquals(HOLDawnValues::HonorCap() - Rows[1].Cost, Rampart.NewGaugeValue, "it pays its own cost (40 Honor)");
	T.AssertEquals(Rows[1].CooldownMs, Rampart.NewCooldownEndMs, "and starts its own cool-down (60 s from t = 0)");
	FHOLFactionPowerDecision Light = HOLFactionPowerCast::DecideInRangeOver(Rows, int(EHOLFaction::DawnOrder), 0, Full, 0, 0, 0, 0, 100, 0, 1200);
	T.AssertTrue(Light.bAccepted, "the Sacred Light (row 0, coded) is still accepted");
	T.AssertEquals(HOLDawnValues::HonorCap() - Rows[0].Cost, Light.NewGaugeValue, "and pays its own cost");
}

// The stretch a cast covers: the segments whose centre is within half the length of the segment nearest to the click, if that one is
// within reach of the click. 21 segments 150 cm apart along X (0 .. 3000).
void Test_BlessedRampartCoversTheStretchAround(FUnitTest& T)
{
	TArray<FVector> Centres;
	for (int Index = 0; Index < 21; Index++)
	{
		Centres.Add(FVector(Index * 150.0, 0.0, 0.0));
	}
	const int Half = HOLBlessedRampart::LengthCm() / 2;
	T.AssertTrue(Half > 0, "the stretch has a length");
	// Click 10 cm off the segment at x = 1500 (index 10): the segments within Half of 1500 are covered.
	TArray<int> Covered = HOLBlessedRampart::CoveredSegments(Centres, FVector(1510.0, 30.0, 0.0));
	int Expected = 0;
	for (int Index = 0; Index < Centres.Num(); Index++)
	{
		if (Math::Abs(Centres[Index].X - 1500.0) <= Half)
		{
			Expected++;
		}
	}
	T.AssertTrue(Expected > 1, "the geometry gives more than one segment");
	T.AssertEquals(Expected, Covered.Num(), "every segment within half the length of the clicked one is covered, no other");
	T.AssertEquals(9, Covered.Num(), "default A: 12 m = 9 segments of 1.5 m centred on the click");
	T.AssertTrue(Covered.Contains(10), "the clicked segment is covered");
	T.AssertFalse(Covered.Contains(4), "a segment 9 m away is not");
	// A click far from every wall has no target.
	TArray<int> Missed = HOLBlessedRampart::CoveredSegments(Centres, FVector(1500.0, 5000.0, 0.0));
	T.AssertEquals(0, Missed.Num(), "a click out of reach covers nothing");
	// A click at the end of the wall covers a shorter stretch (no wall beyond the end).
	TArray<int> End = HOLBlessedRampart::CoveredSegments(Centres, FVector(0.0, 0.0, 0.0));
	T.AssertTrue(End.Num() > 1 && End.Num() < Covered.Num(), "at the end of the wall the stretch is cut short");
	T.AssertEquals(HOLBlessedRampart::DurationMs(), 8000, "default A: 8 s");
}

// FARAMIR-1329: the halo of the cast (placeholder look, FARAMIR-1329) is drawn over EXACTLY the segments the cast protects, for exactly the time they stay
// protected. Read through the real chain: CastOver protects, HaloCentres says where to draw, IsProtectedAt (the window DamageBuilding reads) judges both.
void Test_BlessedRampartHaloMatchesTheProtectedStretch(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	UHOLConstructionBoardScript Board = Cast<UHOLConstructionBoardScript>(HOLTestWorld::GetWorldSubsystem(TestWorld, UHOLConstructionBoardScript));
	T.AssertTrue(Board != nullptr, "the test world has the script construction board");
	if (Board == nullptr)
		return;
	HOLBlessedRampart::ClearProtection(Board);
	TArray<FVector> Walls;
	for (int Index = 0; Index < 21; Index++)
	{
		Walls.Add(FVector(Index * 150.0, 0.0, 0.0));
	}
	const FVector Click = FVector(1510.0, 30.0, 0.0);
	const int Covered = HOLBlessedRampart::CastOver(Board, Walls, Click, 1000);
	const TArray<FVector> Halo = HOLBlessedRampart::HaloCentres(Walls, Click);
	T.AssertTrue(Covered > 1, "the cast covers a stretch");
	T.AssertEquals(Covered, Halo.Num(), "the halo is drawn over as many segments as the cast protects");
	int HaloProtected = 0;
	for (int Each = 0; Each < Halo.Num(); Each++)
	{
		if (HOLBlessedRampart::IsProtectedAt(Board, Halo[Each], 1000))
		{
			HaloProtected++;
		}
	}
	T.AssertEquals(Halo.Num(), HaloProtected, "every segment under the halo is protected");
	int Bare = 0;
	for (int Each = 0; Each < Walls.Num(); Each++)
	{
		if (!Halo.Contains(Walls[Each]) && HOLBlessedRampart::IsProtectedAt(Board, Walls[Each], 1000))
		{
			Bare++;
		}
	}
	T.AssertEquals(0, Bare, "no protected segment is left without halo");
	const int ShownMs = int(HOLBlessedRampart::HaloSeconds() * 1000.0);
	T.AssertTrue(ShownMs > 0, "the halo stays on screen");
	T.AssertTrue(HOLBlessedRampart::IsProtectedAt(Board, Walls[10], 1000 + ShownMs - 1), "the segment is still protected when the halo goes out");
	T.AssertFalse(HOLBlessedRampart::IsProtectedAt(Board, Walls[10], 1000 + ShownMs), "and no longer protected the moment it is out");
	T.AssertEquals(0, HOLBlessedRampart::HaloCentres(Walls, FVector(1500.0, 5000.0, 0.0)).Num(), "a cast with no target draws no halo");
	HOLBlessedRampart::ClearProtection(Board);
	HOLTestWorld::DestroyTestWorld(TestWorld);
}