// Copyright Epic Games, Inc. All Rights Reserved.

#include "Net/HOLUnitReplicationSubsystem.h"

#include "Containers/Ticker.h"
#include "Engine/Engine.h"
#include "Engine/NetConnection.h"
#include "Engine/NetDriver.h"
#include "Engine/World.h"
#include "EngineUtils.h"
#include "HAL/IConsoleManager.h"
#include "HAL/PlatformTime.h"
#include "HeroesOfLibertyLog.h"
#include "MassCommonFragments.h"
#include "MassEntitySubsystem.h"
#include "MassExecutionContext.h"
#include "MassMovementFragments.h"
#include "Map/HOLVisionSubsystem.h"
#include "Net/HOLFogNetSubsystem.h"
#include "Net/HOLNetUnitStateNetSerializer.h"
#include "Net/HOLUnitReceptionSubsystem.h"
#include "Net/HOLUnitReplicationSettings.h"
#include "Net/HOLUnitReplicator.h"
#include "Simulation/HOLCombatRules.h"
#include "Simulation/HOLDeployProcessor.h"
#include "Simulation/HOLMoraleRules.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"
#include "Map/HOLMapBounds.h"

namespace UE::HeroesOfLiberty::Net
{
	float ErrorThresholdOverride = 0.f;
	FAutoConsoleVariableRef CVarErrorThreshold(TEXT("hol.Net.ErrorThreshold"), ErrorThresholdOverride,
		TEXT("Prediction error (cm) past which the server sends a unit again, 0 = UHOLUnitReplicationSettings value"));

	float UpdateFrequencyOverride = 0.f;
	FAutoConsoleVariableRef CVarUpdateFrequency(TEXT("hol.Net.UpdateFrequency"), UpdateFrequencyOverride,
		TEXT("Network updates per second of the shared unit actor and its chunk actors, 0 = UHOLUnitReplicationSettings value"));

	int32 RefreshStepsOverride = 0;
	FAutoConsoleVariableRef CVarRefreshSteps(TEXT("hol.Net.RefreshSteps"), RefreshStepsOverride,
		TEXT("Cycle of the slow refresh in steps (S5), 0 = UHOLUnitReplicationSettings value"));

	float ReportInterval = 0.f;
	FAutoConsoleVariableRef CVarReportInterval(TEXT("hol.Net.ReportInterval"), ReportInterval,
		TEXT("Seconds between two unit replication reports (server: sends; client: reception and display), then reset; 0 = none"));

	int32 SampleEvery = 0;
	FAutoConsoleVariableRef CVarSample(TEXT("hol.Net.Sample"), SampleEvery,
		TEXT("S5 displayed error: logs the positions of the units whose identifier is a multiple of this (server: true ones at each step; client: displayed ones 4 times a second), 0 = none"));

	/** 1: the velocity sent is the step's whole move, the separation's pushes included (D294); 0: the walk's velocity. */
	int32 StepVelocity = 1;
	FAutoConsoleVariableRef CVarStepVelocity(TEXT("hol.Net.StepVelocity"), StepVelocity,
		TEXT("1: the velocity sent with a unit's state is its whole move over the last step, the separation's pushes included (D294); 0: the velocity it walks at"));

	/**
	 * 1: a unit that does not walk is sent still (J7c.4, S5 in combat: HOLUnitReplication::SendsVelocity), its pushes in a
	 * melee no longer extrapolated by the clients; 0: every unit with its velocity, as before.
	 */
	int32 StillZeroVelocity = 1;
	FAutoConsoleVariableRef CVarStillZeroVelocity(TEXT("hol.Net.StillZeroVelocity"), StillZeroVelocity,
		TEXT("1: a unit that does not walk (attacking, idle, gathering, building, dying) is sent with a zero velocity (J7c.4); 0: every unit with its velocity (hol.Net.StepVelocity)"));

	FAutoConsoleCommandWithWorld CommandReport(TEXT("hol.Net.Report"),
		TEXT("Unit replication report: on the server what it sent since the last report, on a client what it received"),
		FConsoleCommandWithWorldDelegate::CreateLambda([](UWorld* World)
		{
			if (UHOLUnitReplicationSubsystem* Replication = World ? World->GetSubsystem<UHOLUnitReplicationSubsystem>() : nullptr)
			{
				UE_LOG(LogHOLNet, Display, TEXT("%s"), *Replication->MakeReport());
				Replication->ResetStats();
			}
			UHOLUnitReceptionSubsystem* Reception = World ? World->GetSubsystem<UHOLUnitReceptionSubsystem>() : nullptr;
			if (Reception && Reception->IsTickable())
			{
				UE_LOG(LogHOLNet, Display, TEXT("%s"), *Reception->MakeReport());
				Reception->ResetStats();
			}
		}));

	/** S5 (D273): S2 starts once the clients are in the match, so the measure never runs with a client still loading. */
	FAutoConsoleCommand CommandWhenClients(TEXT("hol.Net.WhenClients"),
		TEXT("hol.Net.WhenClients <NumClients> <Command...>: runs a console command once that many clients have joined (server)"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			if (Args.Num() < 2)
			{
				UE_LOG(LogHOLNet, Warning, TEXT("Usage: hol.Net.WhenClients <NumClients> <Command...>"));
				return;
			}
			const int32 NumClients = FCString::Atoi(*Args[0]);
			const FString Command = FString::Join(TArrayView<const FString>(Args).RightChop(1), TEXT(" "));
			FTSTicker::GetCoreTicker().AddTicker(FTickerDelegate::CreateLambda([NumClients, Command](float)
			{
				UWorld* GameWorld = nullptr;
				for (const FWorldContext& Context : GEngine->GetWorldContexts())
				{
					if (Context.World() && Context.World()->IsGameWorld())
					{
						GameWorld = Context.World();
					}
				}
				const UNetDriver* NetDriver = GameWorld ? GameWorld->GetNetDriver() : nullptr;
				int32 NumJoined = 0;
				for (const UNetConnection* Connection : NetDriver ? NetDriver->ClientConnections : TArray<TObjectPtr<UNetConnection>>())
				{
					NumJoined += Connection && Connection->PlayerController ? 1 : 0;
				}
				if (NumJoined < NumClients)
				{
					return true;
				}
				UE_LOG(LogHOLNet, Display, TEXT("%d clients joined: %s"), NumJoined, *Command);
				GEngine->Exec(GameWorld, *Command);
				return false;
			}), 0.25f);
		}));

	const TCHAR* GetSendReasonName(const int32 Reason)
	{
		switch (static_cast<EHOLUnitSendReason>(Reason))
		{
		case EHOLUnitSendReason::None: return TEXT("birth");
		case EHOLUnitSendReason::Activity: return TEXT("activity");
		case EHOLUnitSendReason::Error: return TEXT("error");
		case EHOLUnitSendReason::Refresh: return TEXT("refresh");
		}
		return TEXT("?");
	}
}

bool UHOLUnitReplicationSubsystem::DoesSupportWorldType(const EWorldType::Type WorldType) const
{
	return WorldType == EWorldType::Game || WorldType == EWorldType::PIE;
}

void UHOLUnitReplicationSubsystem::OnWorldBeginPlay(UWorld& InWorld)
{
	Super::OnWorldBeginPlay(InWorld);

	// The server of a networked match only: a client receives the shared actor, the solo game does not replicate (D272).
	const ENetMode NetMode = InWorld.GetNetMode();
	if (NetMode != NM_DedicatedServer && NetMode != NM_ListenServer)
	{
		return;
	}
	UHOLSimulationSubsystem* Simulation = InWorld.GetSubsystem<UHOLSimulationSubsystem>();
	UMassEntitySubsystem* EntitySubsystem = InWorld.GetSubsystem<UMassEntitySubsystem>();
	if (!Simulation || !EntitySubsystem)
	{
		UE_LOG(LogHOLNet, Error, TEXT("Simulation or Mass missing: no unit replication"));
		return;
	}

	FActorSpawnParameters Parameters;
	Parameters.Name = TEXT("HOLUnitReplicator");
	Replicator = InWorld.SpawnActor<AHOLUnitReplicator>(Parameters);

	EntityManager = EntitySubsystem->GetMutableEntityManager().AsShared();
	UnitQuery = FMassEntityQuery(EntityManager);
	UnitQuery.AddTagRequirement<FHOLLightUnitTag>(EMassFragmentPresence::All);
	UnitQuery.AddRequirement<FHOLUnitStateFragment>(EMassFragmentAccess::ReadOnly);
	UnitQuery.AddRequirement<FTransformFragment>(EMassFragmentAccess::ReadOnly);
	UnitQuery.AddRequirement<FMassVelocityFragment>(EMassFragmentAccess::ReadOnly);
	UnitQuery.AddRequirement<FHOLPreviousTransformFragment>(EMassFragmentAccess::ReadOnly);
	UnitQuery.AddRequirement<FHOLGatherFragment>(EMassFragmentAccess::ReadOnly);
	// J7b.4: the fight (attacking, its target) and the front a unit at its formation place faces.
	UnitQuery.AddRequirement<FHOLCombatFragment>(EMassFragmentAccess::ReadOnly);
	UnitQuery.AddRequirement<FHOLMoveOrderFragment>(EMassFragmentAccess::ReadOnly);
	UnitQuery.AddRequirement<FHOLDeployFragment>(EMassFragmentAccess::ReadOnly, EMassFragmentPresence::Optional); // G6 e
	UnitQuery.AddRequirement<FHOLMoraleFragment>(EMassFragmentAccess::ReadOnly, EMassFragmentPresence::Optional); // A2: the morale effects' mask
	UnitQuery.AddConstSharedRequirement<FHOLUnitTypeConstants>();

	TypeIndices.Reset();
	if (const UHOLUnitSubsystem* Units = InWorld.GetSubsystem<UHOLUnitSubsystem>())
	{
		TArray<FName> TypeNames;
		Units->GetTypeNames(TypeNames);
		for (int32 Index = 0; Index < TypeNames.Num() && Index <= MAX_uint8; ++Index)
		{
			TypeIndices.Add(TypeNames[Index], static_cast<uint8>(Index));
		}
	}

	StepSeconds = Simulation->GetStepSeconds();
	StepEndedHandle = Simulation->GetOnStepEnded().AddUObject(this, &UHOLUnitReplicationSubsystem::OnStepEnded);
	ResetStats();
	LastReportSeconds = Stats.StartSeconds;

	const UHOLUnitReplicationSettings* Settings = GetDefault<UHOLUnitReplicationSettings>();
	UE_LOG(LogHOLNet, Log, TEXT("Unit replication on: threshold %.0f cm, refresh every %d steps, %.0f updates per second, %d unit types, chunks of %d slots"),
		Settings->ErrorThreshold, Settings->RefreshSteps, Settings->NetUpdateFrequency, TypeIndices.Num(), AHOLUnitChunk::NumSlots);

	// D344: positions travel within +-450 m of the origin; a unit beyond would be shown held at the edge.
	if (const AHOLMapBounds* Bounds = AHOLMapBounds::Find(&InWorld))
	{
		const FBox2D Area = Bounds->GetArea();
		const double Reach = static_cast<double>(1 << (FHOLNetUnitState::HorizontalBits - 1)) * FHOLNetUnitState::PositionStep;
		if (Area.bIsValid && FMath::Max(Area.Min.GetAbsMax(), Area.Max.GetAbsMax()) > Reach)
		{
			UE_LOG(LogHOLNet, Warning, TEXT("Unit replication: the map's bounds (%s) go past the %.0f m the positions travel within (D344)"),
				*Area.ToString(), Reach / 100.0);
		}
	}
}

void UHOLUnitReplicationSubsystem::Deinitialize()
{
	if (UWorld* World = GetWorld())
	{
		if (UHOLSimulationSubsystem* Simulation = World->GetSubsystem<UHOLSimulationSubsystem>())
		{
			Simulation->GetOnStepEnded().Remove(StepEndedHandle);
		}
	}
	StepEndedHandle.Reset();
	Records.Reset();
	FreeSlots.Reset();
	bFog = false;
	bFogDecided = false;
	EntityManager.Reset();
	Replicator = nullptr;

	Super::Deinitialize();
}

void UHOLUnitReplicationSubsystem::ResetStats()
{
	Stats = FHOLUnitReplicationStats();
	Stats.StartSeconds = FPlatformTime::Seconds();
	Stats.SerializedStates = UE::HeroesOfLiberty::Net::GetNumSerializedUnitStates();
	const UWorld* World = GetWorld();
	if (const UNetDriver* NetDriver = World ? World->GetNetDriver() : nullptr)
	{
		for (const UNetConnection* Connection : NetDriver->ClientConnections)
		{
			if (Connection)
			{
				Stats.OutTotals.Add(Connection, TPair<int32, int32>(Connection->OutTotalBytes, Connection->OutTotalPackets));
			}
		}
	}
}

void UHOLUnitReplicationSubsystem::OnStepEnded(const int64 Step)
{
	if (!Replicator || !EntityManager.IsValid())
	{
		return;
	}
	const double StartSeconds = FPlatformTime::Seconds();

	const UHOLUnitReplicationSettings* Settings = GetDefault<UHOLUnitReplicationSettings>();
	FHOLUnitSendRules Rules = Settings->GetSendRules();
	if (UE::HeroesOfLiberty::Net::ErrorThresholdOverride > 0.f)
	{
		Rules.ErrorThreshold = UE::HeroesOfLiberty::Net::ErrorThresholdOverride;
	}
	if (UE::HeroesOfLiberty::Net::RefreshStepsOverride > 0)
	{
		Rules.RefreshSteps = UE::HeroesOfLiberty::Net::RefreshStepsOverride;
	}
	const float UpdateFrequency = UE::HeroesOfLiberty::Net::UpdateFrequencyOverride > 0.f
		? UE::HeroesOfLiberty::Net::UpdateFrequencyOverride : Settings->NetUpdateFrequency;
	if (Replicator->GetNetUpdateFrequency() != UpdateFrequency)
	{
		Replicator->SetUpdateFrequency(UpdateFrequency);
		UE_LOG(LogHOLNet, Display, TEXT("Unit replicator: %.0f updates per second"), UpdateFrequency);
	}
	const int32 SampleEvery = UE::HeroesOfLiberty::Net::SampleEvery;
	FString Sample;

	Replicator->SetServerStep(Step);

	// F6b: with a fog, a family of chunks per camp. Decided once, at the first step: the camps are known by then (the vision
	// starts here if it has not yet, it would otherwise at its own handler) and no unit has its slot yet.
	UHOLVisionSubsystem* Vision = GetWorld() ? GetWorld()->GetSubsystem<UHOLVisionSubsystem>() : nullptr;
	if (!bFogDecided && Vision && Vision->TryStart())
	{
		bFogDecided = true;
		bFog = Vision->GetMode() != EHOLFogMode::Disabled;
		UE_LOG(LogHOLNet, Log, TEXT("Unit replication: %s"), bFog ? TEXT("a family of chunks per camp (fog)") : TEXT("one family of chunks (no fog)"));
	}
	// Seen by a camp this many steps ago and still sent: the grace before the slot is freed (D526: ~0.5 s).
	const int64 GraceSteps = FMath::Max<int64>(1, FMath::RoundToInt64(0.5 / FMath::Max(StepSeconds, 0.001f)));
	const auto WriteState = [this, Step](FView& View, const FHOLNetUnitState& Current)
	{
		View.Sent.State = Current;
		View.Sent.Step = Step;
		Replicator->GetOrAddChunk(View.Slot / AHOLUnitChunk::NumSlots)->SetState(View.Slot % AHOLUnitChunk::NumSlots, View.Sent.State);
	};

	// S5: the maximum a technology raises (the Ram's) is the one the share of health is sent against.
	const UHOLUnitSubsystem* HealthUnits = GetWorld() ? GetWorld()->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	FMassExecutionContext ExecutionContext(*EntityManager, StepSeconds);
	UnitQuery.ForEachEntityChunk(ExecutionContext, [this, Step, &Rules, &WriteState, SampleEvery, &Sample, Vision, GraceSteps, HealthUnits](FMassExecutionContext& Context)
	{
		const TConstArrayView<FHOLUnitStateFragment> States = Context.GetFragmentView<FHOLUnitStateFragment>();
		const TConstArrayView<FTransformFragment> Transforms = Context.GetFragmentView<FTransformFragment>();
		const TConstArrayView<FMassVelocityFragment> Velocities = Context.GetFragmentView<FMassVelocityFragment>();
		const TConstArrayView<FHOLPreviousTransformFragment> PreviousTransforms = Context.GetFragmentView<FHOLPreviousTransformFragment>();
		const TConstArrayView<FHOLGatherFragment> Gathers = Context.GetFragmentView<FHOLGatherFragment>();
		const TConstArrayView<FHOLCombatFragment> Combats = Context.GetFragmentView<FHOLCombatFragment>();
		const TConstArrayView<FHOLMoveOrderFragment> Orders = Context.GetFragmentView<FHOLMoveOrderFragment>();
		const TConstArrayView<FHOLDeployFragment> Deploys = Context.GetFragmentView<FHOLDeployFragment>(); // G6 e: empty for a unit that does not deploy
		const TConstArrayView<FHOLMoraleFragment> Morales = Context.GetFragmentView<FHOLMoraleFragment>(); // A2: empty for a unit without morale
		const FHOLUnitTypeConstants& Constants = Context.GetConstSharedFragment<FHOLUnitTypeConstants>();
		const uint8 TypeIndex = TypeIndices.FindRef(Constants.TypeName);
		// F7 lot 3e (D693): a garrisoned unit is sent as such (FHOLNetUnitState::SetGarrisoned); its client takes its body off the field.
		const bool bGarrisoned = Context.DoesArchetypeHaveTag<FHOLGarrisonedTag>();

		for (FMassExecutionContext::FEntityIterator EntityIt = Context.CreateEntityIterator(); EntityIt; ++EntityIt)
		{
			const FHOLUnitStateFragment& State = States[EntityIt];
			const FVector Position = Transforms[EntityIt].GetTransform().GetLocation();
			Stats.NumUnitSteps++;

			// The instant velocity: S5 measured more sends with the move over the last 4 steps (it lags in turns). The
			// move of the last step, not the walk's velocity: in a crowd, the separation's pushes (D292) are part of it,
			// and a client extrapolating the walk alone drifted away (S5: 1.4 -> 2.0 sends per unit and per second).
			const FVector StepMove = UE::HeroesOfLiberty::Net::StepVelocity != 0 && StepSeconds > 0.f
				? (Position - PreviousTransforms[EntityIt].Transform.GetLocation()) / StepSeconds : Velocities[EntityIt].Value;

			// The state the unit would be sent with now (J7b.4, J7-Q5): Dying at 0 health, Attacking while it strikes, with
			// its target's slot; health level; the front it faces at rest at its formation place.
			const FHOLCombatFragment& Combat = Combats[EntityIt];
			const FHOLMoveOrderFragment& Order = Orders[EntityIt];
			const EHOLUnitActivity Activity = State.CurrentHealth <= 0 ? EHOLUnitActivity::Dying
				: Combat.bAttacking ? EHOLUnitActivity::Attacking : State.Activity;
			// Still on the wire unless it walks (J7c.4, S5 in combat: 9 825 error sends per second, fighters in a melee crush
			// sent with 40 to 100 cm/s of pushes). The send rule predicts from the state last sent (GetSendReason), so it
			// measures the error from this same velocity: a stander is sent again once pushed past the threshold. Only what
			// is sent changes, not the simulation.
			const FVector Velocity = UE::HeroesOfLiberty::Net::StillZeroVelocity != 0 && !HOLUnitReplication::SendsVelocity(Activity)
				? FVector::ZeroVector : StepMove;
			const FHOLGatherLoad& Load = Gathers[EntityIt].Load;
			const FHOLNetUnitState Base = FHOLNetUnitState::Make(Position, Velocity, Activity, Step, Load.Resource, Load.Amount, State.GatherResource);
			// The wire keeps integer health (D455): the float health rounded up, 1 at least alive (J8a.1); a hero's as a
			// share of his maximum at his level (J8-Q5, J8a.3, J8b.2).
			const int32 ShownHealth = HOLCombat::GetShownHealth(State.CurrentHealth);
			const int32 MaxHealth = HOLCombat::GetMaxHealth(Constants, Combat.Level, HealthUnits ? HealthUnits->GetTechnologyHealthPercent(Constants, State.OwnerPlayer) : 0);
			const bool bFacesFront = Order.bFacesFront && Order.Phase == EHOLMovePhase::None;
			// The hero's, and any type whose table maximum does not fit the wire's health bits (the siege engines, S2).
			const bool bHero = HOLUnitReplication::UsesHealthShare(HOLIsHero(Constants.ArmorCategoryMask), Constants.MaxHealth);

			FUnitRecord* Record = Records.Find(State.UnitId);
			if (Record == nullptr)
			{
				Record = &Records.Add(State.UnitId);
				Record->OwnerPlayer = State.OwnerPlayer;
			}
			// The target slot is the one in the family of the view written: a camp that does not see the target is not told
			// where it is (F6b, D518). Looked up after the Add above (it may move the records).
			const FUnitRecord* TargetRecord = nullptr;
			bool bTargetBuilding = false;
			if (Activity == EHOLUnitActivity::Attacking && EntityManager->IsEntityValid(Combat.Target))
			{
				const FHOLUnitStateFragment* TargetState = EntityManager->GetFragmentDataPtr<FHOLUnitStateFragment>(Combat.Target);
				TargetRecord = TargetState ? Records.Find(TargetState->UnitId) : nullptr;
			}
			else if (Activity == EHOLUnitActivity::Attacking && !Combat.TargetBuilding.IsExplicitlyNull())
			{
				bTargetBuilding = true; // D345.2b
			}
			const auto MakeCurrent = [&](const int32 Family)
			{
				uint16 TargetSlot = FHOLNetUnitState::InvalidTargetSlot;
				if (bTargetBuilding)
				{
					TargetSlot = FHOLNetUnitState::BuildingTargetSlot;
				}
				else if (TargetRecord)
				{
					for (const FView& TargetView : TargetRecord->Views)
					{
						if (TargetView.Family == Family && TargetView.Slot < FHOLNetUnitState::BuildingTargetSlot)
						{
							TargetSlot = static_cast<uint16>(TargetView.Slot);
						}
					}
				}
				FHOLNetUnitState Current = Base;
				Current.SetCombat(ShownHealth, MaxHealth, TargetSlot, bFacesFront, Order.FrontYaw, bHero);
				Current.SetDeploy(Deploys.IsEmpty() ? -1 : static_cast<int32>(Deploys[EntityIt].Phase)); // G6 e
				Current.EffectMask = Morales.IsEmpty() ? 0 : HOLMorale::EffectMask(Morales[EntityIt].State); // A2 (S2-c step 9)
				Current.EffectSecondsLeft = Morales.IsEmpty() ? 0 : HOLMorale::LongestSecondsLeft(Morales[EntityIt].State); // R1
				Current.SetGarrisoned(bGarrisoned); // F7 lot 3e
				return Current;
			};
			const auto SetIdentity = [this, &State, TypeIndex](const FView& View)
			{
				Replicator->GetOrAddChunk(View.Slot / AHOLUnitChunk::NumSlots)
					->SetIdentity(View.Slot % AHOLUnitChunk::NumSlots, State.UnitId, TypeIndex, State.OwnerPlayer);
			};

			// The families that see it: the one without a fog; with one, the camps whose cell holds it, and its owner.
			uint32 Families = 1u;
			if (bFog && Vision)
			{
				const int32 OwnerCamp = Vision->GetCampIndex(State.OwnerPlayer);
				// Stealth (D824): a hidden unit is not sent to the enemy camps whose cell holds it (the owner's camp is added below).
				// A trap's reveal running on the unit (CELEBORN-0130, prio:305: FHOLCombatFragment::bTrapRevealed) is handed to the script rule.
				Families = Vision->GetCampsSeeingUnit(FVector(Position), OwnerCamp, Combat.bTrapRevealed);
				Families |= OwnerCamp == INDEX_NONE ? 0u : 1u << OwnerCamp;
			}
			const bool bConverted = Record->OwnerPlayer != State.OwnerPlayer;
			Record->OwnerPlayer = State.OwnerPlayer;

			// The views it has: the send rule on each (a view out of its camp sight is sent until the grace is over).
			uint32 Held = 0u;
			for (int32 ViewIndex = Record->Views.Num() - 1; ViewIndex >= 0; --ViewIndex)
			{
				FView& View = Record->Views[ViewIndex];
				if (Families & (1u << View.Family))
				{
					View.SeenStep = Step;
				}
				else if (Step - View.SeenStep > GraceSteps)
				{
					FreeSlot(View.Family, View.Slot);
					Record->Views.RemoveAtSwap(ViewIndex);
					continue;
				}
				Held |= 1u << View.Family;
				if (bConverted)
				{
					// A conversion (D37): the identity is sent again.
					SetIdentity(View);
				}
				const FHOLNetUnitState Current = MakeCurrent(View.Family);
				const EHOLUnitSendReason Reason = HOLUnitReplication::GetSendReason(View.Sent, Position, Current,
					State.UnitId, Step, StepSeconds, Rules);
				if (Reason != EHOLUnitSendReason::None)
				{
					// The sends for the health alone (J7c.4, S5 in combat): a change of action, but the same state with the health
					// last sent would not have left at all. Counted only: what is sent does not change.
					if (Reason == EHOLUnitSendReason::Activity)
					{
						FHOLNetUnitState SameHealth = Current;
						SameHealth.bFullHealth = View.Sent.State.bFullHealth;
						SameHealth.Health = View.Sent.State.Health;
						if (HOLUnitReplication::GetSendReason(View.Sent, Position, SameHealth, State.UnitId, Step, StepSeconds, Rules)
							== EHOLUnitSendReason::None)
						{
							Stats.HealthSends++;
						}
					}
					WriteState(View, Current);
					Stats.Sends[static_cast<int32>(Reason)]++;
				}
			}
			// A camp that sees it from now on: a slot in its family, its identity once, its first state.
			for (uint32 NewFamilies = Families & ~Held; NewFamilies != 0u; NewFamilies &= NewFamilies - 1u)
			{
				FView View;
				View.Family = FMath::CountTrailingZeros(NewFamilies);
				View.Slot = TakeSlot(View.Family);
				View.SeenStep = Step;
				SetIdentity(View);
				WriteState(View, MakeCurrent(View.Family));
				Record->Views.Add(View);
				Stats.Sends[static_cast<int32>(EHOLUnitSendReason::None)]++;
			}
			Record->SeenStep = Step;
			if (SampleEvery > 0 && State.UnitId % SampleEvery == 0)
			{
				Sample += FString::Printf(TEXT(" %u:%.0f,%.0f"), State.UnitId, Position.X, Position.Y);
			}
		}
	});

	// The units not seen at this step are gone: their slots are freed.
	for (auto It = Records.CreateIterator(); It; ++It)
	{
		if (It->Value.SeenStep != Step)
		{
			for (const FView& View : It->Value.Views)
			{
				FreeSlot(View.Family, View.Slot);
			}
			It.RemoveCurrent();
			++Stats.NumDepartures;
		}
	}

	const double Ms = (FPlatformTime::Seconds() - StartSeconds) * 1000.0;
	++Stats.NumSteps;
	Stats.TotalMs += Ms;
	Stats.MaxMs = FMath::Max(Stats.MaxMs, Ms);

	if (!Sample.IsEmpty())
	{
		// The true positions at this step (taken when it ended), against what the clients display (S5, D273).
		UE_LOG(LogHOLNet, Display, TEXT("NetSample server step=%lld t=%.4f%s"), Step, StartSeconds, *Sample);
	}

	const double Now = FPlatformTime::Seconds();
	if (UE::HeroesOfLiberty::Net::ReportInterval > 0.f && Now - LastReportSeconds >= UE::HeroesOfLiberty::Net::ReportInterval)
	{
		LastReportSeconds = Now;
		UE_LOG(LogHOLNet, Display, TEXT("%s"), *MakeReport());
		ResetStats();
	}
}

int32 UHOLUnitReplicationSubsystem::TakeSlot(const int32 Family)
{
	if (FreeSlots.Num() <= Family)
	{
		FreeSlots.SetNum(Family + 1);
	}
	TArray<int32>& Free = FreeSlots[Family];
	if (Free.IsEmpty())
	{
		// A new chunk of this family: its slots are free, the lowest taken first. With a fog it joins its camp group, so
		// that only the connections receiving the camp get it (spawned and placed in the same frame, before Iris sends).
		const int32 ChunkIndex = Replicator->GetChunks().Num();
		AHOLUnitChunk* Chunk = Replicator->GetOrAddChunk(ChunkIndex);
		if (bFog)
		{
			if (UHOLFogNetSubsystem* FogNet = GetWorld()->GetSubsystem<UHOLFogNetSubsystem>())
			{
				FogNet->SetObjectCamps(Chunk, 1u << Family);
			}
		}
		for (int32 Slot = AHOLUnitChunk::NumSlots - 1; Slot >= 0; --Slot)
		{
			Free.Add(ChunkIndex * AHOLUnitChunk::NumSlots + Slot);
		}
	}
	return Free.Pop(EAllowShrinking::No);
}

void UHOLUnitReplicationSubsystem::FreeSlot(const int32 Family, const int32 Slot)
{
	Replicator->GetOrAddChunk(Slot / AHOLUnitChunk::NumSlots)->SetIdentity(Slot % AHOLUnitChunk::NumSlots, 0, 0, 0);
	FreeSlots[Family].Add(Slot);
}

FString UHOLUnitReplicationSubsystem::MakeReport() const
{
	const UWorld* World = GetWorld();
	const UNetDriver* NetDriver = World ? World->GetNetDriver() : nullptr;

	if (Replicator == nullptr)
	{
		// A client: what the shared actor and the chunk actors brought.
		const AHOLUnitReplicator* Received = nullptr;
		for (TActorIterator<AHOLUnitReplicator> It(const_cast<UWorld*>(World)); It; ++It)
		{
			Received = *It;
		}
		if (Received == nullptr)
		{
			return TEXT("Net (client): no unit replicator received");
		}
		int32 NumUnits = 0;
		int32 NumChunks = 0;
		const UHOLUnitReceptionSubsystem* Reception = World->GetSubsystem<UHOLUnitReceptionSubsystem>();
		for (const TWeakObjectPtr<AHOLUnitChunk>& ChunkPtr : Reception ? Reception->GetChunks() : TArray<TWeakObjectPtr<AHOLUnitChunk>>())
		{
			const AHOLUnitChunk* Chunk = ChunkPtr.Get();
			if (Chunk == nullptr)
			{
				continue;
			}
			++NumChunks;
			for (int32 Slot = 0; Slot < AHOLUnitChunk::NumSlots && Chunk->HasAllSlots(); ++Slot)
			{
				NumUnits += Chunk->GetIdentity(Slot).UnitId != 0 ? 1 : 0;
			}
		}
		return FString::Printf(TEXT("Net (client): %d units in %d chunks, server step %d"), NumUnits, NumChunks, Received->GetServerStep());
	}

	const double Seconds = FMath::Max(FPlatformTime::Seconds() - Stats.StartSeconds, 1.0e-3);
	const double UnitSeconds = FMath::Max(static_cast<double>(Stats.NumUnitSteps) * StepSeconds, 1.0e-3);
	int64 TotalSends = 0;
	FString Reasons;
	for (int32 Reason = 0; Reason < UE_ARRAY_COUNT(Stats.Sends); ++Reason)
	{
		TotalSends += Stats.Sends[Reason];
		Reasons += FString::Printf(TEXT("%s%s %lld"), Reasons.IsEmpty() ? TEXT("") : TEXT(", "),
			UE::HeroesOfLiberty::Net::GetSendReasonName(Reason), Stats.Sends[Reason]);
	}
	// Of the activity sends, those for the health alone (J7c.4): after the reasons, so the reasons' readers still match.
	Reasons += FString::Printf(TEXT("; health %lld"), Stats.HealthSends);
	// Averages over the report's span, from the connections' running totals (OutBytesPerSecond is the last second only).
	FString Clients;
	FString Packets;
	int32 NumClients = 0;
	if (NetDriver)
	{
		for (const UNetConnection* Connection : NetDriver->ClientConnections)
		{
			if (Connection)
			{
				const TPair<int32, int32> AtReset = Stats.OutTotals.FindRef(Connection);
				Clients += FString::Printf(TEXT(" %.0f"), (Connection->OutTotalBytes - AtReset.Key) / Seconds);
				Packets += FString::Printf(TEXT(" %.0f"), (Connection->OutTotalPackets - AtReset.Value) / Seconds);
				++NumClients;
			}
		}
	}
	// States really written, against the ones the send rule wrote into the slots (a state rewritten before the next
	// update leaves once; a lost one leaves again).
	const double WireStates = (UE::HeroesOfLiberty::Net::GetNumSerializedUnitStates() - Stats.SerializedStates) / Seconds / FMath::Max(NumClients, 1);
	return FString::Printf(TEXT("Net (server): %d units, %d steps in %.1f s, %.2f sends per unit and per second (%s), %d gone; %.3f ms per step (max %.3f); %.0f updates per second; %.0f states on the wire per client and per second; out B/s per client:%s; packets/s:%s"),
		Records.Num(), Stats.NumSteps, Seconds, TotalSends / UnitSeconds, *Reasons, Stats.NumDepartures,
		Stats.NumSteps > 0 ? Stats.TotalMs / Stats.NumSteps : 0.0, Stats.MaxMs, Replicator->GetNetUpdateFrequency(), WireStates,
		Clients.IsEmpty() ? TEXT(" none") : *Clients, Packets.IsEmpty() ? TEXT(" none") : *Packets);
}
