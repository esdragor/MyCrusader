// Binds the lanes' damage rule the combat asks per blow (FARAMIR-2250, plan ELROND-1418). The rule itself stays in HOLSpecEffects.as (LaneDamage, the single
// source, D839): this subsystem only hands the combat (C++) a UFUNCTION to call, BY NAME, because the script cannot build the const& delegate of
// UHOLSpecEffectsLibrary::BindDamageRule. hol.Spec.Effects.Enabled (default 0) still gates the call: bound or not, the game does not change until it is 1.
// A world subsystem (UScriptWorldSubsystem), model HOLDawnHealHonorInstaller.as: binds on its first tick, forgets the rule when the world ends.
class UHOLSpecRuleInstaller : UScriptWorldSubsystem
{
	bool bBound = false;

	UFUNCTION()
	int LaneDamageRule(const FHOLSpecDamageInputs& Inputs)
	{
		return HOLSpecEffects::LaneDamage(Inputs);
	}

	UFUNCTION(BlueprintOverride)
	void Tick(float DeltaTime)
	{
		if (bBound)
			return;
		UHOLSpecEffectsLibrary::BindDamageRuleByName(this, n"LaneDamageRule");
		bBound = true;
	}

	UFUNCTION(BlueprintOverride)
	void Deinitialize()
	{
		UHOLSpecEffectsLibrary::UnbindDamageRule();
	}
}
