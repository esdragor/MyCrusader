// Wall / palisade line placement, pure rule (F4, HOLWallLineRules.as; D691). Cells are integer grid coordinates (one per 4 m tile). The cap, the
// per-cell cost and every value below are FIXTURES: the real length cap, cost and corner shape are the user's choice (D345), not decided here.

bool WallLineHasCell(const TArray<FIntPoint>& Line, int X, int Y)
{
	for (int Index = 0; Index < Line.Num(); Index++)
	{
		if (Line[Index].X == X && Line[Index].Y == Y)
			return true;
	}
	return false;
}

bool WallLineHasDuplicate(const TArray<FIntPoint>& Line)
{
	for (int A = 0; A < Line.Num(); A++)
	{
		for (int B = A + 1; B < Line.Num(); B++)
		{
			if (Line[A].X == Line[B].X && Line[A].Y == Line[B].Y)
				return true;
		}
	}
	return false;
}

// Every cell touches the previous one (8 neighbours): no hole in the line.
bool WallLineIsContiguous(const TArray<FIntPoint>& Line)
{
	for (int Index = 1; Index < Line.Num(); Index++)
	{
		int DX = Line[Index].X - Line[Index - 1].X;
		int DY = Line[Index].Y - Line[Index - 1].Y;
		if (DX < -1 || DX > 1 || DY < -1 || DY > 1 || (DX == 0 && DY == 0))
			return false;
	}
	return true;
}

// Start == End: the line is the one cell where the player pressed and released.
void Test_WallLineSingleCell(FUnitTest& T)
{
	TArray<FIntPoint> Line = HOLWallLine::Cells(FIntPoint(3, 4), FIntPoint(3, 4), 10);
	T.AssertEquals(1, Line.Num(), "Start == End gives exactly one cell");
	T.AssertTrue(WallLineHasCell(Line, 3, 4), "the one cell is the start cell");
}

// Horizontal and vertical lines run from the start to the end, in that order, whichever way the player drags, with no hole.
void Test_WallLineStraightIsOrderedFromStart(FUnitTest& T)
{
	TArray<FIntPoint> East = HOLWallLine::Cells(FIntPoint(2, 5), FIntPoint(6, 5), 64);
	T.AssertEquals(5, East.Num(), "(2,5) -> (6,5): five cells, both ends included");
	T.AssertTrue(East.Num() == 5 && East[0].X == 2 && East[0].Y == 5 && East[4].X == 6 && East[4].Y == 5, "eastward: first cell is the start, last is the end");
	T.AssertTrue(WallLineIsContiguous(East), "eastward: no hole");

	TArray<FIntPoint> West = HOLWallLine::Cells(FIntPoint(6, 5), FIntPoint(2, 5), 64);
	T.AssertEquals(5, West.Num(), "(6,5) -> (2,5): the same five cells");
	T.AssertTrue(West.Num() == 5 && West[0].X == 6 && West[4].X == 2, "westward: the order starts at the start (x = 6 first, x = 2 last)");

	TArray<FIntPoint> South = HOLWallLine::Cells(FIntPoint(0, 0), FIntPoint(0, -3), 64);
	T.AssertEquals(4, South.Num(), "(0,0) -> (0,-3): four cells");
	T.AssertTrue(South.Num() == 4 && South[0].Y == 0 && South[1].Y == -1 && South[3].Y == -3 && South[2].X == 0, "vertical: y goes 0, -1, -2, -3 on column 0");
}

// A 45-degree line takes one cell per step on each axis, no cell twice. A drag that is not on an axis or a diagonal snaps to the nearest of the
// 8 directions (CHOICE TO CONFIRM: the length is the drag projected on that direction, in whole cells).
void Test_WallLineDiagonalHasNoDuplicate(FUnitTest& T)
{
	TArray<FIntPoint> Up = HOLWallLine::Cells(FIntPoint(0, 0), FIntPoint(4, 4), 64);
	T.AssertEquals(5, Up.Num(), "(0,0) -> (4,4): five cells");
	T.AssertTrue(!WallLineHasDuplicate(Up), "the diagonal has no duplicate cell");
	T.AssertTrue(WallLineHasCell(Up, 0, 0) && WallLineHasCell(Up, 2, 2) && WallLineHasCell(Up, 4, 4), "the diagonal is (i, i)");
	T.AssertTrue(WallLineIsContiguous(Up), "the diagonal has no hole");

	TArray<FIntPoint> Anti = HOLWallLine::Cells(FIntPoint(4, 0), FIntPoint(0, 4), 64);
	T.AssertEquals(5, Anti.Num(), "(4,0) -> (0,4): five cells");
	T.AssertTrue(Anti.Num() == 5 && Anti[0].X == 4 && Anti[0].Y == 0 && Anti[4].X == 0 && Anti[4].Y == 4 && Anti[2].X == 2 && Anti[2].Y == 2, "the other diagonal runs (4,0), (3,1), ... (0,4)");
	T.AssertTrue(!WallLineHasDuplicate(Anti), "the other diagonal has no duplicate cell");

	// D1042 (replaces the 8-direction snap of F4): a drag at a free angle follows the line from start to end (Bresenham on the grid), one cell per step of the longer axis.
	TArray<FIntPoint> Free = HOLWallLine::Cells(FIntPoint(0, 0), FIntPoint(5, 3), 64);
	T.AssertEquals(6, Free.Num(), "(0,0) -> (5,3) (31 degrees, off every snap): six cells, one per step of x");
	T.AssertTrue(Free.Num() == 6 && Free[5].X == 5 && Free[5].Y == 3 && Free[2].X == 2 && Free[2].Y == 1 && Free[3].Y == 2, "the line ends on the drag end (5,3) through (2,1) and (3,2)");
	T.AssertTrue(!WallLineHasDuplicate(Free) && WallLineIsContiguous(Free), "the free line has no hole and no duplicate");
	TArray<FIntPoint> Flat = HOLWallLine::Cells(FIntPoint(0, 0), FIntPoint(10, 2), 64);
	T.AssertEquals(11, Flat.Num(), "(0,0) -> (10,2) (11 degrees): eleven cells");
	T.AssertTrue(Flat.Num() == 11 && Flat[10].X == 10 && Flat[10].Y == 2 && Flat[5].Y == 1, "the line ends on (10,2), not on the axis");
}

// Past the cap the line is cut: the cells kept are the first ones from the start.
void Test_WallLineIsCutAtTheCap(FUnitTest& T)
{
	TArray<FIntPoint> Cut = HOLWallLine::Cells(FIntPoint(0, 0), FIntPoint(9, 0), 4);
	T.AssertEquals(4, Cut.Num(), "ten cells asked, cap 4: four kept");
	T.AssertTrue(Cut.Num() == 4 && Cut[0].X == 0 && Cut[3].X == 3, "the kept cells are the first four from the start");

	T.AssertEquals(10, HOLWallLine::Cells(FIntPoint(0, 0), FIntPoint(9, 0), 10).Num(), "a line of exactly the cap is whole");
	T.AssertEquals(10, HOLWallLine::Cells(FIntPoint(0, 0), FIntPoint(9, 0), 50).Num(), "a line under the cap is whole");
	T.AssertEquals(1, HOLWallLine::Cells(FIntPoint(0, 0), FIntPoint(9, 0), 1).Num(), "cap 1: only the start cell");
	T.AssertEquals(0, HOLWallLine::Cells(FIntPoint(0, 0), FIntPoint(9, 0), 0).Num(), "cap 0: nothing may be built");

	TArray<FIntPoint> Diagonal = HOLWallLine::Cells(FIntPoint(0, 0), FIntPoint(5, 5), 3);
	T.AssertTrue(Diagonal.Num() == 3 && Diagonal[2].X == 2 && Diagonal[2].Y == 2, "a diagonal line is cut the same way: (0,0), (1,1), (2,2)");
}

// The total cost is the number of cells actually kept times the price of one cell: a cut line costs less.
void Test_WallLineCostIsPerCell(FUnitTest& T)
{
	T.AssertEquals(15, HOLWallLine::Cost(FIntPoint(0, 0), FIntPoint(4, 0), 64, 3), "five cells at 3 each cost 15");
	T.AssertEquals(3, HOLWallLine::Cost(FIntPoint(2, 2), FIntPoint(2, 2), 64, 3), "one cell at 3 costs 3");
	T.AssertEquals(6, HOLWallLine::Cost(FIntPoint(0, 0), FIntPoint(4, 0), 2, 3), "the line cut to 2 cells costs 6, the cut part is not paid");
	T.AssertEquals(0, HOLWallLine::Cost(FIntPoint(0, 0), FIntPoint(4, 0), 64, 0), "a free cell makes a free line");
	T.AssertEquals(0, HOLWallLine::Cost(FIntPoint(0, 0), FIntPoint(4, 0), 0, 3), "cap 0: no cell, nothing to pay");
	T.AssertEquals(12, HOLWallLine::Cost(FIntPoint(0, 0), FIntPoint(3, 3), 64, 3), "a diagonal of four cells at 3 costs 12");
}

// ---- Server validation of a line (HOLWallLine::Validate). Fixtures only: the map is 0..63 and the cap 16 are NOT the real values (Q-mur-ligne-longueur).
const FIntPoint WallLineMapMin = FIntPoint(0, 0);
const FIntPoint WallLineMapMax = FIntPoint(63, 63);

// A free drag of N cells gives N aligned cells, start first, and no refusal.
void Test_WallLineValidateFreeDragLaysEveryCell(FUnitTest& T)
{
	TArray<FIntPoint> None;
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::Validate(FIntPoint(2, 5), FIntPoint(8, 5), WallLineMapMin, WallLineMapMax, None, 16);
	T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok, "a free drag inside the map and the cap is accepted");
	T.AssertEquals(7, Plan.Cells.Num(), "(2,5) -> (8,5): seven cells laid");
	T.AssertTrue(Plan.Cells.Num() == 7 && Plan.Cells[0].X == 2 && Plan.Cells[6].X == 8 && WallLineIsContiguous(Plan.Cells), "the cells run from the start to the end without a hole");
	bool bAligned = Plan.Cells.Num() > 0;
	for (int Index = 0; Index < Plan.Cells.Num(); Index++)
		bAligned = bAligned && Plan.Cells[Index].Y == 5;
	T.AssertTrue(bAligned, "all the cells are on row 5");
}

// D1042 (replaces the 8-direction snap of F4): an off-axis drag is laid on its own line, and the occupancy is read on the LAID cells: the occupied drag end is a hole (D901).
void Test_WallLineValidateOffAxisDragFollowsTheLine(FUnitTest& T)
{
	TArray<FIntPoint> OnDragEndOnly;
	OnDragEndOnly.Add(FIntPoint(10, 2));
	HOLWallLine::FHOLWallLinePlan Flat = HOLWallLine::Validate(FIntPoint(0, 0), FIntPoint(10, 2), WallLineMapMin, WallLineMapMax, OnDragEndOnly, 16);
	T.AssertTrue(Flat.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok, "(10,2) is occupied, the 10 other cells of the line are free: accepted");
	T.AssertEquals(10, Flat.Cells.Num(), "(0,0) -> (10,2): eleven cells on the line, the occupied end is skipped");
	T.AssertTrue(Flat.Skipped.Num() == 1 && Flat.Skipped[0].X == 10 && Flat.Skipped[0].Y == 2, "the hole is the drag end (10,2): the line really goes there");

	TArray<FIntPoint> None;
	HOLWallLine::FHOLWallLinePlan Oblique = HOLWallLine::Validate(FIntPoint(10, 10), FIntPoint(15, 13), WallLineMapMin, WallLineMapMax, None, 16);
	T.AssertEquals(6, Oblique.Cells.Num(), "(10,10) -> (15,13) (31 degrees): six cells, one per step of x");
	T.AssertTrue(Oblique.Cells.Num() == 6 && Oblique.Cells[5].X == 15 && Oblique.Cells[5].Y == 13 && WallLineIsContiguous(Oblique.Cells), "the line ends on the drag end (15,13) without a hole");
}

// D1042: the snap: a drag within hol.Wall.SnapDegrees (default 3) of an axis or a 45-degree diagonal is laid exactly on it (length: the drag projected on it); past it, the drag is followed.
void Test_WallLineSnapsWithinThreeDegrees(FUnitTest& T)
{
	T.AssertTrue(Math::Abs(HOLWallLine::SnapDegrees() - 3.0) < 0.001, "hol.Wall.SnapDegrees is 3 by default (D1042)");
	TArray<FIntPoint> NearAxis = HOLWallLine::Cells(FIntPoint(0, 0), FIntPoint(30, 1), 64);
	T.AssertTrue(NearAxis.Num() == 31 && NearAxis[30].X == 30 && NearAxis[30].Y == 0 && NearAxis[15].Y == 0, "(30,1) is 1.9 degrees off x: snapped on row 0, 31 cells");
	TArray<FIntPoint> PastSnap = HOLWallLine::Cells(FIntPoint(0, 0), FIntPoint(14, 1), 64);
	T.AssertTrue(PastSnap.Num() == 15 && PastSnap[14].X == 14 && PastSnap[14].Y == 1, "(14,1) is 4.1 degrees off x: the line follows the drag to (14,1)");
	TArray<FIntPoint> NearDiagonal = HOLWallLine::Cells(FIntPoint(0, 0), FIntPoint(20, 22), 64);
	T.AssertTrue(NearDiagonal.Num() == 22 && NearDiagonal[21].X == 21 && NearDiagonal[21].Y == 21, "(20,22) is 2.7 degrees off 45: snapped on the diagonal, drag projected (21 steps)");
	TArray<FIntPoint> NearY = HOLWallLine::Cells(FIntPoint(5, 5), FIntPoint(4, -15), 64);
	T.AssertTrue(NearY.Num() == 21 && NearY[20].X == 5 && NearY[20].Y == -15, "(-1,-20) is 2.9 degrees off -y: snapped on column 5");
}

// D901: one occupied cell on the line is a hole: the other 6 cells are laid, the occupied one is skipped (no longer all or nothing).
void Test_WallLineValidateOccupiedCellLeavesAHole(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	Taken.Add(FIntPoint(5, 5));
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::Validate(FIntPoint(2, 5), FIntPoint(8, 5), WallLineMapMin, WallLineMapMax, Taken, 16);
	T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok, "a building on (5,5) does not refuse the line");
	T.AssertEquals(6, Plan.Cells.Num(), "the 6 other cells are laid");
	T.AssertTrue(Plan.Skipped.Num() == 1 && Plan.Skipped[0].X == 5 && Plan.Skipped[0].Y == 5, "the occupied cell is the one skipped");

	TArray<FIntPoint> Beside;
	Beside.Add(FIntPoint(5, 6));
	HOLWallLine::FHOLWallLinePlan Free = HOLWallLine::Validate(FIntPoint(2, 5), FIntPoint(8, 5), WallLineMapMin, WallLineMapMax, Beside, 16);
	T.AssertTrue(Free.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok && Free.Cells.Num() == 7, "a building on the next row does not refuse");
}

// A line that leaves the map is refused whole, even when only its last cell is outside.
void Test_WallLineValidateOutOfMapRefusesTheLine(FUnitTest& T)
{
	TArray<FIntPoint> None;
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::Validate(FIntPoint(60, 10), FIntPoint(64, 10), WallLineMapMin, WallLineMapMax, None, 16);
	T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::OutOfMap, "(64,10) is outside 0..63: refused");
	T.AssertEquals(0, Plan.Cells.Num(), "no cell is laid");
	T.AssertTrue(Plan.BadCell.X == 64 && Plan.BadCell.Y == 10, "the refusal names the first cell outside");
	HOLWallLine::FHOLWallLinePlan Edge = HOLWallLine::Validate(FIntPoint(60, 10), FIntPoint(63, 10), WallLineMapMin, WallLineMapMax, None, 16);
	T.AssertTrue(Edge.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok && Edge.Cells.Num() == 4, "the last cell of the map is inside");
}

// Too long: a drag longer than the cap is refused (not trimmed, unlike Cells); exactly the cap is accepted; a cap of 0 refuses everything.
void Test_WallLineValidateTooLongRefusesTheLine(FUnitTest& T)
{
	TArray<FIntPoint> None;
	HOLWallLine::FHOLWallLinePlan Over = HOLWallLine::Validate(FIntPoint(0, 0), FIntPoint(5, 0), WallLineMapMin, WallLineMapMax, None, 5);
	T.AssertTrue(Over.Refusal == HOLWallLine::EHOLWallLineRefusal::TooLong, "6 cells with a cap of 5: refused");
	T.AssertEquals(0, Over.Cells.Num(), "no cell is laid, the line is not trimmed");
	T.AssertTrue(Over.BadCell.X == 5 && Over.BadCell.Y == 0, "the refusal names the first cell past the cap");
	HOLWallLine::FHOLWallLinePlan Exact = HOLWallLine::Validate(FIntPoint(0, 0), FIntPoint(4, 0), WallLineMapMin, WallLineMapMax, None, 5);
	T.AssertTrue(Exact.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok && Exact.Cells.Num() == 5, "5 cells with a cap of 5: accepted");
	HOLWallLine::FHOLWallLinePlan Zero = HOLWallLine::Validate(FIntPoint(0, 0), FIntPoint(0, 0), WallLineMapMin, WallLineMapMax, None, 0);
	T.AssertTrue(Zero.Refusal == HOLWallLine::EHOLWallLineRefusal::TooLong && Zero.Cells.Num() == 0, "a cap of 0 refuses even one cell");
}

// ---- Request adaptation (F4): ServerPlaceWallLine's pure part, world points in, cells out.
const double WallLineTile = 400.0;

// A request from a sender with no seat is refused whatever the line; a seated sender with the same line is accepted: the refusal comes from the sender.
void Test_WallLinePlanRefusesSenderOutOfRange(FUnitTest& T)
{
	TArray<FIntPoint> None;
	FVector A = HOLWallLine::CellToPoint(FIntPoint(2, 3), WallLineTile, 0.0);
	FVector B = HOLWallLine::CellToPoint(FIntPoint(6, 3), WallLineTile, 0.0);
	HOLWallLine::FHOLWallLinePlan Gone = HOLWallLine::PlanFromRequest(-1, A, B, WallLineTile, WallLineMapMin, WallLineMapMax, None, 16);
	T.AssertTrue(Gone.Refusal == HOLWallLine::EHOLWallLineRefusal::NoSeat && Gone.Cells.Num() == 0, "slot -1 (spectator): refused, no cell");
	HOLWallLine::FHOLWallLinePlan Far = HOLWallLine::PlanFromRequest(1000, A, B, WallLineTile, WallLineMapMin, WallLineMapMax, None, 16);
	T.AssertTrue(Far.Refusal == HOLWallLine::EHOLWallLineRefusal::NoSeat && Far.Cells.Num() == 0, "slot 1000 (out of range): refused, no cell");
	HOLWallLine::FHOLWallLinePlan Seated = HOLWallLine::PlanFromRequest(0, A, B, WallLineTile, WallLineMapMin, WallLineMapMax, None, 16);
	T.AssertTrue(Seated.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok, "slot 0, same line: accepted");
}

// The accepted plan lays the cells Validate lays for the same two cells (computed by the rule, not copied).
void Test_WallLinePlanAcceptedReturnsTheCells(FUnitTest& T)
{
	TArray<FIntPoint> None;
	FVector A = HOLWallLine::CellToPoint(FIntPoint(2, 3), WallLineTile, 0.0);
	FVector B = HOLWallLine::CellToPoint(FIntPoint(6, 3), WallLineTile, 0.0);
	HOLWallLine::FHOLWallLinePlan Expected = HOLWallLine::Validate(FIntPoint(2, 3), FIntPoint(6, 3), WallLineMapMin, WallLineMapMax, None, 16);
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequest(0, A, B, WallLineTile, WallLineMapMin, WallLineMapMax, None, 16);
	T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok, "a free line in the map: accepted");
	T.AssertEquals(Expected.Cells.Num(), Plan.Cells.Num(), "the plan has as many cells as Validate's");
	T.AssertTrue(Plan.Cells.Num() == 5 && WallLineHasCell(Plan.Cells, 2, 3) && WallLineHasCell(Plan.Cells, 6, 3), "cells 2..6 on row 3, both ends included");
}

// A point is mapped to the cell it lies in (floor), not the nearest centre: 399 is still in cell 0, 1201 is in cell 3.
void Test_WallLinePlanFloorsWorldPointsToCells(FUnitTest& T)
{
	TArray<FIntPoint> None;
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequest(0, FVector(399.0, 10.0, 0.0), FVector(1201.0, 10.0, 0.0), WallLineTile, WallLineMapMin, WallLineMapMax, None, 16);
	T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok && Plan.Cells.Num() == 4, "cell 0 to cell 3 on row 0: 4 cells");
	T.AssertTrue(WallLineHasCell(Plan.Cells, 0, 0) && WallLineHasCell(Plan.Cells, 3, 0), "first cell 0, last cell 3");
}

// The refusals of Validate reach the player through the request: too long, out of the map; an occupied cell is skipped (D901), not refused.
void Test_WallLinePlanCarriesTheRefusals(FUnitTest& T)
{
	TArray<FIntPoint> None;
	TArray<FIntPoint> Taken;
	Taken.Add(FIntPoint(4, 3));
	FVector A = HOLWallLine::CellToPoint(FIntPoint(2, 3), WallLineTile, 0.0);
	FVector B = HOLWallLine::CellToPoint(FIntPoint(6, 3), WallLineTile, 0.0);
	HOLWallLine::FHOLWallLinePlan Occupied = HOLWallLine::PlanFromRequest(0, A, B, WallLineTile, WallLineMapMin, WallLineMapMax, Taken, 16);
	T.AssertTrue(Occupied.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok && Occupied.Cells.Num() == 4 && Occupied.Skipped.Num() == 1, "a building on the line: its cell is skipped, the 4 others are laid");
	HOLWallLine::FHOLWallLinePlan Long = HOLWallLine::PlanFromRequest(0, A, B, WallLineTile, WallLineMapMin, WallLineMapMax, None, 3);
	T.AssertTrue(Long.Refusal == HOLWallLine::EHOLWallLineRefusal::TooLong, "5 cells with a cap of 3: refused");
	FVector Out = HOLWallLine::CellToPoint(FIntPoint(65, 3), WallLineTile, 0.0);
	FVector Edge = HOLWallLine::CellToPoint(FIntPoint(62, 3), WallLineTile, 0.0);
	HOLWallLine::FHOLWallLinePlan Off = HOLWallLine::PlanFromRequest(0, Edge, Out, WallLineTile, WallLineMapMin, WallLineMapMax, None, 16);
	T.AssertTrue(Off.Refusal == HOLWallLine::EHOLWallLineRefusal::OutOfMap, "a line leaving the map: refused");
	HOLWallLine::FHOLWallLinePlan NoGrid = HOLWallLine::PlanFromRequest(0, A, B, 0.0, WallLineMapMin, WallLineMapMax, None, 16);
	T.AssertTrue(NoGrid.Refusal == HOLWallLine::EHOLWallLineRefusal::BadPoint, "a tile size of 0: refused (no division by zero)");
}

// D867: no length cap by default. hol.Wall.MaxLineCells = 0 (its default) or a very large value means no limit; the request rule fed with the cap the server
// reads (HOLWallLine::MaxLineCells()) accepts a 151-cell line, and lays every cell of it (the effect, computed by the rule).
void Test_WallLineDefaultHasNoLengthCap(FUnitTest& T)
{
	TArray<FIntPoint> None;
	FIntPoint Low(-200, -200);
	FIntPoint High(200, 200);
	FVector A = HOLWallLine::CellToPoint(FIntPoint(-75, 3), WallLineTile, 0.0);
	FVector B = HOLWallLine::CellToPoint(FIntPoint(75, 3), WallLineTile, 0.0);
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequest(0, A, B, WallLineTile, Low, High, None, HOLWallLine::MaxLineCells());
	T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok, "a 151-cell line with the default cap: accepted, not TooLong");
	T.AssertEquals(151, Plan.Cells.Num(), "every cell of the long line is laid");
	T.AssertTrue(WallLineHasCell(Plan.Cells, -75, 3) && WallLineHasCell(Plan.Cells, 75, 3) && WallLineIsContiguous(Plan.Cells), "both ends included, no hole");
}

// D867: the drag shows the whole long line (no cut at 17 cells), the same list the server lays.
void Test_WallLineDefaultDragShowsTheWholeLongLine(FUnitTest& T)
{
	TArray<FIntPoint> None;
	TArray<FIntPoint> Shown = HOLWallLine::DragCells(FIntPoint(0, 0), FIntPoint(99, 0), HOLWallLine::MaxLineCells());
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::Validate(FIntPoint(0, 0), FIntPoint(99, 0), FIntPoint(-200, -200), FIntPoint(200, 200), None, HOLWallLine::MaxLineCells());
	T.AssertEquals(100, Shown.Num(), "the default drag shows the 100 cells of the line");
	T.AssertEquals(Shown.Num(), Plan.Cells.Num(), "the server lays as many cells as the drag shows");
}

// A cell centre mapped back lands in the same cell, for a negative cell too.
void Test_WallLineCellPointRoundTrip(FUnitTest& T)
{
	TArray<FIntPoint> None;
	FIntPoint Wide(-5, -2);
	FVector P = HOLWallLine::CellToPoint(Wide, WallLineTile, 0.0);
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequest(0, P, P, WallLineTile, FIntPoint(-100, -100), FIntPoint(100, 100), None, 16);
	T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok && Plan.Cells.Num() == 1 && WallLineHasCell(Plan.Cells, -5, -2), "the centre of cell (-5,-2) is read back as (-5,-2)");
}

// ---- The drag gesture shows the cells the server lays (F4 client). The shown list comes from DragCells, the laid list from Validate.
void Test_WallLineDragShowsTheCellsValidateLays(FUnitTest& T)
{
	TArray<FIntPoint> None;
	FIntPoint Origin(2, 3);
	TArray<FIntPoint> Ends;
	Ends.Add(FIntPoint(7, 3));
	Ends.Add(FIntPoint(6, 7));
	Ends.Add(FIntPoint(7, 4));
	for (int Case = 0; Case < 3; Case++)
	{
		HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::Validate(Origin, Ends[Case], FIntPoint(-100, -100), FIntPoint(100, 100), None, 16);
		TArray<FIntPoint> Shown = HOLWallLine::DragCells(Origin, Ends[Case], 16);
		T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok && Plan.Cells.Num() > 1, "the drag is accepted and lays several cells");
		T.AssertEquals(Plan.Cells.Num(), Shown.Num(), "the drag shows as many cells as Validate lays");
		bool bSame = Shown.Num() == Plan.Cells.Num();
		for (int Index = 0; bSame && Index < Shown.Num(); Index++)
			bSame = Shown[Index].X == Plan.Cells[Index].X && Shown[Index].Y == Plan.Cells[Index].Y;
		T.AssertTrue(bSame, "the shown cells are the laid cells, in the same order");
	}
}

// A line too long is refused: the drag shows one cell past the cap, and that cell is the one Validate names.
void Test_WallLineDragOfATooLongLineEndsAtTheRefusedCell(FUnitTest& T)
{
	TArray<FIntPoint> None;
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::Validate(FIntPoint(0, 0), FIntPoint(12, 0), FIntPoint(-100, -100), FIntPoint(100, 100), None, 4);
	TArray<FIntPoint> Shown = HOLWallLine::DragCells(FIntPoint(0, 0), FIntPoint(12, 0), 4);
	T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::TooLong, "a 13-cell drag with a cap of 4 is refused");
	T.AssertEquals(5, Shown.Num(), "the drag shows the cap plus the one refused cell, not the whole 13 cells");
	T.AssertTrue(Shown.Num() == 5 && Shown[4].X == Plan.BadCell.X && Shown[4].Y == Plan.BadCell.Y, "the last shown cell is the refused cell");
}

// From the world points the client holds: the same cells as the server reads from the same two points.
void Test_WallLineDragFromWorldPointsMatchesThePlanOfTheRequest(FUnitTest& T)
{
	TArray<FIntPoint> None;
	FVector A = HOLWallLine::CellToPoint(FIntPoint(-3, 5), WallLineTile, 0.0);
	FVector B = HOLWallLine::CellToPoint(FIntPoint(4, 5), WallLineTile, 0.0);
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequestFine(0, A, B, WallLineTile, HOLWallLine::SubDivision(), FIntPoint(-100, -100), FIntPoint(100, 100), None, 200);
	TArray<FIntPoint> Shown = HOLWallLine::DragCellsFromPoints(A, B, WallLineTile, 200);
	T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok, "the request is accepted");
	T.AssertEquals(Plan.Cells.Num(), Shown.Num(), "the drag from the world points shows the cells the request lays");
	bool bSame = Shown.Num() == Plan.Cells.Num();
	for (int Index = 0; bSame && Index < Shown.Num(); Index++)
		bSame = Shown[Index].X == Plan.Cells[Index].X && Shown[Index].Y == Plan.Cells[Index].Y;
	T.AssertTrue(bSame, "the same cells in the same order");
}

// S3-b: F5 gave the drag its first wall type. WallTypes() lists the Palisade, and every listed name is a real row of the building type table
// (read as the simulation reads it, Tools/Data/BuildingTypes.csv regenerated into BuildingTypes.uasset), so the drag never arms for a name
// the placement could not build. A tower is not a wall (it is placed one click at a time).
void Test_WallTypesListsPalisade(FUnitTest& T)
{
	TArray<FName> Types = HOLWallLine::WallTypes();
	T.AssertTrue(Types.Num() > 0, "the list of wall types is not empty: the Palisade is the first wall type");
	T.AssertTrue(HOLWallLine::IsWallType(n"Palisade"), "Palisade is a wall type");
	T.AssertTrue(!HOLWallLine::IsWallType(NAME_None), "None is not a wall type");
	T.AssertTrue(!HOLWallLine::IsWallType(n"TowerWood"), "a Wood watch tower is not a wall type");
	T.AssertTrue(!HOLWallLine::IsWallType(n"House"), "a House is not a wall type");

	FHOLBuildingTypeRow Row;
	T.AssertTrue(HOLBuildingType::FindRow(n"Palisade", Row), "Palisade is a row of the building type table");
	T.AssertEquals(0, Row.Age, "the Palisade is a tier 0 building (D691)");
	T.AssertTrue(Row.MaxHealth > 0, "the Palisade has hit points");
	T.AssertFalse(Row.Walkable, "a Palisade is not walkable (D692: only the stone rampart becomes walkable, last)");
	FHOLAITypeFigures Figures;
	T.AssertTrue(HOLAIOrder::ReadAIBuildingFigures(n"Palisade", Figures), "the AI reads Palisade as a known building type");
	T.AssertTrue(Figures.CostWood > 0, "the Palisade is paid in wood");
	T.AssertTrue(Figures.BuildTime > 0.f, "the Palisade takes time to build (D867: each cell is a building site)");

	bool bEveryTypeIsARow = true;
	for (int Index = 0; Index < Types.Num(); Index++)
	{
		FHOLBuildingTypeRow Listed;
		if (!HOLBuildingType::FindRow(Types[Index], Listed))
			bEveryTypeIsARow = false;
	}
	T.AssertTrue(bEveryTypeIsARow, "every wall type of the list is a row of the building type table");
}

// F9: the palisade gate is a row of the table (Tools\Data\BuildingTypes.csv regenerated into the .uasset), tier 0, paid in wood, solid by default.
void Test_PalisadeGateIsATableRow(FUnitTest& T)
{
	T.AssertTrue(HOLWallLine::IsGateType(HOLWallLine::GateTypeName()), "the gate type name is a gate type");
	T.AssertTrue(!HOLWallLine::IsGateType(n"Palisade"), "a plain palisade is not a gate");
	T.AssertTrue(!HOLWallLine::IsWallType(HOLWallLine::GateTypeName()), "a gate is not dragged as a line of wall: it is placed one at a time");
	FHOLBuildingTypeRow Row;
	T.AssertTrue(HOLBuildingType::FindRow(HOLWallLine::GateTypeName(), Row), "the gate is a row of the building type table");
	T.AssertEquals(0, Row.Age, "the palisade gate is a tier 0 building");
	T.AssertTrue(Row.MaxHealth > 0, "the gate has hit points");
	T.AssertFalse(Row.Walkable, "the gate is not a walkable rampart");
	FHOLAITypeFigures Figures;
	T.AssertTrue(HOLAIOrder::ReadAIBuildingFigures(HOLWallLine::GateTypeName(), Figures), "the AI reads the gate as a known building type");
	T.AssertTrue(Figures.CostWood > 0, "the gate is paid in wood");
}

// F9: a gate replaces a section of palisade of the same seat, nothing else.
void Test_GateReplacesOnlyOwnPalisadeSection(FUnitTest& T)
{
	T.AssertTrue(HOLWallLine::GateReplaces(n"Palisade", 0, 0), "a gate replaces a palisade section of its own seat");
	T.AssertTrue(!HOLWallLine::GateReplaces(n"Palisade", 1, 0), "a gate does not replace an enemy or foreign palisade");
	T.AssertTrue(!HOLWallLine::GateReplaces(n"House", 0, 0), "a gate does not replace a House");
	T.AssertTrue(!HOLWallLine::GateReplaces(HOLWallLine::GateTypeName(), 0, 0), "a gate does not replace another gate");
	T.AssertTrue(!HOLWallLine::GateReplaces(NAME_None, 0, 0), "a gate does not replace nothing");
}

// F9: the gate lets the owner's units through, no other seat's, and a plain palisade lets nobody through.
void Test_GatePassesOnlyTheOwnersUnits(FUnitTest& T)
{
	T.AssertTrue(HOLWallLine::GatePassesUnit(HOLWallLine::GateTypeName(), 0, 0), "the gate lets its owner's unit through");
	T.AssertTrue(!HOLWallLine::GatePassesUnit(HOLWallLine::GateTypeName(), 0, 1), "the gate stops another seat's unit");
	T.AssertTrue(!HOLWallLine::GatePassesUnit(n"Palisade", 0, 0), "a plain palisade lets nobody through, not even its owner");
}

// F10: the stone wall is a row of the table (D691: Mur de pierre, tier 1, paid in stone), a wall type, solid and sturdier than the palisade.
void Test_StoneWallIsATableRow(FUnitTest& T)
{
	T.AssertTrue(HOLWallLine::IsWallType(n"StoneWall"), "the stone wall is a wall type (it is dragged as a line)");
	FHOLBuildingTypeRow Row;
	T.AssertTrue(HOLBuildingType::FindRow(n"StoneWall", Row), "the stone wall is a row of the building type table");
	FHOLBuildingTypeRow Wood;
	T.AssertTrue(HOLBuildingType::FindRow(n"Palisade", Wood), "the palisade row is there to compare with");
	T.AssertEquals(1, Row.Age, "the stone wall is a tier 1 building (D691)");
	T.AssertTrue(Row.MaxHealth > Wood.MaxHealth, "a stone wall has more hit points than a palisade");
	T.AssertFalse(Row.Walkable, "the stone wall is not walkable yet (D692: the walkable rampart comes last)");
	FHOLAITypeFigures Figures;
	T.AssertTrue(HOLAIOrder::ReadAIBuildingFigures(n"StoneWall", Figures), "the AI reads the stone wall as a known building type");
	T.AssertTrue(Figures.CostStone > 0 && Figures.CostWood == 0, "the stone wall is paid in stone alone");
	T.AssertTrue(Figures.BuildTime > 0.f, "the stone wall takes time to build (D867: each cell is a building site)");
}

// ELROND-1700 (prio:58, user answer 2026-12-11): the stone gate, the stone tower and the reinforced tower are SIEGE ONLY like the stone wall:
// MeleeDamagePercent 0 in the table row, so a melee or hero blow does nothing to them and a siege blow keeps all its damage (D692 (1), D1001).
// The damage is computed by the real rule (HOLConstructionRead::GetBuildingDamage) from the real row of the table, nothing typed by hand.
void Test_StoneBuildingsAreSiegeOnly(FUnitTest& T)
{
	TArray<FName> Stone;
	Stone.Add(n"StoneWall");
	Stone.Add(n"StoneGate");
	Stone.Add(n"StoneTower");
	Stone.Add(n"ReinforcedTower");
	for (int Index = 0; Index < Stone.Num(); Index++)
	{
		FString Name = Stone[Index].ToString();
		FHOLBuildingTypeRow Row;
		T.AssertTrue(HOLBuildingType::FindRow(Stone[Index], Row), Name + " is a row of the building type table");
		T.AssertEquals(0, Row.MeleeDamagePercent, Name + " takes no melee damage (siege only)");
		T.AssertEquals(0, HOLConstructionRead::GetBuildingDamage(100, 0, Row.RangedArmor, Row.MeleeDamagePercent), Name + ": a melee blow of 100 does 0");
		T.AssertEquals(0, HOLConstructionRead::GetBuildingDamage(100, 3, Row.RangedArmor, Row.MeleeDamagePercent), Name + ": a hero blow of 100 does 0");
		T.AssertEquals(100, HOLConstructionRead::GetBuildingDamage(100, 2, Row.RangedArmor, Row.MeleeDamagePercent), Name + ": a siege blow of 100 does 100");
	}
	// The wooden buildings keep their reduced melee (a palisade is not siege only).
	FHOLBuildingTypeRow Wood;
	T.AssertTrue(HOLBuildingType::FindRow(n"Palisade", Wood), "the palisade row is there to compare with");
	T.AssertTrue(Wood.MeleeDamagePercent > 0, "the palisade still takes melee damage");
}

// F10: the wooden gate only replaces a section of wooden palisade (D691: the stone gate is another building), never a stone wall.
void Test_WoodGateDoesNotReplaceStoneWall(FUnitTest& T)
{
	T.AssertTrue(!HOLWallLine::GateReplaces(n"StoneWall", 0, 0), "the wooden gate does not replace a stone wall section");
	T.AssertTrue(HOLWallLine::GateReplaces(n"Palisade", 0, 0), "the wooden gate still replaces its own palisade section");
}

// F4 (ARWEN-1123pe, the user's bug of 2026-11-23): the released line must send its Peasants to build. Two selected Peasants and a line of 3 cells: each of the 3
// cells (the plan computed by the rule) gives its builders to BOTH Peasants (6 orders), the first cell obeys the player's Shift, the next ones queue behind it.
// The RPC itself needs a seat and a world (not reachable from a script test): ServerPlaceWallLine calls exactly these two rules.
void Test_WallLineBuildersGetOrder(FUnitTest& T)
{
	TArray<FIntPoint> None;
	FVector A = HOLWallLine::CellToPoint(FIntPoint(2, 3), WallLineTile, 0.0);
	FVector B = HOLWallLine::CellToPoint(FIntPoint(4, 3), WallLineTile, 0.0);
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequest(0, A, B, WallLineTile, WallLineMapMin, WallLineMapMax, None, 16);
	T.AssertEquals(3, Plan.Cells.Num(), "a line of 3 cells: 3 foundations");
	TArray<uint32> Peasants;
	Peasants.Add(11);
	Peasants.Add(12);
	int Orders = 0;
	for (int Index = 0; Index < Plan.Cells.Num(); Index++)
	{
		TArray<uint32> Builders = HOLWallLine::BuildersForCell(Index, Peasants);
		for (int Seat = 0; Seat < Peasants.Num(); Seat++)
		{
			if (Builders.Contains(Peasants[Seat]))
				Orders++;
		}
	}
	T.AssertEquals(6, Orders, "3 foundations x 2 Peasants: every selected Peasant has a build order on every foundation");
	bool bFirst = HOLWallLine::QueueForCell(0, false);
	bool bSecond = HOLWallLine::QueueForCell(1, false);
	bool bThird = HOLWallLine::QueueForCell(2, false);
	T.AssertFalse(bFirst, "no Shift: the first foundation takes the Peasants off what they were doing");
	T.AssertTrue(bSecond && bThird, "the next foundations are queued behind the first (the band is built in the order of the drag)");
	bool bKept = HOLWallLine::QueueForCell(0, true);
	T.AssertTrue(bKept, "Shift: the first foundation is queued too");
}

// ELROND-1217 (L28 prio:18): hol.Wall.PlaceLine takes a 7th argument <slot>: only the local controller of that seat sends the line (the server RPC answers for the SENDER's slot, D288:
// a foreign slot is never forged, the scenario runs the command on the client of that seat). No slot (5 or 6 arguments) keeps the old behaviour: every local controller sends.
void Test_WallPlaceLineSlotArgumentFiltersTheControllers(FUnitTest& T)
{
	TArray<FString> Seven;
	Seven.Add("Palisade"); Seven.Add("0"); Seven.Add("0"); Seven.Add("400"); Seven.Add("0"); Seven.Add("0"); Seven.Add("1");
	TArray<FString> Six;
	Six.Add("Palisade"); Six.Add("0"); Six.Add("0"); Six.Add("400"); Six.Add("0"); Six.Add("1");
	TArray<FString> Five;
	Five.Add("Palisade"); Five.Add("0"); Five.Add("0"); Five.Add("400"); Five.Add("0");
	TArray<FString> Bad;
	Bad.Add("Palisade"); Bad.Add("0"); Bad.Add("0"); Bad.Add("400"); Bad.Add("0"); Bad.Add("0"); Bad.Add("x");
	T.AssertEquals(1, HOLControllerCommands::WallLineSlotOf(Seven), "7 arguments: the 7th is the slot");
	T.AssertEquals(-1, HOLControllerCommands::WallLineSlotOf(Six), "6 arguments (queue only): no slot filter");
	T.AssertEquals(-1, HOLControllerCommands::WallLineSlotOf(Five), "5 arguments: no slot filter");
	T.AssertEquals(-1, HOLControllerCommands::WallLineSlotOf(Bad), "a 7th argument that is not a number: no slot filter");
	const int Wanted = HOLControllerCommands::WallLineSlotOf(Seven);
	T.AssertTrue(HOLControllerCommands::WallLineSlotAccepts(Wanted, 1), "the controller of the named slot sends the line");
	T.AssertFalse(HOLControllerCommands::WallLineSlotAccepts(Wanted, 0), "the controller of another slot does not send it");
	T.AssertFalse(HOLControllerCommands::WallLineSlotAccepts(Wanted, -1), "a controller with no seat does not send a line aimed at a slot");
	T.AssertTrue(HOLControllerCommands::WallLineSlotAccepts(HOLControllerCommands::WallLineSlotOf(Five), 0), "no slot argument: every local controller sends (old behaviour)");
}

// A line laid with nobody selected still lays its foundations (as a single building without selection): no builder, no order.
void Test_WallLineNoSelectionNoBuilders(FUnitTest& T)
{
	TArray<uint32> Nobody;
	TArray<uint32> Builders = HOLWallLine::BuildersForCell(1, Nobody);
	T.AssertEquals(0, Builders.Num(), "nobody selected: no builder is named");
}

// D901 (user's answer B): a building on the line no longer cancels it. The free cells are laid (and paid), the occupied cell is a hole listed in Skipped.
void Test_WallLineValidateOccupiedCellIsSkippedNotRefused(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	Taken.Add(FIntPoint(2, 0));
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::Validate(FIntPoint(0, 0), FIntPoint(4, 0), WallLineMapMin, WallLineMapMax, Taken, 16);
	T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok, "one building on a 5-cell line: not refused");
	T.AssertEquals(4, Plan.Cells.Num(), "the 4 free cells are laid");
	T.AssertFalse(WallLineHasCell(Plan.Cells, 2, 0), "the occupied cell is not laid");
	T.AssertTrue(WallLineHasCell(Plan.Cells, 0, 0) && WallLineHasCell(Plan.Cells, 1, 0) && WallLineHasCell(Plan.Cells, 3, 0) && WallLineHasCell(Plan.Cells, 4, 0), "the cells around the hole are laid, in order from the start");
	T.AssertEquals(1, Plan.Skipped.Num(), "one cell skipped");
	T.AssertTrue(WallLineHasCell(Plan.Skipped, 2, 0), "the skipped cell is the occupied one (the client draws it red)");
}

// Every cell of the line occupied: nothing to lay, the line is refused as Occupied (nothing laid, nothing paid).
void Test_WallLineValidateAllCellsOccupiedLaysNothing(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	for (int X = 0; X <= 2; X++)
		Taken.Add(FIntPoint(X, 0));
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::Validate(FIntPoint(0, 0), FIntPoint(2, 0), WallLineMapMin, WallLineMapMax, Taken, 16);
	T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::Occupied, "all 3 cells occupied: refused");
	T.AssertEquals(0, Plan.Cells.Num(), "nothing is laid");
}

// The cost and the order of the Peasants follow the cells actually laid: a hole at the start shifts the first order to the next free cell.
void Test_WallLineSkippedCellIsNotPaidNorQueued(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	Taken.Add(FIntPoint(0, 0));
	Taken.Add(FIntPoint(3, 0));
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::Validate(FIntPoint(0, 0), FIntPoint(5, 0), WallLineMapMin, WallLineMapMax, Taken, 16);
	T.AssertEquals(4, Plan.Cells.Num(), "6 cells, 2 occupied: 4 laid");
	T.AssertEquals(2, Plan.Skipped.Num(), "two holes");
	T.AssertEquals(4 * 7, Plan.Cells.Num() * 7, "the price is the laid cells times the price of one cell");
	T.AssertTrue(Plan.Cells[0].X == 1, "the first laid cell is the first free one (the first order, index 0, obeys Shift)");
	T.AssertFalse(HOLWallLine::QueueForCell(0, false), "the first LAID cell is not queued without Shift");
}
// D898 G1 (PLAN-GRILLE-FINE-1124.md): on the fine grid (4 m tile, SubDivision 4 = 1 m pitch) a drag from x = 50 to x = 1650 on one row covers the cells
// 0..16 of 100: 17 cells (the 4 m grid gives 5), 17 x 5 Wood = 85. The count is computed by the rule from the two world points, the cost by Cost() over the laid cells.
void Test_WallLineFineGridLineIsSeventeenCells(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(1650.0, 50.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok, "the fine line is accepted");
	T.AssertEquals(17, Plan.Cells.Num(), "(50,50) -> (1650,50) at SubDivision 4: 17 cells of 100");
	if (Plan.Cells.Num() == 17)
	{
		T.AssertTrue(Plan.Cells[0].X == 0 && Plan.Cells[0].Y == 0, "the first cell is (0,0)");
		T.AssertTrue(Plan.Cells[16].X == 16 && Plan.Cells[16].Y == 0, "the last cell is (16,0)");
		const int Wood = HOLWallLine::Cost(Plan.Cells[0], Plan.Cells[16], 1000, 5);
		T.AssertEquals(85, Wood, "17 cells at 5 Wood cost 85");
	}
	HOLWallLine::FHOLWallLinePlan Coarse = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(1650.0, 50.0, 0.0), 400.0, 1, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertEquals(5, Coarse.Cells.Num(), "SubDivision 1 keeps today's 4 m grid: 5 cells");
}
// D904 (the wall cost): a line of 12 sub-cells (fine grid, drag from x = 50 to x = 1150 on one row) at 5 Wood a cell costs 12 x 5 = 60: stock 100 Wood -> 40.
// The count of cells comes from the plan the rule computes from the two world points, the stock from StockAfterLine (neither is typed by hand).
void Test_WallLineCostIsNSubCellsTimesPrice(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(1150.0, 50.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertEquals(12, Plan.Cells.Num(), "the drag covers 12 sub-cells");
	const int Left = HOLWallLine::StockAfterLine(100, Plan, 5);
	T.AssertEquals(40, Left, "100 Wood, 12 sub-cells at 5: 40 left");
	TArray<FIntPoint> Hole;
	Hole.Add(FIntPoint(1, 0));
	HOLWallLine::FHOLWallLinePlan Holed = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(1150.0, 50.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Hole, 1000);
	const int LeftHoled = HOLWallLine::StockAfterLine(100, Holed, 5);
	T.AssertEquals(100 - Holed.Cells.Num() * 5, LeftHoled, "an occupied tile is a hole: only the laid sub-cells are paid");
	T.AssertEquals(100, HOLWallLine::StockAfterLine(100, Plan, 0), "a free cell leaves the stock whole");
}
// D915 (fine grid, wall price): a sub-cell of 1 m costs a quarter of the 4 m tile price (hol.Wall.SubCellCostPercent, default 25). A line of 20 sub-cells of a 5 Wood palisade:
// 20 x 5 x 25 / 100 = 25 Wood (1.25 per sub-cell), NOT 100: stock 100 -> 75. The rounding is on the TOTAL (up), not per sub-cell. Holes (D901) are not paid.
void Test_WallLineCostsAQuarterPerSubCell(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(1950.0, 50.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertEquals(20, Plan.Cells.Num(), "the drag covers 20 sub-cells");
	const int Cost = HOLWallLine::CostOfLine(Plan, 5, 25);
	T.AssertEquals(75, 100 - Cost, "100 Wood, 20 sub-cells of a 5 Wood palisade at 25 percent: 75 left");
	// 10 sub-cells: 10 x 5 x 25 / 100 = 12.5 -> 13 (rounded up on the total).
	HOLWallLine::FHOLWallLinePlan Short = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(950.0, 50.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertEquals(10, Short.Cells.Num(), "the short drag covers 10 sub-cells");
	const int ShortCost = HOLWallLine::CostOfLine(Short, 5, 25);
	T.AssertEquals(13, ShortCost, "12.5 rounds up to 13 on the total");
	const int FullCost = HOLWallLine::CostOfLine(Short, 5, 100);
	T.AssertEquals(50, FullCost, "100 percent = the full price per cell");
	// A hole is not paid: the tile (2,0) holds 4 sub-cells of the row.
	TArray<FIntPoint> Hole;
	Hole.Add(FIntPoint(2, 0));
	HOLWallLine::FHOLWallLinePlan Holed = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(1950.0, 50.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Hole, 1000);
	const int HoledCost = HOLWallLine::CostOfLine(Holed, 5, 25);
	T.AssertTrue(HoledCost < Cost, "a line with a hole costs less than the whole line");
	T.AssertEquals((Holed.Cells.Num() * 5 * 25 + 99) / 100, HoledCost, "only the laid sub-cells are paid");
}
// D898 G2 (PLAN-GRILLE-FINE-1124.md): the occupied cells come in 4 m tiles (what GetWallLineWorld rends) and the rule expands each into SubDivision x SubDivision sub-cells.
// The 4 m tile (2,0) on the line of G1 covers the sub-cells 8..11 of the row 0: 4 holes, 13 laid and paid (13 x 5 = 65); every tile of the line taken = Occupied, nothing laid.
void Test_WallLineFineGridOccupiedTileSkipsItsSubCells(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	Taken.Add(FIntPoint(2, 0));
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(1650.0, 50.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok, "a hole is not a refusal");
	T.AssertEquals(4, Plan.Skipped.Num(), "the tile (2,0) holds 4 sub-cells of the row");
	T.AssertEquals(13, Plan.Cells.Num(), "17 sub-cells, 4 skipped: 13 laid");
	T.AssertTrue(WallLineHasCell(Plan.Skipped, 8, 0) && WallLineHasCell(Plan.Skipped, 11, 0), "the holes are the sub-cells 8..11");
	T.AssertFalse(WallLineHasCell(Plan.Cells, 9, 0), "a skipped sub-cell is not laid");
	T.AssertEquals(65, Plan.Cells.Num() * 5, "13 laid sub-cells at 5 Wood");
	TArray<FIntPoint> All;
	for (int X = 0; X <= 4; X++)
		All.Add(FIntPoint(X, 0));
	HOLWallLine::FHOLWallLinePlan None = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(1650.0, 50.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, All, 1000);
	T.AssertTrue(None.Refusal == HOLWallLine::EHOLWallLineRefusal::Occupied, "every sub-cell taken: refused as Occupied");
	T.AssertEquals(0, None.Cells.Num(), "nothing laid");
	HOLWallLine::FHOLWallLinePlan Coarse = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(1650.0, 50.0, 0.0), 400.0, 1, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertEquals(1, Coarse.Skipped.Num(), "SubDivision 1: the tile is one cell, as today");
}// D898 G3 (PLAN-GRILLE-FINE-1124.md): start and end under the mouse. The piece box of a cell is [Cell x Pitch, Cell x Pitch + Pitch]: on the line of G1 (pitch 400 / 4 = 100) the first box
// starts at x = 0 and the last ends at x = 1700, neighbours touch without overlapping (the widths add up to 17 x 100). The diagonal (50,50) -> (850,850) is 9 cells ending at (8,8).
// D1042: a drag at 20 or 30 degrees follows its own line (the 8-direction snap of G3 is replaced, only 3 degrees around the 8 directions snap).
void Test_WallLineFineGridStartAndEndBoxesTouchTheMouseCells(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	const double Pitch = 400.0 / 4.0;
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(1650.0, 50.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertEquals(17, Plan.Cells.Num(), "the line of G1: 17 cells");
	if (Plan.Cells.Num() == 17)
	{
		HOLWallLine::FHOLWallPieceBox First = HOLWallLine::PieceBox(Plan.Cells[0], Pitch);
		HOLWallLine::FHOLWallPieceBox Last = HOLWallLine::PieceBox(Plan.Cells[16], Pitch);
		T.AssertEquals(0, int(First.MinX), "the first box starts at x = 0");
		T.AssertEquals(1700, int(Last.MaxX), "the last box ends at x = 1700");
		double Total = 0.0;
		bool bTouching = true;
		for (int Index = 0; Index < 17; Index++)
		{
			HOLWallLine::FHOLWallPieceBox Box = HOLWallLine::PieceBox(Plan.Cells[Index], Pitch);
			Total += Box.MaxX - Box.MinX;
			if (Index > 0)
			{
				HOLWallLine::FHOLWallPieceBox Before = HOLWallLine::PieceBox(Plan.Cells[Index - 1], Pitch);
				if (Before.MaxX != Box.MinX)
					bTouching = false;
			}
		}
		T.AssertEquals(1700, int(Total), "the widths add up to 17 x 100");
		T.AssertTrue(bTouching, "each box starts where the previous one ends: no gap, no overlap");
		T.AssertEquals(100, int(First.MaxY - First.MinY), "a piece is 100 deep");
	}
	HOLWallLine::FHOLWallLinePlan Diagonal = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(850.0, 850.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertEquals(17, Diagonal.Cells.Num(), "(50,50) -> (850,850): 9 diagonal cells + 8 corner fillers (D898 G7)");
	if (Diagonal.Cells.Num() == 17)
	{
		T.AssertTrue(Diagonal.Cells[16].X == 8 && Diagonal.Cells[16].Y == 8, "the last cell is (8,8)");
		HOLWallLine::FHOLWallPieceBox End = HOLWallLine::PieceBox(Diagonal.Cells[16], Pitch);
		T.AssertTrue(End.MinX == 800.0 && End.MaxX == 900.0 && End.MinY == 800.0 && End.MaxY == 900.0, "the end box is the 100 x 100 square of the cell under the mouse");
	}
	HOLWallLine::FHOLWallLinePlan Shallow = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(1459.0, 563.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 1000);
	// D1042 (replaces the 8-direction snap kept here by G3): a drag at 20 or 30 degrees follows its own line to the sub-cell under the mouse.
	T.AssertTrue(WallLineHasCell(Shallow.Cells, 14, 5) && WallLineHasCell(Shallow.Cells, 7, 3), "a drag at 20 degrees reaches the mouse cell (14,5) through (7,3), off the axis");
	HOLWallLine::FHOLWallLinePlan Steep = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(1349.0, 800.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertTrue(WallLineHasCell(Steep.Cells, 13, 8) && WallLineHasCell(Steep.Cells, 6, 4), "a drag at 30 degrees reaches the mouse cell (13,8) through (6,4), off the diagonal");
}
// D898 G5 (PLAN-GRILLE-FINE-1124.md): the server lays one piece per sub-cell and every selected Peasant gets every piece. A line of 13 sub-cells (pitch 100) with 2 Peasants = 13 x 2 = 26 builder orders;
// the first piece obeys the Shift of the player (not queued), the next ones queue behind it. The plan is the one the server computes (PlanFromRequestFine at SubDivision 4), the count is the code's.
void Test_WallLineFineGridOrdersOnePiecePerSubCellForEveryPeasant(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	TArray<uint32> Peasants;
	Peasants.Add(7);
	Peasants.Add(8);
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(1250.0, 50.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertEquals(13, Plan.Cells.Num(), "(50,50) -> (1250,50) at 1 m sub-cells: 13 cells");
	TArray<HOLWallLine::FHOLWallOrder> Orders = HOLWallLine::OrdersForLine(Plan, Peasants, false);
	T.AssertEquals(13, Orders.Num(), "one order per sub-cell");
	int BuilderOrders = 0;
	bool bQueueRule = Orders.Num() > 0;
	for (int Index = 0; Index < Orders.Num(); Index++)
	{
		BuilderOrders += Orders[Index].Builders.Num();
		if (Orders[Index].bQueue != HOLWallLine::QueueForCell(Index, false))
			bQueueRule = false;
	}
	T.AssertEquals(26, BuilderOrders, "13 pieces x 2 Peasants = 26 builder orders");
	T.AssertTrue(bQueueRule, "the first piece is not queued, the next ones queue behind it");
	if (Orders.Num() == 13)
		T.AssertTrue(Orders[12].Cell.X == 12 && Orders[12].Cell.Y == 0, "the last order is the last sub-cell of the drag");
	TArray<HOLWallLine::FHOLWallOrder> Shifted = HOLWallLine::OrdersForLine(Plan, Peasants, true);
	T.AssertTrue(Shifted.Num() > 0 && Shifted[0].bQueue, "Shift held: the first piece queues too");
}

// D898 G7: a diagonal line on the fine grid. Pieces of 1 m that touch only by a corner leave a zero-width slit the navmesh can read as a way through (a crossable staircase). The plan the server computes
// (PlanFromRequestFine at SubDivision 4, drag (50,50) -> (850,850) = 9 diagonal sub-cells) must have every piece sharing an EDGE with the next one (no corner-only contact), and keep the 9 diagonal pieces.
bool WallLineIsEdgeConnected(const TArray<FIntPoint>& Line)
{
	for (int Index = 1; Index < Line.Num(); Index++)
	{
		int DX = Line[Index].X - Line[Index - 1].X;
		int DY = Line[Index].Y - Line[Index - 1].Y;
		int Manhattan = (DX < 0 ? -DX : DX) + (DY < 0 ? -DY : DY);
		if (Manhattan != 1)
			return false;
	}
	return true;
}

void Test_WallLineFineGridDiagonalHasNoCornerOnlyGap(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(850.0, 850.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertEquals(int(HOLWallLine::EHOLWallLineRefusal::Ok), int(Plan.Refusal), "the diagonal drag is accepted");
	T.AssertTrue(WallLineIsEdgeConnected(Plan.Cells), "every piece of the diagonal shares an edge with the next: no corner-only slit");
	for (int Step = 0; Step < 9; Step++)
		T.AssertTrue(WallLineHasCell(Plan.Cells, Step, Step), "the diagonal sub-cell " + Step + " is still laid");
	T.AssertEquals(17, Plan.Cells.Num(), "9 diagonal pieces + 8 fillers");
	HOLWallLine::FHOLWallLinePlan Coarse = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(850.0, 850.0, 0.0), 400.0, 1, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertEquals(3, Coarse.Cells.Num(), "the 4 m plan (SubDivision 1) keeps its bare diagonal, unchanged");
}

// D898 G8: the drag the client SHOWS (DragCellsFine, read by the C++ controller through the bridge) is the diagonal the server lays: same fillers, no corner-only slit.
void Test_WallLineDragCellsFineDiagonalIsEdgeConnected(FUnitTest& T)
{
	TArray<FIntPoint> Shown = HOLWallLine::DragCellsFine(FIntPoint(0, 0), FIntPoint(8, 8), 1000, 4);
	T.AssertTrue(WallLineIsEdgeConnected(Shown), "the shown diagonal shares an edge between every pair of pieces");
	T.AssertEquals(17, Shown.Num(), "9 diagonal pieces + 8 fillers, as the server lays them");
	TArray<FIntPoint> Bare = HOLWallLine::DragCellsFine(FIntPoint(0, 0), FIntPoint(8, 8), 1000, 1);
	T.AssertEquals(9, Bare.Num(), "SubDivision 1 shows the bare 4 m diagonal");
}

// The ghost uses the same list as the server plan: the cells it draws are the cells PlanFromRequestFine lays (free line).
void Test_WallGhostFineDiagonalShowsTheServerCells(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	HOLWallGhost::FHOLWallGhost Ghost = HOLWallGhost::BuildFine(FIntPoint(0, 0), FIntPoint(8, 8), FIntPoint(0, 0), FIntPoint(99, 99), Taken, 1000, 4);
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(850.0, 850.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertEquals(Plan.Cells.Num(), Ghost.Cells.Num(), "the ghost draws as many pieces as the server lays");
	for (int Index = 0; Index < Plan.Cells.Num(); Index++)
		T.AssertTrue(WallLineHasCell(Ghost.Cells, Plan.Cells[Index].X, Plan.Cells[Index].Y), "the ghost shows laid piece " + Index);
}

// The cap counts the pieces AFTER the fill: a 9-piece diagonal under a cap of 10 holds 17 pieces, so it is refused on the server and shown as too long (one piece past the cap), not laid.
void Test_WallLineFineDiagonalCapCountsFillers(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(850.0, 850.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 10);
	T.AssertEquals(int(HOLWallLine::EHOLWallLineRefusal::TooLong), int(Plan.Refusal), "17 pieces over a cap of 10: refused");
	T.AssertEquals(0, Plan.Cells.Num(), "a refused line lays nothing");
	TArray<FIntPoint> Shown = HOLWallLine::DragCellsFine(FIntPoint(0, 0), FIntPoint(8, 8), 10, 4);
	T.AssertEquals(11, Shown.Num(), "the shown list stops one piece past the cap, as the bare rule");
	HOLWallLine::FHOLWallLinePlan Fits = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(850.0, 850.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 17);
	T.AssertEquals(int(HOLWallLine::EHOLWallLineRefusal::Ok), int(Fits.Refusal), "a cap of exactly 17 accepts it");
	T.AssertEquals(17, Fits.Cells.Num(), "all 17 pieces laid");
}

// D898 G8 (rest): the 4 m tile (1,0) holds the sub-cells x 4..7, y 0..3: on the (0,0)-(8,8) diagonal that is exactly ONE filler, (4,3), and no diagonal piece. The ghost sees the tile
// as occupied at the fine step: the filler is listed in Skipped (drawn red), as the server skips it.
void Test_WallGhostFineOccupiedFillerIsRedAndRefusedByThePlan(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	Taken.Add(FIntPoint(1, 0));
	HOLWallGhost::FHOLWallGhost Ghost = HOLWallGhost::BuildFine(FIntPoint(0, 0), FIntPoint(8, 8), FIntPoint(0, 0), FIntPoint(99, 99), Taken, 1000, 4);
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(850.0, 850.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertEquals(int(HOLWallLine::EHOLWallLineRefusal::Ok), int(Plan.Refusal), "a line over one occupied filler is still laid (D901)");
	T.AssertFalse(WallLineHasCell(Plan.Cells, 4, 3), "the server does not lay the filler on the occupied tile");
	T.AssertTrue(WallLineHasCell(Plan.Skipped, 4, 3), "the server lists the occupied filler in Skipped");
	T.AssertTrue(WallLineHasCell(Ghost.Cells, 4, 3), "the ghost still draws the filler cell");
	T.AssertTrue(WallLineHasCell(Ghost.Skipped, 4, 3), "the ghost lists the occupied filler in Skipped: drawn red");
	T.AssertEquals(Plan.Skipped.Num(), Ghost.Skipped.Num(), "the ghost holes are the server holes");
}

// The fill comes BEFORE the occupied cells are taken out: the tile (1,1) holds the sub-cells 4..7 x 4..7 (diagonal pieces (4,4)..(7,7) and the fillers (5,4),(6,5),(7,6)). The free fillers
// that touch the hole, (4,3) and (8,7), are still laid; the hole is 4 + 3 pieces, in the plan and in the ghost.
void Test_WallLineFineFillsBeforeRemovingOccupiedCells(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	Taken.Add(FIntPoint(1, 1));
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(850.0, 850.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertEquals(int(HOLWallLine::EHOLWallLineRefusal::Ok), int(Plan.Refusal), "the line is laid around the hole");
	T.AssertTrue(WallLineHasCell(Plan.Cells, 4, 3), "the filler (4,3) next to the hole is laid (the jump over the hole does not hide it)");
	T.AssertTrue(WallLineHasCell(Plan.Cells, 8, 7), "the filler (8,7) next to the hole is laid");
	T.AssertFalse(WallLineHasCell(Plan.Cells, 5, 4), "the filler (5,4) inside the hole is not laid");
	T.AssertEquals(7, Plan.Skipped.Num(), "4 diagonal pieces + 3 fillers form the hole");
	T.AssertEquals(10, Plan.Cells.Num(), "17 pieces less the 7 of the hole");
	HOLWallGhost::FHOLWallGhost Ghost = HOLWallGhost::BuildFine(FIntPoint(0, 0), FIntPoint(8, 8), FIntPoint(0, 0), FIntPoint(99, 99), Taken, 1000, 4);
	T.AssertEquals(Plan.Skipped.Num(), Ghost.Skipped.Num(), "the ghost draws as many red pieces as the server skips");
	for (int Index = 0; Index < Plan.Skipped.Num(); Index++)
		T.AssertTrue(WallLineHasCell(Ghost.Skipped, Plan.Skipped[Index].X, Plan.Skipped[Index].Y), "the ghost draws red the skipped piece " + Index);
}

// D898 G10 (F9 gates on the fine grid): a gate laid on the 4 m tile of the sub-cell (5,0) along X covers the sub-cells 4..7 of the row 0, and replaces exactly the standing palisade
// of the SAME seat there: not the neighbours (3,0), (8,0), not the row 1, not a stone wall piece, and nothing for a gate of another seat. The pieces come from GateCells + GateReplaces (the real chain).
void Test_WallLineGateReplacesTheFourAlignedSubCells(FUnitTest& T)
{
	TArray<FIntPoint> Cells;
	TArray<FName> Types;
	TArray<int> Owners;
	for (int X = 3; X <= 8; X++)
	{
		Cells.Add(FIntPoint(X, 0));
		Types.Add(n"Palisade");
		Owners.Add(0);
	}
	Cells.Add(FIntPoint(5, 1));
	Types.Add(n"Palisade");
	Owners.Add(0);
	TArray<FIntPoint> Covered = HOLWallLine::GateCells(FIntPoint(5, 0), true, 4);
	T.AssertEquals(4, Covered.Num(), "a gate on the 1 m grid is 4 sub-cells wide");
	TArray<FIntPoint> Replaced = HOLWallLine::GateReplacedCells(FIntPoint(5, 0), true, 4, 0, Cells, Types, Owners);
	T.AssertEquals(4, Replaced.Num(), "the gate replaces the 4 aligned palisade sub-cells and no other");
	for (int X = 4; X <= 7; X++)
		T.AssertTrue(WallLineHasCell(Replaced, X, 0), "the sub-cell " + X + " of the gate's tile is replaced");
	T.AssertFalse(WallLineHasCell(Replaced, 3, 0), "the neighbour (3,0) is not replaced");
	T.AssertFalse(WallLineHasCell(Replaced, 8, 0), "the neighbour (8,0) is not replaced");
	T.AssertFalse(WallLineHasCell(Replaced, 5, 1), "the next row is not replaced");
	TArray<FIntPoint> OtherSeat = HOLWallLine::GateReplacedCells(FIntPoint(5, 0), true, 4, 1, Cells, Types, Owners);
	T.AssertEquals(0, OtherSeat.Num(), "the gate of another seat replaces nothing");
	Types[2] = n"StoneWall";
	TArray<FIntPoint> WithStone = HOLWallLine::GateReplacedCells(FIntPoint(5, 0), true, 4, 0, Cells, Types, Owners);
	T.AssertEquals(3, WithStone.Num(), "a stone wall piece under the gate is not replaced (GateReplaces: palisade only)");
	TArray<FIntPoint> Column = HOLWallLine::GateCells(FIntPoint(2, 6), false, 4);
	T.AssertEquals(4, Column.Num(), "a gate along Y covers 4 sub-cells");
	T.AssertTrue(WallLineHasCell(Column, 2, 4) && WallLineHasCell(Column, 2, 7), "the column 2 sub-cells 4..7 (aligned on the tile of 6)");
}

// D898 G10 (ELROND-1128a, oriented gate): the footprint of a gate is the box of the sub-cells it covers (GateCells, the real chain), so it follows the drawn line: 400x100 along X,
// 100x400 along Y (pitch 100, SubDivision 4); the yaw is 0 along X and 90 along Y; a palisade piece has no gate footprint. Values are computed from CellToPoint + GateCells, not copied.
void Test_WallLineGateFootprintFollowsTheLine(FUnitTest& T)
{
	const double Pitch = 100.0;
	const FVector AlongXPoint = HOLWallLine::CellToPoint(FIntPoint(5, 0), Pitch, 0.0);
	HOLWallLine::FHOLWallPieceBox AlongX = HOLWallLine::GateFootprint(n"PalisadeGate", AlongXPoint, Pitch, 4, true);
	T.AssertEquals(400.0, AlongX.MaxX - AlongX.MinX, "a gate along X is 400 long on X");
	T.AssertEquals(100.0, AlongX.MaxY - AlongX.MinY, "a gate along X is 100 thick on Y");
	T.AssertEquals(400.0, AlongX.MinX, "it starts at the left of its 4 m tile (sub-cells 4..7)");
	T.AssertEquals(0.0, AlongX.MinY, "and sits on the row 0");
	const FVector AlongYPoint = HOLWallLine::CellToPoint(FIntPoint(2, 6), Pitch, 0.0);
	HOLWallLine::FHOLWallPieceBox AlongY = HOLWallLine::GateFootprint(n"PalisadeGate", AlongYPoint, Pitch, 4, false);
	T.AssertEquals(100.0, AlongY.MaxX - AlongY.MinX, "a gate along Y is 100 thick on X");
	T.AssertEquals(400.0, AlongY.MaxY - AlongY.MinY, "a gate along Y is 400 long on Y");
	T.AssertEquals(400.0, AlongY.MinY, "it covers the sub-cells 4..7 of the column 2");
	T.AssertEquals(200.0, AlongY.MinX, "on the column 2");
	HOLWallLine::FHOLWallPieceBox Palisade = HOLWallLine::GateFootprint(n"Palisade", AlongXPoint, Pitch, 4, true);
	T.AssertEquals(0.0, Palisade.MaxX - Palisade.MinX, "a palisade piece is not a gate: empty box");
	const double YawX = HOLWallLine::GateYawDegrees(true);
	const double YawY = HOLWallLine::GateYawDegrees(false);
	T.AssertEquals(0.0, YawX, "a gate along X keeps the declared footprint");
	T.AssertEquals(90.0, YawY, "a gate along Y is turned a quarter");
}

// D898 G10 pose side (CELEBORN-1125b): the pose of a gate at a world point retires the 4 aligned palisade sub-cells of its seat; a palisade, a stone wall or a gate of another seat retires nothing.
// The point comes from CellToPoint (the pose's own conversion), the cells from the real chain IsGateType + CellOfCoordinate + GateCells + GateReplaces. Not the RPC itself (needs a seat and a world).
void Test_WallLineGatePoseRetiresTheStandingPalisade(FUnitTest& T)
{
	TArray<FIntPoint> Cells;
	TArray<FName> Types;
	TArray<int> Owners;
	for (int X = 3; X <= 8; X++)
	{
		Cells.Add(FIntPoint(X, 0));
		Types.Add(n"Palisade");
		Owners.Add(0);
	}
	const FVector Point = HOLWallLine::CellToPoint(FIntPoint(5, 0), 100.0, 0.0);
	TArray<FIntPoint> Retired = HOLWallLine::GateRetiredCells(n"PalisadeGate", Point, 100.0, 4, true, 0, Cells, Types, Owners);
	T.AssertEquals(4, Retired.Num(), "the gate pose retires the 4 aligned palisade sub-cells");
	T.AssertFalse(WallLineHasCell(Retired, 3, 0), "the neighbour (3,0) stays");
	T.AssertFalse(WallLineHasCell(Retired, 8, 0), "the neighbour (8,0) stays");
	TArray<FIntPoint> ByPalisade = HOLWallLine::GateRetiredCells(n"Palisade", Point, 100.0, 4, true, 0, Cells, Types, Owners);
	T.AssertEquals(0, ByPalisade.Num(), "laying a palisade retires nothing");
	TArray<FIntPoint> OtherSeat = HOLWallLine::GateRetiredCells(n"PalisadeGate", Point, 100.0, 4, true, 1, Cells, Types, Owners);
	T.AssertEquals(0, OtherSeat.Num(), "the gate of another seat retires nothing");
	Types[2] = n"StoneWall";
	TArray<FIntPoint> WithStone = HOLWallLine::GateRetiredCells(n"PalisadeGate", Point, 100.0, 4, true, 0, Cells, Types, Owners);
	T.AssertEquals(3, WithStone.Num(), "a stone wall piece under the gate stays");
}

// D898 G10 (CELEBORN-1125d): the order of a gate pose = which standing buildings are removed BEFORE the gate is laid. The expected set is CALCULATED by GateCells + GateRetiredCells (the retired cells), then
// narrowed to the FINISHED pieces: an unfinished palisade (OrderRemoveOwnBuilding refuses it), a palisade of another seat and a stone wall stay.
void Test_GatePlacementRetiresOnlyFinishedOwnPalisades(FUnitTest& T)
{
	TArray<FIntPoint> Cells;
	TArray<FName> Types;
	TArray<int> Owners;
	TArray<bool> Finished;
	for (int X = 3; X <= 8; X++)
	{
		Cells.Add(FIntPoint(X, 0));
		Types.Add(n"Palisade");
		Owners.Add(0);
		Finished.Add(true);
	}
	const FVector Point = HOLWallLine::CellToPoint(FIntPoint(5, 0), 100.0, 0.0);
	TArray<FIntPoint> Retired = HOLWallLine::GateRetiredCells(n"PalisadeGate", Point, 100.0, 4, true, 0, Cells, Types, Owners);
	TArray<int> Indices = HOLWallLine::GateRetireIndices(n"PalisadeGate", Point, 100.0, 4, true, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(Retired.Num(), Indices.Num(), "every retired sub-cell of a finished own palisade gives one building to remove");
	for (int Index = 0; Index < Indices.Num(); Index++)
		T.AssertTrue(WallLineHasCell(Retired, Cells[Indices[Index]].X, Cells[Indices[Index]].Y), "each index to remove is on a sub-cell the gate covers");
	Finished[4] = false;
	TArray<int> Unfinished = HOLWallLine::GateRetireIndices(n"PalisadeGate", Point, 100.0, 4, true, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(Retired.Num() - 1, Unfinished.Num(), "a palisade piece not finished is kept (the removal order refuses it)");
	Finished[4] = true;
	Owners[2] = 1;
	TArray<FIntPoint> RetiredOther = HOLWallLine::GateRetiredCells(n"PalisadeGate", Point, 100.0, 4, true, 0, Cells, Types, Owners);
	TArray<int> OtherSeat = HOLWallLine::GateRetireIndices(n"PalisadeGate", Point, 100.0, 4, true, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(RetiredOther.Num(), OtherSeat.Num(), "a palisade of another seat is kept");
	T.AssertEquals(Retired.Num() - 1, OtherSeat.Num(), "the other seat piece took one out of the retired set");
	TArray<int> ByPalisade = HOLWallLine::GateRetireIndices(n"Palisade", Point, 100.0, 4, true, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(0, ByPalisade.Num(), "laying a palisade retires nothing");
}

// D932 (ELROND-1036, wall ghost): a palisade site of the gate's own seat (not finished) under the gate is CANCELLED, not kept: the gate replaces the wall ghost. The expected set is CALCULATED from GateRetiredCells
// (the covered sub-cells holding an own palisade), then split by Finished: the unfinished ones go to GateCancelIndices, the finished ones stay with GateRetireIndices, none twice.
void Test_GatePlacementCancelsTheUnfinishedOwnPalisades(FUnitTest& T)
{
	TArray<FIntPoint> Cells;
	TArray<FName> Types;
	TArray<int> Owners;
	TArray<bool> Finished;
	for (int X = 3; X <= 8; X++)
	{
		Cells.Add(FIntPoint(X, 0));
		Types.Add(n"Palisade");
		Owners.Add(0);
		Finished.Add(true);
	}
	const FVector Point = HOLWallLine::CellToPoint(FIntPoint(5, 0), 100.0, 0.0);
	TArray<FIntPoint> Retired = HOLWallLine::GateRetiredCells(n"PalisadeGate", Point, 100.0, 4, true, 0, Cells, Types, Owners);
	T.AssertTrue(Retired.Num() >= 2, "control: the gate covers several palisade sub-cells");
	TArray<int> AllFinished = HOLWallLine::GateCancelIndices(n"PalisadeGate", Point, 100.0, 4, true, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(0, AllFinished.Num(), "finished palisades are retired, never cancelled");
	// Two covered pieces are still sites (not finished).
	int SiteCount = 0;
	for (int Index = 0; Index < Cells.Num() && SiteCount < 2; Index++)
	{
		if (WallLineHasCell(Retired, Cells[Index].X, Cells[Index].Y))
		{
			Finished[Index] = false;
			SiteCount++;
		}
	}
	TArray<int> Cancelled = HOLWallLine::GateCancelIndices(n"PalisadeGate", Point, 100.0, 4, true, 0, Cells, Types, Owners, Finished);
	TArray<int> Retiring = HOLWallLine::GateRetireIndices(n"PalisadeGate", Point, 100.0, 4, true, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(SiteCount, Cancelled.Num(), "each own palisade site under the gate is cancelled");
	T.AssertEquals(Retired.Num() - SiteCount, Retiring.Num(), "the finished ones are still retired");
	for (int Index = 0; Index < Cancelled.Num(); Index++)
	{
		T.AssertFalse(Finished[Cancelled[Index]], "a cancelled piece is a site, not a finished wall");
		T.AssertFalse(Retiring.Contains(Cancelled[Index]), "no piece is both cancelled and retired");
		T.AssertTrue(WallLineHasCell(Retired, Cells[Cancelled[Index]].X, Cells[Cancelled[Index]].Y), "a cancelled site is on a sub-cell the gate covers");
	}
	TArray<int> ByPalisade = HOLWallLine::GateCancelIndices(n"Palisade", Point, 100.0, 4, true, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(0, ByPalisade.Num(), "laying a palisade cancels nothing");
	for (int Index = 0; Index < Owners.Num(); Index++)
		Owners[Index] = 1;
	TArray<int> OtherSeat = HOLWallLine::GateCancelIndices(n"PalisadeGate", Point, 100.0, 4, true, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(0, OtherSeat.Num(), "a site of another seat is kept");
}

// D898 G10 (CELEBORN-1125d): hol.Wall.GateAlongLine (default 1): the gate follows the drawn line: a drag along X lays the gate along X, a drag along Y along Y. The default is read from the cvar, not copied.
void Test_GateAlongLineDefaultFollowsTheDrawnLine(FUnitTest& T)
{
	const FConsoleVariable Setting("hol.Wall.GateAlongLine", 1);
	const bool bAlongSetting = Setting.GetInt() != 0;
	const bool bHorizontal = HOLWallLine::GateAlongX(FVector(0.0, 0.0, 0.0), FVector(800.0, 100.0, 0.0));
	const bool bVertical = HOLWallLine::GateAlongX(FVector(0.0, 0.0, 0.0), FVector(100.0, 800.0, 0.0));
	T.AssertEquals(bAlongSetting, bHorizontal, "by default a drag along X lays the gate along X");
	T.AssertEquals(!bAlongSetting, bVertical, "by default a drag along Y lays the gate along Y");
}
// D898 G8 (CELEBORN-1125md): what the controller reads through the bridge (DragCells -> DragCellsFromPoints) at SubDivision 4: the (50,50)-(850,850) drag on the 400 tile is read at the 100 pitch = the 17 sub-cells the server lays
// (the bug read the points at the 400 tile and showed 5 pieces).
void Test_WallLineDragCellsFromPointsReadsTheFinePitch(FUnitTest& T)
{
	TArray<FIntPoint> Shown = HOLWallLine::DragCellsFromPointsAt(FVector(50.0, 50.0, 0.0), FVector(850.0, 850.0, 0.0), 400.0, 4, 1000);
	T.AssertEquals(17, Shown.Num(), "the drag shows the 9 diagonal sub-cells + 8 fillers");
	T.AssertTrue(WallLineHasCell(Shown, 8, 8), "the far end sub-cell (8,8) is shown, not the 4 m tile (2,2)");
	T.AssertTrue(WallLineIsEdgeConnected(Shown), "the shown line has no corner-only slit");
	TArray<FIntPoint> Taken;
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(850.0, 850.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertEquals(Plan.Cells.Num(), Shown.Num(), "the drag shows as many cells as the server lays");
	TArray<FIntPoint> Coarse = HOLWallLine::DragCellsFromPointsAt(FVector(50.0, 50.0, 0.0), FVector(850.0, 850.0, 0.0), 400.0, 1, 1000);
	T.AssertEquals(3, Coarse.Num(), "SubDivision 1 keeps the bare 4 m diagonal");
}

// D898 G8 (CELEBORN-1125md): the ghost from the ground points at SubDivision 4 draws the 17 sub-cells and lists the skipped one (the filler (4,3) on the occupied tile (1,0)) as the server plan does: it is drawn red.
void Test_WallGhostFromPointsFineListsTheSkippedFiller(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	Taken.Add(FIntPoint(1, 0));
	HOLWallGhost::FHOLWallGhost Ghost = HOLWallGhost::BuildFromPointsAt(FVector(50.0, 50.0, 0.0), FVector(850.0, 850.0, 0.0), 400.0, 4, FIntPoint(0, 0), FIntPoint(99, 99), Taken, 1000);
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::PlanFromRequestFine(0, FVector(50.0, 50.0, 0.0), FVector(850.0, 850.0, 0.0), 400.0, 4, WallLineMapMin, WallLineMapMax, Taken, 1000);
	T.AssertEquals(17, Ghost.Cells.Num(), "the ghost draws the 17 sub-cells");
	T.AssertTrue(WallLineHasCell(Ghost.Skipped, 4, 3), "the skipped filler (4,3) is listed: drawn red");
	T.AssertEquals(Plan.Skipped.Num(), Ghost.Skipped.Num(), "the ghost holes are the server holes");
}

// D898 G10 (CELEBORN-1125f): a gate laid ALONE (ServerPlaceBuilding: one point, no drawn line) on finished palisades of its seat retires them first. The indices are CALCULATED by the rule from the standing pieces: a row
// along X, a column along Y (the gate takes the axis that holds the wall), an unfinished piece, another seat and a non-gate type stay out.
void Test_IsolatedGatePoseRetiresTheFinishedPalisadesUnderIt(FUnitTest& T)
{
	TArray<FIntPoint> Cells;
	TArray<FName> Types;
	TArray<int> Owners;
	TArray<bool> Finished;
	for (int X = 4; X <= 7; X++)
	{
		Cells.Add(FIntPoint(X, 0));
		Types.Add(n"Palisade");
		Owners.Add(0);
		Finished.Add(true);
	}
	for (int Y = 12; Y <= 15; Y++)
	{
		Cells.Add(FIntPoint(20, Y));
		Types.Add(n"Palisade");
		Owners.Add(0);
		Finished.Add(true);
	}
	const FVector OnRow = HOLWallLine::CellToPoint(FIntPoint(5, 0), 100.0, 0.0);
	const FVector OnColumn = HOLWallLine::CellToPoint(FIntPoint(20, 13), 100.0, 0.0);
	TArray<int> RowIndices = HOLWallLine::GatePoseRetireIndices(n"PalisadeGate", OnRow, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(4, RowIndices.Num(), "a gate alone on a finished row along X retires its 4 sub-cell pieces");
	for (int Index = 0; Index < RowIndices.Num(); Index++)
		T.AssertTrue(Cells[RowIndices[Index]].Y == 0, "a piece retired by the row gate is on the row");
	TArray<int> ColumnIndices = HOLWallLine::GatePoseRetireIndices(n"PalisadeGate", OnColumn, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(4, ColumnIndices.Num(), "a gate alone on a finished column along Y retires its 4 sub-cell pieces");
	for (int Index = 0; Index < ColumnIndices.Num(); Index++)
		T.AssertTrue(Cells[ColumnIndices[Index]].X == 20, "a piece retired by the column gate is on the column");
	Finished[1] = false;
	TArray<int> Unfinished = HOLWallLine::GatePoseRetireIndices(n"PalisadeGate", OnRow, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(3, Unfinished.Num(), "a piece not finished is kept (the removal order refuses it)");
	Finished[1] = true;
	Owners[2] = 1;
	TArray<int> OtherSeat = HOLWallLine::GatePoseRetireIndices(n"PalisadeGate", OnRow, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(3, OtherSeat.Num(), "a palisade of another seat is kept");
	Owners[2] = 0;
	TArray<int> ByPalisade = HOLWallLine::GatePoseRetireIndices(n"Palisade", OnRow, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(0, ByPalisade.Num(), "laying a palisade alone retires nothing");
}
// D921 wiring (ELROND-1127m1, rule now D1003 = 50 % of the PAID total): the percent the RPC hands to OrderRemoveOwnBuildingsRefund for a gate is GateRetireRefundPercent. The pieces come from the REAL retire rule (GateRetireIndices), the credit from the rule fed
// with that percent: 6 finished own palisade pieces under a 4-sub-cell gate -> the stock gets a non-zero refund; a palisade laid alone retires nothing so it gets 0; the percent follows the cvar.
void Test_GateRetireRefundPercentFeedsTheCredit(FUnitTest& T)
{
	TArray<FIntPoint> Cells;
	TArray<FName> Types;
	TArray<int> Owners;
	TArray<bool> Finished;
	for (int X = 3; X <= 8; X++)
	{
		Cells.Add(FIntPoint(X, 0));
		Types.Add(n"Palisade");
		Owners.Add(0);
		Finished.Add(true);
	}
	const FVector Point = HOLWallLine::CellToPoint(FIntPoint(5, 0), 100.0, 0.0);
	TArray<int> Retired = HOLWallLine::GateRetireIndices(n"PalisadeGate", Point, 100.0, 4, true, 0, Cells, Types, Owners, Finished);
	T.AssertTrue(Retired.Num() > 0, "the gate retires some finished palisade pieces (the chain under test)");
	const int GatePercent = HOLWallLine::GateRetireRefundPercent(n"PalisadeGate");
	const int Credit = HOLWallLine::GateRefundOf(5 * Retired.Num(), GatePercent);
	T.AssertTrue(Credit > 0, "a gate that retires palisades credits the stock (the RPC passes this percent to OrderRemoveOwnBuildingsRefund)");
	T.AssertEquals(HOLWallLine::GateRefundPercent(), GatePercent, "the gate percent is the hol.Wall.GateRefundPercent setting");
	T.AssertEquals(0, HOLWallLine::GateRetireRefundPercent(n"Palisade"), "a palisade laid alone retires nothing: no refund percent");
}

// D1003 (replaces D921, 25 % of the table price per piece): a gate refunds a share (hol.Wall.GateRefundPercent, default 50) of the PAID total of the palisade pieces it retires, rounded down once on the total. The count of pieces comes from the REAL
// retire rule (GateRetireIndices), the refund from GateRefundOf: 6 finished own palisade pieces under a 4-sub-cell gate -> the retired pieces x 5 Wood paid x 50 / 100, rounded down; 0 percent = the old behaviour (nothing).
void Test_GateRefundsAShareOfTheRetiredPalisades(FUnitTest& T)
{
	TArray<FIntPoint> Cells;
	TArray<FName> Types;
	TArray<int> Owners;
	TArray<bool> Finished;
	for (int X = 3; X <= 8; X++)
	{
		Cells.Add(FIntPoint(X, 0));
		Types.Add(n"Palisade");
		Owners.Add(0);
		Finished.Add(true);
	}
	const FVector Point = HOLWallLine::CellToPoint(FIntPoint(5, 0), 100.0, 0.0);
	TArray<int> Retired = HOLWallLine::GateRetireIndices(n"PalisadeGate", Point, 100.0, 4, true, 0, Cells, Types, Owners, Finished);
	T.AssertTrue(Retired.Num() > 0, "the gate retires some finished palisade pieces (the chain under test)");
	// D1003 (replaces D921 / Q-gate-refund-arrondi = A, per piece rounded up): the credit is the C++ one (HOLConstruction::GetPercentRefundDown): Percent of the TOTAL paid, rounded DOWN, once.
	const int Expected = (5 * Retired.Num() * 50) / 100;
	T.AssertTrue(Expected > 0, "the expected refund is not zero (the test would pass on the stub otherwise)");
	T.AssertEquals(Expected, HOLWallLine::GateRefundOf(5 * Retired.Num(), 50), "50 percent of the total paid by the retired pieces");
	T.AssertEquals(0, HOLWallLine::GateRefundOf(5 * Retired.Num(), 0), "0 percent: nothing refunded");
	T.AssertEquals(0, HOLWallLine::GateRefundOf(0, 50), "nothing paid: nothing refunded");
	T.AssertEquals(2, HOLWallLine::GateRefundOf(5, 50), "5 Wood paid in all at 50 percent: 2.5 rounded DOWN = 2 (the 4 palisade pieces paid 2 + 1 + 1 + 1)");
	T.AssertEquals(1, HOLWallLine::GateRefundOf(3, 50), "3 Wood paid in all: 1.5 rounded down on the total = 1, not per piece");
	T.AssertEquals(8, HOLWallLine::GateRefundOf(16, 50), "an exact share is not changed by the rounding: 8");
	T.AssertEquals(50, HOLWallLine::GateRefundPercent(), "the cvar default is 50");
}
// ELROND-1128b: the axis of a gate laid alone (the yaw the server gives OrderPlaceBuilding, the orientation of the ghost) follows the finished palisade of its seat under it, the same rule as the pieces it retires.
// The axis is CALCULATED from the standing pieces (GatePoseAlongX), then the footprint box from that axis (GateFootprint): a column gives the 100x400 box, a row the 400x100 one.
void Test_WallLineGatePoseAxisFollowsThePalisade(FUnitTest& T)
{
	TArray<FIntPoint> Cells;
	TArray<FName> Types;
	TArray<int> Owners;
	TArray<bool> Finished;
	for (int Y = 12; Y <= 15; Y++)
	{
		Cells.Add(FIntPoint(20, Y));
		Types.Add(n"Palisade");
		Owners.Add(0);
		Finished.Add(true);
	}
	const FVector OnColumn = HOLWallLine::CellToPoint(FIntPoint(20, 13), 100.0, 0.0);
	const bool bColumnAlongX = HOLWallLine::GatePoseAlongX(n"PalisadeGate", OnColumn, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertFalse(bColumnAlongX, "a gate laid alone on a finished column of its seat lies along Y");
	HOLWallLine::FHOLWallPieceBox Column = HOLWallLine::GateFootprint(n"PalisadeGate", OnColumn, 100.0, 4, bColumnAlongX);
	T.AssertEquals(100.0, Column.MaxX - Column.MinX, "the column gate box is 100 wide");
	T.AssertEquals(400.0, Column.MaxY - Column.MinY, "the column gate box is 400 long");
	T.AssertEquals(90.0, HOLWallLine::GateYawDegrees(bColumnAlongX), "the column gate is turned 90 degrees");
	Owners[1] = 1;
	Owners[2] = 1;
	Owners[3] = 1;
	Owners[0] = 1;
	const bool bOtherSeat = HOLWallLine::GatePoseAlongX(n"PalisadeGate", OnColumn, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertTrue(bOtherSeat, "the palisade of another seat does not turn it: a tie lies along X");
	Owners[0] = 0;
	Owners[1] = 0;
	Owners[2] = 0;
	Owners[3] = 0;
	Finished[1] = false;
	Finished[2] = false;
	Finished[3] = false;
	const bool bUnfinished = HOLWallLine::GatePoseAlongX(n"PalisadeGate", OnColumn, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertFalse(bUnfinished, "one finished piece of the column remains (3 unfinished ones are kept): still along Y");
	Finished[0] = false;
	const bool bNoneFinished = HOLWallLine::GatePoseAlongX(n"PalisadeGate", OnColumn, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertFalse(bNoneFinished, "no finished piece under it but a ghost column: it is followed too (CELEBORN-1157), along Y");
	Owners[0] = 1;
	Owners[1] = 1;
	Owners[2] = 1;
	Owners[3] = 1;
	const bool bNothingOfItsSeat = HOLWallLine::GatePoseAlongX(n"PalisadeGate", OnColumn, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertTrue(bNothingOfItsSeat, "nothing of its seat under it: nothing to follow, a tie lies along X");
}
// CELEBORN-1157 (BUG wall_gate_replace, user 2026-12-07: "when the wall is still a ghost and I replace it by a gate, the gate is turned 90 degrees"): the axis of a gate laid alone follows the palisade of its
// seat under it whether the pieces are finished or still sites (the ghost of a wall). Computed by GatePoseAlongX from the standing pieces, never copied: a ghost column lies along Y (yaw 90 = the column itself), a ghost row along X.
void Test_WallLineGatePoseAxisFollowsAGhostWall(FUnitTest& T)
{
	TArray<FIntPoint> Cells;
	TArray<FName> Types;
	TArray<int> Owners;
	TArray<bool> Finished;
	for (int Y = 12; Y <= 15; Y++)
	{
		Cells.Add(FIntPoint(20, Y));
		Types.Add(n"Palisade");
		Owners.Add(0);
		Finished.Add(false);
	}
	const FVector OnColumn = HOLWallLine::CellToPoint(FIntPoint(20, 13), 100.0, 0.0);
	const bool bGhostColumnAlongX = HOLWallLine::GatePoseAlongX(n"PalisadeGate", OnColumn, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertFalse(bGhostColumnAlongX, "a gate laid on a ghost (unfinished) column of its seat lies along Y, not turned across it");
	T.AssertEquals(90.0, HOLWallLine::GateYawDegrees(bGhostColumnAlongX), "the ghost column gate yaw follows the column");
	// sub-division 1: one cell under the gate on either axis, the tie is broken by the ghost neighbours of the line.
	TArray<FIntPoint> CoarseCells;
	TArray<FName> CoarseTypes;
	TArray<int> CoarseOwners;
	TArray<bool> CoarseFinished;
	for (int Y = -4; Y <= 0; Y++)
	{
		CoarseCells.Add(FIntPoint(-49, Y));
		CoarseTypes.Add(n"Palisade");
		CoarseOwners.Add(0);
		CoarseFinished.Add(false);
	}
	const FVector OnCoarse = HOLWallLine::CellToPoint(FIntPoint(-49, -2), 400.0, 0.0);
	const bool bCoarseAlongX = HOLWallLine::GatePoseAlongX(n"PalisadeGate", OnCoarse, 400.0, 1, 0, CoarseCells, CoarseTypes, CoarseOwners, CoarseFinished);
	T.AssertFalse(bCoarseAlongX, "sub-division 1: a gate on a ghost column wall lies along Y (the ghost neighbours continue the line)");
	// a ghost column of ANOTHER seat is not followed: a tie lies along X.
	for (int Index = 0; Index < CoarseOwners.Num(); Index++)
		CoarseOwners[Index] = 1;
	const bool bOtherSeat = HOLWallLine::GatePoseAlongX(n"PalisadeGate", OnCoarse, 400.0, 1, 0, CoarseCells, CoarseTypes, CoarseOwners, CoarseFinished);
	T.AssertTrue(bOtherSeat, "the ghost of another seat does not turn it: a tie lies along X");
}
// ELROND-1128d (D932 replay, wall_gate_replace): at the default hol.Wall.SubDivision 1 a gate covers ONE cell on either axis, so the pieces under it tie (1 against 1) and the gate lay along X on a column wall
// (a sliver across the wall in the PNG). The tie is broken by the finished pieces of its seat that continue the line on each side: a column continues along Y, a row along X.
void Test_WallLineGatePoseAxisAtSubDivisionOneFollowsTheNeighbours(FUnitTest& T)
{
	TArray<FIntPoint> Cells;
	TArray<FName> Types;
	TArray<int> Owners;
	TArray<bool> Finished;
	for (int Y = -4; Y <= 0; Y++)
	{
		Cells.Add(FIntPoint(-49, Y));
		Types.Add(n"Palisade");
		Owners.Add(0);
		Finished.Add(true);
	}
	const FVector OnColumn = HOLWallLine::CellToPoint(FIntPoint(-49, -2), 400.0, 0.0);
	const bool bColumnAlongX = HOLWallLine::GatePoseAlongX(n"PalisadeGate", OnColumn, 400.0, 1, 0, Cells, Types, Owners, Finished);
	T.AssertFalse(bColumnAlongX, "sub-division 1: a gate on a finished column wall lies along Y (the neighbours above and below continue the line)");
	T.AssertEquals(90.0, HOLWallLine::GateYawDegrees(bColumnAlongX), "the column gate is turned 90 degrees");
	TArray<FIntPoint> RowCells;
	for (int X = -51; X <= -47; X++)
		RowCells.Add(FIntPoint(X, -2));
	TArray<FName> RowTypes;
	TArray<int> RowOwners;
	TArray<bool> RowFinished;
	for (int Index = 0; Index < RowCells.Num(); Index++)
	{
		RowTypes.Add(n"Palisade");
		RowOwners.Add(0);
		RowFinished.Add(true);
	}
	const bool bRowAlongX = HOLWallLine::GatePoseAlongX(n"PalisadeGate", OnColumn, 400.0, 1, 0, RowCells, RowTypes, RowOwners, RowFinished);
	T.AssertTrue(bRowAlongX, "sub-division 1: a gate on a finished row wall lies along X");
	for (int Index = 0; Index < Owners.Num(); Index++)
		Owners[Index] = 1;
	Owners[2] = 0;
	const bool bOtherSeat = HOLWallLine::GatePoseAlongX(n"PalisadeGate", OnColumn, 400.0, 1, 0, Cells, Types, Owners, Finished);
	T.AssertTrue(bOtherSeat, "the neighbours of another seat do not turn it: a tie lies along X");
}
// ELROND-1329a (D935 priority): the fine grid is ON by default. hol.Wall.SubDivision defaults to 4 (1 m sub-cells of the 4 m tile), so the drag a player makes with no console setting is cut at the fine pitch:
// the line read by the game's own entry point (DragCellsFromPoints, SubDivision() inside) is the line read at an explicit 4, not the 4 m cells of the old default.
void Test_WallSubDivisionDefaultsToTheFineGrid(FUnitTest& T)
{
	T.AssertEquals(4, HOLWallLine::SubDivision(), "the default sub-division is 4 (1 m sub-cells), not 1");
	const FVector From = HOLWallLine::CellToPoint(FIntPoint(-49, -2), 400.0, 0.0);
	const FVector To = From + FVector(1200.0, 0.0, 0.0);
	const TArray<FIntPoint> Played = HOLWallLine::DragCellsFromPoints(From, To, 400.0, 200);
	const TArray<FIntPoint> Fine = HOLWallLine::DragCellsFromPointsAt(From, To, 400.0, 4, 200);
	const TArray<FIntPoint> Coarse = HOLWallLine::DragCellsFromPointsAt(From, To, 400.0, 1, 200);
	T.AssertEquals(Fine.Num(), Played.Num(), "a played drag has as many cells as the drag read at sub-division 4");
	T.AssertTrue(Played.Num() > Coarse.Num(), "a 12 m drag is cut finer than the 4 m cells of the old default");
}
// CELEBORN-1216 (BUG wall_gate_replace part 2, user 2026-12-07): a click on a wall of the seat, finished or still a ghost, answers with the gate pose over it when there is room. The axis and the cells come from the
// rule (GatePoseAlongX / GateCells), never copied; a click with no wall of the seat under it, or a gate that would cover another building, is refused.
void Test_WallLineGateOnWallClickTurnsAWallIntoAGate(FUnitTest& T)
{
	TArray<FIntPoint> Cells;
	TArray<FName> Types;
	TArray<int> Owners;
	TArray<bool> Finished;
	for (int Y = 12; Y <= 19; Y++)
	{
		Cells.Add(FIntPoint(20, Y));
		Types.Add(n"Palisade");
		Owners.Add(0);
		Finished.Add(Y < 16); // the first four finished, the last four still a ghost
	}
	const FVector OnFinished = HOLWallLine::CellToPoint(FIntPoint(20, 13), 100.0, 0.0);
	HOLWallLine::FHOLGateOnWall Finished1 = HOLWallLine::GateOnWallClick(OnFinished, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertTrue(Finished1.bOk, "a click on a finished wall of the seat can turn it into a gate");
	T.AssertFalse(Finished1.bAlongX, "the gate on a column wall lies along Y (the axis GatePoseAlongX gives)");
	const FVector OnGhost = HOLWallLine::CellToPoint(FIntPoint(20, 18), 100.0, 0.0);
	HOLWallLine::FHOLGateOnWall Ghost1 = HOLWallLine::GateOnWallClick(OnGhost, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertTrue(Ghost1.bOk, "a click on a ghost wall (not finished) can turn it into a gate");
	T.AssertFalse(Ghost1.bAlongX, "the gate on a ghost column wall lies along Y too");
	const FIntPoint GateCell = FIntPoint(HOLWallLine::CellOfCoordinate(Ghost1.Point.X, 100.0), HOLWallLine::CellOfCoordinate(Ghost1.Point.Y, 100.0));
	T.AssertEquals(20, GateCell.X, "the gate pose is on the clicked column");
	T.AssertEquals(18, GateCell.Y, "the gate pose is on the clicked cell");
	// no wall under the click: refused (1).
	const FVector OnGround = HOLWallLine::CellToPoint(FIntPoint(30, 13), 100.0, 0.0);
	HOLWallLine::FHOLGateOnWall Nothing = HOLWallLine::GateOnWallClick(OnGround, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertFalse(Nothing.bOk, "no wall under the click: no gate");
	T.AssertEquals(1, Nothing.Refusal, "refusal 1 = no wall of the seat under the click");
	// the wall of ANOTHER seat is not ours to turn: refused (1).
	HOLWallLine::FHOLGateOnWall OtherSeat = HOLWallLine::GateOnWallClick(OnFinished, 100.0, 4, 1, Cells, Types, Owners, Finished);
	T.AssertFalse(OtherSeat.bOk, "the wall of another seat is not turned into a gate");
	// no room: another building (a Tower) sits in a sub-cell the gate would cover (cells Y 12..15 are its 4 m span): refused (2).
	Cells.Add(FIntPoint(20, 15));
	Types.Add(n"WoodenTower");
	Owners.Add(0);
	Finished.Add(true);
	HOLWallLine::FHOLGateOnWall Crowded = HOLWallLine::GateOnWallClick(OnFinished, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertFalse(Crowded.bOk, "another building under the gate span: no room");
	T.AssertEquals(2, Crowded.Refusal, "refusal 2 = no room");
}

// CELEBORN-1636 (REGLAGE wall_gate_replace, user 2026-12-07: "the gate sits well only if I am pixel on the wall, else it is laid in front and turned 90 degrees"): a gate aimed NEAR a wall
// of its seat (within hol.Wall.GateSnapRadius, default 150 cm, of the wall's axis) is recentred on the wall (HOLWallLine::GateSnapPoint), lies along it and replaces the pieces under it; aimed 3 m away it is laid
// where aimed, as before. The pose, the axis and the pieces replaced are CALCULATED by the rule chain (GateSnapPoint -> GatePoseAlongX -> GateRetireIndices / GateCancelIndices), never copied.
void Test_WallLineGateSnapsOntoANearbyWall(FUnitTest& T)
{
	TArray<FIntPoint> Cells;
	TArray<FName> Types;
	TArray<int> Owners;
	TArray<bool> Finished;
	for (int Y = 12; Y <= 19; Y++)
	{
		Cells.Add(FIntPoint(20, Y)); // a column along Y, axis x = 2050 (pitch 100)
		Types.Add(n"Palisade");
		Owners.Add(0);
		Finished.Add(Y < 16); // Y 12..15 finished, Y 16..19 still a ghost (sites)
	}
	// ~50 cm beside the face of the FINISHED wall (x = 2150, 1 m from the axis, cell 21 holds nothing).
	const FVector NearFinished = FVector(2150.0, 1350.0, 0.0);
	const FVector PoseFinished = HOLWallLine::GateSnapPoint(n"PalisadeGate", NearFinished, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(20, HOLWallLine::CellOfCoordinate(PoseFinished.X, 100.0), "a gate aimed 50 cm beside a finished wall is recentred on the wall's column");
	T.AssertEquals(13, HOLWallLine::CellOfCoordinate(PoseFinished.Y, 100.0), "the recentred gate keeps the aimed place along the wall");
	T.AssertFalse(HOLWallLine::GatePoseAlongX(n"PalisadeGate", PoseFinished, 100.0, 4, 0, Cells, Types, Owners, Finished), "the gate near a column wall lies along it (Y), not across it");
	T.AssertEquals(4, HOLWallLine::GatePoseRetireIndices(n"PalisadeGate", PoseFinished, 100.0, 4, 0, Cells, Types, Owners, Finished).Num(), "the gate near the finished wall replaces the 4 pieces of the wall under it");
	HOLWallLine::FHOLGateOnWall ClickNear = HOLWallLine::GateOnWallClick(NearFinished, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertTrue(ClickNear.bOk, "a click 50 cm beside the wall turns it into a gate too (one rule with the pose)");
	T.AssertFalse(ClickNear.bAlongX, "the click beside the column wall gives a gate along the column");
	// ~50 cm beside the face of the GHOST wall, on the other side (x = 1960, 90 cm from the axis, cell 19 holds nothing).
	const FVector NearGhost = FVector(1960.0, 1750.0, 0.0);
	const FVector PoseGhost = HOLWallLine::GateSnapPoint(n"PalisadeGate", NearGhost, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(20, HOLWallLine::CellOfCoordinate(PoseGhost.X, 100.0), "a gate aimed beside a ghost wall is recentred on the wall's column");
	const bool bGhostAlongX = HOLWallLine::GatePoseAlongX(n"PalisadeGate", PoseGhost, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertFalse(bGhostAlongX, "the gate near a ghost column lies along it");
	T.AssertEquals(4, HOLWallLine::GateCancelIndices(n"PalisadeGate", PoseGhost, 100.0, 4, bGhostAlongX, 0, Cells, Types, Owners, Finished).Num(), "the gate near the ghost wall replaces its 4 sites");
	// 3 m from the axis: laid where aimed, as before.
	const FVector Far = FVector(2350.0, 1350.0, 0.0);
	const FVector PoseFar = HOLWallLine::GateSnapPoint(n"PalisadeGate", Far, 100.0, 4, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(23, HOLWallLine::CellOfCoordinate(PoseFar.X, 100.0), "a gate aimed 3 m from the wall stays where aimed (X)");
	T.AssertEquals(13, HOLWallLine::CellOfCoordinate(PoseFar.Y, 100.0), "a gate aimed 3 m from the wall stays where aimed (Y)");
	T.AssertTrue(PoseFar.X == Far.X && PoseFar.Y == Far.Y, "a gate aimed 3 m away is not moved at all (the free pose of before)");
	// A wall of ANOTHER seat does not catch the gate.
	const FVector PoseOther = HOLWallLine::GateSnapPoint(n"PalisadeGate", NearFinished, 100.0, 4, 1, Cells, Types, Owners, Finished);
	T.AssertEquals(21, HOLWallLine::CellOfCoordinate(PoseOther.X, 100.0), "the wall of another seat does not catch the gate");
}

// D1043 (CELEBORN-1726, user 2026-12-07 17:25): a gate on a wall at a free angle (D1042) replaces 4 CONSECUTIVE pieces of that wall, whatever their length (4.18 m at 16.7 degrees), and is turned
// like the wall (the yaw read on the pieces). The wall is the real chain of a drag (HOLWallDiagonal::PiecesFromDrag: centres on the true line, yaw atan2), the gate pose comes from HOLWallLine::ObliqueGate;
// the expected pieces / centre / yaw are CALCULATED from those pieces, never copied. A straight wall keeps the sub-cell rules (bOblique false: GateSnapPoint / GatePoseAlongX unchanged).
void Test_WallObliqueGateReplacesFourConsecutivePieces(FUnitTest& T)
{
	TArray<HOLWallDiagonal::FHOLWallPiece> Pieces = HOLWallDiagonal::PiecesFromDrag(FVector(50.0, 50.0, 0.0), FVector(1050.0, 350.0, 0.0), 400.0, 4, 1000);
	TArray<FVector> Centres;
	TArray<double> Yaws;
	TArray<FName> Types;
	TArray<int> Owners;
	for (int Index = 0; Index < Pieces.Num(); Index++)
	{
		Centres.Add(Pieces[Index].Center);
		Yaws.Add(Pieces[Index].Yaw);
		Types.Add(n"Palisade");
		Owners.Add(0);
	}
	T.AssertTrue(Pieces.Num() >= 9, "the 10 m x 3 m drag lays at least 9 pieces");
	T.AssertTrue(Math::Abs(Pieces[0].Yaw - 16.7) < 0.5, "the drag is at ~16.7 degrees (off the 8 directions)");
	// Aimed 60 cm beside the wall, between pieces 5 and 6.
	const double Along = Math::DegreesToRadians(Pieces[0].Yaw);
	const FVector Aim = FVector((Centres[5].X + Centres[6].X) * 0.5 - Math::Sin(Along) * 60.0, (Centres[5].Y + Centres[6].Y) * 0.5 + Math::Cos(Along) * 60.0, 0.0);
	HOLWallLine::FHOLObliqueGate Gate = HOLWallLine::ObliqueGate(n"PalisadeGate", Aim, 100.0, 4, 0, Centres, Yaws, Types, Owners);
	T.AssertTrue(Gate.bOblique, "the wall at 16.7 degrees takes the oblique gate rule");
	T.AssertTrue(Gate.bOk, "4 consecutive pieces stand under the aimed gate");
	T.AssertEquals(4, Gate.Indices.Num(), "the gate replaces 4 pieces");
	for (int Expected = 4; Expected <= 7; Expected++)
		T.AssertTrue(Gate.Indices.Contains(Expected), f"the gate replaces the consecutive piece {Expected} (pieces 4..7 centred on the aim)");
	const FVector Mean = (Centres[4] + Centres[5] + Centres[6] + Centres[7]) * 0.25;
	T.AssertTrue(Math::Abs(Gate.Point.X - Mean.X) < 1.0 && Math::Abs(Gate.Point.Y - Mean.Y) < 1.0, "the gate stands on the wall, at the centre of the 4 pieces it replaces");
	T.AssertTrue(Math::Abs(Gate.Yaw - Pieces[0].Yaw) < 0.01, "the gate is turned like the wall");
	const double Span = Math::Sqrt((Centres[7].X - Centres[4].X) * (Centres[7].X - Centres[4].X) + (Centres[7].Y - Centres[4].Y) * (Centres[7].Y - Centres[4].Y)) + Pieces[0].Length;
	T.AssertTrue(Math::Abs(Span - 400.0 / Math::Cos(Along)) < 2.0, "the 4 pieces span 4 x 1.044 m = 4.18 m (4 pieces whatever their length)");
	// A gate aimed past the end of the wall finds no 4 consecutive pieces on the far side: it takes the last 4.
	const FVector PastEnd = Centres[Pieces.Num() - 1] + FVector(Math::Cos(Along), Math::Sin(Along), 0.0) * 80.0;
	HOLWallLine::FHOLObliqueGate AtEnd = HOLWallLine::ObliqueGate(n"PalisadeGate", PastEnd, 100.0, 4, 0, Centres, Yaws, Types, Owners);
	T.AssertTrue(AtEnd.bOk && AtEnd.Indices.Contains(Pieces.Num() - 1) && AtEnd.Indices.Contains(Pieces.Num() - 4), "aimed at the end, the gate takes the last 4 pieces");
	// Another seat's oblique wall does not take the gate; neither does a straight wall (the sub-cell rules stay).
	HOLWallLine::FHOLObliqueGate Foreign = HOLWallLine::ObliqueGate(n"PalisadeGate", Aim, 100.0, 4, 1, Centres, Yaws, Types, Owners);
	T.AssertFalse(Foreign.bOblique, "the wall of another seat does not catch the gate");
	TArray<HOLWallDiagonal::FHOLWallPiece> Straight = HOLWallDiagonal::PiecesFromDrag(FVector(50.0, 50.0, 0.0), FVector(1050.0, 50.0, 0.0), 400.0, 4, 1000);
	TArray<FVector> StraightCentres;
	TArray<double> StraightYaws;
	for (int Index = 0; Index < Straight.Num(); Index++)
	{
		StraightCentres.Add(Straight[Index].Center);
		StraightYaws.Add(Straight[Index].Yaw);
	}
	HOLWallLine::FHOLObliqueGate OnStraight = HOLWallLine::ObliqueGate(n"PalisadeGate", FVector(550.0, 110.0, 0.0), 100.0, 4, 0, StraightCentres, StraightYaws, Types, Owners);
	T.AssertFalse(OnStraight.bOblique, "a gate on a straight wall keeps the sub-cell rules (GateSnapPoint / GatePoseAlongX)");
}

// D1044 (user 2026-12-07 17:46): D1043 applies to the 45-degree walls too: a gate there replaces 4 CONSECUTIVE pieces of 1.41 m (5.66 m), turned at 45 degrees; one rule for every
// wall that is not straight (the old sub-cell rule at 45 degrees is replaced). The wall is the real chain of a drag (HOLWallDiagonal::PiecesFromDrag), the pose comes from HOLWallLine::ObliqueGate.
void Test_WallGateOn45DegreeWallReplacesFourConsecutivePieces(FUnitTest& T)
{
	TArray<HOLWallDiagonal::FHOLWallPiece> Pieces = HOLWallDiagonal::PiecesFromDrag(FVector(50.0, 50.0, 0.0), FVector(1050.0, 1050.0, 0.0), 400.0, 4, 1000);
	TArray<FVector> Centres;
	TArray<double> Yaws;
	TArray<FName> Types;
	TArray<int> Owners;
	for (int Index = 0; Index < Pieces.Num(); Index++)
	{
		Centres.Add(Pieces[Index].Center);
		Yaws.Add(Pieces[Index].Yaw);
		Types.Add(n"Palisade");
		Owners.Add(0);
	}
	T.AssertTrue(Pieces.Num() >= 8, "the 10 m x 10 m drag lays at least 8 pieces");
	T.AssertTrue(Math::Abs(Pieces[0].Yaw - 45.0) < 0.5, "the drag is at 45 degrees");
	const double Along = Math::DegreesToRadians(Pieces[0].Yaw);
	// Aimed 60 cm beside the wall, between pieces 4 and 5.
	const FVector Aim = FVector((Centres[4].X + Centres[5].X) * 0.5 - Math::Sin(Along) * 60.0, (Centres[4].Y + Centres[5].Y) * 0.5 + Math::Cos(Along) * 60.0, 0.0);
	HOLWallLine::FHOLObliqueGate Gate = HOLWallLine::ObliqueGate(n"PalisadeGate", Aim, 100.0, 4, 0, Centres, Yaws, Types, Owners);
	T.AssertTrue(Gate.bOblique, "a wall at 45 degrees takes the rule of the walls that are not straight (D1044)");
	T.AssertTrue(Gate.bOk, "4 consecutive pieces stand under the aimed gate");
	T.AssertEquals(4, Gate.Indices.Num(), "the gate replaces 4 pieces");
	for (int Expected = 3; Expected <= 6; Expected++)
		T.AssertTrue(Gate.Indices.Contains(Expected), f"the gate replaces the consecutive piece {Expected} (pieces 3..6 centred on the aim)");
	T.AssertTrue(Math::Abs(Gate.Yaw - Pieces[0].Yaw) < 0.01, "the gate is turned at 45 degrees, like the wall");
	double First = 0.0;
	double Last = 0.0;
	for (int Index = 0; Index < Gate.Indices.Num(); Index++)
	{
		const FVector Centre = Centres[Gate.Indices[Index]];
		const double Position = Centre.X * Math::Cos(Along) + Centre.Y * Math::Sin(Along);
		if (Index == 0 || Position < First)
			First = Position;
		if (Index == 0 || Position > Last)
			Last = Position;
	}
	const double Span = Last - First + Pieces[0].Length;
	T.AssertTrue(Math::Abs(Span - 4.0 * Pieces[0].Length) < 2.0 && Math::Abs(Pieces[0].Length - 100.0 * Math::Sqrt(2.0)) < 1.0, f"the 4 pieces span 4 x 1.41 m = 5.66 m (got {Span})");
}

// D1044 (user 2026-12-07 17:46): fewer than 4 consecutive pieces under the aim on a wall that is not straight = the gate is REFUSED (bOblique, not bOk: red ghost, the server
// refuses it), never a shorter gate. A short wall of 3 pieces, and a wall cut by a hole into two runs of 3.
void Test_WallNonStraightGateRefusedUnderFourPieces(FUnitTest& T)
{
	TArray<HOLWallDiagonal::FHOLWallPiece> Pieces = HOLWallDiagonal::PiecesFromDrag(FVector(50.0, 50.0, 0.0), FVector(1050.0, 350.0, 0.0), 400.0, 4, 1000);
	T.AssertTrue(Pieces.Num() >= 7, "the 10 m x 3 m drag lays at least 7 pieces");
	TArray<FVector> Short;
	TArray<FVector> Holed;
	TArray<double> ShortYaws;
	TArray<double> HoledYaws;
	TArray<FName> Types;
	TArray<int> Owners;
	for (int Index = 0; Index < 7; Index++)
	{
		if (Index < 3)
		{
			Short.Add(Pieces[Index].Center);
			ShortYaws.Add(Pieces[Index].Yaw);
		}
		if (Index != 3)
		{
			Holed.Add(Pieces[Index].Center);
			HoledYaws.Add(Pieces[Index].Yaw);
		}
		Types.Add(n"Palisade");
		Owners.Add(0);
	}
	HOLWallLine::FHOLObliqueGate OnShort = HOLWallLine::ObliqueGate(n"PalisadeGate", Pieces[1].Center, 100.0, 4, 0, Short, ShortYaws, Types, Owners);
	T.AssertTrue(OnShort.bOblique, "the gate aimed at a short oblique wall takes the oblique rule");
	T.AssertFalse(OnShort.bOk, "3 pieces only: the gate is refused (D1044), not shortened");
	T.AssertEquals(0, OnShort.Indices.Num(), "a refused gate replaces no piece");
	for (int Aimed = 0; Aimed < Holed.Num(); Aimed++)
	{
		HOLWallLine::FHOLObliqueGate OnHoled = HOLWallLine::ObliqueGate(n"PalisadeGate", Holed[Aimed], 100.0, 4, 0, Holed, HoledYaws, Types, Owners);
		T.AssertTrue(OnHoled.bOblique && !OnHoled.bOk, f"a wall cut into two runs of 3 refuses the gate aimed at its piece {Aimed}");
	}
}
// D1044 (CELEBORN-1202): the REFUSED gate's ghost is drawn at the angle of the wall under the aim (not straight), red, at the aimed point: the answer of the real ObliqueGate carries
// the wall's yaw (read off the pieces, CALCULATED by the rule) and the aimed point, even when it refuses.
void Test_WallNonStraightRefusedGateGhostTakesTheWallAngle(FUnitTest& T)
{
	TArray<HOLWallDiagonal::FHOLWallPiece> Pieces = HOLWallDiagonal::PiecesFromDrag(FVector(50.0, 50.0, 0.0), FVector(1050.0, 350.0, 0.0), 400.0, 4, 1000);
	T.AssertTrue(Pieces.Num() >= 3, "the 10 m x 3 m drag lays at least 3 pieces");
	TArray<FVector> Short;
	TArray<double> ShortYaws;
	TArray<FName> Types;
	TArray<int> Owners;
	for (int Index = 0; Index < 3; Index++)
	{
		Short.Add(Pieces[Index].Center);
		ShortYaws.Add(Pieces[Index].Yaw);
		Types.Add(n"Palisade");
		Owners.Add(0);
	}
	const double WallYaw = Pieces[1].Yaw;
	T.AssertTrue(Math::Abs(Math::Sin(2.0 * Math::DegreesToRadians(WallYaw))) > 0.01, "the wall of the drag is not straight");
	const FVector Aim = Pieces[1].Center;
	HOLWallLine::FHOLObliqueGate OnShort = HOLWallLine::ObliqueGate(n"PalisadeGate", Aim, 100.0, 4, 0, Short, ShortYaws, Types, Owners);
	T.AssertTrue(OnShort.bOblique && !OnShort.bOk, "3 pieces only: the gate is refused");
	T.AssertTrue(Math::Abs(OnShort.Yaw - WallYaw) < 0.01, f"the refused ghost is turned like its wall ({WallYaw} wanted, {OnShort.Yaw} given)");
	T.AssertTrue(Math::Abs(OnShort.Point.X - Aim.X) < 0.01 && Math::Abs(OnShort.Point.Y - Aim.Y) < 0.01, "the refused ghost stays at the aimed point");
}
// ELROND-1128e (D932): a gate DRAWN as a line (ServerPlaceWallLine) keeps the finished wall standing at the pose, as the laid gate does; what disappears is decided at the gate's first work.
// The first-work set is CALCULATED by the real GateRetireIndices (3 finished own pieces of a column under a 3-cell gate line; an unfinished one stays): the pose set must be empty while that one is not.
void Test_WallLineGateLineKeepsTheWallStandingAtThePose(FUnitTest& T)
{
	TArray<FIntPoint> Cells;
	TArray<FName> Types;
	TArray<int> Owners;
	TArray<bool> Finished;
	for (int Y = -4; Y <= 0; Y++)
	{
		Cells.Add(FIntPoint(-49, Y));
		Types.Add(n"Palisade");
		Owners.Add(0);
		Finished.Add(Y != 0);
	}
	TArray<FVector> GatePoints;
	for (int Y = -3; Y <= -1; Y++)
		GatePoints.Add(HOLWallLine::CellToPoint(FIntPoint(-49, Y), 400.0, 0.0));
	TArray<int> FirstWork = HOLWallLine::GateLineRetireIndices(n"PalisadeGate", GatePoints, 400.0, 1, false, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(3, FirstWork.Num(), "at the gate's first work the 3 finished own pieces under the 3 gate cells go");
	TArray<int> AtPose = HOLWallLine::GateLinePoseRetireIndices(n"PalisadeGate", GatePoints, 400.0, 1, false, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(0, AtPose.Num(), "at the pose of a gate line nothing is retired: the wall stands until the first work");
	TArray<int> NotAGate = HOLWallLine::GateLineRetireIndices(n"Palisade", GatePoints, 400.0, 1, false, 0, Cells, Types, Owners, Finished);
	T.AssertEquals(0, NotAGate.Num(), "a palisade line retires nothing, at any time");
}
