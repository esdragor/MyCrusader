// Copyright Epic Games, Inc. All Rights Reserved.

#include "Presentation/HOLReinforcementColumnSubsystem.h"

#include "DrawDebugHelpers.h"
#include "Engine/World.h"
#include "Simulation/HOLHeroSubsystem.h"

namespace UE::HeroesOfLiberty::ReinforcementColumn
{
	/** The column's gold (the Dawn's light), its height and its radius (cm). */
	const FColor ColumnColour(255, 225, 120);
	constexpr float ColumnHeight = 2400.f;
	constexpr float ColumnRadius = 180.f;
	/** The pulse swings the radius between this share of the full radius and the full radius. */
	constexpr float MinRadiusShare = 0.6f;
}

bool UHOLReinforcementColumnSubsystem::ShouldCreateSubsystem(UObject* Outer) const
{
	if (!Super::ShouldCreateSubsystem(Outer))
	{
		return false;
	}
	const UWorld* World = Cast<UWorld>(Outer);
	return World && World->GetNetMode() != NM_DedicatedServer && !IsRunningDedicatedServer();
}

bool UHOLReinforcementColumnSubsystem::DoesSupportWorldType(const EWorldType::Type WorldType) const
{
	return WorldType == EWorldType::Game || WorldType == EWorldType::PIE;
}

TStatId UHOLReinforcementColumnSubsystem::GetStatId() const
{
	RETURN_QUICK_DECLARE_CYCLE_STAT(UHOLReinforcementColumnSubsystem, STATGROUP_Tickables);
}

void UHOLReinforcementColumnSubsystem::Tick(const float DeltaTime)
{
	Super::Tick(DeltaTime);
	LastTickColumns = 0;
	UWorld* World = GetWorld();
	const UHOLHeroSubsystem* Heroes = World ? World->GetSubsystem<UHOLHeroSubsystem>() : nullptr;
	if (!Heroes)
	{
		return;
	}
	using namespace UE::HeroesOfLiberty::ReinforcementColumn;
	for (const UHOLHeroSubsystem::FHOLReinforcementCall& Call : Heroes->GetReinforcementColumns())
	{
		// The ground under the call (a trace down from above; 0 when nothing is hit: flat test maps).
		const FVector Top(static_cast<double>(Call.CenterXCm), static_cast<double>(Call.CenterYCm), 20000.);
		FHitResult Hit;
		double GroundZ = 0.;
		if (World->LineTraceSingleByChannel(Hit, Top, Top - FVector(0., 0., 40000.), ECC_Visibility))
		{
			GroundZ = Hit.ImpactPoint.Z;
		}
#if ENABLE_DRAW_DEBUG
		// A slow pulse on the zone clock (about 1.3 s a beat) so the column reads as a call, not as scenery.
		const float Pulse = 0.5f + 0.5f * FMath::Sin(static_cast<float>(Heroes->GetZoneNowMs()) * 0.005f);
		const float Radius = ColumnRadius * FMath::Lerp(MinRadiusShare, 1.f, Pulse);
		DrawDebugCylinder(World, FVector(Top.X, Top.Y, GroundZ), FVector(Top.X, Top.Y, GroundZ + ColumnHeight), Radius, 16, ColumnColour, false, -1.f, SDPG_World, 8.f);
#endif
		++LastTickColumns;
		++Drawn;
	}
}
