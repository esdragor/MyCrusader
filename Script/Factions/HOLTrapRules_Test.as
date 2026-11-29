// Shadow Circle Trapper traps, pure rule (GDD § 13.5, D159). The announced ambush: alert first, then only who stayed is hit.

FHOLTrapValues TrapTestValues()
{
	FHOLTrapValues Values;
	Values.AlertMs = 1000;
	Values.RadiusCm = 300;
	Values.MaxActivePerTrapper = 3;
	Values.ImmunityMs = 5000;
	Values.SlowPercent = 60;
	return Values;
}

FHOLTrap TrapTestTrap()
{
	FHOLTrap Trap;
	Trap.Team = 1;
	Trap.X = 0.0;
	Trap.Y = 0.0;
	return Trap;
}

FHOLTrapUnit TrapTestUnit(int Id, int Team, bool bWorker, float X)
{
	FHOLTrapUnit Unit;
	Unit.Id = Id;
	Unit.Team = Team;
	Unit.bWorker = bWorker;
	Unit.X = X;
	Unit.Y = 0.0;
	return Unit;
}

// EFFECT: an enemy worker in the zone never starts the alert; an enemy soldier stepping in does, and the alert ends AlertMs later.
void Test_OnlyAFightingEnemyStartsTheAlert(FUnitTest& T)
{
	const FHOLTrapValues Values = TrapTestValues();
	TArray<FHOLTrapUnit> Units;
	Units.Add(TrapTestUnit(10, 2, true, 100.0));
	FHOLTrap Trap = HOLTrap::Step(TrapTestTrap(), Units, 0, Values);
	T.AssertEquals(-1, Trap.AlertEndsMs, "a worker alone does not trigger the trap");
	Units.Add(TrapTestUnit(11, 2, false, 100.0));
	Trap = HOLTrap::Step(Trap, Units, 400, Values);
	T.AssertEquals(1400, Trap.AlertEndsMs, "a soldier stepping in at 400 ms: the alert ends 1000 ms later");
	Trap = HOLTrap::Step(Trap, Units, 700, Values);
	T.AssertEquals(1400, Trap.AlertEndsMs, "a second step does not restart the alert");
}

// EFFECT: an allied unit neither starts the alert nor is hit.
void Test_AlliesNeitherTriggerNorGetHit(FUnitTest& T)
{
	const FHOLTrapValues Values = TrapTestValues();
	TArray<FHOLTrapUnit> Units;
	Units.Add(TrapTestUnit(10, 1, false, 100.0));
	FHOLTrap Trap = HOLTrap::Step(TrapTestTrap(), Units, 0, Values);
	T.AssertEquals(-1, Trap.AlertEndsMs, "an ally does not trigger the trap");
	Units.Add(TrapTestUnit(11, 2, false, 100.0));
	Trap = HOLTrap::Step(Trap, Units, 0, Values);
	TArray<FHOLTrapHit> Hits;
	Trap = HOLTrap::Resolve(Trap, Units, 1000, Values, Hits);
	T.AssertEquals(1, Hits.Num(), "only the enemy is hit");
	if (Hits.Num() == 1)
		T.AssertEquals(11, Hits[0].UnitId, "the hit unit is the enemy, not the ally");
}

// EFFECT: the unit that leaves the zone during the alert escapes; the one that stays is slowed, revealed and poisoned.
void Test_OnlyWhoStaysInTheZoneIsHit(FUnitTest& T)
{
	const FHOLTrapValues Values = TrapTestValues();
	TArray<FHOLTrapUnit> Units;
	Units.Add(TrapTestUnit(11, 2, false, 100.0));
	Units.Add(TrapTestUnit(12, 2, false, 150.0));
	FHOLTrap Trap = HOLTrap::Step(TrapTestTrap(), Units, 0, Values);
	Units[0].X = 900.0;
	TArray<FHOLTrapHit> Hits;
	Trap = HOLTrap::Resolve(Trap, Units, 1000, Values, Hits);
	T.AssertEquals(1, Hits.Num(), "one unit stayed, one left in time");
	if (Hits.Num() == 1)
	{
		T.AssertEquals(12, Hits[0].UnitId, "the unit that stayed is hit");
		T.AssertEquals(60, Hits[0].SlowPercent, "slowed by the value of the caller");
		T.AssertTrue(Hits[0].bRevealed, "revealed");
		T.AssertTrue(Hits[0].bPoisoned, "poisoned");
	}
	T.AssertTrue(Trap.bSpent, "the trap is spent after its effect");
}

// EFFECT: nothing happens before the alert ends, and a worker in the zone is never hit when a soldier sets the trap off.
void Test_NothingBeforeTheAlertEndsAndNeverTheWorkers(FUnitTest& T)
{
	const FHOLTrapValues Values = TrapTestValues();
	TArray<FHOLTrapUnit> Units;
	Units.Add(TrapTestUnit(10, 2, true, 100.0));
	Units.Add(TrapTestUnit(11, 2, false, 120.0));
	FHOLTrap Trap = HOLTrap::Step(TrapTestTrap(), Units, 0, Values);
	TArray<FHOLTrapHit> Hits;
	Trap = HOLTrap::Resolve(Trap, Units, 999, Values, Hits);
	T.AssertEquals(0, Hits.Num(), "the alert is not over yet: no hit");
	T.AssertFalse(Trap.bSpent, "and the trap is still armed");
	Trap = HOLTrap::Resolve(Trap, Units, 1000, Values, Hits);
	T.AssertEquals(1, Hits.Num(), "the alert is over: one hit, not two");
	if (Hits.Num() == 1)
		T.AssertEquals(11, Hits[0].UnitId, "the worker in the zone is never hit");
}

// EFFECT: the number of active traps is capped per Trapper; a cap of 0 means no trap can be placed.
void Test_ActiveTrapsAreCappedPerTrapper(FUnitTest& T)
{
	FHOLTrapValues Values = TrapTestValues();
	T.AssertTrue(HOLTrap::CanPlace(2, Values), "2 active traps of 3: one more can be placed");
	T.AssertFalse(HOLTrap::CanPlace(3, Values), "3 active traps of 3: the cap is reached");
	Values.MaxActivePerTrapper = 0;
	T.AssertFalse(HOLTrap::CanPlace(0, Values), "a cap of 0 means the traps are off");
}

// SAURON-1435b (line 16, the Trapper's caller): the placement goes through CanPlace. EFFECT: three traps are laid at the points asked, the fourth
// is refused and the Trapper's list stays at three.
void Test_TryPlaceLaysTrapsUpToTheCap(FUnitTest& T)
{
	const FHOLTrapValues Values = TrapTestValues();
	TArray<FHOLTrap> Traps;
	T.AssertTrue(HOLTrap::TryPlace(Traps, 1, 100.0, 200.0, Values), "first trap placed");
	T.AssertTrue(HOLTrap::TryPlace(Traps, 1, 300.0, 400.0, Values), "second trap placed");
	T.AssertTrue(HOLTrap::TryPlace(Traps, 1, 500.0, 600.0, Values), "third trap placed");
	T.AssertFalse(HOLTrap::TryPlace(Traps, 1, 700.0, 800.0, Values), "fourth trap refused: the cap of 3 is reached");
	T.AssertEquals(3, Traps.Num(), "the list holds the three traps laid");
	if (Traps.Num() == 3)
	{
		T.AssertEquals(1, Traps[1].Team, "the trap belongs to the Trapper's team");
		T.AssertTrue(Math::Abs(Traps[1].X - 300.0) < 0.01, "the second trap is at the asked X");
		T.AssertTrue(Math::Abs(Traps[1].Y - 400.0) < 0.01, "the second trap is at the asked Y");
		T.AssertEquals(-1, Traps[1].AlertEndsMs, "a new trap is armed, no alert yet");
	}
}

// EFFECT: a trap that has closed (spent) no longer counts against the cap, so the Trapper can lay another; a cap of 0 places nothing.
void Test_ASpentTrapFreesASlot(FUnitTest& T)
{
	FHOLTrapValues Values = TrapTestValues();
	TArray<FHOLTrap> Traps;
	HOLTrap::TryPlace(Traps, 1, 0.0, 0.0, Values);
	HOLTrap::TryPlace(Traps, 1, 1000.0, 0.0, Values);
	HOLTrap::TryPlace(Traps, 1, 2000.0, 0.0, Values);
	T.AssertEquals(3, HOLTrap::ActiveCount(Traps), "three armed traps are active");
	TArray<FHOLTrapUnit> Units;
	Units.Add(TrapTestUnit(11, 2, false, 100.0));
	TArray<FHOLTrapHit> Hits;
	Traps[0] = HOLTrap::Step(Traps[0], Units, 0, Values);
	Traps[0] = HOLTrap::Resolve(Traps[0], Units, 1000, Values, Hits);
	T.AssertEquals(2, HOLTrap::ActiveCount(Traps), "the spent trap is no longer active");
	T.AssertTrue(HOLTrap::TryPlace(Traps, 1, 3000.0, 0.0, Values), "a slot is free again: a new trap is placed");
	Values.MaxActivePerTrapper = 0;
	T.AssertFalse(HOLTrap::TryPlace(Traps, 1, 4000.0, 0.0, Values), "a cap of 0 means the traps are off: nothing placed");
}

// The row of a type in a CSV text: the line that starts with "<Name>,". Empty when absent.
FString TrapTestRowText(const FString& Text, const FString& TypeName)
{
	TArray<FString> Lines;
	Text.ParseIntoArray(Lines, "\n");
	for (int Line = 0; Line < Lines.Num(); Line++)
	{
		if (Lines[Line].StartsWith(TypeName + ","))
			return Lines[Line];
	}
	return "";
}

// SAURON-1435b (D159): the Trapper unit is in the unit table with a modest crossbow (a Ranged attack, shorter reach than the Crossbowman), the
// Shadow faction alone, and its name in the three .po files. PROVISIONAL figures (D345, Placeholders.txt): only the SHAPE is asserted.
void Test_TrapperUnitRowHasACrossbow(FUnitTest& T)
{
	FString UnitText;
	const bool bRead = HOLMatchConfigRead::LoadProjectFileText("Tools/Data/UnitTypes.csv", UnitText);
	T.AssertTrue(bRead, "Tools/Data/UnitTypes.csv is there");
	if (!bRead)
		return;
	const FString Row = TrapTestRowText(UnitText, "Trapper");
	T.AssertTrue(Row.Len() > 0, "Trapper: the line is in UnitTypes.csv");
	T.AssertTrue(Row.Contains(",Piégeur,"), "Trapper: the GDD display name Piégeur");
	T.AssertTrue(Row.Contains(",Shadow,"), "Trapper: the faction column is the Shadow circle alone");
	T.AssertTrue(Row.Contains(",Ranged,"), "Trapper: a Ranged attack (the crossbow, GDD 13.5)");
	TArray<FString> Cultures;
	Cultures.Add("fr");
	Cultures.Add("en");
	Cultures.Add("ja");
	for (int Culture = 0; Culture < Cultures.Num(); Culture++)
	{
		FString PoText;
		const bool bPo = HOLMatchConfigRead::LoadProjectFileText("Content/Localization/Game/" + Cultures[Culture] + "/Game.po", PoText);
		T.AssertTrue(bPo && PoText.Contains("msgctxt \"HOLGameNames,Trapper\""), Cultures[Culture] + ": Game.po has the Trapper name key");
	}
}

// EFFECT: the slow never reaches 100 percent (no total immobilisation), whatever the value given.
void Test_TheSlowNeverFreezesAUnit(FUnitTest& T)
{
	FHOLTrapValues Values = TrapTestValues();
	Values.SlowPercent = 100;
	TArray<FHOLTrapUnit> Units;
	Units.Add(TrapTestUnit(11, 2, false, 100.0));
	FHOLTrap Trap = HOLTrap::Step(TrapTestTrap(), Units, 0, Values);
	TArray<FHOLTrapHit> Hits;
	Trap = HOLTrap::Resolve(Trap, Units, 1000, Values, Hits);
	T.AssertEquals(1, Hits.Num(), "the unit in the zone is hit");
	if (Hits.Num() == 1)
		T.AssertTrue(Hits[0].SlowPercent < 100, "a slow of 100 percent is cut below 100: never frozen");
	T.AssertEquals(0, HOLTrap::ClampSlow(-20), "a negative slow is 0");
}

// EFFECT: a unit just hit is immune to the next trap until ImmunityMs has passed, then it can be hit again.
void Test_AUnitJustHitIsImmuneForAWhile(FUnitTest& T)
{
	const FHOLTrapValues Values = TrapTestValues();
	TArray<FHOLTrapUnit> Units;
	Units.Add(TrapTestUnit(11, 2, false, 100.0));
	FHOLTrap First = HOLTrap::Step(TrapTestTrap(), Units, 0, Values);
	TArray<FHOLTrapHit> Hits;
	First = HOLTrap::Resolve(First, Units, 1000, Values, Hits);
	T.AssertEquals(1, Hits.Num(), "the first trap hits");
	Units = HOLTrap::GrantImmunity(Units, Hits, 1000, Values);
	FHOLTrap Second = HOLTrap::Step(TrapTestTrap(), Units, 2000, Values);
	Second = HOLTrap::Resolve(Second, Units, 3000, Values, Hits);
	T.AssertEquals(0, Hits.Num(), "2 s after the first hit: immune, the second trap hits nobody");
	FHOLTrap Third = HOLTrap::Step(TrapTestTrap(), Units, 6000, Values);
	Third = HOLTrap::Resolve(Third, Units, 7000, Values, Hits);
	T.AssertEquals(1, Hits.Num(), "after the immunity (6000 ms): hit again");
}

FHOLTrapValues TrapEffectValues()
{
	FHOLTrapValues Values = TrapTestValues();
	Values.SlowMs = 4000;
	Values.RevealMs = 6000;
	Values.PoisonMs = 3000;
	Values.PoisonDamage = 2;
	Values.PoisonTickMs = 1000;
	return Values;
}

// Runs the real chain: alert at 400 ms, resolve at 1400 ms with unit 11 (enemy soldier) in the zone and unit 12 (enemy, far) out of it.
TArray<FHOLTrapEffect> TrapEffectsAfterAHit(const FHOLTrapValues& Values)
{
	TArray<FHOLTrapUnit> Units;
	Units.Add(TrapTestUnit(11, 2, false, 100.0));
	Units.Add(TrapTestUnit(12, 2, false, 5000.0));
	FHOLTrap Trap = HOLTrap::Step(TrapTestTrap(), Units, 400, Values);
	TArray<FHOLTrapHit> Hits;
	Trap = HOLTrap::Resolve(Trap, Units, 1400, Values, Hits);
	TArray<FHOLTrapEffect> Effects;
	return HOLTrap::ApplyHits(Effects, Hits, 1400, Values);
}

// EFFECT: the hit unit is slowed (never frozen) for SlowMs then back to full speed, revealed for RevealMs; a unit outside the zone is untouched.
void Test_HitSlowsAndRevealsUntilExpiry(FUnitTest& T)
{
	const FHOLTrapValues Values = TrapEffectValues();
	const TArray<FHOLTrapEffect> Effects = TrapEffectsAfterAHit(Values);
	const int HitSlow = HOLTrap::SpeedPercentOf(Effects, 11, 5399);
	const int HitSlowOver = HOLTrap::SpeedPercentOf(Effects, 11, 5400);
	const int Missed = HOLTrap::SpeedPercentOf(Effects, 12, 2000);
	T.AssertEquals(40, HitSlow, "a unit hit by the trap runs at 100 - SlowPercent while the slow lasts");
	T.AssertEquals(100, HitSlowOver, "the slow ends exactly SlowMs after the hit");
	T.AssertEquals(100, Missed, "a unit outside the zone is not slowed");
	T.AssertTrue(HOLTrap::IsRevealed(Effects, 11, 7399), "the hit unit is revealed while RevealMs lasts");
	T.AssertFalse(HOLTrap::IsRevealed(Effects, 11, 7400), "the reveal ends RevealMs after the hit");
	T.AssertFalse(HOLTrap::IsRevealed(Effects, 12, 2000), "a unit outside the zone is not revealed");
}

// EFFECT: the poison does a little damage per tick, each tick paid once, and never kills (the trap prepares, D159).
void Test_PoisonTicksOnceAndNeverKills(FUnitTest& T)
{
	const FHOLTrapValues Values = TrapEffectValues();
	TArray<FHOLTrapEffect> Effects = TrapEffectsAfterAHit(Values);
	const int First = HOLTrap::PoisonDamageNow(Effects, 11, 3400, 100, Values);
	const int Again = HOLTrap::PoisonDamageNow(Effects, 11, 3400, 100, Values);
	const int Rest = HOLTrap::PoisonDamageNow(Effects, 11, 10000, 100, Values);
	const int Spared = HOLTrap::PoisonDamageNow(Effects, 12, 10000, 100, Values);
	T.AssertEquals(4, First, "two ticks (2400, 3400 ms) of 2 damage are due at 3400 ms");
	T.AssertEquals(0, Again, "a tick already paid is not paid twice");
	T.AssertEquals(2, Rest, "the last tick (4400 ms) is the only one left after the poison ends");
	T.AssertEquals(0, Spared, "a unit outside the zone takes no poison");
	TArray<FHOLTrapEffect> Fresh = TrapEffectsAfterAHit(Values);
	const int Capped = HOLTrap::PoisonDamageNow(Fresh, 11, 10000, 3, Values);
	T.AssertEquals(2, Capped, "the poison leaves at least 1 health (3 health, 6 damage due: 2 taken)");
}

// A value of 0 turns that effect off (D345: nothing is chosen here).
void Test_ZeroDurationsMeanNoEffect(FUnitTest& T)
{
	FHOLTrapValues Values = TrapTestValues();
	const TArray<FHOLTrapEffect> Effects = TrapEffectsAfterAHit(Values);
	const int Speed = HOLTrap::SpeedPercentOf(Effects, 11, 1500);
	T.AssertEquals(100, Speed, "SlowMs = 0: the hit does not slow");
	T.AssertFalse(HOLTrap::IsRevealed(Effects, 11, 1500), "RevealMs = 0: the hit does not reveal");
}
