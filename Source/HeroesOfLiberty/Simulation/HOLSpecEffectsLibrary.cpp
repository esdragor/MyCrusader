// Copyright Epic Games, Inc. All Rights Reserved.

#include "Simulation/HOLSpecEffectsLibrary.h"

#include "HAL/IConsoleManager.h"

namespace
{
	// Default 0: the lanes' effects are off until Q-voies-effets-valeurs-1415 has an answer (one line to change).
	TAutoConsoleVariable<int32> CVarSpecEffectsEnabled(
		TEXT("hol.Spec.Effects.Enabled"), 0,
		TEXT("1 = the combat asks the lanes' damage rule (Iron / Faith / Stone, HOLSpecEffects.as) for every blow; 0 = it never does (default)."),
		ECVF_Default);

	FHOLSpecDamageRule ScriptRule;
	TFunction<int32(const FHOLSpecDamageInputs&)> NativeRule;
}

void UHOLSpecEffectsLibrary::BindDamageRule(const FHOLSpecDamageRule& Rule)
{
	ScriptRule = Rule;
	NativeRule = nullptr;
}

void UHOLSpecEffectsLibrary::BindDamageRuleByName(UObject* Owner, FName FunctionName)
{
	// The script cannot build a const& delegate itself (FHOLSpecDamageRule takes const FHOLSpecDamageInputs&): it hands over the owner and the name of
	// its UFUNCTION int32 Rule(const FHOLSpecDamageInputs&) and the delegate is made here. An invalid owner or an unknown name leaves nothing bound.
	if (!IsValid(Owner) || FunctionName.IsNone() || !Owner->FindFunction(FunctionName))
	{
		UE_LOG(LogTemp, Warning, TEXT("BindDamageRuleByName: owner %s has no function %s, no rule bound"), *GetNameSafe(Owner), *FunctionName.ToString());
		UnbindDamageRule();
		return;
	}
	FHOLSpecDamageRule Rule;
	Rule.BindUFunction(Owner, FunctionName);
	ScriptRule = Rule;
	NativeRule = nullptr;
}

void UHOLSpecEffectsLibrary::UnbindDamageRule()
{
	ScriptRule.Unbind();
	NativeRule = nullptr;
}

void UHOLSpecEffectsLibrary::SetNativeDamageRule(TFunction<int32(const FHOLSpecDamageInputs&)> Rule)
{
	ScriptRule.Unbind();
	NativeRule = MoveTemp(Rule);
}

void UHOLSpecEffectsLibrary::ClearDamageRule()
{
	UnbindDamageRule();
}

bool UHOLSpecEffectsLibrary::IsActive()
{
	return CVarSpecEffectsEnabled.GetValueOnGameThread() != 0 && (ScriptRule.IsBound() || static_cast<bool>(NativeRule));
}

int32 UHOLSpecEffectsLibrary::ApplyDamageRule(const FHOLSpecDamageInputs& Inputs)
{
	if (!IsActive())
	{
		return Inputs.Base;
	}
	return NativeRule ? NativeRule(Inputs) : ScriptRule.Execute(Inputs);
}
