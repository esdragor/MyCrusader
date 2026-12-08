// GALADRIEL-1155 (File prio:60, D1008, GDD 13.3): the Necromancers' Tower is a PAID research at the Necropolis (45 s) that opens only after the FREE choice at the
// Forum (45 s, tier 2 option 1 = Tour des necromanciers), which shuts the Damned Pit (tier 2 option 0). The rule is HOLSpecBuildingUnlock::CanResearch (the lane
// of a technology), the twin of CanBuild (the lane of a building): the same Chosen[tier] read, the same faction check, so the Pit and the Tower exclude each other.

FHOLSpecializationView TowerLaneView(int Tier2Option)
{
	FHOLSpecializationView View;
	View.Chosen.Add(-1);
	View.Chosen.Add(-1);
	View.Chosen.Add(Tier2Option);
	return View;
}

// Nothing chosen at tier 2: the Tower cannot be researched yet (the Forum choice comes first).
void Test_SpecResearchLaneTowerNeedsTheChoice(FUnitTest& T)
{
	T.AssertFalse(HOLSpecBuildingUnlock::CanResearch(n"NecroTower", TowerLaneView(-1), EHOLFaction::BlackLegions), "no tier 2 choice: the Tower is not researchable");
	FHOLSpecializationView Empty;
	T.AssertFalse(HOLSpecBuildingUnlock::CanResearch(n"NecroTower", Empty, EHOLFaction::BlackLegions), "no specialization read at all: the Tower is not researchable");
}

// Option 1 (Tour des necromanciers) chosen: the Tower opens and the Damned Pit is shut; option 0 (Fosse des damnes): the Pit opens and the Tower is shut.
void Test_SpecResearchLaneTowerAndPitExcludeEachOther(FUnitTest& T)
{
	const FHOLSpecializationView Tower = TowerLaneView(HOLSpecBuildingUnlock::NecroTowerOption);
	T.AssertTrue(HOLSpecBuildingUnlock::CanResearch(n"NecroTower", Tower, EHOLFaction::BlackLegions), "tier 2 option 1: the Tower is researchable");
	T.AssertFalse(HOLSpecBuildingUnlock::CanBuild(n"DamnedPit", Tower, EHOLFaction::BlackLegions), "tier 2 option 1: the Damned Pit is shut");
	const FHOLSpecializationView Pit = TowerLaneView(HOLSpecBuildingUnlock::DamnedPitOption);
	T.AssertTrue(HOLSpecBuildingUnlock::CanBuild(n"DamnedPit", Pit, EHOLFaction::BlackLegions), "tier 2 option 0: the Damned Pit opens");
	T.AssertFalse(HOLSpecBuildingUnlock::CanResearch(n"NecroTower", Pit, EHOLFaction::BlackLegions), "tier 2 option 0: the Tower is shut");
}

// Another faction's seat never researches it, and a technology that is not a lane technology is never filtered by the lane.
void Test_SpecResearchLaneOnlyTheLegionsTower(FUnitTest& T)
{
	T.AssertFalse(HOLSpecBuildingUnlock::CanResearch(n"NecroTower", TowerLaneView(HOLSpecBuildingUnlock::NecroTowerOption), EHOLFaction::DawnOrder), "a Dawn seat never researches the Tower");
	T.AssertTrue(HOLSpecBuildingUnlock::CanResearch(n"PloughI", TowerLaneView(-1), EHOLFaction::DawnOrder), "a technology that is not a lane technology goes through");
	T.AssertTrue(HOLSpecBuildingUnlock::IsGridResearchOpen(n"NecroTower", HOLSpecBuildingUnlock::NecroTowerOption), "grid: the Tower cell is open with option 1");
	T.AssertFalse(HOLSpecBuildingUnlock::IsGridResearchOpen(n"NecroTower", -1), "grid: the Tower cell is greyed with no choice");
	T.AssertFalse(HOLSpecBuildingUnlock::IsGridResearchOpen(n"NecroTower", HOLSpecBuildingUnlock::DamnedPitOption), "grid: the Tower cell is greyed with the Pit");
	T.AssertTrue(HOLSpecBuildingUnlock::IsGridResearchOpen(n"PloughI", -1), "grid: another technology is never greyed by the lane");
}
