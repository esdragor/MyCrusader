// Copyright Epic Games, Inc. All Rights Reserved.

#include "Simulation/HOLHeroAbilityRules.h"

#include "HAL/IConsoleManager.h"

namespace
{
	// CELEBORN-0830 (Q-dernier-rempart-niveau, default C): the hero's level Dernier Rempart opens at (the sheet: 10). One line to change for the answer B (6); the test opens it at the hero's top level.
	TAutoConsoleVariable<int32> CVarLastBulwarkUnlockLevel(TEXT("hol.Hero.LastBulwarkUnlockLevel"), 10,
		TEXT("The hero level Dernier Rempart opens at (default 10 = the sheet; the hero's top level, HOLHeroXP::MaxLevel, is 10 since CELEBORN-1925)."), ECVF_Default);

	// The values of Dernier Rempart live in the script (cvars hol.Paladin.LastBulwark*, Script/Factions/HOLLastBulwark.as): read here, never copied (D836). Default: the cvar's own default.
	int32 ReadScriptValue(const TCHAR* Name, const int32 Default)
	{
		const IConsoleVariable* Variable = IConsoleManager::Get().FindConsoleVariable(Name);
		return Variable ? FMath::Max(0, Variable->GetInt()) : Default;
	}
}

int32 HOLHeroAbility::GetUnlockLevel(const EHOLHeroAbility Ability)
{
	return Ability == EHOLHeroAbility::LastBulwark ? FMath::Max(1, CVarLastBulwarkUnlockLevel.GetValueOnAnyThread()) : Ability == EHOLHeroAbility::Banner ? 4 : 1;
}

bool HOLHeroAbility::IsUnlocked(const EHOLHeroAbility Ability, const int32 Level)
{
	return Level >= GetUnlockLevel(Ability);
}

int32 HOLHeroAbility::GetCooldownMs(const EHOLHeroAbility Ability)
{
	switch (Ability)
	{
	case EHOLHeroAbility::Aura: return 0;
	case EHOLHeroAbility::CloseRanks: return 60000;
	case EHOLHeroAbility::Banner: return 120000;
	case EHOLHeroAbility::LastBulwark: return ReadScriptValue(TEXT("hol.Paladin.LastBulwarkCooldownSeconds"), 120) * 1000;
	}
	return 0;
}

int32 HOLHeroAbility::GetLastBulwarkRadiusCm()
{
	return ReadScriptValue(TEXT("hol.Paladin.LastBulwarkRadiusCm"), 2000);
}

int32 HOLHeroAbility::GetLastBulwarkDurationMs()
{
	return ReadScriptValue(TEXT("hol.Paladin.LastBulwarkDurationSeconds"), 10) * 1000;
}

int32 HOLHeroAbility::GetLastBulwarkHealPercent()
{
	return FMath::Min(100, ReadScriptValue(TEXT("hol.Paladin.LastBulwarkHealPercent"), 50));
}

bool HOLHeroAbility::CanCast(const EHOLHeroAbility Ability, const int32 Level, const bool bHeroAlive, const int32 CooldownMs)
{
	return Ability != EHOLHeroAbility::Aura && bHeroAlive && IsUnlocked(Ability, Level) && CooldownMs <= 0;
}

bool HOLHeroAbility::CanPlantBanner(const float Distance)
{
	return Distance <= BannerPlantRange;
}

bool HOLHeroAbility::IsWithinAura(const float Distance)
{
	return Distance <= AuraRadius;
}

void HOLHeroAbility::Tick(int32& RemainingMs, const int32 StepMs)
{
	RemainingMs = FMath::Max(RemainingMs - StepMs, 0);
}

int32 HOLHeroAbility::GetDamageTakenPercent(const bool bInAura, const bool bCloseRanks)
{
	const int32 Reduction = (bInAura ? AuraReductionPercent : 0) + (bCloseRanks ? CloseRanksReductionPercent : 0);
	return 100 - FMath::Min(Reduction, MoraleReductionCapPercent);
}

int32 HOLHeroAbility::GetHealRatePercent(const bool bInAura, const bool bTalent)
{
	return bInAura && bTalent ? HealersHandsHealPercent : 100;
}

int32 HOLHeroAbility::GetCloseRanksSpeedPercent(const bool bUnderCry, const bool bDawnStep, const int32 BasePercent)
{
	if (!bUnderCry)
	{
		return 100;
	}
	const int32 Base = FMath::Clamp(BasePercent, 0, 100);
	return bDawnStep ? FMath::Max(Base, DawnStepSpeedPercent) : Base;
}

float HOLHeroAbility::GetReducedDamage(const float Damage, const int32 DamageTakenPercent)
{
	return Damage * static_cast<float>(DamageTakenPercent) / 100.f;
}
