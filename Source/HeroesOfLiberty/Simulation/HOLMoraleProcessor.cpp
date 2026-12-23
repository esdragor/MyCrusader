// Copyright Epic Games, Inc. All Rights Reserved.
#include "Simulation/HOLMoraleProcessor.h"

#include "Engine/World.h"
#include "HAL/IConsoleManager.h"
#include "Misc/ScopeLock.h"
#include "Match/HOLDiplomacyRules.h"
#include "Match/HOLFactionRules.h"
#include "Match/HOLVictoryRules.h"
#include "Match/HOLMatchConfig.h"
#include "MassCommonFragments.h"
#include "MassCommonTypes.h"
#include "MassEntitySubsystem.h"
#include "MassExecutionContext.h"
#include "Simulation/HOLCombatRules.h"
#include "Simulation/HOLHeroAbilityRules.h"
#include "Simulation/HOLHeroSubsystem.h"
#include "Simulation/HOLMoraleRules.h"
#include "Simulation/HOLMoraleTableRows.h"
#include "Simulation/HOLSimulationFragments.h"
#include "Simulation/HOLUnitTypes.h"

namespace
{
	// A source of an aura: where it stands, whose it is, how far it reaches and what it lays. Two kinds: a living hero (row DawnAura of Effects.csv,
	// SourceKind Hero) and a banner planted by a hero (row Banner, SourceKind Point: a place, not a unit, it stands even once its hero is dead; the row
	// gives the levers of the DawnAura row under that row's id, so a unit under both carries one effect).
	struct FAuraSource
	{
		FVector2D Location = FVector2D::ZeroVector;
		uint8 Owner = 0;
		double RadiusSquared = 0.0;
		HOLMorale::FHOLMoraleEffect Effect;
		/** CELEBORN-1915 (D371): a hero's aura (Dawn aura, cry, banner) also reaches the units of his owner's camp or mutual allies, as the heal does (HOLHeal::IsAllyOf). */
		bool bReachesAllies = false;
	};
}

namespace
{
	// The duel's morale orders waiting for the next step (S2-b): written by the script bridge, drained by Execute (one lock, no per-entity cost).
	struct FPendingAround
	{
		TWeakObjectPtr<const UWorld> World;
		int32 EffectId = -1;
		int32 CenterXCm = 0;
		int32 CenterYCm = 0;
		int32 Slot = 0;
		int32 DurationMs = 0;
		int32 RadiusCm = 0;
	};
	// A clearing order (S2-c, step 8, D404): the malus of the camp's units within the radius are taken off and the immunity granted (HOLMorale::ClearMalusAndProtect).
		struct FPendingClear
		{
			TWeakObjectPtr<const UWorld> World;
			int32 CenterXCm = 0;
			int32 CenterYCm = 0;
			int32 RadiusCm = 0;
			int32 Slot = 0;
		};
FCriticalSection PendingAroundLock;
	TArray<FPendingAround> PendingAround;
		TArray<FPendingClear> PendingClear; // under PendingAroundLock too

	// PROVISIONAL (step 7, S2-c): the attenuation percent each camp gives (stand-in for the Luminous Monk's aura, A3). Only the rule HOLMorale::Apply
	// decides what it does to an effect; this table is just the value handed to it.
	int32 SlotAttenuationPercent[FHOLMatchConfig::MaxSlots] = {};

	FAutoConsoleCommand AttenuateCommand(
		TEXT("hol.Morale.Attenuate"),
		TEXT("hol.Morale.Attenuate <slot> <percent> : the camp <slot> takes every morale malus attenuated by <percent> % (75 at most, 0 = none). Stand-in for the Luminous Monk's aura (D125, D706)."),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			if (Args.Num() >= 2)
			{
				UHOLMoraleProcessor::SetSlotAttenuation(FCString::Atoi(*Args[0]), FCString::Atoi(*Args[1]));
			}
		}));
}

void UHOLMoraleProcessor::QueueEffectAround(const UWorld* World, const int32 EffectId, const int32 CenterXCm, const int32 CenterYCm, const int32 OrderSlot, const int32 DurationMs, const int32 RadiusCm)
{
	if (World == nullptr)
	{
		return;
	}
	FScopeLock Lock(&PendingAroundLock);
	FPendingAround& Order = PendingAround.AddDefaulted_GetRef();
	Order.World = World;
	Order.EffectId = EffectId;
	Order.CenterXCm = CenterXCm;
	Order.CenterYCm = CenterYCm;
	Order.Slot = OrderSlot;
	Order.DurationMs = DurationMs;
	Order.RadiusCm = RadiusCm;
}

void UHOLMoraleProcessor::QueueClearMalusAround(const UWorld* World, const int32 CenterXCm, const int32 CenterYCm, const int32 RadiusCm, const int32 OrderSlot)
{
	if (World == nullptr || RadiusCm <= 0 || OrderSlot < 0 || OrderSlot >= FHOLMatchConfig::MaxSlots)
	{
		return;
	}
	FScopeLock Lock(&PendingAroundLock);
	FPendingClear& Order = PendingClear.AddDefaulted_GetRef();
	Order.World = World;
	Order.CenterXCm = CenterXCm;
	Order.CenterYCm = CenterYCm;
	Order.RadiusCm = RadiusCm;
	Order.Slot = OrderSlot;
}
namespace
{
	// Visits the units of the camp Slot between two steps (console side, never per entity per step): the fragment of each, writable.
	template <typename FVisitor>
	void ForEachUnitOfSlot(const UWorld* World, const int32 Slot, FVisitor&& Visit)
	{
		UMassEntitySubsystem* EntitySubsystem = World != nullptr ? World->GetSubsystem<UMassEntitySubsystem>() : nullptr;
		if (EntitySubsystem == nullptr)
		{
			return;
		}
		FMassEntityManager& EntityManager = EntitySubsystem->GetMutableEntityManager();
		FMassEntityQuery Query(EntityManager.AsShared());
		Query.AddRequirement<FHOLMoraleFragment>(EMassFragmentAccess::ReadWrite);
		Query.AddRequirement<FHOLUnitStateFragment>(EMassFragmentAccess::ReadOnly);
		FMassExecutionContext ExecutionContext(EntityManager);
		Query.ForEachEntityChunk(ExecutionContext, [Slot, &Visit](FMassExecutionContext& Chunk)
		{
			const TArrayView<FHOLMoraleFragment> Fragments = Chunk.GetMutableFragmentView<FHOLMoraleFragment>();
			const TConstArrayView<FHOLUnitStateFragment> States = Chunk.GetFragmentView<FHOLUnitStateFragment>();
			for (int32 Index = 0; Index < Fragments.Num(); ++Index)
			{
				if (States[Index].OwnerPlayer == Slot)
				{
					Visit(Fragments[Index]);
				}
			}
		});
	}
}

UHOLMoraleProcessor::FReport UHOLMoraleProcessor::ReportSlot(const UWorld* World, const int32 Slot)
{
	FReport Report;
	ForEachUnitOfSlot(World, Slot, [&Report](FHOLMoraleFragment& Fragment)
	{
		// The same call GetDamageTakenPercent starts from (HOLCombatProcessor.cpp): the percent of the morale lever alone, before the ford.
		Report.TakenPercents.Add(HOLMorale::TakenPercent(Fragment.State, 0));
		Report.NumWithEffects += HOLMorale::IsEmpty(Fragment.State) ? 0 : 1;
	});
	return Report;
}

int32 UHOLMoraleProcessor::ClearSlot(const UWorld* World, const int32 Slot)
{
	int32 NumCleared = 0;
	ForEachUnitOfSlot(World, Slot, [&NumCleared](FHOLMoraleFragment& Fragment)
	{
		NumCleared += HOLMorale::IsEmpty(Fragment.State) && Fragment.State.ImmunityMs <= 0 ? 0 : 1;
		Fragment.State = HOLMorale::FHOLMoraleState();
	});
	return NumCleared;
}

namespace
{
	// hol.Morale.Report <slot> / hol.Morale.Clear <slot>: the two debug commands of the morale (S2-c step 8). The world is the one of the console.
	FAutoConsoleCommandWithWorldAndArgs ReportCommand(
		TEXT("hol.Morale.Report"),
		TEXT("hol.Morale.Report <slot> : logs, for the camp <slot>, each unit's damage-taken percent as the combat reads it, and how many units carry a morale effect."),
		FConsoleCommandWithWorldAndArgsDelegate::CreateLambda([](const TArray<FString>& Args, UWorld* World)
		{
			if (Args.Num() >= 1)
			{
				const UHOLMoraleProcessor::FReport Report = UHOLMoraleProcessor::ReportSlot(World, FCString::Atoi(*Args[0]));
				int32 Worst = 0;
				for (const int32 Percent : Report.TakenPercents)
				{
					Worst = FMath::Abs(Percent) > FMath::Abs(Worst) ? Percent : Worst;
				}
				UE_LOG(LogTemp, Display, TEXT("hol.Morale.Report slot %s: %d units, %d with an effect, worst taken percent %d"), *Args[0], Report.TakenPercents.Num(), Report.NumWithEffects, Worst);
			}
		}));

	FAutoConsoleCommandWithWorldAndArgs ClearCommand(
		TEXT("hol.Morale.Clear"),
		TEXT("hol.Morale.Clear <slot> : puts the morale of every unit of the camp <slot> back to 0 (effects and immunity). Debug."),
		FConsoleCommandWithWorldAndArgsDelegate::CreateLambda([](const TArray<FString>& Args, UWorld* World)
		{
			if (Args.Num() >= 1)
			{
				UE_LOG(LogTemp, Display, TEXT("hol.Morale.Clear slot %s: %d units cleared"), *Args[0], UHOLMoraleProcessor::ClearSlot(World, FCString::Atoi(*Args[0])));
			}
		}));
}

void UHOLMoraleProcessor::SetSlotAttenuation(const int32 Slot, const int32 Percent)
{
	if (Slot >= 0 && Slot < FHOLMatchConfig::MaxSlots)
	{
		SlotAttenuationPercent[Slot] = FMath::Clamp(Percent, 0, 100);
	}
}

int32 UHOLMoraleProcessor::GetSlotAttenuation(const int32 Slot)
{
	return (Slot >= 0 && Slot < FHOLMatchConfig::MaxSlots) ? SlotAttenuationPercent[Slot] : 0;
}

int32 UHOLMoraleProcessor::NumPendingOrders()
{
	FScopeLock Lock(&PendingAroundLock);
	return PendingAround.Num() + PendingClear.Num();
}

void UHOLMoraleProcessor::ResetForWorld(const UWorld* World)
{
	FScopeLock Lock(&PendingAroundLock);
	for (int32 Slot = 0; Slot < FHOLMatchConfig::MaxSlots; ++Slot)
	{
		SlotAttenuationPercent[Slot] = 0;
	}
	// The orders of this world and of worlds already gone; an order of another live world keeps waiting for its own step.
	PendingAround.RemoveAll([World](const FPendingAround& Order) { return !Order.World.IsValid() || Order.World.Get() == World; });
	PendingClear.RemoveAll([World](const FPendingClear& Order) { return !Order.World.IsValid() || Order.World.Get() == World; });
}

void UHOLMoraleProcessor::InitializeInternal(UObject& Owner, const TSharedRef<FMassEntityManager>& EntityManager)
{
	Super::InitializeInternal(Owner, EntityManager);
	// The beginning of a world (UHOLSimulationSubsystem::OnWorldBeginPlay creates and initialises the processors): nothing of a previous match stays (G1).
	ResetForWorld(Owner.GetWorld());
}

UHOLMoraleProcessor::UHOLMoraleProcessor()
	: EntityQuery(*this)
{
	bAutoRegisterWithProcessingPhases = false; // fixed step only (D219)
	ExecutionFlags = static_cast<int32>(EProcessorExecutionFlags::Server | EProcessorExecutionFlags::Standalone);
	ExecutionOrder.ExecuteInGroup = UE::Mass::ProcessorGroupNames::Tasks;
	// Before the combat of the step: the combat reads the levers as the time of this step has left them.
	ExecutionOrder.ExecuteBefore.Add(TEXT("HOLCombatProcessor"));
}

void UHOLMoraleProcessor::ConfigureQueries(const TSharedRef<FMassEntityManager>& EntityManager)
{
	EntityQuery.AddRequirement<FHOLMoraleFragment>(EMassFragmentAccess::ReadWrite);
	EntityQuery.AddRequirement<FHOLUnitStateFragment>(EMassFragmentAccess::ReadWrite); // the end heal of Dernier Rempart writes the health (CELEBORN-0900)
	EntityQuery.AddRequirement<FTransformFragment>(EMassFragmentAccess::ReadOnly);
	EntityQuery.AddConstSharedRequirement<FHOLUnitTypeConstants>(EMassFragmentPresence::All);
}

void UHOLMoraleProcessor::Execute(FMassEntityManager& EntityManager, FMassExecutionContext& Context)
{
	// The rules of this step, integers only. First pass: the auras are taken off (HOLMorale::ClearAuras), the time of the step passes on every
	// unit's effects (HOLMorale::Tick), and the living heroes are noted (Dawn aura sources). Then the banners standing are noted (the hero subsystem:
	// a planted point per slot, 45 s). Second pass: each source's effect is laid again on the units of its own camp within its radius (D705: a bonus
	// goes to the owner alone; military and heroes, never a Peasant). The outcome does not depend on the chunks: a unit is covered or not by where
	// the sources stand, whatever the order it is visited in; the combat reads the fragment alone (one source of truth).
	const int32 StepMs = HOLCombat::ToMilliseconds(Context.GetDeltaTimeSeconds());
	TArray<FAuraSource> Sources;
	const HOLMoraleTableRows::FHOLMoraleTableRow* DawnRow = HOLMoraleTableRows::Find(HOLMoraleTableRows::HOLMoraleDawnAura);
	const HOLMoraleTableRows::FHOLMoraleTableRow* BannerRow = HOLMoraleTableRows::Find(HOLMoraleTableRows::HOLMoraleBanner);
	const HOLMorale::FHOLMoraleEffect Dawn = HOLMorale::MakeEffectFromRow(HOLMoraleTableRows::HOLMoraleDawnAura);
	const HOLMorale::FHOLMoraleEffect Banner = HOLMorale::MakeEffectFromRow(HOLMoraleTableRows::HOLMoraleBanner);
	const double DawnRadiusSquared = DawnRow ? static_cast<double>(DawnRow->RadiusCm) * static_cast<double>(DawnRow->RadiusCm) : 0.0;
	TArray<FAuraSource> HeroPlaces; // where each living hero stands: the cry is laid from there (one source with the Dawn aura's, kept apart)
	// D880: the passive Dawn aura is laid by the heroes of a player of the DAWN faction only (the faction of the PLAYER, not the unit type). The cry
	// and the banner are not concerned (HeroPlaces keeps every hero). The faction is read once per slot per step here, never per entity.
	const UWorld* World = GetWorld();
	bool bSlotLaysDawnAura[FHOLMatchConfig::MaxSlots];
	for (int32 Slot = 0; Slot < FHOLMatchConfig::MaxSlots; ++Slot)
	{
		bSlotLaysDawnAura[Slot] = HOLFactionRules::GetSlotFactionKey(World, Slot) == FName(TEXT("Dawn"));
	}
	const int32 HealPercent = HOLHeroAbility::GetLastBulwarkHealPercent();
	EntityQuery.ForEachEntityChunk(Context, [StepMs, HealPercent, DawnRow, DawnRadiusSquared, &Dawn, &Sources, &HeroPlaces, &bSlotLaysDawnAura](FMassExecutionContext& Chunk)
	{
		const TArrayView<FHOLMoraleFragment> Fragments = Chunk.GetMutableFragmentView<FHOLMoraleFragment>();
		const TArrayView<FHOLUnitStateFragment> States = Chunk.GetMutableFragmentView<FHOLUnitStateFragment>();
		const TConstArrayView<FTransformFragment> Transforms = Chunk.GetFragmentView<FTransformFragment>();
		const FHOLUnitTypeConstants& Constants = Chunk.GetConstSharedFragment<FHOLUnitTypeConstants>();
		const bool bHero = HOLIsHero(Constants.ArmorCategoryMask);
		for (int32 Index = 0; Index < Fragments.Num(); ++Index)
		{
			HOLMorale::ClearAuras(Fragments[Index].State);
			HOLMorale::Tick(Fragments[Index].State, StepMs);
			// CELEBORN-0900 (D1090): the end heal of Dernier Rempart (the ledger of the damage taken under it, HOLMorale::StepLastBulwarkLedger): given back the step the effect is gone.
			States[Index].CurrentHealth += HOLMorale::StepLastBulwarkLedger(Fragments[Index].LastBulwarkLedger, Fragments[Index].State, States[Index].CurrentHealth, HealPercent);
			if (bHero && States[Index].CurrentHealth > 0.f)
			{
				const FVector Location = Transforms[Index].GetTransform().GetLocation();
				HeroPlaces.Add({ FVector2D(Location.X, Location.Y), States[Index].OwnerPlayer, 0.0, Dawn });
			}
			if (DawnRow != nullptr && bHero && States[Index].CurrentHealth > 0.f
				&& (States[Index].OwnerPlayer >= FHOLMatchConfig::MaxSlots || bSlotLaysDawnAura[States[Index].OwnerPlayer])) // a slot out of the table reads as the Dawn's, like GetSlotFactionKey
			{
				const FVector Location = Transforms[Index].GetTransform().GetLocation();
				Sources.Add({ FVector2D(Location.X, Location.Y), States[Index].OwnerPlayer, DawnRadiusSquared, Dawn, true });
			}
		}
	});
	// The banners standing, even once their hero is dead (J8c-Q3).
	UHOLHeroSubsystem* Heroes = World ? World->GetSubsystem<UHOLHeroSubsystem>() : nullptr;
	// The cries cast since the last step (J8c-Q2; the cry is consumed here, the combat no longer reads it): from each crying hero's place, the row CloseRanks
	// effect (a timed effect: it stays its whole duration, then the Tick takes it off) is laid on the units of his camp within the row's radius.
	const HOLMoraleTableRows::FHOLMoraleTableRow* CryRow = HOLMoraleTableRows::Find(HOLMoraleTableRows::HOLMoraleCloseRanks);
	if (Heroes != nullptr && CryRow != nullptr)
	{
		const HOLMorale::FHOLMoraleEffect Cry = HOLMorale::MakeEffectFromRow(HOLMoraleTableRows::HOLMoraleCloseRanks);
		const double CryRadiusSquared = static_cast<double>(CryRow->RadiusCm) * static_cast<double>(CryRow->RadiusCm);
		for (int32 Slot = 0; Slot < FHOLMatchConfig::MaxSlots; ++Slot)
		{
			if (Heroes->ConsumeCloseRanks(Slot))
			{
				for (const FAuraSource& Place : HeroPlaces)
				{
					if (Place.Owner == Slot)
					{
						Sources.Add({ Place.Location, static_cast<uint8>(Slot), CryRadiusSquared, Cry, true });
					}
				}
			}
		}
	}
	if (Heroes != nullptr && BannerRow != nullptr)
	{
		const double BannerRadiusSquared = static_cast<double>(BannerRow->RadiusCm) * static_cast<double>(BannerRow->RadiusCm);
		for (int32 Slot = 0; Slot < FHOLMatchConfig::MaxSlots; ++Slot)
		{
			FVector BannerLocation;
			if (Heroes->GetBanner(Slot, BannerLocation))
			{
				Sources.Add({ FVector2D(BannerLocation.X, BannerLocation.Y), static_cast<uint8>(Slot), BannerRadiusSquared, Banner, true });
			}
		}
	}
	// The duel's orders waiting (S2-b): each is one source of its camp at its place, laid once, a timed effect (Triumph, Demoralised, Hesitation).
	{
		TArray<FPendingAround> Orders;
		{
			FScopeLock Lock(&PendingAroundLock);
			for (int32 Index = PendingAround.Num() - 1; Index >= 0; --Index)
			{
				if (!PendingAround[Index].World.IsValid())
				{
					PendingAround.RemoveAt(Index); // its world is gone
				}
				else if (PendingAround[Index].World.Get() == World)
				{
					Orders.Insert(PendingAround[Index], 0); // keeps the order they came in
					PendingAround.RemoveAt(Index);
				}
			}
		}
		for (const FPendingAround& Order : Orders)
		{
			if (Order.EffectId == HOLMorale::LastBulwarkEffectId)
			{
				// CELEBORN-0805 (D1090): Dernier Rempart names a protection (no row, no lever): a zone of the order's radius and duration, reaching the owner's units, his camp's and his mutual allies' (bReachesAllies).
				if (Order.Slot >= 0 && Order.Slot < FHOLMatchConfig::MaxSlots && Order.RadiusCm > 0 && Order.DurationMs > 0)
				{
					const double ZoneRadius = static_cast<double>(Order.RadiusCm);
					Sources.Add({ FVector2D(Order.CenterXCm, Order.CenterYCm), static_cast<uint8>(Order.Slot), ZoneRadius * ZoneRadius,
						HOLMorale::MakeEffect(HOLMorale::LastBulwarkEffectId, 0, 0, 0, Order.DurationMs, false), true });
				}
				continue;
			}
			const HOLMoraleTableRows::FHOLMoraleTableRow* Row = HOLMoraleTableRows::Find(Order.EffectId);
			if (Row == nullptr || Order.Slot < 0 || Order.Slot >= FHOLMatchConfig::MaxSlots)
			{
				continue;
			}
			HOLMorale::FHOLMoraleEffect Effect = HOLMorale::MakeEffectFromRow(Order.EffectId);
			Effect.DurationMs = Order.DurationMs > 0 ? Order.DurationMs : Effect.DurationMs;
			const double Radius = static_cast<double>(Order.RadiusCm > 0 ? Order.RadiusCm : Row->RadiusCm);
			Sources.Add({ FVector2D(Order.CenterXCm, Order.CenterYCm), static_cast<uint8>(Order.Slot), Radius * Radius, Effect });
		}
	}
	// The clearing orders waiting (S2-c, step 8): taken here, applied in the second pass BEFORE the sources, so a malus laid in the same step meets the immunity.
	TArray<FPendingClear> Clears;
	{
		FScopeLock Lock(&PendingAroundLock);
		for (int32 Index = PendingClear.Num() - 1; Index >= 0; --Index)
		{
			if (!PendingClear[Index].World.IsValid())
			{
				PendingClear.RemoveAt(Index); // its world is gone
			}
			else if (PendingClear[Index].World.Get() == World)
			{
				Clears.Insert(PendingClear[Index], 0); // keeps the order they came in
				PendingClear.RemoveAt(Index);
			}
		}
	}
if (Sources.IsEmpty() && Clears.IsEmpty())
	{
		return;
	}

	const int32 PeasantBit = HOLArmorCategoryBit(EHOLArmorCategory::Peasant);
	// CELEBORN-1915 (D371): who an aura reaches besides its owner's own units: the same camp (teams), or in the Diplomacy mode a mutual Ally stance (HOLHeal::IsAllyOf's rule).
	const FHOLCampTable CampTable = FHOLCampTable::FromWorld(World);
	const auto IsFriend = [&CampTable](const int32 OwnerA, const int32 OwnerB)
	{
		if (OwnerA >= FHOLMatchConfig::MaxSlots || OwnerB >= FHOLMatchConfig::MaxSlots)
		{
			return false; // the neutral owner and any owner out of the slots: nobody's friend
		}
		return CampTable.IsDiplomacy() ? CampTable.Relation(OwnerA, OwnerB) == HOLDiplomacy::Ally : CampTable.Get(OwnerA) == CampTable.Get(OwnerB);
	};
	EntityQuery.ForEachEntityChunk(Context, [&Sources, &Clears, &IsFriend, PeasantBit](FMassExecutionContext& Chunk)
	{
		const FHOLUnitTypeConstants& Constants = Chunk.GetConstSharedFragment<FHOLUnitTypeConstants>();
		if ((Constants.ArmorCategoryMask & PeasantBit) != 0)
		{
			return; // never a Peasant (D705)
		}
		const TArrayView<FHOLMoraleFragment> Fragments = Chunk.GetMutableFragmentView<FHOLMoraleFragment>();
		const TConstArrayView<FHOLUnitStateFragment> States = Chunk.GetFragmentView<FHOLUnitStateFragment>();
		const TConstArrayView<FTransformFragment> Transforms = Chunk.GetFragmentView<FTransformFragment>();
		for (int32 Index = 0; Index < Fragments.Num(); ++Index)
		{
			const FVector Location = Transforms[Index].GetTransform().GetLocation();
			const FVector2D Where(Location.X, Location.Y);
				// Lumiere sacree (D404): the rule decides what is cleared and for how long the unit is immune; here only who is reached (camp and radius).
				for (const FPendingClear& Clear : Clears)
				{
					if (Clear.Slot == States[Index].OwnerPlayer
						&& FVector2D::DistSquared(FVector2D(Clear.CenterXCm, Clear.CenterYCm), Where) <= static_cast<double>(Clear.RadiusCm) * static_cast<double>(Clear.RadiusCm))
					{
						HOLMorale::ClearMalusAndProtect(Fragments[Index].State);
					}
				}
			for (const FAuraSource& Source : Sources)
			{
				if ((Source.Owner == States[Index].OwnerPlayer || (Source.bReachesAllies && IsFriend(Source.Owner, States[Index].OwnerPlayer)))
						&& FVector2D::DistSquared(Source.Location, Where) <= Source.RadiusSquared)
				{
					// The camp's attenuation (a malus only: the rule leaves a bonus alone); the same effect id from several sources is refreshed, never cumulated.
					const int32 OwnerSlot = States[Index].OwnerPlayer;
					HOLMorale::Apply(Fragments[Index].State, Source.Effect, OwnerSlot < FHOLMatchConfig::MaxSlots ? SlotAttenuationPercent[OwnerSlot] : 0);
				}
			}
		}
	});
}
