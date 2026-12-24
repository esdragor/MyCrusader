// The Dawn AI's choice of lane at tier 1 (D961, GDD 14 ReglesIA, SAURON-2210). PROVISIONAL: the final level model comes from the data of the simulated
// matches (D961, the user's precisions of 2026-11-30), this is the simple choice by level until then (Placeholders.txt).
//   Easy and Normal : option B (Chapelle de campagne), the simplest lane for the AI to play.
//   Hard            : option A (Bastion de l'Aube), its effects exist (GLORFINDEL-0025a); no lane if a setting says they do not.
//   Evolving        : not decided by D961, so no lane (the behaviour before this file).
// The call is the SAME rule as the player's click (HOLSpecialization::Start: tier reached, Forum complete, nothing chosen yet, previous tier applied) on the
// seat's state of the server's board (UHOLSpecializationBoardScript::StateOf): no C++ is needed, the protected C++ event StartSpecialization is not
// used (HOLAIBrain::ThinkSpecialization calls Think after the tier and the finished Forum). The lane is read back by HOLAIChapel::WantsChapel.
struct FHOLAISpecializationSettings
{
	// The Bastion de l'Aube (option A of tier 1) has combat effects in the game (+25 % wall / tower health, blessed tower heal: HOLDawnBastion, GLORFINDEL-0025a): true by default
	// (D961: Hard picked no lane while they did not exist). A test sets it to false to read the old behaviour.
	bool bBastionEffectsExist = true;
}

namespace HOLAISpecialization
{
	const int NoLane = -1;
	const int NoCall = -100;
	const int OptionBastion = 0;
	const int OptionFieldChapel = 1;

	// The option of tier 1 the AI of this faction and level chooses, or NoLane. Only the Dawn's AI (D961).
	int Tier1Lane(const FHOLAISpecializationSettings& Rule, EHOLFaction Faction, EHOLAIDifficulty Level)
	{
		if (Faction != EHOLFaction::DawnOrder)
			return NoLane;
		if (Level == EHOLAIDifficulty::Easy || Level == EHOLAIDifficulty::Normal)
			return OptionFieldChapel;
		if (Level == EHOLAIDifficulty::Hard && Rule.bBastionEffectsExist)
			return OptionBastion;
		return NoLane;
	}

	// Starts the lane on the seat's state when the tier is reached, the Forum complete and tier 1 not yet chosen nor running. Returns the answer of
	// HOLSpecialization::Start, or NoCall when nothing was asked.
	int Think(FHOLSpecializationState& State, const FHOLAISpecializationSettings& Rule, EHOLFaction Faction, EHOLAIDifficulty Level, int PlayerTier, bool bForumComplete)
	{
		const int Lane = Tier1Lane(Rule, Faction, Level);
		const int Tier = HOLSpecialization::FirstTier;
		if (Lane == NoLane || PlayerTier < Tier || !bForumComplete)
			return NoCall;
		if (HOLSpecialization::ChosenOption(State, Tier) != HOLSpecialization::None || HOLSpecialization::IsRunning(State, Tier))
			return NoCall;
		return HOLSpecialization::Start(State, Tier, Lane, PlayerTier, bForumComplete);
	}
}
