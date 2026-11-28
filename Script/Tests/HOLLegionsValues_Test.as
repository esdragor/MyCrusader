// The L9 values of the Legions (D933 = Q-legions-l9-valeurs A and A; HOLLegionsValues.as). Every assertion is an EFFECT computed by the real
// rule chain (HOLBloodAltar, HOLPitEffectRules, HOLNecroTower) fed by the values and by the game's own tables, never a constant copied back.

// Blood Altar: +50 % corpse lifetime within 30 m of a standing Altar (30 s -> 45 s), the base outside, two Altars do not stack.
void Test_LegionsAltarValues(FUnitTest& T)
{
	const double Radius = double(HOLLegionsValues::AltarRadiusCm());
	TArray<FVector2D> Altars;
	Altars.Add(FVector2D(0.0, 0.0));
	const int Inside = HOLBloodAltar::CorpseLifetimeMs(Altars, FVector2D(2999.0, 0.0), 30000, HOLLegionsValues::AltarCorpsePercentMore(), Radius);
	T.AssertEquals(45000, Inside, "a corpse at 29.99 m of the Altar lasts 45 s (+50 %)");
	const int Outside = HOLBloodAltar::CorpseLifetimeMs(Altars, FVector2D(3001.0, 0.0), 30000, HOLLegionsValues::AltarCorpsePercentMore(), Radius);
	T.AssertEquals(30000, Outside, "a corpse at 30.01 m keeps 30 s");
	Altars.Add(FVector2D(100.0, 0.0));
	const int Two = HOLBloodAltar::CorpseLifetimeMs(Altars, FVector2D(2999.0, 0.0), 30000, HOLLegionsValues::AltarCorpsePercentMore(), Radius);
	T.AssertEquals(45000, Two, "a second Altar does not stack: still 45 s");
}

// Damned Pit: the Damned Warrior (Food 90, Gold 25 in UnitTypes.csv) costs 20 % less (72 and 20, rounded down), whatever the number of
// Pits, the base without a Pit; the rage of the game's table (10 s) lasts 15 s with a Pit.
void Test_LegionsPitValues(FUnitTest& T)
{
	FHOLPitRegistry Pits;
	const int NoPitFood = HOLPitEffectRules::ScaledCost(Pits, 1, 90, HOLLegionsValues::PitWarriorCostPercentOff());
	T.AssertEquals(90, NoPitFood, "no Pit: the Warrior costs its 90 Food");
	HOLPitEffectRules::Built(Pits, 1, 7);
	const int Food = HOLPitEffectRules::ScaledCost(Pits, 1, 90, HOLLegionsValues::PitWarriorCostPercentOff());
	const int Gold = HOLPitEffectRules::ScaledCost(Pits, 1, 25, HOLLegionsValues::PitWarriorCostPercentOff());
	T.AssertEquals(72, Food, "one Pit: 90 Food -> 72 (-20 %)");
	T.AssertEquals(20, Gold, "one Pit: 25 Gold -> 20 (-20 %)");
	HOLPitEffectRules::Built(Pits, 1, 8);
	const int Twice = HOLPitEffectRules::ScaledCost(Pits, 1, 90, HOLLegionsValues::PitWarriorCostPercentOff());
	T.AssertEquals(72, Twice, "two Pits do not stack: still 72");

	const HOLUnitAbilityTable::FHOLUnitAbilityRow Rage = HOLUnitAbilityTable::Row(HOLUnitAbilityTable::NecroticRage);
	const int BaseRage = Rage.DurationMs;
	const int Longer = HOLPitEffectRules::ScaledDurationMs(Pits, 1, BaseRage, HOLLegionsValues::PitRagePercentMore());
	T.AssertEquals(15000, Longer, "the rage lasts 15 s instead of 10 s with a Pit");
	HOLPitEffectRules::Destroyed(Pits, 7);
	HOLPitEffectRules::Destroyed(Pits, 8);
	const int Back = HOLPitEffectRules::ScaledDurationMs(Pits, 1, BaseRage, HOLLegionsValues::PitRagePercentMore());
	T.AssertEquals(10000, Back, "the last Pit fell: back to 10 s");
}

// Necromancers' Tower: the raise is 25 % faster (4 s -> 3 s; the game's channel of 3 s -> 2.25 s), a curse of strength 40 becomes 50,
// strength 10 becomes 12 (rounded down); not researched: the base.
void Test_LegionsTowerValues(FUnitTest& T)
{
	const int Fast = HOLNecroTower::RaiseTimeMs(true, 4000, HOLLegionsValues::TowerRaisePercentFaster());
	T.AssertEquals(3000, Fast, "researched: a 4 s raise takes 3 s");
	const int GameBaseMs = int(HOLRaiseRules::DefaultChannelSeconds() * 1000.0f);
	const int GameFast = HOLNecroTower::RaiseTimeMs(true, GameBaseMs, HOLLegionsValues::TowerRaisePercentFaster());
	T.AssertEquals(2250, GameFast, "researched: the game's 3 s channel takes 2.25 s");
	const int Curse = HOLNecroTower::CurseStrength(true, 40, HOLLegionsValues::TowerCursePercentMore());
	T.AssertEquals(50, Curse, "researched: a curse of 40 becomes 50");
	const int Rounded = HOLNecroTower::CurseStrength(true, 10, HOLLegionsValues::TowerCursePercentMore());
	T.AssertEquals(12, Rounded, "researched: 10 + 25 % = 12.5 rounds down to 12");
	const int Plain = HOLNecroTower::CurseStrength(false, 40, HOLLegionsValues::TowerCursePercentMore());
	T.AssertEquals(40, Plain, "not researched: the base curse");
}
