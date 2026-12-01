// The Dawn AI's choice of lane at tier 1 (D961, GDD 14 ReglesIA, SAURON-2210). STUB of the red commit: it compiles and chooses nothing, so the tests of
// HOLAISpecialization_Test.as fail on the effect (the state of the seat stays unchanged). The rule follows in the next commit.
struct FHOLAISpecializationSettings
{
	// The Bastion de l'Aube (option A of tier 1) has combat effects in the game: false until they exist (D961: Hard picks no lane before).
	bool bBastionEffectsExist = false;
}

namespace HOLAISpecialization
{
	const int NoLane = -1;
	const int NoCall = -100;

	int Tier1Lane(const FHOLAISpecializationSettings& Rule, EHOLFaction Faction, EHOLAIDifficulty Level)
	{
		return NoLane;
	}

	int Think(FHOLSpecializationState& State, const FHOLAISpecializationSettings& Rule, EHOLFaction Faction, EHOLAIDifficulty Level, int PlayerTier, bool bForumComplete)
	{
		return NoCall;
	}
}
