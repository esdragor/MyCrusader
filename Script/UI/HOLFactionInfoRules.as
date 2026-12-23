// The Factions page's content (D1062, Docs/GDD/Systemes/15_Interface/MenusReglagesEtSalon.md): which factions it lists and what each sheet says.
// Only the PLAYABLE factions are listed: those the New game list offers and lets the player take without the title's cheat
// (HOLFactionChoiceRead::IsChoosable(Faction, false)), so a faction enters the page the day it becomes playable and the cheat's Templars never do.
// A sheet: its presentation and its own mechanics (the texts below, written from Docs/GDD/Factions and checked against Script/Factions: only what
// the game does today), its difficulty (1 to 3), and its OWN units, buildings and technologies, read from the game's tables (the `Faction` column
// names the faction: HOLFactionSheetRead) with their figures (cost, health, attack, armour) and their icon path. The page is HOLFactionsScreen.as.

// One entry of a sheet's Units, Buildings or Technologies tab.
struct FHOLFactionSheetEntry
{
	// The row's name in its table (LuminousMonk, Sanctuary, VowOfPoverty...).
	FName Type;
	// The name the player reads (HOLGameNamesRead, the faction's own name for a unit).
	FText Name;
	// The texture looked up for its icon (none for a technology); the page shows a fallback when it does not load.
	FString IconPath;
	// The figures' line: cost, health, attack, armour (units, buildings), tier and cost (technologies).
	FText Stats;
	// A technology's effect (HOLGameNamesRead::GetTechnologyEffect), empty otherwise.
	FText Effect;
	// The table's figures, kept for the tests.
	int Health = 0;
	int Attack = 0;
	// A technology whose effect is not coded yet: the grid shows it greyed « Bientôt » (D601).
	bool bSoon = false;
}

// One of a faction's own mechanics: a short title and one sentence.
struct FHOLFactionMechanic
{
	FText Title;
	FText Text;
}

namespace HOLFactionInfoRules
{
	// The keys (Dawn, Legions...) of the playable factions, in the order of EHOLFaction.
	TArray<FName> PlayableFactionKeys()
	{
		TArray<FName> Keys;
		TArray<EHOLFaction> Listed = HOLFactionChoiceRead::GetListed(false);
		for (int Index = 0; Index < Listed.Num(); Index++)
		{
			if (HOLFactionChoiceRead::IsChoosable(Listed[Index], false))
				Keys.Add(FName(HOLFactionRulesRead::GetFactionKey(int(Listed[Index]))));
		}
		return Keys;
	}

	// The EHOLFaction index of a key (the first index whose key it is: the Dawn is 0); -1 for an unknown key.
	int FactionIndex(FName Key)
	{
		for (int Index = 0; Index <= int(EHOLFaction::Templars); Index++)
		{
			if (FName(HOLFactionRulesRead::GetFactionKey(Index)) == Key)
				return Index;
		}
		return -1;
	}

	// The faction's name as the New game list shows it (the same localized texts).
	FText FactionName(FName Key)
	{
		const int Index = FactionIndex(Key);
		TArray<FText> Names = UHOLNewGameScreen::GetNewGameOptions(n"Faction");
		return Names.IsValidIndex(Index) ? Names[Index] : FText::FromString(Key.ToString());
	}

	// The difficulty note, 1 (easy) to 3 (hard); 0: none. Values confirmed by the user on 2026-12-15 (D1062): the Dawn 1, the Legions 2.
	int Difficulty(FName Key)
	{
		if (Key == n"Dawn")
			return 1;
		if (Key == n"Legions")
			return 2;
		return 0;
	}

	FText DifficultyText(int Level)
	{
		FText Word;
		if (Level <= 1)
			Word = NSLOCTEXT("HOLFactionInfo", "DifficultyEasy", "Facile");
		else if (Level == 2)
			Word = NSLOCTEXT("HOLFactionInfo", "DifficultyMedium", "Moyenne");
		else
			Word = NSLOCTEXT("HOLFactionInfo", "DifficultyHard", "Difficile");
		return FText::FromString(NSLOCTEXT("HOLFactionInfo", "DifficultyLine", "Difficulté : {0} ({1} sur 3)").ToString()
			.Replace("{0}", Word.ToString()).Replace("{1}", f"{Level}"));
	}

	FText Presentation(FName Key)
	{
		if (Key == n"Dawn")
			return NSLOCTEXT("HOLFactionInfo", "DawnPresentation",
				"Chevaliers de lumière, l'Ordre de l'Aube bâtit une base compacte et tient ses positions avec discipline. Ses Chevaliers Vertueux protègent leurs alliés, ses Moines Lumineux soignent les blessés et ses Hallebardiers brisent les charges de cavalerie. Chaque combat mené avec honneur remplit la jauge d'Honneur, qui libère des pouvoirs sacrés.");
		if (Key == n"Legions")
			return NSLOCTEXT("HOLFactionInfo", "LegionsPresentation",
				"Les Légions Noires sont une horde de morts-vivants qui se nourrit des pertes du champ de bataille, alliées comme ennemies. Des Zombies gratuits mais lents font tourner l'économie, et chaque cadavre peut rejoindre l'armée. Leurs troupes coûtent peu : elles submergent l'ennemi sous le nombre et l'usent par la rage et les malédictions.");
		return FText();
	}

	FHOLFactionMechanic Mechanic(FText Title, FText Text)
	{
		FHOLFactionMechanic Made;
		Made.Title = Title;
		Made.Text = Text;
		return Made;
	}

	// CELEBORN-1605i (D1104): the mechanics that name a unit or a building, shared with the grid tooltip's explanation (HOLCommandExplanation::OwnText): one text, two places.
	FText DawnChallengeText() { return NSLOCTEXT("HOLFactionInfo", "DawnChallengeText", "Le Chevalier Vertueux provoque les ennemis proches et prend sur lui une part des coups portés à ses alliés."); }
	FText DawnMonkText() { return NSLOCTEXT("HOLFactionInfo", "DawnMonkText", "Il soigne les blessés autour de lui et pose un Sceau de lumière qui ralentit les ennemis dans sa zone."); }
	FText DawnSanctuaryText() { return NSLOCTEXT("HOLFactionInfo", "DawnSanctuaryText", "Les fermes proches du Sanctuaire ou d'une Chapelle de campagne produisent plus de nourriture."); }
	FText LegionsNecromancyText() { return NSLOCTEXT("HOLFactionInfo", "LegionsNecromancyText", "Le Nécromancien relève un cadavre proche en Lancier squelette et maudit les ennemis qui l'entourent."); }
	FText LegionsZombiesText() { return NSLOCTEXT("HOLFactionInfo", "LegionsZombiesText", "Les Zombies ne coûtent rien mais récoltent moins vite qu'un Paysan."); }
	FText LegionsRageText() { return NSLOCTEXT("HOLFactionInfo", "LegionsRageText", "Enragé, le Guerrier damné frappe plus fort et plus vite, mais perd des points de vie à chaque coup."); }

	// Only what the game does today (Script/Factions, Tools/Data): the Dawn's Honour and powers (HOLDawnValues.as, HOLDawnPowers.as, HOLBlessedRampart.as),
	// the Knight's Challenge and the Monk's heal and seal (UnitAbilities.csv), the farms near the Sanctuary (HOLGatherProcessor.cpp); the Legions' corpses
	// (HOLCorpseRules.as), the raising and the curse (HOLRpcPlayer.as, UnitAbilities.csv), the free Zombies (UnitTypes.csv), the rage, the cheaper troops (FactionOverrides.csv).
	TArray<FHOLFactionMechanic> Mechanics(FName Key)
	{
		TArray<FHOLFactionMechanic> List;
		if (Key == n"Dawn")
		{
			List.Add(Mechanic(NSLOCTEXT("HOLFactionInfo", "DawnHonourTitle", "Honneur"),
				NSLOCTEXT("HOLFactionInfo", "DawnHonourText", "Gagnez de l'Honneur en soignant, en tuant près de vos bâtiments, en tenant un relais ou en acceptant un duel ; refuser un duel en coûte.")));
			List.Add(Mechanic(NSLOCTEXT("HOLFactionInfo", "DawnPowersTitle", "Pouvoirs sacrés"),
				NSLOCTEXT("HOLFactionInfo", "DawnPowersText", "L'Honneur se dépense : la Lumière sacrée soigne une zone, le Rempart béni rend un pan de mur invulnérable quelques secondes.")));
			List.Add(Mechanic(NSLOCTEXT("HOLFactionInfo", "DawnChallengeTitle", "Défi du Chevalier"),
				DawnChallengeText()));
			List.Add(Mechanic(NSLOCTEXT("HOLFactionInfo", "DawnMonkTitle", "Moine Lumineux"),
				DawnMonkText()));
			List.Add(Mechanic(NSLOCTEXT("HOLFactionInfo", "DawnSanctuaryTitle", "Sanctuaire de l'Aube"),
				DawnSanctuaryText()));
		}
		else if (Key == n"Legions")
		{
			List.Add(Mechanic(NSLOCTEXT("HOLFactionInfo", "LegionsCorpsesTitle", "Cadavres"),
				NSLOCTEXT("HOLFactionInfo", "LegionsCorpsesText", "Chaque soldat tombé, ami ou ennemi, laisse un cadavre un peu plus d'une minute ; près d'un Autel de sang, il dure plus longtemps.")));
			List.Add(Mechanic(NSLOCTEXT("HOLFactionInfo", "LegionsNecromancyTitle", "Nécromancie"),
				LegionsNecromancyText()));
			List.Add(Mechanic(NSLOCTEXT("HOLFactionInfo", "LegionsZombiesTitle", "Main-d'œuvre zombie"),
				LegionsZombiesText()));
			List.Add(Mechanic(NSLOCTEXT("HOLFactionInfo", "LegionsRageTitle", "Rage nécrotique"),
				LegionsRageText()));
			List.Add(Mechanic(NSLOCTEXT("HOLFactionInfo", "LegionsCheapTitle", "Armée à bas prix"),
				NSLOCTEXT("HOLFactionInfo", "LegionsCheapText", "Les troupes des Légions coûtent moins cher que celles des autres factions.")));
		}
		return List;
	}

	// « 60 Nourriture, 20 Bois », « Gratuit » when nothing (the resources' words of the top bar, already translated).
	FString CostText(const FHOLResources& Cost)
	{
		TArray<FString> Parts;
		if (Cost.Food > 0)
			Parts.Add(f"{Cost.Food} " + NSLOCTEXT("HOLGameScreen", "Food", "Nourriture").ToString());
		if (Cost.Wood > 0)
			Parts.Add(f"{Cost.Wood} " + NSLOCTEXT("HOLGameScreen", "Wood", "Bois").ToString());
		if (Cost.Stone > 0)
			Parts.Add(f"{Cost.Stone} " + NSLOCTEXT("HOLGameScreen", "Stone", "Pierre").ToString());
		if (Cost.Gold > 0)
			Parts.Add(f"{Cost.Gold} " + NSLOCTEXT("HOLGameScreen", "Gold", "Or").ToString());
		if (Parts.Num() == 0)
			return NSLOCTEXT("HOLFactionInfo", "Free", "Gratuit").ToString();
		FString Line = "";
		for (int Index = 0; Index < Parts.Num(); Index++)
			Line += (Index > 0 ? ", " : "") + Parts[Index];
		return Line;
	}

	FString Field(FText Pattern, FString Value)
	{
		return Pattern.ToString().Replace("{0}", Value);
	}

	// The texture of a building type's icon: its art asset's, else the conventional path (as HOLGarrisonFrameRules::UnitIconPath for the units).
	FString BuildingIconPath(FName Type, FName Key)
	{
		const FString ArtIcon = UHOLArtVisualRegistry::GetArtIconPath(nullptr, Type, Key);
		if (ArtIcon != "")
			return ArtIcon;
		return f"/Game/UI/Icons/Buildings/T_Building_{Type}.T_Building_{Type}";
	}

	TArray<FHOLFactionSheetEntry> Units(FName Key)
	{
		TArray<FHOLFactionSheetEntry> Entries;
		TArray<FName> Types = HOLFactionSheetRead::GetOwnUnitTypes(Key);
		for (int Index = 0; Index < Types.Num(); Index++)
		{
			FHOLUnitTypeSummary Row;
			if (!HOLProductionTables::FindUnitType(Types[Index], Row))
				continue;
			FHOLFactionSheetEntry Entry;
			Entry.Type = Types[Index];
			Entry.Name = HOLGameNamesRead::GetUnitNameForFaction(Types[Index], Key);
			Entry.IconPath = HOLGarrisonFrameRules::UnitIconPath(Types[Index].ToString(), Key.ToString());
			Entry.Health = Row.MaxHealth;
			Entry.Attack = Row.Attack;
			FString Line = Field(NSLOCTEXT("HOLFactionInfo", "CostField", "Coût : {0}"), CostText(Row.Cost));
			Line += "  ·  " + Field(NSLOCTEXT("HOLFactionInfo", "HealthField", "Vie : {0}"), f"{Row.MaxHealth}");
			Line += "  ·  " + Field(NSLOCTEXT("HOLFactionInfo", "AttackField", "Attaque : {0}"), f"{Row.Attack}");
			Line += "  ·  " + NSLOCTEXT("HOLFactionInfo", "ArmourField", "Armure : {0} mêlée, {1} distance").ToString()
				.Replace("{0}", f"{Row.MeleeArmor}").Replace("{1}", f"{Row.RangedArmor}");
			Entry.Stats = FText::FromString(Line);
			Entries.Add(Entry);
		}
		return Entries;
	}

	TArray<FHOLFactionSheetEntry> Buildings(FName Key)
	{
		TArray<FHOLFactionSheetEntry> Entries;
		TArray<FName> Types = HOLFactionSheetRead::GetOwnBuildingTypes(Key);
		for (int Index = 0; Index < Types.Num(); Index++)
		{
			FHOLBuildingTypeRow Row;
			if (!HOLBuildingType::FindRow(Types[Index], Row))
				continue;
			FHOLFactionSheetEntry Entry;
			Entry.Type = Types[Index];
			Entry.Name = HOLGameNamesRead::GetBuildingName(Types[Index]);
			Entry.IconPath = BuildingIconPath(Types[Index], Key);
			Entry.Health = Row.MaxHealth;
			Entry.Attack = Row.BuildingAttack;
			FString Line = Field(NSLOCTEXT("HOLFactionInfo", "CostField", "Coût : {0}"), CostText(Row.Cost));
			Line += "  ·  " + Field(NSLOCTEXT("HOLFactionInfo", "HealthField", "Vie : {0}"), f"{Row.MaxHealth}");
			if (Row.BuildingAttack > 0)
				Line += "  ·  " + Field(NSLOCTEXT("HOLFactionInfo", "AttackField", "Attaque : {0}"), f"{Row.BuildingAttack}");
			Line += "  ·  " + Field(NSLOCTEXT("HOLFactionInfo", "RangedArmourField", "Armure à distance : {0}"), f"{Row.RangedArmor}");
			Entry.Stats = FText::FromString(Line);
			Entries.Add(Entry);
		}
		return Entries;
	}

	TArray<FHOLFactionSheetEntry> Technologies(FName Key)
	{
		TArray<FHOLFactionSheetEntry> Entries;
		TArray<FName> Types = HOLFactionSheetRead::GetOwnTechnologies(Key);
		for (int Index = 0; Index < Types.Num(); Index++)
		{
			FHOLTechnologySheet Row;
			if (!HOLFactionSheetRead::FindTechnologySheet(Types[Index], Row))
				continue;
			FHOLFactionSheetEntry Entry;
			Entry.Type = Types[Index];
			Entry.Name = HOLGameNamesRead::GetTechnologyName(Types[Index]);
			Entry.Effect = HOLGameNamesRead::GetTechnologyEffect(Types[Index]);
			Entry.bSoon = !Row.bImplemented;
			FString Line = Field(NSLOCTEXT("HOLFactionInfo", "TierField", "Palier {0}"), f"{Row.MinTier}");
			Line += "  ·  " + Field(NSLOCTEXT("HOLFactionInfo", "CostField", "Coût : {0}"), CostText(Row.Cost));
			if (Entry.bSoon)
				Line += "  ·  " + NSLOCTEXT("HOLFactionInfo", "Soon", "Bientôt").ToString();
			Entry.Stats = FText::FromString(Line);
			Entries.Add(Entry);
		}
		return Entries;
	}

	// The tabs' labels (0 Présentation, 1 Unités, 2 Bâtiments, 3 Technologies) and the page's other words.
	FText TabLabel(int Tab)
	{
		if (Tab == 0)
			return NSLOCTEXT("HOLFactionInfo", "TabPresentation", "Présentation");
		if (Tab == 1)
			return NSLOCTEXT("HOLFactionInfo", "TabUnits", "Unités");
		if (Tab == 2)
			return NSLOCTEXT("HOLFactionInfo", "TabBuildings", "Bâtiments");
		return NSLOCTEXT("HOLFactionInfo", "TabTechnologies", "Technologies");
	}

	FText Heading() { return NSLOCTEXT("HOLFactionInfo", "Heading", "Factions"); }
	FText Back() { return NSLOCTEXT("HOLFactionInfo", "Back", "Retour"); }
	FText MechanicsHeading() { return NSLOCTEXT("HOLFactionInfo", "MechanicsHeading", "Bonus et mécaniques"); }
	FText NoneOwn() { return NSLOCTEXT("HOLFactionInfo", "NoneOwn", "Aucun élément propre à cette faction."); }

	// The two letters a missing icon shows in its place (« Mo » for Moine Lumineux).
	FString IconLetters(FText Name)
	{
		const FString Text = Name.ToString();
		return Text.Len() >= 2 ? Text.Left(2) : Text;
	}
}
