// Copyright Epic Games, Inc. All Rights Reserved.

#pragma once

#include "CoreMinimal.h"
#include "MassEntityQuery.h"
#include "MassEntityTypes.h"
#include "MassProcessor.h"
#include "HOLCrusadePreacherProcessor.generated.h"

/**
 * Marks the entity that is the Templar Crusade Preacher (D135). The unit's definition adds it (the Preacher unit itself is not in the data yet:
 * until then a test or a console tool adds it); the processor below reads nothing else of the Preacher.
 */
USTRUCT()
struct HEROESOFLIBERTY_API FHOLCrusadePreacherTag : public FMassTag
{
	GENERATED_BODY()
};

/**
 * The Preacher's march (SAURON-0932c, D135, GDD 13.7), on the server and in solo: each fixed step, every entity that carries
 * FHOLCrusadePreacherTag tells the world's UHOLCrusadeSubsystem that its owner's Preacher marched DeltaSeconds, alive or not
 * (UHOLCrusadeSubsystem::TickPreacher counts only the living). A MEASURE, not a rule: the number of pilgrims it makes is computed by the script
 * (ComposeCall). C++ because it runs per entity per step (D839: Mass processor).
 */
UCLASS()
class HEROESOFLIBERTY_API UHOLCrusadePreacherProcessor : public UMassProcessor
{
	GENERATED_BODY()

public:
	UHOLCrusadePreacherProcessor();

protected:
	virtual void ConfigureQueries(const TSharedRef<FMassEntityManager>& EntityManager) override;
	virtual void Execute(FMassEntityManager& EntityManager, FMassExecutionContext& Context) override;

private:
	FMassEntityQuery EntityQuery;
};
