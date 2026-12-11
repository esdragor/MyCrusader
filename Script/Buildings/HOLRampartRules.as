// Rampart (praticable wall walk), pure rule (F12, FortificationsInProgress.md; D24, D694 (3), D1002, D371, D374). Who may climb a stone wall
// by a tower or a stone gate, who may come down, what a fall costs, which units fall when a segment goes, which wall the siege aims at first.
// No world access, tested in Script\Tests\HOLRampartRules_Test.as. NOT here (C++, reported): the two-level navigation (walk surface on the top
// of the segments, links to the ground at the towers and gates), the per-unit "on the rampart" state, the render height, the fall itself.
// STUB (red commit): every function answers the neutral wrong value so the test can be seen failing; the real rule is the next commit.

const FConsoleVariable CVar_RampartHero("hol.Rampart.Hero", 1);
const FConsoleVariable CVar_RampartFallDamagePercent("hol.Rampart.FallDamagePercent", 25);

namespace HOLRampart
{
	bool IsWalkableWall(FName BuildingType)
	{
		return false;
	}

	bool IsAccessPoint(FName BuildingType)
	{
		return false;
	}

	bool KindMayClimb(int Kind)
	{
		return false;
	}

	bool MayClimb(int Kind, int UnitSlot, int AccessSlot, bool bAlly, FName AccessType, bool bAccessFinished)
	{
		return false;
	}

	bool MayDescend(int UnitSlot, int AccessSlot, bool bAlly)
	{
		return false;
	}

	int FallDamage(int MaxHealth)
	{
		return 0;
	}

	int HealthAfterFall(int Health, int MaxHealth)
	{
		return Health;
	}

	TArray<int> FallingUnits(const TArray<FVector>& UnitPositions, const FVector& SegmentCentre, double HalfLength)
	{
		TArray<int> None;
		return None;
	}

	int PickSiegeTarget(const TArray<int>& Occupants, const TArray<double>& Distances)
	{
		return -1;
	}
}
