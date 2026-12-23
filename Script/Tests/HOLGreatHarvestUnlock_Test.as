// CELEBORN-1027 (D1089): the Great Harvest cell opens at the level of hol.DamnedLord.GreatHarvestUnlockLevel (default 10 = the sheet). The prototype's hero tops out at level 6, so the scenario
// great_harvest_cell lowers it; the rule (HOLGreatHarvest::Decide) and the grey of the cell (HOLCommandGridRules) both read UnlockLevel().
// RED on the first commit (the cvar exists, UnlockLevel() ignores it). The cvar is set by console command (a file constant is not visible from another script file).

// Effect: a Lord at level 6 is refused with the default (10), accepted once the cvar says 6; the cvar is put back at 10 at the end.
void Test_GreatHarvestUnlockLevelFollowsTheCvar(FUnitTest& T)
{
	System::ExecuteConsoleCommand("hol.DamnedLord.GreatHarvestUnlockLevel 10");
	const FHOLGreatHarvestLaunch AtDefault = HOLGreatHarvest::Decide(6, true, 0, 1000);
	System::ExecuteConsoleCommand("hol.DamnedLord.GreatHarvestUnlockLevel 6");
	const FHOLGreatHarvestLaunch Lowered = HOLGreatHarvest::Decide(6, true, 0, 1000);
	const int Unlock = HOLGreatHarvest::UnlockLevel();
	System::ExecuteConsoleCommand("hol.DamnedLord.GreatHarvestUnlockLevel 10");
	T.AssertFalse(AtDefault.bAccepted, "level 6 is refused while the cell opens at 10");
	T.AssertEquals(HOLGreatHarvest::RefusalLevel(), AtDefault.Refusal, "the refusal is the level one");
	T.AssertTrue(Lowered.bAccepted, "level 6 is accepted once the cell opens at 6");
	T.AssertEquals(6, Unlock, "UnlockLevel() reads the cvar");
}
