// Copyright Epic Games, Inc. All Rights Reserved.

#include "Simulation/HOLHeroSubsystem.h"

#include "Algo/Sort.h"
#include "Buildings/HOLBuilding.h"
#include "Commands/HOLCommandSubsystem.h"
#include "Engine/World.h"
#include "GameFramework/PlayerController.h"
#include "HAL/IConsoleManager.h"
#include "HeroesOfLibertyGameModeBase.h"
#include "HeroesOfLibertyLog.h"
#include "MassEntitySubsystem.h"
#include "Map/HOLMapBounds.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchConfig.h"
#include "Match/HOLPlayerState.h"
#include "Match/HOLStartRules.h"
#include "Match/HOLFactionRules.h"
#include "Simulation/HOLCombatRules.h"
#include "Simulation/HOLDuelClearRules.h"
#include "Simulation/HOLDuelSubsystem.h"
#include "Simulation/HOLHeroAbilityRules.h"
#include "Simulation/HOLHeroLibrary.h"
#include "Simulation/HOLHeroReturnSubsystem.h"
#include "Simulation/HOLHeroXPRules.h"
#include "Simulation/HOLMoraleLibrary.h"
#include "Simulation/HOLMoraleRules.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLSimulationSubsystem.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"
#include "Simulation/HOLZoneEffectRules.h"
#include "Simulation/HOLUnitView.h"

namespace UE::HeroesOfLiberty::Hero
{
	FString DescribeState(const EHOLHeroState State)
	{
		return StaticEnum<EHOLHeroState>()->GetNameStringByValue(static_cast<int64>(State));
	}

	FString DescribePrivate(const FHOLHeroPrivateSheet& Private)
	{
		// J8c.3: each ability's ready step, by EHOLHeroAbility ("-": none yet).
		const FString Ready = Private.CooldownEndSteps.IsEmpty() ? FString(TEXT("-"))
			: FString::JoinBy(Private.CooldownEndSteps, TEXT(","), [](const int32 Step) { return FString::FromInt(Step); });
		return FString::Printf(TEXT("xp %d death %d cooldowns %d ready %s"), Private.XP, Private.DeathStep, Private.CooldownEndSteps.Num(), *Ready);
	}

	/**
	 * Any machine: each slot's public sheet as the game state has it ("Hero sheet slot 1: state Alive level 1 hp 447"), the
	 * local player's private sheet ("Hero private slot 1 local: xp 7 death -1 cooldowns 0"), and the private values of
	 * every other player state as they reached this machine ("Hero private slot 0 other: ..."), default on a client
	 * (COND_OwnerOnly). On the server or in solo, the true sheets too ("Hero true slot 1: state Alive level 1 hp 447 xp 7 ...").
	 */
	FAutoConsoleCommandWithWorld CommandReport(TEXT("hol.Hero.Report"),
		TEXT("Hero sheets (J8-Q5): each slot's public sheet, the local player's private sheet and the private values of the other player states as this machine has them"),
		FConsoleCommandWithWorldDelegate::CreateLambda([](UWorld* World)
		{
			const AHOLGameState* GameState = World ? World->GetGameState<AHOLGameState>() : nullptr;
			if (!GameState)
			{
				UE_LOG(LogHOLMatch, Display, TEXT("Hero report: no game state"));
				return;
			}
			const ENetMode NetMode = World->GetNetMode();
			UE_LOG(LogHOLMatch, Display, TEXT("Hero report: net mode %d"), static_cast<int32>(NetMode));
			for (int32 Slot = 0; Slot < FHOLMatchConfig::MaxSlots; ++Slot)
			{
				const FHOLHeroSheet& Sheet = GameState->GetHeroSheet(Slot);
				UE_LOG(LogHOLMatch, Display, TEXT("Hero sheet slot %d: state %s level %d hp %d cries %d banner %d %d until %d"), Slot, *DescribeState(Sheet.State),
					Sheet.Level, Sheet.Health, Sheet.Cries, Sheet.BannerLocation.X, Sheet.BannerLocation.Y, Sheet.BannerEndStep);
			}
			const APlayerController* LocalController = World->GetFirstPlayerController();
			const APlayerState* Local = LocalController && LocalController->IsLocalController() ? LocalController->PlayerState.Get() : nullptr;
			for (const APlayerState* PlayerState : GameState->PlayerArray)
			{
				if (const AHOLPlayerState* HOLPlayerState = Cast<AHOLPlayerState>(PlayerState))
				{
					UE_LOG(LogHOLMatch, Display, TEXT("Hero private slot %d %s: %s"), HOLPlayerState->GetPlayerIndex(),
						PlayerState == Local ? TEXT("local") : TEXT("other"), *DescribePrivate(HOLPlayerState->GetHeroPrivate()));
					// J8a.4 loop 5: the gold as this machine has it (a paid return seen taken on its owner's client).
					UE_LOG(LogHOLMatch, Display, TEXT("Hero gold slot %d %s: %d"), HOLPlayerState->GetPlayerIndex(),
						PlayerState == Local ? TEXT("local") : TEXT("other"), HOLPlayerState->GetResources().Gold);
				}
			}
			const UHOLHeroSubsystem* Heroes = NetMode != NM_Client ? World->GetSubsystem<UHOLHeroSubsystem>() : nullptr;
			for (int32 Slot = 0; Heroes && Slot < FHOLMatchConfig::MaxSlots; ++Slot)
			{
				const FHOLHeroSheets& True = Heroes->GetSheets(Slot);
				UE_LOG(LogHOLMatch, Display, TEXT("Hero true slot %d: state %s level %d hp %d %s"), Slot, *DescribeState(True.Public.State),
					True.Public.Level, True.Public.Health, *DescribePrivate(True.Private));
			}
		}));

	FAutoConsoleCommandWithWorldAndArgs CommandSetXP(TEXT("hol.Hero.SetXP"),
		TEXT("hol.Hero.SetXP <Slot> <XP>: the slot's hero XP, server or solo (development only)"),
		FConsoleCommandWithWorldAndArgsDelegate::CreateLambda([](const TArray<FString>& Args, UWorld* World)
		{
			UHOLHeroSubsystem* Heroes = World && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLHeroSubsystem>() : nullptr;
			const int32 Slot = Args.Num() >= 2 ? FCString::Atoi(*Args[0]) : INDEX_NONE;
			if (!Heroes || !Heroes->SetXP(Slot, Args.Num() >= 2 ? FCString::Atoi(*Args[1]) : 0))
			{
				UE_LOG(LogHOLMatch, Warning, TEXT("hol.Hero.SetXP: on the server or in solo, <Slot 0 to %d> <XP>"), FHOLMatchConfig::MaxSlots - 1);
				return;
			}
			UE_LOG(LogHOLMatch, Display, TEXT("hol.Hero.SetXP: slot %d, xp %d"), Slot, Heroes->GetSheets(Slot).Private.XP);
		}));

	FAutoConsoleCommandWithWorldAndArgs CommandCloseRanks(TEXT("hol.Hero.CloseRanks"),
		TEXT("hol.Hero.CloseRanks [Slot=0]: the slot's hero cries Serrez les rangs (J8c-Q2), server or solo (development only)"),
		FConsoleCommandWithWorldAndArgsDelegate::CreateLambda([](const TArray<FString>& Args, UWorld* World)
		{
			UHOLHeroSubsystem* Heroes = World && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLHeroSubsystem>() : nullptr;
			const int32 Slot = Args.IsEmpty() ? 0 : FCString::Atoi(*Args[0]);
			const bool bCast = Heroes && Heroes->CastCloseRanks(Slot);
			UE_LOG(LogHOLMatch, Display, TEXT("hol.Hero.CloseRanks: slot %d %s"), Slot, bCast ? TEXT("cast")
				: TEXT("refused (client, no living hero, or not ready)"));
		}));

	FAutoConsoleCommandWithWorldAndArgs CommandBanner(TEXT("hol.Hero.Banner"),
		TEXT("hol.Hero.Banner <Slot> <X> <Y>: the slot's hero plants his banner there (J8c-Q3), server or solo (development only)"),
		FConsoleCommandWithWorldAndArgsDelegate::CreateLambda([](const TArray<FString>& Args, UWorld* World)
		{
			UHOLHeroSubsystem* Heroes = World && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLHeroSubsystem>() : nullptr;
			const int32 Slot = Args.Num() >= 3 ? FCString::Atoi(*Args[0]) : INDEX_NONE;
			const FVector Location(Args.Num() >= 3 ? FCString::Atod(*Args[1]) : 0.0, Args.Num() >= 3 ? FCString::Atod(*Args[2]) : 0.0, 0.0);
			const bool bPlanted = Heroes && Heroes->PlantBanner(Slot, Location);
			UE_LOG(LogHOLMatch, Display, TEXT("hol.Hero.Banner: slot %d at (%.0f, %.0f) %s"), Slot, Location.X, Location.Y, bPlanted ? TEXT("planted")
				: TEXT("refused (client, <Slot> <X> <Y>, no living hero, below level 4, not ready, or farther than 16 m)"));
		}));

	FAutoConsoleCommandWithWorldAndArgs CommandPickTalent(TEXT("hol.Hero.PickTalent"),
		TEXT("hol.Hero.PickTalent <Family> [Slot=0]: the slot's hero takes the next row's talent of Family (0 Guardian, 1 Captain, 2 Champion) at once, server or solo (development only)"),
		FConsoleCommandWithWorldAndArgsDelegate::CreateLambda([](const TArray<FString>& Args, UWorld* World)
		{
			UHOLHeroSubsystem* Heroes = World && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLHeroSubsystem>() : nullptr;
			const int32 Family = Args.IsEmpty() ? INDEX_NONE : FCString::Atoi(*Args[0]);
			const int32 Slot = Args.Num() >= 2 ? FCString::Atoi(*Args[1]) : 0;
			UE_LOG(LogHOLMatch, Display, TEXT("hol.Hero.PickTalent: slot %d family %d %s"), Slot, Family, Heroes && Heroes->PickTalent(Slot, Family) ? TEXT("taken")
				: TEXT("refused (client, <Family> [Slot], no hero, no point in reserve, no row left)"));
		}));

	FAutoConsoleCommandWithWorldAndArgs CommandResetTalents(TEXT("hol.Hero.ResetTalents"),
		TEXT("hol.Hero.ResetTalents [Slot=0]: the slot's hero gives his talents back, server or solo (development only)"),
		FConsoleCommandWithWorldAndArgsDelegate::CreateLambda([](const TArray<FString>& Args, UWorld* World)
		{
			UHOLHeroSubsystem* Heroes = World && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLHeroSubsystem>() : nullptr;
			const int32 Slot = Args.IsEmpty() ? 0 : FCString::Atoi(*Args[0]);
			UE_LOG(LogHOLMatch, Display, TEXT("hol.Hero.ResetTalents: slot %d %s"), Slot, Heroes && Heroes->ResetTalents(Slot) ? TEXT("reset") : TEXT("refused (client or no such slot)"));
		}));

	FAutoConsoleCommandWithWorldAndArgs CommandResetAbilities(TEXT("hol.Hero.ResetAbilities"),
		TEXT("hol.Hero.ResetAbilities [Slot=0]: the slot's hero cool-downs over, his banner gone, server or solo (development only)"),
		FConsoleCommandWithWorldAndArgsDelegate::CreateLambda([](const TArray<FString>& Args, UWorld* World)
		{
			UHOLHeroSubsystem* Heroes = World && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLHeroSubsystem>() : nullptr;
			const int32 Slot = Args.IsEmpty() ? 0 : FCString::Atoi(*Args[0]);
			UE_LOG(LogHOLMatch, Display, TEXT("hol.Hero.ResetAbilities: slot %d %s"), Slot, Heroes && Heroes->ResetAbilities(Slot) ? TEXT("reset")
				: TEXT("refused (client or no such slot)"));
		}));

	FAutoConsoleCommandWithWorldAndArgs CommandKill(TEXT("hol.Hero.Kill"),
		TEXT("hol.Hero.Kill [Slot=0]: the slot's hero at 0 health, dying as killed in combat, server or solo (development only)"),
		FConsoleCommandWithWorldAndArgsDelegate::CreateLambda([](const TArray<FString>& Args, UWorld* World)
		{
			const int32 Slot = Args.IsEmpty() ? 0 : FCString::Atoi(*Args[0]);
			UHOLUnitSubsystem* Units = World && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
			if (!Units || Slot < 0 || Slot >= FHOLMatchConfig::MaxSlots)
			{
				UE_LOG(LogHOLMatch, Warning, TEXT("hol.Hero.Kill: on the server or in solo, a slot 0 to %d"), FHOLMatchConfig::MaxSlots - 1);
				return;
			}
			const int32 Killed = Units->KillUnitsOfOwner(static_cast<uint8>(Slot), HOLFactionRules::GetRoleTypeName(World, Slot, HOLFactionRules::Roles::Hero));
			UE_LOG(LogHOLMatch, Display, TEXT("hol.Hero.Kill: slot %d, %d hero(es) at 0 health"), Slot, Killed);
		}));

	FAutoConsoleCommandWithWorldAndArgs CommandReturnProbe(TEXT("hol.Hero.ReturnProbe"),
		TEXT("hol.Hero.ReturnProbe [Slot=0]: asks this machine's return decision to buy the slot's return and to decide at the "
			 "next step, and says what it answered: refused on a client, which decides nothing (J8a.4 loop 5; development only)"),
		FConsoleCommandWithWorldAndArgsDelegate::CreateLambda([](const TArray<FString>& Args, UWorld* World)
		{
			const int32 Slot = Args.IsEmpty() ? 0 : FCString::Atoi(*Args[0]);
			UHOLHeroReturnSubsystem* Decision = UHOLHeroReturnSubsystem::Find(World);
			if (!World || !Decision)
			{
				UE_LOG(LogHOLMatch, Display, TEXT("Hero return probe: net mode %d, no decision"), World ? static_cast<int32>(World->GetNetMode()) : -1);
				return;
			}
			const int32 Step = UHOLHeroLibrary::GetServerStep(World) + 1;
			const bool bBought = Decision->BuyNow(Slot, Step);
			const bool bDecided = Decision->DecideNow(Step);
			UE_LOG(LogHOLMatch, Display, TEXT("Hero return probe: net mode %d, buy %s, decide %s, decisions %d"), static_cast<int32>(World->GetNetMode()),
				bBought ? TEXT("done") : TEXT("refused"), bDecided ? TEXT("done") : TEXT("refused"), Decision->GetNumDecisions());
		}));
}

bool UHOLHeroSubsystem::DoesSupportWorldType(const EWorldType::Type WorldType) const
{
	return WorldType == EWorldType::Game || WorldType == EWorldType::PIE;
}

void UHOLHeroSubsystem::Initialize(FSubsystemCollectionBase& Collection)
{
	Super::Initialize(Collection);
	Sheets.Init(FHOLHeroSheets(), FHOLMatchConfig::MaxSlots);
	Abilities.Init(FAbilities(), FHOLMatchConfig::MaxSlots);
}

void UHOLHeroSubsystem::OnWorldBeginPlay(UWorld& InWorld)
{
	Super::OnWorldBeginPlay(InWorld);
	BindSteps();
}

void UHOLHeroSubsystem::Deinitialize()
{
	UnbindSteps();
	Super::Deinitialize();
}

bool UHOLHeroSubsystem::BindSteps()
{
	UWorld* World = GetWorld();
	// Where the simulation runs only (solo, server): a client gets the copies.
	UHOLSimulationSubsystem* Simulation = World && World->GetNetMode() != NM_Client ? World->GetSubsystem<UHOLSimulationSubsystem>() : nullptr;
	if (!Simulation)
	{
		return false;
	}
	UnbindSteps();
	StepEndedHandle = Simulation->GetOnStepEnded().AddUObject(this, &UHOLHeroSubsystem::OnStepEnded);
	return true;
}

void UHOLHeroSubsystem::UnbindSteps()
{
	UHOLSimulationSubsystem* Simulation = GetWorld() ? GetWorld()->GetSubsystem<UHOLSimulationSubsystem>() : nullptr;
	if (Simulation && StepEndedHandle.IsValid())
	{
		Simulation->GetOnStepEnded().Remove(StepEndedHandle);
	}
	StepEndedHandle.Reset();
}

void UHOLHeroSubsystem::OnStepEnded(const int64 StepIndex)
{
	// J8c.2: a step gone by for the cool-downs and the banners.
	TickAbilities();
	UpdateSheets();
	// J8a.4: the script's return rule, the sheets of this step written.
	OnHeroStep.Broadcast(static_cast<int32>(StepIndex));
	UHOLHeroReturnSubsystem* Return = UHOLHeroReturnSubsystem::Find(GetWorld());
	// J8a.4 loop 4: the players' paid returns (ServerReturnHero) taken from the queue at this step, before the returns by
	// themselves, at the same step as the decision (StepIndex, the step after this one's increment: GetServerStep after it).
	// The script prices and decides each (no script: dropped, nothing paid).
	if (UHOLCommandSubsystem* Commands = GetWorld() ? GetWorld()->GetSubsystem<UHOLCommandSubsystem>() : nullptr)
	{
		TArray<int32> Orders;
		Commands->ConsumeHeroReturnOrders(Orders);
		for (const int32 Slot : Orders)
		{
			const bool bBought = Return && Return->BuyNow(Slot, static_cast<int32>(StepIndex));
			UE_LOG(LogHOLMatch, Display, TEXT("Hero return order: slot %d at step %d %s"), Slot, static_cast<int32>(StepIndex),
				bBought ? TEXT("bought") : TEXT("refused"));
		}
		// J8c.3: the players' abilities, checked and cast here (HOLHeroAbility::CanCast; the banner's reach), in the order given.
		TArray<FHOLHeroAbilityOrder> AbilityOrders;
		Commands->ConsumeHeroAbilityOrders(AbilityOrders);
		for (const FHOLHeroAbilityOrder& Order : AbilityOrders)
		{
			const bool bBanner = Order.Ability == EHOLHeroAbility::Banner;
			const bool bLastBulwark = Order.Ability == EHOLHeroAbility::LastBulwark;
			const bool bCast = bBanner ? PlantBanner(Order.PlayerIndex, Order.Location)
				: bLastBulwark ? CastLastBulwark(Order.PlayerIndex)
				: Order.Ability == EHOLHeroAbility::CloseRanks && CastCloseRanks(Order.PlayerIndex);
			UE_LOG(LogHOLMatch, Display, TEXT("Hero ability order: slot %d %s at step %d %s"), Order.PlayerIndex, bBanner ? TEXT("banner") : bLastBulwark ? TEXT("last bulwark") : TEXT("cry"),
				static_cast<int32>(StepIndex), bCast ? TEXT("cast") : TEXT("refused"));
		}
		// T3: the players' talent picks, after the sheets of this step (their level), in the order given.
		TArray<FHOLHeroTalentOrder> TalentOrders;
		Commands->ConsumeHeroTalentOrders(TalentOrders);
		for (const FHOLHeroTalentOrder& Order : TalentOrders)
		{
			const bool bTaken = PickTalent(Order.PlayerIndex, Order.Family);
			UE_LOG(LogHOLMatch, Display, TEXT("Hero talent order: slot %d family %d at step %d %s"), Order.PlayerIndex, Order.Family,
				static_cast<int32>(StepIndex), bTaken ? TEXT("taken") : TEXT("refused"));
		}
	}
	// D4: the players' duel commands (challenge, answer), after the sheets of this step, in the order given.
	if (UHOLCommandSubsystem* DuelCommands = GetWorld() ? GetWorld()->GetSubsystem<UHOLCommandSubsystem>() : nullptr)
	{
		TArray<FHOLDuelOrder> DuelOrders;
		DuelCommands->ConsumeDuelOrders(DuelOrders);
		UHOLDuelSubsystem* Duels = UHOLDuelSubsystem::Find(GetWorld());
		for (const FHOLDuelOrder& Order : DuelOrders)
		{
			if (!Duels)
			{
				UE_LOG(LogHOLMatch, Display, TEXT("Duel order: slot %d at step %d refused (no book of duels)"), Order.PlayerIndex, static_cast<int32>(StepIndex));
			}
			else if (Order.Kind == EHOLDuelOrderKind::Challenge)
			{
				const FString Reason = Duels->ChallengeNow(Order.PlayerIndex, Order.OtherSlot);
				UE_LOG(LogHOLMatch, Display, TEXT("Duel order: slot %d challenges slot %d at step %d %s"), Order.PlayerIndex, Order.OtherSlot,
					static_cast<int32>(StepIndex), Reason.IsEmpty() ? TEXT("made") : *FString::Printf(TEXT("refused (%s)"), *Reason));
			}
			else
			{
				const bool bAccept = Order.Kind == EHOLDuelOrderKind::Accept;
				const bool bTaken = Duels->AnswerNow(Order.PlayerIndex, bAccept);
				UE_LOG(LogHOLMatch, Display, TEXT("Duel order: slot %d %s at step %d %s"), Order.PlayerIndex, bAccept ? TEXT("accepts") : TEXT("refuses"),
					static_cast<int32>(StepIndex), bTaken ? TEXT("taken") : TEXT("refused (no challenge waiting)"));
			}
		}
		if (DuelOrders.Num() > 0)
		{
			// The sheets show the new state at once, not a step late.
			for (int32 Slot = 0; Slot < Sheets.Num(); ++Slot)
			{
				CopyDuelView(Slot);
				WriteCopies(Slot);
			}
		}
	}
	// J8a.4 loop 3: the return decision (script), called here so it always reads the sheets this step wrote.
	if (Return)
	{
		Return->DecideNow(static_cast<int32>(StepIndex));
	}
	// D5: the duels advance with the heroes' health of this step (script book), where the simulation runs.
	if (UHOLDuelSubsystem* Duels = UHOLDuelSubsystem::Find(GetWorld()))
	{
		Duels->TickNow(static_cast<int32>(StepIndex));
	}
}

const FHOLHeroSheets& UHOLHeroSubsystem::GetSheets(const int32 Slot) const
{
	static const FHOLHeroSheets NoHero;
	return Sheets.IsValidIndex(Slot) ? Sheets[Slot] : NoHero;
}

void UHOLHeroSubsystem::UpdateSheets()
{
	UWorld* World = GetWorld();
	const UHOLUnitSubsystem* Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	UMassEntitySubsystem* EntitySubsystem = World ? World->GetSubsystem<UMassEntitySubsystem>() : nullptr;
	if (!Units || !EntitySubsystem || World->GetNetMode() == NM_Client)
	{
		return;
	}
	FMassEntityManager& EntityManager = EntitySubsystem->GetMutableEntityManager();
	for (int32 Slot = 0; Slot < Sheets.Num(); ++Slot)
	{
		FHOLHeroFacts Facts;
		const uint32 HeroId = Units->FindHeroUnit(Slot);
		const FMassEntityHandle Entity = HeroId != 0 ? Units->FindEntity(HeroId) : FMassEntityHandle();
		FHOLUnitStateFragment* State = Entity.IsSet() && EntityManager.IsEntityValid(Entity)
			? EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(Entity) : nullptr;
		if (State)
		{
			FHOLCombatFragment* Combat = EntityManager.GetFragmentDataPtr<FHOLCombatFragment>(Entity);
			ApplyLevel(Slot, State, Combat, EntityManager.GetConstSharedFragmentDataPtr<FHOLUnitTypeConstants>(Entity));
			Facts.bPresent = true;
			Facts.Health = State->CurrentHealth;
			Facts.DeathStep = Combat ? Combat->DeathStep : -1;
		}
		Sheets[Slot] = HOLHeroSheet::Make(Facts, Sheets[Slot]);
		CopyDuelView(Slot);
		WriteCopies(Slot);
	}
	ClearDuelCircles();
	// J8a.4: the returns asked were born at this step's start (or failed): they may be asked again.
	PendingReturns = 0;
}

namespace
{
	TAutoConsoleVariable<int32> CVarDuelClearCircle(
		TEXT("hol.Duel.ClearCircle"), 1,
		TEXT("1 (default): the units that are not duelists walk out of the duel circle when a duel begins; 0: they stay."),
		ECVF_Default);
}

void UHOLHeroSubsystem::ClearDuelCircles()
{
	// D5b: for each slot whose sheet shows the duel on (code 3), the units inside the circle but the two duelists walk to the outside.
	UWorld* World = GetWorld();
	UHOLUnitSubsystem* Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	UHOLCommandSubsystem* Commands = World ? World->GetSubsystem<UHOLCommandSubsystem>() : nullptr;
	if (!Units || !Commands || World->GetNetMode() == NM_Client)
	{
		return;
	}
	struct FCircle { FVector2D Center; double Radius; int32 SlotA; int32 SlotB; };
	TArray<FCircle> Circles;
	if (CVarDuelClearCircle.GetValueOnGameThread() != 0)
	{
		for (int32 Slot = 0; Slot < Sheets.Num(); ++Slot)
		{
			const FHOLHeroSheet& Public = Sheets[Slot].Public;
			if (Public.DuelCode != 3 || Public.DuelRadius == 0 || Public.DuelOpponent == 255 || Public.DuelOpponent < Slot)
			{
				continue;
			}
			Circles.Add({FVector2D(Public.DuelCenter.X, Public.DuelCenter.Y), static_cast<double>(Public.DuelRadius), Slot, static_cast<int32>(Public.DuelOpponent)});
		}
	}
	if (Circles.IsEmpty())
	{
		SentOutOfDuel.Reset();
		return;
	}
	TArray<FHOLUnitView> Views;
	Units->GetUnitViews(Views);
	TArray<uint32> Alive;
	for (const FHOLUnitView& View : Views)
	{
		Alive.Add(View.UnitId);
		for (const FCircle& Circle : Circles)
		{
			const FVector2D Position(View.Location);
			if (Units->FindHeroUnit(Circle.SlotA) == View.UnitId || Units->FindHeroUnit(Circle.SlotB) == View.UnitId)
			{
				continue;
			}
			if (!HOLDuelClear::IsInside(Position, Circle.Center, Circle.Radius))
			{
				if (!HOLDuelClear::IsInside(Position, Circle.Center, Circle.Radius + HOLDuelClear::MarginCm))
				{
					SentOutOfDuel.Remove(View.UnitId);
				}
				continue;
			}
			if (SentOutOfDuel.Contains(View.UnitId))
			{
				continue;
			}
			SentOutOfDuel.Add(View.UnitId);
			const FVector2D Target = HOLDuelClear::GetTarget(Position, Circle.Center, Circle.Radius);
			const uint32 Ids[1] = {View.UnitId};
			Commands->IssueMoveOrder(Ids, FVector(Target.X, Target.Y, 0.0));
			UE_LOG(LogHOLMatch, Display, TEXT("Duel circle: unit %u of slot %d walks out to (%.0f, %.0f)"), View.UnitId, View.OwnerPlayer, Target.X, Target.Y);
			break;
		}
	}
	SentOutOfDuel = SentOutOfDuel.Intersect(TSet<uint32>(Alive));
}

void UHOLHeroSubsystem::CopyDuelView(const int32 Slot)
{
	// D4: the slot's duel in its public sheet (the window, the circle), from the script book; nothing without one.
	FHOLHeroSheet& Public = Sheets[Slot].Public;
	Public.DuelCode = 0;
	Public.DuelOpponent = 255;
	Public.DuelEndStep = -1;
	Public.DuelCenter = FIntPoint::ZeroValue;
	Public.DuelRadius = 0;
	UHOLDuelSubsystem* Duels = UHOLDuelSubsystem::Find(GetWorld());
	if (!Duels)
	{
		return;
	}
	const FHOLDuelView View = Duels->GetViewNow(Slot);
	if (View.Code <= 0)
	{
		return;
	}
	Public.DuelCode = static_cast<uint8>(View.Code);
	Public.DuelOpponent = static_cast<uint8>(FMath::Clamp(View.Opponent, 0, 254));
	Public.DuelEndStep = GetStepsFromNow(View.LeftMs);
	if (View.Code == 3)
	{
		Public.DuelCenter = FIntPoint(View.CenterX, View.CenterY);
		Public.DuelRadius = static_cast<uint16>(FMath::Clamp(View.RadiusCm, 0, 65535));
	}
}

void UHOLHeroSubsystem::ApplyLevel(const int32 Slot, FHOLUnitStateFragment* State, FHOLCombatFragment* Combat, const FHOLUnitTypeConstants* Constants) const
{
	// J8b.2: the level of his XP on his body, alive only (a dying one keeps his; born again at level 1 and full health, he
	// rises here at once to full health at his level: the max HP gained added, J8b-Q3).
	const int32 Level = HOLHeroXP::GetLevel(Sheets[Slot].Private.XP);
	if (!State || !Combat || !Constants || State->CurrentHealth <= 0.f || Combat->DeathStep >= 0 || Combat->Level == Level)
	{
		return;
	}
	const int32 OldLevel = Combat->Level;
	State->CurrentHealth = HOLHeroXP::GetHealthAfterLevelUp(State->CurrentHealth, static_cast<float>(Constants->MaxHealth), OldLevel, Level);
	Combat->Level = static_cast<uint8>(Level);
	UE_LOG(LogHOLMatch, Display, TEXT("Hero level: slot %d level %d -> %d, hp %d / %d"), Slot, OldLevel, Level,
		HOLCombat::GetShownHealth(State->CurrentHealth), HOLCombat::GetMaxHealth(*Constants, Level));
}

void UHOLHeroSubsystem::AddXP(const int32 Slot, const int32 XP, const EHOLXPSource Source)
{
	if (!Sheets.IsValidIndex(Slot) || XP <= 0 || !GetWorld() || GetWorld()->GetNetMode() == NM_Client)
	{
		return;
	}
	static const TCHAR* const SourceNames[] = { TEXT("combat"), TEXT("command"), TEXT("development"), TEXT("exploration"), TEXT("duel") };
	const int32 SourceIndex = static_cast<int32>(Source);
	Sheets[Slot].Private.XP += XP;
	UE_LOG(LogHOLMatch, Display, TEXT("Hero XP: slot %d +%d (%s), xp %d"), Slot, XP,
		SourceIndex < UE_ARRAY_COUNT(SourceNames) ? SourceNames[SourceIndex] : TEXT("?"), Sheets[Slot].Private.XP);
}

void UHOLHeroSubsystem::AwardDuelXP(const int32 Slot)
{
	AddXP(Slot, HOLHeroXP::GetXP(HOLHeroXP::DuelXP, EHOLXPSource::Duel), EHOLXPSource::Duel);
}
void UHOLHeroSubsystem::AwardCrusadeXP(const int32 Slot, const int32 XP)
{
	AddXP(Slot, XP, EHOLXPSource::Combat);
}

bool UHOLHeroSubsystem::SetXP(const int32 Slot, const int32 XP)
{
	if (!Sheets.IsValidIndex(Slot) || !GetWorld() || GetWorld()->GetNetMode() == NM_Client)
	{
		return false;
	}
	Sheets[Slot].Private.XP = FMath::Max(XP, 0);
	WriteCopies(Slot);
	return true;
}

bool UHOLHeroSubsystem::PickTalent(const int32 Slot, const int32 Family)
{
	if (!Sheets.IsValidIndex(Slot) || !GetWorld() || GetWorld()->GetNetMode() == NM_Client)
	{
		return false;
	}
	FHOLHeroSheets& Sheet = Sheets[Slot];
	if (Sheet.Public.State == EHOLHeroState::None || !HOLHeroTalent::CanPick(Sheet.Public.Level, Sheet.Private.TalentPicks.Num(), Family))
	{
		return false;
	}
	Sheet.Private.TalentPicks.Add(static_cast<uint8>(Family));
	Sheet.Public.TalentSeals = HOLHeroTalent::FamiliesAtLeast(Sheet.Private.TalentPicks, HOLHeroTalent::SealThreshold);
	Sheet.Public.TalentKeys = HOLHeroTalent::FamiliesAtLeast(Sheet.Private.TalentPicks, HOLHeroTalent::KeyThreshold);
	WriteCopies(Slot);
	return true;
}

bool UHOLHeroSubsystem::ResetTalents(const int32 Slot)
{
	if (!Sheets.IsValidIndex(Slot) || !GetWorld() || GetWorld()->GetNetMode() == NM_Client)
	{
		return false;
	}
	FHOLHeroSheets& Sheet = Sheets[Slot];
	Sheet.Private.TalentPicks.Reset();
	Sheet.Public.TalentSeals = 0;
	Sheet.Public.TalentKeys = 0;
	WriteCopies(Slot);
	return true;
}

bool UHOLHeroSubsystem::RewriteCopies(const int32 Slot)
{
	if (!Sheets.IsValidIndex(Slot) || !GetWorld() || GetWorld()->GetNetMode() == NM_Client)
	{
		return false;
	}
	WriteCopies(Slot);
	return true;
}

void UHOLHeroSubsystem::WriteCopies(const int32 Slot) const
{
	UWorld* World = GetWorld();
	if (AHOLGameState* GameState = World ? World->GetGameState<AHOLGameState>() : nullptr)
	{
		GameState->SetHeroSheet(Slot, Sheets[Slot].Public);
	}
	// An AI slot has no player state: its private part stays here.
	if (AHOLPlayerState* PlayerState = World ? FindPlayerState(*World, Slot) : nullptr)
	{
		PlayerState->SetHeroPrivate(Sheets[Slot].Private);
	}
}

AHOLPlayerState* UHOLHeroSubsystem::FindPlayerState(const UWorld& World, const int32 Slot)
{
	const AGameStateBase* GameState = World.GetGameState();
	if (!GameState || Slot == INDEX_NONE)
	{
		return nullptr;
	}
	for (APlayerState* PlayerState : GameState->PlayerArray)
	{
		AHOLPlayerState* HOLPlayerState = Cast<AHOLPlayerState>(PlayerState);
		if (HOLPlayerState && HOLPlayerState->GetPlayerIndex() == Slot)
		{
			return HOLPlayerState;
		}
	}
	return nullptr;
}

bool UHOLHeroSubsystem::SetReturnReady(const int32 Slot)
{
	if (!Sheets.IsValidIndex(Slot) || !GetWorld() || GetWorld()->GetNetMode() == NM_Client)
	{
		return false;
	}
	FHOLHeroSheet& Public = Sheets[Slot].Public;
	if (Public.State != EHOLHeroState::Dead && Public.State != EHOLHeroState::ReadyToReturn)
	{
		return false;
	}
	if (Public.State == EHOLHeroState::Dead)
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Hero return: slot %d ready at step %d"), Slot, GetWorld()->GetSubsystem<UHOLSimulationSubsystem>()
			? static_cast<int32>(GetWorld()->GetSubsystem<UHOLSimulationSubsystem>()->GetStepIndex()) : -1);
	}
	Public.State = EHOLHeroState::ReadyToReturn;
	WriteCopies(Slot);
	return true;
}

bool UHOLHeroSubsystem::RequestReturn(const int32 Slot, const int32 PlaceIndex)
{
	UWorld* World = GetWorld();
	if (!Sheets.IsValidIndex(Slot) || !World || World->GetNetMode() == NM_Client || (PendingReturns & (1 << Slot)))
	{
		return false;
	}
	const AHOLGameState* GameState = World->GetGameState<AHOLGameState>();
	const EHOLHeroState State = Sheets[Slot].Public.State;
	if ((GameState && GameState->IsSlotDefeated(Slot)) || (State != EHOLHeroState::Dead && State != EHOLHeroState::ReadyToReturn))
	{
		return false;
	}
	// The main forum standing (index -1), or one of the other forums (D540, D384, D783: a finished secondary centre named by
	// FindOtherForums); any other index names no place.
	const AHOLBuilding* Forum = nullptr;
	if (PlaceIndex == -1)
	{
		Forum = AHOLGameState::FindPrimaryForum(*World, Slot);
	}
	else if (PlaceIndex >= 0)
	{
		TArray<const AHOLBuilding*> Others;
		FindOtherForums(*World, Slot, Others);
		Forum = Others.IsValidIndex(PlaceIndex) ? Others[PlaceIndex] : nullptr;
	}
	if (!Forum || Forum->IsForumDown() || !AHeroesOfLibertyGameModeBase::SpawnStartingHero(*World, Slot, *Forum))
	{
		return false;
	}
	// Born at the next step's start: no second return until UpdateSheets has seen that step.
	PendingReturns |= 1 << Slot;
	UE_LOG(LogHOLMatch, Display, TEXT("Hero return: slot %d by its %s"), Slot, PlaceIndex == -1 ? TEXT("main forum") : *FString::Printf(TEXT("other forum %d"), PlaceIndex));
	return true;
}

void UHOLHeroSubsystem::FindOtherForums(const UWorld& World, const int32 Slot, TArray<const AHOLBuilding*>& OutForums)
{
	OutForums.Reset();
	for (FHOLBuildingIterator It(&World); It; ++It)
	{
		if (It->GetOwnerPlayer() == Slot && It->GetTypeName() == HOLBuildingTypeNames::SecondaryCentre && !It->IsPrimaryForum()
			&& It->IsFinished() && !It->IsActorBeingDestroyed())
		{
			OutForums.Add(*It);
		}
	}
	// A stable order: the iteration order of the registry is no contract (the script picks the nearest by index).
	Algo::Sort(OutForums, [](const AHOLBuilding* A, const AHOLBuilding* B)
	{
		const FVector LocationA = A->GetActorLocation();
		const FVector LocationB = B->GetActorLocation();
		return LocationA.X != LocationB.X ? LocationA.X < LocationB.X : LocationA.Y < LocationB.Y;
	});
}

bool UHOLHeroSubsystem::BuyReturn(const int32 Slot, const int32 PlaceIndex, const int32 Price)
{
	UWorld* World = GetWorld();
	if (!World || World->GetNetMode() == NM_Client || Price < 0)
	{
		return false;
	}
	AHOLPlayerState* PlayerState = FindPlayerState(*World, Slot);
	if (!PlayerState || PlayerState->GetResources().Gold < Price)
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Hero return: slot %d cannot pay %d gold (%s)"), Slot, Price,
			PlayerState ? *FString::Printf(TEXT("%d gold"), PlayerState->GetResources().Gold) : TEXT("no stock"));
		return false;
	}
	// The birth first: refused, nothing is taken (the gold is never lost).
	if (!RequestReturn(Slot, PlaceIndex))
	{
		return false;
	}
	FHOLResources Stock = PlayerState->GetResources();
	Stock.Gold -= Price;
	PlayerState->SetResources(Stock);
	UE_LOG(LogHOLMatch, Display, TEXT("Hero return: slot %d bought for %d gold"), Slot, Price);
	return true;
}

bool UHOLHeroSubsystem::CastCloseRanks(const int32 Slot)
{
	if (!Sheets.IsValidIndex(Slot) || !GetWorld() || GetWorld()->GetNetMode() == NM_Client)
	{
		return false;
	}
	const FHOLHeroSheet& Public = Sheets[Slot].Public;
	FAbilities& Slots = Abilities[Slot];
	if (!HOLHeroAbility::CanCast(EHOLHeroAbility::CloseRanks, Public.Level, Public.State == EHOLHeroState::Alive, Slots.CloseRanksCooldownMs))
	{
		return false;
	}
	Slots.CloseRanksCooldownMs = HOLHeroAbility::GetCooldownMs(EHOLHeroAbility::CloseRanks);
	Slots.bCloseRanksPending = true;
	// J8c.3: one cry more for every machine, its cool-down's end for its owner (J8-Q5), written at once.
	++Sheets[Slot].Public.Cries;
	SetReadyStep(Slot, EHOLHeroAbility::CloseRanks, GetStepsFromNow(Slots.CloseRanksCooldownMs));
	WriteCopies(Slot);
	UE_LOG(LogHOLMatch, Display, TEXT("Hero ability: slot %d cries Serrez les rangs"), Slot);
	return true;
}

bool UHOLHeroSubsystem::ConsumeCloseRanks(const int32 Slot)
{
	if (!Abilities.IsValidIndex(Slot) || !Abilities[Slot].bCloseRanksPending)
	{
		return false;
	}
	Abilities[Slot].bCloseRanksPending = false;
	return true;
}

bool UHOLHeroSubsystem::CastLastBulwark(const int32 Slot)
{
	UWorld* World = GetWorld();
	const UHOLUnitSubsystem* Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	if (!Sheets.IsValidIndex(Slot) || !Abilities.IsValidIndex(Slot) || !Units || World->GetNetMode() == NM_Client)
	{
		return false;
	}
	const FHOLHeroSheet& Public = Sheets[Slot].Public;
	FAbilities& Slots = Abilities[Slot];
	FHOLUnitView Hero;
	if (!HOLHeroAbility::CanCast(EHOLHeroAbility::LastBulwark, Public.Level, Public.State == EHOLHeroState::Alive, Slots.LastBulwarkCooldownMs)
		|| !Units->GetUnitView(Units->FindHeroUnit(Slot), Hero))
	{
		return false;
	}
	Slots.LastBulwarkCooldownMs = HOLHeroAbility::GetCooldownMs(EHOLHeroAbility::LastBulwark);
	// The cool-down's end for its owner, written at once (J8-Q5), as the cry and the banner do.
	SetReadyStep(Slot, EHOLHeroAbility::LastBulwark, GetStepsFromNow(Slots.LastBulwarkCooldownMs));
	// The zone's end on the PUBLIC sheet (CELEBORN-0830): every machine shows the announcement from it.
	Sheets[Slot].Public.LastBulwarkEndStep = GetStepsFromNow(HOLHeroAbility::GetLastBulwarkDurationMs());
	WriteCopies(Slot);
	// The effect (901) around the hero's place: the morale processor lays it in its next step on his units, his camp's and his mutual allies' (the rule of the plan is HOLLastBulwark::Plan).
	UHOLMoraleLibrary::ApplyEffectAround(this, HOLMorale::LastBulwarkEffectId, FMath::RoundToInt32(Hero.Location.X), FMath::RoundToInt32(Hero.Location.Y), Slot,
		HOLHeroAbility::GetLastBulwarkDurationMs(), HOLHeroAbility::GetLastBulwarkRadiusCm());
	UE_LOG(LogHOLMatch, Display, TEXT("Hero ability: slot %d launches Dernier Rempart at (%.0f, %.0f)"), Slot, Hero.Location.X, Hero.Location.Y);
	return true;
}

bool UHOLHeroSubsystem::PlantBanner(const int32 Slot, const FVector& AskedLocation)
{
	UWorld* World = GetWorld();
	const UHOLUnitSubsystem* Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	if (!Sheets.IsValidIndex(Slot) || !Units || World->GetNetMode() == NM_Client)
	{
		return false;
	}
	const FHOLHeroSheet& Public = Sheets[Slot].Public;
	FAbilities& Slots = Abilities[Slot];
	FHOLUnitView Hero;
	if (!HOLHeroAbility::CanCast(EHOLHeroAbility::Banner, Public.Level, Public.State == EHOLHeroState::Alive, Slots.BannerCooldownMs)
		|| !Units->GetUnitView(Units->FindHeroUnit(Slot), Hero)
		|| !HOLHeroAbility::CanPlantBanner(static_cast<float>(FVector::Dist2D(Hero.Location, AskedLocation))))
	{
		return false;
	}
	// ARWEN-1044 (D974, edge_walk_4): in reach but past the playable area, the banner is planted at its edge (the default: bounded as a walk is).
	const FVector Location = AHOLMapBounds::ClampToPlayable(World, AskedLocation);
	Slots.BannerCooldownMs = HOLHeroAbility::GetCooldownMs(EHOLHeroAbility::Banner);
	Slots.BannerMs = HOLHeroAbility::BannerDurationMs;
	Slots.BannerLocation = Location;
	// J8c.3: the banner for every machine, its cool-down's end for its owner, written at once.
	Sheets[Slot].Public.BannerLocation = FIntPoint(FMath::RoundToInt32(Location.X), FMath::RoundToInt32(Location.Y));
	Sheets[Slot].Public.BannerEndStep = GetStepsFromNow(Slots.BannerMs);
	SetReadyStep(Slot, EHOLHeroAbility::Banner, GetStepsFromNow(Slots.BannerCooldownMs));
	WriteCopies(Slot);
	UE_LOG(LogHOLMatch, Display, TEXT("Hero ability: slot %d plants his banner at (%.0f, %.0f)"), Slot, Location.X, Location.Y);
	return true;
}

bool UHOLHeroSubsystem::StartLightSeal(const int32 Slot, const FVector& Center)
{
	if (!Sheets.IsValidIndex(Slot) || !GetWorld() || GetWorld()->GetNetMode() == NM_Client)
	{
		return false;
	}
	const int32 NowMs = ZoneClockMs;
	// One per slot: the slot's former zone goes, and any zone already over.
	Zones.RemoveAll([Slot, NowMs](const HOLZoneEffect::FZone& Zone) { return (Zone.OwnerSlot == Slot && Zone.HealPerSecond == 0 && !Zone.bCurse) || NowMs >= Zone.StartMs + Zone.DurationMs; });
	HOLZoneEffect::FZone Zone;
	Zone.OwnerSlot = Slot;
	Zone.CenterXCm = FMath::RoundToInt32(Center.X);
	Zone.CenterYCm = FMath::RoundToInt32(Center.Y);
	Zone.RadiusCm = HOLZoneEffect::LightSealRadiusCm;
	Zone.StartMs = NowMs;
	Zone.DurationMs = HOLZoneEffect::LightSealDurationMs;
	Zone.SlowPercent = HOLZoneEffect::LightSealSlowPercent;
	Zones.Add(Zone);
	UE_LOG(LogHOLMatch, Display, TEXT("Zone effect: slot %d puts a Seal of Light at (%.0f, %.0f)"), Slot, Center.X, Center.Y);
	return true;
}

bool UHOLHeroSubsystem::StartNecroCurseSlow(const int32 Slot, const FVector& Center, const int32 RadiusCm, const int32 DurationMs, const int32 SlowPercent)
{
	if (!Sheets.IsValidIndex(Slot) || !GetWorld() || GetWorld()->GetNetMode() == NM_Client || RadiusCm <= 0 || DurationMs <= 0 || SlowPercent <= 0)
	{
		return false;
	}
	const int32 NowMs = ZoneClockMs;
	// Any zone already over goes; every curse zone laid stays until it ends (two Necromancers both slow).
	Zones.RemoveAll([NowMs](const HOLZoneEffect::FZone& Zone) { return NowMs >= Zone.StartMs + Zone.DurationMs; });
	HOLZoneEffect::FZone Zone;
	Zone.OwnerSlot = Slot;
	Zone.CenterXCm = FMath::RoundToInt32(Center.X);
	Zone.CenterYCm = FMath::RoundToInt32(Center.Y);
	Zone.RadiusCm = RadiusCm;
	Zone.StartMs = NowMs;
	Zone.DurationMs = DurationMs;
	Zone.SlowPercent = SlowPercent;
	Zone.bCurse = true;
	Zones.Add(Zone);
	UE_LOG(LogHOLMatch, Display, TEXT("Zone effect: slot %d curses the walk at (%.0f, %.0f): -%d %% for %d ms"), Slot, Center.X, Center.Y, SlowPercent, DurationMs);
	return true;
}

bool UHOLHeroSubsystem::StartSacredLight(const int32 Slot, const FVector& Center)
{
	if (!Sheets.IsValidIndex(Slot) || !GetWorld() || GetWorld()->GetNetMode() == NM_Client)
	{
		return false;
	}
	const int32 NowMs = ZoneClockMs;
	// One Sacred Light per slot (a new one replaces the former), and any zone already over goes; the slot's Seal of Light stays.
	Zones.RemoveAll([Slot, NowMs](const HOLZoneEffect::FZone& Zone) { return (Zone.OwnerSlot == Slot && Zone.HealPerSecond > 0) || NowMs >= Zone.StartMs + Zone.DurationMs; });
	HOLZoneEffect::FZone Zone;
	Zone.OwnerSlot = Slot;
	Zone.CenterXCm = FMath::RoundToInt32(Center.X);
	Zone.CenterYCm = FMath::RoundToInt32(Center.Y);
	Zone.RadiusCm = HOLZoneEffect::SacredLightRadiusCm;
	Zone.StartMs = NowMs;
	Zone.DurationMs = HOLZoneEffect::SacredLightDurationMs;
	Zone.HealPerSecond = HOLZoneEffect::SacredLightHealPerSecond;
	Zones.Add(Zone);
	UE_LOG(LogHOLMatch, Display, TEXT("Zone effect: slot %d puts a Sacred Light at (%.0f, %.0f)"), Slot, Center.X, Center.Y);
	return true;
}

bool UHOLHeroSubsystem::StartReinforcements(const int32 Slot, const FVector& Center, const int32 SquadSize, const int32 SquadPopulation, const int32 PopulationCap, const int32 AnnounceMs)
{
	if (!Sheets.IsValidIndex(Slot) || !GetWorld() || GetWorld()->GetNetMode() == NM_Client || SquadSize <= 0)
	{
		return false;
	}
	FHOLReinforcementCall Call;
	Call.OwnerSlot = Slot;
	Call.CenterXCm = FMath::RoundToInt32(Center.X);
	Call.CenterYCm = FMath::RoundToInt32(Center.Y);
	Call.ArriveMs = ZoneClockMs + FMath::Max(AnnounceMs, 0);
	Call.SquadSize = SquadSize;
	Call.SquadPopulation = SquadPopulation;
	Call.PopulationCap = PopulationCap;
	Reinforcements.Add(Call);
	UE_LOG(LogHOLMatch, Display, TEXT("Reinforcements: slot %d calls %d Knights at (%.0f, %.0f), arrival in %d ms"), Slot, SquadSize, Center.X, Center.Y, AnnounceMs);
	return true;
}

void UHOLHeroSubsystem::TickReinforcements()
{
	UHOLUnitSubsystem* Units = GetWorld() ? GetWorld()->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	for (int32 Index = 0; Index < Reinforcements.Num();)
	{
		if (ZoneClockMs < Reinforcements[Index].ArriveMs)
		{
			++Index;
			continue;
		}
		const FHOLReinforcementCall Call = Reinforcements[Index];
		Reinforcements.RemoveAt(Index);
		// D391 / D689: the WHOLE squad or nothing. The population counts the births already queued, so two arrivals of one step do not both fit in one place.
		TArray<int32> Population;
		if (Units)
		{
			Units->GetPopulationByOwner(Population);
		}
		const int32 Used = Population.IsValidIndex(Call.OwnerSlot) ? Population[Call.OwnerSlot] : 0;
		if (!Units || Used + Call.SquadPopulation > Call.PopulationCap)
		{
			UE_LOG(LogHOLMatch, Display, TEXT("Reinforcements: slot %d squad does not arrive (population %d + %d > %d)"), Call.OwnerSlot, Used, Call.SquadPopulation, Call.PopulationCap);
			continue;
		}
		FHOLUnitSpawnRequest Request;
		Request.TypeName = FName(TEXT("VirtuousKnight"));
		Request.Count = Call.SquadSize;
		Request.OwnerPlayer = static_cast<uint8>(Call.OwnerSlot);
		Request.Radius = 300.f;
		Request.Center = FVector(Call.CenterXCm, Call.CenterYCm, 0.);
		Units->RequestUnits(Request);
		UE_LOG(LogHOLMatch, Display, TEXT("Reinforcements: slot %d squad of %d Knights arrives at (%d, %d)"), Call.OwnerSlot, Call.SquadSize, Call.CenterXCm, Call.CenterYCm);
	}
}

bool UHOLHeroSubsystem::GetBanner(const int32 Slot, FVector& OutLocation) const
{
	if (!Abilities.IsValidIndex(Slot) || Abilities[Slot].BannerMs <= 0)
	{
		return false;
	}
	OutLocation = Abilities[Slot].BannerLocation;
	return true;
}

int32 UHOLHeroSubsystem::GetCooldownMs(const int32 Slot, const EHOLHeroAbility Ability) const
{
	if (!Abilities.IsValidIndex(Slot))
	{
		return 0;
	}
	switch (Ability)
	{
	case EHOLHeroAbility::CloseRanks: return Abilities[Slot].CloseRanksCooldownMs;
	case EHOLHeroAbility::Banner: return Abilities[Slot].BannerCooldownMs;
	case EHOLHeroAbility::LastBulwark: return Abilities[Slot].LastBulwarkCooldownMs;
	default: return 0;
	}
}

bool UHOLHeroSubsystem::ResetBannerCooldown(const int32 Slot)
{
	if (!Abilities.IsValidIndex(Slot) || !Sheets.IsValidIndex(Slot) || !GetWorld() || GetWorld()->GetNetMode() == NM_Client)
	{
		return false;
	}
	// Only the cool-down: the banner standing (BannerMs, BannerLocation) is the hero's and stays, his cry's cool-down too.
	Abilities[Slot].BannerCooldownMs = 0;
	SetReadyStep(Slot, EHOLHeroAbility::Banner, GetStepsFromNow(0));
	WriteCopies(Slot);
	UE_LOG(LogHOLMatch, Display, TEXT("Hero ability: slot %d banner cool-down over (duel victory)"), Slot);
	return true;
}

bool UHOLHeroSubsystem::ResetAbilities(const int32 Slot)
{
	if (!Abilities.IsValidIndex(Slot) || !GetWorld() || GetWorld()->GetNetMode() == NM_Client)
	{
		return false;
	}
	Abilities[Slot] = FAbilities();
	Zones.RemoveAll([Slot](const HOLZoneEffect::FZone& Zone) { return Zone.OwnerSlot == Slot; });
	Sheets[Slot].Private.CooldownEndSteps.Reset();
	Sheets[Slot].Public.BannerEndStep = Sheets[Slot].Public.BannerEndStep >= 0 ? GetStepsFromNow(0) : -1;
	Sheets[Slot].Public.LastBulwarkEndStep = -1;
	WriteCopies(Slot);
	return true;
}

int32 UHOLHeroSubsystem::GetStepsFromNow(const int32 Milliseconds) const
{
	const UHOLSimulationSubsystem* Simulation = GetWorld() ? GetWorld()->GetSubsystem<UHOLSimulationSubsystem>() : nullptr;
	const int32 StepMs = FMath::Max(HOLCombat::ToMilliseconds(GetDefault<UHOLSimulationSettings>()->GetStepSeconds()), 1);
	return static_cast<int32>(Simulation ? Simulation->GetStepIndex() : 0) + FMath::DivideAndRoundUp(FMath::Max(Milliseconds, 0), StepMs);
}

void UHOLHeroSubsystem::SetReadyStep(const int32 Slot, const EHOLHeroAbility Ability, const int32 Step)
{
	TArray<int32>& Ends = Sheets[Slot].Private.CooldownEndSteps;
	const int32 Index = static_cast<int32>(Ability);
	if (Ends.Num() <= Index)
	{
		Ends.SetNumZeroed(static_cast<int32>(EHOLHeroAbility::LastBulwark) + 1);
	}
	Ends[Index] = Step;
}

void UHOLHeroSubsystem::TickAbilities()
{
	const int32 StepMs = HOLCombat::ToMilliseconds(GetDefault<UHOLSimulationSettings>()->GetStepSeconds());
	ZoneClockMs += StepMs; // D859: the zones' clock, counted with the cool-downs at each step's end
	TickReinforcements();
	for (int32 Slot = 0; Slot < Abilities.Num(); ++Slot)
	{
		FAbilities& Slots = Abilities[Slot];
		HOLHeroAbility::Tick(Slots.CloseRanksCooldownMs, StepMs);
		HOLHeroAbility::Tick(Slots.BannerCooldownMs, StepMs);
			HOLHeroAbility::Tick(Slots.LastBulwarkCooldownMs, StepMs);
		if (Slots.BannerMs > 0)
		{
			HOLHeroAbility::Tick(Slots.BannerMs, StepMs);
			UE_CLOG(Slots.BannerMs == 0, LogHOLMatch, Display, TEXT("Hero ability: slot %d banner gone"), Slot);
		}
	}
}
