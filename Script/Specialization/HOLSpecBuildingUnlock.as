// ELROND-0953a: tier 1 lane -> building unlock, the pure rule and the server's gate of a placement (twin of HOLSpecUnlock for units, D893).
// The Dawn's Field Chapel opens only for the seat that CHOSE option B (Chapelle de campagne) at tier 1: the option index is the table order of the GDD 13.2
// (A = Bastion de l'Aube, B = Chapelle de campagne, D123, A9 of AubeInProgress.md). Single source of the lane -> building table; the grid filter and
// the server refusal of a placement both call CanBuild. The lanes' effect values stay at 0 (Q-voies-effets-valeurs-1329c); Bastion (Q2 of
// Q-aube-batiments-valeurs-1435d) keeps its default.
namespace HOLSpecBuildingUnlock
{
	const int NotALaneBuilding = -1;
	const int FieldChapelOption = 1;

	// The tier 1 option that unlocks a building type, or NotALaneBuilding when the type is not a lane building (always open).
	int LaneOfBuilding(FName BuildingType)
	{
		if (BuildingType == n"FieldChapel")
			return FieldChapelOption;
		return NotALaneBuilding;
	}

	// The building type may be placed by a seat of this faction whose specialization read is Spec (tier 1 applied option in Spec.Chosen, -1 = none).
	bool CanBuild(FName BuildingType, const FHOLSpecializationView& Spec, EHOLFaction Faction)
	{
		const int Lane = LaneOfBuilding(BuildingType);
		if (Lane == NotALaneBuilding)
			return true;
		const int Tier = HOLSpecialization::FirstTier;
		const int Chosen = Tier < Spec.Chosen.Num() ? Spec.Chosen[Tier] : HOLSpecialization::None;
		return Faction == EHOLFaction::DawnOrder && Chosen == Lane;
	}
}

namespace HOLRpc
{
	// ServerPlaceBuilding, lane gate: 5 = a lane building the seat has not unlocked. No board (a test world) = the order goes on.
	int PlaceBuildingLaneRefusal(UHOLSpecializationBoardScript Seats, int SenderSlot, FName TypeName)
	{
		if (Seats == nullptr)
			return 0;
		return HOLSpecBuildingUnlock::CanBuild(TypeName, Seats.SeatView(SenderSlot), EHOLFaction(Seats.SeatFactionOf(SenderSlot))) ? 0 : 5;
	}
}
