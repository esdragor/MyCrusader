// Legions L9 Blood Altar (HOLBloodAltarRules.as): corpses last longer inside a standing Altar's radius, no stacking.
// Fixture numbers; the game's values (radius, percentage) are still to be proposed (Retours/Q-legions-l9-valeurs.md).

// A corpse inside the radius lasts +50 % (30 s -> 45 s); one outside keeps the base; the edge counts as inside.
void Test_AltarCorpseInsideRadiusLastsLonger(FUnitTest& T)
{
	TArray<FVector2D> Altars;
	Altars.Add(FVector2D(1000.0, 0.0));
	const int Inside = HOLBloodAltar::CorpseLifetimeMs(Altars, FVector2D(1000.0, 2000.0), 30000, 50, 3000.0);
	T.AssertEquals(45000, Inside, "inside the radius: +50 %");
	const int Edge = HOLBloodAltar::CorpseLifetimeMs(Altars, FVector2D(4000.0, 0.0), 30000, 50, 3000.0);
	T.AssertEquals(45000, Edge, "exactly on the radius counts as inside");
	const int Outside = HOLBloodAltar::CorpseLifetimeMs(Altars, FVector2D(4001.0, 0.0), 30000, 50, 3000.0);
	T.AssertEquals(30000, Outside, "just outside the radius: base lifetime");
}

// No Altar standing: the base lifetime everywhere.
void Test_AltarNoneStandingChangesNothing(FUnitTest& T)
{
	TArray<FVector2D> Altars;
	const int Ms = HOLBloodAltar::CorpseLifetimeMs(Altars, FVector2D(0.0, 0.0), 30000, 50, 3000.0);
	T.AssertEquals(30000, Ms, "no Altar: base lifetime");
}

// Two Altars covering the same corpse do not stack: +50 % once (LQ-14 reading, to confirm).
void Test_AltarTwoNearDoNotStack(FUnitTest& T)
{
	TArray<FVector2D> Altars;
	Altars.Add(FVector2D(0.0, 0.0));
	Altars.Add(FVector2D(500.0, 0.0));
	const int Ms = HOLBloodAltar::CorpseLifetimeMs(Altars, FVector2D(250.0, 0.0), 30000, 50, 3000.0);
	T.AssertEquals(45000, Ms, "two Altars near: still +50 % once");
}

// The Altar that covers the corpse falls: the effect there ends; a far Altar never covered it.
void Test_AltarDestroyedEndsEffectAroundIt(FUnitTest& T)
{
	TArray<FVector2D> Altars;
	Altars.Add(FVector2D(0.0, 0.0));
	Altars.Add(FVector2D(20000.0, 0.0));
	const FVector2D Corpse = FVector2D(500.0, 0.0);
	const int Before = HOLBloodAltar::CorpseLifetimeMs(Altars, Corpse, 30000, 50, 3000.0);
	T.AssertEquals(45000, Before, "the near Altar stands: +50 %");
	Altars.RemoveAt(0);
	const int After = HOLBloodAltar::CorpseLifetimeMs(Altars, Corpse, 30000, 50, 3000.0);
	T.AssertEquals(30000, After, "the near Altar fell, the far one does not reach: base lifetime");
	Altars.Add(FVector2D(1000.0, 0.0));
	const int Rebuilt = HOLBloodAltar::CorpseLifetimeMs(Altars, Corpse, 30000, 50, 3000.0);
	T.AssertEquals(45000, Rebuilt, "a new Altar near the corpse: the effect is back");
}
