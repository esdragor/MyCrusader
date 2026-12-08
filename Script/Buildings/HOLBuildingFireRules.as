// Building fire (D884, Q-towerwood-tir = A): the pure rules of a building that shoots (the Wood watch tower: 5 damage, one shot every
// 1.625 s, reach 3000 cm, shoots even when empty). The figures come from the building type row (BuildingAttack, BuildingAttackInterval,
// BuildingAttackRange, BuildingFiresEmpty), never from here. The C++ processor (HOLCombatProcessor) calls these functions per building
// per step once the lot C++ of the session binds them; until then nothing in the game reads them.

namespace HOLBuildingFire
{
	// Does this building shoot at all right now: a row with an attack, a FINISHED building, and someone inside unless the row says it
	// fires empty.
	bool CanFire(const FHOLBuildingTypeRow& Row, EHOLConstructionState State, int Occupants)
	{
		if (Row.BuildingAttack <= 0 || Row.BuildingAttackInterval <= 0.f || Row.BuildingAttackRange <= 0.f)
			return false;
		if (State != EHOLConstructionState::Finished)
			return false;
		return Row.BuildingFiresEmpty || Occupants > 0;
	}

	// Index in Foes of the nearest foe within Range of From (distance ground plane, Z ignored); -1 when none is in reach.
	int NearestTargetIndex(const FVector& From, const TArray<FVector>& Foes, float Range)
	{
		int Best = -1;
		float BestSquared = Range * Range;
		for (int Index = 0; Index < Foes.Num(); Index++)
		{
			const float DX = Foes[Index].X - From.X;
			const float DY = Foes[Index].Y - From.Y;
			const float Squared = DX * DX + DY * DY;
			if (Squared <= BestSquared)
			{
				BestSquared = Squared;
				Best = Index;
			}
		}
		return Best;
	}

	// One step of the cadence: Cooldown is the time left before the next shot. Returns true when a shot leaves in this step (Cooldown
	// reaches 0), then Cooldown is rearmed to Interval (the excess of the step is kept so the mean rate stays 1 / Interval).
	bool StepCooldown(float& Cooldown, float DeltaSeconds, float Interval)
	{
		if (Interval <= 0.f)
			return false;
		Cooldown -= DeltaSeconds;
		if (Cooldown > 0.f)
			return false;
		Cooldown += Interval;
		if (Cooldown < 0.f)
			Cooldown = 0.f;
		return true;
	}
}
