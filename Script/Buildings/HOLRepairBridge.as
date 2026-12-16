// The C++ hooks' read of the Peasant repair rule (FARAMIR-1213, prio:81, D694 (4), D839). UHOLRepairBridge (Source/HeroesOfLiberty/Buildings/HOLRepairBridge.h) finds
// this class from AHOLPlayerController (the right click) and UHOLBuildProcessor (the work per step). Envelopes only: each override is one call of HOLRepairRules.as,
// the single source of the rule.
class UHOLRepairBridgeScript : UHOLRepairBridge
{
	UFUNCTION(BlueprintOverride)
	bool CanRepair(bool bOwnBuilding, bool bFinished, int DamageTaken, int Workers)
	{
		return HOLRepairRules::CanRepair(bOwnBuilding, bFinished, DamageTaken, Workers);
	}

	UFUNCTION(BlueprintOverride)
	float PointsRepaired(int MaxHealth, int DamageTaken, int Workers, float DeltaSeconds, bool bMasonry)
	{
		return HOLRepairRules::PointsRepaired(MaxHealth, DamageTaken, Workers, DeltaSeconds, bMasonry);
	}

	UFUNCTION(BlueprintOverride)
	int ResourceCost(int BuildingCost, int MaxHealth, int Points, bool bMasonry)
	{
		return HOLRepairRules::ResourceCost(BuildingCost, MaxHealth, Points, bMasonry);
	}
}
