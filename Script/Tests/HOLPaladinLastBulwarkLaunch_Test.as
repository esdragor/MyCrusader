// CELEBORN-1156 (prio:53; D36, D371; Docs/GDD/Factions/OrdreDeLAube/PaladinCommandant.md:31): the LAUNCH of the Paladin-Commander's level 10 ultimate "Dernier Rempart" (HOLLastBulwark::Launch in
// Script/Factions/HOLLastBulwark.as). The chain is the real one: the cast decision (level, living hero, cool-down), HOLLastBulwark::Plan (who), then HOLMorale::NativeApply of the effect on each
// protected unit's morale state (the C++ rule, HOLMoraleRules.cpp) and HOLMorale::NativeTick for its duration. Every expected value is COMPUTED by the code under test (Plan, CooldownMs, DurationSeconds).

void LaunchTestUnit(TArray<bool>& Own, TArray<bool>& Teammate, TArray<bool>& MutualAlly, TArray<float>& Distance, TArray<FHOLMoraleStateData>& States, bool bOwn, bool bTeammate, bool bMutualAlly, float DistanceCm)
{
	Own.Add(bOwn);
	Teammate.Add(bTeammate);
	MutualAlly.Add(bMutualAlly);
	Distance.Add(DistanceCm);
	States.Add(FHOLMoraleStateData());
}

// The hero's own unit, a teammate's and a mutual ally's inside the zone, an enemy inside it, a teammate's unit outside it.
void LaunchTestZone(TArray<bool>& Own, TArray<bool>& Teammate, TArray<bool>& MutualAlly, TArray<float>& Distance, TArray<FHOLMoraleStateData>& States)
{
	const float Inside = HOLLastBulwark::RadiusCm() * 0.5f;
	LaunchTestUnit(Own, Teammate, MutualAlly, Distance, States, true, false, false, Inside);
	LaunchTestUnit(Own, Teammate, MutualAlly, Distance, States, false, true, false, Inside);
	LaunchTestUnit(Own, Teammate, MutualAlly, Distance, States, false, false, true, Inside);
	LaunchTestUnit(Own, Teammate, MutualAlly, Distance, States, false, false, false, Inside);
	LaunchTestUnit(Own, Teammate, MutualAlly, Distance, States, false, true, false, HOLLastBulwark::RadiusCm() + 1.f);
}

// The launch poses the effect on exactly the units of HOLLastBulwark::Plan, and nowhere else (the enemy and the unit outside the zone stay bare).
void Test_LastBulwarkLaunchPosesTheEffectOnThePlanUnits(FUnitTest& T)
{
	TArray<bool> Own;
	TArray<bool> Teammate;
	TArray<bool> MutualAlly;
	TArray<float> Distance;
	TArray<FHOLMoraleStateData> States;
	LaunchTestZone(Own, Teammate, MutualAlly, Distance, States);
	const TArray<bool> Expected = HOLLastBulwark::Plan(Own, Teammate, MutualAlly, Distance);
	const int ExpectedCount = HOLLastBulwark::CountOf(Expected);
	T.AssertEquals(3, ExpectedCount, "the zone of this test protects three units (own, teammate, mutual ally)");

	const HOLLastBulwark::FHOLLastBulwarkLaunch Result = HOLLastBulwark::Launch(HOLLastBulwark::UnlockLevel(), true, 0, 5000, Own, Teammate, MutualAlly, Distance, States);
	T.AssertTrue(Result.bAccepted, "a level 10 living hero with no cool-down launches the ultimate");
	T.AssertEquals(ExpectedCount, Result.ProtectedCount, "the launch reports the units of the plan");
	if (States.Num() != Expected.Num())
		return;
	for (int I = 0; I < Expected.Num(); I++)
	{
		const bool bHas = HOLMorale::NativeHas(States[I], HOLLastBulwark::EffectId());
		T.AssertEquals(Expected[I], bHas, "unit " + I + " carries the effect exactly when the plan protects it");
	}
}

// The effect lasts the rule's duration (~10 s) on the real morale tick: still there just before, gone at the end.
void Test_LastBulwarkLaunchEffectLastsItsDuration(FUnitTest& T)
{
	TArray<bool> Own;
	TArray<bool> Teammate;
	TArray<bool> MutualAlly;
	TArray<float> Distance;
	TArray<FHOLMoraleStateData> States;
	LaunchTestZone(Own, Teammate, MutualAlly, Distance, States);
	HOLLastBulwark::Launch(HOLLastBulwark::UnlockLevel(), true, 0, 0, Own, Teammate, MutualAlly, Distance, States);
	if (States.Num() == 0)
		return;
	const int DurationMs = int(HOLLastBulwark::DurationSeconds() * 1000.f);
	T.AssertTrue(DurationMs > 0, "the effect has a duration");
	HOLMorale::NativeTick(States[0], DurationMs - 1000);
	T.AssertTrue(HOLMorale::NativeHas(States[0], HOLLastBulwark::EffectId()), "one second before its end the protection still stands");
	HOLMorale::NativeTick(States[0], 1000);
	T.AssertFalse(HOLMorale::NativeHas(States[0], HOLLastBulwark::EffectId()), "at its end the protection is gone");
}

// The cool-down is respected: the cast writes the end of the cool-down, a second cast before it is refused and poses nothing, a cast at its end goes through.
void Test_LastBulwarkLaunchRespectsTheCooldown(FUnitTest& T)
{
	TArray<bool> Own;
	TArray<bool> Teammate;
	TArray<bool> MutualAlly;
	TArray<float> Distance;
	TArray<FHOLMoraleStateData> States;
	LaunchTestZone(Own, Teammate, MutualAlly, Distance, States);
	const int Now = 20000;
	const HOLLastBulwark::FHOLLastBulwarkLaunch First = HOLLastBulwark::Launch(HOLLastBulwark::UnlockLevel(), true, 0, Now, Own, Teammate, MutualAlly, Distance, States);
	T.AssertTrue(HOLLastBulwark::CooldownMs() > 0, "the ultimate has a cool-down");
	T.AssertEquals(Now + HOLLastBulwark::CooldownMs(), First.NewCooldownEndMs, "the cast writes the end of its cool-down");

	TArray<bool> Own2;
	TArray<bool> Teammate2;
	TArray<bool> MutualAlly2;
	TArray<float> Distance2;
	TArray<FHOLMoraleStateData> States2;
	LaunchTestZone(Own2, Teammate2, MutualAlly2, Distance2, States2);
	const HOLLastBulwark::FHOLLastBulwarkLaunch Early = HOLLastBulwark::Launch(HOLLastBulwark::UnlockLevel(), true, First.NewCooldownEndMs, Now + 1000, Own2, Teammate2, MutualAlly2, Distance2, States2);
	T.AssertFalse(Early.bAccepted, "a second cast in the cool-down is refused");
	T.AssertEquals(HOLLastBulwark::RefusalCooldown(), Early.Refusal, "the refusal is the cool-down's");
	T.AssertEquals(First.NewCooldownEndMs, Early.NewCooldownEndMs, "a refused cast does not move the cool-down");
	T.AssertEquals(0, Early.ProtectedCount, "a refused cast protects nobody");
	if (States2.Num() > 0)
		T.AssertFalse(HOLMorale::NativeHas(States2[0], HOLLastBulwark::EffectId()), "a refused cast poses no effect");

	TArray<FHOLMoraleStateData> States3;
	LaunchTestZone(Own2, Teammate2, MutualAlly2, Distance2, States3);
	const HOLLastBulwark::FHOLLastBulwarkLaunch OnTime = HOLLastBulwark::Launch(HOLLastBulwark::UnlockLevel(), true, First.NewCooldownEndMs, First.NewCooldownEndMs, Own2, Teammate2, MutualAlly2, Distance2, States3);
	T.AssertTrue(OnTime.bAccepted, "at the very end of the cool-down the ultimate is ready again");
}

// Level 10 only, and a living hero: a lower level or a dead hero is refused with its own reason and poses nothing.
void Test_LastBulwarkLaunchNeedsLevelAndLivingHero(FUnitTest& T)
{
	TArray<bool> Own;
	TArray<bool> Teammate;
	TArray<bool> MutualAlly;
	TArray<float> Distance;
	TArray<FHOLMoraleStateData> States;
	LaunchTestZone(Own, Teammate, MutualAlly, Distance, States);
	const HOLLastBulwark::FHOLLastBulwarkLaunch Low = HOLLastBulwark::Launch(HOLLastBulwark::UnlockLevel() - 1, true, 0, 0, Own, Teammate, MutualAlly, Distance, States);
	T.AssertFalse(Low.bAccepted, "a hero one level short cannot launch it");
	T.AssertEquals(HOLLastBulwark::RefusalLevel(), Low.Refusal, "the refusal is the level's");
	const HOLLastBulwark::FHOLLastBulwarkLaunch Dead = HOLLastBulwark::Launch(HOLLastBulwark::UnlockLevel(), false, 0, 0, Own, Teammate, MutualAlly, Distance, States);
	T.AssertFalse(Dead.bAccepted, "a dead hero cannot launch it");
	T.AssertEquals(HOLLastBulwark::RefusalDead(), Dead.Refusal, "the refusal is the hero's death");
	if (States.Num() > 0)
		T.AssertFalse(HOLMorale::NativeHas(States[0], HOLLastBulwark::EffectId()), "neither refusal poses an effect");
}
