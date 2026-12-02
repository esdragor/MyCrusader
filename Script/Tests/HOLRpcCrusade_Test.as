// SAURON-0932a: the pure rule of the script RPC ServerCrusadeCall (Script/Net/HOLRpcPlayer.as). The sender is the owner's slot read by the server (D288), never a number the
// client says; a spectator (no slot) or a slot past the 8 is refused. The cooldown, the glory and the gold are the C++ binding's (HeroesOfLiberty.Crusade.ScriptBinding).
// RED FIRST: with the stub (CrusadeCallRefusal returns 0 for every sender) the refusal asserts fail.

void Test_RpcCrusadeCallQueued(FUnitTest& T)
{
	T.AssertEquals(0, HOLRpc::CrusadeCallRefusal(0), "slot 0 calls its crusade");
	T.AssertEquals(0, HOLRpc::CrusadeCallRefusal(7), "slot 7 calls its crusade (the last slot is in range)");
}

void Test_RpcCrusadeCallRefused(FUnitTest& T)
{
	T.AssertEquals(1, HOLRpc::CrusadeCallRefusal(-1), "a spectator (no slot) cannot call a crusade");
	T.AssertEquals(1, HOLRpc::CrusadeCallRefusal(8), "a sender past the 8 slots is refused");
}

// SAURON-0932b: only the Templars call a crusade; every other faction is refused with 2 (RED with the stub: it refuses nobody).
void Test_RpcCrusadeCallTemplarsOnly(FUnitTest& T)
{
	const int Templars = int(EHOLFaction::Templars);
	T.AssertEquals(0, HOLRpc::CrusadeCallFactionRefusal(Templars), "a Templar seat calls its crusade");
	for (int Faction = 0; Faction <= Templars; Faction++)
	{
		if (Faction == Templars)
			continue;
		T.AssertEquals(2, HOLRpc::CrusadeCallFactionRefusal(Faction), f"faction {Faction} is not a Templar seat: refused");
	}
}

// ARWEN-2230 (D1033): the SERVER refuses a crusade target that is not inside an enemy building (ground, a teammate's building, the sender's own, a neutral's). RED with the stub: it refuses nobody.
// The footprint is the BuildingTypes row's (read by the code under test), the stances are the diplomacy's own values.
void Test_RpcCrusadeTargetMustBeAnEnemyBuilding(FUnitTest& T)
{
	FHOLBuildingTypeRow Row;
	T.AssertTrue(HOLBuildingType::FindRow(n"MainCentre", Row), "the data row of the main centre");
	TArray<FHOLAIBuilding> Buildings;
	for (int Owner = 0; Owner < 4; Owner++)
	{
		FHOLAIBuilding Building;
		Building.OwnerPlayer = Owner;
		Building.TypeName = n"MainCentre";
		Building.State = EHOLConstructionState::Finished;
		Building.Location = FVector(5000.0 * Owner, 3000.0, 0.0);
		Buildings.Add(Building);
	}
	// Slot 0 is the sender: 1 is an enemy, 2 a teammate (Ally), 3 a neutral.
	TArray<int> Stances;
	Stances.Add(HOLDiplomacyRead::GetStanceAlly());
	Stances.Add(HOLDiplomacyRead::GetStanceEnemy());
	Stances.Add(HOLDiplomacyRead::GetStanceAlly());
	Stances.Add(HOLDiplomacyRead::GetStanceNeutral());

	const double Inside = Row.Footprint.X * 0.25;
	T.AssertEquals(0, HOLRpc::CrusadeTargetRefusal(true, FVector(5000.0 + Inside, 3000.0, 0.0), 0, Buildings, Stances), "a target inside an enemy building is accepted");
	T.AssertEquals(3, HOLRpc::CrusadeTargetRefusal(true, FVector(5000.0, -9000.0, 0.0), 0, Buildings, Stances), "a target on the bare ground is refused");
	T.AssertEquals(3, HOLRpc::CrusadeTargetRefusal(true, FVector(10000.0 + Inside, 3000.0, 0.0), 0, Buildings, Stances), "a target on a TEAMMATE's building is refused");
	T.AssertEquals(3, HOLRpc::CrusadeTargetRefusal(true, FVector(Inside, 3000.0, 0.0), 0, Buildings, Stances), "a target on the sender's own building is refused");
	T.AssertEquals(3, HOLRpc::CrusadeTargetRefusal(true, FVector(15000.0 + Inside, 3000.0, 0.0), 0, Buildings, Stances), "a target on a neutral's building is refused");
	T.AssertEquals(0, HOLRpc::CrusadeTargetRefusal(false, FVector(0.0, 0.0, 0.0), 0, Buildings, Stances), "the call without a target is not judged");
}

// The value of a successful main crusade (D91) is the one the board's rule gives back (not a copy of 500), never at the call (D963); the call's cooldown is positive.
void Test_RpcCrusadeCallValuesFeedTheRule(FUnitTest& T)
{
	const FHOLGloryGain Gain = HOLCrusadeBonuses::MainCallSuccess(0, 1, HOLCrusadeBonuses::MaxGloryRanksPerContingent, HOLRpc::CrusadeMainCallGold());
	T.AssertEquals(HOLRpc::CrusadeMainCallGold(), Gain.Gold, "a successful main crusade gives the gold of the value");
	T.AssertTrue(HOLRpc::CrusadeMainCooldownSeconds() > 0, "the main cooldown runs a positive number of seconds");
}
