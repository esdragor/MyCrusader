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
