// CELEBORN-0955 (D839, D838; D36, D371, Diplomatie.md prio:53; Docs/GDD/Factions/OrdreDeLAube/PaladinCommandant.md:31): the rule of the Paladin-Commander's level 10 ultimate "Dernier Rempart"
// (HOLLastBulwark in Script/Factions/HOLLastBulwark.as). For ~10 s the allies in a large zone around the hero cannot drop under 1 HP; at the end they recover part of the damage taken during the effect.
// The rule is written ALLIES-FIRST like the auras of 67bb8c8f3: the hero's own units, his teammates' units and the units of his MUTUAL allies are protected; enemies, neutrals and one-way
// allies are not. Every value (zone radius, duration, heal share, floor) is READ from the rule, never retyped here; the answers are computed by the code under test.
// RED on the first commit (the rule is a stub: nobody is protected, nothing is prevented, nothing is healed).

// One unit of the zone: relation to the hero and distance to him (cm).
void LastBulwarkUnit(TArray<bool>& Own, TArray<bool>& Teammate, TArray<bool>& MutualAlly, TArray<float>& Distance, bool bOwn, bool bTeammate, bool bMutualAlly, float DistanceCm)
{
	Own.Add(bOwn);
	Teammate.Add(bTeammate);
	MutualAlly.Add(bMutualAlly);
	Distance.Add(DistanceCm);
}

// Effect: in one zone, the hero's own unit, a teammate's unit and a mutual ally's unit are protected; an enemy, a neutral and a one-way ally (neither teammate nor mutual) are not; a protected-kind
// unit OUTSIDE the zone is not either.
void Test_LastBulwarkProtectsOwnTeammatesAndMutualAlliesInTheZone(FUnitTest& T)
{
	const float Radius = HOLLastBulwark::RadiusCm();
	T.AssertTrue(Radius > 0.f, "the zone has a real radius");
	const float Inside = Radius * 0.5f;
	TArray<bool> Own;
	TArray<bool> Teammate;
	TArray<bool> MutualAlly;
	TArray<float> Distance;
	LastBulwarkUnit(Own, Teammate, MutualAlly, Distance, true, false, false, Inside);  // 0 own unit
	LastBulwarkUnit(Own, Teammate, MutualAlly, Distance, false, true, false, Inside);  // 1 teammate's unit
	LastBulwarkUnit(Own, Teammate, MutualAlly, Distance, false, false, true, Inside);  // 2 mutual ally's unit
	LastBulwarkUnit(Own, Teammate, MutualAlly, Distance, false, false, false, Inside); // 3 enemy / neutral / one-way ally
	LastBulwarkUnit(Own, Teammate, MutualAlly, Distance, false, true, false, Radius + 1.f); // 4 teammate's unit just outside the zone
	LastBulwarkUnit(Own, Teammate, MutualAlly, Distance, true, false, false, Radius);  // 5 own unit exactly on the edge: inside
	const TArray<bool> Protected = HOLLastBulwark::Plan(Own, Teammate, MutualAlly, Distance);
	T.AssertEquals(Own.Num(), Protected.Num(), "one answer per unit");
	if (Protected.Num() != Own.Num())
		return;
	T.AssertTrue(Protected[0], "the hero's own unit in the zone is protected");
	T.AssertTrue(Protected[1], "a teammate's unit in the zone is protected");
	T.AssertTrue(Protected[2], "a mutual ally's unit in the zone is protected");
	T.AssertFalse(Protected[3], "a unit that is neither own, teammate nor mutual ally is not protected");
	T.AssertFalse(Protected[4], "a teammate's unit outside the zone is not protected");
	T.AssertTrue(Protected[5], "a unit exactly on the edge of the zone is inside");
	T.AssertEquals(4, HOLLastBulwark::CountOf(Protected), "four units protected in this zone");
}

// A list shorter than the others (a unit without its relation or distance) is left alone, no crash.
void Test_LastBulwarkLeavesAnUnknownUnitAlone(FUnitTest& T)
{
	TArray<bool> Own;
	Own.Add(true);
	Own.Add(true);
	TArray<bool> Teammate;
	Teammate.Add(false);
	TArray<bool> MutualAlly;
	MutualAlly.Add(false);
	TArray<float> Distance;
	Distance.Add(0.f);
	const TArray<bool> Protected = HOLLastBulwark::Plan(Own, Teammate, MutualAlly, Distance);
	T.AssertEquals(2, Protected.Num(), "one answer per unit of the first list");
	if (Protected.Num() != 2)
		return;
	T.AssertTrue(Protected[0], "the complete unit is protected");
	T.AssertFalse(Protected[1], "the unit without its data is left alone");
}

// Effect on health: a lethal blow on a protected unit leaves it at the floor (1 HP), a blow that does not kill is untouched, and an unprotected unit dies as usual.
void Test_LastBulwarkLethalBlowLeavesTheFloor(FUnitTest& T)
{
	const float Floor = HOLLastBulwark::FloorHealth();
	T.AssertEquals(1.f, Floor, "the fiche's floor is 1 HP");
	const float Health = 100.f;
	const float LethalApplied = HOLLastBulwark::DamageApplied(Health, 500.f, true);
	T.AssertEquals(Floor, Health - LethalApplied, "a protected unit hit for 500 is left at the floor");
	const float SmallApplied = HOLLastBulwark::DamageApplied(Health, 30.f, true);
	T.AssertEquals(30.f, SmallApplied, "a blow that does not reach the floor is applied whole");
	const float ExactApplied = HOLLastBulwark::DamageApplied(Health, Health, true);
	T.AssertEquals(Floor, Health - ExactApplied, "a blow equal to the health still leaves the floor");
	const float UnprotectedApplied = HOLLastBulwark::DamageApplied(Health, 500.f, false);
	T.AssertEquals(500.f, UnprotectedApplied, "an unprotected unit takes the whole blow (and dies)");
	const float AtFloorApplied = HOLLastBulwark::DamageApplied(Floor, 40.f, true);
	T.AssertEquals(0.f, AtFloorApplied, "a protected unit already at the floor takes nothing");
	const float DeadApplied = HOLLastBulwark::DamageApplied(0.f, 40.f, true);
	T.AssertEquals(40.f, DeadApplied, "the effect does not save a unit that is already dead");
}

// The whole effect through the real chain DamageApplied -> HealAtEnd: three blows of 60 on a 100 HP protected unit leave it at 1 HP having taken 99; at the end it recovers the rule's share of the
// 99 damage taken, never above what it lacks; the unit that was not protected got nothing from the chain.
void Test_LastBulwarkEndHealIsAShareOfTheDamageTaken(FUnitTest& T)
{
	const float MaxHealth = 200.f;
	float Health = 100.f;
	float Taken = 0.f;
	for (int Blow = 0; Blow < 3; Blow++)
	{
		const float Applied = HOLLastBulwark::DamageApplied(Health, 60.f, true);
		Health -= Applied;
		Taken += Applied;
	}
	T.AssertEquals(HOLLastBulwark::FloorHealth(), Health, "after three blows the protected unit stands at the floor");
	T.AssertEquals(99.f, Taken, "it took the 99 that brought it to the floor");
	const float Heal = HOLLastBulwark::HealAtEnd(Taken, Health, MaxHealth);
	const float Expected = Taken * float(HOLLastBulwark::HealPercent()) / 100.f;
	T.AssertTrue(HOLLastBulwark::HealPercent() > 0, "the end heal is a real share");
	T.AssertTrue(Heal > 0.f, "the unit recovers part of the damage at the end");
	T.AssertEquals(Expected, Heal, "the end heal is the rule's share of the damage taken");
	T.AssertTrue(Heal < Taken, "it recovers only PART of the damage, not all of it");
}

// The end heal never goes above the maximum health, and a unit that died anyway (it was not protected) is not raised.
void Test_LastBulwarkEndHealNeverOverhealsNorRaisesTheDead(FUnitTest& T)
{
	T.AssertEquals(3.f, HOLLastBulwark::HealAtEnd(1000.f, 97.f, 100.f), "a nearly full unit gets only what it lacks");
	T.AssertEquals(0.f, HOLLastBulwark::HealAtEnd(1000.f, 100.f, 100.f), "a full unit gets nothing");
	T.AssertEquals(0.f, HOLLastBulwark::HealAtEnd(1000.f, 0.f, 100.f), "a dead unit is not raised");
	T.AssertEquals(0.f, HOLLastBulwark::HealAtEnd(0.f, 1.f, 100.f), "no damage taken, nothing to recover");
	T.AssertEquals(0.f, HOLLastBulwark::HealAtEnd(50.f, 1.f, 0.f), "a unit without a maximum gains nothing");
}

// The fiche's figures are the defaults of the cvars: ~10 s, a floor of 1 HP (above); the zone is "large" (more than the Banner's reach of a few metres) and the heal is a partial share.
void Test_LastBulwarkDefaultsFollowTheFiche(FUnitTest& T)
{
	T.AssertEquals(10.f, HOLLastBulwark::DurationSeconds(), "the default duration is the fiche's ~10 seconds");
	T.AssertTrue(HOLLastBulwark::RadiusCm() >= 1500.f, "the default zone is large (at least 15 m)");
	T.AssertTrue(HOLLastBulwark::HealPercent() > 0 && HOLLastBulwark::HealPercent() < 100, "the default heal is a partial share");
}
