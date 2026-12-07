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
	// D1042 (walls at a free angle, B): the line runs from cell From to cell To (the whole drag line, HOLWallLine::Cells). Its yaw is atan2(dy, dx) modulo 180 (0, 45, 90, 135 on the snapped
	// directions, any angle otherwise), a piece is Pitch / max(|cos|, |sin|) long (1 m on an axis, 1.41 m at 45, 1.044 m at 16.7 degrees) and the piece of Cell is centred on the TRUE line
	// at the cell's coordinate on the longer axis (Bresenham lays one cell per step of that axis, so neighbours meet end to end). The 45-degree diagonal of D917 is this case.
	double YawOfLine(FIntPoint From, FIntPoint To)
	{
		const int DX = To.X - From.X;
		const int DY = To.Y - From.Y;
		if (DX == 0 && DY == 0)
			return 0.0;
		double Yaw = Math::Atan2(double(DY), double(DX)) * 57.29577951308232;
		if (Yaw < 0.0)
			Yaw += 180.0;
		if (Yaw >= 179.999999)
			Yaw -= 180.0;
		return Yaw;
	}

	double LengthOfLine(FIntPoint From, FIntPoint To, double Pitch)
	{
		const int AX = Math::Abs(To.X - From.X);
		const int AY = Math::Abs(To.Y - From.Y);
		const int Hi = AX > AY ? AX : AY;
		if (Hi == 0)
			return Pitch;
		return Pitch * Math::Sqrt(double(AX) * double(AX) + double(AY) * double(AY)) / double(Hi);
	}

	FVector CenterOnLine(FIntPoint From, FIntPoint To, FIntPoint Cell, double Pitch, double Z)
	{
		const int DX = To.X - From.X;
		const int DY = To.Y - From.Y;
		const int AX = Math::Abs(DX);
		const int AY = Math::Abs(DY);
		if (AX == 0 && AY == 0)
			return HOLWallLine::CellToPoint(Cell, Pitch, Z);
		const double T = AX >= AY ? double(Cell.X - From.X) / double(DX) : double(Cell.Y - From.Y) / double(DY);
		const FVector Origin = HOLWallLine::CellToPoint(From, Pitch, Z);
		return FVector(Origin.X + T * double(DX) * Pitch, Origin.Y + T * double(DY) * Pitch, Z);
	}

	TArray<FHOLWallPiece> PiecesAlong(const TArray<FIntPoint>& Line, FIntPoint From, FIntPoint To, double Pitch)
	{
		TArray<FHOLWallPiece> Pieces;
		const double Yaw = YawOfLine(From, To);
		const double Length = LengthOfLine(From, To, Pitch);
		for (int Index = 0; Index < Line.Num(); Index++)
		{
			FHOLWallPiece Piece;
			Piece.Center = CenterOnLine(From, To, Line[Index], Pitch, 0.0);
			Piece.Yaw = Yaw;
			Piece.Length = Length;
			Piece.Width = Pitch;
			Pieces.Add(Piece);
		}
		return Pieces;
	}

	TArray<FHOLWallPiece> PiecesOfLine(const TArray<FIntPoint>& Line, double Pitch)
	{
		if (Line.Num() == 0)
			return TArray<FHOLWallPiece>();
		return PiecesAlong(Line, Line[0], Line[Line.Num() - 1], Pitch);
	}

	// The whole line of the drag (no cap): its first and last cells give the true line a capped line still lies on.
	TArray<FIntPoint> FullLineOfDrag(FVector Start, FVector End, double Pitch)
	{
		const FIntPoint FineStart = FIntPoint(HOLWallLine::CellOfCoordinate(Start.X, Pitch), HOLWallLine::CellOfCoordinate(Start.Y, Pitch));
		const FIntPoint FineEnd = FIntPoint(HOLWallLine::CellOfCoordinate(End.X, Pitch), HOLWallLine::CellOfCoordinate(End.Y, Pitch));
		return HOLWallLine::Cells(FineStart, FineEnd, 1000000);
	}

	// The request path: the BARE line of the drag (no filler: a turned diagonal has no corner slit) on the fine pitch Tile / SubDivision, as HOLWallLine::PlanFromRequestFine reads it, cut by the cap.
	TArray<FHOLWallPiece> PiecesFromDrag(FVector Start, FVector End, double Tile, int SubDivision, int MaxCells)
	{
		const int Divisions = SubDivision < 1 ? 1 : SubDivision;
		const double Pitch = Tile / double(Divisions);
		const FIntPoint FineStart = FIntPoint(HOLWallLine::CellOfCoordinate(Start.X, Pitch), HOLWallLine::CellOfCoordinate(Start.Y, Pitch));
		const FIntPoint FineEnd = FIntPoint(HOLWallLine::CellOfCoordinate(End.X, Pitch), HOLWallLine::CellOfCoordinate(End.Y, Pitch));
		TArray<FIntPoint> Full = HOLWallLine::Cells(FineStart, FineEnd, 1000000);
		TArray<FIntPoint> Kept = HOLWallLine::Cells(FineStart, FineEnd, MaxCells);
		if (Full.Num() == 0)
			return TArray<FHOLWallPiece>();
		return PiecesAlong(Kept, Full[0], Full[Full.Num() - 1], Pitch);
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

	// D1042: where the server lays the piece of Cell (a cell of the drag's line): the centre of its piece on the true line (CenterOnLine, one source with PiecesFromDrag and the ghost).
	FVector PieceCenterOfCell(FVector Start, FVector End, double Tile, int SubDivision, FIntPoint Cell, double Z)
	{
		const int Divisions = SubDivision < 1 ? 1 : SubDivision;
		const double Pitch = Tile / double(Divisions);
		TArray<FIntPoint> Full = FullLineOfDrag(Start, End, Pitch);
		if (Full.Num() == 0)
			return HOLWallLine::CellToPoint(Cell, Pitch, Z);
		return CenterOnLine(Full[0], Full[Full.Num() - 1], Cell, Pitch, Z);
	}

	// D1042 price: the straight sub-cells a line of Pieces pieces Length long is worth (its length rounded up, as EquivalentStraightCells at 45 degrees), between Pieces and 2 x Pieces.
	int StraightCellsOfPieces(int Pieces, double Length, double Pitch)
	{
		if (Pieces <= 0 || Pitch <= 0.0)
			return 0;
		int Cells = int(Math::CeilToInt(double(Pieces) * Length / Pitch - 0.000001));
		if (Cells < Pieces)
			Cells = Pieces;
		if (Cells > 2 * Pieces)
			Cells = 2 * Pieces;
		return Cells;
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

	// D1042 price: the percent the server passes for piece Index of a line of Pieces pieces Length long. The line is worth M = StraightCellsOfPieces straight sub-cells; the first M - Pieces
	// pieces pay two straight shares each (percent x 2, rank Index = straight cells 2 Index and 2 Index + 1), the others one (rank Index + M - Pieces): the C++ rounding on the total
	// (PieceShare) then charges exactly the straight line of M sub-cells. A straight line (Length = Pitch) is one share per piece, rank = index, as before.
	int PieceCostPercent(int Index, int Pieces, double Length, double Pitch, int LinePercent)
	{
		const int Extra = StraightCellsOfPieces(Pieces, Length, Pitch) - Pieces;
		return Index < Extra ? 2 * LinePercent : LinePercent;
	}

	// D1042 price: the rank the server passes for piece Index (see PieceCostPercent).
	int PieceCostRank(int Index, int Pieces, double Length, double Pitch)
	{
		const int Extra = StraightCellsOfPieces(Pieces, Length, Pitch) - Pieces;
		return Index < Extra ? Index : Index + Extra;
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
