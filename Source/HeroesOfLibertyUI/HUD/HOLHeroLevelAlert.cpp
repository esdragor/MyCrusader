#include "HUD/HOLHeroLevelAlert.h"

#include "HUD/HOLGameNames.h"
#include "Match/HOLFactionRules.h"

FText HOLHeroLevelAlert::GetHeroName(const FName FactionKey)
{
	// Stub of the red commit: the name ignores the faction (always the Dawn's hero).
	return HOLGameNames::GetUnitName(HOLFactionRules::Roles::Hero, nullptr, FactionKey);
}

TArray<FHOLForumMessage> HOLHeroLevelAlert::GetMessages(const FName FactionKey, const int32 OldLevel, const int32 NewLevel)
{
	return HOLForumMessages::GetHeroLevelMessages(OldLevel, NewLevel, GetHeroName(FactionKey));
}
