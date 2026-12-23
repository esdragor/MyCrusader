#pragma once

#include "CoreMinimal.h"
#include "Match/HOLForumMessages.h"

/**
 * CELEBORN-1925 (L11): the forum's level-up alerts of the viewer's hero, named for his faction. The hero's name comes from the
 * faction table (the `Hero` role of Factions.csv: the Dawn's Paladin-Commander, the Legions' Damned Lord) and the UI's names
 * (HOLGameNames); the core's HOLForumMessages::GetHeroLevelMessages only formats the line it is given a name for.
 */
namespace HOLHeroLevelAlert
{
	/** The name of the faction's hero as the player reads it (no faction, or a faction without a `Hero` row: the Dawn's). */
	HEROESOFLIBERTYUI_API FText GetHeroName(FName FactionKey);

	/** The alerts of a hero of the faction going up from OldLevel to NewLevel (HOLForumMessages::GetHeroLevelMessages, named by GetHeroName). */
	HEROESOFLIBERTYUI_API TArray<FHOLForumMessage> GetMessages(FName FactionKey, int32 OldLevel, int32 NewLevel);
}
