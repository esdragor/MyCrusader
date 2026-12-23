// GALADRIEL-1650s (D1104, user's decision 2026-12-23 "Vrais noms + icônes"): THE single table of the tier specializations' names, effects and icon keys,
// per faction, tier (1..3) and option (0-based), and the face of a specialization cell of the main Forum's grid (UHOLGameScreen::RefreshGrid asks it through
// UHOLGridFaceBridge::NativeGetSpecializationFace, Script/Player/HOLGridFaceBridge.as).
// Names: GDD 13.2 (Dawn, D123 D124 D182), 13.3 (Legions, D126 D127 D184), 13.7 (Templars' commanderies, D131 D133: a commandery is named by the unit it unlocks).
// Option order: the GDD tables' order, read from the code's lane tables where they exist (HOLDawnBastion, HOLSpecBuildingUnlock, HOLDawnValues, HOLSpecUnlock), so
// the name is always the option the rules apply. Kind (D683): building or technology. Effects: one PROVISIONAL sentence each from the GDD (Placeholders.txt);
// English and Japanese in Tools/Localization/fill_po.py (provisional). A faction not in the game (Dragon, Shadow, Fire) keeps the generic "Voie A du palier N".
// The id is the icon key (no texture yet: the cell keeps its name, D1104). User's answer "Réutiliser tout": a building option borrows its building's grid icon
// (Build: DA_Art then T_Building_<Id>), a Templar commandery its unit's (Produce: DA_Art then T_Unit_<Id>), the others have their own T_Spec_<Id>
// (UHOLGameScreen::GetSpecializationIconPath). An option whose effect is not coded yet is flagged Soon in its row (user's answer "Ajouter (bientôt)").
// Tested in Script/Specialization/HOLSpecializationNames_Test.as and Source/HeroesOfLibertyUI/Tests/HOLSpecializationGridTests.cpp (ForumGridNames).
struct FHOLSpecializationEntry
{
	// The icon key (T_Spec_<Id>); NAME_None: an option without a name in the GDD (a faction not in the game).
	FName Id;
	FText Name;
	FText Effect;
	// D683: a building (the choice unlocks a building paid as any other) or a technology (the effect applies with the choice).
	bool bBuilding = false;
	// User's answer 2026-12-23: the effect is not coded yet: the cell is greyed "Bientôt" (D601, D686), "(bientôt)" in its tooltip and in the slot's panel.
	bool bSoon = false;
	// User's answer 2026-12-23 ("reuse"): the icon it borrows: EHOLGridCommandKind::Build (the building's) or Produce (the unit's) as an int; -1: its own T_Spec_<Id>.
	int IconCommand = -1;
}

// What the grid cell shows (copied into FHOLGridFaceAnswer by HOLGridFaceBridge.as).
struct FHOLSpecializationFace
{
	FText Label;
	FText TooltipName;
	FText TooltipEffect;
	FName IconKey;
	// Copied into FHOLGridFaceAnswer: IconCommand (whose icon), bGreyed (State), Status (the cell's bottom line).
	int IconCommand = -1;
	bool bGreyed = false;
	FText Status;
}

namespace HOLSpecializationNames
{
	// The generic name of an option without a GDD name (the keys of the former C++ table, kept so that their translations stay).
	FText GenericName(int Tier, int Option)
	{
		FString Template = NSLOCTEXT("HOLGameNames", "SpecializationOptionA", "Voie A du palier {0}").ToString();
		if (Option == 1)
			Template = NSLOCTEXT("HOLGameNames", "SpecializationOptionB", "Voie B du palier {0}").ToString();
		else if (Option >= 2)
			Template = NSLOCTEXT("HOLGameNames", "SpecializationOptionC", "Voie C du palier {0}").ToString();
		return FText::FromString(Template.Replace("{0}", f"{Tier}"));
	}

	FHOLSpecializationEntry Make(FName Id, FText Name, FText Effect, bool bBuilding)
	{
		FHOLSpecializationEntry Result;
		Result.Id = Id;
		Result.Name = Name;
		Result.Effect = Effect;
		Result.bBuilding = bBuilding;
		return Result;
	}

	// The row's flag: the effect is not coded yet (greyed "Bientôt" cell, "(bientôt)" after its name in the tooltip and the slot's panel).
	FHOLSpecializationEntry Soon(FHOLSpecializationEntry Row)
	{
		FHOLSpecializationEntry Result = Row;
		Result.bSoon = true;
		return Result;
	}

	// GALADRIEL-1800 (user's answer "Réutiliser"): the option is also a research (Technologies.csv row = its id): it shows the research cell's T_Tech_<Id>.
	FHOLSpecializationEntry Research(FHOLSpecializationEntry Row)
	{
		FHOLSpecializationEntry Result = Row;
		Result.IconCommand = int(EHOLGridCommandKind::Research);
		return Result;
	}

	FHOLSpecializationEntry Generic(int Tier, int Option)
	{
		FHOLSpecializationEntry Result;
		Result.Name = GenericName(Tier, Option);
		return Result;
	}

	// GDD 13.2, Ordre de l'Aube.
	FHOLSpecializationEntry Dawn(int Tier, int Option)
	{
		if (Tier == 1 && Option == HOLDawnBastion::BastionOption)
			return Soon(Make(n"DawnBastion", NSLOCTEXT("HOLSpecializationNames", "NameDawnBastion", "Bastion de l'Aube"),
				NSLOCTEXT("HOLSpecializationNames", "EffectDawnBastion", "Murs et tours plus solides ; les tours bénies soignent lentement les alliés proches."), false));
		if (Tier == 1 && Option == HOLSpecBuildingUnlock::FieldChapelOption)
			return Make(n"FieldChapel", NSLOCTEXT("HOLGameNames", "FieldChapel", "Chapelle de campagne"),
				NSLOCTEXT("HOLSpecializationNames", "EffectFieldChapel", "Débloque la Chapelle de campagne, à bâtir loin de la base : bonus des fermes proches, point de ralliement, forme des Moines Lumineux."), true);
		if (Tier == 2 && Option == HOLDawnValues::LicesOption())
			return Make(n"DawnLists", NSLOCTEXT("HOLSpecializationNames", "NameDawnLists", "Lices de l'Aube"),
				NSLOCTEXT("HOLSpecializationNames", "EffectDawnLists", "Chevaliers Vertueux formés plus vite et Défi du Chevalier renforcé."), false);
		if (Tier == 2 && Option == HOLDawnValues::HonorMonasteryOption())
			return Make(n"Monastery", NSLOCTEXT("HOLSpecializationNames", "NameMonastery", "Monastère"),
				NSLOCTEXT("HOLSpecializationNames", "EffectMonastery", "Les Moines Lumineux soignent mieux, atténuent plus les malus de moral et les malédictions, et leurs soins rapportent plus d'Honneur."), false);
		if (Tier == 3 && Option == 0)
			return Soon(Make(n"JudgmentAltar", NSLOCTEXT("HOLSpecializationNames", "NameJudgmentAltar", "Autel du Jugement"),
				NSLOCTEXT("HOLSpecializationNames", "EffectJudgmentAltar", "Le pouvoir Jugement coûte moins d'Honneur, frappe une zone plus large et fait de gros dégâts aux bâtiments."), false));
		if (Tier == 3 && Option == 1)
			return Soon(Make(n"SaintsCrypt", NSLOCTEXT("HOLSpecializationNames", "NameSaintsCrypt", "Crypte des saints"),
				NSLOCTEXT("HOLSpecializationNames", "EffectSaintsCrypt", "Second pouvoir d'Honneur, Veille des saints : pendant 10 s environ, aucun bâtiment de la zone ne descend sous 1 PV et les paysans y réparent plus vite."), false));
		return Generic(Tier, Option);
	}

	// GDD 13.3, Légions Noires.
	FHOLSpecializationEntry Legions(int Tier, int Option)
	{
		if (Tier == 1 && Option == HOLSpecBuildingUnlock::BloodAltarOption)
			return Make(n"BloodAltar", NSLOCTEXT("HOLGameNames", "BloodAltar", "Autel de sang"),
				NSLOCTEXT("HOLSpecializationNames", "EffectBloodAltar", "Débloque l'Autel de sang, bâtiment avancé à bâtir loin de la base : forme des Guerriers Damnés près du front, les cadavres y durent plus longtemps."), true);
		if (Tier == 1 && Option == 0)
			return Make(n"LaborPits", NSLOCTEXT("HOLSpecializationNames", "NameLaborPits", "Fosses de labeur"),
				NSLOCTEXT("HOLSpecializationNames", "EffectLaborPits", "Les Zombies collectent plus vite et sont formés plus vite."), false);
		if (Tier == HOLSpecBuildingUnlock::DamnedPitTier && Option == HOLSpecBuildingUnlock::DamnedPitOption)
			return Make(n"DamnedPit", NSLOCTEXT("HOLGameNames", "DamnedPit", "Fosse des damnés"),
				NSLOCTEXT("HOLSpecializationNames", "EffectDamnedPit", "Débloque la Fosse des damnés : Guerriers Damnés moins chers, rage nécrotique plus longue."), true);
		if (Tier == 2 && Option == HOLSpecBuildingUnlock::NecroTowerOption)
			return Research(Make(n"NecroTower", NSLOCTEXT("HOLGameNames", "TechNecroTower", "Tour des nécromanciens"),
				NSLOCTEXT("HOLSpecializationNames", "EffectNecroTower", "Ouvre la recherche de la Tour des nécromanciens à la Nécropole : les Nécromanciens lèvent plus vite et maudissent plus fort."), false));
		if (Tier == 3 && Option == 0)
			return Research(Make(n"SuturePit", NSLOCTEXT("HOLGameNames", "TechSuturePit", "Fosse de suture"),
				NSLOCTEXT("HOLSpecializationNames", "EffectSuturePit", "Débloque l'Abomination, colosse de chair cousue qui frappe fort les bâtiments et éclate en cadavres à sa mort."), false));
		if (Tier == 3 && Option == 1)
			return Make(n"CursedCemetery", NSLOCTEXT("HOLGameNames", "CursedCemetery", "Cimetière maudit"),
				NSLOCTEXT("HOLSpecializationNames", "EffectCursedCemetery", "Débloque le Cimetière maudit : tout ennemi qui meurt dans sa zone se relève en Squelette temporaire pour les Légions."), true);
		return Generic(Tier, Option);
	}

	// GDD 13.7, Templiers: the 9 commanderies (D133 grid, lanes Fer / Foi / Pierre = options 0 / 1 / 2), each a technology that unlocks its unit and contingent (D683);
	// the id is the unit's type (its icon is borrowed, Entry).
	FHOLSpecializationEntry Templars(int Tier, int Option)
	{
		if (Tier == 1 && HOLSpecUnlock::UnitOfTier1Lane(Option) == n"TempleSergeant")
			return Make(n"TempleSergeant", NSLOCTEXT("HOLSpecializationNames", "NameTempleSergeant", "Sergent du Temple"),
				NSLOCTEXT("HOLSpecializationNames", "EffectTempleSergeant", "Débloque le Sergent du Temple et son contingent : la cavalerie alliée traverse sa ligne et charge en en sortant."), false);
		if (Tier == 1 && HOLSpecUnlock::UnitOfTier1Lane(Option) == n"InfirmaryBrother")
			return Make(n"InfirmaryBrother", NSLOCTEXT("HOLSpecializationNames", "NameInfirmaryBrother", "Frère infirmier"),
				NSLOCTEXT("HOLSpecializationNames", "EffectInfirmaryBrother", "Débloque le Frère infirmier et son contingent : soigne vite les unités hors combat, colonne de croisade comprise."), false);
		if (Tier == 1 && HOLSpecUnlock::UnitOfTier1Lane(Option) == n"PaviseCrossbowman")
			return Make(n"PaviseCrossbowman", NSLOCTEXT("HOLSpecializationNames", "NamePaviseCrossbowman", "Arbalétrier à pavois"),
				NSLOCTEXT("HOLSpecializationNames", "EffectPaviseCrossbowman", "Débloque l'Arbalétrier à pavois et son contingent : pavois planté, il résiste très bien aux tirs."), false);
		if (Tier == 2 && Option == 0)
			return Soon(Make(n"MountedSergeant", NSLOCTEXT("HOLSpecializationNames", "NameMountedSergeant", "Sergent à cheval"),
				NSLOCTEXT("HOLSpecializationNames", "EffectMountedSergeant", "Débloque le Sergent à cheval et son contingent : plus de dégâts contre les ennemis engagés par un Chevalier du Temple."), false));
		if (Tier == HOLSpecUnlock::TierOfLaneUnit(n"CrusadePreacher") && Option == HOLSpecUnlock::LaneOfUnit(n"CrusadePreacher"))
			return Make(n"CrusadePreacher", NSLOCTEXT("HOLGameNames", "CrusadePreacher", "Prêcheur de croisade"),
				NSLOCTEXT("HOLSpecializationNames", "EffectCrusadePreacher", "Débloque le Prêcheur de croisade et son contingent : son sermon relève le moral des troupes proches."), false);
		if (Tier == 2 && Option == 2)
			return Soon(Make(n"MasonBrother", NSLOCTEXT("HOLSpecializationNames", "NameMasonBrother", "Frère maçon"),
				NSLOCTEXT("HOLSpecializationNames", "EffectMasonBrother", "Débloque le Frère maçon et son contingent : il sape murs et tours, et répare."), false));
		if (Tier == 3 && Option == 0)
			return Soon(Make(n"TempleMarshal", NSLOCTEXT("HOLSpecializationNames", "NameTempleMarshal", "Maréchal du Temple"),
				NSLOCTEXT("HOLSpecializationNames", "EffectTempleMarshal", "Débloque le Maréchal du Temple, officier unique : les Chevaliers du Temple autour de lui chargent ensemble ; la croisade le suit."), false));
		if (Tier == 3 && Option == 1)
			return Soon(Make(n"Seneschal", NSLOCTEXT("HOLSpecializationNames", "NameSeneschal", "Sénéchal"),
				NSLOCTEXT("HOLSpecializationNames", "EffectSeneschal", "Débloque le Sénéchal, officier unique hors croisade : mini-croisade et contre-croisade."), false));
		if (Tier == 3 && Option == 2)
			return Soon(Make(n"Belfry", NSLOCTEXT("HOLSpecializationNames", "NameBelfry", "Beffroi"),
				NSLOCTEXT("HOLSpecializationNames", "EffectBelfry", "Débloque le Beffroi et son contingent : collé à un mur, il fait passer les troupes par-dessus."), false));
		return Generic(Tier, Option);
	}

	// Faction = EHOLFaction as an int (AHOLGameState::GetSlotFaction; -1 when no seat is read yet).
	FHOLSpecializationEntry Entry(int Faction, int Tier, int Option)
	{
		FHOLSpecializationEntry Result = Generic(Tier, Option);
		if (Faction == int(EHOLFaction::DawnOrder))
			Result = Dawn(Tier, Option);
		else if (Faction == int(EHOLFaction::BlackLegions))
			Result = Legions(Tier, Option);
		else if (Faction == int(EHOLFaction::Templars))
			Result = Templars(Tier, Option);
		// The borrowed icon: a building option shows its building's, a commandery its unit's (the id is that building's / unit's type).
		if (Result.IconCommand >= 0)
			return Result;
		if (Result.bBuilding)
			Result.IconCommand = int(EHOLGridCommandKind::Build);
		else if (Faction == int(EHOLFaction::Templars) && !Result.Id.IsNone())
			Result.IconCommand = int(EHOLGridCommandKind::Produce);
		return Result;
	}

	FName IdOf(int Faction, int Tier, int Option)
	{
		return Entry(Faction, Tier, Option).Id;
	}

	FText NameOf(int Faction, int Tier, int Option)
	{
		return Entry(Faction, Tier, Option).Name;
	}

	FText EffectOf(int Faction, int Tier, int Option)
	{
		return Entry(Faction, Tier, Option).Effect;
	}

	bool IsBuilding(int Faction, int Tier, int Option)
	{
		return Entry(Faction, Tier, Option).bBuilding;
	}

	bool IsSoon(int Faction, int Tier, int Option)
	{
		return Entry(Faction, Tier, Option).bSoon;
	}

	// The name followed by "(bientôt)" when the row is flagged Soon.
	FText SoonName(const FHOLSpecializationEntry& Spec)
	{
		if (!Spec.bSoon)
			return Spec.Name;
		return FText::FromString(NSLOCTEXT("HOLSpecializationNames", "SoonSuffix", "{0} (bientôt)").ToString().Replace("{0}", Spec.Name.ToString()));
	}

	// The name shown where the option is chosen and in the tooltip's title (the slot's panel, D905; the grid cell's tooltip).
	FText ChoiceNameOf(int Faction, int Tier, int Option)
	{
		return SoonName(Entry(Faction, Tier, Option));
	}

	// The unlock line of the tooltip (D332, D684; keys of the former C++ tooltip, kept so that their translations stay).
	FText UnlockText(bool bRunning)
	{
		if (bRunning)
			return NSLOCTEXT("HOLGameScreen", "SpecializationRunningEffect", "Déblocage en cours au Forum. Cliquer annule sans coût ; le choix reste ouvert.");
		return NSLOCTEXT("HOLGameScreen", "SpecializationEffect", "Gratuit. Se débloque au Forum en 30 / 45 / 60 s (palier I / II / III), en parallèle de sa file. Définitif une fois appliqué.");
	}

	// The running cell: two short lines, the seconds left (rounded up) then "Annuler" (ELROND-1115i: the name is in the tooltip only).
	FText RunningCellText(int RemainingMs)
	{
		const int Seconds = Math::IntegerDivisionTrunc(Math::Max(0, RemainingMs) + 999, 1000);
		return FText::FromString(NSLOCTEXT("HOLGameNames", "SpecializationRunningCell", "{0} s\nAnnuler").ToString().Replace("{0}", f"{Seconds}"));
	}

	// The cell's face (D1104): the name on the cell (the cell hides it once its icon exists, it stays in the tooltip), the effect then the unlock line in the tooltip,
	// the icon key and the command whose icon it borrows; running, the cell keeps "N s / Annuler" with no icon, the tooltip says the unlock runs. A Soon option is
	// greyed with the Forum's "Bientôt" status line (the research cells' key, D601 D686) while it is not running; the server still accepts its choice.
	FHOLSpecializationFace Face(int Faction, int Tier, int Option, bool bRunning, int RemainingMs)
	{
		FHOLSpecializationFace Result;
		const FHOLSpecializationEntry Spec = Entry(Faction, Tier, Option);
		Result.TooltipName = SoonName(Spec);
		Result.Label = bRunning ? RunningCellText(RemainingMs) : Spec.Name;
		Result.IconKey = bRunning ? NAME_None : Spec.Id;
		Result.IconCommand = Spec.IconCommand;
		Result.bGreyed = Spec.bSoon && !bRunning;
		if (Result.bGreyed)
			Result.Status = NSLOCTEXT("HOLGameScreen", "ResearchSoon", "Bientôt");
		const FText Unlock = UnlockText(bRunning);
		Result.TooltipEffect = Spec.Effect.IsEmpty() ? Unlock : FText::FromString(Spec.Effect.ToString() + "\n" + Unlock.ToString());
		return Result;
	}
}
