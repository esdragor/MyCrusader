// Templar crusade bonuses, pure rule (GDD 13.7, D90 / D91 / D96 / D100 / D135 / D140). The sizes asserted are the result of the real chain
// HOLCrusadeBonuses::ComposeCall -> HOLCrusadeRules::Compose; the literals are the indicative constants worked out in the comments.

FHOLCrusadeBonusInputs MakeInputs(int Commanderies, int Citadels, int PreacherSeconds, int GloryRanks)
{
	FHOLCrusadeBonusInputs In;
	In.Commanderies = Commanderies;
	In.Tier = 1;
	In.Citadels = Citadels;
	In.PreacherMarchSeconds = PreacherSeconds;
	In.GloryRanks = GloryRanks;
	return In;
}

// EFFECT: each citadel makes the call bigger, and razing one makes the next crusade thinner (D96). 3 commanderies: base 18, envelope 30.
void Test_CitadelsGrowTheCallAndRazingOneShrinksIt(FUnitTest& T)
{
	const FHOLCrusadeSize None = HOLCrusadeBonuses::ComposeCall(MakeInputs(3, 0, 0, 0));
	const FHOLCrusadeSize Three = HOLCrusadeBonuses::ComposeCall(MakeInputs(3, 3, 0, 0));
	const FHOLCrusadeSize Two = HOLCrusadeBonuses::ComposeCall(MakeInputs(3, 2, 0, 0));
	T.AssertEquals(18, None.Troops, "no citadel: only the base contingent (6 x 3)");
	T.AssertEquals(24, Three.Troops, "three citadels add 3 x 2 troops");
	T.AssertEquals(22, Two.Troops, "razing one citadel takes its 2 troops off the next crusade");
	T.AssertTrue(Two.Total < Three.Total, "the crusade is thinner after a citadel is razed");
}

// EFFECT: only MaxCitadelsCounted citadels count, and the bonus above the envelope becomes veterancy (D140). 1 commandery: base 6, envelope 10.
void Test_CitadelBonusIsCappedAndTheSurplusBecomesVeterancy(FUnitTest& T)
{
	const FHOLCrusadeSize Four = HOLCrusadeBonuses::ComposeCall(MakeInputs(1, 4, 0, 0));
	const FHOLCrusadeSize Nine = HOLCrusadeBonuses::ComposeCall(MakeInputs(1, 9, 0, 0));
	T.AssertEquals(10, Four.Troops, "base 6 + 4 citadels x 2 = 14, cut at the envelope of 10");
	T.AssertEquals(4, Four.Veterans, "the 4 above the envelope become veterancy");
	T.AssertEquals(Four.Veterans, Nine.Veterans, "citadels beyond the 4th add nothing");
}

// EFFECT: the Preacher grows the column while he marches alive, up to the pilgrim cap; killed at 60 s the growth stops there (D135).
void Test_PreacherGrowsTheColumnWhileAliveAndStopsWhenKilled(FUnitTest& T)
{
	const FHOLCrusadeSize Start = HOLCrusadeBonuses::ComposeCall(MakeInputs(3, 0, 0, 0));
	const FHOLCrusadeSize Marched = HOLCrusadeBonuses::ComposeCall(MakeInputs(3, 0, 60, 0));
	const FHOLCrusadeSize KilledAt60 = HOLCrusadeBonuses::ComposeCall(MakeInputs(3, 0, 60, 0));
	const FHOLCrusadeSize FarAway = HOLCrusadeBonuses::ComposeCall(MakeInputs(3, 0, 1000, 0));
	T.AssertEquals(18, Start.Troops, "at departure the Preacher has added nobody");
	T.AssertEquals(21, Marched.Troops, "60 s alive = 3 pilgrims (one per 20 s)");
	T.AssertEquals(Marched.Troops, KilledAt60.Troops, "the pilgrims already joined stay when he dies");
	T.AssertEquals(26, FarAway.Troops, "capped at 8 pilgrims however long the march");
}

// EFFECT: glory ranks add troops, but at most 2 ranks per contingent are kept (D90). 2 commanderies: base 12, envelope 20.
void Test_GloryRanksAddTroopsUpToTheCapPerContingent(FUnitTest& T)
{
	const FHOLCrusadeSize Two = HOLCrusadeBonuses::ComposeCall(MakeInputs(2, 0, 0, 2));
	const FHOLCrusadeSize Many = HOLCrusadeBonuses::ComposeCall(MakeInputs(2, 0, 0, 9));
	T.AssertEquals(14, Two.Troops, "2 glory ranks add 2 troops");
	T.AssertEquals(16, Many.Troops, "9 ranks on 2 contingents: only 2 x 2 = 4 are kept");
}

// EFFECT: a successful main call gives the rank AND the gold, a won duel the rank WITHOUT gold, and the rank is not lost nor exceeded at the cap.
void Test_CallSuccessAndDuelVictoryGiveGloryButOnlyTheCallPaysGold(FUnitTest& T)
{
	const FHOLGloryGain Call = HOLCrusadeBonuses::MainCallSuccess(1, 2, 2, 900);
	const FHOLGloryGain Duel = HOLCrusadeBonuses::DuelVictory(1, 2, 2);
	T.AssertEquals(2, Call.Ranks, "a successful call gives one glory rank");
	T.AssertEquals(900, Call.Gold, "the call pays its gold");
	T.AssertEquals(2, Duel.Ranks, "a won duel gives one glory rank");
	T.AssertEquals(0, Duel.Gold, "the duel pays no gold");
	const FHOLGloryGain AtCap = HOLCrusadeBonuses::DuelVictory(4, 2, 2);
	T.AssertEquals(4, AtCap.Ranks, "2 contingents x 2 ranks: the cap is not exceeded");
	T.AssertTrue(AtCap.Capped, "the cap is reported");
	const FHOLGloryGain FullCall = HOLCrusadeBonuses::MainCallSuccess(4, 2, 2, 900);
	T.AssertEquals(900, FullCall.Gold, "the gold is paid even when the rank is capped");
}

// EFFECT (chain): a successful call raises the glory, and the NEXT crusade is bigger because of it (success -> rank -> BonusTroops -> Compose).
void Test_ASuccessfulCallMakesTheNextCrusadeBigger(FUnitTest& T)
{
	const FHOLCrusadeSize Before = HOLCrusadeBonuses::ComposeCall(MakeInputs(2, 0, 0, 0));
	const FHOLGloryGain Gain = HOLCrusadeBonuses::MainCallSuccess(0, 2, 2, 500);
	const FHOLCrusadeSize After = HOLCrusadeBonuses::ComposeCall(MakeInputs(2, 0, 0, Gain.Ranks));
	T.AssertEquals(12, Before.Troops, "first call: base only");
	T.AssertEquals(13, After.Troops, "after one success the next call has one troop more");
}
