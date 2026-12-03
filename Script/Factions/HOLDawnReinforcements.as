// The Dawn's "Renforts de l'Aube" (GDD 13.2, D85, D689, D391; AubeInProgress.md A6b), pure rules: a squad of Virtuous Knights is
// announced ~5 s at the main centre, then arrives and counts in the population. If the population does not leave room for the WHOLE
// squad the power is refused, at no cost (no partial squad). Nothing here reads the world: the caller passes the power row, the
// Honor gauge, the cool-down, the tier and the population. Tested in Script/Factions/HOLDawnReinforcements_Test.as.
// The C++ side (the order, the light column seen by the enemy, the spawn of the Knights) must call these functions, not copy them.
// The game's squad size, cost and cool-down are NOT decided (Retours/Q-aube-renforts-valeurs-0932e.md): they are parameters here.
enum EHOLReinforceResult
{
	Called,
	Soon,
	TierLocked,
	Cooling,
	ShortOfHonor,
	PopulationFull
}

namespace HOLDawnReinforcements
{
	// D689: the arrival is announced ~5 s before the squad appears.
	float AnnounceSeconds()
	{
		return 5.0f;
	}

	// FARAMIR-1435d: the game's base squad, default A of Retours/Q-aube-renforts-valeurs-0932e.md (4 Knights, 5 with "Renforts aguerris": the talent is not read here yet).
	int BaseSquadSize()
	{
		return 4;
	}

	// The population of one Virtuous Knight = the column Population of Tools\Data\UnitTypes.csv (1). No script reader of that column exists yet (TYPES_A_EXPOSER of the
	// FARAMIR-1435d report): this is the one place that holds the number until it does.
	int KnightPopulation()
	{
		return 1;
	}

	// "Renforts aguerris" (GDD talent, palier 9): +1 Virtuous Knight in the squad.
	int SquadSizeOf(int BaseSize, bool bVeteranTalent)
	{
		if (bVeteranTalent)
			return BaseSize + 1;
		return BaseSize;
	}

	// FARAMIR-1435f: "Renforts aguerris" is row 9, Captain family (Tools/Data/Talents.csv SeasonedReinforcements, D195). The picks are the hero's families, row 2 first
	// (HOLTalent): the pick of row 9 is the last one, index LastRow - FirstRow. The C++ table HOLHeroTalent::HasEffect lists it (FARAMIR-0953a).
	const int VeteranFamily = 1;

	bool HasVeteranTalent(const TArray<int>& Picks)
	{
		const int Index = HOLTalent::LastRow - HOLTalent::FirstRow;
		return Picks.Num() > Index && Picks[Index] == VeteranFamily;
	}

	// The squad the order asks the population for, from the hero's picks: the base squad, +1 Knight with "Renforts aguerris".
	int SquadSizeForPicks(const TArray<int>& Picks)
	{
		return SquadSizeOf(BaseSquadSize(), HasVeteranTalent(Picks));
	}

	// The population the whole squad takes.
	int SquadPopulation(int SquadSize, int PopulationPerKnight)
	{
		return Math::Max(SquadSize, 0) * Math::Max(PopulationPerKnight, 0);
	}

	// D391 / D689: true only when the WHOLE squad fits.
	bool HasRoomForSquad(int PopulationUsed, int PopulationCap, int SquadPopulation)
	{
		return PopulationUsed + SquadPopulation <= PopulationCap;
	}

	// Checks the order without changing anything: the power book's refusals first (Soon, tier, cool-down, Honor), then the population.
	EHOLReinforceResult CanCall(const FHOLPowerRow& Row, int HonorStock, int CooldownLeftMs, int Tier, int PopulationUsed, int PopulationCap, int SquadPopulation)
	{
		const EHOLPowerState State = HOLPowerBook::StateOf(Row, HonorStock, CooldownLeftMs, Tier);
		if (State == EHOLPowerState::Soon)
			return EHOLReinforceResult::Soon;
		if (State == EHOLPowerState::TierLocked)
			return EHOLReinforceResult::TierLocked;
		if (State == EHOLPowerState::Cooling)
			return EHOLReinforceResult::Cooling;
		if (State == EHOLPowerState::ShortOfResource)
			return EHOLReinforceResult::ShortOfHonor;
		if (!HasRoomForSquad(PopulationUsed, PopulationCap, SquadPopulation))
			return EHOLReinforceResult::PopulationFull;
		return EHOLReinforceResult::Called;
	}

	// The order: spends the Honor cost only when the call is accepted (a refusal costs nothing).
	EHOLReinforceResult Call(const FHOLPowerRow& Row, FHOLFactionResource& Honor, int CooldownLeftMs, int Tier, int PopulationUsed, int PopulationCap, int SquadPopulation)
	{
		const EHOLReinforceResult Check = CanCall(Row, Honor.Value, CooldownLeftMs, Tier, PopulationUsed, PopulationCap, SquadPopulation);
		if (Check != EHOLReinforceResult::Called)
			return Check;
		if (!HOLFactionResource::TrySpend(Honor, Row.Cost))
			return EHOLReinforceResult::ShortOfHonor;
		return EHOLReinforceResult::Called;
	}

	// FARAMIR-1036 (D689, L24): the CLIENT read of the light column. The calls live on the server's hero subsystem only, so each accepted call also mirrors three
	// numbers into the slot's replicated PowerCooldownEndMs (AHOLGameState::GetPowerCooldownEndMs, same mechanism as HOLKnightChallenge::NoteCast): the arrival
	// time (match ms), then the column's centre X and Y (cm). Indices 8, 9, 10 (MaxFactionPowers = 11). Limit: one column per slot (the cool-down forbids a second).
	int MirrorArriveIndex()
	{
		return 8;
	}

	int MirrorCentreXIndex()
	{
		return 9;
	}

	int MirrorCentreYIndex()
	{
		return 10;
	}

	// The server writes an accepted call into the slot's mirror (authority only; no effect on a client).
	void NoteCall(AHOLGameState State, int Slot, int CentreXCm, int CentreYCm, int ArriveMs)
	{
		if (State == nullptr)
			return;
		State.SetPowerCooldownEndMs(Slot, MirrorArriveIndex(), ArriveMs);
		State.SetPowerCooldownEndMs(Slot, MirrorCentreXIndex(), CentreXCm);
		State.SetPowerCooldownEndMs(Slot, MirrorCentreYIndex(), CentreYCm);
	}

	// The column still stands: the mirrored arrival is in the future (0 = never called).
	bool ColumnStanding(int ArriveMs, int NowMs)
	{
		return ArriveMs > NowMs;
	}

	float ArrivalTime(float Now)
	{
		return Now + AnnounceSeconds();
	}

	// The squad appears: adds its population only when the whole squad fits (D391: otherwise it does not arrive).
	EHOLReinforceResult Arrive(int& PopulationUsed, int PopulationCap, int SquadPopulation)
	{
		if (!HasRoomForSquad(PopulationUsed, PopulationCap, SquadPopulation))
			return EHOLReinforceResult::PopulationFull;
		PopulationUsed += SquadPopulation;
		return EHOLReinforceResult::Called;
	}
}
