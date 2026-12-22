// SAURON-1125b (Dawn A7, D919): the RULE of the Knight's challenge, in script (D839: one source). The numbers (8 s, 8 m, 45 s) are the row
// KnightChallenge of Tools/Data/UnitAbilities.csv, read through HOLDawnValues; this file holds only the two relations the cast needs. The simulation
// (C++, UHOLUnitSubsystem::CastKnightChallenge) only writes the result on the Knight's combat fragment.
// SAURON-1330 (prio:42, D1058, Q-lices-valeurs-1410 Q2): percentage the Challenge radius grows once the Lices are applied (0 = as before); the Lices option is
// the engine's hol.Lices.Option (HOLDawnValues::LicesOption mirrors it).
const FConsoleVariable CVar_LicesChallengeRadiusPercent("hol.Lices.ChallengeRadiusPercent", 25);

namespace HOLKnightChallenge
{
	// The Challenge radius (cm) of a seat whose choice is State: the table row's radius, widened by the Lices once applied (HOLLices::ChallengeRadiusCm).
	int ChallengeRadiusCm(const FHOLSpecializationState& State)
	{
		return HOLLices::ChallengeRadiusCm(State, System::GetConsoleVariableIntValue("hol.Lices.Option"), HOLDawnValues::RadiusCm(), CVar_LicesChallengeRadiusPercent.GetInt());
	}

	// The same for the seat Slot of the server's board (the table radius when the board is absent).
	int ChallengeRadiusOfSlot(int Slot)
	{
		UHOLSpecializationBoardScript Seats = UHOLSpecializationBoardScript::Get();
		if (Seats == nullptr || Slot < 0)
			return HOLDawnValues::RadiusCm();
		return ChallengeRadiusCm(Seats.StateOf(Slot));
	}

	// The simulation step at which a challenge started at NowStep ends: the duration counted in whole steps.
	int64 EndStepOf(int64 NowStep, int DurationMs, int StepMs)
	{
		if (StepMs <= 0)
			return NowStep;
		return NowStep + int64(DurationMs / StepMs);
	}

	// The cast the Knight's button makes: the values of the table row (D839, one source), the end step by the rule above, then the C++ liaison
	// writes the Knight's combat fragment (it refuses another type, a dead Knight, another owner, a running cool-down).
	bool CastChallenge(UHOLUnitSubsystem Units, int UnitId, int RequiredOwner)
	{
		const int StepMs = HOLUnitAbilityRead::GetSimulationStepMs(Units);
		if (StepMs <= 0)
			return false;
		const int64 EndStep = EndStepOf(HOLUnitAbilityRead::GetSimulationStep(Units), HOLDawnValues::KnightChallengeDurationMs(), StepMs);
		return HOLUnitAbilityRead::CastKnightChallenge(Units, UnitId, RequiredOwner, EndStep, ChallengeRadiusOfSlot(RequiredOwner), HOLDawnValues::CooldownMs());
	}

	// FARAMIR-1800 (D919, D923): the CLIENT read of the challenge. The simulation keeps the cool-down on the Knight's combat fragment (server side); each accepted
	// cast also mirrors three numbers into the slot's replicated PowerCooldownEndMs (AHOLGameState::GetPowerCooldownEndMs; the Seal uses 0, the curse 7 for ANOTHER faction):
	// the cool-down end (the cell's seconds), the end of the 8 s of provocation (the ground ring) and the radius (cm). Limit: one mirror per slot, the LAST cast of any of its Knights.
	int MirrorCooldownIndex()
	{
		return 7;
	}

	int MirrorActiveIndex()
	{
		return 6;
	}

	int MirrorRadiusIndex()
	{
		return 5;
	}

	// Whole seconds left, rounded up, 0 once EndMs is reached (or never cast: 0).
	int SecondsLeft(int EndMs, int NowMs)
	{
		const int LeftMs = EndMs - NowMs;
		return LeftMs > 0 ? Math::IntegerDivisionTrunc(LeftMs + 999, 1000) : 0;
	}

	// The 8 s of provocation still run (the ring is drawn): the mirrored end is in the future.
	bool IsActive(int ActiveEndMs, int NowMs)
	{
		return ActiveEndMs > NowMs;
	}

	// The server writes an accepted cast into the slot's mirror (authority only; no effect on a client). The numbers are the table row, never typed here.
	// GLORFINDEL-1131 (prio:57, D1091): index 11 holds the id of the Knight that cast last (the ground ring follows only it). Stub (red commit): not written yet.
	int MirrorCasterIndex()
	{
		return 11;
	}

	// GLORFINDEL-1131: CasterId = the Knight that cast; NearestRechargeMs = the smallest cool-down left among the slot's living Knights (0 = one is ready),
	// UHOLUnitSubsystem::GetNearestKnightRechargeMs. Stub (red commit): still the last cast's own cool-down.
	void NoteCast(AHOLGameState State, int Slot, int NowMs, int CasterId, int NearestRechargeMs)
	{
		if (State == nullptr)
			return;
		State.SetPowerCooldownEndMs(Slot, MirrorCooldownIndex(), NearestRechargeMs > 0 ? NowMs + NearestRechargeMs : 0);
		State.SetPowerCooldownEndMs(Slot, MirrorCasterIndex(), CasterId);
		State.SetPowerCooldownEndMs(Slot, MirrorActiveIndex(), NowMs + HOLDawnValues::KnightChallengeDurationMs());
		State.SetPowerCooldownEndMs(Slot, MirrorRadiusIndex(), ChallengeRadiusOfSlot(Slot));
	}

	// The Knight may cast: alive, and its cool-down over.
	bool CanCast(bool bAlive, int CooldownMs)
	{
		return bAlive && CooldownMs <= 0;
	}
}
