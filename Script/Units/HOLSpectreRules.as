// GLORFINDEL-1530 (D394 D395 D396 D680): the rules of the Spectre Assassin in script (D839: one source). STUB of the red commit: every rule refuses / changes nothing.
struct FHOLSpectreDecision
{
	bool bAccepted = false;
	int NewCooldownEndMs = 0;
	int IntangibleEndMs = 0;
}

struct FHOLSpectreMark
{
	int TargetId = 0;
	int EndMs = 0;
}

namespace HOLSpectreRules
{
	int DematerializeRowId()
	{
		return -1;
	}

	int MarkBonusPercent()
	{
		return 0;
	}

	int MarkDurationMs()
	{
		return 0;
	}

	FHOLSpectreDecision Decide(bool bAlive, int CooldownEndMs, int NowMs)
	{
		FHOLSpectreDecision Result;
		Result.NewCooldownEndMs = CooldownEndMs;
		return Result;
	}

	int DamageTaken(int Raw, bool bRanged, int IntangibleEndMs, int NowMs)
	{
		return Raw;
	}

	bool IsBlockedBy(bool bBlockerIsBuilding, int IntangibleEndMs, int NowMs)
	{
		return true;
	}

	FHOLSpectreMark ApplyMark(int TargetId, int NowMs)
	{
		FHOLSpectreMark Mark;
		return Mark;
	}

	int MarkedDamage(int Raw, bool bAttackerIsAllyOfSpectre, const FHOLSpectreMark& Mark, int TargetId, int NowMs)
	{
		return Raw;
	}
}
