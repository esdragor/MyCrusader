// Copyright Epic Games, Inc. All Rights Reserved.

#include "Technologies/HOLTechnologyRules.h"

#include "Simulation/HOLUnitTypes.h"

bool FHOLTechnologyState::Add(const FName Technology, const FVector2D& Place)
{
	if (Technology.IsNone() || Done.Contains(Technology))
	{
		return false;
	}
	Done.Add(Technology);
	if (!Place.IsZero())
	{
		LastResearchPlace = Place;
	}
	return true;
}

HOLTechnology::EBlock HOLTechnology::Check(const FHOLTechnologyRow& Row, const FFacts& Facts)
{
	// T-Q11 = B (D601): no code applies its effect yet, whatever the rest says.
	if (!Row.Implemented)
	{
		return EBlock::NotImplemented;
	}
	if (Facts.bResearched)
	{
		return EBlock::AlreadyResearched;
	}
	if (Facts.bQueued)
	{
		return EBlock::AlreadyQueued;
	}
	if (Facts.HeroTier < Row.MinTier)
	{
		return EBlock::TierTooLow;
	}
	if (Facts.HeroLevel < Row.MinHeroLevel)
	{
		return EBlock::HeroLevelTooLow;
	}
	if (!Facts.bRequiresDone)
	{
		return EBlock::RequiresMissing;
	}
	if (!Facts.bBuildingFinished)
	{
		return EBlock::NoBuilding;
	}
	if (!Facts.bCanPay)
	{
		return EBlock::CannotPay;
	}
	return EBlock::None;
}

const TCHAR* HOLTechnology::DescribeBlock(const EBlock Block)
{
	switch (Block)
	{
	case EBlock::NotImplemented: return TEXT("soon");
	case EBlock::AlreadyResearched: return TEXT("already researched");
	case EBlock::AlreadyQueued: return TEXT("already queued");
	case EBlock::TierTooLow: return TEXT("tier too low");
	case EBlock::HeroLevelTooLow: return TEXT("hero level too low");
	case EBlock::RequiresMissing: return TEXT("requires missing");
	case EBlock::NoBuilding: return TEXT("no building");
	case EBlock::CannotPay: return TEXT("cannot pay");
	default: return TEXT("none");
	}
}

bool HOLTechnology::IsPlayable(const FHOLTechnologyRow& Row, TFunctionRef<bool(FName)> BuildingTypeExists)
{
	return Row.Implemented && BuildingTypeExists(Row.Building);
}

FHOLProductionCost HOLTechnology::MakeCost(const FHOLTechnologyRow& Row, const float StepSeconds)
{
	FHOLProductionCost Cost;
	Cost.Resources = Row.Cost;
	Cost.BuildSteps = FMath::Max(1, FMath::RoundToInt(Row.ResearchTime / FMath::Max(StepSeconds, UE_KINDA_SMALL_NUMBER)));
	Cost.Population = 0;
	return Cost;
}

bool HOLTechnology::IsQueued(const TArray<FHOLProductionItem>& Queue, const FName Technology)
{
	return Queue.ContainsByPredicate([Technology](const FHOLProductionItem& Item) { return Item.TypeName == Technology; });
}

int32 HOLTechnology::GetBonusPercent(const TArray<FName>& Done, const FName Stat, TFunctionRef<const FHOLTechnologyRow*(FName)> Find)
{
	int32 Total = 0;
	for (const FName Name : Done)
	{
		const FHOLTechnologyRow* Row = Find(Name);
		if (!Row || !Row->Stats.Contains(Stat))
		{
			continue;
		}
		// The row's percent is its line's total: only what it adds to the technology it follows counts.
		int32 Gain = Row->Percent;
		if (!Row->Requires.IsNone() && Done.Contains(Row->Requires))
		{
			if (const FHOLTechnologyRow* Before = Find(Row->Requires))
			{
				Gain -= Before->Percent;
			}
		}
		Total += Gain;
	}
	return Total;
}

int32 HOLTechnology::ScaleByPercent(const int32 Base, const int32 Percent)
{
	return Base + FMath::RoundToInt(static_cast<double>(Base) * FMath::Max(Percent, 0) / 100.0);
}

FName HOLTechnology::GetGatherStat(const EHOLResource Resource)
{
	switch (Resource)
	{
	case EHOLResource::Food: return TEXT("GatherFood");
	case EHOLResource::Wood: return TEXT("GatherWood");
	case EHOLResource::Stone: return TEXT("GatherStone");
	default: return TEXT("GatherGold");
	}
}
FName HOLTechnology::GetCostDiscountStat(const FName UnitType)
{
	static const FName Monk(TEXT("Monk"));
	static const FName LuminousMonk(TEXT("LuminousMonk"));
	static const FName MonkCostDiscount(TEXT("MonkCostDiscount"));
	return (UnitType == Monk || UnitType == LuminousMonk) ? MonkCostDiscount : NAME_None;
}

FHOLResources HOLTechnology::GetDiscountedCost(const FHOLResources& Cost, const int32 Percent)
{
	const int32 Kept = 100 - FMath::Clamp(Percent, 0, 90);
	const auto Scale = [Kept](const int32 Amount) { return FMath::RoundToInt(static_cast<float>(Amount * Kept) / 100.f); };
	return FHOLResources(Scale(Cost.Food), Scale(Cost.Wood), Scale(Cost.Stone), Scale(Cost.Gold));
}

// ForgeArmorCategories (Q-forge-armure, option B answered by the user 2026-11-09, one place to change): the armour categories each Forge armour covers.
// Maille: every infantry on foot: light, heavy, gunpowder and the Ranged shooters (Spearman, Man-at-arms, Monk, Musketeer, Archer, Crossbowman); not the Peasant.
// Barde: the cavalry, light and heavy. A hero (even with another category) and the siege are never covered.
static constexpr EHOLArmorCategory ForgeInfantryArmorCategories[] = { EHOLArmorCategory::LightInfantry, EHOLArmorCategory::HeavyInfantry, EHOLArmorCategory::GunpowderInfantry, EHOLArmorCategory::Ranged };
static constexpr EHOLArmorCategory ForgeCavalryArmorCategories[] = { EHOLArmorCategory::Cavalry };

FName HOLTechnology::GetArmorStat(const int32 ArmorCategoryMask)
{
	if ((ArmorCategoryMask & (HOLArmorCategoryBit(EHOLArmorCategory::Hero) | HOLArmorCategoryBit(EHOLArmorCategory::King) | HOLArmorCategoryBit(EHOLArmorCategory::Siege))) != 0)
	{
		return NAME_None;
	}
	for (const EHOLArmorCategory Category : ForgeInfantryArmorCategories)
	{
		if ((ArmorCategoryMask & HOLArmorCategoryBit(Category)) != 0)
		{
			return InfantryArmorStat;
		}
	}
	for (const EHOLArmorCategory Category : ForgeCavalryArmorCategories)
	{
		if ((ArmorCategoryMask & HOLArmorCategoryBit(Category)) != 0)
		{
			return CavalryArmorStat;
		}
	}
	return NAME_None;
}

bool HOLTechnology::ArmorCoversAttack(const EHOLAttackType AttackType)
{
	return AttackType == EHOLAttackType::Melee || AttackType == EHOLAttackType::Ranged;
}

// CELEBORN-2015 (prio:336): the Legions' Skeletons, the units the Carved Bones armour (the "squelette" units of HOLFactionRules.cpp; the Damned Warrior, the Zombie and
// the bone engines are not). The ONE list to change.
static const TCHAR* const SkeletonTypes[] = { TEXT("Spearman"), TEXT("Archer"), TEXT("Crossbowman"), TEXT("LightCavalry") };

bool HOLTechnology::IsSkeletonType(const FName TypeName)
{	for (const TCHAR* Skeleton : SkeletonTypes)
	{
		if (TypeName == FName(Skeleton))
		{
			return true;
		}
	}
	return false;
}

// HALDIR-2350 (prio:131, D316, D393): the Tempered Halberds are the Halberdier's against HeavyInfantry; the Blessing of Arms is the Virtuous Knight's and the Halberdier's against
// Profane (the undead and the summoned: the category the Zombie, the Skeletons... carry, never the hero). A victim of both (the heavy Damned Warrior) takes both. The ONE place of the pairs.
int32 HOLTechnology::GetVersusAttackPercent(const FName AttackerType, const int32 VictimArmorMask, const int32 HalberdsPercent, const int32 BlessingPercent)
{
	const bool bHalberdier = AttackerType == FName(TEXT("Halberdier"));
	const bool bKnight = AttackerType == FName(TEXT("VirtuousKnight"));
	int32 Percent = 0;
	if (bHalberdier && (VictimArmorMask & HOLArmorCategoryBit(EHOLArmorCategory::HeavyInfantry)) != 0)
	{
		Percent += FMath::Max(HalberdsPercent, 0);
	}
	if ((bHalberdier || bKnight) && (VictimArmorMask & HOLArmorCategoryBit(EHOLArmorCategory::Profane)) != 0)
	{
		Percent += FMath::Max(BlessingPercent, 0);
	}
	return Percent;
}

// CELEBORN-2015b (prio:336, Q-celeborn-2015-poison option A): the Poisoned Blades are the Damned Warrior's; one blow lays PercentOfBlow % of itself, over PoisonTicks ticks.
bool HOLTechnology::IsPoisonerType(const FName TypeName)
{
	return TypeName == FName(TEXT("DamnedWarrior"));
}

float HOLTechnology::GetPoisonDamagePerTick(const int32 Mode, const int32 PercentOfBlow, const float Blow)
{
	if (Mode != 1 || PercentOfBlow <= 0 || Blow <= 0.f)
	{
		return 0.f;
	}
	return Blow * static_cast<float>(PercentOfBlow) / 100.f / static_cast<float>(PoisonTicks);
}

int32 HOLTechnology::GetArmorPercentFor(const FName TypeName, const int32 ArmorCategoryMask, const int32 InfantryPercent, const int32 CavalryPercent, const int32 SkeletonPercent)
{
	const FName Stat = GetArmorStat(ArmorCategoryMask);
	int32 Percent = 0;
	if (Stat == InfantryArmorStat)
	{
		Percent = InfantryPercent;
	}
	else if (Stat == CavalryArmorStat)
	{
		Percent = CavalryPercent;
	}
	return IsSkeletonType(TypeName) ? Percent + FMath::Max(SkeletonPercent, 0) : Percent;
}

FName HOLTechnology::GetAttackStat(const EHOLAttackType AttackType)
{
	switch (AttackType)
	{
	case EHOLAttackType::Melee: return MeleeAttackStat;
	case EHOLAttackType::Ranged: return RangedAttackStat;
	default: return NAME_None;
	}
}