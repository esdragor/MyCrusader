// Copyright Epic Games, Inc. All Rights Reserved.

#include "Simulation/HOLHealProcessor.h"

#include "Buildings/HOLBuilding.h"
#include "Commands/HOLCommandSubsystem.h"
#include "Commands/HOLUnitCommand.h"
#include "Engine/World.h"
#include "HAL/IConsoleManager.h"
#include "HeroesOfLibertyLog.h"
#include "MassCommonFragments.h"
#include "MassCommonTypes.h"
#include "MassEntitySubsystem.h"
#include "MassExecutionContext.h"
#include "Match/HOLDiplomacyRules.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchConfig.h"
#include "Match/HOLSpecializationSubsystem.h"
#include "Match/HOLVictoryRules.h"
#include "Simulation/HOLCombatRules.h"
#include "Simulation/HOLHealRules.h"
#include "Simulation/HOLHeroAbilityRules.h"
#include "Simulation/HOLHeroSheet.h"
#include "Simulation/HOLHeroSubsystem.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"
#include "Simulation/HOLZoneEffectRules.h"

namespace UE::HeroesOfLiberty::Heal
{
	// F7 (Retours/Q-garrison-soin.md, D693): is a garrisoned unit healed (and does a garrisoned healer heal)? 0 = A: no, it is off the field
	// (default, the question's recommendation); 1 = B: as on the field, its body at its building's centre.
	int32 GarrisonHealInside = 0;
	FAutoConsoleVariableRef CVarGarrisonHealInside(TEXT("hol.Garrison.HealInside"), GarrisonHealInside,
		TEXT("F7: 0 = a garrisoned unit is neither healed nor heals (off the field, default); 1 = as on the field (Retours/Q-garrison-soin.md)."));

	// Aube A5b + A10 (GALADRIEL-1329c): the Monastere's heal rate. The tier 2 option that is the Monastere (-1 = none: the seats keep the base rate) and the HP
	// healed per Honor once it is applied (0 = no bonus). The game values are still to be proposed (D345): inert by default, as hol.Lices.*.
	TAutoConsoleVariable<int32> CVarMonasteryOption(TEXT("hol.Honor.MonasteryOption"), -1,
		TEXT("Aube A10 Monastere: the tier 2 option (0, 1...) that is the Monastere; -1 (default): none, every seat heals at the base rate per Honor. The game value is still to be proposed (D345)."));
	TAutoConsoleVariable<int32> CVarMonasteryHealHpPerPoint(TEXT("hol.Honor.MonasteryHealHpPerPoint"), 0,
		TEXT("Aube A10 Monastere: HP healed per Honor of a seat that applied the Monastere (a smaller number than the base rate); 0 (default): no bonus. The game value is still to be proposed (D345)."));
	// SAURON-1345 (D1058 Q2 = A, prio:43; C++ because the heal is a per-unit, per-step Mass rule, D839): the Monastere makes the Luminous Monks heal
	// this many percent more hit points (default 25; 0 = as before).
	TAutoConsoleVariable<int32> CVarMonasteryHealPercent(TEXT("hol.Honor.MonasteryHealPercent"), 25,
		TEXT("Aube Monastere (D1058): +N % hit points healed by the Monks of a seat that applied the Monastere (hol.Honor.MonasteryOption); default 25, 0 = as before."));

	/**
	 * The percent a seat's Monk heals more once it applied the Monastere, 0 otherwise (no option, percent 0, no world). "Applied" is asked from the
	 * specialization board, the ONE source (HOLHonorSources::IsMonasteryActive through HealHpPerHonorOf): with a base of 2 and a Monastere value of 1,
	 * the board answers 1 for a seat that applied the Monastere (a Dawn seat) and 2 for any other.
	 */
	int32 MonasteryHealPercentOf(const UWorld* World, const int32 Slot)
	{
		const int32 Percent = CVarMonasteryHealPercent.GetValueOnGameThread();
		const int32 Option = CVarMonasteryOption.GetValueOnGameThread();
		if (!World || Percent <= 0 || Option < 0)
		{
			return 0;
		}
		return UHOLSpecializationSubsystem::HealHpPerHonorOf(World, Slot, 2, Option, 1) == 1 ? Percent : 0;
	}

	// Aube A5d: HP the Knight's Challenge absorbs (the share of the blow it takes) per Honor; 0 (default) = that source is off. The game value is still to be proposed (D345).
	TAutoConsoleVariable<int32> CVarAbsorbHpPerPoint(TEXT("hol.Honor.AbsorbHpPerPoint"), 0,
		TEXT("Aube A5d: HP absorbed by the Knight's Challenge that make 1 Honor for the Knight's owner; 0 (default): off. The game value is still to be proposed (D345)."));
}

TArray<UHOLHealProcessor::FLink> UHOLHealProcessor::Links;
double UHOLHealProcessor::TotalHealed = 0.;
int64 UHOLHealProcessor::HealSteps = 0;
int32 UHOLHealProcessor::LastCandidateCount = 0;
TMap<uint32, UHOLHealProcessor::FOrder> UHOLHealProcessor::Orders;
bool UHOLHealProcessor::bIssuing = false;
int32 UHOLHealProcessor::HonorHpPerPoint = 0;
int32 UHOLHealProcessor::HonorCap = 0;
int32 UHOLHealProcessor::HonorKillGain = 0;
int32 UHOLHealProcessor::HonorKillRadiusCm = 0;
TArray<double> UHOLHealProcessor::HonorPendingHp;
TArray<double> UHOLHealProcessor::HonorAbsorbPendingHp;

void UHOLHealProcessor::AddHonorHp(const int32 Slot, const double Hp)
{
	if (HonorHpPerPoint > 0 && Hp > 0. && HonorPendingHp.IsValidIndex(Slot))
	{
		HonorPendingHp[Slot] += Hp;
	}
}

void UHOLHealProcessor::AddAbsorbHp(const UWorld* World, const int32 Slot, const double Hp)
{
	const int32 Rate = UE::HeroesOfLiberty::Heal::CVarAbsorbHpPerPoint.GetValueOnGameThread();
	if (Rate <= 0 || HonorCap <= 0 || Hp <= 0. || !HonorAbsorbPendingHp.IsValidIndex(Slot))
	{
		return;
	}
	HonorAbsorbPendingHp[Slot] += Hp;
	const int32 Points = FMath::FloorToInt32(HonorAbsorbPendingHp[Slot] / Rate);
	if (Points > 0)
	{
		HonorAbsorbPendingHp[Slot] -= static_cast<double>(Points) * Rate;
		CreditHonorPoints(World, Slot, Points);
	}
}

void UHOLHealProcessor::CreditHonor(const UWorld* World)
{
	AHOLGameState* GameState = HonorHpPerPoint > 0 && World ? World->GetGameState<AHOLGameState>() : nullptr;
	if (!GameState)
	{
		return;
	}
	for (int32 Slot = 0; Slot < HonorPendingHp.Num(); ++Slot)
	{
		// A5b + A10: the seat's rate (the Monastere's once applied, asked from the specialization board), the base rate otherwise.
		const int32 MonasteryRate = UE::HeroesOfLiberty::Heal::CVarMonasteryHealHpPerPoint.GetValueOnGameThread();
		const int32 SeatRate = MonasteryRate > 0
			? UHOLSpecializationSubsystem::HealHpPerHonorOf(World, Slot, HonorHpPerPoint, UE::HeroesOfLiberty::Heal::CVarMonasteryOption.GetValueOnGameThread(), MonasteryRate)
			: HonorHpPerPoint;
		if (SeatRate <= 0)
		{
			continue;
		}
		const int32 Points = FMath::FloorToInt32(HonorPendingHp[Slot] / SeatRate);
		if (Points <= 0)
		{
			continue;
		}
		HonorPendingHp[Slot] -= static_cast<double>(Points) * SeatRate;
		CreditHonorPoints(World, Slot, Points);
	}
}

void UHOLHealProcessor::CreditHonorPoints(const UWorld* World, const int32 Slot, const int32 Points)
{
	AHOLGameState* GameState = Points > 0 && World ? World->GetGameState<AHOLGameState>() : nullptr;
	// Only the Dawn has the Honor gauge (faction 0, as AHOLGameState::GetSlotFaction); the others earn nothing.
	if (!GameState || GameState->GetSlotFaction(Slot) != 0)
	{
		return;
	}
	// The gauge accessors are private in C++ (the script reads them by reflection): same path here, no change of visibility.
	UFunction* Getter = GameState->FindFunction(TEXT("GetFactionResource"));
	UFunction* Setter = GameState->FindFunction(TEXT("SetFactionResource"));
	if (Getter && Setter)
	{
		struct FGetParams { int32 Slot; int32 ReturnValue; };
		struct FSetParams { int32 Slot; int32 Value; };
		// REVUE-1123pm G2: ProcessEvent copies the function's whole parameter block over our local structs; if the signature of the
		// script / C++ function changed (type, extra parameter), it would write outside them (silent stack corruption). Size and count
		// of parameters are checked first: on a mismatch, no credit at all (ensure = one message, never a crash of the game).
		if (!ensureMsgf(ParmsSizeMatches(Getter, sizeof(FGetParams), 2) && ParmsSizeMatches(Setter, sizeof(FSetParams), 2),
			TEXT("UHOLHealProcessor::CreditHonorPoints: GetFactionResource / SetFactionResource no longer have the expected parameters (%d and %d bytes, 2 each): the Honor is not credited."),
			static_cast<int32>(sizeof(FGetParams)), static_cast<int32>(sizeof(FSetParams))))
		{
			return;
		}
		FGetParams Current{ Slot, 0 };
		GameState->ProcessEvent(Getter, &Current);
		// REVUE-1123 G5: never lowers a gauge already above the cap (120 stays 120): credits only below it.
		FSetParams Next{ Slot, FMath::Max(Current.ReturnValue, FMath::Min(Current.ReturnValue + Points, HonorCap)) };
		GameState->ProcessEvent(Setter, &Next);
	}
}

void UHOLHealProcessor::ResetHonor()
{
	HonorHpPerPoint = 0;
	HonorCap = 0;
	HonorKillGain = 0;
	HonorKillRadiusCm = 0;
	HonorPendingHp.Reset();
	HonorAbsorbPendingHp.Reset();
}

bool UHOLHealProcessor::ParmsSizeMatches(const UFunction* Function, const int32 ExpectedSize, const int32 ExpectedNumParms)
{
	return Function && Function->ParmsSize == ExpectedSize && Function->NumParms == ExpectedNumParms;
}

void UHOLHealProcessor::CreditKillHonor(const UWorld* World, const int32 Slot)
{
	// One path for the gauge: the same credit as the heal source (cap, floor, Dawn only).
	CreditHonorPoints(World, Slot, HonorKillGain);
}

void UHOLHealProcessor::ConfigureHonor(const int32 HpPerPoint, const int32 Cap, const int32 KillGain, const int32 KillRadiusCm)
{
	HonorHpPerPoint = FMath::Max(HpPerPoint, 0);
	HonorCap = FMath::Max(Cap, 0);
	HonorKillGain = FMath::Max(KillGain, 0);
	HonorKillRadiusCm = FMath::Max(KillRadiusCm, 0);
	HonorPendingHp.Init(0., FHOLMatchConfig::MaxSlots);
	HonorAbsorbPendingHp.Init(0., FHOLMatchConfig::MaxSlots);
}

void UHOLHealProcessor::OrderHeal(const uint32 HealerId, const uint32 TargetId)
{
	Orders.Add(HealerId, FOrder{ TargetId, -1 });
}

void UHOLHealProcessor::ClearOrders()
{
	Orders.Reset();
}

void UHOLHealProcessor::CancelOrders(const TConstArrayView<uint32> UnitIds)
{
	if (Orders.IsEmpty() || bIssuing)
	{
		return;
	}
	for (const uint32 UnitId : UnitIds)
	{
		Orders.Remove(UnitId);
	}
}

namespace
{
	FDelegateHandle HonorWorldCleanupHandle;

	// REVUE-1123pm G3: the end of a game world (a match, a test world) turns the Honor off. A game without the Dawn played after one with it,
	// or a test after another, so never inherits the settings or the pending hit points. The hook is installed once, by the class default object.
	void OnHonorWorldCleanup(UWorld* World, bool /*bSessionEnded*/, bool /*bCleanupResources*/)
	{
		if (World && World->IsGameWorld())
		{
			UHOLHealProcessor::ResetHonor();
		}
	}
}

UHOLHealProcessor::UHOLHealProcessor()
	: EntityQuery(*this)
{
	if (HasAnyFlags(RF_ClassDefaultObject) && !HonorWorldCleanupHandle.IsValid())
	{
		HonorWorldCleanupHandle = FWorldDelegates::OnWorldCleanup.AddStatic(&OnHonorWorldCleanup);
	}
	bAutoRegisterWithProcessingPhases = false; // fixed step only (D219)
	ExecutionFlags = static_cast<int32>(EProcessorExecutionFlags::Server | EProcessorExecutionFlags::Standalone);
	ExecutionOrder.ExecuteInGroup = UE::Mass::ProcessorGroupNames::Tasks;
	// After the combat of the step: the hits of the step come off first, the heal then goes on what is left.
	ExecutionOrder.ExecuteAfter.Add(TEXT("HOLCombatProcessor"));
	bRequiresGameThreadExecution = true; // the unit subsystem
}

void UHOLHealProcessor::ConfigureQueries(const TSharedRef<FMassEntityManager>& EntityManager)
{
	EntityQuery.AddRequirement<FHOLUnitStateFragment>(EMassFragmentAccess::ReadWrite);
	EntityQuery.AddRequirement<FHOLCombatFragment>(EMassFragmentAccess::ReadOnly);
	EntityQuery.AddRequirement<FTransformFragment>(EMassFragmentAccess::ReadOnly);
	EntityQuery.AddConstSharedRequirement<FHOLUnitTypeConstants>(EMassFragmentPresence::All);
	EntityQuery.AddTagRequirement<FHOLLightUnitTag>(EMassFragmentPresence::All);
}

void UHOLHealProcessor::Execute(FMassEntityManager& EntityManager, FMassExecutionContext& Context)
{
	Links.Reset();
	LastCandidateCount = 0;
	// The Monastere's percent of each healer's owner for this step (one ask of the board per seat and step), -1 = not asked yet.
	TMap<uint32, int32> MonasteryPercentBySlot;
	UWorld* World = EntityManager.GetWorld();
	const UHOLUnitSubsystem* Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	if (!Units)
	{
		return;
	}
	// Sleep while nobody can heal (PerfSpikeInProgress.md, part 1): HealRate and HealRange are in the unit type's shared fragment, the
	// same for a whole chunk, so a walk over the chunks (no walk over the units) tells whether a healer exists. Without one, the table
	// of every light unit below would be built and thrown away (~0.1 ms a step with 2000 units).
	// S1-a (D689): a Sacred Light on the ground heals the allies standing in it, healer or not: the processor wakes for an active one.
	TArray<HOLZoneEffect::FZone> HealZones;
	if (const UHOLHeroSubsystem* ZoneHeroes = World->GetSubsystem<UHOLHeroSubsystem>())
	{
		for (const HOLZoneEffect::FZone& Zone : ZoneHeroes->GetZones())
		{
			if (Zone.HealPerSecond > 0 && HOLZoneEffect::ZoneActive(Zone.StartMs, Zone.DurationMs, ZoneHeroes->GetZoneNowMs()))
			{
				HealZones.Add(Zone);
			}
		}
	}
	// Aube Bastion (D944 Q2 = B, GLORFINDEL-2205): the finished towers of the seats that applied it BLESS: they heal the allies near them (the rule is the script's,
	// HOLDawnBastion::BlessedTowerHeal, asked per ally below). A tower is listed when the rule gives a heal at its own foot, so a seat without the Bastion adds none.
	struct FBlessedTower
	{
		FName TypeName;
		uint8 Owner = 0;
		FVector2D Location = FVector2D::ZeroVector;
	};
	TArray<FBlessedTower> BlessedTowers;
	const float StepSeconds = Context.GetDeltaTimeSeconds();
	for (FHOLBuildingIterator Building(World); Building; ++Building)
	{
		if (Building->IsFinished() && Building->GetOwnerPlayer() < FHOLMatchConfig::MaxSlots
			&& UHOLSpecializationSubsystem::BastionTowerHealOf(World, Building->GetOwnerPlayer(), Building->GetTypeName(), 0.f, StepSeconds) > 0.f)
		{
			const FVector Place = Building->GetActorLocation();
			BlessedTowers.Add(FBlessedTower{ Building->GetTypeName(), Building->GetOwnerPlayer(), FVector2D(Place.X, Place.Y) });
		}
	}
	bool bHealerInWorld = false;
	EntityQuery.ForEachEntityChunk(Context, [&bHealerInWorld](FMassExecutionContext& Chunk)
	{
		const FHOLUnitTypeConstants& Constants = Chunk.GetConstSharedFragment<FHOLUnitTypeConstants>();
		bHealerInWorld |= Constants.HealRate > 0.f && Constants.HealRange > 0.f && Chunk.GetNumEntities() > 0;
	});
	if (!bHealerInWorld && HealZones.IsEmpty() && BlessedTowers.IsEmpty())
	{
		Kept.Reset();
		Orders.Reset();
		return;
	}
	const int32 StepMs = HOLCombat::ToMilliseconds(Context.GetDeltaTimeSeconds());
	const FHOLCampTable CampTable = FHOLCampTable::FromWorld(World);
	const int64 StepIndex = World->GetSubsystem<UHOLSimulationSubsystem>() ? World->GetSubsystem<UHOLSimulationSubsystem>()->GetStepIndex() : 0;

	// The step's units: what the rules read, and where to write the health.
	struct FUnit
	{
		HOLHeal::FCandidate Candidate;
		FHOLUnitStateFragment* State = nullptr;
		const FHOLUnitTypeConstants* Constants = nullptr;
		FVector Location3 = FVector::ZeroVector;
		uint8 Camp = 0;
		/** D6: the owners allied to this unit's owner in the Diplomacy mode (a bit per slot; 0 in the standard modes, where the camp says it). */
		uint32 AllyOwners = 0;
		bool bHealer = false;
	};
	TArray<FUnit> Step;
	bool bAnyHealer = false;
	EntityQuery.ForEachEntityChunk(Context, [&](FMassExecutionContext& Chunk)
	{
		const TArrayView<FHOLUnitStateFragment> States = Chunk.GetMutableFragmentView<FHOLUnitStateFragment>();
		const TConstArrayView<FHOLCombatFragment> Combats = Chunk.GetFragmentView<FHOLCombatFragment>();
		const TConstArrayView<FTransformFragment> Transforms = Chunk.GetFragmentView<FTransformFragment>();
		const FHOLUnitTypeConstants& Constants = Chunk.GetConstSharedFragment<FHOLUnitTypeConstants>();
		// F7 (Retours/Q-garrison-soin.md): a garrisoned chunk is off the field unless hol.Garrison.HealInside says otherwise.
		const bool bOffField = UE::HeroesOfLiberty::Heal::GarrisonHealInside == 0 && Chunk.DoesArchetypeHaveTag<FHOLGarrisonedTag>();
		const bool bHealer = !bOffField && Constants.HealRate > 0.f && Constants.HealRange > 0.f;
		const bool bUnhealable = bOffField || !HOLCanBeHealed(Constants.ArmorCategoryMask)
			|| (Constants.ArmorCategoryMask & HOLArmorCategoryBit(EHOLArmorCategory::Siege)) != 0;
		for (FMassExecutionContext::FEntityIterator It = Chunk.CreateEntityIterator(); It; ++It)
		{
			FUnit& Unit = Step.AddDefaulted_GetRef();
			FHOLUnitStateFragment& State = States[It];
			Unit.State = &State;
			Unit.Constants = &Constants;
			Unit.Camp = CampTable.Get(State.OwnerPlayer);
			if (CampTable.IsDiplomacy() && bHealer)
			{
				for (int32 Other = 0; Other < FHOLMatchConfig::MaxSlots; ++Other)
				{
					Unit.AllyOwners |= Other != State.OwnerPlayer && CampTable.Relation(State.OwnerPlayer, Other) == HOLDiplomacy::Ally ? (1u << Other) : 0u;
				}
			}
			Unit.Location3 = Transforms[It].GetTransform().GetLocation();
			Unit.bHealer = bHealer;
			bAnyHealer |= bHealer;
			HOLHeal::FCandidate& Candidate = Unit.Candidate;
			Candidate.UnitId = State.UnitId;
			Candidate.Camp = Unit.Camp;
			Candidate.Owner = State.OwnerPlayer;
			Candidate.Location = FVector2D(Transforms[It].GetTransform().GetLocation());
			Candidate.Health = State.CurrentHealth;
			Candidate.MaxHealth = static_cast<float>(HOLCombat::GetMaxHealth(Constants, Combats[It].Level, Units->GetTechnologyHealthPercent(Constants, State.OwnerPlayer)));
			Candidate.bUnhealable = bUnhealable || Combats[It].DeathStep >= 0 || State.Activity == EHOLUnitActivity::Dying;
		}
	});
	LastCandidateCount = Step.Num();
	if (!bAnyHealer && HealZones.IsEmpty() && BlessedTowers.IsEmpty())
	{
		Kept.Reset();
		Orders.Reset();
		return;
	}
	Step.Sort([](const FUnit& A, const FUnit& B) { return A.Candidate.UnitId < B.Candidate.UnitId; });

	TMap<uint32, uint32> NewKept;
	// The units as the rules read them, in the same order as Step; a heal updates the target's health here, for the healers after it.
	TArray<HOLHeal::FCandidate> Candidates;
	Candidates.Reserve(Step.Num());
	for (const FUnit& Unit : Step)
	{
		Candidates.Add(Unit.Candidate);
	}
	// T4b (Mains du guerisseur): the aura sources, as the combat reads them (a living hero, or a banner standing even once its hero is dead),
	// and the owners who took the talent (the 2nd pick of the Captain). The aura is read at the position of the HEALER (the GDD: "Monks in the aura").
	struct FAura
	{
		FVector2D Location;
		uint8 Owner = 0;
	};
	TArray<FAura> Auras;
	uint32 HealOwners = 0;
	if (const UHOLHeroSubsystem* Heroes = World->GetSubsystem<UHOLHeroSubsystem>())
	{
		for (const FUnit& Unit : Step)
		{
			if (HOLIsHero(Unit.Constants->ArmorCategoryMask) && Unit.State->CurrentHealth > 0.f && Unit.State->Activity != EHOLUnitActivity::Dying)
			{
				Auras.Add(FAura{ Unit.Candidate.Location, Unit.State->OwnerPlayer });
			}
		}
		for (int32 Slot = 0; Slot < FHOLMatchConfig::MaxSlots; ++Slot)
		{
			HealOwners |= HOLHeroTalent::GrantsHealBonus(Heroes->GetSheets(Slot).Private.TalentPicks) ? (1u << Slot) : 0u;
			FVector BannerLocation;
			if (Heroes->GetBanner(Slot, BannerLocation))
			{
				Auras.Add(FAura{ FVector2D(BannerLocation), static_cast<uint8>(Slot) });
			}
		}
	}
	for (int32 HealerIndex = 0; HealerIndex < Step.Num(); ++HealerIndex)
	{
		const FUnit& Healer = Step[HealerIndex];
		if (!Healer.bHealer || Healer.State->CurrentHealth <= 0.f || Healer.Candidate.bUnhealable)
		{
			continue;
		}
		const uint32* KeptId = Kept.Find(Healer.Candidate.UnitId);
		// The unit its player ordered it to heal (a right click on an ally), for OrderSteps steps at most.
		uint32 OrderedId = 0;
		if (FOrder* Order = Orders.Find(Healer.Candidate.UnitId))
		{
			Order->Step = Order->Step < 0 ? StepIndex : Order->Step;
			if (StepIndex - Order->Step >= OrderSteps)
			{
				Orders.Remove(Healer.Candidate.UnitId);
			}
			else
			{
				OrderedId = Order->Target;
			}
		}
		// The walk of the order (the user's trial E-monk-soigner): the healer goes only until its target is within its heal range, never to
		// contact, follows a target that moves off, and the order ends when the target is gone (dead, not an ally) or healed to full.
		if (OrderedId != 0)
		{
			FOrder& Order = Orders[Healer.Candidate.UnitId];
			const uint32 HealerId = Healer.Candidate.UnitId;
			const auto IssueStop = [&]()
			{
				if (UHOLCommandSubsystem* Commands = World->GetSubsystem<UHOLCommandSubsystem>())
				{
					TGuardValue<bool> Issuing(bIssuing, true);
					const uint32 Ids[1] = { HealerId };
					Commands->IssueCombatOrder(Ids, EHOLOrderKind::Stop, 0, Healer.State->OwnerPlayer);
				}
				Order.bWalking = false;
			};
			const int32 TargetIndex = Candidates.IndexOfByPredicate([OrderedId](const HOLHeal::FCandidate& C) { return C.UnitId == OrderedId; });
			const HOLHeal::FCandidate* Target = TargetIndex != INDEX_NONE ? &Candidates[TargetIndex] : nullptr;
			if (!Target || Target->Health <= 0.f || Target->bUnhealable || !HOLHeal::IsAllyOf(Healer.Camp, Healer.AllyOwners, *Target) || Target->UnitId == HealerId)
			{
				// Gone: dead, a King or an engine, not an ally. The walk it gave ends where the healer stands.
				if (Order.bWalking)
				{
					IssueStop();
				}
				UE_LOG(LogHOLSimulation, Display, TEXT("Heal: step %lld #%u (slot %d) order on #%u ends, the target is gone"), StepIndex, HealerId, Healer.State->OwnerPlayer, OrderedId);
				Orders.Remove(HealerId);
				OrderedId = 0;
			}
			else
			{
				const float Range = Healer.Constants->HealRange;
				const float Distance = static_cast<float>(FVector2D::Distance(Healer.Candidate.Location, Target->Location));
				const bool bFirst = !Order.bStarted;
				const float Drift = static_cast<float>(FVector2D::Distance(Order.Goal, Target->Location));
				// The first look is taken as a walk on (to end the healer's earlier walk if it stands in reach).
				const HOLHeal::EOrderWalk Walk = HOLHeal::GetOrderWalk(Distance, Range, bFirst || Order.bWalking, bFirst ? TNumericLimits<float>::Max() : Drift);
				Order.bStarted = true;
				if (Walk == HOLHeal::EOrderWalk::Walk)
				{
					if (UHOLCommandSubsystem* Commands = World->GetSubsystem<UHOLCommandSubsystem>())
					{
						TGuardValue<bool> Issuing(bIssuing, true);
						const uint32 Ids[1] = { HealerId };
						Commands->IssueMoveOrder(Ids, Step[TargetIndex].Location3, Healer.State->OwnerPlayer);
					}
					Order.bWalking = true;
					Order.Goal = Target->Location;
					if (bFirst || Drift > HOLHeal::OrderRepathDistance)
					{
						UE_LOG(LogHOLSimulation, Display, TEXT("Heal: step %lld #%u (slot %d) walks to #%u, %.0f cm away, to heal it within %.0f cm"), StepIndex, HealerId, Healer.State->OwnerPlayer, OrderedId, Distance, Range);
					}
				}
				else if (Walk == HOLHeal::EOrderWalk::Stop)
				{
					IssueStop();
					UE_LOG(LogHOLSimulation, Display, TEXT("Heal: step %lld #%u (slot %d) stops in reach of #%u at %.0f cm (heal range %.0f cm, %s)"), StepIndex, HealerId,
						Healer.State->OwnerPlayer, OrderedId, Distance, Range, Distance >= Range * 0.5f ? TEXT("at range") : TEXT("too close"));
				}
			}
		}
		const int32 Chosen = HOLHeal::ChooseTarget(Healer.Candidate.UnitId, Healer.Camp, Healer.Candidate.Location, Healer.Constants->HealRange, OrderedId, KeptId ? *KeptId : 0u, Candidates, Healer.AllyOwners);
		if (Chosen == INDEX_NONE)
		{
			if (KeptId)
			{
				UE_LOG(LogHOLSimulation, Display, TEXT("Heal: step %lld #%u (slot %d) stops, nobody left to heal in reach"), StepIndex, Healer.Candidate.UnitId, Healer.State->OwnerPlayer);
			}
			continue;
		}
		FUnit& Target = Step[Chosen];
		const float Before = Target.State->CurrentHealth;
		// T4b: +20% when the Healer's owner took Mains du guerisseur and the Healer stands in one of its owner's auras.
		const uint32 HealerOwner = Healer.State->OwnerPlayer;
		const bool bTalent = HealerOwner < static_cast<uint32>(FHOLMatchConfig::MaxSlots) && (HealOwners & (1u << HealerOwner)) != 0;
		bool bInAura = false;
		for (int32 AuraIndex = 0; bTalent && !bInAura && AuraIndex < Auras.Num(); ++AuraIndex)
		{
			bInAura = Auras[AuraIndex].Owner == HealerOwner
				&& HOLHeroAbility::IsWithinAura(static_cast<float>(FVector2D::Distance(Auras[AuraIndex].Location, Healer.Candidate.Location)));
		}
		const bool bBoosted = bTalent && bInAura;
		int32& MonasteryPercent = MonasteryPercentBySlot.FindOrAdd(HealerOwner, -1);
		if (MonasteryPercent < 0)
		{
			MonasteryPercent = UE::HeroesOfLiberty::Heal::MonasteryHealPercentOf(World, static_cast<int32>(HealerOwner));
		}
		const float HealRate = Healer.Constants->HealRate * static_cast<float>(HOLHeroAbility::GetHealRatePercent(bInAura, bTalent)) / 100.f
			* static_cast<float>(100 + MonasteryPercent) / 100.f;
		const float After = HOLHeal::GetHealedHealth(Before, Target.Candidate.MaxHealth, HealRate, StepMs);
		Target.State->CurrentHealth = After;
		Candidates[Chosen].Health = After;
		AddHonorHp(Healer.State->OwnerPlayer, static_cast<double>(After - Before));
		TotalHealed += static_cast<double>(After - Before);
		NewKept.Add(Healer.Candidate.UnitId, Target.Candidate.UnitId);
		Links.Add(FLink{ Healer.Candidate.UnitId, Target.Candidate.UnitId, bBoosted });
		if (!KeptId || *KeptId != Target.Candidate.UnitId)
		{
			UE_LOG(LogHOLSimulation, Display, TEXT("Heal: step %lld #%u (slot %d) heals #%u (slot %d), health %.2f/%.0f%s"), StepIndex, Healer.Candidate.UnitId,
				Healer.State->OwnerPlayer, Target.Candidate.UnitId, Target.State->OwnerPlayer, Before, Target.Candidate.MaxHealth,
				Target.Candidate.UnitId == OrderedId ? TEXT(" (ordered)") : TEXT(""));
		}
		if (After >= Target.Candidate.MaxHealth)
		{
			if (Target.Candidate.UnitId == OrderedId)
			{
				// Healed to full: the order is over, and so is the walk it gave if the healer was still on it.
				if (const FOrder* Over = Orders.Find(Healer.Candidate.UnitId); Over && Over->bWalking)
				{
					if (UHOLCommandSubsystem* Commands = World->GetSubsystem<UHOLCommandSubsystem>())
					{
						TGuardValue<bool> Issuing(bIssuing, true);
						const uint32 Ids[1] = { Healer.Candidate.UnitId };
						Commands->IssueCombatOrder(Ids, EHOLOrderKind::Stop, 0, Healer.State->OwnerPlayer);
					}
				}
				Orders.Remove(Healer.Candidate.UnitId);
			}
			UE_LOG(LogHOLSimulation, Display, TEXT("Heal: step %lld #%u (slot %d) is healed to %.0f by #%u"), StepIndex, Target.Candidate.UnitId, Target.State->OwnerPlayer,
				Target.Candidate.MaxHealth, Healer.Candidate.UnitId);
		}
	}
	// S1-a (D689, Sacred Light): each ally of the zone's owner standing in an active healing zone gains the zone's rate for the step.
	for (const HOLZoneEffect::FZone& Zone : HealZones)
	{
		const uint8 ZoneCamp = CampTable.Get(static_cast<uint8>(Zone.OwnerSlot));
		for (FUnit& Unit : Step)
		{
			if (Unit.Candidate.bUnhealable || Unit.State->CurrentHealth <= 0.f)
			{
				continue;
			}
			const bool bAlly = Unit.State->OwnerPlayer == Zone.OwnerSlot
				|| (CampTable.IsDiplomacy() ? CampTable.Relation(Unit.State->OwnerPlayer, Zone.OwnerSlot) == HOLDiplomacy::Ally : Unit.Camp == ZoneCamp);
			if (!bAlly || !HOLZoneEffect::IsInZone(Zone.CenterXCm, Zone.CenterYCm, Zone.RadiusCm, FMath::RoundToInt32(Unit.Candidate.Location.X), FMath::RoundToInt32(Unit.Candidate.Location.Y)))
			{
				continue;
			}
			const float Before = Unit.State->CurrentHealth;
			const float After = HOLHeal::GetHealedHealth(Before, Unit.Candidate.MaxHealth, static_cast<float>(Zone.HealPerSecond), StepMs);
			Unit.State->CurrentHealth = After;
			TotalHealed += static_cast<double>(After - Before);
			AddHonorHp(Zone.OwnerSlot, static_cast<double>(After - Before));
		}
	}
	// Aube Bastion: each ally within reach of a blessed tower gains what the script's rule gives for its distance over the step (held at its maximum).
	for (const FBlessedTower& Tower : BlessedTowers)
	{
		const uint8 TowerCamp = CampTable.Get(Tower.Owner);
		for (FUnit& Unit : Step)
		{
			if (Unit.Candidate.bUnhealable || Unit.State->CurrentHealth <= 0.f)
			{
				continue;
			}
			const bool bAlly = Unit.State->OwnerPlayer == Tower.Owner
				|| (CampTable.IsDiplomacy() ? CampTable.Relation(Unit.State->OwnerPlayer, Tower.Owner) == HOLDiplomacy::Ally : Unit.Camp == TowerCamp);
			if (!bAlly)
			{
				continue;
			}
			const float Distance = static_cast<float>(FVector2D::Distance(Tower.Location, Unit.Candidate.Location));
			const float Given = UHOLSpecializationSubsystem::BastionTowerHealOf(World, Tower.Owner, Tower.TypeName, Distance, StepSeconds);
			if (Given <= 0.f)
			{
				continue;
			}
			const float Before = Unit.State->CurrentHealth;
			const float After = FMath::Min(Before + Given, FMath::Max(Before, Unit.Candidate.MaxHealth));
			Unit.State->CurrentHealth = After;
			TotalHealed += static_cast<double>(After - Before);
		}
	}
	CreditHonor(World);
	Kept = MoveTemp(NewKept);
	HealSteps += Links.Num();
}
