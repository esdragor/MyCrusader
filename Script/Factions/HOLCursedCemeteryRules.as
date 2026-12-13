// Legions L11, tier 3 choice "Cursed Cemetery" (GDD 13.3, D184), pure rule: a fixed zone around the base, and every ENEMY unit that
// dies inside it rises as a temporary Skeleton on the Legions' side, up to a cap of live risen Skeletons. Distinct from the hero's
// "Unholy Rise" (mobile radius, chance). Positions of the standing Cemeteries, the radius, the cap and the lifetime are the CALLER's
// inputs (values to propose, nothing decided here); the spawn, the temporary lifetime and the ground fog are C++ / Mass wiring
// (LegionsInProgress.md). Tested in Script/Tests/HOLCursedCemeteryRules_Test.as.
namespace HOLCursedCemetery
{
	// Is the death position inside the radius (inclusive) of at least one standing Cemetery of the Legions owner.
	bool InZone(const TArray<FVector2D>& Cemeteries, FVector2D Death, double Radius)
	{
		for (int Index = 0; Index < Cemeteries.Num(); Index++)
		{
			const double Dx = Cemeteries[Index].X - Death.X;
			const double Dy = Cemeteries[Index].Y - Death.Y;
			if (Dx * Dx + Dy * Dy <= Radius * Radius)
			{
				return true;
			}
		}
		return false;
	}

	// Does this death raise a Skeleton: an enemy of the Cemetery's owner, inside the zone, with fewer than Cap risen Skeletons alive.
	bool RisesAsSkeleton(const TArray<FVector2D>& Cemeteries, FVector2D Death, double Radius, bool bEnemyOfOwner, int LiveRisen, int Cap)
	{
		if (!bEnemyOfOwner || LiveRisen >= Cap)
		{
			return false;
		}
		return InZone(Cemeteries, Death, Radius);
	}

	// GALADRIEL-1530 (D184), STUB (red first): the deaths of the log newer than SeenUpTo that rise as Skeletons. Returns the new cursor.
	int DeathsThatRise(const TArray<FHOLUnitDeathRecord>& Deaths, int SeenUpTo, const TArray<int>& CemeterySlots, const TArray<FVector2D>& CemeteryPlaces, double Radius, const TArray<int>& LiveRisenOwners, int Cap, TArray<int>& OutSequences, TArray<int>& OutOwners)
	{
		return SeenUpTo;
	}
}
