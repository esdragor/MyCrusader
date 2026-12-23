// Copyright Epic Games, Inc. All Rights Reserved.

#include "Presentation/HOLReinforcementColumnSubsystem.h"

#include "DrawDebugHelpers.h"
#include "Engine/World.h"
#include "HeroesOfLibertyLog.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchConfig.h"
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
	// One column: the ground under the call (a trace down from above; 0 when nothing is hit: flat test maps), then a pulsing gold cylinder.
	const auto DrawColumn = [this, World](const int32 CenterXCm, const int32 CenterYCm, const int32 PulseClockMs)
	{
		const FVector Top(static_cast<double>(CenterXCm), static_cast<double>(CenterYCm), 20000.);
		FHitResult Hit;
		double GroundZ = 0.;
		if (World->LineTraceSingleByChannel(Hit, Top, Top - FVector(0., 0., 40000.), ECC_Visibility))
		{
			GroundZ = Hit.ImpactPoint.Z;
		}
#if ENABLE_DRAW_DEBUG
		// A slow pulse on the zone clock (about 1.3 s a beat) so the column reads as a call, not as scenery.
		const float Pulse = 0.5f + 0.5f * FMath::Sin(static_cast<float>(PulseClockMs) * 0.005f);
		const float Radius = ColumnRadius * FMath::Lerp(MinRadiusShare, 1.f, Pulse);
		DrawDebugCylinder(World, FVector(Top.X, Top.Y, GroundZ), FVector(Top.X, Top.Y, GroundZ + ColumnHeight), Radius, 16, ColumnColour, false, -1.f, SDPG_World, 8.f);
#endif
		++LastTickColumns;
		++Drawn;
	};
	for (const UHOLHeroSubsystem::FHOLReinforcementCall& Call : Heroes->GetReinforcementColumns())
	{
		DrawColumn(Call.CenterXCm, Call.CenterYCm, Heroes->GetZoneNowMs());
	}
	// A pure client has no call list (the simulation side is not replicated): it reads the slot's replicated mirror instead (FARAMIR-1036, L24). The script writes it
	// at each accepted call (HOLDawnReinforcements::NoteCall: index 8 = arrival in match ms, 9 and 10 = centre X and Y in cm; the column stands until the arrival).
	// Solo and host keep the list above (the mirror would draw the same column twice).
	if (World->GetNetMode() == NM_Client)
	{
		const AHOLGameState* State = World->GetGameState<AHOLGameState>();
		constexpr int32 ArriveIndex = 8;   // HOLDawnReinforcements::MirrorArriveIndex.
		constexpr int32 CentreXIndex = 9;  // HOLDawnReinforcements::MirrorCentreXIndex.
		constexpr int32 CentreYIndex = 10; // HOLDawnReinforcements::MirrorCentreYIndex.
		const int32 NowMs = FMath::FloorToInt(World->GetTimeSeconds() * 1000.0);
		for (int32 Slot = 0; State && Slot < FHOLMatchConfig::MaxSlots; ++Slot)
		{
			if (State->GetPowerCooldownEndMs(Slot, ArriveIndex) > NowMs)
			{
				DrawColumn(State->GetPowerCooldownEndMs(Slot, CentreXIndex), State->GetPowerCooldownEndMs(Slot, CentreYIndex), NowMs);
			}
		}
	}
	// One journal line per change of the column count (not per frame), so a net test can see that a pure client draws the call (SAURON-0225, prio:58).
	if (LastTickColumns != LastLoggedColumns)
	{
		LastLoggedColumns = LastTickColumns;
		UE_LOG(LogHOLPresentation, Display, TEXT("ReinforcementColumn: %d column(s) drawn net mode %d"), LastTickColumns, static_cast<int32>(World->GetNetMode()));
	}
}
