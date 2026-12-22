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

// ---- prio:21 end of the crusade: success = hero XP + normal cooldown; failure = Disillusion + LONG cooldown (GDD 13.7, D88 / D138) ----

// EFFECT: the server tick tells a success (paid this very tick) from a failure (the crusade ended and nobody paid it: the delay of 300 s).
void Test_ClassifyEndTellsSuccessFromFailure(FUnitTest& T)
{
	const int Won = HOLCrusadeOutcome::ClassifyEnd(true, false, true);
	T.AssertEquals(HOLCrusadeOutcome::EndSuccess, Won, "a crusade paid this tick is a success");
	const int Lost = HOLCrusadeOutcome::ClassifyEnd(true, false, false);
	T.AssertEquals(HOLCrusadeOutcome::EndFailure, Lost, "a crusade that ended without payment is a failure (the delay is over)");
}

// EFFECT: nothing ends while the crusade runs, nor for a slot that never crusaded.
void Test_ClassifyEndNoneWhileCrusadingOrIdle(FUnitTest& T)
{
	const int Running = HOLCrusadeOutcome::ClassifyEnd(true, true, false);
	T.AssertEquals(HOLCrusadeOutcome::EndNone, Running, "the crusade still runs: no end");
	const int Idle = HOLCrusadeOutcome::ClassifyEnd(false, false, false);
	T.AssertEquals(HOLCrusadeOutcome::EndNone, Idle, "a slot that never crusaded has no end");
}

// EFFECT (chain: the normal cooldown is the RPC's own value): failure = Disillusion and a cooldown LONGER than the normal one, no XP.
void Test_FailureGivesDisillusionAndLongCooldown(FUnitTest& T)
{
	const int Normal = HOLRpc::CrusadeMainCooldownSeconds();
	const FHOLCrusadeEnd Lost = HOLCrusadeOutcome::ResolveEnd(false, Normal);
	T.AssertTrue(Lost.bDisillusion, "failure applies Disillusion (a morale malus)");
	T.AssertTrue(Lost.DisillusionSeconds > 0, "Disillusion lasts some seconds");
	T.AssertTrue(Lost.CooldownSeconds > Normal, "failure: the cooldown is LONGER than the normal one");
	T.AssertEquals(0, Lost.HeroXP, "failure: no XP to the hero");
}

// EFFECT: success = moderate XP to the hero and the normal cooldown, no Disillusion.
void Test_SuccessGivesHeroXpAndNormalCooldown(FUnitTest& T)
{
	const int Normal = HOLRpc::CrusadeMainCooldownSeconds();
	const FHOLCrusadeEnd Won = HOLCrusadeOutcome::ResolveEnd(true, Normal);
	T.AssertFalse(Won.bDisillusion, "no Disillusion after a success");
	T.AssertEquals(0, Won.DisillusionSeconds, "no Disillusion duration after a success");
	T.AssertEquals(Normal, Won.CooldownSeconds, "success: the normal cooldown");
	T.AssertTrue(Won.HeroXP > 0, "success: XP to the hero (a feat of arms, D05)");
	const int Duel = 150;
	T.AssertTrue(Won.HeroXP < Duel * 10, "the XP is moderate, not a level");
}

// ---- FARAMIR-1530 (prio:21): the two C++ doors the end of a crusade goes through (hero XP, the C++ main cooldown), in a test world ----

// EFFECT: a success gives the hero the XP the rule decided, in his true sheet (UHOLHeroSubsystem::AwardCrusadeXP).
void Test_SuccessDoorGivesTheHeroXp(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "the test world");
	if (TestWorld == nullptr)
		return;
	{
		FAngelscriptGameThreadScopeWorldContext Scope(HOLTestWorld::GetWorldObject(TestWorld));
		HOLTestWorld::SpawnGameState(TestWorld, 0, 0);
		const int HeroUnit = HOLTestWorld::SpawnTestHero(TestWorld, 0, FVector(1000.0, 1000.0, 0.0));
		T.AssertTrue(HeroUnit > 0, "the living hero of slot 0");
		const int Before = HOLHero::GetHeroXP(0);
		const FHOLCrusadeEnd Won = HOLCrusadeOutcome::ResolveEnd(true, HOLRpc::CrusadeMainCooldownSeconds());
		HOLCrusadeOutcome::ApplyDoors(0, Won);
		const int After = HOLHero::GetHeroXP(0);
		T.AssertTrue(Won.HeroXP > 0, "the rule gives XP on a success");
		T.AssertEquals(Before + Won.HeroXP, After, "the hero's XP went up by the rule's amount");
	}
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// EFFECT (D1070, 2026-12-18): a crusade success gives the hero 225 XP, read back from his true sheet through the door (no value recopied from the cvar).
void Test_SuccessDoorGivesTwoHundredTwentyFiveXp(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "the test world");
	if (TestWorld == nullptr)
		return;
	{
		FAngelscriptGameThreadScopeWorldContext Scope(HOLTestWorld::GetWorldObject(TestWorld));
		HOLTestWorld::SpawnGameState(TestWorld, 0, 0);
		const int HeroUnit = HOLTestWorld::SpawnTestHero(TestWorld, 0, FVector(1000.0, 1000.0, 0.0));
		T.AssertTrue(HeroUnit > 0, "the living hero of slot 0");
		const int Before = HOLHero::GetHeroXP(0);
		const FHOLCrusadeEnd Won = HOLCrusadeOutcome::ResolveEnd(true, HOLRpc::CrusadeMainCooldownSeconds());
		HOLCrusadeOutcome::ApplyDoors(0, Won);
		const int After = HOLHero::GetHeroXP(0);
		T.AssertEquals(225, After - Before, "a crusade success gives the hero 225 XP (D1070)");
	}
	HOLTestWorld::DestroyTestWorld(TestWorld);
}

// EFFECT: a failure writes the LONG cooldown into the C++ gate of the main call (UHOLCrusadeSubsystem::StartMainCooldownForSlot), longer than the normal 300 s.
void Test_FailureDoorWritesTheLongCooldownInC(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "the test world");
	if (TestWorld == nullptr)
		return;
	{
		FAngelscriptGameThreadScopeWorldContext Scope(HOLTestWorld::GetWorldObject(TestWorld));
		UHOLCrusadeSubsystem Crusade = UHOLCrusadeSubsystem::Get();
		T.AssertTrue(Crusade != nullptr, "the crusade subsystem of the test world");
		if (Crusade != nullptr)
		{
			const int Normal = HOLRpc::CrusadeMainCooldownSeconds();
			const FHOLCrusadeEnd Lost = HOLCrusadeOutcome::ResolveEnd(false, Normal);
			T.AssertEquals(0, Crusade.GetMainCooldownSecondsForSlot(0), "no cooldown before the failure");
			HOLCrusadeOutcome::ApplyDoors(0, Lost);
			const int Left = Crusade.GetMainCooldownSecondsForSlot(0);
			T.AssertEquals(Lost.CooldownSeconds, Left, "the C++ gate now holds the rule's long cooldown");
			T.AssertTrue(Left > Normal, "the C++ cooldown is longer than the normal one");
		}
	}
	HOLTestWorld::DestroyTestWorld(TestWorld);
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

FHOLAIForum MakeOutcomeForum(int Slot, bool bDown, FVector Where)
{
	FHOLAIForum Forum;
	Forum.Slot = Slot;
	Forum.Lives = 1;
	Forum.bDown = bDown;
	Forum.bRuin = bDown;
	Forum.bHasLocation = true;
	Forum.Location = Where;
	return Forum;
}

// BUG-CROISADE-1520 (RECETTE-1500, crusade_outcome): the fallen forum stays in the world as a "Finished" building of its owner (ruin, then
// rebuilding), so it must not hold the target: the crusade that destroyed it is paid. EFFECT: TargetTaken over the standing buildings.
void Test_FallenForumDoesNotHoldTheTarget(FUnitTest& T)
{
	const FVector Target = FVector(5000.0, 3000.0, 0.0);
	TArray<FHOLAIBuilding> Buildings;
	Buildings.Add(MakeOutcomeBuilding(1, n"MainCentre", Target));
	TArray<FHOLAIForum> Forums;
	Forums.Add(MakeOutcomeForum(1, true, Target));
	T.AssertTrue(HOLCrusadeOutcome::TargetTaken(0, Target, HOLCrusadeOutcome::StandingBuildings(Buildings, Forums)),
		"the forum of slot 1 is down (ruin): it no longer holds the target, the crusade is taken");
}

// EFFECT: a STANDING forum still holds its target, and a fallen forum elsewhere changes nothing for it.
void Test_StandingForumStillHoldsTheTarget(FUnitTest& T)
{
	const FVector Target = FVector(5000.0, 3000.0, 0.0);
	const FVector Elsewhere = FVector(-9000.0, 0.0, 0.0);
	TArray<FHOLAIBuilding> Buildings;
	Buildings.Add(MakeOutcomeBuilding(1, n"MainCentre", Target));
	Buildings.Add(MakeOutcomeBuilding(2, n"MainCentre", Elsewhere));
	TArray<FHOLAIForum> Forums;
	Forums.Add(MakeOutcomeForum(1, false, Target));
	Forums.Add(MakeOutcomeForum(2, true, Elsewhere));
	const TArray<FHOLAIBuilding> Standing = HOLCrusadeOutcome::StandingBuildings(Buildings, Forums);
	T.AssertEquals(1, Standing.Num(),"only the fallen forum of slot 2 is dropped");
	T.AssertFalse(HOLCrusadeOutcome::TargetTaken(0, Target, Standing), "the standing forum of slot 1 still holds the target");
}

// ---- ARWEN-2350b: ApplyEnd (the end of a crusade, prio:21) had no test ----

// RULE: the Disillusion falls around the slot's main centre; a slot with no main centre (bHasCentre false) has no place for it.
void Test_DisillusionPlaceIsTheMainCentreOnlyWhenThereIsOne(FUnitTest& T)
{
	FHOLAISummary Summary;
	Summary.bHasCentre = true;
	Summary.CentreLocation = FVector(1000.0, 2000.0, 0.0);
	FVector Place;
	const bool bWith = HOLCrusadeOutcome::DisillusionPlace(Summary, Place);
	T.AssertTrue(bWith, "a slot with a main centre has a place for the Disillusion");
	T.AssertEquals(1000, int(Place.X), "the place is the centre (X)");
	T.AssertEquals(2000, int(Place.Y), "the place is the centre (Y)");
	Summary.bHasCentre = false;
	const bool bWithout = HOLCrusadeOutcome::DisillusionPlace(Summary, Place);
	T.AssertFalse(bWithout, "a slot with no main centre has no place: no Disillusion at the map origin");
}

// EFFECT (the real chain, ApplyEnd through the game state of the world): a failure writes the end of the long cool-down where the clients read it
// (index 7 of PowerCooldownEndMs), a success writes none (its cool-down is the call's) and pays the hero's XP.
void Test_ApplyEndFailureWritesTheReplicatedLongCooldownAndSuccessDoesNot(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "the test world");
	if (TestWorld == nullptr)
		return;
	{
		FAngelscriptGameThreadScopeWorldContext Scope(HOLTestWorld::GetWorldObject(TestWorld));
		AHOLGameState State = HOLTestWorld::SpawnGameState(TestWorld, 0, 0);
		T.AssertTrue(State != nullptr, "the game state of the test world");
		const int HeroUnit = HOLTestWorld::SpawnTestHero(TestWorld, 0, FVector(1000.0, 1000.0, 0.0));
		T.AssertTrue(HeroUnit > 0, "the living hero of slot 0");
		if (State != nullptr)
		{
			const int Index = HOLRpc::CrusadeCooldownIndex();
			const FHOLCrusadeEnd Lost = HOLCrusadeOutcome::ResolveEnd(false, HOLRpc::CrusadeMainCooldownSeconds());
			const int NowMs = int(Gameplay::GetTimeSeconds() * 1000.0);
			T.AssertEquals(0, State.GetPowerCooldownEndMs(0, Index), "no end written before the crusade ends");
			HOLCrusadeOutcome::ApplyEnd(HOLTestWorld::GetWorldObject(TestWorld), 0, true);
			T.AssertEquals(0, State.GetPowerCooldownEndMs(0, Index), "a success writes no long cool-down");
			const int XpBefore = HOLHero::GetHeroXP(0);
			HOLCrusadeOutcome::ApplyEnd(HOLTestWorld::GetWorldObject(TestWorld), 0, false);
			const int EndMs = State.GetPowerCooldownEndMs(0, Index);
			T.AssertTrue(EndMs >= NowMs + Lost.CooldownSeconds * 1000, "a failure writes the end of the LONG cool-down, read by the clients");
			T.AssertTrue(EndMs < NowMs + Lost.CooldownSeconds * 1000 + 5000, "and counted from now");
			T.AssertEquals(XpBefore, HOLHero::GetHeroXP(0), "a failure gives no XP");
		}
	}
	HOLTestWorld::DestroyTestWorld(TestWorld);
}