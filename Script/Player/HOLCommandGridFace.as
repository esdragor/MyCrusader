// GLORFINDEL-1125mc (ENONCES-1125m G-6, D839): the FACE of a command grid cell (label, greyed or ready, tooltip, report name), decided in script.
// Today HOLGameScreen.cpp 1300-1372 decides it (HeroAbility, LightSeal, NecroticRage); the C++ hook that asks this rule and keeps only
// GridCell->SetCommand / SetTooltip comes in a later C++ lot (no twin: the C++ cases go when the hook is wired). NOT COMPILED when written.
// The other commands (Produce, Build, Research, Trade, Deploy, ...) are not decided here yet: their face stays empty (the C++ switch still draws them).

enum EHOLGridFaceState
{
	Ready,
	Greyed,
	Disabled, // D934: dark and not clickable (same numbers as HOLCommandGridPanelRules::StateReady / StateGreyed / StateDisabled)
}

// What the cell's command does not carry (filled by the hook from the game state): the seconds left of the cool-down shown under the label,
// the hero level an ability needs (0 when it is unlocked), and the numbers of the tooltip (HOLZoneEffect's for the Seal: radius m, duration s, slow %;
// the simulation's for the rage: duration s, +damage %, +rate %, HP lost per hit, refused under HP, stops at HP, recharge s).
struct FHOLGridFaceFacts
{
	int CooldownSeconds = 0;
	int UnlockLevel = 0;
	TArray<int> Numbers;
	// HALDIR-0025a (L64 prio:69): what greys a Produce or Build cell, read by the C++ hook from the game state (it cannot be seen from the command):
	// every queue of the unit's building full, the unit's tier not opened, and the stock below the cost (GetMissing != empty). The rule below decides.
	bool bQueueFull = false;
	bool bTierBlocked = false;
	bool bMissingResources = false;
}

struct FHOLGridCellLookView
{
	FText Label;
	EHOLGridFaceState State = EHOLGridFaceState::Ready;
	FText TooltipName;
	FText TooltipEffect;
	FName ReportName;
}

namespace HOLCommandGridFace
{
	// HALDIR-1127ar3: the pattern of a label with its seconds under it (fr / en "{0}\n{1} s", ja "{0}\n{1}秒"). Key of the former C++ face
	// (HOLGameScreen.cpp, kept so that its translations stay: Tools/Localization/fill_po.py).
	FText CooldownPattern()
	{
		return NSLOCTEXT("HOLGameScreen", "HeroAbilityCooldown", "{0}\n{1} s");
	}

	// HALDIR-1127ar3: the pattern of the rage's tooltip, {0}..{6} = FHOLGridFaceFacts::Numbers (key of the former C++ face).
	FText RageEffectPattern()
	{
		return NSLOCTEXT("HOLGameScreen", "NecroticRageEffect", "{0} s : +{1} % de dégâts, +{2} % de cadence, {3} PV perdus par coup porté. Refusée sous {4} PV, elle s'arrête à {5} PV ; recharge {6} s");
	}

	// A localized pattern filled: {0} and {1} replaced (the culture's order, separators and units kept; HOLDiplomacyPanelText::Format's way).
	FString Fill(const FString& Pattern, const FString& First, const FString& Second = "")
	{
		return Pattern.Replace("{0}", First).Replace("{1}", Second);
	}

	// A localized pattern filled with the facts' numbers: {N} = Facts.Numbers[N].
	FString FillNumbers(const FString& Pattern, const FHOLGridFaceFacts& Facts)
	{
		FString Out = Pattern;
		for (int Index = 0; Index < Facts.Numbers.Num(); Index++)
		{
			Out = Out.Replace("{" + Index + "}", "" + Facts.Numbers[Index]);
		}
		return Out;
	}

	// The label with the seconds left under it ("Sceau\n12 s"), HOLGameScreen.cpp 1337 / 1364 / 1317.
	FText WithCooldown(const FText& Short, int Seconds)
	{
		if (Seconds <= 0)
		{
			return Short;
		}
		return FText::FromString(Fill(CooldownPattern().ToString(), Short.ToString(), "" + Seconds));
	}

	int NumberAt(const FHOLGridFaceFacts& Facts, int Index)
	{
		if (Index < 0 || Index >= Facts.Numbers.Num())
		{
			return 0;
		}
		return Facts.Numbers[Index];
	}

	// D960: why a lane building (the Dawn's Field Chapel) is greyed although its age is reached: the lane it needs, in the lane units' words (D934).
	// Empty: no lane reason (the age's own reason stays).
	FText GetBuildLockReason(FName BuildingType, bool bAgeReached, int FirstTierOption)
	{
		const int Lane = HOLSpecBuildingUnlock::LaneOfBuilding(BuildingType);
		if (!bAgeReached || Lane == HOLSpecBuildingUnlock::NotALaneBuilding || FirstTierOption == Lane)
		{
			return FText();
		}
		const FString LaneName = HOLSpecializationSlot::VoieNameOf(HOLSpecialization::OptionCountOf(EHOLFaction::DawnOrder), Lane);
		return FText::FromString(Fill(NSLOCTEXT("HOLCommandGridFace", "ProduceLaneLocked", "Voie {0} requise : à choisir au palier {1} de la Spécialisation").ToString(), LaneName, "" + HOLSpecialization::FirstTier));
	}

	// D934 (ARWEN-1128d): the face of a PRODUCE cell the seat can never get (a lane unit whose lane the seat did not choose: the Templars' Frere infirmier
	// without the Foi lane). Disabled (dark, not clickable) with the lane that unlocks it in the tooltip; every other Produce cell: the empty Ready face
	// (the label, cost and the other greying stay the C++ switch's). The lock is the server's own gate (HOLSpecUnlock::CanProduce, one source).
	FHOLGridCellLookView GetProduceLockFace(const FHOLGridCommandView& Command, const FHOLSpecializationView& Spec, EHOLFaction Faction)
	{
		FHOLGridCellLookView Result;
		if (Command.Command != EHOLGridCommandKind::Produce)
		{
			return Result;
		}
		Result.ReportName = Command.TypeName;
		if (HOLSpecUnlock::CanProduce(Command.TypeName, Spec, Faction))
		{
			return Result;
		}
		Result.State = EHOLGridFaceState::Disabled;
		const int Lane = HOLSpecUnlock::LaneOfUnit(Command.TypeName);
		const FString LaneName = HOLSpecializationSlot::VoieNameOf(HOLSpecialization::OptionCountOf(EHOLFaction::Templars), Lane);
		Result.TooltipEffect = FText::FromString(Fill(NSLOCTEXT("HOLCommandGridFace", "ProduceLaneLocked", "Voie {0} requise : à choisir au palier {1} de la Spécialisation").ToString(), LaneName, "" + HOLSpecUnlock::TierOfLaneUnit(Command.TypeName)));
		return Result;
	}

	// GALADRIEL-1229 (D1008): the face of a RESEARCH cell the seat cannot open yet (the Necromancers' Tower before the Forum's tier 2 option 1). Disabled (dark) with
	// the Forum choice that opens it in the tooltip (the Legions' voie letter, as GetBuildLockReason does); every other Research cell, or the Tower once opened: the
	// empty Ready face (the label, cost and the other greying stay the C++ switch's). The lock is the grid's greying rule and the server's refusal (IsGridResearchOpen).
	FHOLGridCellLookView GetResearchLockFace(const FHOLGridCommandView& Command, int SecondTierOption)
	{
		FHOLGridCellLookView Result;
		if (Command.Command != EHOLGridCommandKind::Research)
		{
			return Result;
		}
		Result.ReportName = Command.TypeName;
		if (HOLSpecBuildingUnlock::IsGridResearchOpen(Command.TypeName, SecondTierOption))
		{
			return Result;
		}
		Result.State = EHOLGridFaceState::Disabled;
		const FString LaneName = HOLSpecializationSlot::VoieNameOf(HOLSpecialization::OptionCountOf(EHOLFaction::BlackLegions), HOLSpecBuildingUnlock::NecroTowerOption);
		Result.TooltipEffect = FText::FromString(Fill(NSLOCTEXT("HOLCommandGridFace", "ProduceLaneLocked", "Voie {0} requise : à choisir au palier {1} de la Spécialisation").ToString(), LaneName, "" + HOLSpecBuildingUnlock::DamnedPitTier));
		return Result;
	}

	// HALDIR-0025a (L64 prio:69, D839): the face of the cells HOLGameScreen.cpp's switch still decided: the greying of Produce (D282: queue full, tier not opened, stock below the cost;
	// still clickable, the click says why) and of Build (D313: stock below the cost), the five orders, Sortir tous and the site's Annuler. Same NSLOCTEXT namespace and keys as the former
	// C++ LOCTEXTs ("HOLGameScreen"), so their en / ja translations stay. Returns false for any other command (GetCellFace goes on). The label, cost and icon of a Produce / Build cell stay
	// the C++ hook's (names come from the tables); only the state and the report name are decided here. The deploy label while mounting (a progress bar) stays the C++'s too.
	bool FillOrderAndSiteFace(FHOLGridCellLookView& Result, const FHOLGridCommandView& Command, const FHOLGridFaceFacts& Facts)
	{
		if (Command.Command == EHOLGridCommandKind::Produce)
		{
			Result.State = (Facts.bQueueFull || Facts.bTierBlocked || Facts.bMissingResources) ? EHOLGridFaceState::Greyed : EHOLGridFaceState::Ready;
			Result.ReportName = Command.TypeName;
		}
		else if (Command.Command == EHOLGridCommandKind::Build)
		{
			Result.State = Facts.bMissingResources ? EHOLGridFaceState::Greyed : EHOLGridFaceState::Ready;
			Result.ReportName = Command.TypeName;
		}
		else if (Command.Command == EHOLGridCommandKind::AttackMove)
		{
			Result.State = EHOLGridFaceState::Ready;
			Result.Label = NSLOCTEXT("HOLGameScreen", "AttackMove", "Attaque");
			Result.ReportName = n"AttackMove";
			Result.TooltipName = NSLOCTEXT("HOLGameScreen", "AttackMoveName", "Attaque-déplacement");
			Result.TooltipEffect = NSLOCTEXT("HOLGameScreen", "AttackMoveEffect", "Puis clic au sol : attaque les ennemis en chemin");
		}
		else if (Command.Command == EHOLGridCommandKind::Patrol)
		{
			Result.State = EHOLGridFaceState::Ready;
			Result.Label = NSLOCTEXT("HOLGameScreen", "Patrol", "Patrouille");
			Result.ReportName = n"Patrol";
			Result.TooltipName = NSLOCTEXT("HOLGameScreen", "PatrolName", "Patrouille");
			Result.TooltipEffect = NSLOCTEXT("HOLGameScreen", "PatrolEffect", "Puis clic au sol : va-et-vient jusqu'à ce point, attaque les ennemis en chemin");
		}
		else if (Command.Command == EHOLGridCommandKind::Stop)
		{
			Result.State = EHOLGridFaceState::Ready;
			Result.Label = NSLOCTEXT("HOLGameScreen", "Stop", "Arrêt");
			Result.ReportName = n"Stop";
			Result.TooltipName = NSLOCTEXT("HOLGameScreen", "StopName", "Arrêt");
			Result.TooltipEffect = NSLOCTEXT("HOLGameScreen", "StopEffect", "Annule les ordres et le combat");
		}
		else if (Command.Command == EHOLGridCommandKind::Hold)
		{
			Result.State = EHOLGridFaceState::Ready;
			Result.Label = NSLOCTEXT("HOLGameScreen", "Hold", "Tenir");
			Result.ReportName = n"Hold";
			Result.TooltipName = NSLOCTEXT("HOLGameScreen", "HoldName", "Tenir la position");
			Result.TooltipEffect = NSLOCTEXT("HOLGameScreen", "HoldEffect", "N'attaque qu'à portée, ne poursuit pas");
		}
		else if (Command.Command == EHOLGridCommandKind::Deploy)
		{
			// G6 d: PROPOSED labels (Retours/Q-palier3-deploy-button.md); the settled label, the tooltip: mounted engines offer Démonter, others Monter.
			Result.State = EHOLGridFaceState::Ready;
			Result.ReportName = Command.bPack ? n"Pack" : n"Deploy";
			Result.Label = Command.bPack ? NSLOCTEXT("HOLGameScreen", "Pack", "Démonter") : NSLOCTEXT("HOLGameScreen", "Deploy", "Monter");
			Result.TooltipName = Command.bPack ? NSLOCTEXT("HOLGameScreen", "PackName", "Démonter l'engin") : NSLOCTEXT("HOLGameScreen", "DeployName", "Monter l'engin");
			Result.TooltipEffect = Command.bPack ? NSLOCTEXT("HOLGameScreen", "PackEffect", "Replie l'engin : il ne tire plus, il peut marcher")
				: NSLOCTEXT("HOLGameScreen", "DeployEffect", "Installe l'engin : il tire, il ne marche plus");
		}
		else if (Command.Command == EHOLGridCommandKind::UngarrisonAll)
		{
			Result.State = EHOLGridFaceState::Ready;
			Result.Label = NSLOCTEXT("HOLGameScreen", "UngarrisonAll", "Sortir");
			Result.TooltipName = NSLOCTEXT("HOLGameScreen", "UngarrisonAllName", "Sortir tous");
			Result.TooltipEffect = NSLOCTEXT("HOLGameScreen", "UngarrisonAllEffect", "Toute la garnison sort du bâtiment");
		}
		else if (Command.Command == EHOLGridCommandKind::CancelConstruction)
		{
			// The tooltip is its name alone: no amount, no effect line (the user's choice; the cancel refunds the share of the cost not built, D345). "Cancel" is the C++ report name (CancelName).
			Result.State = EHOLGridFaceState::Ready;
			Result.Label = NSLOCTEXT("HOLGameScreen", "Cancel", "Annuler");
			Result.ReportName = n"Cancel";
			Result.TooltipName = NSLOCTEXT("HOLGameScreen", "CancelSite", "Annuler la construction");
		}
		else
		{
			return false;
		}
		return true;
	}

	// G-6: the face of the cell of this command. Seal / rage: the seconds left (Facts.CooldownSeconds) grey the cell; hero ability: the seconds are the
	// command's own (CooldownSeconds), a locked one shows the level it needs instead of its effect and no seconds.
	FHOLGridCellLookView GetCellFace(const FHOLGridCommandView& Command, const FHOLGridFaceFacts& Facts)
	{
		FHOLGridCellLookView Result;
		Result.State = Command.bGreyed ? EHOLGridFaceState::Greyed : EHOLGridFaceState::Ready;
		if (FillOrderAndSiteFace(Result, Command, Facts))
		{
			return Result;
		}
		if (Command.Command == EHOLGridCommandKind::LightSeal)
		{
			Result.Label = WithCooldown(NSLOCTEXT("HOLCommandGridFace", "LightSealShort", "Sceau"), Facts.CooldownSeconds);
			if (Facts.CooldownSeconds > 0)
			{
				Result.State = EHOLGridFaceState::Greyed;
			}
			Result.ReportName = n"LightSeal";
			Result.TooltipName = NSLOCTEXT("HOLCommandGridFace", "LightSealName", "Sceau de lumière");
			Result.TooltipEffect = FText::FromString(FillNumbers(NSLOCTEXT("HOLCommandGridFace", "LightSealEffect", "Puis clic au sol, à 8 m du Moine au plus : une zone de {0} m de rayon pendant {1} s ; les ennemis dedans sont ralentis de {2} % ; recharge 40 s").ToString(), Facts));
		}
		else if (Command.Command == EHOLGridCommandKind::KnightChallenge)
		{
			// D923: label "Defi" with the seconds left under it, full name in the tooltip; the numbers (8 m, 8 s, 45 s) are the table row KnightChallenge (UnitAbilities.csv).
			Result.Label = WithCooldown(NSLOCTEXT("HOLCommandGridFace", "KnightChallengeShort", "Défi"), Facts.CooldownSeconds);
			if (Facts.CooldownSeconds > 0)
			{
				Result.State = EHOLGridFaceState::Greyed;
			}
			Result.ReportName = n"KnightChallenge";
			Result.TooltipName = NSLOCTEXT("HOLCommandGridFace", "KnightChallengeName", "Défi du Chevalier");
			Result.TooltipEffect = HOLUnitAbilityTable::Description(HOLUnitAbilityTable::KnightChallenge);
		}
		else if (Command.Command == EHOLGridCommandKind::NecroticCurse)
		{
			// GALADRIEL-1435c: label with the seconds left under it, the numbers in the tooltip are the table row NecroticCurse (UnitAbilities.csv, Effects.csv); no icon (text cell, Placeholders.txt).
			Result.Label = WithCooldown(NSLOCTEXT("HOLCommandGridFace", "NecroticCurseShort", "Malédiction"), Facts.CooldownSeconds);
			if (Facts.CooldownSeconds > 0)
			{
				Result.State = EHOLGridFaceState::Greyed;
			}
			Result.ReportName = n"NecroticCurse";
			Result.TooltipName = NSLOCTEXT("HOLCommandGridFace", "NecroticCurseName", "Malédiction nécrotique");
			Result.TooltipEffect = HOLUnitAbilityTable::Description(HOLUnitAbilityTable::NecroticCurse);
		}
		else if (Command.Command == EHOLGridCommandKind::RaiseCorpse)
		{
			// GALADRIEL-2230 (D1029): a text cell (no icon, Placeholders.txt); no cool-down, the channel (3 s, 2.25 s with the Tower) is the server's.
			Result.Label = NSLOCTEXT("HOLCommandGridFace", "RaiseCorpseShort", "Lever");
			Result.ReportName = n"RaiseCorpse";
			Result.TooltipName = NSLOCTEXT("HOLCommandGridFace", "RaiseCorpseName", "Lever un cadavre");
			Result.TooltipEffect = NSLOCTEXT("HOLCommandGridFace", "RaiseCorpseEffect", "Le Nécromancien relève le cadavre le plus proche, à 12 m au plus, en squelette : 3 s de canalisation (2,25 s avec la Tour des nécromanciens), 1 place de population.");
		}
		else if (Command.Command == EHOLGridCommandKind::CrusadeCall)
		{
			// ELROND-1415 (D948): a text cell (no icon, Placeholders.txt); the cooldown is the server's (ServerCrusadeCall), the call costs and gives no gold (D963); GLORFINDEL-1216: during the cool-down the cell is greyed with the seconds left, like the Curse (the end is the slot's PowerCooldownEndMs, HOLRpc::NoteCrusadeCall).
			Result.Label = WithCooldown(NSLOCTEXT("HOLCommandGridFace", "CrusadeCallShort", "Croisade"), Facts.CooldownSeconds);
			if (Facts.CooldownSeconds > 0)
			{
				Result.State = EHOLGridFaceState::Greyed;
			}
			Result.ReportName = n"CrusadeCall";
			Result.TooltipName = NSLOCTEXT("HOLCommandGridFace", "CrusadeCallName", "Appel de croisade");
			Result.TooltipEffect = NSLOCTEXT("HOLCommandGridFace", "CrusadeCallEffect", "Appelle la croisade des Templiers ; le bouton se grise avec les secondes restantes pendant la recharge.");
		}
		else if (Command.Command == EHOLGridCommandKind::AlarmBell)
		{
			// GLORFINDEL-1320 (D883): a text cell (no icon, Placeholders.txt); no cost, no cool-down.
			Result.Label = NSLOCTEXT("HOLCommandGridFace", "AlarmBellShort", "Cloche");
			Result.ReportName = n"AlarmBell";
			Result.TooltipName = NSLOCTEXT("HOLCommandGridFace", "AlarmBellName", "Cloche d'alarme");
			Result.TooltipEffect = NSLOCTEXT("HOLCommandGridFace", "AlarmBellEffect", "Les Paysans proches entrent en garnison dans ce Centre secondaire (dans la limite de ses places).");
		}
		else if (Command.Command == EHOLGridCommandKind::GreatHarvest)
		{
			// CELEBORN-0935 (D1089): a text cell (no icon, Placeholders.txt); greyed under level 10 (the rule); the cool-down is the server's (HOLGreatHarvest, 120 s) and is not mirrored to the cell yet.
			Result.Label = WithCooldown(NSLOCTEXT("HOLCommandGridFace", "GreatHarvestShort", "Moisson"), Facts.CooldownSeconds);
			if (Command.bGreyed || Facts.CooldownSeconds > 0)
			{
				Result.State = EHOLGridFaceState::Greyed;
			}
			Result.ReportName = n"GreatHarvest";
			Result.TooltipName = NSLOCTEXT("HOLCommandGridFace", "GreatHarvestName", "Grande Moisson");
			Result.TooltipEffect = NSLOCTEXT("HOLCommandGridFace", "GreatHarvestEffect", "Le Seigneur damné exécute les ennemis blessés dans la zone annoncée et récupère de la vie (niveau 10).");
		}
		else if (Command.Command == EHOLGridCommandKind::NecroticRage)
		{
			Result.Label = WithCooldown(NSLOCTEXT("HOLCommandGridFace", "NecroticRageShort", "Rage"), Facts.CooldownSeconds);
			if (Facts.CooldownSeconds > 0)
			{
				Result.State = EHOLGridFaceState::Greyed;
			}
			Result.ReportName = n"NecroticRage";
			Result.TooltipName = NSLOCTEXT("HOLCommandGridFace", "NecroticRageName", "Rage nécrotique");
			Result.TooltipEffect = FText::FromString(FillNumbers(RageEffectPattern().ToString(), Facts));
		}
		else if (Command.Command == EHOLGridCommandKind::HeroAbility)
		{
			// Ability numbers: Aura 0, CloseRanks 1, Banner 2 (FHOLGridCommandView::Ability).
			bool bBanner = Command.Ability == 2;
			bool bBulwark = Command.Ability == 3;
			bool bLocked = Facts.UnlockLevel > 0;
			FText Short = bBulwark ? NSLOCTEXT("HOLCommandGridFace", "LastBulwarkShort", "Rempart") : bBanner ? NSLOCTEXT("HOLCommandGridFace", "BannerShort", "Bannière") : NSLOCTEXT("HOLCommandGridFace", "CloseRanksShort", "Rangs");
			Result.Label = bLocked ? Short : WithCooldown(Short, Command.CooldownSeconds);
			Result.ReportName = bBulwark ? n"LastBulwark" : bBanner ? n"Banner" : n"CloseRanks";
			Result.TooltipName = bBulwark ? NSLOCTEXT("HOLCommandGridFace", "LastBulwarkName", "Dernier Rempart") : bBanner ? NSLOCTEXT("HOLCommandGridFace", "BannerName", "Bannière de l'Aube") : NSLOCTEXT("HOLCommandGridFace", "CloseRanksName", "Serrez les rangs");
			if (bLocked)
			{
				Result.TooltipEffect = FText::FromString(Fill(NSLOCTEXT("HOLGameScreen", "HeroAbilityLocked", "Niveau {0} requis").ToString(), "" + Facts.UnlockLevel));
			}
			else if (bBulwark)
			{
				Result.TooltipEffect = NSLOCTEXT("HOLCommandGridFace", "LastBulwarkEffect", "Les unités du héros et de ses alliés à 20 m ne tombent plus sous 1 PV pendant 10 s ; recharge 120 s");
			}
			else if (bBanner)
			{
				Result.TooltipEffect = NSLOCTEXT("HOLGameScreen", "BannerEffect", "Puis clic au sol, à 16 m du héros au plus : son aura (−15 % de dégâts reçus à 12 m) pendant 45 s ; recharge 120 s");
			}
			else
			{
				Result.TooltipEffect = NSLOCTEXT("HOLGameScreen", "CloseRanksEffect", "Immobilise 15 s les unités à 12 m du héros (formation défensive) : elles restent sur place et reçoivent −25 % de dégâts ; recharge 60 s");
			}
		}
		return Result;
	}
}
