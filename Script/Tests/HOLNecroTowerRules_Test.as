// Legions L9 Necromancers' Tower (HOLNecroTowerRules.as): a technology, raises faster and curses stronger once researched.
// Fixture numbers; the game's percentages are still to be proposed (Retours/Q-legions-l9-valeurs.md).

// Researched: a 4 s raise takes 3 s at 25 % faster; a curse of strength 40 becomes 50 at +25 %.
void Test_TowerResearchedRaisesFasterAndCursesHarder(FUnitTest& T)
{
	const int Raise = HOLNecroTower::RaiseTimeMs(true, 4000, 25);
	T.AssertEquals(3000, Raise, "25 % faster: 4 s -> 3 s");
	const int Curse = HOLNecroTower::CurseStrength(true, 40, 25);
	T.AssertEquals(50, Curse, "+25 %: 40 -> 50");
}

// Not researched (or the other option of the tier was taken): base values.
void Test_TowerNotResearchedChangesNothing(FUnitTest& T)
{
	const int Raise = HOLNecroTower::RaiseTimeMs(false, 4000, 25);
	T.AssertEquals(4000, Raise, "no Tower: base raise time");
	const int Curse = HOLNecroTower::CurseStrength(false, 40, 25);
	T.AssertEquals(40, Curse, "no Tower: base curse");
}

// Edges: faster than 100 % is instant, never negative; a negative percentage never slows or weakens; the time rounds down.
void Test_TowerEdges(FUnitTest& T)
{
	const int Instant = HOLNecroTower::RaiseTimeMs(true, 4000, 150);
	T.AssertEquals(0, Instant, "over 100 % faster: instant, not negative");
	const int Never = HOLNecroTower::RaiseTimeMs(true, 4000, -30);
	T.AssertEquals(4000, Never, "a negative percentage never slows the raise");
	const int Weak = HOLNecroTower::CurseStrength(true, 40, -30);
	T.AssertEquals(40, Weak, "a negative percentage never weakens the curse");
	const int Odd = HOLNecroTower::RaiseTimeMs(true, 1001, 25);
	T.AssertEquals(750, Odd, "1001 ms at 25 % faster is 750.75, rounded down");
}

// RAISE-0953: the seat's list of finished technologies says whether the Tower is researched (the flag bTowerResearched of the curse and of the raise).
void Test_TowerIsResearchedFromTheDoneList(FUnitTest& T)
{
	TArray<FName> Done;
	T.AssertFalse(HOLNecroTower::IsResearched(Done), "nothing researched: no Tower");
	Done.Add(n"MeleeAttackI");
	T.AssertFalse(HOLNecroTower::IsResearched(Done), "another technology is not the Tower");
	Done.Add(n"NecroTower");
	const bool bResearched = HOLNecroTower::IsResearched(Done);
	T.AssertTrue(bResearched, "NecroTower in the list: the Tower is researched");
	const int Curse = HOLNecroTower::CurseStrength(bResearched, 20, HOLLegionsValues::TowerCursePercentMore());
	T.AssertEquals(25, Curse, "the flag read from the list gives the curse its +25 % (20 -> 25)");
}

// D957 Q2 A: the Tower is researchable in any standing Necropolis, whichever copy, one or several.
void Test_TowerResearchableInAnyStandingNecropolis(FUnitTest& T)
{
	TArray<FName> Standing;
	T.AssertFalse(HOLNecroTower::CanResearchAt(Standing), "no building: no Tower");
	Standing.Add(n"Barracks");
	T.AssertFalse(HOLNecroTower::CanResearchAt(Standing), "the Barracks no longer researches the Tower");
	Standing.Add(n"Necropolis");
	T.AssertTrue(HOLNecroTower::CanResearchAt(Standing), "one standing Necropolis researches the Tower");
	Standing.Add(n"Necropolis");
	T.AssertTrue(HOLNecroTower::CanResearchAt(Standing), "several Necropolises: still researchable (Q2 A, any copy)");
	T.AssertEquals(2, HOLNecroTower::NecropolisCount(Standing), "the count of standing Necropolises is 2");
}
