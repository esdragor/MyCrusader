// Patrol order, the wiring between the controller and HOLPatrolOrders.as (GLORFINDEL-1007, p219, D818 Q-patrol-follow, D839).
// No second C++ bridge class: the controller already calls UHOLFollowBridge at every manual order (NativeManualOrder, ~25 sites) and at every Tick (NativeStep);
// HOLFollowBridge.as forwards those two calls here as well (one source for the call sites). This file holds the patrol book of the local player, the begin of
// patrols from the armed ground click (mode 104, HOLGridGroundClick) and the step. STUB (red test first): nothing is begun, nothing is stepped.

class UHOLPatrolBookHolder : UScriptWorldSubsystem
{
	UPROPERTY()
	FHOLPatrolBook Book;
}

namespace HOLPatrolBridge
{
	// Begins a patrol for each unit (Positions is parallel to UnitIds: the unit's point A) toward Target. Returns how many patrols began.
	int BeginMany(UHOLCommandSubsystem Commands, int PlayerIndex, FHOLPatrolBook& Book, const TArray<int>& UnitIds, const TArray<FVector>& Positions, const FVector& Target)
	{
		return 0;
	}

	// One order step on facts handed over (Positions and bAlive are parallel to Book.UnitIds). A unit that is gone, or whose patrol ended, leaves the book.
	// Returns how many orders entered the queue.
	int StepWith(UHOLCommandSubsystem Commands, int PlayerIndex, FHOLPatrolBook& Book, const TArray<FVector>& Positions, const TArray<bool>& bAlive)
	{
		return 0;
	}
}
