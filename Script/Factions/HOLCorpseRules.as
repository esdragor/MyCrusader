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
		return false;
	}

	// Stores a corpse; when the owner is at the cap, that owner's oldest corpse goes first. Returns how many corpses were evicted.
	int Add(FHOLCorpseStore& Store, int Owner, FName Origin, const FVector& Where, float Now)
	{
		return 0;
	}

	// Removes the corpses whose lifetime is over at Now; returns how many were removed.
	int Expire(FHOLCorpseStore& Store, float Now)
	{
		return 0;
	}

	int CountOf(const FHOLCorpseStore& Store, int Owner)
	{
		return 0;
	}

	// Birth time of the oldest corpse of Owner, -1 when the owner has none.
	float OldestBorn(const FHOLCorpseStore& Store, int Owner)
	{
		return -1.0f;
	}

	// Raising: consumes the corpse nearest to From within Range (cm, flat distance) that is still alive at Now, whatever its
	// owner; a tie goes to the oldest. Returns false and changes nothing when none is in range.
	bool ConsumeNearest(FHOLCorpseStore& Store, const FVector& From, float Range, float Now)
	{
		return false;
	}
}
