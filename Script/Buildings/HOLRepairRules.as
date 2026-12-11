// Repair of a damaged building by Peasants (D694 (4), Fortifications, prio:81): one pure rule per figure, one cvar per starting value (defaults coded here,
// one line each, to be tuned by the user). PERCENTS are integers (the repo's cvars are ints). Nothing here reads the world: the HOOKS (right click of a Peasant
// on a damaged own building in AHOLPlayerController::OrderAt ~HOLPlayerController.cpp:1431, a partial-heal method on AHOLBuilding, the per-step work in
// HOLUnitOrderProcessor) are C++ (TYPES_A_EXPOSER, see FARAMIR-1030 report). Tested in HOLRepairRules_Test.as.
const FConsoleVariable CVar_RepairCostPercent("hol.Repair.CostPercent", 50);
const FConsoleVariable CVar_RepairPercentPerSecond("hol.Repair.PercentPerSecond", 2);
const FConsoleVariable CVar_RepairMaxWorkers("hol.Repair.MaxWorkers", 5);

namespace HOLRepairRules
{
	// STUB (red commit): every rule returns the "nothing happens" value; the real rule follows in the next commit.
	int CostPercent()
	{
		return 0;
	}

	int MaxWorkers()
	{
		return 0;
	}

	// Health points restored in DeltaSeconds by Workers Peasants on a building with DamageTaken missing points (never more than the damage).
	float PointsRepaired(int MaxHealth, int DamageTaken, int Workers, float DeltaSeconds)
	{
		return 0.f;
	}

	// Resource units charged for restoring Points health points of a building whose cost (one resource) is BuildingCost.
	int ResourceCost(int BuildingCost, int MaxHealth, int Points)
	{
		return 0;
	}

	// A Peasant may repair: an own, finished, damaged building, with at least one Peasant.
	bool CanRepair(bool bOwnBuilding, bool bFinished, int DamageTaken, int Workers)
	{
		return false;
	}
}
