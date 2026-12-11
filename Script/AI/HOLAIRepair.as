// The AI repairs its damaged buildings with its free Peasants (FARAMIR-1447, prio:253 of ReglesIA.md, D696, D694 (4)), using the rule of
// Script/Buildings/HOLRepairRules.as (CanRepair, PointsRepaired). The decision is a pure function on plain inputs: which building (the most damaged
// one under hol.AI.RepairBelowPercent), which Peasants (the hol.AI.RepairCrew nearest free ones), and when (never during an assault, never without a free Peasant).
// The order itself is HOLAIOrder::IssueAIBuildOrder (script-exposed, HOLPlayerOrders::Build): on a finished damaged own building it is the repair order the
// right click gives (HOLPlayerController::OrderAt, HOLBuildProcessor::ApplyRepair).
// C++ STILL TO DO (lot of the next C++ build): FHOLAIBuilding carries no health yet; HOLAISummary.cpp ~l.412 (Out.Actor = ...) must fill DamageTaken and MaxHealth
// (AHOLBuilding::GetDamageTaken / GetMaxHealth) and the brain then passes them to Plan instead of the empty arrays (which make it a no-op).

const FConsoleVariable CVar_AIRepairBelowPercent("hol.AI.RepairBelowPercent", 90);
const FConsoleVariable CVar_AIRepairCrew("hol.AI.RepairCrew", 2);

// One repair order: the building (index into Summary.Buildings, -1 = none) and the ids of the Peasants sent, nearest first.
struct FHOLAIRepairCall
{
	int BuildingIndex = -1;
	TArray<int> PeasantIds;
}

namespace HOLAIRepair
{
	// A building is repaired when its health is under this share of its maximum (percent).
	int BelowPercent()
	{
		return Math::Clamp(CVar_AIRepairBelowPercent.GetInt(), 0, 100);
	}

	// How many Peasants go to the same building (never more than the crew the repair rule counts).
	int CrewSize()
	{
		return Math::Clamp(CVar_AIRepairCrew.GetInt(), 1, HOLRepairRules::MaxWorkers());
	}

	// Health as a percent of the maximum (rounded down), 100 when the maximum is unknown.
	int HealthPercent(int MaxHealth, int DamageTaken)
	{
		if (MaxHealth <= 0)
			return 100;
		return Math::Clamp((MaxHealth - DamageTaken) * 100 / MaxHealth, 0, 100);
	}

	// The repair to order now. Damages / MaxHealths are aligned to Summary.Buildings (empty or short = no health known = nothing to repair),
	// FreePeasants are the ids of the Peasants with no work, bThreatened is HOLAIArmy::Threat(...).bThreatened.
	FHOLAIRepairCall Plan(int PlayerIndex, const FHOLAISummary& Summary, const TArray<int>& FreePeasants, const TArray<int>& Damages, const TArray<int>& MaxHealths, bool bThreatened)
	{
		FHOLAIRepairCall Call;
		return Call;
	}
}
