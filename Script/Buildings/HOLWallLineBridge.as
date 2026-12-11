// The C++ controller's read of the wall-line rule for the drag gesture (F4, HALDIR-1120j, D839). UHOLWallLineBridge
// (Source/HeroesOfLiberty/Player/HOLWallLineBridge.h) finds this class from AHOLPlayerController (placement drag). Envelopes only: each override is one
// call of HOLWallLineRules.as, the single source of the rule (the cap included: hol.Wall.MaxLineCells).
class UHOLWallLineBridgeScript : UHOLWallLineBridge
{
	UFUNCTION(BlueprintOverride)
	bool IsWallType(FName TypeName)
	{
		return HOLWallLine::IsWallType(TypeName);
	}

	UFUNCTION(BlueprintOverride)
	bool GateReplaces(FName GateType, FName ExistingType, int ExistingOwner, int GateOwner)
	{
		return HOLWallLine::IsGateType(GateType) && HOLWallLine::GateReplaces(ExistingType, ExistingOwner, GateOwner);
	}

	UFUNCTION(BlueprintOverride)
	bool GatePassesUnit(FName GateType, int GateOwner, int UnitOwner)
	{
		return HOLWallLine::GatePassesUnit(GateType, GateOwner, UnitOwner);
	}

	UFUNCTION(BlueprintOverride)
	TArray<double> GateFootprint(FName GateType, FVector Point, double Pitch, int SubDivision, bool bAlongX)
	{
		HOLWallLine::FHOLWallPieceBox Box = HOLWallLine::GateFootprint(GateType, Point, Pitch, SubDivision, bAlongX);
		TArray<double> Corners;
		if (Box.MaxX > Box.MinX && Box.MaxY > Box.MinY)
		{
			Corners.Add(Box.MinX);
			Corners.Add(Box.MinY);
			Corners.Add(Box.MaxX);
			Corners.Add(Box.MaxY);
		}
		return Corners;
	}

	UFUNCTION(BlueprintOverride)
	bool GateAlongX(FName GateType, FVector Point, double Pitch, int SubDivision, int GateOwner, const TArray<FIntPoint>& Cells, const TArray<FName>& Types, const TArray<int>& Owners, const TArray<bool>& Finished)
	{
		return HOLWallLine::GatePoseAlongX(GateType, Point, Pitch, SubDivision, GateOwner, Cells, Types, Owners, Finished);
	}

	// D1043 / D1044 (CELEBORN-1746): the ghost of a gate on a wall of its seat that is not straight takes the server's pose (HOLWallLine::ObliqueGateOfBuildings, one rule):
	// state 0 (not such a wall) / 1 (laid) / 2 (refused: fewer consecutive pieces), X, Y, Z, Yaw.
	UFUNCTION(BlueprintOverride)
	TArray<double> ObliqueGate(FName GateType, FVector Point, double Pitch, int SubDivision, int GateOwner, const TArray<AHOLBuilding>& Buildings, const TArray<FName>& Types, const TArray<int>& Owners)
	{
		HOLWallLine::FHOLObliqueGate Gate = HOLWallLine::ObliqueGateOfBuildings(GateType, Point, Pitch, SubDivision, GateOwner, Buildings, Types, Owners);
		TArray<double> Answer;
		Answer.Add(!Gate.bOblique ? 0.0 : (Gate.bOk ? 1.0 : 2.0));
		Answer.Add(Gate.Point.X);
		Answer.Add(Gate.Point.Y);
		Answer.Add(Gate.Point.Z);
		Answer.Add(Gate.Yaw);
		return Answer;
	}

	// CELEBORN-1636: the ghost of a gate aimed near a wall of its seat sits where the server will lay it (HOLWallLine::GateSnapPoint, one rule).
	UFUNCTION(BlueprintOverride)
	FVector GateSnapPoint(FName GateType, FVector Point, double Pitch, int SubDivision, int GateOwner, const TArray<FIntPoint>& Cells, const TArray<FName>& Types, const TArray<int>& Owners, const TArray<bool>& Finished)
	{
		return HOLWallLine::GateSnapPoint(GateType, Point, Pitch, SubDivision, GateOwner, Cells, Types, Owners, Finished);
	}

	// D932 (ELROND-1128c): the first work of a gate site retires the wall pieces under it.
	UFUNCTION(BlueprintOverride)
	int GateConstructionStarted(AHOLBuilding Gate, int SubDivision, double Pitch, const TArray<FIntPoint>& Cells, const TArray<FName>& Types, const TArray<int>& Owners, const TArray<AHOLBuilding>& Buildings, const TArray<bool>& Finished)
	{
		int GateIndex = -1;
		for (int Standing = 0; Standing < Buildings.Num(); Standing++)
		{
			if (Buildings[Standing] == Gate)
				GateIndex = Standing;
		}
		if (GateIndex < 0 || !HOLWallLine::IsGateType(Types[GateIndex]))
			return 0;
		// D1043 (CELEBORN-1726): a gate on a wall at a free angle retires the consecutive pieces HOLWallLine::ObliqueGate gives at its own place (the finished ones; the sites were cancelled at the pose).
		HOLWallLine::FHOLObliqueGate Oblique = HOLWallLine::ObliqueGateOfBuildings(Types[GateIndex], Gate.GetActorLocation(), Pitch, SubDivision, Owners[GateIndex], Buildings, Types, Owners);
		if (Oblique.bOblique && Oblique.bOk)
		{
			TArray<AHOLBuilding> ObliquePieces;
			for (int ObliqueIndex = 0; ObliqueIndex < Oblique.Indices.Num(); ObliqueIndex++)
			{
				if (Oblique.Indices[ObliqueIndex] < Finished.Num() && Finished[Oblique.Indices[ObliqueIndex]])
					ObliquePieces.Add(Buildings[Oblique.Indices[ObliqueIndex]]);
			}
			const int ObliqueRemoved = HOLRpcBridge::RetireBuildingsForGate(ObliquePieces, HOLWallLine::GateRetireRefundPercent(Types[GateIndex]));
			Log(n"LogHOLMatch", f"Gate construction started: retires {ObliqueRemoved} palisade pieces (oblique wall, yaw {int(Oblique.Yaw)}, {Oblique.Indices.Num()} found, sub-division {SubDivision})");
			return ObliqueRemoved;
		}
		// The axis is the one the site was laid at (yaw 0 = along X, 90 = along Y).
		const double Turn = Math::Abs(Math::Fmod(Gate.GetActorRotation().Yaw, 180.0));
		const bool bAlongX = Turn < 45.0 || Turn > 135.0;
		TArray<int> ToRetire = HOLWallLine::GateRetireIndices(Types[GateIndex], Gate.GetActorLocation(), Pitch, SubDivision, bAlongX, Owners[GateIndex], Cells, Types, Owners, Finished);
		// D1003: ONE call for all the pieces, the refund is taken on the total PAID (rounded down), never per piece.
		TArray<AHOLBuilding> Pieces;
		for (int RetireIndex = 0; RetireIndex < ToRetire.Num(); RetireIndex++)
			Pieces.Add(Buildings[ToRetire[RetireIndex]]);
		const int Removed = HOLRpcBridge::RetireBuildingsForGate(Pieces, HOLWallLine::GateRetireRefundPercent(Types[GateIndex]));
		Log(n"LogHOLMatch", f"Gate construction started: retires {Removed} palisade pieces (gate cell {Cells[GateIndex].X},{Cells[GateIndex].Y}, along X {bAlongX}, {ToRetire.Num()} found, sub-division {SubDivision})");
		return Removed;
	}
	UFUNCTION(BlueprintOverride)
	TArray<FIntPoint> DragCells(FVector Start, FVector End, double Tile)
	{
		return HOLWallLine::DragCellsFromPoints(Start, End, Tile, HOLWallLine::MaxLineCells());
	}
}
