// The Dawn's Sacred Light from a full Honor bar (D859, step 1b; HOLDawnPowers.as): the number of casts is CALCULATED by the real
// chain (HOLFactionResource::Make / TrySpend, HOLPowerBook::StateOf, HOLGroundAbility::CooldownEndMs), never copied.

// Full bar (the cap of the source): each cast spends the row's cost while the book says Ready, a fifth cast is refused.
void Test_SacredLightFromFullBar(FUnitTest& T)
{
	TArray<FHOLPowerRow> Rows = HOLDawnPowers::Rows();
	T.AssertEquals(2, Rows.Num(), "two powers in the Dawn's book: the Sacred Light and the Blessed Rampart (D1009)");
	FHOLPowerRow Row = Rows[0];
	T.AssertEquals("SacredLight", Row.Key, "the power is the Sacred Light");
	// The book shows it greyed while its effect is not coded; the cost rule is tested as if it were.
	Row.bEffectCoded = true;

	FHOLFactionResource Honor = HOLFactionResource::Make(HOLDawnValues::HonorCap(), 0, HOLDawnValues::HonorCap());
	int Casts = 0;
	// Bounded loop: a power that costs nothing must not hang the test.
	for (int Try = 0; Try < 10; Try++)
	{
		if (HOLPowerBook::StateOf(Row, Honor.Value, 0, 0) != EHOLPowerState::Ready)
		{
			break;
		}
		if (!HOLFactionResource::TrySpend(Honor, Row.Cost))
		{
			break;
		}
		Casts++;
	}
	T.AssertEquals(4, Casts, "a full bar of 100 pays four Sacred Lights of 25");
	T.AssertFalse(HOLFactionResource::TrySpend(Honor, Row.Cost), "the fifth cast is refused");
	T.AssertEquals(0, Honor.Value, "the bar is empty, the refused cast left it untouched");
	T.AssertTrue(HOLPowerBook::StateOf(Row, Honor.Value, 0, 0) == EHOLPowerState::ShortOfResource, "the book says short of Honor");
}

// Right after a cast the book says Cooling for the row's cool-down (20 s): usable again at cast + 20 s.
void Test_SacredLightCooldown(FUnitTest& T)
{
	FHOLPowerRow Row = HOLDawnPowers::Rows()[0];
	Row.bEffectCoded = true;
	const int CooldownEnd = HOLGroundAbility::CooldownEndMs(5000, Row.CooldownMs);
	T.AssertEquals(25000, CooldownEnd, "cast at 5 s: usable again at 25 s");
	T.AssertTrue(HOLPowerBook::StateOf(Row, 100, CooldownEnd - 6000, 0) == EHOLPowerState::Cooling, "at 6 s the book says Cooling");
	T.AssertTrue(HOLPowerBook::StateOf(Row, 100, 0, 0) == EHOLPowerState::Ready, "at the end of the cool-down it is Ready");
}

// D890: the Sacred Light has its OWN range of 1200 cm (12 m) in its row of the Dawn's table; the Seal keeps the 800 cm of the LightSeal
// row of the unit ability table. The cast rule (HOLFactionPowerCast::Decide) reads the row: 1100 and 1200 cm accepted, 1300 refused.
void Test_SacredLightRangeIs1200(FUnitTest& T)
{
	T.AssertEquals(1200, HOLDawnPowers::SacredLightRangeCm(), "the Sacred Light has its own range of 12 m");
	FHOLFactionResource Full = HOLFactionResource::Make(HOLDawnValues::HonorCap(), 0, HOLDawnValues::HonorCap());
	FHOLFactionPowerDecision Near = HOLFactionPowerCast::Decide(int(EHOLFaction::DawnOrder), 0, Full, 0, 0, 0, 0, 1100, 0);
	T.AssertTrue(Near.bAccepted, "a cast 11 m from the origin is accepted");
	FHOLFactionPowerDecision Edge = HOLFactionPowerCast::Decide(int(EHOLFaction::DawnOrder), 0, Full, 0, 0, 0, 0, 1200, 0);
	T.AssertTrue(Edge.bAccepted, "a cast exactly 12 m from the origin is accepted");
	FHOLFactionPowerDecision Far = HOLFactionPowerCast::Decide(int(EHOLFaction::DawnOrder), 0, Full, 0, 0, 0, 0, 1300, 0);
	T.AssertFalse(Far.bAccepted, "a cast 13 m from the origin is refused");
	T.AssertEquals(HOLFactionPowerCast::RefusalOutOfRange(), Far.Refusal, "the reason is the range");
	T.AssertEquals(800, int(HOLFactionPowerCast::SealRangeCm()), "the Seal keeps its own 800 cm");
}

// FARAMIR-1435b: the Dawn's Reinforcements row sits behind hol.Dawn.Reinforcements (default 0): the book has the Sacred Light alone
// without it, and the Reinforcements as a second row with it (default A of Q-aube-renforts-valeurs-0932e: 60 Honor, 120 s, tier 2,
// effect not coded yet so the book shows it "Soon").
void Test_DawnReinforcementsRowBehindSwitch(FUnitTest& T)
{
	T.AssertEquals(1, HOLDawnPowers::RowsWith(false).Num(), "switch off: the Sacred Light alone");
	T.AssertEquals(2, HOLDawnPowers::Rows().Num(), "the game's book follows the switches, defaults Rampart 1 / Reinforcements 0: two rows (Sacred Light, Blessed Rampart)");
	TArray<FHOLPowerRow> On = HOLDawnPowers::RowsWith(true);
	T.AssertEquals(2, On.Num(), "switch on: two rows");
	if (On.Num() < 2)
	{
		return;
	}
	T.AssertEquals("SacredLight", On[0].Key, "the Sacred Light stays row 0 (the casts and the AI read row 0)");
	T.AssertEquals("DawnReinforcements", On[1].Key, "the Reinforcements are row 1");
	T.AssertEquals(60, On[1].Cost, "default A: 60 Honor");
	T.AssertEquals(120000, On[1].CooldownMs, "default A: 120 s");
	T.AssertEquals(2, On[1].MinTier, "default A: tier 2 power");
	T.AssertTrue(On[1].bEffectCoded, "the effect is coded (FARAMIR-1435d): the book shows it Ready");
}

// The row goes through the real chain: the order rule (HOLDawnReinforcements::CanCall over the power book) and the Honor gauge.
void Test_DawnReinforcementsRowFeedsTheOrderRule(FUnitTest& T)
{
	TArray<FHOLPowerRow> On = HOLDawnPowers::RowsWith(true);
	if (On.Num() < 2)
	{
		T.AssertEquals(2, On.Num(), "the Reinforcements row exists");
		return;
	}
	FHOLPowerRow Row = On[1];
	Row.bEffectCoded = false;
	T.AssertTrue(HOLDawnReinforcements::CanCall(Row, 100, 0, 2, 0, 50, 4) == EHOLReinforceResult::Soon, "effect not coded: Soon");
	Row.bEffectCoded = true;
	T.AssertTrue(HOLDawnReinforcements::CanCall(Row, 100, 0, 2, 0, 50, 4) == EHOLReinforceResult::Called, "tier 2, 100 Honor, room: called");
	T.AssertTrue(HOLDawnReinforcements::CanCall(Row, 100, 0, 1, 0, 50, 4) == EHOLReinforceResult::TierLocked, "tier 1: locked");
	T.AssertTrue(HOLDawnReinforcements::CanCall(Row, 59, 0, 2, 0, 50, 4) == EHOLReinforceResult::ShortOfHonor, "59 Honor: short");
	T.AssertTrue(HOLDawnReinforcements::CanCall(Row, 100, 5000, 2, 0, 50, 4) == EHOLReinforceResult::Cooling, "cooling");
	FHOLFactionResource Honor = HOLFactionResource::Make(HOLDawnValues::HonorCap(), 0, HOLDawnValues::HonorCap());
	T.AssertTrue(HOLFactionResource::TrySpend(Honor, Row.Cost), "the gauge pays the row's cost");
	T.AssertEquals(HOLDawnValues::HonorCap() - Row.Cost, Honor.Value, "the bar lost exactly the row's cost");
}
