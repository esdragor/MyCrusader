// GALADRIEL-1530 (D184, L11 tier 3): the Cursed Cemetery pick over the REAL death log (FHOLUnitDeathRecord, built like the C++ log's): which new deaths rise as Skeletons and for whom.
// HOLCursedCemetery::DeathsThatRise is the chain between the log and the spawn: the sequences and owners it returns are CALCULATED from the zones, the cursor and the cap.

FHOLUnitDeathRecord CemeteryDeath(int Sequence, int Owner, double X)
{
	FHOLUnitDeathRecord Death;
	Death.Sequence = Sequence;
	Death.OwnerSlot = Owner;
	Death.TypeName = n"Spearman";
	Death.Location = FVector(X, 0, 0);
	Death.TimeSeconds = 10.0f;
	return Death;
}

// An enemy dying in the zone rises for the Cemetery's owner; an ally, a death outside the zone and a death already seen do not. The cursor moves to the newest sequence.
void Test_CemeteryPickRisesOnlyNewEnemiesInTheZone(FUnitTest& T)
{
	TArray<int> Slots;
	Slots.Add(1);
	TArray<FVector2D> Places;
	Places.Add(FVector2D(0.0, 0.0));
	TArray<int> NoLive;
	TArray<FHOLUnitDeathRecord> Deaths;
	Deaths.Add(CemeteryDeath(1, 0, 500.0));
	Deaths.Add(CemeteryDeath(2, 1, 600.0));
	Deaths.Add(CemeteryDeath(3, 0, 9000.0));
	Deaths.Add(CemeteryDeath(4, 0, 700.0));
	TArray<int> Sequences;
	TArray<int> Owners;
	const int Cursor = HOLCursedCemetery::DeathsThatRise(Deaths, 1, Slots, Places, 2000.0, NoLive, 5, Sequences, Owners);
	T.AssertEquals(4, Cursor, "the cursor moves to the newest sequence of the log");
	T.AssertEquals(1, Sequences.Num(), "death 1 was seen, death 2 is an ally of the Cemetery, death 3 is outside the zone: only death 4 rises");
	if (Sequences.Num() == 1)
	{
		T.AssertEquals(4, Sequences[0], "the enemy that died in the zone rises");
		T.AssertEquals(1, Owners[0], "the Skeleton belongs to the Cemetery's owner");
	}
}

// The cap holds across one call and counts the Skeletons already alive; a death over the cap is lost (the cursor still passes it).
void Test_CemeteryPickStopsAtTheCapOfLiveSkeletons(FUnitTest& T)
{
	TArray<int> Slots;
	Slots.Add(1);
	TArray<FVector2D> Places;
	Places.Add(FVector2D(0.0, 0.0));
	TArray<int> Live;
	Live.Add(1);
	TArray<FHOLUnitDeathRecord> Deaths;
	Deaths.Add(CemeteryDeath(1, 0, 100.0));
	Deaths.Add(CemeteryDeath(2, 0, 200.0));
	Deaths.Add(CemeteryDeath(3, 0, 300.0));
	TArray<int> Sequences;
	TArray<int> Owners;
	const int Cursor = HOLCursedCemetery::DeathsThatRise(Deaths, 0, Slots, Places, 2000.0, Live, 3, Sequences, Owners);
	T.AssertEquals(3, Cursor, "the cursor passes the deaths over the cap");
	T.AssertEquals(2, Sequences.Num(), "cap 3 with 1 Skeleton alive leaves room for 2: the third death is lost");
	if (Sequences.Num() == 2)
	{
		T.AssertEquals(1, Sequences[0], "the oldest death rises first");
		T.AssertEquals(2, Sequences[1], "then the next one");
	}
	TArray<int> Again;
	TArray<int> AgainOwners;
	HOLCursedCemetery::DeathsThatRise(Deaths, Cursor, Slots, Places, 2000.0, Live, 3, Again, AgainOwners);
	T.AssertEquals(0, Again.Num(), "a second read from the new cursor raises nothing");
}

// Two Cemeteries of two seats: a death in the zone of the seat that is NOT the dead unit's own rises for that seat; the cap is per seat.
void Test_CemeteryPickServesTheSeatWhoseZoneHoldsTheDeath(FUnitTest& T)
{
	TArray<int> Slots;
	Slots.Add(1);
	Slots.Add(2);
	TArray<FVector2D> Places;
	Places.Add(FVector2D(0.0, 0.0));
	Places.Add(FVector2D(10000.0, 0.0));
	TArray<int> Live;
	TArray<FHOLUnitDeathRecord> Deaths;
	Deaths.Add(CemeteryDeath(1, 0, 10100.0));
	Deaths.Add(CemeteryDeath(2, 0, 50.0));
	TArray<int> Sequences;
	TArray<int> Owners;
	HOLCursedCemetery::DeathsThatRise(Deaths, 0, Slots, Places, 2000.0, Live, 5, Sequences, Owners);
	T.AssertEquals(2, Sequences.Num(), "both deaths lie in a zone of a seat that is not the dead unit's");
	if (Sequences.Num() == 2)
	{
		T.AssertEquals(2, Owners[0], "the death at x=10100 rises for the seat whose Cemetery stands at x=10000");
		T.AssertEquals(1, Owners[1], "the death at x=50 rises for the seat whose Cemetery stands at x=0");
	}
}
