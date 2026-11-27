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

// Carved Bones adds flat armor to Skeletons, Putrid Flesh adds a percentage of health to Zombies; neither does anything unresearched.
void Test_LegionTechTier1Stats(FUnitTest& T)
{
	const int Armor = HOLLegionTech::SkeletonArmor(true, 2, 1);
	T.AssertEquals(3, Armor, "Carved Bones: armor 2 -> 3");
	const int Plain = HOLLegionTech::SkeletonArmor(false, 2, 1);
	T.AssertEquals(2, Plain, "not researched: base armor");
	const int Health = HOLLegionTech::ZombieHealth(true, 90, 20);
	T.AssertEquals(108, Health, "Putrid Flesh: 90 health +20 % = 108");
	const int PlainHealth = HOLLegionTech::ZombieHealth(false, 90, 20);
	T.AssertEquals(90, PlainHealth, "not researched: base health");
	const int NoBonus = HOLLegionTech::SkeletonArmor(true, 2, -5);
	T.AssertEquals(2, NoBonus, "a negative bonus never lowers the armor");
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

// Poisoned Blades: damage per tick over the whole ticks of the duration; nothing unresearched or with a null tick.
void Test_LegionTechPoisonDamage(FUnitTest& T)
{
	const int Total = HOLLegionTech::PoisonTotalDamage(true, 3, 5000, 1000);
	T.AssertEquals(15, Total, "5 ticks of 3 = 15");
	const int Partial = HOLLegionTech::PoisonTotalDamage(true, 3, 4500, 1000);
	T.AssertEquals(12, Partial, "4.5 ticks: 4 whole ticks = 12");
	const int Unresearched = HOLLegionTech::PoisonTotalDamage(false, 3, 5000, 1000);
	T.AssertEquals(0, Unresearched, "not researched: no poison");
	const int NoTick = HOLLegionTech::PoisonTotalDamage(true, 3, 5000, 0);
	T.AssertEquals(0, NoTick, "a null tick length: no poison, no division by zero");
}
