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
}

class UHOLStealthOutline : UObject
{
	TArray<FHOLStealthZone> Zones;

	// Overridden by the test: the ground point under the cursor (false = no point this frame).
	bool ReadCursor(FVector2D& Point)
	{
		return false;
	}

	// Overridden by the test: the positions of the local player's own units.
	void ReadOwnPositions(TArray<FVector2D>& Positions)
	{
	}

	// Overridden by the test: where one side of an outline is drawn.
	void DrawSide(const FVector2D& From, const FVector2D& To)
	{
	}

	// Returns the number of sides drawn (4 per zone listed by the rule).
	int Pass()
	{
		return 0;
	}
}
