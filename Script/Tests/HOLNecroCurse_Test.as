// GALADRIEL-1435b (D839, D838): the Necromancer's curse EXPOSED to the player on the script/data side: the UnitAbilities.csv row NecroticCurse (cool-down) and the pure
// cast decision HOLNecroCurse::Decide (alive, cool-down). Every expected value is read from the table or the morale table, never typed from the rule under test.
// RED on the first commit (Decide is a stub that refuses everything, CooldownMs is 0, the CSV row is not there yet).

// The row of the curse in the ability table, found by its key (-1 when absent).
int CurseRowId()
{
	for (int I = 0; I < HOLUnitAbilityTable::Count; I++)
	{
		if (HOLUnitAbilityTable::Row(I).Key == "NecroticCurse")
			return I;
	}
	return -1;
}

// The effect of the curse in the morale table (Effects.csv NecroticCurse), found by its key (-1 when absent).
int CurseMoraleId()
{
	for (int M = 0; M < HOLMoraleTable::Count; M++)
	{
		if (HOLMoraleTable::Row(M).Key == "NecroticCurse")
			return M;
	}
	return -1;
}

// The row exists, is the Necromancer's, and its numbers agree with the morale effect it lays (same time, same reach, a malus on the enemy).
void Test_NecroCurseRowMatchesItsEffect(FUnitTest& T)
{
	const int Id = CurseRowId();
	T.AssertTrue(Id >= 0, "UnitAbilities.csv has a NecroticCurse row");
	if (Id < 0)
		return;
	const HOLUnitAbilityTable::FHOLUnitAbilityRow Row = HOLUnitAbilityTable::Row(Id);
	T.AssertTrue(Row.UnitType == "Necromancer", "the curse is the Necromancer's");
	T.AssertTrue(Row.Faction == "Legions", "the curse is a Legions ability");
	T.AssertTrue(Row.Effect == "NecroticCurse", "the row names its morale effect");
	T.AssertEquals(HOLUnitAbilityTable::TargetSelf, Row.Target, "no aim: the Necromancer curses the enemies around him");
	const int MoraleId = CurseMoraleId();
	T.AssertTrue(MoraleId >= 0, "the effect NecroticCurse is a row of the morale table");
	if (MoraleId < 0)
		return;
	const HOLMoraleTable::FHOLMoraleRow Effect = HOLMoraleTable::Row(MoraleId);
	T.AssertEquals(Effect.DurationMs, Row.DurationMs, "the ability and its effect last the same time");
	T.AssertEquals(Effect.RadiusCm, Row.RadiusCm, "the ability and its effect reach the same distance");
	T.AssertTrue(Effect.bMalusSign && Effect.Dealt < 0, "the effect is a malus on the damage dealt by the cursed");
	T.AssertTrue(Row.CooldownMs > Row.DurationMs, "the cool-down outlasts the curse");
}

// The cast decision over the table's cool-down: accepted when alive and ready, the cool-down written from the cast, refused while it runs.
void Test_NecroCurseDecideCooldown(FUnitTest& T)
{
	const int Id = CurseRowId();
	T.AssertTrue(Id >= 0, "the NecroticCurse row is there");
	if (Id < 0)
		return;
	const int TableCooldown = HOLUnitAbilityTable::Row(Id).CooldownMs;
	T.AssertEquals(TableCooldown, HOLNecroCurse::CooldownMs(), "the rule reads the cool-down of the table row (one source)");
	const int Now = 7000;
	FHOLNecroCurseDecision First = HOLNecroCurse::Decide(true, 0, Now);
	T.AssertTrue(First.bAccepted, "a living Necromancer with no cool-down casts");
	T.AssertEquals(Now + TableCooldown, First.NewCooldownEndMs, "the cool-down ends one table cool-down after the cast");
	FHOLNecroCurseDecision TooSoon = HOLNecroCurse::Decide(true, First.NewCooldownEndMs, First.NewCooldownEndMs - 1);
	T.AssertFalse(TooSoon.bAccepted, "one millisecond before the end of the cool-down: refused");
	T.AssertEquals(First.NewCooldownEndMs, TooSoon.NewCooldownEndMs, "a refused cast leaves the cool-down as it was");
	FHOLNecroCurseDecision OnTime = HOLNecroCurse::Decide(true, First.NewCooldownEndMs, First.NewCooldownEndMs);
	T.AssertTrue(OnTime.bAccepted, "at the end of the cool-down: accepted again");
	T.AssertEquals(First.NewCooldownEndMs + TableCooldown, OnTime.NewCooldownEndMs, "the second cast starts a new cool-down");
}

// A dead Necromancer never casts, whatever the cool-down; CanCast agrees with Decide.
void Test_NecroCurseDeadNeverCasts(FUnitTest& T)
{
	FHOLNecroCurseDecision Dead = HOLNecroCurse::Decide(false, 0, 5000);
	T.AssertFalse(Dead.bAccepted, "a dead Necromancer does not cast");
	T.AssertEquals(0, Dead.NewCooldownEndMs, "a refused cast writes nothing");
	T.AssertFalse(HOLNecroCurse::CanCast(false, 0), "CanCast: dead refused");
	T.AssertTrue(HOLNecroCurse::CanCast(true, 0), "CanCast: alive and ready allowed");
	T.AssertFalse(HOLNecroCurse::CanCast(true, 1), "CanCast: one millisecond of cool-down left refused");
}
