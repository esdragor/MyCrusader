// Combat effects of the Templars' lanes Iron / Faith / Stone (D941 answer B, GDD D133 grid l.1772-1779): one pure rule per effect, one cvar per
// starting value (proposed in Retours/Q-voies-effets-valeurs-1415.md, defaults coded here, one line each). PERCENTS are integers (the repo's cvars are ints).
// The rule takes the base figure the combat already computed and returns the figure with the lane's effect; nothing here reads the world.
// The HOOK of each rule into the per-hit / per-step combat (UHOLCombatProcessor::Execute, HOLCombatProcessor.cpp:3366 HOLCombat::GetDamage) is C++
// per entity and per step: NOT written here (TYPES_A_EXPOSER, see SAURON-1415 report). Tested in HOLSpecEffects_Test.as.
// STUB (red commit): the rules return the base figure unchanged.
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
		return Base;
	}
	// Iron, Sergent du Temple: light anti-cavalry damage (below the Spearman's).
	int SergeantAntiCavalryDamage(int Base, bool bTargetIsCavalry)
	{
		return Base;
	}
	// Iron, Sergent a cheval, Seconde vague: more damage against an enemy engaged or knocked down by a Templar Knight (SinceEngagedSeconds < window).
	int SecondWaveDamage(int Base, bool bEngagedByKnight, int SinceEngagedSeconds)
	{
		return Base;
	}
	// Iron, Marechal du Temple, Escadron: Templar Knights within the radius of the Marshal charge together, first blow with a bonus.
	int SquadronChargeDamage(int Base, bool bFirstBlow, float DistanceToMarshal)
	{
		return Base;
	}
	// Faith, Frere infirmier: heals only a unit out of combat for the idle delay, then a percent of its maximum health per second.
	float InfirmaryHeal(float MaxHealth, int SinceCombatSeconds, float DeltaSeconds)
	{
		return 0.f;
	}
	// Faith, Precheur de croisade, Sermon: brief morale effect on a group within the radius of the Preacher (percent added to the base morale).
	int SermonMorale(int BaseMorale, float DistanceToPreacher)
	{
		return BaseMorale;
	}
	// Stone, Arbaletrier a pavois: damage received from a ranged attack FROM THE FRONT is reduced.
	int PaviseDamageTaken(int Base, bool bRanged, bool bFromFront)
	{
		return Base;
	}
	// Stone, Beffroi: more damage against walls and gates.
	int BelfryWallDamage(int Base, bool bTargetIsWall)
	{
		return Base;
	}
	// Stone, Frere macon: repairs a percent of a building's maximum health per second.
	float MasonRepair(float MaxHealth, float DeltaSeconds)
	{
		return 0.f;
	}
}
