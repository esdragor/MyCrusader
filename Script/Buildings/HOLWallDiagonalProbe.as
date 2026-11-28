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
		BestId = UnitId;
		BestLocation = Location;
	}
	if (BestId < 0)
	{
		HOLScriptLog::LogWarning(n"LogHOLMatch", f"WALLFINE diagonal: no living Peasant of slot {WantedSlot}");
		return;
	}
	const int Crossed = (BestLocation.X - BestLocation.Y) < Offset ? 1 : 0;
	HOLScriptLog::LogDisplay(n"LogHOLMatch", f"WALLFINE diagonal crossed={Crossed} unit #{BestId} at ({BestLocation.X}, {BestLocation.Y}) line x-y {Offset}");
}
const FConsoleCommand HOLWallDiagonalProbeConsole("hol.Wall.DiagonalProbe", n"HOLWallDiagonalProbeCommand");
