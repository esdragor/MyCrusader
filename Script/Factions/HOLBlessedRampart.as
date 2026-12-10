// The Dawn's Blessed Rampart (Rempart beni, tier 1 power, D85 / D686 / D1009, Docs/GDD/Factions/OrdreDeLAube.md): a stretch of wall
// becomes invulnerable for a few seconds. Pure rules, no world (D839): the values of the row, and which wall segments a cast covers.
// The values are DEFAULT A of Retours/Q-rempart-beni-valeurs-1304.md (not decided by the user yet). The row is added to the book only
// behind hol.Dawn.BlessedRampart (HOLDawnPowers::Rows, default 0) and its effect is NOT coded (bEffectCoded false): making a wall segment
// invulnerable needs a hook in the C++ combat processor, so the book shows it "Soon" (D601) until that lot exists.
// Tested in Script/Tests/HOLBlessedRampart_Test.as.
namespace HOLBlessedRampart
{
	// Length of the protected stretch, centred on the segment nearest to the click (default A: 12 m).
	int LengthCm()
	{
		return 1200;
	}

	// How long the protected segments are invulnerable (default A: 8 s; the talent Rempart eternel, +30 %, comes with the effect).
	int DurationMs()
	{
		return 8000;
	}

	// The click must land within this distance of a wall segment centre, else the cast has no target (3 m).
	int ReachCm()
	{
		return 300;
	}

	// STUB (FARAMIR-0918, red first): the protection window is not kept yet.
	void ClearProtection()
	{
	}

	void Protect(const TArray<FVector>& Centres, int64 NowMs)
	{
	}

	bool IsProtectedAt(const FVector& Location, int64 NowMs)
	{
		return false;
	}

	// The book row (D85: tier 1, between the Sacred Light and the Reinforcements). Default A: 40 Honor, 60 s.
	FHOLPowerRow Row()
	{
		FHOLPowerRow Result;
		Result.Key = "BlessedRampart";
		Result.Cost = 40;
		Result.CooldownMs = 60000;
		Result.MinTier = 1;
		Result.bEffectCoded = false;
		return Result;
	}

	// Indices (into Centres) of the wall segments the cast at Point covers: the segment nearest to the click, if it is within ReachCm,
	// and every segment whose centre is within half the length of that one. Empty when no segment is within reach.
	TArray<int> CoveredSegments(const TArray<FVector>& Centres, const FVector& Point)
	{
		TArray<int> Covered;
		int Anchor = -1;
		double BestSquared = 0.0;
		for (int Index = 0; Index < Centres.Num(); Index++)
		{
			const double Dx = Centres[Index].X - Point.X;
			const double Dy = Centres[Index].Y - Point.Y;
			const double Squared = Dx * Dx + Dy * Dy;
			if (Anchor < 0 || Squared < BestSquared)
			{
				Anchor = Index;
				BestSquared = Squared;
			}
		}
		const double Reach = double(ReachCm());
		if (Anchor < 0 || BestSquared > Reach * Reach)
		{
			return Covered;
		}
		const double Half = double(LengthCm()) / 2.0;
		for (int Index = 0; Index < Centres.Num(); Index++)
		{
			const double Dx = Centres[Index].X - Centres[Anchor].X;
			const double Dy = Centres[Index].Y - Centres[Anchor].Y;
			if (Dx * Dx + Dy * Dy <= Half * Half)
			{
				Covered.Add(Index);
			}
		}
		return Covered;
	}
}
