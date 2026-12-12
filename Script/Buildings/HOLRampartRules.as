// Rampart (praticable wall walk), pure rule (F12, FortificationsInProgress.md; D24, D694 (3), D1002, D371, D374). Who may climb a stone wall
// by a tower or a stone gate, who may come down, what a fall costs, which units fall when a segment goes, which wall the siege aims at first.
// No world access, tested in Script\Tests\HOLRampartRules_Test.as. NOT here (C++, reported): the two-level navigation (walk surface on the top
// of the segments, links to the ground at the towers and gates), the per-unit "on the rampart" state, the render height, the fall itself.
// The type names are the ROW names of BuildingTypes.csv (StoneWall, StoneTower, ReinforcedTower; the rows exist since walls-1520, F10),
// not the names the plan once gave (TowerStone / TowerReinforced). The stone gate (StoneGate) and the Bastion are NOT listed: whether the gate is an access is not decided (F10, D714).

// D1002: 1 (the default) = the hero climbs with the foot soldiers and the shooters; 0 = he stays on the ground.
const FConsoleVariable CVar_RampartHero("hol.Rampart.Hero", 1);
// Provisional (value to propose, F12): a fall costs this share of the unit's maximum health, rounded up, at least 1.
const FConsoleVariable CVar_RampartFallDamagePercent("hol.Rampart.FallDamagePercent", 25);
// Provisional (value to propose, Retours\Q-bonus-hauteur-tireurs.md): the height bonus of a shooter on the wall walk or in a tower, in percent of
// its damage and of its range ("+ damage and / or + range", D693: both on by default; 0 switches one off).
const FConsoleVariable CVar_RampartHeightDamagePercent("hol.Rampart.HeightDamagePercent", 20);
const FConsoleVariable CVar_RampartHeightRangePercent("hol.Rampart.HeightRangePercent", 10);

namespace HOLRampart
{
	// D24: only the stone wall has a wall walk, the wooden wall (palisade) has none.
	bool IsWalkableWall(FName BuildingType)
	{
		return BuildingType == n"StoneWall";
	}

	// D694 (2): a unit gets up by a stone tower or a reinforced tower (the watch tower is the AoE4 tower, not an access).
	bool IsAccessPoint(FName BuildingType)
	{
		return BuildingType == n"StoneTower" || BuildingType == n"ReinforcedTower";
	}

	// D694 (3), D1002: foot soldiers and shooters (and the hero, setting hol.Rampart.Hero); never cavalry nor siege. Kinds are HOLGarrison::Kind*.
	// The Regicide King (D365) follows the hero setting (NOT decided by a rule of its own).
	bool KindMayClimb(int Kind)
	{
		if (Kind == HOLGarrison::KindMeleeInfantry || Kind == HOLGarrison::KindRangedInfantry)
			return true;
		if (Kind == HOLGarrison::KindHero || Kind == HOLGarrison::KindKing)
			return CVar_RampartHero.GetInt() != 0;
		return false;
	}

	// A unit gets onto the wall by a FINISHED access point of its own slot, or of an ally while allied (D371, bAlly is the diplomatic state now);
	// an enemy only by a tower he holds (the access point is then of his slot).
	bool MayClimb(int Kind, int UnitSlot, int AccessSlot, bool bAlly, FName AccessType, bool bAccessFinished)
	{
		if (!bAccessFinished || !IsAccessPoint(AccessType) || !KindMayClimb(Kind))
			return false;
		return UnitSlot == AccessSlot || bAlly;
	}

	// Coming down uses the same doors: after the rupture of an alliance (D374) the former ally stays stuck on the wall.
	bool MayDescend(int UnitSlot, int AccessSlot, bool bAlly)
	{
		return UnitSlot == AccessSlot || bAlly;
	}

	// What a fall costs a unit of this maximum health (provisional share, rounded up, at least 1).
	int FallDamage(int MaxHealth)
	{
		int Percent = Math::Clamp(CVar_RampartFallDamagePercent.GetInt(), 0, 100);
		return Math::Max(1, (MaxHealth * Percent + 99) / 100);
	}

	// Health after the fall: the damage can kill, never below 0.
	int HealthAfterFall(int Health, int MaxHealth)
	{
		return Math::Max(0, Health - FallDamage(MaxHealth));
	}

	// The units that stand on the destroyed segment (within HalfLength cm of its centre on the ground plane) fall; the others stay.
	TArray<int> FallingUnits(const TArray<FVector>& UnitPositions, const FVector& SegmentCentre, double HalfLength)
	{
		TArray<int> Falling;
		for (int Index = 0; Index < UnitPositions.Num(); Index++)
		{
			double DX = UnitPositions[Index].X - SegmentCentre.X;
			double DY = UnitPositions[Index].Y - SegmentCentre.Y;
			if (DX * DX + DY * DY <= HalfLength * HalfLength)
				Falling.Add(Index);
		}
		return Falling;
	}

	// The siege aims first at a segment that carries units (D24), the nearest of them; with none carrying, the nearest segment; -1 = no segment.
	int PickSiegeTarget(const TArray<int>& Occupants, const TArray<double>& Distances)
	{
		int Best = -1;
		const int Count = Math::Min(Occupants.Num(), Distances.Num());
		for (int Index = 0; Index < Count; Index++)
		{
			if (Best < 0)
			{
				Best = Index;
				continue;
			}
			bool bCarries = Occupants[Index] > 0;
			bool bBestCarries = Occupants[Best] > 0;
			if (bCarries != bBestCarries)
			{
				if (bCarries)
					Best = Index;
			}
			else if (Distances[Index] < Distances[Best])
			{
				Best = Index;
			}
		}
		return Best;
	}

	// F12 / prio:249 (D23, D693): a SHOOTER on the wall walk or garrisoned in a tower hits harder and farther than on the ground; nobody else, and the
	// bonus does not stack (wall walk and tower together count once). The combat itself (HOLCombatRules GetDamage, Mass) stays C++: it must call these.
	bool HasHeight(int Kind, bool bOnRampart, bool bInTower)
	{
		return Kind == HOLGarrison::KindRangedInfantry && (bOnRampart || bInTower);
	}

	double HeightDamage(double BaseDamage, int Kind, bool bOnRampart, bool bInTower)
	{
		if (!HasHeight(Kind, bOnRampart, bInTower))
			return BaseDamage;
		return BaseDamage * (100 + Math::Max(0, CVar_RampartHeightDamagePercent.GetInt())) / 100;
	}

	double HeightRange(double BaseRange, int Kind, bool bOnRampart, bool bInTower)
	{
		if (!HasHeight(Kind, bOnRampart, bInTower))
			return BaseRange;
		return BaseRange * (100 + Math::Max(0, CVar_RampartHeightRangePercent.GetInt())) / 100;
	}
}
