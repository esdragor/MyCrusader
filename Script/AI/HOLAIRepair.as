// The AI repairs its damaged buildings with its free Peasants (FARAMIR-1447, prio:253 of ReglesIA.md, D696, D694 (4)), using the rule of
// Script/Buildings/HOLRepairRules.as (CanRepair, PointsRepaired). The decision is a pure function on plain inputs: which building (the most damaged
// one under hol.AI.RepairBelowPercent), which Peasants (the hol.AI.RepairCrew nearest free ones), and when (never during an assault, never without a free Peasant).
// The order itself is HOLAIOrder::IssueAIBuildOrder (script-exposed, HOLPlayerOrders::Build): on a finished damaged own building it is the repair order the
// right click gives (HOLPlayerController::OrderAt, HOLBuildProcessor::ApplyRepair).
// FARAMIR-1300: FHOLAIBuilding carries DamageTaken and MaxHealth (HOLAISummary.cpp GatherBuildings, from AHOLBuilding::GetDamageTaken / GetMaxHealth); HealthArrays
// turns them into the two arrays Plan reads and HOLAIBrain::ThinkRepair passes them.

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

	// FARAMIR-1300: the health of the summary's buildings as the two arrays Plan reads, aligned to Summary.Buildings (FHOLAIBuilding.DamageTaken / MaxHealth).
	void HealthArrays(const FHOLAISummary& Summary, TArray<int>& Damages, TArray<int>& MaxHealths)
	{
		Damages.Empty();
		MaxHealths.Empty();
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			Damages.Add(Summary.Buildings[Index].DamageTaken);
			MaxHealths.Add(Summary.Buildings[Index].MaxHealth);
		}
	}

	// The repair to order now. Damages / MaxHealths are aligned to Summary.Buildings (empty or short = no health known = nothing to repair),
	// FreePeasants are the ids of the Peasants with no work, bThreatened is HOLAIArmy::Threat(...).bThreatened.
	FHOLAIRepairCall Plan(int PlayerIndex, const FHOLAISummary& Summary, const TArray<int>& FreePeasants, const TArray<int>& Damages, const TArray<int>& MaxHealths, bool bThreatened)
	{
		FHOLAIRepairCall Call;
		if (bThreatened || FreePeasants.Num() == 0)
			return Call;
		// The building: own, finished, hurt (HOLRepairRules::CanRepair) and under the threshold; the lowest health first, the first of the list on a tie.
		int BestPercent = 101;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			if (!Damages.IsValidIndex(Index) || !MaxHealths.IsValidIndex(Index))
				continue;
			const FHOLAIBuilding Building = Summary.Buildings[Index];
			const bool bFinished = Building.State == EHOLConstructionState::Finished;
			if (!HOLRepairRules::CanRepair(Building.OwnerPlayer == PlayerIndex, bFinished, Damages[Index], FreePeasants.Num()))
				continue;
			const int Percent = HealthPercent(MaxHealths[Index], Damages[Index]);
			if (Percent >= BelowPercent())
				continue;
			if (Percent < BestPercent)
			{
				BestPercent = Percent;
				Call.BuildingIndex = Index;
			}
		}
		if (Call.BuildingIndex < 0)
			return Call;
		// The Peasants: the nearest free ones to the building (a Peasant whose place is unknown goes last).
		const FVector Where = Summary.Buildings[Call.BuildingIndex].Location;
		TArray<int> Left = FreePeasants;
		const int Crew = Math::Min(CrewSize(), Left.Num());
		for (int Pick = 0; Pick < Crew; Pick++)
		{
			int BestAt = 0;
			float BestDistance = -1.f;
			for (int At = 0; At < Left.Num(); At++)
			{
				float Distance = 1.0e12f;
				for (int Each = 0; Each < Summary.Peasants.Num(); Each++)
				{
					if (Summary.Peasants[Each].Id == Left[At])
					{
						Distance = (Summary.Peasants[Each].Location - Where).Size();
						break;
					}
				}
				if (BestDistance < 0.f || Distance < BestDistance)
				{
					BestDistance = Distance;
					BestAt = At;
				}
			}
			Call.PeasantIds.Add(Left[BestAt]);
			Left.RemoveAt(BestAt);
		}
		return Call;
	}
}
