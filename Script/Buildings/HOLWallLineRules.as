// Wall / palisade line placement, pure rule (F4, FortificationsInProgress.md; D691 axes and 45-degree diagonals on the 4 m grid).
// From the cell where the drag starts to the cell where it ends: the ordered list of cells to build, start first. Cells are integer grid
// coordinates (one per 4 m tile). No world access: not here the terrain / vision / enemy-centre refusals (D22), the footprint rotation, the
// network, the interface. Tested in Script\Tests\HOLWallLineRules_Test.as.
//
// D1042 (replaces the 8-direction snap of F4): the line runs at ANY angle from the start cell to the end cell (Bresenham); a drag within hol.Wall.SnapDegrees (3)
// of an axis or a 45-degree diagonal is laid exactly on it, its length the drag projected on that direction, in whole cells.
// The length cap and the cost of one cell are PARAMETERS (their values are the user's choice, not decided here); the cap cuts the line
// (the first cells from the start are kept). A cap of 0 or less keeps nothing.

// The cap of a dragged line in cells (D345 a setting; D867: no cap by default, 0 or less = no limit; every cell of the line is a foundation to build).
const FConsoleVariable CVar_WallMaxLineCells("hol.Wall.MaxLineCells", 0);

// D898 (fine grid, G1): the pitch of a wall line is Tile / SubDivision. 4 (the default since D935) = 1 m sub-cells of the 4 m tile, 1 = the 4 m grid of before.
const FConsoleVariable CVar_WallSubDivision("hol.Wall.SubDivision", 4);
// D898 G7 (Q-mur-diagonale.md, not answered): 1 (the default) = a diagonal line of sub-cells gets a filler piece at each corner so no unit slips between two corner-touching pieces; 0 = the bare diagonal.
const FConsoleVariable CVar_WallDiagonalFill("hol.Wall.DiagonalFill", 1);
// D898 G10 (CELEBORN-1125d, sense not decided): 1 (the default) = a gate laid by a wall drag runs along the drawn line; 0 = across it.
const FConsoleVariable CVar_WallGateAlongLine("hol.Wall.GateAlongLine", 1);
// D915 (fine grid, wall price): the share of the 4 m tile price paid per 1 m sub-cell (25 = a quarter: a 20 m palisade = 25 Wood), the rounding is up on the total of the line. 100 = the full price per sub-cell.
const FConsoleVariable CVar_WallSubCellCostPercent("hol.Wall.SubCellCostPercent", 25);
// D1003 (was D921, 25 % of the table price per piece): the share of the price actually PAID that a gate refunds for the palisade pieces it retires, rounded down on the total (50 default, 0 = no refund).
const FConsoleVariable CVar_WallGateRefundPercent("hol.Wall.GateRefundPercent", 50);
// CELEBORN-1636 (REGLAGE wall_gate_replace, user 2026-12-07): a gate aimed within this distance (cm) of the axis of a wall of its seat (finished or ghost) is recentred on that wall, along it (GateSnapPoint);
// 150 (the default) = 1.5 sub-cells of 1 m; 0 = the old pose (only a cursor right on the wall).
const FConsoleVariable CVar_WallGateSnapRadius("hol.Wall.GateSnapRadius", 150);
// D1042 (walls at a free angle): a drag within this many degrees of an axis or a 45-degree diagonal is laid exactly on it (3, the default; 0 = no snap, every drag follows its own line).
const FConsoleVariable CVar_WallSnapDegrees("hol.Wall.SnapDegrees", 3.0);
// ARWEN-1030 (Retours\Q-porte-pierre.md): 1 (default A) = the stone gate also opens to the owner's teammates (D694 (1)); 0 = owner alone, as the palisade gate (D892).
const FConsoleVariable CVar_GateStoneAllies("hol.Gate.StoneAllies", 1);

namespace HOLWallLine
{
	int SignOf(int Value)
	{
		if (Value > 0)
			return 1;
		return Value < 0 ? -1 : 0;
	}

	TArray<FIntPoint> Cells(FIntPoint Start, FIntPoint End, int MaxCells)
	{
		TArray<FIntPoint> Line;
		if (MaxCells <= 0)
			return Line;

		const int DX = End.X - Start.X;
		const int DY = End.Y - Start.Y;
		const int AX = DX < 0 ? -DX : DX;
		const int AY = DY < 0 ? -DY : DY;
		const int Hi = AX > AY ? AX : AY;
		const int Lo = AX > AY ? AY : AX;

		int StepX = 0;
		int StepY = 0;
		int Steps = 0;
		if (Hi > 0)
		{
			// D1042 (walls at a free angle, replaces the 8-direction snap of F4): the angle off the nearest axis, 0 to 45 degrees. Within hol.Wall.SnapDegrees of an axis or of
			// a 45-degree diagonal the line is laid exactly on it (below); past it, the line follows the drag from start to end (Bresenham, one cell per step of the longer axis).
			const double OffAxis = Math::Atan2(double(Lo), double(Hi)) * 57.29577951308232;
			const double Snap = SnapDegrees();
			if (OffAxis > Snap + 0.000001 && 45.0 - OffAxis > Snap + 0.000001)
			{
				const int FreeCount = (Hi + 1 < MaxCells) ? Hi + 1 : MaxCells;
				for (int Index = 0; Index < FreeCount; Index++)
				{
					if (AX >= AY)
						Line.Add(FIntPoint(Start.X + Index * SignOf(DX), Start.Y + RoundDiv(Index * DY, Hi)));
					else
						Line.Add(FIntPoint(Start.X + RoundDiv(Index * DX, Hi), Start.Y + Index * SignOf(DY)));
				}
				return Line;
			}
			if (OffAxis <= Snap + 0.000001 && OffAxis < 22.5)
			{
				// Nearest direction is an axis, along the longer side of the drag.
				if (AX >= AY)
					StepX = SignOf(DX);
				else
					StepY = SignOf(DY);
				Steps = Hi;
			}
			else
			{
				// Nearest direction is a diagonal: one step on each axis, the drag projected on it.
				StepX = SignOf(DX);
				StepY = SignOf(DY);
				Steps = (AX + AY + 1) / 2;
			}
		}

		const int Count = (Steps + 1 < MaxCells) ? Steps + 1 : MaxCells;
		for (int Index = 0; Index < Count; Index++)
			Line.Add(FIntPoint(Start.X + Index * StepX, Start.Y + Index * StepY));
		return Line;
	}

	// D1042: hol.Wall.SnapDegrees (default 3), never below 0.
	double SnapDegrees()
	{
		const double Value = CVar_WallSnapDegrees.GetFloat();
		return Value < 0.0 ? 0.0 : Value;
	}

	// Value / Divisor rounded to the nearest integer, a half away from zero (Divisor > 0): symmetric, so a drag and its reverse lay the same cells.
	int RoundDiv(int Value, int Divisor)
	{
		if (Value >= 0)
			return (2 * Value + Divisor) / (2 * Divisor);
		return -((-2 * Value + Divisor) / (2 * Divisor));
	}

	// Total cost of the line as cut by the cap: the number of cells kept times the price of one cell.
	int Cost(FIntPoint Start, FIntPoint End, int MaxCells, int CostPerCell)
	{
		TArray<FIntPoint> Line = Cells(Start, End, MaxCells);
		return Line.Num() * CostPerCell;
	}

	// D904: the stock left after paying a wall line: every laid cell (sub-cell on the fine grid) is a foundation and costs the current price of one cell, so the line
	// costs N x price, deducted from the stock (the cells left out as holes, D901, are not laid and not paid).
	int StockAfterLine(int Stock, const FHOLWallLinePlan& Plan, int CostPerCell)
	{
		return Stock - Plan.Cells.Num() * CostPerCell;
	}

	// D915 (fine grid, wall price): the total price of a line of sub-cells. PricePerTile is the price of one 4 m tile (palisade 5 Wood), Percent the share paid per sub-cell (hol.Wall.SubCellCostPercent, 25 = a quarter).
	// The percentage rounds UP on the TOTAL of the line (not per sub-cell): 10 sub-cells at 5 Wood and 25 percent = 12.5 -> 13. Holes are not in Plan.Cells, so they are not paid (D901).
	int CostOfLine(const FHOLWallLinePlan& Plan, int PricePerTile, int Percent)
	{
		if (Percent <= 0 || PricePerTile <= 0)
			return 0;
		const int Total = Plan.Cells.Num() * PricePerTile * Percent;
		return (Total + 99) / 100;
	}

	// The percent of the tile price paid per cell: hol.Wall.SubCellCostPercent (default 25) on the fine grid, 100 on the 4 m grid (a cell is a whole tile). The server reads it for ServerPlaceWallLine.
	int LinePercent()
	{
		if (SubDivision() <= 1)
			return 100;
		const int Value = CVar_WallSubCellCostPercent.GetInt();
		return Value < 0 ? 0 : Value;
	}

	// D1003 (replaces D921, 25 % of the table price per piece): the share of the price actually PAID refunded for the palisade pieces a gate retires, rounded down on the TOTAL, hol.Wall.GateRefundPercent (default 50, 0 = the old behaviour: nothing refunded).
	int GateRefundPercent()
	{
		const int Value = CVar_WallGateRefundPercent.GetInt();
		return Value < 0 ? 0 : Value;
	}

	// D1003: the refund for the pieces a gate retires, the SAME arithmetic as the C++ credit (HOLConstruction::GetPercentRefundDown): Percent of the TOTAL paid, rounded DOWN, once (5 Wood paid in all at 50 percent = 2).
	int GateRefundOf(int PaidTotal, int Percent)
	{
		if (PaidTotal <= 0 || Percent <= 0)
			return 0;
		const int Clamped = Percent > 100 ? 100 : Percent;
		return (PaidTotal * Clamped) / 100;
	}

	// D1003 (replaces D921, 25 % per piece): the percent of the price PAID that the server credits, once on the TOTAL rounded down, for the finished palisade pieces a laid GATE retires (ServerPlaceWallLine and ServerPlaceBuilding both read it, one source, and pass it to HOLRpcBridge::RetireBuildingsForGate / OrderRemoveOwnBuildingsRefund).
	// Any other wall type retires nothing, so 0.
	int GateRetireRefundPercent(FName WallType)
	{
		if (!IsGateType(WallType))
			return 0;
		return GateRefundPercent();
	}

	// ---- Server validation of a line (F4): the same Cells rule, then the refusals. Too long and out of the map: all or nothing, no cell is laid. Occupied (D901): the occupied cells are skipped, the others are laid.
	// Order of the gates: too long (the line BEFORE the cap cut is longer than MaxCells, so a drag is refused, not trimmed), out of the map
	// (MapMin and MapMax are the first and last valid cell, both included), occupied (EVERY cell of the line is in Occupied; a partial overlap only skips those cells). The values of the
	// cap are PARAMETERS (Retours\Q-mur-ligne-longueur.md): no default is coded here. Pure: the caller reads the world (cells under an existing
	// building, the map size) and passes them in; the terrain, vision and enemy-centre refusals (D22) stay with CheckPlacement.
	enum EHOLWallLineRefusal
	{
		Ok,
		TooLong,
		OutOfMap,
		Occupied,
		// F4 request adaptation: the sender holds no seat (spectator or out of range), a point that is not finite or not on the grid.
		NoSeat,
		BadPoint
	}

	struct FHOLWallLinePlan
	{
		TArray<FIntPoint> Cells;
		EHOLWallLineRefusal Refusal = EHOLWallLineRefusal::Ok;
		// The first cell that caused the refusal (for TooLong: the first cell past the cap); the start cell when none.
		FIntPoint BadCell = FIntPoint(0, 0);
		// D901: the cells of the line left out because a building stands on them (holes: not laid, not paid).
		TArray<FIntPoint> Skipped;
	}

	FHOLWallLinePlan Validate(FIntPoint Start, FIntPoint End, FIntPoint MapMin, FIntPoint MapMax, const TArray<FIntPoint>& Occupied, int MaxCells)
	{
		FHOLWallLinePlan Plan;
		Plan.BadCell = Start;
		if (MaxCells <= 0)
		{
			Plan.Refusal = EHOLWallLineRefusal::TooLong;
			return Plan;
		}

		// One cell more than the cap is enough to know the line is too long, and bounds the work whatever the drag the client sent.
		TArray<FIntPoint> Line = DragCells(Start, End, MaxCells);
		if (Line.Num() > MaxCells)
		{
			Plan.Refusal = EHOLWallLineRefusal::TooLong;
			Plan.BadCell = Line[MaxCells];
			return Plan;
		}

		for (int Index = 0; Index < Line.Num(); Index++)
		{
			const FIntPoint Cell = Line[Index];
			if (Cell.X < MapMin.X || Cell.X > MapMax.X || Cell.Y < MapMin.Y || Cell.Y > MapMax.Y)
			{
				Plan.Refusal = EHOLWallLineRefusal::OutOfMap;
				Plan.BadCell = Cell;
				return Plan;
			}
		}

		// D901 (the user's answer B): an occupied cell is a hole, not a refusal. The free cells are laid (and paid: the cost is the laid cells), the occupied ones
		// go to Skipped (the client draws them red). Every cell occupied: nothing to lay, the line is refused as Occupied (BadCell = the first of them).
		for (int Index = 0; Index < Line.Num(); Index++)
		{
			bool bTaken = false;
			for (int Taken = 0; Taken < Occupied.Num(); Taken++)
			{
				if (Occupied[Taken].X == Line[Index].X && Occupied[Taken].Y == Line[Index].Y)
				{
					bTaken = true;
					break;
				}
			}
			if (bTaken)
				Plan.Skipped.Add(Line[Index]);
			else
				Plan.Cells.Add(Line[Index]);
		}
		if (Plan.Cells.Num() == 0 && Plan.Skipped.Num() > 0)
		{
			Plan.Refusal = EHOLWallLineRefusal::Occupied;
			Plan.BadCell = Plan.Skipped[0];
		}
		return Plan;
	}
	// ---- Request adaptation (F4, D345, D867): the pure part of the server RPC ServerPlaceWallLine. D867: NO length cap by default. The cap is read from the cvar
	// hol.Wall.MaxLineCells: 0 (the default) or less = no limit, any other value is a cap in cells. "No limit" is a cap no drag can reach (the request refuses a point
	// past 100000 tiles, so a line is at most 200001 cells), which keeps Validate / DragCells (cap <= 0 = nothing) and their work bound unchanged.
	const int UnlimitedLineCells = 1000000;

	int MaxLineCells()
	{
		const int Cap = CVar_WallMaxLineCells.GetInt();
		return Cap <= 0 ? UnlimitedLineCells : Cap;
	}

	// The cell a world coordinate lies in: floor(Value / Tile), also for negatives.
	int CellOfCoordinate(double Value, double Tile)
	{
		const double Ratio = Value / Tile;
		int Cell = int(Ratio);
		if (double(Cell) > Ratio)
			Cell -= 1;
		return Cell;
	}

	// The world point of the centre of a cell (grid origin at the world origin, one cell = Tile, as UHOLConstructionSubsystem::SnapFootprint).
	FVector CellToPoint(FIntPoint Cell, double Tile, double Z)
	{
		return FVector((Cell.X + 0.5) * Tile, (Cell.Y + 0.5) * Tile, Z);
	}

	// F4 (ARWEN-1123pe; the user's bug of 2026-11-23, wall_line_long: "when I release the line they do not build"): the Peasants a line's cell is given to,
	// and whether the order is queued. One rule for ServerPlaceWallLine (HOLRpcPlayer.as), as ServerPlaceBuilding sends its UnitIds with one building.
	// Rule not decided by the GDD (3348 says only "several Peasants in parallel"): every selected Peasant gets every cell, the first cell obeys the Shift
	// of the player, the next cells queue behind it (so the band is built in the order of the drag). See Docs\Rapports\ARWEN-1123pe.md.
	TArray<uint32> BuildersForCell(int CellIndex, const TArray<uint32>& UnitIds)
	{
		return UnitIds;
	}

	bool QueueForCell(int CellIndex, bool bQueue)
	{
		return bQueue || CellIndex > 0;
	}
	FHOLWallLinePlan PlanFromRequest(int SenderSlot, FVector Start, FVector End, double Tile, FIntPoint MapMin, FIntPoint MapMax, const TArray<FIntPoint>& Occupied, int MaxCells)
	{
		FHOLWallLinePlan Plan;
		Plan.BadCell = FIntPoint(0, 0);
		// The seat: slot out of range or no seat (spectator), the same test as every order RPC.
		if (HOLRpc::UnitOrderRefusal(SenderSlot, 1) != 0)
		{
			Plan.Refusal = EHOLWallLineRefusal::NoSeat;
			return Plan;
		}
		// Finite points on a real grid, and not so far that the cell index leaves the int range (a client can send anything).
		const double Limit = 100000.0 * Tile;
		if (Tile <= 0.0 || !HOLRpc::IsFiniteNumber(float(Start.X)) || !HOLRpc::IsFiniteNumber(float(Start.Y)) || !HOLRpc::IsFiniteNumber(float(End.X)) || !HOLRpc::IsFiniteNumber(float(End.Y))
			|| Math::Abs(Start.X) > Limit || Math::Abs(Start.Y) > Limit || Math::Abs(End.X) > Limit || Math::Abs(End.Y) > Limit)
		{
			Plan.Refusal = EHOLWallLineRefusal::BadPoint;
			return Plan;
		}
		return Validate(FIntPoint(CellOfCoordinate(Start.X, Tile), CellOfCoordinate(Start.Y, Tile)), FIntPoint(CellOfCoordinate(End.X, Tile), CellOfCoordinate(End.Y, Tile)), MapMin, MapMax, Occupied, MaxCells);
	}

	// D898 G2: every occupied 4 m tile becomes SubDivision x SubDivision sub-cells (tile (2,0) at 4 = the sub-cells 8..11 x 0..3). SubDivision 1 or less: the tiles as they are.
	TArray<FIntPoint> ExpandOccupied(const TArray<FIntPoint>& OccupiedTiles, int SubDivision)
	{
		TArray<FIntPoint> Result;
		if (SubDivision <= 1)
		{
			Result = OccupiedTiles;
			return Result;
		}
		for (int Tile = 0; Tile < OccupiedTiles.Num(); Tile++)
		{
			for (int SubX = 0; SubX < SubDivision; SubX++)
			{
				for (int SubY = 0; SubY < SubDivision; SubY++)
					Result.Add(FIntPoint(OccupiedTiles[Tile].X * SubDivision + SubX, OccupiedTiles[Tile].Y * SubDivision + SubY));
			}
		}
		return Result;
	}

	// D898 G3: the ground footprint of the wall piece of a cell, in world units: [Cell x Pitch, Cell x Pitch + Pitch] on both axes (grid origin at the world origin, as CellToPoint).
	// The boxes of neighbouring cells touch without overlapping, so the first box of a line starts under the mouse cell and the last one ends under the end cell.
	struct FHOLWallPieceBox
	{
		double MinX = 0.0;
		double MinY = 0.0;
		double MaxX = 0.0;
		double MaxY = 0.0;
	}

	FHOLWallPieceBox PieceBox(FIntPoint Cell, double Pitch)
	{
		FHOLWallPieceBox Box;
		Box.MinX = Cell.X * Pitch;
		Box.MinY = Cell.Y * Pitch;
		Box.MaxX = Box.MinX + Pitch;
		Box.MaxY = Box.MinY + Pitch;
		return Box;
	}

	// ---- Fine grid (D898, G1, PLAN-GRILLE-FINE-1124.md): the line on a pitch of Tile / SubDivision (4 m tile, SubDivision 4 = 1 m cells). Cells are then sub-cells.
	// MapMin / MapMax stay in 4 m tiles (the caller does not change): the last valid tile holds SubDivision sub-cells. SubDivision 1 or less = the 4 m plan, unchanged.
	// Occupied comes in 4 m tiles (G2: ExpandOccupied makes sub-cells of them); the wall pieces already laid are seen as 4 m tiles until G4.
	FHOLWallLinePlan PlanFromRequestFine(int SenderSlot, FVector Start, FVector End, double Tile, int SubDivision, FIntPoint MapMin, FIntPoint MapMax, const TArray<FIntPoint>& Occupied, int MaxCells)
	{
		if (SubDivision <= 1)
			return PlanFromRequest(SenderSlot, Start, End, Tile, MapMin, MapMax, Occupied, MaxCells);
		const TArray<FIntPoint> FineOccupied = ExpandOccupied(Occupied, SubDivision);
		const FIntPoint FineMin = FIntPoint(MapMin.X * SubDivision, MapMin.Y * SubDivision);
		const FIntPoint FineMax = FIntPoint(MapMax.X * SubDivision + SubDivision - 1, MapMax.Y * SubDivision + SubDivision - 1);
		FHOLWallLinePlan FinePlan = PlanFromRequest(SenderSlot, Start, End, Tile / double(SubDivision), FineMin, FineMax, FineOccupied, MaxCells);
		if (FinePlan.Refusal == EHOLWallLineRefusal::Ok && CVar_WallDiagonalFill.GetInt() != 0)
			{
				const double FineTile = Tile / double(SubDivision);
				const FIntPoint FineStart = FIntPoint(CellOfCoordinate(Start.X, FineTile), CellOfCoordinate(Start.Y, FineTile));
				const FIntPoint FineEnd = FIntPoint(CellOfCoordinate(End.X, FineTile), CellOfCoordinate(End.Y, FineTile));
				FillDiagonalGaps(FinePlan, DragCells(FineStart, FineEnd, MaxCells), FineOccupied, MaxCells);
			}
		return FinePlan;
	}

	// D898 G7: between two consecutive pieces that touch only by a corner (one step on both axes) a filler piece is laid at (next.X, previous.Y), so the line is edge-connected and no unit slips through the slit.
	// The filler lies inside the box of the two pieces, so it is inside the map when they are. An occupied filler is skipped like any occupied cell (D901) and listed in Skipped. The cap counts the drag
	// pieces only (the check came before): a diagonal can hold up to twice that many pieces.
	// D898 G8: the cap is recounted AFTER the fill (a diagonal holds up to twice its drag pieces): over MaxCells the line is refused TooLong and lays nothing, as Validate refuses a long line.
	void FillDiagonalGaps(FHOLWallLinePlan& Plan, const TArray<FIntPoint>& FullLine, const TArray<FIntPoint>& FineOccupied, int MaxCells)
	{
		// The fill runs on the WHOLE line (occupied cells included), then the occupied pieces (line cells and fillers alike) go to Skipped: a filler next to a hole is not lost.
		Plan.Skipped.Empty();
		Plan.Cells = FillLine(FullLine, FineOccupied, Plan.Skipped);
		if (Plan.Cells.Num() > MaxCells)
		{
			Plan.Refusal = EHOLWallLineRefusal::TooLong;
			Plan.BadCell = Plan.Cells[MaxCells];
			Plan.Cells.Empty();
		}
	}

	// The one fill rule (server plan and client drag): the line with a filler at each corner-only step; an occupied piece (line cell or filler) goes to Skipped, not to the result.
	TArray<FIntPoint> FillLine(const TArray<FIntPoint>& Line, const TArray<FIntPoint>& FineOccupied, TArray<FIntPoint>& Skipped)
	{
		TArray<FIntPoint> Filled;
		for (int Index = 0; Index < Line.Num(); Index++)
		{
			bool bLineTaken = false;
			for (int Held = 0; Held < FineOccupied.Num(); Held++)
			{
				if (FineOccupied[Held] == Line[Index])
					bLineTaken = true;
			}
			if (Index > 0)
			{
				const FIntPoint Previous = Line[Index - 1];
				const FIntPoint Current = Line[Index];
				const int StepX = Current.X - Previous.X;
				const int StepY = Current.Y - Previous.Y;
				if ((StepX == 1 || StepX == -1) && (StepY == 1 || StepY == -1))
				{
					const FIntPoint Filler = FIntPoint(Current.X, Previous.Y);
					bool bTaken = false;
					for (int Taken = 0; Taken < FineOccupied.Num(); Taken++)
					{
						if (FineOccupied[Taken] == Filler)
							bTaken = true;
					}
					if (bTaken)
						Skipped.Add(Filler);
					else
						Filled.Add(Filler);
				}
			}
			if (bLineTaken)
				Skipped.Add(Line[Index]);
			else
				Filled.Add(Line[Index]);
		}
		return Filled;
	}

	// True when the diagonal fill is on (hol.Wall.DiagonalFill), read by the ghost so it follows the server.
	bool FillIsOn()
	{
		return CVar_WallDiagonalFill.GetInt() != 0;
	}

	// The setting read by the callers (D898, Q-grille-fine-structure.md, not answered): 4 (the default since D935) = 1 m sub-cells, 1 = the 4 m grid of before.
	int SubDivision()
	{
		const int Value = CVar_WallSubDivision.GetInt();
		return Value < 1 ? 1 : Value;
	}

	// D898 G5 (PLAN-GRILLE-FINE-1124.md): the server orders of a line: one place-building order per cell of the plan, each carrying the Peasants of BuildersForCell and the queue flag of QueueForCell.
	// The one rule for ServerPlaceWallLine (HOLRpcPlayer.as) at any SubDivision: a cell is a sub-cell when SubDivision > 1.
	struct FHOLWallOrder
	{
		FIntPoint Cell;
		TArray<uint32> Builders;
		bool bQueue = false;
	}

	TArray<FHOLWallOrder> OrdersForLine(const FHOLWallLinePlan& Plan, const TArray<uint32>& UnitIds, bool bQueue)
	{
		TArray<FHOLWallOrder> Orders;
		for (int Index = 0; Index < Plan.Cells.Num(); Index++)
		{
			FHOLWallOrder Order;
			Order.Cell = Plan.Cells[Index];
			Order.Builders = BuildersForCell(Index, UnitIds);
			Order.bQueue = QueueForCell(Index, bQueue);
			Orders.Add(Order);
		}
		return Orders;
	}
	// ---- Drag gesture (F4, client): the cells the drag SHOWS. One source with Validate (it lays exactly these cells when the line is accepted); the C++
	// controller reads them through UHOLWallLineBridge (HOLWallLineBridge.as), it holds no copy of the rule. STUB (red first): empty.
	// The wall types the drag is armed for (S3-b): the rows of BuildingTypes.csv placed as a line. The Palisade is the first; the stone Wall and
	// the gates (F9 / F10) join this list when their rows exist.
	TArray<FName> WallTypes()
	{
		TArray<FName> Types;
		Types.Add(n"Palisade");
		Types.Add(n"StoneWall");
		return Types;
	}

	bool IsWallType(FName TypeName)
	{
		TArray<FName> Types = WallTypes();
		for (int Index = 0; Index < Types.Num(); Index++)
		{
			if (Types[Index] == TypeName)
				return true;
		}
		return false;
	}

	// The line BEFORE the cap cut, bounded to one cell past the cap (the drag of a too long line shows its refused cell, and the work stays bounded
	// whatever the drag): exactly the list Validate checks, and lays when it accepts.
	TArray<FIntPoint> DragCells(FIntPoint Start, FIntPoint End, int MaxCells)
	{
		if (MaxCells <= 0)
		{
			TArray<FIntPoint> Nothing;
			return Nothing;
		}
		return Cells(Start, End, MaxCells + 1);
	}

	// The same from the two world points the client holds (the ground under the press and under the cursor), as PlanFromRequest reads them.
	TArray<FIntPoint> DragCellsFromPoints(FVector Start, FVector End, double Tile, int MaxCells)
	{
		if (Tile <= 0.0)
		{
			TArray<FIntPoint> Nothing;
			return Nothing;
		}
		return DragCellsFromPointsAt(Start, End, Tile, SubDivision(), MaxCells);
	}

	// D898 G8 (CELEBORN-1125md): the drag from the two ground points at an explicit SubDivision: the cells are read at the PITCH Tile / SubDivision, as PlanFromRequestFine reads them.
	TArray<FIntPoint> DragCellsFromPointsAt(FVector Start, FVector End, double Tile, int SubDivision, int MaxCells)
	{
		if (Tile <= 0.0)
		{
			TArray<FIntPoint> Nothing;
			return Nothing;
		}
		const int Divide = SubDivision < 1 ? 1 : SubDivision;
		const double Pitch = Tile / double(Divide);
		return DragCellsFine(FIntPoint(CellOfCoordinate(Start.X, Pitch), CellOfCoordinate(Start.Y, Pitch)), FIntPoint(CellOfCoordinate(End.X, Pitch), CellOfCoordinate(End.Y, Pitch)), MaxCells, Divide);
	}

	// D898 G8: the drag the client shows on the fine grid = the cells the server lays (same FillLine), bounded to one piece past the cap.
	TArray<FIntPoint> DragCellsFine(FIntPoint Start, FIntPoint End, int MaxCells, int SubDivision)
	{
		TArray<FIntPoint> Line = DragCells(Start, End, MaxCells);
		if (SubDivision <= 1 || CVar_WallDiagonalFill.GetInt() == 0)
			return Line;
		TArray<FIntPoint> NoOccupied;
		TArray<FIntPoint> NoSkipped;
		TArray<FIntPoint> Filled = FillLine(Line, NoOccupied, NoSkipped);
		TArray<FIntPoint> Shown;
		for (int Index = 0; Index < Filled.Num() && Index <= MaxCells; Index++)
			Shown.Add(Filled[Index]);
		return Shown;
	}

	// F9 (S3-b, FortificationsInProgress.md): the palisade GATE. PROVISIONAL, no GDD value (D867 neighbours only say: gates are solid, units climb stone walls
	// by towers and gates); the figures live in Tools\Data\BuildingTypes.csv, the open points in Retours\Q-porte-palissade.md (default A).
	FName GateTypeName()
	{
		return n"PalisadeGate";
	}

	bool IsGateType(FName TypeName)
	{
		return TypeName == GateTypeName();
	}

	// A gate is placed ON a section of palisade already standing and replaces it: the section is a wall type of the same seat, and not a gate already.
	bool GateReplaces(FName ExistingType, int ExistingOwner, int GateOwner)
	{
		return ExistingOwner == GateOwner && ExistingType == n"Palisade";
	}

	// D898 G10 (PLAN-GRILLE-FINE-1124.md): the sub-cells a gate laid at Cell covers = the SubDivision sub-cells of its 4 m tile in a row along X (bAlongX) or along Y.
	TArray<FIntPoint> GateCells(FIntPoint Cell, bool bAlongX, int SubDivision)
	{
		TArray<FIntPoint> Covered;
		const int Count = SubDivision < 1 ? 1 : SubDivision;
		const int Axis = bAlongX ? Cell.X : Cell.Y;
		const int Start = Axis - (((Axis % Count) + Count) % Count);
		for (int Index = 0; Index < Count; Index++)
		{
			if (bAlongX)
				Covered.Add(FIntPoint(Start + Index, Cell.Y));
			else
				Covered.Add(FIntPoint(Cell.X, Start + Index));
		}
		return Covered;
	}

	// The standing pieces (parallel arrays: cell, type, owner) the gate replaces: only the covered sub-cells holding a piece GateReplaces accepts (the palisade of the SAME seat).
	TArray<FIntPoint> GateReplacedCells(FIntPoint Cell, bool bAlongX, int SubDivision, int GateOwner, const TArray<FIntPoint>& StandingCells, const TArray<FName>& StandingTypes, const TArray<int>& StandingOwners)
	{
		TArray<FIntPoint> Replaced;
		TArray<FIntPoint> Covered = GateCells(Cell, bAlongX, SubDivision);
		for (int CoveredIndex = 0; CoveredIndex < Covered.Num(); CoveredIndex++)
		{
			for (int Standing = 0; Standing < StandingCells.Num() && Standing < StandingTypes.Num() && Standing < StandingOwners.Num(); Standing++)
			{
				if (StandingCells[Standing].X == Covered[CoveredIndex].X && StandingCells[Standing].Y == Covered[CoveredIndex].Y && GateReplaces(StandingTypes[Standing], StandingOwners[Standing], GateOwner))
				{
					Replaced.Add(Covered[CoveredIndex]);
					break;
				}
			}
		}
		return Replaced;
	}
	// D898 G10, the pose side (CELEBORN-1125b): what ServerPlaceWallLine / ServerPlaceBuilding must retire when TypeName is laid at Point (world, pitch = tile / SubDivision): the standing palisade sub-cells
	// of the same seat under a GATE, and nothing for any other type. The caller still needs two C++ bridges (read the standing pieces: cell, type, owner; retire one): see CELEBORN-1125b RESTE.
	TArray<FIntPoint> GateRetiredCells(FName TypeName, FVector Point, double Pitch, int SubDivision, bool bAlongX, int GateOwner, const TArray<FIntPoint>& StandingCells, const TArray<FName>& StandingTypes, const TArray<int>& StandingOwners)
	{
		TArray<FIntPoint> None;
		if (!IsGateType(TypeName))
			return None;
		const FIntPoint Cell = FIntPoint(CellOfCoordinate(Point.X, Pitch), CellOfCoordinate(Point.Y, Pitch));
		return GateReplacedCells(Cell, bAlongX, SubDivision, GateOwner, StandingCells, StandingTypes, StandingOwners);
	}

	// D898 G10 (CELEBORN-1125d): the indices (into the Standing* arrays) of the buildings a gate pose must retire first: the FINISHED palisade pieces of the same seat under the gate
	// (the sub-cells come from GateRetiredCells; OrderRemoveOwnBuilding refuses a building not finished, so those stay). Each index once.
	TArray<int> GateRetireIndices(FName TypeName, FVector Point, double Pitch, int SubDivision, bool bAlongX, int GateOwner, const TArray<FIntPoint>& StandingCells, const TArray<FName>& StandingTypes, const TArray<int>& StandingOwners, const TArray<bool>& Finished)
	{
		TArray<int> Indices;
		TArray<FIntPoint> Retired = GateRetiredCells(TypeName, Point, Pitch, SubDivision, bAlongX, GateOwner, StandingCells, StandingTypes, StandingOwners);
		for (int RetiredIndex = 0; RetiredIndex < Retired.Num(); RetiredIndex++)
		{
			for (int Standing = 0; Standing < StandingCells.Num() && Standing < StandingTypes.Num() && Standing < StandingOwners.Num() && Standing < Finished.Num(); Standing++)
			{
				if (StandingCells[Standing].X == Retired[RetiredIndex].X && StandingCells[Standing].Y == Retired[RetiredIndex].Y && GateReplaces(StandingTypes[Standing], StandingOwners[Standing], GateOwner) && Finished[Standing] && !Indices.Contains(Standing))
					Indices.Add(Standing);
			}
		}
		return Indices;
	}

	// D932 (ELROND-1036, the wall GHOST): the indices of the palisade pieces of the same seat under the gate that are NOT finished yet (a wall site, the "ghost" of a wall): the gate site replaces them, they are
	// cancelled (OrderCancelBuilding, its refund) BEFORE the gate is laid. GateRetireIndices keeps the finished ones (removed without ruin at the gate's first work). Each index once.
	TArray<int> GateCancelIndices(FName TypeName, FVector Point, double Pitch, int SubDivision, bool bAlongX, int GateOwner, const TArray<FIntPoint>& StandingCells, const TArray<FName>& StandingTypes, const TArray<int>& StandingOwners, const TArray<bool>& Finished)
	{
		TArray<int> Indices;
		TArray<FIntPoint> Retired = GateRetiredCells(TypeName, Point, Pitch, SubDivision, bAlongX, GateOwner, StandingCells, StandingTypes, StandingOwners);
		for (int RetiredIndex = 0; RetiredIndex < Retired.Num(); RetiredIndex++)
		{
			for (int Standing = 0; Standing < StandingCells.Num() && Standing < StandingTypes.Num() && Standing < StandingOwners.Num() && Standing < Finished.Num(); Standing++)
			{
				if (StandingCells[Standing].X == Retired[RetiredIndex].X && StandingCells[Standing].Y == Retired[RetiredIndex].Y && GateReplaces(StandingTypes[Standing], StandingOwners[Standing], GateOwner) && !Finished[Standing] && !Indices.Contains(Standing))
					Indices.Add(Standing);
			}
		}
		return Indices;
	}

	// D898 G10 (CELEBORN-1125f): the isolated pose (ServerPlaceBuilding: one Point, no drawn line, so no direction): the buildings a gate laid at Point must retire first. The gate lies along the axis whose covered
	// sub-cells hold the most FINISHED palisade pieces of its seat (a tie lies along X); nothing for a type that is not a gate. The same rule as GateRetireIndices (one source), the world is read by the caller.
	TArray<int> GatePoseRetireIndices(FName TypeName, FVector Point, double Pitch, int SubDivision, int GateOwner, const TArray<FIntPoint>& StandingCells, const TArray<FName>& StandingTypes, const TArray<int>& StandingOwners, const TArray<bool>& Finished)
	{
		TArray<int> Best;
		if (!IsGateType(TypeName))
			return Best;
		// One axis for the yaw, the ghost and the retired pieces (ELROND-1128d: GatePoseAlongX breaks the tie by the neighbours).
		return GateRetireIndices(TypeName, Point, Pitch, SubDivision, GatePoseAlongX(TypeName, Point, Pitch, SubDivision, GateOwner, StandingCells, StandingTypes, StandingOwners, Finished), GateOwner, StandingCells, StandingTypes, StandingOwners, Finished);
	}
	// D932 (ELROND-1128e): the pieces a gate DRAWN as a line (ServerPlaceWallLine) will retire at the gate's first work: the union over the gate points of GateRetireIndices, each index once (one axis for the whole line).
	TArray<int> GateLineRetireIndices(FName TypeName, const TArray<FVector>& GatePoints, double Pitch, int SubDivision, bool bAlongX, int GateOwner, const TArray<FIntPoint>& StandingCells, const TArray<FName>& StandingTypes, const TArray<int>& StandingOwners, const TArray<bool>& Finished)
	{
		TArray<int> ToRetire;
		for (int PointIndex = 0; PointIndex < GatePoints.Num(); PointIndex++)
		{
			TArray<int> Found = GateRetireIndices(TypeName, GatePoints[PointIndex], Pitch, SubDivision, bAlongX, GateOwner, StandingCells, StandingTypes, StandingOwners, Finished);
			for (int FoundIndex = 0; FoundIndex < Found.Num(); FoundIndex++)
			{
				if (!ToRetire.Contains(Found[FoundIndex]))
					ToRetire.Add(Found[FoundIndex]);
			}
		}
		return ToRetire;
	}
	// D932 (ELROND-1128e): the pieces a gate drawn as a line retires AT THE POSE (the RPC): same as the laid gate (ServerPlaceBuilding): none, the wall stands until the gate's first work (GateConstructionStarted).
	// The pieces go at the gate's first work (GateConstructionStarted, with the 50 % refund of the PAID total), not here.
	TArray<int> GateLinePoseRetireIndices(FName TypeName, const TArray<FVector>& GatePoints, double Pitch, int SubDivision, bool bAlongX, int GateOwner, const TArray<FIntPoint>& StandingCells, const TArray<FName>& StandingTypes, const TArray<int>& StandingOwners, const TArray<bool>& Finished)
	{
		TArray<int> None;
		return None;
	}
	// D898 G10 (ELROND-1128b): the axis a gate laid alone lies along = the one GatePoseRetireIndices retires on (the covered sub-cells holding the most finished palisade pieces of its seat; a tie lies along X).
	// One source for the server (ServerPlaceBuilding yaw) and the ghost (UHOLWallLineBridge).
	bool GatePoseAlongX(FName TypeName, FVector Point, double Pitch, int SubDivision, int GateOwner, const TArray<FIntPoint>& StandingCells, const TArray<FName>& StandingTypes, const TArray<int>& StandingOwners, const TArray<bool>& Finished)
	{
		if (!IsGateType(TypeName))
			return true;
		// CELEBORN-1157 (BUG wall_gate_replace): the pieces still being built (the ghost of a wall, GateCancelIndices) count like the finished ones (GateRetireIndices): a gate on a ghost column was turned 90 degrees across it.
		const int CountX = GateRetireIndices(TypeName, Point, Pitch, SubDivision, true, GateOwner, StandingCells, StandingTypes, StandingOwners, Finished).Num() + GateCancelIndices(TypeName, Point, Pitch, SubDivision, true, GateOwner, StandingCells, StandingTypes, StandingOwners, Finished).Num();
		const int CountY = GateRetireIndices(TypeName, Point, Pitch, SubDivision, false, GateOwner, StandingCells, StandingTypes, StandingOwners, Finished).Num() + GateCancelIndices(TypeName, Point, Pitch, SubDivision, false, GateOwner, StandingCells, StandingTypes, StandingOwners, Finished).Num();
		if (CountX != CountY)
			return CountX > CountY;
		// ELROND-1128d: a tie (always the case at SubDivision 1: the gate covers ONE cell on either axis) is broken by the finished pieces of the seat that continue the line just outside the covered span.
		return GateLineNeighbours(Point, Pitch, SubDivision, true, GateOwner, StandingCells, StandingTypes, StandingOwners, Finished) >= GateLineNeighbours(Point, Pitch, SubDivision, false, GateOwner, StandingCells, StandingTypes, StandingOwners, Finished);
	}
	// CELEBORN-1636 (REGLAGE wall_gate_replace, user 2026-12-07: "the gate sits well only if I am pixel on the wall, else it is laid in front, turned 90 degrees"): the point a gate
	// laid at Point is recentred on. Within hol.Wall.GateSnapRadius of the axis of the nearest palisade piece of its seat (finished or a site), the point is projected on that wall's axis (ProjectOnAxis, any
	// direction) and set on the centre of the sub-cell it falls in (the nearest piece's own sub-cell when the projection falls off the wall); farther, or no wall of its seat, the point is kept (the pose as before).
	// One source for the pose (ServerPlaceBuilding), the click on a wall (GateOnWallClick) and the ghost (UHOLWallLineBridge::NativeGateSnapPoint).
	FVector GateSnapPoint(FName TypeName, FVector Point, double Pitch, int SubDivision, int GateOwner, const TArray<FIntPoint>& StandingCells, const TArray<FName>& StandingTypes, const TArray<int>& StandingOwners, const TArray<bool>& Finished)
	{
		const double Radius = double(CVar_WallGateSnapRadius.GetInt());
		if (!IsGateType(TypeName) || Pitch <= 0.0 || Radius <= 0.0)
			return Point;
		int Nearest = -1;
		double NearestSquared = 0.0;
		for (int Standing = 0; Standing < StandingCells.Num() && Standing < StandingTypes.Num() && Standing < StandingOwners.Num(); Standing++)
		{
			if (!GateReplaces(StandingTypes[Standing], StandingOwners[Standing], GateOwner))
				continue;
			const FVector PieceCentre = CellToPoint(StandingCells[Standing], Pitch, Point.Z);
			const double Squared = (Point.X - PieceCentre.X) * (Point.X - PieceCentre.X) + (Point.Y - PieceCentre.Y) * (Point.Y - PieceCentre.Y);
			if (Nearest < 0 || Squared < NearestSquared)
			{
				Nearest = Standing;
				NearestSquared = Squared;
			}
		}
		if (Nearest < 0)
			return Point;
		const FVector Centre = CellToPoint(StandingCells[Nearest], Pitch, Point.Z);
		const FVector Projected = ProjectOnAxis(Point, Centre, WallAxisAt(TypeName, Centre, Pitch, SubDivision, GateOwner, StandingCells, StandingTypes, StandingOwners, Finished));
		const double Across = Math::Sqrt((Point.X - Projected.X) * (Point.X - Projected.X) + (Point.Y - Projected.Y) * (Point.Y - Projected.Y));
		const double Along = Math::Sqrt((Projected.X - Centre.X) * (Projected.X - Centre.X) + (Projected.Y - Centre.Y) * (Projected.Y - Centre.Y));
		if (Across > Radius || Along > Radius) // beside the wall but too far, or past its end by more than the radius
			return Point;
		FIntPoint Cell = FIntPoint(CellOfCoordinate(Projected.X, Pitch), CellOfCoordinate(Projected.Y, Pitch));
		bool bOnWall = false;
		for (int Standing = 0; Standing < StandingCells.Num() && Standing < StandingTypes.Num() && Standing < StandingOwners.Num(); Standing++)
		{
			if (StandingCells[Standing].X == Cell.X && StandingCells[Standing].Y == Cell.Y && GateReplaces(StandingTypes[Standing], StandingOwners[Standing], GateOwner))
				bOnWall = true;
		}
		if (!bOnWall)
			Cell = StandingCells[Nearest];
		return CellToPoint(Cell, Pitch, Point.Z);
	}
	// CELEBORN-1636: the direction (ground plane) of the wall a piece centred at Centre belongs to: the axis a gate laid there lies along (GatePoseAlongX, one rule with the pose).
	// D1042 (walls at a free angle, not coded yet) gives it from the piece's own yaw here; GateSnapPoint and ProjectOnAxis take any direction.
	FVector WallAxisAt(FName TypeName, FVector Centre, double Pitch, int SubDivision, int GateOwner, const TArray<FIntPoint>& StandingCells, const TArray<FName>& StandingTypes, const TArray<int>& StandingOwners, const TArray<bool>& Finished)
	{
		return GatePoseAlongX(TypeName, Centre, Pitch, SubDivision, GateOwner, StandingCells, StandingTypes, StandingOwners, Finished) ? FVector(1.0, 0.0, 0.0) : FVector(0.0, 1.0, 0.0);
	}
	// CELEBORN-1636: the projection of Point on the line through Origin along Direction, on the ground plane (Point's Z kept). Any direction, not only X / Y (D1042 oblique walls).
	FVector ProjectOnAxis(FVector Point, FVector Origin, FVector Direction)
	{
		const double Length = Math::Sqrt(Direction.X * Direction.X + Direction.Y * Direction.Y);
		if (Length <= 0.0)
			return FVector(Origin.X, Origin.Y, Point.Z);
		const double UnitX = Direction.X / Length;
		const double UnitY = Direction.Y / Length;
		const double Along = (Point.X - Origin.X) * UnitX + (Point.Y - Origin.Y) * UnitY;
		return FVector(Origin.X + UnitX * Along, Origin.Y + UnitY * Along, Point.Z);
	}
	// D1043 (CELEBORN-1726): a gate on a wall at a free angle (D1042). bOblique: the wall of its seat nearest the aimed point is turned off the 8 directions (the straight and 45-degree
	// walls keep the sub-cell rules above). bOk: SubDivision consecutive pieces of that wall were found; Point / Yaw = the gate's pose (centre of those pieces, the wall's yaw), Indices = those pieces.
	struct FHOLObliqueGate
	{
		bool bOblique = false;
		bool bOk = false;
		FVector Point;
		double Yaw = 0.0;
		TArray<int> Indices;
	}
	FHOLObliqueGate ObliqueGate(FName TypeName, FVector Point, double Pitch, int SubDivision, int GateOwner, const TArray<FVector>& Centres, const TArray<double>& Yaws, const TArray<FName>& StandingTypes, const TArray<int>& StandingOwners)
	{
		FHOLObliqueGate Answer;
		Answer.Point = Point;
		const int Count = SubDivision < 1 ? 1 : SubDivision;
		const int Num = Math::Min(Math::Min(Centres.Num(), Yaws.Num()), Math::Min(StandingTypes.Num(), StandingOwners.Num()));
		if (!IsGateType(TypeName) || Pitch <= 0.0)
			return Answer;
		const double Radius = Math::Max(double(CVar_WallGateSnapRadius.GetInt()), Pitch * 0.5);
		int Nearest = -1;
		double NearestSquared = 0.0;
		for (int Standing = 0; Standing < Num; Standing++)
		{
			if (!GateReplaces(StandingTypes[Standing], StandingOwners[Standing], GateOwner))
				continue;
			const double Squared = (Point.X - Centres[Standing].X) * (Point.X - Centres[Standing].X) + (Point.Y - Centres[Standing].Y) * (Point.Y - Centres[Standing].Y);
			if (Nearest < 0 || Squared < NearestSquared)
			{
				Nearest = Standing;
				NearestSquared = Squared;
			}
		}
		if (Nearest < 0)
			return Answer;
		// The yaw is read on the piece (D1043): only a straight piece keeps the sub-cell rules (GateSnapPoint / GatePoseAlongX); D1044 (CELEBORN-1746): a 45-degree wall takes this rule too.
		const double Yaw = Yaws[Nearest];
		const double Radians = Math::DegreesToRadians(Yaw);
		if (Math::Abs(Math::Sin(2.0 * Radians)) <= 0.01)
			return Answer;
		const double UnitX = Math::Cos(Radians);
		const double UnitY = Math::Sin(Radians);
		const double Length = Pitch / Math::Max(Math::Abs(UnitX), Math::Abs(UnitY));
		const FVector Origin = Centres[Nearest];
		const double AimAlong = (Point.X - Origin.X) * UnitX + (Point.Y - Origin.Y) * UnitY;
		const double AimAcross = (Point.Y - Origin.Y) * UnitX - (Point.X - Origin.X) * UnitY;
		if (Math::Abs(AimAcross) > Radius || Math::Abs(AimAlong) > Radius + Length * 0.5)
			return Answer; // too far from that wall (hol.Wall.GateSnapRadius): the free pose of before
		Answer.bOblique = true;
		Answer.Yaw = Yaw; // D1044 (CELEBORN-1202): a refused gate (fewer than SubDivision consecutive pieces) is still drawn at the wall's angle, at the aimed point
		// The pieces of that wall: same seat, same yaw (modulo 180), on its line, sorted along it.
		TArray<int> Wall;
		TArray<double> Along;
		for (int Standing = 0; Standing < Num; Standing++)
		{
			if (!GateReplaces(StandingTypes[Standing], StandingOwners[Standing], GateOwner))
				continue;
			const double DX = Centres[Standing].X - Origin.X;
			const double DY = Centres[Standing].Y - Origin.Y;
			if (Math::Abs(Math::Sin(Math::DegreesToRadians(Yaws[Standing] - Yaw))) > 0.01 || Math::Abs(DY * UnitX - DX * UnitY) > Pitch * 0.25)
				continue;
			const double T = DX * UnitX + DY * UnitY;
			int At = Wall.Num();
			while (At > 0 && Along[At - 1] > T)
				At--;
			Wall.Insert(Standing, At);
			Along.Insert(T, At);
		}
		// Count CONSECUTIVE pieces (one piece length apart) holding the nearest one, the run whose middle is nearest the aim.
		const int Self = Wall.FindIndex(Nearest);
		int Best = -1;
		double BestGap = 0.0;
		for (int First = Self - Count + 1; First <= Self; First++)
		{
			if (First < 0 || First + Count > Wall.Num())
				continue;
			bool bConsecutive = true;
			for (int Step = First; Step < First + Count - 1; Step++)
			{
				if (Math::Abs(Along[Step + 1] - Along[Step] - Length) > Length * 0.25)
					bConsecutive = false;
			}
			if (!bConsecutive)
				continue;
			const double Gap = Math::Abs((Along[First] + Along[First + Count - 1]) * 0.5 - AimAlong);
			if (Best < 0 || Gap < BestGap)
			{
				Best = First;
				BestGap = Gap;
			}
		}
		if (Best < 0)
			return Answer;
		double SumX = 0.0;
		double SumY = 0.0;
		for (int Index = Best; Index < Best + Count; Index++)
		{
			Answer.Indices.Add(Wall[Index]);
			SumX += Centres[Wall[Index]].X;
			SumY += Centres[Wall[Index]].Y;
		}
		Answer.bOk = true;
		Answer.Point = FVector(SumX / double(Count), SumY / double(Count), Point.Z);
		Answer.Yaw = Yaw;
		return Answer;
	}
	// D1043: ObliqueGate on the standing buildings (the yaw is read on each piece's actor: the standing cells do not carry it). One source for the pose, the click on a wall and the gate's first work.
	FHOLObliqueGate ObliqueGateOfBuildings(FName TypeName, FVector Point, double Pitch, int SubDivision, int GateOwner, const TArray<AHOLBuilding>& Buildings, const TArray<FName>& StandingTypes, const TArray<int>& StandingOwners)
	{
		TArray<FVector> Centres;
		TArray<double> Yaws;
		TArray<FName> Types;
		for (int Standing = 0; Standing < Buildings.Num() && Standing < StandingTypes.Num(); Standing++)
		{
			const bool bHere = Buildings[Standing] != nullptr;
			Centres.Add(bHere ? Buildings[Standing].GetActorLocation() : FVector::ZeroVector);
			Yaws.Add(bHere ? Buildings[Standing].GetActorRotation().Yaw : 0.0);
			Types.Add(bHere ? StandingTypes[Standing] : NAME_None);
		}
		return ObliqueGate(TypeName, Point, Pitch, SubDivision, GateOwner, Centres, Yaws, Types, StandingOwners);
	}
	// ELROND-1128d: how many finished palisade pieces of the seat touch the span a gate covers along an axis (the sub-cell just before the span and the one just after it).
	int GateLineNeighbours(FVector Point, double Pitch, int SubDivision, bool bAlongX, int GateOwner, const TArray<FIntPoint>& StandingCells, const TArray<FName>& StandingTypes, const TArray<int>& StandingOwners, const TArray<bool>& Finished)
	{
		const FIntPoint Cell = FIntPoint(CellOfCoordinate(Point.X, Pitch), CellOfCoordinate(Point.Y, Pitch));
		TArray<FIntPoint> Covered = GateCells(Cell, bAlongX, SubDivision);
		if (Covered.Num() == 0)
			return 0;
		const FIntPoint First = Covered[0];
		const FIntPoint Last = Covered[Covered.Num() - 1];
		const FIntPoint Before = bAlongX ? FIntPoint(First.X - 1, First.Y) : FIntPoint(First.X, First.Y - 1);
		const FIntPoint After = bAlongX ? FIntPoint(Last.X + 1, Last.Y) : FIntPoint(Last.X, Last.Y + 1);
		int Count = 0;
		for (int Standing = 0; Standing < StandingCells.Num() && Standing < StandingTypes.Num() && Standing < StandingOwners.Num() && Standing < Finished.Num(); Standing++)
		{
			const bool bTouches = (StandingCells[Standing].X == Before.X && StandingCells[Standing].Y == Before.Y) || (StandingCells[Standing].X == After.X && StandingCells[Standing].Y == After.Y);
			if (bTouches && GateReplaces(StandingTypes[Standing], StandingOwners[Standing], GateOwner))
				Count++; // finished or still a site (CELEBORN-1157: the ghost wall continues the line too)
		}
		return Count;
	}
	// hol.Wall.GateAlongLine (CELEBORN-1125d, default 1): the gate follows the drawn line (a drag along X lays it along X, along Y along Y); 0 = perpendicular to the line.
	bool GateAlongX(FVector Start, FVector End)
	{
		const bool bDragAlongX = Math::Abs(End.X - Start.X) >= Math::Abs(End.Y - Start.Y);
		return CVar_WallGateAlongLine.GetInt() != 0 ? bDragAlongX : !bDragAlongX;
	}
	// D898 G10 (ELROND-1128a, PLAN-GRILLE-FINE-1124.md "porte orientee"): the footprint of a gate laid at Point: the box of the sub-cells GateCells says it covers
	// (400x100 along X, 100x400 along Y at pitch 100 / SubDivision 4), world units; a type that is not a gate has an empty box (all 0).
	FHOLWallPieceBox GateFootprint(FName TypeName, FVector Point, double Pitch, int SubDivision, bool bAlongX)
	{
		FHOLWallPieceBox Box;
		if (!IsGateType(TypeName))
			return Box;
		const FIntPoint Cell = FIntPoint(CellOfCoordinate(Point.X, Pitch), CellOfCoordinate(Point.Y, Pitch));
		TArray<FIntPoint> Covered = GateCells(Cell, bAlongX, SubDivision);
		if (Covered.Num() == 0)
			return Box;
		FIntPoint Low = Covered[0];
		FIntPoint High = Covered[0];
		for (int Index = 1; Index < Covered.Num(); Index++)
		{
			Low.X = Math::Min(Low.X, Covered[Index].X);
			Low.Y = Math::Min(Low.Y, Covered[Index].Y);
			High.X = Math::Max(High.X, Covered[Index].X);
			High.Y = Math::Max(High.Y, Covered[Index].Y);
		}
		Box.MinX = double(Low.X) * Pitch;
		Box.MinY = double(Low.Y) * Pitch;
		Box.MaxX = double(High.X + 1) * Pitch;
		Box.MaxY = double(High.Y + 1) * Pitch;
		return Box;
	}
	// The yaw (degrees) a gate along X / along Y is placed at: 0 = the CSV footprint as declared (long side on X), 90 = turned to lie along Y.
	double GateYawDegrees(bool bAlongX)
	{
		return bAlongX ? 0.0 : 90.0;
	}
	// A gate lets its owner's units through (other seats meet a solid building, D691 / D867 neighbours: walls and gates are solid for the enemy).
	bool GatePassesUnit(FName GateType, int GateOwner, int UnitOwner)
	{
		return IsGateType(GateType) && GateOwner >= 0 && GateOwner == UnitOwner;
	}

	FName StoneGateTypeName()
	{
		return n"StoneGate";
	}

	// ARWEN-1030 (Retours\Q-porte-pierre.md, D694 (1) vs D892): hol.Gate.StoneAllies 1 (default A) = the stone gate lets its owner AND its teammates through; 0 = owner alone like the palisade gate.
	bool StoneGateOpensToTeammates()
	{
		return CVar_GateStoneAllies.GetInt() != 0;
	}

	// The passage rule of every gate: the palisade gate = owner alone (D892, unchanged); the stone gate = owner, plus the teammates while hol.Gate.StoneAllies is 1 (D694 (1)).
	// bUnitIsTeammate is read by the caller from the diplomacy (an ex-ally is no teammate, D374). Any other type, a wall included, lets nobody through.
	// The real passage (navigation / collision) is C++ and not wired yet: this is the one rule it will read.
	bool GatePassesUnitOfTeam(FName GateType, int GateOwner, int UnitOwner, bool bUnitIsTeammate)
	{
		if (GateType == StoneGateTypeName())
			return GateOwner >= 0 && (GateOwner == UnitOwner || (bUnitIsTeammate && StoneGateOpensToTeammates()));
		return GatePassesUnit(GateType, GateOwner, UnitOwner);
	}

	// CELEBORN-1216 (BUG wall_gate_replace part 2, user 2026-12-07: "when I click a wall, ghost or not, I must be able to turn it into a gate if there is room"): the answer to a click on a wall.
	struct FHOLGateOnWall
	{
		bool bOk = false;
		int Refusal = 0; // 0 = ok, 1 = no wall of the seat under the click, 2 = no room (the gate would cover another building)
		FVector Point = FVector::ZeroVector; // the gate pose (the clicked cell), as ServerPlaceBuilding takes it
		bool bAlongX = true;
	}

	// A click at Click on a palisade piece of the seat (finished or still a site, the ghost of a wall) answers with the gate pose over it. The axis is GatePoseAlongX and the span GateCells (one source with the pose);
	// there is room when every standing building under the span is a palisade of the seat (GateReplaces: the pose retires the finished ones and cancels the ghost ones, ServerPlaceBuilding), else refusal 2.
	FHOLGateOnWall GateOnWallClick(FVector Click, double Pitch, int SubDivision, int Owner, const TArray<FIntPoint>& StandingCells, const TArray<FName>& StandingTypes, const TArray<int>& StandingOwners, const TArray<bool>& Finished)
	{
		FHOLGateOnWall Answer;
		// CELEBORN-1636: a click NEAR a wall of the seat counts as on it (GateSnapPoint, hol.Wall.GateSnapRadius), as the pose and the ghost.
		const FVector Aimed = GateSnapPoint(GateTypeName(), Click, Pitch, SubDivision, Owner, StandingCells, StandingTypes, StandingOwners, Finished);
		const FIntPoint Cell = FIntPoint(CellOfCoordinate(Aimed.X, Pitch), CellOfCoordinate(Aimed.Y, Pitch));
		bool bWallUnder = false;
		for (int Standing = 0; Standing < StandingCells.Num() && Standing < StandingTypes.Num() && Standing < StandingOwners.Num(); Standing++)
		{
			if (StandingCells[Standing].X == Cell.X && StandingCells[Standing].Y == Cell.Y && GateReplaces(StandingTypes[Standing], StandingOwners[Standing], Owner))
				bWallUnder = true;
		}
		if (!bWallUnder)
		{
			Answer.Refusal = 1;
			return Answer;
		}
		const FVector Pose = CellToPoint(Cell, Pitch, Click.Z);
		Answer.bAlongX = GatePoseAlongX(GateTypeName(), Pose, Pitch, SubDivision, Owner, StandingCells, StandingTypes, StandingOwners, Finished);
		TArray<FIntPoint> Covered = GateCells(Cell, Answer.bAlongX, SubDivision);
		for (int CoveredIndex = 0; CoveredIndex < Covered.Num(); CoveredIndex++)
		{
			for (int Standing = 0; Standing < StandingCells.Num() && Standing < StandingTypes.Num() && Standing < StandingOwners.Num(); Standing++)
			{
				if (StandingCells[Standing].X == Covered[CoveredIndex].X && StandingCells[Standing].Y == Covered[CoveredIndex].Y && !GateReplaces(StandingTypes[Standing], StandingOwners[Standing], Owner))
				{
					Answer.Refusal = 2;
					return Answer;
				}
			}
		}
		Answer.bOk = true;
		Answer.Point = Pose;
		return Answer;
	}}