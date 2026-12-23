// CELEBORN-0935 (D36, D55, D681 (2), D1089; Docs/GDD/Factions/LegionsNoires/SeigneurDamne.md): the grid cell of the Damned Lord's level 10 Great Harvest. The rule is the script's (HOLCommandGridRules, Keys,
// Action, Face); the C++ only carries the kind (EHOLGridCommandKind::GreatHarvest) and the flag of the selection (FHOLGridContextView::bDamnedLord). Every answer here is computed by the rules under test.
// RED on the first commit: the kind and the flag exist but no rule uses them (the cell is empty, the key goes to the orders, the action does nothing).

// Effect: a selection holding the Lord shows the Great Harvest on its cell, ready at the unlock level and greyed under it; without the Lord the cell holds nothing of the kind.
// HeroesOfLiberty.CommandGridAction.GreatHarvestCell
void Test_GreatHarvestCellOfTheLord(FUnitTest& T)
{
	const int Cell = HOLCommandGridRules::GetGreatHarvestCell();
	T.AssertTrue(Cell >= 0 && Cell < HOLCommandGridRules::GetNumCells(), "the Great Harvest has a real cell");
	T.AssertTrue(Cell != HOLCommandGridRules::GetMonkSealCell() && Cell != HOLCommandGridRules::GetKnightChallengeCell() && Cell != HOLCommandGridRules::GetNecroCurseCell()
		&& Cell != HOLCommandGridRules::GetRaiseCorpseCell() && Cell != HOLCommandGridRules::GetRageCell() && Cell != HOLCommandGridRules::GetAttackMoveCell(), "it never shares the cell of another unit button");

	FHOLGridContextView Lord;
	Lord.bOwnUnits = true;
	Lord.bSoldiers = true;
	Lord.bHero = true;
	Lord.bDamnedLord = true;
	Lord.HeroLevel = HOLGreatHarvest::UnlockLevel();
	FHOLGridCommandView Open = HOLCommandGridRules::GetCommand(Lord, Cell);
	T.AssertTrue(Open.Command == EHOLGridCommandKind::GreatHarvest, "the Lord at the unlock level: the cell is the Great Harvest");
	T.AssertFalse(Open.bGreyed, "the Lord at the unlock level: the cell is ready");

	Lord.HeroLevel = HOLGreatHarvest::UnlockLevel() - 1;
	FHOLGridCommandView Locked = HOLCommandGridRules::GetCommand(Lord, Cell);
	T.AssertTrue(Locked.Command == EHOLGridCommandKind::GreatHarvest && Locked.bGreyed, "below the unlock level the cell is shown greyed");

	FHOLGridContextView NoLord;
	NoLord.bOwnUnits = true;
	NoLord.bSoldiers = true;
	NoLord.bHero = true;
	NoLord.HeroLevel = HOLGreatHarvest::UnlockLevel();
	T.AssertTrue(HOLCommandGridRules::GetCommand(NoLord, Cell).Command != EHOLGridCommandKind::GreatHarvest, "without the Lord the cell holds no Great Harvest");

	// The key of the cell goes to the grid (the other keys of a unit selection go to the orders).
	T.AssertTrue(HOLCommandGridKeys::PressKey(Lord, -1, Cell).Target == EHOLGridKeyTargetKind::Grid, "the Lord's key goes to the grid");
}

// Effect: the click on the cell is SENT at once (no aim) with the Lord as caster; a greyed cell or no Lord does nothing; the bridge (what the controller calls) carries the same answer; the face names the cell.
// HeroesOfLiberty.CommandGridAction.GreatHarvestSends
void Test_GreatHarvestCellSendsTheLord(FUnitTest& T)
{
	FHOLGridContextView Lord;
	Lord.bOwnUnits = true;
	Lord.bHero = true;
	Lord.bDamnedLord = true;
	Lord.HeroLevel = HOLGreatHarvest::UnlockLevel();
	FHOLGridCommandView Command = HOLCommandGridRules::GetCommand(Lord, HOLCommandGridRules::GetGreatHarvestCell());
	T.AssertTrue(Command.Command == EHOLGridCommandKind::GreatHarvest, "the chain gives the Great Harvest command for a selection with the Lord");

	FHOLGridActionContext WithLord;
	WithLord.bDamnedLord = true;
	WithLord.DamnedLordUnitId = 14;
	FHOLGridActionView Verdict = HOLCommandGridAction::Decide(WithLord, Command);
	T.AssertTrue(Verdict.Kind == EHOLGridActionKind::Send, "the Lord is selected: the Great Harvest is sent at once, nothing to aim");
	T.AssertEquals(14, Verdict.UnitId, "the caster is the selected Lord");
	T.AssertTrue(Verdict.Report == n"GreatHarvest", "the report names the Great Harvest");

	FHOLGridActionContext NoCaster;
	T.AssertTrue(HOLCommandGridAction::Decide(NoCaster, Command).Kind == EHOLGridActionKind::None, "no Lord selected: nothing happens");
	FHOLGridCommandView Grey = Command;
	Grey.bGreyed = true;
	T.AssertTrue(HOLCommandGridAction::Decide(WithLord, Grey).Kind == EHOLGridActionKind::None, "a greyed cell does nothing");

	TArray<int> Ids;
	Ids.Add(14);
	FHOLGridActionAnswer Answer = HOLGridActionBridgeScript::DecideFromBridge(int(EHOLGridCommandKind::GreatHarvest), 0, false, 0, NAME_None, Ids);
	T.AssertEquals(int(EHOLGridActionKind::Send), Answer.Kind, "the bridge answers Send for the Great Harvest");
	T.AssertEquals(14, Answer.UnitId, "the bridge carries the first selected unit as the Lord");

	FHOLGridFaceFacts Facts;
	FHOLGridCellLookView Face = HOLCommandGridFace::GetCellFace(Command, Facts);
	T.AssertTrue(Face.ReportName == n"GreatHarvest", "the face of the cell is the Great Harvest's");
}

// CELEBORN-0957 (D1089): the cell shows the recharge. Effect: the seconds left (read from the slot's replicated mirror) grey the cell and show under "Moisson"; at 0 the cell is ready and bare. The mirror index is a
// real slot of the table, distinct from the Seal (0) and the Curse (7) of the Legions seat.
// HeroesOfLiberty.CommandGridFace.GreatHarvestRecharge
void Test_GreatHarvestCellShowsTheRecharge(FUnitTest& T)
{
	FHOLGridContextView Lord;
	Lord.bOwnUnits = true;
	Lord.bHero = true;
	Lord.bDamnedLord = true;
	Lord.HeroLevel = HOLGreatHarvest::UnlockLevel();
	const FHOLGridCommandView Command = HOLCommandGridRules::GetCommand(Lord, HOLCommandGridRules::GetGreatHarvestCell());

	FHOLGridFaceFacts Cooling;
	Cooling.CooldownSeconds = 45;
	const FHOLGridCellLookView Waiting = HOLCommandGridFace::GetCellFace(Command, Cooling);
	T.AssertTrue(Waiting.State == EHOLGridFaceState::Greyed, "the recharge greys the cell");
	T.AssertTrue(Waiting.Label.ToString().Contains("45"), "the seconds left are shown under the label");

	FHOLGridFaceFacts Ready;
	const FHOLGridCellLookView Open = HOLCommandGridFace::GetCellFace(Command, Ready);
	T.AssertTrue(Open.State != EHOLGridFaceState::Greyed, "no recharge: the cell is ready");
	T.AssertFalse(Open.Label.ToString().Contains("45"), "no recharge: no seconds under the label");

	const int Index = HOLGreatHarvest::MirrorCooldownIndex();
	T.AssertTrue(Index > 0 && Index < 12 && Index != 7, "the mirror index is a real slot of the table, not the Seal's (0) nor the Curse's (7)");
}
