// Copyright Epic Games, Inc. All Rights Reserved.

#include "Player/HOLPlayerController.h"
#include "Presentation/HOLCombatSoundSubsystem.h"
#include "Siege/HOLDeployRules.h"
#include "Player/HOLAttackCursor.h"
#include "Player/HOLControllerCommandLibrary.h"
#include "Player/HOLControllerReadLibrary.h"

#include "Buildings/HOLBuilding.h"
#include "Buildings/HOLBuildingTypes.h"
#include "Buildings/HOLConstructionSubsystem.h"
#include "Buildings/HOLProductionSubsystem.h"
#include "Match/HOLMarketSubsystem.h"
#include "Simulation/HOLUnitTypes.h"
#include "Commands/HOLCommandSubsystem.h"
#include "Commands/HOLConstructionCommand.h"
#include "Commands/HOLPlayerOrders.h"
#include "Containers/Ticker.h"
#include "Dev/HOLTestHooks.h"
#include "Match/HOLDiplomacyRules.h"
#include "Engine/Engine.h"
#include "GameFramework/GameStateBase.h"
#include "GameFramework/HUD.h"
#include "Engine/GameViewportClient.h"
#include "Engine/LocalPlayer.h"
#include "EngineUtils.h"
#include "Framework/Application/SlateApplication.h"
#include "EnhancedInputComponent.h"
#include "EnhancedInputSubsystems.h"
#include "HAL/IConsoleManager.h"
#include "Net/HOLScriptRpcPlayerActor.h"
#include "HOLCollision.h"
#include "HeroesOfLibertyLog.h"
#include "InputAction.h"
#include "InputMappingContext.h"
#include "Map/HOLMapBounds.h"
#include "Net/HOLCheatRules.h"
#include "Match/HOLFactionRules.h"
#include "Match/HOLGameState.h"
#include "Match/HOLMatchStatsSubsystem.h"
#include "Net/HOLUnitReceptionSubsystem.h"
#include "Net/UnrealNetwork.h"
#include "Map/HOLStartSlot.h"
#include "Match/HOLPlayerState.h"
#include "Match/HOLSignalSubsystem.h"
#include "Match/HOLChatSubsystem.h"
#include "Match/HOLSpecializationSubsystem.h"
#include "Player/HOLGameMenuRulesBridge.h"
#include "Player/HOLGridActionBridge.h"
#include "Player/HOLWallLineBridge.h"
#include "Buildings/HOLRepairBridge.h"
#include "Player/HOLFollowBridge.h"
#include "Buildings/HOLConstructionReadLibrary.h"
#include "Player/HOLRTSCamera.h"
#include "Player/HOLSelectionMarkers.h"
#include "Player/HOLUnitPicking.h"
#include "Player/HOLControllerCommandLibrary.h"
#include "Match/HOLVictoryRules.h"
#include "Resources/HOLSourceField.h"
#include "Resources/HOLSourceSubsystem.h"
#include "Resources/HOLSourceTypes.h"
#include "Settings/HOLGameUserSettings.h"
#include "Simulation/HOLHealProcessor.h"
#include "Simulation/HOLSimulationSettings.h"
#include "Simulation/HOLHeroLibrary.h"
#include "Simulation/HOLUnitSubsystem.h"
#include "Simulation/HOLUnitTypes.h"
#include "Simulation/HOLUnitView.h"

// HALDIR-1117o (NOT COMPILED): forward declaration of the script route (defined near RequestSurrender), used by the watch call above it.
namespace HOLRpcScriptRoute_Haldir1117n
{
	bool CallN(AHOLPlayerController* Controller, const TCHAR* CVarName, const TCHAR* FunctionName, TArrayView<const int32> Args);
	// The cheat form (ints + one real + one name), a one-line wrapper of CallFull (defined next to CallN).
	bool CallCheat(AHOLPlayerController* Controller, const TCHAR* CVarName, const TCHAR* FunctionName, TArrayView<const int32> Ints, const double* Real, const FName* Name);
	// HALDIR-1117q (NOT COMPILED): the Economy routes (hol.Rpc.ScriptEconomy); true = the script actor took the call, false = nothing was sent (D845: no C++ RPC any more; the caller logs it with LogNotSent).
	bool RouteQueueProduction(AHOLPlayerController* Controller, AHOLBuilding* Building, FName TypeName);
	bool RouteCancelProduction(AHOLPlayerController* Controller, AHOLBuilding* Building, int32 Index);
	bool RouteTribute(AHOLPlayerController* Controller, AHOLBuilding* Building, int32 Receiver, int32 Resource, int32 Amount);
	bool RouteMarketTrade(AHOLPlayerController* Controller, AHOLBuilding* Building, int32 Resource, int32 Lots, bool bBuy);
	// D845: no C++ RPC fallback any more; a call the script actor did not take is only logged (defined next to IsOn).
	void LogNotSent(const TCHAR* Name);
	bool RouteMove(AHOLPlayerController* Controller, TConstArrayView<uint32> UnitIds, const FVector& Target, bool bQueue);
	bool RouteAttackUnit(AHOLPlayerController* Controller, TConstArrayView<uint32> UnitIds, uint32 TargetUnitId, bool bQueue);
	bool RouteHealUnit(AHOLPlayerController* Controller, TConstArrayView<uint32> UnitIds, uint32 TargetUnitId, bool bQueue);
	bool RouteAttackBuilding(AHOLPlayerController* Controller, TConstArrayView<uint32> UnitIds, AHOLBuilding* Building, bool bQueue);
	bool RouteAttackMove(AHOLPlayerController* Controller, TConstArrayView<uint32> UnitIds, const FVector& Target, bool bQueue);
	bool RouteStop(AHOLPlayerController* Controller, TConstArrayView<uint32> UnitIds, bool bHold);
	bool RouteToggleDeploy(AHOLPlayerController* Controller, TConstArrayView<uint32> UnitIds);
	bool RouteMoveInLine(AHOLPlayerController* Controller, TConstArrayView<uint32> UnitIds, const FVector& Start, const FVector& End, bool bWidth, bool bQueue);
	bool RouteGather(AHOLPlayerController* Controller, TConstArrayView<uint32> UnitIds, int32 SourceIndex, bool bQueue);
	bool RoutePlaceBuilding(AHOLPlayerController* Controller, FName TypeName, const FVector& Point, TConstArrayView<uint32> UnitIds, bool bQueue);
	bool RoutePlaceWallLine(AHOLPlayerController* Controller, FName TypeName, const FVector& Start, const FVector& End, TConstArrayView<uint32> UnitIds, bool bQueue);
	bool RouteGateOnWall(AHOLPlayerController* Controller, const FVector& Click, TConstArrayView<uint32> UnitIds, bool bQueue);
	bool RouteBuildUnits(AHOLPlayerController* Controller, TConstArrayView<uint32> UnitIds, AHOLBuilding* Building, bool bQueue);
	bool RouteDropOff(AHOLPlayerController* Controller, TConstArrayView<uint32> UnitIds, AHOLBuilding* Building, const FVector& Point, bool bQueue);
	bool RouteGarrison(AHOLPlayerController* Controller, TConstArrayView<uint32> UnitIds, AHOLBuilding* Building);
	bool RouteUngarrisonAll(AHOLPlayerController* Controller, AHOLBuilding* Building);
	bool RouteUngarrisonUnit(AHOLPlayerController* Controller, uint32 UnitId);
	bool RouteCancelBuilding(AHOLPlayerController* Controller, AHOLBuilding* Building);
	bool RouteSetRally(AHOLPlayerController* Controller, AHOLBuilding* Building, const FVector& Point, int32 SourceIndex, AHOLBuilding* Site, bool bQueue);
}

namespace UE::HeroesOfLiberty::Player
{
	// The match HUD (D281) lives in the UI module, which a dedicated server never loads: found by its path on the
	// player's machine, whatever HUD class the server sends.
	const TCHAR* MatchHUDClassPath = TEXT("/Script/HeroesOfLibertyUI.HOLGameHUD");

	// Made by Tools/Editor/make_game_input.py.
	const TCHAR* MappingContextPath = TEXT("/Game/Input/IMC_Game.IMC_Game");
	const TCHAR* ActionFolder = TEXT("/Game/Input/");

	/** Units of one order at most (D03): the rule of every slot's orders (IA0.2), kept here for the selection and the groups. */
	constexpr int32 MaxOrderedUnits = HOLPlayerOrders::MaxOrderedUnits;

	/** Height (cm) of a unit's body drawn at scale 1 (the mannequin), and its drawn width over its radius: what a click aims at (D288). */
	constexpr double PickBodyHeight = UHOLControllerCommandLibrary::PickBodyHeight;
	constexpr double PickWidthFactor = 1.3;
	/** Margin of a right click's target around an enemy's drawn body (J7c, retour d'essai 8, loop 3; HOLUnitPicking::PickNear). */
	float TargetMargin = static_cast<float>(HOLUnitPicking::TargetMarginAt1080);
	FAutoConsoleVariableRef CVarTargetMargin(TEXT("hol.Select.TargetMargin"), TargetMargin,
		TEXT("Pixels (on a viewport 1080 high, scaled with its height) around another player's unit within which a right click still attacks it, the nearest one; a click on a body always wins; 0: on the body only"));
	/** Seconds between two checks of the selected units still known here. */
	constexpr float SelectionPurgeInterval = 0.25f;

	/** Width of the screen border that scrolls the camera, as a fraction of the viewport. */
	constexpr double EdgeMargin = 0.01;
	/** Length of the selection trace from the camera (cm): well past the farthest zoom (D254). */
	constexpr double SelectionTraceLength = 1000000.0;

	/** Two « +10 » this close (cm) and this young (s) at once: the newer one a line higher (Peasants unloading side by side). */
	constexpr double DepositPopupStackDistance = 250.0;
	constexpr float DepositPopupStackSeconds = 0.5f;
	/** Lines a stack of « +10 » goes up to before starting again at the bottom. */
	constexpr int32 MaxDepositPopupStack = 4;

#if !UE_BUILD_SHIPPING
	int32 LogDepositPopups = 0;
	FAutoConsoleVariableRef CVarLogDepositPopups(TEXT("hol.Gather.LogPopups"), LogDepositPopups,
		TEXT("1: every \"+10\" shown on this machine at an unload of its player is logged, \"Deposit popup: +10 Wood at (x, y)\" (J5c.3, scripted checks)"));
#endif

	TAutoConsoleVariable<FString> CVarTestCursor(
		TEXT("hol.Camera.TestCursor"),
		TEXT(""),
		TEXT("Cursor position seen by the RTS camera's edge scrolling, \"X Y\" in 0..1 of the viewport (empty or off: the real cursor). For scripted checks (D257), never the desktop's cursor."));

	TAutoConsoleVariable<int32> CVarLogDragEnd(
		TEXT("hol.Mouse.LogDragEnd"),
		0,
		TEXT("1: at the release of a wall line's drag, one line \"Drag end: foreground=...\" logs what GetCursorFraction sees (IsForegroundWindow, GetMousePosition, viewport size, the test cursor, the ground found). A measure only (SAURON-1123pa, S3-b), off by default."));

	TAutoConsoleVariable<int32> CVarFollowOwnUnits(
		TEXT("hol.Follow.OwnUnits"),
		0,
		TEXT("0 (default): a unit of the local player is never a Follow target of the right click (it stays a move); a teammate's unit is. 1: any unit of the player outside the selection can be followed (the coded behaviour of 6494b40). Heal is not affected: an own or allied unit stays healable (Q-follow-own-units, GLORFINDEL-1122g)."));

	TAutoConsoleVariable<int32> CVarAllyClickMode(
		TEXT("hol.Order.AllyClickMode"),
		2,
		TEXT("Right click on an ally's unit outside the selection, with a healer (Monk) selected (D1039 = C). 0: heal first (every selected unit takes the heal order, the others walk there). 1: Follow first (every selected unit escorts the target; the heal only when no Follow starts). 2 (default): mixed, the healers heal it and the other selected units escort it."));

	const UInputAction* LoadAction(const TCHAR* Name)
	{
		return LoadObject<UInputAction>(nullptr, *FString::Printf(TEXT("%s%s.%s"), ActionFolder, Name, Name));
	}

	EHOLCameraSpeed GetSpeedSetting()
	{
		const UHOLGameUserSettings* Settings = UHOLGameUserSettings::Get();
		return Settings ? Settings->GetCameraSpeed() : EHOLCameraSpeed::Normal;
	}

	/** Logs where the local players' cameras look, in every game world. */
	void ReportCameras()
	{
		for (const FWorldContext& Context : GEngine->GetWorldContexts())
		{
			UWorld* World = Context.World();
			if (!World || !World->IsGameWorld())
			{
				continue;
			}
			for (TActorIterator<AHOLPlayerController> It(World); It; ++It)
			{
				if (const AHOLRTSCamera* Camera = It->IsLocalController() ? It->GetRTSCamera() : nullptr)
				{
					const FVector Focus = Camera->GetFocus();
					UE_LOG(LogHOLMatch, Display, TEXT("Camera: focus (%.0f, %.0f, %.0f), height %.0f"), Focus.X, Focus.Y, Focus.Z,
						Camera->GetHeight());
				}
			}
		}
	}

	/** The local players' controllers in every game world. */
	TArray<AHOLPlayerController*> GetLocalControllers()
	{
		TArray<AHOLPlayerController*> Controllers;
		for (const FWorldContext& Context : GEngine->GetWorldContexts())
		{
			UWorld* World = Context.World();
			if (World && World->IsGameWorld())
			{
				for (TActorIterator<AHOLPlayerController> It(World); It; ++It)
				{
					if (It->IsLocalController())
					{
						Controllers.Add(*It);
					}
				}
			}
		}
		return Controllers;
	}

	/** Where a ground point (cm) is drawn, as a fraction of the viewport; false when it is not on the screen. */
	bool ProjectGroundPoint(const AHOLPlayerController& Controller, const double X, const double Y, FVector2D& OutFraction)
	{
		return UHOLControllerCommandLibrary::ProjectGroundFractionOf(Controller, X, Y, OutFraction);
	}

	/** J8c.4: the test cursor (hol.Camera.TestCursor) where a ground point (cm) is drawn: the banner's aim read there. */
	FAutoConsoleCommand TestCursorGroundCommand(
		TEXT("hol.Camera.TestCursorGround"),
		TEXT("hol.Camera.TestCursorGround <X> <Y>: hol.Camera.TestCursor where that ground point (cm) is drawn (hol.Camera.TestCursor off to leave it)"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			if (Args.Num() < 2)
			{
				UE_LOG(LogHOLMatch, Warning, TEXT("Usage: hol.Camera.TestCursorGround <X> <Y>"));
				return;
			}
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				FVector2D Fraction;
				if (!ProjectGroundPoint(*Controller, FCString::Atod(*Args[0]), FCString::Atod(*Args[1]), Fraction))
				{
					UE_LOG(LogHOLMatch, Warning, TEXT("hol.Camera.TestCursorGround: the point is not on the screen"));
					continue;
				}
				// As typed in the console: a value set there before (hol.Camera.TestCursor) would win over a lower priority.
				CVarTestCursor.AsVariable()->Set(*FString::Printf(TEXT("%.4f %.4f"), Fraction.X, Fraction.Y), ECVF_SetByConsole);
				UE_LOG(LogHOLMatch, Display, TEXT("Test cursor on the ground at (%.3f, %.3f)"), Fraction.X, Fraction.Y);
			}
		}));

	/**
	 * The REAL left click (Auto_Journey_File line 14): the cursor put where that ground point (cm) is drawn, then the press and the release as the input
	 * does (HandleSelectStarted: attack-move armed by Q, placement, banner, else a selection). A test of a gesture goes through it, not through
	 * AttackMoveAt or SelectAt (hol.Select.AttackMove and hol.Select.Click do not read the modes the keys armed).
	 */
	FAutoConsoleCommand LeftClickGroundCommand(
		TEXT("hol.Select.LeftClickGround"),
		TEXT("hol.Select.LeftClickGround <X> <Y>: a real left click (press and release, through the input's handlers) where that ground point (cm) is drawn; after the grid's Q (hol.Select.Grid 4) it is the attack-move's click"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			if (Args.Num() < 2)
			{
				UE_LOG(LogHOLMatch, Warning, TEXT("Usage: hol.Select.LeftClickGround <X> <Y>"));
				return;
			}
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				FVector2D Fraction;
				if (!ProjectGroundPoint(*Controller, FCString::Atod(*Args[0]), FCString::Atod(*Args[1]), Fraction))
				{
					UE_LOG(LogHOLMatch, Warning, TEXT("hol.Select.LeftClickGround: the point is not on the screen"));
					continue;
				}
				Controller->ScriptLeftClick(Fraction);
			}
		}));
	/**
	 * The REAL right click (ELROND-1122h): the cursor put where that ground point (cm) is drawn, then the press and the release as the input does
	 * (HandleOrder then HandleOrderCompleted). Same behaviour as the mouse: a right click also leaves placement, the attack-move, the banner or a
	 * faction aim without ordering. A test of a gesture goes through it, not through OrderAt.
	 */
	FAutoConsoleCommand RightClickGroundCommand(
		TEXT("hol.Select.RightClickGround"),
		TEXT("hol.Select.RightClickGround <X> <Y> [shift]: a real right click (press and release, through the input's handlers) where that ground point (cm) is drawn; it orders the selection there, or leaves the armed mode (placement, attack-move, banner) as the mouse does; shift holds Shift around it (a queued order, D1046)"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			if (Args.Num() < 2)
			{
				UE_LOG(LogHOLMatch, Warning, TEXT("Usage: hol.Select.RightClickGround <X> <Y> [shift]"));
				return;
			}
			const bool bShiftHeld = Args.Num() > 2 && Args[2].Equals(TEXT("shift"), ESearchCase::IgnoreCase);
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				FVector2D Fraction;
				if (!ProjectGroundPoint(*Controller, FCString::Atod(*Args[0]), FCString::Atod(*Args[1]), Fraction))
				{
					UE_LOG(LogHOLMatch, Warning, TEXT("hol.Select.RightClickGround: the point is not on the screen"));
					continue;
				}
				Controller->ScriptRightClickAt(Fraction, bShiftHeld);
			}
		}));

	FAutoConsoleCommand AttackMoveCommand(
		TEXT("hol.Select.AttackMove"),
		TEXT("hol.Select.AttackMove <X> <Y> [shift]: the grid's attack-move (Q) then a left click where that ground point (cm) is drawn"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			if (Args.Num() < 2)
			{
				UE_LOG(LogHOLMatch, Warning, TEXT("Usage: hol.Select.AttackMove <X> <Y> [shift]"));
				return;
			}
			const bool bQueue = Args.Num() > 2 && Args[2].Equals(TEXT("shift"), ESearchCase::IgnoreCase);
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				FVector2D Fraction;
				if (!ProjectGroundPoint(*Controller, FCString::Atod(*Args[0]), FCString::Atod(*Args[1]), Fraction))
				{
					UE_LOG(LogHOLMatch, Warning, TEXT("hol.Select.AttackMove: the point is not on the screen"));
					continue;
				}
				Controller->AttackMoveAt(Fraction, bQueue);
			}
		}));

	/** The control groups' keys (D30, J7a.5), without the keyboard. */
	FAutoConsoleCommand GroupCommand(
		TEXT("hol.Select.Group"),
		TEXT("hol.Select.Group <Select|Add|Remove|Double> <0-9>: as the digit, Shift + digit (creates the group when empty), Ctrl + Shift + digit; Double, the digit pressed twice (the camera to the group)"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			const int32 Group = Args.Num() >= 2 && Args[1].IsNumeric() ? FCString::Atoi(*Args[1]) : INDEX_NONE;
			if (Group < 0 || Group >= AHOLPlayerController::NumControlGroups)
			{
				UE_LOG(LogHOLMatch, Warning, TEXT("Usage: hol.Select.Group <Select|Add|Remove|Double> <0-9>"));
				return;
			}
			const FString& Mode = Args[0];
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				if (Mode == TEXT("Add"))
				{
					Controller->AddToControlGroup(Group);
				}
				else if (Mode == TEXT("Remove"))
				{
					Controller->RemoveFromControlGroup(Group);
				}
				else if (Mode == TEXT("Select"))
				{
					Controller->SelectControlGroup(Group);
				}
				else if (Mode == TEXT("Double"))
				{
					Controller->SelectControlGroup(Group);
					Controller->SelectControlGroup(Group);
				}
				else
				{
					UE_LOG(LogHOLMatch, Warning, TEXT("Usage: hol.Select.Group <Select|Add|Remove|Double> <0-9>"));
				}
			}
		}));

	/** Ctrl + A (D30, J7a.5), without the keyboard. */
	FAutoConsoleCommand ArmyCommand(
		TEXT("hol.Select.Army"),
		TEXT("hol.Select.Army: selects all the local player's soldiers (every unit but the Peasants), as Ctrl + A"),
		FConsoleCommandDelegate::CreateLambda([]()
		{
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				Controller->SelectArmy();
			}
		}));

	/** GLORFINDEL-V4B (scenario follow_dead): the selected units die at once, a unit being followed included. Development only (cheats must be on). */
	FAutoConsoleCommand KillSelectedCommand(
		TEXT("hol.Cheat.KillSelected"),
		TEXT("hol.Cheat.KillSelected: every selected unit dies at once (scenarios; solo or host, cheats on)"),
		FConsoleCommandDelegate::CreateLambda([]()
		{
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				Controller->DoCheatKillSelected();
			}
		}));

	/** The F1, F2, F3 keys (D30, the user's trial of J6a.5), without the keyboard. */
	FAutoConsoleCommand CategoryCommand(
		TEXT("hol.Select.Category"),
		TEXT("hol.Select.Category <Military|Economic|Technological>: selects all the local player's buildings of the category, as F1, F2, F3; again, the camera goes to the next one"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			const int64 Value = Args.IsEmpty() ? INDEX_NONE : StaticEnum<EHOLBuildingCategory>()->GetValueByNameString(Args[0]);
			if (Value == INDEX_NONE)
			{
				UE_LOG(LogHOLMatch, Warning, TEXT("Usage: hol.Select.Category <Military|Economic|Technological>"));
				return;
			}
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				Controller->SelectBuildingCategory(static_cast<EHOLBuildingCategory>(Value));
			}
		}));

	/** The F4 key (D30, J8a-Q4), without the keyboard. */
	FAutoConsoleCommand HeroCommand(
		TEXT("hol.Select.Hero"),
		TEXT("hol.Select.Hero: selects the local player's hero alone, as F4; again (he alone selected), the camera on him"),
		FConsoleCommandDelegate::CreateLambda([]()
		{
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				Controller->SelectHero();
			}
		}));

	/** A cell of the command grid (J6a.5), as its key or a click on the HUD: 0 to 11, A Z E R / Q S D F / W X C V. */
	FAutoConsoleCommand GridCommand(
		TEXT("hol.Select.Grid"),
		TEXT("hol.Select.Grid <Cell>: presses the key of a cell (0 = A ... 11 = V), as the keyboard: the grid on the right (production), an age chosen (A Z E R, none chosen) then its buildings' ghosts (every key: 0 then 0 the house), or the orders on the left"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			if (Args.IsEmpty())
			{
				UE_LOG(LogHOLMatch, Warning, TEXT("Usage: hol.Select.Grid <Cell>"));
				return;
			}
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				Controller->PressGridKey(FCString::Atoi(*Args[0]));
			}
		}));

	/** The orders' panel (the user's choice of 2026-10-21), as a click on its cell. */
	FAutoConsoleCommand OrderCellCommand(
		TEXT("hol.Select.OrderCell"),
		TEXT("hol.Select.OrderCell <Cell>: activates a cell of the orders' panel (4 = Q attack-move, 5 = S stop, 11 = V hold), as a click"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			if (Args.IsEmpty())
			{
				UE_LOG(LogHOLMatch, Warning, TEXT("Usage: hol.Select.OrderCell <Cell>"));
				return;
			}
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				Controller->ActivateOrderCell(FCString::Atoi(*Args[0]));
			}
		}));

	/** Tab (the user's 2nd trial of J6a.5), without the keyboard: the next subgroup of a group of buildings. */
	FAutoConsoleCommand SubgroupCommand(
		TEXT("hol.Select.Subgroup"),
		TEXT("hol.Select.Subgroup: the next subgroup of the selected group of buildings (All, then each type, each main centre alone), or of the selected units of several types, as Tab"),
		FConsoleCommandDelegate::CreateLambda([]()
		{
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				Controller->CycleSubgroup();
			}
		}));

	FAutoConsoleCommand SelectionReportCommand(
		TEXT("hol.Select.Report"),
		TEXT("hol.Select.Report: logs the local player's selection"),
		FConsoleCommandDelegate::CreateLambda([]()
		{
			for (const AHOLPlayerController* Controller : GetLocalControllers())
			{
				UE_LOG(LogHOLMatch, Display, TEXT("Selection report: selected %s"), *Controller->DescribeSelection());
				if (const AHOLSelectionMarkers* Markers = Controller->GetSelectionMarkers())
				{
					UE_LOG(LogHOLMatch, Display, TEXT("Selection markers: %s"), *Markers->Describe());
					UE_LOG(LogHOLMatch, Display, TEXT("Aura rings: %s"), *Markers->DescribeAuraRings());
					UE_LOG(LogHOLMatch, Display, TEXT("Relay rings: %s"), *Markers->DescribeRelayRings());
					UE_LOG(LogHOLMatch, Display, TEXT("Site rings: %s"), *Markers->DescribeSiteRings());
					UE_LOG(LogHOLMatch, Display, TEXT("Duel rings: %s"), *Markers->DescribeDuelRings());
					UE_LOG(LogHOLMatch, Display, TEXT("Signal marks: %s"), *Markers->DescribeSignalMarks());
				}
			}
		}));

	FAutoConsoleCommand UnitsBarsCommand(
		TEXT("hol.Units.Bars"),
		TEXT("hol.Units.Bars: logs the health bars the local player sees (J7b.5)"),
		FConsoleCommandDelegate::CreateLambda([]()
		{
			for (const AHOLPlayerController* Controller : GetLocalControllers())
			{
				if (const AHOLSelectionMarkers* Markers = Controller->GetSelectionMarkers())
				{
					UE_LOG(LogHOLMatch, Display, TEXT("Health bars: %s"), *Markers->DescribeHealthBars());
				}
			}
		}));

	FAutoConsoleCommand FocusSlotCommand(
		TEXT("hol.Camera.FocusSlot"),
		TEXT("hol.Camera.FocusSlot <Slot|own>: puts the local player's camera above a start slot's main centre, or its own (scripted checks)"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			const bool bOwn = !Args.IsEmpty() && Args[0] == TEXT("own");
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				const AHOLPlayerState* PlayerState = Controller->GetHOLPlayerState();
				const int32 Slot = !bOwn ? (Args.IsEmpty() ? 0 : FCString::Atoi(*Args[0])) : PlayerState ? PlayerState->GetPlayerIndex() : INDEX_NONE;
				const AHOLStartSlot* Start = AHOLStartSlot::FindForSlot(Controller->GetWorld(), Slot);
				if (Start && Controller->GetRTSCamera())
				{
					Controller->GetRTSCamera()->SetFocus(Start->GetMainCentreLocation());
					UE_LOG(LogHOLMatch, Display, TEXT("Camera above the start of slot %d"), Slot);
				}
			}
		}));

	FAutoConsoleCommand FocusCommand(
		TEXT("hol.Camera.Focus"),
		TEXT("hol.Camera.Focus <X> <Y>: puts the local player's camera above a ground point (cm) (scripted checks)"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			if (Args.Num() < 2)
			{
				return;
			}
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				if (Controller->GetRTSCamera())
				{
					Controller->GetRTSCamera()->SetFocus(FVector(FCString::Atod(*Args[0]), FCString::Atod(*Args[1]), 0.));
				}
			}
		}));

	FAutoConsoleCommand ZoomCommand(
		TEXT("hol.Camera.Zoom"),
		TEXT("hol.Camera.Zoom <Steps>: zooms the local player's camera by mouse wheel steps, positive closer (scripted checks: close-ups of the animations, J5c.1)"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			if (Args.IsEmpty())
			{
				return;
			}
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				if (Controller->GetRTSCamera())
				{
					Controller->GetRTSCamera()->Zoom(FCString::Atof(*Args[0]));
					UE_LOG(LogHOLMatch, Display, TEXT("Camera height %.0f cm"), Controller->GetRTSCamera()->GetHeight());
				}
			}
		}));

	/** The player's own building of a type (its main centre for the scripted checks), or null. */
	AHOLBuilding* FindOwnBuilding(const AHOLPlayerController& Controller, const FName TypeName)
	{
		const AHOLPlayerState* PlayerState = Controller.GetHOLPlayerState();
		for (FHOLBuildingIterator It(Controller.GetWorld()); PlayerState && It; ++It)
		{
			if (It->GetOwnerPlayer() == PlayerState->GetPlayerIndex() && It->GetTypeName() == TypeName)
			{
				return *It;
			}
		}
		return nullptr;
	}

	/** Development and scripted checks of the placement (J6a.3, D311), until the Peasant's grid of J6a.5. */
	FAutoConsoleCommand BuildPlaceCommand(
		TEXT("hol.Build.Place"),
		TEXT("hol.Build.Place <House|LumberCamp|MiningCamp|Mill|Barracks|ArcheryRange>: placement mode, a ghost under the cursor (left click places, Shift + click places and stays, Escape or right click leave)"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			const FName TypeName(Args.IsEmpty() ? TEXT("House") : *Args[0]);
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				Controller->BeginPlacement(TypeName);
			}
		}));

	FAutoConsoleCommand BuildClickCommand(
		TEXT("hol.Build.Click"),
		TEXT("hol.Build.Click [shift]: a left click in placement mode, where the ghost is (with Shift: stays in the mode)"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			const bool bKeep = !Args.IsEmpty() && Args[0] == TEXT("shift");
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				Controller->ClickPlacement(bKeep);
			}
		}));

	/** J7a.6 (quick_check "net"): a ground point given in the frame of the player's main centre (or an enemy's), as hol.Build.PlaceNear. */
	bool GetPointNear(const AHOLPlayerController& Controller, const TArray<FString>& Args, FVector& OutPoint)
	{
		return Args.Num() >= 2 && UHOLControllerCommandLibrary::PointNearFor(Controller, FCString::Atod(*Args[0]), FCString::Atod(*Args[1]), Args.Num() >= 3 && Args[2] == TEXT("enemy"), OutPoint);
	}

	FAutoConsoleCommand CameraFocusNearCommand(
		TEXT("hol.Camera.FocusNear"),
		TEXT("hol.Camera.FocusNear <Dx> <Dy> [enemy]: puts the camera above the player's main centre (or an enemy's) plus (Dx, Dy) cm in its frame (scripted checks)"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				FVector Point;
				if (GetPointNear(*Controller, Args, Point) && Controller->GetRTSCamera())
				{
					Controller->GetRTSCamera()->SetFocus(Point);
					UE_LOG(LogHOLMatch, Display, TEXT("Camera near: (%.0f, %.0f)"), Point.X, Point.Y);
				}
			}
		}));

	/** hol.Select.AttackMove in the scenarios' frame (step O: attack-move on a building without a direct order). */
	FAutoConsoleCommand AttackMoveNearCommand(
		TEXT("hol.Select.AttackMoveNear"),
		TEXT("hol.Select.AttackMoveNear <Dx> <Dy> [enemy]: the grid's attack-move (Q) then a left click at the player's main centre (or an enemy's) plus (Dx, Dy) cm in its frame"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			for (AHOLPlayerController* Controller : GetLocalControllers())
			{
				FVector Point;
				FVector2D Fraction;
				if (!GetPointNear(*Controller, Args, Point) || !ProjectGroundPoint(*Controller, Point.X, Point.Y, Fraction))
				{
					UE_LOG(LogHOLMatch, Warning, TEXT("hol.Select.AttackMoveNear: the point is not on the screen"));
					continue;
				}
				UE_LOG(LogHOLMatch, Display, TEXT("Attack-move near the centre at (%.0f, %.0f)"), Point.X, Point.Y);
				Controller->AttackMoveAt(Fraction, false);
			}
		}));

	const TCHAR* DescribeState(const EHOLConstructionState State)
	{
		switch (State)
		{
		case EHOLConstructionState::Foundation: return TEXT("foundation");
		case EHOLConstructionState::UnderConstruction: return TEXT("under construction");
		default: return TEXT("finished");
		}
	}

	FAutoConsoleCommand BuildReportCommand(
		TEXT("hol.Build.Report"),
		TEXT("hol.Build.Report: logs the local player's stock and every building known here, its state and place"),
		FConsoleCommandDelegate::CreateLambda([]()
		{
			for (const AHOLPlayerController* Controller : GetLocalControllers())
			{
				const AHOLPlayerState* PlayerState = Controller->GetHOLPlayerState();
				TArray<FString> Buildings;
				for (FHOLBuildingIterator It(Controller->GetWorld()); It; ++It)
				{
					const bool bOwn = PlayerState && It->GetOwnerPlayer() == PlayerState->GetPlayerIndex();
					// A site's progress (J6a.4), as this machine knows it (its work replicated).
					const FString Progress = It->GetConstructionState() == EHOLConstructionState::UnderConstruction
						? FString::Printf(TEXT(" %d%%"), FMath::FloorToInt32(It->GetProgress() * 100.f)) : FString();
					Buildings.Add(FString::Printf(TEXT("%s of slot %d (%s) %s%s at (%.0f, %.0f)"), *It->GetTypeName().ToString(), It->GetOwnerPlayer(),
						bOwn ? TEXT("own") : TEXT("other"), DescribeState(It->GetConstructionState()), *Progress, It->GetActorLocation().X, It->GetActorLocation().Y));
				}
				Buildings.Sort();
				UE_LOG(LogHOLMatch, Display, TEXT("Build report: %s; %d buildings [%s]"), PlayerState ? *PlayerState->DescribeEconomy() : TEXT("no player state"),
					Buildings.Num(), *FString::Join(Buildings, TEXT("; ")));
			}
		}));




	/** T3/T5: what the local players have researched and what it gives, for the scripted checks. */
	FAutoConsoleCommand TechnologyReportCommand(
		TEXT("hol.Tech.Report"),
		TEXT("hol.Tech.Report: logs the technologies the local player has researched and the percent they give to each gathering"),
		FConsoleCommandDelegate::CreateLambda([]()
		{
			for (const AHOLPlayerController* Controller : GetLocalControllers())
			{
				const AHOLPlayerState* PlayerState = Controller->GetHOLPlayerState();
				if (!PlayerState)
				{
					continue;
				}
				TArray<FString> Names;
				for (const FName Name : PlayerState->GetTechnologies().Done)
				{
					Names.Add(Name.ToString());
				}
				UE_LOG(LogHOLMatch, Display, TEXT("Technology report: slot %d researched [%s], gathering food +%d%% wood +%d%% stone +%d%% gold +%d%%"),
					PlayerState->GetPlayerIndex(), *FString::Join(Names, TEXT(", ")),
					PlayerState->GetTechnologyBonusPercent(HOLTechnology::GetGatherStat(EHOLResource::Food)),
					PlayerState->GetTechnologyBonusPercent(HOLTechnology::GetGatherStat(EHOLResource::Wood)),
					PlayerState->GetTechnologyBonusPercent(HOLTechnology::GetGatherStat(EHOLResource::Stone)),
					PlayerState->GetTechnologyBonusPercent(HOLTechnology::GetGatherStat(EHOLResource::Gold)));
				// Every player state as it reached this machine (the research is replicated to its owner alone, COND_OwnerOnly):
				// "Technology state slot 1 local: researched [..]", "... other: researched []" for the others.
				if (const AGameStateBase* GameState = Controller->GetWorld() ? Controller->GetWorld()->GetGameState() : nullptr)
				{
					for (const APlayerState* Other : GameState->PlayerArray)
					{
						if (const AHOLPlayerState* OtherState = Cast<AHOLPlayerState>(Other))
						{
							TArray<FString> OtherNames;
							for (const FName Name : OtherState->GetTechnologies().Done)
							{
								OtherNames.Add(Name.ToString());
							}
							UE_LOG(LogHOLMatch, Display, TEXT("Technology state slot %d %s: researched [%s]"), OtherState->GetPlayerIndex(),
								OtherState == PlayerState ? TEXT("local") : TEXT("other"), *FString::Join(OtherNames, TEXT(", ")));
						}
					}
				}
			}
		}));












	/** For the scripted checks (D257): the delay lets a command given at start-up report once the match runs. */
	FAutoConsoleCommand ReportCommand(
		TEXT("hol.Camera.Report"),
		TEXT("hol.Camera.Report [DelaySeconds=0]: logs the focus and height of the local player's RTS camera"),
		FConsoleCommandWithArgsDelegate::CreateLambda([](const TArray<FString>& Args)
		{
			const float Delay = Args.Num() > 0 ? FCString::Atof(*Args[0]) : 0.f;
			FTSTicker::GetCoreTicker().AddTicker(FTickerDelegate::CreateLambda([](float)
			{
				ReportCameras();
				return false;
			}), Delay);
		}));
}

void AHOLPlayerController::ClientSetHUD_Implementation(const TSubclassOf<AHUD> NewHUDClass)
{
	UClass* MatchHUDClass = StaticLoadClass(AHUD::StaticClass(), nullptr, UE::HeroesOfLiberty::Player::MatchHUDClassPath,
		nullptr, LOAD_Quiet | LOAD_NoWarn);
	Super::ClientSetHUD_Implementation(MatchHUDClass ? MatchHUDClass : NewHUDClass.Get());
}

AHOLPlayerController::AHOLPlayerController()
{
	bShowMouseCursor = true;
	// No pawn to follow: the view stays on the RTS camera.
	bAutoManageActiveCameraTarget = false;
}

void AHOLPlayerController::BeginPlay()
{
	using namespace UE::HeroesOfLiberty::Player;

	Super::BeginPlay();
	// A change of selection closes the chosen age (the user's 1st trial of G.1).
	OnSelectionChanged.AddWeakLambda(this, [this]()
	{
		SetChosenAge(HOLCommandGrid::GetChosenAgeAfter(ChosenAge, EHOLAgeEvent::SelectionChanged));
		// No soldier left to give the attack-move to (A.2): its mode ends, and its red cursor with it.
		if ((IsAttackMoveArmed() || IsPatrolArmed()) && GetOwnSelectedSoldiers().IsEmpty())
		{
			SetArmedMode(-1, 0.0, 0);
		}
		// No hero commanded any more (J8c.4): no banner to plant.
		if (IsBannerArmed() && GetCommandHero() == 0)
		{
			SetArmedMode(-1, 0.0, 0);
		}
	});
	if (!IsLocalController())
	{
		return;
	}
	// The red attack cursor of the attack-move mode (A.2), a Slate widget: no asset.
	if (UGameViewportClient* Viewport = GetWorld()->GetGameViewport())
	{
		Viewport->SetSoftwareCursorWidget(EMouseCursor::Crosshairs, HOLAttackCursor::Make());
	}

	if (UEnhancedInputLocalPlayerSubsystem* Input = ULocalPlayer::GetSubsystem<UEnhancedInputLocalPlayerSubsystem>(GetLocalPlayer()))
	{
		if (UInputMappingContext* Context = LoadObject<UInputMappingContext>(nullptr, MappingContextPath))
		{
			Input->AddMappingContext(Context, 0);
		}
		else
		{
			UE_LOG(LogHOLMatch, Error, TEXT("Game keys missing (%s): run Tools/Editor/make_game_input.py"), MappingContextPath);
		}
	}

	// Local only, never replicated (D255).
	FActorSpawnParameters Params;
	Params.Owner = this;
	RTSCamera = GetWorld()->SpawnActor<AHOLRTSCamera>(Params);
	if (const AHOLMapBounds* Bounds = AHOLMapBounds::Find(GetWorld()))
	{
		RTSCamera->SetArea(Bounds->GetArea());
	}
	else
	{
		UE_LOG(LogHOLMatch, Warning, TEXT("No map bounds (AHOLMapBounds): the camera is not bounded"));
	}
	SetViewTarget(RTSCamera);

	SelectionMarkers = GetWorld()->SpawnActor<AHOLSelectionMarkers>(Params);
	SelectionMarkers->Init(this);

	FInputModeGameAndUI InputMode;
	InputMode.SetLockMouseToViewportBehavior(EMouseLockMode::DoNotLock);
	InputMode.SetHideCursorDuringCapture(false);
	SetInputMode(InputMode);

	TryPlaceCamera();
}

void AHOLPlayerController::SetupInputComponent()
{
	using namespace UE::HeroesOfLiberty::Player;

	Super::SetupInputComponent();
	UEnhancedInputComponent* Input = Cast<UEnhancedInputComponent>(InputComponent);
	if (!Input)
	{
		return;
	}
	const TPair<const TCHAR*, FVector2D> PanActions[] = {
		{ TEXT("IA_Camera_Left"), FVector2D(-1.0, 0.0) },
		{ TEXT("IA_Camera_Right"), FVector2D(1.0, 0.0) },
		{ TEXT("IA_Camera_Up"), FVector2D(0.0, 1.0) },
		{ TEXT("IA_Camera_Down"), FVector2D(0.0, -1.0) },
	};
	for (const TPair<const TCHAR*, FVector2D>& Pan : PanActions)
	{
		if (const UInputAction* Action = LoadAction(Pan.Key))
		{
			Input->BindAction(Action, ETriggerEvent::Triggered, this, &AHOLPlayerController::HandlePan, Pan.Value);
		}
	}
	if (const UInputAction* Zoom = LoadAction(TEXT("IA_Camera_Zoom")))
	{
		Input->BindAction(Zoom, ETriggerEvent::Triggered, this, &AHOLPlayerController::HandleZoom);
	}
	if (const UInputAction* Drag = LoadAction(TEXT("IA_Camera_Drag")))
	{
		Input->BindAction(Drag, ETriggerEvent::Started, this, &AHOLPlayerController::HandleDragStarted);
		Input->BindAction(Drag, ETriggerEvent::Completed, this, &AHOLPlayerController::HandleDragCompleted);
	}
	if (const UInputAction* Select = LoadAction(TEXT("IA_Select")))
	{
		Input->BindAction(Select, ETriggerEvent::Started, this, &AHOLPlayerController::HandleSelectStarted);
		Input->BindAction(Select, ETriggerEvent::Completed, this, &AHOLPlayerController::HandleSelectCompleted);
	}
	if (const UInputAction* SelectAdd = LoadAction(TEXT("IA_SelectAdd")))
	{
		Input->BindAction(SelectAdd, ETriggerEvent::Started, this, &AHOLPlayerController::HandleSelectAdd, true);
		Input->BindAction(SelectAdd, ETriggerEvent::Completed, this, &AHOLPlayerController::HandleSelectAdd, false);
	}
	if (const UInputAction* Order = LoadAction(TEXT("IA_Order")))
	{
		Input->BindAction(Order, ETriggerEvent::Started, this, &AHOLPlayerController::HandleOrder);
		Input->BindAction(Order, ETriggerEvent::Completed, this, &AHOLPlayerController::HandleOrderCompleted);
	}
	if (const UInputAction* Deselect = LoadAction(TEXT("IA_Deselect")))
	{
		Input->BindAction(Deselect, ETriggerEvent::Started, this, &AHOLPlayerController::HandleDeselect);
	}
	if (const UInputAction* NextIdle = LoadAction(TEXT("IA_NextIdle")))
	{
		Input->BindAction(NextIdle, ETriggerEvent::Started, this, &AHOLPlayerController::HandleNextIdle);
	}
	// F1, F2, F3 (D30): the player's military, economic, technological buildings; F4: his hero (J8a-Q4).
	const TPair<const TCHAR*, EHOLBuildingCategory> CategoryKeys[] = { { TEXT("IA_MilitaryBuildings"), EHOLBuildingCategory::Military },
		{ TEXT("IA_EconomicBuildings"), EHOLBuildingCategory::Economic }, { TEXT("IA_TechnologicalBuildings"), EHOLBuildingCategory::Technological } };
	for (const TPair<const TCHAR*, EHOLBuildingCategory>& CategoryKey : CategoryKeys)
	{
		if (const UInputAction* Action = LoadAction(CategoryKey.Key))
		{
			Input->BindAction(Action, ETriggerEvent::Started, this, &AHOLPlayerController::HandleCategoryKey, CategoryKey.Value);
		}
	}
	if (const UInputAction* HeroKey = LoadAction(TEXT("IA_Hero")))
	{
		Input->BindAction(HeroKey, ETriggerEvent::Started, this, &AHOLPlayerController::HandleHeroKey);
	}
	// Tab (the user's 2nd trial of J6a.5): the next subgroup of a group of buildings.
	if (const UInputAction* NextSubgroup = LoadAction(TEXT("IA_NextSubgroup")))
	{
		Input->BindAction(NextSubgroup, ETriggerEvent::Started, this, &AHOLPlayerController::HandleSubgroupKey);
	}
	for (int32 Cell = 0; Cell < NumGridCells; ++Cell)
	{
		if (const UInputAction* GridKey = LoadAction(*FString::Printf(TEXT("IA_Grid_%02d"), Cell)))
		{
			Input->BindAction(GridKey, ETriggerEvent::Started, this, &AHOLPlayerController::HandleGridKey, Cell);
		}
	}
	for (int32 Group = 0; Group < NumControlGroups; ++Group)
	{
		if (const UInputAction* GroupKey = LoadAction(*FString::Printf(TEXT("IA_Group_%d"), Group)))
		{
			Input->BindAction(GroupKey, ETriggerEvent::Started, this, &AHOLPlayerController::HandleGroupKey, Group);
		}
	}
}

void AHOLPlayerController::PlayerTick(const float DeltaTime)
{
	// Input first (the bindings fill KeyPan), then the camera.
	Super::PlayerTick(DeltaTime);
	// Enter: a test scenario's continue key (waitkey, HOLTestSequence.cpp); free in game (IMC_UI's Enter is the menus').
	// Read from the viewport's key state, nothing bound nor consumed: the console open or a focused menu keeps it.
	if (IsLocalController() && WasInputKeyJustPressed(EKeys::Enter))
	{
		HandleContinueKey();
	}
	// Backspace: a compare scenario's previous option (rule 15 of « Qualité des essais », HOLTestSequence.cpp); read like Enter, nothing bound.
	if (IsLocalController() && WasInputKeyJustPressed(EKeys::BackSpace))
	{
		HOLTestHooks::PressBackKey();
	}
	// The red attack cursor while Q waits for its point (A.2): every way out of the mode brings the arrow back.
	const EMouseCursor::Type Cursor = GetWantedMouseCursor();
	if (IsLocalController() && CurrentMouseCursor != Cursor)
	{
		CurrentMouseCursor = Cursor;
		if (FSlateApplication::IsInitialized())
		{
			FSlateApplication::Get().QueryCursor();
		}
	}
	if (!RTSCamera)
	{
		return;
	}
	if (!bCameraPlaced)
	{
		TryPlaceCamera();
	}
	if (IsInputFrozen())
	{
		// P5 (D513): the camera holds still while the match is paused (neither drag, keys nor the screen's edge).
		bDragging = false;
	}
	else if (bDragging)
	{
		UpdateDrag();
	}
	else
	{
		RTSCamera->Pan(KeyPan + GetEdgeScroll(), DeltaTime, UE::HeroesOfLiberty::Player::GetSpeedSetting());
	}
	KeyPan = FVector2D::ZeroVector;

	if (IsPlacing())
	{
		UpdatePlacementGhost();
	}

	SincePurge += DeltaTime;
	if (SincePurge >= UE::HeroesOfLiberty::Player::SelectionPurgeInterval)
	{
		SincePurge = 0.f;
		TArray<FHOLUnitView> Views;
		HOLUnitView::Gather(*GetWorld(), Views);
		PurgeSelection(Views);
		UpdateIdleWorkers(Views);
	}
}

void AHOLPlayerController::TryPlaceCamera()
{
	const AHOLPlayerState* HOLPlayerState = GetPlayerState<AHOLPlayerState>();
	const int32 Slot = HOLPlayerState ? HOLPlayerState->GetPlayerIndex() : INDEX_NONE;
	if (!RTSCamera || Slot == INDEX_NONE)
	{
		return;
	}
	// TC3: a client waits for the configuration of the launch, which gives its slot's place (drawn at the launch).
	const AHOLGameState* HOLGameState = GetWorld() ? GetWorld()->GetGameState<AHOLGameState>() : nullptr;
	if (GetNetMode() == NM_Client && (!HOLGameState || !HOLGameState->HasStartPlaces()))
	{
		return;
	}
	bCameraPlaced = true;
	const AHOLStartSlot* Start = AHOLStartSlot::FindForSlot(GetWorld(), Slot);
	if (!Start)
	{
		UE_LOG(LogHOLMatch, Warning, TEXT("No start for slot %d in this map: the camera stays where it is"), Slot);
		return;
	}
	const FVector Ground = Start->GetMainCentreLocation();
	RTSCamera->SetFocus(Ground);
	UE_LOG(LogHOLMatch, Display, TEXT("Camera above the start of slot %d (%.0f, %.0f)"), Slot, Ground.X, Ground.Y);
}

bool AHOLPlayerController::GetCursorFraction(FVector2D& OutFraction) const
{
	const FString TestCursor = UE::HeroesOfLiberty::Player::CVarTestCursor.GetValueOnGameThread();
	FString X, Y;
	if (TestCursor.Split(TEXT(" "), &X, &Y))
	{
		OutFraction = FVector2D(FCString::Atod(*X), FCString::Atod(*Y));
		return true;
	}
	// The real cursor scrolls only while the game window is the one in front, and only from inside it.
	const ULocalPlayer* LocalPlayer = GetLocalPlayer();
	const FViewport* Viewport = LocalPlayer && LocalPlayer->ViewportClient ? LocalPlayer->ViewportClient->Viewport : nullptr;
	int32 SizeX = 0, SizeY = 0;
	float MouseX = 0.f, MouseY = 0.f;
	GetViewportSize(SizeX, SizeY);
	if (!Viewport || !Viewport->IsForegroundWindow() || SizeX <= 0 || SizeY <= 0 || !GetMousePosition(MouseX, MouseY))
	{
		return false;
	}
	OutFraction = FVector2D(MouseX / SizeX, MouseY / SizeY);
	return OutFraction.X >= 0.0 && OutFraction.X <= 1.0 && OutFraction.Y >= 0.0 && OutFraction.Y <= 1.0;
}

FVector2D AHOLPlayerController::GetEdgeScroll() const
{
	using namespace UE::HeroesOfLiberty::Player;

	const UHOLGameUserSettings* Settings = UHOLGameUserSettings::Get();
	FVector2D Cursor;
	const bool bScriptedCursor = !CVarTestCursor.GetValueOnGameThread().IsEmpty();
	if ((Settings && !AHOLRTSCamera::IsEdgeScrollWanted(Settings->IsEdgeScrollEnabled(), bScriptedCursor)) || !GetCursorFraction(Cursor))
	{
		return FVector2D::ZeroVector;
	}
	// Screen Y grows downwards, the pan's Y upwards.
	const FVector2D Pan(Cursor.X <= EdgeMargin ? -1.0 : Cursor.X >= 1.0 - EdgeMargin ? 1.0 : 0.0,
		Cursor.Y <= EdgeMargin ? 1.0 : Cursor.Y >= 1.0 - EdgeMargin ? -1.0 : 0.0);
	if (!Pan.IsZero())
	{
		// ELROND-1950 diagnostic: names what drives a non-zero edge pan (foreground window, real cursor fraction, scripted cursor).
		const ULocalPlayer* LocalPlayer = GetLocalPlayer();
		const FViewport* Viewport = LocalPlayer && LocalPlayer->ViewportClient ? LocalPlayer->ViewportClient->Viewport : nullptr;
		UE_LOG(LogHOLMatch, Display, TEXT("EdgeScroll: pan (%.0f, %.0f) cursor fraction (%.3f, %.3f) IsForegroundWindow %d bScriptedCursor %d TestCursor '%s' EdgeScrollSetting %d"),
			Pan.X, Pan.Y, Cursor.X, Cursor.Y, Viewport && Viewport->IsForegroundWindow() ? 1 : 0, bScriptedCursor ? 1 : 0,
			*CVarTestCursor.GetValueOnGameThread(), Settings && Settings->IsEdgeScrollEnabled() ? 1 : 0);
	}
	return Pan;
}

void AHOLPlayerController::HandlePan(const FInputActionValue& Value, const FVector2D Direction)
{
	if (IsInputFrozen())
	{
		return;
	}
	KeyPan += Direction;
}

void AHOLPlayerController::HandleZoom(const FInputActionValue& Value)
{
	if (IsInputFrozen())
	{
		return;
	}
	if (RTSCamera)
	{
		RTSCamera->Zoom(Value.Get<float>());
	}
}

void AHOLPlayerController::HandleDragStarted()
{
	if (IsInputFrozen())
	{
		return;
	}
	FVector Origin, Direction;
	bDragging = RTSCamera && DeprojectMousePositionToWorld(Origin, Direction) && RTSCamera->GetGroundPoint(Origin, Direction, DragAnchor);
}

void AHOLPlayerController::HandleDragCompleted()
{
	bDragging = false;
}

AHOLBuilding* AHOLPlayerController::FindBuildingAt(const FVector2D& ViewportFraction) const
{
	int32 SizeX = 0, SizeY = 0;
	GetViewportSize(SizeX, SizeY);
	FVector Origin, Direction;
	if (SizeX <= 0 || SizeY <= 0
		|| !DeprojectScreenPositionToWorld(ViewportFraction.X * SizeX, ViewportFraction.Y * SizeY, Origin, Direction))
	{
		return nullptr;
	}
	// The selection channel: only the pieces of buildings block it (D262).
	FHitResult Hit;
	const FCollisionQueryParams Params(SCENE_QUERY_STAT(HOLSelection), /*bTraceComplex*/ false);
	GetWorld()->LineTraceSingleByChannel(Hit, Origin, Origin + Direction * UE::HeroesOfLiberty::Player::SelectionTraceLength,
		HOLCollision::Selection, Params);
	return Cast<AHOLBuilding>(Hit.GetActor());
}

FVector2D AHOLPlayerController::ToPixels(const FVector2D& ViewportFraction) const
{
	int32 SizeX = 0, SizeY = 0;
	GetViewportSize(SizeX, SizeY);
	return FVector2D(ViewportFraction.X * SizeX, ViewportFraction.Y * SizeY);
}

void AHOLPlayerController::GatherPickCandidates(const bool bOwnOnly, TArray<FHOLPickCandidate>& OutCandidates, TArray<uint32>& OutUnitIds,
	const bool bHostileOnly) const
{
	using namespace UE::HeroesOfLiberty::Player;

	OutCandidates.Reset();
	OutUnitIds.Reset();
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	if ((bOwnOnly || bHostileOnly) && !HOLPlayerState)
	{
		return;
	}
	FVector CameraLocation;
	FRotator CameraRotation;
	GetPlayerViewPoint(CameraLocation, CameraRotation);
	const FVector CameraRight = FRotationMatrix(CameraRotation).GetUnitAxis(EAxis::Y);
	// Allied combat: a target is a unit of another camp (an ally's is not, as my own).
	const FHOLCampTable Camps = bHostileOnly ? FHOLCampTable::FromWorld(GetWorld()) : FHOLCampTable();

	// F7 (D381): a unit out of sight of the player's camp is neither drawn nor picked.
	const UHOLVisionSubsystem* Vision = GetWorld()->GetSubsystem<UHOLVisionSubsystem>();
	const int32 ViewerSlot = HOLPlayerState ? HOLPlayerState->GetPlayerIndex() : INDEX_NONE;
	TArray<FHOLUnitView> Views;
	HOLUnitView::Gather(*GetWorld(), Views);
	for (const FHOLUnitView& View : Views)
	{
		if ((bOwnOnly && View.OwnerPlayer != HOLPlayerState->GetPlayerIndex())
			|| (bHostileOnly && !Camps.AreHostile(View.OwnerPlayer, HOLPlayerState->GetPlayerIndex()))
			|| (Vision && !Vision->IsUnitShown(ViewerSlot, View.OwnerPlayer, View.Location)))
		{
			continue;
		}
		// Feet, top of the head and one side of the body, as drawn: a unit behind the camera is not on the screen.
		FHOLPickCandidate Candidate;
		FVector2D Side;
		const FVector Head = View.Location + FVector(0.0, 0.0, PickBodyHeight * View.MeshScale);
		if (!ProjectWorldLocationToScreen(View.Location, Candidate.Foot) || !ProjectWorldLocationToScreen(Head, Candidate.Head)
			|| !ProjectWorldLocationToScreen(View.Location + CameraRight * (View.Radius * PickWidthFactor), Side))
		{
			continue;
		}
		Candidate.HalfWidth = FVector2D::Distance(Candidate.Foot, Side);
		Candidate.Depth = FVector::Distance(CameraLocation, View.Location);
		OutCandidates.Add(Candidate);
		OutUnitIds.Add(View.UnitId);
	}
}

bool AHOLPlayerController::IsPickableSource(const FHOLSourceTypeRow& Type)
{
	// IA1.2 F7: a linked source (a farm field) has no shape of its own: its building is clicked.
	return !Type.Linked;
}

int32 AHOLPlayerController::FindSourceAt(const FVector2D& ViewportFraction) const
{
	const UHOLSourceSubsystem* Sources = GetWorld()->GetSubsystem<UHOLSourceSubsystem>();
	if (!Sources)
	{
		return INDEX_NONE;
	}
	FVector CameraLocation;
	FRotator CameraRotation;
	GetPlayerViewPoint(CameraLocation, CameraRotation);
	const FVector CameraRight = FRotationMatrix(CameraRotation).GetUnitAxis(EAxis::Y);
	// Each source as drawn, a body from the ground to its top (the picking of the units, D288).
	TArray<FHOLPickCandidate> Candidates;
	TArray<int32> Indices;
	const TArray<FHOLSource>& All = Sources->GetSources();
	for (int32 Index = 0; Index < All.Num(); ++Index)
	{
		const FHOLSource& Source = All[Index];
		const FHOLSourceTypeRow* Type = Source.IsStanding() ? Sources->GetType(Source.TypeIndex) : nullptr;
		// IA1.2 F7: a farm field is never clicked, its farm is.
		if (!Type || !IsPickableSource(*Type))
		{
			continue;
		}
		FHOLPickCandidate Candidate;
		FVector2D Side;
		if (!ProjectWorldLocationToScreen(Source.Location, Candidate.Foot)
			|| !ProjectWorldLocationToScreen(Source.Location + FVector(0., 0., Type->Height), Candidate.Head)
			|| !ProjectWorldLocationToScreen(Source.Location + CameraRight * AHOLSourceField::GetDrawnRadius(*Type), Side))
		{
			continue;
		}
		Candidate.HalfWidth = FVector2D::Distance(Candidate.Foot, Side);
		Candidate.Depth = FVector::Distance(CameraLocation, Source.Location);
		Candidates.Add(Candidate);
		Indices.Add(Index);
	}
	const int32 Picked = HOLUnitPicking::PickAt(Candidates, ToPixels(ViewportFraction));
	return Indices.IsValidIndex(Picked) ? Indices[Picked] : INDEX_NONE;
}

uint32 AHOLPlayerController::FindUnitAt(const FVector2D& ViewportFraction) const
{
	TArray<FHOLPickCandidate> Candidates;
	TArray<uint32> UnitIds;
	GatherPickCandidates(/*bOwnOnly*/ false, Candidates, UnitIds);
	const int32 Index = HOLUnitPicking::PickAt(Candidates, ToPixels(ViewportFraction));
	return UnitIds.IsValidIndex(Index) ? UnitIds[Index] : 0;
}

uint32 AHOLPlayerController::FindTargetAt(const FVector2D& ViewportFraction, bool& bOutDirect) const
{
	using namespace UE::HeroesOfLiberty::Player;

	bOutDirect = false;
	TArray<FHOLPickCandidate> Candidates;
	TArray<uint32> UnitIds;
	GatherPickCandidates(/*bOwnOnly*/ false, Candidates, UnitIds, /*bHostileOnly*/ true);
	int32 SizeX = 0, SizeY = 0;
	GetViewportSize(SizeX, SizeY);
	const double Margin = HOLUnitPicking::GetScaledMargin(FMath::Max(static_cast<double>(TargetMargin), 0.), SizeY);
	const int32 Index = HOLUnitPicking::PickNear(Candidates, ToPixels(ViewportFraction), Margin, bOutDirect);
	return UnitIds.IsValidIndex(Index) ? UnitIds[Index] : 0;
}

uint32 AHOLPlayerController::FindAllyAt(const FVector2D& ViewportFraction, TConstArrayView<uint32> Excluded, const bool bSkipOwn) const
{
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	if (!HOLPlayerState)
	{
		return 0;
	}
	TArray<FHOLPickCandidate> Candidates;
	TArray<uint32> UnitIds;
	GatherPickCandidates(/*bOwnOnly*/ false, Candidates, UnitIds);
	const FHOLCampTable Camps = FHOLCampTable::FromWorld(GetWorld());
	TArray<FHOLAllyCandidate> Allies;
	for (int32 Index = 0; Index < Candidates.Num(); ++Index)
	{
		// A unit that cannot be read counts as hostile: never taken (the indices stay those of UnitIds).
		FHOLUnitView View;
		FHOLAllyCandidate Ally;
		Ally.Pick = Candidates[Index];
		Ally.UnitId = UnitIds[Index];
		Ally.bHostile = !HOLUnitView::Find(*GetWorld(), UnitIds[Index], View) || Camps.AreHostile(View.OwnerPlayer, HOLPlayerState->GetPlayerIndex());
		Ally.bNeutral = View.OwnerPlayer == FHOLMatchConfig::NeutralOwner;
		Ally.bOwn = View.OwnerPlayer == HOLPlayerState->GetPlayerIndex();
		Allies.Add(Ally);
	}
	// A heal takes any ally or own unit; a follow with hol.Follow.OwnUnits 0 skips the own ones (bSkipOwn, HOLUnitPicking::PickFollowAt).
	const int32 Index = HOLUnitPicking::PickFollowAt(Allies, Excluded, ToPixels(ViewportFraction), !bSkipOwn);
	return UnitIds.IsValidIndex(Index) ? UnitIds[Index] : 0;
}

TArray<uint32> AHOLPlayerController::GetOwnSelectedUnits() const
{
	TArray<uint32> Own;
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	if (SelectedUnits.IsEmpty() || !HOLPlayerState)
	{
		return Own;
	}
	TArray<FHOLUnitView> Views;
	HOLUnitView::Gather(*GetWorld(), Views);
	for (const FHOLUnitView& View : Views)
	{
		if (View.OwnerPlayer == HOLPlayerState->GetPlayerIndex() && SelectedUnits.Contains(View.UnitId))
		{
			Own.Add(View.UnitId);
		}
	}
	return Own;
}

void AHOLPlayerController::SelectAt(const FVector2D& ViewportFraction, const bool bAdd)
{
	// A unit before a building (D288): it stands in front of the building's base.
	const uint32 UnitId = FindUnitAt(ViewportFraction);
	if (UnitId == 0)
	{
		// Shift on nothing keeps the units taken so far.
		if (!bAdd || SelectedUnits.IsEmpty())
		{
			AHOLBuilding* Building = FindBuildingAt(ViewportFraction);
			const int32 SourceIndex = Building ? INDEX_NONE : FindSourceAt(ViewportFraction);
			if (SourceIndex != INDEX_NONE)
			{
				SetSourceSelection(SourceIndex);
			}
			else
			{
				SetSelection(Building);
			}
		}
		return;
	}
	// Shift (D.2): the first side of the selection and the unit wins (own > ally > enemy > neutral): an enemy is never
	// added to the player's own units; of the selection's side, it is added, or removed when it already is selected.
	TMap<uint32, EHOLSelectionSide> SideOf;
	TArray<uint32> Selected;
	EHOLSelectionSide SelectedSide = EHOLSelectionSide::Neutral;
	GatherSelectionSides(SideOf, Selected, SelectedSide);
	const EHOLSelectionSide* Side = SideOf.Find(UnitId);
	TArray<uint32> Units;
	HOLUnitPicking::CombineClick(Selected, SelectedSide, UnitId, Side ? *Side : EHOLSelectionSide::Enemy, bAdd, Units);
	SetUnitSelection(MoveTemp(Units));
}

void AHOLPlayerController::GatherSelectionSides(TMap<uint32, EHOLSelectionSide>& OutSideOf, TArray<uint32>& OutSelected,
	EHOLSelectionSide& OutSelectedSide) const
{
	OutSideOf.Reset();
	OutSelected.Reset();
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	const int32 LocalPlayer = HOLPlayerState ? HOLPlayerState->GetPlayerIndex() : INDEX_NONE;
	// D.3: the camps of the match's configuration (the game state's, replicated): a slot of the player's team is an ally.
	const AHOLGameState* GameState = GetWorld()->GetGameState<AHOLGameState>();
	const FHOLMatchConfig Config = GameState ? GameState->GetLaunchConfig() : FHOLMatchConfig::MakeDefault();
	TArray<FHOLUnitView> Views;
	HOLUnitView::Gather(*GetWorld(), Views);
	for (const FHOLUnitView& View : Views)
	{
		OutSideOf.Add(View.UnitId, HOLUnitPicking::GetSide(Config, View.OwnerPlayer, LocalPlayer));
	}
	TArray<EHOLSelectionSide> SelectedSides;
	for (const uint32 Id : SelectedUnits)
	{
		if (const EHOLSelectionSide* Side = OutSideOf.Find(Id))
		{
			OutSelected.Add(Id);
			SelectedSides.Add(*Side);
		}
	}
	HOLUnitPicking::GetTopSide(SelectedSides, OutSelectedSide);
}

void AHOLPlayerController::SelectSameTypeAt(const FVector2D& ViewportFraction, const bool bAdd)
{
	TArray<FHOLPickCandidate> Candidates;
	TArray<uint32> UnitIds;
	GatherPickCandidates(/*bOwnOnly*/ false, Candidates, UnitIds);
	const int32 Clicked = HOLUnitPicking::PickAt(Candidates, ToPixels(ViewportFraction));
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	TArray<FHOLUnitView> Views;
	HOLUnitView::Gather(*GetWorld(), Views);
	TMap<uint32, const FHOLUnitView*> ById;
	for (const FHOLUnitView& View : Views)
	{
		ById.Add(View.UnitId, &View);
	}
	TArray<FHOLTypedPickCandidate> Typed;
	for (int32 Index = 0; Index < Candidates.Num(); ++Index)
	{
		const FHOLUnitView* const* View = ById.Find(UnitIds[Index]);
		FHOLTypedPickCandidate& Candidate = Typed.AddDefaulted_GetRef();
		Candidate.Pick = Candidates[Index];
		Candidate.TypeName = View ? (*View)->TypeName : NAME_None;
		Candidate.bOwn = View && HOLPlayerState && (*View)->OwnerPlayer == HOLPlayerState->GetPlayerIndex();
		Candidate.OwnerPlayer = View ? (*View)->OwnerPlayer : INDEX_NONE;
	}
	// Not on a unit known here (a building, nothing): a single click.
	if (!Typed.IsValidIndex(Clicked) || !ById.Contains(UnitIds[Clicked]))
	{
		SelectAt(ViewportFraction, bAdd);
		return;
	}
	int32 SizeX = 0, SizeY = 0;
	GetViewportSize(SizeX, SizeY);
	TArray<int32> Indices;
	HOLUnitPicking::PickSameTypeOnScreen(Typed, Clicked, FVector2D(SizeX, SizeY), Indices);
	// The player's own units of its type, or (D.2) its owner's, another player's. Shift adds them to the selection of
	// their side (as before, never removing them), the first side of the whole kept: enemies never join own units.
	TMap<uint32, EHOLSelectionSide> SideOf;
	TArray<uint32> Selected;
	EHOLSelectionSide SelectedSide = EHOLSelectionSide::Neutral;
	GatherSelectionSides(SideOf, Selected, SelectedSide);
	TArray<uint32> Picked;
	TArray<EHOLSelectionSide> PickedSides;
	for (const int32 Index : Indices)
	{
		Picked.Add(UnitIds[Index]);
		PickedSides.Add(SideOf.FindRef(UnitIds[Index], EHOLSelectionSide::Enemy));
	}
	TArray<uint32> Units;
	HOLUnitPicking::CombineBox(Selected, SelectedSide, Picked, PickedSides, bAdd, Units, /*bRemoveWhenAll*/ false);
	UE_LOG(LogHOLMatch, Display, TEXT("Select: %d units of type %s of slot %d on the screen"), Indices.Num(), *Typed[Clicked].TypeName.ToString(),
		Typed[Clicked].OwnerPlayer);
	SetUnitSelection(MoveTemp(Units));
}

void AHOLPlayerController::SelectInBox(const FVector2D& CornerA, const FVector2D& CornerB, const bool bAdd)
{
	// Every unit in the box (D.1): only the first side present is kept, Own > Ally > Enemy > Neutral (an enemy group
	// selected shows its panel and its bars, without commands).
	TArray<FHOLPickCandidate> Candidates;
	TArray<uint32> UnitIds;
	GatherPickCandidates(/*bOwnOnly*/ false, Candidates, UnitIds);
	TArray<int32> Indices;
	HOLUnitPicking::PickInBox(Candidates, ToPixels(CornerA), ToPixels(CornerB), Indices);
	// Shift (D.1): the first side of the selection and the box together wins; of the same side, the boxed ones are added,
	// or removed when all of them already are. The selection's side: its first one present (a single side since D.1).
	TMap<uint32, EHOLSelectionSide> SideOf;
	TArray<uint32> Selected;
	EHOLSelectionSide SelectedSide = EHOLSelectionSide::Neutral;
	GatherSelectionSides(SideOf, Selected, SelectedSide);
	TArray<uint32> Boxed;
	TArray<EHOLSelectionSide> BoxedSides;
	for (const int32 Index : Indices)
	{
		if (const EHOLSelectionSide* Side = SideOf.Find(UnitIds[Index]))
		{
			Boxed.Add(UnitIds[Index]);
			BoxedSides.Add(*Side);
		}
	}
	TArray<uint32> Units;
	HOLUnitPicking::CombineBox(Selected, SelectedSide, Boxed, BoxedSides, bAdd, Units);
	if (!Units.IsEmpty() && Units != SelectedUnits)
	{
		const EHOLSelectionSide* Side = SideOf.Find(Units[0]);
		UE_LOG(LogHOLMatch, Display, TEXT("Select: box, %d units (%s)"), Units.Num(),
			!Side ? TEXT("?") : *Side == EHOLSelectionSide::Own ? TEXT("own") : *Side == EHOLSelectionSide::Ally ? TEXT("ally")
			: *Side == EHOLSelectionSide::Enemy ? TEXT("enemy") : TEXT("neutral"));
	}
	SetUnitSelection(MoveTemp(Units));
}

void AHOLPlayerController::OrderAt(const FVector2D& ViewportFraction, const bool bQueue)
{
	// D357: a spectator's right click does nothing (no order bound to be refused).
	if (IsSpectator())
	{
		return;
	}
	// Shift held, or a script's Shift: a site or a source at the end of the units' queue (D311, the user's trial of J6a.4).
	const bool bShift = bSelectAddHeld || bQueue;
	const FVector2D Pixels = ToPixels(ViewportFraction);
	FVector Origin, Direction, Ground;
	if (!RTSCamera || !DeprojectScreenPositionToWorld(Pixels.X, Pixels.Y, Origin, Direction) || !RTSCamera->GetGroundPoint(Origin, Direction, Ground))
	{
		return;
	}
	// A resource source under the cursor (J5, D298): its ground point, where the brief mark shows.
	int32 SourceIndex = FindSourceAt(ViewportFraction);
	const UHOLSourceSubsystem* Sources = GetWorld()->GetSubsystem<UHOLSourceSubsystem>();
	const FHOLSource* Source = SourceIndex != INDEX_NONE && Sources ? &Sources->GetSources()[SourceIndex] : nullptr;
	// The units of the active subgroup (Tab), all of them for « Tous » (EtapeDefini, the user's remark of 2026-10-30).
	const TArray<uint32> Own = GetCommandUnits();
	// One of the player's sites not finished under the cursor (J6a.4, D312), or its main forum down (V2.2): its selected
	// units go and help build it.
	AHOLBuilding* Site = !Own.IsEmpty() ? FindBuildingAt(ViewportFraction) : nullptr;
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	// Or one of its finished buildings that took damage, with at least one worker among them (Peasants carry): they repair it (prio:81, D694 (4); the rule is script).
	bool bRepair = false;
	if (Site && HOLPlayerState && Site->GetOwnerPlayer() == HOLPlayerState->GetPlayerIndex() && !Site->NeedsBuilders() && Site->NeedsRepair())
	{
		int32 Workers = 0;
		for (const uint32 UnitId : Own)
		{
			FHOLUnitView View;
			Workers += HOLUnitView::Find(*GetWorld(), UnitId, View) && View.CarryCapacity > 0 ? 1 : 0;
		}
		bRepair = UHOLRepairBridge::NativeCanRepair(/*bOwnBuilding*/ true, Site->IsFinished(), Site->GetDamageTaken(), Workers);
	}
	if (Site && HOLPlayerState && Site->GetOwnerPlayer() == HOLPlayerState->GetPlayerIndex() && (Site->NeedsBuilders() || bRepair))
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Order: %d units %s %s%s"), Own.Num(), bRepair ? TEXT("repair") : TEXT("build"), *DescribeBuilding(Site), bShift ? TEXT(", queued") : TEXT(""));
		RequestBuildUnits(Own, Site, bShift);
		OnOrderGiven.Broadcast(Site->GetActorLocation());
		UHOLCombatSoundSubsystem::RaiseOrder(GetWorld(), UHOLCombatSoundSubsystem::BuildKind, Own, Site->GetActorLocation()); // AR6-d
		return;
	}
	// IA1.2 F7: one of the player's farms finished under the cursor, no source drawn over it: its field is the source
	// clicked (FindSourceAt never takes it), gathered by the selected units or the rally point of the selected buildings,
	// as a source. An ally's or an enemy's farm stays a building (a move, an attack).
	if (!Source && Sources && HOLPlayerState && (!Own.IsEmpty() || GetOwnSelection() || HasBuildingGroup()))
	{
		AHOLBuilding* Farm = !Own.IsEmpty() ? Site : FindBuildingAt(ViewportFraction);
		const int32 Field = Farm && Farm->GetOwnerPlayer() == HOLPlayerState->GetPlayerIndex() ? Farm->FindLinkedSourceHere() : INDEX_NONE;
		if (Sources->GetSources().IsValidIndex(Field))
		{
			SourceIndex = Field;
			Source = &Sources->GetSources()[Field];
			UE_LOG(LogHOLMatch, Display, TEXT("Order: on farm %s: its field, source %d"), *DescribeBuilding(Farm), Field);
		}
	}
	if (!Own.IsEmpty())
	{
		// A right click is a manual order: it ends the Follow of the selected units (GLORFINDEL-1121sl, HOLFollowOrders::OnManualOrder through the bridge). Before the
		// Follow branch below, which starts a new one.
		UHOLFollowBridge::NativeManualOrder(this, Own);
		// An enemy unit under the cursor (J7b.3): attacked, its place marked in red. A unit before a source (D288). Near
		// the cursor within the target margin (J7c, retour d'essai 8, loop 3: FindTargetAt), unless a source is drawn
		// under it: a click on a body always wins.
		// D345.2b: an enemy building under the cursor (finished, or a site this machine shows: a bare foundation of the enemy
		// is never drawn here), struck by the selected units; a unit's body drawn over it still wins.
		// Allied combat: an ally's unit or building is taken as my own (a move there, never an attack).
		const FHOLCampTable Camps = FHOLCampTable::FromWorld(GetWorld());
		AHOLBuilding* EnemyBuilding = Site && HOLPlayerState && Camps.AreHostile(Site->GetOwnerPlayer(), HOLPlayerState->GetPlayerIndex()) && Site->IsSeenHere()
			&& !Site->IsFoundation() ? Site : nullptr;
		bool bDirect = false;
		const uint32 UnderId = FindTargetAt(ViewportFraction, bDirect);
		FHOLUnitView Under;
		if (UnderId != 0 && (bDirect || (!Source && !EnemyBuilding)) && HOLPlayerState && HOLUnitView::Find(*GetWorld(), UnderId, Under)
			&& Camps.AreHostile(Under.OwnerPlayer, HOLPlayerState->GetPlayerIndex()))
		{
			UE_LOG(LogHOLMatch, Display, TEXT("Order: %d units attack #%u %s of slot %d%s"), Own.Num(), UnderId, *Under.TypeName.ToString(), Under.OwnerPlayer,
				bShift ? TEXT(", queued") : TEXT(""));
			RequestAttackUnit(Own, UnderId, bShift);
			OnAttackOrderGiven.Broadcast(Under.Location);
			UHOLCombatSoundSubsystem::RaiseOrder(GetWorld(), UHOLCombatSoundSubsystem::AttackKind, Own, Under.Location); // AR6-d
			return;
		}
		// GLORFINDEL-1122e: FindTargetAt only gathers the hostile units, so an ally's body is looked for on its own (FindAllyAt: the
		// body under the cursor, no margin), after the attack failed and only when no source nor enemy building is drawn there.
		// GLORFINDEL-1150: the selection is excluded (a unit of the selection drawn there is skipped, so a right click on a selected unit stays a move
		// and never a heal of one's own selection); an own unit outside the selection is still healed.
		const uint32 AllyId = (!Source && !EnemyBuilding) ? FindAllyAt(ViewportFraction, Own) : 0;
		// Q-chapelle-moine = A, D1039 = C (hol.Order.AllyClickMode): an ally's unit under the cursor (or one of the player's own) and a healer among the selected
		// units (a Monk). 0: the heal order for every selected unit (the healers walk to it and heal it first, the others walk there). 1: Follow first (the Follow branch
		// below; the heal only when no Follow starts). 2 (default): mixed, the healers heal it and the other selected units escort it (Follow).
		TArray<uint32> Healers;
		TArray<uint32> NonHealers;
		const int32 AllyClickMode = FMath::Clamp(UE::HeroesOfLiberty::Player::CVarAllyClickMode.GetValueOnGameThread(), 0, 2);
		if (AllyId != 0 && HOLUnitView::Find(*GetWorld(), AllyId, Under))
		{
			const UDataTable* Table = GetDefault<UHOLSimulationSettings>()->UnitTypesTable.LoadSynchronous();
			for (const uint32 UnitId : Own)
			{
				FHOLUnitView Selected;
				const FHOLUnitTypeRow* Row = Table && HOLUnitView::Find(*GetWorld(), UnitId, Selected) ? Table->FindRow<FHOLUnitTypeRow>(Selected.TypeName, TEXT("Heal order"), false) : nullptr;
				(Row && Row->HealRate > 0.f ? Healers : NonHealers).Add(UnitId);
			}
		}
		const bool bHealClick = Healers.Num() > 0;
		const auto GiveHeal = [&](const TConstArrayView<uint32> Who)
		{
			UE_LOG(LogHOLMatch, Display, TEXT("Order: %d units heal #%u %s of slot %d%s"), Who.Num(), AllyId, *Under.TypeName.ToString(), Under.OwnerPlayer,
				bShift ? TEXT(", queued") : TEXT(""));
			RequestHealUnit(Who, AllyId, bShift);
			OnOrderGiven.Broadcast(Under.Location);
			UHOLCombatSoundSubsystem::RaiseOrder(GetWorld(), UHOLCombatSoundSubsystem::MoveKind, Own, Under.Location); // AR6-d: a heal answers as a move
		};
		if (bHealClick && AllyClickMode != 1)
		{
			if (AllyClickMode == 0 || NonHealers.IsEmpty())
			{
				GiveHeal(Own);
				return;
			}
			// Mixed: the healers heal, the others escort the ally (a unit of the player is no Follow target unless hol.Follow.OwnUnits 1: they walk there then).
			GiveHeal(Healers);
			TArray<int32> EscortIds;
			for (const uint32 UnitId : NonHealers)
			{
				EscortIds.Add(static_cast<int32>(UnitId));
			}
			const bool bOwnTarget = HOLPlayerState && Under.OwnerPlayer == HOLPlayerState->GetPlayerIndex();
			if (!bShift && (!bOwnTarget || UE::HeroesOfLiberty::Player::CVarFollowOwnUnits.GetValueOnGameThread() != 0))
			{
				if (UHOLFollowBridge::NativeRightClickOnUnit(this, EscortIds, static_cast<int32>(AllyId), true))
				{
					UE_LOG(LogHOLMatch, Display, TEXT("Order: %d units follow #%u %s of slot %d"), NonHealers.Num(), AllyId, *Under.TypeName.ToString(), Under.OwnerPlayer);
					return;
				}
			}
			RequestHealUnit(NonHealers, AllyId, bShift); // no Follow: the others walk to the ally (the heal order of a unit that does not heal)
			return;
		}
		// Follow (GDD 7.3, D818 Q1 C, GLORFINDEL-1121sk): an ally's unit under the cursor, outside the selection: the selected units become its bodyguards (the script rule,
		// Script/Orders/HOLFollowOrders.as, through UHOLFollowBridge; the Move / Attack orders are then sent by its Step from Tick). Not a unit of the selection: the ground path.
		// The ally is looked for again without the selection: a unit of the selection drawn there is skipped (FindAllyAt).
		// hol.Follow.OwnUnits 0 (default): an own unit is not a follow target either, the click stays a move (Q-follow-own-units); a teammate's is.
		// GLORFINDEL-0947 (prio:218, D1046): with Shift the click on an ally is a queued move to it (the ground path below, bShift), never a Follow.
		const uint32 FollowId = (!Source && !EnemyBuilding && !bShift) ? FindAllyAt(ViewportFraction, Own, UE::HeroesOfLiberty::Player::CVarFollowOwnUnits.GetValueOnGameThread() == 0) : 0;
		if (FollowId != 0 && HOLUnitView::Find(*GetWorld(), FollowId, Under))
		{
			TArray<int32> SelectedIds;
			for (const uint32 UnitId : Own)
			{
				SelectedIds.Add(static_cast<int32>(UnitId));
			}
			if (UHOLFollowBridge::NativeRightClickOnUnit(this, SelectedIds, static_cast<int32>(FollowId), true))
			{
				UE_LOG(LogHOLMatch, Display, TEXT("Order: %d units follow #%u %s of slot %d"), Own.Num(), FollowId, *Under.TypeName.ToString(), Under.OwnerPlayer);
				OnOrderGiven.Broadcast(Under.Location);
				UHOLCombatSoundSubsystem::RaiseOrder(GetWorld(), UHOLCombatSoundSubsystem::MoveKind, Own, Under.Location); // AR6-d: a follow answers as a move
				return;
			}
		}
		if (bHealClick && AllyClickMode == 1)
		{
			GiveHeal(Own); // Follow first, but none started (own unit, no script class): the heal order
			return;
		}
		if (EnemyBuilding)
		{
			UE_LOG(LogHOLMatch, Display, TEXT("Order: %d units attack %s%s"), Own.Num(), *DescribeBuilding(EnemyBuilding), bShift ? TEXT(", queued") : TEXT(""));
			RequestAttackBuilding(Own, EnemyBuilding, bShift);
			OnAttackOrderGiven.Broadcast(EnemyBuilding->GetActorLocation());
			UHOLCombatSoundSubsystem::RaiseOrder(GetWorld(), UHOLCombatSoundSubsystem::AttackKind, Own, EnemyBuilding->GetActorLocation()); // AR6-d
			return;
		}
		// D485 (EtapeDefini L): one of the player's finished buildings taking deliveries (its sites went above): the units
		// carrying what it takes unload there, the others walk to the ground point; the server sorts them (it knows the loads).
		// FARAMIR-1255 (D813 Q2 B): a deposit that also has garrison places (Forum, secondary Centre) is garrisoned when no selected unit carries a resource it
		// accepts (the garrison branch below), else it stays a drop-off.
		const FHOLBuildingTypeRow* SiteType = Site ? Site->GetType() : nullptr;
		const bool bGarrisonOverDeposit = Site && HOLPlayerState && HOLPlayerOrders::TakesGarrisonOrder(*Site, HOLPlayerState->GetPlayerIndex())
			&& HOLPlayerOrders::GarrisonInsteadOfDeposit(*GetWorld(), *Site, Own);
		if (Site && SiteType && HOLPlayerState && Site->GetOwnerPlayer() == HOLPlayerState->GetPlayerIndex() && !Site->NeedsBuilders()
			&& Site->TakesDeliveries() && !SiteType->Accepts.IsEmpty() && !bGarrisonOverDeposit)
		{
			UE_LOG(LogHOLMatch, Display, TEXT("Order: %d units drop off at %s%s"), Own.Num(), *DescribeBuilding(Site), bShift ? TEXT(", queued") : TEXT(""));
			RequestDropOffUnits(Own, Site, Ground, bShift);
			OnOrderGiven.Broadcast(Site->GetActorLocation());
			UHOLCombatSoundSubsystem::RaiseOrder(GetWorld(), UHOLCombatSoundSubsystem::GatherKind, Own, Site->GetActorLocation()); // AR6-d: a drop-off answers as a gather
			return;
		}
		// F7 lot 4b (D693 « ordre sur un bâtiment », Retours/Q-garrison-ui.md Q2 default A: after the deposits): one of the player's own
		// finished buildings with places: the selected units enter it (the garrison takes the kinds and the free places at the step).
		if (Site && HOLPlayerState && HOLPlayerOrders::TakesGarrisonOrder(*Site, HOLPlayerState->GetPlayerIndex()))
		{
			UE_LOG(LogHOLMatch, Display, TEXT("Order: %d units garrison %s"), Own.Num(), *DescribeBuilding(Site));
			RequestGarrisonUnits(Own, Site);
			OnOrderGiven.Broadcast(Site->GetActorLocation());
			UHOLCombatSoundSubsystem::RaiseOrder(GetWorld(), UHOLCombatSoundSubsystem::GarrisonKind, Own, Site->GetActorLocation()); // AR6-d
			return;
		}
		if (Source)
		{
			UE_LOG(LogHOLMatch, Display, TEXT("Order: %d units gather source %d (%s) at (%.0f, %.0f)%s"), Own.Num(), SourceIndex,
				*Sources->GetTypeNames()[Source->TypeIndex].ToString(), Source->Location.X, Source->Location.Y, bShift ? TEXT(", queued") : TEXT(""));
			RequestGatherUnits(Own, SourceIndex, bShift);
			OnOrderGiven.Broadcast(Source->Location);
			UHOLCombatSoundSubsystem::RaiseOrder(GetWorld(), UHOLCombatSoundSubsystem::GatherKind, Own, Source->Location); // AR6-d
			return;
		}
		UE_LOG(LogHOLMatch, Display, TEXT("Order: %d units to (%.0f, %.0f)%s"), Own.Num(), Ground.X, Ground.Y, bShift ? TEXT(", queued") : TEXT(""));
		RequestMoveUnits(Own, Ground, bShift);
		OnOrderGiven.Broadcast(Ground);
		UHOLCombatSoundSubsystem::RaiseOrder(GetWorld(), UHOLCombatSoundSubsystem::MoveKind, Own, Ground); // AR6-d
	}
	else if (AHOLBuilding* Building = GetOwnSelection())
	{
		// A click on the building itself clears its rally point: the ground seen behind its roof is off its footprint.
		AHOLBuilding* Under = FindBuildingAt(ViewportFraction);
		const bool bOnBuilding = Under == Building;
		// One of the player's sites not finished (the user's trial of J6a.4): the units born here build it; or one of its
		// camps, finished or not: once it is, they gather the nearest source it accepts (D312, J6b.1); the flag on its
		// middle, as on a source.
		AHOLBuilding* RallySite = Under && !bOnBuilding && HOLPlayerState && Under->GetOwnerPlayer() == HOLPlayerState->GetPlayerIndex()
			&& (Under->NeedsBuilders() || Under->IsCamp()) ? Under : nullptr;
		const FVector Point = bOnBuilding ? Building->GetActorLocation() : RallySite ? RallySite->GetActorLocation() : Source ? Source->Location : Ground;
		const int32 RallySource = !bOnBuilding && !RallySite && Source ? SourceIndex : INDEX_NONE;
		// Shift (EtapeDefini N.1, AoE4): a step added at the end of its rally point.
		UE_LOG(LogHOLMatch, Display, TEXT("Order: rally point of %s at (%.0f, %.0f)%s%s"), *DescribeBuilding(Building), Point.X, Point.Y,
			RallySite ? *FString::Printf(TEXT(" on site %s"), *DescribeBuilding(RallySite))
			: RallySource != INDEX_NONE ? *FString::Printf(TEXT(" on source %d"), RallySource) : TEXT(""), bShift ? TEXT(", a step added") : TEXT(""));
		RequestRallyPoint(Point, RallySource, RallySite, bShift);
		OnOrderGiven.Broadcast(Point);
	}
	else if (HasBuildingGroup())
	{
		// A group (an F key, D30): the rally point of each of its buildings that produce, as for one; a click on one of
		// them clears nothing (each its own).
		TArray<AHOLBuilding*> Group;
		GetSelectedBuildings(Group);
		AHOLBuilding* Under = FindBuildingAt(ViewportFraction);
		if (Group.Contains(Under))
		{
			return;
		}
		AHOLBuilding* RallySite = Under && HOLPlayerState && Under->GetOwnerPlayer() == HOLPlayerState->GetPlayerIndex()
			&& (Under->NeedsBuilders() || Under->IsCamp()) ? Under : nullptr;
		const FVector Point = RallySite ? RallySite->GetActorLocation() : Source ? Source->Location : Ground;
		const int32 RallySource = !RallySite && Source ? SourceIndex : INDEX_NONE;
		int32 Rallied = 0;
		for (AHOLBuilding* Member : Group)
		{
			const FHOLBuildingTypeRow* Type = Member->GetType();
			// Finished or not: one that will produce takes its rally point from its ghost on (the user's request of 2026-10-19).
			if (Type && !Type->Produces.IsEmpty())
			{
				RequestSetRallyPointOf(Member, Point, RallySource, RallySite, bShift);
				++Rallied;
			}
		}
		if (Rallied > 0)
		{
			UE_LOG(LogHOLMatch, Display, TEXT("Order: rally point of %d buildings of the group at (%.0f, %.0f)"), Rallied, Point.X, Point.Y);
			OnOrderGiven.Broadcast(Point);
		}
	}
}

void AHOLPlayerController::SetSelection(AHOLBuilding* Building)
{
	if (Selection.Get() == Building && SelectedUnits.IsEmpty() && SelectedSource == INDEX_NONE && SelectedBuildings.IsEmpty())
	{
		return;
	}
	Selection = Building;
	SelectedBuildings.Reset();
	SelectedUnits.Reset();
	SelectedSource = INDEX_NONE;
	BroadcastSelection();
}

void AHOLPlayerController::SetBuildingSelection(TArray<AHOLBuilding*> Buildings)
{
	Buildings.Remove(nullptr);
	if (Buildings.Num() <= 1)
	{
		SetSelection(Buildings.IsEmpty() ? nullptr : Buildings[0]);
		return;
	}
	const bool bSame = !Selection.IsValid() && SelectedUnits.IsEmpty() && SelectedSource == INDEX_NONE && SelectedBuildings.Num() == Buildings.Num()
		&& !Buildings.ContainsByPredicate([this](const AHOLBuilding* Building) { return !SelectedBuildings.Contains(Building); });
	if (bSame)
	{
		return;
	}
	Selection = nullptr;
	SelectedUnits.Reset();
	SelectedSource = INDEX_NONE;
	SelectedBuildings.Reset();
	for (AHOLBuilding* Building : Buildings)
	{
		SelectedBuildings.Add(Building);
	}
	// A new group starts on « Tous » (the user's 2nd trial of J6a.5).
	ActiveSubgroup = 0;
	BroadcastSelection();
}

void AHOLPlayerController::GetGroupMembers(const TConstArrayView<AHOLBuilding*> Group, TArray<FHOLGroupMember>& OutMembers) const
{
	OutMembers.Reset();
	for (const AHOLBuilding* Building : Group)
	{
		OutMembers.Add({ Building->GetTypeName(), HOLCommandGrid::IsAloneInGroup(Building->GetTypeName()) });
	}
}

void AHOLPlayerController::GetSubgroups(TArray<FHOLSubgroup>& OutSubgroups) const
{
	OutSubgroups.Reset();
	if (!HasBuildingGroup())
	{
		return;
	}
	TArray<AHOLBuilding*> Group;
	GetSelectedBuildings(Group);
	TArray<FHOLGroupMember> Members;
	GetGroupMembers(Group, Members);
	OutSubgroups = HOLCommandGrid::SplitSubgroups(Members);
}

bool AHOLPlayerController::GetActiveSubgroup(FHOLSubgroup& OutSubgroup) const
{
	TArray<FHOLSubgroup> Subgroups;
	GetSubgroups(Subgroups);
	if (Subgroups.IsEmpty())
	{
		return false;
	}
	OutSubgroup = Subgroups[Subgroups.IsValidIndex(ActiveSubgroup) ? ActiveSubgroup : 0];
	return true;
}

void AHOLPlayerController::CycleSubgroup()
{
	TArray<FHOLSubgroup> Subgroups;
	GetSubgroups(Subgroups);
	if (Subgroups.IsEmpty())
	{
		// Units of several types (the user's trial of J7b): « Tous », then each type, by the type kept.
		GetUnitSubgroups(Subgroups);
		if (Subgroups.IsEmpty())
		{
			return;
		}
		const int32 Active = FMath::Max(0, Subgroups.IndexOfByPredicate([this](const FHOLSubgroup& Subgroup) { return !Subgroup.bAll && Subgroup.TypeName == ActiveUnitType; }));
		const int32 Next = (Active + 1) % Subgroups.Num();
		ActiveUnitType = Subgroups[Next].bAll ? NAME_None : Subgroups[Next].TypeName;
		SetFactionAim(-1, 0.0);
		UE_LOG(LogHOLMatch, Display, TEXT("Subgroup: %s (%d of %d)"), *DescribeSubgroup(), Next + 1, Subgroups.Num());
		OnSelectionChanged.Broadcast();
		return;
	}
	ActiveSubgroup = (ActiveSubgroup + 1) % Subgroups.Num();
	UE_LOG(LogHOLMatch, Display, TEXT("Subgroup: %s (%d of %d)"), *DescribeSubgroup(), ActiveSubgroup + 1, Subgroups.Num());
	// The same selection, other cells: the HUD and the frames follow.
	OnSelectionChanged.Broadcast();
}

void AHOLPlayerController::RestoreSubgroup(const uint32 FirstKey)
{
	TArray<FHOLSubgroup> Subgroups;
	GetSubgroups(Subgroups);
	TArray<AHOLBuilding*> Group;
	GetSelectedBuildings(Group);
	const int32 Previous = ActiveSubgroup;
	ActiveSubgroup = 0;
	for (int32 Index = 1; Index < Subgroups.Num(); ++Index)
	{
		if (Subgroups[Index].Members.ContainsByPredicate([&Group, FirstKey](const int32 Member) { return Group[Member]->GetUniqueID() == FirstKey; }))
		{
			ActiveSubgroup = Index;
			break;
		}
	}
	if (ActiveSubgroup != Previous)
	{
		OnSelectionChanged.Broadcast();
	}
}

bool AHOLPlayerController::IsInActiveSubgroup(const AHOLBuilding* Building) const
{
	FHOLSubgroup Subgroup;
	if (!GetActiveSubgroup(Subgroup) || Subgroup.bAll)
	{
		return true;
	}
	TArray<AHOLBuilding*> Group;
	GetSelectedBuildings(Group);
	return Subgroup.Members.ContainsByPredicate([&Group, Building](const int32 Member) { return Group[Member] == Building; });
}

void AHOLPlayerController::GetUnitSubgroups(TArray<FHOLSubgroup>& OutSubgroups, TArray<uint32>* OutUnits) const
{
	OutSubgroups.Reset();
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	if (SelectedUnits.Num() < 2 || !HOLPlayerState || HasBuildingGroup() || Selection.IsValid())
	{
		return;
	}
	TArray<FHOLUnitView> Views;
	HOLUnitView::Gather(*GetWorld(), Views);
	Views.RemoveAll([this, HOLPlayerState](const FHOLUnitView& View)
	{
		return View.OwnerPlayer != HOLPlayerState->GetPlayerIndex() || !SelectedUnits.Contains(View.UnitId);
	});
	// The HUD's order (J7a.5): the soldiers first, the workers (the Peasants) last, each part by name.
	Views.StableSort([](const FHOLUnitView& A, const FHOLUnitView& B)
	{
		const bool bWorkerA = A.CarryCapacity > 0;
		const bool bWorkerB = B.CarryCapacity > 0;
		return bWorkerA != bWorkerB ? !bWorkerA : A.TypeName != B.TypeName && A.TypeName.LexicalLess(B.TypeName);
	});
	if (Views.IsEmpty() || !Views.ContainsByPredicate([&Views](const FHOLUnitView& View) { return View.TypeName != Views[0].TypeName; }))
	{
		return;
	}
	TArray<FHOLGroupMember> Members;
	for (const FHOLUnitView& View : Views)
	{
		Members.Add({ View.TypeName, false });
		if (OutUnits)
		{
			OutUnits->Add(View.UnitId);
		}
	}
	OutSubgroups = HOLCommandGrid::SplitSubgroups(Members);
}

bool AHOLPlayerController::GetActiveUnitSubgroup(FHOLSubgroup& OutSubgroup) const
{
	TArray<FHOLSubgroup> Subgroups;
	GetUnitSubgroups(Subgroups);
	if (Subgroups.IsEmpty())
	{
		return false;
	}
	// The type kept, or « Tous » when none of its units is left.
	const FHOLSubgroup* Active = Subgroups.FindByPredicate([this](const FHOLSubgroup& Subgroup) { return !Subgroup.bAll && Subgroup.TypeName == ActiveUnitType; });
	OutSubgroup = Active ? *Active : Subgroups[0];
	return true;
}

TArray<uint32> AHOLPlayerController::GetCommandUnits() const
{
	TArray<FHOLSubgroup> Subgroups;
	TArray<uint32> Units;
	GetUnitSubgroups(Subgroups, &Units);
	const FHOLSubgroup* Active = Subgroups.FindByPredicate([this](const FHOLSubgroup& Subgroup) { return !Subgroup.bAll && Subgroup.TypeName == ActiveUnitType; });
	if (!Active)
	{
		return GetOwnSelectedUnits();
	}
	TArray<uint32> Result;
	for (const int32 Member : Active->Members)
	{
		Result.Add(Units[Member]);
	}
	return Result;
}

FString AHOLPlayerController::DescribeSubgroup() const
{
	FHOLSubgroup Subgroup;
	if (!GetActiveSubgroup(Subgroup) && !GetActiveUnitSubgroup(Subgroup))
	{
		return FString();
	}
	if (Subgroup.bAll)
	{
		return FString::Printf(TEXT("All (%d)"), Subgroup.Members.Num());
	}
	return HOLCommandGrid::IsAloneInGroup(Subgroup.TypeName) ? Subgroup.TypeName.ToString()
		: FString::Printf(TEXT("%s x%d"), *Subgroup.TypeName.ToString(), Subgroup.Members.Num());
}

void AHOLPlayerController::GetCommandBuildings(TArray<AHOLBuilding*>& OutBuildings) const
{
	OutBuildings.Reset();
	if (AHOLBuilding* Own = GetOwnSelection())
	{
		OutBuildings.Add(Own);
		return;
	}
	FHOLSubgroup Subgroup;
	if (!GetActiveSubgroup(Subgroup))
	{
		return;
	}
	TArray<AHOLBuilding*> Group;
	GetSelectedBuildings(Group);
	for (const int32 Member : Subgroup.Members)
	{
		OutBuildings.Add(Group[Member]);
	}
}

void AHOLPlayerController::GetSelectedBuildings(TArray<AHOLBuilding*>& OutBuildings) const
{
	OutBuildings.Reset();
	if (AHOLBuilding* Building = Selection.Get())
	{
		OutBuildings.Add(Building);
		return;
	}
	for (const TWeakObjectPtr<AHOLBuilding>& Building : SelectedBuildings)
	{
		if (Building.IsValid())
		{
			OutBuildings.Add(Building.Get());
		}
	}
}

void AHOLPlayerController::SetUnitSelection(TArray<uint32> UnitIds, const FName ActiveType)
{
	// ELROND-1045 (prio:25, D89): the crusaders (born outside the population) are not selectable: every selection route ends here.
	if (const UWorld* World = GetWorld())
	{
		if (const UHOLUnitSubsystem* UnitSubsystem = World->GetSubsystem<UHOLUnitSubsystem>())
		{
			UnitIds.RemoveAll([UnitSubsystem](const uint32 UnitId) { return UnitSubsystem->IsOutsidePopulation(UnitId); });
		}
	}
	if (UnitIds.IsEmpty())
	{
		SetSelection(nullptr);
		return;
	}
	if (UnitIds.Num() > UE::HeroesOfLiberty::Player::MaxOrderedUnits)
	{
		UnitIds.SetNum(UE::HeroesOfLiberty::Player::MaxOrderedUnits);
	}
	if (!Selection.IsValid() && SelectedSource == INDEX_NONE && SelectedBuildings.IsEmpty() && UnitIds == SelectedUnits)
	{
		return;
	}
	Selection = nullptr;
	SelectedBuildings.Reset();
	SelectedSource = INDEX_NONE;
	SelectedUnits = MoveTemp(UnitIds);
	// A new selection starts on « Tous » (PurgeSelection keeps the type of the units left, set before the broadcast so the
	// grid shows that subgroup's commands: the review of J7b).
	ActiveUnitType = ActiveType;
	BroadcastSelection();
}

void AHOLPlayerController::SetSourceSelection(const int32 SourceIndex)
{
	const UHOLSourceSubsystem* Sources = GetWorld()->GetSubsystem<UHOLSourceSubsystem>();
	if (SourceIndex == INDEX_NONE || !Sources || !Sources->GetSources().IsValidIndex(SourceIndex) || !Sources->GetSources()[SourceIndex].IsStanding())
	{
		SetSelection(nullptr);
		return;
	}
	if (SelectedSource == SourceIndex)
	{
		return;
	}
	Selection = nullptr;
	SelectedBuildings.Reset();
	SelectedUnits.Reset();
	SelectedSource = SourceIndex;
	BroadcastSelection();
}

void AHOLPlayerController::UpdateIdleWorkers(const TConstArrayView<FHOLUnitView> Views)
{
	IdleWorkers.Reset();
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	if (!HOLPlayerState)
	{
		return;
	}
	// A gatherer on its round trip is never idle (D307): only a worker standing with nothing to do.
	for (const FHOLUnitView& View : Views)
	{
		if (View.OwnerPlayer == HOLPlayerState->GetPlayerIndex() && View.CarryCapacity > 0 && View.Activity == EHOLUnitActivity::Idle)
		{
			IdleWorkers.Add(View.UnitId);
		}
	}
	IdleWorkers.Sort();
}

void AHOLPlayerController::SelectNextIdleWorker()
{
	// Read again now: the list may be a quarter of a second old.
	TArray<FHOLUnitView> Views;
	HOLUnitView::Gather(*GetWorld(), Views);
	UpdateIdleWorkers(Views);
	const uint32 UnitId = HOLUnitPicking::NextInCycle(IdleWorkers, LastIdleWorker);
	const FHOLUnitView* Unit = UnitId != 0 ? Views.FindByPredicate([UnitId](const FHOLUnitView& View) { return View.UnitId == UnitId; }) : nullptr;
	if (!Unit)
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Next idle worker: none"));
		return;
	}
	LastIdleWorker = UnitId;
	UE_LOG(LogHOLMatch, Display, TEXT("Next idle worker: #%u (%d idle) at (%.0f, %.0f)"), UnitId, IdleWorkers.Num(), Unit->Location.X, Unit->Location.Y);
	SetUnitSelection({ UnitId });
	if (RTSCamera)
	{
		RTSCamera->SetFocus(Unit->Location);
	}
}

void AHOLPlayerController::SelectBuildingCategory(const EHOLBuildingCategory Category)
{
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	if (!HOLPlayerState)
	{
		return;
	}
	const FString CategoryName = StaticEnum<EHOLBuildingCategory>()->GetNameStringByValue(static_cast<int64>(Category));
	// The player's buildings of the category seen here: finished, under construction and its ghosts (the user's 2nd
	// trial of J6a.5), in the order of their cycle (the centre, then by type and key): the group's order, its subgroups'.
	TArray<AHOLBuilding*> Buildings;
	TArray<FHOLCycleBuilding> Entries;
	TArray<uint32> Keys;
	for (FHOLBuildingIterator It(GetWorld()); It; ++It)
	{
		const FHOLBuildingTypeRow* Type = It->GetType();
		if (Type && It->GetOwnerPlayer() == HOLPlayerState->GetPlayerIndex() && It->IsSeenHere() && HOLCommandGrid::IsSelectedByCategory(*Type, Category))
		{
			Buildings.Add(*It);
		}
	}
	Buildings.Sort([](const AHOLBuilding& A, const AHOLBuilding& B)
	{
		const int32 RankA = HOLCommandGrid::GetCycleRank(*A.GetType());
		const int32 RankB = HOLCommandGrid::GetCycleRank(*B.GetType());
		return RankA != RankB ? RankA < RankB : A.GetUniqueID() < B.GetUniqueID();
	});
	for (const AHOLBuilding* Building : Buildings)
	{
		Entries.Add({ HOLCommandGrid::GetCycleRank(*Building->GetType()), Building->GetUniqueID() });
		Keys.Add(Building->GetUniqueID());
	}
	if (Buildings.IsEmpty())
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Category %s: no building"), *CategoryName);
		LastCategory.Reset();
		FHOLCommandFeedback Feedback;
		Feedback.Kind = EHOLCommandFeedback::NoBuilding;
		Feedback.Category = Category;
		NotifyFeedback(Feedback);
		return;
	}
	// Pressed again while its selection stays: the selection kept (a building finished or begun since joins it), the
	// camera to the next one.
	TArray<AHOLBuilding*> Selected;
	GetSelectedBuildings(Selected);
	TArray<uint32> SelectedKeys;
	for (const AHOLBuilding* Building : Selected)
	{
		SelectedKeys.Add(Building->GetUniqueID());
	}
	const bool bRepeat = HOLCommandGrid::IsRepeatPress(SelectedKeys, LastCategorySelection, LastCategory.IsSet() && LastCategory.GetValue() == Category);
	if (!bRepeat)
	{
		LastCategoryBuilding = 0;
	}
	LastCategory = Category;
	LastCategorySelection = Keys;
	// Pressed again: the active subgroup kept, even when a building placed since joins the group.
	FHOLSubgroup Active;
	const bool bActive = bRepeat && GetActiveSubgroup(Active);
	const uint32 ActiveKey = bActive && !Active.bAll && Selected.IsValidIndex(Active.Members[0]) ? Selected[Active.Members[0]]->GetUniqueID() : 0;
	SetBuildingSelection(Buildings);
	if (!bRepeat)
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Category %s: %d buildings selected"), *CategoryName, Buildings.Num());
		return;
	}
	if (ActiveKey != 0)
	{
		RestoreSubgroup(ActiveKey);
	}
	const int32 Index = HOLCommandGrid::NextInCycle(Entries, LastCategoryBuilding);
	if (!Buildings.IsValidIndex(Index) || !Entries.IsValidIndex(Index))
	{
		// INDEX_NONE: no script grid board (or the board's answer is out of range): no cycle, nothing to focus.
		return;
	}
	AHOLBuilding* Next = Buildings[Index];
	LastCategoryBuilding = Entries[Index].Key;
	const FVector Location = Next->GetActorLocation();
	UE_LOG(LogHOLMatch, Display, TEXT("Category %s: next building %s at (%.0f, %.0f) (%d selected)"), *CategoryName, *DescribeBuilding(Next),
		Location.X, Location.Y, Buildings.Num());
	if (RTSCamera)
	{
		RTSCamera->SetFocus(Location);
	}
}

void AHOLPlayerController::BroadcastSelection()
{
	UE_LOG(LogHOLMatch, Display, TEXT("Selection: %s"), *DescribeSelection());
	UpdateWatchedUnit();
	OnSelectionChanged.Broadcast();
}

void AHOLPlayerController::GetLifetimeReplicatedProps(TArray<FLifetimeProperty>& OutLifetimeProps) const
{
	Super::GetLifetimeReplicatedProps(OutLifetimeProps);
	DOREPLIFETIME_CONDITION(AHOLPlayerController, WatchedLoad, COND_OwnerOnly);
}

void AHOLPlayerController::UpdateWatchedUnit()
{
	// Solo and the server simulate: the selection block reads the unit itself.
	if (GetNetMode() != NM_Client)
	{
		return;
	}
	uint32 UnitId = 0;
	FHOLUnitView View;
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	if (SelectedUnits.Num() == 1 && HOLPlayerState && HOLUnitView::Find(*GetWorld(), SelectedUnits[0], View)
		&& View.OwnerPlayer == HOLPlayerState->GetPlayerIndex() && View.CarryCapacity > 0)
	{
		UnitId = View.UnitId;
	}
	if (UnitId != SentWatchedUnitId)
	{
		const int32 WatchArgs[] = { static_cast<int32>(UnitId) };
		if (HOLRpcScriptRoute_Haldir1117n::CallN(this, nullptr, TEXT("ServerWatchUnit"), WatchArgs))
		{
			// Remembered only once the route took it: with no C++ fallback, a failed send must be retried at the next selection change.
			SentWatchedUnitId = UnitId;
		}
		else
		{
			HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("WatchUnit"));
		}
	}
}

void AHOLPlayerController::DoWatchUnit(const uint32 UnitId)
{
	WatchedUnitId = UnitId;
	SendWatchedLoad();
}

void AHOLPlayerController::SendWatchedLoad()
{
	FHOLWatchedLoad Load;
	FHOLUnitView View;
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	const UHOLUnitSubsystem* Units = GetWorld()->GetSubsystem<UHOLUnitSubsystem>();
	// Only the player's own unit: another player's load is never sent to it.
	if (WatchedUnitId != 0 && HOLPlayerState && Units && Units->GetUnitView(WatchedUnitId, View)
		&& View.OwnerPlayer == HOLPlayerState->GetPlayerIndex())
	{
		Load.UnitId = WatchedUnitId;
		Load.Resource = View.LoadResource;
		Load.Amount = static_cast<uint8>(FMath::Clamp(View.LoadAmount, 0, 255));
	}
	if (!(Load == WatchedLoad))
	{
		WatchedLoad = Load;
		ForceNetUpdate();
	}
}

void AHOLPlayerController::OnRep_WatchedLoad()
{
	if (UHOLUnitReceptionSubsystem* Reception = GetWorld()->GetSubsystem<UHOLUnitReceptionSubsystem>())
	{
		Reception->SetWatchedLoad(WatchedLoad.UnitId, WatchedLoad.Resource, WatchedLoad.Amount);
	}
}

void AHOLPlayerController::ClientShowDepositPopups_Implementation(const TArray<FHOLDepositPopup>& Popups)
{
	using namespace UE::HeroesOfLiberty::Player;
	const UWorld* World = GetWorld();
	if (!World || !IsLocalController())
	{
		return;
	}
	const float Now = World->GetTimeSeconds();
	DepositPopups.RemoveAll([Now](const FShownDepositPopup& Shown) { return Now - Shown.BornSeconds >= DepositPopupSeconds; });
	for (const FHOLDepositPopup& Popup : Popups)
	{
		if (Popup.Amount == 0)
		{
			continue;
		}
		if (DepositPopups.Num() >= MaxDepositPopups)
		{
			DepositPopups.RemoveAt(0, EAllowShrinking::No);
		}
		// Over a young one at the same place, a line higher: two Peasants unloading side by side never show one number.
		int32 Stack = 0;
		for (const FShownDepositPopup& Other : DepositPopups)
		{
			if (Now - Other.BornSeconds < DepositPopupStackSeconds
				&& FVector::DistSquared2D(Other.Popup.Location, Popup.Location) < FMath::Square(DepositPopupStackDistance))
			{
				Stack = FMath::Max(Stack, Other.Stack + 1);
			}
		}
		DepositPopups.Add(FShownDepositPopup{ Popup, Now, Stack % MaxDepositPopupStack });
#if !UE_BUILD_SHIPPING
		if (LogDepositPopups != 0)
		{
			UE_LOG(LogHOLMatch, Display, TEXT("Deposit popup: +%d %s at (%.0f, %.0f)"), Popup.Amount,
				*StaticEnum<EHOLResource>()->GetNameStringByValue(static_cast<int64>(Popup.Resource)), Popup.Location.X, Popup.Location.Y);
		}
#endif
	}
}

void AHOLPlayerController::Tick(const float DeltaSeconds)
{
	Super::Tick(DeltaSeconds);
	// On a server, for a remote player's controller: its watched unit's load, sent when it changed (D303).
	if (WatchedUnitId != 0 && GetNetMode() < NM_Client && !IsLocalController())
	{
		SendWatchedLoad();
	}
	// The order step of the Follow bodyguards of the local player (Script/Orders/HOLFollowBridge.as): a no-op without a follower.
	const AHOLPlayerState* FollowPlayerState = GetHOLPlayerState();
	if (IsLocalController() && FollowPlayerState)
	{
		UHOLFollowBridge::NativeStep(this, FollowPlayerState->GetPlayerIndex());
	}
}

void AHOLPlayerController::PurgeSelection(const TConstArrayView<FHOLUnitView> Views)
{
	if (Selection.IsStale())
	{
		// A building gone (a foundation cancelled, J6a.3) leaves the selection.
		Selection.Reset();
		BroadcastSelection();
		return;
	}
	if (SelectedBuildings.ContainsByPredicate([](const TWeakObjectPtr<AHOLBuilding>& Building) { return !Building.IsValid(); }))
	{
		// The same in a group: the others stay, the active subgroup too while one of its buildings does.
		TArray<AHOLBuilding*> Buildings;
		GetSelectedBuildings(Buildings);
		FHOLSubgroup Active;
		uint32 ActiveKey = 0;
		if (GetActiveSubgroup(Active) && !Active.bAll)
		{
			ActiveKey = Buildings[Active.Members[0]]->GetUniqueID();
		}
		SelectedBuildings.Reset();
		SetBuildingSelection(MoveTemp(Buildings));
		if (ActiveKey != 0 && HasBuildingGroup())
		{
			RestoreSubgroup(ActiveKey);
		}
		return;
	}
	if (SelectedSource != INDEX_NONE)
	{
		// A used-up source leaves the map, and the selection.
		const UHOLSourceSubsystem* Sources = GetWorld()->GetSubsystem<UHOLSourceSubsystem>();
		if (!Sources || !Sources->GetSources().IsValidIndex(SelectedSource) || !Sources->GetSources()[SelectedSource].IsStanding())
		{
			SetSelection(nullptr);
		}
		return;
	}
	if (SelectedUnits.IsEmpty())
	{
		return;
	}
	TSet<uint32> Known;
	for (const FHOLUnitView& View : Views)
	{
		Known.Add(View.UnitId);
	}
	TArray<uint32> Units = SelectedUnits;
	if (Units.RemoveAll([&Known](const uint32 Id) { return !Known.Contains(Id); }) > 0)
	{
		// The units' active subgroup stays while units of its type do (GetActiveUnitSubgroup).
		SetUnitSelection(MoveTemp(Units), ActiveUnitType);
	}
}

bool AHOLPlayerController::GetSelectionBox(FVector2D& OutMin, FVector2D& OutMax) const
{
	FVector2D Cursor;
	if (!bSelectPressed || !GetCursorFraction(Cursor) || !HOLUnitPicking::IsBox(ToPixels(SelectPressFraction), ToPixels(Cursor)))
	{
		return false;
	}
	OutMin = FVector2D(FMath::Min(SelectPressFraction.X, Cursor.X), FMath::Min(SelectPressFraction.Y, Cursor.Y));
	OutMax = FVector2D(FMath::Max(SelectPressFraction.X, Cursor.X), FMath::Max(SelectPressFraction.Y, Cursor.Y));
	return true;
}

AHOLPlayerState* AHOLPlayerController::GetHOLPlayerState() const
{
	return GetPlayerState<AHOLPlayerState>();
}

bool AHOLPlayerController::IsSpectator() const
{
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	if (HOLPlayerState && HOLPlayerState->IsOnlyASpectator())
	{
		return true;
	}
	const UWorld* World = GetWorld();
	const AHOLGameState* HOLGameState = World ? World->GetGameState<AHOLGameState>() : nullptr;
	return HOLPlayerState && HOLGameState && HOLGameState->IsSlotDefeated(HOLPlayerState->GetPlayerIndex());
}

AHOLBuilding* AHOLPlayerController::GetOwnSelection() const
{
	AHOLBuilding* Building = Selection.Get();
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	return Building && HOLPlayerState && HOLPlayerState->GetPlayerIndex() == Building->GetOwnerPlayer() ? Building : nullptr;
}

bool AHOLPlayerController::IsOwnWallSelected() const
{
	const AHOLBuilding* Building = GetOwnSelection();
	return Building && !HasBuildingGroup() && UHOLWallLineBridge::NativeIsWallType(Building->GetTypeName());
}

FName AHOLPlayerController::GetGridCellUnitType(const int32 Cell) const
{
	// A building under construction produces nothing (D312), nor a main forum down (V2.3a).
	const AHOLBuilding* Building = GetOwnSelection();
	const FHOLBuildingTypeRow* Type = Building && Building->IsFinished() && !Building->IsForumDown() ? Building->GetType() : nullptr;
	if (!Type)
	{
		return NAME_None;
	}
	// L0 (LQ-7): the cells of the grid are the types the owner's faction fields, in the building's order.
	const TArray<FName> Open = HOLFactionRules::FilterProduces(GetWorld(), Type->Produces, Building->GetOwnerPlayer());
	return Open.IsValidIndex(Cell) ? Open[Cell] : NAME_None;
}

void AHOLPlayerController::GetGridCommands(TArray<FHOLGridCommand>& OutCommands) const
{
	// D357: a spectator's grid is empty (the HUD hides it).
	if (IsSpectator())
	{
		OutCommands.Init(FHOLGridCommand(), NumGridCells);
		return;
	}
	FHOLGridContext Context;
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	if (IsOwnWallSelected())
	{
		// CELEBORN-1308: a wall selected shows the builders' grid cut to the Gate case (a click on a wall turns it into a gate), and keeps its Cancel cell (a ghost wall site).
		GetUnitsContext(Context);
		OutCommands.SetNum(NumGridCells);
		FHOLGridContext Site;
		Site.bOwnBuilding = true;
		Site.bBuildingFinished = GetOwnSelection()->IsFinished();
		for (int32 Cell = 0; Cell < NumGridCells; ++Cell)
		{
			OutCommands[Cell] = HOLCommandGrid::GetCommand(Context, Cell);
			if (OutCommands[Cell].IsNone())
			{
				OutCommands[Cell] = HOLCommandGrid::GetCommand(Site, Cell);
			}
		}
		return;
	}
	if (const AHOLBuilding* Building = GetOwnSelection())
	{
		const FHOLBuildingTypeRow* Type = Building->GetType();
		Context.bOwnBuilding = Type != nullptr;
		Context.bBuildingFinished = Building->IsFinished();
		// GALADRIEL-1254 (D1008): the seat's applied tier 2 option, read by the script's greying of a lane technology cell (the Necromancers' Tower at the Necropolis).
		Context.SecondTierOption = HOLPlayerState ? HOLPlayerState->GetSpecialization().GetChosen(2) : INDEX_NONE;
		// D813: a finished building holding units shows the Sortir tous cell (HOLCommandGridRules, UngarrisonAllCell).
		TArray<int32> GarrisonOccupants;
		Building->GetGarrisonOccupants(GarrisonOccupants);
		Context.bGarrisonOccupied = Context.bBuildingFinished && GarrisonOccupants.Num() > 0;
		Context.bForumDown = Building->IsForumDown();
		Context.bMarket = Building->GetTypeName() == HOLBuildingTypeNames::Market;
		// GLORFINDEL-1320 (D883): the secondary centre's alarm bell cell (the rule asks it finished).
		Context.bSecondaryCentre = Building->GetTypeName() == HOLBuildingTypeNames::SecondaryCentre;
		// SP3: the main Forum's specialization cells, read from the owner's view and the hero's tier (the server decides, D203).
		Context.bPrimaryForum = Building->IsPrimaryForum();
		if (Context.bPrimaryForum && HOLPlayerState)
		{
			if (AHOLGameState* SpecGameState = GetWorld() ? GetWorld()->GetGameState<AHOLGameState>() : nullptr)
			{
				HOLCommandGrid::SetSpecialization(Context, SpecGameState->GetTier(HOLPlayerState->GetPlayerIndex()), HOLPlayerState->GetSpecialization());
				Context.SpecializationFaction = SpecGameState->GetSlotFaction(HOLPlayerState->GetPlayerIndex());
				// ELROND-1415 (D948): the Templar seat's main Forum carries the crusade call cell (the rule asks it finished).
				Context.bCrusadeSeat = Context.SpecializationFaction == static_cast<int32>(EHOLFaction::Templars);
			}
		}
		if (Type)
		{
			Context.Produces = HOLFactionRules::FilterProduces(GetWorld(), Type->Produces, Building->GetOwnerPlayer());
			UHOLTechnologySettings::GetBuildingTechnologies(Building->GetTypeName(), HOLFactionRules::GetSlotFactionKey(GetWorld(), Building->GetOwnerPlayer()), Context.Researches);
			if (HOLPlayerState)
			{
				Context.Researched = HOLPlayerState->GetTechnologies().Done;
			}
		}
	}
	else if (HasBuildingGroup())
	{
		// A group (an F key, D30), always the player's own: the cells of its active subgroup's buildings, merged (the
		// user's 2nd trial of J6a.5): in « Tous », a key two of them use goes to the main centre, then to the group's order.
		// A subgroup of one building alone is read as that building selected (a site's « Annuler »).
		FHOLSubgroup Subgroup;
		TArray<AHOLBuilding*> Group;
		GetSelectedBuildings(Group);
		if (!GetActiveSubgroup(Subgroup))
		{
			OutCommands.Init(FHOLGridCommand(), NumGridCells);
			return;
		}
		const bool bSeveral = Subgroup.bAll || Subgroup.Members.Num() > 1;
		TArray<FHOLGroupMember> Members;
		GetGroupMembers(Group, Members);
		TArray<TArray<FHOLGridCommand>> PerBuilding;
		PerBuilding.SetNum(Group.Num());
		for (const int32 Member : Subgroup.Members)
		{
			const FHOLBuildingTypeRow* Type = Group[Member]->GetType();
			FHOLGridContext One;
			One.bOwnBuilding = Type != nullptr;
			One.bBuildingGroup = bSeveral;
			One.bBuildingFinished = Group[Member]->IsFinished();
			One.bForumDown = Group[Member]->IsForumDown();
			One.bMarket = Group[Member]->GetTypeName() == HOLBuildingTypeNames::Market;
			if (Type)
			{
				One.Produces = HOLFactionRules::FilterProduces(GetWorld(), Type->Produces, Group[Member]->GetOwnerPlayer());
				UHOLTechnologySettings::GetBuildingTechnologies(Group[Member]->GetTypeName(), HOLFactionRules::GetSlotFactionKey(GetWorld(), Group[Member]->GetOwnerPlayer()), One.Researches);
				if (HOLPlayerState)
				{
					One.Researched = HOLPlayerState->GetTechnologies().Done;
				}
			}
			for (int32 Cell = 0; Cell < NumGridCells; ++Cell)
			{
				PerBuilding[Member].Add(HOLCommandGrid::GetCommand(One, Cell));
			}
		}
		OutCommands = HOLCommandGrid::MergeCommands(PerBuilding, HOLCommandGrid::GetCommandPriority(Members));
		return;
	}
	else
	{
		GetUnitsContext(Context);
	}
	OutCommands.SetNum(NumGridCells);
	for (int32 Cell = 0; Cell < NumGridCells; ++Cell)
	{
		OutCommands[Cell] = HOLCommandGrid::GetCommand(Context, Cell);
	}
}

bool AHOLPlayerController::GetDeployProgress(int32& OutPhase, int32& OutPermille) const
{
	OutPhase = -1;
	OutPermille = -1;
	int32 Phase = -1;
	for (const uint32 UnitId : GetCommandUnits())
	{
		FHOLUnitView View;
		if (GetWorld() && HOLUnitView::Find(*GetWorld(), UnitId, View) && (View.DeployPhase == 1 || View.DeployPhase == 3))
		{
			Phase = View.DeployPhase;
			break;
		}
	}
	const double Now = GetWorld() ? GetWorld()->GetTimeSeconds() : 0.0;
	// D869b: the clock starts at the player's order (HOLDeploy::NoteOrder), not at the first drawing; a phase not drawn in between no longer keeps the old one.
	const int32 ElapsedMs = HOLDeploy::WatchElapsedMs(DeployWatch, Phase, Now);
	if (Phase < 0)
	{
		return false;
	}
	HOLDeploy::FState State;
	State.Phase = HOLDeploy::PhaseAt(Phase);
	State.ElapsedMs = ElapsedMs;
	OutPhase = Phase;
	OutPermille = HOLDeploy::ProgressPermille(State, HOLDeploy::DefaultProfile(), 0); // Counterweight is not read by the client yet
	return true;
}

void AHOLPlayerController::GetUnitsContext(FHOLGridContext& Context) const
{
	// P3: the tier the hero's level opens (the server checks it again at the placement).
	const AHOLGameState* TierState = GetWorld() ? GetWorld()->GetGameState<AHOLGameState>() : nullptr;
	Context.ReachedAge = TierState && GetHOLPlayerState() ? TierState->GetTier(GetHOLPlayerState()->GetPlayerIndex()) : 0;
	// ELROND-1415: the tier 1 option the seat applied (1 = HOLSpecialization::FirstTier in script), read by the rule that greys the lane buildings.
	Context.FirstTierOption = GetHOLPlayerState() ? GetHOLPlayerState()->GetSpecialization().GetChosen(1) : INDEX_NONE;
	// GALADRIEL-1040: the tier 2 option (2 = HOLSpecialization::SecondTier in script), read by the rule that greys the Damned Pit.
	Context.SecondTierOption = GetHOLPlayerState() ? GetHOLPlayerState()->GetSpecialization().GetChosen(2) : INDEX_NONE;
	if (GetHOLPlayerState() && IsOwnWallSelected())
	{
		// CELEBORN-1308: one own wall selected = builders' grid, only the Gate case (the click on the wall is sent by ExecuteGridCommand, RequestGateOnWall).
		Context.bBuilders = true;
		UHOLBuildingSettings::GetBuildableTypesForSlot(GetWorld(), GetHOLPlayerState()->GetPlayerIndex(), Context.Buildable);
		Context.Buildable.RemoveAll([](const FHOLBuildable& Buildable) { return Buildable.TypeName != FName(TEXT("PalisadeGate")); });
	}
	else if (GetHOLPlayerState() && !SelectedUnits.IsEmpty())
	{
		// The units of the active subgroup (Tab, the user's trial of J7b; all of them for « Tous »). Builders: those that
		// gather (what the server checks for a build order, J6a.4); soldiers: the others. The units' commands (J7b.3): stop
		// and hold for any own units, attack-move with soldiers among them, which hide the builders' grid (« Tous » of a
		// mixed selection: the Peasants' subgroup has it).
		const TArray<uint32> Units = GetCommandUnits();
		bool bAllKings = true;
		bool bAnyKnown = false;
		for (const uint32 UnitId : Units)
		{
			FHOLUnitView View;
			if (HOLUnitView::Find(*GetWorld(), UnitId, View))
			{
				Context.bBuilders |= View.CarryCapacity > 0;
				Context.bSoldiers |= View.CarryCapacity == 0;
				Context.bDeployables |= View.DeployPhase >= 0;
				Context.bDeployedAny |= View.DeployPhase == 1 || View.DeployPhase == 2; // deploying or deployed
				bAllKings &= View.bKing;
				bAnyKnown = true;
			}
		}
		// V5.3: Kings alone have neither attack-move nor hold (HOLCommandGrid::GetOrder).
		Context.bOnlyKings = bAnyKnown && bAllKings;
		if (Context.bBuilders)
		{
			// L0 (LQ-7): the buildings the player\'s faction builds.
			UHOLBuildingSettings::GetBuildableTypesForSlot(GetWorld(), GetHOLPlayerState() ? GetHOLPlayerState()->GetPlayerIndex() : INDEX_NONE, Context.Buildable);
		}
		Context.bOwnUnits = !Units.IsEmpty();
		// J8c.4: the hero commanded, his abilities on the grid (his level from the public sheet, the cool-downs from the
		// private one: the seconds left to the step each is ready at, rounded up).
		Context.bHero = GetCommandHero() != 0;
		for (const uint32 UnitId : Units)
		{
			FHOLUnitView RageView;
			if (HOLUnitView::Find(*GetWorld(), UnitId, RageView))
			{
				HOLCommandGrid::NoteSelectedUnitType(Context, RageView.TypeName);
			}
		}
		if (Context.bHero || Context.bDamnedLord)
		{
			const int32 Slot = GetHOLPlayerState()->GetPlayerIndex();
			HOLCommandGrid::NoteHeroLevel(Context, UHOLHeroLibrary::GetHeroLevel(this, Slot));
			const int32 Step = UHOLHeroLibrary::GetServerStep(this);
			const int32 RateHz = FMath::Max(1, UHOLHeroLibrary::GetSimulationRateHz());
			for (const EHOLHeroAbility Ability : { EHOLHeroAbility::CloseRanks, EHOLHeroAbility::Banner, EHOLHeroAbility::LastBulwark })
			{
				const int32 ReadyStep = UHOLHeroLibrary::GetHeroAbilityReadyStep(this, Slot, Ability);
				Context.HeroCooldownSeconds[static_cast<int32>(Ability)] = Step >= 0 && ReadyStep > Step
					? FMath::DivideAndRoundUp(ReadyStep - Step, RateHz) : 0;
			}
		}
	}
}

uint32 AHOLPlayerController::GetCommandHero() const
{
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	const UHOLUnitSubsystem* Units = GetWorld() ? GetWorld()->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	if (!HOLPlayerState || !Units || SelectedUnits.IsEmpty())
	{
		return 0;
	}
	for (const uint32 UnitId : GetCommandUnits())
	{
		FHOLUnitView View;
		const FHOLUnitTypeRow* Row = HOLUnitView::Find(*GetWorld(), UnitId, View) && View.OwnerPlayer == HOLPlayerState->GetPlayerIndex()
			? Units->FindTypeRow(View.TypeName) : nullptr;
		if (Row && Row->HasArmorCategory(EHOLArmorCategory::Hero) && HOLFactionRules::GetTable().CarriesHeroAbilities(HOLFactionRules::GetSlotFactionKey(GetWorld(), HOLPlayerState->GetPlayerIndex()), View.TypeName)) // D1081: the faction's carrier only (the Paladin); the Damned Lord holds no Serrez les rangs / Etendard until his kit (D681 (2))
		{
			return UnitId;
		}
	}
	return 0;
}

void AHOLPlayerController::GetOrderCommands(TArray<FHOLGridCommand>& OutCommands) const
{
	if (IsSpectator())
	{
		OutCommands.Init(FHOLGridCommand(), NumGridCells);
		return;
	}
	// A building or a group of buildings: no orders, its grid alone (the user's choice of 2026-10-21).
	FHOLGridContext Context;
	if ((!GetOwnSelection() || IsOwnWallSelected()) && !HasBuildingGroup())
	{
		GetUnitsContext(Context);
	}
	OutCommands.SetNum(NumGridCells);
	for (int32 Cell = 0; Cell < NumGridCells; ++Cell)
	{
		OutCommands[Cell] = HOLCommandGrid::GetOrder(Context, Cell);
	}
}

void AHOLPlayerController::ActivateOrderCell(const int32 Cell)
{
	TArray<FHOLGridCommand> Commands;
	GetOrderCommands(Commands);
	if (Commands.IsValidIndex(Cell) && !Commands[Cell].IsNone())
	{
		ExecuteGridCommand(Commands[Cell]);
	}
}

void AHOLPlayerController::PressGridKey(const int32 Cell)
{
	if (IsSpectator())
	{
		return;
	}
	// A building or a group: its grid. Units: HOLCommandGrid::PressKey (an age, then its buildings, AoE4's way). One own wall: the units' path (CELEBORN-1308).
	if ((GetOwnSelection() && !IsOwnWallSelected()) || HasBuildingGroup())
	{
		SetChosenAge(INDEX_NONE);
		ActivateGridCell(Cell);
		return;
	}
	FHOLGridContext Context;
	GetUnitsContext(Context);
	const FHOLGridKeyResult Result = HOLCommandGrid::PressKey(Context, ChosenAge, Cell);
	UE_CLOG(Result.Target == EHOLGridKeyTarget::None && ChosenAge == INDEX_NONE && Cell < HOLCommandGrid::NumAges, LogHOLMatch, Display, TEXT("Grid: age %d not reached"), Cell);
	ApplyAgeKey(Result, Cell);
}

void AHOLPlayerController::ClickAge(const int32 Age, const int32 Cell)
{
	if (IsSpectator())
	{
		return;
	}
	FHOLGridContext Context;
	GetUnitsContext(Context);
	UE_CLOG(HOLCommandGrid::IsBuildGrid(Context) && !HOLCommandGrid::IsAgeReached(Context, Age), LogHOLMatch, Display, TEXT("Grid: age %d not reached"), Age);
	ApplyAgeKey(HOLCommandGrid::ClickAge(Context, ChosenAge, Age, Cell), Cell);
}

void AHOLPlayerController::ApplyAgeKey(const FHOLGridKeyResult& Result, const int32 Cell)
{
	switch (Result.Target)
	{
	case EHOLGridKeyTarget::Grid:
		ActivateGridCell(Cell);
		break;
	case EHOLGridKeyTarget::Orders:
		ActivateOrderCell(Cell);
		break;
	case EHOLGridKeyTarget::Build:
	{
		// The ghost of the chosen age's building (one shown before: replaced), the age kept until it is placed or cancelled.
		FHOLGridCommand Command;
		Command.Command = EHOLGridCommand::Build;
		Command.TypeName = Result.TypeName;
		SetChosenAge(Result.ChosenAge);
		ExecuteGridCommand(Command);
		return;
	}
	default:
		break;
	}
	SetChosenAge(Result.ChosenAge);
}

void AHOLPlayerController::SetChosenAge(const int32 Age)
{
	if (Age != ChosenAge)
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Grid: age %s"), Age == INDEX_NONE ? *FString::Printf(TEXT("%d closed"), ChosenAge) : *FString::Printf(TEXT("%d chosen"), Age));
		ChosenAge = Age;
	}
}

void AHOLPlayerController::ActivateGridCell(const int32 Cell)
{
	TArray<FHOLGridCommand> Commands;
	GetGridCommands(Commands);
	if (!Commands.IsValidIndex(Cell) || Commands[Cell].IsNone())
	{
		return;
	}
	ExecuteGridCommand(Commands[Cell]);
}

namespace HOLCommandGridReadLibraryPrivate
{
	// Defined in HOLCommandGridReadLibrary.cpp: the script's feedback view back to the rule's feedback (G-5b, FARAMIR-1127m2).
	FHOLCommandFeedback ToRule(const FHOLFeedbackView& View);
}

void AHOLPlayerController::ExecuteGridCommand(const FHOLGridCommand& Command)
{
	if (IsSpectator())
	{
		return;
	}
	// G-5a (GLORFINDEL-1125md, D839): what these cells do is the script's rule (HOLGridActionBridge -> HOLCommandGridAction::Decide), no twin in a switch:
	// Arm = the one armed mode (SetArmedMode, the click is then the script's, HOLGridGroundClick), None = nothing (greyed cell, Seal without a Monk),
	// Send = this function only EXECUTES the request. Not covered by the script yet, still decided in the switch below: Produce, Research, Trade,
	// Build (their refusals and quotes need the stock / queue / market facts the bridge does not carry: DecideCosted is not reachable from the bridge).
	switch (Command.Command)
	{
	case EHOLGridCommand::HeroAbility:
	case EHOLGridCommand::LightSeal:
	case EHOLGridCommand::KnightChallenge:
	case EHOLGridCommand::NecroticCurse:
	case EHOLGridCommand::RaiseCorpse:
	case EHOLGridCommand::CrusadeCall:
	case EHOLGridCommand::AlarmBell:
	case EHOLGridCommand::GreatHarvest:
	case EHOLGridCommand::Patrol:
	case EHOLGridCommand::AttackMove:
	case EHOLGridCommand::Stop:
	case EHOLGridCommand::Hold:
	case EHOLGridCommand::NecroticRage:
	case EHOLGridCommand::Deploy:
	case EHOLGridCommand::UngarrisonAll:
	case EHOLGridCommand::CancelConstruction:
	case EHOLGridCommand::Specialize:
	case EHOLGridCommand::CancelSpecialization:
	{
		// The facts the rule reads: the own selection; for the Seal the Monks only (the rule takes the first id as the caster, the old switch took the first Monk).
		TArray<int32> SelectedIds;
		for (const uint32 SelectedId : GetOwnSelectedUnits())
		{
			if (Command.Command == EHOLGridCommand::LightSeal || Command.Command == EHOLGridCommand::KnightChallenge || Command.Command == EHOLGridCommand::NecroticCurse || Command.Command == EHOLGridCommand::RaiseCorpse || Command.Command == EHOLGridCommand::GreatHarvest)
			{
				FHOLUnitView Selected;
				if (!HOLUnitView::Find(*GetWorld(), SelectedId, Selected) || !(Command.Command == EHOLGridCommand::LightSeal ? HOLCommandGrid::IsSealCasterType(Selected.TypeName) : Selected.TypeName == FName(Command.Command == EHOLGridCommand::KnightChallenge ? TEXT("VirtuousKnight") : Command.Command == EHOLGridCommand::GreatHarvest ? TEXT("DamnedLord") : TEXT("Necromancer"))))
				{
					continue;
				}
			}
			SelectedIds.Add(static_cast<int32>(SelectedId));
		}
		FHOLGridActionAnswer Answer;
		if (!UHOLGridActionBridge::NativeDecideGridAction(static_cast<int32>(Command.Command), static_cast<int32>(Command.Ability), Command.bGreyed,
				Command.CooldownSeconds, Command.TypeName, SelectedIds, Answer))
		{
			UE_LOG(LogHOLMatch, Warning, TEXT("Grid: no script class answers the grid action (command %d), nothing done"), static_cast<int32>(Command.Command));
			return;
		}
		if (Answer.Kind == HOLGridActionKind::Arm)
		{
			if (Answer.AimMode >= 0)
			{
				SetArmedMode(Answer.AimMode, Answer.RangeCm, Answer.UnitId);
				UE_LOG(LogHOLMatch, Display, TEXT("Grid: armed mode %d (%s), click on the ground"), Answer.AimMode, *Answer.Report.ToString());
			}
			return;
		}
		if (Answer.Kind != HOLGridActionKind::Send)
		{
			UE_CLOG(Command.Command == EHOLGridCommand::HeroAbility, LogHOLMatch, Display, TEXT("Grid: hero ability %d not ready (%d s)"), static_cast<int32>(Command.Ability),
				Command.CooldownSeconds);
			return;
		}
		// Send: the execution only.
		switch (Command.Command)
		{
		case EHOLGridCommand::HeroAbility:
			UE_LOG(LogHOLMatch, Display, TEXT("Grid: hero %s"), Command.Ability == EHOLHeroAbility::LastBulwark ? TEXT("last bulwark") : TEXT("cry"));
			RequestHeroAbility(Command.Ability == EHOLHeroAbility::LastBulwark ? EHOLHeroAbility::LastBulwark : EHOLHeroAbility::CloseRanks, FVector::ZeroVector);
			return;
		case EHOLGridCommand::Stop:
		case EHOLGridCommand::Hold:
		{
			// The active subgroup's units (Tab), all of them for « Tous ».
			const TArray<uint32> Own = GetCommandUnits();
			UE_LOG(LogHOLMatch, Display, TEXT("Order: %d units %s"), Own.Num(), Command.Command == EHOLGridCommand::Hold ? TEXT("hold position") : TEXT("stop"));
			SetArmedMode(-1, 0.0, 0);
			RequestStopUnits(Own, Command.Command == EHOLGridCommand::Hold);
			return;
		}
		case EHOLGridCommand::KnightChallenge:
			// D923: the Knight's Defi, no aim: the script's answer names the ability (HOLUnitAbilityTable) and the caster; the server's ServerCastUnitAbility casts it (HOLKnightChallenge::CastChallenge).
			UE_LOG(LogHOLMatch, Display, TEXT("Grid: knight challenge (ability %d, Knight %d)"), Answer.AbilityId, Answer.UnitId);
			if (Answer.AbilityId >= 0 && Answer.UnitId > 0)
			{
				RequestCastUnitAbility(Answer.AbilityId, static_cast<uint32>(Answer.UnitId), FVector::ZeroVector);
			}
			return;
		case EHOLGridCommand::RaiseCorpse: // GALADRIEL-2230 (D1029): same send as the curse, the script's answer names the ability (HOLRaiseOrder::AbilityId) and the Necromancer.
		case EHOLGridCommand::NecroticCurse:
			// GALADRIEL-1435c: the Necromancer's curse, no aim: the script's answer names the ability (HOLUnitAbilityTable) and the caster; ServerCastUnitAbility casts it (HOLNecroCurse::Decide / CastCurse).
			UE_LOG(LogHOLMatch, Display, TEXT("Grid: necromancer curse (ability %d, Necromancer %d)"), Answer.AbilityId, Answer.UnitId);
			if (Answer.AbilityId >= 0 && Answer.UnitId > 0)
			{
				RequestCastUnitAbility(Answer.AbilityId, static_cast<uint32>(Answer.UnitId), FVector::ZeroVector);
			}
			return;
		case EHOLGridCommand::CrusadeCall:
			// ELROND-1415 (D948): the crusade call button runs the same gesture as hol.Crusade.Request (script HOLControllerCommandsC2 -> ServerCrusadeCall, no target: the server picks the rally).
			UE_LOG(LogHOLMatch, Display, TEXT("Grid: crusade call"));
			ConsoleCommand(TEXT("hol.Crusade.Request"));
			return;
		case EHOLGridCommand::AlarmBell:
			// GLORFINDEL-1320 (D883): the secondary centre's alarm bell, an instant order without aim: the Peasants of the owner near the selected building enter its garrison.
			UE_LOG(LogHOLMatch, Display, TEXT("Grid: alarm bell"));
			UHOLControllerCommandLibrary::RequestAlarmBellSelected(this, UHOLControllerCommandLibrary::AlarmBellRadiusCm);
			return;
		case EHOLGridCommand::GreatHarvest:
			// CELEBORN-0935 (D1089): the Damned Lord's Great Harvest, an instant order without aim: the server's ServerCastGreatHarvest decides (owner, level 10, alive, cool-down).
			UE_LOG(LogHOLMatch, Display, TEXT("Grid: great harvest (Lord %d)"), Answer.UnitId);
			if (Answer.UnitId > 0)
			{
				RequestCastGreatHarvest(static_cast<uint32>(Answer.UnitId));
			}
			return;
		case EHOLGridCommand::NecroticRage:
			UE_LOG(LogHOLMatch, Display, TEXT("Grid: necrotic rage"));
			RequestCastRage(GetOwnSelectedUnits());
			return;
		case EHOLGridCommand::Deploy:
		{
			const TArray<uint32> Own = GetCommandUnits();
			UE_LOG(LogHOLMatch, Display, TEXT("Order: %d units %s"), Own.Num(), Command.bPack ? TEXT("pack up") : TEXT("deploy"));
			SetArmedMode(-1, 0.0, 0);
			RequestToggleDeploy(Own);
			return;
		}
		case EHOLGridCommand::UngarrisonAll:
			// D813 (Q-garrison-ui Q1 C): the Sortir tous cell or its key sends the selected building's whole garrison out.
			UHOLControllerCommandLibrary::RequestUngarrisonAllSelected(this);
			return;
		case EHOLGridCommand::CancelConstruction:
		{
			// The site selected alone, or a subgroup's only building.
			TArray<AHOLBuilding*> Buildings;
			GetCommandBuildings(Buildings);
			if (Buildings.Num() == 1)
			{
				RequestCancelBuilding(Buildings[0]);
			}
			return;
		}
		case EHOLGridCommand::Specialize:
			// SP3 (D332, D684): the Forum's cell asks the server's board (ServerStartSpecialization); the other option replaces the running one.
			RequestSpecialization(Command.Tier, Command.Option);
			return;
		case EHOLGridCommand::CancelSpecialization:
			RequestCancelSpecialization();
			return;
		default:
			return;
		}
	}
	default:
		break;
	}
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	switch (Command.Command)
	{
	case EHOLGridCommand::Produce:
	{
		// What the server would refuse is told and not sent (D282, D313); a full population is told, the unit queued (it waits).
		// G-5b (FARAMIR-1127m2, D839): that verdict is the script's (HOLCommandGridAction::DecideCosted through the bridge); this gathers the facts and executes.
		// A group (D30): spread evenly among the active subgroup's buildings that produce it; every queue full: told so.
		AHOLBuilding* Building = FindProductionBuilding(Command.TypeName);
		const FHOLBuildingTypeRow* Type = Building ? Building->GetType() : nullptr;
		const UHOLUnitSubsystem* Units = GetWorld()->GetSubsystem<UHOLUnitSubsystem>();
		const FHOLUnitTypeRow* UnitType = Units ? Units->FindTypeRow(Command.TypeName) : nullptr;
		if (HOLPlayerState && UnitType)
		{
			const int32 MaxQueue = Type ? Type->MaxQueue : 1;
			FHOLGridCostFactsIn Facts;
			Facts.Stock = HOLPlayerState->GetResources();
			Facts.Cost = UnitType->Cost;
			Facts.QueueLength = Building ? Building->GetProductionQueue().Num() : MaxQueue;
			Facts.MaxQueue = MaxQueue;
			Facts.PopulationUsed = HOLPlayerState->GetPopulationUsed();
			Facts.PopulationCap = HOLPlayerState->GetPopulationCap();
			Facts.Places = UnitType->Population;
			FHOLGridActionAnswer Answer;
			if (!UHOLGridActionBridge::NativeDecideGridActionCosted(static_cast<int32>(Command.Command), static_cast<int32>(Command.Ability), Command.bGreyed,
					Command.CooldownSeconds, Command.TypeName, TArray<int32>(), Facts, Answer))
			{
				UE_LOG(LogHOLMatch, Warning, TEXT("Grid: no script class answers the grid action (produce %s), nothing done"), *Command.TypeName.ToString());
				return;
			}
			if (Answer.Feedback.Kind != EHOLCommandFeedbackKind::None)
			{
				NotifyFeedback(HOLCommandGridReadLibraryPrivate::ToRule(Answer.Feedback));
			}
			if (Answer.Kind != HOLGridActionKind::Send)
			{
				return;
			}
		}
		if (Building)
		{
			UE_CLOG(HasBuildingGroup(), LogHOLMatch, Display, TEXT("Grid: %s queued at %s (#%u), subgroup %s"), *Command.TypeName.ToString(),
				*DescribeBuilding(Building), Building->GetUniqueID(), *DescribeSubgroup());
			LastProductionBuilding.Add(Command.TypeName, Building->GetUniqueID());
			if (!HOLRpcScriptRoute_Haldir1117n::RouteQueueProduction(this, Building, Command.TypeName)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("QueueProduction")); }
		}
		return;
	}
	case EHOLGridCommand::Research:
	{
		// A technology (T4, GDD 11): at the building of its type that takes it (the next of a group's even spread). What the
		// rules, the stock or the queue refuse is told and not sent; the server checks it all again.
			// G-5b rest (FARAMIR-1127m3, D839): the verdict (not implemented = "soon", no producer = nothing, queues full, the rule's refusals) is the script's
			// (HOLCommandGridAction::DecideCosted through the bridge); this gathers the technology's facts and executes.
			if (!HOLPlayerState)
			{
				return;
			}
			FHOLGridCostFactsIn Facts;
			AHOLBuilding* Building = GatherResearchFacts(Command.TypeName, Facts);
			{
				FHOLGridActionAnswer Answer;
				if (!UHOLGridActionBridge::NativeDecideGridActionCosted(static_cast<int32>(Command.Command), static_cast<int32>(Command.Ability), Command.bGreyed,
						Command.CooldownSeconds, Command.TypeName, TArray<int32>(), Facts, Answer))
				{
					UE_LOG(LogHOLMatch, Warning, TEXT("Grid: no script class answers the grid action (research %s), nothing done"), *Command.TypeName.ToString());
					return;
				}
				if (Answer.Feedback.Kind != EHOLCommandFeedbackKind::None)
				{
					UE_LOG(LogHOLMatch, Display, TEXT("Grid: %s not researched"), *Command.TypeName.ToString());
					NotifyFeedback(HOLCommandGridReadLibraryPrivate::ToRule(Answer.Feedback));
				}
				if (Answer.Kind != HOLGridActionKind::Send || !Building)
				{
					return;
				}
			}
			UE_LOG(LogHOLMatch, Display, TEXT("Grid: research %s at %s (#%u)"), *Command.TypeName.ToString(), *DescribeBuilding(Building), Building->GetUniqueID());
		LastProductionBuilding.Add(Command.TypeName, Building->GetUniqueID());
		if (!HOLRpcScriptRoute_Haldir1117n::RouteQueueProduction(this, Building, Command.TypeName)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("QueueProduction")); }
		return;
	}
	case EHOLGridCommand::Trade:
	{
		// M5: 100 goods (Shift: 500) at the selected Market, or at the first finished one of the group. What the server would
		// refuse for the stock is told and not sent, the price being the book's as this machine has it (the server prices it).
		AHOLBuilding* Market = GetOwnSelection();
		if (!Market || Market->GetTypeName() != HOLBuildingTypeNames::Market)
		{
			TArray<AHOLBuilding*> Group;
			GetSelectedBuildings(Group);
			Market = nullptr;
			for (AHOLBuilding* Each : Group)
			{
				if (Each->GetTypeName() == HOLBuildingTypeNames::Market && Each->IsFinished())
				{
					Market = Each;
					break;
				}
			}
		}
		const AHOLGameState* HOLGameState = GetWorld()->GetGameState<AHOLGameState>();
		HOLMarket::FSettings Settings;
		if (!Market || !HOLPlayerState || !HOLGameState || !HOLGameState->HasMarketBook() || !HOLMarket::LoadStandardSettings(Settings))
		{
			return;
		}
		const int32 Lots = IsInputKeyDown(EKeys::LeftShift) || IsInputKeyDown(EKeys::RightShift) ? 5 : 1;
		FHOLResources Unused;
		const HOLMarket::FTrade Quote = UHOLMarketSubsystem::Apply(GetWorld(), Settings, HOLGameState->GetMarketBook(), HOLPlayerState->GetResources(), Command.Resource, Lots,
			Command.bBuy, Unused);
			// G-5b rest (FARAMIR-1127m3, D839): what the refusal tells (which resource is short) is the script's (HOLCommandGridAction::DecideCosted through the bridge);
			// the quote itself is already the script's market rule (UHOLMarketSubsystem::Apply), this only carries its outcome and executes.
			FHOLGridCostFactsIn TradeFacts;
			TradeFacts.bTradeReady = true;
			TradeFacts.TradeResource = Command.Resource;
			TradeFacts.bQuoteOk = Quote.bOk;
			TradeFacts.bQuoteGold = Quote.Reason == FName(TEXT("gold"));
			FHOLGridActionAnswer TradeAnswer;
			if (!UHOLGridActionBridge::NativeDecideGridActionCosted(static_cast<int32>(Command.Command), static_cast<int32>(Command.Ability), Command.bGreyed,
					Command.CooldownSeconds, Command.TypeName, TArray<int32>(), TradeFacts, TradeAnswer))
			{
				UE_LOG(LogHOLMatch, Warning, TEXT("Grid: no script class answers the grid action (trade), nothing done"));
				return;
			}
			if (TradeAnswer.Kind != HOLGridActionKind::Send)
			{
				if (TradeAnswer.Feedback.Kind != EHOLCommandFeedbackKind::None)
				{
					UE_LOG(LogHOLMatch, Display, TEXT("Grid: Market %s %d lots of resource %d refused (%s)"), Command.bBuy ? TEXT("buy") : TEXT("sell"), Lots,
						static_cast<int32>(Command.Resource), *Quote.Reason.ToString());
					NotifyFeedback(HOLCommandGridReadLibraryPrivate::ToRule(TradeAnswer.Feedback));
				}
				return;
			}
		UE_LOG(LogHOLMatch, Display, TEXT("Grid: Market %s %d lots of resource %d for %d gold"), Command.bBuy ? TEXT("buy") : TEXT("sell"), Lots,
			static_cast<int32>(Command.Resource), Quote.Gold);
		RequestMarketTrade(static_cast<int32>(Command.Resource), Lots, Command.bBuy);
		return;
	}
	case EHOLGridCommand::Build:
	{
		// Not enough resources: a short message, no ghost (D313). G-5b (FARAMIR-1127m2, D839): the verdict (refuse / place) is the script's
		// (HOLCommandGridAction::DecideCosted through the bridge); this gathers the facts and executes (BeginPlacement).
		const FHOLBuildingTypeRow* Type = UHOLBuildingSettings::FindType(Command.TypeName);
		if (HOLPlayerState && Type)
		{
			FHOLGridCostFactsIn Facts;
			Facts.Stock = HOLPlayerState->GetResources();
			Facts.Cost = UHOLBuildingSettings::GetBuildCost(GetWorld(), Command.TypeName, HOLPlayerState->GetPlayerIndex());
			FHOLGridActionAnswer Answer;
			if (!UHOLGridActionBridge::NativeDecideGridActionCosted(static_cast<int32>(Command.Command), static_cast<int32>(Command.Ability), Command.bGreyed,
					Command.CooldownSeconds, Command.TypeName, TArray<int32>(), Facts, Answer))
			{
				UE_LOG(LogHOLMatch, Warning, TEXT("Grid: no script class answers the grid action (build %s), nothing done"), *Command.TypeName.ToString());
				return;
			}
			if (Answer.Kind != HOLGridActionKind::Place)
			{
				if (Answer.Feedback.Kind != EHOLCommandFeedbackKind::None)
				{
					UE_LOG(LogHOLMatch, Display, TEXT("Grid: %s not placed"), *Command.TypeName.ToString());
					NotifyFeedback(HOLCommandGridReadLibraryPrivate::ToRule(Answer.Feedback));
				}
				return;
			}
		}
		// CELEBORN-1240: a wall (finished or ghost) selected + the Gate case = the wall becomes a gate where there is room (default gesture, Retours\Q-wall-gate-clic-1240.md).
		if (Command.TypeName == FName(TEXT("PalisadeGate")))
		{
			TArray<AHOLBuilding*> SelectedWalls;
			GetSelectedBuildings(SelectedWalls);
			if (SelectedWalls.Num() == 1 && SelectedWalls[0] && UHOLWallLineBridge::NativeIsWallType(SelectedWalls[0]->GetTypeName()))
			{
				RequestGateOnWall(SelectedWalls[0]->GetActorLocation(), bSelectAddHeld);
				return;
			}
		}
		BeginPlacement(Command.TypeName);
		return;
	}

	default:
		return;
	}
}

AHOLBuilding* AHOLPlayerController::FindProductionBuilding(const FName TypeName, bool* bOutAny) const
{
	TArray<AHOLBuilding*> Buildings;
	GetCommandBuildings(Buildings);
	TArray<AHOLBuilding*> Producers;
	TArray<FHOLQueueChoice> Choices;
	// A technology (T4) is "produced" by the buildings of the type its row names, in the same queue as the units.
	const FHOLTechnologyRow* Technology = UHOLTechnologySettings::FindTechnology(TypeName);
	for (AHOLBuilding* Building : Buildings)
	{
		// A building under construction produces nothing (D312), nor a main forum down (V2.3a).
		const FHOLBuildingTypeRow* Type = Building->IsFinished() && !Building->IsForumDown() ? Building->GetType() : nullptr;
		if (Type && (Type->Produces.Contains(TypeName) || (Technology && Technology->Building == Building->GetTypeName())))
		{
			Producers.Add(Building);
			Choices.Add({ Building->GetProductionQueue().Num(), Type->MaxQueue, Building->GetUniqueID() });
		}
	}
	if (bOutAny)
	{
		*bOutAny = !Producers.IsEmpty();
	}
	const uint32* LastKey = LastProductionBuilding.Find(TypeName);
	const int32 Index = HOLCommandGrid::PickEvenly(Choices, LastKey ? *LastKey : 0);
	return Index == INDEX_NONE ? nullptr : Producers[Index];
}

AHOLBuilding* AHOLPlayerController::GatherResearchFacts(const FName Technology, FHOLGridCostFactsIn& OutFacts) const
{
	// G-5b rest (FARAMIR-1128a, D839): the facts only; the verdict on them is the script's (HOLCommandGridAction::DecideCosted).
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	const FHOLTechnologyRow* Row = UHOLTechnologySettings::FindTechnology(Technology);
	bool bAny = false;
	AHOLBuilding* Building = FindProductionBuilding(Technology, &bAny);
	OutFacts.Stock = HOLPlayerState ? HOLPlayerState->GetResources() : FHOLResources();
	OutFacts.bTechInTable = Row != nullptr;
	OutFacts.bTechImplemented = !Row || Row->Implemented;
	OutFacts.bProducerExists = bAny;
	OutFacts.bBuildingFound = Building != nullptr;
	if (HOLPlayerState && Row && Building)
	{
		OutFacts.QueueLength = Building->GetProductionQueue().Num();
		OutFacts.MaxQueue = Building->GetType() ? Building->GetType()->MaxQueue : 1;
		const int32 Slot = HOLPlayerState->GetPlayerIndex();
		const AHOLGameState* TierState = GetWorld() ? GetWorld()->GetGameState<AHOLGameState>() : nullptr;
		OutFacts.Tech.HeroTier = TierState ? TierState->GetTier(Slot) : 0;
		OutFacts.Tech.HeroLevel = UHOLHeroLibrary::GetHeroLevel(this, Slot);
		OutFacts.Tech.bRequiresDone = Row->Requires.IsNone() || HOLPlayerState->GetTechnologies().Has(Row->Requires);
		OutFacts.Tech.bBuildingFinished = Building->IsFinished() && Building->GetTypeName() == Row->Building;
		OutFacts.Tech.bResearched = HOLPlayerState->GetTechnologies().Has(Technology);
		for (FHOLBuildingIterator It(GetWorld()); It && !OutFacts.Tech.bQueued; ++It)
		{
			OutFacts.Tech.bQueued = It->GetOwnerPlayer() == Slot && HOLTechnology::IsQueued(It->GetProductionQueue(), Technology);
		}
	}
	return Building;
}

FHOLCommandFeedback AHOLPlayerController::GetResearchFeedback(const FName Technology) const
{
	if (!GetHOLPlayerState())
	{
		return FHOLCommandFeedback();
	}
	FHOLGridCostFactsIn Facts;
	GatherResearchFacts(Technology, Facts);
	FHOLGridActionAnswer Answer;
	if (!UHOLGridActionBridge::NativeDecideGridActionCosted(static_cast<int32>(EHOLGridCommand::Research), 0, false, 0, Technology, TArray<int32>(), Facts, Answer))
	{
		return FHOLCommandFeedback();
	}
	return HOLCommandGridReadLibraryPrivate::ToRule(Answer.Feedback);
}

void AHOLPlayerController::NotifyFeedback(const FHOLCommandFeedback& Feedback)
{
	UE_LOG(LogHOLMatch, Display, TEXT("Command feedback: %s"), *HOLCommandGrid::Describe(Feedback));
	OnCommandFeedback.Broadcast(Feedback);
}

void AHOLPlayerController::RequestProduction(const FName TypeName)
{
	if (AHOLBuilding* Building = GetOwnSelection())
	{
		if (!HOLRpcScriptRoute_Haldir1117n::RouteQueueProduction(this, Building, TypeName)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("QueueProduction")); }
	}
}

void AHOLPlayerController::RequestCancelProduction(const int32 Index)
{
	if (IsSpectator())
	{
		return;
	}
	if (AHOLBuilding* Building = GetOwnSelection())
	{
		if (!HOLRpcScriptRoute_Haldir1117n::RouteCancelProduction(this, Building, Index)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CancelProduction")); }
	}
}

void AHOLPlayerController::RequestTribute(const int32 Receiver, const int32 Resource, const int32 Amount)
{
	if (IsSpectator())
	{
		return;
	}
	if (AHOLBuilding* Building = GetOwnSelection())
	{
		if (!HOLRpcScriptRoute_Haldir1117n::RouteTribute(this, Building, Receiver, Resource, Amount)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("Tribute")); }
	}
}

void AHOLPlayerController::RequestPanelTribute(const int32 Receiver, const int32 Resource, const int32 Amount)
{
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	if (IsSpectator() || !HOLPlayerState)
	{
		return;
	}
	for (FHOLBuildingIterator It(GetWorld()); It; ++It)
	{
		if (It->GetOwnerPlayer() == HOLPlayerState->GetPlayerIndex() && It->GetTypeName() == HOLBuildingTypeNames::Market && It->IsFinished())
		{
			if (!HOLRpcScriptRoute_Haldir1117n::RouteTribute(this, *It, Receiver, Resource, Amount)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("Tribute")); }
			return;
		}
	}
}

void AHOLPlayerController::RequestMarketTrade(const int32 Resource, const int32 Lots, const bool bBuy)
{
	if (IsSpectator())
	{
		return;
	}
	if (AHOLBuilding* Building = GetOwnSelection())
	{
		if (!HOLRpcScriptRoute_Haldir1117n::RouteMarketTrade(this, Building, Resource, Lots, bBuy)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("MarketTrade")); }
	}
}

void AHOLPlayerController::RequestMoveUnits(const TConstArrayView<uint32> UnitIds, const FVector& Target, const bool bQueue)
{
	if (UnitIds.Num() > 0)
	{
		UHOLFollowBridge::NativeManualOrder(this, UnitIds); // a manual order ends the Follow of these units (GLORFINDEL-1121sm)
		if (!HOLRpcScriptRoute_Haldir1117n::RouteMove(this, UnitIds, Target, bQueue)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("Move")); }
	}
}

void AHOLPlayerController::SendFollowMove(const TConstArrayView<uint32> UnitIds, const FVector& Target)
{
	if (UnitIds.Num() > 0 && !HOLRpcScriptRoute_Haldir1117n::RouteMove(this, UnitIds, Target, false)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("FollowMove")); }
}

void AHOLPlayerController::SendFollowAttack(const TConstArrayView<uint32> UnitIds, const uint32 TargetUnitId)
{
	if (UnitIds.Num() > 0 && TargetUnitId != 0 && !HOLRpcScriptRoute_Haldir1117n::RouteAttackUnit(this, UnitIds, TargetUnitId, false)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("FollowAttack")); }
}

void AHOLPlayerController::RequestAttackUnit(const TConstArrayView<uint32> UnitIds, const uint32 TargetUnitId, const bool bQueue)
{
	if (UnitIds.Num() > 0 && TargetUnitId != 0)
	{
		UHOLFollowBridge::NativeManualOrder(this, UnitIds); // a manual order ends the Follow of these units (GLORFINDEL-1121sm)
		if (!HOLRpcScriptRoute_Haldir1117n::RouteAttackUnit(this, UnitIds, TargetUnitId, bQueue)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("AttackUnit")); }
	}
}

void AHOLPlayerController::RequestHealUnit(const TConstArrayView<uint32> UnitIds, const uint32 TargetUnitId, const bool bQueue)
{
	if (UnitIds.Num() > 0 && TargetUnitId != 0)
	{
		UHOLFollowBridge::NativeManualOrder(this, UnitIds); // a manual order ends the Follow of these units (GLORFINDEL-1121sm)
		if (!HOLRpcScriptRoute_Haldir1117n::RouteHealUnit(this, UnitIds, TargetUnitId, bQueue)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("HealUnit")); }
	}
}

void AHOLPlayerController::DoHealUnit(const TArray<uint32>& UnitIds, const uint32 TargetUnitId, const bool bQueue)
{
	// The units walk to the ally as a move order would (D288: the player's own units alone); the ones that heal also take it as the unit
	// to heal first (HOLHealProcessor); an enemy or an unknown unit is no order at all.
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	const UHOLUnitSubsystem* Units = GetWorld() ? GetWorld()->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	FHOLUnitView Target;
	if (!HOLPlayerState || !Units || !Units->GetUnitView(TargetUnitId, Target))
	{
		return;
	}
	const int32 Slot = HOLPlayerState->GetPlayerIndex();
	if (FHOLCampTable::FromWorld(GetWorld()).AreHostile(Target.OwnerPlayer, Slot))
	{
		return;
	}
	// The healers do not walk to the ally's place: the heal processor walks them only until the ally is within their heal range, follows it
	// if it moves off, and ends the order when it is dead or healed (E-monk-soigner, v2). Only the others walk there as a move order.
	TArray<uint32> Walkers;
	for (const uint32 UnitId : UnitIds)
	{
		FHOLUnitView View;
		const FHOLUnitTypeRow* Row = Units->GetUnitView(UnitId, View) ? Units->FindTypeRow(View.TypeName) : nullptr;
		if (Row && View.OwnerPlayer == Slot && Row->HealRate > 0.f)
		{
			if (UnitId != TargetUnitId)
			{
				UHOLHealProcessor::OrderHeal(UnitId, TargetUnitId);
				UE_LOG(LogHOLMatch, Display, TEXT("Order: #%u (slot %d) heals #%u first"), UnitId, Slot, TargetUnitId);
			}
		}
		else
		{
			Walkers.Add(UnitId);
		}
	}
	if (!Walkers.IsEmpty())
	{
		HOLPlayerOrders::Move(*GetWorld(), Slot, Walkers, Target.Location, bQueue);
	}
}

void AHOLPlayerController::RequestAttackMove(const TConstArrayView<uint32> UnitIds, const FVector& Target, const bool bQueue)
{
	if (UnitIds.Num() > 0)
	{
		UHOLFollowBridge::NativeManualOrder(this, UnitIds); // a manual order ends the Follow of these units (GLORFINDEL-1121sm)
		if (!HOLRpcScriptRoute_Haldir1117n::RouteAttackMove(this, UnitIds, Target, bQueue)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("AttackMove")); }
	}
}

void AHOLPlayerController::RequestStopUnits(const TConstArrayView<uint32> UnitIds, const bool bHold)
{
	if (UnitIds.Num() > 0)
	{
		UHOLFollowBridge::NativeManualOrder(this, UnitIds); // a manual order ends the Follow of these units (GLORFINDEL-1121sm)
		if (!HOLRpcScriptRoute_Haldir1117n::RouteStop(this, UnitIds, bHold)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("Stop")); }
	}
}

void AHOLPlayerController::RequestToggleDeploy(const TConstArrayView<uint32> UnitIds)
{
	if (UnitIds.Num() > 0)
	{
		UHOLFollowBridge::NativeManualOrder(this, UnitIds); // a manual order ends the Follow of these units (GLORFINDEL-1122m, D818)
		HOLDeploy::NoteOrder(DeployWatch, GetWorld() ? GetWorld()->GetTimeSeconds() : 0.0); // D869b: the bar's clock starts now
		if (!HOLRpcScriptRoute_Haldir1117n::RouteToggleDeploy(this, UnitIds)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("ToggleDeploy")); }
	}
}

// D846: the right-button drag was a direct RPC call in OrderLineAt; it is a Request now (the route, the cvar and the measure need one). Same behaviour: no unit, no order.
void AHOLPlayerController::RequestMoveUnitsInLine(const TConstArrayView<uint32> UnitIds, const FVector& Start, const FVector& End, const bool bWidth, const bool bQueue)
{
	if (UnitIds.Num() > 0)
	{
		UHOLFollowBridge::NativeManualOrder(this, UnitIds); // a manual order ends the Follow of these units (GLORFINDEL-1121sm)
		if (!HOLRpcScriptRoute_Haldir1117n::RouteMoveInLine(this, UnitIds, Start, End, bWidth, bQueue)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("MoveInLine")); }
	}
}

TArray<uint32> AHOLPlayerController::GetOwnSelectedSoldiers() const
{
	TArray<uint32> Soldiers;
	for (const uint32 UnitId : GetOwnSelectedUnits())
	{
		FHOLUnitView View;
		if (HOLUnitView::Find(*GetWorld(), UnitId, View) && View.CarryCapacity == 0)
		{
			Soldiers.Add(UnitId);
		}
	}
	return Soldiers;
}

void AHOLPlayerController::AttackMoveAt(const FVector2D& ViewportFraction, const bool bQueue)
{
	if (IsAttackMoveArmed())
	{
		SetArmedMode(-1, 0.0, 0);
	}
	const FVector2D Pixels = ToPixels(ViewportFraction);
	FVector Origin, Direction, Ground;
	// The soldiers of the active subgroup (Tab), all of them for « Tous ».
	TArray<uint32> Soldiers = GetOwnSelectedSoldiers();
	const TArray<uint32> CommandUnits = GetCommandUnits();
	Soldiers.RemoveAll([&CommandUnits](const uint32 UnitId) { return !CommandUnits.Contains(UnitId); });
	if (Soldiers.IsEmpty() || !RTSCamera || !DeprojectScreenPositionToWorld(Pixels.X, Pixels.Y, Origin, Direction) || !RTSCamera->GetGroundPoint(Origin, Direction, Ground))
	{
		return;
	}
	// E-diplomacy (the user, 2026-11-05): the click on a unit or a building of a NEUTRAL player (an adversary that does not fire on its own, D401) gives the
	// attack order as the right click does, as at an enemy; the stance is not touched. At an enemy or at the ground the attack-move goes on as before.
	if (const AHOLPlayerState* OwnState = GetHOLPlayerState())
	{
		const FHOLCampTable Camps = FHOLCampTable::FromWorld(GetWorld());
		const int32 Me = OwnState->GetPlayerIndex();
		bool bDirect = false;
		const uint32 UnderId = FindTargetAt(ViewportFraction, bDirect);
		FHOLUnitView Under;
		AHOLBuilding* UnderBuilding = FindBuildingAt(ViewportFraction);
		if (UnderId != 0 && (bDirect || !UnderBuilding) && HOLUnitView::Find(*GetWorld(), UnderId, Under) && Camps.IsPassiveAdversary(Under.OwnerPlayer, Me))
		{
			UE_LOG(LogHOLMatch, Display, TEXT("Order: %d units attack-move on #%u %s of slot %d (neutral): a direct attack%s"), Soldiers.Num(), UnderId, *Under.TypeName.ToString(), Under.OwnerPlayer,
				bQueue ? TEXT(", queued") : TEXT(""));
			RequestAttackUnit(Soldiers, UnderId, bQueue);
			OnAttackOrderGiven.Broadcast(Under.Location);
			UHOLCombatSoundSubsystem::RaiseOrder(GetWorld(), UHOLCombatSoundSubsystem::AttackKind, Soldiers, Under.Location); // AR6-d
			return;
		}
		if (UnderBuilding && Camps.IsPassiveAdversary(UnderBuilding->GetOwnerPlayer(), Me) && UnderBuilding->IsSeenHere() && !UnderBuilding->IsFoundation())
		{
			UE_LOG(LogHOLMatch, Display, TEXT("Order: %d units attack-move on %s (neutral): a direct attack%s"), Soldiers.Num(), *DescribeBuilding(UnderBuilding), bQueue ? TEXT(", queued") : TEXT(""));
			RequestAttackBuilding(Soldiers, UnderBuilding, bQueue);
			OnAttackOrderGiven.Broadcast(UnderBuilding->GetActorLocation());
			UHOLCombatSoundSubsystem::RaiseOrder(GetWorld(), UHOLCombatSoundSubsystem::AttackKind, Soldiers, UnderBuilding->GetActorLocation()); // AR6-d
			return;
		}
	}
	UE_LOG(LogHOLMatch, Display, TEXT("Order: %d units attack-move to (%.0f, %.0f)%s"), Soldiers.Num(), Ground.X, Ground.Y, bQueue ? TEXT(", queued") : TEXT(""));
	RequestAttackMove(Soldiers, Ground, bQueue);
	OnAttackOrderGiven.Broadcast(Ground);
	UHOLCombatSoundSubsystem::RaiseOrder(GetWorld(), UHOLCombatSoundSubsystem::AttackKind, Soldiers, Ground); // AR6-d
}

void AHOLPlayerController::SetFactionAim(int32 Index, double RangeCm)
{
	if (RangeCm > 0.0)
	{
		FactionAimRangeCm = RangeCm;
	}
	bFactionAimClicked = false;
	if (Index < 0)
	{
		FactionAimIndex = -1;
		ArmedUnitId = 0;
		return;
	}
	// One mode at a time: the aim takes over placement, a chosen age, attack-move and the banner.
	if (IsPlacing())
	{
		EndPlacement();
	}
	SetChosenAge(INDEX_NONE);
	FactionAimIndex = Index;
}

int32 AHOLPlayerController::GetFactionAim() const
{
	return FactionAimIndex;
}

double AHOLPlayerController::GetFactionAimRangeCm() const
{
	return FactionAimRangeCm;
}

bool AHOLPlayerController::ConsumeFactionAimClick(FVector& OutPoint, int32& OutIndex)
{
	if (!bFactionAimClicked || FactionAimIndex < 0)
	{
		return false;
	}
	bFactionAimClicked = false;
	OutPoint = FactionAimPoint;
	OutIndex = FactionAimIndex;
	return true;
}

void AHOLPlayerController::SetArmedMode(const int32 Mode, const double RangeCm, const int32 UnitId)
{
	SetFactionAim(Mode, RangeCm);
	ArmedUnitId = Mode >= 0 ? UnitId : 0;
}

int32 AHOLPlayerController::GetArmedMode() const
{
	return FactionAimIndex;
}

EMouseCursor::Type AHOLPlayerController::GetWantedMouseCursor() const
{
	// The patrol (mode 104) waits for its point with the same red cross as the attack-move: its legs are attack-moves.
	return HOLCommandGrid::GetMouseCursor(IsAttackMoveArmed() || IsPatrolArmed(), IsPlacing());
}

int32 AHOLPlayerController::GetArmedUnitId() const
{
	return ArmedUnitId;
}

bool AHOLPlayerController::ConsumeArmedClick(FVector& OutPoint, int32& OutMode)
{
	return ConsumeFactionAimClick(OutPoint, OutMode);
}

void AHOLPlayerController::ScriptEscape()
{
	HandleDeselect();
}

void AHOLPlayerController::ScriptRightClick()
{
	HandleOrder();
}

bool AHOLPlayerController::GetCursorGroundPoint(FVector& OutPoint) const{
	FVector2D Fraction;
	FVector Origin, Direction;
	if (!RTSCamera || !GetCursorFraction(Fraction))
	{
		return false;
	}
	const FVector2D Pixels = ToPixels(Fraction);
	return DeprojectScreenPositionToWorld(Pixels.X, Pixels.Y, Origin, Direction) && RTSCamera->GetGroundPoint(Origin, Direction, OutPoint);
}

void AHOLPlayerController::RequestGatherUnits(const TConstArrayView<uint32> UnitIds, const int32 SourceIndex, const bool bQueue)
{
	if (UnitIds.Num() > 0 && SourceIndex != INDEX_NONE)
	{
		UHOLFollowBridge::NativeManualOrder(this, UnitIds); // a manual order ends the Follow of these units (GLORFINDEL-1122m, D818)
		if (!HOLRpcScriptRoute_Haldir1117n::RouteGather(this, UnitIds, SourceIndex, bQueue)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("Gather")); }
	}
}

void AHOLPlayerController::RequestRallyPoint(const FVector& Point, const int32 SourceIndex, AHOLBuilding* Site, const bool bQueue)
{
	if (AHOLBuilding* Building = GetOwnSelection())
	{
		RequestSetRallyPointOf(Building, Point, SourceIndex, Site, bQueue);
	}
}

// D846: the rally point of ONE building (the group's salve sends one RPC per producing building, as before); the same Request for the selected one and each of the group.
void AHOLPlayerController::RequestSetRallyPointOf(AHOLBuilding* Building, const FVector& Point, const int32 SourceIndex, AHOLBuilding* Site, const bool bQueue)
{
	if (Building)
	{
		if (!HOLRpcScriptRoute_Haldir1117n::RouteSetRally(this, Building, Point, SourceIndex, Site, bQueue)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("SetRally")); }
	}
}
void AHOLPlayerController::BeginPlacement(const FName TypeName)
{
	if (IsSpectator())
	{
		return;
	}
	const FHOLBuildingTypeRow* Type = TypeName.IsNone() ? nullptr : UHOLBuildingSettings::FindType(TypeName);
	if (!Type || !UHOLBuildingSettings::IsBuildableBy(GetWorld(), TypeName, GetHOLPlayerState() ? GetHOLPlayerState()->GetPlayerIndex() : INDEX_NONE))
	{
		UE_LOG(LogHOLMatch, Warning, TEXT("Placement: %s is not built by builders"), *TypeName.ToString());
		return;
	}
	PlacementType = TypeName;
	bGhostShown = false;
	GhostReason.Reset();
	UE_LOG(LogHOLMatch, Display, TEXT("Placement: %s (cost %s)"), *TypeName.ToString(), *Type->Cost.ToString());
	UpdatePlacementGhost();
}

void AHOLPlayerController::EndPlacement()
{
	if (!IsPlacing())
	{
		return;
	}
	UE_LOG(LogHOLMatch, Display, TEXT("Placement: ended"));
	PlacementType = NAME_None;
	bGhostShown = false;
	bWallDragging = false;
	WallDragCells.Reset();
}

bool AHOLPlayerController::GetPlacementGhost(FName& OutType, FBox2D& OutFootprint, double& OutGroundZ, bool& bOutValid) const
{
	if (!IsPlacing() || !bGhostShown)
	{
		return false;
	}
	OutType = PlacementType;
	OutFootprint = GhostFootprint;
	OutGroundZ = GhostGroundZ;
	bOutValid = bGhostValid;
	return true;
}

bool AHOLPlayerController::CheckPlacementHere(const FName TypeName, const FBox2D& Footprint, FString& OutReason, FHOLCommandFeedback* OutFeedback, const float Yaw) const
{
	OutReason.Reset();
	if (OutFeedback)
	{
		*OutFeedback = FHOLCommandFeedback();
	}
	const FHOLBuildingTypeRow* Type = UHOLBuildingSettings::FindType(TypeName);
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	if (!Type || !HOLPlayerState)
	{
		OutReason = TEXT("unknown");
		return false;
	}
	const EHOLPlacementRefusal Refusal = UHOLConstructionSubsystem::CheckPlacement(*GetWorld(), Footprint, HOLPlayerState->GetPlayerIndex(), nullptr, TypeName, Yaw);
	if (Refusal != EHOLPlacementRefusal::None)
	{
		OutReason = UHOLConstructionSubsystem::DescribeRefusal(Refusal);
		if (OutFeedback)
		{
			OutFeedback->Kind = EHOLCommandFeedback::PlacementRefused;
			OutFeedback->Refusal = Refusal;
		}
		return false;
	}
	const FHOLCommandFeedback Cost = HOLCommandGrid::CheckBuild(HOLPlayerState->GetResources(), UHOLBuildingSettings::GetBuildCost(GetWorld(), TypeName, HOLPlayerState->GetPlayerIndex()));
	if (!Cost.IsNone())
	{
		OutReason = TEXT("not enough resources");
		if (OutFeedback)
		{
			*OutFeedback = Cost;
		}
		return false;
	}
	return true;
}

void AHOLPlayerController::UpdatePlacementGhost()
{
	const FHOLBuildingTypeRow* Type = UHOLBuildingSettings::FindType(PlacementType);
	FVector2D Cursor;
	FVector Origin, Direction, Ground;
	const bool bCursor = GetCursorFraction(Cursor);
	const FVector2D Pixels = ToPixels(Cursor);
	if (!Type || !RTSCamera || !bCursor || !DeprojectScreenPositionToWorld(Pixels.X, Pixels.Y, Origin, Direction)
		|| !RTSCamera->GetGroundPoint(Origin, Direction, Ground))
	{
		bGhostShown = false;
		return;
	}
	// F4 drag of a wall type: the cells shown follow the cursor, from the script rule (one source with the server's Validate).
	if (bWallDragging)
	{
		WallDragEnd = Ground; WallDragCells = UHOLWallLineBridge::NativeDragCells(WallDragStart, Ground, WallDragTile);
	}
	// Checked again every frame: the stock, the buildings and the sources change under a ghost that stays still.
	// ELROND-1128b: an oriented gate: the axis the server will give it (the same script rule, GatePoseAlongX, on the standing pieces of the seat), then the footprint of that axis.
	float GhostYawNow = 0.f;
	int32 ObliqueGhost = 0;
	const int32 GateSubDivision = HOLConstruction::GetWallSubDivision();
	const AHOLPlayerState* GatePlayerState = GetHOLPlayerState();
	if (PlacementType == FName(TEXT("PalisadeGate")) && GatePlayerState && GateSubDivision > 1)
	{
		TArray<FIntPoint> StandingCells;
		TArray<FName> StandingTypes;
		TArray<int32> StandingOwners;
		TArray<AHOLBuilding*> StandingBuildings;
		TArray<bool> StandingFinished;
		UHOLConstructionReadLibrary::GetStandingBuildingCells(this, GateSubDivision, StandingCells, StandingTypes, StandingOwners, StandingBuildings, StandingFinished);
		// D1043 / D1044 (CELEBORN-1746): on a wall of the seat that is not straight, the ghost takes the server's pose (HOLWallLine::ObliqueGate: the centre of 4 consecutive pieces,
		// the wall's yaw) or is refused (fewer consecutive pieces under the aim). C++ because the ghost lives here; the rule stays the script's (NativeObliqueGate).
		FVector ObliquePoint = Ground;
		double ObliqueYaw = 0.0;
		ObliqueGhost = UHOLWallLineBridge::NativeObliqueGate(PlacementType, Ground, UHOLBuildingSettings::GetTileSize() / GateSubDivision, GateSubDivision, GatePlayerState->GetPlayerIndex(), StandingBuildings, StandingTypes, StandingOwners, ObliquePoint, ObliqueYaw);
		if (ObliqueGhost != 0)
		{
			Ground = FVector(ObliquePoint.X, ObliquePoint.Y, Ground.Z);
			GhostYawNow = static_cast<float>(ObliqueYaw);
		}
		else
		{
			// CELEBORN-1636: aimed near a wall of the seat, the ghost sits on the wall where the server will lay it (the script rule HOLWallLine::GateSnapPoint, hol.Wall.GateSnapRadius).
			Ground = UHOLWallLineBridge::NativeGateSnapPoint(PlacementType, Ground, UHOLBuildingSettings::GetTileSize() / GateSubDivision, GateSubDivision, GatePlayerState->GetPlayerIndex(), StandingCells, StandingTypes, StandingOwners, StandingFinished);
			if (!UHOLWallLineBridge::NativeGateAlongX(PlacementType, Ground, UHOLBuildingSettings::GetTileSize() / GateSubDivision, GateSubDivision, GatePlayerState->GetPlayerIndex(), StandingCells, StandingTypes, StandingOwners, StandingFinished))
			{
				GhostYawNow = 90.f;
			}
		}
	}
	FBox2D Footprint = UHOLConstructionSubsystem::SnapFootprint(*Type, Ground, GhostYawNow);
	FString Reason;
	bool bValid = CheckPlacementHere(PlacementType, Footprint, Reason, &GhostFeedback, GhostYawNow);
	// On a building or a source, the ghost goes to the nearest free spot beside it, up to 4 tiles away (the user's trial
	// of J7b, feedback 3): a click places it there (the server checks it again). Without the resources, or refused for
	// another reason (out of the map, an enemy centre, the navmesh), it stays red under the cursor.
	FString Moved;
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	if (!bValid && ObliqueGhost == 0 && HOLPlayerState && GhostFeedback.Kind == EHOLCommandFeedback::PlacementRefused
		&& (GhostFeedback.Refusal == EHOLPlacementRefusal::Building || GhostFeedback.Refusal == EHOLPlacementRefusal::Source)
		&& HOLCommandGrid::CheckBuild(HOLPlayerState->GetResources(), UHOLBuildingSettings::GetBuildCost(GetWorld(), PlacementType, HOLPlayerState->GetPlayerIndex())).IsNone())
	{
		FBox2D Free;
		int32 Ring = 0;
		EHOLPlacementRefusal Obstacle = EHOLPlacementRefusal::None;
		if (UHOLConstructionSubsystem::FindFreeFootprint(*GetWorld(), Footprint, FVector2D(Ground), HOLPlayerState->GetPlayerIndex(), Free, Ring, Obstacle))
		{
			Footprint = Free;
			bValid = true;
			Reason.Reset();
			GhostFeedback = FHOLCommandFeedback();
			Moved = FString::Printf(TEXT(", moved beside the %s (ring %d)"), Obstacle == EHOLPlacementRefusal::Source ? TEXT("source") : TEXT("building"), Ring);
		}
	}
	if (ObliqueGhost == 2)
	{
		// D1044: fewer than 4 consecutive pieces under the aim: the gate is refused (red ghost), as the server refuses it ('gate on an oblique wall refused').
		bValid = false;
		Reason = UHOLConstructionSubsystem::DescribeRefusal(EHOLPlacementRefusal::GateNeedsPieces);
		// CELEBORN-1202: the short message of a red ghost that is clicked (ClickPlacement -> NotifyFeedback), as for any other refusal (D313).
		GhostFeedback = FHOLCommandFeedback();
		GhostFeedback.Kind = EHOLCommandFeedback::PlacementRefused;
		GhostFeedback.Refusal = EHOLPlacementRefusal::GateNeedsPieces;
	}
	const float DrawYaw = ObliqueGhost != 0 ? GhostYawNow : 0.f;
	const bool bChanged = !bGhostShown || bValid != bGhostValid || Reason != GhostReason || Moved != GhostMoved || !(Footprint.Min == GhostFootprint.Min) || DrawYaw != GhostDrawYaw;
	GhostDrawYaw = DrawYaw;
	bGhostShown = true;
	bGhostValid = bValid;
	GhostReason = Reason;
	GhostMoved = Moved;
	GhostFootprint = Footprint;
	GhostGroundZ = Ground.Z;
	if (bChanged)
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Placement ghost: %s at (%.0f, %.0f) %s%s%s"), *PlacementType.ToString(), Footprint.GetCenter().X,
			Footprint.GetCenter().Y, bValid ? TEXT("valid") : *FString::Printf(TEXT("refused (%s)"), *Reason), *Moved,
			ObliqueGhost != 0 ? *FString::Printf(TEXT(", turned %.0f degrees like its wall"), DrawYaw) : TEXT(""));
	}
}

void AHOLPlayerController::ClickPlacement(const bool bKeep)
{
	if (!IsPlacing())
	{
		return;
	}
	UpdatePlacementGhost();
	if (!bGhostShown)
	{
		return;
	}
	if (!bGhostValid)
	{
		// A red ghost places nothing, and the player is told why in a short message (D313).
		UE_LOG(LogHOLMatch, Display, TEXT("Placement: not here (%s)"), *GhostReason);
		NotifyFeedback(GhostFeedback);
		return;
	}
	const FVector2D Centre = GhostFootprint.GetCenter();
	UE_LOG(LogHOLMatch, Display, TEXT("Placement: %s at (%.0f, %.0f)%s"), *PlacementType.ToString(), Centre.X, Centre.Y, bKeep ? TEXT(", Shift: next one") : TEXT(""));
	RequestPlaceBuilding(PlacementType, FVector(Centre, GhostGroundZ), bKeep);
	// Placed: the chosen age closed, kept with Shift (the next one, the user's 1st trial of G.1).
	SetChosenAge(HOLCommandGrid::GetChosenAgeAfter(ChosenAge, bKeep ? EHOLAgeEvent::PlacedKept : EHOLAgeEvent::Placed));
	if (!bKeep)
	{
		EndPlacement();
	}
}

void AHOLPlayerController::RequestPlaceBuilding(const FName TypeName, const FVector& Point, const bool bQueue)
{
	if (!TypeName.IsNone())
	{
		// The selected Peasants build it (J6a.4); the server keeps only the player's own that build.
		const TArray<uint32> Builders = GetCommandUnits();
		if (!Builders.IsEmpty())
		{
			UHOLFollowBridge::NativeManualOrder(this, Builders); // a manual order ends the Follow of these units (GLORFINDEL-1122m, D818)
			UE_LOG(LogHOLMatch, Display, TEXT("Placement: %d units sent to build it%s"), Builders.Num(), bQueue ? TEXT(", queued") : TEXT(""));
			// The brief mark of an order (J4.6) on the foundation they go to (D313).
			OnOrderGiven.Broadcast(Point);
		}
		UHOLCombatSoundSubsystem::RaisePlacement(GetWorld(), TypeName, Point); // AR6-d: the foundation laid rings the building's ConstructionSound
		if (!HOLRpcScriptRoute_Haldir1117n::RoutePlaceBuilding(this, TypeName, Point, Builders, bQueue)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("PlaceBuilding")); }
	}
}

bool AHOLPlayerController::GetCursorGround(FVector& OutGround) const
{
	FVector2D Cursor;
	FVector Origin, Direction;
	if (!RTSCamera || !GetCursorFraction(Cursor))
	{
		return false;
	}
	const FVector2D Pixels = ToPixels(Cursor);
	return DeprojectScreenPositionToWorld(Pixels.X, Pixels.Y, Origin, Direction) && RTSCamera->GetGroundPoint(Origin, Direction, OutGround);
}

// F4: the press of a wall type's placement starts the drag (true: the click is taken); another type places as before. The tile is read once here.
bool AHOLPlayerController::BeginWallDrag()
{
	FVector Ground;
	if (!IsPlacing() || !UHOLWallLineBridge::NativeIsWallType(PlacementType) || !GetCursorGround(Ground))
	{
		return false;
	}
	FIntPoint MapMin, MapMax;
	TArray<FIntPoint> Occupied;
	WallDragTile = UHOLConstructionReadLibrary::GetWallLineWorld(this, MapMin, MapMax, Occupied);
	bWallDragging = true;
	WallDragStart = Ground;
	WallDragEnd = Ground; WallDragCells = UHOLWallLineBridge::NativeDragCells(WallDragStart, Ground, WallDragTile);
	UE_LOG(LogHOLMatch, Display, TEXT("Placement: %s wall drag started at (%.0f, %.0f)"), *PlacementType.ToString(), Ground.X, Ground.Y);
	return true;
}

bool AHOLPlayerController::GetWallDragView(FVector& OutStart, FVector& OutEnd, double& OutTile) const
{
	OutStart = WallDragStart;
	OutEnd = WallDragEnd;
	OutTile = WallDragTile;
	return bWallDragging;
}

// F4: the release sends the line (the server validates it again: ServerPlaceWallLine), Shift keeps the mode as for a single building.
void AHOLPlayerController::EndWallDrag()
{
	// ARWEN-1123f: when the cursor has no ground at the release (the real cursor lost, or the ray misses), the line ends at the last
	// ground the drag showed (WallDragEnd), not at its own start: before, the release laid ONE foundation (wall_line_long, 2026-11-23).
	FVector Ground = WallDragEnd;
	const bool bGroundFound = GetCursorGround(Ground);
	if (UE::HeroesOfLiberty::Player::CVarLogDragEnd.GetValueOnGameThread() != 0)
	{
		// SAURON-1123pa (S3-b): what GetCursorFraction sees at this release, read one by one to name the test that fails.
		const ULocalPlayer* TraceLocalPlayer = GetLocalPlayer();
		const FViewport* TraceViewport = TraceLocalPlayer && TraceLocalPlayer->ViewportClient ? TraceLocalPlayer->ViewportClient->Viewport : nullptr;
		int32 TraceSizeX = 0, TraceSizeY = 0;
		float TraceMouseX = 0.f, TraceMouseY = 0.f;
		GetViewportSize(TraceSizeX, TraceSizeY);
		const bool bTraceMouse = GetMousePosition(TraceMouseX, TraceMouseY);
		FVector2D TraceFraction = FVector2D::ZeroVector;
		const bool bTraceFraction = GetCursorFraction(TraceFraction);
		UE_LOG(LogHOLMatch, Display, TEXT("Drag end: foreground=%d viewport=%d size=%dx%d mouse=%d (%.1f, %.1f) testCursor='%s' fraction=%d (%.4f, %.4f) ground=%d (%.0f, %.0f) lastShown=(%.0f, %.0f)"),
			TraceViewport && TraceViewport->IsForegroundWindow() ? 1 : 0, TraceViewport ? 1 : 0, TraceSizeX, TraceSizeY, bTraceMouse ? 1 : 0, TraceMouseX, TraceMouseY,
			*UE::HeroesOfLiberty::Player::CVarTestCursor.GetValueOnGameThread(), bTraceFraction ? 1 : 0, TraceFraction.X, TraceFraction.Y, bGroundFound ? 1 : 0, Ground.X, Ground.Y, WallDragEnd.X, WallDragEnd.Y);
	}
	const FVector Start = WallDragStart;
	bWallDragging = false;
	WallDragCells.Reset();
	if (!IsPlacing())
	{
		return;
	}
	const bool bKeep = bSelectAddHeld;
	UE_LOG(LogHOLMatch, Display, TEXT("Placement: %s wall line (%.0f, %.0f) to (%.0f, %.0f)%s"), *PlacementType.ToString(), Start.X, Start.Y, Ground.X, Ground.Y, bKeep ? TEXT(", Shift: next one") : TEXT(""));
	RequestPlaceWallLine(PlacementType, Start, Ground, bKeep);
	SetChosenAge(HOLCommandGrid::GetChosenAgeAfter(ChosenAge, bKeep ? EHOLAgeEvent::PlacedKept : EHOLAgeEvent::Placed));
	if (!bKeep)
	{
		EndPlacement();
	}
}

void AHOLPlayerController::RequestPlaceWallLine(const FName TypeName, const FVector& Start, const FVector& End, const bool bQueue)
{
	if (!TypeName.IsNone() && !IsSpectator())
	{
		// The selected Peasants build the line, as for a single building (ARWEN-1123pe: the line sent none, so nobody built it).
		const TArray<uint32> Builders = GetCommandUnits();
		if (!Builders.IsEmpty())
		{
			UHOLFollowBridge::NativeManualOrder(this, Builders); // the builders of the line: a manual order ends their Follow (GLORFINDEL-1122m, D818)
			UE_LOG(LogHOLMatch, Display, TEXT("Placement: %d units sent to build the line%s"), Builders.Num(), bQueue ? TEXT(", queued") : TEXT(""));
			OnOrderGiven.Broadcast(Start); // the brief mark of an order (J4.6), on the first foundation
		}
		UHOLCombatSoundSubsystem::RaisePlacement(GetWorld(), TypeName, Start); // AR6-d: once for the line, on its first foundation
		if (!HOLRpcScriptRoute_Haldir1117n::RoutePlaceWallLine(this, TypeName, Start, End, Builders, bQueue)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("PlaceWallLine")); }
	}
}

// CELEBORN-1240: the gate's click on a wall (the default gesture: the wall is selected, the Gate case of the grid is pressed). The selected Peasants build the gate; the server answers (GateOnWallClick).
void AHOLPlayerController::RequestGateOnWall(const FVector& Click, const bool bQueue)
{
	if (!IsSpectator())
	{
		const TArray<uint32> Builders = GetCommandUnits();
		if (!Builders.IsEmpty())
		{
			UHOLFollowBridge::NativeManualOrder(this, Builders);
			OnOrderGiven.Broadcast(Click);
		}
		UE_LOG(LogHOLMatch, Display, TEXT("Placement: gate on the wall at (%.0f, %.0f), %d builders"), Click.X, Click.Y, Builders.Num());
		if (!HOLRpcScriptRoute_Haldir1117n::RouteGateOnWall(this, Click, Builders, bQueue)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("GateOnWall")); }
	}
}

void AHOLPlayerController::RequestBuildUnits(const TConstArrayView<uint32> UnitIds, AHOLBuilding* Building, const bool bQueue)
{
	if (UnitIds.Num() > 0 && Building)
	{
		UHOLFollowBridge::NativeManualOrder(this, UnitIds); // a manual order ends the Follow of these units (GLORFINDEL-1122m, D818)
		if (!HOLRpcScriptRoute_Haldir1117n::RouteBuildUnits(this, UnitIds, Building, bQueue)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("BuildUnits")); }
	}
}

void AHOLPlayerController::DoBuildUnits(const TArray<uint32>& UnitIds, AHOLBuilding* Building, const bool bQueue)
{
	// The order names the player: only its own units, on its own site (D288; checked again by the builders' step); the
	// rule of every slot's orders (IA0.2): the cap, the soldiers walking to the site.
	if (const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState())
	{
		HOLPlayerOrders::Build(*GetWorld(), HOLPlayerState->GetPlayerIndex(), UnitIds, Building, bQueue);
	}
}

void AHOLPlayerController::RequestDropOffUnits(const TConstArrayView<uint32> UnitIds, AHOLBuilding* Building, const FVector& Point, const bool bQueue)
{
	if (UnitIds.Num() > 0 && Building)
	{
		UHOLFollowBridge::NativeManualOrder(this, UnitIds); // a manual order ends the Follow of these units (GLORFINDEL-1122m, D818)
		if (!HOLRpcScriptRoute_Haldir1117n::RouteDropOff(this, UnitIds, Building, Point, bQueue)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("DropOff")); }
	}
}

void AHOLPlayerController::DoDropOffUnits(const TArray<uint32>& UnitIds, AHOLBuilding* Building, const FVector_NetQuantize Point, const bool bQueue)
{
	// The order names the player: only its own units, at its own building (D288, D485; checked again by the gatherers' step).
	if (const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState())
	{
		HOLPlayerOrders::DropOff(*GetWorld(), HOLPlayerState->GetPlayerIndex(), UnitIds, Building, Point, bQueue);
	}
}

void AHOLPlayerController::RequestGarrisonUnits(const TConstArrayView<uint32> UnitIds, AHOLBuilding* Building)
{
	if (!IsSpectator() && UnitIds.Num() > 0 && Building)
	{
		UHOLFollowBridge::NativeManualOrder(this, UnitIds); // a manual order ends the Follow of these units (GLORFINDEL-1122m, D818)
		if (!HOLRpcScriptRoute_Haldir1117n::RouteGarrison(this, UnitIds, Building)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("Garrison")); }
	}
}

void AHOLPlayerController::RequestUngarrisonAll(AHOLBuilding* Building)
{
	if (!IsSpectator() && Building)
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Exit all request: %s"), *DescribeBuilding(Building));
		if (!HOLRpcScriptRoute_Haldir1117n::RouteUngarrisonAll(this, Building)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("UngarrisonAll")); }
	}
}

void AHOLPlayerController::RequestUngarrisonUnit(const uint32 UnitId)
{
	if (!IsSpectator() && UnitId != 0)
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Exit one request: unit %u"), UnitId);
		if (!HOLRpcScriptRoute_Haldir1117n::RouteUngarrisonUnit(this, UnitId)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("UngarrisonUnit")); }
	}
}

void AHOLPlayerController::DoGarrisonUnits(const TArray<uint32>& UnitIds, AHOLBuilding* Building)
{
	// The order names the player: its own units, its own building (D374); the garrison checks the kinds and the places at the step.
	if (const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState())
	{
		HOLPlayerOrders::Garrison(*GetWorld(), HOLPlayerState->GetPlayerIndex(), UnitIds, Building);
	}
}

void AHOLPlayerController::DoUngarrisonAll(AHOLBuilding* Building)
{
	if (const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState())
	{
		HOLPlayerOrders::UngarrisonAll(*GetWorld(), HOLPlayerState->GetPlayerIndex(), Building);
	}
}

void AHOLPlayerController::DoUngarrisonUnit(const uint32 UnitId)
{
	if (const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState())
	{
		HOLPlayerOrders::UngarrisonUnit(*GetWorld(), HOLPlayerState->GetPlayerIndex(), UnitId);
	}
}

void AHOLPlayerController::RequestCancelBuilding(AHOLBuilding* Building)
{
	if (IsSpectator())
	{
		return;
	}
	if (Building)
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Cancel request: %s"), *DescribeBuilding(Building));
		if (!HOLRpcScriptRoute_Haldir1117n::RouteCancelBuilding(this, Building)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CancelBuilding")); }
	}
}

void AHOLPlayerController::DoPlaceBuilding(const FName TypeName, const FVector_NetQuantize Point, const TArray<uint32>& UnitIds, const bool bQueue, const int32 CostPercent, const int32 CostCellIndex, const float Yaw)
{
	// The order names the player: it pays and owns the foundation (D288); the server checks everything again.
	if (const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState())
	{
		// D915: the share of the price this cell of a wall line pays (100 / 0 for a lone building); the script board reads it inside Place.
		const FHOLPlaceCostScope PriceScope(CostPercent, CostCellIndex);
		const FHOLPlaceYawScope YawScope(Yaw); // ELROND-1128b: the gate's axis, read by IssuePlace
		HOLPlayerOrders::Place(*GetWorld(), HOLPlayerState->GetPlayerIndex(), TypeName, Point, UnitIds, bQueue);
	}
}

void AHOLPlayerController::DoCancelBuilding(AHOLBuilding* Building)
{
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	UHOLCommandSubsystem* Commands = GetWorld()->GetSubsystem<UHOLCommandSubsystem>();
	if (Building && HOLPlayerState && Commands)
	{
		FHOLConstructionCommand Command;
		Command.Kind = FHOLConstructionCommand::EKind::Cancel;
		Command.PlayerIndex = HOLPlayerState->GetPlayerIndex();
		Command.Building = Building;
		Commands->IssueConstructionOrder(Command);
	}
}

void AHOLPlayerController::ServerExecRPC_Implementation(const FString& Msg)
{
	if (!IsCheatRefused(*FString::Printf(TEXT("exec '%s'"), *Msg)))
	{
		Super::ServerExecRPC_Implementation(Msg);
	}
}

bool AHOLPlayerController::IsCheatRefused(const TCHAR* What) const
{
	const UWorld* World = GetWorld();
	if (World && FHOLCheatRules::AreCheatsAllowed(*World))
	{
		return false;
	}
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	UE_LOG(LogHOLMatch, Display, TEXT("Cheat refused: %s from %s (slot %d)"), What, HOLPlayerState ? *HOLPlayerState->GetPlayerName() : TEXT("?"),
		HOLPlayerState ? HOLPlayerState->GetPlayerIndex() : INDEX_NONE);
	return true;
}

void AHOLPlayerController::RequestCheatResources(const FHOLResources& Amount)
{
	const int32 StockInts[4] = {Amount.Food, Amount.Wood, Amount.Stone, Amount.Gold};
	if (!HOLRpcScriptRoute_Haldir1117n::CallCheat(this, nullptr, TEXT("ServerCheatResources"), TArrayView<const int32>(StockInts, 4), nullptr, nullptr))
	{
		HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CheatResources"));
	}
}

void AHOLPlayerController::RequestCheatFastBuild(const bool bOn)
{
	const int32 FastBuildInt = bOn ? 1 : 0;
	if (!HOLRpcScriptRoute_Haldir1117n::CallCheat(this, nullptr, TEXT("ServerCheatFastBuild"), TArrayView<const int32>(&FastBuildInt, 1), nullptr, nullptr))
	{
		HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CheatFastBuild"));
	}
}

void AHOLPlayerController::RequestCheatTechnology(const FName Technology)
{
	if (!HOLRpcScriptRoute_Haldir1117n::CallCheat(this, nullptr, TEXT("ServerCheatTechnology"), TArrayView<const int32>(), nullptr, &Technology))
	{
		HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CheatTechnology"));
	}
}

void AHOLPlayerController::RequestCheatTier(const int32 Tier, const int32 Slot)
{
	const int32 TierInts[2] = {Tier, Slot};
	if (!HOLRpcScriptRoute_Haldir1117n::CallCheat(this, nullptr, TEXT("ServerCheatTier"), TArrayView<const int32>(TierInts, 2), nullptr, nullptr))
	{
		HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CheatTier"));
	}
}

void AHOLPlayerController::RequestCheatPopulation(const int32 Places)
{
	if (!HOLRpcScriptRoute_Haldir1117n::CallCheat(this, nullptr, TEXT("ServerCheatPopulation"), TArrayView<const int32>(&Places, 1), nullptr, nullptr))
	{
		HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CheatPopulation"));
	}
}

void AHOLPlayerController::RequestCheatUnitSpeed(const float Scale)
{
	const double UnitSpeedReal = Scale;
	if (!HOLRpcScriptRoute_Haldir1117n::CallCheat(this, nullptr, TEXT("ServerCheatUnitSpeed"), TArrayView<const int32>(), &UnitSpeedReal, nullptr))
	{
		HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CheatUnitSpeed"));
	}
}

void AHOLPlayerController::RequestCheatGatherSpeed(const float Scale)
{
	const double GatherSpeedReal = Scale;
	if (!HOLRpcScriptRoute_Haldir1117n::CallCheat(this, nullptr, TEXT("ServerCheatGatherSpeed"), TArrayView<const int32>(), &GatherSpeedReal, nullptr))
	{
		HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CheatGatherSpeed"));
	}
}

// CHEATS B (CELEBORN-1117q): forward declaration of the 1117p route helper (defined below the Request functions of the cheats).
namespace HOLRpcScriptRoute_Haldir1117n
{
	bool CallEx(AHOLPlayerController* Controller, const TCHAR* CVarName, const TCHAR* FunctionName, const TArrayView<const int32> Args, const FString* Text, const FVector* Location);
}

void AHOLPlayerController::RequestCheatWound(const int32 Percent)
{
	{
		const int32 CheatArgs[1] = { Percent };
		if (!HOLRpcScriptRoute_Haldir1117n::CallEx(this, nullptr, TEXT("ServerCheatWound"), TArrayView<const int32>(CheatArgs, 1), nullptr, nullptr))
		{
			HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CheatWound"));
		}
	}
}

void AHOLPlayerController::DoCheatWound(const int32 Percent)
{
#if !UE_BUILD_SHIPPING
	if (IsCheatRefused(TEXT("wound")))
	{
		return;
	}
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	UHOLUnitSubsystem* Units = GetWorld() ? GetWorld()->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	if (HOLPlayerState && Units)
	{
		const int32 Wounded = Units->WoundUnits(HOLPlayerState->GetPlayerIndex(), Percent);
		UE_LOG(LogHOLMatch, Display, TEXT("Cheat: slot %d wound to %d %%, %d units wounded"), HOLPlayerState->GetPlayerIndex(), FMath::Clamp(Percent, 1, 100), Wounded);
	}
#endif
}

void AHOLPlayerController::DoCheatKillSelected()
{
#if !UE_BUILD_SHIPPING
	if (IsCheatRefused(TEXT("killselected")))
	{
		return;
	}
	UWorld* World = GetWorld();
	UHOLUnitSubsystem* Units = World ? World->GetSubsystem<UHOLUnitSubsystem>() : nullptr;
	if (!Units || World->GetNetMode() == NM_Client)
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Cheat: killselected needs the simulation (solo or the host), not a client"));
		return;
	}
	const int32 Killed = Units->KillUnitIds(GetSelectedUnits());
	UE_LOG(LogHOLMatch, Display, TEXT("Cheat: %d selected units killed"), Killed);
#endif
}

void AHOLPlayerController::DoCheatResources(const FHOLResources Amount)
{
#if !UE_BUILD_SHIPPING
	if (IsCheatRefused(TEXT("resources")))
	{
		return;
	}
	// The caller's own slot gets the amount, and every AI slot of the launch config too (FARAMIR-1124si: the AI slot stayed at
	// 0-30 wood and the scenario timed out). Never another human's slot (CELEBORN-1125ar10: 7e0613c gave Bob's gold cheats to
	// Alice too, net 2 clients counted 4 army cheats of 2 and net hero return saw Alice's gold fall to 0 then 1000).
	TArray<AHOLPlayerState*> Targets;
	if (const AHOLGameState* HOLMatchState = GetWorld() ? GetWorld()->GetGameState<AHOLGameState>() : nullptr)
	{
		const TArray<FHOLMatchSlot>& LaunchSlots = HOLMatchState->GetLaunchConfig().Slots;
		for (APlayerState* Other : HOLMatchState->PlayerArray)
		{
			AHOLPlayerState* OtherHOL = Cast<AHOLPlayerState>(Other);
			if (OtherHOL && LaunchSlots.IsValidIndex(OtherHOL->GetPlayerIndex()) && LaunchSlots[OtherHOL->GetPlayerIndex()].State == EHOLSlotState::AI)
			{
				Targets.AddUnique(OtherHOL);
			}
		}
	}
	if (AHOLPlayerState* OwnState = GetHOLPlayerState())
	{
		Targets.AddUnique(OwnState);
	}
	for (AHOLPlayerState* HOLPlayerState : Targets)
	{
		FHOLResources Stock = HOLPlayerState->GetResources();
		Stock += Amount;
		Stock = FHOLResources(FMath::Max(0, Stock.Food), FMath::Max(0, Stock.Wood), FMath::Max(0, Stock.Stone), FMath::Max(0, Stock.Gold));
		HOLPlayerState->SetResources(Stock);
		UE_LOG(LogHOLMatch, Display, TEXT("Cheat: slot %d resources, now %s"), HOLPlayerState->GetPlayerIndex(), *HOLPlayerState->DescribeEconomy());
	}
#endif
}

void AHOLPlayerController::DoCheatFastBuild(const bool bOn)
{
#if !UE_BUILD_SHIPPING
	if (IsCheatRefused(TEXT("fast build")))
	{
		return;
	}
	// One step for every unit (hol.Prod.BuildTime, on this server).
	if (IConsoleVariable* BuildTime = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Prod.BuildTime")))
	{
		BuildTime->Set(bOn ? 0.01f : 0.f, ECVF_SetByConsole);
	}
	// Every site finished at its first blow, a builder still has to reach it (hol.Build.Instant; the user's choice at the
	// trial of J6a.4, as the aegis of AoE II). hol.Build.Speed stays a knob of its own.
	if (IConsoleVariable* BuildInstant = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Build.Instant")))
	{
		BuildInstant->Set(bOn ? 1 : 0, ECVF_SetByConsole);
	}
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	UE_LOG(LogHOLMatch, Display, TEXT("Cheat: slot %d fast build %s"), HOLPlayerState ? HOLPlayerState->GetPlayerIndex() : INDEX_NONE, bOn ? TEXT("on") : TEXT("off"));
#endif
}

void AHOLPlayerController::DoCheatTechnology(const FName Technology)
{
#if !UE_BUILD_SHIPPING
	if (IsCheatRefused(TEXT("technology")))
	{
		return;
	}
	AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	if (HOLPlayerState && UHOLTechnologySettings::FindTechnology(Technology) && HOLPlayerState->AddTechnology(Technology))
	{
		UE_LOG(LogHOLCommands, Display, TEXT("Technology: slot %d researched %s (cheat)"), HOLPlayerState->GetPlayerIndex(), *Technology.ToString());
	}
	else
	{
		UE_LOG(LogHOLCommands, Warning, TEXT("Cheat: technology %s unknown or already researched"), *Technology.ToString());
	}
#endif
}

void AHOLPlayerController::DoCheatTier(const int32 Tier, const int32 Slot)
{
#if !UE_BUILD_SHIPPING
	if (IsCheatRefused(TEXT("tier")))
	{
		return;
	}
	AHOLGameState* HOLGameState = GetWorld()->GetGameState<AHOLGameState>();
	if (!HOLGameState)
	{
		return;
	}
	for (int32 Target = 0; Target < FHOLMatchConfig::MaxSlots; ++Target)
	{
		const bool bOwn = Slot == -1 && GetHOLPlayerState() && GetHOLPlayerState()->GetPlayerIndex() == Target;
		if (Slot == -2 || Slot == Target || bOwn)
		{
			HOLGameState->SetTierOverride(Target, Tier);
			UE_LOG(LogHOLMatch, Display, TEXT("Cheat: slot %d tier forced to %d (-1: none)"), Target, HOLGameState->GetTierOverride(Target));
		}
	}
#endif
}

void AHOLPlayerController::DoCheatSpecialization(const int32 Tier, const int32 Option)
{
#if !UE_BUILD_SHIPPING
	if (IsCheatRefused(TEXT("specialization")))
	{
		return;
	}
	// The player's own seat only; same start as DoStartSpecialization (the board's rules: tier reached, order, Forum), then the countdown is run to its end.
	UWorld* World = GetWorld();
	AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	const AHOLGameState* GameState = World ? World->GetGameState<AHOLGameState>() : nullptr;
	UHOLSpecializationSubsystem* Board = UHOLSpecializationSubsystem::Find(World);
	if (!HOLPlayerState || !GameState || !Board || HOLPlayerState->GetPlayerIndex() < 0)
	{
		return;
	}
	const int32 Slot = HOLPlayerState->GetPlayerIndex();
	const int32 Result = Board->StartNow(Slot, Tier, Option, GameState->GetTier(Slot), UHOLSpecializationSubsystem::IsForumComplete(World, Slot));
	if (Result != 0) // HOLSpecialization::Ok is 0: any other answer changed nothing, the cheat does not force it.
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Cheat: slot %d specialization tier %d option %d refused by the board, answer %d"), Slot, Tier, Option, Result);
		Board->RefreshView(*HOLPlayerState);
		return;
	}
	constexpr int32 EndOfAnyDelayMs = 3600000; // an hour of match time: past every tier's delay
	const int32 Applied = Board->AdvanceNow(Slot, EndOfAnyDelayMs, true);
	UE_LOG(LogHOLMatch, Display, TEXT("Cheat: slot %d specialization tier %d option %d started and ended at once, tier applied %d"), Slot, Tier, Option, Applied);
	Board->RefreshView(*HOLPlayerState);
#endif
}

void AHOLPlayerController::DoCheatPopulation(const int32 Places)
{
#if !UE_BUILD_SHIPPING
	if (IsCheatRefused(TEXT("population")))
	{
		return;
	}
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	UHOLProductionSubsystem* Production = GetWorld()->GetSubsystem<UHOLProductionSubsystem>();
	if (HOLPlayerState && Production)
	{
		Production->AddCheatPopulation(HOLPlayerState->GetPlayerIndex(), Places);
		UE_LOG(LogHOLMatch, Display, TEXT("Cheat: slot %d population cap +%d (175 at most)"), HOLPlayerState->GetPlayerIndex(), Places);
	}
#endif
}

void AHOLPlayerController::DoCheatUnitSpeed(const float Scale)
{
#if !UE_BUILD_SHIPPING
	if (IsCheatRefused(TEXT("unit speed")))
	{
		return;
	}
	// Every walker of every player (hol.Units.SpeedScale, on this server), at the next step.
	const float Held = FMath::Clamp(FMath::IsFinite(Scale) ? Scale : 1.f, 0.1f, 10.f);
	if (IConsoleVariable* SpeedScale = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Units.SpeedScale")))
	{
		SpeedScale->Set(Held, ECVF_SetByConsole);
	}
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	UE_LOG(LogHOLMatch, Display, TEXT("Cheat: slot %d unit speed x%.2f"), HOLPlayerState ? HOLPlayerState->GetPlayerIndex() : INDEX_NONE, Held);
#endif
}

void AHOLPlayerController::RequestCheatSpawnBuilding(const FName TypeName, const int32 Slot, const FVector& Point)
{
	{
		const FString CheatType = TypeName.ToString();
		const int32 CheatArgs[1] = { Slot };
		if (!HOLRpcScriptRoute_Haldir1117n::CallEx(this, nullptr, TEXT("ServerCheatSpawnBuilding"), TArrayView<const int32>(CheatArgs, 1), &CheatType, &Point))
		{
			HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CheatSpawnBuilding"));
		}
	}
}

void AHOLPlayerController::DoCheatSpawnBuilding(const FName TypeName, const int32 Slot, const FVector_NetQuantize Point)
{
#if !UE_BUILD_SHIPPING
	if (IsCheatRefused(TEXT("spawn building")))
	{
		return;
	}
	// As a player's placement (D311: on the tile grid, no rotation), finished at once and free, for any slot, unchecked.
	const FHOLBuildingTypeRow* Type = UHOLBuildingSettings::FindType(TypeName);
	UWorld* World = GetWorld();
	if (!Type || !World || Slot < 0 || Slot > 255)
	{
		UE_LOG(LogHOLMatch, Warning, TEXT("Cheat: cannot spawn %s for slot %d"), *TypeName.ToString(), Slot);
		return;
	}
	const FBox2D Footprint = UHOLConstructionSubsystem::SnapFootprint(*Type, Point);
	const FVector2D Centre = Footprint.GetCenter();
	const FTransform Transform(FRotator::ZeroRotator, FVector(Centre, UHOLConstructionSubsystem::FindGroundZ(*World, Centre, Point.Z)));
	AHOLBuilding* Building = World->SpawnActorDeferred<AHOLBuilding>(AHOLBuilding::StaticClass(), Transform, nullptr, nullptr,
		ESpawnActorCollisionHandlingMethod::AlwaysSpawn);
	if (!Building)
	{
		return;
	}
	Building->Setup(TypeName, static_cast<uint8>(Slot), static_cast<uint8>(Slot));
	Building->FinishSpawning(Transform);
	Building->ForceNetUpdate();
	UE_LOG(LogHOLMatch, Display, TEXT("Cheat: spawned %s of slot %d at (%.0f, %.0f)"), *TypeName.ToString(), Slot, Centre.X, Centre.Y);
#endif
}

void AHOLPlayerController::RequestCheatDefeat(const int32 Slot)
{
	{
		const int32 CheatArgs[1] = { Slot };
		if (!HOLRpcScriptRoute_Haldir1117n::CallEx(this, nullptr, TEXT("ServerCheatDefeat"), TArrayView<const int32>(CheatArgs, 1), nullptr, nullptr))
		{
			HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CheatDefeat"));
		}
	}
}

void AHOLPlayerController::DoCheatDefeat(const int32 Slot)
{
#if !UE_BUILD_SHIPPING
	if (IsCheatRefused(TEXT("defeat")))
	{
		return;
	}
	AHOLGameState* HOLGameState = GetWorld()->GetGameState<AHOLGameState>();
	if (!HOLGameState || !HOLGameState->DefeatSlot(Slot, EHOLDefeatReason::Cheat))
	{
		UE_LOG(LogHOLMatch, Warning, TEXT("Cheat: slot %d cannot lose (closed, already defeated or the match over)"), Slot);
	}
#endif
}

bool AHOLPlayerController::FocusCameraOnForum(const int32 Slot)
{
	if (!RTSCamera || !GetWorld())
	{
		return false;
	}
	if (const AHOLBuilding* Forum = AHOLGameState::FindPrimaryForum(*GetWorld(), Slot))
	{
		RTSCamera->SetFocus(Forum->GetActorLocation());
		UE_LOG(LogHOLMatch, Display, TEXT("Camera above the forum of slot %d"), Slot);
		return true;
	}
	if (const AHOLStartSlot* Start = AHOLStartSlot::FindForSlot(GetWorld(), Slot))
	{
		RTSCamera->SetFocus(Start->GetMainCentreLocation());
		UE_LOG(LogHOLMatch, Display, TEXT("Camera above the start of slot %d"), Slot);
		return true;
	}
	return false;
}

void AHOLPlayerController::RequestCheatFallForum(const int32 Slot)
{
	{
		const int32 CheatArgs[1] = { Slot };
		if (!HOLRpcScriptRoute_Haldir1117n::CallEx(this, nullptr, TEXT("ServerCheatFallForum"), TArrayView<const int32>(CheatArgs, 1), nullptr, nullptr))
		{
			HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CheatFallForum"));
		}
	}
}

void AHOLPlayerController::DoCheatFallForum(const int32 Slot)
{
#if !UE_BUILD_SHIPPING
	if (IsCheatRefused(TEXT("fall forum")))
	{
		return;
	}
	// The same path as the combat's damage: melee (no armour) of exactly its health.
	AHOLBuilding* Forum = AHOLGameState::FindPrimaryForum(*GetWorld(), Slot);
	const int32 Health = Forum ? Forum->GetHealth() : 0;
	if (!Forum || Health <= 0 || UHOLConstructionSubsystem::DamageBuilding(*Forum, Health, EHOLAttackType::Melee) <= 0)
	{
		UE_LOG(LogHOLMatch, Warning, TEXT("Cheat: the forum of slot %d cannot fall (none, or down already)"), Slot);
	}
#endif
}

void AHOLPlayerController::RequestCheatSkipForum(const int32 Slot)
{
	{
		const int32 CheatArgs[1] = { Slot };
		if (!HOLRpcScriptRoute_Haldir1117n::CallEx(this, nullptr, TEXT("ServerCheatSkipForum"), TArrayView<const int32>(CheatArgs, 1), nullptr, nullptr))
		{
			HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CheatSkipForum"));
		}
	}
}

void AHOLPlayerController::DoCheatSkipForum(const int32 Slot)
{
#if !UE_BUILD_SHIPPING
	if (IsCheatRefused(TEXT("skip forum")))
	{
		return;
	}
	AHOLGameState* HOLGameState = GetWorld()->GetGameState<AHOLGameState>();
	if (!HOLGameState || !HOLGameState->SkipForumPhase(Slot))
	{
		UE_LOG(LogHOLMatch, Warning, TEXT("Cheat: the forum of slot %d has no phase to skip (standing, or the slot defeated)"), Slot);
	}
#endif
}

void AHOLPlayerController::RequestCheatHoldPresence(const int32 Slot, const bool bOff, const bool bAttackers, const bool bDefenders, const int32 AttackerSlot)
{
	{
		const int32 CheatArgs[5] = { Slot, bOff ? 1 : 0, bAttackers ? 1 : 0, bDefenders ? 1 : 0, AttackerSlot };
		if (!HOLRpcScriptRoute_Haldir1117n::CallEx(this, nullptr, TEXT("ServerCheatHoldPresence"), TArrayView<const int32>(CheatArgs, 5), nullptr, nullptr))
		{
			HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CheatHoldPresence"));
		}
	}
}

void AHOLPlayerController::DoCheatHoldPresence(const int32 Slot, const bool bOff, const bool bAttackers, const bool bDefenders,
	const int32 AttackerSlot)
{
#if !UE_BUILD_SHIPPING
	AHOLGameState* HOLGameState = GetWorld()->GetGameState<AHOLGameState>();
	if (!HOLGameState)
	{
		return;
	}
	if (bOff)
	{
		HOLGameState->ClearForumPresenceOverride(Slot);
		UE_LOG(LogHOLMatch, Display, TEXT("Victory: presence at the forum of slot %d no longer fixed"), Slot);
		return;
	}
	FHOLForumPresence Presence;
	Presence.bAttackers = bAttackers;
	Presence.bDefenders = bDefenders;
	Presence.AttackerSlot = bAttackers ? AttackerSlot : INDEX_NONE;
	HOLGameState->SetForumPresenceOverride(Slot, Presence);
#endif
}

// MIG2-S3 (HALDIR-1117n, NOT COMPILED): the interface's Duel / Match calls go through the script RPC actor (Script/Net/HOLRpcPlayer.as) (D845: no C++ RPC any more; a call it did not take is journalled by LogNotSent).
// The cvars are declared by the script (FConsoleVariable); they are only READ here (never registered twice), a missing one reads as 0. Unique namespace name (unity builds).
namespace HOLRpcScriptRoute_Haldir1117n
{
	bool IsOn(const TCHAR* CVarName)
	{
		const IConsoleVariable* CVar = IConsoleManager::Get().FindConsoleVariable(CVarName);
		return CVar && CVar->GetInt() != 0;
	}

	// D845: the script RPC actor is the only path of the RPCs taken over; a call it did not take is journalled, never sent another way.
	void LogNotSent(const TCHAR* Name)
	{
		UE_LOG(LogHOLMatch, Error, TEXT("RpcRoute: %s not sent: no script RPC actor / function"), Name);
	}

	// Calls the script actor's RPC by name (Server from a client, or Client from the server: HALDIR-1117p). Int arguments (bool as 0 / 1) fill the bool / int32 / uint32 parameters in order,
	// Text the FString parameter and Location the FVector one. false: no actor, no such function (script not loaded): the caller logs it (LogNotSent), nothing else is sent (D845).
	// D846: Location2 / Object2 are the SECOND vector / object parameter of the function (MoveInLine: Start, End; SetRallyPoint: Building, Site); the ids go by Array. All additive (default nullptr).
	bool CallFull(AHOLPlayerController* Controller, const TCHAR* CVarName, const TCHAR* FunctionName, const TArrayView<const int32> Args, const FString* Text, const FVector* Location, UObject* Object, const FName* Name, const TArray<int32>* Array = nullptr, const FVector* Location2 = nullptr, UObject* Object2 = nullptr, const double* Real = nullptr)
	{
		int32 ObjectSeen = 0;
		int32 StructSeen = 0;
		if (!Controller || (CVarName && !IsOn(CVarName)))
		{
			return false;
		}
		AActor* RpcActor = UHOLRpcBridgeLibrary::FindPlayerActor(Controller);
		UFunction* Function = RpcActor ? RpcActor->FindFunction(FunctionName) : nullptr;
		if (!Function || !Function->HasAnyFunctionFlags(FUNC_Net))
		{
			return false;
		}
		TArray<uint8> Params;
		Params.SetNumZeroed(FMath::Max<int32>(Function->ParmsSize, 1));
		Function->InitializeStruct(Params.GetData());
		int32 ArgIndex = 0;
		for (TFieldIterator<FProperty> It(Function); It && It->HasAnyPropertyFlags(CPF_Parm); ++It)
		{
			if (It->HasAnyPropertyFlags(CPF_ReturnParm))
			{
				continue;
			}
			// Real (the cheat speed scales) fills the double / float parameter; with no Real these two casts are null and the parameter falls to the Args branch as before.
			if (const FDoubleProperty* DoubleProperty = Real ? CastField<FDoubleProperty>(*It) : nullptr)
			{
				DoubleProperty->SetPropertyValue_InContainer(Params.GetData(), *Real);
			}
			else if (const FFloatProperty* FloatProperty = Real ? CastField<FFloatProperty>(*It) : nullptr)
			{
				FloatProperty->SetPropertyValue_InContainer(Params.GetData(), static_cast<float>(*Real));
			}
			else if (const FStrProperty* StrProperty = CastField<FStrProperty>(*It))
			{
				if (Text)
				{
					StrProperty->SetPropertyValue_InContainer(Params.GetData(), *Text);
				}
			}
			else if (const FObjectPropertyBase* ObjectProperty = CastField<FObjectPropertyBase>(*It))
				{
					if (Object || Object2)
					{
						ObjectProperty->SetObjectPropertyValue(ObjectProperty->ContainerPtrToValuePtr<void>(Params.GetData()), ObjectSeen++ == 0 ? Object : Object2);
					}
				}
			else if (const FNameProperty* NameProperty = CastField<FNameProperty>(*It))
				{
					if (Name)
					{
						NameProperty->SetPropertyValue_InContainer(Params.GetData(), *Name);
					}
				}
			else if (const FStructProperty* StructProperty = CastField<FStructProperty>(*It))
			{
				// FVector, or FVector_NetQuantize (same layout, a child of FVector; the name test covers a struct whose super is not set).
				if (Location && (StructProperty->Struct->IsChildOf(TBaseStructure<FVector>::Get()) || StructProperty->Struct->GetFName() == FName(TEXT("Vector_NetQuantize"))))
				{
					*StructProperty->ContainerPtrToValuePtr<FVector>(Params.GetData()) = (StructSeen++ == 0 || !Location2) ? *Location : *Location2;
				}
			}
			else if (const FArrayProperty* ArrayProperty = CastField<FArrayProperty>(*It))
			{
				// An array of uint32 / int32 (the unit ids of ServerCastRage).
				const FNumericProperty* Inner = CastField<FNumericProperty>(ArrayProperty->Inner);
				if (Array && Inner)
				{
					FScriptArrayHelper Helper(ArrayProperty, ArrayProperty->ContainerPtrToValuePtr<void>(Params.GetData()));
					Helper.Resize(Array->Num());
					for (int32 Index = 0; Index < Array->Num(); ++Index)
					{
						Inner->SetIntPropertyValue(Helper.GetRawPtr(Index), static_cast<int64>(static_cast<uint32>((*Array)[Index])));
					}
				}
			}
			else if (Args.IsValidIndex(ArgIndex))
			{
				if (const FBoolProperty* BoolProperty = CastField<FBoolProperty>(*It))
				{
					BoolProperty->SetPropertyValue_InContainer(Params.GetData(), Args[ArgIndex] != 0);
				}
				else if (const FIntProperty* IntProperty = CastField<FIntProperty>(*It))
				{
					IntProperty->SetPropertyValue_InContainer(Params.GetData(), Args[ArgIndex]);
				}
				else if (const FUInt32Property* UIntProperty = CastField<FUInt32Property>(*It))
				{
					UIntProperty->SetPropertyValue_InContainer(Params.GetData(), static_cast<uint32>(Args[ArgIndex]));
				}
				else if (const FByteProperty* ByteProperty = CastField<FByteProperty>(*It))
				{
					// An enum parameter (TEnumAsByte / uint8 enum), or a byte.
					ByteProperty->SetPropertyValue_InContainer(Params.GetData(), static_cast<uint8>(Args[ArgIndex]));
				}
				else if (const FEnumProperty* EnumProperty = CastField<FEnumProperty>(*It))
				{
					// An enum class parameter (UENUM): the underlying integer.
					EnumProperty->GetUnderlyingProperty()->SetIntPropertyValue(EnumProperty->ContainerPtrToValuePtr<void>(Params.GetData()), static_cast<int64>(Args[ArgIndex]));
				}
				++ArgIndex;
			}
		}
		RpcActor->ProcessEvent(Function, Params.GetData());
		Function->DestroyStruct(Params.GetData());
		return true;
	}

	bool CallEx(AHOLPlayerController* Controller, const TCHAR* CVarName, const TCHAR* FunctionName, const TArrayView<const int32> Args, const FString* Text, const FVector* Location)
	{
		return CallFull(Controller, CVarName, FunctionName, Args, Text, Location, nullptr, nullptr);
	}

	// HALDIR-1117q (NOT COMPILED): the Economy routes. The building object and the type name fill the object / name parameters, the ints the rest in order (bool as 0 / 1).
	bool RouteQueueProduction(AHOLPlayerController* Controller, AHOLBuilding* Building, const FName TypeName)
	{
		return CallFull(Controller, nullptr, TEXT("ServerQueueProduction"), TArrayView<const int32>(), nullptr, nullptr, Building, &TypeName);
	}

	bool RouteCancelProduction(AHOLPlayerController* Controller, AHOLBuilding* Building, const int32 Index)
	{
		const int32 Args[1] = { Index };
		return CallFull(Controller, nullptr, TEXT("ServerCancelProduction"), TArrayView<const int32>(Args, 1), nullptr, nullptr, Building, nullptr);
	}

	bool RouteTribute(AHOLPlayerController* Controller, AHOLBuilding* Building, const int32 Receiver, const int32 Resource, const int32 Amount)
	{
		const int32 Args[3] = { Receiver, Resource, Amount };
		return CallFull(Controller, nullptr, TEXT("ServerTribute"), TArrayView<const int32>(Args, 3), nullptr, nullptr, Building, nullptr);
	}

	bool RouteMarketTrade(AHOLPlayerController* Controller, AHOLBuilding* Building, const int32 Resource, const int32 Lots, const bool bBuy)
	{
		const int32 Args[3] = { Resource, Lots, bBuy ? 1 : 0 };
		return CallFull(Controller, nullptr, TEXT("ServerMarketTrade"), TArrayView<const int32>(Args, 3), nullptr, nullptr, Building, nullptr);
	}

	// Lot E (D845): the hero routes. The ability (an enum) is the one int, the point the vector; the rage's unit ids are the array.
	bool RouteHeroAbility(AHOLPlayerController* Controller, const int32 Ability, const FVector& Location)
	{
		const int32 Args[1] = { Ability };
		return CallFull(Controller, nullptr, TEXT("ServerHeroAbility"), TArrayView<const int32>(Args, 1), nullptr, &Location, nullptr, nullptr);
	}

	// CELEBORN-0935 (D1089): the Damned Lord's Great Harvest (script ServerCastGreatHarvest(int LordUnitId)): the one int.
	bool RouteCastGreatHarvest(AHOLPlayerController* Controller, const int32 LordUnitId)
	{
		const int32 Args[1] = { LordUnitId };
		return CallFull(Controller, nullptr, TEXT("ServerCastGreatHarvest"), TArrayView<const int32>(Args, 1), nullptr, nullptr, nullptr, nullptr);
	}

	// S1-d (D862): the Monk's unit ability (script ServerCastUnitAbility(int AbilityId, int UnitId, FVector Point)): the two ints in declaration order, the point.
	bool RouteCastUnitAbility(AHOLPlayerController* Controller, const int32 AbilityId, const int32 UnitId, const FVector& Point)
	{
		const int32 Args[2] = { AbilityId, UnitId };
		return CallFull(Controller, nullptr, TEXT("ServerCastUnitAbility"), TArrayView<const int32>(Args, 2), nullptr, &Point, nullptr, nullptr);
	}

	bool RouteCastRage(AHOLPlayerController* Controller, const TArray<int32>& UnitIds)
	{
		return CallFull(Controller, nullptr, TEXT("ServerCastRage"), TArrayView<const int32>(), nullptr, nullptr, nullptr, nullptr, &UnitIds);
	}

	// D846: the 16 order routes. The ids go as the Array parameter (uint32 -> int32 -> uint32 again in CallFull), the bool / int / uint32 / enum in Args in declaration order,
	// the objects and the points in declaration order (second one by Object2 / Location2). The cvar is read by CallFull: false = nothing sent (the caller logs it with LogNotSent).
	TArray<int32> ToIds(const TConstArrayView<uint32> UnitIds)
	{
		TArray<int32> Ids;
		Ids.Reserve(UnitIds.Num());
		for (const uint32 UnitId : UnitIds)
		{
			Ids.Add(static_cast<int32>(UnitId));
		}
		return Ids;
	}

	bool RouteMove(AHOLPlayerController* Controller, const TConstArrayView<uint32> UnitIds, const FVector& Target, const bool bQueue)
	{
		const TArray<int32> Ids = ToIds(UnitIds);
		const int32 Args[1] = { bQueue ? 1 : 0 };
		return CallFull(Controller, nullptr, TEXT("ServerMoveUnits"), TArrayView<const int32>(Args, 1), nullptr, &Target, nullptr, nullptr, &Ids);
	}

	bool RouteAttackUnit(AHOLPlayerController* Controller, const TConstArrayView<uint32> UnitIds, const uint32 TargetUnitId, const bool bQueue)
	{
		const TArray<int32> Ids = ToIds(UnitIds);
		const int32 Args[2] = { static_cast<int32>(TargetUnitId), bQueue ? 1 : 0 };
		return CallFull(Controller, nullptr, TEXT("ServerAttackUnit"), TArrayView<const int32>(Args, 2), nullptr, nullptr, nullptr, nullptr, &Ids);
	}

	bool RouteHealUnit(AHOLPlayerController* Controller, const TConstArrayView<uint32> UnitIds, const uint32 TargetUnitId, const bool bQueue)
	{
		const TArray<int32> Ids = ToIds(UnitIds);
		const int32 Args[2] = { static_cast<int32>(TargetUnitId), bQueue ? 1 : 0 };
		return CallFull(Controller, nullptr, TEXT("ServerHealUnit"), TArrayView<const int32>(Args, 2), nullptr, nullptr, nullptr, nullptr, &Ids);
	}

	bool RouteAttackBuilding(AHOLPlayerController* Controller, const TConstArrayView<uint32> UnitIds, AHOLBuilding* Building, const bool bQueue)
	{
		const TArray<int32> Ids = ToIds(UnitIds);
		const int32 Args[1] = { bQueue ? 1 : 0 };
		return CallFull(Controller, nullptr, TEXT("ServerAttackBuilding"), TArrayView<const int32>(Args, 1), nullptr, nullptr, Building, nullptr, &Ids);
	}

	bool RouteAttackMove(AHOLPlayerController* Controller, const TConstArrayView<uint32> UnitIds, const FVector& Target, const bool bQueue)
	{
		const TArray<int32> Ids = ToIds(UnitIds);
		const int32 Args[1] = { bQueue ? 1 : 0 };
		return CallFull(Controller, nullptr, TEXT("ServerAttackMove"), TArrayView<const int32>(Args, 1), nullptr, &Target, nullptr, nullptr, &Ids);
	}

	bool RouteStop(AHOLPlayerController* Controller, const TConstArrayView<uint32> UnitIds, const bool bHold)
	{
		const TArray<int32> Ids = ToIds(UnitIds);
		const int32 Args[1] = { bHold ? 1 : 0 };
		return CallFull(Controller, nullptr, TEXT("ServerStopUnits"), TArrayView<const int32>(Args, 1), nullptr, nullptr, nullptr, nullptr, &Ids);
	}

	bool RouteToggleDeploy(AHOLPlayerController* Controller, const TConstArrayView<uint32> UnitIds)
	{
		const TArray<int32> Ids = ToIds(UnitIds);
		return CallFull(Controller, nullptr, TEXT("ServerToggleDeploy"), TArrayView<const int32>(), nullptr, nullptr, nullptr, nullptr, &Ids);
	}

	// Two points: Start by Location, End by Location2 (a single Location would write Start into both, silently).
	bool RouteMoveInLine(AHOLPlayerController* Controller, const TConstArrayView<uint32> UnitIds, const FVector& Start, const FVector& End, const bool bWidth, const bool bQueue)
	{
		const TArray<int32> Ids = ToIds(UnitIds);
		const int32 Args[2] = { bWidth ? 1 : 0, bQueue ? 1 : 0 };
		return CallFull(Controller, nullptr, TEXT("ServerMoveUnitsInLine"), TArrayView<const int32>(Args, 2), nullptr, &Start, nullptr, nullptr, &Ids, &End);
	}

	bool RouteGather(AHOLPlayerController* Controller, const TConstArrayView<uint32> UnitIds, const int32 SourceIndex, const bool bQueue)
	{
		const TArray<int32> Ids = ToIds(UnitIds);
		const int32 Args[2] = { SourceIndex, bQueue ? 1 : 0 };
		return CallFull(Controller, nullptr, TEXT("ServerGatherUnits"), TArrayView<const int32>(Args, 2), nullptr, nullptr, nullptr, nullptr, &Ids);
	}

	bool RoutePlaceBuilding(AHOLPlayerController* Controller, const FName TypeName, const FVector& Point, const TConstArrayView<uint32> UnitIds, const bool bQueue)
	{
		const TArray<int32> Ids = ToIds(UnitIds);
		const int32 Args[1] = { bQueue ? 1 : 0 };
		return CallFull(Controller, nullptr, TEXT("ServerPlaceBuilding"), TArrayView<const int32>(Args, 1), nullptr, &Point, nullptr, &TypeName, &Ids);
	}

	bool RoutePlaceWallLine(AHOLPlayerController* Controller, const FName TypeName, const FVector& Start, const FVector& End, const TConstArrayView<uint32> UnitIds, const bool bQueue)
	{
		const TArray<int32> Ids = ToIds(UnitIds);
		const int32 Args[1] = { bQueue ? 1 : 0 };
		return CallFull(Controller, nullptr, TEXT("ServerPlaceWallLine"), TArrayView<const int32>(Args, 1), nullptr, &Start, nullptr, &TypeName, &Ids, &End);
	}

	// CELEBORN-1240 (wall_gate_replace part 2): a click on a wall (finished or ghost) of the seat; the server rule HOLWallLine::GateOnWallClick decides (ServerGateOnWall, HOLRpcPlayer.as).
	bool RouteGateOnWall(AHOLPlayerController* Controller, const FVector& Click, const TConstArrayView<uint32> UnitIds, const bool bQueue)
	{
		const TArray<int32> Ids = ToIds(UnitIds);
		const int32 Args[1] = { bQueue ? 1 : 0 };
		return CallFull(Controller, nullptr, TEXT("ServerGateOnWall"), TArrayView<const int32>(Args, 1), nullptr, &Click, nullptr, nullptr, &Ids);
	}

	bool RouteBuildUnits(AHOLPlayerController* Controller, const TConstArrayView<uint32> UnitIds, AHOLBuilding* Building, const bool bQueue)
	{
		const TArray<int32> Ids = ToIds(UnitIds);
		const int32 Args[1] = { bQueue ? 1 : 0 };
		return CallFull(Controller, nullptr, TEXT("ServerBuildUnits"), TArrayView<const int32>(Args, 1), nullptr, nullptr, Building, nullptr, &Ids);
	}

	bool RouteDropOff(AHOLPlayerController* Controller, const TConstArrayView<uint32> UnitIds, AHOLBuilding* Building, const FVector& Point, const bool bQueue)
	{
		const TArray<int32> Ids = ToIds(UnitIds);
		const int32 Args[1] = { bQueue ? 1 : 0 };
		return CallFull(Controller, nullptr, TEXT("ServerDropOffUnits"), TArrayView<const int32>(Args, 1), nullptr, &Point, Building, nullptr, &Ids);
	}

	bool RouteGarrison(AHOLPlayerController* Controller, const TConstArrayView<uint32> UnitIds, AHOLBuilding* Building)
	{
		const TArray<int32> Ids = ToIds(UnitIds);
		return CallFull(Controller, nullptr, TEXT("ServerGarrisonUnits"), TArrayView<const int32>(), nullptr, nullptr, Building, nullptr, &Ids);
	}

	bool RouteUngarrisonAll(AHOLPlayerController* Controller, AHOLBuilding* Building)
	{
		return CallFull(Controller, nullptr, TEXT("ServerUngarrisonAll"), TArrayView<const int32>(), nullptr, nullptr, Building, nullptr);
	}

	bool RouteUngarrisonUnit(AHOLPlayerController* Controller, const uint32 UnitId)
	{
		const int32 Args[1] = { static_cast<int32>(UnitId) };
		return CallFull(Controller, nullptr, TEXT("ServerOrderUngarrisonUnit"), TArrayView<const int32>(Args, 1), nullptr, nullptr, nullptr, nullptr);
	}

	bool RouteCancelBuilding(AHOLPlayerController* Controller, AHOLBuilding* Building)
	{
		return CallFull(Controller, nullptr, TEXT("ServerCancelBuilding"), TArrayView<const int32>(), nullptr, nullptr, Building, nullptr);
	}

	// Two buildings: Building by Object, Site by Object2 (a single Object would put the building in both, silently); the source index and bQueue are the ints.
	bool RouteSetRally(AHOLPlayerController* Controller, AHOLBuilding* Building, const FVector& Point, const int32 SourceIndex, AHOLBuilding* Site, const bool bQueue)
	{
		const int32 Args[2] = { SourceIndex, bQueue ? 1 : 0 };
		return CallFull(Controller, nullptr, TEXT("ServerSetRallyPoint"), TArrayView<const int32>(Args, 2), nullptr, &Point, Building, nullptr, nullptr, nullptr, Site);
	}

	// The int-only form (the HALDIR-1117n / 1117o routes).
	bool CallN(AHOLPlayerController* Controller, const TCHAR* CVarName, const TCHAR* FunctionName, const TArrayView<const int32> Args)
	{
		return CallFull(Controller, CVarName, FunctionName, Args, nullptr, nullptr, nullptr, nullptr);
	}
	// The cheat form: Ints fill the bool / int parameters in order, Real the double / float one, Name the FName one (same as the former Elrond1117q::CallCheat; all cheat callers pass a null cvar).
	bool CallCheat(AHOLPlayerController* Controller, const TCHAR* CVarName, const TCHAR* FunctionName, const TArrayView<const int32> Ints, const double* Real, const FName* Name)
	{
		return CallFull(Controller, CVarName, FunctionName, Ints, nullptr, nullptr, nullptr, Name, nullptr, nullptr, nullptr, Real);
	}
	// The one-int form of the HALDIR-1117n routes (bool as 0 / 1).
	bool Call(AHOLPlayerController* Controller, const TCHAR* CVarName, const TCHAR* FunctionName, const bool bHasArg, const int32 Arg)
	{
		return CallN(Controller, CVarName, FunctionName, bHasArg ? TArrayView<const int32>(&Arg, 1) : TArrayView<const int32>());
	}
}

void AHOLPlayerController::RequestSurrender()
{
	// D845: the RPC is in the script RPC actor (the body is UHOLRpcBridgeLibrary::Surrender: the player's own slot only, D356; DefeatSlot refuses a slot already defeated and a match over).
	if (!HOLRpcScriptRoute_Haldir1117n::Call(this, nullptr, TEXT("ServerSurrender"), false, 0))
	{
		HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("Surrender"));
	}
}

void AHOLPlayerController::RequestReturnHero()
{
	if (IsSpectator())
	{
		return;
	}
	if (!HOLRpcScriptRoute_Haldir1117n::Call(this, nullptr, TEXT("ServerReturnHero"), false, 0))
	{
		HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("ReturnHero"));
	}
}

void AHOLPlayerController::DoReturnHero()
{
	// The player's own slot only (D288): the queue refuses a defeated slot (D358), the step checks the rest.
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	UHOLCommandSubsystem* Commands = GetWorld()->GetSubsystem<UHOLCommandSubsystem>();
	if (HOLPlayerState && Commands)
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Hero return order: slot %d queued"), HOLPlayerState->GetPlayerIndex());
		Commands->IssueHeroReturnOrder(HOLPlayerState->GetPlayerIndex());
	}
}

void AHOLPlayerController::RequestHeroAbility(const EHOLHeroAbility Ability, const FVector Location)
{
	if (IsSpectator() || Ability == EHOLHeroAbility::Aura)
	{
		return;
	}
	if (const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState(); HOLPlayerState && GetWorld())
	{
		if (const UHOLUnitSubsystem* Units = GetWorld()->GetSubsystem<UHOLUnitSubsystem>())
		{
			TArray<uint32> Hero;
			if (const uint32 HeroId = Units->FindHeroUnit(HOLPlayerState->GetPlayerIndex()))
			{
				Hero.Add(HeroId);
			}
			UHOLFollowBridge::NativeManualOrder(this, Hero); // a hero ability is a manual order of the slot's hero: it ends its Follow (GLORFINDEL-1432); no hero = nothing
		}
	}
	if (!HOLRpcScriptRoute_Haldir1117n::RouteHeroAbility(this, static_cast<int32>(Ability), Location))
	{
		HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("HeroAbility"));
	}
}

void AHOLPlayerController::RequestCastUnitAbility(const int32 AbilityId, const uint32 UnitId, const FVector& Point)
{
	if (IsSpectator() || UnitId == 0)
	{
		return;
	}
	const TArray<uint32> Caster{ UnitId };
	UHOLFollowBridge::NativeManualOrder(this, Caster); // a unit ability cast is a manual order of the caster: it ends its Follow (GLORFINDEL-1342)
	if (!HOLRpcScriptRoute_Haldir1117n::RouteCastUnitAbility(this, AbilityId, static_cast<int32>(UnitId), Point))
	{
		HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CastUnitAbility"));
	}
}

void AHOLPlayerController::RequestCastGreatHarvest(const uint32 LordUnitId)
{
	if (IsSpectator() || LordUnitId == 0)
	{
		return;
	}
	const TArray<uint32> Caster{ LordUnitId };
	UHOLFollowBridge::NativeManualOrder(this, Caster); // the Great Harvest is a manual order of the Lord: it ends his Follow
	if (!HOLRpcScriptRoute_Haldir1117n::RouteCastGreatHarvest(this, static_cast<int32>(LordUnitId)))
	{
		HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CastGreatHarvest"));
	}
}

void AHOLPlayerController::RequestCastRage(const TConstArrayView<uint32> UnitIds)
{
	if (UnitIds.Num() > 0)
	{
		UHOLFollowBridge::NativeManualOrder(this, UnitIds); // the Rage is a manual order of these units: it ends their Follow (GLORFINDEL-1432)
		TArray<int32> Ids;
		Ids.Reserve(UnitIds.Num());
		for (const uint32 UnitId : UnitIds)
		{
			Ids.Add(static_cast<int32>(UnitId));
		}
		if (!HOLRpcScriptRoute_Haldir1117n::RouteCastRage(this, Ids))
		{
			HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CastRage"));
		}
	}
}

void AHOLPlayerController::DoCastRage(const TArray<uint32>& UnitIds)
{
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	UHOLCommandSubsystem* Commands = GetWorld() ? GetWorld()->GetSubsystem<UHOLCommandSubsystem>() : nullptr;
	if (HOLPlayerState && Commands && HOLPlayerOrders::IsAccepted(HOLPlayerState->GetPlayerIndex(), UnitIds.Num()))
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Rage order: slot %d queued for %d units"), HOLPlayerState->GetPlayerIndex(), UnitIds.Num());
		Commands->IssueRageOrder(HOLPlayerState->GetPlayerIndex(), UnitIds);
	}
}
void AHOLPlayerController::DoHeroAbility(const EHOLHeroAbility Ability, const FVector_NetQuantize Location)
{
	// The player's own slot only (D288), an ability that is cast (not the aura, not a value out of the enum).
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	UHOLCommandSubsystem* Commands = GetWorld()->GetSubsystem<UHOLCommandSubsystem>();
	if (HOLPlayerState && Commands && (Ability == EHOLHeroAbility::CloseRanks || Ability == EHOLHeroAbility::Banner || Ability == EHOLHeroAbility::LastBulwark))
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Hero ability order: slot %d %s queued"), HOLPlayerState->GetPlayerIndex(),
			Ability == EHOLHeroAbility::CloseRanks ? TEXT("cry") : Ability == EHOLHeroAbility::LastBulwark ? TEXT("last bulwark") : TEXT("banner"));
		Commands->IssueHeroAbilityOrder(HOLPlayerState->GetPlayerIndex(), Ability, Location);
	}
}

void AHOLPlayerController::RequestHeroTalent(const int32 Family)
{
	if (!IsSpectator())
	{
		if (!HOLRpcScriptRoute_Haldir1117n::Call(this, nullptr, TEXT("ServerHeroTalent"), true, Family))
		{
			HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("HeroTalent"));
		}
	}
}

void AHOLPlayerController::DoHeroTalent(const int32 Family)
{
	// The player's own slot only (D288); the family is checked by the rules at the step's end.
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	UHOLCommandSubsystem* Commands = GetWorld()->GetSubsystem<UHOLCommandSubsystem>();
	if (HOLPlayerState && Commands)
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Hero talent order: slot %d family %d queued"), HOLPlayerState->GetPlayerIndex(), Family);
		Commands->IssueHeroTalentOrder(HOLPlayerState->GetPlayerIndex(), Family);
	}
}

void AHOLPlayerController::RequestDuelChallenge(const int32 TargetSlot)
{
	if (!IsSpectator())
	{
		if (!HOLRpcScriptRoute_Haldir1117n::Call(this, nullptr, TEXT("ServerDuelChallenge"), true, TargetSlot))
		{
			HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("DuelChallenge"));
		}
	}
}

void AHOLPlayerController::RequestDuelAnswer(const bool bAccept)
{
	if (!IsSpectator())
	{
		if (!HOLRpcScriptRoute_Haldir1117n::Call(this, nullptr, TEXT("ServerDuelAnswer"), true, bAccept ? 1 : 0))
		{
			HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("DuelAnswer"));
		}
	}
}

void AHOLPlayerController::RequestSignal(const int32 Kind, const FVector& Location)
{
	// A pure spectator places none (it has no seat); the board refuses the rest (a defeated player, the rate).
	if (!IsSpectator())
	{
		const int32 SignalArgs[1] = { Kind };
			if (!HOLRpcScriptRoute_Haldir1117n::CallEx(this, nullptr, TEXT("ServerPostSignal"), TArrayView<const int32>(SignalArgs, 1), nullptr, &Location))
			{
				HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("PostSignal"));
			}
	}
}

void AHOLPlayerController::DoPostSignal(const int32 Kind, const FVector Location)
{
	// The player's own slot only (D288); the script's board decides (HOLSignal::Post), then each seat that sees it receives it.
	UWorld* World = GetWorld();
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	const AHOLGameState* GameState = World ? World->GetGameState<AHOLGameState>() : nullptr;
	UHOLSignalSubsystem* Board = UHOLSignalSubsystem::Find(World);
	if (!HOLPlayerState || !GameState || !Board)
	{
		return;
	}
	const int32 Sender = HOLPlayerState->GetPlayerIndex();
	const FHOLSignalBookInput Book = UHOLSignalSubsystem::ReadBook(World);
	const int32 NowMs = static_cast<int32>(World->GetTimeSeconds() * 1000.0);
	const int32 Result = Board->PostNow(Book, Sender, GameState->IsSlotDefeated(Sender), Kind, Location, NowMs);
	UE_LOG(LogHOLMatch, Display, TEXT("Signal: slot %d kind %d answer %d"), Sender, Kind, Result);
	if (Result != 0)
	{
		return;
	}
	for (FConstPlayerControllerIterator It = World->GetPlayerControllerIterator(); It; ++It)
	{
		AHOLPlayerController* Viewer = Cast<AHOLPlayerController>(It->Get());
		const AHOLPlayerState* ViewerState = Viewer ? Viewer->GetHOLPlayerState() : nullptr;
		if (!Viewer)
		{
			continue;
		}
		const int32 ViewerSlot = ViewerState ? ViewerState->GetPlayerIndex() : INDEX_NONE;
		const bool bSpectator = UHOLSignalSubsystem::IsSignalSpectator(World, ViewerSlot, Viewer->IsSpectator());
		if (Board->SeesNow(Book, Sender, ViewerSlot, bSpectator))
		{
			// D845: through the viewer's script actor (Client RPC ClientReceiveSignal, whose bridge calls ReceiveSignal on that machine).
			const int32 ReceiveArgs[2] = { Sender, Kind };
			if (!HOLRpcScriptRoute_Haldir1117n::CallEx(Viewer, nullptr, TEXT("ClientReceiveSignal"), TArrayView<const int32>(ReceiveArgs, 2), nullptr, &Location))
			{
				HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("ReceiveSignal"));
			}
		}
	}
}

void AHOLPlayerController::ReceiveSignal(const int32 Sender, const int32 Kind, const FVector& Location)
{
	++NumReceivedSignals;
	UE_LOG(LogHOLMatch, Display, TEXT("Signal: received kind %d from slot %d at (%.0f, %.0f)"), Kind, Sender, Location.X, Location.Y);
	// SG3: its icon on the minimap while it lives (D784: 5 s).
	FHOLReceivedSignal Received;
	Received.Sender = Sender;
	Received.Kind = Kind;
	Received.Location = Location;
	Received.ReceivedAt = GetWorld() ? GetWorld()->GetTimeSeconds() : 0.0;
	Received.Color = HOLSignalInput::ColorOf(Kind);
	ReceivedSignals.Add(Received);
	HOLSignalInput::Expire(ReceivedSignals, Received.ReceivedAt);
	// SG3 lot 2 (D386, D445): its line in the thread of messages, through the game state (the HUD of this viewer's machine shows it).
	if (AHOLGameState* GameState = GetWorld() ? GetWorld()->GetGameState<AHOLGameState>() : nullptr)
	{
		const AHOLPlayerState* ViewerState = GetHOLPlayerState();
		GameState->NoteSignalReceived(Sender, Kind, ViewerState ? ViewerState->GetPlayerIndex() : INDEX_NONE);
	}
}

TArray<FHOLReceivedSignal> AHOLPlayerController::GetActiveSignals() const
{
	TArray<FHOLReceivedSignal> Active = ReceivedSignals;
	HOLSignalInput::Expire(Active, GetWorld() ? GetWorld()->GetTimeSeconds() : 0.0);
	return Active;
}
// A4: the chat's gate; 0 = the registry's value, the script's default (Tools/Data/ValueSheet.csv; Script/Chat/HOLChatRules.as,
// HOLChat::MaxTextLength, MaxPerWindow, WindowMs; MIG-P1b: changed there without a build).
static TAutoConsoleVariable<int32> CVarChatMaxLength(TEXT("hol.Chat.MaxLength"), 0,
	TEXT("A4: a chat message's maximum length in characters; longer, the server refuses it (registry comm.chat.*)."));
static TAutoConsoleVariable<int32> CVarChatMaxPerWindow(TEXT("hol.Chat.MaxPerWindow"), 0,
	TEXT("A4: the chat messages a player may send within hol.Chat.WindowMs; more, the server refuses them (registry comm.chat.*)."));
static TAutoConsoleVariable<int32> CVarChatWindowMs(TEXT("hol.Chat.WindowMs"), 0,
	TEXT("A4: the window of the chat's rate, in ms (registry comm.chat.*)."));

void AHOLPlayerController::RequestChat(const int32 Channel, const FString& Text, const int32 TargetSlot)
{
	// A pure spectator talks too (with the spectators, D376): the server decides.
	const int32 ChatArgs[2] = { Channel, TargetSlot };
	if (!HOLRpcScriptRoute_Haldir1117n::CallEx(this, nullptr, TEXT("ServerPostChat"), TArrayView<const int32>(ChatArgs, 2), &Text, nullptr))
	{
		HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("PostChat"));
	}
}

void AHOLPlayerController::DoPostChat(const int32 Channel, const FString& Text, const int32 TargetSlot)
{
	// The player's own slot only (D288); the server alone decides who reads it (the script board, Script/Chat/HOLChatBoardScript.as).
	UWorld* World = GetWorld();
	if (!World)
	{
		return;
	}
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	const int32 Sender = HOLPlayerState && !IsSpectator() ? HOLPlayerState->GetPlayerIndex() : INDEX_NONE;
	UHOLChatSubsystem* Board = UHOLChatSubsystem::Find(World);
	const FHOLChatSeats Seats = UHOLChatSubsystem::ReadSeats(World);
	const int32 NowMs = static_cast<int32>(World->GetTimeSeconds() * 1000.0);
	const FHOLChatGateAnswer Gate = Board ? Board->CheckPostNow(Seats, Channel, Sender, TargetSlot, Text, ChatPostTimesMs, NowMs,
		CVarChatMaxLength.GetValueOnGameThread(), CVarChatMaxPerWindow.GetValueOnGameThread(), CVarChatWindowMs.GetValueOnGameThread()) : FHOLChatGateAnswer();
	if (Board)
	{
		ChatPostTimesMs = Gate.RecentMs;
	}
	const int32 Answer = Gate.Answer;
	UE_LOG(LogHOLMatch, Display, TEXT("Chat: slot %d channel %d answer %d"), Sender, Channel, Answer);
	if (!Board || Answer != UHOLChatSubsystem::AnswerOk)
	{
		return;
	}
	int32 Sent = 0;
	for (FConstPlayerControllerIterator It = World->GetPlayerControllerIterator(); It; ++It)
	{
		AHOLPlayerController* Viewer = Cast<AHOLPlayerController>(It->Get());
		if (!Viewer)
		{
			continue;
		}
		const AHOLPlayerState* ViewerState = Viewer->GetHOLPlayerState();
		const int32 ViewerSlot = ViewerState && !Viewer->IsSpectator() ? ViewerState->GetPlayerIndex() : INDEX_NONE;
		// Two pure spectators (no seat) share INDEX_NONE: the script rule gives them the spectators' talk, never a private message (D806).
		const bool bReaches = Viewer == this || Board->ReachesNow(Seats, Channel, Sender, TargetSlot, ViewerSlot);
		if (bReaches)
		{
			// D845: through the viewer's script actor (Client RPC ClientReceiveChat, whose bridge calls ReceiveChat on that machine).
			const int32 ReceiveChatArgs[2] = { Sender, Channel };
			if (!HOLRpcScriptRoute_Haldir1117n::CallEx(Viewer, nullptr, TEXT("ClientReceiveChat"), TArrayView<const int32>(ReceiveChatArgs, 2), &Text, nullptr))
			{
				HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("ReceiveChat"));
			}
			++Sent;
		}
	}
	UE_LOG(LogHOLMatch, Display, TEXT("Chat: slot %d channel %d sent to %d seats"), Sender, Channel, Sent);
}

void AHOLPlayerController::ReceiveChat(const int32 SenderSlot, const int32 Channel, const FString& Text)
{
	++NumReceivedChats;
	UE_LOG(LogHOLMatch, Display, TEXT("Chat: received channel %d from slot %d: %s"), Channel, SenderSlot, *Text);
	if (AHOLGameState* GameState = GetWorld() ? GetWorld()->GetGameState<AHOLGameState>() : nullptr)
	{
		const AHOLPlayerState* ViewerState = GetHOLPlayerState();
		GameState->NoteChatReceived(SenderSlot, Channel, Text, ViewerState ? ViewerState->GetPlayerIndex() : INDEX_NONE);
	}
}

void AHOLPlayerController::RequestSpecialization(const int32 Tier, const int32 Option)
{
	if (!IsSpectator())
	{
		const int32 SpecArgs[] = { Tier, Option };
		if (!HOLRpcScriptRoute_Haldir1117n::CallN(this, nullptr, TEXT("ServerStartSpecialization"), SpecArgs))
		{
			HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("StartSpecialization"));
		}
	}
}

void AHOLPlayerController::RequestCancelSpecialization()
{
	if (!IsSpectator())
	{
		if (!HOLRpcScriptRoute_Haldir1117n::Call(this, nullptr, TEXT("ServerCancelSpecialization"), false, 0))
		{
			HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CancelSpecialization"));
		}
	}
}

void AHOLPlayerController::DoStartSpecialization(const int32 Tier, const int32 Option)
{
	// The player's own seat only (D288); the script's board decides (HOLSpecialization::Start with the seat's tier and its Forum).
	UWorld* World = GetWorld();
	AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	const AHOLGameState* GameState = World ? World->GetGameState<AHOLGameState>() : nullptr;
	UHOLSpecializationSubsystem* Board = UHOLSpecializationSubsystem::Find(World);
	if (!HOLPlayerState || !GameState || !Board || HOLPlayerState->GetPlayerIndex() < 0)
	{
		return;
	}
	const int32 Slot = HOLPlayerState->GetPlayerIndex();
	const int32 Result = Board->StartNow(Slot, Tier, Option, GameState->GetTier(Slot), UHOLSpecializationSubsystem::IsForumComplete(World, Slot));
	UE_LOG(LogHOLMatch, Display, TEXT("Specialization: slot %d starts tier %d option %d, answer %d"), Slot, Tier, Option, Result);
	Board->RefreshView(*HOLPlayerState);
}

void AHOLPlayerController::DoCancelSpecialization()
{
	UWorld* World = GetWorld();
	AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	UHOLSpecializationSubsystem* Board = UHOLSpecializationSubsystem::Find(World);
	if (!HOLPlayerState || !Board || HOLPlayerState->GetPlayerIndex() < 0)
	{
		return;
	}
	const int32 Result = Board->CancelNow(HOLPlayerState->GetPlayerIndex());
	UE_LOG(LogHOLMatch, Display, TEXT("Specialization: slot %d cancels, answer %d"), HOLPlayerState->GetPlayerIndex(), Result);
	Board->RefreshView(*HOLPlayerState);
}

void AHOLPlayerController::RequestStance(const int32 TargetSlot, const int32 Stance)
{
	if (!IsSpectator())
	{
		const int32 StanceArgs[2] = {TargetSlot, Stance};
		if (!HOLRpcScriptRoute_Haldir1117n::CallN(this, nullptr, TEXT("ServerDiplomacyStance"), StanceArgs))
		{
			HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("DiplomacyStance"));
		}
	}
}

void AHOLPlayerController::RequestShareVision(const int32 TargetSlot, const bool bShare)
{
	if (!IsSpectator())
	{
		// D845: the RPC is in the script RPC actor (ServerDiplomacyVision: the journal "Diplomacy order: ... vision ..." and the queue are in the script and its bridge).
		const int32 VisionArgs[2] = { TargetSlot, bShare ? 1 : 0 };
		if (!HOLRpcScriptRoute_Haldir1117n::CallN(this, nullptr, TEXT("ServerDiplomacyVision"), VisionArgs))
		{
			HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("DiplomacyVision"));
		}
	}
}

void AHOLPlayerController::RequestCheatDamageBuilding(const FVector& Point, const int32 Amount, const uint8 AttackType)
{
	{
		const int32 CheatArgs[2] = { Amount, static_cast<int32>(AttackType) };
		if (!HOLRpcScriptRoute_Haldir1117n::CallEx(this, nullptr, TEXT("ServerCheatDamageBuilding"), TArrayView<const int32>(CheatArgs, 2), nullptr, &Point))
		{
			HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("CheatDamageBuilding"));
		}
	}
}

void AHOLPlayerController::DoCheatDamageBuilding(const FVector_NetQuantize Point, const int32 Amount, const uint8 AttackType)
{
#if !UE_BUILD_SHIPPING
	if (IsCheatRefused(TEXT("damage building")))
	{
		return;
	}
	// The building nearest the point on the ground, any player's (a bare foundation too: its owner's test).
	AHOLBuilding* Nearest = nullptr;
	double NearestDistance = TNumericLimits<double>::Max();
	for (FHOLBuildingIterator It(GetWorld()); It; ++It)
	{
		const double Distance = FVector::DistSquared2D(It->GetActorLocation(), Point);
		if (It->GetType() && Distance < NearestDistance)
		{
			Nearest = *It;
			NearestDistance = Distance;
		}
	}
	const EHOLAttackType Type = static_cast<EHOLAttackType>(FMath::Min<uint8>(AttackType, static_cast<uint8>(EHOLAttackType::Hero)));
	if (!Nearest)
	{
		UE_LOG(LogHOLMatch, Warning, TEXT("Cheat: no building to damage"));
		return;
	}
	UE_LOG(LogHOLMatch, Display, TEXT("Cheat: %d %s damage on %s of slot %d"), Amount, *UEnum::GetValueAsString(Type),
		*Nearest->GetTypeName().ToString(), Nearest->GetOwnerPlayer());
	UHOLConstructionSubsystem::DamageBuilding(*Nearest, FMath::Max(Amount, 0), Type);
#endif
}

void AHOLPlayerController::DoCheatGatherSpeed(const float Scale)
{
#if !UE_BUILD_SHIPPING
	if (IsCheatRefused(TEXT("gather speed")))
	{
		return;
	}
	// Every gatherer of every player (hol.Gather.SpeedScale, on this server), at the next step.
	const float Held = FMath::Clamp(FMath::IsFinite(Scale) ? Scale : 1.f, 0.1f, 10.f);
	if (IConsoleVariable* SpeedScale = IConsoleManager::Get().FindConsoleVariable(TEXT("hol.Gather.SpeedScale")))
	{
		SpeedScale->Set(Held, ECVF_SetByConsole);
	}
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	UE_LOG(LogHOLMatch, Display, TEXT("Cheat: slot %d gather speed x%.2f"), HOLPlayerState ? HOLPlayerState->GetPlayerIndex() : INDEX_NONE, Held);
#endif
}

void AHOLPlayerController::DoMoveUnits(const TArray<uint32>& UnitIds, const FVector_NetQuantize Target, const bool bQueue)
{
	// The order names the player: the simulation moves only its own units (D288), a client could send any identifier; the
	// rule of every slot's orders (IA0.2, HOLPlayerOrders): its slot, the cap, the chains.
	if (const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState())
	{
		HOLPlayerOrders::Move(*GetWorld(), HOLPlayerState->GetPlayerIndex(), UnitIds, Target, bQueue);
	}
}

void AHOLPlayerController::DoAttackUnit(const TArray<uint32>& UnitIds, const uint32 TargetUnitId, const bool bQueue)
{
	// As the Move order (D288): the player's own units alone; the order processor checks the target (an enemy unit alive).
	if (const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState())
	{
		HOLPlayerOrders::Attack(*GetWorld(), HOLPlayerState->GetPlayerIndex(), UnitIds, TargetUnitId, bQueue);
	}
}

void AHOLPlayerController::RequestAttackBuilding(const TConstArrayView<uint32> UnitIds, AHOLBuilding* Building, const bool bQueue)
{
	if (UnitIds.Num() > 0 && Building)
	{
		UHOLFollowBridge::NativeManualOrder(this, UnitIds); // a manual order ends the Follow of these units (GLORFINDEL-1122m, D818)
		if (!HOLRpcScriptRoute_Haldir1117n::RouteAttackBuilding(this, UnitIds, Building, bQueue)) { HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("AttackBuilding")); }
	}
}

void AHOLPlayerController::DoAttackBuilding(const TArray<uint32>& UnitIds, AHOLBuilding* Building, const bool bQueue)
{
	// As the AttackUnit order (D288): the player's own units alone; the order processor checks the building (an enemy's, standing).
	if (const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState())
	{
		HOLPlayerOrders::AttackBuilding(*GetWorld(), HOLPlayerState->GetPlayerIndex(), UnitIds, Building, bQueue);
	}
}

void AHOLPlayerController::DoAttackMove(const TArray<uint32>& UnitIds, const FVector_NetQuantize Target, const bool bQueue)
{
	if (const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState())
	{
		HOLPlayerOrders::AttackMove(*GetWorld(), HOLPlayerState->GetPlayerIndex(), UnitIds, Target, bQueue);
	}
}

void AHOLPlayerController::DoStopUnits(const TArray<uint32>& UnitIds, const bool bHold)
{
	if (const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState())
	{
		HOLPlayerOrders::Stop(*GetWorld(), HOLPlayerState->GetPlayerIndex(), UnitIds, bHold);
	}
}

void AHOLPlayerController::DoToggleDeploy(const TArray<uint32>& UnitIds)
{
	if (const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState())
	{
		HOLPlayerOrders::ToggleDeploy(*GetWorld(), HOLPlayerState->GetPlayerIndex(), UnitIds);
	}
}

void AHOLPlayerController::DoMoveUnitsInLine(const TArray<uint32>& UnitIds, const FVector_NetQuantize Start, const FVector_NetQuantize End, const bool bWidth, const bool bQueue)
{
	// As the Move order (D288): the simulation moves only the player's own units. The drag is an arrow (the user's 2nd
	// trial of J7a.4): its base (Start, where the button was pressed) is the target, the middle of the front row; the
	// group faces Start -> End, and with Ctrl its length is the front's width.
	if (const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState())
	{
		HOLPlayerOrders::Move(*GetWorld(), HOLPlayerState->GetPlayerIndex(), UnitIds, Start, bQueue, FVector2D(End - Start), bWidth);
	}
}

void AHOLPlayerController::DoGatherUnits(const TArray<uint32>& UnitIds, const int32 SourceIndex, const bool bQueue)
{
	// The order names the player: the gathering sends only its own units (D288), a client could send any identifier; its
	// soldiers walk to the source (HOLPlayerOrders::SendNonWorkersTo).
	if (const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState())
	{
		HOLPlayerOrders::Gather(*GetWorld(), HOLPlayerState->GetPlayerIndex(), UnitIds, SourceIndex, bQueue);
	}
}

void AHOLPlayerController::DoSetRallyPoint(AHOLBuilding* Building, const FVector_NetQuantize Point, const int32 SourceIndex, AHOLBuilding* Site, const bool bQueue)
{
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	UHOLCommandSubsystem* Commands = GetWorld()->GetSubsystem<UHOLCommandSubsystem>();
	if (Building && HOLPlayerState && Commands)
	{
		FHOLProductionCommand Command;
		Command.Kind = FHOLProductionCommand::EKind::Rally;
		Command.PlayerIndex = HOLPlayerState->GetPlayerIndex();
		Command.Building = Building;
		Command.Location = Point;
		// A source that is not standing (any more) is the ground: the rally point stays where it was clicked.
		const UHOLSourceSubsystem* Sources = GetWorld()->GetSubsystem<UHOLSourceSubsystem>();
		Command.SourceIndex = Sources && Sources->GetSources().IsValidIndex(SourceIndex) && Sources->GetSources()[SourceIndex].IsStanding()
			? SourceIndex : INDEX_NONE;
		// Its own site not finished, checked by the production at its step (D288).
		Command.RallySite = Site;
		Command.bQueue = bQueue;
		Commands->IssueProductionOrder(Command);
	}
}

void AHOLPlayerController::DoQueueProduction(AHOLBuilding* Building, const FName TypeName)
{
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	UHOLCommandSubsystem* Commands = GetWorld()->GetSubsystem<UHOLCommandSubsystem>();
	if (Building && HOLPlayerState && Commands)
	{
		FHOLProductionCommand Command;
		Command.Kind = FHOLProductionCommand::EKind::Queue;
		Command.PlayerIndex = HOLPlayerState->GetPlayerIndex();
		Command.Building = Building;
		Command.TypeName = TypeName;
		Commands->IssueProductionOrder(Command);
	}
}

void AHOLPlayerController::DoCancelProduction(AHOLBuilding* Building, const int32 Index)
{
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	UHOLCommandSubsystem* Commands = GetWorld()->GetSubsystem<UHOLCommandSubsystem>();
	if (Building && HOLPlayerState && Commands)
	{
		FHOLProductionCommand Command;
		Command.Kind = FHOLProductionCommand::EKind::Cancel;
		Command.PlayerIndex = HOLPlayerState->GetPlayerIndex();
		Command.Building = Building;
		Command.Index = Index;
		Commands->IssueProductionOrder(Command);
	}
}

void AHOLPlayerController::DoTribute(AHOLBuilding* Building, const int32 Receiver, const int32 Resource, const int32 Amount)
{
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	UHOLCommandSubsystem* Commands = GetWorld()->GetSubsystem<UHOLCommandSubsystem>();
	if (Building && HOLPlayerState && Commands)
	{
		FHOLProductionCommand Command;
		Command.Kind = FHOLProductionCommand::EKind::Tribute;
		Command.PlayerIndex = HOLPlayerState->GetPlayerIndex();
		Command.Building = Building;
		Command.Receiver = Receiver;
		Command.Resource = Resource;
		Command.Amount = Amount;
		Commands->IssueProductionOrder(Command);
	}
}

void AHOLPlayerController::DoMarketTrade(AHOLBuilding* Building, const int32 Resource, const int32 Lots, const bool bBuy)
{
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	UHOLCommandSubsystem* Commands = GetWorld()->GetSubsystem<UHOLCommandSubsystem>();
	if (Building && HOLPlayerState && Commands)
	{
		FHOLProductionCommand Command;
		Command.Kind = FHOLProductionCommand::EKind::Trade;
		Command.PlayerIndex = HOLPlayerState->GetPlayerIndex();
		Command.Building = Building;
		Command.Resource = Resource;
		Command.Lots = Lots;
		Command.bBuy = bBuy;
		Commands->IssueProductionOrder(Command);
	}
}

FString AHOLPlayerController::DescribeBuilding(const AHOLBuilding* Building) const
{
	if (!Building)
	{
		return TEXT("none");
	}
	const AHOLPlayerState* HOLPlayerState = GetPlayerState<AHOLPlayerState>();
	const bool bOwn = HOLPlayerState && HOLPlayerState->GetPlayerIndex() == Building->GetOwnerPlayer();
	return FString::Printf(TEXT("%s of slot %d (%s)%s"), *Building->GetTypeName().ToString(), Building->GetOwnerPlayer(),
		bOwn ? TEXT("own") : TEXT("other"), Building->IsFoundation() ? TEXT(", foundation")
			: !Building->IsFinished() ? TEXT(", under construction") : TEXT(""));
}

FString AHOLPlayerController::DescribeSelection() const
{
	if (SelectedSource != INDEX_NONE)
	{
		const UHOLSourceSubsystem* Sources = GetWorld()->GetSubsystem<UHOLSourceSubsystem>();
		const FHOLSource* Source = Sources && Sources->GetSources().IsValidIndex(SelectedSource) ? &Sources->GetSources()[SelectedSource] : nullptr;
		return Source && Sources->GetTypeNames().IsValidIndex(Source->TypeIndex)
			? FString::Printf(TEXT("source %d %s (%d left)"), SelectedSource, *Sources->GetTypeNames()[Source->TypeIndex].ToString(), Source->Remaining)
			: FString::Printf(TEXT("source %d"), SelectedSource);
	}
	if (!SelectedBuildings.IsEmpty())
	{
		// A group (an F key, D30), always the player's own.
		TArray<AHOLBuilding*> Group;
		GetSelectedBuildings(Group);
		TMap<FName, int32> PerType;
		for (const AHOLBuilding* Building : Group)
		{
			++PerType.FindOrAdd(Building->GetTypeName());
		}
		PerType.KeySort(FNameLexicalLess());
		TArray<FString> Types;
		for (const TPair<FName, int32>& Type : PerType)
		{
			Types.Add(FString::Printf(TEXT("%s x%d"), *Type.Key.ToString(), Type.Value));
		}
		return FString::Printf(TEXT("%d buildings (own): %s, subgroup %s"), Group.Num(), *FString::Join(Types, TEXT(", ")), *DescribeSubgroup());
	}
	if (SelectedUnits.IsEmpty())
	{
		return DescribeBuilding(Selection.Get());
	}
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	TArray<FHOLUnitView> Views;
	HOLUnitView::Gather(*GetWorld(), Views);
	Views.RemoveAll([this](const FHOLUnitView& View) { return !SelectedUnits.Contains(View.UnitId); });
	if (Views.IsEmpty())
	{
		return TEXT("none");
	}
	const TCHAR* const OwnText = HOLPlayerState && HOLPlayerState->GetPlayerIndex() == Views[0].OwnerPlayer ? TEXT("own") : TEXT("other");
	if (Views.Num() == 1)
	{
		return FString::Printf(TEXT("%s #%u of slot %d (%s)"), *Views[0].TypeName.ToString(), Views[0].UnitId, Views[0].OwnerPlayer, OwnText);
	}
	// Several units are of one side (D.1: the player's own, or a box's enemies).
	TMap<FName, int32> PerType;
	for (const FHOLUnitView& View : Views)
	{
		++PerType.FindOrAdd(View.TypeName);
	}
	PerType.KeySort(FNameLexicalLess());
	TArray<FString> Types;
	for (const TPair<FName, int32>& Type : PerType)
	{
		Types.Add(FString::Printf(TEXT("%s x%d"), *Type.Key.ToString(), Type.Value));
	}
	return FString::Printf(TEXT("%d units (%s): %s"), Views.Num(), OwnText, *FString::Join(Types, TEXT(", ")));
}

void AHOLPlayerController::HandleSelectStarted()
{
	if (IsInputFrozen())
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Pause: selection ignored (match paused)"));
		return;
	}
	// D357: defeated with a mode armed, the mode is left and the click only selects (to watch).
	if (IsSpectator() && (IsPlacing() || FactionAimIndex >= 0 || ChosenAge != INDEX_NONE))
	{
		if (IsPlacing())
		{
			EndPlacement();
		}
		SetChosenAge(INDEX_NONE);
		SetFactionAim(-1, 0.0);
	}
	// In placement mode a left click places (J6a.3): it never selects nor starts a box.
	if (IsPlacing())
	{
		bSelectPressed = false;
		if (!BeginWallDrag())
		{
			ClickPlacement(bSelectAddHeld);
		}
		return;
	}
	// Faction power aiming (D839) and the grid's armed modes (attack-move 100, banner 101, Seal 102, G-3 / G-5a): a left click on the
	// ground is kept for the script (ConsumeFactionAimClick / ConsumeArmedClick, HOLGridGroundClick.as), never selects.
	if (FactionAimIndex >= 0)
	{
		bSelectPressed = false;
		FVector AimGround;
		if (GetCursorGroundPoint(AimGround))
		{
			FactionAimPoint = AimGround;
			bFactionAimClicked = true;
		}
		return;
	}
	// SG3 (GDD 15, D386): Alt held, the left click places a map signal (resolved at the release), never selects.
	if (IsInputKeyDown(EKeys::LeftAlt) || IsInputKeyDown(EKeys::RightAlt))
	{
		bSelectPressed = false;
		bSignalPressed = GetCursorFraction(SignalPressFraction);
		return;
	}
	bSelectPressed = GetCursorFraction(SelectPressFraction);
	SelectPressTime = GetWorld()->GetRealTimeSeconds();
}

void AHOLPlayerController::ScriptLeftClick(const FVector2D& ViewportFraction)
{
	IConsoleVariable* const TestCursor = UE::HeroesOfLiberty::Player::CVarTestCursor.AsVariable();
	const FString Former = TestCursor->GetString();
	TestCursor->Set(*FString::Printf(TEXT("%.4f %.4f"), ViewportFraction.X, ViewportFraction.Y), ECVF_SetByConsole);
	UE_LOG(LogHOLMatch, Display, TEXT("Scripted left click at (%.3f, %.3f), armed attack-move: %s"), ViewportFraction.X, ViewportFraction.Y, IsAttackMoveArmed() ? TEXT("yes") : TEXT("no"));
	HandleSelectStarted();
	HandleSelectCompleted();
	TestCursor->Set(*Former, ECVF_SetByConsole);
}

void AHOLPlayerController::ScriptRightClickAt(const FVector2D& ViewportFraction, const bool bShiftHeld)
{
	IConsoleVariable* const TestCursor = UE::HeroesOfLiberty::Player::CVarTestCursor.AsVariable();
	const FString Former = TestCursor->GetString();
	TestCursor->Set(*FString::Printf(TEXT("%.4f %.4f"), ViewportFraction.X, ViewportFraction.Y), ECVF_SetByConsole);
	UE_LOG(LogHOLMatch, Display, TEXT("Scripted right click at (%.3f, %.3f), armed attack-move: %s, placing: %s"), ViewportFraction.X, ViewportFraction.Y, IsAttackMoveArmed() ? TEXT("yes") : TEXT("no"), IsPlacing() ? TEXT("yes") : TEXT("no"));
	// The mouse's two handlers, in order: the press leaves an armed mode (placement, attack-move, banner, faction aim) or arms the order, the release gives it.
	// GLORFINDEL-0943 (p221, D1046): a script's Shift is held around both handlers like the real key (bSelectAddHeld, the SelectAdd action), then put back.
	const bool bFormerShift = bSelectAddHeld;
	if (bShiftHeld)
	{
		HandleSelectAdd(true);
	}
	HandleOrder();
	HandleOrderCompleted();
	HandleSelectAdd(bFormerShift);
	TestCursor->Set(*Former, ECVF_SetByConsole);
}

void AHOLPlayerController::HandleSelectCompleted()
{
	// F4: the release of a wall type's drag lays the line.
	if (bWallDragging)
	{
		EndWallDrag();
		return;
	}
	// SG3: an Alt + click's signal, at the ground under the press; its kind from the release (brief: neutral, a drag: the wheel's).
	if (bSignalPressed)
	{
		bSignalPressed = false;
		FVector2D Release;
		if (!GetCursorFraction(Release))
		{
			Release = SignalPressFraction;
		}
		const FVector2D PressPixels = ToPixels(SignalPressFraction);
		const int32 Kind = HOLSignalInput::KindOfAltClick(PressPixels, ToPixels(Release));
		FVector Origin, Direction, Ground;
		if (RTSCamera && DeprojectScreenPositionToWorld(PressPixels.X, PressPixels.Y, Origin, Direction) && RTSCamera->GetGroundPoint(Origin, Direction, Ground))
		{
			UE_LOG(LogHOLMatch, Display, TEXT("Signal: Alt + click kind %d at (%.0f, %.0f)"), Kind, Ground.X, Ground.Y);
			RequestSignal(Kind, Ground);
		}
		return;
	}
	// Resolved at the release: a press that moved past a few pixels drew a box (D288).
	if (!bSelectPressed)
	{
		return;
	}
	bSelectPressed = false;
	FVector2D Release;
	if (GetCursorFraction(Release) && HOLUnitPicking::IsBox(ToPixels(SelectPressFraction), ToPixels(Release)))
	{
		SelectInBox(SelectPressFraction, Release, bSelectAddHeld);
		LastClickTime = -1.;
		return;
	}
	// A double click (presses close in time and place) or Ctrl + click (AoE4): the unit's type on the screen (A.1).
	const FVector2D Pixels = ToPixels(SelectPressFraction);
	if (IsCtrlHeld() || HOLUnitPicking::IsDoubleClick(LastClickTime, LastClickPixels, SelectPressTime, Pixels))
	{
		LastClickTime = -1.;
		SelectSameTypeAt(SelectPressFraction, bSelectAddHeld);
		return;
	}
	LastClickTime = SelectPressTime;
	LastClickPixels = Pixels;
	SelectAt(SelectPressFraction, bSelectAddHeld);
}

void AHOLPlayerController::HandleSelectAdd(const bool bHeld)
{
	bSelectAddHeld = bHeld;
}

void AHOLPlayerController::HandleOrder()
{
	if (IsInputFrozen())
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Pause: order ignored (match paused)"));
		return;
	}
	if (IsSpectator())
	{
		bOrderPressed = false;
		if (IsPlacing())
		{
			EndPlacement();
		}
		return;
	}
	// A right click leaves placement mode (D313), the chosen age closed, or the attack-move mode (J7b.3), without ordering anything.
	if (IsPlacing())
	{
		SetChosenAge(HOLCommandGrid::GetChosenAgeAfter(ChosenAge, EHOLAgeEvent::Cancelled));
		EndPlacement();
		return;
	}
	if (FactionAimIndex >= 0)
	{
		SetFactionAim(-1, 0.0);
		return;
	}
	// Resolved at the release (J7a.4): a click orders at the press, a drag along its line.
	bOrderPressed = GetCursorFraction(OrderPressFraction);
}

void AHOLPlayerController::HandleOrderCompleted()
{
	if (!bOrderPressed)
	{
		return;
	}
	bOrderPressed = false;
	FVector2D Release;
	if (GetCursorFraction(Release) && HOLUnitPicking::IsBox(ToPixels(OrderPressFraction), ToPixels(Release)))
	{
		OrderLineAt(OrderPressFraction, Release);
	}
	else
	{
		OrderAt(OrderPressFraction);
	}
}

bool AHOLPlayerController::GetOrderLine(FVector& OutStart, FVector& OutEnd) const
{
	FVector2D Cursor;
	if (!bOrderPressed || !RTSCamera || IsPlacing() || !GetCursorFraction(Cursor)
		|| !HOLUnitPicking::IsBox(ToPixels(OrderPressFraction), ToPixels(Cursor)) || GetCommandUnits().Num() < 2)
	{
		return false;
	}
	const FVector2D Ends[2] = { ToPixels(OrderPressFraction), ToPixels(Cursor) };
	FVector* Out[2] = { &OutStart, &OutEnd };
	for (int32 End = 0; End < 2; ++End)
	{
		FVector Origin, Direction;
		if (!DeprojectScreenPositionToWorld(Ends[End].X, Ends[End].Y, Origin, Direction) || !RTSCamera->GetGroundPoint(Origin, Direction, *Out[End]))
		{
			return false;
		}
	}
	return true;
}

bool AHOLPlayerController::IsOrderWidthHeld() const
{
	return IsInputKeyDown(EKeys::LeftControl) || IsInputKeyDown(EKeys::RightControl);
}

void AHOLPlayerController::OrderLineAt(const FVector2D& Start, const FVector2D& End, const bool bWidth, const bool bQueue)
{
	if (IsSpectator())
	{
		return;
	}
	// Ctrl (or a script's): the front's width too; Shift (or a script's): after the current move (the user's 1st trial).
	const bool bWithWidth = bWidth || IsOrderWidthHeld();
	const bool bShift = bQueue || bSelectAddHeld;
	// The active subgroup's units (Tab), all of them for « Tous ».
	const TArray<uint32> Own = GetCommandUnits();
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	const AHOLBuilding* Site = !Own.IsEmpty() ? FindBuildingAt(Start) : nullptr;
	const bool bOnSite = Site && HOLPlayerState && Site->GetOwnerPlayer() == HOLPlayerState->GetPlayerIndex() && Site->NeedsBuilders();
	FVector Origin, Direction, GroundStart, GroundEnd;
	const FVector2D StartPixels = ToPixels(Start);
	const FVector2D EndPixels = ToPixels(End);
	if (Own.Num() < 2 || bOnSite || FindSourceAt(Start) != INDEX_NONE || !RTSCamera
		|| !DeprojectScreenPositionToWorld(StartPixels.X, StartPixels.Y, Origin, Direction) || !RTSCamera->GetGroundPoint(Origin, Direction, GroundStart)
		|| !DeprojectScreenPositionToWorld(EndPixels.X, EndPixels.Y, Origin, Direction) || !RTSCamera->GetGroundPoint(Origin, Direction, GroundEnd))
	{
		OrderAt(Start, bQueue);
		return;
	}
	// The arrow's base is where they go (the user's 2nd trial of J7a.4).
	const FVector Middle = GroundStart;
	UE_LOG(LogHOLMatch, Display, TEXT("Order: %d units in line from (%.0f, %.0f) to (%.0f, %.0f)%s%s"), Own.Num(), GroundStart.X, GroundStart.Y,
		GroundEnd.X, GroundEnd.Y, bWithWidth ? TEXT(", its width") : TEXT(""), bShift ? TEXT(", queued") : TEXT(""));
	if (Own.Num() <= UE::HeroesOfLiberty::Player::MaxOrderedUnits)
	{
		RequestMoveUnitsInLine(Own, GroundStart, GroundEnd, bWithWidth, bShift);
	}
	OnOrderGiven.Broadcast(Middle);
	UHOLCombatSoundSubsystem::RaiseOrder(GetWorld(), UHOLCombatSoundSubsystem::MoveKind, Own, Middle); // AR6-d
}

void AHOLPlayerController::HandleDeselect()
{
	// D356: the menu open, Escape closes it (its Back, which the menu input mode routes there first); else Escape leaves
	// placement mode first, the selection kept (D313), and closes the chosen age (the user's 1st trial of G.1: an age
	// chosen without a ghost is closed alone), then the attack-move mode (J7b.3); then it deselects; with nothing
	// selected, it opens the in-game menu.
	switch (UHOLGameMenuRulesBridge::NativeGetEscapeAction(bGameMenuOpen, IsPlacing() || ChosenAge != INDEX_NONE || FactionAimIndex >= 0, HasSelection()))
	{
	case EHOLEscapeAction::CloseMenu:
		return;
	case EHOLEscapeAction::CancelMode:
		if (IsPlacing())
		{
			SetChosenAge(HOLCommandGrid::GetChosenAgeAfter(ChosenAge, EHOLAgeEvent::Cancelled));
			EndPlacement();
		}
		else if (ChosenAge != INDEX_NONE)
		{
			SetChosenAge(HOLCommandGrid::GetChosenAgeAfter(ChosenAge, EHOLAgeEvent::Escape));
		}
		else
		{
			SetFactionAim(-1, 0.0);
		}
		return;
	case EHOLEscapeAction::Deselect:
		SetSelection(nullptr);
		return;
	case EHOLEscapeAction::OpenMenu:
		OnGameMenuRequested.Broadcast();
		return;
	}
}

bool AHOLPlayerController::HasSelection() const
{
	return Selection.IsValid() || !SelectedUnits.IsEmpty() || SelectedSource != INDEX_NONE || !SelectedBuildings.IsEmpty();
}

void AHOLPlayerController::HandleContinueKey()
{
	// Alt + Enter: the window's full screen (DefaultInput.ini), not a scenario's step.
	if (!IsInputKeyDown(EKeys::LeftAlt) && !IsInputKeyDown(EKeys::RightAlt))
	{
		HOLTestHooks::PressContinueKey();
	}
}

void AHOLPlayerController::HandleNextIdle()
{
	if (IsInputFrozen())
	{
		return;
	}
	SelectNextIdleWorker();
}

void AHOLPlayerController::HandleCategoryKey(const EHOLBuildingCategory Category)
{
	if (IsInputFrozen())
	{
		return;
	}
	SelectBuildingCategory(Category);
}

void AHOLPlayerController::HandleHeroKey()
{
	if (IsInputFrozen())
	{
		return;
	}
	SelectHero();
}

void AHOLPlayerController::HandleSubgroupKey()
{
	if (IsInputFrozen())
	{
		return;
	}
	CycleSubgroup();
}

void AHOLPlayerController::HandleGridKey(const FInputActionValue& Value, const int32 Cell)
{
	if (IsInputFrozen())
	{
		return;
	}
	// Ctrl + A (D30): the whole army; Ctrl with another key of the grid does nothing (no production by mistake).
	if (IsCtrlHeld())
	{
		if (Cell == 0)
		{
			SelectArmy();
		}
		return;
	}
	PressGridKey(Cell);
}

void AHOLPlayerController::HandleGroupKey(const FInputActionValue& Value, const int32 Group)
{
	if (IsInputFrozen())
	{
		return;
	}
	// The modifiers are read from the keys held: on AZERTY, Shift + the key gives the digit, the key's name stays the same.
	const bool bCtrl = IsCtrlHeld();
	const bool bShift = IsShiftHeld();
	if (bCtrl && bShift)
	{
		RemoveFromControlGroup(Group);
	}
	else if (bCtrl)
	{
		// Ctrl + digit alone does nothing (the user's trial of J7a.5: no assign, Shift + digit creates the group).
	}
	else if (bShift)
	{
		AddToControlGroup(Group);
	}
	else
	{
		SelectControlGroup(Group);
	}
}

bool AHOLPlayerController::IsCtrlHeld() const
{
	return IsInputKeyDown(EKeys::LeftControl) || IsInputKeyDown(EKeys::RightControl);
}

bool AHOLPlayerController::IsShiftHeld() const
{
	return IsInputKeyDown(EKeys::LeftShift) || IsInputKeyDown(EKeys::RightShift);
}

void AHOLPlayerController::GetOwnSelectionForGroup(TArray<uint32>& OutUnits, TArray<AHOLBuilding*>& OutBuildings) const
{
	OutUnits = GetOwnSelectedUnits();
	OutBuildings.Reset();
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	TArray<AHOLBuilding*> Buildings;
	GetSelectedBuildings(Buildings);
	for (AHOLBuilding* Building : Buildings)
	{
		if (HOLPlayerState && Building->GetOwnerPlayer() == HOLPlayerState->GetPlayerIndex())
		{
			OutBuildings.Add(Building);
		}
	}
}

bool AHOLPlayerController::GetControlGroup(const int32 Group, TArray<uint32>& OutUnits, TArray<AHOLBuilding*>& OutBuildings) const
{
	OutUnits.Reset();
	OutBuildings.Reset();
	if (Group < 0 || Group >= NumControlGroups)
	{
		return false;
	}
	const FControlGroup& Members = ControlGroups[Group];
	if (!Members.Units.IsEmpty())
	{
		// Dead units (or out of a client's view) are not known here any more: they drop out.
		TArray<FHOLUnitView> Views;
		HOLUnitView::Gather(*GetWorld(), Views);
		TSet<uint32> Known;
		for (const FHOLUnitView& View : Views)
		{
			Known.Add(View.UnitId);
		}
		for (const uint32 UnitId : Members.Units)
		{
			if (Known.Contains(UnitId))
			{
				OutUnits.Add(UnitId);
			}
		}
	}
	for (const TWeakObjectPtr<AHOLBuilding>& Building : Members.Buildings)
	{
		if (Building.IsValid())
		{
			OutBuildings.Add(Building.Get());
		}
	}
	return !OutUnits.IsEmpty() || !OutBuildings.IsEmpty();
}

void AHOLPlayerController::AddToControlGroup(const int32 Group)
{
	if (Group < 0 || Group >= NumControlGroups)
	{
		return;
	}
	TArray<uint32> Units;
	TArray<AHOLBuilding*> Buildings;
	GetOwnSelectionForGroup(Units, Buildings);
	if (Units.IsEmpty() && Buildings.IsEmpty())
	{
		return;
	}
	TArray<uint32> OldUnits;
	TArray<AHOLBuilding*> OldBuildings;
	const bool bCreated = !GetControlGroup(Group, OldUnits, OldBuildings);
	FControlGroup& Members = ControlGroups[Group];
	Members.Units.Reset();
	Members.Buildings.Reset();
	if (!Units.IsEmpty())
	{
		// Units into a group of buildings: it becomes a group of units (one kind at a time).
		Members.Units = MoveTemp(OldUnits);
		for (const uint32 UnitId : Units)
		{
			Members.Units.AddUnique(UnitId);
		}
		if (Members.Units.Num() > UE::HeroesOfLiberty::Player::MaxOrderedUnits)
		{
			Members.Units.SetNum(UE::HeroesOfLiberty::Player::MaxOrderedUnits);
		}
	}
	else
	{
		for (AHOLBuilding* Building : OldBuildings)
		{
			Members.Buildings.Add(Building);
		}
		for (AHOLBuilding* Building : Buildings)
		{
			Members.Buildings.AddUnique(Building);
		}
	}
	LastGroupPressed = INDEX_NONE;
	UE_LOG(LogHOLMatch, Display, TEXT("Group %d: %s, %d units, %d buildings"), Group, bCreated ? TEXT("created") : TEXT("added"), Members.Units.Num(), Members.Buildings.Num());
}

void AHOLPlayerController::RemoveFromControlGroup(const int32 Group)
{
	if (Group < 0 || Group >= NumControlGroups)
	{
		return;
	}
	TArray<uint32> Units;
	TArray<AHOLBuilding*> Buildings;
	GetOwnSelectionForGroup(Units, Buildings);
	FControlGroup& Members = ControlGroups[Group];
	Members.Units.RemoveAll([&Units](const uint32 UnitId) { return Units.Contains(UnitId); });
	Members.Buildings.RemoveAll([&Buildings](const TWeakObjectPtr<AHOLBuilding>& Building) { return !Building.IsValid() || Buildings.Contains(Building.Get()); });
	LastGroupPressed = INDEX_NONE;
	UE_LOG(LogHOLMatch, Display, TEXT("Group %d: removed, %d units, %d buildings"), Group, Members.Units.Num(), Members.Buildings.Num());
}

void AHOLPlayerController::SelectControlGroup(const int32 Group)
{
	TArray<uint32> Units;
	TArray<AHOLBuilding*> Buildings;
	if (!GetControlGroup(Group, Units, Buildings))
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Group %d: empty"), Group);
		LastGroupPressed = INDEX_NONE;
		return;
	}
	const double Now = GetWorld()->GetRealTimeSeconds();
	const bool bDouble = LastGroupPressed == Group && Now - LastGroupPressTime <= ControlGroupDoublePress;
	LastGroupPressed = bDouble ? INDEX_NONE : Group;
	LastGroupPressTime = Now;
	LastSelectedGroup = Group;
	LastGroupSelectTime = Now;

	FVector Centroid = FVector::ZeroVector;
	int32 Count = 0;
	if (!Units.IsEmpty())
	{
		TArray<FHOLUnitView> Views;
		HOLUnitView::Gather(*GetWorld(), Views);
		for (const FHOLUnitView& View : Views)
		{
			if (Units.Contains(View.UnitId))
			{
				Centroid += View.Location;
				++Count;
			}
		}
	}
	else
	{
		for (const AHOLBuilding* Building : Buildings)
		{
			Centroid += Building->GetActorLocation();
			++Count;
		}
	}
	Centroid /= FMath::Max(Count, 1);
	UE_LOG(LogHOLMatch, Display, TEXT("Group %d: selected, %d units, %d buildings%s"), Group, Units.Num(), Buildings.Num(),
		bDouble ? *FString::Printf(TEXT(", camera to (%.0f, %.0f)"), Centroid.X, Centroid.Y) : TEXT(""));
	if (!Units.IsEmpty())
	{
		SetUnitSelection(MoveTemp(Units));
	}
	else
	{
		SetBuildingSelection(MoveTemp(Buildings));
	}
	if (bDouble && RTSCamera && Count > 0)
	{
		RTSCamera->SetFocus(Centroid);
	}
}

void AHOLPlayerController::SelectArmy()
{
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	if (!HOLPlayerState)
	{
		return;
	}
	// L1: a worker is a unit that carries (the Peasant, the Zombie), not a type name.
	TArray<FHOLUnitView> Views;
	HOLUnitView::Gather(*GetWorld(), Views);
	TArray<uint32> UnitIds;
	for (const FHOLUnitView& View : Views)
	{
		if (View.OwnerPlayer == HOLPlayerState->GetPlayerIndex() && View.CarryCapacity == 0)
		{
			UnitIds.Add(View.UnitId);
		}
	}
	UnitIds.Sort();
	UE_LOG(LogHOLMatch, Display, TEXT("Select army: %d soldiers"), UnitIds.Num());
	if (!UnitIds.IsEmpty())
	{
		SetUnitSelection(MoveTemp(UnitIds));
	}
}

void AHOLPlayerController::SelectHero()
{
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	const UHOLUnitSubsystem* Units = GetWorld()->GetSubsystem<UHOLUnitSubsystem>();
	if (!HOLPlayerState || !Units)
	{
		return;
	}
	// The units known here, a dying one left out (J8a.4: a dead hero cannot be selected). One hero a player (J8a-Q2);
	// the oldest if a test made more.
	TArray<FHOLUnitView> Views;
	HOLUnitView::Gather(*GetWorld(), Views);
	const FHOLUnitView* Hero = nullptr;
	for (const FHOLUnitView& View : Views)
	{
		const FHOLUnitTypeRow* Row = View.OwnerPlayer == HOLPlayerState->GetPlayerIndex() ? Units->FindTypeRow(View.TypeName) : nullptr;
		if (Row && Row->HasArmorCategory(EHOLArmorCategory::Hero) && (!Hero || View.UnitId < Hero->UnitId))
		{
			Hero = &View;
		}
	}
	if (!Hero)
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Select hero: none"));
		return;
	}
	// Pressed again (he alone selected, whatever selected him): the camera on him, as a control group's double press.
	if (SelectedUnits.Num() == 1 && SelectedUnits[0] == Hero->UnitId)
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Select hero: camera on #%u at (%.0f, %.0f)"), Hero->UnitId, Hero->Location.X, Hero->Location.Y);
		if (RTSCamera)
		{
			RTSCamera->SetFocus(Hero->Location);
		}
		return;
	}
	UE_LOG(LogHOLMatch, Display, TEXT("Select hero: selected #%u at (%.0f, %.0f)"), Hero->UnitId, Hero->Location.X, Hero->Location.Y);
	SetUnitSelection({ Hero->UnitId });
}

void AHOLPlayerController::UpdateDrag()
{
	// The ground point grabbed stays under the cursor: the focus moves by what separates them.
	FVector Origin, Direction, Under;
	if (DeprojectMousePositionToWorld(Origin, Direction) && RTSCamera->GetGroundPoint(Origin, Direction, Under))
	{
		RTSCamera->SetFocus(RTSCamera->GetFocus() + FVector(DragAnchor.X - Under.X, DragAnchor.Y - Under.Y, 0.0));
	}
}

void AHOLPlayerController::RequestPause()
{
	UE_LOG(LogHOLMatch, Display, TEXT("Pause: pause asked by this player"));
	if (!HOLRpcScriptRoute_Haldir1117n::Call(this, nullptr, TEXT("ServerRequestPause"), false, 0))
	{
		HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("RequestPause"));
	}
}

void AHOLPlayerController::RequestResume()
{
	UE_LOG(LogHOLMatch, Display, TEXT("Pause: resume asked by this player"));
	if (!HOLRpcScriptRoute_Haldir1117n::Call(this, nullptr, TEXT("ServerRequestResume"), false, 0))
	{
		HOLRpcScriptRoute_Haldir1117n::LogNotSent(TEXT("RequestResume"));
	}
}

bool AHOLPlayerController::IsInputFrozen() const
{
	const AHOLGameState* HOLGameState = GetWorld() ? GetWorld()->GetGameState<AHOLGameState>() : nullptr;
	return HOLGameState && HOLGameState->IsMatchPaused();
}

void AHOLPlayerController::ServerRequestMatchStats_Implementation(const int32 FromSample, const int32 FromEvent)
{
	const AHOLPlayerState* HOLPlayerState = GetHOLPlayerState();
	const AHOLGameState* HOLGameState = GetWorld()->GetGameState<AHOLGameState>();
	const UHOLMatchStatsSubsystem* MatchStats = GetWorld()->GetSubsystem<UHOLMatchStatsSubsystem>();
	const bool bOnlyASpectator = HOLPlayerState && HOLPlayerState->IsOnlyASpectator();
	const bool bMatchOver = HOLGameState && HOLGameState->IsMatchOver();
	const FString Name = HOLPlayerState ? HOLPlayerState->GetPlayerName() : FString(TEXT("?"));
	if (!MatchStats || !HOLMatchStats::CanReceiveStats(bOnlyASpectator, bMatchOver))
	{
		UE_LOG(LogHOLMatch, Display, TEXT("Stats: refused to %s (a player during the match, M6-Q11)"), *Name);
		ClientMatchStatsRefused();
		return;
	}
	const FHOLMatchStatsChunk Chunk = HOLMatchStats::MakeChunk(MatchStats->GetStats(), FMath::Max(FromSample, 0), FMath::Max(FromEvent, 0),
		MatchStatsChunkSamples);
	UE_LOG(LogHOLMatch, Display, TEXT("Stats: sent to %s (%s, match %s) from sample %d event %d, %s"), *Name,
		bOnlyASpectator ? TEXT("spectator") : TEXT("player"), bMatchOver ? TEXT("over") : TEXT("on"), Chunk.FromSample, Chunk.FromEvent,
		Chunk.bComplete ? TEXT("complete") : TEXT("more to come"));
	if (Chunk.bComplete)
	{
		// The tables the client's copy now holds (its sample count whole), for the tests to compare with its hol.Stats.Dump.
		for (const FHOLPlayerMatchStats& PlayerStats : MatchStats->GetStats().Players)
		{
			if (PlayerStats.PlayerIndex != INDEX_NONE)
			{
				UE_LOG(LogHOLMatch, Display, TEXT("Stats: sent table %s"), *HOLMatchStats::DescribePlayer(PlayerStats));
			}
		}
	}
	ClientReceiveMatchStats(Chunk);
}

void AHOLPlayerController::ClientReceiveMatchStats_Implementation(const FHOLMatchStatsChunk& Chunk)
{
	if (UHOLMatchStatsSubsystem* MatchStats = GetWorld()->GetSubsystem<UHOLMatchStatsSubsystem>())
	{
		MatchStats->ReceiveChunk(Chunk);
	}
}

void AHOLPlayerController::ClientReceiveFogMemory_Implementation(const TArray<uint32>& ExploredRuns, const TArray<FHOLFogGhostNet>& BuildingGhosts)
{
	if (UHOLVisionSubsystem* Vision = GetWorld() ? GetWorld()->GetSubsystem<UHOLVisionSubsystem>() : nullptr)
	{
		Vision->ReceiveMemory(ExploredRuns, BuildingGhosts);
	}
}

void AHOLPlayerController::ClientMatchStatsRefused_Implementation()
{
	UE_LOG(LogHOLMatch, Display, TEXT("Stats: the server refused the statistics (a player during the match, M6-Q11)"));
	if (UHOLMatchStatsSubsystem* MatchStats = GetWorld()->GetSubsystem<UHOLMatchStatsSubsystem>())
	{
		MatchStats->ReceiveRefusal();
	}
}
