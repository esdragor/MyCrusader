// The AI and the ramparts (FORTIFICATIONS prio:252, F14, GDD 6.2). STUB that compiles (red first, GLORFINDEL-1447): the real rule comes in the next commit.
// DEFENCE: when an assault comes near one of its stone wall segments, the AI's shooters near that segment go up on the wall walk (HOLRampart::MayClimb
// for the access rule, UHOLUnitSubsystem::SetOnRampart for the state); when no assault is near any more they come down.
// ATTACK: the segment the AI's siege aims at is the nearest one that carries units, else the nearest one (HOLRampart::PickSiegeTarget).

// One call: the segment (index into the summary's buildings) and the ids of the shooters sent up, nearest first.
struct FHOLAIRampartCall
{
	int SegmentIndex = -1;
	TArray<int> UnitIds;
}

namespace HOLAIRamparts
{
	TArray<FHOLAIRampartCall> Plan(int PlayerIndex, const FHOLAISummary& Summary)
	{
		TArray<FHOLAIRampartCall> Calls;
		return Calls;
	}

	int Issue(int PlayerIndex, const FHOLAISummary& Summary, UHOLUnitSubsystem Units)
	{
		return 0;
	}

	AHOLBuilding PickAttackTarget(const TArray<AHOLBuilding>& Segments, FVector From)
	{
		return nullptr;
	}
}
