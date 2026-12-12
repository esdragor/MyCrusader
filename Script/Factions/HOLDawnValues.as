// The numbers of the Dawn's Honor gauge and of the Knight's challenge (D859, AubeInProgress.md). ONE source (D839): a constant of a
// file is not visible from another file, so each value is a function of the namespace; Tools/Data/ValueSheet.csv points at each
// of them (locator on the `return`). Nothing here decides a rule: the gauge rules are HOLFactionResource, the zone and cool-down
// rules are HOLGroundAbility; they take these values as parameters. Tested in Script/Tests/HOLDawnValues_Test.as.
namespace HOLDawnValues
{
	// The Honor gauge: cap, value at the start of a match.
	int HonorCap()
	{
		return 100;
	}

	int HonorStart()
	{
		return 0;
	}

	// Honor gained by accepting a duel, by winning it; Honor lost by refusing one.
	int HonorDuelAccept()
	{
		return 10;
	}

	int HonorDuelWin()
	{
		return 30;
	}

	int HonorDuelRefuse()
	{
		return 5;
	}

	// Combat: Honor per kill made within HonorKillRadiusCm (cm) of a building of the faction; one Honor per HonorHealPerPoint hit points healed.
	int HonorKillGain()
	{
		return 1;
	}

	// D942 (FARAMIR-1415): the Honor game values of the cvars hol.Honor.* (set to the same numbers in Config/DefaultEngine.ini, the C++ declares them in
	// HOLHealProcessor.cpp with the neutral defaults -1 / 0 / 0; HOLHonorGameValues_Test.as checks the two agree). Tier 2 option of the Monastere (the
	// second one, after the Lices), HP healed per Honor once it applied (below the base HonorHealPerPoint), HP absorbed by a Knight's Challenge per Honor.
	int HonorMonasteryOption()
	{
		return 1;
	}

	int HonorMonasteryHealHpPerPoint()
	{
		return 35;
	}

	int HonorAbsorbHpPerPoint()
	{
		return 100;
	}

	// SAURON-1410 (D124, D345): the Lices de l'Aube, tier 2 option and percentage the Virtuous Knight is trained faster once applied (the cvars
	// hol.Lices.* of HOLProductionSubsystem.cpp, declared with the neutral defaults -1 / 0; HOLLicesGameValues_Test.as checks the two agree).
	int LicesOption()
	{
		return -1;
	}

	int LicesKnightFasterPercent()
	{
		return 0;
	}

	int HonorKillRadiusCm()
	{
		return 1200;
	}

	int HonorHealPerPoint()
	{
		return 50;
	}

	// A5e (D345): a neutral relay the Dawn owns pays HonorHoldGain Honor for every HonorHoldPressureSeconds seconds enemies stand in its zone
	// (HOLHonorSources::ApplyHoldPoint, wired in HOLRelayBoardScript.as). Provisional: 1 Honor per 10 s of pressure, so a held relay is slow.
	int HonorHoldPressureSeconds()
	{
		return 10;
	}

	int HonorHoldGain()
	{
		return 1;
	}

	// The Knight's challenge (D875): the row KnightChallenge of Tools/Data/UnitAbilities.csv is the ONE source (D839); duration (ms), zone radius (cm)
	// centred on the Knight, cool-down (ms).
	int KnightChallengeDurationMs()
	{
		return HOLUnitAbilityTable::Row(HOLUnitAbilityTable::KnightChallenge).DurationMs;
	}

	int RadiusCm()
	{
		return HOLUnitAbilityTable::Row(HOLUnitAbilityTable::KnightChallenge).RadiusCm;
	}

	int CooldownMs()
	{
		return HOLUnitAbilityTable::Row(HOLUnitAbilityTable::KnightChallenge).CooldownMs;
	}
}
