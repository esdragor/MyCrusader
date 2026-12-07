// Templar crusade outcome, pure rule (GDD 13.7, D963): TargetTaken decides whether the announced target (a point inside an enemy
// building, D1033) was taken or destroyed. RED FIRST: with the stub (TargetTaken returns false) the success asserts fail.

FHOLAIBuilding MakeOutcomeBuilding(int Owner, FName Type, FVector Where)
{
	FHOLAIBuilding Building;
	Building.OwnerPlayer = Owner;
	Building.TypeName = Type;
	Building.State = EHOLConstructionState::Finished;
	Building.Location = Where;
	return Building;
}

// EFFECT: while another slot's building still holds the target point the crusade is not over.
void Test_TargetNotTakenWhileAnotherBuildingStands(FUnitTest& T)
{
	const FVector Target = FVector(5000.0, 3000.0, 0.0);
	TArray<FHOLAIBuilding> Buildings;
	Buildings.Add(MakeOutcomeBuilding(1, n"MainCentre", Target));
	T.AssertFalse(HOLCrusadeOutcome::TargetTaken(0, Target, Buildings), "the enemy building at the target still stands");
}

// EFFECT: with no building at the target any longer (destroyed) the crusade succeeded.
void Test_TargetTakenWhenDestroyed(FUnitTest& T)
{
	const FVector Target = FVector(5000.0, 3000.0, 0.0);
	TArray<FHOLAIBuilding> Buildings;
	Buildings.Add(MakeOutcomeBuilding(1, n"MainCentre", FVector(-9000.0, 0.0, 0.0)));
	T.AssertTrue(HOLCrusadeOutcome::TargetTaken(0, Target, Buildings), "no building stands at the target any longer: taken");
}

// EFFECT: a building of the crusading slot at the target is taken, even when another enemy building stands elsewhere.
void Test_TargetTakenWhenTheSlotsOwn(FUnitTest& T)
{
	const FVector Target = FVector(5000.0, 3000.0, 0.0);
	TArray<FHOLAIBuilding> Buildings;
	Buildings.Add(MakeOutcomeBuilding(0, n"MainCentre", Target));
	Buildings.Add(MakeOutcomeBuilding(1, n"Barracks", FVector(-9000.0, 0.0, 0.0)));
	T.AssertTrue(HOLCrusadeOutcome::TargetTaken(0, Target, Buildings), "the building at the target is now the slot's own: taken");
}

// EFFECT (chain): the footprint comes from the BuildingTypes row — a point just outside the enemy building is not the target's, so no
// building at that point means destroyed (the same geometry as HOLRpc::CrusadeTargetBuilding).
void Test_TargetTakenOnlyInsideTheFootprint(FUnitTest& T)
{
	FHOLBuildingTypeRow Row;
	T.AssertTrue(HOLBuildingType::FindRow(n"MainCentre", Row), "the data row of the main centre");
	const FVector Centre = FVector(5000.0, 3000.0, 0.0);
	TArray<FHOLAIBuilding> Buildings;
	Buildings.Add(MakeOutcomeBuilding(1, n"MainCentre", Centre));
	const FVector Outside = FVector(Centre.X + Row.Footprint.X * 0.5 + 10.0, Centre.Y, 0.0);
	T.AssertTrue(HOLCrusadeOutcome::TargetTaken(0, Outside, Buildings), "a point just outside the footprint is not held: destroyed");
	const FVector Inside = FVector(Centre.X + Row.Footprint.X * 0.25, Centre.Y, 0.0);
	T.AssertFalse(HOLCrusadeOutcome::TargetTaken(0, Inside, Buildings), "a point inside the footprint is held by the enemy building");
}
