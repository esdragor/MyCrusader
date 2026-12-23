// CELEBORN-1605i (D1104, Docs/GDD/Systemes/15_Interface/GrilleDeCommandes.md task prio:5 step 4): the EXPLANATION line of a grid cell's tooltip, right under the
// command's name (UHOLGridCell::SetTooltipExplanation): what a unit or a building does for the player, in the player's language.
// ONE source per command, nothing typed twice:
//   - a unit or building whose role is already written for the player (the Factions page's own mechanics, HOLFactionInfoRules: the Luminous Monk, the Virtuous Knight, the
//     Necromancer, the Zombie, the Damned Warrior, the Sanctuary and the Field Chapel; the Lay Brother's line of the former C++ tooltip) takes THAT text;
//   - every other one is told from its row of the game's tables (Tools/Data/UnitTypes.csv, BuildingTypes.csv): gathering, healing, siege, ranged or melee attack, the
//     categories of its bonuses, the armour it ignores; population, deposit, units trained, technologies, garrison, shooting, a field. One short phrase per fact (keyed
//     NSLOCTEXT, translated in Game.po en / ja), nothing a row does not say;
//   - a row that says nothing a player can read (walls, gates, the Market, the Legions' Pit and Cemetery, the Crusade Preacher, the Standard Bearer) gets no line (empty text).
// The figures stay where they were: the cost line and the effect line (« +10 population », « Dépôt : bois », « Produit : ... ») under the explanation.
// Callers: HOLCommandGridPanel.as (after ApplyGridCell and the locks) and HOLAgePanels.as (after FillAgeCellWithReason).

namespace HOLCommandExplanation
{
	// EHOLArmorCategory as ints (FHOLUnitTypeSummary): 0 LightInfantry, 1 HeavyInfantry, 2 Ranged, 3 Cavalry, 4 Siege, 5 Peasant, 6 GunpowderInfantry, 7 Heavy.
	const int CategoryCavalry = 3;
	const int CategoryHeavy = 7;
	// EHOLAttackType as ints: 0 Melee, 1 Ranged, 2 Siege, 3 Hero.
	const int AttackRanged = 1;
	const int AttackSiege = 2;
	// EHOLBuildingCategory: 2 Technological.

	// The separator of two phrases on one line (fr " ; ", en "; ", ja "、").
	FText Separator() { return NSLOCTEXT("HOLCommandExplanation", "Separator", " ; "); }

	// A category of units, as a bonus names it (« efficace contre : cavalerie »).
	FText CategoryName(int Category)
	{
		if (Category == 0)
			return NSLOCTEXT("HOLCommandExplanation", "CategoryLightInfantry", "infanterie légère");
		if (Category == 1)
			return NSLOCTEXT("HOLCommandExplanation", "CategoryHeavyInfantry", "infanterie lourde");
		if (Category == 2)
			return NSLOCTEXT("HOLCommandExplanation", "CategoryRanged", "tireurs");
		if (Category == 3)
			return NSLOCTEXT("HOLCommandExplanation", "CategoryCavalry", "cavalerie");
		if (Category == 4)
			return NSLOCTEXT("HOLCommandExplanation", "CategorySiege", "engins de siège");
		if (Category == 5)
			return NSLOCTEXT("HOLCommandExplanation", "CategoryPeasant", "paysans");
		if (Category == 6)
			return NSLOCTEXT("HOLCommandExplanation", "CategoryGunpowder", "tireurs à poudre");
		return NSLOCTEXT("HOLCommandExplanation", "CategoryHeavy", "unités lourdes");
	}

	// The phrases of a unit (each one a fact of its row).
	FText UnitGathers() { return NSLOCTEXT("HOLGameScreen", "PeasantEffect", "Récolte et bâtit"); }
	FText UnitHeals() { return NSLOCTEXT("HOLCommandExplanation", "UnitHeals", "soigne les unités alliées proches"); }
	FText UnitCavalry() { return NSLOCTEXT("HOLCommandExplanation", "UnitCavalry", "cavalerie"); }
	FText UnitHeavy() { return NSLOCTEXT("HOLCommandExplanation", "UnitHeavy", "unité lourde"); }
	FText UnitSiegeBuildingsOnly() { return NSLOCTEXT("HOLCommandExplanation", "UnitSiegeBuildingsOnly", "engin de siège : n'attaque que les bâtiments"); }
	FText UnitSiegeArea() { return NSLOCTEXT("HOLCommandExplanation", "UnitSiegeArea", "engin de siège : tire de loin, dégâts de zone"); }
	FText UnitSiege() { return NSLOCTEXT("HOLCommandExplanation", "UnitSiege", "engin de siège"); }
	FText UnitRanged() { return NSLOCTEXT("HOLCommandExplanation", "UnitRanged", "tire à distance"); }
	FText UnitMelee() { return NSLOCTEXT("HOLCommandExplanation", "UnitMelee", "combat au corps à corps"); }
	FText UnitBonusPattern() { return NSLOCTEXT("HOLCommandExplanation", "UnitBonus", "efficace contre : {0}"); }
	FText UnitPenetrationPattern() { return NSLOCTEXT("HOLCommandExplanation", "UnitPenetration", "ignore {0} % de l'armure"); }
	// The Templars' Lay Brother (D966 / D91; the former C++ tooltip line, key kept so that its translations stay).
	FText LayBrotherText() { return NSLOCTEXT("HOLGameScreen", "LayBrotherEffect", "Se défend bien ; collecte plus vite pendant une croisade"); }
	// The list separator of the bonus categories (the effect line's, HOLGameScreen.cpp).
	FText ListSeparator() { return NSLOCTEXT("HOLGameScreen", "ListSeparator", ", "); }

	// The phrases of a building.
	FText BuildingPopulation() { return NSLOCTEXT("HOLCommandExplanation", "BuildingPopulation", "augmente la population maximale"); }
	FText BuildingDeposit() { return NSLOCTEXT("HOLCommandExplanation", "BuildingDeposit", "les récoltes y sont déposées"); }
	FText BuildingTrains() { return NSLOCTEXT("HOLCommandExplanation", "BuildingTrains", "forme des unités"); }
	FText BuildingResearches() { return NSLOCTEXT("HOLCommandExplanation", "BuildingResearches", "recherche des technologies"); }
	FText BuildingGarrisonPattern() { return NSLOCTEXT("HOLCommandExplanation", "BuildingGarrison", "abrite jusqu'à {0} unités"); }
	FText BuildingShoots() { return NSLOCTEXT("HOLCommandExplanation", "BuildingShoots", "tire sur les ennemis proches"); }
	FText BuildingField() { return NSLOCTEXT("HOLCommandExplanation", "BuildingField", "crée un champ à récolter"); }

	// CELEBORN-1715 (D1104): the own texts of the nine commands whose row tells nothing (sentences validated by the user on 2026-12-23). RED stubs.
	FText MarketText() { return FText(); }
	FText PalisadeText() { return FText(); }
	FText StoneWallText() { return FText(); }
	FText GateText() { return FText(); }
	FText DamnedPitPattern() { return FText(); }
	FText CursedCemeteryPattern() { return FText(); }
	FText CrusadePreacherPattern() { return FText(); }
	FText StandardBearerText() { return FText(); }

	// The text already written for the player about this unit or building (the Factions page, the Lay Brother's line); empty: none.
	FText OwnText(FName Type)
	{
		if (Type == n"LuminousMonk")
			return HOLFactionInfoRules::DawnMonkText();
		if (Type == n"VirtuousKnight")
			return HOLFactionInfoRules::DawnChallengeText();
		if (Type == n"Sanctuary" || Type == n"FieldChapel")
			return HOLFactionInfoRules::DawnSanctuaryText();
		if (Type == n"Necromancer")
			return HOLFactionInfoRules::LegionsNecromancyText();
		if (Type == n"Zombie")
			return HOLFactionInfoRules::LegionsZombiesText();
		if (Type == n"DamnedWarrior")
			return HOLFactionInfoRules::LegionsRageText();
		if (Type == n"LayBrother")
			return LayBrotherText();
		return FText();
	}

	// Phrases joined on one line, the first letter in capital (fr / en; nothing changes in ja).
	FString JoinLine(const TArray<FString>& Phrases)
	{
		FString Line;
		for (int Index = 0; Index < Phrases.Num(); Index++)
		{
			if (Index > 0)
				Line += Separator().ToString();
			Line += Phrases[Index];
		}
		return Line.Len() > 0 ? Line.Left(1).ToUpper() + Line.Mid(1) : Line;
	}

	// The phrases told by a unit's row (no own text considered).
	TArray<FString> UnitPhrases(const FHOLUnitTypeSummary& Row)
	{
		TArray<FString> Phrases;
		if (Row.bGathers)
		{
			Phrases.Add(UnitGathers().ToString());
			return Phrases;
		}
		if (Row.HealRate > 0.0)
		{
			Phrases.Add(UnitHeals().ToString());
			return Phrases;
		}
		if (Row.ArmorCategories.Contains(CategoryCavalry))
			Phrases.Add(UnitCavalry().ToString());
		else if (Row.ArmorCategories.Contains(CategoryHeavy))
			Phrases.Add(UnitHeavy().ToString());
		if (Row.AttackType == AttackSiege)
		{
			if (Row.Attack <= 0 && Row.BuildingAttack > 0)
				Phrases.Add(UnitSiegeBuildingsOnly().ToString());
			else if (Row.AreaRadius > 0.0)
				Phrases.Add(UnitSiegeArea().ToString());
			else
				Phrases.Add(UnitSiege().ToString());
		}
		else if (Row.Attack > 0)
		{
			Phrases.Add(Row.AttackType == AttackRanged ? UnitRanged().ToString() : UnitMelee().ToString());
		}
		if (Row.BonusCategories.Num() > 0)
		{
			FString Names;
			for (int Index = 0; Index < Row.BonusCategories.Num(); Index++)
			{
				if (Index > 0)
					Names += ListSeparator().ToString();
				Names += CategoryName(Row.BonusCategories[Index]).ToString();
			}
			Phrases.Add(UnitBonusPattern().ToString().Replace("{0}", Names));
		}
		if (Row.ArmorPenetration > 0)
			Phrases.Add(UnitPenetrationPattern().ToString().Replace("{0}", "" + Row.ArmorPenetration));
		return Phrases;
	}

	// What a unit type does: its own text, else what its row tells; empty for a type the table does not hold or a row with nothing to tell.
	FText Unit(FName Type)
	{
		const FText Own = OwnText(Type);
		if (!Own.IsEmpty())
			return Own;
		FHOLUnitTypeSummary Row;
		if (!HOLProductionTables::FindUnitType(Type, Row))
			return FText();
		return FText::FromString(JoinLine(UnitPhrases(Row)));
	}

	// What a building type does: what its row tells, then its own text on the next line; empty for a type the table does not hold or a row with nothing to tell.
	FText Building(FName Type)
	{
		FHOLBuildingTypeRow Row;
		TArray<FString> Phrases;
		if (HOLBuildingType::FindRow(Type, Row))
		{
			if (Row.PopulationProvided > 0)
				Phrases.Add(BuildingPopulation().ToString());
			if (Row.Accepts.Num() > 0)
				Phrases.Add(BuildingDeposit().ToString());
			if (Row.Produces.Num() > 0)
				Phrases.Add(BuildingTrains().ToString());
			if (Row.Category == EHOLBuildingCategory::Technological)
				Phrases.Add(BuildingResearches().ToString());
			if (Row.Source != NAME_None)
				Phrases.Add(BuildingField().ToString());
			if (Row.GarrisonSlots > 0)
				Phrases.Add(BuildingGarrisonPattern().ToString().Replace("{0}", "" + Row.GarrisonSlots));
			if (Row.BuildingAttack > 0)
				Phrases.Add(BuildingShoots().ToString());
		}
		FString Text = JoinLine(Phrases);
		const FText Own = OwnText(Type);
		if (!Own.IsEmpty())
			Text = Text.Len() > 0 ? Text + "\n" + Own.ToString() : Own.ToString();
		return FText::FromString(Text);
	}

	// The explanation of a grid cell from the type the C++ frame names (FHOLGridCellInfoView.TypeName): a unit type (Produce), else a building type (Build); empty
	// otherwise (a technology, an order, an ability, a trade: their tooltip already says what they do in its effect line). Unit, building and technology names never collide
	// (HOLCommandExplanation_Test.as checks the tables).
	FText ForGridType(FName Type)
	{
		if (Type == NAME_None)
			return FText();
		FHOLUnitTypeSummary UnitRow;
		if (HOLProductionTables::FindUnitType(Type, UnitRow))
			return Unit(Type);
		FHOLBuildingTypeRow BuildingRow;
		if (HOLBuildingType::FindRow(Type, BuildingRow))
			return Building(Type);
		return FText();
	}
}
