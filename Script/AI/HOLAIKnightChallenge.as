// FARAMIR-1435a (Dawn A7, D919/D923; AubeInProgress.md): the AI's use of the Virtuous Knight's Defi (challenge). Pure rules, no world access,
// tested in HOLAIKnightChallenge_Test.as. A Knight casts the Defi (the order is HOLKnightChallenge::CastChallenge, the SAME rule as the player's button:
// the server refuses another type, a dead Knight, another owner, a running cool-down) when at least MinEnemies living enemy units stand inside the
// challenge radius (the table row, HOLDawnValues::RadiusCm), and its last cast is at least the cool-down ago (the brain remembers the cast times, like
// the rage: the summary does not carry the abilities' state). No cheating (D688): nothing here reads more than the player's own button reads.
struct FHOLAIKnightChallengeData
{
	// A Defi is worth casting on a group: this many living enemies inside the radius (a default awaiting the user's answer, one line).
	int MinEnemies = 2;

	// The Knight's unit type (HOLUnitAbilityTable KnightChallenge row).
	FName KnightType = n"VirtuousKnight";
}

namespace HOLAIKnightChallenge
{
	FHOLAIKnightChallengeData DefaultData()
	{
		FHOLAIKnightChallengeData Data;
		return Data;
	}

	// The Knights of the slot that cast the Defi now.
	TArray<int> Casters(const FHOLAISummary& Summary, const FHOLAIKnightChallengeData& Data, const FHOLAIRageMemory& Memory, float Now)
	{
		TArray<int> Result;
		return Result;
	}
}
