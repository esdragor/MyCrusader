// Copyright Epic Games, Inc. All Rights Reserved.

#include "Presentation/HOLCorpse.h"

#include "Engine/World.h"
#include "Misc/ScopeLock.h"
#include "UObject/ObjectKey.h"
#include "MassCommonFragments.h"
#include "MassEntityManager.h"
#include "MassEntityTemplate.h"
#include "MassEntityUtils.h"
#include "MassRepresentationFragments.h"
#include "Match/HOLFactionRules.h"
#include "Match/HOLSpecializationSubsystem.h"
#include "Net/HOLNetUnitDisplay.h"
#include "Presentation/HOLCombatSoundSubsystem.h"
#include "Presentation/HOLUnitAnimation.h"
#include "Simulation/HOLCombatRules.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"

float HOLCorpse::GetResumePosition(const float StartPosition, const double ElapsedSeconds, const float PlayRate, const float Length)
{
	const double Position = static_cast<double>(StartPosition) + FMath::Max(ElapsedSeconds, 0.) * PlayRate;
	return static_cast<float>(FMath::Max(FMath::Min(Position, static_cast<double>(Length)), 0.));
}

float HOLCorpse::GetSinkOffset(const double Age, const float HoldExtraSeconds)
{
	return SinkDepth * static_cast<float>(FMath::Clamp((Age - HoldSeconds - HoldExtraSeconds) / SinkSeconds, 0., 1.));
}

bool HOLCorpse::IsExpired(const double Age, const float HoldExtraSeconds)
{
	return Age >= static_cast<double>(HoldSeconds + SinkSeconds + HoldExtraSeconds);
}

namespace
{
	/** The bodies that went, per world (a new world starts at none); guarded, the processor may run off the game thread. */
	TMap<TObjectKey<UWorld>, HOLCorpse::FRemovedStats> RemovedStatsByWorld;
	FCriticalSection RemovedStatsLock;
}

void HOLCorpse::NoteRemoved(const UWorld& World, const double Age)
{
	FScopeLock Lock(&RemovedStatsLock);
	FRemovedStats& Stats = RemovedStatsByWorld.FindOrAdd(TObjectKey<UWorld>(&World));
	++Stats.NumRemoved;
	Stats.LongestKept = FMath::Max(Stats.LongestKept, Age);
}

HOLCorpse::FRemovedStats HOLCorpse::GetRemovedStats(const UWorld& World)
{
	FScopeLock Lock(&RemovedStatsLock);
	const FRemovedStats* Stats = RemovedStatsByWorld.Find(TObjectKey<UWorld>(&World));
	return Stats ? *Stats : FRemovedStats();
}

bool HOLCorpse::LeavesCorpse(const FHOLUnitTypeConstants& Type, const EHOLUnitActivity Activity, const float CurrentHealth)
{
	return (Activity == EHOLUnitActivity::Dying || CurrentHealth <= 0) && Type.FallSequence != INDEX_NONE;
}

void HOLCorpse::CollectSeeds(const FMassEntityManager& EntityManager, const TConstArrayView<FMassEntityHandle> Entities, const double Now,
	TArray<FHOLCorpseSeed>& Out)
{
	const float StepSeconds = GetDefault<UHOLSimulationSettings>()->GetStepSeconds();
	for (const FMassEntityHandle Entity : Entities)
	{
		if (!EntityManager.IsEntityValid(Entity))
		{
			continue;
		}
		const FHOLUnitTypeConstants* Type = EntityManager.GetConstSharedFragmentDataPtr<FHOLUnitTypeConstants>(Entity);
		const FHOLUnitStateFragment* State = EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(Entity);
		const FTransformFragment* Transform = EntityManager.GetFragmentDataPtr<FTransformFragment>(Entity);
		if (Type == nullptr || State == nullptr || Transform == nullptr)
		{
			continue;
		}
		// A client's display entity holds the received activity (Dying at 0 health, UHOLUnitReplicationSubsystem), not the
		// health: its CurrentHealth is never set, so only its activity counts.
		const bool bDisplayEntity = EntityManager.GetFragmentDataPtr<FHOLNetUnitDisplayFragment>(Entity) != nullptr;
		if (!LeavesCorpse(*Type, State->Activity, bDisplayEntity ? 1.f : State->CurrentHealth))
		{
			continue;
		}

		const FHOLUnitAnimationStateFragment* AnimationState = EntityManager.GetFragmentDataPtr<FHOLUnitAnimationStateFragment>(Entity);
		const FMassRepresentationFragment* Representation = EntityManager.GetFragmentDataPtr<FMassRepresentationFragment>(Entity);
		const bool bFalling = AnimationState && AnimationState->bFalling && AnimationState->DrawnFrame != 0 && Representation;

		// The fall as Choose plays it for Dying (its play rate, its prop: the Peasant's knife).
		FHOLUnitAnimationInput Input;
		Input.Activity = EHOLUnitActivity::Dying;
		const FHOLUnitAnimationChoice Choice = HOLUnitAnimation::Choose(*Type, Input);

		FHOLCorpseSeed& Seed = Out.AddDefaulted_GetRef();
		Seed.TypeName = Type->TypeName;
		FHOLCorpseFragment& Corpse = Seed.Corpse;
		// As it was last drawn (its fall's yaw and its mesh's scale), else (never drawn falling: off screen) its place at its
		// mesh's scale, as UHOLInterpolatedInstancesProcessor draws it.
		const FTransform& Place = Transform->GetTransform();
		Corpse.Base = bFalling ? Representation->PrevTransform
			: FTransform(Place.GetRotation(), Place.GetLocation(), Place.GetScale3D() * Type->MeshScale);
		Corpse.LaidAt = Now;
		Corpse.Sequence = Type->FallSequence;
		Corpse.PlayRate = Choice.PlayRate;
		Corpse.Length = Type->SequenceLengths.IsValidIndex(Corpse.Sequence) ? Type->SequenceLengths[Corpse.Sequence] : 0.f;
		Corpse.StartPosition = bFalling
			? GetResumePosition(0.f, Now - AnimationState->FallStartSeconds, Corpse.PlayRate, Corpse.Length)
			: FMath::Min(Corpse.Length, HOLCombat::DyingSteps * StepSeconds * Corpse.PlayRate);
		Corpse.OwnerPlayer = State->OwnerPlayer;
		Corpse.Prop = bFalling ? AnimationState->Prop : Choice.Prop;
		Corpse.TypeName = Type->TypeName;
	}
}

bool HOLCorpse::TakeNearest(FMassEntityManager& EntityManager, const FVector& Where, const uint8 OwnerPlayer, const float RadiusCm)
{
	// Ground distance (X, Y) to the body's place as laid (its Base); the nearest body of the owner within the radius goes.
	FMassEntityQuery Query(EntityManager.AsShared());
	Query.AddTagRequirement<FHOLCorpseTag>(EMassFragmentPresence::All);
	Query.AddRequirement<FHOLCorpseFragment>(EMassFragmentAccess::ReadOnly);
	FMassEntityHandle Nearest;
	double NearestSquared = static_cast<double>(RadiusCm) * RadiusCm;
	FMassExecutionContext ExecutionContext(EntityManager);
	Query.ForEachEntityChunk(ExecutionContext, [&](FMassExecutionContext& Chunk)
	{
		const TConstArrayView<FHOLCorpseFragment> Bodies = Chunk.GetFragmentView<FHOLCorpseFragment>();
		for (int32 Index = 0; Index < Bodies.Num(); ++Index)
		{
			if (Bodies[Index].OwnerPlayer != OwnerPlayer)
			{
				continue;
			}
			const double Squared = FVector::DistSquaredXY(Bodies[Index].Base.GetLocation(), Where);
			if (Squared <= NearestSquared)
			{
				NearestSquared = Squared;
				Nearest = Chunk.GetEntity(Index);
			}
		}
	});
	if (!Nearest.IsSet())
	{
		return false;
	}
	EntityManager.DestroyEntity(Nearest);
	return true;
}

void HOLCorpse::CollectBurst(FMassEntityManager& EntityManager, UHOLUnitSubsystem& Units, const TConstArrayView<FMassEntityHandle> Entities, const double Now,
	TArray<FHOLCorpseSeed>& InOut)
{
	const FName AbominationName(TEXT("Abomination"));
	const FName PieceName(TEXT("Spearman"));
	for (const FMassEntityHandle Entity : Entities)
	{
		if (!EntityManager.IsEntityValid(Entity))
		{
			continue;
		}
		const FHOLUnitTypeConstants* Type = EntityManager.GetConstSharedFragmentDataPtr<FHOLUnitTypeConstants>(Entity);
		const FHOLUnitStateFragment* State = EntityManager.GetFragmentDataPtr<FHOLUnitStateFragment>(Entity);
		const FTransformFragment* Transform = EntityManager.GetFragmentDataPtr<FTransformFragment>(Entity);
		if (Type == nullptr || State == nullptr || Transform == nullptr || Type->TypeName != AbominationName)
		{
			continue;
		}
		// As CollectSeeds: a client's display entity holds the received activity only; a simulated unit also dies at 0 health.
		const bool bDisplayEntity = EntityManager.GetFragmentDataPtr<FHOLNetUnitDisplayFragment>(Entity) != nullptr;
		if (State->Activity != EHOLUnitActivity::Dying && (bDisplayEntity || State->CurrentHealth > 0))
		{
			continue;
		}

		const uint8 Owner = State->OwnerPlayer;
		int32 OnMap = CountBodiesOf(EntityManager, Owner);
		for (const FHOLCorpseSeed& Laid : InOut)
		{
			OnMap += Laid.Corpse.OwnerPlayer == Owner ? 1 : 0;
		}
		const int32 Count = UHOLSpecializationSubsystem::AbominationCorpsesOf(Units.GetWorld(), AbominationBurst, OnMap);
		const FMassEntityTemplate* PieceTemplate = Count > 0
			? Units.FindTemplate(PieceName, EHOLUnitTemplateKind::Simulation, HOLFactionRules::GetSlotFactionKey(Units.GetWorld(), Owner)) : nullptr;
		const FHOLUnitTypeConstants* Piece = nullptr;
		if (PieceTemplate)
		{
			for (const FConstSharedStruct& Shared : PieceTemplate->GetSharedFragmentValues().GetConstSharedFragments())
			{
				if (Shared.GetScriptStruct() == FHOLUnitTypeConstants::StaticStruct())
				{
					Piece = &Shared.Get<const FHOLUnitTypeConstants>();
				}
			}
		}
		if (Piece == nullptr || Piece->FallSequence == INDEX_NONE)
		{
			continue;
		}

		FHOLUnitAnimationInput Input;
		Input.Activity = EHOLUnitActivity::Dying;
		const FHOLUnitAnimationChoice Choice = HOLUnitAnimation::Choose(*Piece, Input);
		const FVector Centre = Transform->GetTransform().GetLocation();
		for (int32 Index = 0; Index < Count; ++Index)
		{
			const double Angle = 2.0 * UE_DOUBLE_PI * Index / Count;
			FHOLCorpseSeed& Seed = InOut.AddDefaulted_GetRef();
			Seed.TypeName = Piece->TypeName;
			FHOLCorpseFragment& Corpse = Seed.Corpse;
			Corpse.Base = FTransform(FQuat(FVector::UpVector, static_cast<float>(Angle)), Centre + FVector(FMath::Cos(Angle), FMath::Sin(Angle), 0.) * BurstRadiusCm,
				FVector::OneVector * Piece->MeshScale);
			Corpse.LaidAt = Now;
			Corpse.Sequence = Piece->FallSequence;
			Corpse.PlayRate = Choice.PlayRate;
			Corpse.Length = Piece->SequenceLengths.IsValidIndex(Corpse.Sequence) ? Piece->SequenceLengths[Corpse.Sequence] : 0.f;
			// Lying at once: its fall is over.
			Corpse.StartPosition = Corpse.Length;
			Corpse.OwnerPlayer = Owner;
			Corpse.Prop = Choice.Prop;
			Corpse.TypeName = Piece->TypeName;
		}
	}
}

int32 HOLCorpse::CountBodiesOf(FMassEntityManager& EntityManager, const uint8 OwnerPlayer)
{
	FMassEntityQuery Query(EntityManager.AsShared());
	Query.AddTagRequirement<FHOLCorpseTag>(EMassFragmentPresence::All);
	Query.AddRequirement<FHOLCorpseFragment>(EMassFragmentAccess::ReadOnly);
	int32 Count = 0;
	FMassExecutionContext ExecutionContext(EntityManager);
	Query.ForEachEntityChunk(ExecutionContext, [&](FMassExecutionContext& Chunk)
	{
		for (const FHOLCorpseFragment& Body : Chunk.GetFragmentView<FHOLCorpseFragment>())
		{
			Count += Body.OwnerPlayer == OwnerPlayer ? 1 : 0;
		}
	});
	return Count;
}

void HOLCorpse::Lay(FMassEntityManager& EntityManager, UHOLUnitSubsystem& Units, const TConstArrayView<FHOLCorpseSeed> Seeds,
	TArray<FMassEntityHandle>* OutBodies)
{
	// L13: grouped by body template, which is the type's for its owner's faction (a faction whose row builds other constants has its
	// own, "Spearman@Legions"; a faction that only renames or reprices shares the type's own).
	struct FGroup
	{
		FName TypeName;
		FName FactionKey;
		TArray<int32> Value;
	};
	TMap<FName, FGroup> SeedsByTemplate;
	for (int32 Index = 0; Index < Seeds.Num(); ++Index)
	{
		const FName FactionKey = HOLFactionRules::GetSlotFactionKey(Units.GetWorld(), Seeds[Index].Corpse.OwnerPlayer);
		FGroup& Group = SeedsByTemplate.FindOrAdd(Units.GetTemplateKey(Seeds[Index].TypeName, FactionKey));
		Group.TypeName = Seeds[Index].TypeName;
		Group.FactionKey = FactionKey;
		Group.Value.Add(Index);
	}
	for (const TPair<FName, FGroup>& Entry : SeedsByTemplate)
	{
		const FGroup& TypeSeeds = Entry.Value;
		const FMassEntityTemplate* Template = Units.FindTemplate(TypeSeeds.TypeName, EHOLUnitTemplateKind::Corpse, TypeSeeds.FactionKey);
		if (Template == nullptr)
		{
			continue;
		}

		TArray<FMassEntityHandle> Created;
		{
			// Values the traits pose at build time, as the Mass spawner does; the observers run when the creation context dies.
			TSharedRef<FMassEntityManager::FEntityCreationContext> CreationContext =
				EntityManager.BatchCreateEntities(Template->GetArchetype(), Template->GetSharedFragmentValues(), TypeSeeds.Value.Num(), Created);
			TArray<FMassArchetypeEntityCollection> Collections;
			UE::Mass::Utils::CreateEntityCollections(EntityManager, Created, FMassArchetypeEntityCollection::NoDuplicates, Collections);
			EntityManager.BatchSetEntityFragmentValues(Collections, Template->GetInitialFragmentValues());
		}

		for (int32 Index = 0; Index < Created.Num(); ++Index)
		{
			const FHOLCorpseSeed& Seed = Seeds[TypeSeeds.Value[Index]];
			const FMassEntityHandle Entity = Created[Index];
			if (OutBodies)
			{
				OutBodies->Add(Entity);
			}
			FHOLCorpseFragment& Body = EntityManager.GetFragmentDataChecked<FHOLCorpseFragment>(Entity);
			Body = Seed.Corpse;
			// D937: a Blood Altar of its seat near it lengthens the hold (script rule, UHOLSpecializationSubsystem::CorpseHoldExtraOf).
			Body.HoldExtraSeconds = UHOLSpecializationSubsystem::CorpseHoldExtraOf(Units.GetWorld(), Seed.Corpse.OwnerPlayer,
				FVector2D(Seed.Corpse.Base.GetLocation().X, Seed.Corpse.Base.GetLocation().Y));
			EntityManager.GetFragmentDataChecked<FTransformFragment>(Entity).SetTransform(Seed.Corpse.Base);
			// Its first frame drawn where it lies: no motion vector from the origin.
			if (FMassRepresentationFragment* Representation = EntityManager.GetFragmentDataPtr<FMassRepresentationFragment>(Entity))
			{
				Representation->PrevTransform = Seed.Corpse.Base;
			}
			// AR6-c: the death's sound, once per body laid (the simulation in solo / host, the reception on a client; never on a dedicated server).
			UHOLCombatSoundSubsystem::Raise(Units.GetWorld(), TypeSeeds.TypeName, TypeSeeds.FactionKey, UHOLCombatSoundSubsystem::DeathSlot, Seed.Corpse.Base.GetLocation());
		}
	}
}
