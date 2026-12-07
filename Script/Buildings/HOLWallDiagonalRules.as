// Smooth diagonal wall (D917, Q-mur-diagonale = B), pure rule: a diagonal line of 1 m sub-cells becomes pieces turned 45 degrees (1 m wide x 1.41 m long), laid end to end,
// with the price of a straight line of the same length. The default look stays the filled staircase of D898 G7 (hol.Wall.DiagonalFill) until the C++ side (footprint, navmesh,
// collision, ghost) reads this rule and the cvar below is set. Pure script: no world access, the caller passes the drag and gets the pieces.

const FConsoleVariable CVar_WallSmoothDiagonal("hol.Wall.SmoothDiagonal", 1);

namespace HOLWallDiagonal
{
	// One wall piece: where it stands (centre, cm), its yaw in degrees (0, 45, 90 or 135: a wall piece is symmetric, so the yaw is taken modulo 180),
	// its length along the wall and its width across it.
	struct FHOLWallPiece
	{
		FVector Center;
		double Yaw = 0.0;
		double Length = 0.0;
		double Width = 0.0;
	}

	// hol.Wall.SmoothDiagonal: 1 (the default, D938 answer B, Q-wall-smooth-default) = the turned pieces of this rule (B); 0 = the filled staircase (A).
	bool SmoothIsOn()
	{
		return CVar_WallSmoothDiagonal.GetInt() != 0;
	}

	// A step on BOTH axes (one sub-cell right/left and one up/down): the corner-only link of two pieces.
	bool IsDiagonalStep(FIntPoint From, FIntPoint To)
	{
		const int StepX = To.X - From.X;
		const int StepY = To.Y - From.Y;
		return (StepX == 1 || StepX == -1) && (StepY == 1 || StepY == -1);
	}

	// The yaw of a piece for a step of the line, modulo 180: 0 along x, 90 along y, 45 when x and y move the same way, 135 when they move opposite ways.
	double YawOfStep(FIntPoint Step)
	{
		if (Step.X == 0)
			return 90.0;
		if (Step.Y == 0)
			return 0.0;
		return ((Step.X > 0) == (Step.Y > 0)) ? 45.0 : 135.0;
	}

	// The pieces of a line of sub-cells (HOLWallLine::Cells order): one per cell, centred on it, turned along the line. A diagonal piece is Pitch x sqrt(2) long (so neighbours touch end to end).
	// A one-cell line has no direction: its piece is not turned.
	TArray<FHOLWallPiece> PiecesOfLine(const TArray<FIntPoint>& Line, double Pitch)
	{
		TArray<FHOLWallPiece> Pieces;
		FIntPoint Step = FIntPoint(1, 0);
		if (Line.Num() > 1)
			Step = FIntPoint(Line[1].X - Line[0].X, Line[1].Y - Line[0].Y);
		const bool bDiagonal = Step.X != 0 && Step.Y != 0;
		for (int Index = 0; Index < Line.Num(); Index++)
		{
			FHOLWallPiece Piece;
			Piece.Center = HOLWallLine::CellToPoint(Line[Index], Pitch, 0.0);
			Piece.Yaw = YawOfStep(Step);
			Piece.Length = bDiagonal ? Pitch * Math::Sqrt(2.0) : Pitch;
			Piece.Width = Pitch;
			Pieces.Add(Piece);
		}
		return Pieces;
	}

	// The request path: the BARE line of the drag (no filler: a turned diagonal has no corner slit) on the fine pitch Tile / SubDivision, as HOLWallLine::PlanFromRequestFine reads it, cut by the cap.
	TArray<FHOLWallPiece> PiecesFromDrag(FVector Start, FVector End, double Tile, int SubDivision, int MaxCells)
	{
		const int Divisions = SubDivision < 1 ? 1 : SubDivision;
		const double Pitch = Tile / double(Divisions);
		const FIntPoint FineStart = FIntPoint(HOLWallLine::CellOfCoordinate(Start.X, Pitch), HOLWallLine::CellOfCoordinate(Start.Y, Pitch));
		const FIntPoint FineEnd = FIntPoint(HOLWallLine::CellOfCoordinate(End.X, Pitch), HOLWallLine::CellOfCoordinate(End.Y, Pitch));
		return PiecesOfLine(HOLWallLine::Cells(FineStart, FineEnd, MaxCells), Pitch);
	}

	// The length of a diagonal line in straight sub-cells, rounded up: Pieces x sqrt(2) (integer arithmetic: 1.41422 > sqrt(2), never exact). 9 pieces = 12.73 -> 13.
	int EquivalentStraightCells(int Pieces)
	{
		if (Pieces <= 0)
			return 0;
		return (Pieces * 141422 + 99999) / 100000;
	}

	// D917: the diagonal costs what a straight line of the same length costs (the D915 price: PricePerTile x Percent per straight sub-cell, rounded up on the total, as HOLWallLine::CostOfLine).
	int CostOfDiagonal(int Pieces, int PricePerTile, int Percent)
	{
		if (Percent <= 0 || PricePerTile <= 0)
			return 0;
		const int Total = EquivalentStraightCells(Pieces) * PricePerTile * Percent;
		return (Total + 99) / 100;
	}

	// D1042: where the server lays the piece of Cell (a cell of the drag's line): the centre of its piece on the true line (stub: the cell centre).
	FVector PieceCenterOfCell(FVector Start, FVector End, double Tile, int SubDivision, FIntPoint Cell, double Z)
	{
		const int Divisions = SubDivision < 1 ? 1 : SubDivision;
		return HOLWallLine::CellToPoint(Cell, Tile / double(Divisions), Z);
	}

	// The share of Price a piece of rank Rank pays at Percent: the C++ rounding on the total (HOLConstructionSubsystem.cpp, D915): ceil(Price x Percent x (Rank + 1) / 100) - ceil(Price x Percent x Rank / 100).
	int PieceShare(int Price, int Percent, int Rank)
	{
		if (Price <= 0 || Percent <= 0 || Rank < 0)
			return 0;
		const int Upto = (Price * Percent * (Rank + 1) + 99) / 100;
		const int Before = (Price * Percent * Rank + 99) / 100;
		return Upto - Before;
	}

	// D1042 price (stub): the percent the server passes for piece Index of a line of Pieces pieces Length long.
	int PieceCostPercent(int Index, int Pieces, double Length, double Pitch, int LinePercent)
	{
		return LinePercent;
	}

	// D1042 price (stub): the rank the server passes for piece Index.
	int PieceCostRank(int Index, int Pieces, double Length, double Pitch)
	{
		return Index;
	}

	// D1042 price: what a line of Pieces pieces Length long pays, piece by piece (the sum of PieceShare at PieceCostPercent / PieceCostRank).
	int CostOfPieces(int Pieces, double Length, double Pitch, int PricePerTile, int Percent)
	{
		int Total = 0;
		for (int Index = 0; Index < Pieces; Index++)
			Total += PieceShare(PricePerTile, PieceCostPercent(Index, Pieces, Length, Pitch, Percent), PieceCostRank(Index, Pieces, Length, Pitch));
		return Total;
	}

	// D938 (CELEBORN-0932f): the yaw the SERVER gives each piece of a wall line it lays (ServerPlaceWallLine passes it to OrderPlaceBuilding). 0 unless hol.Wall.SmoothDiagonal is on (bSmooth) and the drag
	// is turned 45 or 135 degrees: then the yaw of the pieces of PiecesFromDrag (one source with the ghost). A gate (bGate) is never turned by this rule (D935: the gate keeps HOLWallLine::GateYawDegrees).
	double PoseYawOfLine(bool bSmooth, bool bGate, FVector Start, FVector End, double Tile, int SubDivision, int MaxCells)
	{
		if (!bSmooth || bGate)
			return 0.0;
		TArray<FHOLWallPiece> Pieces = PiecesFromDrag(Start, End, Tile, SubDivision, MaxCells);
		if (Pieces.Num() == 0)
			return 0.0;
		const double Yaw = Pieces[0].Yaw;
		// A straight line (yaw 0 or 90) is its cells: only a line turned 45 or 135 is posed turned.
		if (Yaw < 1.0 || Math::Abs(Yaw - 90.0) < 1.0)
			return 0.0;
		return Yaw;
	}
}
