// The server's specialization board (SP2, SpecializationInProgress.md), the script side of UHOLSpecializationSubsystem: one
// FHOLSpecializationState per seat; the C++ part gives the seat's tier (AHOLGameState::GetTier), its Forum (complete: answer B of
// Q-nomad-forum Q2; standing: Q2 answer A, paused) and the world's time; the rules are HOLSpecializationRules.as (Start, Cancel, Advance).
// Server and solo only (AHOLPlayerController::ServerStartSpecialization calls it; a client never decides).
// Tested by HeroesOfLiberty.Specialization.ServerBoard. Options per tier: the seat faction's (OptionCountOf: 2, 3 for the Templars).
class UHOLSpecializationBoardScript : UHOLSpecializationSubsystem
{
	TArray<FHOLSpecializationState> States;

	// ELROND-1120e (morceau 7 du socle): the faction of each seat, set at the seat's initialisation (SetSeatFaction, the model of SetSeatNomad).
	// An explicit SetSeatFaction wins (-1 = none); otherwise the game state's AHOLGameState::GetSlotFaction (the launch configuration; Dawn without one).
	// The options of a seat's choice are HOLSpecialization::OptionCountOf(faction) (3 for the Templars, D131), 2 for the others.
	TArray<int> SeatFactions;

	int SeatFactionOf(int Slot)
	{
		if (Slot >= 0 && Slot < SeatFactions.Num() && SeatFactions[Slot] >= 0)
			return SeatFactions[Slot];
		if (Slot < 0 || GetWorld() == nullptr)
			return int(EHOLFaction::DawnOrder);
		AHOLGameState State = Cast<AHOLGameState>(Gameplay::GetGameState());
		return State != nullptr ? State.GetSlotFaction(Slot) : int(EHOLFaction::DawnOrder);
	}

	// At the seat's initialisation: the seat's choice is rebuilt with its faction's option count (nothing was chosen yet).
	void SetSeatFaction(int Slot, int Faction)
	{
		if (Slot < 0)
			return;
		while (SeatFactions.Num() <= Slot)
			SeatFactions.Add(-1);
		SeatFactions[Slot] = Faction;
		if (Slot < States.Num())
			States[Slot] = HOLSpecialization::NewStateFor(EHOLFaction(Faction));
	}

	FHOLSpecializationState& StateOf(int Slot)
	{
		while (States.Num() <= Slot)
			States.Add(HOLSpecialization::NewStateFor(EHOLFaction(SeatFactionOf(States.Num()))));
		return States[Slot];
	}

	UFUNCTION(BlueprintOverride)
	int StartSpecialization(int Slot, int Tier, int Option, int PlayerTier, bool bForumComplete)
	{
		if (Slot < 0)
			return HOLSpecialization::BadTier;
		return HOLSpecialization::StartFor(StateOf(Slot), SeatFactionOf(Slot), Tier, Option, PlayerTier, bForumComplete);
	}

	UFUNCTION(BlueprintOverride)
	int CancelSpecialization(int Slot)
	{
		if (Slot < 0)
			return HOLSpecialization::NothingToCancel;
		return HOLSpecialization::Cancel(StateOf(Slot));
	}

	UFUNCTION(BlueprintOverride)
	bool IsSpecializationOpen(int Slot, int Tier, int PlayerTier, bool bForumComplete)
	{
		return Slot >= 0 && HOLSpecialization::IsOpen(StateOf(Slot), Tier, PlayerTier, bForumComplete);
	}

	// Aube A10 Lices: the Virtuous Knight's production time of the seat (HOLLices::KnightTrainTimeMs); another unit type or no Lices = BaseMs.
	UFUNCTION(BlueprintOverride)
	int ScriptTrainTimeMs(int Slot, FName UnitType, int BaseMs, int LicesOption, int PercentFaster)
	{
		// D1006 Fosses de labeur: the Legions' Zombie is formed faster once tier 1 option 0 applied (HOLLaborPits::ZombieTrainTimeMs, cvar-driven).
		if (Slot >= 0 && UnitType == n"Zombie")
			return HOLLaborPits::ZombieTrainTimeMs(StateOf(Slot), SeatFactionOf(Slot), BaseMs);
		if (Slot < 0 || UnitType != n"VirtuousKnight")
			return BaseMs;
		return HOLLices::KnightTrainTimeMs(StateOf(Slot), LicesOption, BaseMs, PercentFaster);
	}

	// D1006 Fosses de labeur: the Zombie's gather rate of the seat (HOLLaborPits::ZombieGatherRate); another unit type = BaseRate.
	UFUNCTION(BlueprintOverride)
	float ScriptGatherRate(int Slot, FName UnitType, float BaseRate)
	{
		if (Slot < 0 || UnitType != n"Zombie")
			return BaseRate;
		return HOLLaborPits::ZombieGatherRate(StateOf(Slot), SeatFactionOf(Slot), BaseRate);
	}

	// D937: the Legions' Damned Pits that stand (fed by UHOLSpecializationSubsystem::UnitCostOf before each cost), the Damned Warrior's cost under them
	// (HOLPitEffectRules::ScaledCost, HOLLegionsValues::PitWarriorCostPercentOff: once, whatever the number of Pits); another unit = BaseCost.
	FHOLPitRegistry PitRegistry;

	UFUNCTION(BlueprintOverride)
	void ResetPits()
	{
		PitRegistry = FHOLPitRegistry();
	}

	UFUNCTION(BlueprintOverride)
	void PitStanding(int Slot, int Id)
	{
		HOLPitEffectRules::Built(PitRegistry, Slot, Id);
	}

	UFUNCTION(BlueprintOverride)
	int ScriptUnitCost(int Slot, FName UnitType, int BaseCost)
	{
		if (Slot < 0 || UnitType != n"DamnedWarrior")
			return BaseCost;
		return HOLPitEffectRules::ScaledCost(PitRegistry, Slot, BaseCost, HOLLegionsValues::PitWarriorCostPercentOff());
	}

	// D937 (GALADRIEL-0932d): the Damned Warrior's rage under the seat's Pits (fed by UHOLSpecializationSubsystem::RageDurationOf before each cast), BaseMs lengthened
	// once by HOLLegionsValues::PitRagePercentMore (HOLPitEffectRules::ScaledDurationMs, whatever the number of Pits).
	UFUNCTION(BlueprintOverride)
	int ScriptRageDurationMs(int Slot, int BaseMs)
	{
		if (Slot < 0)
			return BaseMs;
		return HOLPitEffectRules::ScaledDurationMs(PitRegistry, Slot, BaseMs, HOLLegionsValues::PitRagePercentMore());
	}

	// D937 (GALADRIEL-0932e): the Legions' Blood Altars that stand (fed by UHOLSpecializationSubsystem::CorpseHoldExtraOf before each body), a body's hold under the
	// Altars of its seat (HOLBloodAltar::CorpseLifetimeMs, HOLLegionsValues::AltarCorpsePercentMore / AltarRadiusCm: once, whatever the number of Altars near).
	TArray<int> AltarSlots;
	TArray<FVector2D> AltarPositions;

	UFUNCTION(BlueprintOverride)
	void ResetAltars()
	{
		AltarSlots.Empty();
		AltarPositions.Empty();
	}

	UFUNCTION(BlueprintOverride)
	void AltarStanding(int Slot, FVector2D Position)
	{
		AltarSlots.Add(Slot);
		AltarPositions.Add(Position);
	}

	UFUNCTION(BlueprintOverride)
	int ScriptCorpseLifetimeMs(int Slot, FVector2D Corpse, int BaseMs)
	{
		TArray<FVector2D> OfTheSeat;
		for (int Index = 0; Index < AltarSlots.Num(); Index++)
		{
			if (AltarSlots[Index] == Slot)
				OfTheSeat.Add(AltarPositions[Index]);
		}
		return HOLBloodAltar::CorpseLifetimeMs(OfTheSeat, Corpse, BaseMs, HOLLegionsValues::AltarCorpsePercentMore(), HOLLegionsValues::AltarRadiusCm());
	}

	// GALADRIEL-1300 (D184): the Legions' Cursed Cemeteries that stand (fed by UHOLSpecializationSubsystem::RiseCemeteriesOf before each run), and the cursor of the death log
	// (the newest sequence already looked at: a death is looked at once). ScriptRiseCemeteries = the enemies that died in a zone rise as temporary Skeletons of the
	// Cemetery's owner (HOLCursedCemetery::DeathsThatRise), born where they fell for HOLCursedCemetery::LifetimeSeconds; the raised body leaves the field (TakeDeath).
	TArray<int> CemeterySlots;
	TArray<FVector2D> CemeteryPlaces;
	int CemeteryCursor = 0;

	UFUNCTION(BlueprintOverride)
	void ResetCemeteries()
	{
		CemeterySlots.Empty();
		CemeteryPlaces.Empty();
	}

	UFUNCTION(BlueprintOverride)
	void CemeteryStanding(int Slot, FVector2D Position)
	{
		CemeterySlots.Add(Slot);
		CemeteryPlaces.Add(Position);
	}

	UFUNCTION(BlueprintOverride)
	void ScriptRiseCemeteries()
	{
		TArray<FHOLUnitDeathRecord> Deaths;
		HOLUnitScript::GetRecentDeaths(Deaths);
		TArray<int> LiveRisen;
		HOLUnitScript::GetTemporaryUnitOwners(LiveRisen);
		TArray<int> Sequences;
		TArray<int> Owners;
		CemeteryCursor = HOLCursedCemetery::DeathsThatRise(Deaths, CemeteryCursor, CemeterySlots, CemeteryPlaces, HOLCursedCemetery::ZoneRadiusCm(), LiveRisen, HOLCursedCemetery::LiveCap(), Sequences, Owners);
		for (int Each = 0; Each < Sequences.Num(); Each++)
		{
			const FVector Where = HOLRaiseOrder::WhereOf(Deaths, Sequences[Each]);
			if (HOLUnitScript::SpawnTemporaryUnitFor(Owners[Each], HOLRaiseOrder::SkeletonType(), Where, HOLCursedCemetery::LifetimeSeconds()))
			{
				HOLUnitScript::TakeDeath(Sequences[Each]);
			}
		}
	}

	// GALADRIEL-1235 (D184): the corpses a dying Abomination bursts into (UHOLSpecializationSubsystem::AbominationCorpsesOf): Burst, under the room the owner's cap leaves.
	UFUNCTION(BlueprintOverride)
	int ScriptAbominationCorpses(int Burst, int CorpsesOnMap)
	{
		return HOLAbomination::CorpsesOnDeath(Burst, CorpsesOnMap, HOLCorpseRules::DefaultCapPerOwner());
	}

	// D937 (GALADRIEL-0932f): the strength of a Legions curse cast by the seat (UHOLSpecializationSubsystem::CurseStrengthOf), BaseStrength raised once by
	// HOLLegionsValues::TowerCursePercentMore when the seat researched the Necromancers' Tower (HOLNecroTower::CurseStrength; the caller says whether it did).
	UFUNCTION(BlueprintOverride)
	int ScriptCurseStrength(int Slot, int BaseStrength, bool bTowerResearched)
	{
		if (Slot < 0)
			return BaseStrength;
		return HOLNecroTower::CurseStrength(bTowerResearched, BaseStrength, HOLLegionsValues::TowerCursePercentMore());
	}

	// Aube Bastion (D944 Q2 = B, GLORFINDEL-2205): the seat is a Dawn seat whose tier 1 APPLIED option is the Bastion (a countdown still running is not applied).
	bool IsBastionApplied(int Slot)
	{
		if (Slot < 0 || EHOLFaction(SeatFactionOf(Slot)) != EHOLFaction::DawnOrder)
			return false;
		return HOLSpecialization::ChosenOption(StateOf(Slot), 1) == HOLDawnBastion::BastionOption;
	}

	// The max health of a wall or tower of the seat (HOLDawnBastion::BuildingMaxHealth, the ONE rule); any other building keeps Base.
	UFUNCTION(BlueprintOverride)
	int ScriptBastionMaxHealth(int Slot, FName BuildingType, int Base)
	{
		return HOLDawnBastion::BuildingMaxHealth(Base, BuildingType, IsBastionApplied(Slot));
	}

	// The hit points a blessed tower of the seat gives an ally DistanceCm away over DeltaSeconds (HOLDawnBastion::BlessedTowerHeal).
	UFUNCTION(BlueprintOverride)
	float ScriptBastionTowerHeal(int Slot, FName BuildingType, float DistanceCm, float DeltaSeconds)
	{
		return HOLDawnBastion::BlessedTowerHeal(BuildingType, IsBastionApplied(Slot), DistanceCm, DeltaSeconds);
	}

	// Aube A5b + A10: the HP healed per Honor of the seat's heals (HOLHonorSources::HealHpPerHonorOf: the Monastere's rate once applied, else the base rate).
	UFUNCTION(BlueprintOverride)
	int ScriptHealHpPerHonor(int Slot, int BaseHpPerHonor, int MonasteryOption, int MonasteryHpPerHonor)
	{
		if (Slot < 0)
			return BaseHpPerHonor;
		FHOLHonorSourceValues Values;
		Values.HealHpPerHonor = BaseHpPerHonor;
		Values.MonasteryHealHpPerHonor = MonasteryHpPerHonor;
		return HOLHonorSources::HealHpPerHonorOf(StateOf(Slot), EHOLFaction(SeatFactionOf(Slot)), MonasteryOption, Values);
	}

	UFUNCTION(BlueprintOverride)
	int AdvanceSpecialization(int Slot, int ElapsedMs, bool bForumStanding)
	{
		if (Slot < 0)
			return 0;
		return HOLSpecialization::Advance(StateOf(Slot), ElapsedMs, bForumStanding);
	}

	// N2 step 1 (answer B of Q-nomad-forum Q2): one FHOLNomadState per seat (HOLNomadRules.as), standard until SetSeatNomad.
	TArray<FHOLNomadState> NomadStates;

	FHOLNomadState& NomadOf(int Slot)
	{
		while (NomadStates.Num() <= Slot)
			NomadStates.Add(HOLNomad::NewState(false));
		return NomadStates[Slot];
	}

	UFUNCTION(BlueprintOverride)
	void SetSeatNomad(int Slot, bool bNomad)
	{
		if (Slot >= 0)
			NomadOf(Slot) = HOLNomad::NewState(bNomad);
	}

	UFUNCTION(BlueprintOverride)
	void NoteSeatForumComplete(int Slot)
	{
		if (Slot >= 0)
			HOLNomad::NoteForumComplete(NomadOf(Slot));
	}

	UFUNCTION(BlueprintOverride)
	bool SeatHasCompleteForum(int Slot)
	{
		return Slot >= 0 && HOLNomad::HasCompleteForum(NomadOf(Slot));
	}

	// N2 (b), D354: no Peasant left before the first complete Forum is the defeat of a Nomad seat (HOLNomad::IsDefeated);
	// a standard seat is never before its first Forum, so never defeated here.
	UFUNCTION(BlueprintOverride)
	bool SeatIsNomadDefeated(int Slot, int PeasantCount)
	{
		return Slot >= 0 && HOLNomad::IsDefeated(NomadOf(Slot), PeasantCount);
	}

	// N2 step 2a (answer A of Q-nomad-forum Q1): a Nomad seat starts with the standard stock plus the secondary centre's price (D783),
	// HOLNomad::StartingAmount per resource (0 food, 1 wood, 2 stone, 3 gold). Only called with bNomad (StartingStock).
	UFUNCTION(BlueprintOverride)
	int NomadStartingAmount(int Resource, int StandardAmount)
	{
		HOLSecondaryCentre::FHOLCentreCost Price = HOLSecondaryCentre::Cost();
		int ForumPrice = Resource == 0 ? Price.Food : (Resource == 1 ? Price.Wood : (Resource == 2 ? Price.Stone : (Resource == 3 ? Price.Gold : 0)));
		return HOLNomad::StartingAmount(StandardAmount, ForumPrice, true);
	}

	// BUG nomad_start point 1 (2026-11-14): a Nomad seat's first forum costs the secondary centre's price (D783), per resource
	// (0 food, 1 wood, 2 stone, 3 gold); read by UHOLBuildingSettings::GetBuildCost (grid, placement, refund).
	UFUNCTION(BlueprintOverride)
	int NomadForumCost(int Resource)
	{
		HOLSecondaryCentre::FHOLCentreCost Price = HOLSecondaryCentre::Cost();
		return Resource == 0 ? Price.Food : (Resource == 1 ? Price.Wood : (Resource == 2 ? Price.Stone : (Resource == 3 ? Price.Gold : 0)));
	}

	// BUG nomad_start point 2 (2026-11-14, D207, D786, D702): the Nomad's starting groups, read by the game mode's start
	// (AHeroesOfLibertyGameModeBase::SpawnSlotStart): the size of group Group (0 past the last), far enough from another camp,
	// the least distance to a site's centre.
	UFUNCTION(BlueprintOverride)
	int NomadGroupSizeAt(int Peasants, int Group)
	{
		TArray<int> Sizes = HOLNomad::SplitIntoGroups(Peasants);
		return Group >= 0 && Group < Sizes.Num() ? Sizes[Group] : 0;
	}

	UFUNCTION(BlueprintOverride)
	bool NomadGroupFarEnough(int DistanceToClosestEnemyCm)
	{
		return HOLNomad::FarEnough(DistanceToClosestEnemyCm);
	}

	UFUNCTION(BlueprintOverride)
	int NomadSiteMinDistanceCm(int RadiusCm)
	{
		return HOLSiteOption::NomadMinDistanceCm(RadiusCm);
	}

	// D893 step 3 (server read, ARWEN-1125md): the seat Slot may produce UnitType: HOLSpecUnlock::CanProduce on the seat's own read (SeatView) and faction (a lane unit only for the seat that CHOSE its lane at tier 1).
	bool SeatMayProduce(int Slot, FName UnitType)
	{
		return HOLSpecUnlock::CanProduce(UnitType, SeatView(Slot), EHOLFaction(SeatFactionOf(Slot)));
	}

	UFUNCTION(BlueprintOverride)
	FHOLSpecializationView ViewSpecialization(int Slot)
	{
		return SeatView(Slot);
	}

	// What the seat Slot's owner reads (public: the production gate and script tests call it; the event above returns it).
	FHOLSpecializationView SeatView(int Slot)
	{
		FHOLSpecializationView View;
		View.Chosen.Add(-1);
		if (Slot < 0)
			return View;
		FHOLSpecializationState& State = StateOf(Slot);
		for (int Tier = HOLSpecialization::FirstTier; Tier <= HOLSpecialization::LastTier; Tier++)
			View.Chosen.Add(HOLSpecialization::ChosenOption(State, Tier));
		View.PendingTier = State.PendingTier;
		View.PendingOption = State.PendingTier > 0 && State.PendingTier < State.RunningOption.Num() ? State.RunningOption[State.PendingTier] : -1;
		View.RemainingMs = HOLSpecialization::RemainingMs(State);
		return View;
	}
}
