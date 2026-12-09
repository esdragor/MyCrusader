// The outline pass (UHOLStealthOutline, HOLStealthOutline.as): the cursor, the own units and the drawing are stood in for by a subclass. The zones
// listed come from the rule HOLStealth::OutlineZoneIndices; the effect asserted is what is drawn (sides on the corners of the right zone).

class UStealthTestOutline : UHOLStealthOutline
{
	bool bFedCursor = false;
	FVector2D FedCursor;
	TArray<FVector2D> FedOwn;
	int CursorReads = 0;
	int OwnReads = 0;
	TArray<FVector2D> SideFrom;
	TArray<FVector2D> SideTo;

	bool ReadCursor(FVector2D& Point) override
	{
		CursorReads++;
		Point = FedCursor;
		return bFedCursor;
	}

	void ReadOwnPositions(TArray<FVector2D>& Positions) override
	{
		OwnReads++;
		Positions = FedOwn;
	}

	void DrawSide(const FVector2D& From, const FVector2D& To) override
	{
		SideFrom.Add(From);
		SideTo.Add(To);
	}
}

// Two zones: 0 at (-5000, 0) half 400 x 300, 1 at (5000, 0) half 200 x 200.
TArray<FHOLStealthZone> StealthOutlineZones()
{
	TArray<FHOLStealthZone> Zones;
	FHOLStealthZone West;
	West.Center = FVector2D(-5000.0, 0.0);
	West.HalfExtent = FVector2D(400.0, 300.0);
	Zones.Add(West);
	FHOLStealthZone East;
	East.Center = FVector2D(5000.0, 0.0);
	East.HalfExtent = FVector2D(200.0, 200.0);
	Zones.Add(East);
	return Zones;
}

FHOLStealthZone StealthOutlineZoneAt(int Index)
{
	TArray<FHOLStealthZone> Zones = StealthOutlineZones();
	return Zones[Index];
}

UStealthTestOutline MakeStealthTestOutline(bool bWithZones)
{
	UStealthTestOutline Outline = Cast<UStealthTestOutline>(NewObject(GetTransientPackage(), UStealthTestOutline::StaticClass()));
	if (bWithZones)
		Outline.Zones = StealthOutlineZones();
	return Outline;
}

bool StealthOutlineSame(const FVector2D& A, const FVector2D& B)
{
	return Math::Abs(A.X - B.X) < 0.01 && Math::Abs(A.Y - B.Y) < 0.01;
}

// Is every drawn side made of corners of the zone, and are the four corners all used?
bool StealthOutlineSidesAreRingOf(UStealthTestOutline Outline, int FirstSide, FHOLStealthZone Zone)
{
	TArray<FVector2D> Corners = HOLStealthOutline::ZoneCorners(Zone);
	for (int Side = FirstSide; Side < FirstSide + 4; Side++)
	{
		if (Side >= Outline.SideFrom.Num())
			return false;
		bool bFromIsCorner = false;
		bool bToIsCorner = false;
		for (const FVector2D& Corner : Corners)
		{
			if (StealthOutlineSame(Corner, Outline.SideFrom[Side]))
				bFromIsCorner = true;
			if (StealthOutlineSame(Corner, Outline.SideTo[Side]))
				bToIsCorner = true;
		}
		if (!bFromIsCorner || !bToIsCorner)
			return false;
	}
	return true;
}

void Test_StealthOutlineCursorInZoneDrawsItsFourSides(FUnitTest& T)
{
	UStealthTestOutline Outline = MakeStealthTestOutline(true);
	Outline.bFedCursor = true;
	Outline.FedCursor = FVector2D(-5100.0, 50.0);
	int Drawn = Outline.Pass();
	T.AssertEquals(4, Drawn, "the cursor is in zone 0: its four sides are drawn");
	T.AssertEquals(4, Outline.SideFrom.Num(), "four sides reached the drawing");
	T.AssertTrue(StealthOutlineSidesAreRingOf(Outline, 0, StealthOutlineZoneAt(0)), "the sides are on the corners of zone 0");
}

void Test_StealthOutlineOwnUnitInZoneDrawsThatZoneOnly(FUnitTest& T)
{
	UStealthTestOutline Outline = MakeStealthTestOutline(true);
	Outline.FedOwn.Add(FVector2D(5050.0, -20.0));
	int Drawn = Outline.Pass();
	T.AssertEquals(4, Drawn, "an own unit stands in zone 1 and no cursor: only zone 1's four sides are drawn");
	T.AssertTrue(StealthOutlineSidesAreRingOf(Outline, 0, StealthOutlineZoneAt(1)), "the sides are on the corners of zone 1");
}

void Test_StealthOutlineCursorAndOwnUnitInTwoZonesDrawBoth(FUnitTest& T)
{
	UStealthTestOutline Outline = MakeStealthTestOutline(true);
	Outline.bFedCursor = true;
	Outline.FedCursor = FVector2D(-5000.0, 0.0);
	Outline.FedOwn.Add(FVector2D(5000.0, 0.0));
	int Drawn = Outline.Pass();
	T.AssertEquals(8, Drawn, "cursor in zone 0 and own unit in zone 1: eight sides");
	T.AssertTrue(StealthOutlineSidesAreRingOf(Outline, 0, StealthOutlineZoneAt(0)), "first four sides: zone 0 (ascending index)");
	T.AssertTrue(StealthOutlineSidesAreRingOf(Outline, 4, StealthOutlineZoneAt(1)), "next four sides: zone 1");
}

void Test_StealthOutlineNothingHoveredNoOwnUnitDrawsNothing(FUnitTest& T)
{
	UStealthTestOutline Outline = MakeStealthTestOutline(true);
	Outline.bFedCursor = true;
	Outline.FedCursor = FVector2D(0.0, 0.0);
	Outline.FedOwn.Add(FVector2D(0.0, 3000.0));
	int Drawn = Outline.Pass();
	T.AssertEquals(0, Drawn, "cursor and own unit outside every zone: nothing drawn");
}

// The cursor ray of the real chain (UHOLStealthOutline.ReadCursor) is cut at the ground plane by HOLStealthOutline::GroundPointOnRay: the point is computed
// from the ray, never recopied.
void Test_StealthOutlineRayFromAboveHitsTheGroundPoint(FUnitTest& T)
{
	FVector2D Point;
	bool bHit = HOLStealthOutline::GroundPointOnRay(FVector(100.0, 200.0, 1000.0), FVector(1.0, 0.0, -1.0), 0.0, Point);
	T.AssertTrue(bHit, "a ray going down from 1000 cm reaches the ground");
	T.AssertTrue(StealthOutlineSame(Point, FVector2D(1100.0, 200.0)), "the ground point is 1000 cm further along X (45 degree ray)");
}

void Test_StealthOutlineRayCutsThePlaneAtItsHeight(FUnitTest& T)
{
	FVector2D Point;
	bool bHit = HOLStealthOutline::GroundPointOnRay(FVector(0.0, 0.0, 1000.0), FVector(0.0, 1.0, -1.0), 400.0, Point);
	T.AssertTrue(bHit, "the plane at Z = 400 lies in front of the ray");
	T.AssertTrue(StealthOutlineSame(Point, FVector2D(0.0, 600.0)), "600 cm of drop = 600 cm along Y");
}

void Test_StealthOutlineRayPointingUpOrFlatHitsNothing(FUnitTest& T)
{
	FVector2D Point;
	T.AssertFalse(HOLStealthOutline::GroundPointOnRay(FVector(0.0, 0.0, 1000.0), FVector(1.0, 0.0, 1.0), 0.0, Point), "a ray going up never reaches the ground");
	T.AssertFalse(HOLStealthOutline::GroundPointOnRay(FVector(0.0, 0.0, 1000.0), FVector(1.0, 0.0, 0.0), 0.0, Point), "a horizontal ray never reaches the ground");
}

void Test_StealthOutlineRayStartingBelowThePlaneHitsNothing(FUnitTest& T)
{
	FVector2D Point;
	T.AssertFalse(HOLStealthOutline::GroundPointOnRay(FVector(0.0, 0.0, -50.0), FVector(1.0, 0.0, -1.0), 0.0, Point), "the ground is behind a ray starting under it");
}

void Test_StealthOutlineWithoutZonesReadsNothing(FUnitTest& T)
{
	UStealthTestOutline Outline = MakeStealthTestOutline(false);
	Outline.bFedCursor = true;
	Outline.FedOwn.Add(FVector2D(0.0, 0.0));
	int Drawn = Outline.Pass();
	T.AssertEquals(0, Drawn, "no zone on the map: nothing drawn");
	T.AssertEquals(0, Outline.CursorReads + Outline.OwnReads, "no zone: neither the cursor nor the units are read");
}
