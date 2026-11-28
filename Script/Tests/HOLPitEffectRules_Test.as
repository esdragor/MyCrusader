// Legions L9: Blood Altar / Damned Pit style effects (HOLPitEffectRules.as). Fixture numbers; no game value is asserted.

// No building: no effect, costs and durations unchanged.
void Test_PitEffectOffWithoutBuilding(FUnitTest& T)
{
	FHOLPitRegistry Registry;
	T.AssertFalse(HOLPitEffectRules::IsActive(Registry, 1), "nothing built: effect off");
	const int Cost = HOLPitEffectRules::ScaledCost(Registry, 1, 100, 20);
	T.AssertEquals(100, Cost, "no building: full price");
	const int Ms = HOLPitEffectRules::ScaledDurationMs(Registry, 1, 10000, 50);
	T.AssertEquals(10000, Ms, "no building: base duration");
}

// One building turns the effect on for its owner only: price -20 %, duration +50 %.
void Test_PitEffectOnWithOneBuildingForOwnerOnly(FUnitTest& T)
{
	FHOLPitRegistry Registry;
	HOLPitEffectRules::Built(Registry, 1, 501);
	T.AssertTrue(HOLPitEffectRules::IsActive(Registry, 1), "owner has an effect");
	T.AssertFalse(HOLPitEffectRules::IsActive(Registry, 0), "the other player has none");
	const int Cost = HOLPitEffectRules::ScaledCost(Registry, 1, 100, 20);
	T.AssertEquals(80, Cost, "-20 % on 100");
	const int Other = HOLPitEffectRules::ScaledCost(Registry, 0, 100, 20);
	T.AssertEquals(100, Other, "the other player pays full price");
	const int Ms = HOLPitEffectRules::ScaledDurationMs(Registry, 1, 10000, 50);
	T.AssertEquals(15000, Ms, "+50 % on 10 s");
}

// Two buildings do not stack (LQ-14 reading, to confirm): same price and duration as one.
void Test_PitEffectDoesNotStack(FUnitTest& T)
{
	FHOLPitRegistry Registry;
	HOLPitEffectRules::Built(Registry, 1, 501);
	const int One = HOLPitEffectRules::ScaledCost(Registry, 1, 100, 20);
	HOLPitEffectRules::Built(Registry, 1, 502);
	T.AssertEquals(2, HOLPitEffectRules::CountOf(Registry, 1), "both stand");
	const int Two = HOLPitEffectRules::ScaledCost(Registry, 1, 100, 20);
	T.AssertEquals(One, Two, "the second building adds nothing");
	T.AssertEquals(80, Two, "still -20 % once");
	const int Ms = HOLPitEffectRules::ScaledDurationMs(Registry, 1, 10000, 50);
	T.AssertEquals(15000, Ms, "still +50 % once");
}

// The effect lasts while one stands; the last destruction removes it; an unknown id changes nothing.
void Test_PitEffectEndsWithLastBuilding(FUnitTest& T)
{
	FHOLPitRegistry Registry;
	HOLPitEffectRules::Built(Registry, 1, 501);
	HOLPitEffectRules::Built(Registry, 1, 502);
	T.AssertTrue(HOLPitEffectRules::Destroyed(Registry, 501), "a known building is removed");
	T.AssertTrue(HOLPitEffectRules::IsActive(Registry, 1), "one still stands: effect on");
	const int Still = HOLPitEffectRules::ScaledCost(Registry, 1, 100, 20);
	T.AssertEquals(80, Still, "price still reduced");
	T.AssertFalse(HOLPitEffectRules::Destroyed(Registry, 999), "unknown id: refused");
	T.AssertEquals(1, HOLPitEffectRules::CountOf(Registry, 1), "unknown id changed nothing");
	T.AssertTrue(HOLPitEffectRules::Destroyed(Registry, 502), "the last building falls");
	T.AssertFalse(HOLPitEffectRules::IsActive(Registry, 1), "effect gone");
	const int After = HOLPitEffectRules::ScaledCost(Registry, 1, 100, 20);
	T.AssertEquals(100, After, "full price again");
}

// A building built twice with the same id is one building (no double count from a repeated event).
void Test_PitEffectSameIdCountsOnce(FUnitTest& T)
{
	FHOLPitRegistry Registry;
	HOLPitEffectRules::Built(Registry, 1, 501);
	HOLPitEffectRules::Built(Registry, 1, 501);
	T.AssertEquals(1, HOLPitEffectRules::CountOf(Registry, 1), "same id twice = one building");
	T.AssertTrue(HOLPitEffectRules::Destroyed(Registry, 501), "one destruction removes it");
	T.AssertFalse(HOLPitEffectRules::IsActive(Registry, 1), "no ghost building left");
}

// Rounding: a reduced price never goes below 0 and rounds down; 100 % off is free.
void Test_PitEffectPriceBounds(FUnitTest& T)
{
	FHOLPitRegistry Registry;
	HOLPitEffectRules::Built(Registry, 1, 501);
	const int Odd = HOLPitEffectRules::ScaledCost(Registry, 1, 15, 20);
	T.AssertEquals(12, Odd, "15 at -20 % = 12 (rounded down)");
	const int Free = HOLPitEffectRules::ScaledCost(Registry, 1, 40, 100);
	T.AssertEquals(0, Free, "100 % off = free");
	const int Over = HOLPitEffectRules::ScaledCost(Registry, 1, 40, 150);
	T.AssertEquals(0, Over, "more than 100 % off clamps to 0");
}

// Edges kept from the Damned Pit version: a negative discount never raises the price, a negative lengthening never shortens.
void Test_PitEffectNegativeValuesAreClamped(FUnitTest& T)
{
	FHOLPitRegistry Registry;
	HOLPitEffectRules::Built(Registry, 1, 501);
	const int Cost = HOLPitEffectRules::ScaledCost(Registry, 1, 90, -20);
	T.AssertEquals(90, Cost, "a negative discount never raises the price");
	const int Ms = HOLPitEffectRules::ScaledDurationMs(Registry, 1, 8000, -50);
	T.AssertEquals(8000, Ms, "a negative lengthening never shortens the duration");
	const int Rounded = HOLPitEffectRules::ScaledCost(Registry, 1, 25, 30);
	T.AssertEquals(17, Rounded, "30 % off 25 pays 17 (the price rounds down)");
}
