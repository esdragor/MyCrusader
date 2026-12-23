// ELROND-1125mb (ENONCES-1125m G-4 / raccord): the script side of UHOLGridActionBridge (Source/HeroesOfLiberty/Player/HOLGridActionBridge.h, ELROND-1125ma).
// AHOLPlayerController::ExecuteGridCommand asks DecideGridAction with the cell's command as ints and the own selection; this class builds the context the rule
// wants (HOLCommandGridAction::Decide, GLORFINDEL-1125ma) and copies its verdict into FHOLGridActionAnswer. Envelope only: the rule has ONE source, Decide.
// Lives in Script/Player (never Dev / Developers / Examples / Editor: those folders are skipped on the server and the client).
// DecideFromBridge copies the verdict of Decide into the answer (the stub answered Kind None for everything: RED 2237/2239).

namespace HOLGridActionBridgeScript
{
	FHOLGridActionAnswer DecideFromBridge(int Command, int Ability, bool bGreyed, int CooldownSeconds, FName TypeName, const TArray<int>& SelectedUnitIds)
	{
		// The cell's own facts (the C++ EHOLGridCommand and the script EHOLGridCommandKind list the same commands in the same order).
		FHOLGridCommandView CellView;
		CellView.Command = EHOLGridCommandKind(Command);
		CellView.Ability = Ability;
		CellView.bGreyed = bGreyed;
		CellView.CooldownSeconds = CooldownSeconds;
		CellView.TypeName = TypeName;

		// What the selection adds: the Seal's cell only exists for a selection holding a Monk, the caster is the first selected unit.
		FHOLGridActionContext Context;
		if (SelectedUnitIds.Num() > 0)
		{
			Context.bMonkUnit = true;
			Context.MonkUnitId = SelectedUnitIds[0];
			// D923: the C++ keeps only the Virtuous Knights' ids for the Defi's cell, as it keeps the Monks' for the Seal's.
			Context.bKnightUnit = true;
			Context.KnightUnitId = SelectedUnitIds[0];
			// GALADRIEL-1435c: the C++ keeps only the Necromancers' ids for the curse's cell.
			Context.bNecromancerUnit = true;
			Context.NecromancerUnitId = SelectedUnitIds[0];
			// CELEBORN-0935: the C++ keeps only the Damned Lords' ids for the Great Harvest's cell.
			Context.bDamnedLord = true;
			Context.DamnedLordUnitId = SelectedUnitIds[0];
		}

		FHOLGridActionView Verdict = HOLCommandGridAction::Decide(Context, CellView);
		FHOLGridActionAnswer Answer;
		Answer.Kind = int(Verdict.Kind);
		Answer.AimMode = Verdict.AimMode;
		Answer.RangeCm = Verdict.RangeCm;
		Answer.UnitId = Verdict.UnitId >= 0 ? Verdict.UnitId : 0;
		Answer.AbilityId = Verdict.AbilityId;
		Answer.Report = Verdict.Report;
		if (Verdict.Kind == EHOLGridActionKind::Refuse && CellView.Command == EHOLGridCommandKind::HeroAbility)
		{
			// The line the C++ switch wrote before G-5a (read by quick_check, scenario build hero grid).
			HOLScriptLog::LogDisplay(n"LogHOLMatch", f"Grid: hero {Verdict.Report.ToString()} not ready ({CooldownSeconds} s)");
		}
		return Answer;
	}

	// G-5b (FARAMIR-1127m2): the costed question (Produce, Build): the cost facts the controller gathered go to HOLCommandGridAction::DecideCosted (the ONE rule), the verdict
	// (Send / Place / Refuse + the feedback to tell) is copied into the answer; the C++ only executes. The selection is not needed for these cells.
	FHOLGridActionAnswer DecideCostedFromBridge(int Command, int Ability, bool bGreyed, int CooldownSeconds, FName TypeName, const TArray<int>& SelectedUnitIds, const FHOLGridCostFactsIn& Facts)
	{
		FHOLGridCommandView CellView;
		CellView.Command = EHOLGridCommandKind(Command);
		CellView.Ability = Ability;
		CellView.bGreyed = bGreyed;
		CellView.CooldownSeconds = CooldownSeconds;
		CellView.TypeName = TypeName;

		FHOLGridCostFacts CostFacts;
		CostFacts.Stock = Facts.Stock;
		CostFacts.Cost = Facts.Cost;
		CostFacts.QueueLength = Facts.QueueLength;
		CostFacts.MaxQueue = Facts.MaxQueue;
		CostFacts.PopulationUsed = Facts.PopulationUsed;
		CostFacts.PopulationCap = Facts.PopulationCap;
		CostFacts.Places = Facts.Places;
		CostFacts.bTechInTable = Facts.bTechInTable;
		CostFacts.bTechImplemented = Facts.bTechImplemented;
		CostFacts.bProducerExists = Facts.bProducerExists;
		CostFacts.bBuildingFound = Facts.bBuildingFound;
		CostFacts.Tech = Facts.Tech;
		CostFacts.bTradeReady = Facts.bTradeReady;
		CostFacts.TradeResource = Facts.TradeResource;
		CostFacts.bQuoteOk = Facts.bQuoteOk;
		CostFacts.bQuoteGold = Facts.bQuoteGold;

		FHOLGridActionContext Context;
		FHOLGridActionView Verdict = HOLCommandGridAction::DecideCosted(Context, CostFacts, CellView);
		FHOLGridActionAnswer Answer;
		Answer.Kind = int(Verdict.Kind);
		Answer.Report = Verdict.Report;
		Answer.Feedback = Verdict.Feedback;
		return Answer;
	}
}

class UHOLGridActionScript : UHOLGridActionBridge
{
	UFUNCTION(BlueprintOverride)
	FHOLGridActionAnswer DecideGridAction(int Command, int Ability, bool bGreyed, int CooldownSeconds, FName TypeName, const TArray<int>& SelectedUnitIds)
	{
		return HOLGridActionBridgeScript::DecideFromBridge(Command, Ability, bGreyed, CooldownSeconds, TypeName, SelectedUnitIds);
	}

	UFUNCTION(BlueprintOverride)
	FHOLGridActionAnswer DecideGridActionCosted(int Command, int Ability, bool bGreyed, int CooldownSeconds, FName TypeName, const TArray<int>& SelectedUnitIds, const FHOLGridCostFactsIn& Facts)
	{
		return HOLGridActionBridgeScript::DecideCostedFromBridge(Command, Ability, bGreyed, CooldownSeconds, TypeName, SelectedUnitIds, Facts);
	}
}
