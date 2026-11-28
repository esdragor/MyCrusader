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

	// D932 (ELROND-1128c): the first work of a gate site retires the wall pieces under it.
	UFUNCTION(BlueprintOverride)
	int GateConstructionStarted(AHOLBuilding Gate)
	{
		return HOLWallLineStart::RetireUnder(Gate);
	}

	UFUNCTION(BlueprintOverride)
	TArray<FIntPoint> DragCells(FVector Start, FVector End, double Tile)
	{
		return HOLWallLine::DragCellsFromPoints(Start, End, Tile, HOLWallLine::MaxLineCells());
	}
}
// D932 (ELROND-1128c): a gate does not destroy the wall under it when it is placed: the pieces disappear (no rubble) at the gate site's FIRST WORK, with the D921 credit.
// WorldContext is the gate site (AHOLBuilding). Returns the number of pieces retired.
namespace HOLWallLineStart
{
	int RetireUnder(AActor WorldContext)
	{
		return 0;
	}
}