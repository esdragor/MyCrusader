// D917 (CELEBORN-1128a): hol.Wall.DiagonalProbe <Offset> <Slot> writes "WALLFINE diagonal crossed=<0|1> unit #<id> at (x, y)" for the NEWEST living Peasant of that slot (highest id: the scenario spawns
// the measured Peasant last). The diagonal line lies on x - y = Offset; the Peasant started on the side x - y > Offset (south-east), so crossed=1 when x - y < Offset. A measure, not a choice:
// the scenario asserts what it read (scenario wall_fine_diagonal). Same shape as hol.Wall.GapProbe (HOLControllerCommands.as).
void HOLWallDiagonalProbeCommand(const TArray<FString>& Args)
{
	if (Args.Num() < 2 || !HOLControllerCommands::IsNumber(Args[0]) || !HOLControllerCommands::IsNumber(Args[1]))
	{
		HOLScriptLog::LogWarning(n"LogHOLMatch", "Usage: hol.Wall.DiagonalProbe <Offset> <Slot>");
		return;
	}
	const float Offset = HOLControllerCommands::ParseReal(Args[0]);
	const int WantedSlot = int(HOLControllerCommands::ParseReal(Args[1]));
	// CELEBORN-1128b: optional 3rd and 4th arguments <RefX> <RefY> = where the measured Peasant stands: the Peasant of the slot NEAREST to that point is measured, and none within 30 m of it = the measured
	// Peasant is gone (killed): the probe then prints no crossed= line (the scenario's waitlog times out = red) instead of reading some other Peasant of the slot (1128a read the AI's gatherer 200 m away).
	const bool HasRef = Args.Num() >= 4 && HOLControllerCommands::IsNumber(Args[2]) && HOLControllerCommands::IsNumber(Args[3]);
	const float RefX = HasRef ? HOLControllerCommands::ParseReal(Args[2]) : 0.0;
	const float RefY = HasRef ? HOLControllerCommands::ParseReal(Args[3]) : 0.0;
	float BestDistance = 1000000000.0;
	int BestId = -1;
	FVector BestLocation = FVector::ZeroVector;
	for (int UnitId = 1; UnitId < 4096; UnitId++)
	{
		if (!HOLUnitScript::IsUnitAlive(UnitId))
			continue;
		if (HOLUnitScript::GetUnitType(UnitId) != n"Peasant")
			continue;
		int Slot = -1;
		if (!HOLUnitScript::GetUnitOwner(UnitId, Slot) || Slot != WantedSlot)
			continue;
		FVector Location;
		if (!HOLUnitScript::GetUnitLocation(UnitId, Location))
			continue;
		if (HasRef)
		{
			const float Distance = FVector2D(Location.X - RefX, Location.Y - RefY).Size();
			if (Distance > 3000.0 || Distance >= BestDistance)
				continue;
			BestDistance = Distance;
		}
		BestId = UnitId;
		BestLocation = Location;
	}
	if (BestId < 0)
	{
		HOLScriptLog::LogWarning(n"LogHOLMatch", f"WALLFINE diagonal: no living Peasant of slot {WantedSlot}");
		return;
	}
	// CELEBORN-1657 (D1042, walls at a free angle): optional 5th and 6th arguments <A> <B>: the line is A x + B y = Offset (default 1, -1: the 45-degree line x - y = Offset).
	const bool HasLine = Args.Num() >= 6 && HOLControllerCommands::IsNumber(Args[4]) && HOLControllerCommands::IsNumber(Args[5]);
	const float A = HasLine ? HOLControllerCommands::ParseReal(Args[4]) : 1.0;
	const float B = HasLine ? HOLControllerCommands::ParseReal(Args[5]) : -1.0;
	int Crossed = (A * BestLocation.X + B * BestLocation.Y) < Offset ? 1 : 0;
	// CELEBORN-1726: optional 7th to 10th arguments <X0> <Y0> <X1> <Y1> = the ends of the wall (the drag): a Peasant past an end went AROUND the wall, not through it (CELEBORN-1657 saw
	// crossed=1 at 2 m past the east end: 3 s at 8 m/s is enough to walk round it). Only a Peasant whose projection falls on the segment counts as crossed.
	const bool HasEnds = Args.Num() >= 10 && HOLControllerCommands::IsNumber(Args[6]) && HOLControllerCommands::IsNumber(Args[7]) && HOLControllerCommands::IsNumber(Args[8]) && HOLControllerCommands::IsNumber(Args[9]);
	if (HasEnds && Crossed == 1)
	{
		const float X0 = HOLControllerCommands::ParseReal(Args[6]);
		const float Y0 = HOLControllerCommands::ParseReal(Args[7]);
		const float SegmentX = HOLControllerCommands::ParseReal(Args[8]) - X0;
		const float SegmentY = HOLControllerCommands::ParseReal(Args[9]) - Y0;
		const float SquaredLength = SegmentX * SegmentX + SegmentY * SegmentY;
		const float Along = SquaredLength > 0.0 ? ((BestLocation.X - X0) * SegmentX + (BestLocation.Y - Y0) * SegmentY) / SquaredLength : 0.0;
		if (Along < 0.0 || Along > 1.0)
		{
			Crossed = 0;
			HOLScriptLog::LogDisplay(n"LogHOLMatch", f"WALLFINE diagonal: unit #{BestId} is past an end of the wall (along {Along}): went around it, not through");
		}
	}
	HOLScriptLog::LogDisplay(n"LogHOLMatch", f"WALLFINE diagonal crossed={Crossed} unit #{BestId} at ({BestLocation.X}, {BestLocation.Y}) line x-y {Offset}");
}
const FConsoleCommand HOLWallDiagonalProbeConsole("hol.Wall.DiagonalProbe", n"HOLWallDiagonalProbeCommand");
