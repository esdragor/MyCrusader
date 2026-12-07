// Legions tier 1, Fosses de labeur (D1006, option B of Q-ecarts-docs-1201 question 16; GDD 13.3): once the technology is APPLIED (tier 1 option 0 of a
// Legions seat, D682), the Zombies collect faster AND are trained faster. The values are PROPOSED in Retours/Q-fosses-labeur-1157.md (options A/B/C);
// the default coded here is option A, one cvar per figure (one line each). Without the choice, nothing changes (20 s, the table's gather rate).
// One source (D839): the train time goes through the board (UHOLSpecializationBoardScript::ScriptTrainTimeMs); the gather rate is read per entity and
// per step by the C++ gather processor (HOLGatherProcessor.cpp:1114), so its hook is C++ (TYPES_A_EXPOSER of the report), the rule is here.
// Tested in Script/Tests/HOLLaborPitsRules_Test.as.
const FConsoleVariable CVar_LaborPitsGatherPercentMore("hol.Legions.LaborPits.GatherPercentMore", 25);
const FConsoleVariable CVar_LaborPitsZombieTrainSeconds("hol.Legions.LaborPits.ZombieTrainSeconds", 15);

namespace HOLLaborPits
{
	// The Fosses de labeur are applied: a Legions seat whose tier 1 chosen option is 0.
	bool IsApplied(const FHOLSpecializationState& State, int Faction)
	{
		return Faction == int(EHOLFaction::BlackLegions) && HOLSpecialization::ChosenOption(State, 1) == 0;
	}

	// The Zombie's production time of the seat: the Fosses' time when applied (never longer than the base; 0 or less = no effect), else BaseMs.
	int ZombieTrainTimeMs(const FHOLSpecializationState& State, int Faction, int BaseMs)
	{
		const int Seconds = CVar_LaborPitsZombieTrainSeconds.GetInt();
		if (!IsApplied(State, Faction) || Seconds <= 0 || Seconds * 1000 >= BaseMs)
			return BaseMs;
		return Seconds * 1000;
	}

	// The Zombie's gather rate of the seat: BaseRate + the Fosses' percent when applied, else BaseRate.
	float ZombieGatherRate(const FHOLSpecializationState& State, int Faction, float BaseRate)
	{
		const int Percent = Math::Max(0, CVar_LaborPitsGatherPercentMore.GetInt());
		return IsApplied(State, Faction) ? BaseRate * float(100 + Percent) / 100.f : BaseRate;
	}
}
