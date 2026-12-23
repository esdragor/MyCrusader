// GLORFINDEL-1125ma (ENONCES-1125m G-1 / G-2): the verdict of a click on a grid cell (HOLCommandGridAction::Decide), through the real chain: the command comes
// from HOLCommandGridRules::GetCommand / GetOrder (never written by hand), the verdict is asserted (kind, mode, range, caster). NOT COMPILED when written.
// RED before Decide answers (the stub answers None for everything). To SEE RED again: make Decide return None for LightSeal.

// HeroesOfLiberty.CommandGridAction.LightSeal
void Test_CGALightSeal(FUnitTest& T)
{
	FHOLGridContextView Selection;
	Selection.bOwnUnits = true;
	Selection.bMonkUnit = true;
	int SealCell = HOLCommandGridRules::GetMonkSealCell();
	FHOLGridCommandView Command = HOLCommandGridRules::GetCommand(Selection, SealCell);
	T.AssertTrue(Command.Command == EHOLGridCommandKind::LightSeal, "the chain gives the Seal of Light command for a selection with a Monk");

	FHOLGridActionContext WithMonk;
	WithMonk.bMonkUnit = true;
	WithMonk.MonkUnitId = 7;
	FHOLGridActionView Verdict = HOLCommandGridAction::Decide(WithMonk, Command);
	T.AssertTrue(Verdict.Kind == EHOLGridActionKind::Arm, "a Monk is selected: the Seal arms the ground click");
	int SealAim = HOLCommandGridAction::GetAimSeal();
	T.AssertEquals(SealAim, Verdict.AimMode, "the armed mode is the Seal's");
	T.AssertEquals(800, Verdict.RangeCm, "UnitAbilities.csv: the Seal is thrown from 8 m (800 cm) at most");
	T.AssertEquals(7, Verdict.UnitId, "the caster is the selected Monk");

	FHOLGridActionContext NoMonk;
	FHOLGridActionView Refused = HOLCommandGridAction::Decide(NoMonk, Command);
	T.AssertTrue(Refused.Kind == EHOLGridActionKind::None, "no Monk selected: nothing happens");

	FHOLGridCommandView Grey = Command;
	Grey.bGreyed = true;
	FHOLGridActionView GreyVerdict = HOLCommandGridAction::Decide(WithMonk, Grey);
	T.AssertTrue(GreyVerdict.Kind == EHOLGridActionKind::None, "a greyed Seal does nothing");
}

// HeroesOfLiberty.CommandGridAction.HeroAbility
void Test_CGAHeroAbility(FUnitTest& T)
{
	FHOLGridContextView Hero;
	Hero.bOwnUnits = true;
	Hero.bHero = true;
	Hero.HeroLevel = 99;
	Hero.HeroCooldownSeconds.Add(0);
	Hero.HeroCooldownSeconds.Add(0);
	Hero.HeroCooldownSeconds.Add(0);
	FHOLGridActionContext Nothing;

	FHOLGridCommandView CloseRanks = HOLCommandGridRules::GetCommand(Hero, HOLCommandGridRules::GetHeroAbilityCell(1));
	FHOLGridActionView CloseVerdict = HOLCommandGridAction::Decide(Nothing, CloseRanks);
	T.AssertTrue(CloseVerdict.Kind == EHOLGridActionKind::Send, "Close Ranks (no ground) is sent at once");

	FHOLGridCommandView Banner = HOLCommandGridRules::GetCommand(Hero, HOLCommandGridRules::GetHeroAbilityCell(2));
	FHOLGridActionView BannerVerdict = HOLCommandGridAction::Decide(Nothing, Banner);
	T.AssertTrue(BannerVerdict.Kind == EHOLGridActionKind::Arm, "the Banner arms the ground click");
	int BannerAim = HOLCommandGridAction::GetAimBanner();
	T.AssertEquals(BannerAim, BannerVerdict.AimMode, "the armed mode is the Banner's");

	Hero.HeroCooldownSeconds[1] = 30;
	FHOLGridCommandView Cooling = HOLCommandGridRules::GetCommand(Hero, HOLCommandGridRules::GetHeroAbilityCell(1));
	T.AssertTrue(Cooling.bGreyed, "the chain greys Close Ranks while it cools down");
	FHOLGridActionView CoolingVerdict = HOLCommandGridAction::Decide(Nothing, Cooling);
	T.AssertTrue(CoolingVerdict.Kind == EHOLGridActionKind::Refuse, "a greyed hero ability is refused (the player keeps his notice)");
	T.AssertEquals(n"cry", CoolingVerdict.Report, "the refusal of Close Ranks is told as the cry");
}

// HeroesOfLiberty.CommandGridAction.OrdersAndSweep
// Every command kind of the grid (a sweep of EHOLGridCommandKind) has a verdict, except None and the three of G-5 (Produce, Research, Trade).
void Test_CGAOrdersAndSweep(FUnitTest& T)
{
	FHOLGridContextView Units;
	Units.bOwnUnits = true;
	Units.bSoldiers = true;
	Units.bDeployables = true;
	FHOLGridCommandView AttackMove = HOLCommandGridRules::GetOrder(Units, HOLCommandGridRules::GetAttackMoveCell());
	FHOLGridActionContext Nothing;
	FHOLGridActionView AttackVerdict = HOLCommandGridAction::Decide(Nothing, AttackMove);
	T.AssertTrue(AttackVerdict.Kind == EHOLGridActionKind::Arm, "attack-move arms the ground click");
	int AttackAim = HOLCommandGridAction::GetAimAttackMove();
	T.AssertEquals(AttackAim, AttackVerdict.AimMode, "the armed mode is the attack-move's");

	FHOLGridCommandView Stop = HOLCommandGridRules::GetOrder(Units, HOLCommandGridRules::GetStopCell());
	FHOLGridActionView StopVerdict = HOLCommandGridAction::Decide(Nothing, Stop);
	T.AssertTrue(StopVerdict.Kind == EHOLGridActionKind::Send, "Stop is sent");

	FHOLGridActionContext WithMonk;
	WithMonk.bMonkUnit = true;
	WithMonk.MonkUnitId = 3;
	int Silent = 0;
	FString First = "";
	for (int Index = 1; Index <= 15; Index++)
	{
		EHOLGridCommandKind Kind = EHOLGridCommandKind(Index);
		if (Kind == EHOLGridCommandKind::Produce || Kind == EHOLGridCommandKind::Research || Kind == EHOLGridCommandKind::Trade)
		{
			continue;
		}
		FHOLGridCommandView Command;
		Command.Command = Kind;
		Command.Ability = 1;
		FHOLGridActionView Verdict = HOLCommandGridAction::Decide(WithMonk, Command);
		if (Verdict.Kind == EHOLGridActionKind::None)
		{
			Silent++;
			if (First.IsEmpty())
			{
				First = f"kind {Index}";
			}
		}
	}
	T.AssertEquals(0, Silent, f"every command kind has a verdict (first silent: {First})");

	FHOLGridCommandView Nothing2;
	FHOLGridActionView NoneVerdict = HOLCommandGridAction::Decide(WithMonk, Nothing2);
	T.AssertTrue(NoneVerdict.Kind == EHOLGridActionKind::None, "the empty cell does nothing");
}

FHOLResources CGAXRes(int Food, int Wood, int Stone, int Gold)
{
	FHOLResources Out;
	Out.Food = Food;
	Out.Wood = Wood;
	Out.Stone = Stone;
	Out.Gold = Gold;
	return Out;
}

// HeroesOfLiberty.CommandGridAction.BuildRefused (GLORFINDEL-1125mb: Build's resource refusal, CheckBuildAnswer)
void Test_CGABuildRefused(FUnitTest& T)
{
	FHOLGridCommandView Build;
	Build.Command = EHOLGridCommandKind::Build;
	FHOLGridActionContext Nothing;
	FHOLGridCostFacts Poor;
	Poor.Stock = CGAXRes(500, 50, 500, 500);
	Poor.Cost = CGAXRes(0, 100, 0, 0);
	FHOLGridActionView Refused = HOLCommandGridAction::DecideCosted(Nothing, Poor, Build);
	T.AssertTrue(Refused.Kind == EHOLGridActionKind::Refuse, "50 wood for a 100-wood building: the click is refused, no placement");
	T.AssertTrue(Refused.Feedback.Kind == EHOLCommandFeedbackKind::NotEnoughResources, "the refusal says not enough resources");
	T.AssertTrue(Refused.Feedback.Resource == EHOLResource::Wood, "the missing resource is the wood");

	FHOLGridCostFacts Rich = Poor;
	Rich.Stock = CGAXRes(500, 100, 500, 500);
	FHOLGridActionView Placed = HOLCommandGridAction::DecideCosted(Nothing, Rich, Build);
	T.AssertTrue(Placed.Kind == EHOLGridActionKind::Place, "exactly the cost in stock: the building is placed");
}

// HeroesOfLiberty.CommandGridAction.ProduceResearchTrade (G-2 rest: the three kinds of G-5 have a verdict)
void Test_CGAProduceResearchTrade(FUnitTest& T)
{
	FHOLGridActionContext Nothing;
	FHOLGridCostFacts Facts;
	Facts.Stock = CGAXRes(500, 500, 500, 500);
	Facts.Cost = CGAXRes(50, 0, 0, 0);
	Facts.QueueLength = 0;
	Facts.MaxQueue = 5;
	Facts.PopulationUsed = 1;
	Facts.PopulationCap = 10;

	FHOLGridCommandView Produce;
	Produce.Command = EHOLGridCommandKind::Produce;
	FHOLGridActionView Queued = HOLCommandGridAction::DecideCosted(Nothing, Facts, Produce);
	T.AssertTrue(Queued.Kind == EHOLGridActionKind::Send, "an affordable unit with room in the queue is sent to the building");

	FHOLGridCostFacts Full = Facts;
	Full.QueueLength = 5;
	FHOLGridActionView FullVerdict = HOLCommandGridAction::DecideCosted(Nothing, Full, Produce);
	T.AssertTrue(FullVerdict.Kind == EHOLGridActionKind::Refuse, "a full queue refuses");
	T.AssertTrue(FullVerdict.Feedback.Kind == EHOLCommandFeedbackKind::QueueFull, "the refusal says queue full");

	FHOLGridCostFacts Broke = Facts;
	Broke.Stock = CGAXRes(10, 500, 500, 500);
	FHOLGridActionView BrokeVerdict = HOLCommandGridAction::DecideCosted(Nothing, Broke, Produce);
	T.AssertTrue(BrokeVerdict.Kind == EHOLGridActionKind::Refuse, "10 food for a 50-food unit refuses");
	T.AssertTrue(BrokeVerdict.Feedback.Resource == EHOLResource::Food, "the missing resource is the food");

	FHOLGridCostFacts Crowded = Facts;
	Crowded.PopulationUsed = 10;
	FHOLGridActionView CrowdedVerdict = HOLCommandGridAction::DecideCosted(Nothing, Crowded, Produce);
	T.AssertTrue(CrowdedVerdict.Kind == EHOLGridActionKind::Send, "a full population only waits in the queue (Blocks): still sent");

	FHOLGridCommandView Research;
	Research.Command = EHOLGridCommandKind::Research;
	FHOLGridActionView ResearchVerdict = HOLCommandGridAction::Decide(Nothing, Research);
	T.AssertTrue(ResearchVerdict.Kind == EHOLGridActionKind::Send, "a research is sent to the building");

	FHOLGridCommandView Trade;
	Trade.Command = EHOLGridCommandKind::Trade;
	FHOLGridActionView TradeVerdict = HOLCommandGridAction::Decide(Nothing, Trade);
	T.AssertTrue(TradeVerdict.Kind == EHOLGridActionKind::Send, "a market trade is sent");
}
// D923 (FARAMIR-1126m3): the Knight's Defi button. The chain gives the KnightChallenge command at the cell GetKnightChallengeCell (W, cell 8, D997) for a selection with a Virtuous Knight;
// the verdict is a Send (no aim) carrying the ability id of HOLUnitAbilityTable and the Knight as caster; a greyed (cooling down) Defi does nothing; without a Knight, nothing.
// HeroesOfLiberty.CommandGridAction.KnightChallenge
void Test_CGAKnightChallenge(FUnitTest& T)
{
	FHOLGridContextView Selection;
	Selection.bOwnUnits = true;
	Selection.bKnightUnit = true;
	int ChallengeCell = HOLCommandGridRules::GetKnightChallengeCell();
	FHOLGridCommandView Command = HOLCommandGridRules::GetCommand(Selection, ChallengeCell);
	T.AssertTrue(Command.Command == EHOLGridCommandKind::KnightChallenge, "the chain gives the Knight's Defi command for a selection with a Virtuous Knight");
	T.AssertTrue(ChallengeCell != HOLCommandGridRules::GetMonkSealCell(), "the Defi never shares the cell of the Seal");

	FHOLGridActionContext WithKnight;
	WithKnight.bKnightUnit = true;
	WithKnight.KnightUnitId = 9;
	FHOLGridActionView Verdict = HOLCommandGridAction::Decide(WithKnight, Command);
	T.AssertTrue(Verdict.Kind == EHOLGridActionKind::Send, "a Knight is selected: the Defi is sent at once, nothing to aim");
	T.AssertEquals(HOLUnitAbilityTable::KnightChallenge, Verdict.AbilityId, "the ability id is the table's");
	T.AssertEquals(9, Verdict.UnitId, "the caster is the selected Knight");

	FHOLGridActionContext NoKnight;
	FHOLGridActionView Refused = HOLCommandGridAction::Decide(NoKnight, Command);
	T.AssertTrue(Refused.Kind == EHOLGridActionKind::None, "no Knight selected: nothing happens");

	FHOLGridCommandView Grey = Command;
	Grey.bGreyed = true;
	FHOLGridActionView GreyVerdict = HOLCommandGridAction::Decide(WithKnight, Grey);
	// SAURON-2037 (D1079): a Defi cooling down is still SENT, so the server can tell the player why it does not start (the refusal notice); it is no longer silent.
	T.AssertTrue(GreyVerdict.Kind == EHOLGridActionKind::Send, "a Defi cooling down is sent: the server refuses it and says why");
	T.AssertEquals(HOLUnitAbilityTable::KnightChallenge, GreyVerdict.AbilityId, "the refused Defi still carries the table's ability id");
	T.AssertEquals(9, GreyVerdict.UnitId, "the refused Defi still carries the selected Knight");
	FHOLGridActionView GreyNoKnight = HOLCommandGridAction::Decide(NoKnight, Grey);
	T.AssertTrue(GreyNoKnight.Kind == EHOLGridActionKind::None, "a Defi cooling down with no Knight selected still does nothing");
}

// D997 (Q-ecarts-docs-1201 question 7, option A): the Knight's Defi is on W (cell 8, first of the third row), and Q stays the attack-move for ANY selection, a Knight included.
// The test goes through the real chain: the orders' panel (GetOrder), the grid (GetCommand) and the key router (PressKey) for a mixed army with a Virtuous Knight.
// HeroesOfLiberty.CommandGridAction.KnightChallengeOnW
void Test_CGAKnightChallengeOnW(FUnitTest& T)
{
	FHOLGridContextView Army;
	Army.bOwnUnits = true;
	Army.bKnightUnit = true;
	Army.bSoldiers = true;
	int AttackMoveCell = HOLCommandGridRules::GetAttackMoveCell();
	int ChallengeCell = HOLCommandGridRules::GetKnightChallengeCell();
	T.AssertEquals(8, ChallengeCell, "the Defi is on W: cell 8, first of the third row of the AZERTY grid (A Z E R / Q S D F / W X C V)");
	T.AssertEquals(4, AttackMoveCell, "the attack-move stays on Q (cell 4)");
	T.AssertTrue(HOLCommandGridRules::GetCommand(Army, AttackMoveCell).Command != EHOLGridCommandKind::KnightChallenge, "Q never gives the Defi, even with a Knight in the army");
	T.AssertTrue(HOLCommandGridRules::GetOrder(Army, AttackMoveCell).Command == EHOLGridCommandKind::AttackMove, "Q is the attack-move of the army with a Knight");
	T.AssertTrue(HOLCommandGridKeys::PressKey(Army, -1, AttackMoveCell).Target == EHOLGridKeyTargetKind::Orders, "the key Q goes to the orders (attack-move), not to the grid");
	T.AssertTrue(HOLCommandGridRules::GetCommand(Army, ChallengeCell).Command == EHOLGridCommandKind::KnightChallenge, "W gives the Defi for a selection with a Knight");
	T.AssertTrue(HOLCommandGridKeys::PressKey(Army, -1, ChallengeCell).Target == EHOLGridKeyTargetKind::Grid, "the key W goes to the grid (the Defi)");
	FHOLGridContextView NoKnight = Army;
	NoKnight.bKnightUnit = false;
	T.AssertTrue(HOLCommandGridRules::GetCommand(NoKnight, ChallengeCell).Command != EHOLGridCommandKind::KnightChallenge, "without a Knight, W gives no Defi");
}

// GALADRIEL-1435c: the Necromancer's curse button. The chain gives the NecroticCurse command at GetNecroCurseCell for a selection with a Necromancer; the verdict is a Send (no aim)
// carrying the ability id of HOLUnitAbilityTable and the Necromancer as caster; the bridge (what the controller calls) copies it into the answer; a greyed curse or no Necromancer does nothing.
// HeroesOfLiberty.CommandGridAction.NecroticCurse
void Test_CGANecroticCurse(FUnitTest& T)
{
	FHOLGridContextView Selection;
	Selection.bOwnUnits = true;
	Selection.bNecromancerUnit = true;
	int CurseCell = HOLCommandGridRules::GetNecroCurseCell();
	FHOLGridCommandView Command = HOLCommandGridRules::GetCommand(Selection, CurseCell);
	T.AssertTrue(Command.Command == EHOLGridCommandKind::NecroticCurse, "the chain gives the curse command for a selection with a Necromancer");
	T.AssertTrue(CurseCell != HOLCommandGridRules::GetMonkSealCell() && CurseCell != HOLCommandGridRules::GetKnightChallengeCell() && CurseCell != HOLCommandGridRules::GetRageCell(), "the curse never shares the cell of another unit button");
	FHOLGridContextView NoNecro;
	NoNecro.bOwnUnits = true;
	FHOLGridCommandView Nothing = HOLCommandGridRules::GetCommand(NoNecro, CurseCell);
	T.AssertTrue(Nothing.Command != EHOLGridCommandKind::NecroticCurse, "without a Necromancer the cell holds no curse");

	FHOLGridActionContext WithNecro;
	WithNecro.bNecromancerUnit = true;
	WithNecro.NecromancerUnitId = 9;
	FHOLGridActionView Verdict = HOLCommandGridAction::Decide(WithNecro, Command);
	T.AssertTrue(Verdict.Kind == EHOLGridActionKind::Arm, "a Necromancer is selected: the curse arms its aim (HALDIR-2205, D950 Q2 = B; the cast is the ground click's, see NecroticCurseAimsAtTheClick)");
	T.AssertEquals(HOLCommandGridAction::GetAimNecroCurse(), Verdict.AimMode, "the armed mode is the curse's");
	T.AssertEquals(9, Verdict.UnitId, "the caster is the selected Necromancer");

	FHOLGridActionContext NoCaster;
	FHOLGridActionView Refused = HOLCommandGridAction::Decide(NoCaster, Command);
	T.AssertTrue(Refused.Kind == EHOLGridActionKind::None, "no Necromancer selected: nothing happens");
	FHOLGridCommandView Grey = Command;
	Grey.bGreyed = true;
	FHOLGridActionView GreyVerdict = HOLCommandGridAction::Decide(WithNecro, Grey);
	T.AssertTrue(GreyVerdict.Kind == EHOLGridActionKind::None, "a curse cooling down does nothing");

	TArray<int> Ids;
	Ids.Add(9);
	FHOLGridActionAnswer Answer = HOLGridActionBridgeScript::DecideFromBridge(int(EHOLGridCommandKind::NecroticCurse), 0, false, 0, NAME_None, Ids);
	T.AssertEquals(int(EHOLGridActionKind::Arm), Answer.Kind, "the bridge answers Arm for the curse (aimed, HALDIR-2205)");
	T.AssertEquals(HOLCommandGridAction::GetAimNecroCurse(), Answer.AimMode, "the bridge carries the curse's armed mode");
	T.AssertEquals(9, Answer.UnitId, "the bridge carries the first selected unit as caster");

	FHOLGridFaceFacts Facts;
	FHOLGridCellLookView Face = HOLCommandGridFace::GetCellFace(Command, Facts);
	T.AssertTrue(Face.ReportName == n"NecroticCurse", "the face of the curse cell is the curse's");
}

// ELROND-1415 (D948): the crusade call cell is sent at once (no aim, no unit), through the real chain: the command comes from the rule of a Templar main Forum.
// HeroesOfLiberty.CommandGridAction.CrusadeCallSends
void Test_CGACrusadeCallSends(FUnitTest& T)
{
	FHOLGridContextView Forum;
	Forum.bOwnBuilding = true;
	Forum.bBuildingFinished = true;
	Forum.bPrimaryForum = true;
	Forum.bCrusadeSeat = true;
	FHOLGridCommandView Command = HOLCommandGridRules::GetCommandForFaction(Forum, HOLCommandGridRules::GetCrusadeCallCell(), int(EHOLFaction::Templars));
	T.AssertTrue(Command.Command == EHOLGridCommandKind::CrusadeCall, "the chain gives the crusade call on the Templar Forum");
	FHOLGridActionView Answer = HOLCommandGridAction::Decide(FHOLGridActionContext(), Command);
	// DIAG-CROISADE-1925 (D88): the cell ARMS the aim (103), the ground click is the target; before it was Send and the click after it did nothing.
	T.AssertTrue(Answer.Kind == EHOLGridActionKind::Arm, "the crusade call arms the aim");
	T.AssertEquals(HOLCommandGridAction::GetAimCrusade(), Answer.AimMode, "the crusade aim mode");
	T.AssertEquals(FName("CrusadeCall"), Answer.Report, "the report word of the call");
}

// ARWEN-1940 (user's decision 2026-12-02, replaces D948 and option A of Q-crusade-visee-bouton): the crusade targets a BUILDING, never the ground.
// A click on an enemy building = the call toward that building (its point, not the click's); a click on the ground or on an ally's building is refused (nothing sent, the aim stays).
// The armed mode comes from the real chain (Decide of the Forum's cell), the footprint from the real BuildingTypes row.
// HeroesOfLiberty.CommandGridAction.CrusadeTargetsABuilding
void Test_CGACrusadeTargetsABuilding(FUnitTest& T)
{
	FHOLGridContextView Forum;
	Forum.bOwnBuilding = true;
	Forum.bBuildingFinished = true;
	Forum.bPrimaryForum = true;
	Forum.bCrusadeSeat = true;
	FHOLGridCommandView Command = HOLCommandGridRules::GetCommandForFaction(Forum, HOLCommandGridRules::GetCrusadeCallCell(), int(EHOLFaction::Templars));
	FHOLGridActionView Armed = HOLCommandGridAction::Decide(FHOLGridActionContext(), Command);
	T.AssertEquals(HOLCommandGridAction::GetAimCrusade(), Armed.AimMode, "the crusade cell arms the crusade aim");

	FHOLBuildingTypeRow Row;
	T.AssertTrue(HOLBuildingType::FindRow(n"MainCentre", Row), "the data row of the main centre");
	FHOLAIBuilding Enemy;
	Enemy.OwnerPlayer = 1;
	Enemy.TypeName = n"MainCentre";
	Enemy.State = EHOLConstructionState::Finished;
	Enemy.Location = FVector(5000.0, 3000.0, 0.0);
	FHOLAIBuilding Ally;
	Ally.OwnerPlayer = 0;
	Ally.TypeName = n"MainCentre";
	Ally.State = EHOLConstructionState::Finished;
	Ally.Location = FVector(-4000.0, 0.0, 0.0);
	TArray<FHOLAIBuilding> Buildings;
	Buildings.Add(Enemy);
	Buildings.Add(Ally);

	FVector OnEnemy = FVector(5000.0 + Row.Footprint.X * 0.25, 3000.0, 0.0);
	FHOLGridGroundOrder Hit = HOLGridGroundClick::OnCrusadeClick(OnEnemy, 0, Buildings);
	T.AssertTrue(Hit.Kind == EHOLGridGroundKind::CrusadeCall, "a click on an enemy building calls the crusade");
	T.AssertEquals(5000.0, Hit.Point.X, "the target is the building's point, X");
	T.AssertEquals(3000.0, Hit.Point.Y, "the target is the building's point, Y");

	FHOLGridGroundOrder Ground = HOLGridGroundClick::OnCrusadeClick(FVector(0.0, -9000.0, 0.0), 0, Buildings);
	T.AssertTrue(Ground.Kind == EHOLGridGroundKind::CrusadeRefused, "a click on the ground is refused");

	FHOLGridGroundOrder OnAlly = HOLGridGroundClick::OnCrusadeClick(Ally.Location, 0, Buildings);
	T.AssertTrue(OnAlly.Kind == EHOLGridGroundKind::CrusadeRefused, "a click on an ally's own building is refused");
}

// GALADRIEL-2210 (D996, Q-ecarts-docs-1201 question 6 = A): the Necromancer's curse moves from F to X; F keeps the Patrouille (a command common to all units keeps the same key).
// The key letters are read off the grid's rows ("AZERQSDFWXCV", as HOLCommandGridPanel / HOLRebindRules), the cell the chain answers is CALCULATED by HOLCommandGridRules::GetCommand.
// HeroesOfLiberty.CommandGridAction.NecroticCurseOnX
void Test_CGANecroticCurseOnX(FUnitTest& T)
{
	const FString GridLetters = "AZERQSDFWXCV";
	int XCell = GridLetters.Find("X");
	int FCell = GridLetters.Find("F");
	T.AssertTrue(XCell >= 0 && FCell >= 0, "the grid has an X and an F");

	FHOLGridContextView Selection;
	Selection.bOwnUnits = true;
	Selection.bNecromancerUnit = true;
	FHOLGridCommandView OnX = HOLCommandGridRules::GetCommand(Selection, XCell);
	T.AssertTrue(OnX.Command == EHOLGridCommandKind::NecroticCurse, "D996: the Necromancer's curse is on X");
	FHOLGridCommandView OnF = HOLCommandGridRules::GetCommand(Selection, FCell);
	T.AssertTrue(OnF.Command != EHOLGridCommandKind::NecroticCurse, "D996: F no longer holds the curse (it stays the Patrouille's key)");
	int CurseCell = HOLCommandGridRules::GetNecroCurseCell();
	T.AssertEquals(XCell, CurseCell, "the single place of the choice, GetNecroCurseCell, is the X cell");
	T.AssertTrue(CurseCell != HOLCommandGridRules::GetHoldCell() && CurseCell != HOLCommandGridRules::GetStopCell() && CurseCell != HOLCommandGridRules::GetAttackMoveCell() && CurseCell != HOLCommandGridRules::GetDeployCell(), "X is free of the other unit orders");
}

// HALDIR-2205 (D950 Q2 = B, D958): the curse of the Necromancer is AIMED. The key X arms the curse's aim (the caster and the 8 m reach come from the verdict), the ground click at P
// gives the cast order whose Point is P (the server aims the curse there; the C++ used to send the zero vector). The whole chain is real: GetCommand(X) -> bridge verdict -> OnGroundClick.
// HeroesOfLiberty.CommandGridAction.NecroticCurseAimsAtTheClick
void Test_CGANecroticCurseAimsAtTheClick(FUnitTest& T)
{
	FHOLGridContextView Selection;
	Selection.bOwnUnits = true;
	Selection.bNecromancerUnit = true;
	FHOLGridCommandView OnX = HOLCommandGridRules::GetCommand(Selection, HOLCommandGridRules::GetNecroCurseCell());
	T.AssertTrue(OnX.Command == EHOLGridCommandKind::NecroticCurse, "the cell X holds the curse");

	TArray<int> Ids;
	Ids.Add(9);
	FHOLGridActionAnswer Answer = HOLGridActionBridgeScript::DecideFromBridge(int(OnX.Command), 0, false, 0, NAME_None, Ids);
	T.AssertEquals(int(EHOLGridActionKind::Arm), Answer.Kind, "the key X ARMS the aim (no cast at the zero vector)");
	T.AssertEquals(HOLCommandGridAction::GetAimNecroCurse(), Answer.AimMode, "the armed mode is the curse's");
	T.AssertTrue(HOLCommandGridAction::GetAimNecroCurse() != HOLCommandGridAction::GetAimSeal() && HOLCommandGridAction::GetAimNecroCurse() != HOLCommandGridAction::GetAimPatrol(), "the curse's mode is its own");
	T.AssertEquals(9, Answer.UnitId, "the caster kept for the click is the selected Necromancer");
	T.AssertEquals(HOLNecroCurse::AimRangeCm(), int(Answer.RangeCm), "the reach drawn while aiming is the curse's aim range (8 m, D950)");

	FVector Clicked = FVector(-12350.0, 640.0, 0.0);
	FHOLGridGroundOrder Order = HOLGridGroundClick::OnGroundClick(Answer.AimMode, Answer.UnitId, Clicked, Ids);
	T.AssertTrue(Order.Kind == EHOLGridGroundKind::CastUnitAbility, "the click in the curse's mode casts a unit ability");
	T.AssertEquals(HOLUnitAbilityTable::NecroticCurse, Order.AbilityId, "the ability is the curse's (the table's id)");
	T.AssertEquals(9, Order.UnitId, "the caster is the Necromancer");
	T.AssertEquals(Clicked.X, Order.Point.X, "the order carries the clicked point, X (not the zero vector)");
	T.AssertEquals(Clicked.Y, Order.Point.Y, "the order carries the clicked point, Y (not the zero vector)");
}

// GLORFINDEL-1044 (p219): F, the patrol, arms the ground click in the patrol's mode (104), like Q arms the attack-move's.
void Test_CGAPatrolArms(FUnitTest& T)
{
	FHOLGridContextView Units;
	Units.bOwnUnits = true;
	Units.bSoldiers = true;
	FHOLGridCommandView Patrol = HOLCommandGridRules::GetOrder(Units, 7);
	FHOLGridActionContext Nothing;
	FHOLGridActionView Verdict = HOLCommandGridAction::Decide(Nothing, Patrol);
	T.AssertTrue(Verdict.Kind == EHOLGridActionKind::Arm, "the patrol arms the ground click");
	T.AssertEquals(HOLCommandGridAction::GetAimPatrol(), Verdict.AimMode, "the armed mode is the patrol's (104)");
	T.AssertEquals(n"Patrol", Verdict.Report, "the patrol is reported as Patrol");
}
