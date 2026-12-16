// GLORFINDEL-1530 (D394 D395 D396 D680, GDD LegionsNoires.md): the rules of the Spectre Assassin in script (D839: one source). The numbers of the Dematerialization (duration,
// cool-down) are the Dematerialize row of Tools/Data/UnitAbilities.csv (HOLUnitAbilityTable, generated); the mark's two numbers are here (PROVISIONAL, D680 "value to
// propose": Retours/Q-spectre-marquage-1530.md). What the script can do: the cast decision, the intangible window as a pure rule (the damage taken, what blocks the way),
// the marked target's damage. The Mass simulation that CALLS these (the shot that really passes, the avoidance that lets the Spectre through, the mark stored on the unit,
// the cast RPC) is C++ and NOT here (TYPES_A_EXPOSER of the report).
struct FHOLSpectreDecision
{
	bool bAccepted = false;
	// What the caller writes back when accepted; the input unchanged otherwise.
	int NewCooldownEndMs = 0;
	// The end of the intangible window opened by an accepted cast (0 when refused).
	int IntangibleEndMs = 0;
}

// A mark laid on one target until EndMs.
struct FHOLSpectreMark
{
	int TargetId = 0;
	int EndMs = 0;
}

namespace HOLSpectreRules
{
	// The id of the Dematerialize row in the ability table (-1 when absent).
	int DematerializeRowId()
	{
		for (int I = 0; I < HOLUnitAbilityTable::Count; I++)
		{
			if (HOLUnitAbilityTable::Row(I).Key == "Dematerialize")
			{
				return I;
			}
		}
		return -1;
	}

	// The mark: +25 % damage from the Spectre's allies for 5 s (provisional, D680).
	int MarkBonusPercent()
	{
		return 25;
	}

	int MarkDurationMs()
	{
		return 5000;
	}

	FHOLSpectreDecision Decide(bool bAlive, int CooldownEndMs, int NowMs)
	{
		FHOLSpectreDecision Result;
		Result.NewCooldownEndMs = CooldownEndMs;
		const int Id = DematerializeRowId();
		if (!bAlive || Id < 0 || NowMs < CooldownEndMs)
		{
			return Result;
		}
		const HOLUnitAbilityTable::FHOLUnitAbilityRow Row = HOLUnitAbilityTable::Row(Id);
		Result.bAccepted = true;
		Result.NewCooldownEndMs = NowMs + Row.CooldownMs;
		Result.IntangibleEndMs = NowMs + Row.DurationMs;
		return Result;
	}

	bool IsIntangible(int IntangibleEndMs, int NowMs)
	{
		return NowMs < IntangibleEndMs;
	}

	// The damage the Spectre takes: a shot does nothing while it is intangible, a blow in melee is not a shot.
	int DamageTaken(int Raw, bool bRanged, int IntangibleEndMs, int NowMs)
	{
		if (bRanged && IsIntangible(IntangibleEndMs, NowMs))
		{
			return 0;
		}
		return Raw;
	}

	// What stops the Spectre's walk: the units do not while it is intangible, the buildings always do.
	bool IsBlockedBy(bool bBlockerIsBuilding, int IntangibleEndMs, int NowMs)
	{
		return bBlockerIsBuilding || !IsIntangible(IntangibleEndMs, NowMs);
	}

	FHOLSpectreMark ApplyMark(int TargetId, int NowMs)
	{
		FHOLSpectreMark Mark;
		Mark.TargetId = TargetId;
		Mark.EndMs = NowMs + MarkDurationMs();
		return Mark;
	}

	// The damage a blow deals to a target: raised by the mark's percent when the attacker is an ally of the Spectre, the target is the marked one and the mark lasts.
	int MarkedDamage(int Raw, bool bAttackerIsAllyOfSpectre, const FHOLSpectreMark& Mark, int TargetId, int NowMs)
	{
		if (!bAttackerIsAllyOfSpectre || Mark.TargetId != TargetId || NowMs >= Mark.EndMs)
		{
			return Raw;
		}
		return Raw + (Raw * MarkBonusPercent()) / 100;
	}
}
