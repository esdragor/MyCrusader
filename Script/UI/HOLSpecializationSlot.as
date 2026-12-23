// SP3 (ARWEN-1123c, D823 Q-specialization-ui = B, D201): the permanent specialization button in the faction slot, as a view and two click rules
// (pure: no world, no widget). The button is lit while a tier is open; a click shows the small panel of the tier's options (2, 3 for the Templars);
// while an unlock runs, a bar under it counts down and a click on the running option cancels it. The D / F cells of the Forum grid stay a shortcut
// (same server rule: HOLSpecialization::Start / Cancel, through ServerStartSpecialization / ServerCancelSpecialization). Texts are the game's text
// table's: once the faction is read (Resolve), the panel's options and the chosen line take the grid cells' GDD names (HOLSpecializationNames.as, GALADRIEL-1650s);
// without it, or for a faction without GDD names, the generic "Voie A du palier N" (keys HOLGameNames,SpecializationOptionA/B/C); the button's own texts: ToChooseText, ChosenLineOf / ChosenNameLineOf.
// Tested in Script/Tests/HOLSpecializationSlot_Test.as.

enum EHOLSpecializationAction
{
	Nothing,
	Start,
	Cancel,
}

struct FHOLSpecializationSlotView
{
	// The button is lit: a tier is open (reached, the tier before applied, not applied yet, Forum complete).
	bool bLit = false;
	// The tier the button is about (1..3), 0 when none is open.
	int OpenTier = 0;
	// An unlock runs: PendingOption is its option, RemainingMs the match time left, Fraction how far the bar is (0..1).
	bool bRunning = false;
	int PendingOption = -1;
	int RemainingMs = 0;
	float Fraction = 0.0;
	// The panel's lines, one per option of the open tier ("Voie A du palier 1").
	TArray<FString> OptionTexts;
	// GALADRIEL-1800: one flag per option of the panel: its effect is not coded yet (HOLSpecializationNames::IsSoon), the line is greyed and a click does nothing.
	TArray<bool> OptionSoon;
	// The bar's text, "23 s" while an unlock runs, empty otherwise.
	FString BarText;
	// The button or the chosen line shows: a tier is open, or a tier is applied (the permanent button keeps showing the voie the player took).
	bool bVisible = false;
	// One line per applied tier ("Voie A du palier 1"), read from View.Chosen; ChosenText joins them with a new line, empty when nothing is applied.
	TArray<FString> ChosenTexts;
	FString ChosenText;
	// The button's label while a tier is open (the state "to choose"), empty when it is not lit.
	FString ButtonText;
	// "spec dark", "spec lit tier 1 options 2", "spec running tier 1 option 0 23 s".
	FString Describe;
}

struct FHOLSpecializationClick
{
	EHOLSpecializationAction Action = EHOLSpecializationAction::Nothing;
	int Tier = 0;
	int Option = -1;
	FString Describe;
}

namespace HOLFactionSlot
{
	// "FactionBox<n>" (the faction slot's power buttons) gives n, -1 for any other name (FactionBoxLabel1, FactionBoxColumn, GridCell01...).
	int BoxIndexOfName(FName Name)
	{
		const FString Text = Name.ToString();
		const FString Prefix = "FactionBox";
		if (!Text.StartsWith(Prefix))
			return -1;
		const FString Rest = Text.RightChop(Prefix.Len());
		if (Rest.IsEmpty())
			return -1;
		const FString Digits = "0123456789";
		int Value = 0;
		for (int Index = 0; Index < Rest.Len(); Index++)
		{
			const int Digit = Digits.Find(Rest.Mid(Index, 1));
			if (Digit < 0)
				return -1;
			Value = Value * 10 + Digit;
		}
		return Value;
	}
}

// What the slot reads of the owner: the specialization view, the faction tier, whether the Forum is complete, the faction's option count.
struct FHOLSpecializationRead
{
	FHOLSpecializationView View;
	int PlayerTier = 0;
	bool bForumComplete = false;
	int OptionCount = 2;
	// GALADRIEL-1650s (user's answer 2026-12-23): the seat's faction (EHOLFaction as an int), so the panel and the chosen line give the GDD names
	// (HOLSpecializationNames.as, the grid cells' table); -1 (an injected read without it): the letter / voie lines as before.
	int Faction = -1;
}

namespace HOLSpecializationSlot
{
	// THE single read of the owner's specialization on the client (SP3 widget, ARWEN-1123d, ELROND-1123pd): the view from the controller's player state
	// (AHOLPlayerState::GetSpecialization, a UFUNCTION), the tier and faction of Slot from the game state (GetTier, GetSlotFaction). Empty (button dark)
	// without a controller, a slot or a state. Nothing else in the widget reads the state.
	FHOLSpecializationRead ReadView(AHOLPlayerController Controller, int Slot)
	{
		FHOLSpecializationRead Empty;
		if (Controller == nullptr || Slot < 0)
			return Empty;
		AHOLPlayerState Player = Cast<AHOLPlayerState>(Controller.PlayerState);
		AHOLGameState State = Cast<AHOLGameState>(Gameplay::GetGameState());
		if (Player == nullptr || State == nullptr)
			return Empty;
		return ReadOf(Player.GetSpecialization(), State.GetTier(Slot), EHOLFaction(State.GetSlotFaction(Slot)), HOLSpecializationRead::IsForumCompleteForSlot(Slot));
	}

	// What the slot reads from the owner's specialization view, the faction tier and the faction (pure; ReadView feeds it from the live state).
	// bForumComplete is what the seat HAS (HOLSpecializationRead::IsForumCompleteForSlot, the server's own UHOLSpecializationSubsystem::IsForumComplete: a
	// standard seat true, a Nomad seat once its first Forum is complete); ReadView passes it, so ReadOf stays pure and testable.
	FHOLSpecializationRead ReadOf(FHOLSpecializationView View, int PlayerTier, EHOLFaction Faction, bool bForumComplete)
	{
		FHOLSpecializationRead Read;
		Read.View = View;
		Read.PlayerTier = PlayerTier;
		Read.bForumComplete = bForumComplete;
		Read.OptionCount = HOLSpecialization::OptionCountOf(Faction);
		Read.Faction = int(Faction);
		return Read;
	}

	// ELROND-1435a (Auto_Journey_File line 106, "hidden with the faction panel"): the faction slot has a specialization button to show when the view
	// shows the button or the chosen voie (a faction without a gauge, every faction but the Dawn, then shows the slot for it alone).
	bool SlotHasButton(FHOLSpecializationSlotView View)
	{
		return View.bVisible;
	}

	// The view the widget shows: the injected read (tests, the scenario) when there is one, ReadView otherwise.
	FHOLSpecializationSlotView Resolve(AHOLPlayerController Controller, int Slot, FHOLSpecializationRead Injected, bool bInjected)
	{
		const FHOLSpecializationRead Read = bInjected ? Injected : ReadView(Controller, Slot);
		return MakeFor(Read.View, Read.PlayerTier, Read.bForumComplete, Read.OptionCount, Read.Faction);
	}

	// The lowest tier not applied yet, when it is open (reached by the faction tier, Forum complete); 0 otherwise. The tier before is applied by construction.
	int OpenTierOf(FHOLSpecializationView View, int PlayerTier, bool bForumComplete)
	{
		for (int Tier = HOLSpecialization::FirstTier; Tier <= HOLSpecialization::LastTier; Tier++)
		{
			const int Applied = Tier < View.Chosen.Num() ? View.Chosen[Tier] : HOLSpecialization::None;
			if (Applied != HOLSpecialization::None)
				continue;
			return (bForumComplete && PlayerTier >= Tier) ? Tier : 0;
		}
		return 0;
	}

	// D905 (Q-sp3-libelles = B): the button reads "Spécialisation : à choisir" before the choice and "Spécialisation : Voie A (palier 1)" after it. One
	// source: these two NSLOCTEXT (the English and Japanese texts are in Tools/Localization/fill_po.py). The grid cells keep "Voie A du palier N".
	FString ToChooseText()
	{
		return NSLOCTEXT("HOLSpecializationSlot", "ToChoose", "Spécialisation : à choisir").ToString();
	}

	// The name shown for option Option of a faction with OptionCount options. Three options = the Templars (HOLSpecialization::OptionCountOf, D131): their
	// voies are Fer, Foi, Pierre (D132, GDD 13.7), in the player's language. The other factions keep the letter (A, B) until their names are in the GDD (D905).
	FString VoieNameOf(int OptionCount, int Option)
	{
		if (OptionCount == 3 && Option == 0)
			return NSLOCTEXT("HOLSpecializationSlot", "VoieFer", "Fer").ToString();
		if (OptionCount == 3 && Option == 1)
			return NSLOCTEXT("HOLSpecializationSlot", "VoieFaith", "Foi").ToString();
		if (OptionCount == 3 && Option == 2)
			return NSLOCTEXT("HOLSpecializationSlot", "VoieStone", "Pierre").ToString();
		const FString OptionLetters = "ABC";
		return OptionLetters.Mid(Option, 1);
	}

	FString ChosenLineOf(FString OptionName, int Tier)
	{
		return NSLOCTEXT("HOLSpecializationSlot", "ChosenVoie", "Spécialisation : Voie {0} (palier {1})").ToString().Replace("{0}", OptionName).Replace("{1}", f"{Tier}");
	}

	// ARWEN-1124sa (RECETTE-1124b): the panel's line of an option, from the SAME table entries as HOLSpecializationNames::GenericName (namespace
	// HOLGameNames, keys SpecializationOptionA/B/C, same French source), so the .po / .locres of every language apply (ja: 段階1のルートA).
	// ARWEN-1423: a faction with three options (the Templars, D131) shows its voie name in the line ("Voie Fer du palier 1"), like the button's chosen line
	// (VoieNameOf, D905 / D132); the others keep the letter lines until their names are in the GDD.
	FString OptionTextOf(int Option, int Tier, int OptionCount)
	{
		if (OptionCount == 3)
			return NSLOCTEXT("HOLSpecializationSlot", "OptionNamed", "Voie {0} du palier {1}").ToString().Replace("{0}", VoieNameOf(OptionCount, Option)).Replace("{1}", f"{Tier}");
		FString Template = NSLOCTEXT("HOLGameNames", "SpecializationOptionA", "Voie A du palier {0}").ToString();
		if (Option == 1)
			Template = NSLOCTEXT("HOLGameNames", "SpecializationOptionB", "Voie B du palier {0}").ToString();
		else if (Option >= 2)
			Template = NSLOCTEXT("HOLGameNames", "SpecializationOptionC", "Voie C du palier {0}").ToString();
		return Template.Replace("{0}", f"{Tier}");
	}

	// GALADRIEL-1650s (D905, user's answer "Oui, même table"): the button's line once an option is applied, with the option's GDD name
	// ("Spécialisation : Chapelle de campagne (palier 1)"); English and Japanese in Tools/Localization/fill_po.py.
	FString ChosenNameLineOf(FString OptionName, int Tier)
	{
		return NSLOCTEXT("HOLSpecializationSlot", "ChosenName", "Spécialisation : {0} (palier {1})").ToString().Replace("{0}", OptionName).Replace("{1}", f"{Tier}");
	}

	// The faction read yet (Faction = EHOLFaction as an int, -1: none) and its option named by the grid's table (HOLSpecializationNames.as)?
	bool HasTableName(int Faction, int Tier, int Option)
	{
		return Faction >= 0 && !HOLSpecializationNames::IdOf(Faction, Tier, Option).IsNone();
	}

	// The slot's view without the faction: the generic lines (Voie A / B, the Templars' Fer / Foi / Pierre).
	FHOLSpecializationSlotView Make(FHOLSpecializationView View, int PlayerTier, bool bForumComplete, int OptionCount)
	{
		return MakeFor(View, PlayerTier, bForumComplete, OptionCount, -1);
	}

	// The slot's specialization view from what the owner reads (FHOLSpecializationView), the faction tier, whether the Forum is complete
	// (HOLNomad::HasCompleteForum), the number of options of the faction (HOLSpecialization::OptionCountOf) and the faction (Resolve reads it): with the
	// faction, the panel's lines and the chosen lines name the options like the Forum's grid cells (HOLSpecializationNames::ChoiceNameOf, "(bientôt)" when
	// the effect is not coded yet), the factions without GDD names keep the generic lines.
	FHOLSpecializationSlotView MakeFor(FHOLSpecializationView View, int PlayerTier, bool bForumComplete, int OptionCount, int Faction)
	{
		FHOLSpecializationSlotView Result;
		Result.OpenTier = OpenTierOf(View, PlayerTier, bForumComplete);
		Result.bLit = Result.OpenTier > 0;
		const FString OptionNames = "ABC";
		// The voie taken at each applied tier stays on the slot (the permanent button's second job): the table's text of the option, one line per tier.
		for (int Tier = HOLSpecialization::FirstTier; Tier <= HOLSpecialization::LastTier; Tier++)
		{
			const int Applied = Tier < View.Chosen.Num() ? View.Chosen[Tier] : HOLSpecialization::None;
			if (Applied == HOLSpecialization::None)
				continue;
			const FString Line = HasTableName(Faction, Tier, Applied) ? ChosenNameLineOf(HOLSpecializationNames::ChoiceNameOf(Faction, Tier, Applied).ToString(), Tier)
				: ChosenLineOf(VoieNameOf(OptionCount, Applied), Tier);
			Result.ChosenTexts.Add(Line);
			Result.ChosenText = Result.ChosenText.IsEmpty() ? Line : Result.ChosenText + "\n" + Line;
		}
		Result.bVisible = Result.bLit || Result.ChosenTexts.Num() > 0;
		if (!Result.bLit)
		{
			Result.Describe = Result.ChosenTexts.Num() > 0 ? f"spec chosen {Result.ChosenTexts.Num()}" : "spec dark";
			return Result;
		}
		// The state to choose (D905, Retours/Q-sp3-libelles.md = B): "Spécialisation : à choisir", in the player's language.
		Result.ButtonText = ToChooseText();
		for (int Option = 0; Option < OptionCount && Option < 3; Option++)
		{
			Result.OptionTexts.Add(HasTableName(Faction, Result.OpenTier, Option) ? HOLSpecializationNames::ChoiceNameOf(Faction, Result.OpenTier, Option).ToString()
				: OptionTextOf(Option, Result.OpenTier, OptionCount));
			Result.OptionSoon.Add(Faction >= 0 && HOLSpecializationNames::IsSoon(Faction, Result.OpenTier, Option));
		}
		Result.bRunning = View.PendingTier == Result.OpenTier && View.PendingOption >= 0;
		if (!Result.bRunning)
		{
			Result.Describe = f"spec lit tier {Result.OpenTier} options {Result.OptionTexts.Num()}";
			return Result;
		}
		Result.PendingOption = View.PendingOption;
		Result.RemainingMs = View.RemainingMs;
		const int Delay = HOLSpecialization::DelayMs(Result.OpenTier);
		Result.Fraction = Delay > 0 ? Math::Clamp(1.0 - float(View.RemainingMs) / float(Delay), 0.0, 1.0) : 0.0;
		Result.BarText = f"{(View.RemainingMs + 999) / 1000} s";
		Result.Describe = f"spec running tier {Result.OpenTier} option {Result.PendingOption} {Result.BarText}";
		return Result;
	}

	// The label of option Option in the panel (CELEBORN-1300): its line, and on the option whose unlock runs the hint that a click cancels it, in the
	// player's language (it was a French literal in HOLGameScreenScript.as; English and Japanese in Tools/Localization/fill_po.py).
	FString OptionLabelOf(FHOLSpecializationSlotView View, int Option)
	{
		if (!View.OptionTexts.IsValidIndex(Option))
			return "";
		if (View.bRunning && View.PendingOption == Option)
			return View.OptionTexts[Option] + " " + NSLOCTEXT("HOLSpecializationSlot", "CancelHint", "(annuler)").ToString();
		return View.OptionTexts[Option];
	}

	// A click on option Option of the panel: starts it, cancels it when it is the running one, nothing otherwise (dark, or another option runs).
	FHOLSpecializationClick ClickOption(FHOLSpecializationSlotView View, int Option)
	{
		FHOLSpecializationClick Result;
		if (!View.bLit || Option < 0 || Option >= View.OptionTexts.Num())
			return Result;
		// GALADRIEL-1800: a greyed (soon) option asks nothing; the server would not start it either (HOLSpecialization::StartFor).
		if (View.OptionSoon.IsValidIndex(Option) && View.OptionSoon[Option])
			return Result;
		if (!View.bRunning)
		{
			Result.Action = EHOLSpecializationAction::Start;
			Result.Tier = View.OpenTier;
			Result.Option = Option;
			Result.Describe = f"start {Result.Tier} {Result.Option}";
		}
		else if (Option == View.PendingOption)
		{
			Result.Action = EHOLSpecializationAction::Cancel;
			Result.Tier = View.OpenTier;
			Result.Option = Option;
			Result.Describe = f"cancel {Result.Tier}";
		}
		return Result;
	}
}
