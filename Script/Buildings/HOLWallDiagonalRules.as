// Smooth diagonal wall (D917, Q-mur-diagonale = B), pure rule: a diagonal line of 1 m sub-cells becomes pieces turned 45 degrees (1 m wide x 1.41 m long), laid end to end,
// with the price of a straight line of the same length. The default look stays the filled staircase of D898 G7 (hol.Wall.DiagonalFill) until the C++ side (footprint, navmesh,
// collision, ghost) reads this rule and the cvar below is set. Pure script: no world access, the caller passes the drag and gets the pieces.

const FConsoleVariable CVar_WallSmoothDiagonal("hol.Wall.SmoothDiagonal", 0);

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

	// STUB (red first): the rule is written in the next commit.
	bool SmoothIsOn()
	{
		return false;
	}

	bool IsDiagonalStep(FIntPoint From, FIntPoint To)
	{
		return false;
	}

	double YawOfStep(FIntPoint Step)
	{
		return 0.0;
	}

	TArray<FHOLWallPiece> PiecesOfLine(const TArray<FIntPoint>& Line, double Pitch)
	{
		TArray<FHOLWallPiece> Pieces;
		return Pieces;
	}

	TArray<FHOLWallPiece> PiecesFromDrag(FVector Start, FVector End, double Tile, int SubDivision, int MaxCells)
	{
		TArray<FHOLWallPiece> Pieces;
		return Pieces;
	}

	int EquivalentStraightCells(int Pieces)
	{
		return Pieces;
	}

	int CostOfDiagonal(int Pieces, int PricePerTile, int Percent)
	{
		return 0;
	}
}
