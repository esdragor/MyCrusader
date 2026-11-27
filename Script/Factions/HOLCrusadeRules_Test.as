// Templar crusade size, pure rule (GDD § 13.7, D139 / D140 / D189). Every expected number is the GDD's own arithmetic (10 per commandery,
// 6 of 10 as the base, surplus to veterancy, Maltese outside the envelope, "maximum ~48"); the rule computes the sizes from it.

// EFFECT: with no bonus the crusade is only the base contingent, 6 per commandery, below the maximum of 10 per commandery.
void Test_CrusadeBaseContingentIsBelowTheEnvelope(FUnitTest& T)
{
	const FHOLCrusadeSize Size = HOLCrusadeRules::Compose(2, 0, 1);
	T.AssertEquals(20, Size.Envelope, "two commanderies give an envelope of 20");
	T.AssertEquals(12, Size.Troops, "the base contingent is 6 of 10 per commandery (12)");
	T.AssertEquals(0, Size.Veterans, "nothing above the envelope, no veterancy");
	T.AssertEquals(12, Size.Total, "no Maltese contingent before tier 3");
}

// EFFECT: the bonus (citadels, Preacher, glory) fills the crusade up to the envelope, then the surplus becomes veterancy instead of more troops.
void Test_CrusadeBonusFillsThenSurplusBecomesVeterancy(FUnitTest& T)
{
	const FHOLCrusadeSize Filling = HOLCrusadeRules::Compose(2, 5, 1);
	T.AssertEquals(17, Filling.Troops, "base 12 + bonus 5 = 17 troops");
	T.AssertEquals(0, Filling.Veterans, "under the envelope: no veterancy");
	const FHOLCrusadeSize Full = HOLCrusadeRules::Compose(2, 8, 1);
	T.AssertEquals(20, Full.Troops, "base 12 + bonus 8 reaches the envelope of 20 exactly");
	T.AssertEquals(0, Full.Veterans, "exactly full: no veterancy yet");
	const FHOLCrusadeSize Over = HOLCrusadeRules::Compose(2, 11, 1);
	T.AssertEquals(20, Over.Troops, "the troops never exceed the envelope");
	T.AssertEquals(3, Over.Veterans, "the 3 troops above the envelope become veterancy");
}

// EFFECT: razing a citadel (a smaller bonus) makes the crusade smaller, as long as it was under the envelope.
void Test_CrusadeShrinksWhenACitadelIsRazed(FUnitTest& T)
{
	const FHOLCrusadeSize WithCitadel = HOLCrusadeRules::Compose(3, 4, 2);
	const FHOLCrusadeSize WithoutCitadel = HOLCrusadeRules::Compose(3, 0, 2);
	T.AssertEquals(22, WithCitadel.Troops, "3 commanderies: base 18 + bonus 4");
	T.AssertEquals(18, WithoutCitadel.Troops, "without the citadel's bonus only the base remains");
	T.AssertTrue(WithoutCitadel.Total < WithCitadel.Total, "the crusade without the citadel is smaller");
}

// EFFECT: at the end of a game (pilgrims + 3 commanderies, tier 3) a full crusade is 40 plus the Maltese contingent, the GDD's maximum ~48.
void Test_CrusadeEndOfGameMaximumIs48WithTheMalteseContingent(FUnitTest& T)
{
	const FHOLCrusadeSize Size = HOLCrusadeRules::Compose(4, 100, 3);
	T.AssertEquals(40, Size.Troops, "four commanderies at most 40 troops");
	T.AssertEquals(3, Size.MalteseCannons, "tier 3 adds 3 Maltese cannons");
	T.AssertEquals(5, Size.MalteseArquebusiers, "tier 3 adds 5 Maltese arquebusiers");
	T.AssertEquals(48, Size.Total, "40 + 8 Maltese, outside the envelope: ~48");
	const FHOLCrusadeSize Tier2 = HOLCrusadeRules::Compose(4, 100, 2);
	T.AssertEquals(0, Tier2.MalteseCannons, "no Maltese cannons before tier 3");
	T.AssertEquals(40, Tier2.Total, "a tier-2 crusade is the envelope alone");
}

// EFFECT: a negative number of commanderies or bonus is treated as none (nothing marches, nothing is negative).
void Test_CrusadeNeverNegative(FUnitTest& T)
{
	const FHOLCrusadeSize Size = HOLCrusadeRules::Compose(-1, -5, 0);
	T.AssertEquals(0, Size.Troops, "no commandery, no troops");
	T.AssertEquals(0, Size.Total, "no commandery, nothing marches");
	T.AssertEquals(0, Size.Veterans, "no veterancy");
}
