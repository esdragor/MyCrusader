// The AI and the ramparts (FORTIFICATIONS prio:252, F14, GDD 6.2; D24, D694 (3)).
// DEFENCE: when an assault comes near one of its stone wall segments, the AI's shooters near that segment go up on the wall walk (HOLRampart::MayClimb
// for the access rule: a finished stone tower or reinforced tower of its own; UHOLUnitSubsystem::SetOnRampart for the state); when no assault is near
// any segment any more, they come down. Only the STATE is set here: the two-level navigation (the unit really walking up the tower) is the C++ of
// prio:251 and is NOT done; until it lands the unit is marked and listed on the segment (so that the combat gives it the height bonus and the siege
// sees the occupied wall) while it stays where it stands.
// ATTACK (prio:253 (3), wired): the wall or gate the AI's engines aim at is the one that carries units, else the nearest (HOLRampart::PickSiegeTarget), among
// the enemy walls and gates of FHOLAISummary::EnemyBuildings within hol.AI.RampartSiegeReach of the engine (PlanSiege, IssueSiege; HOLAIBrain::ThinkRamparts).
// Provisional values (AI choices, until the simulations): hol.AI.Ramparts 0 switches the whole thing off.

const FConsoleVariable CVar_AIRamparts("hol.AI.Ramparts", 1);
// An enemy soldier within this distance (cm) of one of its segments is an assault near it.
const FConsoleVariable CVar_AIRampartAssaultRadius("hol.AI.RampartAssaultRadius", 3000);
// Its shooters within this distance (cm) of the threatened segment go up.
const FConsoleVariable CVar_AIRampartReach("hol.AI.RampartReach", 2500);
// At most this many shooters on one segment.
const FConsoleVariable CVar_AIRampartPerSegment("hol.AI.RampartPerSegment", 4);
// prio:253 (3): an engine of the siege within this distance (cm) of an enemy wall or gate is sent against it.
const FConsoleVariable CVar_AIRampartSiegeReach("hol.AI.RampartSiegeReach", 10000);

// prio:253 (2), D1093 (B, "goulot d'entree"): the AI's enclosure is NOT a ring but an entrance bottleneck on the axis from its own centre to the enemy centre:
// two (or three) wall segments across the axis with a gate between them, at ONE fixed distance from the centre (open on the sides: it can be walked around).
// hol.AI.Entrance 0 = no enclosure (the earlier default C of D696). Provisional values (AI choices, until the simulations).
const FConsoleVariable CVar_AIEntrance("hol.AI.Entrance", 1);
// The one radius (cm): the distance from the own centre to the gate, along the axis toward the enemy centre.
const FConsoleVariable CVar_AIEntranceRadius("hol.AI.EntranceRadius", 3000);
// 2 or 3 wall segments (the third prolongs the second side).
const FConsoleVariable CVar_AIEntranceSegments("hol.AI.EntranceSegments", 2);
// The length (cm) of one segment.
const FConsoleVariable CVar_AIEntranceSegmentLength("hol.AI.EntranceSegmentLength", 1200);

// The plan of the entrance (pure, no order): the gate point (centre of its tile), the axis the wall runs along (the gate lies along it) and the drags (HOLWallLine
// drag from SegmentStarts[i] to SegmentEnds[i]) of the wall segments, on either side of the gate.
struct FHOLAIEntrancePlan
{
	bool bOk = false;
	// The wall runs along X (the enemy lies mostly along Y) or along Y.
	bool bAlongX = false;
	FVector GatePoint;
	TArray<FVector> SegmentStarts;
	TArray<FVector> SegmentEnds;
}

// The pieces to lay: one world point per wall piece (a cell of the line, the cells under the gate left out) and the gate cells' centre.
struct FHOLAIEntrancePieces
{
	TArray<FVector> Walls;
	FVector Gate;
	bool bAlongX = false;
}

// One siege call (prio:253 (3)): the enemy wall or gate (index into the summary's EnemyBuildings) and the ids of the engines sent against it.
struct FHOLAISiegeCall
{
	int TargetIndex = -1;
	TArray<int> UnitIds;
}

// One call: the segment (index into the summary's buildings) and the ids of the shooters sent up, nearest first.
struct FHOLAIRampartCall
{
	int SegmentIndex = -1;
	TArray<int> UnitIds;
}

namespace HOLAIRamparts
{
	double FlatDistance(FVector A, FVector B)
	{
		const double DX = A.X - B.X;
		const double DY = A.Y - B.Y;
		return Math::Sqrt(DX * DX + DY * DY);
	}

	// The AI owns a finished access point (stone tower or reinforced tower) a shooter of its own slot may climb by (HOLRampart::MayClimb).
	bool HasAccess(int PlayerIndex, const FHOLAISummary& Summary)
	{
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			const FHOLAIBuilding Building = Summary.Buildings[Index];
			if (Building.OwnerPlayer != PlayerIndex)
				continue;
			if (HOLRampart::MayClimb(HOLGarrison::KindRangedInfantry, PlayerIndex, PlayerIndex, false, Building.TypeName, Building.State == EHOLConstructionState::Finished))
				return true;
		}
		return false;
	}

	// The distance from Place to the nearest enemy soldier (a peasant is no assault) within the assault radius; -1 = none.
	double AssaultDistance(const FHOLAISummary& Summary, FVector Place)
	{
		const double Radius = double(Math::Max(0, CVar_AIRampartAssaultRadius.GetInt()));
		double Best = -1.0;
		for (int Index = 0; Index < Summary.Enemies.Num(); Index++)
		{
			const FHOLAIUnit Enemy = Summary.Enemies[Index];
			if (Enemy.Health <= 0 || HOLAIWorker::IsEnemyWorker(Enemy.Type))
				continue;
			const double Distance = FlatDistance(Enemy.Location, Place);
			if (Distance <= Radius && (Best < 0.0 || Distance < Best))
				Best = Distance;
		}
		return Best;
	}

	// The own finished stone wall segments (indices into the summary's buildings) with an assault near them, the nearest assault first.
	TArray<int> ThreatenedSegments(int PlayerIndex, const FHOLAISummary& Summary)
	{
		TArray<int> Found;
		TArray<double> Distances;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			const FHOLAIBuilding Building = Summary.Buildings[Index];
			if (Building.OwnerPlayer != PlayerIndex || Building.State != EHOLConstructionState::Finished || !HOLRampart::IsWalkableWall(Building.TypeName))
				continue;
			const double Distance = AssaultDistance(Summary, Building.Location);
			if (Distance < 0.0)
				continue;
			int At = Found.Num();
			while (At > 0 && Distances[At - 1] > Distance)
				At--;
			Found.Insert(Index, At);
			Distances.Insert(Distance, At);
		}
		return Found;
	}

	// For each threatened segment (nearest assault first), the shooters of the slot near it that go up, nearest first, up to the places left on the wall
	// walk; a unit is promised to one segment only. Nothing without an access tower or with the setting at 0.
	TArray<FHOLAIRampartCall> Plan(int PlayerIndex, const FHOLAISummary& Summary)
	{
		TArray<FHOLAIRampartCall> Calls;
		if (CVar_AIRamparts.GetInt() == 0 || !HasAccess(PlayerIndex, Summary))
			return Calls;
		const double Reach = double(Math::Max(0, CVar_AIRampartReach.GetInt()));
		const int Cap = Math::Max(0, CVar_AIRampartPerSegment.GetInt());
		const TArray<int> Threatened = ThreatenedSegments(PlayerIndex, Summary);
		TArray<int> Taken;
		for (int Each = 0; Each < Threatened.Num(); Each++)
		{
			const FHOLAIBuilding Segment = Summary.Buildings[Threatened[Each]];
			TArray<int> Already;
			if (Segment.Actor != nullptr)
				Segment.Actor.GetRampartOccupants(Already);
			int Free = Cap - Already.Num();
			TArray<int> Ids;
			TArray<double> Distances;
			for (int Index = 0; Index < Summary.Army.Num(); Index++)
			{
				const FHOLAIUnit Unit = Summary.Army[Index];
				if (Unit.OwnerSlot != PlayerIndex || Unit.Health <= 0 || Unit.GarrisonKind != HOLGarrison::KindRangedInfantry)
					continue;
				if (Taken.Contains(Unit.Id) || Already.Contains(Unit.Id))
					continue;
				const double Distance = FlatDistance(Unit.Location, Segment.Location);
				if (Distance > Reach)
					continue;
				int At = Ids.Num();
				while (At > 0 && Distances[At - 1] > Distance)
					At--;
				Ids.Insert(Unit.Id, At);
				Distances.Insert(Distance, At);
			}
			FHOLAIRampartCall Call;
			Call.SegmentIndex = Threatened[Each];
			for (int Pick = 0; Pick < Ids.Num() && Free > 0; Pick++)
			{
				Call.UnitIds.Add(Ids[Pick]);
				Taken.Add(Ids[Pick]);
				Free--;
			}
			if (Call.UnitIds.Num() > 0)
				Calls.Add(Call);
		}
		return Calls;
	}

	// The AI's rampart orders of this think: the planned shooters go up (SetOnRampart); with no assault near any segment, every unit of the slot that
	// stands on a wall walk comes down. Returns how many went up. Server and solo only (the state is the simulation's).
	int Issue(int PlayerIndex, const FHOLAISummary& Summary, UHOLUnitSubsystem Units)
	{
		if (Units == nullptr || CVar_AIRamparts.GetInt() == 0)
			return 0;
		int Sent = 0;
		const TArray<FHOLAIRampartCall> Calls = Plan(PlayerIndex, Summary);
		for (int Each = 0; Each < Calls.Num(); Each++)
		{
			AHOLBuilding Segment = Summary.Buildings[Calls[Each].SegmentIndex].Actor;
			if (Segment == nullptr)
				continue;
			for (int Index = 0; Index < Calls[Each].UnitIds.Num(); Index++)
			{
				const int UnitId = Calls[Each].UnitIds[Index];
				if (!Units.IsOnRampart(UnitId) && Units.SetOnRampart(UnitId, Segment))
					Sent++;
			}
		}
		if (ThreatenedSegments(PlayerIndex, Summary).Num() == 0)
		{
			for (int Index = 0; Index < Summary.Army.Num(); Index++)
			{
				const FHOLAIUnit Unit = Summary.Army[Index];
				if (Unit.OwnerSlot == PlayerIndex && Units.IsOnRampart(Unit.Id))
					Units.SetOnRampart(Unit.Id, nullptr);
			}
		}
		return Sent;
	}

	// The one radius of the entrance (cm), read from hol.AI.EntranceRadius.
	int EntranceRadius()
	{
		return Math::Max(0, CVar_AIEntranceRadius.GetInt());
	}

	// STUB (red first, D1093): no entrance plan yet.
	FHOLAIEntrancePlan PlanEntrance(const FHOLAISummary& Summary, double Tile, int SubDivision)
	{
		FHOLAIEntrancePlan Plan;
		return Plan;
	}

	// STUB (red first, D1093): no piece yet.
	FHOLAIEntrancePieces EntrancePieces(const FHOLAIEntrancePlan& Plan, double Tile, int SubDivision)
	{
		FHOLAIEntrancePieces Pieces;
		return Pieces;
	}

	// The segment the siege aims at among the given enemy segments (finished stone walls): the nearest one to From that carries units, else the nearest
	// one (HOLRampart::PickSiegeTarget); null without a segment.
	AHOLBuilding PickAttackTarget(const TArray<AHOLBuilding>& Segments, FVector From)
	{
		TArray<AHOLBuilding> Kept;
		TArray<int> Occupants;
		TArray<double> Distances;
		for (int Index = 0; Index < Segments.Num(); Index++)
		{
			if (Segments[Index] == nullptr)
				continue;
			TArray<int> On;
			Segments[Index].GetRampartOccupants(On);
			Kept.Add(Segments[Index]);
			Occupants.Add(On.Num());
			Distances.Add(FlatDistance(Segments[Index].GetActorLocation(), From));
		}
		const int Picked = HOLRampart::PickSiegeTarget(Occupants, Distances);
		return Picked >= 0 ? Kept[Picked] : nullptr;
	}

	// An enemy building the siege breaks through: a stone wall segment or a gate (the palisade gate).
	bool IsSiegeObstacle(FName BuildingType)
	{
		return HOLRampart::IsWalkableWall(BuildingType) || HOLWallLine::IsGateType(BuildingType);
	}

	// prio:253 (3): for each engine of the slot (garrison kind siege) with a finished enemy wall or gate within hol.AI.RampartSiegeReach, the obstacle it aims
	// at (HOLRampart::PickSiegeTarget: the one that carries units, else the nearest); the engines that aim at the same one are one call. The obstacles are
	// the summary's EnemyBuildings (HOLAISummary::Make). Nothing with hol.AI.Ramparts at 0.
	TArray<FHOLAISiegeCall> PlanSiege(int PlayerIndex, const FHOLAISummary& Summary)
	{
		TArray<FHOLAISiegeCall> Calls;
		if (CVar_AIRamparts.GetInt() == 0)
			return Calls;
		TArray<int> Obstacles;
		for (int Index = 0; Index < Summary.EnemyBuildings.Num(); Index++)
		{
			const FHOLAIBuilding Building = Summary.EnemyBuildings[Index];
			if (Building.State == EHOLConstructionState::Finished && IsSiegeObstacle(Building.TypeName))
				Obstacles.Add(Index);
		}
		if (Obstacles.Num() == 0)
			return Calls;
		const double Reach = double(Math::Max(0, CVar_AIRampartSiegeReach.GetInt()));
		for (int Each = 0; Each < Summary.Army.Num(); Each++)
		{
			const FHOLAIUnit Engine = Summary.Army[Each];
			if (Engine.OwnerSlot != PlayerIndex || Engine.Health <= 0 || Engine.GarrisonKind != HOLGarrison::KindSiege)
				continue;
			TArray<int> InReach;
			TArray<int> Occupants;
			TArray<double> Distances;
			for (int Pick = 0; Pick < Obstacles.Num(); Pick++)
			{
				const FHOLAIBuilding Building = Summary.EnemyBuildings[Obstacles[Pick]];
				const double Distance = FlatDistance(Engine.Location, Building.Location);
				if (Distance > Reach)
					continue;
				TArray<int> On;
				if (Building.Actor != nullptr)
					Building.Actor.GetRampartOccupants(On);
				InReach.Add(Obstacles[Pick]);
				Occupants.Add(On.Num());
				Distances.Add(Distance);
			}
			const int Picked = HOLRampart::PickSiegeTarget(Occupants, Distances);
			if (Picked < 0)
				continue;
			int Slot = -1;
			for (int Seen = 0; Seen < Calls.Num(); Seen++)
			{
				if (Calls[Seen].TargetIndex == InReach[Picked])
					Slot = Seen;
			}
			if (Slot < 0)
			{
				FHOLAISiegeCall Call;
				Call.TargetIndex = InReach[Picked];
				Calls.Add(Call);
				Slot = Calls.Num() - 1;
			}
			Calls[Slot].UnitIds.Add(Engine.Id);
		}
		return Calls;
	}

	// The AI's siege orders of this think: each planned call attacks its wall or gate (HOLAIOrder::IssueAIAttackBuildingOrder, applied at the next step).
	// Returns how many engines were ordered. Server and solo only.
	int IssueSiege(int PlayerIndex, const FHOLAISummary& Summary)
	{
		int Ordered = 0;
		const TArray<FHOLAISiegeCall> Calls = PlanSiege(PlayerIndex, Summary);
		for (int Each = 0; Each < Calls.Num(); Each++)
		{
			if (HOLAIOrder::IssueAIAttackBuildingOrder(PlayerIndex, Calls[Each].UnitIds, Summary.EnemyBuildings[Calls[Each].TargetIndex].Location))
				Ordered += Calls[Each].UnitIds.Num();
		}
		return Ordered;
	}
}
