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

// GALADRIEL-1435d: the cell of the curse is greyed with the seconds left while the cool-down runs, through the real chain: the decision's end, written to the slot's
// replicated mirror (NoteCast), read back by the client (GetPowerCooldownEndMs), turned into seconds (SecondsLeft), then into the cell face (FaceFromBridge).
// RED on the first commit (SecondsLeft answers 0, NoteCast writes nothing).
void Test_NecroCurseCellGreyedWhileCoolingDown(FUnitTest& T)
{
	const int Cooldown = HOLNecroCurse::CooldownMs();
	const int Now = 12000;
	const int WholeSeconds = Math::CeilToInt(float(Cooldown) / 1000.0);
	T.AssertEquals(WholeSeconds, HOLNecroCurse::SecondsLeft(Now + Cooldown, Now), "a cool-down just started shows the table's whole seconds");
	T.AssertEquals(1, HOLNecroCurse::SecondsLeft(Now + 1, Now), "one millisecond left rounds up to one second");
	T.AssertEquals(0, HOLNecroCurse::SecondsLeft(Now, Now), "ready at the end of the cool-down");
	T.AssertEquals(0, HOLNecroCurse::SecondsLeft(Now - 500, Now), "an end in the past is ready");
	T.AssertEquals(0, HOLNecroCurse::SecondsLeft(0, Now), "0 is ready");

	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "a test world is created");
	if (TestWorld == nullptr)
		return;
	AHOLGameState State = HOLTestWorld::SpawnGameState(TestWorld, 0, 0);
	T.AssertTrue(State != nullptr, "game state");
	if (State != nullptr)
	{
		const int Slot = 1;
		const int Index = HOLNecroCurse::MirrorPowerIndex();
		const int Before = State.GetPowerCooldownEndMs(Slot, Index);
		T.AssertEquals(0, Before, "a curse never cast is ready");
		FHOLNecroCurseDecision Accepted = HOLNecroCurse::Decide(true, 0, Now);
		HOLNecroCurse::NoteCast(State, Slot, Accepted.NewCooldownEndMs);
		const int Mirrored = State.GetPowerCooldownEndMs(Slot, Index);
		T.AssertEquals(Accepted.NewCooldownEndMs, Mirrored, "the accepted cast's end is the slot's replicated cool-down");
		const int OtherSlot = State.GetPowerCooldownEndMs(0, Index);
		T.AssertEquals(0, OtherSlot, "another slot is untouched");
		const int SealIndex = State.GetPowerCooldownEndMs(Slot, 0);
		T.AssertEquals(0, SealIndex, "the Seal of Light's index is untouched");

		TArray<int> Numbers;
		const int Running = HOLNecroCurse::SecondsLeft(Mirrored, Now + 5000);
		FHOLGridFaceAnswer Cooling = HOLGridFaceBridgeScript::FaceFromBridge(int(EHOLGridCommandKind::NecroticCurse), 0, false, 0, Running, 0, Numbers);
		T.AssertEquals(int(EHOLGridFaceState::Greyed), Cooling.State, "five seconds into the cool-down the cell is greyed");
		const int Over = HOLNecroCurse::SecondsLeft(Mirrored, Mirrored);
		FHOLGridFaceAnswer Ready = HOLGridFaceBridgeScript::FaceFromBridge(int(EHOLGridCommandKind::NecroticCurse), 0, false, 0, Over, 0, Numbers);
		T.AssertTrue(Ready.State != int(EHOLGridFaceState::Greyed), "at the end of the cool-down the cell is ready again");
		T.AssertTrue(Cooling.Label.ToString() != Ready.Label.ToString(), "the seconds left show in the label while cooling down");
	}
	HOLTestWorld::DestroyTestWorld(TestWorld);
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

// GALADRIEL-1415 (D950 / D958): the aim range (8 m) and the walk-to-range point.
void Test_AimRangeIsEightMetres(FUnitTest& T)
{
	const FVector Caster(0.0, 0.0, 0.0);
	T.AssertTrue(HOLNecroCurse::InAimRange(Caster, FVector(800.0, 0.0, 0.0)), "exactly 8 m: in range");
	T.AssertTrue(HOLNecroCurse::InAimRange(Caster, FVector(300.0, 400.0, 90.0)), "5 m (the height does not count): in range");
	T.AssertFalse(HOLNecroCurse::InAimRange(Caster, FVector(801.0, 0.0, 0.0)), "801 cm: out of range");
}

void Test_StandOffPointBringsTheNecromancerInRange(FUnitTest& T)
{
	const FVector Caster(0.0, 0.0, 0.0);
	const FVector Near(500.0, 0.0, 0.0);
	T.AssertTrue(HOLNecroCurse::StandOffPoint(Caster, Near).Equals(Caster), "already in range: he stays where he is");
	const FVector Far(2000.0, 0.0, 0.0);
	const FVector Stand = HOLNecroCurse::StandOffPoint(Caster, Far);
	T.AssertTrue(HOLNecroCurse::InAimRange(Stand, Far), "out of range: the stand-off point is within 8 m of the aimed point");
	T.AssertTrue(Stand.X > 1000.0 && Stand.X < 2000.0, "and it lies on the way (between the Necromancer and the point), not behind him");
}

// GLORFINDEL-1110 (D964): ONE cast lays the weakening AND the walk slow. The slow is a zone on the ground (read by the combat step: enemies in it walk at 70 %, the C++ test
// HeroesOfLiberty.Zone.NecroCurseSlow); here the script rule puts it down and the world holds one more active zone. RED on the first commit (LaySlow lays nothing).
void Test_NecroCurseLaysTheWalkSlow(FUnitTest& T)
{
	T.AssertEquals(30, HOLZoneEffect::GetNecroCurseSlowPercent(), "the curse slows the walk by 30 %");
	T.AssertEquals(8000, HOLZoneEffect::GetNecroCurseSlowDurationMs(), "for 8 s");
	T.AssertEquals(800, HOLZoneEffect::GetNecroCurseSlowRadiusCm(), "over the curse's 8 m");
	const int Before = HOLZoneEffect::GetActiveZoneCount();
	const bool bLaid = HOLNecroCurse::LaySlow(1, FVector(0.0, 0.0, 0.0));
	T.AssertTrue(bLaid, "the slow zone is laid at the aimed point");
	T.AssertEquals(Before + 1, HOLZoneEffect::GetActiveZoneCount(), "the world holds one more active zone");
}

// GLORFINDEL-1010 (D1036): a mark above every enemy inside the curse's 8 m zone, none above the ones outside it. The radius is the zone's (HOLZoneEffect, one source); the marks
// are computed by HOLNecroCurse::CursedMarks. RED on the first commit (CursedMarks is a stub that returns no mark).
void Test_CurseMarksTheEnemiesInTheZoneOnly(FUnitTest& T)
{
	const float Radius = float(HOLZoneEffect::GetNecroCurseSlowRadiusCm());
	const FVector Centre(1000.0, 2000.0, 0.0);
	TArray<FVector> Enemies;
	Enemies.Add(FVector(1300.0, 2000.0, 10.0));  // 3 m: inside
	Enemies.Add(FVector(500.0, 2500.0, 0.0));    // 7.07 m: inside
	Enemies.Add(FVector(1600.0, 2600.0, 0.0));   // 8.49 m: outside
	Enemies.Add(FVector(1000.0, 3000.0, 0.0));   // 10 m: outside
	const TArray<FVector> Marks = HOLNecroCurse::CursedMarks(Centre, Radius, Enemies);
	T.AssertEquals(2, Marks.Num(), "two of the four enemies are inside the 8 m zone: two marks");
	if (Marks.Num() == 2)
	{
		T.AssertTrue(Math::IsNearlyEqual(Marks[0].Z, 10.0 + double(HOLNecroCurse::MarkHeightCm())), "the mark floats above the enemy's head, not on the ground");
		T.AssertTrue(Math::IsNearlyEqual(Marks[0].X, 1300.0) && Math::IsNearlyEqual(Marks[1].X, 500.0), "above the right enemies, in order");
	}
	TArray<FVector> Nobody;
	T.AssertEquals(0, HOLNecroCurse::CursedMarks(Centre, Radius, Nobody).Num(), "no enemy: no mark");
}

// GALADRIEL-1108 (D1036): the marks follow the enemies (seen 2026-12-08 on main: the mark stayed where the Lancier stood at the cast, 8 s, while he walked on). The marks are
// redrawn every refresh step for the zone's 8 s: not due before the step, due after it, due again one step later, none after the end (the state turns inactive). RED on the
// first commit (TickVisual is a stub that is never due).
void Test_CurseMarksAreRedrawnEveryStepForTheWholeZoneDuration(FUnitTest& T)
{
	const double Step = double(HOLNecroCurse::MarkRefreshSeconds());
	const double Duration = double(HOLZoneEffect::GetNecroCurseSlowDurationMs()) / 1000.0;
	FHOLCurseVisual Visual = HOLNecroCurse::StartVisual(7, FVector(0.0, 0.0, 0.0), 100.0, Duration);
	T.AssertTrue(Visual.bActive, "a cast starts an active visual");
	const bool bTooSoon = HOLNecroCurse::TickVisual(Visual, 100.0 + Step * 0.5);
	T.AssertFalse(bTooSoon, "half a step after the cast: nothing to redraw yet");
	const bool bFirst = HOLNecroCurse::TickVisual(Visual, 100.0 + Step + 0.01);
	T.AssertTrue(bFirst, "one step after the cast: the marks are redrawn on the enemies' new places");
	const bool bSame = HOLNecroCurse::TickVisual(Visual, 100.0 + Step + 0.02);
	T.AssertFalse(bSame, "the same instant again: not redrawn twice");
	const bool bSecond = HOLNecroCurse::TickVisual(Visual, 100.0 + Step * 2.0 + 0.02);
	T.AssertTrue(bSecond, "one more step: redrawn again");
	const bool bLate = HOLNecroCurse::TickVisual(Visual, 100.0 + Duration + 1.0);
	T.AssertFalse(bLate, "after the zone's duration: no more marks");
	T.AssertFalse(Visual.bActive, "and the visual is finished (the actor drops it)");
}

// GLORFINDEL-1805 (D964): the call CastNecroCurseNow makes after the weakening (HOLNecroCurse::LaySlowAfterCast): a cast that reached enemies lays the slow zone ONCE at
// the aimed point; a cast that reached nobody lays nothing; an unaimed cast of a Necromancer the world does not know lays nothing (no centre). RED on the first commit
// (LaySlowAfterCast is a stub that lays nothing).
void Test_CastNowLaysTheSlowOnlyWhenItReachedEnemies(FUnitTest& T)
{
	const int Slot = 1;
	const int NoSuchUnit = 987654;
	const int Start = HOLZoneEffect::GetActiveZoneCount();
	const bool bNobody = HOLNecroCurse::LaySlowAfterCast(Slot, 0, NoSuchUnit, true, FVector(500.0, 0.0, 0.0));
	T.AssertFalse(bNobody, "a cast that reached nobody lays no slow");
	T.AssertEquals(Start, HOLZoneEffect::GetActiveZoneCount(), "and the world holds no new zone");
	const bool bNoCentre = HOLNecroCurse::LaySlowAfterCast(Slot, 3, NoSuchUnit, false, FVector(0.0, 0.0, 0.0));
	T.AssertFalse(bNoCentre, "an unaimed cast of an unknown Necromancer has no centre: no slow");
	T.AssertEquals(Start, HOLZoneEffect::GetActiveZoneCount(), "and the world holds no new zone either");
	const bool bAimedCast = HOLNecroCurse::LaySlowAfterCast(Slot, 3, NoSuchUnit, true, FVector(500.0, 0.0, 0.0));
	T.AssertTrue(bAimedCast, "an aimed cast that cursed 3 enemies lays the slow at the point");
	T.AssertEquals(Start + 1, HOLZoneEffect::GetActiveZoneCount(), "one zone, one cast");
}
