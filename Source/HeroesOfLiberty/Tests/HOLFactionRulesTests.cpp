// Copyright Epic Games, Inc. All Rights Reserved.

#include "Buildings/HOLBuilding.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Buildings/HOLConstructionSubsystem.h"
#include "Buildings/HOLProductionSubsystem.h"
#include "Commands/HOLCommandSubsystem.h"
#include "Commands/HOLProductionCommand.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "EngineUtils.h"
#include "GameFramework/GameStateBase.h"
#include "HeroesOfLibertyGameModeBase.h"
#include "Match/HOLFactionRules.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchConfig.h"
#include "Match/HOLMatchSettings.h"
#include "Match/HOLPlayerState.h"
#include "Match/HOLStartRules.h"
#include "Misc/AutomationTest.h"
#include "MassEntityManager.h"
#include "MassEntitySubsystem.h"
#include "Net/HOLUnitReceptionSubsystem.h"
#include "Presentation/HOLCorpse.h"
#include "Net/HOLUnitReplicationRules.h"
#include "Resources/HOLSourceSubsystem.h"
#include "Simulation/HOLMoraleRules.h"
#include "Simulation/HOLMoraleTableRows.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"
#include "Simulation/HOLUnitView.h"

#if WITH_DEV_AUTOMATION_TESTS

// L0 (LegionsInProgress.md, LQ-7, D677): the multi-faction base, on the real chain. The roles and the overrides come from the
// tables' text (Tools/Data/Factions.csv and FactionOverrides.csv; the cases that need a faction to differ from the Dawn use a
// fixture text with made-up types and figures, the real tables hold no Legions content before L1 and L2), the rows from the
// real unit and building type tables, the effects through the real subsystems (cost, start, production order).
namespace UE::HeroesOfLiberty::Tests::Factions
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;

	/** Fixture tables: the Legions field a Spearman as their Worker and a ManAtArms as their Hero, and override the Spearman's name and cost (made-up figures). */
	const TCHAR* FixtureRoles = TEXT(R"csv(Name,Faction,Role,Type
Dawn_Worker,Dawn,Worker,Peasant
Dawn_Hero,Dawn,Hero,Hero
Dawn_MainCentre,Dawn,MainCentre,MainCentre
Legions_Worker,Legions,Worker,Spearman
Legions_Hero,Legions,Hero,ManAtArms
Legions_MainCentre,Legions,MainCentre,MainCentre
)csv");

	const TCHAR* FixtureOverrides = TEXT(R"csv(Name,Faction,Type,Field,Value
Legions_Spearman_Name,Legions,Spearman,DisplayName,Fixture Legion Spearman
Legions_Spearman_Cost,Legions,Spearman,Cost,"(Food=0,Wood=7,Stone=0,Gold=9)"
)csv");

	/** L2: the fixture's overrides plus a health and an attack of the Legions' Spearman (made-up figures), for the births. */
	const TCHAR* FixtureBirthOverrides = TEXT(R"csv(Name,Faction,Type,Field,Value
Legions_Spearman_Name,Legions,Spearman,DisplayName,Fixture Legion Spearman
Legions_Spearman_Cost,Legions,Spearman,Cost,"(Food=0,Wood=7,Stone=0,Gold=9)"
Legions_Spearman_Health,Legions,Spearman,MaxHealth,777
)csv");

	/** The fixture tables, read by the real parsers, handed to the rules for the life of the object. */
	struct FFixtureTable
	{
		HOLFactionRules::FTable Table;
		TArray<FString> Problems;

		explicit FFixtureTable(const TCHAR* OverridesText = FixtureOverrides)
		{
			HOLFactionRules::ParseRoles(FixtureRoles, Table.Roles, Problems);
			HOLFactionRules::ParseOverrides(OverridesText, Table.Overrides, Problems);
			HOLFactionRules::SetTableForTests(&Table);
		}

		~FFixtureTable()
		{
			HOLFactionRules::SetTableForTests(nullptr);
		}
	};

	const FName Dawn(TEXT("Dawn"));
	const FName Legions(TEXT("Legions"));
	const FName Spearman(TEXT("Spearman"));
	const FName Halberdier(TEXT("Halberdier"));
	const FName Peasant(TEXT("Peasant"));
	const FName Monk(TEXT("LuminousMonk"));
	const FName Chapel(TEXT("Chapel"));

	/** Slot 0 an AI of the Dawn, slot 1 an AI of the Legions, the rest closed. */
	FHOLMatchConfig MakeConfig()
	{
		FHOLMatchConfig Config = FHOLMatchConfig::MakeDefault();
		for (int32 Index = 0; Index < Config.Slots.Num(); ++Index)
		{
			Config.Slots[Index].State = Index <= 1 ? EHOLSlotState::AI : EHOLSlotState::Closed;
			Config.Slots[Index].ColorIndex = Index;
			Config.Slots[Index].Faction = Index == 1 ? EHOLFaction::BlackLegions : EHOLFaction::DawnOrder;
		}
		return Config;
	}

	/** A match's server for two AI slots (Dawn 0, Legions 1), each with a finished main centre, the construction and the production bound to the steps. */
	struct FWorld
	{
		UWorld* World = nullptr;
		AHOLGameState* State = nullptr;
		UHOLUnitSubsystem* Units = nullptr;
		UHOLCommandSubsystem* Commands = nullptr;
		UHOLProductionSubsystem* Production = nullptr;
		AHOLBuilding* Centre[2] = { nullptr, nullptr };

		FWorld()
		{
			World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
			FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
			Context.SetCurrentWorld(World);
			World->InitializeActorsForPlay(FURL());
			State = World->SpawnActor<AHOLGameState>();
			Units = World->GetSubsystem<UHOLUnitSubsystem>();
			Commands = World->GetSubsystem<UHOLCommandSubsystem>();
			Production = World->GetSubsystem<UHOLProductionSubsystem>();
			UHOLConstructionSubsystem* Construction = World->GetSubsystem<UHOLConstructionSubsystem>();
			UHOLSourceSubsystem* Sources = World->GetSubsystem<UHOLSourceSubsystem>();
			if (!State || !Units || !Commands || !Production || !Construction || !Sources || !World->GetSubsystem<UHOLSimulationSubsystem>())
			{
				return;
			}
			const FHOLMatchConfig Config = MakeConfig();
			State->InitVictory(Config);
			AHeroesOfLibertyGameModeBase::SpawnAIPlayerStates(*World, Config, GetDefault<UHOLMatchSettings>()->StartingResources);
			Sources->OnWorldBeginPlay(*World);
			Construction->OnWorldBeginPlay(*World);
			Production->OnWorldBeginPlay(*World);
			for (int32 Slot = 0; Slot < 2; ++Slot)
			{
				Centre[Slot] = World->SpawnActor<AHOLBuilding>(FVector(Slot * -20000.0, 0.0, 0.0), FRotator::ZeroRotator);
				if (Centre[Slot])
				{
					Centre[Slot]->Setup(FHOLStartRules::GetMainCentreTypeName(Config, Slot), static_cast<uint8>(Slot), static_cast<uint8>(Slot));
				}
			}
		}

		~FWorld()
		{
			GEngine->DestroyWorldContext(World);
			World->DestroyWorld(false);
		}

		bool IsReady() const { return Centre[0] && Centre[1]; }

		void RunStep(const int64 StepIndex = 1) { World->GetSubsystem<UHOLSimulationSubsystem>()->GetOnStepStarted().Broadcast(StepIndex); }

		AHOLPlayerState* FindPlayerState(const int32 Slot) const
		{
			for (APlayerState* Each : State->PlayerArray)
			{
				AHOLPlayerState* HOLEach = Cast<AHOLPlayerState>(Each);
				if (HOLEach && HOLEach->GetPlayerIndex() == Slot)
				{
					return HOLEach;
				}
			}
			return nullptr;
		}

		int32 CountUnits(const FName Type, const int32 Owner) const
		{
			TArray<uint32> Ids;
			Units->GetAllUnitIds(Ids);
			int32 Count = 0;
			for (const uint32 Id : Ids)
			{
				FHOLUnitView View;
				Count += Units->GetUnitView(Id, View) && View.OwnerPlayer == Owner && View.TypeName == Type ? 1 : 0;
			}
			return Count;
		}
	};
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLFactionRealChainTest, "HeroesOfLiberty.Match.Factions.RealChain", UE::HeroesOfLiberty::Tests::Factions::Flags)
bool FHOLFactionRealChainTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Factions;
	FWorld Test;
	if (!TestTrue(TEXT("the test world stands"), Test.IsReady()))
	{
		return false;
	}
	const FHOLUnitTypeRow* BaseSpearman = Test.Units->FindTypeRow(Spearman);
	if (!TestNotNull(TEXT("the real unit type table has a Spearman"), BaseSpearman))
	{
		return false;
	}
	const FHOLResources FixtureCost(0, 7, 0, 9);
	TestTrue(TEXT("the fixture's cost is not the table's (the test can tell them apart)"), BaseSpearman->Cost != FixtureCost);

	// (3) FindTypeRow(Spearman, Legions): the override's name and cost; the Dawn's row is the table's own.
	{
		FFixtureTable Fixture;
		const FHOLUnitTypeRow* LegionsSpearman = Test.Units->FindTypeRow(Spearman, Legions);
		if (TestNotNull(TEXT("the Legions' Spearman"), LegionsSpearman))
		{
			TestEqual(TEXT("the Legions' Spearman: the override's name"), LegionsSpearman->DisplayName, FString(TEXT("Fixture Legion Spearman")));
			TestTrue(TEXT("the Legions' Spearman: the override's cost"), LegionsSpearman->Cost == FixtureCost);
			TestEqual(TEXT("the Legions' Spearman: what is not overridden stays the table's (health)"), LegionsSpearman->MaxHealth, BaseSpearman->MaxHealth);
		}
		TestTrue(TEXT("the Dawn's Spearman is the table's own row"), Test.Units->FindTypeRow(Spearman, Dawn) == BaseSpearman);
		TestTrue(TEXT("a faction with no rows reads as the Dawn"), Test.Units->FindTypeRow(Spearman, FName(TEXT("Unlisted"))) == BaseSpearman);
		TestFalse(TEXT("the table's own row is untouched by the Legions'"), BaseSpearman->Cost == FixtureCost);

		// The cost a player pays: the production's, by the payer's faction (slot 0 Dawn, slot 1 Legions).
		TestTrue(TEXT("slot 1 (Legions) pays the override's cost"), Test.Production->GetCost(Spearman, 1).Resources == FixtureCost);
		TestTrue(TEXT("slot 0 (Dawn) pays the table's"), Test.Production->GetCost(Spearman, 0).Resources == BaseSpearman->Cost);
		TestTrue(TEXT("no payer: the table's"), Test.Production->GetCost(Spearman).Resources == BaseSpearman->Cost);

		// (1) The start: slot 1's workers are the Legions' Worker (the fixture's Spearman), slot 0's the Dawn's Peasant.
		TestTrue(TEXT("Peasants asked for slot 0"), AHeroesOfLibertyGameModeBase::SpawnStartingPeasants(*Test.World, 0, *Test.Centre[0], 3));
		TestTrue(TEXT("workers asked for slot 1"), AHeroesOfLibertyGameModeBase::SpawnStartingPeasants(*Test.World, 1, *Test.Centre[1], 3));
		Test.Units->ServeBirthRequests();
		TestEqual(TEXT("slot 0 starts with 3 Peasants"), Test.CountUnits(Peasant, 0), 3);
		TestEqual(TEXT("slot 1 starts with 3 of the Legions' Worker"), Test.CountUnits(Spearman, 1), 3);
		TestEqual(TEXT("slot 1 starts with no Peasant"), Test.CountUnits(Peasant, 1), 0);
	}

	// With the real tables (L2, Q-Legions-RosterValues = A): the 7 types of the roster differ for the Legions, by a name and a cost of
	// their own (the cost under the Dawn's), and by nothing else; the others are the table's own rows.
	{
		TArray<FName> Names;
		Test.Units->GetTypeNames(Names);
		int32 Different = 0;
		for (const FName Name : Names)
		{
			Different += Test.Units->FindTypeRow(Name, Legions) != Test.Units->FindTypeRow(Name) ? 1 : 0;
		}
		TestEqual(TEXT("seven unit types differ for the Legions (the roster)"), Different, 7);
		const TCHAR* const RosterNames[][2] = { { TEXT("Spearman"), TEXT("Lancier squelette") }, { TEXT("ManAtArms"), TEXT("Garde noire") },
			{ TEXT("Archer"), TEXT("Archer squelette") }, { TEXT("Crossbowman"), TEXT("Arbalétrier squelette") }, { TEXT("LightCavalry"), TEXT("Cavalier funeste") },
			{ TEXT("Ram"), TEXT("Bélier d'os") }, { TEXT("Mangonel"), TEXT("Mangonneau d'os") } };
		for (const TCHAR* const* Pair : RosterNames)
		{
			const FName Type(Pair[0]);
			const FHOLUnitTypeRow* Dawns = Test.Units->FindTypeRowFor(Type, 0);
			const FHOLUnitTypeRow* Theirs = Test.Units->FindTypeRowFor(Type, 1);
			if (TestNotNull(*FString::Printf(TEXT("%s: both rows"), Pair[0]), Dawns) && TestNotNull(*FString::Printf(TEXT("%s: the Legions' row"), Pair[0]), Theirs))
			{
				TestEqual(*FString::Printf(TEXT("%s: the Legions' name"), Pair[0]), Theirs->DisplayName, FString(Pair[1]));
				TestTrue(*FString::Printf(TEXT("%s: the Dawn keeps its name"), Pair[0]), Dawns->DisplayName != Theirs->DisplayName);
				const auto Total = [](const FHOLResources& Cost) { return Cost.Food + Cost.Wood + Cost.Stone + Cost.Gold; };
				TestTrue(*FString::Printf(TEXT("%s: the Legions' cost is under the Dawn's"), Pair[0]), Total(Theirs->Cost) < Total(Dawns->Cost));
				TestEqual(*FString::Printf(TEXT("%s: the Legions' health is the Dawn's"), Pair[0]), Theirs->MaxHealth, Dawns->MaxHealth);
			}
		}
		TestEqual(TEXT("slot 1 (Legions) has the Zombie as Worker, by the game state's configuration"), HOLFactionRules::GetRoleTypeName(Test.World, 1, HOLFactionRules::Roles::Worker), FName(TEXT("Zombie")));
		TestEqual(TEXT("slot 1 (Legions) has the Damned Lord as Hero (L8a, D681 (1))"), HOLFactionRules::GetRoleTypeName(Test.World, 1, HOLFactionRules::Roles::Hero), FName(TEXT("DamnedLord")));
	}

	// (2) The grid: the Chapel's Monk is the Dawn's; the Chapel and the Sanctuary are built by the Dawn.
	{
		const FHOLBuildingTypeRow* ChapelRow = UHOLBuildingSettings::FindType(Chapel);
		if (TestNotNull(TEXT("the real building type table has a Chapel"), ChapelRow))
		{
			TestTrue(TEXT("the Chapel produces the Monk"), ChapelRow->Produces.Contains(Monk));
				TestTrue(TEXT("the Chapel produces the Crusade Preacher (D683, commandery of the Templars)"), ChapelRow->Produces.Contains(FName(TEXT("CrusadePreacher"))));
				TestFalse(TEXT("the Dawn's Chapel grid does not show the Crusade Preacher (Templars only)"), HOLFactionRules::FilterProduces(Test.World, ChapelRow->Produces, 0).Contains(FName(TEXT("CrusadePreacher"))));
			TestTrue(TEXT("the Dawn's Chapel grid shows the Monk"), HOLFactionRules::FilterProduces(Test.World, ChapelRow->Produces, 0).Contains(Monk));
			TestFalse(TEXT("the Legions' Chapel grid does not show the Monk"), HOLFactionRules::FilterProduces(Test.World, ChapelRow->Produces, 1).Contains(Monk));
		}
		TArray<FHOLBuildable> DawnBuilds;
		TArray<FHOLBuildable> LegionsBuilds;
		UHOLBuildingSettings::GetBuildableTypes(DawnBuilds, Dawn);
		UHOLBuildingSettings::GetBuildableTypes(LegionsBuilds, Legions);
		const auto Has = [](const TArray<FHOLBuildable>& List, const FName Name)
		{
			return List.ContainsByPredicate([Name](const FHOLBuildable& Each) { return Each.TypeName == Name; });
		};
		for (const FName Name : { Chapel, FName(TEXT("Sanctuary")) })
		{
			TestTrue(*FString::Printf(TEXT("the Dawn builds the %s"), *Name.ToString()), Has(DawnBuilds, Name));
			TestFalse(*FString::Printf(TEXT("the Legions' builders' grid has no %s"), *Name.ToString()), Has(LegionsBuilds, Name));
		}
		TestTrue(TEXT("the Legions' builders' grid keeps the House"), Has(LegionsBuilds, HOLBuildingTypeNames::House));
		TestTrue(TEXT("no faction given: everything buildable (the Dawn's whole grid is in it; the Templars' Citadel and the Legions' Damned Pit, Blood Altar, Necropolis and Cursed Cemetery are outside the Dawn's grid, SAURON-1128f, GALADRIEL-1329b, D957, GALADRIEL-1345)"), [&]() { TArray<FHOLBuildable> All; UHOLBuildingSettings::GetBuildableTypes(All); bool bOthers = true; for (const FName Other : { FName(TEXT("Citadel")), FName(TEXT("DamnedPit")), FName(TEXT("BloodAltar")), FName(TEXT("Necropolis")), FName(TEXT("CursedCemetery")) }) { bOthers = bOthers && Has(All, Other) && !Has(DawnBuilds, Other); } return bOthers && All.Num() == DawnBuilds.Num() + 5; }());
		TestFalse(TEXT("the Legions do not build the Chapel (server rule)"), HOLFactionRules::IsBuildingOpenTo(Test.World, Chapel, 1));
		TestTrue(TEXT("the Dawn does"), HOLFactionRules::IsBuildingOpenTo(Test.World, Chapel, 0));
	}

	// (4) The server refuses a unit type of another faction, whatever a client asked: a Monk at slot 1's Chapel is not queued; at slot 0's it is.
	{
		// G1 (D711): the Monk opens at tier 1, the grid and the server are tested at tier 1
		Test.State->SetTierOverride(0, 1);
		Test.State->SetTierOverride(1, 1);
		AHOLBuilding* Chapels[2] = { nullptr, nullptr };
		for (int32 Slot = 0; Slot < 2; ++Slot)
		{
			Chapels[Slot] = Test.World->SpawnActor<AHOLBuilding>(FVector(Slot * -20000.0 + 4000.0, 0.0, 0.0), FRotator::ZeroRotator);
			if (!TestNotNull(TEXT("a Chapel"), Chapels[Slot]))
			{
				return false;
			}
			Chapels[Slot]->Setup(Chapel, static_cast<uint8>(Slot), static_cast<uint8>(Slot));
			AHOLPlayerState* Payer = Test.FindPlayerState(Slot);
			if (!TestNotNull(TEXT("the slot's player state"), Payer))
			{
				return false;
			}
			Payer->SetResources(FHOLResources(5000, 5000, 5000, 5000));
			FHOLProductionCommand Command;
			Command.PlayerIndex = Slot;
			Command.Building = Chapels[Slot];
			Command.TypeName = Monk;
			Test.Commands->IssueProductionOrder(Command);
		}
		Test.RunStep();
		TestEqual(TEXT("the Dawn's Chapel queued the Monk"), Chapels[0]->GetProductionQueue().Num(), 1);
		TestEqual(TEXT("the Legions' Chapel refused it"), Chapels[1]->GetProductionQueue().Num(), 0);
	}
	return true;
}

// L1 (LegionsInProgress.md, LQ-8, D66): the Zombie replaces the Peasant for the Legions, on the real tables (no fixture): the Legions
// start with Zombies, their centre produces Zombies and no Peasant, the Dawn's the opposite; the Zombie is cheaper than the Peasant,
// costs no food, gathers slower and takes one population place. The figures are the provisional ones of the CSV (Q-Legions-ZombieValues).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLZombieWorkerTest, "HeroesOfLiberty.Match.Factions.Zombie", UE::HeroesOfLiberty::Tests::Factions::Flags)
bool FHOLZombieWorkerTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Factions;
	const FName Zombie(TEXT("Zombie"));
	FWorld Test;
	if (!TestTrue(TEXT("the test world stands"), Test.IsReady()))
	{
		return false;
	}
	const FHOLUnitTypeRow* ZombieRow = Test.Units->FindTypeRow(Zombie);
	const FHOLUnitTypeRow* PeasantRow = Test.Units->FindTypeRow(Peasant);
	if (!TestNotNull(TEXT("the unit type table has a Zombie"), ZombieRow) || !TestNotNull(TEXT("... and a Peasant"), PeasantRow))
	{
		return false;
	}

	// The row: a worker (it carries), of the Legions only, cheaper, no food, slower, one place.
	TestTrue(TEXT("the Zombie carries what it gathers (a worker)"), ZombieRow->CarryCapacity > 0);
	TestEqual(TEXT("the Zombie is the Legions' only"), ZombieRow->Faction, Legions);
	TestEqual(TEXT("the Peasant is the Dawn's only"), PeasantRow->Faction, Dawn);
	TestEqual(TEXT("the Zombie costs no food (LQ-8)"), ZombieRow->Cost.Food, 0);
	TestTrue(TEXT("the Zombie is free (the user's answer of 2026-11-05 to Q-Legions-ZombieValues)"), ZombieRow->Cost == FHOLResources());
	TestTrue(TEXT("the Zombie is cheaper than the Peasant (D66)"), ZombieRow->Cost.Food + ZombieRow->Cost.Wood + ZombieRow->Cost.Stone + ZombieRow->Cost.Gold
		< PeasantRow->Cost.Food + PeasantRow->Cost.Wood + PeasantRow->Cost.Stone + PeasantRow->Cost.Gold);
	TestEqual(TEXT("the Zombie has 35 health (the user's answer)"), ZombieRow->MaxHealth, 35);
	TestEqual(TEXT("the Zombie walks at the Peasant's speed"), ZombieRow->Speed, PeasantRow->Speed);
	TestEqual(TEXT("the Zombie takes 20 s to produce"), ZombieRow->BuildTime, 20.f);
	TestEqual(TEXT("the Zombie takes one population place (D66)"), ZombieRow->Population, 1);
	TestTrue(TEXT("the Zombie gathers wood slower than the Peasant"), ZombieRow->GatherRates.Wood < PeasantRow->GatherRates.Wood);
	TestTrue(TEXT("... and stone"), ZombieRow->GatherRates.Stone < PeasantRow->GatherRates.Stone);
	TestTrue(TEXT("... and gold"), ZombieRow->GatherRates.Gold < PeasantRow->GatherRates.Gold);
	TestTrue(TEXT("... and food"), ZombieRow->GatherRates.Food < PeasantRow->GatherRates.Food);

	// The roles of the real table, by the real start of a match.
	const FHOLMatchConfig Config = MakeConfig();
	TestEqual(TEXT("slot 1 (Legions) has the Zombie as Worker"), FHOLStartRules::GetWorkerTypeName(Config, 1), Zombie);
	TestEqual(TEXT("slot 0 (Dawn) has the Peasant as Worker"), FHOLStartRules::GetWorkerTypeName(Config, 0), Peasant);
	TestTrue(TEXT("Peasants asked for slot 0"), AHeroesOfLibertyGameModeBase::SpawnStartingPeasants(*Test.World, 0, *Test.Centre[0], 3));
	TestTrue(TEXT("workers asked for slot 1"), AHeroesOfLibertyGameModeBase::SpawnStartingPeasants(*Test.World, 1, *Test.Centre[1], 3));
	Test.Units->ServeBirthRequests();
	TestEqual(TEXT("the Legions start with 3 Zombies"), Test.CountUnits(Zombie, 1), 3);
	TestEqual(TEXT("... and no Peasant"), Test.CountUnits(Peasant, 1), 0);
	TestEqual(TEXT("the Dawn starts with 3 Peasants"), Test.CountUnits(Peasant, 0), 3);
	TestEqual(TEXT("... and no Zombie"), Test.CountUnits(Zombie, 0), 0);

	// The centre's grid and the server's rule: Zombie for the Legions, Peasant for the Dawn.
	const FHOLBuildingTypeRow* CentreRow = UHOLBuildingSettings::FindType(HOLBuildingTypeNames::MainCentre);
	if (TestNotNull(TEXT("the main centre's row"), CentreRow))
	{
		TestTrue(TEXT("the Legions' centre grid: the Zombie alone"), HOLFactionRules::FilterProduces(Test.World, CentreRow->Produces, 1) == TArray<FName>({ Zombie }));
		TestTrue(TEXT("the Dawn's centre grid: the Peasant alone"), HOLFactionRules::FilterProduces(Test.World, CentreRow->Produces, 0) == TArray<FName>({ Peasant }));
	}
	for (int32 Slot = 0; Slot < 2; ++Slot)
	{
		AHOLPlayerState* Payer = Test.FindPlayerState(Slot);
		if (!TestNotNull(TEXT("the slot's player state"), Payer))
		{
			return false;
		}
		Payer->SetResources(FHOLResources(5000, 5000, 5000, 5000));
		for (const FName Type : { Peasant, Zombie })
		{
			FHOLProductionCommand Command;
			Command.PlayerIndex = Slot;
			Command.Building = Test.Centre[Slot];
			Command.TypeName = Type;
			Test.Commands->IssueProductionOrder(Command);
		}
	}
	Test.RunStep();
	TestEqual(TEXT("the Dawn's centre queued one worker (the Peasant)"), Test.Centre[0]->GetProductionQueue().Num(), 1);
	TestEqual(TEXT("the Legions' centre queued one worker (the Zombie)"), Test.Centre[1]->GetProductionQueue().Num(), 1);
	if (Test.Centre[0]->GetProductionQueue().Num() == 1 && Test.Centre[1]->GetProductionQueue().Num() == 1)
	{
		TestEqual(TEXT("... which is a Peasant for the Dawn"), Test.Centre[0]->GetProductionQueue()[0].TypeName, Peasant);
		TestEqual(TEXT("... and a Zombie for the Legions"), Test.Centre[1]->GetProductionQueue()[0].TypeName, Zombie);
	}

	// A free worker is no unlimited one: with an empty stock the Legions' centre takes the free orders (nothing is paid), but its queue
	// stops at its length (MaxQueue), and the population cap holds at each step (HOLProduction::Advance, whatever the cost).
	Test.FindPlayerState(1)->SetResources(FHOLResources());
	for (int32 Index = 0; Index < 12; ++Index)
	{
		FHOLProductionCommand Command;
		Command.PlayerIndex = 1;
		Command.Building = Test.Centre[1];
		Command.TypeName = Zombie;
		Test.Commands->IssueProductionOrder(Command);
	}
	Test.RunStep();
	if (CentreRow)
	{
		TestEqual(TEXT("free Zombies: the queue stops at the centre's MaxQueue"), Test.Centre[1]->GetProductionQueue().Num(), CentreRow->MaxQueue);
	}
	FHOLResources Stock;
	TestTrue(TEXT("free Zombies: nothing was paid"), AHOLGameState::GetSlotStock(*Test.World, 1, Stock) && Stock == FHOLResources());
	return true;
}

// L2 (LegionsInProgress.md, LQ-7): the effect of a faction's overrides, through the real chain: a Spearman ordered at a Barracks costs
// its payer's faction's price (the Legions' 45 food 15 wood), takes its faction's time and places, and is BORN with its
// faction's health (a made-up 777 in the fixture), and the Legions' own template is built for it only.
// D858: the Spearman is the Legions' alone (Faction column of UnitTypes.csv) and the Dawn's Barracks makes the Halberdier in its place:
// each slot orders the spear unit its faction is open to (the test first checks that against the rules, FilterProduces on the
// Barracks' own Produces list, then orders it), and the Dawn's price and health are the Halberdier row's.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLFactionRosterTest, "HeroesOfLiberty.Match.Factions.Roster", UE::HeroesOfLiberty::Tests::Factions::Flags)
bool FHOLFactionRosterTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Factions;
	FWorld Test;
	if (!TestTrue(TEXT("the test world stands"), Test.IsReady()))
	{
		return false;
	}
	const FName Barracks(TEXT("Barracks"));
	const FHOLUnitTypeRow* BaseSpearman = Test.Units->FindTypeRow(Spearman);
	const FHOLUnitTypeRow* BaseHalberdier = Test.Units->FindTypeRow(Halberdier);
	if (!TestNotNull(TEXT("the Spearman row"), BaseSpearman) || !TestNotNull(TEXT("the Halberdier row"), BaseHalberdier))
	{
		return false;
	}

	// D858 through the rules: the Barracks' grid shows the Halberdier to the Dawn (slot 0) and the Spearman to the Legions (slot 1), never the other.
	const FHOLBuildingTypeRow* BarracksRow = UHOLBuildingSettings::FindType(Barracks);
	if (!TestNotNull(TEXT("the Barracks row"), BarracksRow))
	{
		return false;
	}
	const TArray<FName> DawnGrid = HOLFactionRules::FilterProduces(Test.World, BarracksRow->Produces, 0);
	const TArray<FName> LegionsGrid = HOLFactionRules::FilterProduces(Test.World, BarracksRow->Produces, 1);
	TestTrue(TEXT("the Dawn's Barracks grid shows the Halberdier"), DawnGrid.Contains(Halberdier));
	TestFalse(TEXT("the Dawn's Barracks grid does not show the Spearman (the Legions' alone)"), DawnGrid.Contains(Spearman));
	TestTrue(TEXT("the Legions' Barracks grid shows the Spearman"), LegionsGrid.Contains(Spearman));
	TestFalse(TEXT("the Legions' Barracks grid does not show the Halberdier (the Dawn's alone)"), LegionsGrid.Contains(Halberdier));
	const FName SlotSpear[2] = { Halberdier, Spearman };

	AHOLBuilding* Houses[2] = { nullptr, nullptr };
	AHOLPlayerState* Payers[2] = { nullptr, nullptr };
	for (int32 Slot = 0; Slot < 2; ++Slot)
	{
		Houses[Slot] = Test.World->SpawnActor<AHOLBuilding>(FVector(Slot * -20000.0 + 4000.0, 0.0, 0.0), FRotator::ZeroRotator);
		Payers[Slot] = Test.FindPlayerState(Slot);
		if (!TestNotNull(TEXT("a Barracks"), Houses[Slot]) || !TestNotNull(TEXT("the slot's player state"), Payers[Slot]))
		{
			return false;
		}
		Houses[Slot]->Setup(Barracks, static_cast<uint8>(Slot), static_cast<uint8>(Slot));
		Payers[Slot]->SetResources(FHOLResources(5000, 5000, 5000, 5000));
		FHOLProductionCommand Command;
		Command.PlayerIndex = Slot;
		Command.Building = Houses[Slot];
		Command.TypeName = SlotSpear[Slot];
		Test.Commands->IssueProductionOrder(Command);
	}

	// With the real tables: what each payer paid at the order.
	Test.RunStep(1);
	const FHOLResources Dawn0 = Payers[0]->GetResources();
	const FHOLResources Legions1 = Payers[1]->GetResources();
	TestEqual(TEXT("the Dawn's Barracks queued the Halberdier"), Houses[0]->GetProductionQueue().Num(), 1);
	TestEqual(TEXT("the Legions' Barracks queued the Spearman"), Houses[1]->GetProductionQueue().Num(), 1);
	TestEqual(TEXT("the Dawn paid the Halberdier table's food"), 5000 - Dawn0.Food, BaseHalberdier->Cost.Food);
	TestEqual(TEXT("the Dawn paid the Halberdier table's wood"), 5000 - Dawn0.Wood, BaseHalberdier->Cost.Wood);
	TestEqual(TEXT("the Legions paid 45 food (-25 % of the table's Spearman, Q-Legions-RosterValues = A)"), 5000 - Legions1.Food, 45);
	TestEqual(TEXT("the Legions paid 15 wood"), 5000 - Legions1.Wood, 15);
	TestTrue(TEXT("... under what the table's Spearman costs"), 5000 - Legions1.Food < BaseSpearman->Cost.Food);

	// With a fixture that gives the Legions' Spearman a health of 777: ordered, built, born with it.
	{
		FFixtureTable Fixture(FixtureBirthOverrides);
		for (const FString& Problem : Fixture.Problems)
		{
			AddError(Problem);
		}
		const FHOLUnitTypeRow* LegionsRow = Test.Units->FindTypeRowFor(Spearman, 1);
		if (!TestNotNull(TEXT("the Legions' Spearman row under the fixture"), LegionsRow))
		{
			return false;
		}
		TestEqual(TEXT("the fixture's health is the Legions' row's"), LegionsRow->MaxHealth, 777);
		TestTrue(TEXT("the test can tell it from the table's"), BaseSpearman->MaxHealth != 777);
		TestEqual(TEXT("the Legions' Spearman is told apart by template key"), Test.Units->GetTemplateKey(Spearman, Legions), FName(TEXT("Spearman@Legions")));
		TestEqual(TEXT("the Dawn's Spearman keeps the table's key"), Test.Units->GetTemplateKey(Spearman, Dawn), Spearman);

		// Both queues run to their end (the time of an item is its payer's faction's), the births are served.
		const int32 Steps = FMath::Max(Test.Production->GetCost(Halberdier, 0).BuildSteps, Test.Production->GetCost(Spearman, 1).BuildSteps) + 3;
		for (int32 Step = 2; Step < Steps + 2; ++Step)
		{
			Test.RunStep(Step);
		}
		Test.Units->ServeBirthRequests();
		int32 NumBorn[2] = { 0, 0 };
		int32 Health[2] = { 0, 0 };
		TArray<uint32> Ids;
		Test.Units->GetAllUnitIds(Ids);
		for (const uint32 Id : Ids)
		{
			FHOLUnitView View;
			if (Test.Units->GetUnitView(Id, View) && View.OwnerPlayer >= 0 && View.OwnerPlayer < 2 && View.TypeName == SlotSpear[View.OwnerPlayer])
			{
				++NumBorn[View.OwnerPlayer];
				Health[View.OwnerPlayer] = View.MaxHealth;
			}
		}
		TestEqual(TEXT("the Dawn's Halberdier was born"), NumBorn[0], 1);
		TestEqual(TEXT("the Legions' Spearman was born"), NumBorn[1], 1);
		TestEqual(TEXT("the Dawn's Halberdier is born with the table's health"), Health[0], BaseHalberdier->MaxHealth);
		TestEqual(TEXT("the Legions' Spearman is born with the Legions' health (777)"), Health[1], 777);
	}
	return true;
}

// L2 (LegionsInProgress.md), client model: a client draws a unit with ITS OWNER'S FACTION's model, as the server sims it. The real chain
// of the reception subsystem (the unit received in a slot, its display entity created through CreateEntities, its view made by
// MakeView), under a fixture that gives the Legions' Spearman a health of 777: the Legions' unit gets the Legions' template (built under
// "Spearman@Legions") and a view with the Legions' health, the Dawn's keeps the table's.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLFactionClientModelTest, "HeroesOfLiberty.Match.Factions.ClientModel", UE::HeroesOfLiberty::Tests::Factions::Flags)
bool FHOLFactionClientModelTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Factions;
	FWorld Test;
	if (!TestTrue(TEXT("the test world stands"), Test.IsReady()))
	{
		return false;
	}
	UHOLUnitReceptionSubsystem* Reception = Test.World->GetSubsystem<UHOLUnitReceptionSubsystem>();
	const FHOLUnitTypeRow* BaseSpearman = Test.Units->FindTypeRow(Spearman);
	if (!TestNotNull(TEXT("the reception subsystem"), Reception) || !TestNotNull(TEXT("the Spearman row"), BaseSpearman))
	{
		return false;
	}
	FFixtureTable Fixture(FixtureBirthOverrides);
	TestTrue(TEXT("the test can tell the 777 from the table's health"), BaseSpearman->MaxHealth != 777);
	TestFalse(TEXT("before any unit: no Legions display template"), Test.Units->HasTemplate(Spearman, EHOLUnitTemplateKind::Display, Legions));

	const FHOLNetUnitState State = FHOLNetUnitState::Make(FVector(500.0, 0.0, 0.0), FVector::ZeroVector, EHOLUnitActivity::Idle, 1);
	TestTrue(TEXT("the Dawn's Spearman (slot 0) is displayed"), Reception->ReceiveUnitForTest(101, Spearman, 0, State));
	TestTrue(TEXT("the Legions' Spearman (slot 1) is displayed"), Reception->ReceiveUnitForTest(102, Spearman, 1, State));

	TestTrue(TEXT("the Legions' Spearman was created from the Legions' display template"), Test.Units->HasTemplate(Spearman, EHOLUnitTemplateKind::Display, Legions));
	FHOLUnitView DawnView;
	FHOLUnitView LegionsView;
	if (TestTrue(TEXT("the Dawn's view is made"), Reception->GetDisplayedUnit(101, DawnView))
		&& TestTrue(TEXT("the Legions' view is made"), Reception->GetDisplayedUnit(102, LegionsView)))
	{
		TestEqual(TEXT("the Dawn's Spearman is drawn with the table's health"), DawnView.MaxHealth, BaseSpearman->MaxHealth);
		TestEqual(TEXT("the Legions' Spearman is seen with the Legions' health (777)"), LegionsView.MaxHealth, 777);
	}
	return true;
}

// L2, client model: the faction templates are built while the map loads (PreloadFactionTemplates), not at the first unit of the match.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLFactionPreloadTest, "HeroesOfLiberty.Match.Factions.Preload", UE::HeroesOfLiberty::Tests::Factions::Flags)
bool FHOLFactionPreloadTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Factions;
	FWorld Test;
	if (!TestTrue(TEXT("the test world stands"), Test.IsReady()))
	{
		return false;
	}
	FFixtureTable Fixture(FixtureBirthOverrides);
	TestFalse(TEXT("before the preload: no Legions body template"), Test.Units->HasTemplate(Spearman, EHOLUnitTemplateKind::Corpse, Legions));
	for (const EHOLUnitTemplateKind Kind : { EHOLUnitTemplateKind::Display, EHOLUnitTemplateKind::Simulation })
	{
		TestFalse(TEXT("before the preload: no Legions template"), Test.Units->HasTemplate(Spearman, Kind, Legions));
		Test.Units->PreloadFactionTemplates(Kind);
		TestTrue(TEXT("after the preload: the Legions' template is built"), Test.Units->HasTemplate(Spearman, Kind, Legions));
		TestTrue(TEXT("... and the Dawn's key is still the type's own (nothing built twice)"), Test.Units->GetTemplateKey(Spearman, Dawn) == Spearman);
	}
	// L13: a machine that draws lays bodies, so the factions' bodies are built with their models while the map loads.
	TestTrue(TEXT("after the preload: the Legions' body template is built too (L13)"), Test.Units->HasTemplate(Spearman, EHOLUnitTemplateKind::Corpse, Legions));
	return true;
}

// L13 (LegionsInProgress.md), the Legions' bodies: the body a Legions unit leaves is made from the body template of ITS OWNER'S FACTION
// (built under "Spearman@Legions"), as its model is; the Dawn's body keeps the type's own. The real chain of HOLCorpse::Lay on the
// test world's entity manager, under a fixture that gives the Legions' Spearman another model (health 777: other constants, so a
// template of its own, as a mesh override would).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLFactionCorpseTest, "HeroesOfLiberty.Match.Factions.Corpse", UE::HeroesOfLiberty::Tests::Factions::Flags)
bool FHOLFactionCorpseTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Factions;
	FWorld Test;
	if (!TestTrue(TEXT("the test world stands"), Test.IsReady()))
	{
		return false;
	}
	UMassEntitySubsystem* Mass = Test.World->GetSubsystem<UMassEntitySubsystem>();
	if (!TestNotNull(TEXT("the entity subsystem"), Mass))
	{
		return false;
	}
	FMassEntityManager& EntityManager = Mass->GetMutableEntityManager();
	FFixtureTable Fixture(FixtureBirthOverrides);
	TestFalse(TEXT("before any body: no Legions body template"), Test.Units->HasTemplate(Spearman, EHOLUnitTemplateKind::Corpse, Legions));

	TArray<FHOLCorpseSeed> Seeds;
	for (int32 Slot = 0; Slot < 2; ++Slot)
	{
		FHOLCorpseSeed& Seed = Seeds.AddDefaulted_GetRef();
		Seed.TypeName = Spearman;
		Seed.Corpse.TypeName = Spearman;
		Seed.Corpse.OwnerPlayer = static_cast<uint8>(Slot);
		Seed.Corpse.Base = FTransform(FVector(1000.0 * (Slot + 1), 0.0, 0.0));
	}
	TArray<FMassEntityHandle> Bodies;
	HOLCorpse::Lay(EntityManager, *Test.Units, Seeds, &Bodies);

	if (TestEqual(TEXT("a body for the Dawn's Spearman and one for the Legions'"), Bodies.Num(), 2))
	{
		for (int32 Slot = 0; Slot < 2; ++Slot)
		{
			const FHOLCorpseFragment* Corpse = EntityManager.GetFragmentDataPtr<FHOLCorpseFragment>(Bodies[Slot]);
			if (TestNotNull(TEXT("the body's fragment"), Corpse))
			{
				TestEqual(TEXT("the body keeps its owner"), static_cast<int32>(Corpse->OwnerPlayer), Slot);
			}
		}
	}
	TestTrue(TEXT("the Legions' body was made from the Legions' body template"), Test.Units->HasTemplate(Spearman, EHOLUnitTemplateKind::Corpse, Legions));
	TestTrue(TEXT("... and the Dawn's key is still the type's own"), Test.Units->GetTemplateKey(Spearman, Dawn) == Spearman);
	TestTrue(TEXT("the type's own body template is built (the Dawn's)"), Test.Units->HasTemplate(Spearman, EHOLUnitTemplateKind::Corpse));
	return true;
}

// L4 (LegionsInProgress.md, plan step 2): the Damned Warrior is the Legions' Barracks unit, through the real chain and the real
// tables: the Legions' Barracks grid shows it and the Dawn's does not; a DamnedWarrior ordered at the Legions' Barracks is queued and
// paid at the faction's price (the row's, no figure written here); the same order at the Dawn's Barracks is refused by the server and
// pays nothing. Red until the DamnedWarrior row and the Barracks' Produces exist (plan step 3).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLFactionWarriorGridTest, "HeroesOfLiberty.Match.Factions.WarriorGrid", UE::HeroesOfLiberty::Tests::Factions::Flags)
bool FHOLFactionWarriorGridTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Factions;
	FWorld Test;
	if (!TestTrue(TEXT("the test world stands"), Test.IsReady()))
	{
		return false;
	}
	const FName Barracks(TEXT("Barracks"));
	const FName Warrior(TEXT("DamnedWarrior"));
	const FHOLUnitTypeRow* WarriorRow = Test.Units->FindTypeRowFor(Warrior, 1);
	const FHOLBuildingTypeRow* BarracksRow = UHOLBuildingSettings::FindType(Barracks);
	if (!TestNotNull(TEXT("the DamnedWarrior row (Legions)"), WarriorRow) || !TestNotNull(TEXT("the Barracks row"), BarracksRow))
	{
		return false;
	}
	TestTrue(TEXT("the Barracks produces the Damned Warrior"), BarracksRow->Produces.Contains(Warrior));
	TestTrue(TEXT("the Legions' Barracks grid shows the Damned Warrior"), HOLFactionRules::FilterProduces(Test.World, BarracksRow->Produces, 1).Contains(Warrior));
	TestFalse(TEXT("the Dawn's Barracks grid does not"), HOLFactionRules::FilterProduces(Test.World, BarracksRow->Produces, 0).Contains(Warrior));
	TestFalse(TEXT("the Dawn is not offered the type (server rule)"), HOLFactionRules::IsUnitOpenTo(Test.World, Warrior, 0));
	TestTrue(TEXT("the Legions are"), HOLFactionRules::IsUnitOpenTo(Test.World, Warrior, 1));

	Test.State->SetTierOverride(0, 1);
	Test.State->SetTierOverride(1, 1);
	AHOLBuilding* Houses[2] = { nullptr, nullptr };
	AHOLPlayerState* Payers[2] = { nullptr, nullptr };
	for (int32 Slot = 0; Slot < 2; ++Slot)
	{
		Houses[Slot] = Test.World->SpawnActor<AHOLBuilding>(FVector(Slot * -20000.0 + 4000.0, 0.0, 0.0), FRotator::ZeroRotator);
		Payers[Slot] = Test.FindPlayerState(Slot);
		if (!TestNotNull(TEXT("a Barracks"), Houses[Slot]) || !TestNotNull(TEXT("the slot's player state"), Payers[Slot]))
		{
			return false;
		}
		Houses[Slot]->Setup(Barracks, static_cast<uint8>(Slot), static_cast<uint8>(Slot));
		Payers[Slot]->SetResources(FHOLResources(5000, 5000, 5000, 5000));
		FHOLProductionCommand Command;
		Command.PlayerIndex = Slot;
		Command.Building = Houses[Slot];
		Command.TypeName = Warrior;
		Test.Commands->IssueProductionOrder(Command);
	}
	Test.RunStep(1);
	TestEqual(TEXT("the Dawn's Barracks refused the Damned Warrior"), Houses[0]->GetProductionQueue().Num(), 0);
	TestTrue(TEXT("... and the Dawn paid nothing"), Payers[0]->GetResources() == FHOLResources(5000, 5000, 5000, 5000));
	TestEqual(TEXT("the Legions' Barracks queued it"), Houses[1]->GetProductionQueue().Num(), 1);
	const FHOLResources Paid = Payers[1]->GetResources();
	TestEqual(TEXT("the Legions paid the row's food"), 5000 - Paid.Food, WarriorRow->Cost.Food);
	TestEqual(TEXT("the Legions paid the row's gold"), 5000 - Paid.Gold, WarriorRow->Cost.Gold);
	return true;
}

// A2 (S2-c step 9), client model: the morale effect mask the server sent with a unit's state (HOLNetUnitState.EffectMask) is in the view the client
// makes of that unit (UHOLUnitReceptionSubsystem::MakeView -> FHOLUnitView::EffectMask), which is what the script's HOLMoraleView::Read draws from.
// Real chain: the unit received in a slot, its display entity created, its view made; a unit received without mask has none.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLMoraleMaskClientViewTest, "HeroesOfLiberty.Match.Morale.ClientViewMask", UE::HeroesOfLiberty::Tests::Factions::Flags)
bool FHOLMoraleMaskClientViewTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Factions;
	FWorld Test;
	if (!TestTrue(TEXT("the test world stands"), Test.IsReady()))
	{
		return false;
	}
	UHOLUnitReceptionSubsystem* Reception = Test.World->GetSubsystem<UHOLUnitReceptionSubsystem>();
	if (!TestNotNull(TEXT("the reception subsystem"), Reception))
	{
		return false;
	}
	FHOLNetUnitState Marked = FHOLNetUnitState::Make(FVector(500.0, 0.0, 0.0), FVector::ZeroVector, EHOLUnitActivity::Idle, 1);
	Marked.EffectMask = (1 << 0) | (1 << 3); // under the effects of rows 0 and 3
	const FHOLNetUnitState Plain = FHOLNetUnitState::Make(FVector(600.0, 0.0, 0.0), FVector::ZeroVector, EHOLUnitActivity::Idle, 1);
	TestTrue(TEXT("the unit under effects is displayed"), Reception->ReceiveUnitForTest(201, Spearman, 0, Marked));
	TestTrue(TEXT("the unit without effect is displayed"), Reception->ReceiveUnitForTest(202, Spearman, 0, Plain));
	FHOLUnitView MarkedView;
	FHOLUnitView PlainView;
	if (TestTrue(TEXT("the marked view is made"), Reception->GetDisplayedUnit(201, MarkedView))
		&& TestTrue(TEXT("the plain view is made"), Reception->GetDisplayedUnit(202, PlainView)))
	{
		TestEqual(TEXT("the client's view of a unit under effects carries the received mask"), static_cast<int32>(MarkedView.EffectMask), (1 << 0) | (1 << 3));
		TestEqual(TEXT("the client's view of a unit without effect carries no mask"), static_cast<int32>(PlainView.EffectMask), 0);
	}
	return true;
}

// A2 (S2-c step 9) R2, solo / server model: a unit of the local simulation under a morale effect has that effect in its view
// (UHOLUnitSubsystem::GetUnitView -> FHOLUnitView::EffectMask), as the client's view has it from the received mask; else the morale pastille stays empty.
// Real chain: two real units born, the effect posed on the fragment of one (HOLMorale::Apply, as the rage does), the views read back.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLMoraleMaskSoloViewTest, "HeroesOfLiberty.Match.Morale.SoloViewMask", UE::HeroesOfLiberty::Tests::Factions::Flags)
bool FHOLMoraleMaskSoloViewTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::Factions;
	FWorld Test;
	if (!TestTrue(TEXT("the test world stands"), Test.IsReady()))
	{
		return false;
	}
	UMassEntitySubsystem* EntitySubsystem = Test.World->GetSubsystem<UMassEntitySubsystem>();
	if (!TestNotNull(TEXT("the entity subsystem"), EntitySubsystem)
		|| !TestTrue(TEXT("Peasants asked for slot 0"), AHeroesOfLibertyGameModeBase::SpawnStartingPeasants(*Test.World, 0, *Test.Centre[0], 2)))
	{
		return false;
	}
	Test.Units->ServeBirthRequests();
	TArray<uint32> Ids;
	Test.Units->GetAllUnitIds(Ids);
	Ids.Sort();
	if (!TestEqual(TEXT("two units were born"), Ids.Num(), 2))
	{
		return false;
	}
	FMassEntityManager& EntityManager = EntitySubsystem->GetMutableEntityManager();
	FHOLMoraleFragment* Morale = EntityManager.GetFragmentDataPtr<FHOLMoraleFragment>(Test.Units->FindEntity(Ids[0]));
	if (!TestNotNull(TEXT("the unit has a morale fragment"), Morale))
	{
		return false;
	}
	HOLMorale::Apply(Morale->State, HOLMorale::MakeEffectFromRow(HOLMoraleTableRows::HOLMoraleNecroticRage));
	FHOLUnitView MarkedView;
	FHOLUnitView PlainView;
	if (TestTrue(TEXT("the marked view is made"), Test.Units->GetUnitView(Ids[0], MarkedView))
		&& TestTrue(TEXT("the plain view is made"), Test.Units->GetUnitView(Ids[1], PlainView)))
	{
		TestEqual(TEXT("the solo view of a unit under an effect carries its mask"), static_cast<int32>(MarkedView.EffectMask), 1 << HOLMoraleTableRows::HOLMoraleNecroticRage);
		TestTrue(TEXT("R1: the solo view of a unit under a timed effect carries the seconds left of its longest effect"), MarkedView.EffectSecondsLeft > 0);
		TestEqual(TEXT("the solo view of a unit without effect carries no mask"), static_cast<int32>(PlainView.EffectMask), 0);
	}
	TArray<FHOLUnitView> Views;
	Test.Units->GetUnitViews(Views);
	int32 Marked = 0;
	for (const FHOLUnitView& View : Views)
	{
		Marked += View.EffectMask != 0 ? 1 : 0;
	}
	TestEqual(TEXT("GetUnitViews carries the mask too (one unit under effect)"), Marked, 1);
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
