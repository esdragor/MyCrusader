// CELEBORN-0955 (D36, D371; Docs/GDD/Factions/OrdreDeLAube/PaladinCommandant.md:31): the rule of the Paladin-Commander's level 10 ultimate "Dernier Rempart", pure script (like HOLGreatHarvest).
// STUB of the red commit: it compiles, nobody is protected, nothing is prevented, nothing is healed. Tested in Script/Tests/HOLPaladinLastBulwark_Test.as.
const FConsoleVariable CVar_LastBulwarkRadiusCm("hol.Paladin.LastBulwarkRadiusCm", 2000);
const FConsoleVariable CVar_LastBulwarkDurationSeconds("hol.Paladin.LastBulwarkDurationSeconds", 10);
const FConsoleVariable CVar_LastBulwarkHealPercent("hol.Paladin.LastBulwarkHealPercent", 50);

namespace HOLLastBulwark
{
	// The zone around the hero, in cm ("large zone" of the fiche; the value is not decided, one line to change).
	float RadiusCm()
	{
		return float(Math::Max(0, CVar_LastBulwarkRadiusCm.GetInt()));
	}

	// How long the effect lasts, in seconds ("~10 s" of the fiche).
	float DurationSeconds()
	{
		return float(Math::Max(0, CVar_LastBulwarkDurationSeconds.GetInt()));
	}

	// The share (percent) of the damage taken during the effect that a protected unit recovers at the end ("une partie des dégâts subis": not decided).
	int HealPercent()
	{
		return Math::Min(100, Math::Max(0, CVar_LastBulwarkHealPercent.GetInt()));
	}

	// The health a protected unit cannot drop under.
	float FloorHealth()
	{
		return 1.f;
	}

	bool IsProtected(bool bOwn, bool bTeammate, bool bMutualAlly, float DistanceCm)
	{
		return false;
	}

	TArray<bool> Plan(const TArray<bool>& Own, const TArray<bool>& Teammate, const TArray<bool>& MutualAlly, const TArray<float>& DistanceCm)
	{
		TArray<bool> Protected;
		for (int I = 0; I < Own.Num(); I++)
			Protected.Add(false);
		return Protected;
	}

	int CountOf(const TArray<bool>& Protected)
	{
		int Count = 0;
		for (int I = 0; I < Protected.Num(); I++)
		{
			if (Protected[I])
				Count++;
		}
		return Count;
	}

	float DamageApplied(float Health, float Damage, bool bProtected)
	{
		return Damage;
	}

	float HealAtEnd(float DamageTaken, float Health, float MaxHealth)
	{
		return 0.f;
	}
}
