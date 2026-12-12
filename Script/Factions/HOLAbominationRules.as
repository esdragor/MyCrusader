// Legions L11, tier 3 choice "Suture Pit" (GDD 13.3, D184), pure rules: the technology unlocks the Abomination (living siege, slow and
// expensive, hits buildings and walls hard) and on its death it bursts into several corpses (Necromancers, Sacrifice). Researched flag,
// burst count, map corpse cap and the percentage are the CALLER's inputs (values to propose, nothing decided here); the unit data row,
// the corpse store and the damage application are C++ / Mass wiring (LegionsInProgress.md). The tier choice itself is the common
// mechanism HOLSpecialization (D690). Tested in Script/Tests/HOLAbominationRules_Test.as.
namespace HOLAbomination
{
	// Is the Abomination offered to this owner: Legions only, and only once the Suture Pit is researched.
	bool CanTrain(bool bLegions, bool bSuturePitResearched)
	{
		return bLegions && bSuturePitResearched;
	}

	// GALADRIEL-1447: the grid cell of a unit type is greyed when it is the Abomination and the owner has not finished the Suture Pit (Researched = the technologies the owner finished).
	bool IsGridCellGreyed(FName TypeName, const TArray<FName>& Researched)
	{
		return TypeName == n"Abomination" && !Researched.Contains(n"SuturePit");
	}

	// Corpses left when the Abomination dies: Burst corpses, never more than the room left under the map cap, never negative.
	int CorpsesOnDeath(int Burst, int CorpsesOnMap, int MapCap)
	{
		int Room = MapCap - CorpsesOnMap;
		if (Room < 0)
		{
			Room = 0;
		}
		if (Burst < 0)
		{
			return 0;
		}
		return Burst < Room ? Burst : Room;
	}

	// Damage dealt to a target: BaseDamage, raised once by PercentMore against buildings and walls only, rounded down.
	int DamageAgainst(int BaseDamage, bool bBuildingOrWall, int PercentMore)
	{
		if (!bBuildingOrWall || PercentMore <= 0)
		{
			return BaseDamage;
		}
		return (BaseDamage * (100 + PercentMore)) / 100;
	}
}

namespace HOLRpc
{
	// GALADRIEL-1329 (D184): ServerQueueProduction, Suture Pit gate: 7 = the Abomination asked by a seat that is not a Legions seat or has not researched the Suture Pit
	// (SeatDone = the technologies the seat finished, UHOLAITechnologyLibrary::ReadAITechnologiesDone). Any other type goes on. No board (a test world) = the order goes on.
	int QueueProductionAbominationRefusal(UHOLSpecializationBoardScript Seats, const TArray<FName>& SeatDone, int SenderSlot, FName TypeName)
	{
		if (Seats == nullptr || TypeName != n"Abomination")
		{
			return 0;
		}
		const bool bLegions = EHOLFaction(Seats.SeatFactionOf(SenderSlot)) == EHOLFaction::BlackLegions;
		return HOLAbomination::CanTrain(bLegions, SeatDone.Contains(n"SuturePit")) ? 0 : 7;
	}
}
