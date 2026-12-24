// MIG-C-CommandGrid, lot G1 (SAURON-1119t, D830, D836, D839): the CONTENT of the 3 x 4 command grid, first half, in script. NOT COMPILED when written.
// Port of Source/HeroesOfLiberty/Player/HOLCommandGrid.cpp lines 38-237 (GetCommand, GetOrder, the Market's trades, the ages, the cursor), same tables,
// same decisions. The C++ bodies are gone (lot L3): HOLCommandGrid.cpp keeps only the bridge to this rule (UHOLCommandGridBoard), no C++ twin.
// The input is FHOLGridContextView and the output FHOLGridCommandView (the USTRUCTs of UHOLCommandGridReadLibrary): nothing else is called, except
//   - HOLCommandGridRead::GetSpecializationCell: the cell of the first specialization option is the cvar hol.UI.SpecializationCell, registered in C++
//     (HOLCommandGrid.cpp, default 6; D868: a Templar seat's 3 lanes start one cell left, 5 6 7): a setting, not a rule; read through the library until the cvar moves (TYPES_A_EXPOSER, see the report);
//   - HOLHeroAbilityRead::IsUnlocked (the hero's rule, which stays in C++ for the server): the abilities' unlock level.
// NOT ported (data not exposed to script): SetSpecialization / GetOpenSpecializationTier (FHOLSpecializationView). The second half (PressKey, ClickAge,
// Check*, Describe, groups, MergeCommands) is lots G2a / G2b.
// Numbers of the hero abilities, as FHOLGridCommandView::Ability holds them: Aura 0, CloseRanks 1, Banner 2 (EHOLHeroAbility's order).

namespace HOLCommandGridRules
{
	// The grid's size and cells (HOLCommandGrid.h:278-320); a constant of a file is not seen by another file, hence the accessors below.
	const int NumCells = 12;
	const int GridColumns = 4;
	const int CancelCell = 11;
	const int ResearchFirstCell = 8;
	const int NumAges = 4;
	const int TradableGoods = 3;
	const int SpecializationOptions = 2;
	const int AttackMoveCell = 4;
	const int StopCell = 5;
	const int HoldCell = 11;
	const int DeployCell = 6;
	const int PatrolCell = 7;
	// D813 (Q-garrison-ui Q1 C, Q-garrison-cell): the Sortir tous cell of a finished building with occupants; one line to move it (F on the AZERTY grid, second row, last column).
	const int UngarrisonAllCell = 7;
	// D1076 (answer 2026-12-18 17:4x, GLORFINDEL-1940): the Forum has NO Sortir tous exception any more (the old D1005 case 3 is gone). The lane that sat on the case 7
	// leaves it for this free case (R, cell 3: the Forum's units are cells 0 1, the Crusade call 4) while the garrison is occupied.
	const int ForumLaneMovedCell = 3;
	const int HeroAbilityCloseRanks = 1;
	const int HeroAbilityBanner = 2;
	const int HeroAbilityLastBulwark = 3;
	const float LockedAgePanelOpacity = 0.55f;

	int GetNumCells() { return NumCells; }
	int GetGridColumns() { return GridColumns; }
	int GetCancelCell() { return CancelCell; }
	int GetUngarrisonAllCell() { return UngarrisonAllCell; }
	// D1076 (GLORFINDEL-1940): the Sortir tous cell of a garrison: case 7 (F) on EVERY garrison, the main Forum included (bPrimaryForum kept for the callers). The ONLY
	// place of this choice (the rule below reads it).
	int GetUngarrisonAllCellFor(bool bPrimaryForum) { return UngarrisonAllCell; }
	int GetResearchFirstCell() { return ResearchFirstCell; }
	int GetNumAges() { return NumAges; }
	int GetTradableGoods() { return TradableGoods; }
	int GetAttackMoveCell() { return AttackMoveCell; }
	int GetStopCell() { return StopCell; }
	int GetHoldCell() { return HoldCell; }
	int GetDeployCell() { return DeployCell; }
	// GLORFINDEL-1044 (p219): the patrol, case F (second row, last column) of the units' orders panel.
	int GetPatrolCell() { return PatrolCell; }
	float GetLockedAgePanelOpacity() { return LockedAgePanelOpacity; }

	// S1-d (GLORFINDEL-1123o): the Monk's Seal of Light cell (R, cell 3: free next to the hero's A Z and the rage's E); default pending the user's choice of key (Q-sceau-touche).
	int GetMonkSealCell()
	{
		return 3;
	}

	// D997 (Q-ecarts-docs-1201 question 7 = A, after D923): the Virtuous Knight's Defi cell (W, cell 8, first of the third row; Q stays the attack-move); the ONLY place of this choice.
	int GetKnightChallengeCell()
	{
		return 8;
	}

	// GALADRIEL-1435c, moved by GALADRIEL-2210 (D996, Q-ecarts-docs-1201 question 6 = A): the Necromancer's curse cell is X (cell 9: second of the third row W X C V; F, cell 7, stays the Patrouille's key). The ONLY place of this choice.
	int GetNecroCurseCell()
	{
		return 9;
	}

	// GALADRIEL-2230 (D1029 = A): the Necromancer's raise cell, V (cell 11, last of the third row W X C V). Touch and cell NOT yet chosen by the player (Retours\Q-necro-levee-touche.md, default V). The ONLY place of this choice.
	int GetRaiseCorpseCell()
	{
		return 11;
	}

	// ELROND-1415 (D948, D956): the Templar crusade call cell on the main Forum (Q, cell 4: after the Forum's units 0 1 and before the 3 lanes 5 6 7; the Forum produces 2 types, a new
	// Produce past cell 3 would win the cell, the test counts it). The ONLY place of this choice.
	int GetCrusadeCallCell()
	{
		return 4;
	}

	// GLORFINDEL-1320 (D883, answer 2026-12-11): the alarm bell cell of the finished secondary centre (W, cell 8 = the research row's first cell: the secondary centre has no research). The ONLY place of this choice.
	int GetAlarmBellCell()
	{
		return 8;
	}

	// CELEBORN-0935 (D36, D55, D1089): the Damned Lord's Great Harvest cell (key C, cell 10 of the AZERTY grid A Z E R / Q S D F / W X C V; X is the necromancer's cell 9: free among the hero's A Z E, the Seal's R, the Defi's W, the necromancer's S/V cells and the orders); the ONLY place of this choice.
	int GetGreatHarvestCell()
	{
		return 10;
	}

	// GetRageCell / GetHeroAbilityCell (cpp 136-143): the rage on E (cell 2); the cry on A, the banner on Z; the aura has no cell.
	int GetRageCell()
	{
		return 2;
	}

	int GetHeroAbilityCell(int Ability)
	{
		if (Ability == HeroAbilityCloseRanks)
		{
			return 0;
		}
		if (Ability == HeroAbilityBanner)
		{
			return 1;
		}
		// CELEBORN-0830: Dernier Rempart on E (cell 2), taken by the rage when a rage unit is selected with the hero (GetCommand tests the rage first).
		if (Ability == HeroAbilityLastBulwark)
		{
			return 2;
		}
		return -1;
	}

	// GetCategoryRow (cpp 212-215): the row of a category on the panel's page.
	int GetCategoryRow(EHOLBuildingCategory Category)
	{
		if (Category == EHOLBuildingCategory::Economic)
		{
			return 0;
		}
		if (Category == EHOLBuildingCategory::Military)
		{
			return 1;
		}
		return 2;
	}

	// GetTradeCell (cpp 145-153): purchases on the top row (A Z E), sales on the second (Q S D).
	int GetTradeCell(EHOLResource Resource, bool bBuy)
	{
		int Good = int(Resource);
		if (Good < 0 || Good >= TradableGoods)
		{
			return -1;
		}
		return (bBuy ? 0 : GridColumns) + Good;
	}

	// GetTradeGain / GetTradeGainText (cpp 155-166, D781): "+Amount" and the logo (the resource bought, Gold when selling).
	FHOLTradeGainView GetTradeGain(EHOLResource Resource, bool bBuy, int Received)
	{
		FHOLTradeGainView Gain;
		Gain.Amount = Math::Max(Received, 0);
		Gain.Logo = bBuy ? Resource : EHOLResource::Gold;
		return Gain;
	}

	FString GetTradeGainText(const FHOLTradeGainView& Gain)
	{
		return f"+{Gain.Amount}";
	}

	// GetReportName (cpp 45-54): the short name of a specialization cell for hol.HUD.Report ("SpecializeT1A"); None for any other command.
	FName GetReportName(const FHOLGridCommandView& Command)
	{
		if (Command.Command != EHOLGridCommandKind::Specialize && Command.Command != EHOLGridCommandKind::CancelSpecialization)
		{
			return FName();
		}
		FString Verb = Command.Command == EHOLGridCommandKind::Specialize ? "Specialize" : "CancelSpecialization";
		FString Letter = Command.Option == 0 ? "A" : (Command.Option == 1 ? "B" : "C");
		return FName(f"{Verb}T{Command.Tier}{Letter}");
	}

	// One hero ability's cell (cpp 124-130): greyed when not unlocked at the hero's level or cooling down; the seconds left (0 when none told).
	FHOLGridCommandView MakeHeroAbilityCommand(const FHOLGridContextView& Context, int Ability)
	{
		FHOLGridCommandView Result;
		Result.Command = EHOLGridCommandKind::HeroAbility;
		Result.Ability = Ability;
		int Cooldown = Ability >= 0 && Ability < Context.HeroCooldownSeconds.Num() ? Context.HeroCooldownSeconds[Ability] : 0;
		Result.CooldownSeconds = Math::Max(0, Cooldown);
		Result.bGreyed = !HOLHeroAbilityRead::IsUnlocked(EHOLHeroAbility(Ability), Context.HeroLevel) || Result.CooldownSeconds > 0;
		return Result;
	}

	// D1076 (GLORFINDEL-1940): the specialization option shown on this cell of the Forum's grid (-1 = none). The options sit on FirstOption .. FirstOption + OptionCount - 1;
	// while the garrison is occupied the option that would sit on the Sortir tous cell is shown on ForumLaneMovedCell instead (the case 7 is Sortir tous then).
	int GetSpecializationOptionAt(const FHOLGridContextView& Context, int Cell, int FirstOption, int OptionCount)
	{
		int Collides = Context.bGarrisonOccupied ? GetUngarrisonAllCell() - FirstOption : -1;
		bool bCollides = Collides >= 0 && Collides < OptionCount;
		if (bCollides && Cell == ForumLaneMovedCell)
		{
			return Collides;
		}
		if (Cell >= FirstOption && Cell < FirstOption + OptionCount && !(bCollides && Cell - FirstOption == Collides))
		{
			return Cell - FirstOption;
		}
		return -1;
	}

	// GetCommand (cpp 55-134): what the cell of the grid on the right shows for this selection.
	FHOLGridCommandView GetCommand(const FHOLGridContextView& Context, int Cell)
	{
		return GetCommandWithOptions(Context, Cell, SpecializationOptions);
	}

	// GLORFINDEL-1120pd (D868 follow-up): the grid of a seat of this faction (EHOLFaction index; -1 = unknown = the default two options). The game's board asks THIS
	// entry with FHOLGridContext::SpecializationFaction, so a Templar seat shows its 3 lanes (5 6 7), the others 2 (6 7).
	FHOLGridCommandView GetCommandForFaction(const FHOLGridContextView& Context, int Cell, int Faction)
	{
		int OptionCount = Faction >= 0 ? HOLSpecialization::OptionCountOf(EHOLFaction(Faction)) : SpecializationOptions;
		return GetCommandWithOptions(Context, Cell, OptionCount);
	}

	// ELROND-1120e (morceau 7): the same, with the number of specialization options of the seat's faction (HOLSpecialization::OptionCountOf: 3 for the Templars).
	FHOLGridCommandView GetCommandWithOptions(const FHOLGridContextView& Context, int Cell, int OptionCount)
	{
		FHOLGridCommandView Result;
		if (Cell < 0 || Cell >= NumCells)
		{
			return Result;
		}
		if (Context.bOwnBuilding)
		{
			// A main forum down produces nothing and is no site to cancel (V2.3a, D351).
			if (Context.bForumDown)
			{
				return Result;
			}
			// A building under construction produces nothing (D312); its site may be cancelled (D311), one at a time.
			if (!Context.bBuildingFinished)
			{
				if (Cell == CancelCell && !Context.bBuildingGroup)
				{
					Result.Command = EHOLGridCommandKind::CancelConstruction;
				}
				return Result;
			}
			// M5: a Market produces nothing; its cells are the trades (PURCHASES on the top row A Z E, SALES on the second Q S D).
			if (Context.bMarket)
			{
				int Good = Cell % GridColumns;
				if (Cell < 2 * GridColumns && Good < TradableGoods)
				{
					Result.Command = EHOLGridCommandKind::Trade;
					Result.Resource = EHOLResource(Good);
					Result.bBuy = Cell < GridColumns;
				}
				return Result;
			}
			TArray<FName> ResearchCells = GetResearchLineCells(Context.Researches, Context.Researched);
			// D868: the cvar cell is the first option of a two-option choice; a third option shifts the row one cell left (Templars: 5 6 7, the research row at 8 stays visible).
			int FirstOption = HOLCommandGridRead::GetSpecializationCell(0) - (OptionCount - SpecializationOptions);
			if (Cell < Context.Produces.Num())
			{
				Result.Command = EHOLGridCommandKind::Produce;
				Result.TypeName = Context.Produces[Cell];
				// GALADRIEL-1447 (D184, L11): the Abomination cell stays greyed until the owner has finished the Suture Pit (the server refuses it too: HOLRpc::QueueProductionAbominationRefusal).
				Result.bGreyed = HOLAbomination::IsGridCellGreyed(Result.TypeName, Context.Researched);
			}
			else if (Context.bCrusadeSeat && Context.bPrimaryForum && !Context.bBuildingGroup && Cell == GetCrusadeCallCell())
			{
				// ELROND-1415 (D948, D956): the finished main Forum of a Templar seat calls the crusade (the Produce cells above keep their cells first).
				Result.Command = EHOLGridCommandKind::CrusadeCall;
			}
			else if (Context.bSecondaryCentre && !Context.bBuildingGroup && Cell == GetAlarmBellCell())
			{
				// GLORFINDEL-1320 (D883, answer 2026-12-11): the finished secondary centre rings the alarm bell: the Peasants near enter its garrison (an instant order, no aim).
				Result.Command = EHOLGridCommandKind::AlarmBell;
			}
			else if (Context.bGarrisonOccupied && !Context.bBuildingGroup && Cell == GetUngarrisonAllCellFor(Context.bPrimaryForum))
			{
				// D813 (Q-garrison-ui Q1 C): the garrison's Sortir tous cell (HOLControllerCommand::RequestUngarrisonAllSelected).
				Result.Command = EHOLGridCommandKind::UngarrisonAll;
			}
			else if (Context.bPrimaryForum && !Context.bBuildingGroup && Context.SpecializationTier > 0
				&& GetSpecializationOptionAt(Context, Cell, FirstOption, OptionCount) >= 0)
			{
				// SP3 (D332, D684, D785): the open tier's options (two, three for the Templars); the running one cancels at no cost (its time left on the cell), the
				// other still starts (it replaces).
				Result.Option = GetSpecializationOptionAt(Context, Cell, FirstOption, OptionCount);
				Result.Tier = Context.SpecializationTier;
				bool bRunning = Result.Option == Context.SpecializationPendingOption;
				Result.Command = bRunning ? EHOLGridCommandKind::CancelSpecialization : EHOLGridCommandKind::Specialize;
				Result.RemainingMs = bRunning ? Context.SpecializationRemainingMs : 0;
			}
			else if (Cell >= ResearchFirstCell && Cell < NumCells && Cell - ResearchFirstCell < ResearchCells.Num())
			{
				// The technology row (W X C V, D30, D856): ONE cell per LINE of technologies, the next level to research of that line, after its units.
				Result.Command = EHOLGridCommandKind::Research;
				Result.TypeName = ResearchCells[Cell - ResearchFirstCell];
				// GALADRIEL-1254 (D1008): a lane technology (the Necromancers' Tower) stays greyed until the seat's tier 2 option is its own (the server refuses it too:
				// HOLRpc::QueueProductionResearchRefusal). The building branch of the controller fills SecondTierOption.
				Result.bGreyed = !HOLSpecBuildingUnlock::IsGridResearchOpen(Result.TypeName, Context.SecondTierOption);
			}
			return Result;
		}
		if (Context.bMonkUnit && Cell == GetMonkSealCell())
		{
			Result.Command = EHOLGridCommandKind::LightSeal;
			return Result;
		}
		if (Context.bKnightUnit && Cell == GetKnightChallengeCell())
		{
			Result.Command = EHOLGridCommandKind::KnightChallenge;
			return Result;
		}
		if (Context.bNecromancerUnit && Cell == GetNecroCurseCell())
		{
			Result.Command = EHOLGridCommandKind::NecroticCurse;
			return Result;
		}
		if (Context.bNecromancerUnit && Cell == GetRaiseCorpseCell())
		{
			Result.Command = EHOLGridCommandKind::RaiseCorpse;
			return Result;
		}
		if (Context.bRageUnit && Cell == GetRageCell())
		{
			Result.Command = EHOLGridCommandKind::NecroticRage;
			return Result;
		}
		if (Context.bDamnedLord && Cell == GetGreatHarvestCell())
		{
			// CELEBORN-0935 (D36, D55, D1089): the Damned Lord's level 10 cell; shown greyed under the unlock level (the server refuses it too: ServerCastGreatHarvest -> HOLGreatHarvest::Decide).
			Result.Command = EHOLGridCommandKind::GreatHarvest;
			Result.bGreyed = Context.HeroLevel < HOLGreatHarvest::UnlockLevel();
			return Result;
		}
		if (Context.bHero)
		{
			if (Cell == GetHeroAbilityCell(HeroAbilityCloseRanks))
			{
				Result = MakeHeroAbilityCommand(Context, HeroAbilityCloseRanks);
			}
			if (Cell == GetHeroAbilityCell(HeroAbilityBanner))
			{
				Result = MakeHeroAbilityCommand(Context, HeroAbilityBanner);
			}
			if (Cell == GetHeroAbilityCell(HeroAbilityLastBulwark))
			{
				Result = MakeHeroAbilityCommand(Context, HeroAbilityLastBulwark);
			}
		}
		return Result;
	}

	// D856 (Retours\Q-forge-technologies.md, answer A): the research row shows one cell per LINE of technologies. A line is a technology
	// with no Requires and the technologies chained to it by the Requires column (I <- II <- III), lines in the order of the table
	// (`Researches`). Each cell shows the next level not yet researched of its line (`Researched`: what the owner has done); a line
	// with every level done keeps its last level (the grid then reads it as done). The table's own order of the levels is not assumed.
	TArray<FName> GetResearchLineCells(const TArray<FName>& Researches, const TArray<FName>& Researched)
	{
		TArray<FName> Cells;
		FName NoName;
		for (int Head = 0; Head < Researches.Num(); Head++)
		{
			if (HOLCommandGridRead::GetTechnologyRequires(Researches[Head]) != NoName)
			{
				continue;
			}
			FName Shown = Researches[Head];
			for (int Step = 0; Step < Researches.Num(); Step++)
			{
				if (!Researched.Contains(Shown))
				{
					break;
				}
				bool bAdvanced = false;
				for (int Next = 0; Next < Researches.Num() && !bAdvanced; Next++)
				{
					if (HOLCommandGridRead::GetTechnologyRequires(Researches[Next]) == Shown)
					{
						Shown = Researches[Next];
						bAdvanced = true;
					}
				}
				if (!bAdvanced)
				{
					break;
				}
			}
			Cells.Add(Shown);
		}
		return Cells;
	}

	// D1125 (HALDIR-1217, merged grid of the hero): true when the grid's own command holds the cell (GetCommand), so that the order of that cell yields:
	// Q Attaque, S Arret, F Patrouille, V Tenir stay where they are beside the hero's abilities (A Z E, C), and give way only to a command on their cell
	// (the necromancer's raise on V). GetCommand never calls GetOrder.
	bool IsOrderCellTaken(const FHOLGridContextView& Context, int Cell)
	{
		return GetCommand(Context, Cell).Command != EHOLGridCommandKind::None;
	}

	// GetOrder (cpp 168-183): the orders' panel left of the grid: Q attack-move (soldiers, no king alone), S stop, V hold, D deploy / pack.
	FHOLGridCommandView GetOrder(const FHOLGridContextView& Context, int Cell)
	{
		FHOLGridCommandView Result;
		if (Context.bOwnUnits && !Context.bOwnBuilding)
		{
			// D1125: the order yields only a cell the grid's own command holds.
			if (IsOrderCellTaken(Context, Cell))
			{
				return Result;
			}
			if (Cell == AttackMoveCell && Context.bSoldiers && !Context.bOnlyKings)
			{
				Result.Command = EHOLGridCommandKind::AttackMove;
			}
			else if (Cell == PatrolCell && Context.bSoldiers && !Context.bOnlyKings)
			{
				Result.Command = EHOLGridCommandKind::Patrol;
			}
			else if (Cell == StopCell)
			{
				Result.Command = EHOLGridCommandKind::Stop;
			}
			else if (Cell == HoldCell && !Context.bOnlyKings)
			{
				Result.Command = EHOLGridCommandKind::Hold;
			}
			if (Cell == DeployCell && Context.bDeployables)
			{
				Result.Command = EHOLGridCommandKind::Deploy;
				Result.bPack = Context.bDeployedAny;
			}
		}
		return Result;
	}

	// GetMouseCursor (cpp 184-188): the attack cursor (crosshairs) while Q waits for its point and no building is being placed; else the arrow.
	// Returns the decision as a bool: EMouseCursor is not read in script (the bridge maps true to Crosshairs, false to Default).
	bool IsAttackCursor(bool bAttackMoveArmed, bool bPlacing)
	{
		return bAttackMoveArmed && !bPlacing;
	}

	// IsBuildGrid (cpp 189-192): the builders' grid, shown when no building is selected and the builders are alone.
	bool IsBuildGrid(const FHOLGridContextView& Context)
	{
		return !Context.bOwnBuilding && Context.bBuilders && !Context.bSoldiers;
	}

	// The buildable types are three parallel arrays (FHOLGridContext::Buildable is built from the shortest, cpp library ToRule 39-48).
	int GetBuildableCount(const FHOLGridContextView& Context)
	{
		return Math::Min(Math::Min(Context.BuildableTypes.Num(), Context.BuildableCells.Num()), Context.BuildableAges.Num());
	}

	bool IsBuildableAlwaysOpen(const FHOLGridContextView& Context, int Index)
	{
		return Index >= 0 && Index < Context.BuildableAlwaysOpen.Num() && Context.BuildableAlwaysOpen[Index];
	}

	// IsAgeReached / IsAgeOpen / GetAgePanelOpacity (cpp 194-210).
	bool IsAgeReached(const FHOLGridContextView& Context, int Age)
	{
		return Age >= 0 && Age < NumAges && Age <= Context.ReachedAge;
	}

	bool IsAgeOpen(const FHOLGridContextView& Context, int Age)
	{
		if (IsAgeReached(Context, Age))
		{
			return true;
		}
		if (Age < 0 || Age >= NumAges)
		{
			return false;
		}
		int Count = GetBuildableCount(Context);
		for (int Index = 0; Index < Count; Index++)
		{
			if (Context.BuildableAges[Index] == Age && IsBuildableAlwaysOpen(Context, Index))
			{
				return true;
			}
		}
		return false;
	}

	float GetAgePanelOpacity(const FHOLGridContextView& Context, int Age)
	{
		// A page faded only while nothing on it can be built (a Nomad's first forum opens its page, D797).
		return IsAgeOpen(Context, Age) ? 1.0f : LockedAgePanelOpacity;
	}

	// GetAgeBuilding (cpp 217-237): the cell of a building on an age's panel (builders' grid only); greyed while its age is not reached.
	FHOLGridCommandView GetAgeBuilding(const FHOLGridContextView& Context, int Age, int Cell)
	{
		FHOLGridCommandView Result;
		if (!IsBuildGrid(Context) || Age < 0 || Age >= NumAges || Cell < 0 || Cell >= NumCells)
		{
			return Result;
		}
		FName NoName;
		int Count = GetBuildableCount(Context);
		for (int Index = 0; Index < Count; Index++)
		{
			if (Context.BuildableCells[Index] == Cell && Context.BuildableAges[Index] == Age && Context.BuildableTypes[Index] != NoName)
			{
				Result.Command = EHOLGridCommandKind::Build;
				Result.TypeName = Context.BuildableTypes[Index];
				Result.Age = Age;
				Result.bGreyed = !IsAgeReached(Context, Age) && !IsBuildableAlwaysOpen(Context, Index);
				// ELROND-1415 (File:20 item 5): a lane building (Field Chapel) stays greyed until the seat's tier 1 lane is its own (HOLSpecBuildingUnlock, the server's gate: ServerPlaceBuilding).
				// GALADRIEL-1040: any tier (the Damned Pit is the seat's tier 2 option 0): the option of the building's own tier.
				if (!HOLSpecBuildingUnlock::IsGridLaneOpen(Result.TypeName, Context.FirstTierOption, Context.SecondTierOption))
				{
					Result.bGreyed = true;
				}
				break;
			}
		}
		return Result;
	}
}
