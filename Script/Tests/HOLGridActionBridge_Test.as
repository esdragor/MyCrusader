// ELROND-1125mb (G-4 raccord): the C++ hook's question (command as int, ability, greyed, selection ids) answered by the script bridge from the rule
// HOLCommandGridAction::Decide. The commands come from the rule chain (HOLCommandGridRules::GetCommand), the answers are asserted (kind, mode, range, caster).
// RED before DecideFromBridge copies the verdict (the stub answers Kind None). To SEE RED again: make DecideFromBridge return an empty answer.

// HeroesOfLiberty.GridActionBridge.SealArmsWithFirstSelected
void Test_GABSealArms(FUnitTest& T)
{
	FHOLGridContextView Selection;
	Selection.bOwnUnits = true;
	Selection.bMonkUnit = true;
	FHOLGridCommandView Command = HOLCommandGridRules::GetCommand(Selection, HOLCommandGridRules::GetMonkSealCell());
	TArray<int> Selected;
	Selected.Add(7);
	Selected.Add(9);
	FHOLGridActionAnswer Answer = HOLGridActionBridgeScript::DecideFromBridge(int(Command.Command), Command.Ability, Command.bGreyed, Command.CooldownSeconds, Command.TypeName, Selected);
	T.AssertEquals(2, Answer.Kind, "the Seal arms the ground click (kind 2 = Arm)");
	int SealAim = HOLCommandGridAction::GetAimSeal();
	T.AssertEquals(SealAim, Answer.AimMode, "the armed mode is the Seal's");
	T.AssertEquals(800, int(Answer.RangeCm), "the range is the table's 8 m");
	T.AssertEquals(7, Answer.UnitId, "the caster is the first selected unit");

	TArray<int> Nobody;
	FHOLGridActionAnswer NoCaster = HOLGridActionBridgeScript::DecideFromBridge(int(Command.Command), Command.Ability, Command.bGreyed, Command.CooldownSeconds, Command.TypeName, Nobody);
	T.AssertEquals(0, NoCaster.Kind, "no selection: nothing happens");

	FHOLGridActionAnswer Greyed = HOLGridActionBridgeScript::DecideFromBridge(int(Command.Command), Command.Ability, true, 5, Command.TypeName, Selected);
	T.AssertEquals(0, Greyed.Kind, "a greyed Seal does nothing");
}

// HeroesOfLiberty.GridActionBridge.AbilitiesAndOrders
void Test_GABAbilitiesAndOrders(FUnitTest& T)
{
	FHOLGridContextView Hero;
	Hero.bOwnUnits = true;
	Hero.bHero = true;
	Hero.HeroLevel = 99;
	Hero.HeroCooldownSeconds.Add(0);
	Hero.HeroCooldownSeconds.Add(0);
	Hero.HeroCooldownSeconds.Add(0);
	TArray<int> Selected;
	Selected.Add(3);

	FHOLGridCommandView Banner = HOLCommandGridRules::GetCommand(Hero, HOLCommandGridRules::GetHeroAbilityCell(2));
	FHOLGridActionAnswer BannerAnswer = HOLGridActionBridgeScript::DecideFromBridge(int(Banner.Command), Banner.Ability, Banner.bGreyed, Banner.CooldownSeconds, Banner.TypeName, Selected);
	T.AssertEquals(2, BannerAnswer.Kind, "the Banner arms the ground click");
	int BannerAim = HOLCommandGridAction::GetAimBanner();
	T.AssertEquals(BannerAim, BannerAnswer.AimMode, "the armed mode is the Banner's");

	FHOLGridCommandView CloseRanks = HOLCommandGridRules::GetCommand(Hero, HOLCommandGridRules::GetHeroAbilityCell(1));
	FHOLGridActionAnswer CloseAnswer = HOLGridActionBridgeScript::DecideFromBridge(int(CloseRanks.Command), CloseRanks.Ability, CloseRanks.bGreyed, CloseRanks.CooldownSeconds, CloseRanks.TypeName, Selected);
	T.AssertEquals(1, CloseAnswer.Kind, "Close Ranks is sent at once (kind 1 = Send)");

	FHOLGridContextView Soldiers;
	Soldiers.bOwnUnits = true;
	Soldiers.bSoldiers = true;
	FHOLGridCommandView Attack = HOLCommandGridRules::GetOrder(Soldiers, HOLCommandGridRules::GetAttackMoveCell());
	FHOLGridActionAnswer AttackAnswer = HOLGridActionBridgeScript::DecideFromBridge(int(Attack.Command), Attack.Ability, Attack.bGreyed, Attack.CooldownSeconds, Attack.TypeName, Selected);
	int AttackAim = HOLCommandGridAction::GetAimAttackMove();
	T.AssertEquals(AttackAim, AttackAnswer.AimMode, "the attack-move cell arms the attack-move mode");
}

// FARAMIR-1127m2 (G-5b, D839): Produce and Build are refused or sent by the script rule (DecideCosted) reached through the bridge with the cost facts the
// controller gathers (stock, queue, population); the C++ switch no longer decides them. RED while DecideCostedFromBridge is the stub (empty verdict, Kind None).
// To SEE RED again: make DecideCostedFromBridge return an empty answer.
FHOLResources GABRes(int Food, int Wood, int Stone, int Gold)
{
	FHOLResources Out;
	Out.Food = Food;
	Out.Wood = Wood;
	Out.Stone = Stone;
	Out.Gold = Gold;
	return Out;
}

// HeroesOfLiberty.GridActionBridge.CostedProduceAndBuild
void Test_GABCostedProduceAndBuild(FUnitTest& T)
{
	TArray<int> Nobody;
	FHOLGridCostFactsIn Facts;
	Facts.Stock = GABRes(500, 500, 500, 500);
	Facts.Cost = GABRes(50, 0, 0, 0);
	Facts.QueueLength = 0;
	Facts.MaxQueue = 5;
	Facts.PopulationUsed = 1;
	Facts.PopulationCap = 10;
	Facts.Places = 1;
	int ProduceCommand = int(EHOLGridCommandKind::Produce);

	FHOLGridActionAnswer Affordable = HOLGridActionBridgeScript::DecideCostedFromBridge(ProduceCommand, 0, false, 0, n"Spearman", Nobody, Facts);
	T.AssertEquals(1, Affordable.Kind, "an affordable unit is sent to its building (kind 1 = Send)");

	FHOLGridCostFactsIn Broke = Facts;
	Broke.Stock = GABRes(10, 500, 500, 500);
	FHOLGridActionAnswer Refused = HOLGridActionBridgeScript::DecideCostedFromBridge(ProduceCommand, 0, false, 0, n"Spearman", Nobody, Broke);
	T.AssertEquals(4, Refused.Kind, "10 food for a 50-food unit: refused (kind 4 = Refuse), nothing queued");
	bool bNotEnough = Refused.Feedback.Kind == EHOLCommandFeedbackKind::NotEnoughResources;
	T.AssertTrue(bNotEnough, "the refusal says not enough resources");
	bool bFood = Refused.Feedback.Resource == EHOLResource::Food;
	T.AssertTrue(bFood, "the missing resource is the food");

	FHOLGridCostFactsIn Crowded = Facts;
	Crowded.PopulationUsed = 10;
	FHOLGridActionAnswer Waits = HOLGridActionBridgeScript::DecideCostedFromBridge(ProduceCommand, 0, false, 0, n"Spearman", Nobody, Crowded);
	T.AssertEquals(1, Waits.Kind, "a full population only waits in the queue: still sent");
	bool bPopFull = Waits.Feedback.Kind == EHOLCommandFeedbackKind::PopulationFull;
	T.AssertTrue(bPopFull, "and the player is told the population is full");

	FHOLGridActionAnswer Greyed = HOLGridActionBridgeScript::DecideCostedFromBridge(ProduceCommand, 0, true, 0, n"Spearman", Nobody, Facts);
	T.AssertEquals(0, Greyed.Kind, "a greyed cell does nothing");

	int BuildCommand = int(EHOLGridCommandKind::Build);
	FHOLGridCostFactsIn Wall = Facts;
	Wall.Cost = GABRes(0, 100, 0, 0);
	Wall.Stock = GABRes(500, 50, 500, 500);
	FHOLGridActionAnswer BuildRefused = HOLGridActionBridgeScript::DecideCostedFromBridge(BuildCommand, 0, false, 0, n"House", Nobody, Wall);
	T.AssertEquals(4, BuildRefused.Kind, "50 wood for a 100-wood building: refused, no ghost");
	bool bWood = BuildRefused.Feedback.Resource == EHOLResource::Wood;
	T.AssertTrue(bWood, "the missing resource is the wood");
	Wall.Stock = GABRes(500, 100, 500, 500);
	FHOLGridActionAnswer BuildPlaced = HOLGridActionBridgeScript::DecideCostedFromBridge(BuildCommand, 0, false, 0, n"House", Nobody, Wall);
	T.AssertEquals(3, BuildPlaced.Kind, "exactly the cost in stock: the ghost is placed (kind 3 = Place)");
}

// FARAMIR-1127m3 (G-5b rest, D839): Research and Trade are refused or sent by the script rule (DecideCosted) reached through the bridge with the technology / market
// facts the controller gathers. RED while DecideCosted answers Send for these two cells without looking at the facts. To SEE RED again: drop the Research / Trade
// branches of DecideCosted.
// HeroesOfLiberty.GridActionBridge.CostedResearchAndTrade
void Test_GABCostedResearchAndTrade(FUnitTest& T)
{
	TArray<int> Nobody;
	int ResearchCommand = int(EHOLGridCommandKind::Research);
	FHOLGridCostFactsIn Facts;
	Facts.Stock = GABRes(5000, 5000, 5000, 5000);
	Facts.QueueLength = 0;
	Facts.MaxQueue = 5;
	Facts.bTechInTable = HOLCommandGridRead::IsTechnologyInTable(n"PloughI");
	T.AssertTrue(Facts.bTechInTable, "PloughI is in the technology table");
	if (!Facts.bTechInTable)
	{
		return;
	}
	Facts.bTechImplemented = HOLCommandGridRead::IsTechnologyImplemented(n"PloughI");
	Facts.bProducerExists = true;
	Facts.bBuildingFound = true;
	Facts.Tech.HeroTier = 1;
	Facts.Tech.bBuildingFinished = true;
	FHOLGridActionAnswer Open = HOLGridActionBridgeScript::DecideCostedFromBridge(ResearchCommand, 0, false, 0, n"PloughI", Nobody, Facts);
	T.AssertEquals(1, Open.Kind, "tier 1, rich, room: the technology is sent to its building (kind 1 = Send)");

	FHOLGridCostFactsIn LowTier = Facts;
	LowTier.Tech.HeroTier = 0;
	FHOLGridActionAnswer TierRefused = HOLGridActionBridgeScript::DecideCostedFromBridge(ResearchCommand, 0, false, 0, n"PloughI", Nobody, LowTier);
	T.AssertEquals(4, TierRefused.Kind, "tier 0: refused (kind 4 = Refuse), nothing queued");
	bool bResearchRefused = TierRefused.Feedback.Kind == EHOLCommandFeedbackKind::ResearchRefused;
	T.AssertTrue(bResearchRefused, "the refusal says research refused");
	T.AssertEquals(HOLCommandGridRead::GetBlockTierTooLow(), TierRefused.Feedback.Block, "and the reason is the tier");

	FHOLGridCostFactsIn Full = Facts;
	Full.QueueLength = 5;
	FHOLGridActionAnswer QueueRefused = HOLGridActionBridgeScript::DecideCostedFromBridge(ResearchCommand, 0, false, 0, n"PloughI", Nobody, Full);
	T.AssertEquals(4, QueueRefused.Kind, "the queue is full: refused");

	FHOLGridCostFactsIn NoRoom = Facts;
	NoRoom.bBuildingFound = false;
	FHOLGridActionAnswer NoRoomAnswer = HOLGridActionBridgeScript::DecideCostedFromBridge(ResearchCommand, 0, false, 0, n"PloughI", Nobody, NoRoom);
	T.AssertEquals(4, NoRoomAnswer.Kind, "every building that takes it has a full queue: refused");
	bool bQueueFull = NoRoomAnswer.Feedback.Kind == EHOLCommandFeedbackKind::QueueFull;
	T.AssertTrue(bQueueFull, "and the player is told the queue is full");

	FHOLGridCostFactsIn NoProducer = Facts;
	NoProducer.bProducerExists = false;
	FHOLGridActionAnswer NothingAnswer = HOLGridActionBridgeScript::DecideCostedFromBridge(ResearchCommand, 0, false, 0, n"PloughI", Nobody, NoProducer);
	T.AssertEquals(0, NothingAnswer.Kind, "no building of the selection takes it: the click does nothing (kind 0)");

	FHOLGridCostFactsIn Soon = Facts;
	Soon.bTechImplemented = false;
	FHOLGridActionAnswer SoonAnswer = HOLGridActionBridgeScript::DecideCostedFromBridge(ResearchCommand, 0, false, 0, n"PloughI", Nobody, Soon);
	T.AssertEquals(4, SoonAnswer.Kind, "a technology with no effect coded yet is told soon and not sent");
	T.AssertEquals(HOLCommandGridRead::GetBlockNotImplemented(), SoonAnswer.Feedback.Block, "and the reason is not implemented");

	int TradeCommand = int(EHOLGridCommandKind::Trade);
	FHOLGridCostFactsIn Market;
	Market.bTradeReady = true;
	Market.TradeResource = EHOLResource::Wood;
	Market.bQuoteOk = true;
	FHOLGridActionAnswer TradeSent = HOLGridActionBridgeScript::DecideCostedFromBridge(TradeCommand, 0, false, 0, n"", Nobody, Market);
	T.AssertEquals(1, TradeSent.Kind, "an accepted quote is sent to the market (kind 1 = Send)");

	FHOLGridCostFactsIn Goods = Market;
	Goods.bQuoteOk = false;
	FHOLGridActionAnswer GoodsShort = HOLGridActionBridgeScript::DecideCostedFromBridge(TradeCommand, 0, false, 0, n"", Nobody, Goods);
	T.AssertEquals(4, GoodsShort.Kind, "a refused sale is not sent");
	bool bGoodsShort = GoodsShort.Feedback.Kind == EHOLCommandFeedbackKind::NotEnoughResources && GoodsShort.Feedback.Resource == EHOLResource::Wood;
	T.AssertTrue(bGoodsShort, "the refusal names the goods short (wood)");

	FHOLGridCostFactsIn GoldShort = Market;
	GoldShort.bQuoteOk = false;
	GoldShort.bQuoteGold = true;
	FHOLGridActionAnswer GoldShortAnswer = HOLGridActionBridgeScript::DecideCostedFromBridge(TradeCommand, 0, false, 0, n"", Nobody, GoldShort);
	bool bGold = GoldShortAnswer.Feedback.Kind == EHOLCommandFeedbackKind::NotEnoughResources && GoldShortAnswer.Feedback.Resource == EHOLResource::Gold;
	T.AssertTrue(bGold, "a purchase the gold does not cover names the gold short");

	FHOLGridCostFactsIn NoMarket;
	FHOLGridActionAnswer NoMarketAnswer = HOLGridActionBridgeScript::DecideCostedFromBridge(TradeCommand, 0, false, 0, n"", Nobody, NoMarket);
	T.AssertEquals(0, NoMarketAnswer.Kind, "no finished Market or no market book: the click does nothing");
}