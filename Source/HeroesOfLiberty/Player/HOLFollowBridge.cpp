// Copyright Epic Games, Inc. All Rights Reserved.

#include "Player/HOLFollowBridge.h"

#include "Player/HOLPlayerController.h"
#include "UObject/UObjectIterator.h"

int32 UHOLFollowBridge::ScriptClassSearchCount = 0;

namespace
{
	TWeakObjectPtr<UClass> CachedScriptClass;
	bool bScriptClassHiddenForTest = false;
	double NextSearchSeconds = 0.0;
	constexpr double NoClassRetrySeconds = 1.0;

	/** The newest concrete script class deriving from the bridge, nullptr without one. */
	UClass* FindScriptClass()
	{
		if (bScriptClassHiddenForTest)
		{
			CachedScriptClass = nullptr;
		}
		TWeakObjectPtr<UClass>& Cached = CachedScriptClass;
		if (!Cached.IsValid() || Cached->HasAnyClassFlags(CLASS_NewerVersionExists))
		{
			// GLORFINDEL-1241: an empty answer is kept for a second (the Tick asks every frame): a script class that loads later is found within that second.
			const double Now = FPlatformTime::Seconds();
			if (Now < NextSearchSeconds)
			{
				return nullptr;
			}
			NextSearchSeconds = Now + NoClassRetrySeconds;
			Cached = nullptr;
			++UHOLFollowBridge::ScriptClassSearchCount;
			// The hot reload of Angelscript keeps the older classes, flagged CLASS_NewerVersionExists.
			for (TObjectIterator<UClass> It; It; ++It)
			{
				if (!bScriptClassHiddenForTest && It->IsChildOf(UHOLFollowBridge::StaticClass()) && !It->HasAnyClassFlags(CLASS_Abstract | CLASS_NewerVersionExists | CLASS_Deprecated))
				{
					Cached = *It;
					break;
				}
			}
		}
		return Cached.Get();
	}
}

void UHOLFollowBridge::SetScriptClassHiddenForTest(const bool bHidden)
{
	bScriptClassHiddenForTest = bHidden;
	CachedScriptClass = nullptr;
	NextSearchSeconds = 0.0;
}

UHOLFollowBridge* UHOLFollowBridge::GetFor(AHOLPlayerController* Controller)
{
	if (!Controller)
	{
		return nullptr;
	}
	UClass* ScriptClass = FindScriptClass();
	if (!ScriptClass)
	{
		return nullptr;
	}
	// One instance per controller, created on the first call; a bridge of an older class (hot reload) is replaced.
	if (!Controller->FollowBridge || Controller->FollowBridge->GetClass() != ScriptClass)
	{
		Controller->FollowBridge = NewObject<UHOLFollowBridge>(Controller, ScriptClass);
	}
	return Controller->FollowBridge;
}

bool UHOLFollowBridge::NativeRightClickOnUnit(AHOLPlayerController* Controller, const TArray<int32>& Selected, const int32 TargetId, const bool bTargetIsAlly)
{
	UHOLFollowBridge* Bridge = GetFor(Controller);
	return Bridge && Bridge->BP_RightClickOnUnit(Controller, Selected, TargetId, bTargetIsAlly);
}

void UHOLFollowBridge::NativeStep(AHOLPlayerController* Controller, const int32 PlayerIndex)
{
	if (UHOLFollowBridge* Bridge = GetFor(Controller))
	{
		Bridge->BP_Step(Controller, PlayerIndex);
	}
}

void UHOLFollowBridge::NativeManualOrder(AHOLPlayerController* Controller, const TConstArrayView<uint32> UnitIds)
{
	if (UnitIds.IsEmpty())
	{
		return;
	}
	if (UHOLFollowBridge* Bridge = GetFor(Controller))
	{
		TArray<int32> Ids;
		for (const uint32 UnitId : UnitIds)
		{
			Ids.Add(static_cast<int32>(UnitId));
		}
		Bridge->BP_ManualOrder(Ids);
	}
}
