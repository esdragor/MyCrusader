// ELROND-1125mc (ENONCES-1125m G-3): the ground click of an armed grid mode (100 attack-move, 101 Banner, 102 Seal of Light), decided in script.
// The C++ controller keeps the click (SetArmedMode / ConsumeArmedClick, ELROND-1125ma); the script reads it and turns it into the order below, then sends it
// through the bindings the C++ already exposes (RequestCastUnitAbilityAt, RequestHeroAbilityAt, RequestAttackMoveUnits), like ConsumeFactionAimClick does for the powers.
// Called every frame by HOLGameScreenScript::Tick (ConsumeGridGroundClick).

enum EHOLGridGroundKind
{
	None,
	CastUnitAbility,
	HeroAbility,
	AttackMove,
	// GLORFINDEL-1007 (p219): the ground click of the armed patrol mode (104): the selected units patrol between where they stand and the point.
	Patrol,
	CrusadeCall,
	// ARWEN-1940: the click on the crusade aim hit no enemy building (ground, an ally's building): nothing is sent, the aim stays armed.
	CrusadeRefused
}

struct FHOLGridGroundOrder
{
	EHOLGridGroundKind Kind = EHOLGridGroundKind::None;
	// CastUnitAbility: the HOLUnitAbilityTable id; HeroAbility: the EHOLHeroAbility as int.
	int AbilityId = 0;
	// CastUnitAbility: the casting unit.
	int UnitId = 0;
	FVector Point;
	// AttackMove: the selected units.
	TArray<int> UnitIds;
}

namespace HOLGridGroundClick
{
	// The order a ground click gives in an armed mode (the mode and the caster are what the grid's verdict armed, HOLCommandGridAction::Decide).
	FHOLGridGroundOrder OnGroundClick(int Mode, int UnitId, const FVector& Point, const TArray<int>& SelectedUnitIds)
	{
		FHOLGridGroundOrder Order;
		int AttackMode = HOLCommandGridAction::GetAimAttackMove();
		int BannerMode = HOLCommandGridAction::GetAimBanner();
		int SealMode = HOLCommandGridAction::GetAimSeal();
		if (Mode == SealMode)
		{
			if (UnitId <= 0)
			{
				return Order;
			}
			Order.Kind = EHOLGridGroundKind::CastUnitAbility;
			Order.AbilityId = HOLUnitAbilityTable::LightSeal;
			Order.UnitId = UnitId;
		}
		else if (Mode == HOLCommandGridAction::GetAimNecroCurse())
		{
			// HALDIR-2205 (D950 Q2 = B, D958): the aimed curse; the server (ServerCastUnitAbility) casts it now in range, else the Necromancer walks to the stand-off point.
			if (UnitId <= 0)
			{
				return Order;
			}
			Order.Kind = EHOLGridGroundKind::CastUnitAbility;
			Order.AbilityId = HOLUnitAbilityTable::NecroticCurse;
			Order.UnitId = UnitId;
		}
		else if (Mode == BannerMode)
		{
			Order.Kind = EHOLGridGroundKind::HeroAbility;
			Order.AbilityId = int(EHOLHeroAbility::Banner);
		}
		else if (Mode == AttackMode)
		{
			if (SelectedUnitIds.Num() == 0)
			{
				return Order;
			}
			Order.Kind = EHOLGridGroundKind::AttackMove;
			Order.UnitIds = SelectedUnitIds;
		}
		else if (Mode == HOLCommandGridAction::GetAimPatrol())
		{
			if (SelectedUnitIds.Num() == 0)
			{
				return Order;
			}
			Order.Kind = EHOLGridGroundKind::Patrol;
			Order.UnitIds = SelectedUnitIds;
		}
		else
		{
			return Order;
		}
		Order.Point = Point;
		return Order;
	}

	// ARWEN-1940 (user's decision 2026-12-02, replaces D948's ground target and option A of Q-crusade-visee-bouton): the crusade targets a BUILDING, never the ground.
	// The click on the crusade aim (mode 103) is the call toward the enemy building whose footprint (the BuildingTypes row) holds the click: the target is the building's
	// point. A click on the ground, on the player's own building or on a neighbour's slot (< 0) is refused (CrusadeRefused: nothing sent, the aim stays armed).
	// ARWEN-2230 (D1033): the rule is the server's (HOLRpc::CrusadeTargetBuilding, one source): Stances[slot] = the player's stance toward that slot; a teammate's or a neutral's building is refused too.
	FHOLGridGroundOrder OnCrusadeClick(const FVector& Click, int OwnSlot, const TArray<FHOLAIBuilding>& Buildings, const TArray<int>& Stances)
	{
		FHOLGridGroundOrder Order;
		Order.Kind = EHOLGridGroundKind::CrusadeRefused;
		const int Hit = HOLRpc::CrusadeTargetBuilding(Click, OwnSlot, Buildings, Stances);
		if (Hit >= 0)
		{
			Order.Kind = EHOLGridGroundKind::CrusadeCall;
			Order.Point = Buildings[Hit].Location;
		}
		return Order;
	}

	// Without stances (a test of the footprint alone): every other slot is an enemy.
	FHOLGridGroundOrder OnCrusadeClick(const FVector& Click, int OwnSlot, const TArray<FHOLAIBuilding>& Buildings)
	{
		TArray<int> Stances;
		for (int Slot = 0; Slot < 8; Slot++)
			Stances.Add(HOLDiplomacyRead::GetStanceEnemy());
		return OnCrusadeClick(Click, OwnSlot, Buildings, Stances);
	}

	FText CrusadeRefusedText()
	{
		return NSLOCTEXT("HOLGameScreen", "CrusadeNeedsBuilding", "La croisade vise un bâtiment ennemi");
	}

	// Sends the order through the C++ bindings; false when there is nothing to send.
	bool Execute(AHOLPlayerController Controller, const FHOLGridGroundOrder& Order)
	{
		if (Order.Kind == EHOLGridGroundKind::CastUnitAbility)
		{
			return HOLControllerCommand::RequestCastUnitAbilityAt(Controller, Order.AbilityId, Order.UnitId, Order.Point.X, Order.Point.Y, Order.Point.Z);
		}
		if (Order.Kind == EHOLGridGroundKind::HeroAbility)
		{
			return HOLControllerCommand::RequestHeroAbilityAt(Controller, Order.AbilityId, Order.Point.X, Order.Point.Y, Order.Point.Z);
		}
		if (Order.Kind == EHOLGridGroundKind::CrusadeCall)
		{
			// The same gesture as the console command hol.Crusade.Request <X> <Y> (SAURON-1435a): ServerCrusadeCall with the target; the server owns the slot, the cooldown and the size.
			TArray<FString> Args;
			Args.Add(f"{Order.Point.X}");
			Args.Add(f"{Order.Point.Y}");
			HOLControllerCommandsC2::Send(Controller, HOLControllerCommandsC2::PlanOf("hol.Crusade.Request", Args));
			return true;
		}
		if (Order.Kind == EHOLGridGroundKind::AttackMove)
		{
			return HOLControllerCommand::RequestAttackMoveUnits(Controller, Order.UnitIds, Order.Point.X, Order.Point.Y, false);
		}
		if (Order.Kind == EHOLGridGroundKind::Patrol)
		{
			return HOLPatrolBridge::BeginFromClick(Controller, Order.UnitIds, Order.Point);
		}
		return false;
	}

	// The kept ground click of an armed grid mode (>= 100) becomes its order; the mode is then disarmed. True when a click was consumed.
	// ARWEN-1940: the crusade aim (103) is a click on an ENEMY BUILDING; a refused click (ground, own building) leaves the aim armed and gives its short message in OutRefusal (empty otherwise).
	bool ConsumeGridGroundClick(AHOLPlayerController Controller, int OwnSlot, FText&out OutRefusal)
	{
		FVector Point;
		int Mode = -1;
		int UnitId = Controller.GetArmedUnitId();
		if (!Controller.ConsumeArmedClick(Point, Mode))
		{
			return false;
		}
		if (Mode == HOLCommandGridAction::GetAimCrusade())
		{
			TArray<FHOLAIBuilding> Others;
			TArray<int> Stances;
			for (int Slot = 0; Slot < HOLCommandScript::GetMaxSlots(); Slot++)
			{
				Stances.Add(Slot == OwnSlot ? HOLDiplomacyRead::GetStanceAlly() : HOLDiplomacyRead::GetStance(OwnSlot, Slot));
				if (Slot == OwnSlot)
					continue;
				FHOLAISummary Summary = HOLAISummary::ReadAISummary(Slot);
				for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
					Others.Add(Summary.Buildings[Index]);
			}
			FHOLGridGroundOrder CrusadeOrder = OnCrusadeClick(Point, OwnSlot, Others, Stances);
			if (CrusadeOrder.Kind == EHOLGridGroundKind::CrusadeRefused)
			{
				OutRefusal = CrusadeRefusedText();
				Log("Crusade: click refused, no enemy building under it (the aim stays armed)");
				return true;
			}
			Execute(Controller, CrusadeOrder);
			Controller.SetArmedMode(-1, 0.0, 0);
			return true;
		}
		TArray<int> Selected;
		HOLControllerCommand::OwnSelectedUnitIds(Controller, Selected);
		Execute(Controller, OnGroundClick(Mode, UnitId, Point, Selected));
		Controller.SetArmedMode(-1, 0.0, 0);
		return true;
	}
}
