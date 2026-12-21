// Copyright Epic Games, Inc. All Rights Reserved.

#include "Dev/HOLTestSequence.h"

#include "Dev/HOLTestHooks.h"

#include "Containers/Ticker.h"
#include "Engine/Engine.h"
#include "Engine/GameViewportClient.h"
#include "Engine/World.h"
#include "GameFramework/GameStateBase.h"
#include "GameFramework/PlayerState.h"
#include "HAL/FileManager.h"
#include "HAL/IConsoleManager.h"
#include "HeroesOfLibertyLog.h"
#include "Misc/App.h"
#include "Misc/CoreDelegates.h"
#include "Misc/FileHelper.h"
#include "Misc/OutputDevice.h"
#include "Misc/OutputDeviceRedirector.h"
#include "Misc/Paths.h"
#include "Net/HOLUnitReceptionSubsystem.h"
#include "Player/HOLPlayerController.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "UnrealClient.h"
#if WITH_EDITOR
#include "ShaderCompiler.h"
#endif

/**
 * Runs a file of steps one after the other, each as soon as the one before is done, for the scripted checks
 * (Tools/Tests/quick_check.ps1): no fixed delays, a step waits for what it needs and the run stops at the first one
 * that never comes.
 *   hol.Test.Run <File>
 * One step per line (empty lines and lines starting with # are skipped):
 *   frames <N>           lets N frames go by (layout of a screen just opened)
 *   wait <Seconds>       lets time go by (a key held, a camera moving)
 *   waitlog <Text>       waits for a log line holding Text, written since the last command (Text ending with "$": the line must END with it)
 *   waitmap <Name>       waits for a game world whose map name holds Name to have begun play
 *   waitplayers <N>      waits for the game world to know N players (a client waits for the others to join)
 *   waitunits <N>        waits for N units at least: simulated (solo, server) or displayed (client, D271)
 *   waitnear <X> <Y> <R> [<UnitId>] waits for a living unit (only unit #UnitId when given: owner-blind otherwise) within R cm of the
 *                        point (X, Y), on the ground plane: simulated units only (solo, server); a scenario waits for a worker to
 *                        reach its place before it looks (wall_fine_block)
 *   waitidle <N>         waits for the local player to have N idle workers at least, as the HUD counts them (J5b, D307)
 *   waitshaders [Seconds] waits for the shader compiler to have no job left (default 60 s; then goes on with a warning): a capture
 *                        of a thing drawn for the first time is not grey ("Shaders en préparation"); editor builds only
 *   waitui               waits for the interface to be still: a screen just opened or closed has finished fading
 *   capture <Name>       screenshot with the interface to Saved/Screenshots/HOL/<Name>.png, waits for the file;
 *                        logs "Test capture: <Name> (menu=X modal=Y)", the screens shown, for the script to check
 *   captureseq <Name> <Count> <Step> [Command]
 *                        a SEQUENCE of Count pictures Step game-seconds apart (Name_0 ... Name_N-1), Command (a report) run just before
 *                        each: written out as seqclock, then waitclock <t> / Command / capture Name_<i> (ExpandSequences). For a
 *                        moving thing: a shrinking circle is proved by several pictures, not by one. The clock is the game's
 *                        (fixed step: the simulation's), logged as "Test capture: Name_i (...) clock T s".
 *   seqclock             starts the clock of a capture sequence (written by captureseq)
 *   waitclock <Seconds>  waits for the game's clock to be Seconds past seqclock (written by captureseq)
 *   quiet <command>      runs a console command without moving the log mark (a waitlog after it still sees the earlier lines)
 *   mark <Text>          writes "Test mark: Text" to the log (sections for the script that reads it)
 *   notereset <Text>     as note, after emptying the panel's notes (a compare scenario shows one option's note at a time)
 *   note <Text>          adds Text to the scenario's panel (HOLTestHooks::GetScenarioDisplay) and logs
 *                        "Scenario note: Text" (what a scenario asks to try)
 *   panel hide|show      hides the scenario's panel (top centre, over the game's own windows) / shows it again
 *   waitkey [Text]       waits for the user to press the continue key (Enter, in game), Text (else « Entrée : étape
 *                        suivante ») shown on the panel in its own colour meanwhile; no timeout. Logs "Scenario waits
 *                        for the key: Text", then "Scenario key: go on (key|auto)". Goes on by itself after
 *                        AutoContinueSeconds in a scripted check (hol.Test.Run), with -unattended, under automation or
 *                        with hol.Scenario.AutoContinue 1 (dry runs of a scenario)
 *   signal <File>        writes the file (absolute path): another game on the machine waiting for it goes on
 *   waitfile <File> [S]  waits for the file to exist: two clients wait for each other (each one's last report done
 *                        before either quits, quick_check's net part); S: its own timeout in seconds, instead of 60
 *                        (the dedicated server waits for a client's step of the end, J7b.4)
 *   quit                 the scenario's real end: when nobody is at the keys (as waitkey goes on by itself: play.ps1 -Hidden's
 *                        -unattended, a scripted check, auto-continue) logs "Scenario quit: the game closes" and closes the game
 *                        (HOLTestHooks::OnScenarioQuit instead, in the automation tests), the steps after it never run; with
 *                        the user at the keys, logs "Scenario quit: ignored, the user plays on" and the game stays open
 *   console <Command>    types Command into the game's console (the local player's, as a player would): the player
 *                        controller's own commands (the engine's pause) run too, unlike a plain step
 *   anything else        runs as a console command, in the current game world
 * A wait that lasts more than 60 seconds ends the run with an error and quits (a scenario's run: the error is shown on
 * the screen too and the game stays open, HOLTestSequence.h).
 */
TFunction<bool()>& HOLTestHooks::IsInterfaceBusy()
{
	static TFunction<bool()> Probe;
	return Probe;
}

TFunction<FString()>& HOLTestHooks::DescribeInterface()
{
	static TFunction<FString()> Probe;
	return Probe;
}

TFunction<void()>& HOLTestHooks::OnScenarioQuit()
{
	static TFunction<void()> Hook;
	return Hook;
}

HOLTestHooks::FScenarioDisplay& HOLTestHooks::GetScenarioDisplay()
{
	static FScenarioDisplay Display;
	return Display;
}

TFunction<void()>& HOLTestHooks::OnScenarioChanged()
{
	static TFunction<void()> Hook;
	return Hook;
}

void HOLTestHooks::NotifyScenarioChanged(const FString& Fallback, const FColor& FallbackColor)
{
	// No interface (dedicated server): the old debug line, for whoever looks at that screen.
	constexpr float FallbackSeconds = 30.f;
	if (const TFunction<void()>& Hook = OnScenarioChanged())
	{
		Hook();
	}
	else if (GEngine && !Fallback.IsEmpty())
	{
		GEngine->AddOnScreenDebugMessage(-1, FallbackSeconds, FallbackColor, Fallback);
	}
}

namespace UE::HeroesOfLiberty::Dev
{
	constexpr double StepTimeoutSeconds = 60.0;
	/** Frames before waitui looks: a screen opened by a command is pushed on the next frame, its fade starts after. */
	constexpr int32 WaitUIMinFrames = 3;
	/** A waitkey that nobody will answer (scripted check, unattended, auto-continue) goes on after this. */
	constexpr double AutoContinueSeconds = 1.0;
	const TCHAR* const DefaultWaitKeyText = TEXT("Entrée : étape suivante");
	/** D827: added to a compare scenario's waitkey text when an option before it exists (Backspace runs it again). */
	const TCHAR* const BackKeyWaitText = TEXT(" · Backspace : option précédente");
	/**
	 * On a fixed time step (quick_check's -UseFixedTimeStep -FPS=n, Docs/Archive/TestSpeedInProgress.md), a frame's game time while the
	 * sequence gives commands, takes captures or counts frames: as short as a frame in real time off screen (~200 a
	 * second), so that the commands follow each other as they do in real time; the -FPS step only while it waits for the game.
	 */
	constexpr double CommandFrameSeconds = 0.005;

	/** The steps that wait for the game to move on (a walk, a fight, a death): the frames go by at the -FPS step. */
	bool IsGameWait(const FString& Step)
	{
		FString Verb = Step;
		Step.Split(TEXT(" "), &Verb, nullptr);
		return Verb == TEXT("wait") || Verb == TEXT("waitclock") || Verb == TEXT("waitlog") || Verb == TEXT("waitunits") || Verb == TEXT("waitnear") || Verb == TEXT("waitidle")
			|| Verb == TEXT("waitshaders") || Verb == TEXT("waitmap") || Verb == TEXT("waitplayers");
	}

	TAutoConsoleVariable<int32> CVarTestSkipWaitRendering(
		TEXT("hol.Test.SkipWaitRendering"),
		0,
		TEXT("1: on a fixed time step, the world is not drawn while the sequence waits for the game (quick_check off screen, "
			 "Docs/Archive/TestSpeedInProgress.md); it is for the commands, the frames and the captures"));
	/** Frames drawn before a capture once the world is drawn again: the temporal anti-aliasing's history filled. */
	constexpr int32 CaptureDrawnFrames = 4;

	TAutoConsoleVariable<int32> CVarScenarioAutoContinue(
		TEXT("hol.Scenario.AutoContinue"),
		0,
		TEXT("1: a scenario's waitkey steps go on by themselves after 1 s, without the continue key (dry runs off-screen)"));

	/** Keeps the log lines written during a run, from any thread. */
	class FTestLogWatcher : public FOutputDevice
	{
	public:
		virtual void Serialize(const TCHAR* Text, ELogVerbosity::Type Verbosity, const FName& Category) override
		{
			FScopeLock Lock(&Guard);
			Lines.Emplace(Text);
		}

		virtual bool CanBeUsedOnAnyThread() const override { return true; }
		virtual bool CanBeUsedOnMultipleThreads() const override { return true; }

		int32 Num() const
		{
			FScopeLock Lock(&Guard);
			return Lines.Num();
		}

		bool Contains(const FString& Text, const int32 From) const
		{
			FScopeLock Lock(&Guard);
			// A Text ending with "$" must end the line: "HUD selection name: Lancier$" does not accept "...Lancier squelette".
			const bool bAtLineEnd = Text.EndsWith(TEXT("$"));
			const FString Wanted = bAtLineEnd ? Text.LeftChop(1) : Text;
			for (int32 Index = From; Index < Lines.Num(); ++Index)
			{
				if (bAtLineEnd ? Lines[Index].TrimEnd().EndsWith(Wanted) : Lines[Index].Contains(Wanted))
				{
					return true;
				}
			}
			return false;
		}

	private:
		mutable FCriticalSection Guard;
		TArray<FString> Lines;
	};

	class FTestSequence
	{
	public:
		~FTestSequence()
		{
			// Destroyed with Sequences, at the module's static destruction: a run still going was stopped before the
			// engine exits (StopSequences); past that point GLog and the core ticker may be gone, they are left alone.
			if (bRunning && !IsEngineExitRequested())
			{
				Finish(/*bQuit*/ false);
			}
		}

		/**
		 * Stops a run still going, its last step not done (the game closed while a scenario was being set up). Tested on
		 * bRunning, not Ticker: the engine empties the core ticker before OnEnginePreExit, the handle has expired by then.
		 */
		void Stop()
		{
			if (bRunning)
			{
				UE_LOG(LogHOLTest, Display, TEXT("Test sequence: the game exits, the run is stopped at step %d"), Next + 1);
				Finish(/*bQuit*/ false);
			}
		}

		void Start(TArray<FString>&& InSteps, HOLTestSequence::FRunOptions&& InOptions = {})
		{
			if (Ticker.IsValid())
			{
				UE_LOG(LogHOLTest, Warning, TEXT("Test sequence: the run still going is stopped at step %d"), Next + 1);
				Finish(/*bQuit*/ false);
			}
			Options = MoveTemp(InOptions);
			Steps = MoveTemp(InSteps);
			HOLTestSequence::ExpandSequences(Steps);
			Next = 0;
			Watcher = MakeUnique<FTestLogWatcher>();
			GLog->AddOutputDevice(Watcher.Get());
			bRunning = true;
			RunStart = FPlatformTime::Seconds();
			RunStartGame = FApp::GetCurrentTime();
			RunStartFrame = GFrameCounter;
			WaitFrameSeconds = FApp::UseFixedTimeStep() ? FApp::GetFixedDeltaTime() : 0.0;
			BeginWait();
			UE_LOG(LogHOLTest, Display, TEXT("Test sequence: %d steps"), Steps.Num());
			Ticker = FTSTicker::GetCoreTicker().AddTicker(FTickerDelegate::CreateRaw(this, &FTestSequence::Tick));
		}

	private:
		static UWorld* GetGameWorld()
		{
			UWorld* GameWorld = nullptr;
			for (const FWorldContext& Context : GEngine->GetWorldContexts())
			{
				if (Context.World() && Context.World()->IsGameWorld())
				{
					GameWorld = Context.World();
				}
			}
			return GameWorld;
		}

		void BeginWait()
		{
			WaitStart = FPlatformTime::Seconds();
			WaitStartGame = FApp::GetCurrentTime();
			FramesWaited = 0;
			StepTimeout = StepTimeoutSeconds;
			// The next frame's game time (UEngine::UpdateTimeAndHandleMaxTickRate reads it at the head of the frame): short,
			// a wait already met (a log line written by the command before it) costs no game time.
			if (WaitFrameSeconds > 0.0)
			{
				FApp::SetFixedDeltaTime(CommandFrameSeconds);
			}
			SetWorldDrawn(true);
		}

		/** The world drawn or not (hol.Test.SkipWaitRendering); FramesDrawn counts the frames since it is drawn again. */
		void SetWorldDrawn(const bool bDrawn)
		{
			if (bWorldDrawn == bDrawn)
			{
				return;
			}
			bWorldDrawn = bDrawn;
			FramesDrawn = 0;
			if (UGameViewportClient* Viewport = GEngine ? GEngine->GameViewport : nullptr)
			{
				Viewport->bDisableWorldRendering = !bDrawn;
			}
		}

		/** True when the current step is done; ends the run on a timeout. */
		bool IsStepDone(const FString& Step)
		{
			FString Verb;
			FString Rest;
			if (!Step.Split(TEXT(" "), &Verb, &Rest))
			{
				Verb = Step;
			}
			const double Waited = FPlatformTime::Seconds() - WaitStart;
			bool bDone = true;
			if (Verb == TEXT("frames"))
			{
				bDone = ++FramesWaited > FCString::Atoi(*Rest);
			}
			else if (Verb == TEXT("wait"))
			{
				// The game's time: with a fixed time step (quick_check's -UseFixedTimeStep -FPS=n) it runs faster than the
				// clock, and what a wait lets happen (a walk, a fight) happens in the game's seconds.
				bDone = FApp::GetCurrentTime() - WaitStartGame >= FCString::Atod(*Rest);
			}
			else if (Verb == TEXT("seqclock"))
			{
				// The start of a capture sequence (captureseq): its pictures are placed on the game's clock from here.
				SeqClockStart = FApp::GetCurrentTime();
				UE_LOG(LogHOLTest, Display, TEXT("Test seqclock: started"));
			}
			else if (Verb == TEXT("waitclock"))
			{
				// Seconds of the game's clock since seqclock: on a fixed time step it runs faster than the wall clock, and the pictures
				// are where the simulation is, not where the machine is.
				bDone = FApp::GetCurrentTime() - SeqClockStart >= FCString::Atod(*Rest);
			}
			else if (Verb == TEXT("waitlog"))
			{
				bDone = Watcher->Contains(Rest, LogMark);
			}
			else if (Verb == TEXT("waitmap"))
			{
				const UWorld* World = GetGameWorld();
				bDone = World && World->HasBegunPlay() && World->GetMapName().Contains(Rest);
			}
			else if (Verb == TEXT("waitplayers"))
			{
				const UWorld* World = GetGameWorld();
				const AGameStateBase* GameState = World ? World->GetGameState() : nullptr;
				// The humans only (IA0.1 E4): an AI slot's PlayerState is there from the start.
				int32 Humans = 0;
				if (GameState)
				{
					for (const APlayerState* PlayerState : GameState->PlayerArray)
					{
						Humans += PlayerState && !PlayerState->IsABot() ? 1 : 0;
					}
				}
				bDone = GameState && Humans >= FCString::Atoi(*Rest);
			}
			else if (Verb == TEXT("waitunits"))
			{
				const UWorld* World = GetGameWorld();
				const UHOLUnitSubsystem* Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
				const UHOLUnitReceptionSubsystem* Reception = World ? World->GetSubsystem<UHOLUnitReceptionSubsystem>() : nullptr;
				const int32 NumUnits = World && World->GetNetMode() == NM_Client
					? (Reception ? Reception->GetNumDisplayed() : 0) : (Units ? Units->GetNumUnits() : 0);
				bDone = NumUnits >= FCString::Atoi(*Rest);
			}
			else if (Verb == TEXT("waitnear"))
			{
				// waitnear <X> <Y> <Radius>: a living unit (any owner) within Radius cm of (X, Y) on the ground plane. The simulation's
				// units (solo, server): a client has no simulated unit to look at, the step then holds until its timeout.
				TArray<FString> Args;
				Rest.ParseIntoArrayWS(Args);
				if (Args.Num() < 3)
				{
					UE_LOG(LogHOLTest, Error, TEXT("waitnear: needs <X> <Y> <Radius>, got \"%s\""), *Rest);
					bDone = true;
				}
				else
				{
					const FVector2D Center(FCString::Atod(*Args[0]), FCString::Atod(*Args[1]));
					const double Radius = FCString::Atod(*Args[2]);
					// Optional 4th argument: only this unit id counts (0 = any unit, the owner-blind behaviour: its first user was
					// satisfied by an enemy hero, GLORFINDEL-1802).
					const uint32 OnlyUnitId = Args.Num() >= 4 ? static_cast<uint32>(FCString::Atoi(*Args[3])) : 0u;
					const UWorld* World = GetGameWorld();
					const UHOLUnitSubsystem* Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
					bool bFound = false;
					if (Units)
					{
						Units->ForEachLivingUnitWithType([&bFound, &Center, Radius, OnlyUnitId](const uint32 UnitId, const FName TypeName, const uint8 Owner, const FVector& Location)
						{
							const double Distance = FVector2D::Distance(FVector2D(Location), Center);
							const bool bWithin = Distance <= Radius;
							// Diagnostic (3g, L29-3): which unit satisfies the radius, where it is, how far from the goal. One line per
							// unit within 1000 cm of the goal (not per frame spam: the step ends at the first unit within Radius).
							if (bWithin || Distance <= 1000.0)
							{
								UE_LOG(LogHOLTest, Log, TEXT("WaitNearUnit: unit #%u %s owner=%u pos=(%.0f, %.0f) distance=%.0f cm radius=%.0f within=%d"),
									UnitId, *TypeName.ToString(), static_cast<uint32>(Owner), Location.X, Location.Y, Distance, Radius, bWithin ? 1 : 0);
							}
							bFound = bFound || (bWithin && (OnlyUnitId == 0u || UnitId == OnlyUnitId));
						});
					}
					bDone = bFound;
				}
			}
			else if (Verb == TEXT("waitidle"))
			{
				const UWorld* World = GetGameWorld();
				const AHOLPlayerController* Controller = World ? Cast<AHOLPlayerController>(World->GetFirstPlayerController()) : nullptr;
				bDone = Controller && Controller->GetIdleWorkers().Num() >= FCString::Atoi(*Rest);
			}
			else if (Verb == TEXT("waitui"))
			{
				const TFunction<bool()>& IsBusy = HOLTestHooks::IsInterfaceBusy();
				bDone = ++FramesWaited > WaitUIMinFrames && !(IsBusy && IsBusy());
			}
			else if (Verb == TEXT("waitshaders"))
				{
					// A new thing seen for the first time is grey ("Shaders en préparation") until its shaders are compiled: waits for the
					// shader compiling manager to have no job left. The frames before it looks: a material is queued when first drawn.
					// The timeout (default 60 s, in the step's own argument) does not fail the run: it logs and goes on.
					const double ShaderTimeout = Rest.TrimStartAndEnd().IsNumeric() ? FCString::Atod(*Rest) : StepTimeoutSeconds;
					StepTimeout = ShaderTimeout + StepTimeoutSeconds;
					++FramesWaited;
#if WITH_EDITOR
					const int32 RemainingJobs = GShaderCompilingManager ? GShaderCompilingManager->GetNumRemainingJobs() : 0;
#else
					const int32 RemainingJobs = 0;
#endif
					if (FramesWaited > WaitUIMinFrames && RemainingJobs <= 0)
					{
						UE_LOG(LogHOLTest, Display, TEXT("waitshaders: done after %d frames"), FramesWaited);
						bDone = true;
					}
					else if (Waited >= ShaderTimeout)
					{
						UE_LOG(LogHOLTest, Warning, TEXT("waitshaders: timeout after %d frames (%d jobs left)"), FramesWaited, RemainingJobs);
						bDone = true;
					}
					else
					{
						bDone = false;
					}
				}
				else if (Verb == TEXT("capture") && FramesDrawn < CaptureDrawnFrames)
			{
				// The world drawn again a few frames first (it was not while the sequence waited).
				bDone = false;
			}
			else if (Verb == TEXT("capture"))
			{
				const FString Path = FPaths::Combine(FPaths::ScreenShotDir(), TEXT("HOL"), Rest + TEXT(".png"));
				if (FramesWaited++ == 0)
				{
					IFileManager::Get().Delete(*Path, /*RequireExists*/ false, /*EvenReadOnly*/ true, /*Quiet*/ true);
					FScreenshotRequest::RequestScreenshot(Path, /*bShowUI*/ true, /*bAddFilenameSuffix*/ false);
					const TFunction<FString()>& Describe = HOLTestHooks::DescribeInterface();
					UE_LOG(LogHOLTest, Display, TEXT("Test capture: %s (%s) clock %.2f s"), *Rest, Describe ? *Describe() : TEXT("no interface"),
						FApp::GetCurrentTime() - SeqClockStart);
					bDone = false;
				}
				else
				{
					bDone = IFileManager::Get().FileSize(*Path) > 0;
				}
			}
			else if (Verb == TEXT("mark"))
			{
				UE_LOG(LogHOLTest, Display, TEXT("Test mark: %s"), *Rest);
			}
			else if (Verb == TEXT("panel"))
			{
				// panel hide | panel show: the scenario's panel sits at the top centre, where the game's own windows (the duel's) are.
				HOLTestHooks::GetScenarioDisplay().bHidden = Rest.TrimStartAndEnd().Equals(TEXT("hide"), ESearchCase::IgnoreCase);
				UE_LOG(LogHOLTest, Display, TEXT("Scenario panel: %s"), HOLTestHooks::GetScenarioDisplay().bHidden ? TEXT("hidden") : TEXT("shown"));
				HOLTestHooks::NotifyScenarioChanged(Rest, FColor::Yellow);
			}
			else if (Verb == TEXT("note"))
			{
				UE_LOG(LogHOLTest, Display, TEXT("Scenario note: %s"), *Rest);
				HOLTestHooks::GetScenarioDisplay().Notes.Add(Rest);
				HOLTestHooks::NotifyScenarioChanged(Rest, FColor::Yellow);
			}
			else if (Verb == TEXT("notereset"))
				{
					// The compare scenarios show one option at a time: its note replaces those before it (fog, main).
					// Without text, notereset only forgets the notes shown so far (galadriel-tab scenarios: notereset then note).
					HOLTestHooks::FScenarioDisplay& NoteDisplay = HOLTestHooks::GetScenarioDisplay();
					NoteDisplay.Notes.Reset();
					// prio:323: with no panel hook (the main menu, a dedicated server) each note is an on-screen debug message for 30 s
					// (NotifyScenarioChanged): take the notes shown so far off the screen, or a capture keeps them (biome_lobby, 2026-12-19).
					if (!HOLTestHooks::OnScenarioChanged() && GEngine)
					{
						GEngine->ClearOnScreenDebugMessages();
					}
					const FString NoteText = Rest.TrimStartAndEnd();
					if (NoteText.IsEmpty())
					{
						UE_LOG(LogHOLTest, Display, TEXT("Scenario notes: reset"));
						HOLTestHooks::NotifyScenarioChanged(TEXT(""), FColor::Yellow);
					}
					else
					{
						UE_LOG(LogHOLTest, Display, TEXT("Scenario note: %s"), *Rest);
						NoteDisplay.Notes.Add(Rest);
						HOLTestHooks::NotifyScenarioChanged(Rest, FColor::Yellow);
					}
				}
				else if (Verb == TEXT("waitkey"))
			{
				// As long as the user wants: no timeout.
				StepTimeout = TNumericLimits<double>::Max();
				HOLTestHooks::FScenarioDisplay& Display = HOLTestHooks::GetScenarioDisplay();
				if (FramesWaited++ == 0)
				{
					bKeyPressed = false;
					bWaitingForKey = true;
						bBackPressed = false;
					Display.WaitingForKey = Rest.IsEmpty() ? FString(DefaultWaitKeyText) : Rest;
					// D827: in a compare scenario, the panel says Backspace goes back when there is an option before this one (not at the first).
					if (FindPreviousOptionStart() != INDEX_NONE)
					{
						Display.WaitingForKey += BackKeyWaitText;
					}
					// The scenario is set up once its first waitkey waits: the user plays now, not only after the last step.
					if (Display.State == HOLTestHooks::FScenarioDisplay::EState::Preparing)
					{
						Display.State = HOLTestHooks::FScenarioDisplay::EState::Ready;
					}
					UE_LOG(LogHOLTest, Display, TEXT("Scenario waits for the key: %s"), *Display.WaitingForKey);
					HOLTestHooks::NotifyScenarioChanged(Display.WaitingForKey, FColor::Cyan);
				}
				if (bBackPressed)
					{
						// Backspace in a compare scenario: the previous option runs again, from its first step (Tick moves on to it).
						bBackPressed = false;
						const int32 PreviousStart = FindPreviousOptionStart();
						if (PreviousStart != INDEX_NONE)
						{
							EndWaitForKey();
							UE_LOG(LogHOLTest, Display, TEXT("Scenario key: back to the previous option (step %d: %s)"), PreviousStart + 1,
								*Steps[PreviousStart]);
							Next = PreviousStart - 1;
							return true;
						}
					}
					const bool bAuto = ShouldAutoContinue() && Waited >= AutoContinueSeconds;
				bDone = bKeyPressed || bAuto;
				if (bDone)
				{
					EndWaitForKey();
					UE_LOG(LogHOLTest, Display, TEXT("Scenario key: go on (%s)"), bKeyPressed ? TEXT("key") : TEXT("auto"));
				}
			}
			else if (Verb == TEXT("quit"))
			{
				// The scenario's real end, for its launcher (play.ps1 -Hidden waits for the game to close, at most -TimeoutSec). The user's own
				// run keeps the game: they play on after the last step.
				if (ShouldAutoContinue())
				{
					// The run is complete: its OnDone first (a scenario logs "Scenario <Name>: ready", which check.ps1 and preflight.ps1 wait for).
					UE_LOG(LogHOLTest, Display, TEXT("Scenario quit: the game closes (step %d, nobody at the keys)"), Next + 1);
					const TFunction<void()> OnDone = MoveTemp(Options.OnDone);
					const TFunction<void()> QuitHook = HOLTestHooks::OnScenarioQuit();
					Finish(/*bQuit*/ false);
					if (OnDone)
					{
						OnDone();
					}
					if (QuitHook)
					{
						QuitHook();
					}
					else
					{
						GEngine->Exec(GetGameWorld(), TEXT("quit"));
					}
					return false;
				}
				UE_LOG(LogHOLTest, Display, TEXT("Scenario quit: ignored, the user plays on"));
			}
			else if (Verb == TEXT("signal"))
			{
				FFileHelper::SaveStringToFile(TEXT("signal"), *Rest);
				UE_LOG(LogHOLTest, Display, TEXT("Test signal: %s"), *Rest);
			}
			else if (Verb == TEXT("waitfile"))
			{
				FString File = Rest;
				FString Timeout;
				if (Rest.Split(TEXT(" "), &File, &Timeout, ESearchCase::CaseSensitive, ESearchDir::FromEnd) && Timeout.IsNumeric())
				{
					StepTimeout = FCString::Atod(*Timeout);
				}
				else
				{
					File = Rest;
				}
				bDone = IFileManager::Get().FileExists(*File);
			}
			else if (Verb == TEXT("quiet"))
			{
				// A command that leaves the log mark where it was (hol.Scenario's own hol.Sanity.Watch 1): a waitlog after it still
				// sees the lines written before it.
				GEngine->Exec(GetGameWorld(), *Rest);
			}
			else if (Verb == TEXT("console"))
			{
				// As the game's console does (UConsole::ConsoleCommand): through the local player's controller, its exec
				// functions first, then the engine's commands.
				LogMark = Watcher->Num();
				const UWorld* World = GetGameWorld();
				if (APlayerController* Player = World ? World->GetFirstPlayerController() : nullptr)
				{
					// A trace even when the command does nothing visible (a player's command the server ignores).
					UE_LOG(LogHOLTest, Display, TEXT("Test sequence: console %s"), *Rest);
					Player->ConsoleCommand(Rest);
				}
				else
				{
					UE_LOG(LogHOLTest, Warning, TEXT("Test sequence: no local player for the console command %s"), *Rest);
				}
			}
			else
			{
				LogMark = Watcher->Num();
				GEngine->Exec(GetGameWorld(), *Step);
			}

			if (!bDone && Waited > StepTimeout)
			{
				UE_LOG(LogHOLTest, Error, TEXT("Test sequence: timeout at step %d: %s"), Next + 1, *Step);
				if (!Options.bQuitOnTimeout)
				{
					HOLTestHooks::FScenarioDisplay& Display = HOLTestHooks::GetScenarioDisplay();
					Display.State = HOLTestHooks::FScenarioDisplay::EState::Failed;
					Display.Error = FString::Printf(TEXT("étape %d jamais venue (60 s) : %s"), Next + 1, *Step);
					HOLTestHooks::NotifyScenarioChanged(FString::Printf(TEXT("Test sequence: timeout at step %d: %s"), Next + 1, *Step), FColor::Red);
				}
				Finish(/*bQuit*/ Options.bQuitOnTimeout);
			}
			return bDone;
		}

		bool Tick(float)
		{
			if (bWorldDrawn)
			{
				++FramesDrawn;
			}
			// One step per frame at most: a command's effect shows on the next frame.
			if (Steps.IsValidIndex(Next) && IsStepDone(Steps[Next]))
			{
				++Next;
				BeginWait();
			}
			else if (WaitFrameSeconds > 0.0 && Steps.IsValidIndex(Next) && IsGameWait(Steps[Next]))
			{
				// Waiting for the game: the next frames at the -FPS step, the world not drawn if asked.
				FApp::SetFixedDeltaTime(WaitFrameSeconds);
				if (CVarTestSkipWaitRendering.GetValueOnGameThread() > 0)
				{
					SetWorldDrawn(false);
				}
			}
			if (!Steps.IsValidIndex(Next) && Ticker.IsValid())
			{
				const double RealSeconds = FPlatformTime::Seconds() - RunStart;
				const double GameSeconds = FApp::GetCurrentTime() - RunStartGame;
				UE_LOG(LogHOLTest, Display, TEXT("Test sequence: done in %.1f s (game time %.1f s, x%.2f, fixed step %s, %llu frames)"), RealSeconds,
					GameSeconds, RealSeconds > 0.0 ? GameSeconds / RealSeconds : 0.0,
					WaitFrameSeconds > 0.0 ? *FString::Printf(TEXT("%.4f s"), WaitFrameSeconds) : TEXT("off"), GFrameCounter - RunStartFrame);
				Finish(/*bQuit*/ false);
				if (const TFunction<void()> OnDone = MoveTemp(Options.OnDone))
				{
					OnDone();
				}
				return false;
			}
			return Ticker.IsValid();
		}

		/** True when nobody will press the key: a scripted check, an unattended or automated run, or auto-continue. */
		bool ShouldAutoContinue() const
		{
			return Options.bQuitOnTimeout || FApp::IsUnattended() || GIsAutomationTesting
				|| CVarScenarioAutoContinue.GetValueOnGameThread() > 0;
		}

		/** bNotify false at the end of a run: the game may be exiting, the panel is left alone. */
		void EndWaitForKey(const bool bNotify = true)
		{
			if (bWaitingForKey)
			{
				bWaitingForKey = false;
				HOLTestHooks::GetScenarioDisplay().WaitingForKey.Empty();
				if (bNotify)
				{
					HOLTestHooks::NotifyScenarioChanged(FString(), FColor::White);
				}
			}
		}

		void Finish(const bool bQuit)
		{
			SetWorldDrawn(true);
			if (WaitFrameSeconds > 0.0)
			{
				FApp::SetFixedDeltaTime(WaitFrameSeconds);
			}
			EndWaitForKey(/*bNotify*/ false);
			GLog->RemoveOutputDevice(Watcher.Get());
			bRunning = false;
			FTSTicker::RemoveTicker(Ticker);
			Ticker.Reset();
			Next = Steps.Num();
			if (bQuit)
			{
				GEngine->Exec(GetGameWorld(), TEXT("quit"));
			}
		}

		TArray<FString> Steps;
		HOLTestSequence::FRunOptions Options;
		int32 Next = 0;
		/** The current step's timeout: StepTimeoutSeconds, or a waitfile's own. */
		double StepTimeout = StepTimeoutSeconds;
		TUniquePtr<FTestLogWatcher> Watcher;
		/** Log lines from here on are searched by waitlog: those written since the last command. */
		int32 LogMark = 0;
		/** Real time (the timeouts) and the game's time (FApp::GetCurrentTime: the wait steps). */
		double RunStart = 0.0;
		double RunStartGame = 0.0;
		uint64 RunStartFrame = 0;
		double WaitStart = 0.0;
		double WaitStartGame = 0.0;
		/** The -FPS step of a fixed time step (0: real time); the frames of the other steps take CommandFrameSeconds. */
		double WaitFrameSeconds = 0.0;
		/** hol.Test.SkipWaitRendering: the world drawn, and the frames drawn since it is again (a capture waits for some). */
		bool bWorldDrawn = true;
		int32 FramesDrawn = CaptureDrawnFrames;
		int32 FramesWaited = 0;
		FTSTicker::FDelegateHandle Ticker;
		/** From Start to Finish: the watcher is in GLog. */
		bool bRunning = false;
		/** The game's clock at the last seqclock (a capture sequence's start). */
		double SeqClockStart = 0.0;
		/** The current step is a waitkey: the panel says so, the key is awaited. */
		bool bWaitingForKey = false;
		/** The continue key was pressed during the current waitkey. */
		bool bKeyPressed = false;

	public:
		/** The continue key: true when this run was waiting for it. */
		bool PressKey()
		{
			if (!bRunning || !bWaitingForKey)
			{
				return false;
			}
			bKeyPressed = true;
			return true;
		}

		/** The back key (rule 15 of « Qualité des essais »): true when this compare scenario's run goes back to its previous option. */
		bool PressBack()
		{
			if (!bRunning || !bWaitingForKey || FindPreviousOptionStart() == INDEX_NONE)
			{
				return false;
			}
			bBackPressed = true;
			return true;
		}

	private:
		static FString StepVerb(const FString& Step)
		{
			FString Verb = Step;
			FString Rest;
			Step.Split(TEXT(" "), &Verb, &Rest);
			return Verb;
		}

		/** The waitkey step before Before, INDEX_NONE without one. */
		int32 FindWaitKeyBefore(const int32 Before) const
		{
			for (int32 Index = FMath::Min(Before, Steps.Num()) - 1; Index >= 0; --Index)
			{
				if (StepVerb(Steps[Index]) == TEXT("waitkey"))
				{
					return Index;
				}
			}
			return INDEX_NONE;
		}

		/**
		 * In a <name>_compare scenario waiting on a waitkey (Next), the first step of the option before the one this waitkey closes: an option
		 * ends at its waitkey and starts right after the waitkey before it (D828: the command that sets the option, often before its
		 * notereset, runs again). The first option has no waitkey before it: it starts at its first notereset, the set-up before it is not run
		 * again. INDEX_NONE when this is the first option (no waitkey before, or a first option with no notereset) or not a compare scenario.
		 */
		int32 FindPreviousOptionStart() const
		{
			if (!HOLTestHooks::GetScenarioDisplay().Name.Contains(TEXT("_compare")))
			{
				return INDEX_NONE;
			}
			const int32 PreviousEnd = FindWaitKeyBefore(Next);
			if (PreviousEnd == INDEX_NONE)
			{
				return INDEX_NONE;
			}
			const int32 PreviousBegin = FindWaitKeyBefore(PreviousEnd);
			if (PreviousBegin != INDEX_NONE)
			{
				return PreviousBegin + 1;
			}
			for (int32 Index = 0; Index < PreviousEnd; ++Index)
			{
				if (StepVerb(Steps[Index]) == TEXT("notereset"))
				{
					return Index;
				}
			}
			return INDEX_NONE;
		}

		/** The back key was pressed during the current waitkey. */
		bool bBackPressed = false;
	};

	/** One run per owner: hol.Test.Run's, a scenario's. */
	TMap<FName, TUniquePtr<FTestSequence>> Sequences;

	/** Before the engine exits (OnEnginePreExit), while GLog still stands: no run left to Sequences' destruction. */
	void StopSequences()
	{
		for (const TPair<FName, TUniquePtr<FTestSequence>>& Pair : Sequences)
		{
			Pair.Value->Stop();
		}
	}

	bool PressContinueKey()
	{
		bool bWaited = false;
		for (const TPair<FName, TUniquePtr<FTestSequence>>& Pair : Sequences)
		{
			bWaited |= Pair.Value->PressKey();
		}
		return bWaited;
	}

	bool PressBackKey()
	{
		bool bWent = false;
		for (const TPair<FName, TUniquePtr<FTestSequence>>& Pair : Sequences)
		{
			bWent |= Pair.Value->PressBack();
		}
		return bWent;
	}

	FTestSequence& GetSequence(const FName Owner)
	{
		// Once, with the first run; a static function, no object left pointed to.
		[[maybe_unused]] static const FDelegateHandle PreExitHandle = FCoreDelegates::OnEnginePreExit.AddStatic(&StopSequences);
		TUniquePtr<FTestSequence>& Sequence = Sequences.FindOrAdd(Owner);
		if (!Sequence)
		{
			Sequence = MakeUnique<FTestSequence>();
		}
		return *Sequence;
	}

	void RunSequence(const TArray<FString>& Args)
	{
		TArray<FString> Steps;
		if (Args.IsEmpty() || !HOLTestSequence::LoadSteps(Args[0], Steps))
		{
			UE_LOG(LogHOLTest, Error, TEXT("Usage: hol.Test.Run <File> (file %s not read)"), Args.IsEmpty() ? TEXT("missing") : *Args[0]);
			return;
		}
		GetSequence(TEXT("Test")).Start(MoveTemp(Steps));
	}

	FAutoConsoleCommand RunCommand(
		TEXT("hol.Test.Run"),
		TEXT("hol.Test.Run <File>: runs a file of steps one after the other, each as soon as the one before is done (scripted checks)"),
		FConsoleCommandWithArgsDelegate::CreateStatic(&RunSequence));
}

bool HOLTestSequence::LoadSteps(const FString& File, TArray<FString>& OutSteps)
{
	TArray<FString> Lines;
	if (!FFileHelper::LoadFileToStringArray(Lines, *File))
	{
		return false;
	}
	for (FString& Line : Lines)
	{
		Line.TrimStartAndEndInline();
		if (!Line.IsEmpty() && !Line.StartsWith(TEXT("#")))
		{
			OutSteps.Add(MoveTemp(Line));
		}
	}
	return true;
}

bool HOLTestHooks::PressContinueKey()
{
	const bool bWaited = UE::HeroesOfLiberty::Dev::PressContinueKey();
	UE_LOG(LogHOLTest, Display, TEXT("Scenario key: pressed (%s)"), bWaited ? TEXT("a step was waiting") : TEXT("nothing waiting"));
	return bWaited;
}

bool HOLTestHooks::PressBackKey()
{
	const bool bWent = UE::HeroesOfLiberty::Dev::PressBackKey();
	UE_LOG(LogHOLTest, Display, TEXT("Scenario back key: pressed (%s)"), bWent ? TEXT("previous option") : TEXT("nothing to go back to"));
	return bWent;
}

void HOLTestSequence::Run(const FName Owner, TArray<FString>&& Steps, FRunOptions&& Options)
{
	UE::HeroesOfLiberty::Dev::GetSequence(Owner).Start(MoveTemp(Steps), MoveTemp(Options));
}

void HOLTestSequence::ExpandSequences(TArray<FString>& Steps)
{
	TArray<FString> Out;
	for (const FString& Step : Steps)
	{
		if (!Step.StartsWith(TEXT("captureseq")) || (Step.Len() > 10 && !FChar::IsWhitespace(Step[10])))
		{
			Out.Add(Step);
			continue;
		}
		// captureseq <Name> <Count> <StepSeconds> [Command...]
		TArray<FString> Words;
		Step.ParseIntoArrayWS(Words);
		const bool bGood = Words.Num() >= 4 && Words[2].IsNumeric() && Words[3].IsNumeric()
			&& FCString::Atoi(*Words[2]) >= 1 && FCString::Atod(*Words[3]) >= 0.0;
		if (!bGood)
		{
			Out.Add(FString::Printf(TEXT("mark captureseq: bad arguments (%s), wanted: captureseq <Name> <Count> <StepSeconds> [Command]"), *Step));
			continue;
		}
		FString Command;
		for (int32 Index = 4; Index < Words.Num(); ++Index)
		{
			Command += (Command.IsEmpty() ? TEXT("") : TEXT(" ")) + Words[Index];
		}
		const int32 Count = FCString::Atoi(*Words[2]);
		const double Seconds = FCString::Atod(*Words[3]);
		Out.Add(TEXT("seqclock"));
		for (int32 Index = 0; Index < Count; ++Index)
		{
			Out.Add(FString::Printf(TEXT("waitclock %s"), *FString::SanitizeFloat(Index * Seconds, 0)));
			if (!Command.IsEmpty())
			{
				Out.Add(Command);
			}
			Out.Add(FString::Printf(TEXT("capture %s_%d"), *Words[1], Index));
		}
	}
	Steps = MoveTemp(Out);
}
