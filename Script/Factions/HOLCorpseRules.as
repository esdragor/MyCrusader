// The Legions' game corpses (GDD 13.3, D86, LegionsInProgress.md L5, LQ-10 and LQ-13), pure rules: a dead unit leaves a corpse
// for a limited time, the number of corpses is capped PER OWNER (the player whose unit died), and a Skeleton raised later
// consumes one corpse within a short range. Nothing here reads the world: the caller passes the time (seconds), the owner, the
// position (cm) and the origin type. This is NOT the visual falling body of HOLCorpse (C++, presentation only).
// Replication, fog and state fingerprint come with the C++ batch of a later session (L5, Mass side).
// Tested in Script/Tests/HOLCorpseRules_Test.as.
struct FHOLCorpseRecord
{
	int Owner = 0;
	FName Origin;
	FVector Where;
	float Born = 0.0f;
	// D1007 (Blood Altar): seconds added to the store's lifetime for this corpse (0 without an Altar of its seat near).
	float HoldExtra = 0.0f;
}

struct FHOLCorpseStore
{
	TArray<FHOLCorpseRecord> Corpses;
	float Lifetime = 0.0f;
	int CapPerOwner = 0;
}

namespace HOLCorpseRules
{
	// LQ-13 (decided): 75 s, 60 corpses per player. LQ-10 (decided): range 12 m = 1200 cm.
	float DefaultLifetime() { return 75.0f; }
	int DefaultCapPerOwner() { return 60; }
	float DefaultRaiseRange() { return 1200.0f; }

	FHOLCorpseStore MakeStore(float Lifetime, int CapPerOwner)
	{
		FHOLCorpseStore Store;
		Store.Lifetime = Lifetime;
		Store.CapPerOwner = CapPerOwner;
		return Store;
	}

	// Buildings, siege engines and temporary summons (temporary Skeletons, Relève impie servants) leave no corpse.
	bool LeavesCorpse(bool bIsBuilding, bool bIsSiege, bool bIsTemporarySummon)
	{
		return !bIsBuilding && !bIsSiege && !bIsTemporarySummon;
	}

	int CountOf(const FHOLCorpseStore& Store, int Owner)
	{
		int Count = 0;
		for (int i = 0; i < Store.Corpses.Num(); i++)
		{
			if (Store.Corpses[i].Owner == Owner)
				Count++;
		}
		return Count;
	}

	// Index of the oldest corpse of Owner (the lowest index on a tie), -1 when the owner has none.
	int OldestIndex(const FHOLCorpseStore& Store, int Owner)
	{
		int Best = -1;
		for (int i = 0; i < Store.Corpses.Num(); i++)
		{
			if (Store.Corpses[i].Owner != Owner)
				continue;
			if (Best < 0 || Store.Corpses[i].Born < Store.Corpses[Best].Born)
				Best = i;
		}
		return Best;
	}

	// Birth time of the oldest corpse of Owner, -1 when the owner has none.
	float OldestBorn(const FHOLCorpseStore& Store, int Owner)
	{
		const int Index = OldestIndex(Store, Owner);
		if (Index < 0)
			return -1.0f;
		return Store.Corpses[Index].Born;
	}

	// Stores a corpse; when the owner is at the cap, that owner's oldest corpse goes first. Returns how many corpses were evicted.
	// A cap of 0 or less stores nothing.
	int Add(FHOLCorpseStore& Store, int Owner, FName Origin, const FVector& Where, float Now)
	{
		if (Store.CapPerOwner <= 0)
			return 0;
		int Evicted = 0;
		while (CountOf(Store, Owner) >= Store.CapPerOwner)
		{
			const int Oldest = OldestIndex(Store, Owner);
			if (Oldest < 0)
				break;
			Store.Corpses.RemoveAt(Oldest);
			Evicted++;
		}
		FHOLCorpseRecord Record;
		Record.Owner = Owner;
		Record.Origin = Origin;
		Record.Where = Where;
		Record.Born = Now;
		Store.Corpses.Add(Record);
		return Evicted;
	}

	// Removes the corpses whose lifetime is over at Now (age >= Lifetime); returns how many were removed.
	int Expire(FHOLCorpseStore& Store, float Now)
	{
		int Removed = 0;
		for (int i = Store.Corpses.Num() - 1; i >= 0; i--)
		{
			if (Now - Store.Corpses[i].Born >= Store.Lifetime + Store.Corpses[i].HoldExtra)
			{
				Store.Corpses.RemoveAt(i);
				Removed++;
			}
		}
		return Removed;
	}

	// Raising: consumes the corpse nearest to From within Range (cm, flat distance) that is still alive at Now, whatever its
	// owner; a tie goes to the oldest. Returns false and changes nothing when none is in range.
	bool ConsumeNearest(FHOLCorpseStore& Store, const FVector& From, float Range, float Now)
	{
		const int Best = FindNearest(Store, From, Range, Now);
		if (Best < 0)
			return false;
		Store.Corpses.RemoveAt(Best);
		return true;
	}

	// Index of the corpse ConsumeNearest would take (nearest alive one within Range, the oldest on a tie), -1 when none.
	// Reads only: the choice of the corpse lives here once (HOLRaiseRules::CanRaise looks with it before the channel).
	int FindNearest(const FHOLCorpseStore& Store, const FVector& From, float Range, float Now)
	{
		int Best = -1;
		float BestSquared = 0.0f;
		const float RangeSquared = Range * Range;
		for (int i = 0; i < Store.Corpses.Num(); i++)
		{
			if (Now - Store.Corpses[i].Born >= Store.Lifetime + Store.Corpses[i].HoldExtra)
				continue;
			const float Dx = Store.Corpses[i].Where.X - From.X;
			const float Dy = Store.Corpses[i].Where.Y - From.Y;
			const float Squared = Dx * Dx + Dy * Dy;
			if (Squared > RangeSquared)
				continue;
			if (Best < 0 || Squared < BestSquared || (Squared == BestSquared && Store.Corpses[i].Born < Store.Corpses[Best].Born))
			{
				Best = i;
				BestSquared = Squared;
			}
		}
		return Best;
	}
}
