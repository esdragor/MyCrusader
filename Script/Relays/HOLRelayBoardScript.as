// The server's relay board (bascule Relay, D830/D836 point 3: the script is the source), the script side of UHOLRelayBoard:
// UHOLRelaySubsystem (C++, by-step: it counts the units of each zone) asks it once per relay and per step for the relay after the step
// (HOLRelay::StepWith of HOLRelayRules.as, with the capture steps and the recession the server holds), and once per slot for the territory XP
// of the step (HOLRelay::TerritoryXPAt). HOLRelay::MakeView stays C++ (it fills the replicated FHOLRelayView). Server and solo only.
// Tested by HeroesOfLiberty.Relay.ServerBoard.
class UHOLRelayBoardScript : UHOLRelayBoard
{
	UFUNCTION(BlueprintOverride)
	FHOLRelayBoardState RelayStep(const FHOLRelayBoardState& State, const TArray<int>& UnitsBySlot, const TArray<int>& TeamBySlot, int HoldSteps, int DecaySteps)
	{
		HOLRelay::FHOLRelayState Rule;
		Rule.Owner = State.Owner;
		Rule.Taker = State.Taker;
		Rule.Held = State.Held;
		const HOLRelay::FHOLRelayState Next = HOLRelay::StepWith(Rule, UnitsBySlot, TeamBySlot, HoldSteps, DecaySteps);
		FHOLRelayBoardState Result;
		Result.Owner = Next.Owner;
		Result.Taker = Next.Taker;
		Result.Held = Next.Held;
		Result.Index = State.Index;
		PayHoldHonor(State.Index, Next, UnitsBySlot, TeamBySlot);
		return Result;
	}

	// A5e (D345): the pressure count of the Dawn's Honor, one per relay (the relay's index, FHOLRelayBoardState::Index).
	TArray<FHOLHonorHoldMemory> HoldMemory;

	// A5e: after the step, a relay the Dawn owns that enemies stand in for HonorHoldPressureSeconds pays HonorHoldGain Honor into the owner's gauge
	// (HOLHonorSources::ApplyHoldPoint). A caller without a relay index (-1) pays nothing; a relay whose owner is not the Dawn erases its count.
	void PayHoldHonor(int Index, const HOLRelay::FHOLRelayState& Relay, const TArray<int>& UnitsBySlot, const TArray<int>& TeamBySlot)
	{
		if (Index < 0)
			return;
		AHOLGameState State = Cast<AHOLGameState>(Gameplay::GetGameState());
		if (State == nullptr)
			return;
		while (HoldMemory.Num() <= Index)
			HoldMemory.Add(FHOLHonorHoldMemory());
		int DawnSlot = -1;
		if (Relay.Owner >= 0 && HOLFactionResource::HasResource(EHOLFaction(State.GetSlotFaction(Relay.Owner))))
			DawnSlot = Relay.Owner;
		FHOLHonorSourceValues Values;
		Values.HoldPressureSteps = HOLDawnValues::HonorHoldPressureSeconds() * HOLHero::GetSimulationRateHz();
		Values.HoldGain = HOLDawnValues::HonorHoldGain();
		FHOLFactionResource Gauge = HOLFactionResource::Make(DawnSlot >= 0 ? State.GetFactionResource(DawnSlot) : 0, 0, HOLDawnValues::HonorCap());
		const int Paid = HOLHonorSources::ApplyHoldPoint(Gauge, EHOLFaction::DawnOrder, DawnSlot, Relay, UnitsBySlot, TeamBySlot, HoldMemory[Index], Values);
		if (Paid > 0)
			State.SetFactionResource(DawnSlot, Gauge.Value);
	}

	UFUNCTION(BlueprintOverride)
	FHOLRelayXPResult RelayTerritoryXP(int Carry, int Relays, int Centres, int StepsPerSecond)
	{
		HOLRelay::FHOLTerritoryCarry Memory;
		Memory.Carry = Carry;
		FHOLRelayXPResult Result;
		Result.Award = HOLRelay::TerritoryXPAt(Memory, Relays, Centres, StepsPerSecond);
		Result.Carry = Memory.Carry;
		return Result;
	}
}