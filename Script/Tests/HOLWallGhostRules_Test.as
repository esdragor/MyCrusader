// The wall drag ghost (HOLWallGhostRules.as, F4 client drawing): which cells to show for a given drag. The values are fixtures. The expected cells and
// verdict are read from the server's own rule (HOLWallLine::Validate), never typed by hand.

bool WallGhostSameCells(const TArray<FIntPoint>& A, const TArray<FIntPoint>& B)
{
	if (A.Num() != B.Num())
		return false;
	for (int Index = 0; Index < A.Num(); Index++)
	{
		if (A[Index].X != B[Index].X || A[Index].Y != B[Index].Y)
			return false;
	}
	return true;
}

// The ghost of an accepted drag is the line the release lays, in the same order, in the valid colour.
void Test_WallGhostShowsTheLineTheReleaseLays(FUnitTest& T)
{
	TArray<FIntPoint> None;
	FIntPoint Origin(2, 3);
	TArray<FIntPoint> Ends;
	Ends.Add(FIntPoint(7, 3));
	Ends.Add(FIntPoint(6, 7));
	Ends.Add(FIntPoint(7, 4));
	Ends.Add(FIntPoint(2, 3));
	for (int Case = 0; Case < Ends.Num(); Case++)
	{
		HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::Validate(Origin, Ends[Case], FIntPoint(-100, -100), FIntPoint(100, 100), None, 16);
		HOLWallGhost::FHOLWallGhost Ghost = HOLWallGhost::Build(Origin, Ends[Case], FIntPoint(-100, -100), FIntPoint(100, 100), None, 16);
		T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok && Plan.Cells.Num() >= 1, "the drag is accepted and lays at least its start cell");
		T.AssertTrue(WallGhostSameCells(Ghost.Cells, Plan.Cells), "the ghost cells are the laid cells, in the same order");
		T.AssertTrue(Ghost.bValid, "an accepted drag is shown valid");
	}
}

// D901: a line over one occupied cell is still valid (green): all its cells are shown, the occupied one is listed in Skipped (drawn red), as Validate lists it.
void Test_WallGhostOfAnOccupiedLineIsValidAndSkipsTheCell(FUnitTest& T)
{
	TArray<FIntPoint> Taken;
	Taken.Add(FIntPoint(5, 0));
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::Validate(FIntPoint(0, 0), FIntPoint(8, 0), FIntPoint(-100, -100), FIntPoint(100, 100), Taken, 16);
	HOLWallGhost::FHOLWallGhost Ghost = HOLWallGhost::Build(FIntPoint(0, 0), FIntPoint(8, 0), FIntPoint(-100, -100), FIntPoint(100, 100), Taken, 16);
	T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::Ok, "Validate lays the free cells of a line over an occupied cell");
	T.AssertTrue(Ghost.bValid, "the ghost is shown valid (the release lays 8 cells)");
	int Shown = Ghost.Cells.Num();
	T.AssertEquals(9, Shown, "the 9 cells of the dragged row are all shown");
	T.AssertTrue(Ghost.Skipped.Num() == 1 && Ghost.Skipped[0].X == 5 && Ghost.Skipped[0].Y == 0, "the occupied cell (5,0) is the skipped one, as Validate lists it");
	T.AssertTrue(Plan.Skipped.Num() == Ghost.Skipped.Num() && Plan.Cells.Num() == 8, "the same hole in the plan: 8 cells laid");
}

// Past the map edge: refused, the cells up to and beyond the edge are shown.
void Test_WallGhostOutOfTheMapIsRed(FUnitTest& T)
{
	TArray<FIntPoint> None;
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::Validate(FIntPoint(0, 0), FIntPoint(6, 0), FIntPoint(0, 0), FIntPoint(3, 3), None, 16);
	HOLWallGhost::FHOLWallGhost Ghost = HOLWallGhost::Build(FIntPoint(0, 0), FIntPoint(6, 0), FIntPoint(0, 0), FIntPoint(3, 3), None, 16);
	T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::OutOfMap, "Validate refuses a line leaving the map");
	T.AssertFalse(Ghost.bValid, "the ghost is shown refused");
	int Shown = Ghost.Cells.Num();
	T.AssertEquals(7, Shown, "the whole dragged row is shown, edge included");
	T.AssertEquals(Plan.BadCell.X, Ghost.BadCell.X, "the refused cell is the first one out of the map");
}

// Too long: the ghost ends at the cell past the cap (the refused one), as the line DragCells hands to Validate.
void Test_WallGhostTooLongShowsOneCellPastTheCap(FUnitTest& T)
{
	TArray<FIntPoint> None;
	HOLWallLine::FHOLWallLinePlan Plan = HOLWallLine::Validate(FIntPoint(0, 0), FIntPoint(12, 0), FIntPoint(-100, -100), FIntPoint(100, 100), None, 4);
	HOLWallGhost::FHOLWallGhost Ghost = HOLWallGhost::Build(FIntPoint(0, 0), FIntPoint(12, 0), FIntPoint(-100, -100), FIntPoint(100, 100), None, 4);
	T.AssertTrue(Plan.Refusal == HOLWallLine::EHOLWallLineRefusal::TooLong, "Validate refuses a line past the cap");
	T.AssertFalse(Ghost.bValid, "the ghost is shown refused");
	int Shown = Ghost.Cells.Num();
	T.AssertEquals(5, Shown, "the cap (4) plus the refused cell");
	T.AssertEquals(Plan.BadCell.X, Ghost.BadCell.X, "the refused cell is the one past the cap");
}

// D938 (CELEBORN-0932e): the client ghost of a 45-degree drag shows turned pieces (the rule's own, HOLWallDiagonal::PiecesFromDrag), not the staircase; smooth off or a straight drag: none.
void Test_WallGhostDiagonalDragShowsPiecesTurned45(FUnitTest& T)
{
	const FVector Start = FVector(50.0, 50.0, 0.0);
	const FVector End = FVector(850.0, 850.0, 0.0);
	TArray<HOLWallDiagonal::FHOLWallPiece> Expected = HOLWallDiagonal::PiecesFromDrag(Start, End, 400.0, 4, 1000);
	TArray<HOLWallDiagonal::FHOLWallPiece> Shown = HOLWallGhost::TurnedPiecesFromPoints(Start, End, 400.0, 4, 1000, true);
	T.AssertEquals(9, Expected.Num(), "the rule has one piece per diagonal sub-cell");
	T.AssertEquals(Expected.Num(), Shown.Num(), "the ghost shows the rule's pieces");
	if (Shown.Num() != Expected.Num() || Shown.Num() == 0)
		return;
	for (int Index = 0; Index < Shown.Num(); Index++)
	{
		T.AssertTrue(Math::Abs(Shown[Index].Yaw - 45.0) < 0.01, "the ghost piece is turned 45 degrees");
		T.AssertTrue(Math::Abs(Shown[Index].Center.X - Expected[Index].Center.X) < 0.01 && Math::Abs(Shown[Index].Center.Y - Expected[Index].Center.Y) < 0.01, "the ghost piece stands where the rule puts it");
		T.AssertTrue(Math::Abs(Shown[Index].Length - Expected[Index].Length) < 0.01, "the ghost piece is as long as the rule says");
	}
	T.AssertEquals(0, HOLWallGhost::TurnedPiecesFromPoints(Start, End, 400.0, 4, 1000, false).Num(), "smooth off: no turned piece");
	T.AssertEquals(0, HOLWallGhost::TurnedPiecesFromPoints(Start, FVector(850.0, 50.0, 0.0), 400.0, 4, 1000, true).Num(), "a straight drag shows its cells, no turned piece");
}
