// GLORFINDEL-1123m: the PLAYER's Sacred Light cast with no banner planted (recette 1123a: "RpcPower: cast refused (4)" at 0 cm of the hero, the origin read (0, 0)).
// The origin is the ONE HOLFactionPowerServer::CastOriginOf (also the AI's); the verdict and the Honor written back are computed by the rule chain (Decide).

void Test_PlayerCastsSacredLightAtTheHeroWithoutBanner(FUnitTest& T)
{
	TArray<FVector> Own;
	Own.Add(FVector(13700.0, 200.0, 0.0));
	const FVector Origin = HOLFactionPowerServer::CastOriginOf(FIntPoint(0, 0), Own);
	FHOLFactionResource Full = FactionPowerCastTest::FullGauge();
	const FHOLFactionPowerDecision Decision = HOLFactionPowerCast::Decide(FactionPowerCastTest::Dawn(), 0, Full, 0, 0, int(Origin.X), int(Origin.Y), 13700, 200);
	T.AssertTrue(Decision.bAccepted, "no banner planted, the point at the hero's feet: the player's Sacred Light is accepted");
	TArray<FHOLPowerRow> Rows = HOLDawnPowers::Rows();
	const int Cost = Rows[0].Cost;
	T.AssertEquals(Decision.NewGaugeValue, Full.Value - Cost, "the Honor is spent by the row's cost");
}

void Test_PlayerCastOriginKeepsAPlantedBanner(FUnitTest& T)
{
	TArray<FVector> Own;
	Own.Add(FVector(13700.0, 200.0, 0.0));
	const FVector Origin = HOLFactionPowerServer::CastOriginOf(FIntPoint(500, 700), Own);
	T.AssertTrue(Math::Abs(Origin.X - 500.0) < 1.0 && Math::Abs(Origin.Y - 700.0) < 1.0, "a planted banner is the origin");
}

// GLORFINDEL-1123pd (recette 1123pa, defect a): hero and peasants only (no banner, no soldier: ReadAISummary(Slot).Army is empty), the origin was (0, 0) and the cast
// was refused (4). The origin is now the hero's place. PURE functions (the script test world has no living hero yet: HOLTestWorld::SpawnTestHero is on another branch):
// the C++ reader HOLHero::GetHeroLocation is checked by the main session's run, not here.
void Test_CastOriginIsTheHeroWhenNoBannerNorArmy(FUnitTest& T)
{
	TArray<FVector> NoOwn;
	const FVector Hero = FVector(14900.0, 0.0, 0.0);
	const FVector Origin = HOLFactionPowerServer::CastOriginOf(FIntPoint(0, 0), NoOwn, true, Hero);
	T.AssertTrue(Math::Abs(Origin.X - 14900.0) < 1.0 && Math::Abs(Origin.Y) < 1.0, "no banner, no army: the origin is the hero's place, not (0, 0)");
	FHOLFactionResource Full = FactionPowerCastTest::FullGauge();
	const FHOLFactionPowerDecision Decision = HOLFactionPowerCast::Decide(FactionPowerCastTest::Dawn(), 0, Full, 0, 0, int(Origin.X), int(Origin.Y), 14950, 30);
	T.AssertTrue(Decision.bAccepted, "hero and peasants only: a cast at the hero's feet is accepted");
}

void Test_CastOriginOrderIsBannerThenArmyThenHero(FUnitTest& T)
{
	TArray<FVector> Army;
	Army.Add(FVector(13700.0, 200.0, 0.0));
	TArray<FVector> NoOwn;
	const FVector Hero = FVector(14900.0, 0.0, 0.0);
	const FVector WithBanner = HOLFactionPowerServer::CastOriginOf(FIntPoint(500, 700), Army, true, Hero);
	T.AssertTrue(Math::Abs(WithBanner.X - 500.0) < 1.0 && Math::Abs(WithBanner.Y - 700.0) < 1.0, "a planted banner beats the army and the hero");
	const FVector WithArmy = HOLFactionPowerServer::CastOriginOf(FIntPoint(0, 0), Army, true, Hero);
	T.AssertTrue(Math::Abs(WithArmy.X - 13700.0) < 1.0 && Math::Abs(WithArmy.Y - 200.0) < 1.0, "with no banner, the army's centre beats the hero");
	const FVector Nobody = HOLFactionPowerServer::CastOriginOf(FIntPoint(0, 0), NoOwn, false, Hero);
	T.AssertTrue(Math::Abs(Nobody.X) < 1.0 && Math::Abs(Nobody.Y) < 1.0, "no banner, no army, no hero found: the banner as is (0, 0), the hero's place is not invented");
}

// FARAMIR-1726 (D1012): the 12 m of the Sacred Light are ALWAYS counted from the HERO (no longer the banner nor the army's centre), on the server as in the preview.
// The AI keeps CastOriginOf (D891). The player's origin is HOLFactionPowerServer::PlayerCastOriginOf; the effect is checked through the real TryCastPower chain.
void Test_PlayerCastOriginIsTheHeroNotTheArmyNorTheBanner(FUnitTest& T)
{
	TArray<FVector> Army;
	Army.Add(FVector(4000.0, 1000.0, 0.0));
	const FVector Hero = FVector(1000.0, 1000.0, 0.0);
	const FVector WithArmy = HOLFactionPowerServer::PlayerCastOriginOf(FIntPoint(0, 0), Army, true, Hero);
	T.AssertTrue(Math::Abs(WithArmy.X - 1000.0) < 1.0 && Math::Abs(WithArmy.Y - 1000.0) < 1.0, "hero 5 m from the point, the army's centre 40 m away, no banner: the origin is the hero");
	const FVector WithBanner = HOLFactionPowerServer::PlayerCastOriginOf(FIntPoint(5000, 1000), Army, true, Hero);
	T.AssertTrue(Math::Abs(WithBanner.X - 1000.0) < 1.0 && Math::Abs(WithBanner.Y - 1000.0) < 1.0, "a banner 40 m away does not move the origin: still the hero");
	const FVector NoHero = HOLFactionPowerServer::PlayerCastOriginOf(FIntPoint(500, 700), Army, false, Hero);
	T.AssertTrue(Math::Abs(NoHero.X - 500.0) < 1.0 && Math::Abs(NoHero.Y - 700.0) < 1.0, "no living hero found: the old origin (banner) is kept");
	const FVector AI = HOLFactionPowerServer::CastOriginOf(FIntPoint(0, 0), Army, true, Hero);
	T.AssertTrue(Math::Abs(AI.X - 4000.0) < 1.0, "the AI's origin is unchanged (D891): the army's centre");
}

// The REAL chain (TryCastPower: ReadAISummary, GetHeroLocation, GetHeroBannerLocation, DecideAimed, PutDown, SetFactionResource) in a test world with a living hero.
// A banner planted 15 m BEHIND the hero (PlantBanner refuses beyond 16 m: a banner 40 m away cannot be planted from a test) puts the aimed point, 5 m in front of
// the hero, 20 m from the banner: out of the old 12 m, in range from the hero. The zone is put down at the aimed point and the Honor is paid ONCE.
void Test_TryCastPowerCountsTheRangeFromTheHeroWithABanner(FUnitTest& T)
{
	UHOLTestWorldHandle TestWorld = HOLTestWorld::CreateTestWorld();
	T.AssertTrue(TestWorld != nullptr, "the test world");
	if (TestWorld == nullptr)
		return;
	{
		FAngelscriptGameThreadScopeWorldContext Scope(HOLTestWorld::GetWorldObject(TestWorld));
		AHOLGameState State = HOLTestWorld::SpawnGameState(TestWorld, 0, 0);
		const int HeroUnit = HOLTestWorld::SpawnTestHero(TestWorld, 0, FVector(1000.0, 1000.0, 0.0));
		T.AssertTrue(State != nullptr && HeroUnit > 0, "the game state and the living hero");
		if (State != nullptr && HeroUnit > 0)
		{
			// Level 4 (the banner's level), as the C++ SpawnTestHero test does: XP, then one step's end for the level to reach the hero's sheet.
			T.AssertTrue(HOLTestWorld::SetHeroXP(TestWorld, 0, HOLHero::GetLevelXP(4)), "the hero reaches level 4");
			HOLTestWorld::AdvanceStepsWithEnd(TestWorld, 1);
			T.AssertTrue(HOLHero::PlantHeroBanner(0, FVector(-500.0, 1000.0, 0.0)), "the banner is planted 15 m behind the hero");
			State.SetFactionResource(0, HOLDawnValues::HonorCap());
			const int Cost = HOLDawnPowers::Rows()[0].Cost;
			const bool bCast = HOLFactionPowerServer::TryCastPower(0, 0, FVector(1500.0, 1000.0, 0.0));
			T.AssertTrue(bCast, "the point is 5 m from the hero: the cast is accepted whatever the banner (it was refused out of range, 20 m from the banner)");
			T.AssertEquals(HOLDawnValues::HonorCap() - Cost, State.GetFactionResource(0), "the Honor is paid ONCE (the row's cost)");
		}
	}
	HOLTestWorld::DestroyTestWorld(TestWorld);
}
