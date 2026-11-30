// ELROND-0953a: tier 1 lane -> building unlock, the pure rule and the server's gate of a placement (twin of HOLSpecUnlock for units, D893).
// STUB (red first): the gate lets every order through; the real rule comes in the next commit.
namespace HOLSpecBuildingUnlock
{
	const int NotALaneBuilding = -1;

	int LaneOfBuilding(FName BuildingType)
	{
		return NotALaneBuilding;
	}

	bool CanBuild(FName BuildingType, const FHOLSpecializationView& Spec, EHOLFaction Faction)
	{
		return true;
	}
}

namespace HOLRpc
{
	// ServerPlaceBuilding, lane gate: 5 = a lane building the seat has not unlocked. No board (a test world) = the order goes on.
	int PlaceBuildingLaneRefusal(UHOLSpecializationBoardScript Seats, int SenderSlot, FName TypeName)
	{
		return 0;
	}
}
