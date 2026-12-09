// The grove builder (UHOLStealthGrove, HOLStealthGrove.as): the drawing of one tree is stood in for by a subclass. The trees to place come from the
// rule HOLStealth::GroveTreePositions; the effect asserted is what is placed (a tree at each position of each zone, once).

class UStealthTestGrove : UHOLStealthGrove
{
	TArray<FVector2D> Placed;

	void PlaceTree(const FVector2D& At) override
	{
		Placed.Add(At);
	}
}

// Two zones: 0 at (-5000, 0) half 400 x 300, 1 at (5000, 0) half 200 x 200.
UStealthTestGrove MakeStealthTestGrove(bool bWithZones)
{
	UStealthTestGrove Grove = Cast<UStealthTestGrove>(NewObject(GetTransientPackage(), UStealthTestGrove::StaticClass()));
	if (bWithZones)
	{
		FHOLStealthZone West;
		West.Center = FVector2D(-5000.0, 0.0);
		West.HalfExtent = FVector2D(400.0, 300.0);
		Grove.Zones.Add(West);
		FHOLStealthZone East;
		East.Center = FVector2D(5000.0, 0.0);
		East.HalfExtent = FVector2D(200.0, 200.0);
		Grove.Zones.Add(East);
	}
	return Grove;
}

void Test_StealthGroveBuildPlacesEveryTreeOfEveryZone(FUnitTest& T)
{
	UStealthTestGrove Grove = MakeStealthTestGrove(true);
	const int Expected = HOLStealth::GroveTreePositions(Grove.Zones[0]).Num() + HOLStealth::GroveTreePositions(Grove.Zones[1]).Num();
	int Built = Grove.Build();
	T.AssertTrue(Expected > 0, "the two zones hold trees by the rule");
	T.AssertEquals(Grove.Placed.Num(), Expected, "one tree is placed for each position the rule gives, in both zones");
	T.AssertEquals(Built, Expected, "Build returns the number of trees placed");
}

void Test_StealthGroveBuildPlacesTheTreesInsideTheirZones(FUnitTest& T)
{
	UStealthTestGrove Grove = MakeStealthTestGrove(true);
	Grove.Build();
	int InWest = 0;
	int InEast = 0;
	int Stray = 0;
	for (const FVector2D& Tree : Grove.Placed)
	{
		if (HOLStealth::IsInZone(Grove.Zones[0], Tree))
			InWest++;
		else if (HOLStealth::IsInZone(Grove.Zones[1], Tree))
			InEast++;
		else
			Stray++;
	}
	T.AssertTrue(InWest > 0, "the west grove has trees");
	T.AssertTrue(InEast > 0, "the east grove has trees");
	T.AssertEquals(Stray, 0, "no tree is placed outside a zone");
}

void Test_StealthGroveBuildTwiceDoesNotDoubleTheTrees(FUnitTest& T)
{
	UStealthTestGrove Grove = MakeStealthTestGrove(true);
	int First = Grove.Build();
	int PlacedAfterFirst = Grove.Placed.Num();
	int Second = Grove.Build();
	T.AssertTrue(First > 0, "the first build places trees");
	T.AssertEquals(Second, 0, "the second build places nothing");
	T.AssertEquals(Grove.Placed.Num(), PlacedAfterFirst, "no tree is added by a second build");
}

// The tree is LOW (D824 Q3 B): lower than a 1,80 m unit so the units standing in the grove stay in view, and its foot rests on the ground.
void Test_StealthGroveTreeIsLowerThanAUnitAndStandsOnTheGround(FUnitTest& T)
{
	const float UnitHeightCm = 180.0;
	FTransform Tree = HOLStealth::GroveTreeTransform(FVector2D(1200.0, -300.0));
	const float HalfHeight = Tree.Scale3D.Z * 50.0;
	const float Foot = Tree.Location.Z - HalfHeight;
	const float Top = Tree.Location.Z + HalfHeight;
	T.AssertTrue(Math::Abs(Foot) < 0.5, "the foot of the tree rests on the ground plane Z = 0");
	T.AssertTrue(Top > 0.0, "the tree has a height");
	T.AssertTrue(Top < UnitHeightCm, "the top of the tree is lower than a unit");
	T.AssertEquals(Tree.Location.X, 1200.0, "the tree stands at the X of its position");
	T.AssertEquals(Tree.Location.Y, -300.0, "the tree stands at the Y of its position");
}

void Test_StealthGroveNoZoneNoTree(FUnitTest& T)
{
	UStealthTestGrove Grove = MakeStealthTestGrove(false);
	int Built = Grove.Build();
	T.AssertEquals(Built, 0, "no zone, no tree built");
	T.AssertEquals(Grove.Placed.Num(), 0, "no zone, no tree placed");
}
