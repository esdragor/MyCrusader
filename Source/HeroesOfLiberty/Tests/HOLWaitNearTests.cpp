// Copyright Epic Games, Inc. All Rights Reserved.

#include "Dev/HOLTestHooks.h"
#include "Dev/HOLTestSequence.h"
#include "Misc/AutomationTest.h"

#if WITH_DEV_AUTOMATION_TESTS

// waitnear <X> <Y> <Radius>: a scenario step that waits for a living unit within Radius (cm) of the point (X, Y), as waitunits waits for a
// count (Orders, wall_fine_block: the scenario waits for the worker to reach the wall before it goes on). Without the verb, the step is a plain
// console command that the engine ignores, and the run goes straight on to the next step: this test runs a short scenario through the real
// runner (HOLTestSequence::Run, as hol.Scenario does) in a world without any unit, where the verb must keep the run from going on.
namespace HOLWaitNearTestsPrivate
{
	/** A run that never reached its first note within this many frames is a failure, not a hang. */
	constexpr int32 WaitNearMaxFrames = 600;
	/** Frames the run gets, once at the step, to go on if it were going to (the verb must hold it). */
	constexpr int32 WaitNearHoldFrames = 60;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FHOLWaitNearHoldsWithoutUnitTest, "HeroesOfLiberty.Dev.Scenario.WaitNearHoldsWithoutUnit",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::EngineFilter)
bool FHOLWaitNearHoldsWithoutUnitTest::RunTest(const FString& Parameters)
{
	HOLTestHooks::GetScenarioDisplay() = HOLTestHooks::FScenarioDisplay();
	HOLTestSequence::FRunOptions Options;
	Options.bQuitOnTimeout = false;
	TArray<FString> Steps = { TEXT("note Before"), TEXT("waitnear 0 0 100"), TEXT("note After"), TEXT("waitkey") };
	HOLTestSequence::Run(TEXT("WaitNearTest"), MoveTemp(Steps), MoveTemp(Options));

	const TSharedRef<int32> Frames = MakeShared<int32>(0);
	const TSharedRef<int32> FramesAtStep = MakeShared<int32>(-1);
	ADD_LATENT_AUTOMATION_COMMAND(FFunctionLatentCommand([this, Frames, FramesAtStep]()
	{
		const HOLTestHooks::FScenarioDisplay& Display = HOLTestHooks::GetScenarioDisplay();
		const bool bAtStep = Display.Notes.Contains(TEXT("Before"));
		const bool bPastStep = Display.Notes.Contains(TEXT("After"));
			// Instrumentation (cause first): WaitingForKey on the first frame (stale from before the run?) and when it is set.
			if (*Frames == 0 || !Display.WaitingForKey.IsEmpty())
			{
				UE_LOG(LogTemp, Warning, TEXT("WaitNearDiag frame=%d atStep=%d pastStep=%d waitingForKey=\"%s\" notes=%d"), *Frames, bAtStep ? 1 : 0, bPastStep ? 1 : 0, *Display.WaitingForKey, Display.Notes.Num());
			}
		if (bAtStep && *FramesAtStep < 0)
		{
			*FramesAtStep = *Frames;
		}
		++*Frames;
		const bool bHeldLongEnough = *FramesAtStep >= 0 && *Frames - *FramesAtStep >= HOLWaitNearTestsPrivate::WaitNearHoldFrames;
		if (!bPastStep && !bHeldLongEnough && *Frames < HOLWaitNearTestsPrivate::WaitNearMaxFrames)
		{
			return false;
		}
		TestTrue(TEXT("the run reached the waitnear step"), bAtStep);
		TestFalse(TEXT("waitnear held the run: no unit near (0, 0), the step after it did not run"), bPastStep);
		TestTrue(TEXT("no waitkey is waiting: the run is still at waitnear"), Display.WaitingForKey.IsEmpty());
		// The run is at its waitnear, which times out after the step timeout: the error would land in the next test of the
		// session (Map.Steppe, 2607/2608 at 11:14). A run of the same Owner stops the one still going: end it with a short one.
		HOLTestSequence::FRunOptions EndOptions;
		EndOptions.bQuitOnTimeout = false;
		TArray<FString> EndSteps = { TEXT("note End") };
		HOLTestSequence::Run(TEXT("WaitNearTest"), MoveTemp(EndSteps), MoveTemp(EndOptions));
		return true;
	}));
	return true;
}

#endif
