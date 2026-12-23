// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Subsystems/WorldSubsystem.h"
#include "HOLReinforcementColumnSubsystem.generated.h"

/**
 * What the Dawn's Reinforcements look like while they are on their way (D689, D391, FARAMIR-0953a): a column of light at the place the squad
 * will stand, for EVERY slot to see (the enemy's too), from the call until the squad arrives. Reads UHOLHeroSubsystem::GetReinforcementColumns
 * (the calls waiting to arrive) each frame and draws a pulsing gold debug cylinder. The list of calls lives on the simulation side and is not
 * replicated, so a pure client (NM_Client) reads the slot's replicated mirror instead (AHOLGameState::PowerCooldownEndMs indices 8-10, written by
 * HOLDawnReinforcements::NoteCall, FARAMIR-1036). Debug drawing: a placeholder until
 * the art of the column exists (Placeholders.txt). Nothing is drawn unless a call is pending, and calls only start behind hol.Dawn.Reinforcements.
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLReinforcementColumnSubsystem : public UTickableWorldSubsystem
{
	GENERATED_BODY()

public:
	virtual bool ShouldCreateSubsystem(UObject* Outer) const override;
	virtual void Tick(float DeltaTime) override;
	virtual TStatId GetStatId() const override;

	/** Columns drawn since the world began (tests, logs). */
	int64 GetDrawnCount() const { return Drawn; }

	/** Columns drawn by the last tick. */
	int32 GetLastTickColumns() const { return LastTickColumns; }

protected:
	virtual bool DoesSupportWorldType(const EWorldType::Type WorldType) const override;

private:
	int64 Drawn = 0;
	int32 LastTickColumns = 0;
	/** The count of the last "ReinforcementColumn: N column(s) drawn" journal line (-1 = none yet), so the line is written once per change. */
	int32 LastLoggedColumns = -1;
};
