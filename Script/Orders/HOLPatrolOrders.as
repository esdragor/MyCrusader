// Patrol order, the script side that EMITS the orders (GDD 7.3, D818 Q-patrol-follow, OrdersPatrolInProgress.md, Auto_Journey_File prio:231 B5).
// No world access: the caller hands over the position it reads at each order step. HOLPatrolRules.as decides (pure); Step sends the attack-move of a leg
// through HOLPlayerOrders:: on the command queue (the same gate and chain as a click). No new EHOLOrderKind: a patrol is a chain of AttackMove legs.
// Not wired yet: the grid case F, the key and the bridge call (AHOLPlayerController) stay to do. Tested in HOLPatrolOrders_Test.as.
// STUB (red test first): Begin / Step / EndPatrols do nothing yet.

struct FHOLPatrolBook
{
	TArray<int> UnitIds;
	TArray<FHOLPatrolState> States;
}

namespace HOLPatrolOrders
{
	int IndexOf(const FHOLPatrolBook& Book, int UnitId)
	{
		for (int Index = 0; Index < Book.UnitIds.Num(); Index++)
		{
			if (Book.UnitIds[Index] == UnitId)
				return Index;
		}
		return -1;
	}

	// The order of the player: patrol from UnitLocation (point A) to Target (point B). Returns false when nothing was queued.
	bool Begin(UHOLCommandSubsystem Commands, int PlayerIndex, FHOLPatrolBook& Book, int UnitId, const FVector& UnitLocation, const FVector& Target)
	{
		return false;
	}

	// One order step: at the end of a leg the unit gets a new attack-move toward the other point. Returns true when an order entered the queue.
	bool Step(UHOLCommandSubsystem Commands, int PlayerIndex, FHOLPatrolBook& Book, int UnitId, const FVector& UnitLocation)
	{
		return false;
	}

	// A manual order of these units ends their patrols. Returns how many patrols REALLY ended.
	int EndPatrols(FHOLPatrolBook& Book, const TArray<int>& UnitIds)
	{
		return 0;
	}
}
