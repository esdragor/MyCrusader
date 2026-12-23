// The AI's King falls back into a safe garrison building when its forum has fallen (D365, Regicide; Retours/Q-ia-repli-batiment-sur.md [A REPONDRE]).
// HOLAIForum::KingRefuge reads the summary only: the index (into Summary.Buildings) of the building the King enters, -1 for none. Rule 1 = A (nearest
// safe building), 2 = B (a fortification only), 3 = C (the safe building farthest from the enemy soldiers). GALADRIEL-0805.

FHOLAIBuilding KrfBuilding(FName Type, float X, int Places)
{
	FHOLAIBuilding Building;
	Building.OwnerPlayer = 0;
	Building.TypeName = Type;
	Building.State = EHOLConstructionState::Finished;
	Building.Location = FVector(X, 0.f, 0.f);
	Building.GarrisonSlots = Places;
	Building.Occupants = 0;
	return Building;
}

FHOLAISummary KrfSummary()
{
	FHOLAISummary Summary;
	Summary.bRegicide = true;
	Summary.bHasKing = true;
	Summary.King.Id = 20;
	Summary.King.OwnerSlot = 0;
	Summary.King.Type = n"King";
	Summary.King.Health = 250;
	Summary.King.Location = FVector(0.f, 0.f, 0.f);
	Summary.bHasOwnForum = true;
	Summary.OwnForum.bDown = true;
	Summary.OwnForum.bHasLocation = true;
	Summary.OwnForum.Location = FVector(-500.f, 0.f, 0.f);
	Summary.bHasCentre = true;
	Summary.CentreLocation = FVector(-500.f, 0.f, 0.f);
	return Summary;
}

FHOLAIUnit KrfEnemy(float X)
{
	FHOLAIUnit Enemy;
	Enemy.Id = 900;
	Enemy.OwnerSlot = 1;
	Enemy.Type = n"Archer";
	Enemy.Health = 80;
	Enemy.Location = FVector(X, 0.f, 0.f);
	return Enemy;
}

// A: the nearest safe building takes the King (the nearer Chapel, listed second).
void Test_KingRefugeNearestSafeBuilding(FUnitTest& T)
{
	FHOLAISummary Summary = KrfSummary();
	Summary.Buildings.Add(KrfBuilding(n"Chapel", 6000.f, 5));
	Summary.Buildings.Add(KrfBuilding(n"Chapel", 3000.f, 5));
	T.AssertEquals(HOLAIForum::KingRefuge(0, HOLAIForum::RefugeNearest, Summary, FHOLAIKingData()), 1, "the nearer Chapel (index 1) is the refuge");
}

// Not a refuge: the forum still stands, the rule is off, no Regicide, no King.
void Test_KingRefugeOnlyWhenTheForumHasFallen(FUnitTest& T)
{
	FHOLAISummary Summary = KrfSummary();
	Summary.Buildings.Add(KrfBuilding(n"Chapel", 3000.f, 5));
	T.AssertEquals(HOLAIForum::KingRefuge(0, HOLAIForum::RefugeNearest, Summary, FHOLAIKingData()), 0, "forum down: the Chapel");
	T.AssertEquals(HOLAIForum::KingRefuge(0, HOLAIForum::RefugeOff, Summary, FHOLAIKingData()), -1, "rule off (0): no refuge, the King keeps his post");
	FHOLAISummary Standing = KrfSummary();
	Standing.OwnForum.bDown = false;
	Standing.Buildings.Add(KrfBuilding(n"Chapel", 3000.f, 5));
	T.AssertEquals(HOLAIForum::KingRefuge(0, HOLAIForum::RefugeNearest, Standing, FHOLAIKingData()), -1, "forum standing: no refuge");
	FHOLAISummary NoKing = Summary;
	NoKing.bHasKing = false;
	T.AssertEquals(HOLAIForum::KingRefuge(0, HOLAIForum::RefugeNearest, NoKing, FHOLAIKingData()), -1, "no King: nothing");
	FHOLAISummary NoRegicide = Summary;
	NoRegicide.bRegicide = false;
	T.AssertEquals(HOLAIForum::KingRefuge(0, HOLAIForum::RefugeNearest, NoRegicide, FHOLAIKingData()), -1, "no Regicide: nothing");
}

// A building is not safe when it is under attack, full, unfinished, an ally's, a garrisonless type, or has an enemy soldier near it.
void Test_KingRefugeSkipsUnsafeBuildings(FUnitTest& T)
{
	FHOLAISummary Summary = KrfSummary();
	// 0: nearest but hit 2 s ago (under attack).
	FHOLAIBuilding Hit = KrfBuilding(n"Chapel", 1000.f, 5);
	Hit.SecondsSinceHit = 2.f;
	Summary.Buildings.Add(Hit);
	// 1: full.
	FHOLAIBuilding Full = KrfBuilding(n"Chapel", 1500.f, 5);
	Full.Occupants = 5;
	Summary.Buildings.Add(Full);
	// 2: unfinished.
	FHOLAIBuilding Site = KrfBuilding(n"Chapel", 2000.f, 5);
	Site.State = EHOLConstructionState::UnderConstruction;
	Summary.Buildings.Add(Site);
	// 3: an ally's.
	FHOLAIBuilding Ally = KrfBuilding(n"Chapel", 2500.f, 5);
	Ally.OwnerPlayer = 2;
	Summary.Buildings.Add(Ally);
	// 4: no places (a House).
	Summary.Buildings.Add(KrfBuilding(n"House", 2800.f, 0));
	// 5: calm, but an enemy soldier stands within the danger radius.
	Summary.Buildings.Add(KrfBuilding(n"Chapel", 3000.f, 5));
	Summary.Enemies.Add(KrfEnemy(3500.f));
	// 6: the safe one, farthest of all.
	Summary.Buildings.Add(KrfBuilding(n"Chapel", 9000.f, 5));
	T.AssertEquals(HOLAIForum::KingRefuge(0, HOLAIForum::RefugeNearest, Summary, FHOLAIKingData()), 6, "only the calm, free, finished, own Chapel without enemy near (index 6) is safe");
	// Long after the last hit the building is calm again: the nearest becomes the refuge.
	Summary.Buildings[0].SecondsSinceHit = 60.f;
	T.AssertEquals(HOLAIForum::KingRefuge(0, HOLAIForum::RefugeNearest, Summary, FHOLAIKingData()), 0, "hit long ago (60 s): safe again, and the nearest");
}

// B: a fortification only (here a wooden tower, farther than the Chapel); without one the King stays.
void Test_KingRefugeFortificationOnly(FUnitTest& T)
{
	FHOLAISummary Summary = KrfSummary();
	Summary.Buildings.Add(KrfBuilding(n"Chapel", 2000.f, 5));
	T.AssertEquals(HOLAIForum::KingRefuge(0, HOLAIForum::RefugeFortification, Summary, FHOLAIKingData()), -1, "rule B: a Chapel is no fortification, no refuge");
	Summary.Buildings.Add(KrfBuilding(n"TowerWood", 4000.f, 3));
	T.AssertEquals(HOLAIForum::KingRefuge(0, HOLAIForum::RefugeFortification, Summary, FHOLAIKingData()), 1, "rule B: the tower (index 1), not the nearer Chapel");
}

// C: the safe building farthest from the enemy soldiers (the enemy comes from -X: the far Chapel, not the near one).
void Test_KingRefugeFarthestFromTheEnemy(FUnitTest& T)
{
	FHOLAISummary Summary = KrfSummary();
	Summary.Buildings.Add(KrfBuilding(n"Chapel", 2000.f, 5));
	Summary.Buildings.Add(KrfBuilding(n"Chapel", 9000.f, 5));
	Summary.Enemies.Add(KrfEnemy(-5000.f));
	T.AssertEquals(HOLAIForum::KingRefuge(0, HOLAIForum::RefugeFarthest, Summary, FHOLAIKingData()), 1, "rule C: the Chapel farthest from the enemy (index 1)");
	T.AssertEquals(HOLAIForum::KingRefuge(0, HOLAIForum::RefugeNearest, Summary, FHOLAIKingData()), 0, "rule A on the same summary: the nearest to the King (index 0)");
}

// The order of the brain's step 3c (GALADRIEL-0830, HOLAIBrain.as calls HOLAIForum::KingChoice): the refuge comes BEFORE the post. The King idles
// far from his post, so with the forum standing he is sent to the post; with the forum fallen and a safe Chapel he is sent into the Chapel instead.
FHOLAISummary KrfIdleKingSummary(bool bForumDown)
{
	FHOLAISummary Summary = KrfSummary();
	Summary.OwnForum.bDown = bForumDown;
	Summary.King.Location = FVector(20000.f, 0.f, 0.f);
	Summary.King.bIdle = true;
	return Summary;
}

void Test_KingChoiceRefugeBeforePost(FUnitTest& T)
{
	FHOLAISummary Summary = KrfIdleKingSummary(true);
	Summary.Buildings.Add(KrfBuilding(n"Chapel", 3000.f, 5));
	FHOLAIKingMemory Memory;
	const FHOLAIKingChoice Choice = HOLAIForum::KingChoice(0, HOLAIForum::RefugeNearest, Memory, Summary, FHOLAIKingData(), 100.f);
	T.AssertEquals(Choice.Action, HOLAIForum::KingActionRefuge, "forum fallen, safe Chapel: the order is the refuge, not the post");
	T.AssertEquals(Choice.Building, 0, "the building of the order is the Chapel (index 0)");
}

void Test_KingChoicePostWhenForumStands(FUnitTest& T)
{
	FHOLAISummary Summary = KrfIdleKingSummary(false);
	Summary.Buildings.Add(KrfBuilding(n"Chapel", 3000.f, 5));
	FHOLAIKingMemory Memory;
	const FHOLAIKingChoice Choice = HOLAIForum::KingChoice(0, HOLAIForum::RefugeNearest, Memory, Summary, FHOLAIKingData(), 100.f);
	T.AssertEquals(Choice.Action, HOLAIForum::KingActionMove, "forum standing: the King goes to his post, the Chapel is not used");
	T.AssertEquals(Memory.LastOrder, 100.f, "the post order is remembered (throttle)");
}

void Test_KingChoicePostWhenNoSafeBuilding(FUnitTest& T)
{
	FHOLAISummary Summary = KrfIdleKingSummary(true);
	FHOLAIKingMemory Memory;
	const FHOLAIKingChoice Choice = HOLAIForum::KingChoice(0, HOLAIForum::RefugeNearest, Memory, Summary, FHOLAIKingData(), 100.f);
	T.AssertEquals(Choice.Action, HOLAIForum::KingActionMove, "forum fallen but no safe building: the old post");
	FHOLAIKingMemory Off;
	Summary.Buildings.Add(KrfBuilding(n"Chapel", 3000.f, 5));
	const FHOLAIKingChoice OffChoice = HOLAIForum::KingChoice(0, HOLAIForum::RefugeOff, Off, Summary, FHOLAIKingData(), 100.f);
	T.AssertEquals(OffChoice.Action, HOLAIForum::KingActionMove, "hol.AI.KingRefuge 0: the old post even with a Chapel");
}

// Throttle: a refuge order 0.5 s ago (less than OrderEvery) is not repeated.
void Test_KingChoiceThrottled(FUnitTest& T)
{
	FHOLAISummary Summary = KrfIdleKingSummary(true);
	Summary.Buildings.Add(KrfBuilding(n"Chapel", 3000.f, 5));
	FHOLAIKingMemory Memory;
	Memory.LastOrder = 99.5f;
	const FHOLAIKingChoice Choice = HOLAIForum::KingChoice(0, HOLAIForum::RefugeNearest, Memory, Summary, FHOLAIKingData(), 100.f);
	T.AssertEquals(Choice.Action, HOLAIForum::KingActionNone, "ordered 0.5 s ago: nothing now");
}
