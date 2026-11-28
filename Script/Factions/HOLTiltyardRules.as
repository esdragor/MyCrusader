// Dawn tier 2 option "Lices de l'Aube" (AubeInProgress.md A10, GDD 13.2 D124): Virtuous Knights are trained faster and the Knight's
// Challenge is stronger (a larger share of the damage redirected, a longer duration). Pure rules on the choice of
// HOLSpecializationRules.as; nothing here reads the world and every amount is a PARAMETER of FHOLTiltyardValues (the real values
// are not decided: D345). Tested in Script/Tests/HOLTiltyardRules_Test.as. Not wired in game yet: the callers are the production
// time of the Knight (C++ queue) and the redirect / duration of the Challenge (C++ combat), a C++ lot.

struct FHOLTiltyardValues
{
	// Percent cut off the Knight's training time once the Lices are applied; 0 = no bonus.
	int KnightTrainPercentFaster = 0;
	// Percentage POINTS added to the share of damage the Challenge redirects; 0 = no bonus.
	int ChallengeRedirectBonusPoints = 0;
	// Milliseconds added to the Challenge duration; 0 = no bonus.
	int ChallengeDurationBonusMs = 0;
}

namespace HOLTiltyardRules
{
	// The tier 2 option APPLIED in State is LicesOption (a countdown still running, or the other option, is not).
	bool IsActive(const FHOLSpecializationState& State, int LicesOption)
	{
		if (LicesOption < 0)
			return false;
		return HOLSpecialization::ChosenOption(State, 2) == LicesOption;
	}

	// A bonus never punishes, and a training time cut to nothing is not a bonus.
	bool ValuesAreCoherent(const FHOLTiltyardValues& Values)
	{
		if (Values.KnightTrainPercentFaster < 0 || Values.KnightTrainPercentFaster >= 100)
			return false;
		return Values.ChallengeRedirectBonusPoints >= 0 && Values.ChallengeDurationBonusMs >= 0;
	}

	// Training time of a Virtuous Knight: the base time with the percentage cut, rounded UP (never faster than the percentage says).
	// Incoherent values leave the base time (a refused value must not make a Knight free).
	int KnightTrainMs(int BaseMs, bool bLices, const FHOLTiltyardValues& Values)
	{
		if (!bLices || !ValuesAreCoherent(Values))
			return BaseMs;
		return (BaseMs * (100 - Values.KnightTrainPercentFaster) + 99) / 100;
	}

	// Share (percent) of damage the Challenge redirects, capped at 100.
	int ChallengeRedirectPercent(int BasePercent, bool bLices, const FHOLTiltyardValues& Values)
	{
		if (!bLices || !ValuesAreCoherent(Values))
			return BasePercent;
		return Math::Min(100, BasePercent + Values.ChallengeRedirectBonusPoints);
	}

	// Duration of the Challenge in milliseconds.
	int ChallengeDurationMs(int BaseMs, bool bLices, const FHOLTiltyardValues& Values)
	{
		if (!bLices || !ValuesAreCoherent(Values))
			return BaseMs;
		return BaseMs + Values.ChallengeDurationBonusMs;
	}
}
