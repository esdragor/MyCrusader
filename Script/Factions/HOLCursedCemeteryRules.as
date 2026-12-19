// Legions L11, tier 3 choice "Cursed Cemetery" (GDD 13.3, D184), pure rule: a fixed zone around the base, and every ENEMY unit that
// dies inside it rises as a temporary Skeleton on the Legions' side, up to a cap of live risen Skeletons. Distinct from the hero's
// "Unholy Rise" (mobile radius, chance). Positions of the standing Cemeteries, the radius, the cap and the lifetime are the CALLER's
// inputs (values to propose, nothing decided here); the spawn, the temporary lifetime and the ground fog are C++ / Mass wiring
// (LegionsInProgress.md). Tested in Script/Tests/HOLCursedCemeteryRules_Test.as.
namespace HOLCursedCemetery
{
	// GALADRIEL-1300 (D184) values PROPOSED, not decided (Retours\Q-cimetiere-maudit-valeurs-1300.md, default A): the zone around a Cemetery (20 m), the risen Skeletons alive
	// per owner (5), the life of a risen Skeleton (30 s, GDD "~30 s"). The ONE place to change them.
	double ZoneRadiusCm()
	{
		return 2000.0;
	}

	int LiveCap()
	{
		return 5;
	}

	float LifetimeSeconds()
	{
		return 30.0f;
	}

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

	// GALADRIEL-1530 (D184): the deaths of the log (oldest first) newer than SeenUpTo that rise as Skeletons. CemeterySlots[i] / CemeteryPlaces[i] = owner and place of
	// a standing Cemetery; LiveRisenOwners = one entry (the owner's slot) per risen Skeleton alive; Cap is per owner. A death rises for the first Cemetery whose zone holds
	// it, whose owner is not the dead unit's owner (enemy; the caller's diplomacy is not read here) and whose owner is under the cap (the ones counted in this call too).
	// A death over the cap is lost (the cursor passes it). Returns the new cursor (the newest sequence seen). OutSequences / OutOwners are filled in step.
	int DeathsThatRise(const TArray<FHOLUnitDeathRecord>& Deaths, int SeenUpTo, const TArray<int>& CemeterySlots, const TArray<FVector2D>& CemeteryPlaces, double Radius, const TArray<int>& LiveRisenOwners, int Cap, TArray<int>& OutSequences, TArray<int>& OutOwners)
	{
		int Cursor = SeenUpTo;
		TArray<int> LiveNow = LiveRisenOwners;
		for (int Each = 0; Each < Deaths.Num(); Each++)
		{
			if (Deaths[Each].Sequence <= SeenUpTo)
			{
				continue;
			}
			if (Deaths[Each].Sequence > Cursor)
			{
				Cursor = Deaths[Each].Sequence;
			}
			const FVector2D Where = FVector2D(Deaths[Each].Location.X, Deaths[Each].Location.Y);
			for (int Zone = 0; Zone < CemeterySlots.Num() && Zone < CemeteryPlaces.Num(); Zone++)
			{
				const int Owner = CemeterySlots[Zone];
				int Live = 0;
				for (int Count = 0; Count < LiveNow.Num(); Count++)
				{
					if (LiveNow[Count] == Owner)
					{
						Live++;
					}
				}
				TArray<FVector2D> OneZone;
				OneZone.Add(CemeteryPlaces[Zone]);
				if (RisesAsSkeleton(OneZone, Where, Radius, Deaths[Each].OwnerSlot != Owner, Live, Cap))
				{
					OutSequences.Add(Deaths[Each].Sequence);
					OutOwners.Add(Owner);
					LiveNow.Add(Owner);
					break;
				}
			}
		}
		return Cursor;
	}
}
