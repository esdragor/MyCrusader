// GALADRIEL-1650s (D1104, user's decision 2026-12-23 "Vrais noms + icônes"): THE single table of the tier specializations' names, effects and icon keys,
// per faction, tier (1..3) and option (0-based, the order of the GDD 13 tables), and the face of a specialization cell of the main Forum's grid.
// RED STEP: the table is empty, every option keeps the generic "Voie A du palier N".
struct FHOLSpecializationEntry
{
	// The icon key (T_Spec_<Id>) and the report's id; NAME_None: an option without a name in the GDD (a faction not in the game).
	FName Id;
	FText Name;
	FText Effect;
	// D683: a building (the choice unlocks a building paid as any other) or a technology (the effect applies with the choice).
	bool bBuilding = false;
}

// What the grid cell shows (copied into FHOLGridFaceAnswer by HOLGridFaceBridge.as).
struct FHOLSpecializationFace
{
	FText Label;
	FText TooltipName;
	FText TooltipEffect;
	FName IconKey;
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

	FHOLSpecializationEntry Entry(int Faction, int Tier, int Option)
	{
		FHOLSpecializationEntry Result;
		Result.Name = GenericName(Tier, Option);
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
		const int Seconds = (Math::Max(0, RemainingMs) + 999) / 1000;
		return FText::FromString(NSLOCTEXT("HOLGameNames", "SpecializationRunningCell", "{0} s\nAnnuler").ToString().Replace("{0}", f"{Seconds}"));
	}

	FHOLSpecializationFace Face(int Faction, int Tier, int Option, bool bRunning, int RemainingMs)
	{
		FHOLSpecializationFace Result;
		const FHOLSpecializationEntry Spec = Entry(Faction, Tier, Option);
		Result.TooltipName = Spec.Name;
		Result.Label = bRunning ? RunningCellText(RemainingMs) : Spec.Name;
		Result.TooltipEffect = UnlockText(bRunning);
		return Result;
	}
}
