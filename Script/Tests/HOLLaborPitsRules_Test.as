// Legions tier 1 Fosses de labeur (D1006, HOLLaborPitsRules.as): the Zombie is trained faster and gathers faster once tier 1 option 0 is APPLIED, through
// the real choice chain (HOLSpecialization::Start / Advance) and the real board (ScriptTrainTimeMs). The base figures are the game's own table
// (UnitTypes.csv through HOLAIOrder::ReadAIUnitFigures: 20 s, 0.49 per second); the default values are option A of Retours/Q-fosses-labeur-1157.md.

UHOLSpecializationBoardScript LaborBoard()
{
	UHOLSpecializationBoardScript Board = NewObject(GetTransientPackage(), UHOLSpecializationBoardScript);
	Board.SetSeatFaction(0, int(EHOLFaction::DawnOrder));
	Board.SetSeatFaction(1, int(EHOLFaction::BlackLegions));
	return Board;
}

void LaborChoose(UHOLSpecializationBoardScript Board, int Slot, int Option)
{
	FHOLSpecializationState& State = Board.StateOf(Slot);
	HOLSpecialization::Start(State, 1, Option, 1);
	HOLSpecialization::Advance(State, HOLSpecialization::DelayMs(1), true);
}

int LaborZombieBaseMs()
{
	FHOLAITypeFigures Zombie;
	HOLAIOrder::ReadAIUnitFigures(n"Zombie", Zombie);
	return int(Zombie.BuildTime * 1000.f);
}

// The Zombie of the table forms in 20 s; with the Fosses applied (tier 1 option 0) the board gives 15 s (option A), for the Zombie only.
void Test_LaborPitsTrainTheZombieFaster(FUnitTest& T)
{
	const int BaseMs = LaborZombieBaseMs();
	T.AssertEquals(20000, BaseMs, "the game's table: the Zombie forms in 20 s");
	UHOLSpecializationBoardScript Board = LaborBoard();
	const int Before = Board.ScriptTrainTimeMs(1, n"Zombie", BaseMs, 0, 0);
	T.AssertEquals(20000, Before, "no choice yet: the Zombie keeps its 20 s");
	LaborChoose(Board, 1, 0);
	const int After = Board.ScriptTrainTimeMs(1, n"Zombie", BaseMs, 0, 0);
	T.AssertEquals(15000, After, "Fosses de labeur applied: the Zombie forms in 15 s");
	const int Skeleton = Board.ScriptTrainTimeMs(1, n"Skeleton", 12000, 0, 0);
	T.AssertEquals(12000, Skeleton, "another unit type keeps its time");
	const int Dawn = Board.ScriptTrainTimeMs(0, n"Zombie", BaseMs, 0, 0);
	T.AssertEquals(20000, Dawn, "a Dawn seat is never touched");
}

// The Autel de sang (tier 1 option 1) is the other half of the exclusive choice: no faster Zombie.
void Test_LaborPitsNotWithTheBloodAltar(FUnitTest& T)
{
	UHOLSpecializationBoardScript Board = LaborBoard();
	LaborChoose(Board, 1, 1);
	const int Altar = Board.ScriptTrainTimeMs(1, n"Zombie", LaborZombieBaseMs(), 0, 0);
	T.AssertEquals(20000, Altar, "Autel de sang chosen: the Zombie keeps its 20 s");
}

// The gather rate of the table (0.49) rises by 25 % (0.6125) with the Fosses applied, not without them, not for another faction.
void Test_LaborPitsGatherFaster(FUnitTest& T)
{
	FHOLAITypeFigures Zombie;
	HOLAIOrder::ReadAIUnitFigures(n"Zombie", Zombie);
	const float Base = Zombie.GatherFood;
	UHOLSpecializationBoardScript Board = LaborBoard();
	const float None = HOLLaborPits::ZombieGatherRate(Board.StateOf(1), int(EHOLFaction::BlackLegions), Base);
	T.AssertTrue(Math::IsNearlyEqual(None, Base), "no choice: the table's gather rate");
	LaborChoose(Board, 1, 0);
	const float With = HOLLaborPits::ZombieGatherRate(Board.StateOf(1), int(EHOLFaction::BlackLegions), Base);
	T.AssertTrue(Math::IsNearlyEqual(With, Base * 1.25f, 0.001f), "Fosses applied: +25 % collection");
	const float Dawn = HOLLaborPits::ZombieGatherRate(Board.StateOf(1), int(EHOLFaction::DawnOrder), Base);
	T.AssertTrue(Math::IsNearlyEqual(Dawn, Base), "a seat of another faction is never boosted");
}
