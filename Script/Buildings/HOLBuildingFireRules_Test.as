// Building fire (HOLBuildingFireRules.as, D884): a finished tower with an attack shoots the nearest foe in reach, even empty, once
// per interval. The figures are read from the REAL building type table (TowerWood row), the effects (who shoots, who is hit, how many
// shots in 10 s) are computed by the rules under test, never typed here.

FHOLBuildingTypeRow BfrTowerRow(FUnitTest& T)
{
	FHOLBuildingTypeRow Row;
	T.AssertTrue(HOLBuildingType::FindRow(n"TowerWood", Row), "TowerWood is a row of the building type table");
	return Row;
}

void Test_TowerFiresWhenFinishedEvenEmpty(FUnitTest& T)
{
	const FHOLBuildingTypeRow Row = BfrTowerRow(T);
	T.AssertTrue(HOLBuildingFire::CanFire(Row, EHOLConstructionState::Finished, 0), "D884: a finished empty Wood tower shoots");
	T.AssertTrue(HOLBuildingFire::CanFire(Row, EHOLConstructionState::Finished, 3), "a finished garrisoned Wood tower shoots");
	T.AssertFalse(HOLBuildingFire::CanFire(Row, EHOLConstructionState::UnderConstruction, 3), "a tower under construction does not shoot");
}

void Test_BuildingWithoutAttackNeverFires(FUnitTest& T)
{
	FHOLBuildingTypeRow House;
	T.AssertTrue(HOLBuildingType::FindRow(n"House", House), "House is a row of the building type table");
	T.AssertFalse(HOLBuildingFire::CanFire(House, EHOLConstructionState::Finished, 2), "a House (no attack) shoots nothing, occupied or not");
}

void Test_TargetIsTheNearestFoeInReach(FUnitTest& T)
{
	const FHOLBuildingTypeRow Row = BfrTowerRow(T);
	const FVector Tower(0.f, 0.f, 0.f);
	TArray<FVector> Foes;
	Foes.Add(FVector(Row.BuildingAttackRange + 500.f, 0.f, 0.f));   // 0: out of reach
	Foes.Add(FVector(0.f, Row.BuildingAttackRange - 200.f, 0.f));   // 1: in reach, far
	Foes.Add(FVector(Row.BuildingAttackRange * 0.5f, 0.f, 900.f));  // 2: in reach, nearest (Z ignored)
	T.AssertEquals(2, HOLBuildingFire::NearestTargetIndex(Tower, Foes, Row.BuildingAttackRange), "the nearest foe in reach is picked");
	TArray<FVector> Far;
	Far.Add(FVector(Row.BuildingAttackRange + 1.f, 0.f, 0.f));
	T.AssertEquals(-1, HOLBuildingFire::NearestTargetIndex(Tower, Far, Row.BuildingAttackRange), "nobody in reach: no target");
}

void Test_CadenceFollowsTheRowInterval(FUnitTest& T)
{
	const FHOLBuildingTypeRow Row = BfrTowerRow(T);
	const float Step = 0.1f;
	float Cooldown = 0.f;
	int Shots = 0;
	for (int Index = 0; Index < 100; Index++)
	{
		if (HOLBuildingFire::StepCooldown(Cooldown, Step, Row.BuildingAttackInterval))
			Shots++;
	}
	// 10 s of steps: the first shot leaves at once (cooldown 0), then one per interval.
	const int Expected = 1 + int(Math::FloorToFloat((10.f - Step) / Row.BuildingAttackInterval));
	T.AssertTrue(Math::Abs(Shots - Expected) <= 1, f"10 s of steps give a shot per row interval ({Shots} vs {Expected})");
	T.AssertTrue(Shots >= 5 && Shots <= 8, "about 6 shots in 10 s at 1.625 s");
}
