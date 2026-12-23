// Stealth zones, pure rule (B3; GDD 8.2, D383, D396): a unit standing in a stealth zone laid by the map is hidden from a camp, unless a unit
// of that camp is in the same zone or within RevealDistance of it (the "very close" enemy, Retours\Q-stealth.md). No world access, tested in
// Script\Fog\HOLStealthRules_Test.as. Not here: the per-camp vision (UHOLVisionSubsystem, C++), the network filter, the zones of a map, the look.
// Outside every zone the rule hides nothing: the normal fog vision applies. Visible = cell in sight AND not hidden by stealth.

// The "very close" distance in cm (D383; default 800 = 2 cells, waiting for Retours\Q-stealth.md).
const FConsoleVariable CVar_StealthRevealDistance("hol.Stealth.RevealDistance", 800);

// Opacity of the player's own units inside a stealth zone, in percent (D824 Q3 B: "half transparent" = 50; the exact value is tunable here).
const FConsoleVariable CVar_StealthOwnOpacityPercent("hol.Stealth.OwnOpacityPercent", 50);

// Spacing in cm between the low trees of a grove (D824 Q3 B: a grove of low trees; provisional look, tunable here).
const FConsoleVariable CVar_StealthGroveTreeSpacing("hol.Stealth.GroveTreeSpacing", 200);
// Height of a low grove tree, in cm (placeholder cone, D824 Q3 B: lower than a 1.80 m unit).
const FConsoleVariable CVar_StealthGroveTreeHeight("hol.Stealth.GroveTreeHeight", 120);

// A stealth zone, provisional shape: an axis-aligned rectangle (centre, half extent), like a blocker cell; the real shape comes with the maps.
struct FHOLStealthZone
{
	FVector2D Center;
	FVector2D HalfExtent;
}

namespace HOLStealth
{
	float RevealDistance()
	{
		return Math::Max(0, CVar_StealthRevealDistance.GetInt());
	}

	bool IsInZone(const FHOLStealthZone& Zone, const FVector2D& Position)
	{
		return Math::Abs(Position.X - Zone.Center.X) <= Zone.HalfExtent.X && Math::Abs(Position.Y - Zone.Center.Y) <= Zone.HalfExtent.Y;
	}

	// Does at least one zone hold the position? (The cheap test the network filter makes before reading any viewer, ARWEN-1353.)
	bool IsInAnyZone(const TArray<FHOLStealthZone>& Zones, const FVector2D& Position)
	{
		for (const FHOLStealthZone& Zone : Zones)
		{
			if (IsInZone(Zone, Position))
				return true;
		}
		return false;
	}

	// Is the unit at UnitPosition hidden from the camp whose units stand at ViewerPositions?
	// Hidden when the unit stands in at least one zone and no viewer is within Distance (inclusive) nor inside a zone holding the unit.
	bool IsHiddenFrom(const TArray<FHOLStealthZone>& Zones, const FVector2D& UnitPosition, const TArray<FVector2D>& ViewerPositions, float Distance)
	{
		bool bInZone = false;
		for (const FHOLStealthZone& Zone : Zones)
		{
			if (IsInZone(Zone, UnitPosition))
			{
				bInZone = true;
				break;
			}
		}
		if (!bInZone)
		{
			return false;
		}
		const float DistanceSquared = Distance * Distance;
		for (const FVector2D& Viewer : ViewerPositions)
		{
			const float DX = Viewer.X - UnitPosition.X;
			const float DY = Viewer.Y - UnitPosition.Y;
			if (DX * DX + DY * DY <= DistanceSquared)
			{
				return false;
			}
			for (const FHOLStealthZone& Zone : Zones)
			{
				if (IsInZone(Zone, UnitPosition) && IsInZone(Zone, Viewer))
				{
					return false;
				}
			}
		}
		return true;
	}

	// Per-camp view (D824 Q1 A): is the unit of UnitCamp at UnitPosition visible, as far as stealth goes, to the camp ViewerCamp whose units stand at ViewerPositions?
	// Allies (same camp) always see it; an enemy camp sees it only through IsHiddenFrom (within Distance, inclusive, or inside the zone).
	bool IsVisibleToCamp(const TArray<FHOLStealthZone>& Zones, int UnitCamp, const FVector2D& UnitPosition, int ViewerCamp, const TArray<FVector2D>& ViewerPositions, float Distance)
	{
		if (ViewerCamp == UnitCamp)
		{
			return true;
		}
		return !IsHiddenFrom(Zones, UnitPosition, ViewerPositions, Distance);
	}

	// Same, with the trap's reveal (CELEBORN-0130, prio:305; FHOLCombatFragment::bTrapRevealed, written by UHOLTrapProcessor): bTrapRevealed = a trap's reveal runs on the unit.
	bool IsVisibleToCamp(const TArray<FHOLStealthZone>& Zones, int UnitCamp, const FVector2D& UnitPosition, int ViewerCamp, const TArray<FVector2D>& ViewerPositions, float Distance, bool bTrapRevealed)
	{
		// The reveal shows the unit to the enemy camps even inside a zone with no viewer near (the trap's reveal beats the grove).
		if (bTrapRevealed)
		{
			return true;
		}
		return IsVisibleToCamp(Zones, UnitCamp, UnitPosition, ViewerCamp, ViewerPositions, Distance);
	}

	// Look (D824 Q3 B): the discreet ground outline of a zone shows when the player hovers it or when one of the player's own units stands in it.
	bool ShowsOutline(const FHOLStealthZone& Zone, bool bHovered, const TArray<FVector2D>& OwnPositions)
	{
		if (bHovered)
		{
			return true;
		}
		for (const FVector2D& Own : OwnPositions)
		{
			if (IsInZone(Zone, Own))
			{
				return true;
			}
		}
		return false;
	}

	// Look (D824 Q3 B): the indices of the zones whose ground outline is drawn this frame. A zone is listed when the cursor's ground point
	// (bHasCursor, CursorPoint) is inside it or when one of the player's own units stands in it (ShowsOutline); ascending index order.
	TArray<int> OutlineZoneIndices(const TArray<FHOLStealthZone>& Zones, bool bHasCursor, const FVector2D& CursorPoint, const TArray<FVector2D>& OwnPositions)
	{
		TArray<int> Shown;
		for (int ZoneIndex = 0; ZoneIndex < Zones.Num(); ZoneIndex++)
		{
			const bool bHovered = bHasCursor && IsInZone(Zones[ZoneIndex], CursorPoint);
			if (ShowsOutline(Zones[ZoneIndex], bHovered, OwnPositions))
				Shown.Add(ZoneIndex);
		}
		return Shown;
	}

	// Look (D824 Q3 B): a unit of the player standing in a stealth zone is drawn half transparent. Render opacity 0..1 (1 = opaque).
	float OwnUnitOpacity(const TArray<FHOLStealthZone>& Zones, const FVector2D& UnitPosition)
	{
		for (const FHOLStealthZone& Zone : Zones)
		{
			if (IsInZone(Zone, UnitPosition))
			{
				return Math::Clamp(CVar_StealthOwnOpacityPercent.GetInt(), 1, 100) / 100.0;
			}
		}
		return 1.0;
	}

	// Look (D824 Q3 B): the ground positions of the low trees of a grove (one zone). One tree per cell of a grid of GroveTreeSpacing cm laid
	// over the zone, centred in its cell and moved by a fixed jitter of at most a quarter of the spacing on each axis: always inside the zone,
	// never two trees closer than half the spacing on one axis, the same zone always gives the same trees (no random number, maps are symmetric).
	TArray<FVector2D> GroveTreePositions(const FHOLStealthZone& Zone)
	{
		TArray<FVector2D> Trees;
		const float Spacing = Math::Max(1, CVar_StealthGroveTreeSpacing.GetInt());
		const int CellsX = Math::FloorToInt(2.0 * Zone.HalfExtent.X / Spacing);
		const int CellsY = Math::FloorToInt(2.0 * Zone.HalfExtent.Y / Spacing);
		const float StartX = Zone.Center.X - CellsX * Spacing * 0.5 + Spacing * 0.5;
		const float StartY = Zone.Center.Y - CellsY * Spacing * 0.5 + Spacing * 0.5;
		for (int CellY = 0; CellY < CellsY; CellY++)
		{
			for (int CellX = 0; CellX < CellsX; CellX++)
			{
				const float JitterX = ((CellX * 7 + CellY * 13) % 11 / 10.0 - 0.5) * Spacing * 0.5;
				const float JitterY = ((CellX * 17 + CellY * 5) % 11 / 10.0 - 0.5) * Spacing * 0.5;
				Trees.Add(FVector2D(StartX + CellX * Spacing + JitterX, StartY + CellY * Spacing + JitterY));
			}
		}
		return Trees;
	}

	// Look (D824 Q3 B): where and how big one low tree stands on the ground at a point. The engine cone is 100 cm wide and 100 cm tall with its
	// pivot at its middle, so the tree is stretched on Z to the grove height and raised by half of it: its foot rests on the ground plane Z = 0.
	// The height is GroveTreeHeight cm (default 120: lower than a 1.80 m unit, so the units in the grove stay in view).
	FTransform GroveTreeTransform(const FVector2D& At)
	{
		const float Height = Math::Max(10, CVar_StealthGroveTreeHeight.GetInt());
		return FTransform(FRotator(0.0f, 0.0f, 0.0f), FVector(At.X, At.Y, Height * 0.5), FVector(1.0f, 1.0f, Height / 100.0));
	}
}
