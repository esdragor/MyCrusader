// Sources of the Dawn's Honor (AubeInProgress.md A5b to A5e, A10), pure rules on the gauge of HOLFactionResourceRules.as. Every amount is a PARAMETER of
// FHOLHonorSourceValues (the real values are not decided: D345); nothing here reads the world. Only the Dawn has an Honor gauge (HOLFactionResource::HasResource):
// other factions never gain. A5a (the kill near a Dawn building) is the C++ HonorKillGain (HOLCombatProcessor.cpp, HOLHealProcessor.cpp) and A5c (the duels) is
// HOLDuelRewards.as: each rule has ONE source (D839), the twins that lived here were removed (FARAMIR-1128f).

struct FHOLHonorSourceValues
{
	// A5b / A5d: how many HP healed (A5b) or absorbed by a Knight's Challenge (A5d) make 1 Honor; 0 = that source is off.
	int HealHpPerHonor = 0;
	int AbsorbHpPerHonor = 0;
	// A5e: steps a relay owned by the faction must be held under enemy pressure to pay HoldGain Honor; 0 in either = that source is off.
	int HoldPressureSteps = 0;
	int HoldGain = 0;
	// A10: HP healed per Honor once the Dawn applied the Monastere (tier 2 option, "heals that earn more Honor"); 0 = no bonus, the
	// base HealHpPerHonor stays. A bonus is a SMALLER number than the base rate (fewer HP for one Honor).
	int MonasteryHealHpPerHonor = 0;
}

// A5e: the pressure steps counted so far on one relay (kept while it is calm, erased when the faction no longer owns it).
struct FHOLHonorHoldMemory
{
	int PressureSteps = 0;
}

namespace HOLHonorSources
{
	// No rate or duration is negative (0 = that source is off).
	bool ValuesAreCoherent(const FHOLHonorSourceValues& Values)
	{
		if (Values.HealHpPerHonor < 0 || Values.AbsorbHpPerHonor < 0)
			return false;
		if (Values.HoldPressureSteps < 0 || Values.HoldGain < 0)
			return false;
		// A10: the Monastere rewards (a smaller HP-per-Honor number than the base), never punishes.
		if (Values.MonasteryHealHpPerHonor < 0)
			return false;
		if (Values.MonasteryHealHpPerHonor > 0 && Values.HealHpPerHonor > 0 && Values.MonasteryHealHpPerHonor > Values.HealHpPerHonor)
			return false;
		return true;
	}

	// A5b / A5d shared rule: Amount HP, plus the HP carried from before, make Total / HpPerHonor Honor (integer division); the
	// remainder is carried so no HP is lost to rounding. A null or negative rate switches the source off (nothing, carry untouched).
	// Only the Dawn has a gauge. The gauge cap holds: the surplus above it is lost (not kept in the carry). Returns the Honor really added.
	int ApplyPerHp(FHOLFactionResource& Gauge, EHOLFaction Faction, int Amount, int HpPerHonor, int& HpCarry)
	{
		if (!HOLFactionResource::HasResource(Faction) || HpPerHonor <= 0 || Amount <= 0)
			return 0;
		const int Total = Math::Max(HpCarry, 0) + Amount;
		const int Honor = Total / HpPerHonor;
		HpCarry = Total - Honor * HpPerHonor;
		const int Surplus = HOLFactionResource::Gain(Gauge, Honor);
		return Honor - Surplus;
	}

	// A5e: one simulation step of a neutral relay (D688: relays only), AFTER HOLRelay::StepWith moved it. While the faction's slot
	// DawnSlot owns the relay and at least one unit of another team is in its zone (UnitsBySlot / TeamBySlot as for the relay rule),
	// the step counts as pressure; HoldPressureSteps of them pay HoldGain Honor (surplus above the cap is lost) and the count starts
	// again. A calm step keeps the count (paused, not erased); a relay the faction does not own (lost to an enemy, or never taken)
	// erases it and pays nothing. 0 in HoldPressureSteps or HoldGain = source off. Returns the Honor really added.
	int ApplyHoldPoint(FHOLFactionResource& Gauge, EHOLFaction Faction, int DawnSlot, const HOLRelay::FHOLRelayState& Relay, const TArray<int>& UnitsBySlot, const TArray<int>& TeamBySlot, FHOLHonorHoldMemory& Memory, const FHOLHonorSourceValues& Values)
	{
		if (!HOLFactionResource::HasResource(Faction))
			return 0;
		if (DawnSlot < 0 || Relay.Owner != DawnSlot)
		{
			Memory.PressureSteps = 0;
			return 0;
		}
		if (Values.HoldPressureSteps <= 0 || Values.HoldGain <= 0 || DawnSlot >= TeamBySlot.Num())
			return 0;
		const int OwnTeam = TeamBySlot[DawnSlot];
		bool bPressure = false;
		const int Slots = Math::Min(UnitsBySlot.Num(), TeamBySlot.Num());
		for (int Slot = 0; Slot < Slots; Slot++)
		{
			if (UnitsBySlot[Slot] > 0 && TeamBySlot[Slot] != OwnTeam)
				bPressure = true;
		}
		if (!bPressure)
			return 0;
		Memory.PressureSteps++;
		if (Memory.PressureSteps < Values.HoldPressureSteps)
			return 0;
		Memory.PressureSteps = 0;
		const int Surplus = HOLFactionResource::Gain(Gauge, Values.HoldGain);
		return Values.HoldGain - Surplus;
	}

	// A5b: HP healed by a Dawn monk.
	int ApplyHealed(FHOLFactionResource& Gauge, EHOLFaction Faction, int HpHealed, int& HpCarry, const FHOLHonorSourceValues& Values)
	{
		return ApplyPerHp(Gauge, Faction, HpHealed, Values.HealHpPerHonor, HpCarry);
	}

	// A10: true when the tier 2 option APPLIED in State is MonasteryOption (a countdown still running, or the other option, is not).
	bool IsMonasteryActive(const FHOLSpecializationState& State, int MonasteryOption)
	{
		if (MonasteryOption < 0)
			return false;
		return HOLSpecialization::ChosenOption(State, 2) == MonasteryOption;
	}

	// A5b + A10: the HP healed per Honor the seat's heals run at, the ONE rate the C++ heal credit (UHOLHealProcessor::CreditHonor, which
	// has no per-seat rate yet) must ask the board for: the Monastere's rate once tier 2 applied it, else the base rate; 0 (source off)
	// for the base rate off or a faction without a gauge.
	int HealHpPerHonorOf(const FHOLSpecializationState& State, EHOLFaction Faction, int MonasteryOption, const FHOLHonorSourceValues& Values)
	{
		if (!HOLFactionResource::HasResource(Faction) || Values.HealHpPerHonor <= 0)
			return 0;
		if (Values.MonasteryHealHpPerHonor > 0 && IsMonasteryActive(State, MonasteryOption))
			return Values.MonasteryHealHpPerHonor;
		return Values.HealHpPerHonor;
	}

	// A10: A5b with the Monastere's rate when bMonastery and that rate is set (> 0); else the base rate. The base rate off (0) keeps
	// the whole source off: the Monastere only improves a source that exists.
	int ApplyHealedAs(FHOLFactionResource& Gauge, EHOLFaction Faction, int HpHealed, int& HpCarry, bool bMonastery, const FHOLHonorSourceValues& Values)
	{
		int Rate = Values.HealHpPerHonor;
		if (bMonastery && Values.MonasteryHealHpPerHonor > 0 && Rate > 0)
			Rate = Values.MonasteryHealHpPerHonor;
		return ApplyPerHp(Gauge, Faction, HpHealed, Rate, HpCarry);
	}

	// A5d: damage absorbed by a Knight's Challenge (its own rate and its own carry).
	int ApplyAbsorbed(FHOLFactionResource& Gauge, EHOLFaction Faction, int HpAbsorbed, int& HpCarry, const FHOLHonorSourceValues& Values)
	{
		return ApplyPerHp(Gauge, Faction, HpAbsorbed, Values.AbsorbHpPerHonor, HpCarry);
	}
}
