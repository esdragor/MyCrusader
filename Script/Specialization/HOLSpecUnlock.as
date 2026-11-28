// Unlock of the Templars' tier 1 commandery units by the chosen lane (D893, D896, GDD 13.7 grid of D133): a lane unit can be produced only by
// the player who CHOSE its lane at tier 1 (Iron = TempleSergeant, Faith = InfirmaryBrother, Stone = PaviseCrossbowman); other lanes and other
// factions do not see it. PURE rule, the lane -> unit table lives here and nowhere else. The option index is the lane order of the GDD
// (0 Iron, 1 Faith, 2 Stone: the grid cells 5, 6, 7 of D868). The grid filter and the server refusal of production call IsUnlocked.
// No cvar hol.Spec.UnlockUnit exists in the code (Grep 2026-11-23): none is added by this pure rule.
namespace HOLSpecUnlock
{
	const int NotALaneUnit = -1;

	// The option (lane) that unlocks a unit type, or NotALaneUnit when the type is not a lane unit (always available).
	int LaneOfUnit(FName UnitType)
	{
		if (UnitType == n"TempleSergeant")
			return 0;
		if (UnitType == n"InfirmaryBrother")
			return 1;
		if (UnitType == n"PaviseCrossbowman")
			return 2;
		return NotALaneUnit;
	}

	// STUB (FARAMIR-1329b, red first): the tier of the commandery that unlocks a lane unit (1 for all of them, as before).
	int TierOfLaneUnit(FName UnitType)
	{
		return HOLSpecialization::FirstTier;
	}

	// The unit type may be produced by a seat of this faction whose tier 1 chosen option is ChosenOption (HOLSpecialization::None when none).
	bool IsUnlocked(FName UnitType, int ChosenOption, EHOLFaction Faction)
	{
		const int Lane = LaneOfUnit(UnitType);
		if (Lane == NotALaneUnit)
			return true;
		return Faction == EHOLFaction::Templars && ChosenOption == Lane;
	}
	// The server's gate of a production (D893, D896): the seat whose specialization read is Spec (tier 1 applied option in Spec.Chosen) and faction Faction may produce UnitType.
	// The applied option of tier 1 is read from Spec.Chosen (index = tier, -1 = none, as ViewSpecialization builds it); an empty read means no choice.
	bool CanProduce(FName UnitType, const FHOLSpecializationView& Spec, EHOLFaction Faction)
	{
		const int Tier1 = HOLSpecialization::FirstTier;
		const int Chosen = Tier1 < Spec.Chosen.Num() ? Spec.Chosen[Tier1] : HOLSpecialization::None;
		return IsUnlocked(UnitType, Chosen, Faction);
	}
}
