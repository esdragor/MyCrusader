// CELEBORN-1530 (D839, D838; Q-necro-drain-1445 default B): the life drain of the Necromancer's curse, the RULE in script (HOLNecroDrain in HOLNecroCurse.as). The numbers come from
// the cvars hol.Necro.DrainHpPerSec / DrainMaxTargets (read by the rule, never retyped here). The Mass bindings (HOLUnitScript::GetUnitHealth / DrainUnitHealth) need a simulated
// unit, which the script test world has not (no Mass): their effect is the live run's, see the report.
// RED on the first commit (Plan takes nothing, Healed heals nothing, Start / Tick never make a drain due).

// Targets of various health, nearest first.
TArray<float> DrainTargets(int Count, float Health)
{
	TArray<float> Result;
	for (int I = 0; I < Count; I++)
		Result.Add(Health);
	return Result;
}

float SumOf(const TArray<float>& Values)
{
	float Total = 0.f;
	for (int I = 0; I < Values.Num(); I++)
		Total += Values[I];
	return Total;
}

// One second takes the cvar's HP from each enemy in range of the nearest ones: effect = the enemies' health goes down, the Necromancer's goes up by the sum.
void Test_DrainTakesFromTheNearestAndHealsTheSum(FUnitTest& T)
{
	const float Hp = HOLNecroDrain::HpPerSecond();
	const int Max = HOLNecroDrain::MaxTargets();
	T.AssertTrue(HOLNecroDrain::IsOn(), "the default design is B: the drain is on");
	T.AssertTrue(Hp > 0.f && Max > 0, "the cvars give a positive drain and a target count");
	TArray<float> Targets = DrainTargets(Max + 3, 40.f);
	const TArray<float> Taken = HOLNecroDrain::Plan(Hp, Max, Targets);
	T.AssertEquals(Targets.Num(), Taken.Num(), "one answer per target");
	if (Taken.Num() != Targets.Num())
		return;
	int Touched = 0;
	for (int I = 0; I < Taken.Num(); I++)
	{
		if (Taken[I] > 0.f)
			Touched++;
	}
	T.AssertEquals(Max, Touched, "only the nearest DrainMaxTargets lose health");
	T.AssertTrue(Math::IsNearlyEqual(Taken[0], Hp), "the nearest loses the drain's health per second");
	T.AssertTrue(Math::IsNearlyEqual(Taken[Max], 0.f), "the first target beyond the count is left alone");
	const float Total = SumOf(Taken);
	T.AssertTrue(Math::IsNearlyEqual(Total, Hp * float(Max)), "the sum taken is HP times the targets reached");
	T.AssertTrue(Math::IsNearlyEqual(HOLNecroDrain::Healed(Total, 10.f, 70.f), Total), "the Necromancer heals by the whole sum when he has the room");
}

// Bounds: a target never loses more than it has; the Necromancer never goes above his maximum.
void Test_DrainBounds(FUnitTest& T)
{
	const float Hp = HOLNecroDrain::HpPerSecond();
	TArray<float> Weak;
	Weak.Add(Hp * 0.5f);
	Weak.Add(0.f);
	const TArray<float> Taken = HOLNecroDrain::Plan(Hp, 5, Weak);
	T.AssertEquals(2, Taken.Num(), "one answer per target");
	if (Taken.Num() == 2)
	{
		T.AssertTrue(Math::IsNearlyEqual(Taken[0], Hp * 0.5f), "a target with less than the drain gives all it has, not more");
		T.AssertTrue(Math::IsNearlyEqual(Taken[1], 0.f), "a target at 0 gives nothing");
	}
	T.AssertTrue(Math::IsNearlyEqual(HOLNecroDrain::Healed(9.f, 68.f, 70.f), 2.f), "a Necromancer 2 below his maximum heals 2 of the 9 taken");
	T.AssertTrue(Math::IsNearlyEqual(HOLNecroDrain::Healed(9.f, 70.f, 70.f), 0.f), "a full Necromancer heals nothing");
	T.AssertTrue(Math::IsNearlyEqual(HOLNecroDrain::Healed(0.f, 10.f, 70.f), 0.f), "nothing taken, nothing healed");
	const TArray<float> None = HOLNecroDrain::Plan(Hp, 5, DrainTargets(0, 0.f));
	T.AssertEquals(0, None.Num(), "no enemy: no answer");
}

// The drain lasts the zone's 8 s, one second at a time: not due before the second, due after it, once, again a second later, none after the end.
void Test_DrainIsDueEverySecondForTheZoneDuration(FUnitTest& T)
{
	const double Step = double(HOLNecroDrain::IntervalSeconds());
	const double Duration = double(HOLZoneEffect::GetNecroCurseSlowDurationMs()) / 1000.0;
	FHOLNecroDrain Drain = HOLNecroDrain::Start(7, FVector(0.0, 0.0, 0.0), 100.0, Duration);
	T.AssertTrue(Drain.bActive, "a cast starts an active drain");
	const bool bTooSoon = HOLNecroDrain::Tick(Drain, 100.0 + Step * 0.5);
	T.AssertFalse(bTooSoon, "half a second after the cast: nothing taken yet");
	const bool bFirst = HOLNecroDrain::Tick(Drain, 100.0 + Step + 0.01);
	T.AssertTrue(bFirst, "one second after the cast: the first drain is due");
	const bool bSame = HOLNecroDrain::Tick(Drain, 100.0 + Step + 0.02);
	T.AssertFalse(bSame, "the same instant again: not drained twice");
	const bool bSecond = HOLNecroDrain::Tick(Drain, 100.0 + Step * 2.0 + 0.02);
	T.AssertTrue(bSecond, "one second more: drained again");
	int Due = 2;
	for (double Now = 100.0 + Step * 3.0; Now <= 100.0 + Duration; Now += Step)
	{
		if (HOLNecroDrain::Tick(Drain, Now + 0.05))
			Due++;
	}
	T.AssertTrue(Due >= int(Duration) - 1 && Due <= int(Duration), "about one drain per second over the zone's duration");
	const bool bLate = HOLNecroDrain::Tick(Drain, 100.0 + Duration + 1.0);
	T.AssertFalse(bLate, "after the zone's duration: no more drain");
	T.AssertFalse(Drain.bActive, "and the drain is finished (the actor drops it)");
}
