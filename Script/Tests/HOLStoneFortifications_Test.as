// ARWEN-1030 (prio:241 + prio:250, Fortifications F7 / F10, D691, D694): the stone buildings of the grid (Stone gate, Stone tower, Reinforced tower).
// PROVISIONAL figures (no GDD value yet), all in Tools\Data\BuildingTypes.csv (regenerated into the .uasset at the integration).

// D691 (2): the Stone gate is a row of the table, tier 1, paid in stone alone, solid (not walkable), stronger than the wooden gate.
void Test_StoneGateIsATableRow(FUnitTest& T)
{
	FHOLBuildingTypeRow Row;
	T.AssertTrue(HOLBuildingType::FindRow(n"StoneGate", Row), "the stone gate is a row of the building type table");
	FHOLBuildingTypeRow Wood;
	T.AssertTrue(HOLBuildingType::FindRow(HOLWallLine::GateTypeName(), Wood), "the wooden gate row is there to compare with");
	T.AssertEquals(1, Row.Age, "the stone gate is a tier 1 building (D691)");
	T.AssertTrue(Row.MaxHealth > Wood.MaxHealth, "a stone gate has more hit points than a palisade gate");
	T.AssertFalse(Row.Walkable, "the stone gate is not a walkable rampart");
	FHOLAITypeFigures Figures;
	T.AssertTrue(HOLAIOrder::ReadAIBuildingFigures(n"StoneGate", Figures), "the AI reads the stone gate as a known building type");
	T.AssertTrue(Figures.CostStone > 0 && Figures.CostWood == 0, "the stone gate is paid in stone alone");
	T.AssertTrue(Figures.BuildTime > 0.f, "the stone gate takes time to build");
}

// D691 (2) and D694 (2): the Stone tower (tier 1) and the Reinforced tower (tier 2) are buildings of their own that garrison and shoot; the reinforced one is the stronger.
void Test_StoneTowersAreTableRows(FUnitTest& T)
{
	FHOLBuildingTypeRow Stone;
	FHOLBuildingTypeRow Reinforced;
	FHOLBuildingTypeRow Wood;
	T.AssertTrue(HOLBuildingType::FindRow(n"StoneTower", Stone), "the stone tower is a row of the building type table");
	T.AssertTrue(HOLBuildingType::FindRow(n"ReinforcedTower", Reinforced), "the reinforced tower is a row of the building type table");
	T.AssertTrue(HOLBuildingType::FindRow(n"TowerWood", Wood), "the wooden tower row is there to compare with");
	T.AssertEquals(1, Stone.Age, "the stone tower is a tier 1 building (D691)");
	T.AssertEquals(2, Reinforced.Age, "the reinforced tower is a tier 2 building (D691)");
	T.AssertTrue(Stone.MaxHealth > Wood.MaxHealth, "a stone tower has more hit points than the wooden watch tower");
	T.AssertTrue(Reinforced.MaxHealth > Stone.MaxHealth, "the reinforced tower has more hit points than the stone tower");
	T.AssertTrue(Stone.GarrisonSlots > 0 && Reinforced.GarrisonSlots >= Stone.GarrisonSlots, "both stone towers garrison, the reinforced one at least as many");
	T.AssertTrue(Stone.BuildingAttack > 0 && Reinforced.BuildingAttack >= Stone.BuildingAttack, "both stone towers shoot (D884 columns), the reinforced one at least as hard");
	T.AssertTrue(Reinforced.BuildingAttackRange >= Stone.BuildingAttackRange, "the reinforced tower reaches at least as far");
	FHOLAITypeFigures Figures;
	T.AssertTrue(HOLAIOrder::ReadAIBuildingFigures(n"StoneTower", Figures) && Figures.CostStone > 0, "the AI reads the stone tower, paid in stone");
	T.AssertTrue(HOLAIOrder::ReadAIBuildingFigures(n"ReinforcedTower", Figures) && Figures.CostStone > 0, "the AI reads the reinforced tower, paid in stone");
}

// D694 (1) vs D892: the Stone gate lets its owner AND its teammates through (default A of Retours\Q-porte-pierre.md, hol.Gate.StoneAllies 1), shut to the rest ;
// the wooden gate stays the owner alone (D892, unchanged). The real passage (navigation) is C++, listed in the report.
void Test_StoneGatePassesOwnerAndTeammates(FUnitTest& T)
{
	const bool bOwner = HOLWallLine::GatePassesUnitOfTeam(n"StoneGate", 0, 0, true);
	const bool bTeammate = HOLWallLine::GatePassesUnitOfTeam(n"StoneGate", 0, 1, true);
	const bool bEnemy = HOLWallLine::GatePassesUnitOfTeam(n"StoneGate", 0, 2, false);
	T.AssertTrue(bOwner, "the stone gate lets its owner's unit through");
	T.AssertTrue(bTeammate, "the stone gate lets a teammate's unit through (D694 (1), default A)");
	T.AssertFalse(bEnemy, "the stone gate stays shut to an enemy");
}

void Test_WoodGateStaysOwnerOnlyForTeammates(FUnitTest& T)
{
	const bool bTeammate = HOLWallLine::GatePassesUnitOfTeam(HOLWallLine::GateTypeName(), 0, 1, true);
	const bool bOwner = HOLWallLine::GatePassesUnitOfTeam(HOLWallLine::GateTypeName(), 0, 0, true);
	T.AssertFalse(bTeammate, "the palisade gate stays owner-only (D892), a teammate is stopped");
	T.AssertTrue(bOwner, "the palisade gate lets its owner through");
	const bool bWall = HOLWallLine::GatePassesUnitOfTeam(n"StoneWall", 0, 1, true);
	T.AssertFalse(bWall, "a wall is not a gate: nobody passes");
}
