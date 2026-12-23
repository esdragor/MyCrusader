#include "HUD/HOLHeroLevelAlert.h"

#include "HUD/HOLGameNames.h"
#include "Match/HOLFactionRules.h"

FText HOLHeroLevelAlert::GetHeroName(const FName FactionKey)
{
	// The faction's own `Hero` row, else the Dawn's (FindRoleType); a table without one: the base hero type.
	FName HeroType = HOLFactionRules::GetTable().FindRoleType(FactionKey, HOLFactionRules::Roles::Hero);
	if (HeroType.IsNone())
	{
		HeroType = HOLFactionRules::Roles::Hero;
	}
	return HOLGameNames::GetUnitName(HeroType, nullptr, FactionKey);
}

TArray<FHOLForumMessage> HOLHeroLevelAlert::GetMessages(const FName FactionKey, const int32 OldLevel, const int32 NewLevel)
{
	return HOLForumMessages::GetHeroLevelMessages(OldLevel, NewLevel, GetHeroName(FactionKey));
}
