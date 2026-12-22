// SAURON-1125b (Dawn A7, D919): the rule of the Knight's challenge (HOLKnightChallenge). The duration comes from the table row, never copied.

// 8000 ms at 50 ms a step is 160 steps: the end step is CALCULATED by the rule.
void Test_KnightChallengeEndStep(FUnitTest& T)
{
	const int64 End = HOLKnightChallenge::EndStepOf(1000, 8000, 50);
	T.AssertEquals(int64(1160), End, "8000 ms at 50 ms a step: 160 steps after the cast");
	const int64 EndTable = HOLKnightChallenge::EndStepOf(200, HOLDawnValues::KnightChallengeDurationMs(), 50);
	T.AssertTrue(EndTable > 200, "the duration of the table row lasts at least one step");
	const int64 EndLater = HOLKnightChallenge::EndStepOf(300, HOLDawnValues::KnightChallengeDurationMs(), 50);
	T.AssertEquals(EndTable + 100, EndLater, "the end moves with the cast step, one for one");
}

// The Knight casts only alive and with its cool-down over; the table's cool-down outlasts the challenge.
void Test_KnightChallengeCanCast(FUnitTest& T)
{
	T.AssertTrue(HOLKnightChallenge::CanCast(true, 0), "alive, cool-down over");
	T.AssertFalse(HOLKnightChallenge::CanCast(true, 1), "cool-down running");
	T.AssertFalse(HOLKnightChallenge::CanCast(false, 0), "dead");
	T.AssertTrue(HOLDawnValues::CooldownMs() > HOLDawnValues::KnightChallengeDurationMs(), "the cool-down outlasts the challenge");
}

// FARAMIR-1800: the client read. An accepted cast writes the cool-down end, the provocation end and the radius into the slot's replicated mirror; the values are
// the table row's (UnitAbilities.csv KnightChallenge), the expected ones are computed here from the same row by plain arithmetic.
// RED on the first commit (NoteCast, SecondsLeft and IsActive are stubs).
void Test_KnightChallengeMirror(FUnitTest& T)
{
	const int Now = 100000;
	const int Slot = 1;
	T.AssertTrue(HOLKnightChallenge::MirrorCooldownIndex() != 0, "the cool-down index is not the Seal's");
	T.AssertTrue(HOLKnightChallenge::MirrorCooldownIndex() != HOLKnightChallenge::MirrorActiveIndex(), "the indices differ");

	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "a test world is created");
	if (TestWorld == nullptr)
		return;
	AHOLGameState State = HOLTestWorld::SpawnGameState(TestWorld, 0, 0);
	T.AssertTrue(State != nullptr, "game state");
	if (State != nullptr)
	{
		T.AssertEquals(0, State.GetPowerCooldownEndMs(Slot, HOLKnightChallenge::MirrorCooldownIndex()), "a challenge never cast is ready");
		HOLKnightChallenge::NoteCast(State, Slot, Now, 5, HOLDawnValues::CooldownMs());
		const int CooldownEnd = State.GetPowerCooldownEndMs(Slot, HOLKnightChallenge::MirrorCooldownIndex());
		const int ActiveEnd = State.GetPowerCooldownEndMs(Slot, HOLKnightChallenge::MirrorActiveIndex());
		T.AssertEquals(Now + HOLDawnValues::CooldownMs(), CooldownEnd, "the cool-down end is the cast plus the table's cool-down");
		T.AssertEquals(Now + HOLDawnValues::KnightChallengeDurationMs(), ActiveEnd, "the provocation end is the cast plus the table's duration");
		T.AssertEquals(HOLDawnValues::RadiusCm(), State.GetPowerCooldownEndMs(Slot, HOLKnightChallenge::MirrorRadiusIndex()), "the radius is the table's");
		T.AssertEquals(0, State.GetPowerCooldownEndMs(0, HOLKnightChallenge::MirrorCooldownIndex()), "another slot is untouched");
		T.AssertEquals(0, State.GetPowerCooldownEndMs(Slot, 0), "the Seal of Light's index is untouched");

		const int FullSeconds = (HOLDawnValues::CooldownMs() + 999) / 1000;
		T.AssertEquals(FullSeconds, HOLKnightChallenge::SecondsLeft(CooldownEnd, Now), "just after the cast the whole cool-down shows, rounded up");
		T.AssertEquals(1, HOLKnightChallenge::SecondsLeft(CooldownEnd, CooldownEnd - 1), "one millisecond left shows 1 s");
		T.AssertEquals(0, HOLKnightChallenge::SecondsLeft(CooldownEnd, CooldownEnd), "ready at the end");
		T.AssertEquals(0, HOLKnightChallenge::SecondsLeft(0, Now), "never cast: ready");

		T.AssertTrue(HOLKnightChallenge::IsActive(ActiveEnd, Now), "the ring shows at the cast");
		T.AssertTrue(HOLKnightChallenge::IsActive(ActiveEnd, ActiveEnd - 1), "the ring shows until the last millisecond of the challenge");
		T.AssertFalse(HOLKnightChallenge::IsActive(ActiveEnd, ActiveEnd), "the ring is gone when the challenge ends");
		T.AssertFalse(HOLKnightChallenge::IsActive(0, Now), "never cast: no ring");

		// GLORFINDEL-1131 (prio:57, D1091): several Knights. A cast at 0 s; B casts at 10 s: the simulation says A has 35 s left (the nearest recharge), so the cell
		// shows 45 s (A's end), not 55 s (B's cast + 45 s), and the ring follows B alone (the caster id, index 11).
		const int KnightB = 8;
		HOLKnightChallenge::NoteCast(State, Slot, 10000, KnightB, HOLDawnValues::CooldownMs() - 10000);
		T.AssertEquals(HOLDawnValues::CooldownMs(), State.GetPowerCooldownEndMs(Slot, HOLKnightChallenge::MirrorCooldownIndex()), "B casts 10 s after A: the cell shows A's recharge (45 s), not 55 s");
		T.AssertEquals(KnightB, State.GetPowerCooldownEndMs(Slot, HOLKnightChallenge::MirrorCasterIndex()), "the ring follows the Knight that cast");
		T.AssertEquals(10000 + HOLDawnValues::KnightChallengeDurationMs(), State.GetPowerCooldownEndMs(Slot, HOLKnightChallenge::MirrorActiveIndex()), "the provocation end is B's cast plus the duration");
		HOLKnightChallenge::NoteCast(State, Slot, 20000, 9, 0);
		T.AssertEquals(0, State.GetPowerCooldownEndMs(Slot, HOLKnightChallenge::MirrorCooldownIndex()), "another living Knight never cast (nearest recharge 0): the cell is ready");
		T.AssertTrue(HOLKnightChallenge::MirrorCasterIndex() != HOLKnightChallenge::MirrorCooldownIndex() && HOLKnightChallenge::MirrorCasterIndex() != HOLKnightChallenge::MirrorActiveIndex() && HOLKnightChallenge::MirrorCasterIndex() != HOLKnightChallenge::MirrorRadiusIndex(), "the caster index is its own");
	}
	HOLTestWorld::DestroyTestWorld(TestWorld);
}
