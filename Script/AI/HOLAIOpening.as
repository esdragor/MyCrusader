// The opening of the AI brain (IA1.5), written as data and pure rules over a summary (IA1.3), tested alone in script
// (HOLAIOpening_Test.as): how the idle Peasants spread (by the needs of HOLAINeeds.as, IA1.6), which building comes next and
// where, when a Peasant is queued and where it is sent. The brain (HOLAIBrain.as) reads the summary, asks these rules and
// sends the orders (IA1.4). IA1.7 (buildings) takes over from this opening.

// One building of the opening, in the order of the list.
struct FHOLAIOpeningStep
{
	// The building's type name (BuildingTypes.csv).
	FName Type;

	// Wood needed in stock to place it (its Cost in BuildingTypes.csv: the server refuses and logs the order otherwise).
	int WoodCost = 0;

	// Built beside the nearest source of this resource (0 food, 1 wood, 2 stone, 3 gold).
	int NearResource = 0;

}

// The numbers of the opening.
struct FHOLAIOpeningData
{
	// IAQ-S-2 (D621): the slot had a mill and has none now (set by the brain): the next one is built near the refuge, not beside the berries.
	bool bMillLost = false;

	// Share of the Peasants per resource, in the order food, wood, stone, gold: only when the needs (HOLAINeeds.as) ask for
	// nothing from any resource that has a source (provisional: IA4 tunes it on AI-only games).
	int WeightFood = 3;
	int WeightWood = 2;
	int WeightStone = 0;
	int WeightGold = 0;

	// Peasants waiting in the centre's queue (the one in production counts).
	int QueueLength = 2;

	// The Peasant and the House as the type tables give them (UnitTypes.csv, BuildingTypes.csv): DefaultData holds their
	// values as a fallback, the brain reads the tables (HOLAIBrain.as ReadFigures) so that the costs are not copied.
	FHOLAITypeFigures Peasant;
	FHOLAITypeFigures House;

	// Peasants (alive and queued) up to which the centre keeps producing (indicative: 80, GDD 5.3: 70 to 90).
	int PeasantTarget = 80;

	// The needs (HOLAINeeds.as): the spending wanted over this many seconds ...
	float WindowSeconds = 60.f;

	// ... of which this share of the stock in hand is already paid for ...
	float StockShare = 0.5f;

	// ... but the sources are asked at least this share of the spending ...
	float MinDemandShare = 0.25f;

	// ... and this much more over the window for what is not planned yet (the next camps, farms and army: IA1.7, IA2).
	float ReserveFood = 0.f;
	float ReserveWood = 30.f;
	float ReserveStone = 0.f;
	float ReserveGold = 0.f;

	// The house (IA1.7): placed when the places left (cap - used - waiting in a queue) plus the places of the houses under
	// construction fall to the margin, which is what the producing buildings fill during the house's building time plus this
	// walk of the builder (HouseMargin).
	float HouseWalkSeconds = 5.f;

	// The population the game allows (GDD): no house to go above it.
	int MaxPopulation = 175;

	// Sites (buildings not finished, the centre apart) under way at once: a house is not counted, the other buildings wait.
	int MaxSites = 3;

	// Peasants the slot must have for one to leave its work and build (a lone Peasant would stop the whole economy).
	int MinPeasantsToBuild = 2;

	// A camp comes again beside the nearest source of its resource when that source is this far (cm) from the nearest deposit
	// taking it: the first massif is cut, the next one is reached by its edge.
	float CampFarDistance = 1500.f;

	// The farm block (a mill and FarmCount farms, FindAIFarmBlock) is begun when the berries left would last less than this
	// many seconds at the pace of the Peasants on the food (about the time the block takes to build).
	float FarmLeadSeconds = 240.f;

	// Rings of tiles searched around the centre for the farm block.
	int FarmRings = 10;

	// Distance (cm) from the centre, on the side away from the sources, where the search for the house's spot starts.
	float AwayDistance = 1500.f;

	// Rings of tiles searched around the anchor (FindAIPlacement).
	int Rings = 8;

	// The buildings, in order: the next one is the first whose type the slot has none of (in any state).
	TArray<FHOLAIOpeningStep> Steps;

	// Farms in the block, and the Farm as the table gives it (the brain reads it; DefaultData holds the fallback).
	int FarmCount = 8;
	FHOLAITypeFigures Farm;

	// The mining camp (built again beside a far vein, not one of the Steps): its wood is checked before the order.
	FHOLAITypeFigures MiningCamp;

	// A second block (IA2.7) is begun when the first is all built, every field is held, and the food in stock is under this: the Peasants
	// outnumber the places. At most MaxFarmBlocks blocks.
	int MaxFarmBlocks = 2;
	int SecondBlockFood = 150;

	// The army (IA2.4). The rules and figures of HOLAIArmy.as (the brain loads the figures from the tables).
	FHOLAIArmyData Army;

	// The game's seconds, set by the brain each thought (the summary has no clock): the army share rises with it.
	float GameSeconds = 0.f;

	// Peasants (alive and queued) from which the military buildings are built, and from which the army spends and produces: the economy is
	// established. Below, the army share is 0.
	int ArmyBuildPeasants = 14;
	int ArmyMinPeasants = 16;

	// The wood is kept for the military building (IA2.7: the farms of the block spent it 75 at a time and the Barracks, 150, never came)
	// while the food in stock is at least this: no mill or farm of the block is ordered until the military building is placed.
	int SaveForArmyFood = 200;

	// Share of the total spending (economy + army) that goes to the army once established: the base, rising linearly over ArmyRampSeconds of
	// game to the max; plus the bump while the enemy's army seen is stronger than ours (HOLAIArmy::PowerRatio under 1); never over the cap.
	float ArmyShareBase = 0.15f;
	float ArmyShareMax = 0.45f;
	float ArmyRampSeconds = 600.f;
	float ArmyThreatBump = 0.15f;
	float ArmyShareCap = 0.6f;

	// Units waiting in one military building's queue at most (the one in production counts).
	int MilitaryQueue = 2;

	// Distances (cm) from the centre, toward the enemy centre (or +X when unknown): where the military buildings' spot search starts,
	// and the rally point of the soldiers (a point, not a source).
	float MilitaryDistance = 1500.f;
	float RallyDistance = 1500.f;

	// The Watch Tower's spot search starts this far (cm) to the SIDE of the rally point (ai_tower replay 2026-11-27: the tower raised on the
	// rally point, where the soldiers stand, and the soldiers it evicted spun on the spot: Sanity FAIL).
	float TowerSideOffset = 1200.f;

	// The Stable's and the barracks' spot search starts this far (cm) to the OTHER side of the rally point than the tower (same coincidence:
	// MilitaryDistance == RallyDistance put them on the soldiers' rally point).
	float MilitarySideOffset = 1200.f;

	// The military buildings, with their wood cost (the brain reads the tables; DefaultData holds the fallback). Their NearResource is unused.
	TArray<FHOLAIOpeningStep> ArmySteps;
}

// What to do with one finished military building (IA2.4): the unit to queue (if any) and where its soldiers gather.
struct FHOLAIMilitaryOrder
{
	// The building (its type name and its ground point, which names it to the order library).
	FName Building;
	FVector Location;

	// A unit to queue (Unit), or not.
	bool bQueue = false;
	FName Unit;
}

// The military buildings' orders of one thought.
struct FHOLAIMilitaryChoice
{
	TArray<FHOLAIMilitaryOrder> Orders;

	// The soldiers' rally point (RallyPointOf).
	FVector RallyPoint;
}

// The farm block the slot builds (IA1.7): the spots FindAIFarmBlock gave, kept by the brain from one thought to the next.
struct FHOLAIFarmPlan
{
	bool bActive = false;
	FVector Mill;
	TArray<FVector> Farms;
}

// The building the opening wants now: where to look for its spot and who builds it.
struct FHOLAIBuildChoice
{
	bool bBuild = false;
	FName Type;
	// Where the search for the spot starts.
	FVector Anchor;
	// The Peasant sent to build it (an idle one first), -1 without an order.
	int Builder = -1;
	// The exact spot (a farm block's, already searched): no search around Anchor.
	bool bAtSpot = false;
	FVector Spot;
	// Nothing to order yet: the farm block is to be planned (FindAIFarmBlock around the centre), then asked again.
	bool bPlanFarms = false;
	// Why nothing: "done", "not yet", "busy", "no wood", "no source", "no builder", "no centre"; empty with an order.
	FString Nothing;
}

// A Peasant to queue at the centre and where the new Peasants go.
struct FHOLAIProduceChoice
{
	bool bProduce = false;
	// The worker the centre queues: the Worker role of the seat's faction (HOLAIWorker::TypeOf).
	FName Type;
	// The centre's ground point (names the building to the order library).
	FVector Centre;
	// Why nothing: "no centre", "queue full", "no room", "no food", "target reached"; empty with an order.
	FString Nothing;
	// The rally: the resource (-1: none, no source) and its nearest source.
	int RallyResource = -1;
	int RallySource = -1;
	FVector RallyPoint;
}

// Some idle Peasants sent to one source.
struct FHOLAIGatherGroup
{
	int Resource = -1;
	FString ResourceName;
	int SourceIndex = -1;
	TArray<int> Peasants;
}

// IAQ-S-2 (D621): the mill and the farms of the planned block the slot saw standing (finished), to tell when one is destroyed.
struct FHOLAIBlockSeen
{
	bool bMill = false;
	TArray<bool> Farms;
	bool bAnyMill = false;
}

// What was destroyed of the block since the last look: the mill, and the indices of the farms of the plan.
struct FHOLAIBlockLoss
{
	bool bMill = false;
	TArray<int> Farms;
}

// IAQ-S (D619): since when (game seconds) the idle Peasants of a slot have had no source to go to (every source under an enemy soldier); -1 none.
struct FHOLAIStranded
{
	float Since = -1.f;
}

// What the brain remembers of the sites under way of a slot, to find the abandoned ones (ResumeSite): each site's place, the progress last
// seen, since when (game seconds) it has not moved, and when a Peasant was last sent to it.
struct FHOLAISiteMemory
{
	TArray<FVector> Locations;
	TArray<float> Progress;
	TArray<float> Since;
	TArray<float> LastSent;
}

namespace HOLAIOpening
{
	// A site whose progress has not moved for this long (game seconds) has no builder any more; one is sent again at most this often.
	const float StalledSeconds = 20.f;

	// The refuge (D609, D621): RefugeDistance (40 m) behind the centre, away from the enemy side.
	FVector RefugeCentreOf(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		return Summary.CentreLocation - TowardEnemy(Summary) * Data.Army.Lives.RefugeDistance;
	}

	// A building of this type, finished, within 100 cm of the point.
	bool HasFinishedAt(const FHOLAISummary& Summary, FName Type, FVector Point)
	{
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			FVector Away = Summary.Buildings[Index].Location - Point;
			Away.Z = 0;
			if (Summary.Buildings[Index].TypeName == Type && Summary.Buildings[Index].State == EHOLConstructionState::Finished && Away.Size() < 100.0)
			{
				return true;
			}
		}
		return false;
	}

	// Whether a building of this type stands finished anywhere.
	bool HasFinished(const FHOLAISummary& Summary, FName Type)
	{
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			if (Summary.Buildings[Index].TypeName == Type && Summary.Buildings[Index].State == EHOLConstructionState::Finished)
			{
				return true;
			}
		}
		return false;
	}

	// IAQ-S-2 (D621): what of the plan's mill and farms stood (finished) at an earlier look and is gone now, each told once. A site that was
	// never finished is not "destroyed" (nothing is rebuilt on a mere threat, nor when it never stood). Seen is updated.
	FHOLAIBlockLoss BlockLoss(FHOLAIBlockSeen& Seen, const FHOLAISummary& Summary, const FHOLAIFarmPlan& Plan)
	{
		FHOLAIBlockLoss Loss;
		Seen.bAnyMill = Seen.bAnyMill || HasFinished(Summary, n"Mill");
		if (!Plan.bActive)
		{
			return Loss;
		}
		while (Seen.Farms.Num() < Plan.Farms.Num())
		{
			Seen.Farms.Add(false);
		}
		if (HasBuildingAt(Summary, n"Mill", Plan.Mill))
		{
			Seen.bMill = Seen.bMill || HasFinishedAt(Summary, n"Mill", Plan.Mill);
		}
		else if (Seen.bMill)
		{
			Seen.bMill = false;
			Loss.bMill = true;
		}
		for (int Index = 0; Index < Plan.Farms.Num(); Index++)
		{
			if (HasBuildingAt(Summary, n"Farm", Plan.Farms[Index]))
			{
				Seen.Farms[Index] = Seen.Farms[Index] || HasFinishedAt(Summary, n"Farm", Plan.Farms[Index]);
			}
			else if (Seen.Farms[Index])
			{
				Seen.Farms[Index] = false;
				Loss.Farms.Add(Index);
			}
		}
		return Loss;
	}

	// The spots of what was destroyed move near the refuge: the mill to NewMill, the k-th lost farm to the k-th of NewFarms (a block found around
	// the refuge), what stands is left. Their sightings start over. Nothing to move to (no room found): the old spots stay.
	void RelocateLost(FHOLAIFarmPlan& Plan, FHOLAIBlockSeen& Seen, const FHOLAIBlockLoss& Loss, FVector NewMill, const TArray<FVector>& NewFarms)
	{
		if (Loss.bMill)
		{
			Plan.Mill = NewMill;
			Seen.bMill = false;
		}
		for (int Each = 0; Each < Loss.Farms.Num(); Each++)
		{
			if (Each < NewFarms.Num() && Loss.Farms[Each] < Plan.Farms.Num())
			{
				Plan.Farms[Loss.Farms[Each]] = NewFarms[Each];
				Seen.Farms[Loss.Farms[Each]] = false;
			}
		}
	}

	// IAQ-S, D619: the idle Peasants with no safe source leave after this long (s) for the source farthest from any enemy soldier.
	const float StrandedSeconds = 30.f;

	// The distance (cm) from a source to the nearest enemy soldier; a large number when none is seen.
	float EnemyDistanceOf(const FHOLAISummary& Summary, FVector Where)
	{
		float Nearest = 1000000.f;
		for (int Index = 0; Index < Summary.Enemies.Num(); Index++)
		{
			if (HOLAIArmy::IsThreatening(Summary.Enemies[Index]))
			{
				Nearest = Math::Min(Nearest, HOLAIArmy::FlatDistance(Summary.Enemies[Index].Location, Where));
			}
		}
		return Nearest;
	}

	// The Free Peasants sent to the sources in order of their distance to the nearest enemy soldier, the farthest first, each source taking
	// as many as it has places (the held ones left out): the way out of a siege (D619). The resources of a source are the ones of its part.
	TArray<FHOLAIGatherGroup> FarthestGroups(const FHOLAISummary& Summary, const TArray<int>& Free)
	{
		const FHOLAISummary Held = WithoutHeldSources(Summary);
		TArray<int> Resources;
		TArray<FHOLAISourceNear> Sources;
		TArray<float> Distances;
		for (int Resource = 0; Resource < 4; Resource++)
		{
			const FHOLAIResourceSummary Part = PartOf(Held, Resource);
			for (int Index = 0; Index < Part.Sources.Num(); Index++)
			{
				const float Distance = EnemyDistanceOf(Summary, Part.Sources[Index].Location);
				int At = Sources.Num();
				while (At > 0 && Distances[At - 1] < Distance)
				{
					At--;
				}
				Resources.Insert(Resource, At);
				Sources.Insert(Part.Sources[Index], At);
				Distances.Insert(Distance, At);
			}
		}
		TArray<FHOLAIGatherGroup> Groups;
		TArray<int> Taken;
		for (int Peasant = 0; Peasant < Free.Num(); Peasant++)
		{
			for (int Index = 0; Index < Sources.Num(); Index++)
			{
				const FHOLAISourceNear Source = Sources[Index];
				if (Source.Places <= 0 || Source.Occupants + TakenOf(Taken, Source.SourceIndex) < Source.Places)
				{
					Taken.Add(Source.SourceIndex);
					AddToGroup(Groups, Resources[Index], Source.SourceIndex, Free[Peasant]);
					break;
				}
			}
		}
		return Groups;
	}

	// The gather orders of the idle Peasants, with the way out of a siege (IAQ-S, D619): the usual rules (SplitGather) when a source is safe,
	// and the wait forgotten; with none, the Peasants wait StrandedSeconds from the moment they are first seen without a source, then go to the
	// source farthest from any enemy soldier (the wait then starts over). Nothing to send: no group.
	TArray<FHOLAIGatherGroup> StrandedGroups(FHOLAIStranded& Memory, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data, const TArray<int>& Free, float Now)
	{
		TArray<FHOLAIGatherGroup> Groups = SplitGather(Summary, Data, Free);
		if (Groups.Num() > 0 || Free.Num() == 0)
		{
			Memory.Since = -1.f;
			return Groups;
		}
		if (Memory.Since < 0.f)
		{
			Memory.Since = Now;
			return Groups;
		}
		if (Now - Memory.Since < StrandedSeconds)
		{
			return Groups;
		}
		Memory.Since = Now;
		return FarthestGroups(Summary, Free);
	}

	// The site to build again (Site) and the Peasant to send to it, or -1: a site under way (the main centre apart) whose progress has not
	// moved for StalledSeconds has lost its builder (it ran from a soldier, or was killed): the foundation counted as a house coming for
	// ever, no other house was asked, the population stayed at its cap and the army's buildings never came (found in a real game: ai_easy,
	// no Barracks in 10 min). Not the same site twice in StalledSeconds. Busy: the Peasants not to pick (sent to a site already).
	int ResumeSite(FHOLAISiteMemory& Memory, const FHOLAISummary& Summary, const TArray<int>& Busy, float Now, FVector& Site)
	{
		FHOLAISiteMemory Next;
		int Builder = -1;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			const FHOLAIBuilding Building = Summary.Buildings[Index];
			if (Building.State == EHOLConstructionState::Finished || Building.TypeName == n"MainCentre")
			{
				continue;
			}
			int Seen = -1;
			for (int Each = 0; Each < Memory.Locations.Num() && Seen < 0; Each++)
			{
				FVector Away = Memory.Locations[Each] - Building.Location;
				Away.Z = 0;
				if (Away.Size() < 100.0)
				{
					Seen = Each;
				}
			}
			float Progress = Building.Progress;
			float Since = Now;
			float LastSent = -1000.f;
			if (Seen >= 0)
			{
				LastSent = Memory.LastSent[Seen];
				if (Building.Progress <= Memory.Progress[Seen] + 0.0001f)
				{
					Progress = Memory.Progress[Seen];
					Since = Memory.Since[Seen];
				}
			}
			if (Builder < 0 && Seen >= 0 && Now - Since >= StalledSeconds && Now - LastSent >= StalledSeconds)
			{
				const int Pick = PickBuilder(Summary, Busy);
				if (Pick >= 0)
				{
					Builder = Pick;
					Site = Building.Location;
					LastSent = Now;
				}
			}
			Next.Locations.Add(Building.Location);
			Next.Progress.Add(Progress);
			Next.Since.Add(Since);
			Next.LastSent.Add(LastSent);
		}
		Memory = Next;
		return Builder;
	}

	// The opening as the game plays it: lumber camp near the wood, then mill near the food; the houses, the later camps and the farm block are rules of ChooseBuild (costs from
	// BuildingTypes.csv).
	FHOLAIOpeningData DefaultData()
	{
		FHOLAIOpeningData Data;
		// The tables' values today (fallback of the brain's read).
		Data.Peasant.CostFood = 50;
		Data.Peasant.BuildTime = 20.f;
		Data.Peasant.Population = 1;
		Data.Peasant.Speed = 800.f;
		Data.Peasant.CarryCapacity = 10;
		Data.Peasant.GatherFood = 0.7f;
		Data.Peasant.GatherWood = 0.7f;
		Data.Peasant.GatherStone = 0.7f;
		Data.Peasant.GatherGold = 0.7f;
		Data.House.CostWood = 50;
		Data.House.BuildTime = 10.f;
		Data.House.Population = 10;
		Data.Farm.CostWood = 75;
		Data.Farm.BuildTime = 7.5f;
		Data.MiningCamp.CostWood = 100;
		FHOLAIOpeningStep Camp;
		Camp.Type = n"LumberCamp";
		Camp.WoodCost = 100;
		Camp.NearResource = 1;
		Data.Steps.Add(Camp);
		FHOLAIOpeningStep Mill;
		Mill.Type = n"Mill";
		Mill.WoodCost = 100;
		Mill.NearResource = 0;
		Data.Steps.Add(Mill);
		Data.Army = HOLAIArmy::DefaultData();
		FHOLAIOpeningStep Barracks;
		Barracks.Type = n"Barracks";
		Barracks.WoodCost = 150;
		Data.ArmySteps.Add(Barracks);
		FHOLAIOpeningStep Range;
		Range.Type = n"ArcheryRange";
		Range.WoodCost = 150;
		Data.ArmySteps.Add(Range);
		return Data;
	}

	// The part of the summary for a resource (0 food, 1 wood, 2 stone, 3 gold).
	FHOLAIResourceSummary PartOf(const FHOLAISummary& Summary, int Resource)
	{
		if (Resource == 0)
		{
			return Summary.Food;
		}
		if (Resource == 1)
		{
			return Summary.Wood;
		}
		if (Resource == 2)
		{
			return Summary.Stone;
		}
		return Summary.Gold;
	}

	FString NameOf(int Resource)
	{
		if (Resource == 0)
		{
			return "Food";
		}
		if (Resource == 1)
		{
			return "Wood";
		}
		if (Resource == 2)
		{
			return "Stone";
		}
		return "Gold";
	}

	int WeightOf(const FHOLAIOpeningData& Data, int Resource)
	{
		if (Resource == 0)
		{
			return Data.WeightFood;
		}
		if (Resource == 1)
		{
			return Data.WeightWood;
		}
		if (Resource == 2)
		{
			return Data.WeightStone;
		}
		return Data.WeightGold;
	}

	// The slot has a building of this type, in any state (a foundation counts).
	bool HasBuilding(const FHOLAISummary& Summary, FName Type)
	{
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			if (Summary.Buildings[Index].TypeName == Type)
			{
				return true;
			}
		}
		return false;
	}

	// Units waiting in a queue for their turn (the head in production already has its place in PopulationUsed).
	int WaitingInQueues(const FHOLAISummary& Summary)
	{
		int Waiting = 0;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			Waiting += Summary.Buildings[Index].Queue.Num();
			if (Summary.Buildings[Index].bProducing)
			{
				Waiting -= 1;
			}
		}
		return Waiting;
	}

	// The places left: cap - used - waiting in a queue.
	int PlacesLeft(const FHOLAISummary& Summary)
	{
		return Summary.PopulationCap - Summary.PopulationUsed - WaitingInQueues(Summary);
	}

	TArray<int> GatherersOf(const FHOLAISummary& Summary)
	{
		TArray<int> Counts;
		Counts.Add(Summary.Food.Peasants);
		Counts.Add(Summary.Wood.Peasants);
		Counts.Add(Summary.Stone.Peasants);
		Counts.Add(Summary.Gold.Peasants);
		return Counts;
	}

	int SumOf(const TArray<int>& Counts)
	{
		return Counts[0] + Counts[1] + Counts[2] + Counts[3];
	}

	// The buildings of a type the slot has (any state).
	int CountBuildings(const FHOLAISummary& Summary, FName Type)
	{
		int Count = 0;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			if (Summary.Buildings[Index].TypeName == Type)
			{
				Count++;
			}
		}
		return Count;
	}

	// The slot has a building of this type (any state) within 100 cm of the point, on the ground plane.
	bool HasBuildingAt(const FHOLAISummary& Summary, FName Type, FVector Point)
	{
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			FVector Away = Summary.Buildings[Index].Location - Point;
			Away.Z = 0;
			if (Summary.Buildings[Index].TypeName == Type && Away.Size() < 100.0)
			{
				return true;
			}
		}
		return false;
	}

	// Sites under way: buildings not finished (the centre apart, it is not built by the AI).
	int SitesUnderWay(const FHOLAISummary& Summary)
	{
		int Sites = 0;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			if (Summary.Buildings[Index].State != EHOLConstructionState::Finished && Summary.Buildings[Index].TypeName != n"MainCentre")
			{
				Sites++;
			}
		}
		return Sites;
	}

	// The places the houses under construction will give.
	int PlacesComing(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		int Coming = 0;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			if (Summary.Buildings[Index].TypeName == n"House" && Summary.Buildings[Index].State != EHOLConstructionState::Finished)
			{
				Coming += Data.House.Population;
			}
		}
		return Coming;
	}

	// The margin of places (IA1.7): what the buildings in production fill during a house's building time and its builder's
	// walk. A producer is a building with a unit in production; the centre counts as one while none is.
	int HouseMargin(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		int Producers = 0;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			if (Summary.Buildings[Index].bProducing)
			{
				Producers++;
			}
		}
		// The military buildings fill places like the centre does, once the economy stands (IA2.4): a finished one not producing now counts.
		if (HOLAINeeds::ArmyEstablished(Summary, Data))
		{
			for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
			{
				if (!Summary.Buildings[Index].bProducing && Summary.Buildings[Index].State == EHOLConstructionState::Finished
					&& IsMilitaryType(Data, Summary.Buildings[Index].TypeName))
				{
					Producers++;
				}
			}
		}
		if (Producers == 0 && Summary.bHasCentre)
		{
			Producers = 1;
		}
		if (Data.Peasant.BuildTime <= 0.f)
		{
			return Producers;
		}
		const int PerProducer = Math::CeilToInt((Data.House.BuildTime + Data.HouseWalkSeconds) / Data.Peasant.BuildTime);
		return Producers * Math::Max(1, PerProducer);
	}

	// A house is wanted when the places left, with the houses coming, are down to the margin and the game's population cap
	// is not reached by what is already there and coming.
	bool HouseWanted(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		if (!Summary.bHasPopulation)
		{
			return false;
		}
		const int Coming = PlacesComing(Summary, Data);
		if (Summary.PopulationCap + Coming >= Data.MaxPopulation)
		{
			return false;
		}
		return PlacesLeft(Summary) + Coming <= HouseMargin(Summary, Data);
	}

	// Seconds the berries (the food sources of the summary) last at the pace of the Peasants on the food: 0 with no source,
	// a very long time with no pace to measure.
	float FoodSecondsLeft(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		if (Summary.Food.Sources.Num() == 0)
		{
			return 0.f;
		}
		float Total = 0.f;
		for (int Index = 0; Index < Summary.Food.Sources.Num(); Index++)
		{
			Total += float(Summary.Food.Sources[Index].Remaining);
		}
		const float Pace = HOLAINeeds::NetRate(Data, Summary, 0) * float(Math::Max(1, Summary.Food.Peasants));
		if (Pace <= 0.f)
		{
			return 1000000.f;
		}
		return Total / Pace;
	}

	// The farms are wanted when the berries last less than the lead, or when the second block is (IA2.7: the food left on the fields
	// says nothing of the places).
	bool FarmsWanted(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		return Summary.bHasCentre && (FoodSecondsLeft(Summary, Data) < Data.FarmLeadSeconds || FarmTarget(Summary, Data) > Data.FarmCount);
	}

	// A second farm block is wanted (IA2.7: the Peasants outnumber the places): the first block is all built (FarmCount farms, none
	// still a site), the food is short (stock under SecondBlockFood), and not one food source has room (every field held, no
	// berries with places all around); under MaxFarmBlocks blocks.
	bool SecondBlockWanted(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		if (Data.MaxFarmBlocks < 2 || !Summary.bHasCentre || Summary.Food.Stock >= Data.SecondBlockFood)
		{
			return false;
		}
		int Farms = 0;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			if (Summary.Buildings[Index].TypeName == n"Farm")
			{
				if (Summary.Buildings[Index].State != EHOLConstructionState::Finished)
				{
					return false;
				}
				Farms++;
			}
		}
		if (Farms < Data.FarmCount || Farms >= Data.FarmCount * Data.MaxFarmBlocks)
		{
			return false;
		}
		return OpenPartOf(Summary.Food).Sources.Num() == 0;
	}

	// The farms the slot is to have: one block's, two once a ninth farm stands (the second block is under way, kept to its end
	// although its new fields are free) or when the second is wanted now.
	int FarmTarget(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		if (Data.MaxFarmBlocks >= 2 && (CountBuildings(Summary, n"Farm") > Data.FarmCount || SecondBlockWanted(Summary, Data)))
		{
			return Data.FarmCount * Data.MaxFarmBlocks;
		}
		return Data.FarmCount;
	}

	// The plan's mill and farms all stand (any state).
	bool PlanBuilt(const FHOLAISummary& Summary, const FHOLAIFarmPlan& Plan)
	{
		if (!HasBuildingAt(Summary, n"Mill", Plan.Mill))
		{
			return false;
		}
		for (int Index = 0; Index < Plan.Farms.Num(); Index++)
		{
			if (!HasBuildingAt(Summary, n"Farm", Plan.Farms[Index]))
			{
				return false;
			}
		}
		return true;
	}

	// The wood a type costs as the data holds it.
	int WoodCostOf(const FHOLAIOpeningData& Data, FName Type)
	{
		if (Type == n"House")
		{
			return Data.House.CostWood;
		}
		if (Type == n"Farm")
		{
			return Data.Farm.CostWood;
		}
		if (Type == n"MiningCamp")
		{
			return Data.MiningCamp.CostWood;
		}
		for (int Index = 0; Index < Data.Steps.Num(); Index++)
		{
			if (Data.Steps[Index].Type == Type)
			{
				return Data.Steps[Index].WoodCost;
			}
		}
		for (int Index = 0; Index < Data.ArmySteps.Num(); Index++)
		{
			if (Data.ArmySteps[Index].Type == Type)
			{
				return Data.ArmySteps[Index].WoodCost;
			}
		}
		return 0;
	}

	// The Peasant sent to build: an idle one first, else the latest born, among those not sent to a site already.
	int PickBuilder(const FHOLAISummary& Summary, const TArray<int>& Busy)
	{
		for (int Index = 0; Index < Summary.IdlePeasants.Num(); Index++)
		{
			if (!Busy.Contains(Summary.IdlePeasants[Index]))
			{
				return Summary.IdlePeasants[Index];
			}
		}
		for (int Index = Summary.PeasantIds.Num() - 1; Index >= 0; Index--)
		{
			if (!Busy.Contains(Summary.PeasantIds[Index]))
			{
				return Summary.PeasantIds[Index];
			}
		}
		return -1;
	}

	// An order for a type at an anchor (or at an exact spot), wood and builder checked.
	FHOLAIBuildChoice OrderOf(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data, FName Type, FVector Anchor, bool bAtSpot, const TArray<int>& Busy)
	{
		FHOLAIBuildChoice Choice;
		if (Summary.PeasantIds.Num() < Data.MinPeasantsToBuild)
		{
			Choice.Nothing = "no builder";
			return Choice;
		}
		if (Summary.Wood.Stock < WoodCostOf(Data, Type))
		{
			Choice.Nothing = "no wood";
			return Choice;
		}
		const int Builder = PickBuilder(Summary, Busy);
		if (Builder < 0)
		{
			Choice.Nothing = "no builder";
			return Choice;
		}
		Choice.bBuild = true;
		Choice.Type = Type;
		Choice.Anchor = Anchor;
		Choice.bAtSpot = bAtSpot;
		if (bAtSpot)
		{
			Choice.Spot = Anchor;
		}
		Choice.Builder = Builder;
		return Choice;
	}

	// The camp type of a resource: the lumber camp for wood, the mining camp for stone and gold (food has the mill).
	FName CampOf(int Resource)
	{
		if (Resource == 1)
		{
			return n"LumberCamp";
		}
		return n"MiningCamp";
	}

	// The next building (IA1.7), one decision, in this order: a house when the room is low (before anything, and not held
	// back by the sites); then, the sites under way being few (Data.MaxSites): the steps of the list (lumber camp, mill,
	// each beside its source), a camp again where a massif is cut (the nearest source far from every deposit, the resource
	// asked for), the farm block when the berries run low (its spots in Plan, asked for with bPlanFarms). Busy are the
	// builders already sent to a site.
	FHOLAIBuildChoice ChooseBuild(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data, const FHOLAIFarmPlan& Plan, const TArray<int>& Busy)
	{
		FHOLAIBuildChoice Choice;
		if (!Summary.bHasCentre)
		{
			Choice.Nothing = "no centre";
			return Choice;
		}

		// 1. The house, on the side of the centre away from the nearest food and wood so it does not stand in the way.
		if (HouseWanted(Summary, Data))
		{
			FVector Toward = FVector(0, 0, 0);
			if (Summary.Food.Sources.Num() > 0)
			{
				Toward += Summary.Food.Sources[0].Location - Summary.CentreLocation;
			}
			if (Summary.Wood.Sources.Num() > 0)
			{
				Toward += Summary.Wood.Sources[0].Location - Summary.CentreLocation;
			}
			Toward.Z = 0;
			FVector Away = FVector(-1, 0, 0);
			if (Toward.Size() > 1.0)
			{
				Away = Toward.GetSafeNormal() * -1.0;
			}
			return OrderOf(Summary, Data, n"House", Summary.CentreLocation + Away * Data.AwayDistance, false, Busy);
		}
		if (SitesUnderWay(Summary) >= Data.MaxSites)
		{
			Choice.Nothing = "busy";
			return Choice;
		}

		// 2. The steps: the first of the list the slot has none of. A step with no source waits for the next ones.
		FString Skipped;
		for (int Index = 0; Index < Data.Steps.Num(); Index++)
		{
			const FHOLAIOpeningStep Step = Data.Steps[Index];
			if (HasBuilding(Summary, Step.Type))
			{
				continue;
			}
			const FHOLAIResourceSummary Part = PartOf(Summary, Step.NearResource);
			if (Part.Sources.Num() == 0)
			{
				Skipped = "no source";
				continue;
			}
			// IAQ-S-2 (D621): a mill destroyed is built again near the refuge, not beside the berries where the enemy stood.
			if (Step.Type == n"Mill" && Data.bMillLost && Plan.bActive)
			{
				// The farm block was planned: its mill spot, moved near the refuge when it was destroyed (RelocateLost).
				return OrderOf(Summary, Data, Step.Type, Plan.Mill, true, Busy);
			}
			const FVector Anchor = (Step.Type == n"Mill" && Data.bMillLost) ? RefugeCentreOf(Summary, Data) : Part.Sources[0].Location;
			return OrderOf(Summary, Data, Step.Type, Anchor, false, Busy);
		}

		// 2b. The military building the composition calls for (IA2.4: Barracks for Spearmen and Men-at-arms, Archery Range for Archers and
		// Crossbowmen), on the enemy side of the centre, once the economy is far enough along and the wood is there; else the ranks below.
		const FName Military = MilitaryBuildingWanted(Summary, Data);
		bool bSaving = false;
		if (Military != NAME_None && Summary.Wood.Stock >= WoodCostOf(Data, Military))
		{
			const FHOLAIBuildChoice Ordered = OrderOf(Summary, Data, Military, MilitaryAnchorFor(Summary, Data, Military), false, Busy);
			if (Ordered.bBuild)
			{
				return Ordered;
			}
		}
		else if (Military != NAME_None && Summary.Food.Stock >= Data.SaveForArmyFood)
		{
			bSaving = true;
		}

		// 3. A camp again where the massif is cut: wood, stone and gold when the needs ask for them; one camp at a time.
		FHOLAINeeds Needs = HOLAINeeds::Compute(Summary, Data);
		for (int Resource = 1; Resource < 4; Resource++)
		{
			const FHOLAIResourceSummary Part = PartOf(Summary, Resource);
			if (Part.Sources.Num() == 0 || Needs.Share[Resource] <= 0.f || Part.Sources[0].DepositDistance <= Data.CampFarDistance)
			{
				continue;
			}
			bool bCampComing = false;
			for (int Each = 0; Each < Summary.Buildings.Num(); Each++)
			{
				bCampComing = bCampComing || (Summary.Buildings[Each].TypeName == CampOf(Resource) && Summary.Buildings[Each].State != EHOLConstructionState::Finished);
			}
			if (bCampComing)
			{
				continue;
			}
			return OrderOf(Summary, Data, CampOf(Resource), Part.Sources[0].Location, false, Busy);
		}

		// 3b. The wood is kept for the military building while the food is comfortable.
		if (bSaving)
		{
			Choice.Nothing = "saving wood";
			return Choice;
		}

		// 4. The farm block: its mill and its farms in turn at the planned spots; planned first.
		if (Plan.bActive && !PlanBuilt(Summary, Plan))
		{
			if (!HasBuildingAt(Summary, n"Mill", Plan.Mill))
			{
				return OrderOf(Summary, Data, n"Mill", Plan.Mill, true, Busy);
			}
			for (int Index = 0; Index < Plan.Farms.Num(); Index++)
			{
				if (!HasBuildingAt(Summary, n"Farm", Plan.Farms[Index]))
				{
					return OrderOf(Summary, Data, n"Farm", Plan.Farms[Index], true, Busy);
				}
			}
		}
		else if (FarmsWanted(Summary, Data) && CountBuildings(Summary, n"Farm") < FarmTarget(Summary, Data)
			&& Summary.Wood.Stock >= WoodCostOf(Data, n"Mill") && PickBuilder(Summary, Busy) >= 0
				&& Summary.PeasantIds.Num() >= Data.MinPeasantsToBuild)
		{
			Choice.bPlanFarms = true;
			Choice.Nothing = "plan farms";
			return Choice;
		}

		if (Skipped.Len() > 0)
		{
			Choice.Nothing = Skipped;
			return Choice;
		}
		Choice.Nothing = "done";
		return Choice;
	}

	// The same, without a farm block planned and no builder busy.
	FHOLAIBuildChoice ChooseBuild(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		FHOLAIFarmPlan NoPlan;
		TArray<int> NoBusy;
		return ChooseBuild(Summary, Data, NoPlan, NoBusy);
	}

	// The direction from the centre toward the enemy centre on the ground (+X when the enemy centre is unknown).
	FVector TowardEnemy(const FHOLAISummary& Summary)
	{
		FVector Toward = FVector(1, 0, 0);
		if (Summary.bHasEnemyCentre)
		{
			FVector Line = Summary.EnemyCentreLocation - Summary.CentreLocation;
			Line.Z = 0;
			if (Line.Size() > 1.0)
			{
				Toward = Line.GetSafeNormal();
			}
		}
		return Toward;
	}

	// The soldiers' rally point (IA2.4): the centre plus RallyDistance toward the enemy centre (+X when unknown); a point, not a source.
	FVector RallyPointOf(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		return Summary.CentreLocation + TowardEnemy(Summary) * Data.RallyDistance;
	}

	// Where the search for a military building's spot starts: on the enemy side of the centre.
	FVector MilitaryAnchor(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		return Summary.CentreLocation + TowardEnemy(Summary) * Data.MilitaryDistance;
	}

	// Where the search for the Watch Tower's spot starts: the military anchor moved TowerSideOffset to the side (perpendicular to the
	// line toward the enemy), so the tower does not rise on the soldiers' rally point.
	FVector TowerAnchor(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		const FVector Toward = TowardEnemy(Summary);
		const FVector Side = FVector(-Toward.Y, Toward.X, 0);
		return MilitaryAnchor(Summary, Data) + Side * Data.TowerSideOffset;
	}

	// Where the search for the Stable's or a barracks' spot starts: the military anchor moved MilitarySideOffset to the side OPPOSITE the
	// tower's (TowerAnchor), so neither rises on the soldiers' rally point.
	FVector MilitaryBuildingAnchor(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		const FVector Toward = TowardEnemy(Summary);
		const FVector Side = FVector(-Toward.Y, Toward.X, 0);
		return MilitaryAnchor(Summary, Data) - Side * Data.MilitarySideOffset;
	}

	// Where the search for the spot of a military building of this Type starts: the Archery Range's is moved one more MilitarySideOffset to
	// the same side (beside the Barracks' spot, not on it: sharing the anchor let the Barracks take it and put the Range 200 cm from the
	// rally point, glorfindel_ai_barracks 2026-11-27).
	FVector MilitaryAnchorFor(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data, FName Type)
	{
		const FVector Anchor = MilitaryBuildingAnchor(Summary, Data);
		if (Type != n"ArcheryRange")
		{
			return Anchor;
		}
		const FVector Toward = TowardEnemy(Summary);
		const FVector Side = FVector(-Toward.Y, Toward.X, 0);
		return Anchor - Side * Data.MilitarySideOffset;
	}

	bool IsMilitaryType(const FHOLAIOpeningData& Data, FName Type)
	{
		return HOLAIArmy::BuildingsOf(Data.Army).Contains(Type);
	}

	// The military building the composition calls for that the slot has none of (any state): none (NAME_None) when it has it or the
	// economy is not yet far enough along (ArmyBuildPeasants) or the first house, camp and mill are not all there.
	FName MilitaryBuildingWanted(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		if (PeasantsCountedOf(Summary) < Data.ArmyBuildPeasants || CountBuildings(Summary, n"House") < 1)
		{
			return NAME_None;
		}
		for (int Index = 0; Index < Data.Steps.Num(); Index++)
		{
			if (!HasBuilding(Summary, Data.Steps[Index].Type) && PartOf(Summary, Data.Steps[Index].NearResource).Sources.Num() > 0)
			{
				return NAME_None;
			}
		}
		const FHOLAIComposition Choice = HOLAIArmy::ChooseComposition(Summary, Data.Army);
		if (!Choice.bValid || Choice.Building == NAME_None || HasBuilding(Summary, Choice.Building))
		{
			return NAME_None;
		}
		return Choice.Building;
	}

	int PeasantsCountedOf(const FHOLAISummary& Summary)
	{
		return HOLAINeeds::PeasantsCounted(Summary);
	}

	// The orders of the finished military buildings (IA2.4), in the order of the summary: each gets its rally (the brain sends it when it
	// is new) and, once the economy stands, a unit to queue when its queue is under MilitaryQueue, the composition restricted to it
	// picks one, the stock pays it after the units chosen before in this thought, a place is left (Reserved: places taken by orders
	// the brain gave in this thought before) and, a house being wanted, the wood left still pays it.
	FHOLAIMilitaryChoice ChooseMilitary(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data, int Reserved)
	{
		FHOLAIMilitaryChoice Choice;
		Choice.RallyPoint = RallyPointOf(Summary, Data);
		const bool bEstablished = HOLAINeeds::ArmyEstablished(Summary, Data);
		const bool bHouse = HouseWanted(Summary, Data);
		int Places = PlacesLeft(Summary) - Reserved;
		int Food = Summary.Food.Stock;
		int Wood = Summary.Wood.Stock;
		int Stone = Summary.Stone.Stock;
		int Gold = Summary.Gold.Stock;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			const FHOLAIBuilding Building = Summary.Buildings[Index];
			if (Building.State != EHOLConstructionState::Finished || !IsMilitaryType(Data, Building.TypeName))
			{
				continue;
			}
			FHOLAIMilitaryOrder Order;
			Order.Building = Building.TypeName;
			Order.Location = Building.Location;
			if (bEstablished && Building.Queue.Num() < Data.MilitaryQueue && Places > 0)
			{
				const FHOLAIComposition Pick = HOLAIArmy::ChooseComposition(Summary, Data.Army, Building.TypeName);
				const FHOLAITypeFigures Unit = HOLAIArmy::FiguresOf(Data.Army, Pick.Type);
				const bool bKnown = Pick.bValid && HOLAIArmy::HasFigures(Data.Army, Pick.Type);
				bool bPays = bKnown && Food >= Unit.CostFood && Wood >= Unit.CostWood && Stone >= Unit.CostStone && Gold >= Unit.CostGold;
				if (bPays && bHouse && Wood - Unit.CostWood < Data.House.CostWood)
				{
					bPays = false;
				}
				if (bPays)
				{
					Order.bQueue = true;
					Order.Unit = Pick.Type;
					Food -= Unit.CostFood;
					Wood -= Unit.CostWood;
					Stone -= Unit.CostStone;
					Gold -= Unit.CostGold;
					Places -= Math::Max(1, Unit.Population);
				}
			}
			Choice.Orders.Add(Order);
		}
		return Choice;
	}

	// A Peasant at the centre while its queue, the population and the food allow, and the Peasants are under the target; the
	// rally of the new ones on the nearest source of the resource that lacks Peasants.
	FHOLAIProduceChoice ChooseProduction(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		FHOLAIProduceChoice Choice;
		int CentreIndex = -1;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			if (Summary.Buildings[Index].TypeName == n"MainCentre")
			{
				CentreIndex = Index;
				break;
			}
		}
		if (CentreIndex < 0 || Summary.Buildings[CentreIndex].State != EHOLConstructionState::Finished)
		{
			Choice.Nothing = "no centre";
			return Choice;
		}
		const FHOLAIBuilding Centre = Summary.Buildings[CentreIndex];
		if (Centre.Queue.Num() >= Data.QueueLength)
		{
			Choice.Nothing = "queue full";
			return Choice;
		}
		if (!Summary.bHasPopulation || PlacesLeft(Summary) <= 0)
		{
			Choice.Nothing = "no room";
			return Choice;
		}
		if (Summary.Food.Stock < Data.Peasant.CostFood)
		{
			Choice.Nothing = "no food";
			return Choice;
		}
		if (HOLAINeeds::PeasantsCounted(Summary) >= Data.PeasantTarget)
		{
			Choice.Nothing = "target reached";
			return Choice;
		}

		Choice.bProduce = true;
		Choice.Type = HOLAIWorker::TypeOf(Summary.Faction);
			Choice.Centre = Centre.Location;
		TArray<int> Counts = GatherersOf(Summary);
		// IA1.7b: the sources whose places are all held are left out (a new Peasant would stand idle in front of them).
		const FHOLAISummary Open = OpenSummary(Summary, Data);
		const FHOLAINeeds Needs = HOLAINeeds::Compute(Open, Data);
		const int Resource = HOLAINeeds::MostLacking(Needs, Counts, SumOf(Counts) + 1);
		if (Resource >= 0)
		{
			const FHOLAISourceNear Source = PartOf(Open, Resource).Sources[0];
			Choice.RallyResource = Resource;
			Choice.RallySource = Source.SourceIndex;
			Choice.RallyPoint = Source.Location;
		}
		return Choice;
	}

	// A part without the sources whose places are all held (IA1.7b: a farm field has one) and those a Peasant has just stood idle
	// in front of for want of a spot (IA2.6b, bFull: a vein of a few spots): a Peasant sent there would stand idle in front of
	// them. The sources with places all around (Places 0) are held only when full.
	FHOLAIResourceSummary OpenPartOf(const FHOLAIResourceSummary& Part)
	{
		FHOLAIResourceSummary Open = Part;
		Open.Sources.Empty();
		for (int Index = 0; Index < Part.Sources.Num(); Index++)
		{
			if (!Part.Sources[Index].bFull && (Part.Sources[Index].Places <= 0 || Part.Sources[Index].Occupants < Part.Sources[Index].Places))
			{
				Open.Sources.Add(Part.Sources[Index]);
			}
		}
		return Open;
	}

	// The summary as the Peasants to send see it: the held sources left out.
	FHOLAISummary WithoutHeldSources(const FHOLAISummary& Summary)
	{
		FHOLAISummary Open = Summary;
		Open.Food = OpenPartOf(Summary.Food);
		Open.Wood = OpenPartOf(Summary.Wood);
		Open.Stone = OpenPartOf(Summary.Stone);
		Open.Gold = OpenPartOf(Summary.Gold);
		return Open;
	}

	// A part without the sources an enemy soldier stands within Reach of: the Peasants there would run from it (HOLAIArmy::FleeOrders), come
	// back idle, be sent to the same source again, and so on in a loop (found in a real game: ai_easy, soldiers at the berries).
	FHOLAIResourceSummary SafePartOf(const FHOLAIResourceSummary& Part, const FHOLAISummary& Summary, float Reach)
	{
		FHOLAIResourceSummary Safe = Part;
		Safe.Sources.Empty();
		for (int Index = 0; Index < Part.Sources.Num(); Index++)
		{
			bool bSafe = true;
			for (int Each = 0; Each < Summary.Enemies.Num() && bSafe; Each++)
			{
				bSafe = !HOLAIArmy::IsThreatening(Summary.Enemies[Each]) || HOLAIArmy::FlatDistance(Summary.Enemies[Each].Location, Part.Sources[Index].Location) > Reach;
			}
			if (bSafe)
			{
				Safe.Sources.Add(Part.Sources[Index]);
			}
		}
		return Safe;
	}

	// The summary as the Peasants to send see it: the held sources left out, and those an enemy soldier stands by (the Peasants' flight
	// radius, and a margin for the width of the source).
	FHOLAISummary OpenSummary(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		FHOLAISummary Open = WithoutHeldSources(Summary);
		const float Reach = Data.Army.FleeRadius + 300.f;
		Open.Food = SafePartOf(Open.Food, Summary, Reach);
		Open.Wood = SafePartOf(Open.Wood, Summary, Reach);
		Open.Stone = SafePartOf(Open.Stone, Summary, Reach);
		Open.Gold = SafePartOf(Open.Gold, Summary, Reach);
		return Open;
	}

	// How many of the Peasants sent in this thought (Taken: the source of each) go to SourceIndex.
	int TakenOf(const TArray<int>& Taken, int SourceIndex)
	{
		int Count = 0;
		for (int Index = 0; Index < Taken.Num(); Index++)
		{
			if (Taken[Index] == SourceIndex)
			{
				Count++;
			}
		}
		return Count;
	}

	// The first source of the part (nearest first) with a place for one more Peasant, those Taken counted; -1 when all are held.
	int FreeSourceOf(const FHOLAIResourceSummary& Part, const TArray<int>& Taken)
	{
		for (int Index = 0; Index < Part.Sources.Num(); Index++)
		{
			const FHOLAISourceNear Source = Part.Sources[Index];
			if (Source.Places <= 0 || Source.Occupants + TakenOf(Taken, Source.SourceIndex) < Source.Places)
			{
				return Index;
			}
		}
		return -1;
	}

	// The needs with the share of a resource put to 0 when its sources have no place left for one more Peasant.
	FHOLAINeeds WithRoom(const FHOLAINeeds& Needs, const FHOLAISummary& Summary, const TArray<int>& Taken)
	{
		FHOLAINeeds Roomy = Needs;
		for (int Resource = 0; Resource < 4; Resource++)
		{
			if (FreeSourceOf(PartOf(Summary, Resource), Taken) < 0)
			{
				Roomy.Share[Resource] = 0.f;
			}
		}
		return Roomy;
	}

	// The resource with a place free and the lowest stock (a tie: food, wood, stone, gold), -1 when none (the IA0.4 rule).
	int LowestStockWithRoom(const FHOLAISummary& Summary, const TArray<int>& Taken)
	{
		int Best = -1;
		for (int Resource = 0; Resource < 4; Resource++)
		{
			if (FreeSourceOf(PartOf(Summary, Resource), Taken) < 0)
			{
				continue;
			}
			if (Best < 0 || PartOf(Summary, Resource).Stock < PartOf(Summary, Best).Stock)
			{
				Best = Resource;
			}
		}
		return Best;
	}

	// Adds a Peasant to the group of its source (made when there is none yet).
	void AddToGroup(TArray<FHOLAIGatherGroup>& Groups, int Resource, int SourceIndex, int Peasant)
	{
		for (int Index = 0; Index < Groups.Num(); Index++)
		{
			if (Groups[Index].SourceIndex == SourceIndex)
			{
				Groups[Index].Peasants.Add(Peasant);
				return;
			}
		}
		FHOLAIGatherGroup Group;
		Group.Resource = Resource;
		Group.ResourceName = NameOf(Resource);
		Group.SourceIndex = SourceIndex;
		Group.Peasants.Add(Peasant);
		Groups.Add(Group);
	}

	// The Peasants Free spread by the needs (HOLAINeeds.as): each goes, in order, to the resource that lacks Peasants most
	// against its share (those already gathering and those sent before it counted), to the nearest source of that resource with
	// a place for it (IA1.7b: a farm field has one; the held ones are left out, and a resource whose places are all taken has no
	// share left). One group per source, in the order food, wood, stone, gold. A source used up has left the summary: its
	// Peasants, idle, come here and go to what is left. Without a share on any resource with room, each goes to the lowest stock
	// among those with room (the IA0.4 rule); with no room anywhere, it is not sent.
	TArray<FHOLAIGatherGroup> SplitGather(const FHOLAISummary& Summary, const FHOLAIOpeningData& Data, const TArray<int>& Free)
	{
		TArray<FHOLAIGatherGroup> Found;
		TArray<FHOLAIGatherGroup> Groups;
		if (Free.Num() == 0)
		{
			return Groups;
		}
		const FHOLAISummary Open = OpenSummary(Summary, Data);
		TArray<int> Counts = GatherersOf(Summary);
		const int Total = SumOf(Counts) + Free.Num();
		const FHOLAINeeds Needs = HOLAINeeds::Compute(Open, Data);
		TArray<int> Taken;
		for (int Index = 0; Index < Free.Num(); Index++)
		{
			int Resource = HOLAINeeds::MostLacking(WithRoom(Needs, Open, Taken), Counts, Total);
			if (Resource < 0)
			{
				Resource = LowestStockWithRoom(Open, Taken);
			}
			if (Resource < 0)
			{
				continue;
			}
			Counts[Resource] = Counts[Resource] + 1;
			const int SourceIndex = PartOf(Open, Resource).Sources[FreeSourceOf(PartOf(Open, Resource), Taken)].SourceIndex;
			Taken.Add(SourceIndex);
			AddToGroup(Found, Resource, SourceIndex, Free[Index]);
		}
		for (int Resource = 0; Resource < 4; Resource++)
		{
			for (int Index = 0; Index < Found.Num(); Index++)
			{
				if (Found[Index].Resource == Resource)
				{
					Groups.Add(Found[Index]);
				}
			}
		}
		return Groups;
	}
}
