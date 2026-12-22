// Copyright Epic Games, Inc. All Rights Reserved.

#include "Siege/HOLSiegeRules.h"

namespace HOLSiege
{
	int32 GetTier(const EEngine Engine)
	{
		switch (Engine)
		{
		case EEngine::Ram: return 1;
		case EEngine::Mangonel: return 2;
		case EEngine::Trebuchet: return 3;
		case EEngine::Cannon: return 3;
		}
		return 3;
	}

	bool InPrototype(const EEngine Engine)
	{
		// D1068: the four engines of GDD 6.1 are in play (the Trebuchet and the Cannon open at palier 3, D180).
		return Engine == EEngine::Ram || Engine == EEngine::Mangonel || Engine == EEngine::Trebuchet || Engine == EEngine::Cannon;
	}

	EBlock Check(const EEngine Engine, const int32 HeroTier, const bool bWorkshopFinished, const bool bCanPay)
	{
		if (!InPrototype(Engine))
		{
			return EBlock::NotInPrototype;
		}
		if (HeroTier < GetTier(Engine))
		{
			return EBlock::TierTooLow;
		}
		if (!bWorkshopFinished)
		{
			return EBlock::NoWorkshop;
		}
		if (!bCanPay)
		{
			return EBlock::CannotPay;
		}
		return EBlock::None;
	}

	bool FindEngine(const FName TypeName, EEngine& OutEngine)
	{
		static const FName Ram(TEXT("Ram"));
		static const FName Mangonel(TEXT("Mangonel"));
		static const FName Trebuchet(TEXT("Trebuchet"));
		static const FName Cannon(TEXT("Cannon"));
		if (TypeName == Ram) { OutEngine = EEngine::Ram; return true; }
		if (TypeName == Mangonel) { OutEngine = EEngine::Mangonel; return true; }
		if (TypeName == Trebuchet) { OutEngine = EEngine::Trebuchet; return true; }
		if (TypeName == Cannon) { OutEngine = EEngine::Cannon; return true; }
		return false;
	}

	FName GetHealthStat(const FName TypeName, const bool bCoreUnit)
	{
		// The names of the technology table's statistics (Tools/Data/Technologies.csv: ReinforcedRam, Masonry, Fortifications, Veterans).
		static const FName Ram(TEXT("Ram"));
		static const FName RamHealth(TEXT("RamHealth"));
		static const FName CoreUnitHealth(TEXT("CoreUnitHealth"));
		static const FName WallTowerHealth(TEXT("WallTowerHealth"));
		// CELEBORN-2015 (prio:336): the Legions' Zombie (a worker, so never a unit of the base) reads ZombieHealth (Putrid Flesh).
		static const FName Zombie(TEXT("Zombie"));
		static const FName ZombieHealth(TEXT("ZombieHealth"));
		static const FName WallsAndTowers[] = {
			FName(TEXT("Palisade")), FName(TEXT("PalisadeGate")), FName(TEXT("StoneWall")), FName(TEXT("StoneGate")),
			FName(TEXT("TowerWood")), FName(TEXT("StoneTower")), FName(TEXT("ReinforcedTower")) };
		if (TypeName == Ram)
		{
			return RamHealth;
		}
		if (TypeName == Zombie)
		{
			return ZombieHealth;
		}
		for (const FName& Building : WallsAndTowers)
		{
			if (TypeName == Building)
			{
				return WallTowerHealth;
			}
		}
		return bCoreUnit ? CoreUnitHealth : FName(NAME_None);
	}

	bool IsCoreUnit(const FName TypeName, const bool bHeroOrKing, const bool bWorker)
	{
		EEngine Engine = EEngine::Ram;
		return !TypeName.IsNone() && !bHeroOrKing && !bWorker && !FindEngine(TypeName, Engine);
	}

	int32 GetBuildingMaxHealth(const int32 BaseHealth, const int32 HealthPercent)
	{
		return FMath::RoundToInt(static_cast<float>(BaseHealth) * (1.f + 0.01f * static_cast<float>(FMath::Max(HealthPercent, 0))));
	}

	FName GetDamageStat(const FName TypeName)
	{
		static const FName Mangonel(TEXT("Mangonel"));
		static const FName MangonelDamage(TEXT("MangonelDamage"));
		return TypeName == Mangonel ? MangonelDamage : FName(NAME_None);
	}

	const TCHAR* DescribeBlock(const EBlock Block)
	{
		switch (Block)
		{
		case EBlock::NotInPrototype: return TEXT("not in the prototype");
		case EBlock::TierTooLow: return TEXT("tier too low");
		case EBlock::NoWorkshop: return TEXT("no workshop");
		case EBlock::CannotPay: return TEXT("cannot pay");
		default: return TEXT("none");
		}
	}
}
