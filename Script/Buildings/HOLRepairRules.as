// Repair of a damaged building by Peasants (D694 (4), Fortifications, prio:81): one pure rule per figure, one cvar per starting value (defaults coded here,
// one line each, to be tuned by the user). PERCENTS are integers (the repo's cvars are ints). Nothing here reads the world: the HOOKS (right click of a Peasant
// on a damaged own building in AHOLPlayerController::OrderAt ~HOLPlayerController.cpp:1431, a partial-heal method on AHOLBuilding, the per-step work in
// HOLUnitOrderProcessor) are C++ (TYPES_A_EXPOSER, see FARAMIR-1030 report). Tested in HOLRepairRules_Test.as.
const FConsoleVariable CVar_RepairCostPercent("hol.Repair.CostPercent", 50);
const FConsoleVariable CVar_RepairPercentPerSecond("hol.Repair.PercentPerSecond", 2);
const FConsoleVariable CVar_RepairMaxWorkers("hol.Repair.MaxWorkers", 5);

namespace HOLRepairRules
{
	int CostPercent()
	{
		return Math::Clamp(CVar_RepairCostPercent.GetInt(), 0, 100);
	}

	int MaxWorkers()
	{
		return Math::Max(1, CVar_RepairMaxWorkers.GetInt());
	}

	// Health points restored in DeltaSeconds by Workers Peasants on a building with DamageTaken missing points (never more than the damage).
	float PointsRepaired(int MaxHealth, int DamageTaken, int Workers, float DeltaSeconds)
	{
		if (Workers <= 0 || DamageTaken <= 0 || MaxHealth <= 0 || DeltaSeconds <= 0.f)
		{
			return 0.f;
		}
		const int Crew = Math::Min(Workers, MaxWorkers());
		const float Rate = float(Math::Max(0, CVar_RepairPercentPerSecond.GetInt())) / 100.f;
		return Math::Min(float(DamageTaken), float(MaxHealth) * Rate * float(Crew) * DeltaSeconds);
	}

	// Resource units charged for restoring Points health points of a building whose cost (one resource) is BuildingCost: CostPercent % of the cost for the whole health, rounded up.
	int ResourceCost(int BuildingCost, int MaxHealth, int Points)
	{
		if (BuildingCost <= 0 || MaxHealth <= 0 || Points <= 0)
		{
			return 0;
		}
		const int Numerator = BuildingCost * CostPercent() * Points;
		const int Denominator = 100 * MaxHealth;
		return (Numerator + Denominator - 1) / Denominator;
	}

	// Masonry (prio:82): the same with the owner's Masonry researched (STUB: not wired yet).
	float PointsRepaired(int MaxHealth, int DamageTaken, int Workers, float DeltaSeconds, bool bMasonry)
	{
		return PointsRepaired(MaxHealth, DamageTaken, Workers, DeltaSeconds);
	}

	int ResourceCost(int BuildingCost, int MaxHealth, int Points, bool bMasonry)
	{
		return ResourceCost(BuildingCost, MaxHealth, Points);
	}

	// A Peasant may repair: an own, finished, damaged building, with at least one Peasant.
	bool CanRepair(bool bOwnBuilding, bool bFinished, int DamageTaken, int Workers)
	{
		return bOwnBuilding && bFinished && DamageTaken > 0 && Workers > 0;
	}
}
