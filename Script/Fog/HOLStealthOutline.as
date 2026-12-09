// Stealth zone ground outline (D824 Q3 B): the discreet outline of a zone is drawn when the cursor's ground point is inside it or when one of the
// player's own units stands in it. The choice of the zones is the rule HOLStealth::OutlineZoneIndices (HOLStealthRules.as); this file carries it
// to the screen: one pass reads the cursor and the own units, asks the rule, and draws the four sides of each listed zone, in script only.
// Not here: the "bosquet" look (low trees), the zones of a map (HOLStealthFilter.as).
namespace HOLStealthOutline
{
	// The four corners of a zone, in ring order (south-west, south-east, north-east, north-west).
	TArray<FVector2D> ZoneCorners(const FHOLStealthZone& Zone)
	{
		TArray<FVector2D> Corners;
		Corners.Add(FVector2D(Zone.Center.X - Zone.HalfExtent.X, Zone.Center.Y - Zone.HalfExtent.Y));
		Corners.Add(FVector2D(Zone.Center.X + Zone.HalfExtent.X, Zone.Center.Y - Zone.HalfExtent.Y));
		Corners.Add(FVector2D(Zone.Center.X + Zone.HalfExtent.X, Zone.Center.Y + Zone.HalfExtent.Y));
		Corners.Add(FVector2D(Zone.Center.X - Zone.HalfExtent.X, Zone.Center.Y + Zone.HalfExtent.Y));
		return Corners;
	}

	// Where the ray (Start, Direction) cuts the horizontal ground plane Z = GroundZ: false when the ray is (nearly) parallel to the plane or when the plane
	// lies behind the start.
	bool GroundPointOnRay(const FVector& Start, const FVector& Direction, double GroundZ, FVector2D& Point)
	{
		if (Math::Abs(Direction.Z) < 0.0001)
			return false;
		const double Along = (GroundZ - Start.Z) / Direction.Z;
		if (Along < 0.0)
			return false;
		Point = FVector2D(Start.X + Direction.X * Along, Start.Y + Direction.Y * Along);
		return true;
	}
}

class UHOLStealthOutline : UObject
{
	TArray<FHOLStealthZone> Zones;

	// The object the bindings take the world from (the installer).
	UObject WorldObject;

	// How long a drawn side stays on screen: a little more than the period between two passes, so that the outline does not blink.
	float LineSeconds = 0.3;

	// Overridden by the test: the ground point under the cursor (false = no point). PROVISIONAL: the ray is cut at the ground plane Z = 0.
	bool ReadCursor(FVector2D& Point)
	{
		APlayerController Controller = Gameplay::GetPlayerController(0);
		if (Controller == nullptr)
			return false;
		FVector RayStart;
		FVector RayDirection;
		if (!Controller.DeprojectMousePositionToWorld(RayStart, RayDirection))
			return false;
		return HOLStealthOutline::GroundPointOnRay(RayStart, RayDirection, 0.0, Point);
	}

	// Overridden by the test: the positions of the local player's own units.
	void ReadOwnPositions(TArray<FVector2D>& Positions)
	{
		int Slot = HOLStealthOwnUnits::GetLocalPlayerSlot(WorldObject);
		if (Slot < 0)
			return;
		TArray<int> UnitIds;
		HOLStealthOwnUnits::GetPlayerUnits(WorldObject, Slot, UnitIds, Positions);
	}

	// Overridden by the test: where one side of an outline is drawn (PLACEHOLDER: a thin pale green debug line, not the final look).
	void DrawSide(const FVector2D& From, const FVector2D& To)
	{
		System::DrawDebugLine(FVector(From.X, From.Y, 30.0), FVector(To.X, To.Y, 30.0), FLinearColor(0.55, 0.9, 0.55, 1.0), LineSeconds, 6.0);
	}

	// Returns the number of sides drawn (4 per zone listed by the rule).
	int Pass()
	{
		if (Zones.Num() == 0)
			return 0;
		FVector2D Cursor;
		bool bHasCursor = ReadCursor(Cursor);
		TArray<FVector2D> Own;
		ReadOwnPositions(Own);
		TArray<int> Shown = HOLStealth::OutlineZoneIndices(Zones, bHasCursor, Cursor, Own);
		int Drawn = 0;
		for (int Index = 0; Index < Shown.Num(); Index++)
		{
			TArray<FVector2D> Corners = HOLStealthOutline::ZoneCorners(Zones[Shown[Index]]);
			for (int Side = 0; Side < Corners.Num(); Side++)
			{
				DrawSide(Corners[Side], Corners[(Side + 1) % Corners.Num()]);
				Drawn++;
			}
		}
		return Drawn;
	}
}
