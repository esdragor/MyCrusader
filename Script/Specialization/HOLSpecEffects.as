// Combat effects of the Templars' lanes Iron / Faith / Stone (D941 answer B, GDD D133 grid l.1772-1779): one pure rule per effect, one cvar per
// starting value (proposed in Retours/Q-voies-effets-valeurs-1415.md, defaults coded here, one line each). PERCENTS are integers (the repo's cvars are ints).
// The rule takes the base figure the combat already computed and returns the figure with the lane's effect; nothing here reads the world.
// The HOOK of each rule into the per-hit / per-step combat (UHOLCombatProcessor::Execute, HOLCombatProcessor.cpp:3366 HOLCombat::GetDamage) is C++
// per entity and per step: NOT written here (TYPES_A_EXPOSER, see SAURON-1415 report). Tested in HOLSpecEffects_Test.as.
const FConsoleVariable CVar_SpecIronOpenRanksChargePercent("hol.Spec.Iron.OpenRanksChargePercent", 15);
const FConsoleVariable CVar_SpecIronSergeantAntiCavalryPercent("hol.Spec.Iron.SergeantAntiCavalryPercent", 10);
const FConsoleVariable CVar_SpecIronSecondWavePercent("hol.Spec.Iron.SecondWavePercent", 20);
const FConsoleVariable CVar_SpecIronSecondWaveWindowSeconds("hol.Spec.Iron.SecondWaveWindowSeconds", 6);
const FConsoleVariable CVar_SpecIronSquadronChargePercent("hol.Spec.Iron.SquadronChargePercent", 20);
const FConsoleVariable CVar_SpecIronSquadronRadius("hol.Spec.Iron.SquadronRadius", 1200);
const FConsoleVariable CVar_SpecIronSquadronVeterans("hol.Spec.Iron.SquadronVeterans", 6);
const FConsoleVariable CVar_SpecFaithHealIdleSeconds("hol.Spec.Faith.HealIdleSeconds", 5);
const FConsoleVariable CVar_SpecFaithHealPercentPerSecond("hol.Spec.Faith.HealPercentPerSecond", 3);
const FConsoleVariable CVar_SpecFaithSermonMoralePercent("hol.Spec.Faith.SermonMoralePercent", 20);
const FConsoleVariable CVar_SpecFaithSermonSeconds("hol.Spec.Faith.SermonSeconds", 8);
const FConsoleVariable CVar_SpecFaithSermonRadius("hol.Spec.Faith.SermonRadius", 1000);
const FConsoleVariable CVar_SpecStonePaviseRangedReductionPercent("hol.Spec.Stone.PaviseRangedReductionPercent", 30);
const FConsoleVariable CVar_SpecStoneMasonRepairPercentPerSecond("hol.Spec.Stone.MasonRepairPercentPerSecond", 2);
const FConsoleVariable CVar_SpecStoneBelfryWallDamagePercent("hol.Spec.Stone.BelfryWallDamagePercent", 50);

namespace HOLSpecEffects
{
	int Percent(const FConsoleVariable& CVar)
	{
		return Math::Max(0, CVar.GetInt());
	}

	// Base + Percent % of Base (integer arithmetic: 200 and +15 % give 230).
	int Boost(int Base, const FConsoleVariable& CVar)
	{
		return Base + (Base * Percent(CVar)) / 100;
	}

	int SquadronVeterans()
	{
		return Percent(CVar_SpecIronSquadronVeterans);
	}
	int SecondWaveWindowSeconds()
	{
		return Percent(CVar_SpecIronSecondWaveWindowSeconds);
	}
	int SermonSeconds()
	{
		return Percent(CVar_SpecFaithSermonSeconds);
	}

	// Iron, Sergent du Temple, Ouvrir les rangs: allied cavalry that just left the Sergeants' line hits its FIRST blow with the charge bonus.
	int OpenRanksChargeDamage(int Base, bool bFirstBlow, bool bLeftSergeantLine)
	{
		return (bFirstBlow && bLeftSergeantLine) ? Boost(Base, CVar_SpecIronOpenRanksChargePercent) : Base;
	}
	// Iron, Sergent du Temple: light anti-cavalry damage (below the Spearman's).
	int SergeantAntiCavalryDamage(int Base, bool bTargetIsCavalry)
	{
		return bTargetIsCavalry ? Boost(Base, CVar_SpecIronSergeantAntiCavalryPercent) : Base;
	}
	// Iron, Sergent a cheval, Seconde vague: more damage against an enemy engaged or knocked down by a Templar Knight (SinceEngagedSeconds < window).
	int SecondWaveDamage(int Base, bool bEngagedByKnight, int SinceEngagedSeconds)
	{
		return (bEngagedByKnight && SinceEngagedSeconds <= SecondWaveWindowSeconds()) ? Boost(Base, CVar_SpecIronSecondWavePercent) : Base;
	}
	// Iron, Marechal du Temple, Escadron: Templar Knights within the radius of the Marshal charge together, first blow with a bonus.
	int SquadronChargeDamage(int Base, bool bFirstBlow, float DistanceToMarshal)
	{
		return (bFirstBlow && DistanceToMarshal <= float(Percent(CVar_SpecIronSquadronRadius))) ? Boost(Base, CVar_SpecIronSquadronChargePercent) : Base;
	}
	// Faith, Frere infirmier: heals only a unit out of combat for the idle delay, then a percent of its maximum health per second.
	float InfirmaryHeal(float MaxHealth, int SinceCombatSeconds, float DeltaSeconds)
	{
		return SinceCombatSeconds >= Percent(CVar_SpecFaithHealIdleSeconds) ? MaxHealth * float(Percent(CVar_SpecFaithHealPercentPerSecond)) / 100.f * DeltaSeconds : 0.f;
	}
	// Faith, Precheur de croisade, Sermon: brief morale effect on a group within the radius of the Preacher (percent added to the base morale).
	int SermonMorale(int BaseMorale, float DistanceToPreacher)
	{
		return DistanceToPreacher <= float(Percent(CVar_SpecFaithSermonRadius)) ? Boost(BaseMorale, CVar_SpecFaithSermonMoralePercent) : BaseMorale;
	}
	// Stone, Arbaletrier a pavois: damage received from a ranged attack FROM THE FRONT is reduced.
	int PaviseDamageTaken(int Base, bool bRanged, bool bFromFront)
	{
		return (bRanged && bFromFront) ? Base - (Base * Math::Min(100, Percent(CVar_SpecStonePaviseRangedReductionPercent))) / 100 : Base;
	}
	// Stone, Beffroi: more damage against walls and gates.
	int BelfryWallDamage(int Base, bool bTargetIsWall)
	{
		return bTargetIsWall ? Boost(Base, CVar_SpecStoneBelfryWallDamagePercent) : Base;
	}
	// Stone, Frere macon: repairs a percent of a building's maximum health per second.
	float MasonRepair(float MaxHealth, float DeltaSeconds)
	{
		return MaxHealth * float(Percent(CVar_SpecStoneMasonRepairPercentPerSecond)) / 100.f * DeltaSeconds;
	}

	// The ONE rule the combat asks per blow (UHOLSpecEffectsLibrary::ApplyDamageRule, hol.Spec.Effects.Enabled): the blow in HUNDREDTHS of a health point
	// in, the blow with the lane's effects out. Routed so far: the Temple Sergeant's anti-cavalry bonus (Iron). The other rules wait for the Mass state to
	// give their Inputs (bLeftSergeantLine, bEngagedByKnight, DistanceToMarshal; Stone: ranged / from the front / wall are not in Inputs yet: C++).
	int LaneDamage(const FHOLSpecDamageInputs& Inputs)
	{
		if (Inputs.AttackerType == n"TempleSergeant")
		{
			return SergeantAntiCavalryDamage(Inputs.Base, Inputs.bTargetIsCavalry);
		}
		// Stone (voie Pierre, FARAMIR-2250): the planted pavise cuts a ranged blow from the front; the Belfry hits walls and gates harder.
		if (Inputs.TargetType == n"PaviseCrossbowman")
		{
			return PaviseDamageTaken(Inputs.Base, Inputs.bRanged, Inputs.bFromFront);
		}
		if (Inputs.AttackerType == n"Belfry")
		{
			return BelfryWallDamage(Inputs.Base, Inputs.bTargetIsWall);
		}
		return Inputs.Base;
	}
}
