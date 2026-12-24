// MIG-C-CommandGrid, lot G1 (SAURON-1119t), trimmed by L3b (HALDIR-1119cd): the script rule of the command grid's content (HOLCommandGridRules) against the C++ constants and
// tables that STAY in C++. The sweeps against the *Native bodies are gone (one source, D836). NOT COMPILED when written.
// Test_CGRAgreementTables: trades, category rows, hero cells, rage cell, cursor, constants. Test_CGRHardValues: the numbers in clear.
// To SEE RED (rouge a voir): in HOLCommandGridRules.as GetCommand, change `Result.bBuy = Cell < GridColumns;` to `Cell > GridColumns` (Test_CGRHardValues goes red),
// or HeroAbilityBanner = 2 to 3, or the rage cell 2 to 3.

// HeroesOfLiberty.CommandGridRules.AgreementTables
void Test_CGRAgreementTables(FUnitTest& T)
{
	int Mismatches = 0;
	FString First = "";
	int NumCells = HOLCommandGridRead::GetNumCells();

	// The trades: every good, buying and selling, the cell and the gain (text and logo), the amounts around zero.
	for (int Good = 0; Good < 4; Good++)
	{
		EHOLResource Resource = EHOLResource(Good);
		for (int Pass = 0; Pass < 2; Pass++)
		{
			bool bBuy = Pass == 0;
			if (HOLCommandGridRules::GetTradeCell(Resource, bBuy) != HOLCommandGridRead::GetTradeCell(Resource, bBuy))
			{
				Mismatches++;
				if (First.IsEmpty())
				{
					First = f"GetTradeCell good {Good} buy {bBuy}";
				}
			}
			for (int Received = -3; Received <= 250; Received += 11)
			{
				FHOLTradeGainView ScriptGain = HOLCommandGridRules::GetTradeGain(Resource, bBuy, Received);
				FHOLTradeGainView NativeGain = HOLCommandGridRead::GetTradeGain(Resource, bBuy, Received);
				if (ScriptGain.Amount != NativeGain.Amount || ScriptGain.Logo != NativeGain.Logo
					|| HOLCommandGridRules::GetTradeGainText(ScriptGain) != HOLCommandGridRead::GetTradeGainText(NativeGain))
				{
					Mismatches++;
					if (First.IsEmpty())
					{
						First = f"GetTradeGain good {Good} buy {bBuy} received {Received}";
					}
				}
			}
		}
	}

	// The categories' rows, the hero cells, the rage cell, the cursor, the constants.
	if (HOLCommandGridRules::GetCategoryRow(EHOLBuildingCategory::Economic) != HOLCommandGridRead::GetCategoryRow(EHOLBuildingCategory::Economic)
		|| HOLCommandGridRules::GetCategoryRow(EHOLBuildingCategory::Military) != HOLCommandGridRead::GetCategoryRow(EHOLBuildingCategory::Military)
		|| HOLCommandGridRules::GetCategoryRow(EHOLBuildingCategory::Technological) != HOLCommandGridRead::GetCategoryRow(EHOLBuildingCategory::Technological))
	{
		Mismatches++;
		if (First.IsEmpty())
		{
			First = "GetCategoryRow";
		}
	}
	for (int Ability = -1; Ability <= 3; Ability++)
	{
		if (HOLCommandGridRules::GetHeroAbilityCell(Ability) != HOLCommandGridRead::GetHeroAbilityCell(Ability))
		{
			Mismatches++;
			if (First.IsEmpty())
			{
				First = f"GetHeroAbilityCell {Ability}";
			}
		}
	}
	T.AssertEquals(1, HOLCommandGridRead::GetHeroAbilityCloseRanks(), "the ability numbers the script rule assumes: the cry is 1");
	T.AssertEquals(2, HOLCommandGridRead::GetHeroAbilityBanner(), "the ability numbers the script rule assumes: the banner is 2");
	if (HOLCommandGridRules::GetRageCell() != HOLCommandGridRead::GetRageCell())
	{
		Mismatches++;
		if (First.IsEmpty())
		{
			First = "GetRageCell";
		}
	}
	for (int Pass = 0; Pass < 4; Pass++)
	{
		bool bArmed = (Pass & 1) != 0;
		bool bPlacing = (Pass & 2) != 0;
		bool bScriptAttack = HOLCommandGridRules::IsAttackCursor(bArmed, bPlacing);
		bool bNativeAttack = HOLCommandGridRead::GetMouseCursor(bArmed, bPlacing) == HOLCommandGridRead::GetCursorCrosshairs();
		if (bScriptAttack != bNativeAttack)
		{
			Mismatches++;
			if (First.IsEmpty())
			{
				First = f"cursor armed {bArmed} placing {bPlacing}";
			}
		}
	}
	if (HOLCommandGridRules::GetGridColumns() != HOLCommandGridRead::GetGridColumns() || HOLCommandGridRules::GetCancelCell() != HOLCommandGridRead::GetCancelCell()
		|| HOLCommandGridRules::GetResearchFirstCell() != HOLCommandGridRead::GetResearchFirstCell() || HOLCommandGridRules::GetNumAges() != HOLCommandGridRead::GetNumAges()
		|| HOLCommandGridRules::GetAttackMoveCell() != HOLCommandGridRead::GetAttackMoveCell() || HOLCommandGridRules::GetStopCell() != HOLCommandGridRead::GetStopCell()
		|| HOLCommandGridRules::GetHoldCell() != HOLCommandGridRead::GetHoldCell() || HOLCommandGridRules::GetDeployCell() != HOLCommandGridRead::GetDeployCell())
	{
		Mismatches++;
		if (First.IsEmpty())
		{
			First = "a constant of the grid differs";
		}
	}
	T.AssertEquals(0, Mismatches, First);
}

// HeroesOfLiberty.CommandGridRules.HardValues
void Test_CGRHardValues(FUnitTest& T)
{
	// The Market: purchases A Z E on the top row, sales Q S D on the second, nothing on the 4th column nor on the third row.
	FHOLGridContextView Market;
	Market.bOwnBuilding = true;
	Market.bBuildingFinished = true;
	Market.bMarket = true;
	FHOLGridCommandView Buy = HOLCommandGridRules::GetCommand(Market, 0);
	T.AssertTrue(Buy.Command == EHOLGridCommandKind::Trade && Buy.Resource == EHOLResource::Food && Buy.bBuy, "Market A: buy Food");
	FHOLGridCommandView Sell = HOLCommandGridRules::GetCommand(Market, 5);
	T.AssertTrue(Sell.Command == EHOLGridCommandKind::Trade && Sell.Resource == EHOLResource::Wood && !Sell.bBuy, "Market S: sell Wood");
	T.AssertTrue(HOLCommandGridRules::GetCommand(Market, 3).Command == EHOLGridCommandKind::None, "Market R: empty (a 4th good does not exist)");
	T.AssertTrue(HOLCommandGridRules::GetCommand(Market, 8).Command == EHOLGridCommandKind::None, "Market W: empty (third row)");
	T.AssertEquals(2, HOLCommandGridRules::GetTradeCell(EHOLResource::Stone, true), "buy Stone: cell E");
	T.AssertEquals(6, HOLCommandGridRules::GetTradeCell(EHOLResource::Stone, false), "sell Stone: cell D");
	T.AssertEquals(-1, HOLCommandGridRules::GetTradeCell(EHOLResource::Gold, true), "Gold is not a traded good");
	FHOLTradeGainView Gain = HOLCommandGridRules::GetTradeGain(EHOLResource::Stone, false, -7);
	T.AssertTrue(Gain.Amount == 0 && Gain.Logo == EHOLResource::Gold, "selling: gold logo, a negative amount counts 0");
	T.AssertTrue(HOLCommandGridRules::GetTradeGainText(HOLCommandGridRules::GetTradeGain(EHOLResource::Wood, true, 12)) == "+12", "gain text +12");

	// A site: only its cancel cell (V, cell 11), and not for a group; a forum down: nothing.
	FHOLGridContextView Site;
	Site.bOwnBuilding = true;
	T.AssertTrue(HOLCommandGridRules::GetCommand(Site, 11).Command == EHOLGridCommandKind::CancelConstruction, "site: V cancels the construction");
	Site.bBuildingGroup = true;
	T.AssertTrue(HOLCommandGridRules::GetCommand(Site, 11).Command == EHOLGridCommandKind::None, "a group of sites: no cancel");

	// The hero: level 1, the cry ready on A, the banner greyed on Z; cooling down: greyed with its seconds.
	FHOLGridContextView Hero;
	Hero.bHero = true;
	Hero.HeroLevel = 1;
	FHOLGridCommandView Cry = HOLCommandGridRules::GetCommand(Hero, 0);
	T.AssertTrue(Cry.Command == EHOLGridCommandKind::HeroAbility && Cry.Ability == 1 && !Cry.bGreyed && Cry.CooldownSeconds == 0, "hero level 1: A the cry, ready");
	T.AssertTrue(HOLCommandGridRules::GetCommand(Hero, 1).bGreyed, "hero level 1: Z the banner, greyed");
	Hero.HeroLevel = 4;
	Hero.HeroCooldownSeconds.Add(0);
	Hero.HeroCooldownSeconds.Add(42);
	Hero.HeroCooldownSeconds.Add(0);
	FHOLGridCommandView Cooling = HOLCommandGridRules::GetCommand(Hero, 0);
	T.AssertTrue(Cooling.bGreyed && Cooling.CooldownSeconds == 42, "hero: the cry cooling down, greyed, 42 s");
	T.AssertFalse(HOLCommandGridRules::GetCommand(Hero, 1).bGreyed, "hero level 4: the banner ready, its cool-down is its own");

	// The rage on E; the orders Q S V D.
	FHOLGridContextView Rage;
	Rage.bRageUnit = true;
	T.AssertTrue(HOLCommandGridRules::GetCommand(Rage, 2).Command == EHOLGridCommandKind::NecroticRage, "rage unit: E the rage");
	FHOLGridContextView Soldiers;
	Soldiers.bOwnUnits = true;
	Soldiers.bSoldiers = true;
	Soldiers.bDeployables = true;
	Soldiers.bDeployedAny = true;
	T.AssertTrue(HOLCommandGridRules::GetOrder(Soldiers, 4).Command == EHOLGridCommandKind::AttackMove, "soldiers: Q attack-move");
	T.AssertTrue(HOLCommandGridRules::GetOrder(Soldiers, 5).Command == EHOLGridCommandKind::Stop, "soldiers: S stop");
	T.AssertTrue(HOLCommandGridRules::GetOrder(Soldiers, 11).Command == EHOLGridCommandKind::Hold, "soldiers: V hold");
	FHOLGridCommandView Deploy = HOLCommandGridRules::GetOrder(Soldiers, 6);
	T.AssertTrue(Deploy.Command == EHOLGridCommandKind::Deploy && Deploy.bPack, "soldiers with deployed machines: D packs");
	Soldiers.bOnlyKings = true;
	T.AssertTrue(HOLCommandGridRules::GetOrder(Soldiers, 4).Command == EHOLGridCommandKind::None && HOLCommandGridRules::GetOrder(Soldiers, 11).Command == EHOLGridCommandKind::None, "kings alone: no attack-move, no hold");
	T.AssertTrue(HOLCommandGridRules::GetOrder(Soldiers, 5).Command == EHOLGridCommandKind::Stop, "kings alone: stop stays");

	// The specialization cells (default cvar 6 and 7): the running option cancels with its time left, the other starts; the name for the report.
	FHOLGridContextView Forum;
	Forum.bOwnBuilding = true;
	Forum.bBuildingFinished = true;
	Forum.bPrimaryForum = true;
	Forum.SpecializationTier = 2;
	Forum.SpecializationPendingOption = 1;
	Forum.SpecializationRemainingMs = 5000;
	FHOLGridCommandView OptionA = HOLCommandGridRules::GetCommand(Forum, HOLCommandGridRead::GetSpecializationCell(0));
	FHOLGridCommandView OptionB = HOLCommandGridRules::GetCommand(Forum, HOLCommandGridRead::GetSpecializationCell(1));
	T.AssertTrue(OptionA.Command == EHOLGridCommandKind::Specialize && OptionA.Tier == 2 && OptionA.Option == 0 && OptionA.RemainingMs == 0, "forum: option A starts");
	T.AssertTrue(OptionB.Command == EHOLGridCommandKind::CancelSpecialization && OptionB.Option == 1 && OptionB.RemainingMs == 5000, "forum: option B (running) cancels, 5000 ms left");
	T.AssertTrue(HOLCommandGridRules::GetReportName(OptionA) == n"SpecializeT2A", "report name SpecializeT2A");
	T.AssertTrue(HOLCommandGridRules::GetReportName(OptionB) == n"CancelSpecializationT2B", "report name CancelSpecializationT2B");

	// The cursor and the ages.
	T.AssertTrue(HOLCommandGridRules::IsAttackCursor(true, false), "Q armed: the attack cursor");
	T.AssertFalse(HOLCommandGridRules::IsAttackCursor(true, true), "placement wins over an armed Q");
	FHOLGridContextView Builders;
	Builders.bBuilders = true;
	T.AssertFalse(HOLCommandGridRules::IsAgeReached(Builders, 1), "age II not reached at the start");
	T.AssertTrue(Math::IsNearlyEqual(HOLCommandGridRules::GetAgePanelOpacity(Builders, 1), 0.55, 0.0001), "a page not open: faded to 0.55");
	T.AssertTrue(Math::IsNearlyEqual(HOLCommandGridRules::GetAgePanelOpacity(Builders, 0), 1.0, 0.0001), "age I: the page whole");
}

// MIG-C-CommandGrid, lot L1a (GALADRIEL-1119cc): the grid extracts of the C++ group-A tests, as script tests on the SCRIPT rule alone (no C++ copy read, no *Answer
// called): the same inputs and the same expected values as HOLRegicideTests.cpp:288-299, HOLVictoryTests.cpp:1197-1204, HOLDamnedWarriorTests.cpp:230-235.
// NOT COMPILED when written. To SEE RED: see the FALSIFICATION of GALADRIEL-1119cc.md (one wrong expected value per test).

// HeroesOfLiberty.CommandGridRules.KingsOnly (HOLRegicideTests.cpp:288-299)
void Test_CGKingsOnly(FUnitTest& T)
{
	FHOLGridContextView Kings;
	Kings.bOwnUnits = true;
	Kings.bSoldiers = true;
	Kings.bOnlyKings = true;
	int AttackMoveCell = HOLCommandGridRules::GetAttackMoveCell();
	int StopCell = HOLCommandGridRules::GetStopCell();
	int HoldCell = HOLCommandGridRules::GetHoldCell();
	FHOLGridCommandView KingsAttackMove = HOLCommandGridRules::GetOrder(Kings, AttackMoveCell);
	FHOLGridCommandView KingsStop = HOLCommandGridRules::GetOrder(Kings, StopCell);
	FHOLGridCommandView KingsHold = HOLCommandGridRules::GetOrder(Kings, HoldCell);
	bool KingsBuildGrid = HOLCommandGridRules::IsBuildGrid(Kings);
	T.AssertTrue(KingsAttackMove.Command == EHOLGridCommandKind::None, "Kings alone: no attack-move");
	T.AssertTrue(KingsStop.Command == EHOLGridCommandKind::Stop, "Kings alone: stop");
	T.AssertTrue(KingsHold.Command == EHOLGridCommandKind::None, "Kings alone: no hold (it would take on enemies in reach)");
	T.AssertFalse(KingsBuildGrid, "Kings alone: no builders' grid");

	FHOLGridContextView Mixed = Kings;
	Mixed.bOnlyKings = false;
	FHOLGridCommandView MixedAttackMove = HOLCommandGridRules::GetOrder(Mixed, AttackMoveCell);
	FHOLGridCommandView MixedHold = HOLCommandGridRules::GetOrder(Mixed, HoldCell);
	T.AssertTrue(MixedAttackMove.Command == EHOLGridCommandKind::AttackMove, "A King with soldiers: the attack-move stays");
	T.AssertTrue(MixedHold.Command == EHOLGridCommandKind::Hold, "A King with soldiers: the hold stays");
}

// HeroesOfLiberty.CommandGridRules.ForumDown (HOLVictoryTests.cpp:1197-1204)
void Test_CGForumDown(FUnitTest& T)
{
	FHOLGridContextView Grid;
	Grid.bOwnBuilding = true;
	Grid.bBuildingFinished = true;
	Grid.Produces.Add(n"Peasant");
	FHOLGridCommandView Standing = HOLCommandGridRules::GetCommand(Grid, 0);
	T.AssertTrue(Standing.Command == EHOLGridCommandKind::Produce, "a forum standing produces");
	Grid.bForumDown = true;
	int CancelCell = HOLCommandGridRules::GetCancelCell();
	FHOLGridCommandView DownFirst = HOLCommandGridRules::GetCommand(Grid, 0);
	FHOLGridCommandView DownCancel = HOLCommandGridRules::GetCommand(Grid, CancelCell);
	T.AssertTrue(DownFirst.Command == EHOLGridCommandKind::None, "a forum down: no production");
	T.AssertTrue(DownCancel.Command == EHOLGridCommandKind::None, "a forum down: nothing to cancel");
}

// HeroesOfLiberty.CommandGridRules.RageButton (HOLDamnedWarriorTests.cpp:230-235)
void Test_CGRageButton(FUnitTest& T)
{
	FHOLGridContextView Selection;
	Selection.bOwnUnits = true;
	Selection.bRageUnit = true;
	int RageCell = HOLCommandGridRules::GetRageCell();
	FHOLGridCommandView WithRage = HOLCommandGridRules::GetCommand(Selection, RageCell);
	T.AssertTrue(WithRage.Command == EHOLGridCommandKind::NecroticRage, "the grid shows the rage button for a selection with a Damned Warrior");
	Selection.bRageUnit = false;
	FHOLGridCommandView WithoutRage = HOLCommandGridRules::GetCommand(Selection, RageCell);
	T.AssertTrue(WithoutRage.Command != EHOLGridCommandKind::NecroticRage, "... and none for another selection");
}

// S1-d (GLORFINDEL-1123o): the Monk's Seal of Light button. The cell is the rule's own (GetMonkSealCell), the selection holds a Monk (bMonkUnit, filled by HOLCommandGrid::NoteSelectedUnitType).
// RED before HOLCommandGridRules.as answers LightSeal.
// HeroesOfLiberty.CommandGridRules.MonkSealButton
void Test_CGMonkSealButton(FUnitTest& T)
{
	FHOLGridContextView Selection;
	Selection.bOwnUnits = true;
	Selection.bMonkUnit = true;
	int SealCell = HOLCommandGridRules::GetMonkSealCell();
	FHOLGridCommandView WithMonk = HOLCommandGridRules::GetCommand(Selection, SealCell);
	T.AssertTrue(WithMonk.Command == EHOLGridCommandKind::LightSeal, "the grid shows the Seal of Light button for a selection with a Monk");
	Selection.bMonkUnit = false;
	FHOLGridCommandView WithoutMonk = HOLCommandGridRules::GetCommand(Selection, SealCell);
	T.AssertTrue(WithoutMonk.Command != EHOLGridCommandKind::LightSeal, "... and none for another selection");
}


// ELROND-1415 (D955 / File:20 item 5): the V cell (Field Chapel, a lane building) is greyed on the builders' grid until the seat's tier 1 lane is the Chapelle de campagne
// (option B = index 1, HOLSpecBuildingUnlock::LaneOfBuilding), through the real chain GetAgeBuilding; a plain building of the same page is never greyed by the lane.
// NOT COMPILED when written (needs the C++ field FHOLGridContextView::FirstTierOption). RED before the rule: the V cell is open whatever the lane.
FHOLGridContextView MakeLaneBuildersContext(int FirstTierOption)
{
	FHOLGridContextView Builders;
	Builders.bBuilders = true;
	Builders.ReachedAge = 0;
	Builders.FirstTierOption = FirstTierOption;
	Builders.BuildableTypes.Add(n"FieldChapel");
	Builders.BuildableCells.Add(11);
	Builders.BuildableAges.Add(0);
	Builders.BuildableTypes.Add(n"Barracks");
	Builders.BuildableCells.Add(5);
	Builders.BuildableAges.Add(0);
	return Builders;
}

// GALADRIEL-1040 (File prio:16, D127/D957): the Damned Pit (Legions, page III, cell 9) is a TIER 2 lane building: greyed unless the seat's tier 2 option is 0
// (Fosse des damnes), through the real chain GetAgeBuilding, even when the age is reached. Needs the C++ field FHOLGridContextView::SecondTierOption.
// RED before the rule: the cell is open whatever the tier 2 option (the grid read only FirstTierOption).
FHOLGridContextView MakeDamnedPitContext(int SecondTierOption)
{
	FHOLGridContextView Builders;
	Builders.bBuilders = true;
	Builders.ReachedAge = 2;
	Builders.SecondTierOption = SecondTierOption;
	Builders.BuildableTypes.Add(n"DamnedPit");
	Builders.BuildableCells.Add(9);
	Builders.BuildableAges.Add(2);
	return Builders;
}

// HeroesOfLiberty.CommandGridRules.DamnedPitGreyedWithoutTier2Pit
void Test_CGRDamnedPitGreyedWithoutTier2Pit(FUnitTest& T)
{
	FHOLGridCommandView NoChoice = HOLCommandGridRules::GetAgeBuilding(MakeDamnedPitContext(-1), 2, 9);
	T.AssertTrue(NoChoice.TypeName == n"DamnedPit" && NoChoice.Command == EHOLGridCommandKind::Build, "no tier 2 choice: the cell still names the Damned Pit");
	T.AssertTrue(NoChoice.bGreyed, "no tier 2 choice: the Damned Pit cell is greyed");
	FHOLGridCommandView Tower = HOLCommandGridRules::GetAgeBuilding(MakeDamnedPitContext(1), 2, 9);
	T.AssertTrue(Tower.bGreyed, "tier 2 = 1 (Tour des necromanciers): the Damned Pit cell stays greyed");
	FHOLGridCommandView Pit = HOLCommandGridRules::GetAgeBuilding(MakeDamnedPitContext(HOLSpecBuildingUnlock::DamnedPitOption), 2, 9);
	T.AssertTrue(!Pit.bGreyed, "tier 2 = 0 (Fosse des damnes): the Damned Pit cell is open");
}

// HeroesOfLiberty.CommandGridRules.FieldChapelGreyedWithoutLaneB
void Test_CGRFieldChapelGreyedWithoutLaneB(FUnitTest& T)
{
	FHOLGridCommandView NoLane = HOLCommandGridRules::GetAgeBuilding(MakeLaneBuildersContext(-1), 0, 11);
	T.AssertTrue(NoLane.TypeName == n"FieldChapel" && NoLane.Command == EHOLGridCommandKind::Build, "no lane chosen: the V cell still names the Field Chapel");
	T.AssertTrue(NoLane.bGreyed, "no lane chosen: the Field Chapel cell is greyed");
	FHOLGridCommandView LaneA = HOLCommandGridRules::GetAgeBuilding(MakeLaneBuildersContext(0), 0, 11);
	T.AssertTrue(LaneA.bGreyed, "lane A (Bastion de l'Aube) chosen: the Field Chapel cell stays greyed");
	FHOLGridCommandView LaneB = HOLCommandGridRules::GetAgeBuilding(MakeLaneBuildersContext(HOLSpecBuildingUnlock::FieldChapelOption), 0, 11);
	T.AssertTrue(!LaneB.bGreyed, "lane B (Chapelle de campagne) chosen: the Field Chapel cell is open");
	FHOLGridCommandView Plain = HOLCommandGridRules::GetAgeBuilding(MakeLaneBuildersContext(-1), 0, 5);
	T.AssertTrue(Plain.TypeName == n"Barracks" && !Plain.bGreyed, "a building that is not a lane building is not greyed by the lane");
}

// GALADRIEL-1254 (File prio:60, D1008): the Tower research cell of a finished building (the Necropolis' technology row, cell 8) is greyed unless the seat's tier 2 option
// is 1 (Tour des necromanciers), through the real chain GetCommand + HOLSpecBuildingUnlock::IsGridResearchOpen. Needs FHOLGridContextView::SecondTierOption filled by the
// building branch of HOLPlayerController::GetGridCommands (C++). RED before the rule: the research cell is never greyed by the lane.
FHOLGridContextView MakeNecropolisContext(int SecondTierOption)
{
	FHOLGridContextView Necropolis;
	Necropolis.bOwnBuilding = true;
	Necropolis.bBuildingFinished = true;
	Necropolis.SecondTierOption = SecondTierOption;
	Necropolis.Researches.Add(n"NecroTower");
	return Necropolis;
}

// HeroesOfLiberty.CommandGridRules.TowerResearchCellGreyedWithoutTier2Tower
void Test_CGRTowerResearchCellGreyedWithoutTier2Tower(FUnitTest& T)
{
	FHOLGridCommandView NoChoice = HOLCommandGridRules::GetCommand(MakeNecropolisContext(-1), HOLCommandGridRules::GetResearchFirstCell());
	T.AssertTrue(NoChoice.Command == EHOLGridCommandKind::Research && NoChoice.TypeName == n"NecroTower", "no tier 2 choice: the research cell still names the Tower");
	T.AssertTrue(NoChoice.bGreyed, "no tier 2 choice: the Tower research cell is greyed");
	FHOLGridCommandView Pit = HOLCommandGridRules::GetCommand(MakeNecropolisContext(HOLSpecBuildingUnlock::DamnedPitOption), HOLCommandGridRules::GetResearchFirstCell());
	T.AssertTrue(Pit.bGreyed, "tier 2 = 0 (Fosse des damnes): the Tower research cell stays greyed");
	FHOLGridCommandView Tower = HOLCommandGridRules::GetCommand(MakeNecropolisContext(HOLSpecBuildingUnlock::NecroTowerOption), HOLCommandGridRules::GetResearchFirstCell());
	T.AssertTrue(!Tower.bGreyed, "tier 2 = 1 (Tour des necromanciers): the Tower research cell is open");
	FHOLGridContextView Plough = MakeNecropolisContext(-1);
	Plough.Researches.Empty();
	Plough.Researches.Add(n"PloughI");
	FHOLGridCommandView Other = HOLCommandGridRules::GetCommand(Plough, HOLCommandGridRules::GetResearchFirstCell());
	T.AssertTrue(Other.Command == EHOLGridCommandKind::Research && !Other.bGreyed, "a technology that is not a lane technology is not greyed by the lane");
}

// HeroesOfLiberty.CommandGridRules.TowerResearchLockFaceSaysTheForumChoice (GALADRIEL-1229, D1008): the greyed Tower research cell says WHY in its tooltip (Forum,
// tier 2, option B) instead of staying silent; the cell comes from the real GetCommand chain, the lock is the same rule as the grid's greying and the server's refusal.
// RED while GetResearchLockFace answers the empty Ready face. To SEE RED again: make it return the empty face.
void Test_CGRTowerResearchLockFaceSaysTheForumChoice(FUnitTest& T)
{
	FHOLGridCommandView NoChoice = HOLCommandGridRules::GetCommand(MakeNecropolisContext(-1), HOLCommandGridRules::GetResearchFirstCell());
	FHOLGridCellLookView NoChoiceFace = HOLCommandGridFace::GetResearchLockFace(NoChoice, -1);
	T.AssertTrue(NoChoiceFace.State == EHOLGridFaceState::Disabled, "no tier 2 choice: the Tower research cell is locked (dark)");
	FString NoChoiceTip = NoChoiceFace.TooltipEffect.ToString();
	T.AssertTrue(NoChoiceTip.Contains("Voie B") && NoChoiceTip.Contains("palier 2"), "no tier 2 choice: the tooltip names the Forum choice, Voie B at tier 2 (" + NoChoiceTip + ")");
	T.AssertEquals(FName("NecroTower"), NoChoiceFace.ReportName, "the report name is the technology");

	FHOLGridCommandView Pit = HOLCommandGridRules::GetCommand(MakeNecropolisContext(HOLSpecBuildingUnlock::DamnedPitOption), HOLCommandGridRules::GetResearchFirstCell());
	FHOLGridCellLookView PitFace = HOLCommandGridFace::GetResearchLockFace(Pit, HOLSpecBuildingUnlock::DamnedPitOption);
	T.AssertTrue(PitFace.State == EHOLGridFaceState::Disabled && PitFace.TooltipEffect.ToString().Contains("Voie B"), "tier 2 = Fosse des damnes: still locked, the tooltip still names Voie B");

	FHOLGridCommandView Tower = HOLCommandGridRules::GetCommand(MakeNecropolisContext(HOLSpecBuildingUnlock::NecroTowerOption), HOLCommandGridRules::GetResearchFirstCell());
	FHOLGridCellLookView TowerFace = HOLCommandGridFace::GetResearchLockFace(Tower, HOLSpecBuildingUnlock::NecroTowerOption);
	T.AssertTrue(TowerFace.State == EHOLGridFaceState::Ready && TowerFace.TooltipEffect.IsEmpty(), "tier 2 = Tour: the cell is open, nothing is added to the tooltip");

	FHOLGridContextView Plough = MakeNecropolisContext(-1);
	Plough.Researches.Empty();
	Plough.Researches.Add(n"PloughI");
	FHOLGridCommandView Other = HOLCommandGridRules::GetCommand(Plough, HOLCommandGridRules::GetResearchFirstCell());
	FHOLGridCellLookView OtherFace = HOLCommandGridFace::GetResearchLockFace(Other, -1);
	T.AssertTrue(OtherFace.State == EHOLGridFaceState::Ready, "a technology that is not a lane technology is never locked by the lane");
}

// GLORFINDEL-1044 (p219, D818 Q-patrol-follow): the patrol is case F (cell 7) of the units' orders panel, for soldiers; a king alone has none; buildings never.
void Test_CGPatrolOnF(FUnitTest& T)
{
	FHOLGridContextView Soldiers;
	Soldiers.bOwnUnits = true;
	Soldiers.bSoldiers = true;
	T.AssertEquals(7, HOLCommandGridRules::GetPatrolCell(), "the patrol is on F: cell 7, last of the second row of the AZERTY grid (A Z E R / Q S D F / W X C V)");
	T.AssertTrue(HOLCommandGridRules::GetOrder(Soldiers, 7).Command == EHOLGridCommandKind::Patrol, "soldiers: F is the patrol");
	T.AssertTrue(HOLCommandGridKeys::PressKey(Soldiers, -1, 7).Target == EHOLGridKeyTargetKind::Orders, "the key F goes to the orders (patrol)");
	FHOLGridContextView Kings = Soldiers;
	Kings.bOnlyKings = true;
	T.AssertTrue(HOLCommandGridRules::GetOrder(Kings, 7).Command == EHOLGridCommandKind::None, "a king alone: no patrol");
	FHOLGridContextView Peasants;
	Peasants.bOwnUnits = true;
	T.AssertTrue(HOLCommandGridRules::GetOrder(Peasants, 7).Command == EHOLGridCommandKind::None, "peasants alone: no patrol (no soldier among the selection)");
	FHOLGridContextView Building = Soldiers;
	Building.bOwnBuilding = true;
	T.AssertTrue(HOLCommandGridRules::GetOrder(Building, 7).Command == EHOLGridCommandKind::None, "a building selected: F is not the patrol");
}

// HALDIR-1217 (D1125, Retours\Q-hero-cells-legions.md option B): ONE merged grid for a hero. The hero keeps Q attack-move, S stop, F patrol, V hold on their cells, his
// abilities (Paladin A Z E; Damned Lord C) keep theirs, and an order's cell yields only when the grid's own command holds it (the necromancer's raise is on V).
void Test_CGHeroKeepsOrders(FUnitTest& T)
{
	FHOLGridContextView Paladin;
	Paladin.bOwnUnits = true;
	Paladin.bSoldiers = true;
	Paladin.bHero = true;
	Paladin.HeroLevel = 4;
	T.AssertTrue(HOLCommandGridRules::GetCommand(Paladin, 0).Command == EHOLGridCommandKind::HeroAbility, "the Paladin: A is his cry");
	T.AssertTrue(HOLCommandGridRules::GetOrder(Paladin, 4).Command == EHOLGridCommandKind::AttackMove, "the Paladin keeps Q attack-move beside his abilities");
	T.AssertTrue(HOLCommandGridRules::GetOrder(Paladin, 5).Command == EHOLGridCommandKind::Stop, "the Paladin keeps S stop");
	T.AssertTrue(HOLCommandGridRules::GetOrder(Paladin, 7).Command == EHOLGridCommandKind::Patrol, "the Paladin keeps F patrol");
	T.AssertTrue(HOLCommandGridRules::GetOrder(Paladin, 11).Command == EHOLGridCommandKind::Hold, "the Paladin keeps V hold (nothing else holds V)");
	T.AssertFalse(HOLCommandGridRules::IsOrderCellTaken(Paladin, 4), "Q is free of the Paladin's abilities");

	FHOLGridContextView Lord = Paladin;
	Lord.bHero = false;
	Lord.bDamnedLord = true;
	Lord.HeroLevel = 10;
	T.AssertTrue(HOLCommandGridRules::GetCommand(Lord, 10).Command == EHOLGridCommandKind::GreatHarvest, "the Damned Lord: C is the Great Harvest");
	T.AssertTrue(HOLCommandGridRules::GetOrder(Lord, 4).Command == EHOLGridCommandKind::AttackMove, "the Damned Lord keeps Q attack-move beside C");
	T.AssertTrue(HOLCommandGridRules::GetOrder(Lord, 11).Command == EHOLGridCommandKind::Hold, "the Damned Lord keeps V hold");

	// The cell is taken: a necromancer selected with the hero holds V (raise corpse); the hold yields, the other orders stay.
	FHOLGridContextView WithNecro = Paladin;
	WithNecro.bNecromancerUnit = true;
	int RaiseCell = HOLCommandGridRules::GetRaiseCorpseCell();
	T.AssertTrue(HOLCommandGridRules::GetCommand(WithNecro, RaiseCell).Command == EHOLGridCommandKind::RaiseCorpse, "the necromancer's raise holds its cell");
	T.AssertTrue(HOLCommandGridRules::IsOrderCellTaken(WithNecro, RaiseCell), "the raise's cell is taken");
	T.AssertTrue(HOLCommandGridRules::GetOrder(WithNecro, RaiseCell).Command == EHOLGridCommandKind::None, "the hold yields the cell the raise holds");
	T.AssertTrue(HOLCommandGridRules::GetOrder(WithNecro, 4).Command == EHOLGridCommandKind::AttackMove, "Q stays beside the necromancer's cells");
	T.AssertTrue(HOLCommandGridRules::GetOrder(WithNecro, 5).Command == EHOLGridCommandKind::Stop, "S stays beside the necromancer's cells");

	// No cell shows two commands at once (the merged grid reads the grid's command first, the order only where it is none).
	int Doubles = 0;
	for (int Cell = 0; Cell < HOLCommandGridRules::GetNumCells(); Cell++)
	{
		FHOLGridCommandView OwnCommand = HOLCommandGridRules::GetCommand(WithNecro, Cell);
		FHOLGridCommandView Order = HOLCommandGridRules::GetOrder(WithNecro, Cell);
		if (OwnCommand.Command != EHOLGridCommandKind::None && Order.Command != EHOLGridCommandKind::None)
		{
			Doubles++;
		}
	}
	T.AssertEquals(0, Doubles, "the merged grid never puts a command and an order on one cell");
}
