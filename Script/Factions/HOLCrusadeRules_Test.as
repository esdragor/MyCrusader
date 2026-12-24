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

// EFFECT: the Seneschal's mini-crusade is at most 30 % of the maximum of a crusade (D136): 30 % of the envelope computed by Compose, rounded down.
void Test_MiniCrusadeIsAtMostThirtyPercentOfTheMaximum(FUnitTest& T)
{
	const FHOLCrusadeSize Main = HOLCrusadeRules::Compose(3, 100, 3);
	const int Mini = HOLCrusadeRules::MiniCrusadeTroops(3, 100, HOLCrusadeRules::MiniCrusadePercent);
	T.AssertEquals(9, Mini, "30 % of the envelope of 30 is 9");
	T.AssertTrue(Mini * 100 <= Main.Envelope * HOLCrusadeRules::MiniCrusadePercent, "never above 30 % of the main crusade maximum");
	T.AssertEquals(12, HOLCrusadeRules::MiniCrusadeTroops(4, 100, 30), "four commanderies: envelope 40, 30 % is 12");
	T.AssertEquals(3, HOLCrusadeRules::MiniCrusadeTroops(1, 100, 35), "rounded down: 35 % of the envelope 10 is 3.5, so 3");
}

// EFFECT: the mini-crusade troops are the player's own units, so it never takes more than the army he has available, and the percentage is a parameter.
void Test_MiniCrusadeIsBoundedByTheAvailableArmyAndTheParameter(FUnitTest& T)
{
	T.AssertEquals(5, HOLCrusadeRules::MiniCrusadeTroops(4, 5, 30), "only 5 units available: 5 go, not 12");
	T.AssertEquals(0, HOLCrusadeRules::MiniCrusadeTroops(4, 0, 30), "no army, no mini-crusade");
	T.AssertEquals(20, HOLCrusadeRules::MiniCrusadeTroops(4, 100, 50), "a 50 % setting gives 20 of the envelope of 40");
	T.AssertEquals(0, HOLCrusadeRules::MiniCrusadeTroops(-2, 100, 30), "negative commanderies: nothing");
	T.AssertEquals(0, HOLCrusadeRules::MiniCrusadeTroops(4, 100, -10), "a negative percentage: nothing");
}

// EFFECT: a successful mini-crusade pays REDUCED gold (a share of the main call's), no glory rank, gives the troops back under control, normal cooldown.
void Test_MiniCrusadeSuccessPaysReducedGoldAndNoGlory(FUnitTest& T)
{
	const int MainGold = 1000;
	const HOLCrusadeRules::FHOLMiniCrusadeOutcome Won = HOLCrusadeRules::ResolveMiniCrusade(true, MainGold, HOLCrusadeRules::MiniCrusadeGoldPercent, 120, 240, 480);
	T.AssertEquals(400, Won.Gold, "40 % of the main call's 1000 gold");
	T.AssertTrue(Won.Gold < MainGold, "reduced gold: always less than the main call pays");
	T.AssertEquals(0, Won.GloryRanks, "no glory rank, reserved to the main call (D90)");
	T.AssertTrue(Won.TroopsControllable, "the troops are controllable again after a victory");
	T.AssertFalse(Won.Disillusion, "no Disillusion after a success");
	T.AssertEquals(240, Won.CooldownSeconds, "normal cooldown after a success");
	const HOLCrusadeRules::FHOLMiniCrusadeOutcome Rounded = HOLCrusadeRules::ResolveMiniCrusade(true, 999, 40, 120, 240, 480);
	T.AssertEquals(399, Rounded.Gold, "rounded down: 40 % of 999 is 399.6");
}

// EFFECT: a failed mini-crusade (delay elapsed or Seneschal killed) pays nothing, hands the troops back with Disillusion and a LONG cooldown.
void Test_MiniCrusadeFailureGivesDisillusionAndLongCooldown(FUnitTest& T)
{
	const HOLCrusadeRules::FHOLMiniCrusadeOutcome Lost = HOLCrusadeRules::ResolveMiniCrusade(false, 1000, 40, 120, 240, 480);
	T.AssertEquals(0, Lost.Gold, "no gold after a failure");
	T.AssertEquals(0, Lost.GloryRanks, "no glory after a failure");
	T.AssertTrue(Lost.TroopsControllable, "the troops are returned to the player, controllable");
	T.AssertTrue(Lost.Disillusion, "failure applies Disillusion");
	T.AssertEquals(120, Lost.DisillusionSeconds, "Disillusion lasts the given duration");
	T.AssertEquals(480, Lost.CooldownSeconds, "long cooldown after a failure");
	const HOLCrusadeRules::FHOLMiniCrusadeOutcome Won = HOLCrusadeRules::ResolveMiniCrusade(true, 1000, 40, 120, 240, 480);
	T.AssertTrue(Lost.CooldownSeconds > Won.CooldownSeconds, "the failure cooldown is longer than the success one");
	T.AssertEquals(0, Won.DisillusionSeconds, "a success carries no Disillusion duration");
}

// EFFECT: gold never goes negative and the percentage is a parameter (0 % pays nothing, a negative main gold pays nothing).
void Test_MiniCrusadeGoldNeverNegativeAndPercentIsAParameter(FUnitTest& T)
{
	T.AssertEquals(0, HOLCrusadeRules::ResolveMiniCrusade(true, 1000, 0, 120, 240, 480).Gold, "0 % pays nothing");
	T.AssertEquals(0, HOLCrusadeRules::ResolveMiniCrusade(true, -500, 40, 120, 240, 480).Gold, "negative main gold: nothing");
	T.AssertEquals(0, HOLCrusadeRules::ResolveMiniCrusade(true, 1000, -40, 120, 240, 480).Gold, "negative percentage: nothing");
	T.AssertEquals(700, HOLCrusadeRules::ResolveMiniCrusade(true, 1000, 70, 120, 240, 480).Gold, "a 70 % setting pays 700");
}

// GALADRIEL-0235a (D140): the surplus above the envelope becomes veterancy, a combat level that raises attack and health (+8 % a level). The
// veterans come from Compose (the real chain), the level from the rule; 0 percent keeps the old behaviour (no veterancy, level 1).
void Test_SurplusVeteransRaiseTheCrusaderLevel(FUnitTest& T)
{
	const FHOLCrusadeSize Over = HOLCrusadeRules::Compose(2, 11, 1);
	const FHOLCrusadeSize Full = HOLCrusadeRules::Compose(2, 8, 1);
	const int Level = HOLCrusadeRules::VeteranLevel(Over.Veterans, 8);
	T.AssertEquals(4, Level, "3 veterans at 8 % each is +24 %: level 4 (+8 % a level)");
	T.AssertTrue(HOLCrusadeRules::VeteranLevel(Over.Veterans + 2, 8) > Level, "more veterans, a higher level");
	T.AssertEquals(1, HOLCrusadeRules::VeteranLevel(Full.Veterans, 8), "no surplus, plain troops (level 1)");
	T.AssertEquals(1, HOLCrusadeRules::VeteranLevel(Over.Veterans, 0), "0 percent (default): the old behaviour, level 1");
	const FHOLCrusadeSize Huge = HOLCrusadeRules::Compose(4, 100, 3);
	T.AssertEquals(HOLCrusadeRules::VeteranMaxLevel, HOLCrusadeRules::VeteranLevel(Huge.Veterans, 8), "the level is capped (140 % at level 6)");
}

// GALADRIEL-1217 (prio:19, Q-croises-veterance option A): at the DEFAULTS (the percent the cvar hol.Crusade.VeteranHealthPercent starts at,
// HOLCrusadeRules::VeteranDefaultPercent = 4) the surplus gives levels: 3 veterans = level 2, 8 veterans = level 5. The veterans come from
// Compose (the real chain); the level is computed by the rule from the default percent, never from a value typed here.
void Test_DefaultVeteranPercentGivesLevels(FUnitTest& T)
{
	const FHOLCrusadeSize Over = HOLCrusadeRules::Compose(2, 11, 1);
	T.AssertEquals(3, Over.Veterans, "the 11-troop crusade over a 8-slot envelope leaves 3 veterans");
	const int Default3 = HOLCrusadeRules::VeteranLevel(Over.Veterans, HOLCrusadeRules::VeteranDefaultPercent);
	T.AssertEquals(2, Default3, "3 veterans at the default percent: level 2 (+8 %)");
	const int Default8 = HOLCrusadeRules::VeteranLevel(Over.Veterans + 5, HOLCrusadeRules::VeteranDefaultPercent);
	T.AssertEquals(5, Default8, "8 veterans at the default percent: level 5 (+32 %)");
	T.AssertTrue(Default8 > Default3, "more veterans, a higher level at the defaults");
}