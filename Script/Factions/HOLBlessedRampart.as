// The Dawn's Blessed Rampart (Rempart beni, tier 1 power, D85 / D686 / D1009, Docs/GDD/Factions/OrdreDeLAube.md): a stretch of wall
// becomes invulnerable for a few seconds. Pure rules, no world (D839): the values of the row, and which wall segments a cast covers.
// The values are DEFAULT A of Retours/Q-rempart-beni-valeurs-1304.md (not decided by the user yet). The row is added to the book only
// behind hol.Dawn.BlessedRampart (HOLDawnPowers::Rows, default 1 since FARAMIR-1330; written when its effect was NOT coded, bEffectCoded false): making a wall segment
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
	// FARAMIR-0943: the compiler refuses mutable globals, so the windows live in the world's board (UHOLConstructionBoardScript: RampartCentres / RampartEndMs).
	void ClearProtection(UHOLConstructionBoardScript Board)
	{
		if (Board == nullptr)
		{
			return;
		}
		Board.RampartCentres.Empty();
		Board.RampartEndMs.Empty();
	}

	// The cast at world time NowMs: every covered centre is invulnerable until NowMs + DurationMs (a second cast on the same centre renews it).
	void Protect(UHOLConstructionBoardScript Board, const TArray<FVector>& Centres, int64 NowMs)
	{
		if (Board == nullptr)
		{
			return;
		}
		const int64 End = NowMs + int64(DurationMs());
		const double Reach = MatchCm();
		for (int Index = 0; Index < Centres.Num(); Index++)
		{
			bool bRenewed = false;
			for (int Slot = 0; Slot < Board.RampartCentres.Num(); Slot++)
			{
				if (FlatSquared(Board.RampartCentres[Slot], Centres[Index]) <= Reach * Reach)
				{
					Board.RampartEndMs[Slot] = End;
					bRenewed = true;
					break;
				}
			}
			if (!bRenewed)
			{
				Board.RampartCentres.Add(Centres[Index]);
				Board.RampartEndMs.Add(End);
			}
		}
	}

	// Is the wall piece centred at Location invulnerable at world time NowMs (ms)? Windows that ended are dropped on the way.
	bool IsProtectedAt(UHOLConstructionBoardScript Board, const FVector& Location, int64 NowMs)
	{
		if (Board == nullptr)
		{
			return false;
		}
		const double Reach = MatchCm();
		bool bProtected = false;
		for (int Slot = Board.RampartCentres.Num() - 1; Slot >= 0; Slot--)
		{
			if (NowMs >= Board.RampartEndMs[Slot])
			{
				Board.RampartCentres.RemoveAt(Slot);
				Board.RampartEndMs.RemoveAt(Slot);
			}
			else if (FlatSquared(Board.RampartCentres[Slot], Location) <= Reach * Reach)
			{
				bProtected = true;
			}
		}
		return bProtected;
	}

	// FARAMIR-1700: how many wall segments are protected at world time NowMs (ms), counted without dropping the windows. The cast logs it, so a scenario
	// can read the effect ("protects N wall segments") next to the damage it then deals. A window counts while NowMs < its end (the same bound as IsProtectedAt).
	int ProtectedCount(UHOLConstructionBoardScript Board, int64 NowMs)
	{
		if (Board == nullptr)
		{
			return 0;
		}
		int Count = 0;
		for (int Slot = 0; Slot < Board.RampartCentres.Num(); Slot++)
		{
			if (NowMs < Board.RampartEndMs[Slot])
			{
				Count++;
			}
		}
		return Count;
	}

	// FARAMIR-1329: where the placeholder halo is drawn: over the segments the cast covers (CoveredSegments), no other, none when the click has no target.
	TArray<FVector> HaloCentres(const TArray<FVector>& Walls, const FVector& Point)
	{
		TArray<FVector> Centres;
		const TArray<int> Covered = CoveredSegments(Walls, Point);
		for (int Each = 0; Each < Covered.Num(); Each++)
		{
			Centres.Add(Walls[Covered[Each]]);
		}
		return Centres;
	}

	// How long the halo stays: as long as the segments stay protected (DurationMs), never a second number.
	float HaloSeconds()
	{
		return float(DurationMs()) / 1000.f;
	}
	// The book row (D85: tier 1, between the Sacred Light and the Reinforcements). Default A: 40 Honor, 60 s.
	FHOLPowerRow Row()
	{
		FHOLPowerRow Result;
		Result.Key = "BlessedRampart";
		Result.Cost = 40;
		Result.CooldownMs = 60000;
		Result.MinTier = 1;
		Result.bEffectCoded = true;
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

	// FARAMIR-0943: the centres of the finished wall pieces (palisade, stone wall) of seat Slot, read from the world through the existing enumeration
	// (HOLConstructionRead::GetStandingBuildingCells: no new binding needed). Gates are not wall segments here.
	TArray<FVector> WallCentresOf(int Slot)
	{
		TArray<FIntPoint> Cells;
		TArray<FName> Types;
		TArray<int> Owners;
		TArray<AHOLBuilding> Buildings;
		TArray<bool> Finished;
		HOLConstructionRead::GetStandingBuildingCells(1, Cells, Types, Owners, Buildings, Finished);
		TArray<FVector> Centres;
		for (int Each = 0; Each < Types.Num(); Each++)
		{
			if (Owners[Each] != Slot || !Finished[Each] || (Types[Each] != n"Palisade" && Types[Each] != n"StoneWall"))
			{
				continue;
			}
			Centres.Add(Buildings[Each].GetActorLocation());
		}
		return Centres;
	}

	// The cast over the given wall centres, on the given board: the stretch around the click becomes invulnerable. Returns how many segments were covered
	// (0 = no wall within reach: nothing happened, the caller refuses the cast and charges nothing).
	int CastOver(UHOLConstructionBoardScript Board, const TArray<FVector>& Walls, const FVector& Point, int64 NowMs)
	{
		const TArray<int> Covered = CoveredSegments(Walls, Point);
		TArray<FVector> Centres;
		for (int Each = 0; Each < Covered.Num(); Each++)
		{
			Centres.Add(Walls[Covered[Each]]);
		}
		if (Centres.Num() > 0)
		{
			Protect(Board, Centres, NowMs);
		}
		return Centres.Num();
	}

	// The cast of seat Slot at Point, world time NowMs, in the game's world: its own walls (WallCentresOf) over the world's board.
	int CastAt(int Slot, const FVector& Point, int64 NowMs)
	{
		UHOLConstructionBoardScript Board = UHOLConstructionBoardScript::Get();
		if (Board == nullptr)
		{
			return 0;
		}
		return CastOver(Board, WallCentresOf(Slot), Point, NowMs);
	}}
