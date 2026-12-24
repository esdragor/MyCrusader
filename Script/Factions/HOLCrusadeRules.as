// Templar crusade size, pure rule (GDD § 13.7, D139 / D140 / D189). No world access, tested in HOLCrusadeRules_Test.as.
// A crusade has its OWN population, independent of the player's: at most ~10 crusaders per commandery (D139, indicative), and the
// pilgrim base of tier 0 counts as one commandery. A base contingent arrives BELOW that maximum (6 of 10, D140, indicative); citadels,
// the Preacher and glory fill it up to the maximum; beyond it the surplus becomes veterancy (D140). At tier 3 the Maltese contingent
// (+3 cannons, +5 arquebusiers) comes on top, outside the envelope (D189; "maximum ~48").
// The numbers are indicative ("to be tuned in test"): they are constants here, one line each. How many troops a citadel, the Preacher
// or a glory rank add is NOT chosen here: the caller passes the total bonus.

struct FHOLCrusadeSize
{
	int Commanderies = 0;
	int Envelope = 0;
	int Troops = 0;
	int Veterans = 0;
	int MalteseCannons = 0;
	int MalteseArquebusiers = 0;
	int Total = 0;
}

namespace HOLCrusadeRules
{
	const int PerCommanderyMax = 10;
	const int BasePerCommandery = 6;
	const int MalteseTier = 3;
	const int MalteseCannonCount = 3;
	const int MalteseArquebusierCount = 5;

	// Commanderies counts the pilgrim base (tier 0) AND the commanderies chosen at tiers 1 to 3 (so 4 at the end of a game).
	// BonusTroops = what citadels, the Preacher and glory add to the base contingent. Tier = the player's tier (Maltese from MalteseTier).
	FHOLCrusadeSize Compose(int Commanderies, int BonusTroops, int Tier)
	{
		FHOLCrusadeSize Size;
		Size.Commanderies = Math::Max(Commanderies, 0);
		Size.Envelope = Size.Commanderies * PerCommanderyMax;
		const int Raw = Size.Commanderies * BasePerCommandery + Math::Max(BonusTroops, 0);
		Size.Troops = Math::Min(Raw, Size.Envelope);
		Size.Veterans = Raw - Size.Troops;
		if (Size.Commanderies > 0 && Tier >= MalteseTier)
		{
			Size.MalteseCannons = MalteseCannonCount;
			Size.MalteseArquebusiers = MalteseArquebusierCount;
		}
		Size.Total = Size.Troops + Size.MalteseCannons + Size.MalteseArquebusiers;
		return Size;
	}

	// GALADRIEL-0235a (D140): the surplus above the envelope is VETERANCY. Each veteran adds PercentPerVeteran percent of attack and health to the
	// crusaders (cvar hol.Crusade.VeteranHealthPercent, 0 = no veterancy = the old behaviour); the combat level gives +8 % a level (HOLHeroXP::GetStatPercent),
	// so the bonus becomes a level, capped at VeteranMaxLevel (140 % at level 6).
	const int VeteranPercentPerLevel = 8;
	const int VeteranMaxLevel = 6;
	// GALADRIEL-1217: the default of the cvar hol.Crusade.VeteranHealthPercent (percent of attack and health per veteran); the cvar reads it.
	// 4 = 4 % of attack and health per veteran (D1122, Q-croises-veterance option A); set the cvar to 0 for the old behaviour (no veterancy).
	const int VeteranDefaultPercent = 4;

	// GALADRIEL-0235a (D140, Q-croises-veterance): percent of attack and health per veteran (surplus above the envelope); the default is
	// VeteranDefaultPercent (GALADRIEL-1217, D1122). Declared HERE, not in HOLRpcPlayer.as: a global initializer cannot read a constant or call
	// a function of another script file ("from a different module"). HOLRpcPlayer.as reads HOLCrusadeRules::CVar_VeteranHealthPercent.
	const FConsoleVariable CVar_VeteranHealthPercent("hol.Crusade.VeteranHealthPercent", VeteranDefaultPercent);

	int VeteranLevel(int Veterans, int PercentPerVeteran)
	{
		const int Bonus = Math::Max(Veterans, 0) * Math::Max(PercentPerVeteran, 0);
		return Math::Min(1 + Bonus / VeteranPercentPerLevel, VeteranMaxLevel);
	}

	const int MiniCrusadePercent = 30;

	// Seneschal mini-crusade (D136): at most ~30 % of the MAXIMUM of a crusade (the envelope of Commanderies, D139), indicative. The troops
	// are the player's own units (they stay in his population), so the size is also bounded by the army he has available.
	int MiniCrusadeTroops(int Commanderies, int AvailableArmy, int PercentOfMax)
	{
		if (Commanderies <= 0 || AvailableArmy <= 0 || PercentOfMax <= 0)
			return 0;
		const int Maximum = Commanderies * PerCommanderyMax;
		return Math::Min((Maximum * PercentOfMax) / 100, AvailableArmy);
	}

	// Outcome of a mini-crusade (D136). All numbers indicative, one line each, and passed as parameters by the caller.
	const int MiniCrusadeGoldPercent = 40;
	const int MiniCrusadeDisillusionSeconds = 120;
	const int MiniCrusadeNormalCooldownSeconds = 240;
	const int MiniCrusadeLongCooldownSeconds = 480;

	struct FHOLMiniCrusadeOutcome
	{
		int Gold = 0;
		int GloryRanks = 0;
		bool TroopsControllable = false;
		bool Disillusion = false;
		int DisillusionSeconds = 0;
		int CooldownSeconds = 0;
	}

	// Success: reduced gold (a percentage of what the main call pays), NO glory rank (reserved to the main call, D90), troops controllable again,
	// normal cooldown. Failure (delay elapsed or Seneschal killed): no gold, troops handed back to the player with Disillusion, long cooldown.
	FHOLMiniCrusadeOutcome ResolveMiniCrusade(bool Succeeded, int MainCallGold, int GoldPercent, int DisillusionSeconds, int NormalCooldownSeconds, int LongCooldownSeconds)
	{
		FHOLMiniCrusadeOutcome Outcome;
		Outcome.TroopsControllable = true;
		if (Succeeded)
		{
			Outcome.Gold = (Math::Max(MainCallGold, 0) * Math::Max(GoldPercent, 0)) / 100;
			Outcome.CooldownSeconds = NormalCooldownSeconds;
		}
		else
		{
			Outcome.Disillusion = true;
			Outcome.DisillusionSeconds = DisillusionSeconds;
			Outcome.CooldownSeconds = LongCooldownSeconds;
		}
		return Outcome;
	}
}
