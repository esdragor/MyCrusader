// Copyright Epic Games, Inc. All Rights Reserved.

#include "Engine/Engine.h"
#include "Engine/World.h"
#include "HAL/IConsoleManager.h"
#include "MassEntitySubsystem.h"
#include "MassExecutor.h"
#include "MassProcessingContext.h"
#include "Misc/AutomationTest.h"
#include "Simulation/HOLCombatProcessor.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLSpecEffectsLibrary.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"
#include "Tests/HOLSpecRuleProbe.h"
#include "UObject/Package.h"

#if WITH_DEV_AUTOMATION_TESTS

// SAURON-1455 (D941 answer B): the lanes' damage rules of HOLSpecEffects.as reach the REAL blow of UHOLCombatProcessor::Execute through the hook
// of UHOLSpecEffectsLibrary, behind hol.Spec.Effects.Enabled (default 0: the game does not change). The REAL chain: a Spearman of slot 1 strikes a
// Man-at-arms of slot 0 for ten seconds; the loss of the victim is read off its fragment, blow by blow. The rule here is a stand-in for the script
// rule (the script binding is not run in a unit test): "+15 % on the FIRST blow", the Iron charge figure of OpenRanksChargeDamage; what is under
// test is the C++ side: the gate, the first-blow input read from the Mass state, the inputs handed over, and the blow that is really dealt.
// The expected figures come from the plain fight (cvar 0), never typed.
namespace UE::HeroesOfLiberty::Tests::SpecEffectsCombat
{
	constexpr EAutomationTestFlags Flags = EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter;
	constexpr int32 ChargePercent = 15;

	struct FRun
	{
		bool bValid = false;
		TArray<float> BlowLosses;
		TArray<FHOLSpecDamageInputs> Calls;
	};

	// One fight of ten seconds with hol.Spec.Effects.Enabled = Enabled and the stand-in rule bound.
	// StrikerType: the slot-1 attacker (a Spearman by default; an Archer for the ranged input). Probe: when set, the rule is bound BY NAME on it
	// (UHOLSpecEffectsLibrary::BindDamageRuleByName) in place of the native stand-in, as the script's installer does.
	FRun Fight(FAutomationTestBase& Test, const int32 Enabled, const FName StrikerType = FName(TEXT("Spearman")), UHOLSpecRuleProbe* Probe = nullptr)
	{
		FRun Result;
		IConsoleVariable* CombatEnabled = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Combat.Enabled"));
		IConsoleVariable* EffectsEnabled = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Spec.Effects.Enabled"));
		if (!Test.TestNotNull(TEXT("hol.Combat.Enabled"), CombatEnabled) || !Test.TestNotNull(TEXT("hol.Spec.Effects.Enabled (registered by HOLSpecEffectsLibrary.cpp)"), EffectsEnabled))
		{
			return Result;
		}
		const int32 FormerCombat = CombatEnabled->GetInt();
		const int32 FormerEffects = EffectsEnabled->GetInt();
		CombatEnabled->Set(1, ECVF_SetByCode);
		EffectsEnabled->Set(Enabled, ECVF_SetByCode);
		if (Probe)
		{
			UHOLSpecEffectsLibrary::BindDamageRuleByName(Probe, FName(TEXT("Rule")));
		}
		else
		{
			UHOLSpecEffectsLibrary::SetNativeDamageRule([&Result](const FHOLSpecDamageInputs& Inputs)
			{
				Result.Calls.Add(Inputs);
				return Inputs.bFirstBlow ? Inputs.Base + (Inputs.Base * ChargePercent) / 100 : Inputs.Base;
			});
		}

		UWorld* World = UWorld::CreateWorld(EWorldType::Game, /*bInformEngineOfWorld*/ false);
		FWorldContext& Context = GEngine->CreateNewWorldContext(EWorldType::Game);
		Context.SetCurrentWorld(World);
		World->InitializeActorsForPlay(FURL());

		UHOLUnitSubsystem* Units = World->GetSubsystem<UHOLUnitSubsystem>();
		UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>();
		UMassEntitySubsystem* EntitySubsystem = World->GetSubsystem<UMassEntitySubsystem>();
		if (Test.TestNotNull(TEXT("units"), Units) && Test.TestNotNull(TEXT("simulation"), Simulation) && Test.TestNotNull(TEXT("entities"), EntitySubsystem))
		{
			TSharedPtr<FMassEntityManager> EntityManager = EntitySubsystem->GetMutableEntityManager().AsShared();
			UHOLCombatProcessor* Combat = NewObject<UHOLCombatProcessor>(Simulation);
			Combat->CallInitialize(Simulation, EntityManager.ToSharedRef());
			const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
			int64 Step = 0;
			const auto RunStep = [Simulation, Units, Combat, &EntityManager, StepSeconds, &Step]
			{
				++Step;
				Simulation->GetOnStepStarted().Broadcast(Step);
				Units->ServeBirthRequests();
				FMassProcessingContext ProcessingContext(EntityManager, StepSeconds);
				UE::Mass::Executor::Run(*Combat, ProcessingContext);
				Units->FlushDestructions();
				Simulation->GetOnStepEnded().Broadcast(Step);
			};
			// Born again until its identifier is a multiple of 4 (one search step of 4), as HeroesOfLiberty.Morale.MoraleDealtPercentRaisesDamage.
			const auto Place = [Units](const FName Type, const int32 Owner, const FVector& Location)
			{
				for (int32 Attempt = 0; Attempt < 8; ++Attempt)
				{
					TArray<uint32> Before;
					Units->GetAllUnitIds(Before);
					FHOLUnitSpawnRequest Request;
					Request.TypeName = Type;
					Request.Count = 1;
					Request.OwnerPlayer = static_cast<uint8>(Owner);
					Request.Center = Location;
					Units->RequestUnits(Request);
					Units->ServeBirthRequests();
					TArray<uint32> After;
					Units->GetAllUnitIds(After);
					uint32 Born = 0;
					for (const uint32 Id : After)
					{
						Born = Before.Contains(Id) ? Born : Id;
					}
					if (Born == 0 || Born % 4 == 0)
					{
						return Born;
					}
					const uint32 Again[] = { Born };
					Units->RequestDestroyUnits(Again);
					Units->FlushDestructions();
				}
				return 0u;
			};
			const auto StateOf = [Units, &EntityManager](const uint32 Id)
			{
				const FMassEntityHandle Entity = Id != 0 ? Units->FindEntity(Id) : FMassEntityHandle();
				return Entity.IsSet() ? EntityManager->GetFragmentDataPtr<FHOLUnitStateFragment>(Entity) : nullptr;
			};

			const uint32 Victim = Place(FName(TEXT("ManAtArms")), 0, FVector(300.0, 0.0, 0.0));
			const uint32 Striker = Place(StrikerType, 1, FVector(400.0, 0.0, 0.0));
			FHOLUnitStateFragment* VictimState = StateOf(Victim);
			FHOLUnitStateFragment* StrikerState = StateOf(Striker);
			if (Test.TestTrue(TEXT("a Man-at-arms of slot 0, a Spearman of slot 1"), VictimState && StrikerState))
			{
				VictimState->CurrentHealth = 100000.f;
				StrikerState->CurrentHealth = 100000.f;
				float Last = VictimState->CurrentHealth;
				for (int32 Steps = 0; Steps < FMath::CeilToInt(10.f / StepSeconds); ++Steps)
				{
					RunStep();
					const float Now = StateOf(Victim)->CurrentHealth;
					if (Now < Last)
					{
						Result.BlowLosses.Add(Last - Now);
					}
					Last = Now;
				}
				Result.bValid = true;
			}
		}

		UHOLSpecEffectsLibrary::ClearDamageRule();
		EffectsEnabled->Set(FormerEffects, ECVF_SetByCode);
		CombatEnabled->Set(FormerCombat, ECVF_SetByCode);
		GEngine->DestroyWorldContext(World);
		World->DestroyWorld(false);
		return Result;
	}
}

// RED while the combat does not call the lanes' rule: with the cvar at 1 the first blow of the Iron charge does 15 % more than the plain first blow
// (the figure of the plain fight, cvar 0), and the second blow does not (the rule gets bFirstBlow = false: Combat.Hits is read BEFORE the blow counts).
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLSpecEffectsFirstBlowTest, "HeroesOfLiberty.SpecEffects.FirstBlowRaisedByTheLaneRule", UE::HeroesOfLiberty::Tests::SpecEffectsCombat::Flags)

bool FHOLSpecEffectsFirstBlowTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::SpecEffectsCombat;
	const FRun Plain = Fight(*this, 0);
	const FRun Lane = Fight(*this, 1);
	if (TestTrue(TEXT("both fights ran"), Plain.bValid && Lane.bValid)
		&& TestTrue(TEXT("the striker hit at least twice in both fights"), Plain.BlowLosses.Num() >= 2 && Lane.BlowLosses.Num() >= 2))
	{
		TestEqual(TEXT("cvar 1: the first blow does the lane's +15 % of the plain first blow"), Lane.BlowLosses[0], Plain.BlowLosses[0] * (100.f + static_cast<float>(ChargePercent)) / 100.f, 0.05f);
		TestEqual(TEXT("cvar 1: the second blow is the plain one"), Lane.BlowLosses[1], Plain.BlowLosses[1], 0.05f);
		TestTrue(TEXT("cvar 0: the rule is never asked (the game does not change)"), Plain.Calls.Num() == 0);
	}
	return true;
}

// RED while the combat hands the rule nothing: the inputs read from the Mass state (the striker's slot and type, the target's type, whether it is
// cavalry, whether it is the first blow) are the ones of the fight.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLSpecEffectsInputsTest, "HeroesOfLiberty.SpecEffects.RuleGetsTheBlowInputs", UE::HeroesOfLiberty::Tests::SpecEffectsCombat::Flags)

bool FHOLSpecEffectsInputsTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::SpecEffectsCombat;
	const FRun Lane = Fight(*this, 1);
	if (TestTrue(TEXT("the fight ran and the rule was asked at least twice"), Lane.bValid && Lane.Calls.Num() >= 2))
	{
		// Both units fight (the Man-at-arms of slot 0 strikes too and its blow comes first in the list): the Spearman's own calls are picked by attacker slot.
		TArray<FHOLSpecDamageInputs> StrikerCalls;
		for (const FHOLSpecDamageInputs& Call : Lane.Calls)
		{
			if (Call.AttackerSlot == 1)
			{
				StrikerCalls.Add(Call);
			}
		}
		if (!TestTrue(TEXT("the Spearman's rule was asked at least twice"), StrikerCalls.Num() >= 2))
		{
			return true;
		}
		const FHOLSpecDamageInputs& First = StrikerCalls[0];
		TestEqual(TEXT("the striker's slot"), First.AttackerSlot, 1);
		TestEqual(TEXT("the striker's type"), First.AttackerType, FName(TEXT("Spearman")));
		TestEqual(TEXT("the target's type"), First.TargetType, FName(TEXT("ManAtArms")));
		TestFalse(TEXT("a Man-at-arms is not cavalry"), First.bTargetIsCavalry);
		TestTrue(TEXT("the first call is the first blow"), First.bFirstBlow);
		TestTrue(TEXT("the base handed over is the plain blow (positive)"), First.Base > 0);
		TestFalse(TEXT("the second call is not the first blow"), StrikerCalls[1].bFirstBlow);
	}
	return true;
}

// FARAMIR-2250 (plan ELROND-1418): RED while BindDamageRuleByName binds nothing. The rule is bound BY NAME on a probe whose UFUNCTION doubles the blow:
// the victim's first-blow loss is twice the plain fight's (cvar 0, never typed) and the probe was really asked. Same fight, same Spearman.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLSpecEffectsBindByNameTest, "HeroesOfLiberty.SpecEffects.BindByNameReachesTheBlow", UE::HeroesOfLiberty::Tests::SpecEffectsCombat::Flags)

bool FHOLSpecEffectsBindByNameTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::SpecEffectsCombat;
	UHOLSpecRuleProbe* Probe = NewObject<UHOLSpecRuleProbe>(GetTransientPackage());
	const FRun Plain = Fight(*this, 0);
	const FRun Named = Fight(*this, 1, FName(TEXT("Spearman")), Probe);
	if (TestTrue(TEXT("both fights ran with at least one blow"), Plain.bValid && Named.bValid && Plain.BlowLosses.Num() >= 1 && Named.BlowLosses.Num() >= 1))
	{
		TestTrue(TEXT("the rule bound by name was asked"), Probe->Calls > 0);
		TestEqual(TEXT("the first blow is twice the plain one"), Named.BlowLosses[0], Plain.BlowLosses[0] * 2.f, 0.05f);
	}
	return true;
}

// RED while a name that is no UFUNCTION of the owner still binds something (or a null owner crashes): nothing is bound, the rule is not active, the blow is
// the plain one.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLSpecEffectsBindByNameUnknownTest, "HeroesOfLiberty.SpecEffects.BindByNameUnknownFunctionIsInert", UE::HeroesOfLiberty::Tests::SpecEffectsCombat::Flags)

bool FHOLSpecEffectsBindByNameUnknownTest::RunTest(const FString& Parameters)
{
	UHOLSpecRuleProbe* Probe = NewObject<UHOLSpecRuleProbe>(GetTransientPackage());
	IConsoleVariable* EffectsEnabled = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Spec.Effects.Enabled"));
	if (!TestNotNull(TEXT("hol.Spec.Effects.Enabled"), EffectsEnabled))
	{
		return true;
	}
	const int32 Former = EffectsEnabled->GetInt();
	EffectsEnabled->Set(1, ECVF_SetByCode);
	AddExpectedError(TEXT("BindDamageRuleByName"), EAutomationExpectedErrorFlags::Contains, 0);
	UHOLSpecEffectsLibrary::BindDamageRuleByName(Probe, FName(TEXT("NoSuchRule")));
	UHOLSpecEffectsLibrary::BindDamageRuleByName(nullptr, FName(TEXT("Rule")));
	TestFalse(TEXT("an unknown function or a null owner binds nothing"), UHOLSpecEffectsLibrary::IsActive());
	FHOLSpecDamageInputs Inputs;
	Inputs.Base = 560;
	TestEqual(TEXT("the blow is the plain one"), UHOLSpecEffectsLibrary::ApplyDamageRule(Inputs), 560);
	UHOLSpecEffectsLibrary::BindDamageRuleByName(Probe, FName(TEXT("Rule")));
	TestTrue(TEXT("a known function binds (control)"), UHOLSpecEffectsLibrary::IsActive());
	TestEqual(TEXT("and the rule is the probe's (double)"), UHOLSpecEffectsLibrary::ApplyDamageRule(Inputs), 1120);
	UHOLSpecEffectsLibrary::ClearDamageRule();
	EffectsEnabled->Set(Former, ECVF_SetByCode);
	return true;
}

// FARAMIR-2250 (Stone lane): RED while the combat leaves the new inputs at their defaults. An Archer (slot 1, ranged) striking a Man-at-arms (slot 0, standing
// with the default FrontYaw 0, so its front half-plane is +X where the Archer stands): bRanged and bFromFront true, bTargetIsWall false; the Spearman's
// calls are not ranged.
IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLSpecEffectsStoneInputsTest, "HeroesOfLiberty.SpecEffects.RuleGetsRangedFrontWallInputs", UE::HeroesOfLiberty::Tests::SpecEffectsCombat::Flags)

bool FHOLSpecEffectsStoneInputsTest::RunTest(const FString& Parameters)
{
	using namespace UE::HeroesOfLiberty::Tests::SpecEffectsCombat;
	const FRun Shot = Fight(*this, 1, FName(TEXT("Archer")));
	const FRun Melee = Fight(*this, 1);
	if (TestTrue(TEXT("both fights ran"), Shot.bValid && Melee.bValid))
	{
		const auto FirstOf = [](const FRun& Run, const FName Type) -> const FHOLSpecDamageInputs*
		{
			for (const FHOLSpecDamageInputs& Call : Run.Calls)
			{
				if (Call.AttackerSlot == 1 && Call.AttackerType == Type)
				{
					return &Call;
				}
			}
			return nullptr;
		};
		const FHOLSpecDamageInputs* Arrow = FirstOf(Shot, FName(TEXT("Archer")));
		const FHOLSpecDamageInputs* Thrust = FirstOf(Melee, FName(TEXT("Spearman")));
		if (TestNotNull(TEXT("the Archer's rule call"), Arrow) && TestNotNull(TEXT("the Spearman's rule call"), Thrust))
		{
			TestTrue(TEXT("an Archer's blow is ranged"), Arrow->bRanged);
			TestTrue(TEXT("it comes from the front of the Man-at-arms (FrontYaw 0, the Archer at +X)"), Arrow->bFromFront);
			TestFalse(TEXT("a Man-at-arms is not a wall"), Arrow->bTargetIsWall);
			TestFalse(TEXT("a Spearman's blow is not ranged"), Thrust->bRanged);
		}
	}
	return true;
}

#endif // WITH_DEV_AUTOMATION_TESTS
