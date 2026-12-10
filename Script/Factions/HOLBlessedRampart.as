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

	// A wall piece counts as the covered segment when its centre is within this distance of a covered centre (25 cm).
	double MatchCm()
	{
		return 25.0;
	}

	double FlatSquared(const FVector& A, const FVector& B)
	{
		const double Dx = A.X - B.X;
		const double Dy = A.Y - B.Y;
		return Dx * Dx + Dy * Dy;
	}

	// The protection windows (server only, FARAMIR-0918): the centre of each covered segment and the world time (ms) it stops being protected.
	// DamageBuilding asks the construction board (HOLConstructionBoard, ProtectedAnswer), which reads IsProtectedAt; the cast calls Protect.
	TArray<FVector> ProtectedCentres;
	TArray<int64> ProtectedEndMs;

	void ClearProtection()
	{
		ProtectedCentres.Empty();
		ProtectedEndMs.Empty();
	}

	// The cast at world time NowMs: every covered centre is invulnerable until NowMs + DurationMs (a second cast on the same centre renews it).
	void Protect(const TArray<FVector>& Centres, int64 NowMs)
	{
		const int64 End = NowMs + int64(DurationMs());
		const double Reach = MatchCm();
		for (int Index = 0; Index < Centres.Num(); Index++)
		{
			bool bRenewed = false;
			for (int Slot = 0; Slot < ProtectedCentres.Num(); Slot++)
			{
				if (FlatSquared(ProtectedCentres[Slot], Centres[Index]) <= Reach * Reach)
				{
					ProtectedEndMs[Slot] = End;
					bRenewed = true;
					break;
				}
			}
			if (!bRenewed)
			{
				ProtectedCentres.Add(Centres[Index]);
				ProtectedEndMs.Add(End);
			}
		}
	}

	// Is the wall piece centred at Location invulnerable at world time NowMs (ms)? Windows that ended are dropped on the way.
	bool IsProtectedAt(const FVector& Location, int64 NowMs)
	{
		const double Reach = MatchCm();
		bool bProtected = false;
		for (int Slot = ProtectedCentres.Num() - 1; Slot >= 0; Slot--)
		{
			if (NowMs >= ProtectedEndMs[Slot])
			{
				ProtectedCentres.RemoveAt(Slot);
				ProtectedEndMs.RemoveAt(Slot);
			}
			else if (FlatSquared(ProtectedCentres[Slot], Location) <= Reach * Reach)
			{
				bProtected = true;
			}
		}
		return bProtected;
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
