// Legions L9 Damned Pit (HOLDamnedPitRules.as): the effect is on while at least one Pit stands, no stacking (LQ-14 reading, default).
// Fixture numbers; the game's values are still to be proposed (L9 "Valeurs a proposer").

// One Pit: the Warrior costs less (90 -> 72 at 20 %), the rage lasts longer.
void Test_PitOneStandingCutsWarriorCost(FUnitTest& T)
{
	T.AssertTrue(HOLDamnedPit::Active(1), "one Pit standing: effect on");
	const int Cost = HOLDamnedPit::WarriorCost(90, 20, 1);
	T.AssertEquals(72, Cost, "20 % off 90 is 72");
	const int Rage = HOLDamnedPit::RageDurationMs(8000, 4000, 1);
	T.AssertEquals(12000, Rage, "the rage gains the bonus");
}

// Two Pits do not stack (LQ-14: active while one holds, no stacking): same cost and duration as one.
void Test_PitTwoStandingDoNotStack(FUnitTest& T)
{
	const int One = HOLDamnedPit::WarriorCost(90, 20, 1);
	const int Two = HOLDamnedPit::WarriorCost(90, 20, 2);
	T.AssertEquals(One, Two, "two Pits cost the same as one");
	const int RageOne = HOLDamnedPit::RageDurationMs(8000, 4000, 1);
	const int RageTwo = HOLDamnedPit::RageDurationMs(8000, 4000, 2);
	T.AssertEquals(RageOne, RageTwo, "two Pits give the same rage as one");
}

// The last Pit falls (count 0): the base cost and base rage come back; losing one of two keeps the effect.
void Test_PitLastDestroyedRemovesEffect(FUnitTest& T)
{
	T.AssertFalse(HOLDamnedPit::Active(0), "no Pit: effect off");
	const int Base = HOLDamnedPit::WarriorCost(90, 20, 0);
	T.AssertEquals(90, Base, "no Pit: base cost");
	const int RageBase = HOLDamnedPit::RageDurationMs(8000, 4000, 0);
	T.AssertEquals(8000, RageBase, "no Pit: base rage");
	const int Kept = HOLDamnedPit::WarriorCost(90, 20, 1);
	T.AssertEquals(72, Kept, "one of two destroyed: effect kept");
}

// Edges: the discount never drives the cost below 0 nor rounds up, a negative count counts as none.
void Test_PitCostEdges(FUnitTest& T)
{
	const int Floor = HOLDamnedPit::WarriorCost(25, 30, 1);
	T.AssertEquals(18, Floor, "30 % off 25 is 7.5, the discount floors at 7, 18 paid");
	const int Free = HOLDamnedPit::WarriorCost(40, 150, 1);
	T.AssertEquals(0, Free, "a discount over 100 % never goes below 0");
	const int Negative = HOLDamnedPit::WarriorCost(90, 20, -1);
	T.AssertEquals(90, Negative, "a negative count is none");
}
