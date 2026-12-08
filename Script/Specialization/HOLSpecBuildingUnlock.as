// ELROND-0953a: tier 1 lane -> building unlock, the pure rule and the server's gate of a placement (twin of HOLSpecUnlock for units, D893).
// The Dawn's Field Chapel opens only for the seat that CHOSE option B (Chapelle de campagne) at tier 1: the option index is the table order of the GDD 13.2
// (A = Bastion de l'Aube, B = Chapelle de campagne, D123, A9 of AubeInProgress.md). Single source of the lane -> building table; the grid filter and
// the server refusal of a placement both call CanBuild. The lanes' effect values stay at 0 (Q-voies-effets-valeurs-1329c); Bastion (Q2 of
// Q-aube-batiments-valeurs-1435d) keeps its default.
namespace HOLSpecBuildingUnlock
{
	const int NotALaneBuilding = -1;
	const int FieldChapelOption = 1;
	// GALADRIEL-1726 (D127, D682, D957, GDD 13.3): the Legions' buildings of the choice. Tier 1: option 0 = Fosses de labeur, option 1 = Autel de sang
	// (opens the Blood Altar). Tier 2: option 0 = Fosse des damnes (opens the Damned Pit), option 1 = Tour des necromanciers.
	const int BloodAltarOption = 1;
	const int DamnedPitOption = 0;
	const int DamnedPitTier = 2;
	// GALADRIEL-1155 (D1008): the Necromancers' Tower (a paid research at the Necropolis) opens with tier 2 option 1 of the Forum.
	const int NecroTowerOption = 1;

	// The lane technology of the Legions: the Necromancers' Tower is researched (paid, at the Necropolis) only by the seat that CHOSE tier 2 option 1 at the Forum (free,
	// 45 s), which shuts the Damned Pit (option 0). Any other technology is not a lane technology (always open here; its own rule, HOLTechnology::Check, still applies).
	bool IsLaneTechnology(FName Technology)
	{
		return Technology == n"NecroTower";
	}

	// The grid's greying of a research cell: the seat's tier 2 option (FHOLGridContextView::SecondTierOption) must be the Tower's. Not a lane technology = never greyed.
	bool IsGridResearchOpen(FName Technology, int SecondTierOption)
	{
		return !IsLaneTechnology(Technology) || SecondTierOption == NecroTowerOption;
	}

	// The technology may be researched by a seat of this faction whose specialization read is Spec (twin of CanBuild).
	bool CanResearch(FName Technology, const FHOLSpecializationView& Spec, EHOLFaction Faction)
	{
		if (!IsLaneTechnology(Technology))
			return true;
		const int Chosen = DamnedPitTier < Spec.Chosen.Num() ? Spec.Chosen[DamnedPitTier] : HOLSpecialization::None;
		return Faction == EHOLFaction::BlackLegions && Chosen == NecroTowerOption;
	}

	// The tier whose applied option unlocks a building type (FirstTier for every lane building but the Damned Pit).
	int TierOfBuilding(FName BuildingType)
	{
		if (BuildingType == n"DamnedPit")
			return DamnedPitTier;
		return HOLSpecialization::FirstTier;
	}

	// The option of that tier that unlocks a building type, or NotALaneBuilding when the type is not a lane building (always open).
	int OptionOfBuilding(FName BuildingType)
	{
		if (BuildingType == n"FieldChapel")
			return FieldChapelOption;
		if (BuildingType == n"BloodAltar")
			return BloodAltarOption;
		if (BuildingType == n"DamnedPit")
			return DamnedPitOption;
		return NotALaneBuilding;
	}

	// The faction a lane building belongs to (a seat of another faction never places it).
	EHOLFaction FactionOfBuilding(FName BuildingType)
	{
		if (BuildingType == n"BloodAltar" || BuildingType == n"DamnedPit")
			return EHOLFaction::BlackLegions;
		return EHOLFaction::DawnOrder;
	}

	// The TIER 1 option that unlocks a building type, or NotALaneBuilding when the type is not a tier 1 lane building. The grid (FirstTierOption) reads this
	// alone: the Damned Pit (tier 2) is NotALaneBuilding here, the server's gate (CanBuild) is what refuses it.
	int LaneOfBuilding(FName BuildingType)
	{
		if (TierOfBuilding(BuildingType) != HOLSpecialization::FirstTier)
			return NotALaneBuilding;
		return OptionOfBuilding(BuildingType);
	}

	// GALADRIEL-1040 (File prio:16): the grid's greying rule for a lane building of ANY tier: the option the seat applied at the building's tier (the grid context
	// carries tiers 1 and 2: FirstTierOption, SecondTierOption) must be the building's option. A building that is not a lane building is never greyed here.
	bool IsGridLaneOpen(FName BuildingType, int FirstTierOption, int SecondTierOption)
	{
		const int Option = OptionOfBuilding(BuildingType);
		if (Option == NotALaneBuilding)
			return true;
		const int Tier = TierOfBuilding(BuildingType);
		const int Chosen = Tier == DamnedPitTier ? SecondTierOption : (Tier == HOLSpecialization::FirstTier ? FirstTierOption : HOLSpecialization::None);
		return Chosen == Option;
	}

	// The building type may be placed by a seat of this faction whose specialization read is Spec (applied option per tier in Spec.Chosen, -1 = none).
	bool CanBuild(FName BuildingType, const FHOLSpecializationView& Spec, EHOLFaction Faction)
	{
		const int Option = OptionOfBuilding(BuildingType);
		if (Option == NotALaneBuilding)
			return true;
		const int Tier = TierOfBuilding(BuildingType);
		const int Chosen = Tier < Spec.Chosen.Num() ? Spec.Chosen[Tier] : HOLSpecialization::None;
		return Faction == FactionOfBuilding(BuildingType) && Chosen == Option;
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

	// GALADRIEL-1254 (D1008) ServerQueueProduction, research lane gate: 6 = a lane technology (the Necromancers' Tower) the seat has not unlocked (tier 2 option 1).
	// Any other type goes on (units: QueueProductionLaneRefusal). No board (a test world) = the order goes on.
	int QueueProductionResearchRefusal(UHOLSpecializationBoardScript Seats, int SenderSlot, FName TypeName)
	{
		if (Seats == nullptr)
			return 0;
		return HOLSpecBuildingUnlock::CanResearch(TypeName, Seats.SeatView(SenderSlot), EHOLFaction(Seats.SeatFactionOf(SenderSlot))) ? 0 : 6;
	}
}
