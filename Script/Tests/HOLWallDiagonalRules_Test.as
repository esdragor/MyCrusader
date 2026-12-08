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

// D1042 (walls at a free angle, B): a drag from (0,0) to (10 m, 3 m) follows the true line. Its pieces are turned at atan2(3, 10) = 16.7 degrees,
// Pitch / max(|cos|, |sin|) = 1.044 m long, centred ON the true line (not on their sub-cell) and laid end to end; the server poses them at that yaw.
void Test_WallFreeAngleDragFollowsTheTrueLine(FUnitTest& T)
{
	const FVector Start = FVector(50.0, 50.0, 0.0);
	const FVector End = FVector(1050.0, 350.0, 0.0);
	TArray<HOLWallDiagonal::FHOLWallPiece> Pieces = HOLWallDiagonal::PiecesFromDrag(Start, End, 400.0, 4, 1000);
	T.AssertEquals(11, Pieces.Num(), "one piece per sub-cell along x: 11");
	if (Pieces.Num() != 11)
		return;
	const double Angle = Math::Atan2(3.0, 10.0);
	const double ExpectedYaw = Angle * 57.29577951308232;
	const double ExpectedLength = 100.0 / Math::Cos(Angle);
	const double Norm = Math::Sqrt(1000.0 * 1000.0 + 300.0 * 300.0);
	for (int Index = 0; Index < Pieces.Num(); Index++)
	{
		T.AssertTrue(WallDiagonalNear(Pieces[Index].Yaw, ExpectedYaw, 0.01), f"piece {Index} is turned at the drag's angle (16.7 degrees)");
		T.AssertTrue(WallDiagonalNear(Pieces[Index].Length, ExpectedLength, 0.1), f"piece {Index} is Pitch / cos = 1.044 m long");
		const double Off = ((Pieces[Index].Center.X - Start.X) * 300.0 - (Pieces[Index].Center.Y - Start.Y) * 1000.0) / Norm;
		T.AssertTrue(Math::Abs(Off) < 1.0, f"piece {Index} is centred on the true line (off by {Off} cm)");
		if (Index > 0)
		{
			const double GapX = Pieces[Index].Center.X - Pieces[Index - 1].Center.X;
			const double GapY = Pieces[Index].Center.Y - Pieces[Index - 1].Center.Y;
			const double Gap = Math::Sqrt(GapX * GapX + GapY * GapY);
			T.AssertTrue(WallDiagonalNear(Gap, Pieces[Index].Length, 0.5), f"piece {Index} touches the previous one end to end (gap {Gap})");
		}
	}
	T.AssertTrue(WallDiagonalNear(Pieces[10].Center.X, End.X, 0.5) && WallDiagonalNear(Pieces[10].Center.Y, End.Y, 0.5), "the last piece is on the drag end");
	T.AssertTrue(WallDiagonalNear(HOLWallDiagonal::PoseYawOfLine(true, false, Start, End, 400.0, 4, 1000), ExpectedYaw, 0.01), "the server poses the pieces at the same yaw");
	// The server lays each kept cell at the centre of its piece (one source with the ghost): cell (5, 2) of the line is laid at x 550 on the true line, y 200, not at its cell centre y 250.
	const FVector Laid = HOLWallDiagonal::PieceCenterOfCell(Start, End, 400.0, 4, FIntPoint(5, 2), 0.0);
	T.AssertTrue(WallDiagonalNear(Laid.X, 550.0, 0.5) && WallDiagonalNear(Laid.Y, 200.0, 0.5), f"cell (5,2) is laid on the true line ({Laid.X}, {Laid.Y})");
	// Within 3 degrees of an axis the pieces are the straight line of before: 1 m long, not turned, on their row.
	TArray<HOLWallDiagonal::FHOLWallPiece> Snapped = HOLWallDiagonal::PiecesFromDrag(Start, FVector(3050.0, 150.0, 0.0), 400.0, 4, 1000);
	T.AssertTrue(Snapped.Num() == 31 && WallDiagonalNear(Snapped[30].Center.Y, 50.0, 0.01) && WallDiagonalNear(Snapped[30].Yaw, 0.0, 0.01) && WallDiagonalNear(Snapped[30].Length, 100.0, 0.01), "a drag 1.9 degrees off x is the straight row");
}

// D1042 price (D915 / D917): an oblique drag costs what a straight line of the SAME LENGTH costs, paid piece by piece by the server (PieceCostPercent / PieceCostRank,
// the rounding of the C++ share on the total). (0,0) -> (40 m, 30 m): 41 pieces of 1.25 m = 51.25 m = 52 straight sub-cells; the straight reference is laid by the real plan.
void Test_WallFreeAngleCostsAStraightLineOfTheSameLength(FUnitTest& T)
{
	TArray<HOLWallDiagonal::FHOLWallPiece> Pieces = HOLWallDiagonal::PiecesFromDrag(FVector(50.0, 50.0, 0.0), FVector(4050.0, 3050.0, 0.0), 400.0, 4, 1000);
	T.AssertEquals(41, Pieces.Num(), "41 pieces along x");
	if (Pieces.Num() != 41)
		return;
	TArray<FIntPoint> Taken;
	HOLWallLine::FHOLWallLinePlan Straight = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(5150.0, 50.0, 0.0), 400.0, 4, FIntPoint(-100, -100), FIntPoint(100, 100), Taken, 1000);
	T.AssertEquals(52, Straight.Cells.Num(), "the straight reference: 52 sub-cells, the length of the oblique line rounded up");
	const int Expected = HOLWallLine::CostOfLine(Straight, 5, 25);
	int Paid = 0;
	for (int Index = 0; Index < Pieces.Num(); Index++)
		Paid += HOLWallDiagonal::PieceShare(5, HOLWallDiagonal::PieceCostPercent(Index, Pieces.Num(), Pieces[Index].Length, 100.0, 25), HOLWallDiagonal::PieceCostRank(Index, Pieces.Num(), Pieces[Index].Length, 100.0));
	T.AssertEquals(Expected, Paid, "the 41 oblique pieces pay, one by one, the straight price of the same length");
	T.AssertEquals(Expected, HOLWallDiagonal::CostOfPieces(Pieces.Num(), Pieces[0].Length, 100.0, 5, 25), "CostOfPieces is that sum");
	T.AssertTrue(Paid > (41 * 5 * 25 + 99) / 100, "an oblique piece is longer than a straight one, so the line costs more than 41 straight sub-cells");
	// The 45-degree case of D917 is the same rule; a straight line pays as before (one share per cell, rank = index).
	T.AssertEquals(HOLWallDiagonal::CostOfDiagonal(9, 5, 25), HOLWallDiagonal::CostOfPieces(9, 100.0 * Math::Sqrt(2.0), 100.0, 5, 25), "9 pieces at 45 degrees pay the D917 price");
	T.AssertEquals(25, HOLWallDiagonal::PieceCostPercent(3, 10, 100.0, 100.0, 25), "a straight piece pays one share");
	T.AssertEquals(3, HOLWallDiagonal::PieceCostRank(3, 10, 100.0, 100.0), "a straight piece keeps its rank");
}
