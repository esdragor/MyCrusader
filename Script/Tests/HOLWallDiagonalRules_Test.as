// Smooth diagonal wall (D917 = B), HOLWallDiagonalRules.as. Every value asserted is COMPUTED by the rule from a line made by the real HOLWallLine chain (Cells, DragCells,
// PlanFromRequestFine, CostOfLine), never copied from a constant. Fixture: a 100 cm sub-cell (4 m tile, SubDivision 4).

bool WallDiagonalNear(double A, double B, double Tolerance)
{
	return Math::Abs(A - B) < Tolerance;
}

// The pieces of a 45-degree drag are turned 45 degrees, 1 m wide and 1.41 m long, one per diagonal sub-cell, centred on their sub-cell.
void Test_WallDiagonalPiecesAreTurnedAndSqrtTwoLong(FUnitTest& T)
{
	TArray<FIntPoint> Line = HOLWallLine::Cells(FIntPoint(0, 0), FIntPoint(8, 8), 1000);
	TArray<HOLWallDiagonal::FHOLWallPiece> Pieces = HOLWallDiagonal::PiecesOfLine(Line, 100.0);
	T.AssertEquals(9, Pieces.Num(), "one piece per diagonal sub-cell, no filler");
	if (Pieces.Num() != 9)
		return;
	for (int Index = 0; Index < Pieces.Num(); Index++)
	{
		T.AssertTrue(WallDiagonalNear(Pieces[Index].Yaw, 45.0, 0.01), "the piece is turned 45 degrees");
		T.AssertTrue(WallDiagonalNear(Pieces[Index].Length, 141.42, 0.1), "the piece is 1.41 m long");
		T.AssertTrue(WallDiagonalNear(Pieces[Index].Width, 100.0, 0.01), "the piece is 1 m wide");
		T.AssertTrue(WallDiagonalNear(Pieces[Index].Center.X, 50.0 + 100.0 * Index, 0.01), "the piece is centred on its sub-cell (x)");
		T.AssertTrue(WallDiagonalNear(Pieces[Index].Center.Y, 50.0 + 100.0 * Index, 0.01), "the piece is centred on its sub-cell (y)");
	}
	// End to end: the distance between two centres is the piece length, so there is neither a slit nor an overlap.
	for (int Next = 1; Next < Pieces.Num(); Next++)
	{
		const double DX = Pieces[Next].Center.X - Pieces[Next - 1].Center.X;
		const double DY = Pieces[Next].Center.Y - Pieces[Next - 1].Center.Y;
		const double Gap = Math::Sqrt(DX * DX + DY * DY);
		T.AssertTrue(WallDiagonalNear(Gap, Pieces[Next].Length, 0.1), "two neighbours touch end to end along the diagonal");
	}
}

// The yaw follows the drag: both diagonals and both axes (a piece is symmetric, so the yaw is modulo 180).
void Test_WallDiagonalYawFollowsTheDrag(FUnitTest& T)
{
	TArray<FIntPoint> Down = HOLWallLine::Cells(FIntPoint(0, 0), FIntPoint(6, -6), 1000);
	TArray<HOLWallDiagonal::FHOLWallPiece> DownPieces = HOLWallDiagonal::PiecesOfLine(Down, 100.0);
	T.AssertEquals(7, DownPieces.Num(), "the anti-diagonal has one piece per sub-cell");
	if (DownPieces.Num() == 7)
		T.AssertTrue(WallDiagonalNear(DownPieces[3].Yaw, 135.0, 0.01), "the anti-diagonal is turned 135 degrees");
	TArray<FIntPoint> Back = HOLWallLine::Cells(FIntPoint(6, 6), FIntPoint(0, 0), 1000);
	TArray<HOLWallDiagonal::FHOLWallPiece> BackPieces = HOLWallDiagonal::PiecesOfLine(Back, 100.0);
	if (BackPieces.Num() == 7)
		T.AssertTrue(WallDiagonalNear(BackPieces[3].Yaw, 45.0, 0.01), "the same diagonal drawn the other way is still turned 45 degrees");
	TArray<FIntPoint> AlongX = HOLWallLine::Cells(FIntPoint(0, 0), FIntPoint(8, 0), 1000);
	TArray<HOLWallDiagonal::FHOLWallPiece> AxisPieces = HOLWallDiagonal::PiecesOfLine(AlongX, 100.0);
	T.AssertEquals(9, AxisPieces.Num(), "an axis line keeps one piece per sub-cell");
	if (AxisPieces.Num() == 9)
	{
		T.AssertTrue(WallDiagonalNear(AxisPieces[4].Yaw, 0.0, 0.01), "an axis line along x is not turned");
		T.AssertTrue(WallDiagonalNear(AxisPieces[4].Length, 100.0, 0.01), "an axis piece is 1 m long");
	}
	TArray<FIntPoint> AlongY = HOLWallLine::Cells(FIntPoint(0, 0), FIntPoint(0, 8), 1000);
	TArray<HOLWallDiagonal::FHOLWallPiece> YPieces = HOLWallDiagonal::PiecesOfLine(AlongY, 100.0);
	if (YPieces.Num() == 9)
		T.AssertTrue(WallDiagonalNear(YPieces[4].Yaw, 90.0, 0.01), "an axis line along y is turned 90 degrees");
}

// The request path: the drag the player makes in world coordinates (the same points as Test_WallLineFineGridDiagonalHasNoCornerOnlyGap) gives the bare turned diagonal, not the filled staircase.
void Test_WallDiagonalFromDragIsTheBareTurnedLine(FUnitTest& T)
{
	TArray<HOLWallDiagonal::FHOLWallPiece> Pieces = HOLWallDiagonal::PiecesFromDrag(FVector(50.0, 50.0, 0.0), FVector(850.0, 850.0, 0.0), 400.0, 4, 1000);
	T.AssertEquals(9, Pieces.Num(), "9 turned pieces for the 9-sub-cell diagonal, where the filled staircase lays 17");
	if (Pieces.Num() != 9)
		return;
	T.AssertTrue(WallDiagonalNear(Pieces[0].Center.X, 50.0, 0.01) && WallDiagonalNear(Pieces[8].Center.Y, 850.0, 0.01), "the line runs from the first to the last dragged sub-cell");
	T.AssertTrue(WallDiagonalNear(Pieces[4].Yaw, 45.0, 0.01), "every piece is turned");
	TArray<HOLWallDiagonal::FHOLWallPiece> Axis = HOLWallDiagonal::PiecesFromDrag(FVector(50.0, 50.0, 0.0), FVector(850.0, 50.0, 0.0), 400.0, 4, 1000);
	T.AssertEquals(9, Axis.Num(), "an axis drag keeps its 9 pieces");
	TArray<HOLWallDiagonal::FHOLWallPiece> Capped = HOLWallDiagonal::PiecesFromDrag(FVector(50.0, 50.0, 0.0), FVector(850.0, 850.0, 0.0), 400.0, 4, 5);
	T.AssertEquals(5, Capped.Num(), "the cap cuts the line as HOLWallLine::Cells does");
}

// The price: a turned diagonal costs what a straight line of the SAME LENGTH costs. 9 pieces are 12.73 m long = 13 sub-cells of straight wall; the straight reference is laid by the real plan.
void Test_WallDiagonalCostsAStraightLineOfTheSameLength(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	const FIntPoint MapMin = FIntPoint(-100, -100);
	const FIntPoint MapMax = FIntPoint(100, 100);
	HOLWallLine::FHOLWallLinePlan Straight = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(1250.0, 50.0, 0.0), 400.0, 4, MapMin, MapMax, Taken, 1000);
	T.AssertEquals(13, Straight.Cells.Num(), "the straight reference: 13 sub-cells = 13 m, the length of 9 diagonal pieces rounded up");
	const int Cells = HOLWallDiagonal::EquivalentStraightCells(9);
	T.AssertEquals(Straight.Cells.Num(), Cells, "9 diagonal pieces are as long as 13 straight sub-cells");
	const int Expected = HOLWallLine::CostOfLine(Straight, 5, 25);
	const int Price = HOLWallDiagonal::CostOfDiagonal(9, 5, 25);
	T.AssertEquals(Expected, Price, "the diagonal pays the straight price of the same length");
	const int NinePieces = (9 * 5 * 25 + 99) / 100;
	T.AssertTrue(Price > NinePieces, "a diagonal piece is longer than a straight one, so it costs more than one straight sub-cell");
	T.AssertEquals(0, HOLWallDiagonal::CostOfDiagonal(0, 5, 25), "no piece, no price");
	T.AssertEquals(0, HOLWallDiagonal::CostOfDiagonal(9, 5, 0), "percent 0 is free, as CostOfLine");
}

// Step classification: only a step on both axes is a diagonal one; the default look is still the filled staircase (D917: A stays until B is in play).
void Test_WallDiagonalStepAndDefault(FUnitTest& T)
{
	T.AssertTrue(HOLWallDiagonal::IsDiagonalStep(FIntPoint(2, 2), FIntPoint(3, 3)), "(+1, +1) is a diagonal step");
	T.AssertTrue(HOLWallDiagonal::IsDiagonalStep(FIntPoint(2, 2), FIntPoint(1, 3)), "(-1, +1) is a diagonal step");
	T.AssertTrue(!HOLWallDiagonal::IsDiagonalStep(FIntPoint(2, 2), FIntPoint(3, 2)), "(+1, 0) is an axis step");
	T.AssertTrue(!HOLWallDiagonal::IsDiagonalStep(FIntPoint(2, 2), FIntPoint(2, 2)), "no move is no step");
	T.AssertTrue(HOLWallDiagonal::SmoothIsOn(), "hol.Wall.SmoothDiagonal is 1 by default (D938 answer B: the turned pieces; 0 gives back the filled staircase A)");
	T.AssertTrue(HOLWallLine::FillIsOn(), "and the filled staircase cvar stays on for the axis-aligned fill");
}

// D938 (CELEBORN-0932f): the server lays the turned pieces under hol.Wall.SmoothDiagonal 1. The cells are those of the real server plan (PlanFromRequest at the fine pitch, as ServerPlaceWallLine reads it),
// the yaw the server gives each cell is the yaw of the piece of the rule at that cell (centre and yaw of PiecesFromDrag), 45 or 135 for a diagonal drag; 0 when smooth is off, on a straight drag and for a gate (D935).
void Test_WallDiagonalServerPosesTheTurnedPiecesUnderSmooth(FUnitTest& T)
{
	const FVector Start = FVector(50.0, 50.0, 0.0);
	const FVector End = FVector(850.0, 850.0, 0.0);
	TArray<FIntPoint> Taken;
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequest(0, Start, End, 100.0, FIntPoint(-100, -100), FIntPoint(100, 100), Taken, 1000);
	T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok, "the server plan of the 45-degree drag is accepted");
	TArray<HOLWallDiagonal::FHOLWallPiece> Pieces = HOLWallDiagonal::PiecesFromDrag(Start, End, 400.0, 4, 1000);
	T.AssertEquals(Plan.Cells.Num(), Pieces.Num(), "the server lays as many cells as the rule has pieces");
	const double Yaw = HOLWallDiagonal::PoseYawOfLine(true, false, Start, End, 400.0, 4, 1000);
	T.AssertTrue(WallDiagonalNear(Yaw, 45.0, 0.01), "smooth on: the server turns the pieces of a 45-degree drag by 45 degrees");
	for (int Index = 0; Index < Plan.Cells.Num() && Index < Pieces.Num(); Index++)
	{
		const FVector Point = HOLWallLine::CellToPoint(Plan.Cells[Index], 100.0, 0.0);
		T.AssertTrue(WallDiagonalNear(Point.X, Pieces[Index].Center.X, 0.01) && WallDiagonalNear(Point.Y, Pieces[Index].Center.Y, 0.01), "the cell the server lays is the centre of the piece of the rule");
		T.AssertTrue(WallDiagonalNear(Yaw, Pieces[Index].Yaw, 0.01), "and its yaw is the yaw of that piece");
	}
	T.AssertTrue(WallDiagonalNear(HOLWallDiagonal::PoseYawOfLine(true, false, FVector(850.0, 850.0, 0.0), Start, 400.0, 4, 1000), 45.0, 0.01), "the same line dragged the other way is turned 45 as well");
	T.AssertTrue(WallDiagonalNear(HOLWallDiagonal::PoseYawOfLine(true, false, FVector(50.0, 850.0, 0.0), FVector(850.0, 50.0, 0.0), 400.0, 4, 1000), 135.0, 0.01), "the other diagonal is turned 135");
	T.AssertTrue(WallDiagonalNear(HOLWallDiagonal::PoseYawOfLine(false, false, Start, End, 400.0, 4, 1000), 0.0, 0.01), "smooth off (the default): the pieces are not turned");
	T.AssertTrue(WallDiagonalNear(HOLWallDiagonal::PoseYawOfLine(true, false, Start, FVector(850.0, 50.0, 0.0), 400.0, 4, 1000), 0.0, 0.01), "smooth on, a drag along x: the pieces are not turned");
	T.AssertTrue(WallDiagonalNear(HOLWallDiagonal::PoseYawOfLine(true, false, Start, FVector(50.0, 850.0, 0.0), 400.0, 4, 1000), 0.0, 0.01), "smooth on, a drag along y: its cells are already the pieces, no turn");
	T.AssertTrue(WallDiagonalNear(HOLWallDiagonal::PoseYawOfLine(true, true, Start, End, 400.0, 4, 1000), 0.0, 0.01), "a gate is never turned by this rule (D935)");
}
