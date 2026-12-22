// Legions L10 faction technologies (HOLLegionTechRules.as). Fixture numbers; the game's values are still to be proposed.

// Each technology sits at its tier, is offered to the Legions only, and only once their tier is reached.
void Test_LegionTechOfferedByTierAndFaction(FUnitTest& T)
{
	const int TierBones = HOLLegionTech::TierOf(EHOLLegionTech::CarvedBones);
	T.AssertEquals(1, TierBones, "Carved Bones is a tier 1 technology");
	const int TierRites = HOLLegionTech::TierOf(EHOLLegionTech::FuneralRites);
	T.AssertEquals(2, TierRites, "Funeral Rites is a tier 2 technology");
	const bool bAtTier = HOLLegionTech::OfferedTo(EHOLLegionTech::PoisonedBlades, true, 2);
	T.AssertTrue(bAtTier, "Legions at tier 2 are offered Poisoned Blades");
	const bool bTooEarly = HOLLegionTech::OfferedTo(EHOLLegionTech::PoisonedBlades, true, 1);
	T.AssertFalse(bTooEarly, "Legions at tier 1 are not offered a tier 2 technology");
	const bool bDawn = HOLLegionTech::OfferedTo(EHOLLegionTech::CarvedBones, false, 3);
	T.AssertFalse(bDawn, "the Dawn is never offered a Legions technology");
}

// Funeral Rites: a raise heals a nearby Skeleton by 10 % of its maximum, capped at the maximum; a dead Skeleton is not healed.
void Test_LegionTechFuneralRitesHeal(FUnitTest& T)
{
	const int Healed = HOLLegionTech::FuneralHeal(true, 20, 60, 10);
	T.AssertEquals(26, Healed, "10 % of 60 = 6: 20 -> 26");
	const int Capped = HOLLegionTech::FuneralHeal(true, 58, 60, 10);
	T.AssertEquals(60, Capped, "never above the maximum");
	const int Dead = HOLLegionTech::FuneralHeal(true, 0, 60, 10);
	T.AssertEquals(0, Dead, "a dead Skeleton stays dead");
	const int Unresearched = HOLLegionTech::FuneralHeal(false, 20, 60, 10);
	T.AssertEquals(20, Unresearched, "not researched: no heal");
}
