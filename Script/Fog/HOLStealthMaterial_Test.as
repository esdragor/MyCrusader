// D887 A (ARWEN-1530, prio:131): the stealth opacity the processor writes in the instance's custom data 4 (HOLUnitOpacity.h,
// HOLInterpolatedInstancesProcessor.cpp) only shows on screen when the unit materials can drop pixels. The three M_UnitPlayerColor*
// materials were BLEND_Opaque, so a unit in a stealth zone was drawn fully opaque. Chain checked: script HOLStealth::OwnUnitOpacity ->
// UHOLUnitOpacityLibrary::SetStealthOpacity (bound C++) -> custom data 4 (processor, first .cpp of the chain, no change needed) -> material.
// The asserted effect is the material state itself: Masked (dithered opacity mask), read from the real asset.

void CheckStealthUnitMaterialIsMasked(FUnitTest& T, const FString& Name)
{
	UMaterial Material = Cast<UMaterial>(LoadObject(nullptr, f"/Game/Units/Materials/{Name}.{Name}"));
	T.AssertTrue(Material != nullptr, f"{Name} loads");
	if (Material == nullptr)
	{
		return;
	}
	T.AssertTrue(Material.BlendMode == EBlendMode::BLEND_Masked, f"{Name} is Masked, so the stealth opacity (custom data 4) can dither the unit");
}

void Test_StealthUnitBodyMaterialIsMasked(FUnitTest& T)
{
	CheckStealthUnitMaterialIsMasked(T, "M_UnitPlayerColor");
}

void Test_StealthUnitPropsMaterialIsMasked(FUnitTest& T)
{
	CheckStealthUnitMaterialIsMasked(T, "M_UnitPlayerColorProps");
}

void Test_StealthUnitWeaponsMaterialIsMasked(FUnitTest& T)
{
	CheckStealthUnitMaterialIsMasked(T, "M_UnitPlayerColorWeapons");
}
