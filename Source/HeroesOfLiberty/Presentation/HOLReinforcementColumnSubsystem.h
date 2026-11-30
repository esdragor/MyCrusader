// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "Subsystems/WorldSubsystem.h"
#include "HOLReinforcementColumnSubsystem.generated.h"

/**
 * What the Dawn's Reinforcements look like while they are on their way (D689, D391, FARAMIR-0953a): a column of light at the place the squad
 * will stand, for EVERY slot to see (the enemy's too), from the call until the squad arrives. Reads UHOLHeroSubsystem::GetReinforcementColumns
 * (the calls waiting to arrive) each frame and draws a pulsing gold debug cylinder. Solo and host only for now: the list of
 * calls lives on the simulation side and is not replicated (a client's list is empty, so it draws nothing). Debug drawing: a placeholder until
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
};
