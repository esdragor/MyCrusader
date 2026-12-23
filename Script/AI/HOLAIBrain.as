// The AI slots' brain (IA0.4, IA1.5, IA1.6, IA1.7): the C++ base (UHOLAIBrainSubsystem) calls Think for each AI slot every
// hol.AI.ThinkSteps steps, on the server only. Think reads the summary, asks the opening rules (HOLAIOpening.as, pure,
// tested in script) what to build, queue and gather, and sends the orders (UHOLAIOrderLibrary, HOLAIOrder::): the next
// building (the houses before the cap, lumber camp, mill, the camps where a massif is cut, the farm block when the berries
// run low) with one Peasant to build it, a Peasant queued at the centre with
// its rally on the resource that lacks Peasants, and the idle Peasants spread over the resources by their needs
// (HOLAINeeds.as: what the slot wants to spend over the minute, a source used up sending its Peasants on).
// The builders a slot has sent to sites not finished yet (IA1.7): not sent again, so that several sites go up at once.
struct FHOLAIBuilders
{
	TArray<int> Ids;
}

// The military buildings of a slot whose rally was set (IA2.4), and the point it was set to (sent again when the point moves).
struct FHOLAIRallied
{
	TArray<FVector> Buildings;
	FVector Point;
}

// GLORFINDEL-1123g: proof of the Dawn AI's Sacred Light (S4-a). hol.AI.LogPowers 1 writes one line per ThinkPowers (Honor gauge, wounded found, decision); default 0 so a normal
// game is not flooded. hol.AI.HonorSet N (default -1 = off) is a TEST cheat: sets the Dawn AI slot's Honor gauge to N at each ThinkPowers (hol.Cheat.Honor writes the SENDER's slot only,
// so a scenario cannot fill the AI's gauge with it).
const FConsoleVariable CVar_AILogPowers("hol.AI.LogPowers", 0);
const FConsoleVariable CVar_AIHonorSet("hol.AI.HonorSet", -1);

class UHOLAIBrain : UHOLAIBrainSubsystem
{
	// Thoughts this brain ran, all slots together.
	int NumScriptThoughts = 0;

	// The source each slot's centre rally was last set on (the order is sent again only when it changes).
	TMap<int, int> RallySources;

	// The farm block each slot is building (IA1.7: the spots of FindAIFarmBlock), and the builders it has sent to sites.
	TMap<int, FHOLAIFarmPlan> FarmPlans;

	// What each slot's Peasants' flight remembers (IA2.6f).
	TMap<int, FHOLAIFlight> Flights;
	TMap<int, FHOLAIBuilders> SentBuilders;
	// D1106: per slot, the try of its entrance gate (HOLAIRamparts::EntranceShiftOfTry; absent = 0, -1 = given up for good).
	TMap<int, int> EntranceTries;

	// The Peasants each slot has sent to rebuild its fallen forum (IA3.2), and when its King was last ordered (IA3.4).
	TMap<int, FHOLAIForumMemory> Rebuilds;
	TMap<int, FHOLAIKingMemory> Kings;

	// What each slot's relay detachment remembers (R6, RQ3 = B, D589).
	TMap<int, FHOLAIRelayMemory> RelayMemories;

	// What each slot's squad at the volcano's altar remembers (V11, D639, D640).
	TMap<int, FHOLAIAltarMemory> AltarMemories;

	// The talent profile each slot drew at its first thought: main and secondary family (T6, D424).
	TMap<int, FHOLAIProfile> TalentProfiles;

	// The seals and keys each slot has answered already (HOLAITalent::ChooseAdapted: one bit per adversary scouted and family).
	TMap<int, int> TalentAnswered;

	// The duel (D4, D9): the game second each slot first saw a challenge waiting for it (its reaction time runs from there), and the
	// game second of its last challenge sent (it asks again only after DuelAskEvery).
	TMap<int, float> DuelSeen;
	TMap<int, float> DuelAsked;

	// The last "forum attacked" situation written in the journal, per slot (IA4, D579).
	TMap<int, FHOLAIForumLogged> ForumLogged;

	// The slots whose level was written in the journal (once, at the first army thought).
	TMap<int, bool> LevelLogged;

	// What each slot's feint (Normal) and snipes (Hard) remember (IA4, D579).
	TMap<int, FHOLAIFeintMemory> Feints;
	TMap<int, FHOLAISnipeMemory> Snipes;

	// The level each slot plays now, to write its change (Evolving passes from one to the next).
	TMap<int, EHOLAIDifficulty> LevelsNow;

	// The rally each slot's military buildings were last given.
	TMap<int, FHOLAIRallied> Rallied;

	// What each slot's defence remembers (IA2.5: defending or at home, the soldiers just sent back to the assembly point), and the orders
	// it has given (regroup orders, defence orders: the status line shows them).
	TMap<int, FHOLAIDefence> Defences;

	// L4 step 6: when each slot's Damned Warriors last cast their necrotic rage (the summary does not carry the abilities' state).
	TMap<int, FHOLAIRageMemory> RageMemories;

	// FARAMIR-1435a: the game second of each Dawn Knight's last Defi (the summary does not carry the abilities' state).
	TMap<int, FHOLAIRageMemory> KnightChallengeMemories;

	// S4-b: the slot's towers call the units near them when attacked (HOLAIGarrisonCall.as). Each FHOLAIBuilding of the summary carries its SecondsSinceHit, so HOLAIGarrisonCall reads the hit time itself
	// when none is given (threshold hol.AI.GarrisonAttackedSeconds, 5 s); the empty arrays below mean "use the summary".
	void ThinkGarrison(int PlayerIndex, int64 Step, EHOLAIDifficulty Level, const FHOLAISummary& Summary)
	{
		const int Rule = HOLAIGarrison::RuleFromCVar();
		if (Rule == HOLAIGarrison::RuleNone)
			return;
		TArray<float> NoHits;
		const int Issued = HOLAIGarrisonCall::Issue(PlayerIndex, Rule, Level, Summary, NoHits, NoHits);
		if (Issued > 0)
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: {Issued} garrison order(s)");
		// S4-b exit (D696 Q2 A): the towers calm for hol.AI.GarrisonExitCalmSeconds let their occupants out (HOLAIGarrisonExit.as, UngarrisonAll as the AI's slot).
		FHOLAIKingMemory KingRefuge;
		Kings.Find(PlayerIndex, KingRefuge);
		const TArray<int> ToEmpty = HOLAIGarrisonExit::TowersToEmpty(PlayerIndex, Summary, NoHits, HOLAIGarrison::ExitCalmSecondsFromCVar(), KingRefuge.bHasRefuge, KingRefuge.RefugeLocation);
		// L29-3 (GALADRIEL-0935): one line per hypothesis (King missing from the summary, King far from the building, refuge not remembered).
		if (ToEmpty.Num() > 0)
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: garrison exit empties {ToEmpty.Num()} building(s): bHasKing={Summary.bHasKing} King=({Summary.King.Location.X}, {Summary.King.Location.Y}) refuge={KingRefuge.bHasRefuge} at ({KingRefuge.RefugeLocation.X}, {KingRefuge.RefugeLocation.Y})");
		int Emptied = 0;
		for (int Each = 0; Each < ToEmpty.Num(); Each++)
		{
			AHOLBuilding Tower = Summary.Buildings[ToEmpty[Each]].Actor;
			if (Tower != nullptr && HOLAIGarrisonOrder::IssueAIUngarrisonOrder(PlayerIndex, Tower))
				Emptied++;
		}
		if (Emptied > 0)
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: {Emptied} tower(s) emptied");
	}

	// FORTIFICATIONS prio:252 (HOLAIRamparts.as): the slot's shooters near a stone wall segment with an assault close go up on the wall walk (state only,
	// the navigation is prio:251), and come down when the assault is gone.
	void ThinkRamparts(int PlayerIndex, int64 Step, const FHOLAISummary& Summary)
	{
		AHOLGameState State = Cast<AHOLGameState>(Gameplay::GetGameState());
		if (State == nullptr)
		{
			return;
		}
		UHOLUnitSubsystem Units = HOLUnitAbilityRead::GetUnitSubsystemOf(State);
		const int Sent = HOLAIRamparts::Issue(PlayerIndex, Summary, Units);
		if (Sent > 0)
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: {Sent} shooter(s) on the rampart");
		// prio:253 (3): its engines near an enemy wall or gate attack it (HOLAIRamparts::IssueSiege).
		const int Aimed = HOLAIRamparts::IssueSiege(PlayerIndex, Summary);
		if (Aimed > 0)
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: {Aimed} engine(s) sent against an enemy wall or gate");
	}
	// The Damned Warriors of the slot in a melee cast their rage (HOLAIRage.as); the server refuses what the rule got wrong (cooldown, health).
	void ThinkRage(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		FHOLAITypeFigures Figures;
		if (!HOLAIOrder::ReadAIUnitFigures(n"DamnedWarrior", Figures) || Figures.Health <= 0)
		{
			return;
		}
		FHOLAIRageData RageData = HOLAIRage::DefaultData();
		RageData.MaxHealth = Figures.Health;
		FHOLAIRageMemory Memory;
		RageMemories.Find(PlayerIndex, Memory);
		const TArray<int> Casters = HOLAIRage::Casters(Summary, RageData, Memory, Data.GameSeconds);
		if (Casters.Num() > 0 && HOLAIRageOrder::IssueAIRageOrder(PlayerIndex, Casters))
		{
			for (int Each = 0; Each < Casters.Num(); Each++)
			{
				HOLAIRage::Remember(Memory, Casters[Each], Data.GameSeconds);
			}
			RageMemories.Add(PlayerIndex, Memory);
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: necrotic rage cast by {Casters.Num()} Damned Warrior(s)");
		}
	}

	// FARAMIR-1435a (Dawn A7, D923): the Dawn AI's Virtuous Knights launch the Defi by the SAME rule as the player's button (HOLKnightChallenge::CastChallenge:
	// the simulation refuses another type, a dead Knight, another owner, a running cool-down); the plan is HOLAIKnightChallenge::Casters, tested in script.
	void ThinkKnightChallenge(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		AHOLGameState State = Cast<AHOLGameState>(Gameplay::GetGameState());
		if (State == nullptr || State.GetSlotFaction(PlayerIndex) != int(EHOLFaction::DawnOrder))
		{
			return;
		}
		UHOLUnitSubsystem Units = HOLUnitAbilityRead::GetUnitSubsystemOf(State);
		if (Units == nullptr)
		{
			return;
		}
		FHOLAIRageMemory Memory;
		KnightChallengeMemories.Find(PlayerIndex, Memory);
		const TArray<int> Knights = HOLAIKnightChallenge::Casters(Summary, HOLAIKnightChallenge::DefaultData(), Memory, Data.GameSeconds);
		int Launched = 0;
		for (int Each = 0; Each < Knights.Num(); Each++)
		{
			if (HOLKnightChallenge::CastChallenge(Units, Knights[Each], PlayerIndex))
			{
				HOLAIRage::Remember(Memory, Knights[Each], Data.GameSeconds);
				Launched++;
			}
		}
		if (Launched > 0)
		{
			KnightChallengeMemories.Add(PlayerIndex, Memory);
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: Knight challenge launched by {Launched} Virtuous Knight(s)");
		}
	}
	// S4-a (D688, no cheating): the Dawn AI reads its Honor gauge and the book's rows and casts the Sacred Light by the SAME server path as the player's RPC
	// (HOLFactionPowerServer::Cast), on its wounded units in range of its banner (the plan is HOLAIPowerCall::Plan, tested in script).
	void ThinkPowers(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		AHOLGameState State = Cast<AHOLGameState>(Gameplay::GetGameState());
		if (State == nullptr || State.GetSlotFaction(PlayerIndex) != int(EHOLFaction::DawnOrder))
		{
			return;
		}
		if (CVar_AIHonorSet.GetInt() >= 0)
		{
			HOLHonorCheat::Apply(State, PlayerIndex, EHOLFaction::DawnOrder, CVar_AIHonorSet.GetInt());
		}
		const TArray<FHOLPowerRow> Rows = HOLDawnPowers::Rows();
		const int NowMs = int(Gameplay::GetTimeSeconds() * 1000.0);
		TArray<int> CooldownLeft;
		for (int Row = 0; Row < Rows.Num(); Row++)
		{
			CooldownLeft.Add(Math::Max(State.GetPowerCooldownEndMs(PlayerIndex, Row) - NowMs, 0));
		}
		TArray<FVector> Wounded;
		for (int Index = 0; Index < Summary.Army.Num(); Index++)
		{
			FHOLAITypeFigures Figures;
			if (Summary.Army[Index].Health > 0 && HOLAIOrder::ReadAIUnitFigures(Summary.Army[Index].Type, Figures) && Figures.Health > 0
				&& Summary.Army[Index].Health * 100 < Figures.Health * HOLAIPowerCall::WoundedPercent())
			{
				Wounded.Add(Summary.Army[Index].Location);
			}
		}
		TArray<FVector> ArmyPoints;
		for (int Each = 0; Each < Summary.Army.Num(); Each++)
		{
			if (Summary.Army[Each].Health > 0)
			{
				ArmyPoints.Add(Summary.Army[Each].Location);
			}
		}
			// GLORFINDEL-1123pb (D891): the AI wants a banner before it casts. The decision is HOLAIPowerCall::PlanBanner; the order is HOLHero::PlantHeroBanner (server only,
			// UHOLHeroSubsystem::PlantBanner: the player's own refusals). The cast origin below is read AFTER the plant, so a planted banner is the origin at once;
			// the army-centre origin stays the fallback when planting is refused.
		// GLORFINDEL-1123pd: the hero is NOT in Summary.Army (HOLAISummary leaves him out), so his place is read where he stands (HOLFactionPowerServer::HeroPlaceOf, the player's reader too).
		FVector HeroPlace = FVector(0.0, 0.0, 0.0);
		const bool bHeroKnown = HOLFactionPowerServer::HeroPlaceOf(PlayerIndex, HeroPlace);
		const int BannerCooldownMs = int(double(Math::Max(0, HOLHero::GetHeroAbilityReadyStep(PlayerIndex, EHOLHeroAbility::Banner) - HOLHero::GetServerStep())) * 1000.0
			/ double(Math::Max(1, HOLHero::GetSimulationRateHz())));
		const bool bHeroCanPlant = HOLHeroAbilityRead::CanCast(EHOLHeroAbility::Banner, HOLHero::GetHeroLevel(PlayerIndex), HOLHero::GetHeroState(PlayerIndex) == EHOLHeroState::Alive, BannerCooldownMs);
		const FHOLAIBannerOrder BannerOrder = HOLAIPowerCall::PlanBannerOf(Wounded, bHeroKnown, HeroPlace, bHeroCanPlant, HOLHero::GetHeroBannerEndStep(PlayerIndex) > HOLHero::GetServerStep());
			if (BannerOrder.bPlant)
			{
				const bool bPlanted = HOLHero::PlantHeroBanner(PlayerIndex, BannerOrder.Point);
				if (CVar_AILogPowers.GetInt() != 0)
				{
					FString PlantedText = "refused";
					if (bPlanted)
					{
						PlantedText = "planted";
					}
					Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: banner at ({int(BannerOrder.Point.X)}, {int(BannerOrder.Point.Y)}) {PlantedText}");
				}
			}
		const FVector CastOrigin = HOLFactionPowerServer::CastOriginOf(HOLHero::GetHeroBannerLocation(PlayerIndex), ArmyPoints, bHeroKnown, HeroPlace);
		const FIntPoint Banner = FIntPoint(int(CastOrigin.X), int(CastOrigin.Y));
		const int Level = int(HOLAILives::Played(Summary.Level, Data.GameSeconds, HOLAIArmy::DefaultData().Lives));
		const FHOLAIPowerOrder Order = HOLAIPowerCall::Plan(Rows, CooldownLeft, State.GetFactionResource(PlayerIndex), Summary.Tier, Level, HOLAIPowerCall::DefaultData(),
			Wounded, FVector(double(Banner.X), double(Banner.Y), 0.0), int64(HOLDawnPowers::SacredLightRangeCm()));
		if (CVar_AILogPowers.GetInt() != 0)
		{
			// GLORFINDEL-1123h: what decides the cast: banner, distance banner -> nearest wounded, range, tier, level, cool-down left of row 0.
			double NearestCm = -1.0;
			for (int Each = 0; Each < Wounded.Num(); Each++)
			{
				const double DX = Wounded[Each].X - double(Banner.X);
				const double DY = Wounded[Each].Y - double(Banner.Y);
				const double Distance = Math::Sqrt(DX * DX + DY * DY);
				if (NearestCm < 0.0 || Distance < NearestCm)
				{
					NearestCm = Distance;
				}
			}
			const int Cooling = CooldownLeft.Num() > 0 ? CooldownLeft[0] : -1;
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: powers think, Honor {State.GetFactionResource(PlayerIndex)}, wounded {Wounded.Num()} of {Summary.Army.Num()}, decision cast={Order.bCast} row {Order.PowerIndex}, banner ({Banner.X}, {Banner.Y}), nearest wounded {NearestCm} cm, range {HOLDawnPowers::SacredLightRangeCm()} cm, tier {Summary.Tier}, level {Level}, cooldown left {Cooling} ms");
		}
		if (Order.bCast && HOLFactionPowerServer::TryCastPowerFrom(PlayerIndex, Order.PowerIndex, Order.Point, Banner))
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: Sacred Light cast on {Wounded.Num()} wounded unit(s)");
		}
	}

	TMap<int, int> RegroupCounts;
	TMap<int, int> DefenceCounts;

	// The attack wave of each slot (IA2.6: home, out or back, the soldiers it launched, the cooldown).
	TMap<int, FHOLAIWave> Waves;

	// The step of each slot's last Market trade (M6).
	TMap<int, int64> MarketSteps;

	// Since when each slot has a need missing without a break (to build its Market after a minute, MK-Q3 C).
	TMap<int, FHOLAIMarketBuildMemory> MarketBuilds;

	// What each slot's farm block stood like (IAQ-S-2, D621), to tell when its mill or a farm is destroyed.
	TMap<int, FHOLAIBlockSeen> BlockSeens;

	// Since when the idle Peasants of each slot have had no safe source (IAQ-S, D619).
	TMap<int, FHOLAIStranded> Strandeds;

	// The last reason each slot's technology rule gave (T7), to write it when it changes, and what its saving remembers.
	TMap<int, FString> TechReasons;
	TMap<int, FHOLAITechMemory> TechMemories;

	// The slots that hold the position of a player who left (DisconnectInProgress.md, D717): base economy and defence only (HOLAIHold.as).
	// The held seats are kept by the C++ base (UHOLAIBrainSubsystem::SetHeld / IsHeld): the game state sets them when the window of absence
	// opens and clears them when the player returns; the release calls ForgetSlot, which drops what this brain remembered of the seat.
	UFUNCTION(BlueprintOverride)
	void ForgetSlot(int PlayerIndex)
	{
		RallySources.Remove(PlayerIndex);
		FarmPlans.Remove(PlayerIndex);
		Flights.Remove(PlayerIndex);
		SentBuilders.Remove(PlayerIndex);
		EntranceTries.Remove(PlayerIndex);
		Rebuilds.Remove(PlayerIndex);
		Kings.Remove(PlayerIndex);
		RelayMemories.Remove(PlayerIndex);
		AltarMemories.Remove(PlayerIndex);
		TalentProfiles.Remove(PlayerIndex);
		TalentAnswered.Remove(PlayerIndex);
		DuelSeen.Remove(PlayerIndex);
		DuelAsked.Remove(PlayerIndex);
		ForumLogged.Remove(PlayerIndex);
		LevelLogged.Remove(PlayerIndex);
		Feints.Remove(PlayerIndex);
		Snipes.Remove(PlayerIndex);
		LevelsNow.Remove(PlayerIndex);
		Rallied.Remove(PlayerIndex);
		Defences.Remove(PlayerIndex);
		RegroupCounts.Remove(PlayerIndex);
		DefenceCounts.Remove(PlayerIndex);
		Waves.Remove(PlayerIndex);
		MarketSteps.Remove(PlayerIndex);
		MarketBuilds.Remove(PlayerIndex);
		BlockSeens.Remove(PlayerIndex);
		Strandeds.Remove(PlayerIndex);
		TechReasons.Remove(PlayerIndex);
		TechMemories.Remove(PlayerIndex);
		LastStatusStep.Remove(PlayerIndex);
		SiteMemories.Remove(PlayerIndex);
		LastBuildReason.Remove(PlayerIndex);
	}

	// The step of the last status line per slot.
	TMap<int, int64> LastStatusStep;

	// What each slot remembers of its sites under way, to build again the ones whose builder left (HOLAIOpening::ResumeSite).
	TMap<int, FHOLAISiteMemory> SiteMemories;

	// The soldiers the volcano bait took and the step of the last bait order (ELROND-0830): the relay does not send them back for 40 s.
	TArray<int> VolcanoBaitIds;
	int64 VolcanoBaitStep = -100000;

	// The last reason a building could not be placed, per slot (written again only when it changes).
	TMap<int, FString> LastBuildReason;

	UFUNCTION(BlueprintOverride)
	bool Think(int PlayerIndex)
	{
		const bool bThought = ThinkRules(PlayerIndex);
		// The volcano (V11, D427): last, so that no order of the thought sends a unit back under the lava. The units caught in the corridor of a flow
		// in its alert or its eruption (half width LavaHalfWidth plus the body's radius, read by the world) are ordered out of it; the C++ side
		// writes its own line to the journal. Nothing without the Catastrophe option.
		// When a slot asks is the level's (HOLAIVolcano::ShouldEvacuate: Easy leaves late, D427); without a site (no Catastrophe) nothing is read.
		const TArray<FHOLVolcanoSiteView> VolcanoSites = HOLAIVolcano::ReadSites();
		if (VolcanoSites.Num() > 0)
		{
			const FHOLAISummary VolcanoSummary = HOLAISummary::ReadAISummary(PlayerIndex);
			const EHOLAIDifficulty VolcanoLevel = HOLAILives::Played(VolcanoSummary.Level, float(GetStepIndex()) / 20.f, HOLAIArmy::DefaultData().Lives);
			const FHOLAIVolcanoData VolcanoData;
			// The Hard bait (ELROND-2240, Q-volcan-ia-appat-2215): in its window (20 to 16 s before the lava) it is sent AFTER the evacuation of the alert's first seconds;
				// the window's own thoughts do not evacuate again (they would recall it at once), and the evacuation resumes at 15 s, which brings the bait home.
				TArray<FHOLVolcanoSiteLayout> VolcanoLayouts;
				for (int Site = 0; Site < VolcanoSites.Num(); Site++)
				{
					VolcanoLayouts.Add(HOLVolcano::GetSiteLayout(Site));
				}
				// ELROND-1100 (D1110): the bait ordered in the last 40 s (the same alert: its window is at most 30 s) stays the bait; VolcanoBaitIds is the memory, written below at each order.
					TArray<int> KeptBait;
					if (GetStepIndex() - VolcanoBaitStep < 800)
					{
						KeptBait = VolcanoBaitIds;
					}
					const FHOLAIBaitPlan Bait = HOLAIVolcano::PlanBait(VolcanoLevel, VolcanoSites, VolcanoLayouts, VolcanoSummary.Army, VolcanoData, KeptBait);
				if (Bait.bSend)
				{
					HOLAIOrder::IssueAIMoveOrder(PlayerIndex, Bait.UnitIds, Bait.Target);
					VolcanoBaitIds = Bait.UnitIds;
					VolcanoBaitStep = GetStepIndex();
					// ELROND-0950: a line for the scenario volcano_bait (waitlog) and the journal: who is sent, and where.
					FVector BaitAt = Bait.Target;
					for (int BaitIndex = 0; BaitIndex < VolcanoSummary.Army.Num(); BaitIndex++)
					{
						if (VolcanoSummary.Army[BaitIndex].Id == Bait.UnitIds[0])
						{
							BaitAt = VolcanoSummary.Army[BaitIndex].Location;
						}
					}
					// ELROND-2015b (brief 3g instrumentation): the kind of the unit named and the fast soldiers the army has, to see a foot soldier named while cavalry exists.
					FName BaitType = n"";
					int BaitFastCount = 0;
					for (int FastIndex = 0; FastIndex < VolcanoSummary.Army.Num(); FastIndex++)
					{
						if (VolcanoSummary.Army[FastIndex].Id == Bait.UnitIds[0])
						{
							BaitType = VolcanoSummary.Army[FastIndex].Type;
						}
						if (VolcanoSummary.Army[FastIndex].Type == n"LightCavalry" || VolcanoSummary.Army[FastIndex].GarrisonKind == 2)
						{
							BaitFastCount++;
						}
					}
					int BaitSeconds = -1;
					for (int SecondsIndex = 0; SecondsIndex < VolcanoSites.Num(); SecondsIndex++)
					{
						if (VolcanoSites[SecondsIndex].Phase == 2)
						{
							BaitSeconds = int(VolcanoSites[SecondsIndex].SecondsToErupt);
						}
					}
					Log(n"LogHOLMatch", f"AI slot {PlayerIndex} volcano bait: {Bait.UnitIds.Num()} unit(s) sent to ({Bait.Target.X}, {Bait.Target.Y}) at step {GetStepIndex()}, sec {BaitSeconds}, unit {Bait.UnitIds[0]} kind {BaitType} (fast soldiers in the army: {BaitFastCount}) now at ({BaitAt.X}, {BaitAt.Y}), {(BaitAt - Bait.Target).Size()} cm from the target");
				}
				else if (HOLAIVolcano::ShouldEvacuateNow(VolcanoLevel, VolcanoSites, VolcanoData, Bait))
			{
				HOLAIOrder::IssueAIVolcanoEvacuation(PlayerIndex);
			}
			// HALDIR-2045 (prio:323, brief 3g instrumentation): one line per thought in the last 25 s of the alert, for the bait diagnosis: which branch ran
			// (bait sent / evacuation / none), each fast soldier's position, its distance to the bait target (the drawn flow's start + BaitStartDistance) and to the band's first point.
			for (int TraceSite = 0; TraceSite < VolcanoSites.Num() && TraceSite < VolcanoLayouts.Num(); TraceSite++)
			{
				const float TraceSeconds = float(VolcanoSites[TraceSite].SecondsToErupt);
				const int TraceFlow = VolcanoSites[TraceSite].FlowIndex;
				if (VolcanoSites[TraceSite].Phase != HOLAIVolcano::PhaseWarning || TraceSeconds > 25.f || TraceFlow < 0 || TraceFlow >= VolcanoLayouts[TraceSite].Flows.Num())
				{
					continue;
				}
				FVector TraceTarget;
				HOLAIVolcano::PointAlong(VolcanoLayouts[TraceSite].Flows[TraceFlow].Points, VolcanoData.BaitStartDistance, TraceTarget);
				const TArray<FVector>& TracePoints = VolcanoLayouts[TraceSite].Flows[TraceFlow].Points;
				const FVector TraceStart = TracePoints.Num() > 0 ? TracePoints[0] : TraceTarget;
				for (int TraceIndex = 0; TraceIndex < VolcanoSummary.Army.Num(); TraceIndex++)
				{
					const FHOLAIUnit& TraceUnit = VolcanoSummary.Army[TraceIndex];
					// ELROND-0805 (prio:64 RESTE, brief 3g): foot soldiers within 9000 cm of the target are traced too: the bait changed from unit 24 to unit 20 at 27 s
					// in volcano_natural (the 02:00 run), and only the fast soldiers (none in that army) were traced.
					if (TraceUnit.Type != n"LightCavalry" && TraceUnit.GarrisonKind != 2 && (TraceUnit.Location - TraceTarget).Size() > 9000.f)
					{
						continue;
					}
					const FString TraceBranch = Bait.bSend ? "bait" : (Bait.bHold ? "hold" : (HOLAIVolcano::ShouldEvacuateNow(VolcanoLevel, VolcanoSites, VolcanoData, Bait) ? "evacuate" : "none"));
					Log(n"LogHOLMatch", f"AI slot {PlayerIndex} volcano bait trace: sec {TraceSeconds} step {GetStepIndex()} game time {Gameplay::GetTimeSeconds()} s (ELROND-1245 RESTE 2: the HUD banner reads this same SecondsToErupt and would show '{HOLHeroBlock::Clock(VolcanoSites[TraceSite].SecondsToErupt)}'; H1 the 0:20 capture precedes the recall, H2 game seconds differ from sim seconds, H3 the view differs: compare with the scenario's capture time) branch {TraceBranch} unit {TraceUnit.Id} at ({TraceUnit.Location.X}, {TraceUnit.Location.Y}) {(TraceUnit.Location - TraceTarget).Size()} cm from the target ({TraceTarget.X}, {TraceTarget.Y}), {(TraceUnit.Location - TraceStart).Size()} cm from the band start ({TraceStart.X}, {TraceStart.Y}), window {VolcanoData.BaitLeaveSeconds} to {VolcanoData.BaitLeaveSeconds + VolcanoData.BaitLeadSeconds}, ELROND-2015d H4 (the view's seconds are CeilToInt of the true time, the walk time is continuous: the window test Seconds - Leave <= Lead + Travel lapses inside a second) walk {(TraceUnit.Location - TraceTarget).Size() / Math::Max(VolcanoData.BaitSpeed, 1.f)} s, window margin {TraceSeconds - VolcanoData.BaitLeaveSeconds - (VolcanoData.BaitLeadSeconds + (TraceUnit.Location - TraceTarget).Size() / Math::Max(VolcanoData.BaitSpeed, 1.f))} s (above 0 = out of the window, the bait is dropped)");
				}
			}
			// ELROND-2250 (prio:62, D427): once the lava has cooled, the Peasants already at work on the same resource go to the fresh deposit (the idle ones already do, OrderSources).
			TArray<FHOLVolcanoFreshView> VolcanoFresh;
			for (int Site = 0; Site < VolcanoSites.Num(); Site++)
			{
				VolcanoFresh.Add(HOLVolcano::GetFreshDeposit(Site));
			}
			const FHOLAIFreshPlan FreshPlan = HOLAIVolcano::PlanFreshWorkers(VolcanoSites, VolcanoFresh, VolcanoSummary, VolcanoData);
			if (FreshPlan.bSend)
			{
				HOLAIOrder::IssueAIGatherOrder(PlayerIndex, FreshPlan.UnitIds, FreshPlan.SourceIndex);
			}
		}
		return bThought;
	}

	// The rules of one thought (everything but the volcano's way out, which Think adds after them).
	bool ThinkRules(int PlayerIndex)
	{
		NumScriptThoughts++;
		FHOLAISummary Summary = HOLAISummary::ReadAISummary(PlayerIndex);
		FHOLAIOpeningData Data = HOLAIOpening::DefaultData();
		ReadFigures(Data, Summary.Faction);
		// D427 (prio:62): while the next eruption window is far, the sources on a slope are visited first (HOLAIVolcano::OrderSources, read through HOLVolcano::GetSiteLayout).
		const FHOLAIVolcanoData VolcanoSlope;
		HOLAIVolcano::OrderSummarySources(Summary, VolcanoSlope);
		// Palier 3 G14: the army plans only what the slot's faction makes (a summary without a faction keeps the data's default, the Dawn).
		if (Summary.Faction != NAME_None)
		{
			Data.Army.Faction = Summary.Faction;
		}
		// The Initiation level (D1064, HOLAIInitiation.as): slow economy, small army, no wave before hol.AI.InitiationAttackDelay; other levels unchanged.
		Data = HOLAIInitiation::Adjust(Summary.Level, Data, HOLAIInitiation::Settings());
		// The scripted tutorial (prio:311 lot 2, HOLAITutorial.as): no wave before the player's combat chapter, then one small wave; other matches unchanged.
		const int TutorialPhase = TutorialPhaseOf(Summary.Level);
		Data = HOLAITutorial::Adjust(Data, TutorialPhase, HOLAITutorial::WaveSoldiers());
		const int64 Step = GetStepIndex();
		Data.GameSeconds = float(Step) / 20.f;
		LogStatus(PlayerIndex, Step, Summary);
		// N3 (Nomad): a Nomad seat before its first complete forum founds it (HOLAINomadThink.as) and thinks of nothing else until then.
		if (Summary.bNomadBeforeFirstForum)
		{
			HOLAINomadThink::Think(PlayerIndex, Step, Summary, Data.Rings);
			return true;
		}
		// 0a. The technologies (T7, D648: every level, a delay per level): first, so that a research is paid before the other purchases
		// of the thought; while it saves for one, the other purchases of this thought do not see the stock set aside for it.
		const bool bHeld = IsHeld(PlayerIndex);
		TArray<int> Earmark;
		if (HOLAIHold::Allows(bHeld, EHOLAIHoldPart::Technology))
		{
			Earmark = ThinkTech(PlayerIndex, Step, Summary);
		}
		if (Earmark.Num() == 4)
		{
			Summary.Food.Stock -= Earmark[0];
			Summary.Wood.Stock -= Earmark[1];
			Summary.Stone.Stock -= Earmark[2];
			Summary.Gold.Stock -= Earmark[3];
		}
		const int NumIdle = Summary.IdlePeasants.Num();
		TArray<int> Free = Summary.IdlePeasants;

		// 0. The forum fallen (IA3.2): Peasants go and rebuild it (all of them on the last life), and stay out of the ordinary work.
		FHOLAIForumMemory Rebuild;
		Rebuilds.Find(PlayerIndex, Rebuild);
		const TArray<int> Rebuilders = HOLAIForum::RebuildOrders(Rebuild, Summary, HOLAIForum::DefaultData(), Data.GameSeconds);
		Rebuilds.Add(PlayerIndex, Rebuild);
		if (Rebuilders.Num() > 0)
		{
			if (HOLAIOrder::IssueAIBuildOrder(PlayerIndex, Summary.OwnForum.Location, Rebuilders))
			{
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: {Rebuilders.Num()} Peasants rebuild the forum ({Summary.OwnForum.Lives} lives left)");
			}
			else
			{
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: rebuild order refused");
			}
		}
		for (int Index = 0; Index < Rebuild.Sent.Num(); Index++)
		{
			Free.Remove(Rebuild.Sent[Index]);
		}

		// 1. The next building (house, camp, mill, farm block: HOLAIOpening::ChooseBuild), placed by the rules of its type, one
		// Peasant sent to build it, not one already sent to another site.
		FHOLAIFarmPlan Plan;
		FarmPlans.Find(PlayerIndex, Plan);
		FHOLAIBuilders Sent;
		SentBuilders.Find(PlayerIndex, Sent);
		if (HOLAIOpening::SitesUnderWay(Summary) == 0)
		{
			Sent.Ids.Empty();
		}

		// 0b. A site whose builder left it (ran from a soldier) is built again by another Peasant.
		FHOLAISiteMemory Sites;
		SiteMemories.Find(PlayerIndex, Sites);
		FVector ResumedSite;
		const int Resumer = HOLAIOpening::ResumeSite(Sites, Summary, Sent.Ids, Data.GameSeconds, ResumedSite);
		SiteMemories.Add(PlayerIndex, Sites);
		if (Resumer >= 0)
		{
			TArray<int> One;
			One.Add(Resumer);
			if (HOLAIOrder::IssueAIBuildOrder(PlayerIndex, ResumedSite, One))
			{
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: Peasant {Resumer} builds the abandoned site at ({ResumedSite.X}, {ResumedSite.Y}) again");
				Free.Remove(Resumer);
				Sent.Ids.Add(Resumer);
			}
		}
		// 0c. IAQ-S-2 (D621): the mill or a farm destroyed is built again near the refuge (40 m behind the centre), at the normal cost.
		Plan = RelocateDestroyed(PlayerIndex, Step, Summary, Data, Plan);
		FarmPlans.Add(PlayerIndex, Plan);
		const FHOLAIHoldRules HoldRules = HOLAIHold::DefaultRules();
		FHOLAIBuildChoice Build = HOLAIHold::FilterBuild(bHeld, HOLAIOpening::ChooseBuild(Summary, Data, Plan, Sent.Ids), Summary, HoldRules);
		if (Build.bPlanFarms)
		{
			Plan = PlanFarmBlock(PlayerIndex, Summary, Data);
			if (Plan.bActive)
			{
				FarmPlans.Add(PlayerIndex, Plan);
				Build = HOLAIHold::FilterBuild(bHeld, HOLAIOpening::ChooseBuild(Summary, Data, Plan, Sent.Ids), Summary, HoldRules);
			}
		}
		if (Build.bBuild)
		{
			FVector Spot = Build.Spot;
			bool bFound = true;
			if (!Build.bAtSpot)
			{
				bFound = HOLAIOrder::FindAIPlacement(PlayerIndex, Build.Type, Build.Anchor, Data.Rings, Spot);
			}
			if (!bFound)
			{
				LogBuildOnce(PlayerIndex, Step, f"no spot for {Build.Type}");
			}
			else
			{
				TArray<int> Builders;
				Builders.Add(Build.Builder);
				if (HOLAIOrder::IssueAIPlaceOrder(PlayerIndex, Build.Type, Spot, Builders))
				{
					Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: build {Build.Type} at ({Spot.X}, {Spot.Y}) by #{Build.Builder}");
					Free.Remove(Build.Builder);
					Sent.Ids.Add(Build.Builder);
				}
				else
				{
					LogBuildOnce(PlayerIndex, Step, f"build {Build.Type} refused");
					if (Build.bAtSpot)
					{
						// The planned spot is not free any more (another building came): the block is planned again.
						FarmPlans.Remove(PlayerIndex);
					}
				}
			}
		}
		SentBuilders.Add(PlayerIndex, Sent);

		// 2. A Peasant queued at the centre, new ones sent to the resource that lacks Peasants.
		FHOLAIProduceChoice Produce = HOLAIOpening::ChooseProduction(Summary, Data);
		if (Produce.bProduce)
		{
			int LastRally = -2;
			RallySources.Find(PlayerIndex, LastRally);
			if (Produce.RallyResource >= 0 && LastRally != Produce.RallySource)
			{
				if (HOLAIOrder::IssueAISetRallyOrder(PlayerIndex, Produce.Centre, Produce.RallyPoint, Produce.RallySource))
				{
					RallySources.Add(PlayerIndex, Produce.RallySource);
				}
			}
			if (HOLAIOrder::IssueAIProduceOrder(PlayerIndex, Produce.Centre, Produce.Type))
			{
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: queue a {Produce.Type}, rally on source #{Produce.RallySource}");
			}
		}

		// 3. The military buildings (IA2.4): a unit queued in each that can take one, their soldiers' rally on a point toward the enemy.
		ThinkMilitary(PlayerIndex, Step, Summary, Data, Produce.bProduce ? 1 : 0);

		// 3b. The army (IA2.5): the base defence when enemy soldiers come near, otherwise the regrouping at the assembly point.
		GiveTutorialWave(PlayerIndex, Step, Summary, Data, TutorialPhase);
		ThinkArmy(PlayerIndex, Step, Summary, Data);

		// 3b2. The Market (M6, MK-Q3 provisional): with a finished one, a surplus buys what is missing (HOLAIMarket::Choose).
		int MarketBuilder = -1;
		if (HOLAIHold::Allows(bHeld, EHOLAIHoldPart::Market))
		{
			ThinkMarket(PlayerIndex, Step, Summary, Data);
			MarketBuilder = ThinkMarketBuild(PlayerIndex, Step, Summary, Data);
		}
		if (MarketBuilder >= 0)
		{
			Free.Remove(MarketBuilder);
		}
		// 3b3. The Siege Workshop (S6, provisional): Hard builds one once it has an army.
		int SiegeBuilder = -1;
		if (HOLAIHold::Allows(bHeld, EHOLAIHoldPart::Siege))
		{
			SiegeBuilder = ThinkSiegeBuild(PlayerIndex, Step, Summary, Data);
		}
		if (SiegeBuilder >= 0)
		{
			Free.Remove(SiegeBuilder);
		}
		if (HOLAIHold::Allows(bHeld, EHOLAIHoldPart::Siege))
		{
			ThinkSiegeProduce(PlayerIndex, Step, Summary);
		}
		// 3b4. The Stable and the Light Cavalry (C1, D672, provisional, NOT COMPILED): every level builds a Stable from tier 1 and queues cavalry, the quantity by level.
		int CavalryBuilder = -1;
		if (HOLAIHold::Allows(bHeld, EHOLAIHoldPart::Cavalry))
		{
			CavalryBuilder = ThinkCavalryBuild(PlayerIndex, Step, Summary, Data);
		}
		if (CavalryBuilder >= 0)
		{
			Free.Remove(CavalryBuilder);
		}
		if (HOLAIHold::Allows(bHeld, EHOLAIHoldPart::Cavalry))
		{
			ThinkCavalryProduce(PlayerIndex, Step, Summary, Data);
		}
		// 3b5. The Watch Tower (point 7, provisional, HOLAITower::WantsTower): the AI had no tower, so its garrison call (ThinkGarrison) had nothing to read in a match.
		// Gated with the Siege part: a held slot builds nothing new (held scenarios keep their buildings).
		int TowerBuilder = -1;
		if (HOLAIHold::Allows(bHeld, EHOLAIHoldPart::Siege))
		{
			TowerBuilder = ThinkTowerBuild(PlayerIndex, Step, Summary, Data);
		}
		if (TowerBuilder >= 0)
		{
			Free.Remove(TowerBuilder);
		}
		// 3b5b. The Forge (prio:253 (2), D696, HOLAIForge::WantsForge): every level builds one, which opens the Forge technologies. Gated like the tower (a held slot builds nothing new).
		int ForgeBuilder = -1;
		if (HOLAIHold::Allows(bHeld, EHOLAIHoldPart::Siege))
		{
			ForgeBuilder = ThinkForgeBuild(PlayerIndex, Step, Summary, Data);
		}
		if (ForgeBuilder >= 0)
		{
			Free.Remove(ForgeBuilder);
		}
		// 3b5c. The entrance bottleneck (prio:253 (2), D1093): Normal and Hard lay a gate and two wall segments on the axis toward the enemy centre, once.
		int EntranceBuilder = -1;
		if (HOLAIHold::Allows(bHeld, EHOLAIHoldPart::Siege))
		{
			EntranceBuilder = ThinkEntranceBuild(PlayerIndex, Step, Summary, Data);
		}
		if (EntranceBuilder >= 0)
		{
			Free.Remove(EntranceBuilder);
		}
		// 3b6. The Dawn's Field Chapel (Priorite_Socle point 6, ELROND-1455, HOLAIChapel::WantsChapel): only for the seat whose tier 1 lane is the Chapelle de campagne.
		int ChapelBuilder = -1;
		if (HOLAIHold::Allows(bHeld, EHOLAIHoldPart::Siege))
		{
			ChapelBuilder = ThinkChapelBuild(PlayerIndex, Step, Summary, Data);
		}
		if (ChapelBuilder >= 0)
		{
			Free.Remove(ChapelBuilder);
		}
		// 3b7. The Dawn's tier 1 lane by level (D961, PROVISIONAL, HOLAISpecialization::Think): the server's call after the tier and the finished Forum.
		if (HOLAIHold::Allows(bHeld, EHOLAIHoldPart::Siege))
		{
			ThinkSpecialization(PlayerIndex, Step, Summary);
		}

		// 3c. The King (IA3.4, Regicide): behind the forum, away from the enemy soldiers that come near him.
		FHOLAIKingMemory KingMemory;
		Kings.Find(PlayerIndex, KingMemory);
		FVector KingWhere;
		// D365: with the forum fallen the King goes into a safe garrison building (hol.AI.KingRefuge), else to his post as before.
		bool bKingRefuge = false;
		bool bKingPost = false;
		const FHOLAIKingData KingData;
		// D365 (GALADRIEL-0935): the remembered refuge ends with the fallen forum (rebuilt) or when no own building stands there any more.
		if (KingMemory.bHasRefuge && !HOLAIForum::RefugeStillHeld(PlayerIndex, KingMemory, Summary))
		{
			KingMemory.bHasRefuge = false;
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: King's refuge ends (forum rebuilt or building gone)");
		}
		const FHOLAIKingChoice KingChoice = HOLAIForum::KingChoice(PlayerIndex, HOLAIForum::KingRefugeRuleFromCVar(), KingMemory, Summary, KingData, Data.GameSeconds);
		if (KingChoice.Action == HOLAIForum::KingActionRefuge && Summary.Buildings[KingChoice.Building].Actor != nullptr)
		{
			TArray<int> RefugeIds;
			RefugeIds.Add(Summary.King.Id);
			if (HOLAIGarrisonOrder::IssueAIGarrisonOrder(PlayerIndex, RefugeIds, Summary.Buildings[KingChoice.Building].Actor))
			{
				bKingRefuge = true;
				KingMemory.LastOrder = Data.GameSeconds;
				KingMemory.bHasRefuge = true;
				KingMemory.RefugeLocation = Summary.Buildings[KingChoice.Building].Location;
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: King enters {Summary.Buildings[KingChoice.Building].TypeName} (refuge, forum fallen)");
			}
		}
		else if (KingChoice.Action == HOLAIForum::KingActionMove)
		{
			bKingPost = true;
			KingWhere = KingChoice.Where;
		}
		// The refuge refused (no Actor, order rejected): the old post, as before.
		if (!bKingRefuge && !bKingPost && KingChoice.Action == HOLAIForum::KingActionRefuge)
		{
			bKingPost = HOLAIForum::KingOrder(KingMemory, Summary, FHOLAIKingData(), Data.GameSeconds, KingWhere);
		}
		if (bKingPost)
		{
			TArray<int> KingIds;
			KingIds.Add(Summary.King.Id);
			if (HOLAIOrder::IssueAIMoveOrder(PlayerIndex, KingIds, KingWhere))
			{
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: King goes to ({KingWhere.X}, {KingWhere.Y})");
			}
		}
		Kings.Add(PlayerIndex, KingMemory);

		// 3d. The hero's talent points (T6, D424): spent on the main family drawn at the start, in order.
		ThinkTalent(PlayerIndex, Step, int(HOLAILives::Played(Summary.Level, float(Step) / 20.f, HOLAIArmy::DefaultData().Lives)));

		// 3e. The duel (D4, D9): the answer to a challenge received, or a challenge when a fight is near.
		ThinkDuel(PlayerIndex, Step, Summary, Data);
		ThinkTutorialDuel(PlayerIndex, Step, Summary, Data.GameSeconds);

		// 3f. FARAMIR-1447 (prio:253): free Peasants repair the most damaged own building (HOLAIRepair.as), never during an assault; they leave the gather list.
		if (HOLAIHold::Allows(bHeld, EHOLAIHoldPart::Economy))
		{
			ThinkRepair(PlayerIndex, Step, Summary, Data, Free);
		}

		// 4. The idle Peasants (the builder left out) spread by the needs, one gather order per resource.
		FHOLAIStranded Stranded;
		Strandeds.Find(PlayerIndex, Stranded);
		if (NumIdle == 0)
		{
			Stranded.Since = -1.f;
			Strandeds.Add(PlayerIndex, Stranded);
			return true;
		}
		// IAQ-S (D619): with every source under an enemy soldier the Peasants wait 30 s, then go to the source farthest from any soldier.
		const bool bWaited = Stranded.Since >= 0.f;
		TArray<FHOLAIGatherGroup> Groups = HOLAIOpening::StrandedGroups(Stranded, Summary, Data, Free, Data.GameSeconds);
		Strandeds.Add(PlayerIndex, Stranded);
		if (bWaited && Groups.Num() > 0 && Stranded.Since == Data.GameSeconds)
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: every source is under an enemy soldier, {Free.Num()} idle Peasants leave after 30 s for the source farthest from them");
		}
		if (Groups.Num() == 0)
		{
			if (Free.Num() > 0)
			{
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: {NumIdle} idle -> no source");
			}
			return true;
		}
		// One line per decision (IA0.7 and quick_check read them): "AI slot 1 step 40: 3 idle -> gather Food #12" for the
		// first group, then "AI slot 1 step 40: split Wood #20 x2" for each other.
		for (int Index = 0; Index < Groups.Num(); Index++)
		{
			const FHOLAIGatherGroup Group = Groups[Index];
			const bool bQueued = HOLAIOrder::IssueAIGatherOrder(PlayerIndex, Group.Peasants, Group.SourceIndex);
			const FString Refused = bQueued ? "" : " refused";
			if (Index == 0)
			{
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: {NumIdle} idle -> gather {Group.ResourceName} #{Group.SourceIndex}{Refused}");
			}
			else
			{
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: split {Group.ResourceName} #{Group.SourceIndex} x{Group.Peasants.Num()}{Refused}");
			}
		}
		return true;
	}

	// FARAMIR-1447 (prio:253): the repair of the slot's damaged buildings by its free Peasants (HOLAIRepair::Plan, the order is the build order on a finished damaged building).
	// FARAMIR-1300: the summary carries each building's health (FHOLAIBuilding.DamageTaken / MaxHealth), HOLAIRepair::HealthArrays hands it to Plan.
	void ThinkRepair(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data, TArray<int>& Free)
	{
		TArray<int> Damages;
		TArray<int> MaxHealths;
		HOLAIRepair::HealthArrays(Summary, Damages, MaxHealths);
		const bool bThreatened = HOLAIArmy::Threat(Summary, Data.Army).bThreatened;
		const FHOLAIRepairCall Call = HOLAIRepair::Plan(PlayerIndex, Summary, Free, Damages, MaxHealths, bThreatened);
		if (Call.BuildingIndex < 0)
			return;
		if (HOLAIOrder::IssueAIBuildOrder(PlayerIndex, Summary.Buildings[Call.BuildingIndex].Location, Call.PeasantIds))
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: {Call.PeasantIds.Num()} Peasants repair {Summary.Buildings[Call.BuildingIndex].TypeName}");
			for (int Each = 0; Each < Call.PeasantIds.Num(); Each++)
				Free.Remove(Call.PeasantIds[Each]);
		}
	}

	// The technologies (T7, GDD 11): the research HOLAITech::Choose wants, queued at its building as a unit would be (a research is an item of the
	// same queue, T-Q6). Every level researches, after the delay of the level it plays now (D648, hol.AI.TechDelay*; an Evolving AI follows its stage). Returns what the other purchases of the thought must leave in the
	// stock (the cost of the research ordered, or the part of it held while it saves): four amounts, or none..
	TArray<int> ThinkTech(int PlayerIndex, int64 Step, const FHOLAISummary& Summary)
	{
		TArray<int> Earmark;
		FHOLAITechSettings Rule = HOLAITech::ForArmy(HOLAITech::DefaultSettings(), Summary.Army);
		const EHOLAIDifficulty Played = HOLAILives::Played(Summary.Level, float(Step) / 20.f, HOLAIArmy::DefaultData().Lives);
		TArray<FHOLAITechnology> Table;
		if (!HOLAITechnology::ReadAITechnologyTable(Table))
		{
			return Earmark;
		}
		TArray<FName> Done;
		HOLAITechnology::ReadAITechnologiesDone(PlayerIndex, Done);
		TArray<int> Stock;
		for (int Resource = 0; Resource < 4; Resource++)
		{
			Stock.Add(HOLAIOpening::PartOf(Summary, Resource).Stock);
		}
		FHOLAITechMemory Memory;
		TechMemories.Find(PlayerIndex, Memory);
		const FHOLAITechChoice Choice = HOLAITech::Think(Rule, Memory, float(Step) / 20.f, Table, Done, Summary.Buildings, Stock, Summary.PeasantIds.Num(), Summary.Tier,
			HOLHero::GetHeroLevel(PlayerIndex), int(Played));
		TechMemories.Add(PlayerIndex, Memory);
		// The reason it waits is written when it changes (the journal of a trial says why a slot does not research).
		FString LastReason;
		TechReasons.Find(PlayerIndex, LastReason);
		if (LastReason != Choice.Reason)
		{
			TechReasons.Add(PlayerIndex, Choice.Reason);
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: technology: {Choice.Reason}");
		}
		if (Choice.bSaving)
		{
			return Choice.Earmark;
		}
		if (Choice.bResearch && HOLAIOrder::IssueAIProduceOrder(PlayerIndex, Choice.BuildingAt, Choice.Technology))
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: research {Choice.Technology} ({Choice.Reason})");
			return Choice.Earmark;
		}
		return Earmark;
	}

	// The hero's point, if one is in reserve (HOLAITalent::ChooseFor): the order of the talent of the profile's family, the same order a player's button sends.
	// The profile is drawn once per slot from its index (HOLAITalent::DrawProfile; the prototype has one family with effects, so the main's roll is moot,
	// and its five points never leave the main).
	void ThinkTalent(int PlayerIndex, int64 Step, int Difficulty)
	{
		const int Count = HOLHero::GetHeroTalentCount(PlayerIndex);
		if (Count < 0)
		{
			return;
		}
		FHOLAIProfile Profile;
		if (!TalentProfiles.Find(PlayerIndex, Profile))
		{
			Profile = HOLAITalent::DrawProfile(PlayerIndex);
			TalentProfiles.Add(PlayerIndex, Profile);
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: talent profile main family {Profile.Main}");
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: talent profile secondary family {Profile.Secondary}");
		}
		TArray<int> Picks;
		for (int Index = 0; Index < Count; Index++)
		{
			Picks.Add(HOLHero::GetHeroTalentFamily(PlayerIndex, Index));
		}
		int Answered = 0;
		TalentAnswered.Find(PlayerIndex, Answered);
		const FHOLAITalentChoice Choice = HOLAITalent::ChooseAdapted(HOLAITalent::AdaptSwitch(), Difficulty, HOLHero::GetHeroLevel(PlayerIndex), Picks, Profile,
			HOLAITalent::ScoutedBuilds(PlayerIndex), Answered);
		const int Family = Choice.Family;
		if (Family != HOLAITalent::FamilyNone && HOLAIOrder::IssueAITalentOrder(PlayerIndex, Family))
		{
			TalentAnswered.Add(PlayerIndex, Choice.AnsweredMask);
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: talent of family {Family} in row {HOLTalent::FirstRow + Count}");
		}
	}

	// ---- The scripted tutorial's AI (prio:311 lot 2, HOLAITutorial.as): the player's chapters read in the game instance's UHOLTutorialSession
	// (written by the chapters panel, HOLTutorialChapters.as); nothing outside a match launched by hol.Tutorial.Start with an Initiation AI. ----

	int TutorialPhaseOf(EHOLAIDifficulty Level)
	{
		UHOLTutorialSession Session = UHOLTutorialSession::Get();
		if (Session == nullptr)
			return HOLAITutorial::PhaseNone();
		return HOLAITutorial::Phase(Session.bStartedByTheTutorial, Level, Session.bCombatChapter, Session.bWaveLaunched);
	}

	// The combat chapter begins: the AI is given, once, the soldiers its wave lacks, at its assembly point (the scripted part of D1063 form 1).
	void GiveTutorialWave(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data, int Phase)
	{
		UHOLTutorialSession Session = UHOLTutorialSession::Get();
		if (Session == nullptr || Phase != HOLAITutorial::PhaseCombat() || Session.bWaveGiven)
			return;
		const int Soldiers = HOLAIArmy::SoldierIds(Summary).Num();
		const int Missing = HOLAITutorial::MissingSoldiers(Phase, Soldiers, HOLAITutorial::WaveSoldiers(), Session.bWaveGiven);
		Session.bWaveGiven = true;
		bool bMade = Missing == 0;
		if (Missing > 0)
		{
			AHOLPlayerController Controller = Cast<AHOLPlayerController>(Gameplay::GetPlayerController(0));
			bMade = Controller != nullptr && HOLControllerRead::SpawnUnitsAround(Controller, Missing, HOLAITutorial::WaveType(), PlayerIndex, 400.0,
				HOLAIOpening::RallyPointOf(Summary, Data));
		}
		Log(n"LogHOLMatch", f"Tutorial: AI slot {PlayerIndex} step {Step}: wave of {HOLAITutorial::WaveSoldiers()}, {Soldiers} soldiers, {Missing} given " + (bMade ? "made" : "refused"));
	}

	// The wave launched in the combat chapter is the tutorial's one; when it falls back or ends, it is repelled (the chapter's condition).
	void NoteTutorialWave(int PlayerIndex, int64 Step, EHOLAIDifficulty Level, const FHOLAIWaveStep& WaveStep)
	{
		UHOLTutorialSession Session = UHOLTutorialSession::Get();
		const int Phase = TutorialPhaseOf(Level);
		if (Session == nullptr || Phase == HOLAITutorial::PhaseNone())
			return;
		if (WaveStep.bLaunched && Phase == HOLAITutorial::PhaseCombat())
		{
			Session.bWaveLaunched = true;
			Log(n"LogHOLMatch", f"Tutorial: AI slot {PlayerIndex} sends its wave of {WaveStep.Left} soldiers at step {Step}");
		}
		else if (Session.bWaveLaunched && !Session.bWaveRepelled && (WaveStep.bRetreat || WaveStep.bHome || WaveStep.bOver))
		{
			Session.bWaveRepelled = true;
			Log(n"LogHOLMatch", f"Tutorial: the wave of AI slot {PlayerIndex} is repelled at step {Step} ({WaveStep.Left} left)");
		}
	}

	// The duel chapter: the hero walks to the middle of the map and challenges the player's hero within reach (Q-tutoriel-duel, default A).
	void ThinkTutorialDuel(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, float Now)
	{
		UHOLTutorialSession Session = UHOLTutorialSession::Get();
		if (Session == nullptr || TutorialPhaseOf(Summary.Level) == HOLAITutorial::PhaseNone() || !Session.bDuelChapter || !Summary.bHasEnemyCentre)
			return;
		FVector MyHero = FVector::ZeroVector;
		const bool bKnown = HOLFactionPowerServer::HeroPlaceOf(PlayerIndex, MyHero);
		int EnemySlot = -1;
		FVector EnemyHero = FVector::ZeroVector;
		// The enemy hero is read by ROLE (HOLAIHero.as: the Hero-role type of each faction), not by the name `Hero` (L8a, the Legions' DamnedLord).
		const int EnemyHeroIndex = HOLAIHero::FindEnemyHeroIndex(Summary, -1, HOLAIHero::HeroTypes());
		if (EnemyHeroIndex >= 0)
		{
			EnemySlot = Summary.Enemies[EnemyHeroIndex].OwnerSlot;
			EnemyHero = Summary.Enemies[EnemyHeroIndex].Location;
		}
		const FVector Meeting = HOLAITutorial::MeetingPoint(Summary.CentreLocation, Summary.EnemyCentreLocation);
		const bool bAlive = bKnown && HOLHero::GetHeroState(PlayerIndex) == EHOLHeroState::Alive;
		const int Next = HOLAITutorial::DuelStep(true, bAlive, HOLHero::GetHeroDuelCode(PlayerIndex), EnemySlot >= 0, MyHero, EnemyHero, Meeting,
			Now, Session.DuelAskedAt, Session.HeroWalkedAt);
		if (Next == HOLAITutorial::StepWalk())
		{
			TArray<int> Ids;
			Ids.Add(HOLHero::GetHeroUnitId(PlayerIndex));
			if (Ids[0] >= 0 && HOLAIOrder::IssueAIMoveOrder(PlayerIndex, Ids, Meeting))
			{
				if (Session.HeroWalkedAt < 0.0)
					Log(n"LogHOLMatch", f"Tutorial: AI slot {PlayerIndex} hero walks to the meeting point ({int(Meeting.X)}, {int(Meeting.Y)}) at step {Step}");
				Session.HeroWalkedAt = Now;
			}
		}
		else if (Next == HOLAITutorial::StepChallenge())
		{
			Session.DuelAskedAt = Now;
			const bool bSent = HOLAIOrder::IssueAIDuelChallenge(PlayerIndex, EnemySlot);
			Log(n"LogHOLMatch", f"Tutorial: AI slot {PlayerIndex} challenges slot {EnemySlot} at step {Step} " + (bSent ? "sent" : "refused"));
		}
	}

	// The percent of a hero's health (his slot's sheet), 100 when his maximum is unknown.
	int HeroHealthPercent(int Slot)
	{
		const int MaxHealth = HOLHero::GetHeroMaxHealth(Slot);
		if (MaxHealth <= 0)
			return 100;
		return Math::Clamp(Math::IntegerDivisionTrunc(HOLHero::GetHeroHealth(Slot) * 100, MaxHealth), 0, 100);
	}

	// What the AI sees of a duel with the enemy hero of EnemySlot standing at EnemyWhere: the two heroes' level and health, and the moment
	// (its soldiers within 15 m of him, some of them fighting). The kit is not in the game yet (D6): counted ready.
	FHOLAIDuelView DuelViewOf(int PlayerIndex, int EnemySlot, const FVector& EnemyWhere, const FHOLAISummary& Summary)
	{
		FHOLAIDuelView View;
		View.MyLevel = Math::Max(1, HOLHero::GetHeroLevel(PlayerIndex));
		View.EnemyLevel = Math::Max(1, HOLHero::GetHeroLevel(EnemySlot));
		View.MyHealthPercent = HeroHealthPercent(PlayerIndex);
		View.EnemyHealthPercent = HeroHealthPercent(EnemySlot);
		for (int Index = 0; Index < Summary.Army.Num(); Index++)
		{
			FVector Away = Summary.Army[Index].Location - EnemyWhere;
			Away.Z = 0;
			if (Away.Size() <= 1500.0)
			{
				View.TroopsNearMe++;
				View.bBattleNear = View.bBattleNear || Summary.Army[Index].TargetId != -1;
			}
		}
		View.bMyHeroInDanger = View.bBattleNear && View.MyHealthPercent <= 30;
		return View;
	}

	// The duel (D4, D9): a challenge waiting for the slot is answered after the AI's reaction time (HOLAIDuel::Answer); with none, and
	// an enemy hero within the arena's reach of its soldiers, it may challenge (HOLAIDuel::Challenge). The orders are those a player's
	// commands send; the rules of the book refuse what is not allowed.
	void ThinkDuel(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		const int Code = HOLHero::GetHeroDuelCode(PlayerIndex);
		const FHOLAIDuelSettings Settings = HOLAIDuel::Preset(Summary.Level);
		// The error of its estimate, drawn from the slot and the second (the rules are pure: the draw is here), -100..100.
		const int Noise = ((PlayerIndex * 37 + int(Data.GameSeconds) * 53) % 201) - 100;
		if (Code == 2)
		{
			float Seen = Data.GameSeconds;
			if (!DuelSeen.Find(PlayerIndex, Seen))
			{
				Seen = Data.GameSeconds;
				DuelSeen.Add(PlayerIndex, Seen);
			}
			if (Data.GameSeconds - Seen < float(Settings.ReactionMs) / 1000.f)
				return;
			const int Other = HOLHero::GetHeroDuelOpponent(PlayerIndex);
			FVector Where = FVector::ZeroVector;
			const int OtherHeroIndex = HOLAIHero::FindEnemyHeroIndex(Summary, Other, HOLAIHero::HeroTypes());
			if (OtherHeroIndex >= 0)
				Where = Summary.Enemies[OtherHeroIndex].Location;
			const FHOLAIDuelDecision Decision = HOLAIHold::Answer(IsHeld(PlayerIndex), Settings, DuelViewOf(PlayerIndex, Other, Where, Summary), Noise);
			if (HOLAIOrder::IssueAIDuelAnswer(PlayerIndex, Decision.bYes))
			{
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: " + HOLAIDuel::Describe("answer", Decision));
				DuelSeen.Remove(PlayerIndex);
			}
			return;
		}
		DuelSeen.Remove(PlayerIndex);
		float Asked = -1000.f;
		DuelAsked.Find(PlayerIndex, Asked);
		if (Code != 0 || HOLHero::GetHeroState(PlayerIndex) != EHOLHeroState::Alive || Data.GameSeconds - Asked < 20.f)
			return;
		const TArray<FName> HeroTypes = HOLAIHero::HeroTypes();
		for (int Index = 0; Index < Summary.Enemies.Num(); Index++)
		{
			const FHOLAIUnit Enemy = Summary.Enemies[Index];
			if (!HOLAIHero::IsHeroType(Enemy.Type, HeroTypes) || HOLHero::GetHeroState(Enemy.OwnerSlot) != EHOLHeroState::Alive)
				continue;
			// Within the arena's reach of some soldier of its own (its hero marches with them).
			bool bNear = false;
			for (int Each = 0; Each < Summary.Army.Num() && !bNear; Each++)
			{
				FVector Away = Summary.Army[Each].Location - Enemy.Location;
				Away.Z = 0;
				bNear = Away.Size() <= 1200.0;
			}
			if (!bNear)
				continue;
			const FHOLAIDuelDecision Decision = HOLAIHold::Challenge(IsHeld(PlayerIndex), Settings, DuelViewOf(PlayerIndex, Enemy.OwnerSlot, Enemy.Location, Summary), true, Noise);
			if (Decision.bYes && HOLAIOrder::IssueAIDuelChallenge(PlayerIndex, Enemy.OwnerSlot))
			{
				DuelAsked.Add(PlayerIndex, Data.GameSeconds);
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: challenge slot {Enemy.OwnerSlot}: " + HOLAIDuel::Describe("challenge", Decision));
				return;
			}
		}
	}

	// The orders of HOLAIOpening::ChooseMilitary: the unit queued in each building, the rally set once per building (again when the point moves).
	void ThinkMilitary(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data, int Reserved)
	{
		const FHOLAIMilitaryChoice Military = HOLAIOpening::ChooseMilitary(Summary, Data, Reserved);
		if (Military.Orders.Num() == 0)
		{
			return;
		}
		FHOLAIRallied Memory;
		Rallied.Find(PlayerIndex, Memory);
		FVector Moved = Memory.Point - Military.RallyPoint;
		Moved.Z = 0;
		if (Moved.Size() > 100.0)
		{
			Memory.Buildings.Empty();
			Memory.Point = Military.RallyPoint;
		}
		for (int Index = 0; Index < Military.Orders.Num(); Index++)
		{
			const FHOLAIMilitaryOrder Order = Military.Orders[Index];
			bool bKnown = false;
			for (int Each = 0; Each < Memory.Buildings.Num(); Each++)
			{
				FVector Away = Memory.Buildings[Each] - Order.Location;
				Away.Z = 0;
				bKnown = bKnown || Away.Size() < 100.0;
			}
			if (!bKnown && HOLAIOrder::IssueAISetRallyOrder(PlayerIndex, Order.Location, Military.RallyPoint, -1))
			{
				Memory.Buildings.Add(Order.Location);
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: rally of {Order.Building} on ({Military.RallyPoint.X}, {Military.RallyPoint.Y})");
			}
			if (Order.bQueue && HOLAIOrder::IssueAIProduceOrder(PlayerIndex, Order.Location, Order.Unit))
			{
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: queue a {Order.Unit} at {Order.Building}");
			}
		}
		Memory.Point = Military.RallyPoint;
		Rallied.Add(PlayerIndex, Memory);
	}

	// The Market (M6, MK-Q3): one trade at a time, at most one every MarketGapSteps steps (20 s). The brain does not build the Market
	// yet (the opening's steps and the AI's reaching tier II come with the answer to MK-Q3): this serves a slot that has a finished one.
	// The numbers of the rule are HOLAIMarket's (MinDifficulty is the answer to MK-Q3 = C: 2, Hard only; Easy and Normal never touch the Market).
	void ThinkMarket(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		FVector MarketAt;
		bool bReady = false;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			const FHOLAIBuilding Each = Summary.Buildings[Index];
			if (Each.TypeName == n"Market" && Each.State == EHOLConstructionState::Finished)
			{
				MarketAt = Each.Location;
				bReady = true;
				break;
			}
		}
		if (!bReady)
		{
			return;
		}
		int64 Last = -100000;
		MarketSteps.Find(PlayerIndex, Last);
		if (Step - Last < 400)
		{
			return;
		}
		TArray<int> Prices;
		if (!HOLAIOrder::ReadAIMarketBook(Prices))
		{
			return;
		}
		FHOLMarketBook Book;
		Book.Prices = Prices;
		const TArray<float> Spend = HOLAINeeds::SpendOf(Summary, Data);
		TArray<int> Stock;
		TArray<int> Wanted;
		for (int Resource = 0; Resource < 4; Resource++)
		{
			Stock.Add(HOLAIOpening::PartOf(Summary, Resource).Stock);
			Wanted.Add(int(Spend[Resource]));
		}
		const FHOLAIMarketChoice Choice = HOLAIMarket::Choose(HOLMarket::DefaultSettings(), Book, FHOLAIMarketSettings(), Stock, Wanted, true, int(Summary.Level));
		if (!Choice.bTrade)
		{
			return;
		}
		MarketSteps.Add(PlayerIndex, Step);
		if (HOLAIOrder::IssueAIMarketOrder(PlayerIndex, MarketAt, Choice.Resource, Choice.Lots, Choice.bBuy))
		{
			const FString Side = Choice.bBuy ? "buy" : "sell";
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: Market {Side} {Choice.Lots} lots of resource {Choice.Resource} ({Choice.Reason})");
		}
	}

	// The Market's construction (MK-Q3 C, D605): Hard only builds one, at the tier where it opens, when a need has been missing for more than a
	// minute (HOLAIMarket::WantsMarket); behind the centre, away from the enemy; one Peasant sent, not one already sent to a site. Returns that Peasant (-1: none).
	int ThinkMarketBuild(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		bool bHasMarket = false;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			bHasMarket = bHasMarket || Summary.Buildings[Index].TypeName == n"Market";
		}
		const TArray<float> Spend = HOLAINeeds::SpendOf(Summary, Data);
		TArray<int> Stock;
		TArray<int> Wanted;
		for (int Resource = 0; Resource < 4; Resource++)
		{
			Stock.Add(HOLAIOpening::PartOf(Summary, Resource).Stock);
			Wanted.Add(int(Spend[Resource]));
		}
		FHOLAIMarketBuildMemory Memory;
		MarketBuilds.Find(PlayerIndex, Memory);
		const bool bWants = HOLAIMarket::WantsMarket(FHOLAIMarketSettings(), Memory, Stock, Wanted, Data.GameSeconds, int(Summary.Level), Summary.Tier, bHasMarket);
		MarketBuilds.Add(PlayerIndex, Memory);
		FHOLAITypeFigures Figures;
		if (!bWants || !Summary.bHasCentre || !HOLAIOrder::ReadAIBuildingFigures(n"Market", Figures) || Summary.Wood.Stock < Figures.CostWood)
		{
			return -1;
		}
		FHOLAIBuilders Sent;
		SentBuilders.Find(PlayerIndex, Sent);
		const int Builder = HOLAIOpening::PickBuilder(Summary, Sent.Ids);
		if (Builder < 0 || Summary.PeasantIds.Num() < Data.MinPeasantsToBuild || HOLAIOpening::SitesUnderWay(Summary) >= Data.MaxSites)
		{
			return -1;
		}
		FVector Spot;
		if (!HOLAIOrder::FindAIPlacement(PlayerIndex, n"Market", Summary.CentreLocation - HOLAIOpening::TowardEnemy(Summary) * Data.AwayDistance, Data.Rings, Spot))
		{
			LogBuildOnce(PlayerIndex, Step, "no spot for Market");
			return -1;
		}
		TArray<int> Builders;
		Builders.Add(Builder);
		if (!HOLAIOrder::IssueAIPlaceOrder(PlayerIndex, n"Market", Spot, Builders))
		{
			LogBuildOnce(PlayerIndex, Step, "build Market refused");
			return -1;
		}
		Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: build Market at ({Spot.X}, {Spot.Y}) by #{Builder} (a need missing for over a minute)");
		Sent.Ids.Add(Builder);
		SentBuilders.Add(PlayerIndex, Sent);
		return Builder;
	}

	// The Siege Workshop's construction (S6, provisional, HOLAISiege::WantsWorkshop): Hard only builds one, from the tier where it opens, with a first army
	// and an enemy centre to break; behind the centre like the Market; one Peasant sent, not one already sent to a site. Returns that Peasant (-1: none).
	int ThinkSiegeBuild(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		bool bHasWorkshop = false;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			bHasWorkshop = bHasWorkshop || Summary.Buildings[Index].TypeName == n"SiegeWorkshop";
		}
		FHOLAITypeFigures Figures;
		if (!Summary.bHasCentre || !HOLAIOrder::ReadAIBuildingFigures(n"SiegeWorkshop", Figures))
		{
			return -1;
		}
		if (!HOLAISiege::WantsWorkshop(FHOLAISiegeSettings(), int(Summary.Level), Summary.Tier, bHasWorkshop, Summary.bHasEnemyCentre, Summary.Army.Num(),
			Summary.Wood.Stock, Figures.CostWood))
		{
			return -1;
		}
		FHOLAIBuilders Sent;
		SentBuilders.Find(PlayerIndex, Sent);
		const int Builder = HOLAIOpening::PickBuilder(Summary, Sent.Ids);
		if (Builder < 0 || Summary.PeasantIds.Num() < Data.MinPeasantsToBuild || HOLAIOpening::SitesUnderWay(Summary) >= Data.MaxSites)
		{
			return -1;
		}
		FVector Spot;
		if (!HOLAIOrder::FindAIPlacement(PlayerIndex, n"SiegeWorkshop", Summary.CentreLocation - HOLAIOpening::TowardEnemy(Summary) * Data.AwayDistance, Data.Rings, Spot))
		{
			LogBuildOnce(PlayerIndex, Step, "no spot for SiegeWorkshop");
			return -1;
		}
		TArray<int> Builders;
		Builders.Add(Builder);
		if (!HOLAIOrder::IssueAIPlaceOrder(PlayerIndex, n"SiegeWorkshop", Spot, Builders))
		{
			LogBuildOnce(PlayerIndex, Step, "build SiegeWorkshop refused");
			return -1;
		}
		Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: build SiegeWorkshop at ({Spot.X}, {Spot.Y}) by #{Builder} (Hard, an army of {Summary.Army.Num()})");
		Sent.Ids.Add(Builder);
		SentBuilders.Add(PlayerIndex, Sent);
		return Builder;
	}

	// The engines (S6, provisional, HOLAISiege::ChooseEngine): a finished Siege Workshop with an empty queue queues a Mangonel (tier 2) or a Ram (tier 1),
	// a short train. The engines are units without a gathering capacity, so they are in Summary.Army: the attack wave takes them (the Ram only
	// strikes buildings, D614); they are not in the rules' figures, so the power ratio counts them for nothing.
	void ThinkSiegeProduce(int PlayerIndex, int64 Step, const FHOLAISummary& Summary)
	{
		FVector WorkshopAt;
		bool bFinished = false;
		int Queued = 0;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			const FHOLAIBuilding Each = Summary.Buildings[Index];
			if (Each.TypeName == n"SiegeWorkshop" && Each.State == EHOLConstructionState::Finished)
			{
				WorkshopAt = Each.Location;
				bFinished = true;
				Queued = Each.Queue.Num();
				break;
			}
		}
		if (!bFinished)
		{
			return;
		}
		int Rams = 0;
		int Mangonels = 0;
		for (int Index = 0; Index < Summary.Army.Num(); Index++)
		{
			Rams += Summary.Army[Index].Type == n"Ram" ? 1 : 0;
			Mangonels += Summary.Army[Index].Type == n"Mangonel" ? 1 : 0;
		}
		FHOLAITypeFigures RamFigures;
		FHOLAITypeFigures MangonelFigures;
		HOLAIOrder::ReadAIUnitFigures(n"Ram", RamFigures);
		HOLAIOrder::ReadAIUnitFigures(n"Mangonel", MangonelFigures);
		const bool bCanPayRam = Summary.Wood.Stock >= RamFigures.CostWood && Summary.Gold.Stock >= RamFigures.CostGold;
		const bool bCanPayMangonel = Summary.Wood.Stock >= MangonelFigures.CostWood && Summary.Gold.Stock >= MangonelFigures.CostGold;
		const FHOLAIEngineChoice Choice = HOLAISiege::ChooseEngine(FHOLAISiegeSettings(), FHOLAIEngineSettings(), int(Summary.Level), Summary.Tier, true, Queued, Rams, Mangonels,
			bCanPayRam, bCanPayMangonel);
		if (Choice.bQueue && HOLAIOrder::IssueAIProduceOrder(PlayerIndex, WorkshopAt, Choice.Type))
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: queue a {Choice.Type} at the SiegeWorkshop");
		}
	}

	// The Stable's construction (C1, D672, provisional, HOLAICavalry::WantsStable; NOT COMPILED, NOT RUN): every level builds one, from the tier where it opens, with
	// a first army and an enemy centre to strike; on the enemy side of the centre like the other military buildings; one Peasant sent, not one already sent to a
	// site. Returns that Peasant (-1: none).
	int ThinkCavalryBuild(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		bool bHasStable = false;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			bHasStable = bHasStable || Summary.Buildings[Index].TypeName == n"Stable";
		}
		FHOLAITypeFigures Figures;
		if (!Summary.bHasCentre || !HOLAIOrder::ReadAIBuildingFigures(n"Stable", Figures))
		{
			return -1;
		}
		const int Level = int(HOLAILives::Played(Summary.Level, Data.GameSeconds, HOLAIArmy::DefaultData().Lives));
		if (!HOLAICavalry::WantsStable(FHOLAICavalrySettings(), Level, Summary.Tier, bHasStable, Summary.bHasEnemyCentre, Summary.Army.Num(), Summary.Wood.Stock,
			Figures.CostWood))
		{
			return -1;
		}
		FHOLAIBuilders Sent;
		SentBuilders.Find(PlayerIndex, Sent);
		const int Builder = HOLAIOpening::PickBuilder(Summary, Sent.Ids);
		if (Builder < 0 || Summary.PeasantIds.Num() < Data.MinPeasantsToBuild || HOLAIOpening::SitesUnderWay(Summary) >= Data.MaxSites)
		{
			return -1;
		}
		FVector Spot;
		if (!HOLAIOrder::FindAIPlacement(PlayerIndex, n"Stable", HOLAIOpening::MilitaryBuildingAnchor(Summary, Data), Data.Rings, Spot))
		{
			LogBuildOnce(PlayerIndex, Step, "no spot for Stable");
			return -1;
		}
		TArray<int> Builders;
		Builders.Add(Builder);
		if (!HOLAIOrder::IssueAIPlaceOrder(PlayerIndex, n"Stable", Spot, Builders))
		{
			LogBuildOnce(PlayerIndex, Step, "build Stable refused");
			return -1;
		}
		Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: build Stable at ({Spot.X}, {Spot.Y}) by #{Builder} (level {Level}, an army of {Summary.Army.Num()})");
		Sent.Ids.Add(Builder);
		SentBuilders.Add(PlayerIndex, Sent);
		return Builder;
	}

	// The Watch Tower's construction (point 7, provisional, HOLAITower::WantsTower): Easy one, Normal one, Hard two (finished or under way), with a first army and an enemy
	// centre; on the enemy side of the centre like the other military buildings; one Peasant sent, not one already sent to a site. Returns that Peasant (-1: none).
	int ThinkTowerBuild(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		int Towers = 0;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			if (Summary.Buildings[Index].TypeName == n"TowerWood")
			{
				Towers++;
			}
		}
		FHOLAITypeFigures Figures;
		if (!Summary.bHasCentre || !HOLAIOrder::ReadAIBuildingFigures(n"TowerWood", Figures))
		{
			return -1;
		}
		const int Level = int(HOLAILives::Played(Summary.Level, Data.GameSeconds, HOLAIArmy::DefaultData().Lives));
		if (!HOLAITower::WantsTower(FHOLAITowerSettings(), Level, Summary.Tier, Towers, Summary.bHasEnemyCentre, Summary.Army.Num(), Summary.Wood.Stock,
			Figures.CostWood))
		{
			return -1;
		}
		FHOLAIBuilders Sent;
		SentBuilders.Find(PlayerIndex, Sent);
		const int Builder = HOLAIOpening::PickBuilder(Summary, Sent.Ids);
		if (Builder < 0 || Summary.PeasantIds.Num() < Data.MinPeasantsToBuild || HOLAIOpening::SitesUnderWay(Summary) >= Data.MaxSites)
		{
			return -1;
		}
		FVector Spot;
		if (!HOLAIOrder::FindAIPlacement(PlayerIndex, n"TowerWood", HOLAIOpening::TowerAnchor(Summary, Data), Data.Rings, Spot))
		{
			LogBuildOnce(PlayerIndex, Step, "no spot for TowerWood");
			return -1;
		}
		TArray<int> Builders;
		Builders.Add(Builder);
		if (!HOLAIOrder::IssueAIPlaceOrder(PlayerIndex, n"TowerWood", Spot, Builders))
		{
			LogBuildOnce(PlayerIndex, Step, "build TowerWood refused");
			return -1;
		}
		Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: build TowerWood at ({Spot.X}, {Spot.Y}) by #{Builder} (level {Level}, {Towers} already, an army of {Summary.Army.Num()})");
		Sent.Ids.Add(Builder);
		SentBuilders.Add(PlayerIndex, Sent);
		return Builder;
	}

	// The Forge's construction (prio:253 (2), D696, HOLAIForge::WantsForge): every level builds one Forge from tier 1, which opens the Forge technologies of HOLAITech.as;
	// behind the centre like the Market; one Peasant sent, not one already sent to a site. Returns that Peasant (-1: none).
	int ThinkForgeBuild(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		FHOLAITypeFigures Figures;
		if (!Summary.bHasCentre || !HOLAIOrder::ReadAIBuildingFigures(n"Forge", Figures) || !HOLAIForge::WantsForge(FHOLAIForgeSettings(), Summary, Figures.CostWood))
		{
			return -1;
		}
		FHOLAIBuilders Sent;
		SentBuilders.Find(PlayerIndex, Sent);
		const int Builder = HOLAIOpening::PickBuilder(Summary, Sent.Ids);
		if (Builder < 0 || Summary.PeasantIds.Num() < Data.MinPeasantsToBuild || HOLAIOpening::SitesUnderWay(Summary) >= Data.MaxSites)
		{
			return -1;
		}
		FVector Spot;
		if (!HOLAIOrder::FindAIPlacement(PlayerIndex, n"Forge", Summary.CentreLocation - HOLAIOpening::TowardEnemy(Summary) * Data.AwayDistance, Data.Rings, Spot))
		{
			LogBuildOnce(PlayerIndex, Step, "no spot for Forge");
			return -1;
		}
		TArray<int> Builders;
		Builders.Add(Builder);
		if (!HOLAIOrder::IssueAIPlaceOrder(PlayerIndex, n"Forge", Spot, Builders))
		{
			LogBuildOnce(PlayerIndex, Step, "build Forge refused");
			return -1;
		}
		Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: build Forge at ({Spot.X}, {Spot.Y}) by #{Builder} (level {int(Summary.Level)}, wood {Summary.Wood.Stock})");
		Sent.Ids.Add(Builder);
		SentBuilders.Add(PlayerIndex, Sent);
		return Builder;
	}

	// The entrance bottleneck (prio:253 (2), D1093, HOLAIRamparts::PlanEntrance / WantsEntrance / IssueEntrance): one Peasant lays the gate and the wall pieces of the
	// segments toward the enemy centre, once. Returns that Peasant (-1: none).
	int ThinkEntranceBuild(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		if (!Summary.bHasCentre || !Summary.bHasEnemyCentre || int(Summary.Level) < 1 || int(Summary.Level) > 3)
		{
			return -1;
		}
		const int SubDivision = HOLWallLine::SubDivision();
		FIntPoint MapMin;
		FIntPoint MapMax;
		TArray<FIntPoint> Occupied;
		const double Tile = HOLConstructionRead::GetWallLineWorldAtPitch(SubDivision, MapMin, MapMax, Occupied);
		// D1106: hol.AI.EntranceBlocked 0 keeps the old behaviour; otherwise the gate is the one of this slot's try (shifted along the wall after a refusal), none once given up.
		const int BlockedMode = HOLAIRamparts::EntranceBlockedMode();
		int Try = 0;
		if (BlockedMode != 0 && EntranceTries.Find(PlayerIndex, Try) && Try < 0)
		{
			return -1;
		}
		const FHOLAIEntrancePlan Plan = HOLAIRamparts::PlanEntranceShifted(Summary, Tile, SubDivision, BlockedMode != 0 ? Try : 0);
		if (!Plan.bOk)
		{
			return -1;
		}
		const FHOLAIEntrancePieces Pieces = HOLAIRamparts::EntrancePieces(Plan, Tile, SubDivision);
		FHOLAITypeFigures WallFigures;
		FHOLAITypeFigures GateFigures;
		if (!HOLAIOrder::ReadAIBuildingFigures(n"Palisade", WallFigures) || !HOLAIOrder::ReadAIBuildingFigures(HOLWallLine::GateTypeName(), GateFigures))
		{
			return -1;
		}
		// Each piece is its own order, paid at the full price of the piece (seen in the log: 5 wood per Palisade foundation), not at the line's percentage.
		const int WoodNeeded = Pieces.Walls.Num() * WallFigures.CostWood + GateFigures.CostWood;
		if (!HOLAIRamparts::WantsEntrance(int(Summary.Level), Summary.Tier, Plan, HOLAIRamparts::HasEntrance(PlayerIndex, Summary, Plan.GatePoint, Tile), Summary.Wood.Stock, WoodNeeded))
		{
			return -1;
		}
		FHOLAIBuilders Sent;
		SentBuilders.Find(PlayerIndex, Sent);
		const int Builder = HOLAIOpening::PickBuilder(Summary, Sent.Ids);
		if (Builder < 0 || Summary.PeasantIds.Num() < Data.MinPeasantsToBuild || HOLAIOpening::SitesUnderWay(Summary) >= Data.MaxSites)
		{
			return -1;
		}
		if (BlockedMode != 0)
		{
			// D1106: the gate is tested BEFORE any wall piece; refused (rocks: off the navmesh), nothing is laid and the next think tries the next gate (mode 1) or never again (mode 2).
			const int Refusal = HOLAIOrder::CheckAIPlacement(PlayerIndex, HOLWallLine::GateTypeName(), Pieces.Gate, Pieces.bAlongX ? 0.0f : 90.0f);
			if (Refusal != 0)
			{
				const int NextTry = HOLAIRamparts::EntranceTryAfter(BlockedMode, Try, true);
				EntranceTries.Add(PlayerIndex, NextTry);
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: entrance gate refused at ({Plan.GatePoint.X}, {Plan.GatePoint.Y}) (refusal {Refusal}, try {Try}): nothing laid, next try {NextTry} (-1 = given up)");
				return -1;
			}
		}
		TArray<int> Builders;
		Builders.Add(Builder);
		const int Ordered = HOLAIRamparts::IssueEntrance(PlayerIndex, Pieces, Builders);
		if (Ordered <= 0)
		{
			LogBuildOnce(PlayerIndex, Step, "build entrance refused");
			return -1;
		}
		Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: build entrance at ({Plan.GatePoint.X}, {Plan.GatePoint.Y}) by #{Builder}: {Ordered} piece(s) of {Pieces.Walls.Num() + 1} (level {int(Summary.Level)}, wood {Summary.Wood.Stock})");
		Sent.Ids.Add(Builder);
		SentBuilders.Add(PlayerIndex, Sent);
		return Builder;
	}

	// The Dawn AI's tier 1 lane (D961, SAURON-2210, PROVISIONAL until the simulations): the same rule as the player's click on the seat's state of the board.
	void ThinkSpecialization(int PlayerIndex, int64 Step, const FHOLAISummary& Summary)
	{
		UHOLSpecializationBoardScript Seats = UHOLSpecializationBoardScript::Get();
		if (Seats == nullptr)
		{
			return;
		}
		const int Answer = HOLAISpecialization::Think(Seats.StateOf(PlayerIndex), FHOLAISpecializationSettings(), EHOLFaction(Seats.SeatFactionOf(PlayerIndex)), Summary.Level, Summary.Tier, HOLSpecializationRead::IsForumCompleteForSlot(PlayerIndex));
		if (Answer != HOLAISpecialization::NoCall)
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: starts its tier 1 lane (level {int(Summary.Level)}), answer {Answer}");
		}
	}
	// The Dawn's Field Chapel (ELROND-1455, HOLAIChapel::WantsChapel, NOT COMPILED, NOT RUN): when the seat's specialization read opens it (option B at tier 1) and the wood is there,
	// one Peasant places it on the military side like the Watch Tower. Returns that Peasant (-1: none).
	int ThinkChapelBuild(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		UHOLSpecializationBoardScript Seats = UHOLSpecializationBoardScript::Get();
		FHOLAITypeFigures Figures;
		if (Seats == nullptr || !Summary.bHasCentre || !HOLAIOrder::ReadAIBuildingFigures(n"FieldChapel", Figures))
		{
			return -1;
		}
		int Chapels = 0;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			if (Summary.Buildings[Index].TypeName == n"FieldChapel")
			{
				Chapels++;
			}
		}
		if (!HOLAIChapel::WantsChapel(FHOLAIChapelSettings(), EHOLFaction(Seats.SeatFactionOf(PlayerIndex)), Seats.SeatView(PlayerIndex), Chapels, Summary.bHasCentre, Summary.Wood.Stock, Figures.CostWood))
		{
			return -1;
		}
		FHOLAIBuilders Sent;
		SentBuilders.Find(PlayerIndex, Sent);
		const int Builder = HOLAIOpening::PickBuilder(Summary, Sent.Ids);
		if (Builder < 0 || Summary.PeasantIds.Num() < Data.MinPeasantsToBuild || HOLAIOpening::SitesUnderWay(Summary) >= Data.MaxSites)
		{
			return -1;
		}
		FVector Spot;
		if (!HOLAIOrder::FindAIPlacement(PlayerIndex, n"FieldChapel", HOLAIOpening::MilitaryBuildingAnchor(Summary, Data), Data.Rings, Spot))
		{
			LogBuildOnce(PlayerIndex, Step, "no spot for FieldChapel");
			return -1;
		}
		TArray<int> Builders;
		Builders.Add(Builder);
		if (!HOLAIOrder::IssueAIPlaceOrder(PlayerIndex, n"FieldChapel", Spot, Builders))
		{
			LogBuildOnce(PlayerIndex, Step, "build FieldChapel refused");
			return -1;
		}
		Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: build FieldChapel at ({Spot.X}, {Spot.Y}) by #{Builder} ({Chapels} already, wood {Summary.Wood.Stock})");
		Sent.Ids.Add(Builder);
		SentBuilders.Add(PlayerIndex, Sent);
		return Builder;
	}

	// The cavalry (C1, D672, provisional, HOLAICavalry::ChooseCavalry; NOT COMPILED, NOT RUN): a finished Stable with an empty queue queues a Light Cavalry while the
	// train of the level is short (2 Easy, 4 Normal, 6 Hard). The cavalry is in Summary.Army (no gathering capacity): the regrouping and the attack wave take it.
	void ThinkCavalryProduce(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		FVector StableAt;
		bool bFinished = false;
		int Queued = 0;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			const FHOLAIBuilding Each = Summary.Buildings[Index];
			if (Each.TypeName == n"Stable" && Each.State == EHOLConstructionState::Finished)
			{
				StableAt = Each.Location;
				bFinished = true;
				Queued = Each.Queue.Num();
				break;
			}
		}
		if (!bFinished)
		{
			return;
		}
		FHOLAITypeFigures Unit;
		HOLAIOrder::ReadAIUnitFigures(n"LightCavalry", Unit);
		const bool bCanPay = Unit.Health > 0 && Summary.Food.Stock >= Unit.CostFood && Summary.Wood.Stock >= Unit.CostWood && Summary.Stone.Stock >= Unit.CostStone
			&& Summary.Gold.Stock >= Unit.CostGold;
		const bool bRoom = Summary.bHasPopulation && HOLAIOpening::PlacesLeft(Summary) >= Math::Max(1, Unit.Population);
		const int Level = int(HOLAILives::Played(Summary.Level, Data.GameSeconds, HOLAIArmy::DefaultData().Lives));
		const FHOLAICavalryChoice Choice = HOLAICavalry::ChooseCavalry(FHOLAICavalrySettings(), FHOLAICavalryTrain(), Level, true, Queued,
			HOLAIArmy::CountOfType(Summary, n"LightCavalry"), bCanPay, bRoom);
		if (Choice.bQueue && HOLAIOrder::IssueAIProduceOrder(PlayerIndex, StableAt, Choice.Type))
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: queue a {Choice.Type} at the Stable (level {Level})");
		}
	}

	// The army's orders (IA2.5, IA2.6). The assembly point is the soldiers' rally point. When the rules want the defence (enemy soldiers
	// within the defence radius of the base, the army not far behind them), every soldier attack-moves toward the threat, the orders sent
	// again every few seconds; it ends after a quiet delay. At home, the idle soldiers far from the point attack-move back to it (a fight
	// on the way). The attack wave (HOLAIArmy::UpdateWave) goes out when the rules allow and the army is ahead, and falls back to the
	// point (a move, not an attack-move) when the ratio near it collapses; while it is out the defence and the regrouping order the
	// soldiers at home only, unless the threat is strong (AttackRecallCount enemies): then the wave is called back.
	void ThinkArmy(int PlayerIndex, int64 Step, const FHOLAISummary& FullSummary, const FHOLAIOpeningData& Data)
	{
		const float Now = Data.GameSeconds;
		FHOLAIDefence State;
		Defences.Find(PlayerIndex, State);
		FHOLAIWave Wave;
		Waves.Find(PlayerIndex, Wave);
		// The relays (R6, RQ3 = B, D589: hol.AI.RelayMode, default B): a detachment (or the whole army) goes to take them; its soldiers are left out
		// of the army the other rules see below (defence, regrouping, waves) while it is away.
		// The altar of a volcano site (V11, D639, D640): a squad of the free soldiers goes to hold it or to contest it; left out of the army below.
		// (Held, DisconnectInProgress.md D717: no altar squad and no relay detachment, the army stays home.)
		const bool bHolding = IsHeld(PlayerIndex);
		bool bAltarStrike = false;
		FHOLAISummary NoAltar = FullSummary;
		if (HOLAIHold::Allows(bHolding, EHOLAIHoldPart::Altar))
		{
			NoAltar = ThinkAltar(PlayerIndex, Step, FullSummary, Data, Wave, State, bAltarStrike);
		}
		FHOLAISummary Summary = NoAltar;
		if (HOLAIHold::Allows(bHolding, EHOLAIHoldPart::Relays))
		{
			Summary = ThinkRelays(PlayerIndex, Step, NoAltar, Data, Wave, State);
		}
		const FVector Assembly = HOLAIOpening::RallyPointOf(Summary, Data);
		const FHOLAIThreat Whole = HOLAIArmy::Threat(Summary, Data.Army);
		const FHOLAISummary Rest = HOLAIArmy::WithoutWave(Summary, Wave);
		const FHOLAIThreat Threat = HOLAIArmy::Threat(Rest, Data.Army);
		const bool bWas = State.bDefending;
		// IA4 (D579): the forum attacked is weighed by the level; every situation is written down (lives, ratio, decision); Easy sends the army whatever the ratio.
		// The slot's level (D422) is read from its config into the summary (C++ Read, D579).
		const EHOLAIDifficulty Level = HOLAILives::Played(Summary.Level, Now, Data.Army.Lives);
		if (!LevelLogged.Contains(PlayerIndex))
		{
			LevelLogged.Add(PlayerIndex, true);
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: level {HOLAIForum::LevelName(Summary.Level)}");
		}
		EHOLAIDifficulty Played = Level;
		if (!LevelsNow.Find(PlayerIndex, Played) || Played != Level)
		{
			LevelsNow.Add(PlayerIndex, Level);
			if (Summary.Level == EHOLAIDifficulty::Evolving)
			{
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: evolving, plays {HOLAIForum::LevelName(Level)} now");
			}
		}
		const FHOLAIForumSituation Situation = HOLAIForum::Judge(Rest, Data.Army, Threat, Level);
		FHOLAIForumLogged Logged;
		ForumLogged.Find(PlayerIndex, Logged);
		if (HOLAIForum::ShouldLog(Logged, Situation))
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: {HOLAIForum::Describe(Situation, Level)}");
		}
		ForumLogged.Add(PlayerIndex, Logged);
		// The feint (Normal): falls back, goes round, then the rules meet the attackers; the life let go (Hard): the army is held back.
		FHOLAIFeintMemory Feint;
		Feints.Find(PlayerIndex, Feint);
		const FHOLAISummary Soldiers = HOLAIArmy::WithoutWave(Summary, Wave);
		const FHOLAIFeintStep FeintNow = HOLAILives::FeintStep(Feint, Soldiers, Data.Army, Threat, Situation, Now);
		Feints.Add(PlayerIndex, Feint);
		if (FeintNow.bPhaseChanged)
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: feint, phase {int(Feint.Phase)} (1 back, 2 round, 3 strike), {Soldiers.Army.Num()} soldiers");
		}
		if (FeintNow.MoveIds.Num() > 0 && !HOLAIOrder::IssueAIMoveOrder(PlayerIndex, FeintNow.MoveIds, FeintNow.Where))
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: feint order refused");
		}
		const bool bHeld = HOLAILives::ArmyHeld(Situation, FeintNow);
		HOLAIArmy::UpdateDefence(State, (HOLAIArmy::ShouldDefend(Rest, Data.Army, Threat, Assembly) && !bHeld) || HOLAIForum::DefendAnyway(Situation, Threat), Now, Data.Army);
		FHOLAISnipeMemory SnipeMemory;
		Snipes.Find(PlayerIndex, SnipeMemory);
		const TArray<FHOLAISnipe> Sniped = HOLAILives::SnipeOrders(SnipeMemory, Soldiers, Data.Army, Situation, Now);
		Snipes.Add(PlayerIndex, SnipeMemory);
		for (int Each = 0; Each < Sniped.Num(); Each++)
		{
			TArray<int> One;
			One.Add(Sniped[Each].SoldierId);
			if (HOLAIOrder::IssueAIAttackUnitOrder(PlayerIndex, One, Sniped[Each].TargetId))
			{
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: soldier {Sniped[Each].SoldierId} snipes enemy {Sniped[Each].TargetId}");
			}
		}
		ThinkRage(PlayerIndex, Step, FullSummary, Data);
		ThinkKnightChallenge(PlayerIndex, Step, FullSummary, Data);
		ThinkPowers(PlayerIndex, Step, FullSummary, Data);
		ThinkGarrison(PlayerIndex, Step, Level, FullSummary);
		ThinkRamparts(PlayerIndex, Step, FullSummary);
		if (State.bDefending != bWas)
		{
			const FString Change = State.bDefending ? "defence begins" : "defence ends, home";
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: {Change} ({Threat.Count} enemies, ratio {Threat.Ratio})");
		}

		// The wave: launched, kept on its way, called back or over.
		FHOLAIForumMemory Rebuild;
		Rebuilds.Find(PlayerIndex, Rebuild);
		// Hard (D579): the life is let go and the army is enough to crush the attacker's home: the wave goes now, and is not called back by the
		// enemies at our base (it went on purpose).
		if (Wave.Phase == EHOLAIWavePhase::Home)
		{
			Wave.bPunishing = false;
		}
		// Q-ia-autel-diversion = B (hol.AI.AltarStrikeBack): a big army of an adversary on the altar, the camp is bare: Hard goes now, the same way
		// (the cooldown and a soldier at least still count; the ratio and the minimum time do not).
		Wave.bForce = (Situation.Call == EHOLAILifeCall::Let || bAltarStrike) && Wave.Phase == EHOLAIWavePhase::Home;
		if (bAltarStrike && Wave.bForce && Now >= Wave.NextLaunch)
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: altar strike back: an army holds the altar, its camp is bare, the wave goes now");
		}
		const bool bRecall = HOLAIForum::WaveRecalled(Summary, Data.Army, Whole, Situation) && !Wave.bPunishing;
		const FHOLAIWaveStep Wave_ = HOLAIHold::WaveStep(bHolding, Wave, Summary, Data.Army, State.bDefending, bRecall, Assembly, Now);
		if (Wave_.bLaunched)
		{
			if (Wave.bPunishing)
			{
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: punishes the attacker's home, the life is let go");
			}
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: attack launched with {Wave_.Left} soldiers, ratio {Wave_.Ratio}, toward ({Wave_.AttackTarget.X}, {Wave_.AttackTarget.Y})");
		}
		if (Wave_.bRetreat)
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: retreat: ratio {Wave_.Ratio}, {Wave_.Left} left");
		}
		if (Wave_.bOver || Wave_.bHome)
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: wave over, home");
		}
		NoteTutorialWave(PlayerIndex, Step, Summary.Level, Wave_);
		if (Wave_.AttackIds.Num() > 0 || Wave_.HoldIds.Num() > 0)
		{
			// ELROND-0900 instrumentation (rule 3g): which soldiers the wave orders again, and which it stops in place.
			FString AttackText;
			for (int Shown = 0; Shown < Wave_.AttackIds.Num(); Shown++)
			{
				AttackText += f" {Wave_.AttackIds[Shown]}";
			}
			FString HoldText;
			for (int Shown = 0; Shown < Wave_.HoldIds.Num(); Shown++)
			{
				HoldText += f" {Wave_.HoldIds[Shown]}";
			}
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: wave orders attack-move [{AttackText} ] hold [{HoldText} ]");
		}
		if (Wave_.AttackIds.Num() > 0 && !HOLAIOrder::IssueAIAttackMoveOrder(PlayerIndex, Wave_.AttackIds, Wave_.AttackTarget))
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: wave order refused");
		}
		for (int Held = 0; Held < Wave_.HoldIds.Num(); Held++)
		{
			TArray<int> One;
			One.Add(Wave_.HoldIds[Held]);
			HOLAIOrder::IssueAIMoveOrder(PlayerIndex, One, Wave_.HoldPoints[Held]);
		}
		if (Wave_.MoveIds.Num() > 0 && !HOLAIOrder::IssueAIMoveOrder(PlayerIndex, Wave_.MoveIds, Assembly))
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: retreat order refused");
		}
		Waves.Add(PlayerIndex, Wave);

		// The soldiers at home (the whole army when no wave is out).
		const FHOLAISummary Home = HOLAIArmy::WithoutWave(Summary, Wave);
		if (State.bDefending)
		{
			const TArray<int> Ids = HOLAIArmy::DefenceOrders(State, Home, Data.Army, Threat, Now);
			if (Ids.Num() > 0 && HOLAIOrder::IssueAIAttackMoveOrder(PlayerIndex, Ids, Threat.Location))
			{
				int Count = 0;
				DefenceCounts.Find(PlayerIndex, Count);
				DefenceCounts.Add(PlayerIndex, Count + 1);
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: defend with {Ids.Num()} soldiers toward ({Threat.Location.X}, {Threat.Location.Y})");
			}
		}
		else
		{
			// (Not while the army is held back, D579: the feint's retreat and the soldiers kept out of the fight are not sent back to the assembly
			// point, which stands by the attackers: found in a real game, the regroup order undid the feint's first order in the same thought.)
			const TArray<int> Ids = HOLAILives::RegroupUnlessHeld(State, Home, Data.Army, Assembly, bHeld, Now);
			if (Ids.Num() > 0 && HOLAIOrder::IssueAIAttackMoveOrder(PlayerIndex, Ids, Assembly))
			{
				int Count = 0;
				RegroupCounts.Find(PlayerIndex, Count);
				RegroupCounts.Add(PlayerIndex, Count + 1);
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: regroup {Ids.Num()} soldiers to ({Assembly.X}, {Assembly.Y})");
			}
		}
		Defences.Add(PlayerIndex, State);

		// The Peasants near an enemy soldier run to the centre (IA2.6f); once there they are idle and the brain sends them to work again.
		FHOLAIFlight Flight;
		Flights.Find(PlayerIndex, Flight);
		// A Peasant that wins its duel against a weakened soldier near it finishes it off instead (IA4, D572).
		const FHOLAISummary CalmSummary = HOLAIForum::Calm(Summary, Rebuild);
		const TArray<FHOLAIStrike> Strikes = HOLAIArmy::StrikeOrders(Flight, CalmSummary, Data.Army, Now);
		for (int Each = 0; Each < Strikes.Num(); Each++)
		{
			TArray<int> One;
			One.Add(Strikes[Each].PeasantId);
			if (HOLAIOrder::IssueAIAttackUnitOrder(PlayerIndex, One, Strikes[Each].TargetId))
			{
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: Peasant {Strikes[Each].PeasantId} finishes soldier {Strikes[Each].TargetId} off");
			}
		}
		const TArray<int> Runners = HOLAIArmy::FleeOrders(Flight, CalmSummary, Data.Army, Now);
		Flights.Add(PlayerIndex, Flight);
		// Normal that knows it loses keeps its economy: the Peasants run to the refuge, not to the attacked centre (HOLAILives::FleeTarget).
		const FVector FleeTo = HOLAILives::FleeTarget(Summary, Data.Army, Situation, Threat);
		if (Runners.Num() > 0 && Summary.bHasCentre && HOLAIOrder::IssueAIMoveOrder(PlayerIndex, Runners, FleeTo))
		{
			const FString Where = (FleeTo - Summary.CentreLocation).Size() < 1.f ? "the centre" : "the refuge";
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: {Runners.Num()} Peasants run to {Where}");
		}
	}

	// The AI and the altar (V11): see Script/AI/HOLAIAltar.as. Returns the summary without the squad. Nothing without a lit altar (no site in the map, no Catastrophe).
	FHOLAISummary ThinkAltar(int PlayerIndex, int64 Step, const FHOLAISummary& FullSummary, const FHOLAIOpeningData& Data, const FHOLAIWave& Wave, const FHOLAIDefence& State, bool& bStrikeBack)
	{
		bStrikeBack = false;
		FHOLAIAltarMemory Memory;
		AltarMemories.Find(PlayerIndex, Memory);
		TArray<FHOLAIAltar> Altars;
		HOLVolcano::ReadAIAltars(PlayerIndex, Altars);
		if (Altars.Num() == 0 && Memory.Ids.Num() == 0)
		{
			return FullSummary;
		}
		const float Now = Data.GameSeconds;
		const EHOLAIDifficulty Level = HOLAILives::Played(FullSummary.Level, Now, Data.Army.Lives);
		const bool bAttacked = HOLAIArmy::Threat(FullSummary, Data.Army).bThreatened || State.bDefending;
		const FVector From = FullSummary.bHasCentre ? FullSummary.CentreLocation : FVector(0, 0, 0);
		FHOLAIAltarData AltarData;
		AltarData.bStrikeBack = HOLVolcano::GetAIAltarStrikeBack();
		const FHOLAIAltarStep Result = HOLAIAltar::Step(Memory, Level, HOLAIArmy::WithoutWave(FullSummary, Wave), Altars, bAttacked, Now, From, AltarData);
		AltarMemories.Add(PlayerIndex, Memory);
		bStrikeBack = Result.bStrikeBack;
		if (Result.Reason.Len() > 0)
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: altar: {Result.Reason}");
		}
		if (Result.MoveIds.Num() > 0 && !HOLAIOrder::IssueAIAttackMoveOrder(PlayerIndex, Result.MoveIds, Result.Where))
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: altar order refused");
		}
		return HOLAIAltar::Without(FullSummary, Memory);
	}

	// The AI and the relays (R6): see Script/AI/HOLAIRelay.as. Returns the summary without the detached soldiers.
	FHOLAISummary ThinkRelays(int PlayerIndex, int64 Step, const FHOLAISummary& FullSummary, const FHOLAIOpeningData& Data, const FHOLAIWave& Wave, const FHOLAIDefence& State)
	{
		FHOLAIRelayMemory Memory;
		RelayMemories.Find(PlayerIndex, Memory);
		Memory.Slot = PlayerIndex;
		const int Mode = HOLRelayRules::GetAIRelayMode();
		TArray<FHOLAIRelay> Relays;
		if (Mode != HOLAIRelay::ModeIgnore || Memory.Ids.Num() > 0)
		{
			HOLRelayRules::ReadAIRelays(Relays);
		}
		if (Relays.Num() == 0 && Memory.Ids.Num() == 0)
		{
			return FullSummary;
		}
		const float Now = Data.GameSeconds;
		const EHOLAIDifficulty Level = HOLAILives::Played(FullSummary.Level, Now, Data.Army.Lives);
		const bool bAttacked = HOLAIArmy::Threat(FullSummary, Data.Army).bThreatened || State.bDefending;
		const FVector From = FullSummary.bHasCentre ? FullSummary.CentreLocation : FVector(0, 0, 0);
		Memory.Busy.Empty();
		if (Step - VolcanoBaitStep < 800)
		{
			Memory.Busy = VolcanoBaitIds;
		}
		const FHOLAIRelayStep Result = HOLAIRelay::Step(Memory, Mode, Level, HOLAIArmy::WithoutWave(FullSummary, Wave), Relays, bAttacked, Now, From, FHOLAIRelayData());
		RelayMemories.Add(PlayerIndex, Memory);
		if (Result.Reason.Len() > 0)
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: relay: {Result.Reason}");
		}
		if (Result.MoveIds.Num() > 0 && !HOLAIOrder::IssueAIAttackMoveOrder(PlayerIndex, Result.MoveIds, Result.Where))
		{
			Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: relay order refused");
		}
		return HOLAIRelay::Without(FullSummary, Memory);
	}
	// The farm block around the slot's centre: the mill and the farms where they fit (FindAIFarmBlock); not active when it
	// does not fit within the rings.
	// The mill or the farms of the planned block that stood and are gone (BlockLoss) get new spots around the refuge (FindAIFarmBlock there);
	// the opening is told that the slot had a mill and has none (the next one goes near the refuge too). Nothing destroyed: the plan as it was.
	FHOLAIFarmPlan RelocateDestroyed(int PlayerIndex, int64 Step, const FHOLAISummary& Summary, FHOLAIOpeningData& Data, FHOLAIFarmPlan Planned)
	{
		FHOLAIFarmPlan Plan = Planned;
		FHOLAIBlockSeen Seen;
		BlockSeens.Find(PlayerIndex, Seen);
		const FHOLAIBlockLoss Loss = HOLAIOpening::BlockLoss(Seen, Summary, Plan);
		Data.bMillLost = Seen.bAnyMill && !HOLAIOpening::HasBuilding(Summary, n"Mill");
		if (Loss.bMill || Loss.Farms.Num() > 0)
		{
			FVector NewMill;
			TArray<FVector> NewFarms;
			if (HOLAIOrder::FindAIFarmBlock(PlayerIndex, HOLAIOpening::RefugeCentreOf(Summary, Data), Data.FarmRings, NewMill, NewFarms))
			{
				HOLAIOpening::RelocateLost(Plan, Seen, Loss, NewMill, NewFarms);
				Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: farm block destroyed (mill {Loss.bMill}, {Loss.Farms.Num()} farms), built again near the refuge ({NewMill.X}, {NewMill.Y})");
			}
			else
			{
				LogBuildOnce(PlayerIndex, Step, "no room near the refuge for the farm block");
			}
		}
		BlockSeens.Add(PlayerIndex, Seen);
		return Plan;
	}

	FHOLAIFarmPlan PlanFarmBlock(int PlayerIndex, const FHOLAISummary& Summary, const FHOLAIOpeningData& Data)
	{
		FHOLAIFarmPlan Plan;
		FVector Mill;
		TArray<FVector> Farms;
		if (!HOLAIOrder::FindAIFarmBlock(PlayerIndex, Summary.CentreLocation, Data.FarmRings, Mill, Farms))
		{
			LogBuildOnce(PlayerIndex, GetStepIndex(), "no room for the farm block");
			return Plan;
		}
		Plan.bActive = true;
		Plan.Mill = Mill;
		Plan.Farms = Farms;
		Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {GetStepIndex()}: farm block planned, mill at ({Mill.X}, {Mill.Y}), {Farms.Num()} farms");
		return Plan;
	}

	// The costs and rates of the data from the type tables (UnitTypes.csv, BuildingTypes.csv), over the values DefaultData holds as
	// a fallback: nothing of the tables is copied in the script any more (IA1.6).
	void ReadFigures(FHOLAIOpeningData& Data, FName Faction)
	{
		FHOLAITypeFigures Figures;
		if (Faction != NAME_None)
		{
			Data.Army.Faction = Faction;
		}
		if (HOLAIOrder::ReadAIUnitFigures(HOLAIWorker::TypeOf(Faction), Figures))
		{
			Data.Peasant = Figures;
		}
		if (HOLAIOrder::ReadAIBuildingFigures(n"House", Figures))
		{
			Data.House = Figures;
		}
		if (HOLAIOrder::ReadAIBuildingFigures(n"Farm", Figures))
		{
			Data.Farm = Figures;
		}
		if (HOLAIOrder::ReadAIBuildingFigures(n"MiningCamp", Figures))
		{
			Data.MiningCamp = Figures;
		}
		for (int Index = 0; Index < Data.Steps.Num(); Index++)
		{
			if (HOLAIOrder::ReadAIBuildingFigures(Data.Steps[Index].Type, Figures))
			{
				Data.Steps[Index].WoodCost = Figures.CostWood;
			}
		}
		for (int Index = 0; Index < Data.ArmySteps.Num(); Index++)
		{
			if (HOLAIOrder::ReadAIBuildingFigures(Data.ArmySteps[Index].Type, Figures))
			{
				Data.ArmySteps[Index].WoodCost = Figures.CostWood;
			}
		}
		HOLAIArmy::LoadFigures(Data.Army);
	}

	// One line every 100 steps (5 s) per slot for the tests of the AI games (quick_check aiduel reads it): population, the queue
	// of the centre, the four stocks, the Peasants and the buildings that matter.
	void LogStatus(int PlayerIndex, int64 Step, const FHOLAISummary& Summary)
	{
		int64 Last = -1000;
		LastStatusStep.Find(PlayerIndex, Last);
		if (Step - Last < 100)
		{
			return;
		}
		LastStatusStep.Add(PlayerIndex, Step);
		int Queued = 0;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			Queued += Summary.Buildings[Index].Queue.Num();
		}
		const int Houses = HOLAIOpening::CountBuildings(Summary, n"House");
		const int Camps = HOLAIOpening::CountBuildings(Summary, n"LumberCamp");
		const int Mills = HOLAIOpening::CountBuildings(Summary, n"Mill");
		const int Farms = HOLAIOpening::CountBuildings(Summary, n"Farm");
		const int Spears = CountOfType(Summary, n"Spearman");
		const int Men = CountOfType(Summary, n"ManAtArms");
		const int Archers = CountOfType(Summary, n"Archer");
		const int Crossbows = CountOfType(Summary, n"Crossbowman");
		const int Barracks = HOLAIOpening::CountBuildings(Summary, n"Barracks");
		const int Ranges = HOLAIOpening::CountBuildings(Summary, n"ArcheryRange");
		const int BarracksQueue = QueueOf(Summary, n"Barracks");
		const int RangeQueue = QueueOf(Summary, n"ArcheryRange");
		FHOLAIDefence Defence;
		Defences.Find(PlayerIndex, Defence);
		int Regroups = 0;
		RegroupCounts.Find(PlayerIndex, Regroups);
		int Meetings = 0;
		DefenceCounts.Find(PlayerIndex, Meetings);
		const FString Stance = Defence.bDefending ? "defend" : "home";
		FHOLAIWave Wave;
		Waves.Find(PlayerIndex, Wave);
		const FString WaveState = Wave.Phase == EHOLAIWavePhase::Out ? "out" : (Wave.Phase == EHOLAIWavePhase::Back ? "back" : "off");
		Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: status pop {Summary.PopulationUsed}/{Summary.PopulationCap} queued {Queued} stock {Summary.Food.Stock} {Summary.Wood.Stock} {Summary.Stone.Stock} {Summary.Gold.Stock} peasants {Summary.PeasantIds.Num()} houses {Houses} camps {Camps} mills {Mills} farms {Farms} army S{Spears} M{Men} A{Archers} C{Crossbows} barracks {Barracks} q{BarracksQueue} range {Ranges} q{RangeQueue} {Stance} regroups {Regroups} defences {Meetings} wave {WaveState} size {HOLAIArmy::WaveSize(Wave, Summary)}");
	}

	// The soldiers of a type alive (the army of the summary: those of the slot that do not gather).
	int CountOfType(const FHOLAISummary& Summary, FName Type)
	{
		int Count = 0;
		for (int Index = 0; Index < Summary.Army.Num(); Index++)
		{
			Count += Summary.Army[Index].Type == Type ? 1 : 0;
		}
		return Count;
	}

	// The units waiting in the queues of the buildings of a type (the one in production included).
	int QueueOf(const FHOLAISummary& Summary, FName Type)
	{
		int Count = 0;
		for (int Index = 0; Index < Summary.Buildings.Num(); Index++)
		{
			if (Summary.Buildings[Index].TypeName == Type)
			{
				Count += Summary.Buildings[Index].Queue.Num();
			}
		}
		return Count;
	}

	// Writes the reason unless it is the one just written for this slot (the thought comes every few steps).
	void LogBuildOnce(int PlayerIndex, int64 Step, FString Reason)
	{
		FString Last;
		if (LastBuildReason.Find(PlayerIndex, Last) && Last == Reason)
		{
			return;
		}
		LastBuildReason.Add(PlayerIndex, Reason);
		Log(n"LogHOLMatch", f"AI slot {PlayerIndex} step {Step}: {Reason}");
	}
}
